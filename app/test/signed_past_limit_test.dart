// SPDX-License-Identifier: Apache-2.0
// A payment this wallet signed does not end at its time limit: it can still go through, and its
// coins stay locked until it is mined or Recover coins sends them back. The payment's page says so
// on phone and desktop, offers Recover coins, and offers nothing that posts or sends it again. A
// send nobody answered still ends at its limit.
import 'package:epic_wallet/src/desktop/data/clock.dart';
import 'package:epic_wallet/src/desktop/data/invoice_state.dart';
import 'package:epic_wallet/src/desktop/data/models.dart' as desk show TxFlow;
import 'package:epic_wallet/src/desktop/data/desk_errors.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_detail.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/errors.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/lepic_wallet_service.dart' show pastLimitError;
import 'package:epic_wallet/src/mock_fixtures.dart' show mockTip;
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/ui/common.dart' show groupDigits;
import 'package:epic_wallet/src/ui/kit/kit_button.dart' show KitButton;
import 'package:epic_wallet/src/ui/tx_details_screen.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart' hide TxFlow;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/amounts.dart';

final _l = englishStrings;
final DateTime _now = DateTime(2026, 10, 30, 12);
final int _made = _now.subtract(const Duration(days: 2)).millisecondsSinceEpoch ~/ 1000;
const int _tip = 2500000;

/// How far a payment got.
enum _At {
  /// Finalized, no node took it.
  finalized,

  /// Finalized and posted.
  posted,

  /// An invoice or In Person request this wallet paid: its signed answer went out.
  paidInvoice,

  /// A send nobody answered: nothing signed.
  unanswered;

  bool get awaitsAnswer => this == paidInvoice || this == unanswered;
  bool get signed => this != unanswered;
}

/// The node was asked and does not have the payment.
const TxNodePost _dropped = (attempts: 1, last: NodePostResult.dropped, answer: NodePostAnswer.unreachable, reason: null, lastAtUnix: 0, accepted: false);

final String _full = signedPastLimitText(_l, recoverable: true);

