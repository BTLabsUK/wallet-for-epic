// SPDX-License-Identifier: Apache-2.0
// Payment requests by file, both ways (DESIGN §3), against the fakes: the issuer's "Save as a
// file for anyone", the payer's Review of a request file behind the PIN and its answer file,
// and the issuer finishing the answer. The file is untrusted: nothing is paid without the PIN,
// and its message is plain text.

import 'dart:async';
import 'dart:convert';

import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/invoice_request_screen.dart';
import 'package:epic_wallet/src/ui/invoices_screen.dart' show InvoicesScreen;
import 'package:epic_wallet/src/ui/request_qr_screen.dart' show RequestQrScreen, finishRequestAnswer;
import 'package:epic_wallet/src/ui/receive_code.dart' show requestQrCardKey;
import 'package:epic_wallet/src/ui/invoice_review_screen.dart';
import 'package:epic_wallet/src/ui/kit/kit_keypad.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart';
import 'package:epic_wallet/src/ui/settings_history.dart';
import 'support/fake_history_files.dart';
import 'package:epic_wallet/src/ui/slate_file_screen.dart';
import 'package:epic_wallet/src/ui/tx_details_screen.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:epic_wallet/src/payment_prefs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pin_pad.dart';
import 'support/amounts.dart';


const String _pin = '123456';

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

/// A core that makes a request only once [hold] ends.
class _SlowIssue extends FakeWalletSession {
  _SlowIssue() : super(summary: _Harness._summary);

  Completer<void>? hold;

  @override
  Future<IssuedInvoice> issueRequestFile({required BigInt amount, String? message, RequestShared? shared}) async {
    await hold?.future;
    return super.issueRequestFile(amount: amount, message: message, shared: shared);
  }

  @override
  Future<IssuedInvoice> issueToContact({required BigInt amount, required String address, String? message}) async {
    await hold?.future;
    return super.issueToContact(amount: amount, address: address, message: message);
  }
}

/// A request (I1) someone else made, as its file reads.
const String _requestJson = '{"id":"req-file-1","sta":"I1"}';

class _Harness {
  _Harness() {
    store.values['wallet.mainnet.backedUp'] = '1';
    store.values['wallet.mainnet.pinSealed'] = fakeSealedPassword(_pin);
    session.clock = () => now;
    // The PIN check goes through the service that opened the session.
    session.owner = service;
    // These tests are about codes and files; the address link has its own tests (request_link_test).
    store.values['app.payment_prefs'] = const PaymentPrefs(epicbox: false, linkHttp: true).encode();
  }

  DateTime now = DateTime(2026, 10, 25, 12);
  final session = _SlowIssue();

  /// Whether this phone has a camera, for the ways by code.
  bool camera = false;
  final store = MemorySecretStore();
  final files = FakeSlateFiles();
  late final service = FakeWalletService(session: session);

  WalletConfig get config => mainnetPreset.config(dataDir: '/fake/wallets/mainnet', nodeUrl: 'https://node');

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

  /// Makes [_requestJson] a request for [amount] whose issuer wrote [message].
  void knowRequest({num amount = 12.5, String? message = 'Invoice 118, two bags of beans'}) {
    service.slateInfos[_requestJson] = SlateInfo(
      slateId: 'req-file-1',
      amount: epic(amount),
      fee: BigInt.zero,
      stage: SlateStage.request,
      messages: [if (message != null) SlateMessage(role: SlateRole.receiver, text: message)],
    );
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          walletServiceProvider.overrideWithValue(service),
          secretStoreProvider.overrideWithValue(store),
          biometricStoreProvider.overrideWithValue(MemoryBiometricStore()),
          updatePlatformProvider.overrideWithValue(null),
          priceSourceProvider.overrideWithValue(_NoPrice()),
          qrScannerProvider.overrideWithValue(FakeQrScanner(supported: camera)),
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

  /// Opens [json] as a transaction file, as Receive does.
  Future<void> open(WidgetTester tester, String json) =>
      pump(tester, SlateFileScreen(file: SlateFile(name: 'from-mail.tx', json: json)));

  /// Approve and save response, then the PIN.
  Future<void> approve(WidgetTester tester) async {
    await tester.tap(find.byKey(requestFileApproveKey));
    await tester.pumpAndSettle();
    expect(find.text(_l.paymentApproveTitle), findsOneWidget);
    await enterPin(tester, _pin);
    await tester.pumpAndSettle();
  }
}

/// Types [amount] on the Ask page's keypad.
Future<void> _type(WidgetTester tester, String amount) async {
  for (final c in amount.split('')) {
    await tester.tap(find.descendant(of: find.byType(KitKeypad), matching: find.text(c)));
    await tester.pump();
  }
}

String? _notice(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Navigator).first)).read(noticeProvider).latest?.text;

