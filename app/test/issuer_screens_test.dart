// SPDX-License-Identifier: Apache-2.0
// Requesting a payment, against FakeWalletSession: Receive's card, the request form,
// the requests in the Invoices list, the request block in a transaction's details, withdraw
// with its confirm, and the notices of each issuer event. Nothing on this side pays.

import 'dart:async';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/notice_digest.dart';
import 'package:epic_wallet/src/payment_prefs.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/home_screen.dart';
import 'package:epic_wallet/src/ui/invoice_request_screen.dart';
import 'package:epic_wallet/src/ui/receive_code.dart' show requestQrCardKey;
import 'package:epic_wallet/src/ui/invoices_screen.dart';
import 'package:epic_wallet/src/ui/kit/kit_button.dart';
import 'package:epic_wallet/src/ui/kit/kit_keypad.dart';
import 'package:epic_wallet/src/ui/kit/kit_steps.dart';
import 'package:epic_wallet/src/ui/receive_arriving.dart' show ReceiveArrivalSheet;
import 'package:epic_wallet/src/ui/receive_screen.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart';
import 'package:epic_wallet/src/ui/settings_history.dart';
import 'support/fake_history_files.dart';
import 'package:epic_wallet/src/ui/tx_details_screen.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/amounts.dart';

/// A fake epicbox address: `es`, 50 copies of [c], then [relay].
String _address(String c, [String relay = 'epicbox.epiccash.com']) =>
    'es${c * 50}@$relay';

/// The payer's address.
final String _payer = _address('P');

/// This wallet's payments address, valid so the own-address check can see it.
final String _own = _address('W');

final AppLocalizations _l = lookupAppLocalizations(const Locale('en'));

class _OpenSession extends SessionNotifier {
  _OpenSession(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

class _Config extends WalletConfigNotifier {
  _Config(this.config);

  final WalletConfig config;

  @override
  WalletConfig? build() => config;
}

class _NoPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
}

/// The core's list answers late once a request was withdrawn, as the real one does: the
/// screen has several frames to drop the row that asked.
class _SlowListSession extends FakeWalletSession {
  _SlowListSession({required super.summary});

  /// A node that does not answer yet: the refresh waits for it.
  Completer<void>? nodeGate;

  /// Thrown by [transactions] when set.
  WalletError? readError;

  /// Called with each request once it is kept, before it is given back.
  void Function(IssuedInvoice request)? onIssued;

  @override
  Future<IssuedInvoice> issueToContact({required BigInt amount, required String address, String? message}) async {
    final request = await super.issueToContact(amount: amount, address: address, message: message);
    onIssued?.call(request);
    return (await super.issuedInvoices()).singleWhere((i) => i.slateId == request.slateId);
  }

  /// Number of [issuedInvoices] calls.
  int listReads = 0;

  @override
  Stream<RefreshProgress> refresh({required BigInt minimumConfirmations}) async* {
    if (nodeGate case final gate?) await gate.future;
    yield* super.refresh(minimumConfirmations: minimumConfirmations);
  }

  @override
  Future<List<TxEntry>> transactions({required bool refresh}) async =>
      readError == null ? super.transactions(refresh: refresh) : throw readError!;

  @override
  Future<List<IssuedInvoice>> issuedInvoices() async {
    listReads++;
    final list = await super.issuedInvoices();
    if (list.any((i) => i.state == IssuedInvoiceState.withdrawn)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    return list;
  }
}

class _Harness {
  _Harness() {
    store.values['wallet.mainnet.backedUp'] = '1';
    session.clock = () => now;
    session.owner = service;
    session.address = _own;
    // These tests are about codes and files; the address link has its own tests (request_link_test).
    store.values['app.payment_prefs'] = const PaymentPrefs(epicbox: false, linkHttp: true).encode();
  }

  DateTime now = DateTime(2026, 10, 5, 12);
  final _SlowListSession session = _SlowListSession(summary: _summary);
  final store = MemorySecretStore();
  final files = FakeSlateFiles();
  late final service = FakeWalletService(session: session);
  final copied = <String>[];
  String? clipboard;

  WalletConfig get config => mainnetPreset.config(
    dataDir: '/fake/wallets/mainnet',
    nodeUrl: 'https://node',
  );

  static final WalletSummary _summary = WalletSummary(
    lastConfirmedHeight: BigInt.from(2500000),
    minimumConfirmations: BigInt.from(3),
    total: epic(100),
    spendable: epic(100),
    awaitingConfirmation: BigInt.zero,
    awaitingFinalization: BigInt.zero,
    immature: BigInt.zero,
    locked: BigInt.zero,
    validatedWithNode: true,
  );

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

  /// One request to the payer, as the form sends it.
  Future<IssuedInvoice> issue({num amount = 2.5, String? message}) => session
      .issueToContact(amount: epic(amount), address: _payer, message: message);

