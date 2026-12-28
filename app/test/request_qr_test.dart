// SPDX-License-Identifier: Apache-2.0
// A payment request shown as a QR (Direct · QR Payment), against the fakes: whoever asks makes
// it from Receive (Invoices on), shows it, scans the payer's answer and gets a
// receipt; the payer scans it with no switch on, approves behind the PIN and shows the answer
// back at once. A request that expired or does not fit this network pays nothing.

import 'package:epic_wallet/src/epic1.dart' show FakeEpic1;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/qr_slate.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/in_person/in_person_screens.dart' show inPersonCheckKey;
import 'package:epic_wallet/src/ui/invoice_request_screen.dart';
import 'package:epic_wallet/src/ui/invoice_review_screen.dart';
import 'package:epic_wallet/src/ui/kit/kit_button.dart';
import 'package:epic_wallet/src/ui/kit/kit_keypad.dart';
import 'package:epic_wallet/src/ui/qr_camera.dart';
import 'package:epic_wallet/src/ui/qr_scan_screen.dart' show qrCompleteFor, qrPostedFor;
import 'package:epic_wallet/src/ui/qr_show_screen.dart';
import 'package:epic_wallet/src/ui/receive_code.dart' show requestQrCardKey;
import 'package:epic_wallet/src/ui/request_qr_screen.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart';
import 'package:epic_wallet/src/ui/slate_file_screen.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/send_pin.dart';
import 'support/amounts.dart';
import 'support/tips.dart';

final AppLocalizations _l = lookupAppLocalizations(const Locale('en'));

class _NoPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
}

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

/// A request (I1) a shop made, as its code reads once scanned.
const String _requestJson = '{"id":"req-qr-1","sta":"I1"}';

/// Like LEPIC, tells no one when a request's answer is finished: the request reads paid when
/// it is next read.
class _QuietIssuerSession extends FakeWalletSession {
  _QuietIssuerSession({super.summary});

  @override
  Stream<IssuerEvent> issuerEvents() => const Stream.empty();
}

class _Harness {
  _Harness({bool quietIssuer = false})
    : session = quietIssuer ? _QuietIssuerSession(summary: _summary) : FakeWalletSession(summary: _summary) {
    allowPinCheck(session, service);
  }

  static final _summary = WalletSummary(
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
  final FakeWalletSession session;
  late final service = FakeWalletService(session: session);
  /// The camera the scan screen opened last; a scan opened after one closed gets a new one.
  FakeQrCamera camera = FakeQrCamera();
  final store = sendPinStore()..values['app.payment_prefs'] = '|epicbox';

  /// Makes [_requestJson] a request for [amount] with the shop's [message].
  void knowRequest({num amount = 12.5, String message = 'Table 4, two coffees'}) {
    service.slateInfos[_requestJson] = SlateInfo(
      slateId: 'req-qr-1',
      amount: epic(amount),
      fee: BigInt.zero,
      stage: SlateStage.request,
      messages: [SlateMessage(role: SlateRole.receiver, text: message)],
    );
  }

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1080, 3300);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          walletServiceProvider.overrideWithValue(service),
          secretStoreProvider.overrideWithValue(store),
          slateFilesProvider.overrideWithValue(FakeSlateFiles()),
          qrScannerProvider.overrideWithValue(FakeQrScanner(supported: true)),
          qrCameraFactoryProvider.overrideWithValue(() => camera.disposed ? camera = FakeQrCamera() : camera),
          phonePaymentsProvider.overrideWithValue(true),
          priceSourceProvider.overrideWithValue(_NoPrice()),
          sessionProvider.overrideWith(() => _Open(session)),
          walletConfigProvider.overrideWith(_Mainnet.new),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) =>
              MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!),
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });
  }

  /// Show QR, then the 3 · 2 · 1 count.
  Future<void> showCode(WidgetTester tester) async {
    await tester.tap(find.byKey(qrShowButtonKey));
    for (var i = 0; i < qrCountdownSeconds + 1; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  /// The scan screen opening and its camera starting.
  Future<void> cameraUp(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// The read code's check, Posting… and Posted, then the screens closing.
  Future<void> finished(WidgetTester tester) async {
    await tester.pump(qrCompleteFor);
    await tester.pump();
    await tester.pump(qrPostedFor);
    await tester.pumpAndSettle();
  }

  /// Feeds every part of [json] to the camera.
  Future<void> scan(WidgetTester tester, String json) async {
    for (final text in await service.encodeQrSlate(json: json, maxFragmentLen: qrFragmentLen)) {
      camera.emit(text);
      await tester.pump();
      await tester.pump();
    }
  }
}

/// The phone's Home with one button that opens the request flow, as Receive's QR card does.
class _Entry extends ConsumerWidget {
  const _Entry();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: Center(
      child: FilledButton(onPressed: () => openQrRequest(context), child: const Text('entry')),
    ),
  );
}

/// Types [amount] on the Ask page's keypad.
Future<void> _type(WidgetTester tester, String amount) async {
  for (final c in amount.split('')) {
    await tester.tap(find.descendant(of: find.byType(KitKeypad), matching: find.text(c)));
    await tester.pump();
  }
}

/// Writes [message] in the note sheet and closes it.
Future<void> _note(WidgetTester tester, String message) async {
  await tester.tap(find.text(_l.phonePayId));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(requestMessageKey), message);
  await tester.tap(find.text(_l.commonDone));
  await tester.pumpAndSettle();
}