void main() {
  group('phone', () {
    TxEntry entry(_At at, int cutoff, {TxNodePost? nodePost}) => fakeTx(
      id: 9,
      slateId: 'pay-1',
      kind: TxKind.sent,
      flow: at == _At.paidInvoice ? TxFlow.invoice : TxFlow.payment,
      status: at.awaitsAnswer ? TxStatus.awaitingRecipient : TxStatus.awaitingConfirmation,
      createdAtUnix: _made,
      amountDebited: epic(3),
      fee: epic(0.007),
      numInputs: 2,
      counterparty: 'esService@epicbox.epiccash.com',
      transport: 'epicbox',
      ttlCutoffHeight: BigInt.from(cutoff),
      cancellable: true,
      repostable: at == _At.finalized,
      nodePost: nodePost,
      recoverable: at.signed,
      needsSpendBack: at == _At.posted || at == _At.paidInvoice,
      finalizedAtUnix: at.awaitsAnswer ? null : _made + 60,
      kernelExcess: at == _At.posted ? '09${'5' * 64}' : null,
    );

    /// An invoice paid to a requester whose word is that it posted the payment.
    TxEntry saidPosted({int cutoff = _tip + 100, bool said = true, TxNodePost? nodePost, String? issuer = 'esService@epicbox.epiccash.com', Epic1Via? via}) => fakeTx(
      id: 9,
      slateId: 'pay-1',
      kind: TxKind.sent,
      flow: TxFlow.invoice,
      status: TxStatus.awaitingRecipient,
      createdAtUnix: _now.millisecondsSinceEpoch ~/ 1000 - 60,
      amountDebited: epic(3),
      fee: epic(0.007),
      numInputs: 2,
      counterparty: issuer,
      ttlCutoffHeight: BigInt.from(cutoff),
      cancellable: true,
      recoverable: true,
      needsSpendBack: true,
      nodePost: nodePost,
      epic1Via: via,
      issuerPosted: said,
    );

    Future<FakeWalletSession> pump(WidgetTester tester, TxEntry tx, {InvoiceStatus? invoice}) async {
      final session = FakeWalletSession(
        summary: WalletSummary(
          lastConfirmedHeight: BigInt.from(_tip),
          minimumConfirmations: BigInt.from(3),
          total: epic(3),
          spendable: BigInt.zero,
          awaitingConfirmation: BigInt.zero,
          awaitingFinalization: BigInt.zero,
          immature: BigInt.zero,
          locked: epic(3),
          validatedWithNode: true,
        ),
        transactions: [tx],
      );
      final service = FakeWalletService(session: session);
      session.owner = service;
      if (invoice != null) {
        session.paidInvoicesValue['pay-1'] = PaidInvoice(slateId: 'pay-1', senderAddress: 'esService@epicbox.epiccash.com', amount: epic(3), status: invoice);
      }
      final store = MemorySecretStore()..values['wallet.mainnet.backedUp'] = '1';
      tester.view.physicalSize = const Size(1080, 3000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            relayProbeProvider.overrideWithValue(FakeRelayProbe()),
            walletServiceProvider.overrideWithValue(service),
            secretStoreProvider.overrideWithValue(store),
            biometricStoreProvider.overrideWithValue(MemoryBiometricStore()),
            updatePlatformProvider.overrideWithValue(null),
            clockProvider.overrideWithValue(() => _now),
            sessionProvider.overrideWith(() => _Open(session)),
          ],
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const TxDetailsScreen(txKey: 's:pay-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return session;
    }

    testWidgets('the issuer says posted: no Recover coins, and Cancel payment leads to it', (tester) async {
      final session = await pump(tester, saidPosted(), invoice: InvoiceStatus.posted);
      expect(find.widgetWithText(KitButton, _l.txDetailsRecoverCoins), findsNothing);
      await tester.tap(find.widgetWithText(KitButton, _l.txDetailsCancelPayment));
      await tester.pumpAndSettle();
      expect(find.text(_l.txDetailsRecoverTitle), findsOneWidget);
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text(_l.txDetailsRecoverCoins)));
      await tester.pumpAndSettle();
      expect(session.recoveredKeys, ['s:pay-1']);
    });

    for (final (why, tx, invoice) in [
      ('has not answered', saidPosted(said: false), InvoiceStatus.replied),
      ('did not get the payment', saidPosted(said: false), InvoiceStatus.replyFailed),
      ('withdrew the invoice', saidPosted(said: false), InvoiceStatus.withdrawn),
      ('says posted, the node does not have it', saidPosted(nodePost: _dropped), InvoiceStatus.posted),
      ('says posted, the time limit is past', saidPosted(cutoff: _tip), InvoiceStatus.posted),
      ('says posted, the payment was given out as a file', saidPosted(issuer: null), InvoiceStatus.posted),
      ('says posted, the payment was given out as a QR code', saidPosted(via: Epic1Via.inPerson), InvoiceStatus.posted),
    ]) {
      testWidgets('the issuer $why: Recover coins', (tester) async {
        await pump(tester, tx, invoice: invoice);
        expect(find.widgetWithText(KitButton, _l.txDetailsRecoverCoins), findsOneWidget);
      });
    }

    for (final at in _At.values.where((a) => a.signed)) {
      testWidgets('${at.name}, at its limit: it can still go through, Recover coins, no second post', (tester) async {
        await pump(tester, entry(at, _tip));
        expect(find.text(at == _At.finalized ? _l.signedPastLimit : _full), findsOneWidget);
        expect(find.widgetWithText(KitButton, _l.txDetailsRecoverCoins), findsOneWidget);
        expect(find.text(_l.txDetailsBroadcastAgain), findsNothing);
        expect(find.text(_l.reqSendAgain), findsNothing);
        expect(find.text(_l.txDetailsExpiredAtBlock(groupDigits(_l, BigInt.from(_tip)))), findsNothing);
      });

      testWidgets('${at.name}, before its limit: no word that it cancels itself', (tester) async {
        await pump(tester, entry(at, _tip + 100));
        expect(find.textContaining(_l.signedPastLimit), findsNothing);
        expect(find.textContaining('ancels at block'), findsNothing);
        expect(find.text(_l.txDetailsBroadcastAgain), at == _At.finalized ? findsOneWidget : findsNothing);
        // On the network it only waits for its block: no Recover coins.
        expect(find.widgetWithText(KitButton, _l.txDetailsRecoverCoins), at == _At.posted ? findsNothing : findsOneWidget);
        expect(find.widgetWithText(KitButton, _l.txDetailsCancelPayment), findsOneWidget);
      });
    }

    testWidgets('the node did not answer the post: Recover coins', (tester) async {
      await pump(tester, entry(_At.finalized, _tip + 100, nodePost: uncheckedPost));
      expect(find.widgetWithText(KitButton, _l.txDetailsRecoverCoins), findsOneWidget);
    });

    testWidgets('nobody answered: it still ends at its limit', (tester) async {
      await pump(tester, entry(_At.unanswered, _tip));
      expect(find.textContaining(_l.signedPastLimit), findsNothing);
      expect(find.text(_l.txDetailsExpiredAtBlock(groupDigits(_l, BigInt.from(_tip)))), findsOneWidget);
    });
  });

  group('desktop', () {
    Tx entry(_At at, int cutoff, {TxNodePost? nodePost, bool reopened = false}) => Tx(
      id: 77,
      slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b1',
      direction: TxDirection.sent,
      state: reopened ? TxState.confirming : at.awaitsAnswer ? TxState.waitingRecipient : TxState.posted,
      method: TxMethod.epicbox,
      flow: at == _At.paidInvoice ? desk.TxFlow.invoice : desk.TxFlow.payment,
      amount: 250000000,
      fee: 7000000,
      created: DateTime(2026, 10, 20),
      counterparty: 'esAlice@epicbox.example',
      expiryHeight: cutoff,
      cancellable: true,
      notPosted: at == _At.finalized,
      nodePost: nodePost,
      recoverable: at.signed,
      needsSpendBack: at == _At.posted || at == _At.paidInvoice,
    );

    /// An invoice paid to a requester whose word is that it posted the payment.
    Tx paid({int cutoff = mockTip + 100, TxNodePost? nodePost, String? issuer = 'esAlice@epicbox.example', Epic1Via? via}) => Tx(
      id: 77,
      slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b1',
      direction: TxDirection.sent,
      state: TxState.waitingRecipient,
      method: TxMethod.epicbox,
      flow: desk.TxFlow.invoice,
      amount: 250000000,
      fee: 7000000,
      created: _now,
      counterparty: issuer,
      epic1Via: via,
      expiryHeight: cutoff,
      cancellable: true,
      nodePost: nodePost,
      recoverable: true,
      needsSpendBack: true,
    );

    InvoiceBook book(Tx t, PayState state, {bool said = false}) => InvoiceBook(
      now: _now,
      toPay: [
        IncomingInvoice(slateId: t.slateId, senderAddress: 'esAlice@epicbox.example', label: 'Alice', amount: t.amount, fee: t.fee, receivedAt: _now, expiresAt: _now.add(const Duration(days: 1)), state: state, servicePosted: said, txId: t.id, answeredAt: _now),
      ],
      sent: const [],
    );

    Future<ProviderContainer> pump(WidgetTester tester, Tx t, {InvoiceBook? invoices}) async {
      tester.view.physicalSize = const Size(900, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = ProviderContainer(
        overrides: [deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero)..addTx(t)), deskClockProvider.overrideWithValue(() => _now), if (invoices != null) deskInvoicesProvider.overrideWithBuild((_, _) => invoices)],
      );
      addTearDown(container.dispose);
      await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: buildDeskTheme(Brightness.dark),
            home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: TxDetail(tx: t))),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      return container;
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    }

    testWidgets('the issuer says posted: no Recover coins, and Cancel payment leads to it', (tester) async {
      final t = paid();
      final container = await pump(tester, t, invoices: book(t, PayState.delivered, said: true));
      expect(find.byKey(deskTxRecoverKey), findsNothing);
      await tester.tap(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction));
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(find.text(_l.txDetailsRecoverTitle), findsOneWidget);
      await tester.tap(find.widgetWithText(EButton, _l.txDetailsRecoverCoins));
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(container.read(deskProvider).txs!.firstWhere((x) => x.id == 77).recovering, isTrue);
      await close(tester);
    });

    for (final (why, t, state, said) in [
      ('has not answered', paid(), PayState.delivered, false),
      ('did not get the payment', paid(), PayState.notDelivered, false),
      ('withdrew the invoice', paid(), PayState.withdrawnAfterPay, false),
      ('says posted, the node does not have it', paid(nodePost: _dropped), PayState.delivered, true),
      ('says posted, the time limit is past', paid(cutoff: mockTip), PayState.pastTtl, true),
      ('says posted, the payment was given out as a file', paid(issuer: null), PayState.delivered, true),
      ('says posted, the payment was given out as a QR code', paid(via: Epic1Via.inPerson), PayState.delivered, true),
    ]) {
      testWidgets('the issuer $why: Recover coins', (tester) async {
        await pump(tester, t, invoices: book(t, state, said: said));
        expect(find.byKey(deskTxRecoverKey), findsOneWidget);
        await close(tester);
      });
    }

    for (final at in _At.values.where((a) => a.signed)) {
      testWidgets('${at.name}, at its limit: it can still go through, Recover coins, no second post', (tester) async {
        await pump(tester, entry(at, mockTip));
        expect(find.text(at == _At.finalized ? _l.signedPastLimit : _full), findsOneWidget);
        expect(find.byKey(deskTxRecoverKey), findsOneWidget);
        expect(find.widgetWithText(EButton, _l.deskTxBroadcastAgain), findsNothing);
        await close(tester);
      });

      testWidgets('${at.name}, before its limit: no word that it cancels itself', (tester) async {
        await pump(tester, entry(at, mockTip + 100));
        expect(find.textContaining(_l.signedPastLimit), findsNothing);
        expect(find.byKey(const ValueKey('tx-ttl')), findsNothing);
        expect(find.byKey(deskTxRecoverKey), at == _At.posted ? findsNothing : findsOneWidget);
        expect(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction), findsOneWidget);
        await close(tester);
      });
    }

    testWidgets('the node did not answer the post: Recover coins', (tester) async {
      await pump(tester, entry(_At.finalized, mockTip + 100, nodePost: uncheckedPost));
      expect(find.byKey(deskTxRecoverKey), findsOneWidget);
      await close(tester);
    });

    testWidgets('its block was replaced: Recover coins once the node dropped it', (tester) async {
      await pump(tester, entry(_At.finalized, mockTip + 100, reopened: true));
      expect(find.byKey(deskTxRecoverKey), findsOneWidget);
      await close(tester);
      await pump(tester, entry(_At.posted, mockTip + 100, reopened: true));
      expect(find.byKey(deskTxRecoverKey), findsNothing);
      await close(tester);
    });

    testWidgets('nobody answered: it still ends at its limit', (tester) async {
      await pump(tester, entry(_At.unanswered, mockTip));
      expect(find.textContaining(_l.signedPastLimit), findsNothing);
      expect(find.byKey(const ValueKey('tx-ttl')), findsOneWidget);
      await close(tester);
    });
  });

  test('Recover coins shows on a recoverable payment nobody says is on the network, past its limit, or recovering', () {
    bool shows({bool recoverable = true, bool onNetwork = true, bool issuerPosted = false, bool givenOut = false, TxNodePost? nodePost, bool pastLimit = false, bool recovering = false}) =>
        showsRecover(recoverable: recoverable, onNetwork: onNetwork, issuerPosted: issuerPosted, givenOut: givenOut, nodePost: nodePost, pastLimit: pastLimit, recovering: recovering);
    expect(shows(onNetwork: false, issuerPosted: true), isFalse);
    expect(shows(onNetwork: false, issuerPosted: true, givenOut: true), isTrue);
    expect(shows(onNetwork: false, issuerPosted: true, nodePost: _dropped), isTrue);
    expect(shows(onNetwork: false, issuerPosted: true, pastLimit: true), isTrue);
    expect(shows(onNetwork: false, issuerPosted: true, recovering: true), isTrue);
    expect(shows(), isFalse);
    expect(shows(onNetwork: false), isTrue);
    expect(shows(pastLimit: true), isTrue);
    expect(shows(recovering: true), isTrue);
    expect(shows(recoverable: false, onNetwork: false, pastLimit: true, recovering: true), isFalse);
  });

  // The core refuses a post, a second finish or a second delivery past the cutoff with one kind of
  // error, whatever was signed by then: the row says which text is true.
  test('a refusal past the limit is said by how far the payment got', () {
    TxEntry row(TxStatus status, {TxKind kind = TxKind.sent, TxFlow flow = TxFlow.payment, bool spendBack = false}) =>
        fakeTx(id: 1, slateId: 's', kind: kind, flow: flow, status: status, createdAtUnix: _made, amountDebited: epic(1), needsSpendBack: spendBack);
    expect(pastLimitError(row(TxStatus.awaitingConfirmation))?.kind, WalletErrorKind.signedPastLimit);
    expect(pastLimitError(row(TxStatus.awaitingRecipient, flow: TxFlow.invoice, spendBack: true))?.kind, WalletErrorKind.signedPastLimit);
    expect(pastLimitError(row(TxStatus.awaitingConfirmation, kind: TxKind.received, flow: TxFlow.invoice))?.kind, WalletErrorKind.requestPastLimit);
    expect(pastLimitError(row(TxStatus.awaitingRecipient)), isNull, reason: 'its first answer came too late: nothing was signed');
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      const signed = WalletError(kind: WalletErrorKind.signedPastLimit, message: 'x');
      const request = WalletError(kind: WalletErrorKind.requestPastLimit, message: 'x');
      // An error does not know whether Recover coins is there; the payment's page does.
      expect(describeError(l, signed), l.signedPastLimit);
      expect(describeError(l, request), l.errorRequestPastLimit);
      expect(deskErrorText(signed, l), describeError(l, signed));
      expect(deskErrorText(request, l), describeError(l, request));
    }
  });

  test('no text of a signed payment promises its coins back when it expires', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      for (final text in [l.deskCoCancelFailed, l.deskCoTorOnly, l.recoverNotNowRequest]) {
        for (final word in ['expires', 'Ablauf', 'wygaśnie', 'истечёт', '过期', 'หมดอายุ', 'when it', 'abläuft']) {
          expect(text, isNot(contains(word)), reason: '$locale');
        }
      }
    }
  });
}

class _Open extends SessionNotifier {
  _Open(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}
