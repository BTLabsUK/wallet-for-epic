// SPDX-License-Identifier: Apache-2.0
// The trust policy on the phone's screens: the contact page's compatibility lines (a line,
// never a badge), the mailbox route hidden while a contact's key answers as another wallet app,
// a mailbox send unanswered for 24 hours and 7 days with Cancel and send to their public Epicbox address (one
// confirm, then the ordinary cancel and an ordinary Epicbox send), and the pruning of what the
// wallet learned about keys on every open.

import 'dart:async';

import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/pairing_fake.dart';
import 'package:epic_wallet/src/pairing_providers.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/settings.dart' show autoLockHoldProvider, clockProvider;
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/trust/contact_trust.dart';
import 'package:epic_wallet/src/trust/policy.dart';
import 'package:epic_wallet/src/ui/common.dart' show epicExact, noticeProvider;
import 'package:epic_wallet/src/ui/contact_page.dart';
import 'package:epic_wallet/src/ui/contact_trust_line.dart';
import 'package:epic_wallet/src/ui/invoice_request_screen.dart' show InvoiceRequestScreen;
import 'package:epic_wallet/src/ui/mailbox_resend.dart';
import 'package:epic_wallet/src/ui/pairing/pair_check.dart' show CheckWordsScreen;
import 'package:epic_wallet/src/ui/pairing/send_pairing.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart';
import 'package:epic_wallet/src/ui/tx_details_screen.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/amounts.dart';
import 'support/send_pin.dart';


final AppLocalizations _l = englishStrings;
final DateTime _now = DateTime(2026, 11, 1, 12);
final String _anna = 'es${'a' * 50}@epicbox.epiccash.com';