void main() {
  group('whoever asks', () {
    testWidgets('the entry opens the form that shows the request as a QR', (tester) async {
      final h = _Harness();
      await h.pump(tester, const _Entry());
      await tester.tap(find.text('entry'));
      await tester.pumpAndSettle();
      expect(find.byType(InvoiceRequestScreen), findsOneWidget);
      expect(find.descendant(of: find.byKey(requestPayerKey), matching: find.text(_l.phoneRecvFromAnyone)), findsOneWidget);
      expect(find.byKey(requestShowQrKey), findsOneWidget);
      expect(find.byKey(requestSaveFileKey), findsNothing);
    });

    testWidgets('makes the request, shows its code, finishes on the payer\'s answer and shows the receipt', (tester) async {
      final h = _Harness();
      await h.pump(tester, const InvoiceRequestScreen(asQr: true));
      await _type(tester, '12.5');
      await _note(tester, 'Table 4');
      expect(find.text(_l.phoneRecvAskFor(epicExact(_l, epic(12.5)))), findsOneWidget);
      await tester.tap(find.byKey(requestShowQrKey));
      await tester.pumpAndSettle();

      // Gap-1: the code stands on the page, never hidden, with Waiting to be paid; no code
      // screen opens on top.
      expect(find.byType(QrShowScreen), findsNothing);
      expect(find.byKey(requestQrCardKey), findsOneWidget);
      expect(find.text(_l.phoneRecvWaitingPaid), findsOneWidget);
      final request = tester.widget<RequestQrScreen>(find.byType(RequestQrScreen));
      expect(request.amount, epic(12.5));
      expect(h.session.issuedRequests.single.message, 'Table 4');

      // The payer pays it (another wallet; the same fake core here) and shows the answer.
      final paid = await h.session.payRequestFile(slateJson: request.slate.json, amount: epic(12.5));
      await tester.tap(find.byKey(requestQrScanKey));
      await h.cameraUp(tester);
      // Whoever scans the payer's answer is the one paid.
      expect(find.text(_l.phoneQrTitleReceive), findsOneWidget);
      expect(find.text(_l.phoneQrTitlePay), findsNothing);
      // Step 1 of the strip is this phone's invoice code, not a payment code.
      expect(find.text('1 · ${_l.phoneStepRequestShow}'), findsOneWidget);
      expect(find.text('1 · ${_l.phoneStepPayShow}'), findsNothing);
      expect(h.session.invoiceHistory.requestShared(request.slate.slateId), RequestShared.qr);
      await h.scan(tester, paid.json);
      await h.finished(tester);

      expect(find.byType(QrShowScreen), findsNothing);
      expect(find.byKey(requestQrPaidKey), findsOneWidget);
      expect(find.text(_l.reqQrPaidHeadline(epicExact(_l, epic(12.5)))), findsOneWidget);
      expect(find.text('Table 4'), findsOneWidget);
      expect((await h.session.issuedInvoice(slateId: request.slate.slateId))!.state, IssuedInvoiceState.paid);

      // New request: the form again, for the next payer.
      await tester.tap(find.byKey(requestQrNewKey));
      await tester.pumpAndSettle();
      expect(find.byKey(requestShowQrKey), findsOneWidget);
      // The note stays for the next payer; the amount starts empty.
      expect(find.text('Table 4'), findsOneWidget);
      expect(tester.widget<KitButton>(find.byKey(requestShowQrKey)).onPressed, isNull);
    });

    // Audit report 16: the page kept "posted to the network" after the node dropped the payment.
    testWidgets('the receipt follows the payment: dropped by the node, it reads paid no more', (tester) async {
      final h = _Harness();
      await h.pump(tester, const InvoiceRequestScreen(asQr: true));
      await _type(tester, '12.5');
      await tester.tap(find.byKey(requestShowQrKey));
      await tester.pumpAndSettle();
      final id = tester.widget<RequestQrScreen>(find.byType(RequestQrScreen)).slate;
      final paid = await h.session.payRequestFile(slateJson: id.json, amount: epic(12.5));
      await tester.tap(find.byKey(requestQrScanKey));
      await h.cameraUp(tester);
      await h.scan(tester, paid.json);
      await h.finished(tester);
      expect(find.text(_l.reqQrPaidHeadline(epicExact(_l, epic(12.5)))), findsOneWidget);
      h.session.transactionsValue = [
        fakeTx(id: 9, slateId: id.slateId, kind: TxKind.received, flow: TxFlow.invoice, status: TxStatus.awaitingConfirmation, repostable: true, amountCredited: epic(12.5), nodePost: (attempts: 1, last: NodePostResult.refused, answer: NodePostAnswer.refused, reason: null, lastAtUnix: 1790000600, accepted: false)),
      ];
      final c = ProviderScope.containerOf(tester.element(find.byType(RequestQrScreen)));
      await c.read(homeProvider.notifier).relist();
      await tester.pumpAndSettle();
      expect(find.text(_l.reqQrPaidHeadline(epicExact(_l, epic(12.5)))), findsNothing);
      expect(find.text(_l.reqQrPaidTitle), findsNothing);
      expect(find.byType(NotPostedNotice), findsOneWidget);
      // Whoever is paid has nothing to pay again.
      expect(find.text(_l.txDetailsStuckBody), findsOneWidget);
    });

    testWidgets('an answer to another request is refused on the request screen; nothing is finished', (tester) async {
      final h = _Harness();
      final other = await h.session.pairing.requestFile(amount: epic(3));
      final otherAnswer = await h.session.payRequestFile(slateJson: other.json, amount: epic(3));
      await h.pump(tester, const InvoiceRequestScreen(asQr: true));
      await _type(tester, '5');
      await tester.tap(find.byKey(requestShowQrKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(requestQrScanKey));
      await h.cameraUp(tester);
      await h.scan(tester, otherAnswer.json);
      await h.finished(tester);
      expect(find.byKey(requestQrErrorKey), findsOneWidget);
      expect(find.text(_l.reqQrWrongReply), findsOneWidget);
      expect(h.session.finalizedSlates, isEmpty);
    });
  });

  group('the waiting request in Activity', () {
    // Report 2026-11-30 (26.11.8): the merchant's scan of the answer failed and was stopped;
    // the waiting request in Activity had no way to read the answer again.
    testWidgets('Scan answer reads the answer after a stopped scan, until the request is paid', (tester) async {
      final h = _Harness();
      final request = await h.session.pairing.requestFile(amount: epic(5), message: 'Order 17');
      final paid = await h.session.payRequestFile(slateJson: request.json, amount: epic(5));
      final tx = (await h.session.transactions(refresh: false)).firstWhere((t) => t.slateId == request.slateId);
      await h.pump(tester, Scaffold(body: ListView(children: [IssuedInvoiceBlock(tx: tx)])));
      expect(find.byKey(issuedScanAnswerKey), findsOneWidget);

      // The first scan is stopped before it reads anything: the request still waits.
      await tester.tap(find.byKey(issuedScanAnswerKey));
      await h.cameraUp(tester);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(h.session.finalizedSlates, isEmpty);
      expect(find.byKey(issuedScanAnswerKey), findsOneWidget);

      // Scan again: the answer finishes and posts the request.
      await tester.tap(find.byKey(issuedScanAnswerKey));
      await h.cameraUp(tester);
      await h.scan(tester, paid.json);
      await h.finished(tester);
      expect((await h.session.issuedInvoice(slateId: request.slateId))!.state, IssuedInvoiceState.paid);
      expect(find.byKey(issuedScanAnswerKey), findsNothing);
    });

    testWidgets('the block leaves once the answer is finished, though the wallet tells no one', (tester) async {
      final h = _Harness(quietIssuer: true);
      final request = await h.session.pairing.requestFile(amount: epic(5));
      final paid = await h.session.payRequestFile(slateJson: request.json, amount: epic(5));
      final tx = (await h.session.transactions(refresh: false)).firstWhere((t) => t.slateId == request.slateId);
      await h.pump(tester, Scaffold(body: ListView(children: [IssuedInvoiceBlock(tx: tx)])));
      await tester.tap(find.byKey(issuedScanAnswerKey));
      await h.cameraUp(tester);
      await h.scan(tester, paid.json);
      await h.finished(tester);
      expect(find.byKey(issuedScanAnswerKey), findsNothing);
      expect(find.textContaining(_l.issuedDetailsWaiting), findsNothing);
    });

    // A request for anyone reads as it went out: a code, a file, or either one when the app
    // did not record it (made before the record was kept, or on another device).
    for (final (shared, who, waiting) in [
      (RequestShared.qr, _l.reqToAnyoneCode, _l.reqCodeWaitingCard),
      (RequestShared.file, _l.reqToAnyone, _l.reqFileWaitingCard),
      (null, _l.reqToAnyoneQr, _l.reqAnyoneWaitingCard),
    ]) {
      testWidgets('a request shared as ${shared?.name ?? 'unrecorded'} reads as that', (tester) async {
        final h = _Harness();
        final request = await h.session.pairing.requestFile(amount: epic(5), shared: shared);
        final tx = (await h.session.transactions(refresh: false)).firstWhere((t) => t.slateId == request.slateId);
        await h.pump(tester, Scaffold(body: ListView(children: [IssuedInvoiceBlock(tx: tx)])));
        expect(find.text(who), findsOneWidget);
        expect(find.text(waiting), findsOneWidget);
        for (final other in {_l.reqToAnyoneCode, _l.reqToAnyone, _l.reqToAnyoneQr}.difference({who})) {
          expect(find.text(other), findsNothing);
        }
      });
    }

    // The app may have ended after the answer came: only the open code screen read it.
    group('made as an In Person code', () {
      Future<(_Harness, FakeEpic1, String)> page(WidgetTester tester, {required bool answered}) async {
        final h = _Harness();
        final epic1 = h.session.epic1Fake = FakeEpic1();
        final code = await epic1.inPersonRequest(amount: epic(5));
        if (answered) epic1.answerCode(code.slateId);
        final tx = fakeTx(
          id: code.txId,
          slateId: code.slateId,
          status: TxStatus.awaitingConfirmation,
          createdAtUnix: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          amountCredited: epic(5),
          cancellable: true,
          flow: TxFlow.invoice,
          epic1Via: Epic1Via.inPerson,
        );
        h.session.transactionsValue = [tx];
        await h.pump(tester, Scaffold(body: ListView(children: [IssuedInvoiceBlock(tx: tx)])));
        return (h, epic1, code.slateId);
      }

      testWidgets('its stored answer is offered for the check, and only Matches finishes it', (tester) async {
        final (_, epic1, _) = await page(tester, answered: true);
        expect(find.textContaining(_l.deskIpStepReceived), findsOneWidget);
        await tester.tap(find.byKey(issuedCheckCodeKey));
        await tester.pumpAndSettle();
        expect(find.byKey(inPersonCheckKey), findsOneWidget);
        expect(epic1.calls, isNot(contains('inPersonFinalize')));
        await tester.tap(find.text(_l.deskIpMatches));
        await tester.pump(const Duration(seconds: 1));
        expect(epic1.calls, contains('inPersonFinalize'));
        // The home screen's refresh after it.
        await tester.pump(const Duration(seconds: 1));
      });

      testWidgets('a second answer with the same check code came after the page read the first: Matches finishes nothing', (tester) async {
        final (_, epic1, slateId) = await page(tester, answered: true);
        epic1.answerCode(slateId);
        await tester.tap(find.byKey(issuedCheckCodeKey));
        await tester.pumpAndSettle();
        await tester.tap(find.text(_l.deskIpMatches));
        await tester.pump(const Duration(seconds: 1));
        expect(find.text(_l.deskE1SameCodeTwice), findsOneWidget);
        expect((await epic1.inPersonAnswers(slateId)).finalized, isNull);
        await tester.pump(const Duration(seconds: 1));
      });

      testWidgets('without an answer it says what it waits for, and offers the check once one comes', (tester) async {
        final (_, epic1, slateId) = await page(tester, answered: false);
        expect(find.textContaining(_l.deskInvIssuerWaitingInPerson), findsOneWidget);
        expect(find.textContaining(_l.issuedDetailsWaiting), findsNothing);
        expect(find.byKey(requestFileWaitingKey), findsNothing);
        expect(find.byKey(issuedCheckCodeKey), findsNothing);
        epic1.answerCode(slateId);
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(find.byKey(issuedCheckCodeKey), findsOneWidget);
        expect(epic1.calls, isNot(contains('inPersonFinalize')));
      });
    });

    testWidgets('an answer to another request is refused there; nothing is finished', (tester) async {
      final h = _Harness();
      final request = await h.session.pairing.requestFile(amount: epic(5));
      final other = await h.session.pairing.requestFile(amount: epic(3));
      final otherAnswer = await h.session.payRequestFile(slateJson: other.json, amount: epic(3));
      final tx = (await h.session.transactions(refresh: false)).firstWhere((t) => t.slateId == request.slateId);
      await h.pump(tester, Scaffold(body: ListView(children: [IssuedInvoiceBlock(tx: tx)])));
      await tester.tap(find.byKey(issuedScanAnswerKey));
      await h.cameraUp(tester);
      await h.scan(tester, otherAnswer.json);
      await h.finished(tester);
      expect(find.byKey(issuedScanErrorKey), findsOneWidget);
      expect(find.text(_l.reqQrWrongReply), findsOneWidget);
      expect(h.session.finalizedSlates, isEmpty);
      expect(find.byKey(issuedScanAnswerKey), findsOneWidget);
    });
  });

  group('the payer', () {
    testWidgets('a scanned request needs no switch: Review, PIN, then the answer QR opens by itself', (tester) async {
      final h = _Harness()..knowRequest();
      await h.pump(tester, const SlateFileScreen(file: SlateFile(name: scannedSlateName, json: _requestJson), pasted: true, scanned: true));
      expect(find.text(_l.reqFromQrTitle), findsOneWidget);
      expect(find.text(_l.reqFromQrWarn), findsOneWidget);
      expect(find.text(_l.invoiceOrderIdLabel), findsOneWidget);
      expect(find.text('Table 4, two coffees'), findsOneWidget);
      expect(find.text(_l.reqApproveShowAnswer), findsOneWidget);

      await tester.tap(find.byKey(requestFileApproveKey));
      await tester.pumpAndSettle();
      await answerPin(tester);
      expect(h.session.paidRequestFiles['req-qr-1']!.amount, epic(12.5));
      expect(find.byType(QrShowScreen), findsOneWidget);
      expect(find.text(_l.qrStatusPaidHidden), findsOneWidget);
      expect(find.text(_l.phoneQrTitlePay), findsOneWidget);

      await h.showCode(tester);
      expect(find.text(_l.qrStatusPaidShowing), findsOneWidget, reason: 'signed is not posted: it waits for whoever asked');
      await tester.tap(find.byKey(qrNextButtonKey));
      await tester.pumpAndSettle();
      expect(find.byType(QrShowScreen), findsNothing);
      expect(find.byType(RequestFileReviewScreen), findsNothing);
    });

    testWidgets('back from the answer QR without Done: Show answer as QR shows it again', (tester) async {
      final h = _Harness()..knowRequest();
      await h.pump(tester, const SlateFileScreen(file: SlateFile(name: scannedSlateName, json: _requestJson), pasted: true, scanned: true));
      await tester.tap(find.byKey(requestFileApproveKey));
      await tester.pumpAndSettle();
      await answerPin(tester);
      await pageBack(tester);
      await tester.pumpAndSettle();
      expect(find.text(_l.reqQrAnswerTitle), findsOneWidget);
      await tester.tap(find.byKey(requestQrShowAnswerKey));
      await tester.pumpAndSettle();
      expect(find.byType(QrShowScreen), findsOneWidget);
    });

    // Report 2026-11-30 (26.11.8): the payer stopped the answer QR before the merchant read it;
    // the paid request read Stalled after 20 minutes, and Send again said Invalid input.
    testWidgets('a paid request that waits: no Stalled or Send again; Show answer as QR until it is posted', (tester) async {
      final h = _Harness()..knowRequest();
      await h.session.payRequestFile(slateJson: _requestJson, amount: epic(12.5));
      TxEntry tx() => h.session.transactionsValue.firstWhere((t) => t.slateId == 'req-qr-1');
      await h.pump(tester, Scaffold(body: ListView(children: [PaidInvoiceBlock(tx: tx())])));
      // The page's line follows the payment; the QR code's status line is for the QR code only.
      expect(find.text(_l.invoiceDetailsReplied(_l.invoiceUnknownRequester)), findsOneWidget);
      expect(find.text(_l.qrStatusPaidShowing), findsNothing);
      expect(find.text(_l.reqAnswerWaitingHelp), findsOneWidget);
      expect(find.text(_l.txDetailsSendAgain), findsNothing);

      await tester.tap(find.byKey(paidShowAnswerKey));
      await tester.pumpAndSettle();
      expect(find.byType(QrShowScreen), findsOneWidget);
      expect(tester.widget<QrShowScreen>(find.byType(QrShowScreen)).json, h.session.paidRequestFiles['req-qr-1']!.json);

      // Posted by whoever asked: the answer is no longer offered.
      final i = h.session.transactionsValue.indexOf(tx());
      h.session.transactionsValue[i] = fakeTx(
        id: tx().id,
        slateId: 'req-qr-1',
        kind: TxKind.sent,
        status: TxStatus.awaitingConfirmation,
        amountDebited: tx().amountDebited,
        fee: tx().fee,
        flow: TxFlow.invoice,
      );
      expect(await h.session.requestAnswer(slateId: 'req-qr-1'), isNull);
    });

    // The payment page's block says what the payment is at: waiting for the post, the
    // requester's word that it posted, and after a cancel no waiting sentence at all.
    testWidgets('the paid request block follows the payment: waiting, said posted, cancelled', (tester) async {
      final h = _Harness()..knowRequest();
      await h.session.payRequestFile(slateJson: _requestJson, amount: epic(12.5));
      final i = h.session.transactionsValue.indexWhere((t) => t.slateId == 'req-qr-1');
      final paid = h.session.transactionsValue[i];
      final who = _l.invoiceUnknownRequester;
      PaidInvoice record(InvoiceStatus status) => PaidInvoice(slateId: 'req-qr-1', senderAddress: '', amount: epic(12.5), status: status);
      Future<void> show(TxEntry tx) async {
        // A fresh tree: the last page's ProviderScope would keep its paid invoice.
        await tester.pumpWidget(const SizedBox.shrink());
        await h.pump(tester, Scaffold(body: ListView(children: [PaidInvoiceBlock(tx: tx)])));
      }

      h.session.paidInvoicesValue['req-qr-1'] = record(InvoiceStatus.replied);
      await show(paid);
      expect(find.text(_l.invoiceDetailsReplied(who)), findsOneWidget);
      expect(find.text(_l.invoiceDetailsPosted(who)), findsNothing);

      h.session.paidInvoicesValue['req-qr-1'] = record(InvoiceStatus.posted);
      await show(paid);
      expect(find.text(_l.invoiceDetailsPosted(who)), findsOneWidget);
      expect(find.text(_l.invoiceDetailsReplied(who)), findsNothing);
      expect(find.byKey(paidShowAnswerKey), findsOneWidget, reason: 'not on the network yet');

      final cancelled = fakeTx(
        id: paid.id,
        slateId: 'req-qr-1',
        kind: TxKind.sentCancelled,
        status: TxStatus.cancelled,
        amountDebited: paid.amountDebited,
        fee: paid.fee,
        flow: TxFlow.invoice,
        cancelReason: CancelReason.user,
      );
      h.session.transactionsValue[i] = cancelled;
      h.session.paidInvoicesValue['req-qr-1'] = record(InvoiceStatus.replied);
      await show(cancelled);
      expect(find.text(_l.invoiceDetailsReplied(who)), findsNothing);
      expect(find.text(_l.invoiceDetailsPosted(who)), findsNothing);
      expect(find.text(_l.reqAnswerWaitingHelp), findsNothing);
      expect(find.byKey(paidShowAnswerKey), findsNothing);
      expect(find.text(_l.txDetailsSendAgain), findsNothing);
      // Cancelled, or cancelled with its coins unspent: what the desktop's block says.
      expect(find.text(_l.txStatusCancelled).evaluate().length + find.text(_l.cancelStoppedWaitingText).evaluate().length, 1);
    });

    testWidgets('a request for another network pays nothing and says so', (tester) async {
      final h = _Harness()..knowRequest();
      h.session.payRequestFileError = const WalletError(kind: WalletErrorKind.invoiceNotForThisChain, message: 'ttl ends too far ahead');
      await h.pump(tester, const SlateFileScreen(file: SlateFile(name: scannedSlateName, json: _requestJson), pasted: true, scanned: true));
      await tester.tap(find.byKey(requestFileApproveKey));
      await tester.pumpAndSettle();
      await answerPin(tester);
      expect(find.text(_l.reqOtherChain), findsOneWidget);
      expect(find.byKey(requestFileApproveKey), findsNothing);
      expect(h.session.paidRequestFiles, isEmpty);
    });

    testWidgets('an expired request pays nothing and says so', (tester) async {
      final h = _Harness()..knowRequest();
      h.session.payRequestFileError = const WalletError(kind: WalletErrorKind.paymentExpired, message: 'expired');
      await h.pump(tester, const SlateFileScreen(file: SlateFile(name: scannedSlateName, json: _requestJson), pasted: true, scanned: true));
      await tester.tap(find.byKey(requestFileApproveKey));
      await tester.pumpAndSettle();
      await answerPin(tester);
      expect(find.text(_l.reqExpired), findsOneWidget);
      expect(find.byKey(requestFileApproveKey), findsNothing);
      expect(h.session.paidRequestFiles, isEmpty);
    });
  });
}