  /// [request]'s transaction with its delivery at [delivery], as LEPIC keeps it.
  void deliver(IssuedInvoice request, TxDelivery delivery) {
    final txs = session.transactionsValue;
    final i = txs.indexWhere((t) => t.slateId == request.slateId);
    txs[i] = fakeTx(
      id: txs[i].id,
      slateId: request.slateId,
      status: TxStatus.awaitingConfirmation,
      createdAtUnix: txs[i].createdAtUnix,
      amountCredited: txs[i].amountCredited,
      counterparty: txs[i].counterparty,
      cancellable: true,
      flow: TxFlow.invoice,
      delivery: delivery,
    );
  }

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    bool tall = false,
  }) async {
    tester.view.physicalSize = Size(1080, tall ? 7200 : 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        if (call.method == 'Clipboard.getData') {
          return clipboard == null ? null : {'text': clipboard};
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          walletServiceProvider.overrideWithValue(service),
          secretStoreProvider.overrideWithValue(store),
          // On from the first frame, before the stored settings load.
          biometricStoreProvider.overrideWithValue(MemoryBiometricStore()),
          updatePlatformProvider.overrideWithValue(null),
          priceSourceProvider.overrideWithValue(_NoPrice()),
          qrScannerProvider.overrideWithValue(FakeQrScanner(supported: false)),
          historyFilesProvider.overrideWithValue(FakeHistoryFiles()),
          slateFilesProvider.overrideWithValue(files),
          clockProvider.overrideWithValue(() => now),
          invoiceClockProvider.overrideWithValue(() => now),
          sessionProvider.overrideWith(() => _OpenSession(session)),
          walletConfigProvider.overrideWith(() => _Config(config)),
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

  /// [_payer] as a verified paired contact named [name] whose wallet pays requests.
  PairingRecord pairPayer({String name = 'Alice'}) =>
      session.pairing.seedPaired(name: name, paymentsAddress: _payer);

  /// Picks [name] under To.
  Future<void> pick(WidgetTester tester, {String name = 'Alice'}) async {
    await tester.tap(find.byKey(requestPayerKey));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text(name)));
    await tester.pumpAndSettle();
  }

  /// Types [amount] on the keypad.
  Future<void> type(WidgetTester tester, String amount) async {
    for (final c in amount.split('')) {
      await tester.tap(find.descendant(of: find.byType(KitKeypad), matching: find.text(c)));
      await tester.pump();
    }
  }

  /// Writes [message] in the note sheet and closes it.
  Future<void> note(WidgetTester tester, String message) async {
    await tester.tap(find.text(_l.phonePayId));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(requestMessageKey), message);
    await tester.tap(find.text(_l.commonDone));
    await tester.pumpAndSettle();
  }

  /// Picks the contact, fills the form and taps the Ask button.
  Future<void> request(
    WidgetTester tester, {
    String amount = '2.5',
    String message = '',
  }) async {
    await pick(tester);
    await type(tester, amount);
    if (message.isNotEmpty) await note(tester, message);
    await tester.tap(find.byType(KitButton).last);
    await tester.pumpAndSettle();
  }
}

String? _notice(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Navigator).first))
        .read(noticeProvider).latest
        ?.text;

NoticeLevel? _noticeLevel(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Navigator).first))
        .read(noticeProvider).latest
        ?.level;

/// A button that withdraws [request] through the shared confirm, as the list row does.
class _WithdrawHost extends ConsumerWidget {
  const _WithdrawHost(this.request);

  final IssuedInvoice request;

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton(
    onPressed: () => confirmWithdraw(context, ref, request),
    child: Text(context.l10n.issuedWithdraw),
  );
}

/// Text inside a row's rich line.
Finder _rich(String text) => find.textContaining(text, findRichText: true);