int _at(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;
DateTime _ago(Duration d) => _now.subtract(d);

WalletSummary get _summary => WalletSummary(
  lastConfirmedHeight: BigInt.from(2500000),
  minimumConfirmations: BigInt.from(3),
  total: epic(10),
  spendable: epic(7),
  awaitingConfirmation: BigInt.zero,
  awaitingFinalization: BigInt.zero,
  immature: BigInt.zero,
  locked: epic(3),
  validatedWithNode: true,
);

/// A send through Anna's mailbox, waiting for her answer since [sentAt].
TxEntry _mailboxSend(DateTime sentAt, {bool feeKnown = true}) => fakeTx(
  id: 9,
  slateId: 'pay-1',
  kind: TxKind.sent,
  status: TxStatus.awaitingRecipient,
  createdAtUnix: _at(sentAt),
  // 3 EPIC sent, the fee on top.
  amountDebited: epic(3.008),
  // What the fake wallet asks: a new send may cost no more than this one did.
  fee: feeKnown ? epic(0.008) : null,
  numInputs: 1,
  transport: 'epicbox',
  cancellable: true,
  pairingId: 'p-anna',
);

class _Open extends SessionNotifier {
  _Open(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

class _Mainnet extends WalletConfigNotifier {
  @override
  WalletConfig? build() => mainnetPreset.config(dataDir: '/fake/wallets/mainnet', nodeUrl: mainnetPreset.nodeUrl);
}

class _NoPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
}

/// The fake, with a cancel and a send that can be held, as a slow relay holds them.
class _Held extends FakeWalletSession {
  _Held({super.summary});

  Completer<void>? holdCancel, holdSend, holdRead;

  /// What the next cancel answers instead of cancelling.
  CancelOutcome? answer;

  /// What the next failed send throws in place of its [sendError], as a fault of the bridge.
  Object? raw;

  @override
  Future<List<TxEntry>> transactions({required bool refresh}) async {
    await holdRead?.future;
    return super.transactions(refresh: refresh);
  }

  @override
  Future<CancelOutcome> cancelTransaction({required int txId}) async {
    await holdCancel?.future;
    return answer ?? await super.cancelTransaction(txId: txId);
  }

  @override
  Future<TxEntry> sendEpicbox({required BigInt amount, required BigInt minimumConfirmations, required String address, String? message, SendOptions? options}) async {
    await holdSend?.future;
    try {
      return await super.sendEpicbox(amount: amount, minimumConfirmations: minimumConfirmations, address: address, message: message, options: options);
    } catch (_) {
      // The row a failed delivery leaves says so, as LEPIC's does.
      if (transactionsValue.last.status == TxStatus.awaitingRecipient) {
        transactionsValue.add(copyTx(transactionsValue.removeLast(), undelivered: true, transport: 'epicbox'));
      }
      if (raw case final raw?) throw raw;
      rethrow;
    }
  }
}

class _Harness {
  final session = _Held(summary: _summary);

  /// Ask for PIN on payments is off, unless a test turns it on ([askPin]).
  final store = MemorySecretStore()..values['wallet.mainnet.payNoPin'] = '1';
  final files = FakeSlateFiles();
  late final service = FakeWalletService(session: session);

  FakePairing get api => session.pairing;

  void askPin() => store.values
    ..remove('wallet.mainnet.payNoPin')
    ..['wallet.mainnet.pinSealed'] = fakeSealedPassword(sendTestPin);

  /// Anna in the address book, with her Epicbox address.
  Contact anna() {
    final c = Contact(id: 'c1', name: 'Anna', epicbox: _anna);
    session.contactsValue.add(c);
    return c;
  }

  /// Anna paired (verified unless [state]), her card naming her payments address.
  PairingRecord pair({PairingState state = PairingState.verified, DateTime? lastSealedIn}) {
    api.clock = () => _now;
    return api.seedPaired(
      id: 'p-anna',
      name: 'Anna',
      state: state,
      contactId: 'c1',
      paymentsAddress: _anna,
      lastSealedIn: lastSealedIn,
    );
  }

  /// A waiting mailbox send to Anna made at [sentAt], linked to her pairing as LEPIC does.
  TxEntry waiting(DateTime sentAt, {bool feeKnown = true}) {
    final tx = _mailboxSend(sentAt, feeKnown: feeKnown);
    session.transactionsValue.add(tx);
    api.slates['pay-1'] = const PairingSlate(pairingId: 'p-anna', purpose: SlatePurpose.payment);
    return tx;
  }

  Future<void> pump(WidgetTester tester, Widget home) async {
    session.owner = service;
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
    walletServiceProvider.overrideWithValue(service),
    secretStoreProvider.overrideWithValue(store),
    updatePlatformProvider.overrideWithValue(null),
    priceSourceProvider.overrideWithValue(_NoPrice()),
    qrScannerProvider.overrideWithValue(FakeQrScanner(supported: false)),
    slateFilesProvider.overrideWithValue(files),
    clockProvider.overrideWithValue(() => _now),
    pairNetProvider.overrideWithValue(PairNet.online),
    sessionProvider.overrideWith(() => _Open(session)),
    walletConfigProvider.overrideWith(_Mainnet.new),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

String _lineText(WidgetTester tester) => tester.widget<Text>(find.byKey(contactTrustLineKey)).data!;

void main() {
  group('contact page line', () {
    testWidgets('not heard for 90 days: the date of the latest sign of life', (tester) async {
      final sealed = _ago(const Duration(days: 95));
      final h = _Harness()
        ..anna()
        ..pair(lastSealedIn: sealed);
      await h.pump(tester, const ContactPage(contactId: 'c1'));
      expect(_lineText(tester), _l.trustLineNotHeard('Anna', localDayMonth(_l, sealed)));
    });

    testWidgets('a paired contact heard from 10 days ago shows no line', (tester) async {
      final h = _Harness()
        ..anna()
        ..pair(lastSealedIn: _ago(const Duration(days: 10)));
      await h.pump(tester, const ContactPage(contactId: 'c1'));
      expect(find.byKey(contactTrustLineKey), findsNothing);
    });
  });

  group('Ask', () {
    testWidgets('paired but not verified: Ask opens the words check, not the request', (tester) async {
      final h = _Harness()
        ..anna()
        ..pair(state: PairingState.paired);
      await h.pump(tester, const ContactPage(contactId: 'c1'));
      await tester.tap(find.text(_l.phoneContactRequest));
      await tester.pumpAndSettle();
      expect(find.byType(CheckWordsScreen), findsOneWidget);
      expect(find.byType(InvoiceRequestScreen), findsNothing);
    });

    testWidgets('verified: Ask opens the request to Anna', (tester) async {
      final h = _Harness()
        ..anna()
        ..pair();
      await h.pump(tester, const ContactPage(contactId: 'c1'));
      await tester.tap(find.text(_l.phoneContactRequest));
      await tester.pumpAndSettle();
      expect(find.byType(InvoiceRequestScreen), findsOneWidget);
    });
  });

  group('Send', () {
    Widget line() => Scaffold(
      body: SendPairingLine(address: _anna, epicbox: true, viaMailbox: null, onViaMailbox: (_) {}, onAddress: (_) {}),
    );
    bool on(WidgetTester tester) => tester.widget<SegmentedButton<bool>>(find.byKey(sendRouteKey)).selected.single;

    testWidgets('the selector starts on the paired address for a contact heard from', (tester) async {
      final h = _Harness()
        ..anna()
        ..pair();
      await h.pump(tester, line());
      expect(on(tester), isTrue);
    });

    testWidgets('the selector starts on the public address, with the reason, for a contact not heard from for 90 days', (tester) async {
      final sealed = _ago(const Duration(days: 95));
      final g = _Harness()
        ..anna()
        ..pair(lastSealedIn: sealed);
      await g.pump(tester, line());
      expect(on(tester), isFalse);
      expect(find.text(_l.sendRouteReasonNotHeard('Anna', localDayMonth(_l, sealed))), findsOneWidget);
    });
  });

  group('an unanswered mailbox send', () {
    testWidgets('under 24 hours: waiting for Anna, no offer', (tester) async {
      final h = _Harness()
        ..anna()
        ..pair();
      final tx = h.waiting(_ago(const Duration(hours: 20)));
      await h.pump(tester, TxDetailsScreen(txKey: tx.key));
      // The steps say whose answer it waits for.
      expect(find.textContaining(_l.phoneProgAnswersEpicboxNamed('Anna')), findsWidgets);
      expect(find.byKey(mailboxResendCardKey), findsNothing);
    });

    testWidgets('after 24 hours: Not answered yet, Cancel and send to their public Epicbox address first, Keep waiting closes', (tester) async {
      final h = _Harness()
        ..anna()
        ..pair();
      final tx = h.waiting(_ago(const Duration(hours: 30)));
      await h.pump(tester, TxDetailsScreen(txKey: tx.key));
      expect(find.text(_l.mailboxNotAnswered), findsWidgets);
      expect(find.byKey(mailboxResendCardKey), findsOneWidget);
      expect(find.byKey(txDetailsResendKey), findsOneWidget);
      expect(tester.widget(find.byKey(txDetailsResendKey)), isA<FilledButton>(), reason: 'the main action');
      expect(find.text(_l.mailboxNeverPickedUp('Anna')), findsNothing);

      // The confirm, left with Keep waiting: nothing happens.
      await tester.tap(find.byKey(txDetailsResendKey));
      await tester.pumpAndSettle();
      expect(find.text(_l.mailboxResendBody('Anna')), findsOneWidget);
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(TextButton, _l.mailboxKeepWaiting)));
      await tester.pumpAndSettle();
      expect(find.text(_l.mailboxResendBody('Anna')), findsNothing);
      expect(h.session.cancelledTxIds, isEmpty);
      expect(h.session.epicboxSends, isEmpty);
    });

    testWidgets('no fee known for the old payment: no Cancel and send, Cancel payment stays', (tester) async {
      final h = _Harness()
        ..anna()
        ..pair();
      final tx = h.waiting(_ago(const Duration(hours: 30)), feeKnown: false);
      await h.pump(tester, TxDetailsScreen(txKey: tx.key));
      expect(find.text(_l.mailboxNotAnswered), findsWidgets);
      expect(find.byKey(txDetailsResendKey), findsNothing);
      expect(find.text(_l.txDetailsCancelPayment), findsOneWidget);
    });

    testWidgets('Cancel and send: the ordinary cancel, then an ordinary Epicbox send of the same amount to Anna', (tester) async {
      final h = _Harness()
        ..anna()
        ..pair();
      final tx = h.waiting(_ago(const Duration(hours: 30)));
      await h.pump(tester, TxDetailsScreen(txKey: tx.key));
      await tester.tap(find.byKey(txDetailsResendKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(mailboxResendConfirmKey));
      await tester.pumpAndSettle();
      expect(h.session.cancelledTxIds, [9]);
      expect(h.session.epicboxSends, [(amount: epic(3), to: _anna)]);
      expect(find.text(_l.mailboxResent), findsOneWidget);
    });

    testWidgets('Cancel and send tapped twice in one frame asks once and sends once', (tester) async {
      final h = _Harness()
        ..anna()
        ..pair();
      final tx = h.waiting(_ago(const Duration(hours: 30)));
      await h.pump(tester, TxDetailsScreen(txKey: tx.key));
      tester.widget<FilledButton>(find.byKey(txDetailsResendKey)).onPressed!
        ..call()
        ..call();
      await tester.pumpAndSettle();
      // Every confirm that opened is confirmed at once, before the first send closes the details.
      final confirms = [for (final e in find.byKey(mailboxResendConfirmKey).evaluate()) (e.widget as FilledButton).onPressed!];
      for (final confirm in confirms) {
        confirm();
      }
      await tester.pumpAndSettle();
      expect(h.session.epicboxSends, hasLength(1));
    });

    /// The list with the payment on it, its details opened from there and closed by Back.
    Future<_Harness> fromList(WidgetTester tester) async {
      final h = _Harness()
        ..anna()
        ..pair();
      final tx = h.waiting(_ago(const Duration(hours: 30)));
      await h.pump(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TxDetailsScreen(txKey: tx.key))),
              child: const Text('open row'),
            ),
          ),
        ),
      );
      return h;
    }

    // A running action draws its progress, so nothing settles.
    Future<void> frames(WidgetTester tester) async {
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    /// Cancel and send pressed and confirmed; nothing when the button does not take the press.
    Future<void> resend(WidgetTester tester) async {
      if (find.byKey(txDetailsResendKey).evaluate().isEmpty) return;
      await tester.tap(find.byKey(txDetailsResendKey), warnIfMissed: false);
      await frames(tester);
      if (find.byKey(mailboxResendConfirmKey).evaluate().isEmpty) return;
      await tester.tap(find.byKey(mailboxResendConfirmKey));
      await frames(tester);
    }

    for (final during in ['cancel', 'send']) {
      testWidgets('Details closed and opened again while the $during runs: no second payment', (tester) async {
        final h = await fromList(tester);
        final hold = Completer<void>();
        during == 'cancel' ? h.session.holdCancel = hold : h.session.holdSend = hold;
        await tester.tap(find.text('open row'));
        await frames(tester);
        await resend(tester);
        await tester.binding.handlePopRoute();
        await frames(tester);
        expect(find.byType(TxDetailsScreen), findsNothing);
        await tester.tap(find.text('open row'));
        await frames(tester);
        await resend(tester);
        hold.complete();
        await frames(tester);
        expect(h.session.epicboxSends, hasLength(1));
        // Said also when the details that asked are closed.
        expect(find.text(_l.mailboxResent), findsOneWidget);
        await tester.pumpAndSettle();
      });
    }

    for (final (outcome, text) in [
      (CancelOutcome.alreadyCancelled, _l.cancelAlreadyCancelled),
      (CancelOutcome.spentElsewhere, _l.cancelSpentElsewhere),
    ]) {
      testWidgets('a cancel that ended ${outcome.name} sends nothing and says so', (tester) async {
        final h = await fromList(tester);
        h.session.answer = outcome;
        await tester.tap(find.text('open row'));
        await frames(tester);
        await resend(tester);
        expect(h.session.epicboxSends, isEmpty);
        expect(find.text(text), findsOneWidget);
        expect(find.text(_l.mailboxResent), findsNothing);
        await tester.pumpAndSettle();
      });
    }

    for (final (error, stored) in [
      (const WalletError(kind: WalletErrorKind.transportFailed, message: 'relay down'), true),
      (const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'no node'), false),
    ]) {
      testWidgets('the cancel went through and the send failed${stored ? ', stored' : ''}: both are said, and no second press', (tester) async {
        final h = await fromList(tester);
        h.session.sendError = error;
        await tester.tap(find.text('open row'));
        await frames(tester);
        await resend(tester);
        expect(h.session.cancelledTxIds, [9]);
        expect(find.textContaining(stored ? _l.mailboxResendStored : _l.mailboxResendNotSent), findsOneWidget);
        expect(find.textContaining(stored ? _l.mailboxResendNotSent : _l.mailboxResendStored), findsNothing);
        // The cancelled payment offers it no more, here and in details opened again.
        h.session.sendError = null;
        await resend(tester);
        if (find.text('open row').evaluate().isEmpty) {
          await tester.binding.handlePopRoute();
          await frames(tester);
        }
        await tester.tap(find.text('open row'));
        await frames(tester);
        expect(find.byKey(txDetailsResendKey), findsNothing);
        expect(h.session.epicboxSends, hasLength(stored ? 1 : 0));
        await tester.pumpAndSettle();
      });
    }

    testWidgets('the new send costs more than the old one did: the old one is cancelled, nothing is sent, and both are said', (tester) async {
      final h = await fromList(tester);
      final risen = epic(0.009);
      h.session.builtFee = risen;
      await tester.tap(find.text('open row'));
      await frames(tester);
      await resend(tester);
      expect(h.session.cancelledTxIds, [9]);
      expect(h.session.epicboxSends, isEmpty);
      final row = h.session.transactionsValue.single;
      expect((row.id, row.status), (9, TxStatus.cancelled));
      expect(find.text(_l.mailboxResendFeeNow(epicExact(_l, risen))), findsOneWidget);
      expect(find.textContaining(_l.mailboxResent), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('a send that broke off with no error of the wallet, once it was stored, is said as waiting', (tester) async {
      final h = await fromList(tester);
      h.session
        ..sendError = const WalletError(kind: WalletErrorKind.transportFailed, message: 'relay down')
        ..raw = StateError('bridge');
      await tester.tap(find.text('open row'));
      await frames(tester);
      await resend(tester);
      expect(find.textContaining(_l.mailboxResendStored), findsOneWidget);
      expect(find.textContaining(_l.mailboxResendNotSent), findsNothing);
      await tester.pumpAndSettle();
      expect(tester.widget<TxDetailsScreen>(find.byType(TxDetailsScreen)).txKey, h.session.transactionsValue.last.key);
    });

    group('with Ask for PIN on payments', () {
      testWidgets('on: Cancel and send asks the PIN before it cancels, then cancels and sends once', (tester) async {
        final h = await fromList(tester);
        h.askPin();
        await tester.tap(find.text('open row'));
        await frames(tester);
        await resend(tester);
        expect(pinAsked, findsOneWidget);
        expect(h.session.cancelledTxIds, isEmpty);
        expect(h.session.epicboxSends, isEmpty);
        // The amount and who gets it, on the sheet.
        expect(find.textContaining(_l.paymentAmountTo(epicExact(_l, epic(3)), 'Anna')), findsOneWidget);
        await answerPin(tester);
        expect(h.session.cancelledTxIds, [9]);
        expect(h.session.epicboxSends, [(amount: epic(3), to: _anna)]);
      });

      testWidgets('off: Cancel and send asks none, cancels and sends once', (tester) async {
        final h = await fromList(tester);
        await tester.tap(find.text('open row'));
        await frames(tester);
        await resend(tester);
        expect(pinAsked, findsNothing);
        expect(h.session.cancelledTxIds, [9]);
        expect(h.session.epicboxSends, hasLength(1));
        await tester.pumpAndSettle();
      });

      testWidgets('on: the PIN sheet closed leaves the payment as it was, and the button works again', (tester) async {
        final h = await fromList(tester);
        h.askPin();
        final before = h.session.transactionsValue.single;
        await tester.tap(find.text('open row'));
        await frames(tester);
        // The second press of the same frame opens nothing.
        final press = tester.widget<FilledButton>(find.byKey(txDetailsResendKey)).onPressed!;
        await resend(tester);
        expect(pinAsked, findsOneWidget);
        press();
        await frames(tester);
        expect(find.byKey(mailboxResendConfirmKey), findsNothing);
        await tester.binding.handlePopRoute();
        await frames(tester);
        expect(pinAsked, findsNothing);
        expect(h.session.cancelledTxIds, isEmpty);
        expect(h.session.epicboxSends, isEmpty);
        expect(h.session.transactionsValue.single, same(before));
        await resend(tester);
        await answerPin(tester);
        expect(h.session.cancelledTxIds, [9]);
        expect(h.session.epicboxSends, hasLength(1));
      });

      testWidgets('on: the wallet locked while the PIN is asked cancels and sends nothing', (tester) async {
        final h = await fromList(tester);
        h.askPin();
        final container = ProviderScope.containerOf(tester.element(find.text('open row')));
        await tester.tap(find.text('open row'));
        await frames(tester);
        await resend(tester);
        expect(pinAsked, findsOneWidget);
        container.read(sessionProvider.notifier).lock();
        final other = FakeWalletSession(summary: _summary)..owner = h.service;
        container.read(sessionProvider.notifier).unlocked(other);
        await frames(tester);
        await answerPin(tester);
        await frames(tester);
        for (final session in [h.session, other]) {
          expect(session.cancelledTxIds, isEmpty);
          expect(session.epicboxSends, isEmpty);
        }
      });

      testWidgets('on: a plain Cancel asks no PIN', (tester) async {
        final h = await fromList(tester);
        h.askPin();
        await tester.tap(find.text('open row'));
        await frames(tester);
        await tester.tap(find.text(_l.txDetailsCancelPayment).first);
        await frames(tester);
        await tester.tap(find.text(_l.txDetailsCancelPayment).last);
        await frames(tester);
        expect(pinAsked, findsNothing);
        expect(h.session.cancelledTxIds, [9]);
        expect(h.session.epicboxSends, isEmpty);
        await tester.pumpAndSettle();
      });
    });

    testWidgets('Details closed while the mailbox is read before the cancel: the payment goes out and is said', (tester) async {
      final h = await fromList(tester);
      await tester.tap(find.text('open row'));
      await frames(tester);
      final hold = h.session.holdRead = Completer<void>();
      await resend(tester);
      expect(h.session.cancelledTxIds, isEmpty, reason: 'the mailbox is still being read');
      await tester.binding.handlePopRoute();
      await frames(tester);
      expect(find.byType(TxDetailsScreen), findsNothing);
      hold.complete();
      await frames(tester);
      expect(h.session.cancelledTxIds, [9]);
      expect(h.session.epicboxSends, hasLength(1));
      // The page left open is the test's own, with no place for a notice.
      expect(ProviderScope.containerOf(tester.element(find.text('open row'))).read(noticeProvider).latest?.text, _l.mailboxResent);
      await tester.pumpAndSettle();
    });

    for (final during in ['cancel', 'send']) {
      testWidgets('the auto lock waits while the $during of Cancel and send runs', (tester) async {
        final h = await fromList(tester);
        final container = ProviderScope.containerOf(tester.element(find.text('open row')));
        final hold = Completer<void>();
        during == 'cancel' ? h.session.holdCancel = hold : h.session.holdSend = hold;
        await tester.tap(find.text('open row'));
        await frames(tester);
        await resend(tester);
        expect(container.read(autoLockHoldProvider), 1);
        hold.complete();
        await frames(tester);
        await tester.pumpAndSettle();
        expect(container.read(autoLockHoldProvider), 0);
      });
    }

    // 101: the id the fake wallet gives the first send it stores.
    for (final error in const [
      WalletError(kind: WalletErrorKind.transportFailed, message: 'relay down'),
      WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'no node', txId: 101),
    ]) {
      testWidgets('a send that failed (${error.kind.name}) once it was stored opens that payment, with Send again and Cancel', (tester) async {
        final h = await fromList(tester);
        h.session.sendError = error;
        await tester.tap(find.text('open row'));
        await frames(tester);
        await resend(tester);
        await tester.pumpAndSettle();
        final made = h.session.transactionsValue.last;
        expect(made.slateId, isNot('pay-1'));
        expect(tester.widget<TxDetailsScreen>(find.byType(TxDetailsScreen)).txKey, made.key);
        expect(find.text(_l.txDetailsSendAgain), findsOneWidget);
        expect(find.text(_l.txDetailsCancelPayment), findsOneWidget);
        // Back is the list, not the cancelled payment.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(TxDetailsScreen), findsNothing);
      });
    }

    testWidgets('Cancel and send that ends while the wallet is locked is said once it is open again', (tester) async {
      final h = await fromList(tester);
      final container = ProviderScope.containerOf(tester.element(find.text('open row')));
      final hold = h.session.holdSend = Completer<void>();
      await tester.tap(find.text('open row'));
      await frames(tester);
      await resend(tester);
      await tester.binding.handlePopRoute();
      await frames(tester);
      container.read(sessionProvider.notifier).lock();
      hold.complete();
      await frames(tester);
      expect(container.read(noticeProvider).latest, isNull, reason: 'nothing over the unlock screen');
      container.read(sessionProvider.notifier).unlocked(h.session);
      await frames(tester);
      expect(container.read(noticeProvider).latest?.text, _l.mailboxResent);
      await tester.pumpAndSettle();
    });

    testWidgets('no Epicbox address for Anna: the facts, no resend', (tester) async {
      // The fake pairs always with a card address, so the policy's answer is checked on its own:
      // paired, no address, no resend; and the card without a resend shows the facts only.
      const noAddress = Relationship(RelationshipKind.verified, hasEpicboxAddress: false);
      final offer = mailboxResendOffer(noAddress, _ago(const Duration(hours: 30)), _now)!;
      expect(offer.resend, isFalse);
      final h = _Harness();
      await h.pump(
        tester,
        Scaffold(body: MailboxResendCard(offer: offer, name: 'Anna', busy: false, onResend: null, onKeepWaiting: () {})),
      );
      expect(find.text(_l.mailboxNotAnswered), findsOneWidget);
      expect(find.byKey(txDetailsResendKey), findsNothing);
      expect(find.byKey(txDetailsKeepWaitingKey), findsNothing);
    });

    testWidgets('after 7 days: Not picked up, never picked this up, Cancel first and the resend second', (tester) async {
      final h = _Harness()
        ..anna()
        ..pair();
      final tx = h.waiting(_ago(const Duration(days: 8)));
      await h.pump(tester, TxDetailsScreen(txKey: tx.key));
      expect(find.text(_l.mailboxNotPickedUp), findsWidgets);
      expect(find.text(_l.mailboxNeverPickedUp('Anna')), findsOneWidget);
      expect(tester.widget(find.byKey(txDetailsResendKey)), isA<OutlinedButton>(), reason: 'second to Cancel');
      expect(find.text(_l.txDetailsCancelPayment), findsOneWidget);
    });
  });

  group('the stage words', () {
    test('follow the policy clock', () {
      final sent = _ago(const Duration(hours: 30));
      expect(mailboxStageWord(_l, sent, _now), _l.mailboxNotAnswered);
      expect(mailboxStageWord(_l, _ago(const Duration(hours: 2)), _now), isNull);
      expect(mailboxStageWord(_l, _ago(const Duration(days: 7)), _now), _l.mailboxNotPickedUp);
      final paired = relationshipOf(inContacts: true, epicboxAddress: _anna, pairing: FakePairing().seedPaired(name: 'Anna'));
      expect(mailboxResendOffer(paired, sent, _now)?.resendPrimary, isTrue);
      expect(mailboxResendOffer(paired, _ago(const Duration(days: 8)), _now)?.resendPrimary, isFalse);
      expect(mailboxResendOffer(paired, _ago(const Duration(hours: 1)), _now), isNull);
    });
  });
}