void main() {
  group('issuer: Save as a file for anyone', () {
    testWidgets('with no paying contact the file is the choice, and the button saves it', (tester) async {
      final h = _Harness();
      await h.pump(tester, const InvoiceRequestScreen());
      // Nobody is chosen yet, so the request is for anyone: a file, and the button saves it.
      expect(find.text(_l.phoneRecvFromAnyone), findsOneWidget);
      expect(find.byKey(requestSaveFileKey), findsOneWidget);
      expect(find.text(_l.phoneRecvAsk), findsWidgets);
      await _type(tester, '42.5');
      expect(find.text(_l.phoneRecvAskFor(epicExact(_l, epic(42.5)))), findsOneWidget);
    });

    testWidgets('with a paying contact "From anyone" stays the default; the contact means Send request', (tester) async {
      final h = _Harness();
      h.session.pairing.seedPaired(name: 'Anna', paymentsAddress: 'es${'P' * 50}@epicbox.epiccash.com');
      await h.pump(tester, const InvoiceRequestScreen());
      expect(find.byKey(requestSaveFileKey), findsOneWidget);
      await tester.tap(find.byKey(requestPayerKey));
      await tester.pumpAndSettle();
      expect(find.text(_l.phoneRecvAnyoneFile), findsOneWidget);
      await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Anna')));
      await tester.pumpAndSettle();
      expect(find.byKey(requestSaveFileKey), findsNothing);
      expect(find.text(_l.phoneRecvFromName('Anna')), findsOneWidget);
      await tester.tap(find.byKey(requestPayerKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l.phoneRecvAnyoneFile));
      await tester.pumpAndSettle();
      expect(find.byKey(requestSaveFileKey), findsOneWidget);
    });

    testWidgets('a wallet without request files offers no file', (tester) async {
      final h = _Harness();
      h.session.requestFilesSupported = false;
      await h.pump(tester, const InvoiceRequestScreen());
      expect(find.byKey(requestSaveFileKey), findsNothing);
      await tester.tap(find.byKey(requestPayerKey));
      await tester.pumpAndSettle();
      expect(find.text(_l.phoneRecvAnyoneFile), findsNothing);
    });

    testWidgets('Save as file shows the request code to show or share; it waits in Requests sent, By file', (tester) async {
      final h = _Harness();
      await h.pump(tester, const InvoiceRequestScreen());
      await _type(tester, '42.5');
      await tester.tap(find.text(_l.phonePayId));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(requestMessageKey), 'Beans');
      await tester.tap(find.text(_l.commonDone));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(requestSaveFileKey));
      await tester.pumpAndSettle();
      expect(find.text(_l.phoneRecvCodeLead(epicExact(_l, epic(42.5)))), findsOneWidget);
      final issued = h.session.issuedRequests.single;
      expect(issued.amount, epic(42.5));
      expect(issued.message, 'Beans');
      expect(find.byKey(requestQrCardKey), findsOneWidget);
      await tester.tap(find.text(_l.commonShare));
      await tester.pumpAndSettle();
      final saved = h.files.shared.single;
      expect(saved.name, endsWith('.tx'));
      expect((jsonDecode(saved.json) as Map)['fake_invoice'], 'issued-1');
      await tester.tap(find.text(_l.commonDone));
      await tester.pumpAndSettle();
      // Requests sent: the row names no contact.
      expect(find.text(_l.reqByFile), findsOneWidget);
      final invoices = await h.session.issuedInvoices();
      expect(invoices.single.byFile, isTrue);
      expect(invoices.single.state, IssuedInvoiceState.waiting);
      expect(invoices.single.shared, RequestShared.file);
    });

    for (final (way, row) in [('file', null), ('code', _l.phoneRecvAnyoneCode), ('contact', 'Anna')]) {
      testWidgets('the page left while the request is made ($way): the page opened since stays', (tester) async {
        final h = _Harness()..camera = way == 'code';
        if (row == 'Anna') h.session.pairing.seedPaired(name: 'Anna', paymentsAddress: 'es${'P' * 50}@epicbox.epiccash.com');
        await h.pump(
          tester,
          Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const InvoiceRequestScreen())),
                    child: const Text('ask'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('another page')))),
                    child: const Text('other'),
                  ),
                ],
              ),
            ),
          ),
        );
        Future<void> frames() async {
          for (var i = 0; i < 10; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        await tester.tap(find.text('ask'));
        await tester.pumpAndSettle();
        await _type(tester, '42.5');
        if (row != null) {
          await tester.tap(find.byKey(requestPayerKey));
          await tester.pumpAndSettle();
          await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text(row)));
          await tester.pumpAndSettle();
        }
        final hold = h.session.hold = Completer<void>();
        await tester.tap(find.text(_l.phoneRecvAskFor(epicExact(_l, epic(42.5)))));
        await frames();
        await tester.binding.handlePopRoute();
        await frames();
        await tester.tap(find.text('other'));
        await frames();
        hold.complete();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(h.session.transactionsValue, hasLength(1), reason: 'the request is made');
        expect(find.text('another page'), findsOneWidget);
        for (final page in [RequestFileSavedScreen, RequestQrScreen, InvoicesScreen]) {
          expect(find.byType(page), findsNothing);
        }
        expect(_notice(tester), row == 'Anna' ? _l.reqSent('Anna') : isNull, reason: 'no error for a request that was made');
      });
    }

    testWidgets('its details say Anyone with the file and wait for the answer file', (tester) async {
      final h = _Harness();
      await h.session.pairing.requestFile(amount: epic(3));
      final tx = h.session.transactionsValue.single;
      await h.pump(tester, TxDetailsScreen(txKey: tx.key));
      expect(find.text(_l.reqToAnyone), findsOneWidget);
      expect(find.byKey(requestFileWaitingKey), findsOneWidget);
    });

    testWidgets('while it waits, its details save the same file or show its code again; withdrawn, neither', (tester) async {
      final h = _Harness();
      final made = await h.session.pairing.requestFile(amount: epic(3));
      final tx = h.session.transactionsValue.single;
      await h.pump(tester, TxDetailsScreen(txKey: tx.key));
      await tester.ensureVisible(find.byKey(issuedSaveFileKey));
      await tester.tap(find.byKey(issuedSaveFileKey));
      await tester.pumpAndSettle();
      expect(find.byKey(requestQrCardKey), findsOneWidget);
      await tester.tap(find.text(_l.commonShare));
      await tester.pumpAndSettle();
      expect(h.files.shared.single.json, made.json);
      // Done goes back to the details it came from.
      await tester.tap(find.text(_l.commonDone));
      await tester.pumpAndSettle();
      expect(find.byKey(issuedShowQrKey), findsOneWidget);
      await tester.ensureVisible(find.byKey(issuedShowQrKey));
      await tester.tap(find.byKey(issuedShowQrKey));
      await tester.pumpAndSettle();
      expect(tester.widget<RequestQrScreen>(find.byType(RequestQrScreen)).slate.json, made.json);
      await h.session.withdrawInvoice(slateId: made.slateId);
      await h.pump(tester, TxDetailsScreen(txKey: tx.key));
      expect(find.byKey(issuedSaveFileKey), findsNothing);
      expect(find.byKey(issuedShowQrKey), findsNothing);
    });
  });

  group('payer: a request file', () {
    testWidgets('opens the Review with the warn card and no name; Approve asks for the PIN, then Response saved', (tester) async {
      final h = _Harness()..knowRequest();
      await h.open(tester, _requestJson);
      expect(find.text(_l.reqFromFileTitle), findsOneWidget);
      expect(find.byKey(requestFileWarnKey), findsOneWidget);
      expect(find.text(_l.reqFromFileWarn), findsOneWidget);
      expect(find.text(_l.invoiceOrderIdLabel), findsOneWidget);
      expect(find.text('Invoice 118, two bags of beans'), findsOneWidget);
      expect(find.text(_l.invoicesCheckEpicbox), findsNothing, reason: 'nothing goes over the relay');
      expect(h.session.paidRequestFiles, isEmpty);

      await h.approve(tester);
      expect(find.text(_l.reqAnswerTitle), findsOneWidget);
      expect(find.text(_l.reqAnswerLead), findsOneWidget);
      final paid = h.session.paidRequestFiles['req-file-1']!;
      expect(paid.amount, epic(12.5), reason: 'the amount shown is the amount signed');
      await tester.tap(find.text(_l.slateSaveToDevice));
      await tester.pumpAndSettle();
      expect(h.files.saved.single.name, 'from-mail.tx.response');
      expect(h.files.saved.single.json, paid.json);
      // The payment waits for the issuer, as a Sent row.
      final tx = h.session.transactionsValue.singleWhere((t) => t.slateId == 'req-file-1');
      expect(tx.kind, TxKind.sent);
      expect(tx.status, TxStatus.awaitingRecipient);
    });

    testWidgets('Approve tapped twice in one frame asks the PIN once', (tester) async {
      final h = _Harness()..knowRequest();
      await h.open(tester, _requestJson);
      tester.widget<BusyButton>(find.byKey(requestFileApproveKey)).onPressed!
        ..call()
        ..call();
      await tester.pumpAndSettle();
      expect(find.text(_l.paymentApproveTitle), findsOneWidget);
      await enterPin(tester, _pin);
      await tester.pumpAndSettle();
      expect(find.text(_l.paymentApproveTitle), findsNothing);
      expect(find.text(_l.reqAnswerTitle), findsOneWidget);
    });

    testWidgets('a fee that rose signs nothing: the new one shows, and the next Approve pays it', (tester) async {
      final h = _Harness()..knowRequest();
      await h.open(tester, _requestJson);
      final shown = h.session.fee;
      final risen = h.session.builtFee = shown + BigInt.from(300000);
      await h.approve(tester);
      expect(h.session.paidRequestFiles, isEmpty);
      expect(find.textContaining('Not sent: the network fee', skipOffstage: false), findsOneWidget);
      await h.approve(tester);
      expect(h.session.paidRequestFiles, hasLength(1));
      expect(h.session.maxFees, [shown, risen]);
    });

    testWidgets('a cancelled PIN pays nothing; Not now closes and stores nothing', (tester) async {
      final h = _Harness()..knowRequest();
      await h.open(tester, _requestJson);
      await tester.tap(find.byKey(requestFileApproveKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l.commonCancel));
      await tester.pumpAndSettle();
      expect(h.session.paidRequestFiles, isEmpty);
      await tester.tap(find.byKey(requestFileNotNowKey));
      await tester.pumpAndSettle();
      expect(find.text(_l.reqFromFileTitle), findsNothing);
      expect(h.session.paidRequestFiles, isEmpty);
      expect(h.session.transactionsValue, isEmpty);
      expect(h.files.saved, isEmpty);
    });

    testWidgets('its message is plain text: bidi controls gone, cut at 120 with an ellipsis, never a link', (tester) async {
      final h = _Harness()..knowRequest(message: '\u202Epay https://evil.example ${'x' * 300}');
      await h.open(tester, _requestJson);
      final text = tester.widget<Text>(find.byKey(requestFileMessageKey));
      expect(text.data, isNotNull);
      expect(text.data, isNot(contains('\u202E')));
      expect(text.data!.runes.length, lessThanOrEqualTo(120));
      expect(text.data, endsWith('…'));
      expect(text.textSpan, isNull, reason: 'no rich text, so no recognizer');
      expect(find.ancestor(of: find.byKey(requestFileMessageKey), matching: find.byType(InkWell)), findsNothing);
      expect(find.ancestor(of: find.byKey(requestFileMessageKey), matching: find.byType(GestureDetector)), findsNothing);
    });

    testWidgets('one this wallet paid before opens read-only: already paid', (tester) async {
      final h = _Harness()..knowRequest();
      await h.session.payRequestFile(slateJson: _requestJson, amount: epic(12.5));
      await h.open(tester, _requestJson);
      expect(find.text(_l.deskInvPayerAlreadyAnswered), findsOneWidget);
      expect(find.byKey(requestFileApproveKey), findsNothing);
    });

    testWidgets('on a core without request files it is not a file this wallet takes', (tester) async {
      final h = _Harness()..knowRequest();
      h.session.requestFilesSupported = false;
      await h.open(tester, _requestJson);
      expect(find.text(_l.slateNotTransactionFile), findsOneWidget);
      expect(find.byKey(requestFileApproveKey), findsNothing);
    });

    testWidgets('sealed by a paired contact: the paired header, no warn card; the answer is sealed back', (tester) async {
      final h = _Harness()..knowRequest();
      final anna = h.session.pairing.seedPaired(name: 'Anna', paymentsAddress: 'es${'A' * 50}@epicbox.epiccash.com');
      final sealed = await h.session.pairing.sealSlate(id: anna.id, slateJson: _requestJson);
      await h.open(tester, sealed);
      expect(find.text(_l.reqRequests('Anna')), findsOneWidget);
      expect(find.byKey(requestFileWarnKey), findsNothing);
      expect(find.text(_l.reqFromFileTitle), findsNothing);
      await h.approve(tester);
      expect(find.text(_l.reqAnswerTitle), findsOneWidget);
      await tester.tap(find.text(_l.slateSaveToDevice));
      await tester.pumpAndSettle();
      expect(h.files.saved.single.name, 'from-mail.tx.response');
      expect(h.files.saved.single.json, startsWith('BEGINEPICSEALED'));
    });

    testWidgets('sealed, opened as LEPIC opens it (no slate handed out): the Review, paid sealed', (tester) async {
      final h = _Harness()..knowRequest();
      h.session.pairing.handsOutSealedSlate = false;
      final anna = h.session.pairing.seedPaired(name: 'Anna', paymentsAddress: 'es${'A' * 50}@epicbox.epiccash.com');
      final sealed = await h.session.pairing.sealSlate(id: anna.id, slateJson: _requestJson);
      await h.open(tester, sealed);
      // Never "not a payment file" (12b).
      expect(find.text(_l.slateNotTransactionFile), findsNothing);
      expect(find.text(_l.reqRequests('Anna')), findsOneWidget);
      expect(find.textContaining('Invoice 118'), findsOneWidget);
      await h.approve(tester);
      expect(h.session.pairing.calls, contains('paySealedRequest'));
      expect(find.text(_l.reqAnswerTitle), findsOneWidget);
      await tester.tap(find.text(_l.slateSaveToDevice));
      await tester.pumpAndSettle();
      expect(h.files.saved.single.json, startsWith('BEGINEPICSEALED'));
    });
  });

  group('issuer: the answer file', () {
    /// A request saved as a file here and the payer's answer to it.
    Future<String> answered(_Harness h) async {
      final slate = await h.session.pairing.requestFile(amount: epic(7));
      const answer = '{"id":"answer","sta":"I2"}';
      h.service.slateInfos[answer] = SlateInfo(slateId: slate.slateId, amount: epic(7), fee: epic(0.01), stage: SlateStage.requestAnswer);
      return answer;
    }

    testWidgets('runs Finish payment with the request lead and the request turns paid', (tester) async {
      final h = _Harness();
      final answer = await answered(h);
      await h.open(tester, answer);
      expect(find.text(_l.slateIncomingRequestAnswer(epicExact(_l, epic(7)))), findsOneWidget);
      expect(find.text(_l.phoneFileTitleReceive), findsOneWidget);
      expect(find.text(_l.sendPayByFile), findsNothing, reason: 'the answer pays this wallet');
      await tester.tap(find.text(_l.slateFinishPayment));
      await tester.pumpAndSettle();
      expect(find.text(_l.slatePostedHeadline(epicExact(_l, epic(7)))), findsOneWidget);
      expect((await h.session.issuedInvoices()).single.state, IssuedInvoiceState.paid);
    });

    // Audit report 16: the page kept "posted to the network" after the node dropped the payment.
    testWidgets('the posted page follows the payment the node drops', (tester) async {
      final h = _Harness();
      await h.open(tester, await answered(h));
      await tester.tap(find.text(_l.slateFinishPayment));
      await tester.pumpAndSettle();
      final slateId = (await h.session.issuedInvoices()).single.slateId;
      h.session.transactionsValue = [
        fakeTx(id: 9, slateId: slateId, kind: TxKind.received, flow: TxFlow.invoice, status: TxStatus.awaitingConfirmation, repostable: true, amountCredited: epic(7)),
      ];
      await h.container(tester).read(homeProvider.notifier).relist();
      await tester.pumpAndSettle();
      expect(find.text(_l.slatePostedHeadline(epicExact(_l, epic(7)))), findsNothing);
      expect(find.byType(NotPostedNotice), findsOneWidget);
    });

    testWidgets('an answer to a request whose payment is not posted, then cancelled: never already paid', (tester) async {
      final h = _Harness();
      final answer = await answered(h);
      await h.session.payIssued((await h.session.issuedInvoices()).single.slateId, posted: false);
      await h.open(tester, answer);
      expect(find.text(_l.reqFileAlreadyPaid), findsNothing);
      expect(find.text(_l.issuerNoticeNotPosted), findsOneWidget);
      expect(find.text(_l.slateFinishPayment), findsNothing);
      // The same answer scanned at the counter.
      final slateId = (await h.session.issuedInvoices()).single.slateId;
      Future<String> scanned() async => (await finishRequestAnswer(h.container(tester), slateId: slateId, json: answer)).error!(_l);
      expect(await scanned(), _l.issuerNoticeNotPosted);
      final row = h.session.transactionsValue.single;
      h.session.transactionsValue[0] = fakeTx(id: row.id, slateId: slateId, kind: TxKind.receivedCancelled, status: TxStatus.cancelled, flow: TxFlow.invoice, amountCredited: row.amountCredited);
      expect(await scanned(), _l.reqFileEnded);
      expect((await h.session.issuedInvoices()).single.standing, PaidStanding.cancelled);
      await tester.pumpWidget(const SizedBox());
      await h.open(tester, answer);
      expect(find.text(_l.reqFileAlreadyPaid), findsNothing);
      expect(find.text(_l.reqFileEnded), findsOneWidget);
    });

    testWidgets('an answer to a withdrawn request is refused: the request has ended', (tester) async {
      final h = _Harness();
      final answer = await answered(h);
      await h.session.withdrawInvoice(slateId: (await h.session.issuedInvoices()).single.slateId);
      await h.open(tester, answer);
      expect(find.text(_l.reqFileEnded), findsOneWidget);
      expect(find.text(_l.slateFinishPayment), findsNothing);
      expect(find.text(_l.slateIncomingResponseHint), findsNothing, reason: 'no "finish it" above a refusal');
    });

    testWidgets('an answer to a request this wallet does not have: the risk card and Close', (tester) async {
      final h = _Harness();
      const answer = '{"id":"stray","sta":"I2"}';
      h.service.slateInfos[answer] = SlateInfo(slateId: 'not-here', amount: epic(7), fee: BigInt.zero, stage: SlateStage.requestAnswer);
      await h.open(tester, answer);
      expect(find.byKey(requestAnswerUnknownKey), findsOneWidget);
      expect(find.text(_l.reqAnswerUnknown), findsOneWidget);
      expect(find.text(_l.slateFinishPayment), findsNothing);
      expect(h.session.finalizedSlates, isEmpty);
      expect(_notice(tester), isNull);
    });
  });

  test('the round trip on one fake core: issue, pay, finish', () async {
    final h = _Harness();
    final slate = await h.session.pairing.requestFile(amount: epic(5), message: 'hi');
    final info = await h.service.inspectSlate(json: slate.json);
    expect(info.stage, SlateStage.request);
    final paid = await h.session.payRequestFile(slateJson: slate.json, amount: epic(5));
    expect((await h.service.inspectSlate(json: paid.json)).stage, SlateStage.requestAnswer);
    await h.session.finalizeAndPost(slateJson: paid.json);
    expect((await h.session.issuedInvoice(slateId: slate.slateId))!.state, IssuedInvoiceState.paid);
    await expectLater(
      h.session.payRequestFile(slateJson: slate.json, amount: epic(5)),
      throwsA(isA<WalletError>().having((e) => e.kind, 'kind', WalletErrorKind.invoiceAlreadyPaid)),
    );
  });
}