void main() {
  group('Receive card', () {
    testWidgets('is hidden when the wallet has no invoices', (tester) async {
      final h = _Harness();
      h.session.invoicesSupported = false;
      await h.pump(tester, const SlotScaffold(body: ReceiveView()));
      expect(find.byKey(receiveRequestKey), findsNothing);
      // "Ask for an amount" stays: with epic1 on it makes an epic1 link, no invoice.
      expect(find.text(_l.deskInvIssueAction), findsNothing);
    });

    testWidgets('opens the request form', (tester) async {
      final h = _Harness();
      await h.pump(tester, const SlotScaffold(body: ReceiveView()));
      expect(find.byKey(receiveRequestKey), findsOneWidget);
      expect(find.descendant(of: find.byKey(receiveRequestKey), matching: find.text(_l.deskInvIssueAction)), findsOneWidget);
      await tester.ensureVisible(find.byKey(receiveRequestKey));
      await tester.tap(find.byKey(receiveRequestKey));
      await tester.pumpAndSettle();
      expect(find.byType(InvoiceRequestScreen), findsOneWidget);
      expect(find.byKey(requestPayerKey), findsOneWidget);
    });
  });

  group('form', () {
    testWidgets('without a paired payer the file is the choice', (tester) async {
      final h = _Harness();
      await h.pump(tester, const InvoiceRequestScreen(), tall: true);
      expect(find.text(_l.phoneRecvFromAnyone), findsOneWidget);
      await h.type(tester, '2.5');
      await tester.tap(find.byKey(requestSaveFileKey));
      await tester.pumpAndSettle();
      // The request as its code, to show or share (Gap-1); Share hands over the file.
      // The lead names the amount; match its words before it.
      expect(find.textContaining('Show this code or share it. Whoever opens it is asked for'), findsOneWidget);
      expect(find.byKey(requestQrCardKey), findsOneWidget);
      expect(find.text(_l.slateSaveToDevice), findsNothing);
      await tester.tap(find.text(_l.commonShare));
      await tester.pumpAndSettle();
      expect(h.files.shared, hasLength(1));
      expect(h.files.shared.single.name, endsWith('.tx'));
    });

    testWidgets('a wallet that asks paired contacts only offers no file', (tester) async {
      final h = _Harness()..pairPayer();
      h.session.requestFilesSupported = false;
      await h.pump(tester, const InvoiceRequestScreen(), tall: true);
      expect(find.byKey(requestSaveFileKey), findsNothing);
      await tester.tap(find.byKey(requestPayerKey));
      await tester.pumpAndSettle();
      expect(find.text('Alice'), findsOneWidget);
      expect(find.text(_l.phoneRecvAnyoneFile), findsNothing);
    });

    testWidgets('a contact not verified is not offered as the payer', (tester) async {
      final h = _Harness();
      h.session.pairing.seedPaired(name: 'Tom', state: PairingState.paired, paymentsAddress: _payer);
      await h.pump(tester, const InvoiceRequestScreen(), tall: true);
      await tester.tap(find.byKey(requestPayerKey));
      await tester.pumpAndSettle();
      expect(find.text('Tom'), findsNothing);
      expect(find.text(_l.phoneRecvAnyoneFile), findsOneWidget);
    });

    testWidgets('without files the payer must be chosen first', (tester) async {
      final h = _Harness()..pairPayer();
      h.session.requestFilesSupported = false;
      await h.pump(tester, const InvoiceRequestScreen(), tall: true);
      await h.type(tester, '2.5');
      await tester.tap(find.byType(KitButton).last);
      await tester.pumpAndSettle();
      // A contact, the QR code or a file: the placeholder names both kinds (#1102).
      expect(find.text(_l.reqPickContactOrMethod), findsOneWidget);
      expect(_l.reqPickContactOrMethod, 'Choose a contact or method');
      expect(h.session.issuedRequests, isEmpty);
      // The picker opened by itself: choosing Alice there sends it.
      await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Alice')));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(KitButton).last);
      await tester.pumpAndSettle();
      expect(h.session.issuedRequests, hasLength(1));
    });

    testWidgets('stops the message at 256 bytes and counts them', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester, const InvoiceRequestScreen(), tall: true);
      await tester.tap(find.text(_l.phonePayId));
      await tester.pumpAndSettle();
      // Three bytes each: 90 of them would be 270.
      await tester.enterText(find.byKey(requestMessageKey), '€' * 85);
      await tester.pump();
      expect(find.text(_l.sendMessageCounter(255, 256)), findsOneWidget);
      await tester.enterText(find.byKey(requestMessageKey), '€' * 90);
      await tester.pump();
      final field = tester.widget<TextField>(find.byKey(requestMessageKey));
      expect(field.controller!.text, '€' * 85, reason: 'refused, not cut');
    });

    testWidgets('requests from the paired contact, says so, and opens the request in the list', (
      tester,
    ) async {
      final h = _Harness()..pairPayer();
      await h.pump(tester, const InvoiceRequestScreen(), tall: true);
      await h.request(tester, message: 'Dinner on Friday');
      expect(h.session.issuedRequests.single, (
        amount: epic(2.5),
        to: _payer,
        message: 'Dinner on Friday',
      ));
      expect(_notice(tester), _l.reqSent('Alice'));
      expect(_noticeLevel(tester), NoticeLevel.success);
      expect(find.text(_l.invoicesTitle), findsOneWidget);
      final segments = tester.widget<SegmentedButton<InvoicesSegment>>(
        find.byKey(invoicesSegmentsKey),
      );
      expect(segments.selected, {InvoicesSegment.sent});
      expect(find.text(epicText(_l, epic(2.5))), findsOneWidget);
      // Nothing leaves the wallet, so no PIN.
      expect(find.text(_l.paymentApproveTitle), findsNothing);
      expect(h.session.invoicePayments, 0);
    });

    testWidgets("one the contact's mailbox has not taken is not said to be sent", (tester) async {
      final h = _Harness()..pairPayer();
      h.session.onIssued = (r) => h.deliver(r, TxDelivery.waiting);
      await h.pump(tester, const InvoiceRequestScreen(), tall: true);
      await h.request(tester);
      expect(h.session.issuedRequests, hasLength(1));
      expect(_notice(tester), _l.deskInvIssuerNotSentText('Alice'));
      expect(_noticeLevel(tester), NoticeLevel.info);
    });

    testWidgets('names the payer and the amount on the Ask button once it is complete', (
      tester,
    ) async {
      final h = _Harness()..pairPayer();
      await h.pump(tester, const InvoiceRequestScreen(), tall: true);
      await h.pick(tester);
      await h.type(tester, '2.5');
      expect(find.text(_l.phoneRecvFromName('Alice')), findsOneWidget);
      expect(find.text(_l.phoneRecvAskFor(epicExact(_l, epic(2.5)))), findsOneWidget);
    });

    testWidgets('a request the relay did not take stays on the form', (
      tester,
    ) async {
      final h = _Harness()..pairPayer();
      h.session.issueError = const WalletError(
        kind: WalletErrorKind.transportFailed,
        message: 'relay closed the socket',
      );
      await h.pump(tester, const InvoiceRequestScreen(), tall: true);
      await h.request(tester);
      expect(_noticeLevel(tester), NoticeLevel.error);
      expect(find.byType(InvoiceRequestScreen), findsOneWidget);
      expect(h.session.issuedRequests, isEmpty);
    });
  });

  group('list', () {
    testWidgets('shows each state of a sent request', (tester) async {
      final h = _Harness();
      final waiting = await h.issue(amount: 1);
      final paid = await h.issue(amount: 2);
      final declined = await h.issue(amount: 3);
      final withdrawn = await h.issue(amount: 4);
      final expired = await h.issue(amount: 5);
      await h.session.payIssued(paid.slateId);
      await h.session.declineIssued(declined.slateId);
      await h.session.withdrawInvoice(slateId: withdrawn.slateId);
      await h.session.expireIssued(expired.slateId);
      await h.pump(tester, const InvoicesScreen(), tall: true);
      // Nothing to pay, so it opens on Sent, with the counts on the segments.
      expect(
        find.bySemanticsLabel(
          _l.invoicesSegmentCount(_l.invoicesToPaySection, 0),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          _l.invoicesSegmentCount(_l.invoicesSegmentSent, 5),
        ),
        findsOneWidget,
      );
      expect(find.text(_l.invoicesSentEmpty), findsNothing);
      expect(find.text(shortAddress(_payer)), findsNWidgets(5));
      for (final (amount, state) in [
        (1, '${_l.txStatusWaitingPayer}\u00a0· ${_l.invoiceTimeLeftHours(24, 0)}'),
        (2, _l.issuedPaid),
        (3, _l.issuedDeclined),
        (4, _l.issuedWithdrawn),
        (5, _l.issuedExpired),
      ]) {
        final tile = find.ancestor(
          of: find.text(epicText(_l, epic(amount))),
          matching: find.byType(InkWell),
        );
        expect(
          find.descendant(of: tile, matching: _rich(state)),
          findsOneWidget,
          reason: '$amount EPIC',
        );
      }
      // Only the waiting one can be withdrawn.
      expect(find.text(_l.issuedWithdraw), findsOneWidget);
      expect(waiting.withdrawable, isTrue);
    });

    for (final (delivery, word) in [
      (TxDelivery.waiting, _l.txDeliveryWaiting),
      (TxDelivery.uncertain, _l.deskTxSendUnconfirmed),
      (TxDelivery.failed, _l.txStatusNotDelivered),
    ]) {
      testWidgets('a request the mailbox has not taken does not wait for the payer (${delivery.name})', (tester) async {
        final h = _Harness();
        final request = await h.issue();
        h.deliver(request, delivery);
        await h.pump(tester, const InvoicesScreen(), tall: true);
        expect(find.textContaining(word, findRichText: true), findsOneWidget);
        expect(find.textContaining(_l.txStatusWaitingPayer, findRichText: true), findsNothing);
      });
    }

    testWidgets('a paid request brought back by a backup, not found on the chain, does not say Paid', (tester) async {
      final h = _Harness();
      h.session.transactionsValue = [
        fakeTx(slateId: 'old', source: TxSource.imported, status: TxStatus.confirmed, blockHeight: BigInt.from(100), amountCredited: epic(2), counterparty: _payer, flow: TxFlow.invoice),
      ];
      await h.pump(tester, const InvoicesScreen(), tall: true);
      expect(_rich(_l.issuedPaid), findsNothing);
      expect(_rich(_l.stateUnchecked), findsOneWidget);
    });

    for (final posting in [false, true]) {
      testWidgets('a paid request whose payment is not on the network does not say Paid (posting: $posting)', (tester) async {
        final h = _Harness();
        final request = await h.issue();
        await h.session.payIssued(request.slateId, posted: posting, posting: posting);
        await h.pump(tester, const InvoicesScreen(), tall: true);
        expect(_rich(posting ? _l.postFinishedPosting : _l.txStatusNotPosted), findsOneWidget);
        expect(_rich(_l.issuedPaid), findsNothing);
      });
    }

    for (final posting in [false, true]) {
      testWidgets('an open list never says Paid before the payment is posted (posting: $posting)', (tester) async {
        final h = _Harness();
        final request = await h.issue();
        await h.pump(tester, const HomeScreen());
        unawaited(
          tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => const InvoicesScreen())),
        );
        await tester.pumpAndSettle();
        final unposted = posting ? _l.postFinishedPosting : _l.txStatusNotPosted;
        Finder row(String text) => find.descendant(of: find.byType(InvoicesScreen), matching: _rich(text), skipOffstage: false);
        final gate = h.session.nodeGate = Completer<void>();
        await h.session.payIssued(request.slateId, posted: false, posting: posting);
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          expect(row(_l.issuedPaid), findsNothing, reason: 'the node has not answered, step $i');
        }
        expect(row(unposted), findsOneWidget);
        // Read once for each new list home shows, and not while home only loads.
        final reads = h.session.listReads;
        var shown = 0;
        h.container(tester).listen(homeProvider.select((home) => home.value?.transactions), (_, _) => shown++);
        await tester.pump(const Duration(seconds: 3));
        expect(shown, 0);
        expect(h.session.listReads, reads);

        gate.complete();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(row(_l.issuedPaid), findsNothing);
        expect(row(unposted), findsOneWidget);
        expect(shown, isPositive);
        expect(h.session.listReads, reads + shown);

        // The payment is posted, and home reads its list again.
        final txs = h.session.transactionsValue;
        final i = txs.indexWhere((t) => t.slateId == request.slateId);
        txs[i] = fakeTx(
          id: txs[i].id,
          slateId: request.slateId,
          kind: TxKind.received,
          status: TxStatus.awaitingConfirmation,
          createdAtUnix: txs[i].createdAtUnix,
          amountCredited: txs[i].amountCredited,
          counterparty: txs[i].counterparty,
          flow: TxFlow.invoice,
        );
        await h.container(tester).read(homeProvider.notifier).relist();
        await tester.pump(const Duration(seconds: 1));
        expect(row(unposted), findsNothing);
        expect(row(_l.issuedPaid), findsOneWidget);
        expect(h.session.listReads, reads + shown);
      });
    }

    testWidgets('a paid request whose payment ended says Cancelled, and Paid once it is mined', (tester) async {
      final h = _Harness();
      final request = await h.issue();
      await h.pump(tester, const HomeScreen());
      unawaited(
        tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => const InvoicesScreen())),
      );
      await tester.pumpAndSettle();
      Finder row(String text) => find.descendant(of: find.byType(InvoicesScreen), matching: _rich(text), skipOffstage: false);
      await h.session.payIssued(request.slateId, posted: false);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(row(_l.txStatusNotPosted), findsOneWidget);

      Future<void> become(TxKind kind, TxStatus status) async {
        final txs = h.session.transactionsValue;
        final i = txs.indexWhere((t) => t.slateId == request.slateId);
        txs[i] = fakeTx(
          id: txs[i].id,
          slateId: request.slateId,
          kind: kind,
          status: status,
          createdAtUnix: txs[i].createdAtUnix,
          amountCredited: txs[i].amountCredited,
          counterparty: txs[i].counterparty,
          flow: TxFlow.invoice,
        );
        await h.container(tester).read(homeProvider.notifier).relist();
        await tester.pump(const Duration(seconds: 1));
      }

      await become(TxKind.receivedCancelled, TxStatus.cancelled);
      expect(row(_l.issuedPaid), findsNothing);
      expect(row(_l.txStatusCancelled), findsOneWidget);

      await become(TxKind.received, TxStatus.confirmed);
      expect(row(_l.txStatusCancelled), findsNothing);
      expect(row(_l.issuedPaid), findsOneWidget);
    });

    testWidgets('counts the time left down', (tester) async {
      final h = _Harness();
      await h.issue();
      await h.pump(tester, const InvoicesScreen());
      expect(_rich(_l.invoiceTimeLeftHours(24, 0)), findsOneWidget);
      h.now = h.now.add(const Duration(hours: 23, minutes: 30));
      await tester.pump(const Duration(seconds: 30));
      expect(_rich(_l.invoiceTimeLeftMinutes(30)), findsOneWidget);
    });

    testWidgets('withdraw asks first, then withdraws', (tester) async {
      final h = _Harness();
      final request = await h.issue();
      // Home listens for the request's events; the list opens over it.
      await h.pump(tester, const HomeScreen());
      unawaited(
        tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => const InvoicesScreen())),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l.issuedWithdraw));
      await tester.pumpAndSettle();
      expect(find.text(_l.issuedWithdrawTitle), findsOneWidget);
      expect(
        find.text(_l.issuedWithdrawBody(shortAddress(_payer))),
        findsOneWidget,
      );
      await tester.tap(find.text(_l.issuedWithdrawKeep));
      await tester.pumpAndSettle();
      expect(h.session.cancelledTxIds, isEmpty);
      await tester.tap(find.text(_l.issuedWithdraw));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(DangerButton, _l.issuedWithdraw).last);
      // The toast leaves by itself: read it before the screen settles.
      for (var i = 0; i < 40 && _notice(tester) == null; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(_notice(tester), _l.issuerNoticeWithdrawn);
      expect(_noticeLevel(tester), NoticeLevel.warning);
      await tester.pumpAndSettle();
      expect(h.session.cancelledTxIds, [request.txId]);
      expect(_rich(_l.issuedWithdrawn), findsOneWidget);
      expect(find.text(_l.issuedWithdraw), findsNothing);
    });

    testWidgets('a withdraw that works shows no error, though the row that asked is gone by then', (tester) async {
      final h = _Harness();
      final request = await h.issue();
      await h.pump(tester, const HomeScreen());
      // The button lives only while the request waits: the reload that follows the cancel
      // takes it (and its `ref`) away before the withdraw returns.
      unawaited(
        tester.state<NavigatorState>(find.byType(Navigator).first).push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              body: Consumer(
                builder: (context, ref, _) {
                  final waiting = (ref.watch(issuedInvoicesProvider).value ?? const <IssuedInvoice>[])
                      .any((i) => i.state == IssuedInvoiceState.waiting);
                  return waiting ? _WithdrawHost(request) : const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final levels = <NoticeLevel>[];
      final sub = h.container(tester).listen<Notice?>(noticeProvider.select((b) => b.latest), (_, n) {
        if (n != null) levels.add(n.level);
      });
      addTearDown(sub.close);
      await tester.tap(find.text(_l.issuedWithdraw));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(DangerButton, _l.issuedWithdraw).last);
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(h.session.cancelledTxIds, [request.txId]);
      expect(find.text(_l.issuedWithdraw), findsNothing);
      expect(levels, isNot(contains(NoticeLevel.error)));
    });

    testWidgets('a withdraw that fails still shows an error', (tester) async {
      final h = _Harness();
      final request = await h.issue();
      // Settled by someone else first: the core refuses it.
      await h.session.withdrawInvoice(slateId: request.slateId);
      await h.pump(tester, Scaffold(body: _WithdrawHost(request)));
      final levels = <NoticeLevel>[];
      final sub = h.container(tester).listen<Notice?>(noticeProvider.select((b) => b.latest), (_, n) {
        if (n != null) levels.add(n.level);
      });
      addTearDown(sub.close);
      await tester.tap(find.text(_l.issuedWithdraw));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(DangerButton, _l.issuedWithdraw).last);
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(levels, contains(NoticeLevel.error));
    });

    testWidgets('opens a request in its details', (tester) async {
      final h = _Harness();
      await h.issue(message: 'Dinner on Friday');
      await h.pump(tester, const InvoicesScreen());
      await tester.tap(find.text(shortAddress(_payer)));
      await tester.pumpAndSettle();
      expect(find.text(_l.issuedDetailsSection), findsOneWidget);
    });
  });

  group('details', () {
    /// The facts of a payment sit in its More sheet; this opens it, reads one row, closes it.
    Future<void> expectInMore(WidgetTester tester, String text) async {
      final more = find.byKey(txDetailsMoreKey);
      await tester.ensureVisible(more);
      await tester.pumpAndSettle();
      await tester.tap(more);
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      await tester.tap(find.text(_l.commonDone));
      await tester.pumpAndSettle();
    }

    Future<void> details(
      WidgetTester tester,
      _Harness h,
      IssuedInvoice request,
    ) => h.pump(
      tester,
      TxDetailsScreen(txKey: 's:${request.slateId}'),
      tall: true,
    );

    testWidgets(
      'a waiting request shows the payer, message, time and Withdraw',
      (tester) async {
        final h = _Harness();
        final request = await h.issue(message: 'Dinner on Friday');
        await details(tester, h, request);
        expect(find.text(_l.issuedDetailsSection), findsOneWidget);
        // The hero line names the payer; the More sheet has the "Requested from" row.
        expect(find.textContaining(shortAddress(_payer)), findsWidgets);
        await expectInMore(tester, _l.txDetailsRequestedFrom);
        expect(find.textContaining('Dinner on Friday'), findsOneWidget);
        expect(
          find.text(
            '${_l.issuedDetailsWaiting} · ${_l.invoiceTimeLeftHours(24, 0)}',
          ),
          findsOneWidget,
        );
        // Withdraw replaces the plain cancel, which would not keep the state.
        expect(find.text(_l.txDetailsCancelPayment), findsNothing);
        await tester.tap(find.text(_l.issuedWithdraw));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(DangerButton, _l.issuedWithdraw).last);
        await tester.pumpAndSettle();
        expect(h.session.cancelledTxIds, [request.txId]);
        expect(find.text(_l.issuedDetailsWithdrawn), findsOneWidget);
        expect(find.text(_l.issuedWithdraw), findsNothing);
      },
    );

    testWidgets('withdrawing from the details shows no error notice', (tester) async {
      final h = _Harness();
      final request = await h.issue(message: 'Dinner on Friday');
      await details(tester, h, request);
      final levels = <NoticeLevel>[];
      final sub = h.container(tester).listen<Notice?>(noticeProvider.select((b) => b.latest), (_, n) {
        if (n != null) levels.add(n.level);
      });
      addTearDown(sub.close);
      await tester.tap(find.text(_l.issuedWithdraw));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(DangerButton, _l.issuedWithdraw).last);
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(h.session.cancelledTxIds, [request.txId]);
      expect(find.text(_l.issuedDetailsWithdrawn), findsOneWidget);
      expect(levels, isNot(contains(NoticeLevel.error)));
    });

    for (final (name, settle, text) in [
      (
        'paid',
        (FakeWalletSession s, String id) => s.payIssued(id),
        _l.phoneProgNetwork,
      ),
      (
        'declined',
        (FakeWalletSession s, String id) => s.declineIssued(id),
        _l.issuedDetailsDeclined,
      ),
      (
        'expired',
        (FakeWalletSession s, String id) => s.expireIssued(id),
        _l.issuedDetailsExpired,
      ),
    ]) {
      testWidgets('a $name request says so and cannot be withdrawn', (
        tester,
      ) async {
        final h = _Harness();
        final request = await h.issue();
        await settle(h.session, request.slateId);
        await details(tester, h, request);
        expect(find.text(text), findsOneWidget);
        expect(find.text(_l.issuedWithdraw), findsNothing);
      });
    }

    testWidgets('a waiting request reads as a request, not a receive', (
      tester,
    ) async {
      final h = _Harness();
      final request = await h.issue();
      await details(tester, h, request);
      // Status card and timeline: requested, then waiting for the payer.
      expect(find.text(_l.txStepRequested), findsOneWidget);
      expect(find.text(_l.txStepPaid), findsOneWidget);
      expect(
        tester.any(find.text(_l.phoneProgPayerPending)) || tester.any(find.textContaining(_l.phoneProgPayerPendingNamed('').trim())),
        isTrue,
        reason: 'the current step says it waits for the payer',
      );
      await expectInMore(tester, _l.txDetailsRequestedFrom);
      for (final receive in [
        _l.txStepArrived,
        _l.txStatusWaitingSender,
        _l.txDetailsWaitingSender,
        _l.txDetailsReceivedFrom,
      ]) {
        expect(find.text(receive), findsNothing, reason: receive);
      }
    });

    testWidgets('a request the mailbox has not taken says so in its details', (tester) async {
      final h = _Harness();
      final request = await h.issue();
      h.deliver(request, TxDelivery.waiting);
      await details(tester, h, request);
      expect(find.textContaining(_l.txDeliveryWaiting), findsWidgets);
      expect(find.textContaining(_l.issuedDetailsWaiting), findsNothing);
    });

    testWidgets('a request the mailbox has not taken has no done step and does not wait for the payer', (tester) async {
      final h = _Harness();
      final request = await h.issue();
      h.deliver(request, TxDelivery.waiting);
      await details(tester, h, request);
      final steps = tester.widget<KitSteps>(find.byType(KitSteps)).steps;
      expect(steps.first.state, KitStepState.now);
      expect(steps.first.title, _l.txDeliveryWaiting);
      await h.pump(tester, Scaffold(body: TxTile(tx: h.session.transactionsValue.single)));
      expect(find.textContaining(_l.txDeliveryWaiting), findsOneWidget);
      expect(find.textContaining(_l.txStatusWaitingPayer), findsNothing);
    });

    testWidgets('a paid request brought back by a backup is not received in its details or its row', (tester) async {
      final h = _Harness();
      final tx = fakeTx(slateId: 'old', source: TxSource.imported, status: TxStatus.confirmed, blockHeight: BigInt.from(100), amountCredited: epic(2), counterparty: _payer, flow: TxFlow.invoice);
      h.session.transactionsValue = [tx];
      await h.pump(tester, const TxDetailsScreen(txKey: 's:old'), tall: true);
      expect(find.text(_l.txStatusReceived), findsNothing);
      expect(find.text(_l.deskTxNowBackup), findsOneWidget);
      await h.pump(tester, Scaffold(body: TxTile(tx: tx)));
      expect(find.textContaining(_l.txStatusReceived), findsNothing);
      expect(find.textContaining(_l.txStatusFromBackup), findsWidgets);
      expect(tester.getSemantics(find.byKey(ValueKey('tx-${tx.key}'))).label, startsWith(_l.txSpokenReceivingFrom(epicText(_l, epic(2)), shortAddress(_payer, ownServer: 'epicbox.epiccash.com'))));
    });

    testWidgets('a paid request steps on to confirming', (tester) async {
      final h = _Harness();
      final request = await h.issue();
      await h.session.payIssued(request.slateId);
      await details(tester, h, request);
      expect(find.text(_l.txStepRequested), findsOneWidget);
      expect(find.text(_l.txStepPaid), findsOneWidget);
      expect(find.text(_l.txStatusWaitingPayer), findsNothing);
      expect(find.text(_l.txStepArrived), findsNothing);
      await expectInMore(tester, _l.txDetailsRequestedFrom);
    });

    testWidgets('an ended request says nothing arrived', (tester) async {
      final h = _Harness();
      final request = await h.issue();
      await h.session.declineIssued(request.slateId);
      await details(tester, h, request);
      expect(find.text(_l.txDetailsRequestEnded), findsOneWidget);
      expect(find.text(_l.txDetailsCancelledIncoming), findsNothing);
    });

    testWidgets('its row in a list waits for the payer', (tester) async {
      final h = _Harness();
      final request = await h.issue();
      final tx = h.session.transactionsValue.single;
      await h.pump(tester, Scaffold(body: TxTile(tx: tx)));
      expect(find.textContaining(_l.txStatusWaitingPayer), findsOneWidget);
      expect(find.textContaining(_l.txStatusWaitingSender), findsNothing);
      expect(
        tester.getSemantics(find.byKey(ValueKey('tx-${tx.key}'))).label,
        startsWith(
          _l.txSpokenRequestingFrom(
            epicText(_l, request.amount),
            shortAddress(_payer, ownServer: 'epicbox.epiccash.com'),
          ),
        ),
      );
    });

    testWidgets('a waiting request counts its time left down', (tester) async {
      final h = _Harness();
      final request = await h.issue();
      await details(tester, h, request);
      h.now = h.now.add(const Duration(hours: 23, minutes: 30));
      await tester.pump(const Duration(seconds: 30));
      expect(
        find.text(
          '${_l.issuedDetailsWaiting} · ${_l.invoiceTimeLeftMinutes(30)}',
        ),
        findsOneWidget,
      );
    });

    testWidgets('follows a state change while open', (tester) async {
      final h = _Harness();
      final request = await h.issue();
      await details(tester, h, request);
      expect(find.text(_l.issuedWithdraw), findsOneWidget);
      await h.session.payIssued(request.slateId);
      await tester.pumpAndSettle();
      expect(find.textContaining(_l.issuedDetailsWaiting), findsNothing);
      expect(find.text(_l.issuedWithdraw), findsNothing);
    });

    testWidgets('a transaction that is no request has no request block', (
      tester,
    ) async {
      final h = _Harness();
      h.session.transactionsValue = [
        fakeTx(
          id: 1,
          slateId: 'plain',
          kind: TxKind.received,
          status: TxStatus.awaitingConfirmation,
          createdAtUnix: 1790000000,
          amountCredited: epic(1),
          cancellable: true,
        ),
      ];
      await h.pump(tester, const TxDetailsScreen(txKey: 's:plain'), tall: true);
      expect(find.text(_l.issuedDetailsSection), findsNothing);
      expect(find.text(_l.txDetailsCancelPayment), findsOneWidget);
    });
  });

  group('notices', () {
    Future<(_Harness, IssuedInvoice)> onHome(WidgetTester tester) async {
      final h = _Harness();
      final request = await h.issue();
      await h.pump(tester, const HomeScreen());
      h.container(tester).read(noticeProvider.notifier).clear();
      await tester.pumpAndSettle();
      return (h, request);
    }

    testWidgets('paid is info with View: finalized here, not yet confirmed', (tester) async {
      final (h, request) = await onHome(tester);
      await h.session.payIssued(request.slateId);
      await tester.pumpAndSettle();
      // The arrival sheet is over Home; the notice waits under it.
      expect(find.byType(ReceiveArrivalSheet), findsOneWidget);
      await tester.tap(find.text(_l.commonClose));
      await tester.pumpAndSettle();
      expect(_notice(tester), _l.issuerNoticePaid);
      // A reported event is never shown as success (wallet_notice.dart).
      expect(_noticeLevel(tester), NoticeLevel.info);
      await tester.tap(
        find.descendant(
          of: find.byKey(noticeKey),
          matching: find.text(_l.homeNoticeView),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(_l.phoneProgNetwork), findsOneWidget);
    });

    testWidgets('paid but not on the network says so and leads to Post again', (tester) async {
      final (h, request) = await onHome(tester);
      await h.session.payIssued(request.slateId, posted: false);
      await tester.pumpAndSettle();
      if (find.byType(ReceiveArrivalSheet).evaluate().isNotEmpty) {
        await tester.tap(find.text(_l.commonClose));
        await tester.pumpAndSettle();
      }
      expect(_notice(tester), _l.issuerNoticeNotPosted);
      await tester.tap(find.descendant(of: find.byKey(noticeKey), matching: find.text(_l.homeNoticeView)));
      await tester.pumpAndSettle();
      expect(find.text(_l.txDetailsBroadcastAgain), findsOneWidget);
    });

    testWidgets('invoices paid in one run: the one not on the network is not counted as paid', (tester) async {
      final (h, first) = await onHome(tester);
      final second = await h.issue(amount: 1);
      final third = await h.issue(amount: 3);
      final digests = <NoticeDigest>[];
      final sub = h.session.checks.notices.digests.listen(digests.add);
      addTearDown(sub.cancel);
      await h.session.checks.notices.during(() async {
        await h.session.payIssued(first.slateId);
        await h.session.payIssued(second.slateId);
        await h.session.payIssued(third.slateId, posted: false);
      });
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(digests.single.counts[HeldKind.paid], 2);
      expect(_notice(tester), _l.issuerNoticeNotPosted);
    });

    testWidgets('invoices paid in one run: one whose payment was cancelled is not counted as paid', (tester) async {
      final (h, first) = await onHome(tester);
      final second = await h.issue(amount: 1);
      final third = await h.issue(amount: 3);
      final digests = <NoticeDigest>[];
      final sub = h.session.checks.notices.digests.listen(digests.add);
      addTearDown(sub.cancel);
      await h.session.checks.notices.during(() async {
        await h.session.payIssued(first.slateId);
        await h.session.payIssued(second.slateId);
        await h.session.payIssued(third.slateId, posted: false);
        final txs = h.session.transactionsValue;
        final at = txs.indexWhere((t) => t.slateId == third.slateId);
        txs[at] = fakeTx(id: txs[at].id, slateId: third.slateId, status: TxStatus.cancelled, amountCredited: epic(3), flow: TxFlow.invoice);
      });
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(digests.single.counts[HeldKind.paid], 2);
      expect(h.container(tester).read(noticeProvider).all.map((n) => n.text), isNot(contains(_l.issuerNoticeNotPosted)));
    });

    testWidgets('two invoices not on the network in one run are two notices', (tester) async {
      final (h, first) = await onHome(tester);
      final second = await h.issue(amount: 1);
      await h.session.checks.notices.during(() async {
        await h.session.payIssued(first.slateId, posted: false);
        await h.session.payIssued(second.slateId, posted: false);
      });
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(h.container(tester).read(noticeProvider).all.where((n) => !n.passing && n.text == _l.issuerNoticeNotPosted), hasLength(2));
    });

    // The core says "paid" of a payment it finished and has not posted, as while the node syncs.
    testWidgets('paid and not known to be posted yet does not say paid', (tester) async {
      final (h, request) = await onHome(tester);
      await h.session.payIssued(request.slateId, posting: true);
      await tester.pumpAndSettle();
      if (find.byType(ReceiveArrivalSheet).evaluate().isNotEmpty) {
        await tester.tap(find.text(_l.commonClose));
        await tester.pumpAndSettle();
      }
      expect(_notice(tester), _l.issuerNoticeNotPosted);
    });

    testWidgets('paid with a payment that cannot be read does not say paid', (tester) async {
      final (h, request) = await onHome(tester);
      h.session.readError = const WalletError(kind: WalletErrorKind.walletBusy, message: 'not read');
      await h.session.payIssued(request.slateId);
      await tester.pumpAndSettle();
      if (find.byType(ReceiveArrivalSheet).evaluate().isNotEmpty) {
        await tester.tap(find.text(_l.commonClose));
        await tester.pumpAndSettle();
      }
      expect(_notice(tester), _l.issuerNoticeNotPosted);
    });

    testWidgets('declined is a warning', (tester) async {
      final (h, request) = await onHome(tester);
      await h.session.declineIssued(request.slateId);
      await tester.pumpAndSettle();
      expect(_notice(tester), _l.issuerNoticeDeclined);
      expect(_noticeLevel(tester), NoticeLevel.warning);
    });

    testWidgets('expired is information', (tester) async {
      final (h, request) = await onHome(tester);
      await h.session.expireIssued(request.slateId);
      await tester.pumpAndSettle();
      expect(_notice(tester), _l.issuerNoticeExpired);
      expect(_noticeLevel(tester), NoticeLevel.info);
    });
  });
}
