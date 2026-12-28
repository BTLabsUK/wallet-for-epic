// SPDX-License-Identifier: Apache-2.0
// epic1 in person on the phone: a request code answered and checked
// (Matches, Different), a send code answered by paste, a scanned send code received, two
// phones with the same check code, and an expired code. The online answer: the status line
// and its sheet, the server down, Cancel online reply and the late answers, no server.
// The wallet is FakeEpic1.
import 'dart:async';
import 'dart:convert';

import 'package:epic_wallet/src/history/domain_check_book.dart' show CheckoutMark;
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/errors.dart' show finishMayStand;
import 'package:epic_wallet/src/ui/common.dart' show epicExact;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/settings.dart' show autoLockHoldProvider;
import 'package:epic_wallet/src/ui/in_person/in_person_entry.dart';
import 'package:epic_wallet/src/ui/in_person/in_person_logic.dart';
import 'package:epic_wallet/src/ui/in_person/in_person_online.dart';
import 'package:epic_wallet/src/ui/in_person/in_person_screens.dart';
import 'package:epic_wallet/src/ui/notices.dart' show noticeProvider;
import 'package:epic_wallet/src/ui/tx_details_screen.dart' show TxDetailsScreen;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:epic_wallet/src/ui/invoice_review_screen.dart' show inPersonSendAgainKey;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/send_pin.dart';
import 'support/tips.dart';

final _l = englishStrings;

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

/// Notes, as each call that makes, answers or finishes a payment ends, whether the wallet
/// counts a payment as under way.
class _Noting extends FakeEpic1 {
  int Function() holds = () => 0;
  final Map<String, int> held = {};

  Future<T> _note<T>(String name, Future<T> Function() call) async {
    final value = await call();
    held[name] = holds();
    return value;
  }

  @override
  Future<InPersonCodeMade> inPersonRequest({required BigInt amount, String? message, int? ttlBlocks}) =>
      _note('request', () => super.inPersonRequest(amount: amount, message: message, ttlBlocks: ttlBlocks));

  @override
  Future<InPersonCodeMade> inPersonSend({required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) =>
      _note('send', () => super.inPersonSend(amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options));

  @override
  Future<InPersonAnswerMade> inPersonReceive(List<int> code, {String? message}) => _note('receive', () => super.inPersonReceive(code, message: message));

  @override
  Future<InPersonAnswerMade> inPersonPay(List<int> code, {required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) =>
      _note('pay', () => super.inPersonPay(code, amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options));

  @override
  Future<InPersonPosted> inPersonPost({required String slateId}) => _note('post', () => super.inPersonPost(slateId: slateId));

  @override
  Future<TxEntry> inPersonFinalize({required String slateId, required int answer}) =>
      _note('finalize', () => super.inPersonFinalize(slateId: slateId, answer: answer));
}

/// Makes a code or an answer only once [gate] opens; [postError] ends a post.
class _Slow extends FakeEpic1 {
  final gate = Completer<void>();
  WalletError? postError;

  @override
  Future<InPersonCodeMade> inPersonSend({required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    await gate.future;
    return super.inPersonSend(amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options);
  }

  @override
  Future<InPersonAnswerMade> inPersonReceive(List<int> code, {String? message}) async {
    await gate.future;
    return super.inPersonReceive(code, message: message);
  }

  @override
  Future<InPersonAnswerMade> inPersonPay(List<int> code, {required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    await gate.future;
    return super.inPersonPay(code, amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options);
  }

  @override
  Future<InPersonPosted> inPersonPost({required String slateId}) async {
    final made = await super.inPersonPost(slateId: slateId);
    if (postError case final error?) throw error;
    return made;
  }
}

/// Makes a payment [stores] puts in the list, then fails with an error that does not name it.
class _Unnamed extends FakeEpic1 {
  void Function(BigInt amount) stores = (_) {};

  @override
  Future<InPersonCodeMade> inPersonSend({required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    calls.add('inPersonSend');
    stores(amount);
    throw const WalletError(kind: WalletErrorKind.io, message: 'disk full');
  }

  @override
  Future<InPersonAnswerMade> inPersonPay(List<int> code, {required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    calls.add('inPersonPay');
    stores(amount);
    throw const WalletError(kind: WalletErrorKind.io, message: 'disk full');
  }
}

/// Paid the request before: LEPIC makes no second payment of it.
class _PaidBefore extends FakeEpic1 {
  @override
  Future<InPersonAnswerMade> inPersonPay(List<int> code, {required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    calls.add('inPersonPay');
    throw const WalletError(kind: WalletErrorKind.invoiceAlreadyPaid, message: 'already paid');
  }

  final posted = <String>[];

  @override
  Future<InPersonPosted> inPersonPost({required String slateId}) {
    posted.add(slateId);
    return super.inPersonPost(slateId: slateId);
  }
}

/// Finishes a payment that the network did not take.
class _NotPosted extends FakeEpic1 {
  @override
  Future<TxEntry> inPersonFinalize({required String slateId, required int answer}) async {
    calls.add('inPersonFinalize');
    return _sent(id: 2, slateId: slateId, status: TxStatus.awaitingConfirmation, repostable: true);
  }
}

/// Finishes a payment while the node is still asked.
class _Posting extends FakeEpic1 {
  @override
  Future<TxEntry> inPersonFinalize({required String slateId, required int answer}) async {
    calls.add('inPersonFinalize');
    return _sent(id: 2, slateId: slateId, status: TxStatus.awaitingConfirmation, posting: true);
  }
}

/// Finishes a payment only once [gate] is open.
class _SlowFinish extends FakeEpic1 {
  final gate = Completer<void>();

  @override
  Future<TxEntry> inPersonFinalize({required String slateId, required int answer}) async {
    await gate.future;
    return super.inPersonFinalize(slateId: slateId, answer: answer);
  }
}

/// Fails each ask and each taken answer with "the code expired", once [gate] is open.
class _LateExpiry extends FakeEpic1 {
  final gate = Completer<void>();
  bool late = false;

  Future<Never> _expired() async {
    await gate.future;
    throw const WalletError(kind: WalletErrorKind.codeExpired, message: 'expired');
  }

  @override
  Future<InPersonStatus> inPersonAnswers(String slateId) => late ? _expired() : super.inPersonAnswers(slateId);

  @override
  Future<InPersonTaken> inPersonTake(List<int> answer) => late ? _expired() : super.inPersonTake(answer);
}

/// Cancels a payment only once [gate] is open.
class _SlowCancel extends FakeWalletSession {
  _SlowCancel() : super(summary: _forty);

  final gate = Completer<void>();

  @override
  Future<CancelOutcome> cancelTransaction({required int txId}) async {
    await gate.future;
    return super.cancelTransaction(txId: txId);
  }
}

/// A request in the list as it was before it was finished.
TxEntry _openRequest() => fakeTx(
  id: 2,
  slateId: _firstSlate,
  status: TxStatus.awaitingConfirmation,
  flow: TxFlow.invoice,
  amountCredited: BigInt.from(150000000),
  cancellable: true,
);

/// A sent payment of [amount] in the list.
TxEntry _sent({required int id, String? slateId, BigInt? amount, TxStatus status = TxStatus.awaitingRecipient, bool repostable = false, bool posting = false}) => fakeTx(
  id: id,
  slateId: slateId,
  kind: TxKind.sent,
  status: status,
  amountDebited: (amount ?? BigInt.from(150000000)) + BigInt.from(700000),
  fee: BigInt.from(700000),
  numInputs: 1,
  numOutputs: 0,
  cancellable: true,
  repostable: repostable,
  posting: posting,
);

/// A payment LEPIC made and could not cancel: the error names it.
const _stored = WalletError(kind: WalletErrorKind.io, message: 'disk full', txId: 7);
final _waits = find.textContaining('The payment waits in Activity');

/// What the system said about the fault: never on the page. The log names the error's kind.
final _raw = find.textContaining('disk full');

/// The first code FakeEpic1 makes.
const _firstSlate = '00000000-0000-4000-8000-000000000001';

/// 40 EPIC: Make code and Pay wait for a fee, which only a balance has.
final _forty = WalletSummary(
  lastConfirmedHeight: BigInt.from(2499990),
  minimumConfirmations: BigInt.from(3),
  total: BigInt.from(4000000000),
  spendable: BigInt.from(4000000000),
  awaitingConfirmation: BigInt.zero,
  awaitingFinalization: BigInt.zero,
  immature: BigInt.zero,
  locked: BigInt.zero,
  validatedWithNode: true,
);

void main() {
  late FakeWalletSession session;
  late FakeEpic1 fake;

  setUp(() {
    session = FakeWalletSession(summary: _forty);
    fake = session.epic1Fake;
  });

  /// A screen with three buttons into the flows; the last opened [String] is pasted text.
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    allowPinCheck(session);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          secretStoreProvider.overrideWithValue(sendPinStore()),
          sessionProvider.overrideWith(() => _Open(session)),
          walletConfigProvider.overrideWith(_Mainnet.new),
          countedConfirmationsProvider.overrideWithValue(BigInt.from(10)),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  TextButton(onPressed: () => openRequestInPerson(context), child: const Text('request')),
                  TextButton(onPressed: () => openPayInPerson(context), child: const Text('pay')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Pumps [n] frames of [step]: the code screen's progress line never settles.
  Future<void> frames(WidgetTester tester, {int n = 6, Duration step = const Duration(milliseconds: 100)}) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(step);
    }
  }

  /// Opens a form, types [amount] and shows the code (answering the PIN for a send).
  Future<void> makeCode(WidgetTester tester, String entry, {String amount = '1.5'}) async {
    await tester.tap(find.text(entry));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(inPersonAmountKey), amount);
    await frames(tester);
    await tester.tap(find.text(_l.deskIpMakeCode));
    await frames(tester);
    await answerPin(tester, settle: false);
    await frames(tester);
  }

  /// Ends the test with the code screen gone, so its timers stop.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }

  /// The clipboard holds [text] for the next Paste press.
  void clipboard(WidgetTester tester, String text) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') return {'text': text};
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  }

  testWidgets('request: the code shows at once; the answer is checked; Matches finishes', (tester) async {
    await pump(tester);
    await makeCode(tester, 'request');
    expect(fake.calls, contains('inPersonRequest'));
    expect(find.text(_l.deskIpCodeLeadRequest), findsOneWidget);
    expect(find.byKey(inPersonQrKey), findsOneWidget);
    expect(find.text(_l.qrShow), findsNothing);

    fake.answerCode(_firstSlate);
    await frames(tester, n: 2, step: inPersonPollEveryForTest);
    expect(find.text(_l.deskIpCheckPayer('4821')), findsOneWidget);
    await tester.tap(find.text(_l.deskIpMatches));
    await frames(tester);
    expect(fake.calls, contains('inPersonFinalize'));
    expect(find.text(_l.paymentReceiving), findsOneWidget);
    await close(tester);
  });

  testWidgets('request: Different stops the payment, nothing is finalized', (tester) async {
    await pump(tester);
    await makeCode(tester, 'request');
    fake.answerCode(_firstSlate);
    await frames(tester, n: 2, step: inPersonPollEveryForTest);
    await tester.tap(find.text(_l.deskIpDifferent));
    await frames(tester);
    expect(find.text(_l.deskE1PaymentStopped), findsOneWidget);
    expect(fake.calls, isNot(contains('inPersonFinalize')));
    await close(tester);
  });

  /// Taps the button labelled [label], whether or not it takes taps.
  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last, warnIfMissed: false);
    await frames(tester);
  }

  Future<void> noPin(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp))).read(vaultProvider).setPaymentsAskPin(Chain.mainnet, false);

  // An onlooker can make the four digits match: LEPIC marks only the later answer.
  for (final stage in InPersonStage.values) {
    testWidgets('${stage.name}: a second answer with the same check code while the check is open: Matches finishes nothing', (tester) async {
      await pump(tester);
      await noPin(tester);
      await makeCode(tester, stage == InPersonStage.send ? 'pay' : 'request');
      fake.answerCode(_firstSlate);
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      expect(find.byKey(inPersonCheckKey), findsOneWidget);
      fake.answerCode(_firstSlate);
      await press(tester, _l.deskIpMatches);
      expect(find.text(_l.deskE1SameCodeTwice), findsOneWidget);
      expect(find.text(_l.deskIpMatches), findsNothing);
      expect((await fake.inPersonAnswers(_firstSlate)).finalized, isNull);
      await close(tester);
    });
  }

  testWidgets('request: Different on one of two answers asks about the other', (tester) async {
    await pump(tester);
    await makeCode(tester, 'request');
    fake
      ..answerCode(_firstSlate)
      ..answerCode(_firstSlate, checkCode: '9000');
    await frames(tester, n: 2, step: inPersonPollEveryForTest);
    expect(find.text(_l.deskIpCheckPayer('4821')), findsOneWidget);
    await tester.tap(find.text(_l.deskIpDifferent));
    await frames(tester);
    expect(find.text(_l.deskE1PaymentStopped), findsNothing);
    expect(find.text(_l.deskIpCheckPayer('9000')), findsOneWidget);
    await tester.tap(find.text(_l.deskIpDifferent));
    await frames(tester);
    expect(find.text(_l.deskE1PaymentStopped), findsOneWidget);
    await close(tester);
  });

  for (final stage in [InPersonStage.request, InPersonStage.send]) {
    testWidgets('no PIN asked: ${stage == InPersonStage.request ? 'Pay' : 'Make code'} tapped twice in one frame pays once', (tester) async {
      await pump(tester);
      await ProviderScope.containerOf(tester.element(find.byType(MaterialApp))).read(vaultProvider).setPaymentsAskPin(Chain.mainnet, false);
      if (stage == InPersonStage.request) {
        unawaited(openInPersonText(tester.element(find.text('pay')), base64Url.encode([stage.index, ...List.filled(32, 7)])));
        await frames(tester);
      } else {
        await tester.tap(find.text('pay'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(inPersonAmountKey), '1.5');
        await frames(tester);
      }
      final button = find.text(stage == InPersonStage.request ? _l.deskIpPayButton : _l.deskIpMakeCode).last;
      tester.widget<InkWell>(find.ancestor(of: button, matching: find.byType(InkWell)).first).onTap!
        ..call()
        ..call();
      await frames(tester);
      expect(fake.calls.where((c) => c == (stage == InPersonStage.request ? 'inPersonPay' : 'inPersonSend')), hasLength(1));
      await close(tester);
    });
  }

  testWidgets('no Epicbox server: the PIN, the send code, the answer pasted back, Matches: Sent', (tester) async {
    fake.inPersonNoMailbox = true;
    await pump(tester);
    await makeCode(tester, 'pay');
    expect(fake.calls, contains('inPersonSend'));
    expect(find.text(_l.deskIpCodeLeadPay), findsOneWidget);
    expect(find.byKey(inPersonOnlineKey), findsNothing);
    expect(find.text(_l.deskIpWaiting), findsOneWidget);
    expect(find.text(_l.deskIpScanAnswer), findsOneWidget);
    clipboard(tester, 'BEGINEPICTX. answer. ENDEPICTX.');
    await tester.tap(find.text(_l.deskIpPasteAnswer));
    await frames(tester);
    expect(fake.calls, contains('inPersonTake'));
    expect(find.text(_l.deskIpCheckOther('4821')), findsOneWidget);
    await tester.tap(find.text(_l.deskIpMatches));
    await frames(tester);
    expect(find.text(_l.deskIpSent), findsWidgets);
    await close(tester);
  });

  testWidgets('a scanned send code: review, Receive, posted with no question about its server, the check code shows', (tester) async {
    await pump(tester);
    final code = base64Url.encode([InPersonStage.send.index, ...List.filled(32, 7)]);
    final context = tester.element(find.text('request'));
    late bool handled;
    openInPersonText(context, code).then((v) => handled = v);
    await frames(tester);
    expect(find.text(_l.deskIpReceiveTitle), findsOneWidget);
    // The code names relay.example.invalid, in no server list: the answer goes there at once.
    await tester.tap(find.text(_l.deskIpReceiveButton));
    await frames(tester);
    expect(fake.calls, containsAllInOrder(['inPersonRead', 'inPersonReceive', 'inPersonPost']));
    expect(find.byKey(inPersonCheckKey), findsOneWidget);
    expect(find.text('4821'), findsOneWidget);
    // Posted: no answer to show back.
    expect(find.text(_l.deskIpAnswerLead), findsNothing);
    await tester.tap(find.text(_l.commonDone));
    await frames(tester);
    expect(handled, isTrue);
    expect(await openInPersonText(context, 'hello there'), isFalse);
    await close(tester);
  });

  testWidgets('two phones with the same check code: P6, and Show a new code waits again', (tester) async {
    await pump(tester);
    await makeCode(tester, 'request');
    fake.answerCode(_firstSlate);
    fake.answerCode(_firstSlate);
    await frames(tester, n: 2, step: inPersonPollEveryForTest);
    expect(find.text(_l.deskE1SameCodeTwice), findsOneWidget);
    await tester.tap(find.text(_l.deskE1ShowNewCode));
    await frames(tester);
    expect(fake.calls.where((c) => c == 'inPersonRequest'), hasLength(2));
    expect(find.byKey(inPersonOnlineKey), findsOneWidget);
    expect(find.text(_l.qrShow), findsNothing);
    await close(tester);
  });

  for (final expired in [false, true]) {
    testWidgets('no PIN asked, Show a new code (${expired ? 'expired' : 'same check code'}): the old button tapped again once the new code shows sends nothing', (tester) async {
      await pump(tester);
      await ProviderScope.containerOf(tester.element(find.byType(MaterialApp))).read(vaultProvider).setPaymentsAskPin(Chain.mainnet, false);
      await tester.tap(find.text('pay'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(inPersonAmountKey), '1.5');
      await frames(tester);
      await tester.tap(find.text(_l.deskIpMakeCode));
      await frames(tester);
      session.transactionsValue = [_sent(id: 2, slateId: _firstSlate)];
      if (expired) {
        fake.failNext = const WalletError(kind: WalletErrorKind.codeExpired, message: 'expired');
      } else {
        fake.answerCode(_firstSlate);
        fake.answerCode(_firstSlate);
      }
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      expect(find.text(expired ? _l.deskE1ErrCodeExpired : _l.deskE1SameCodeTwice), findsOneWidget);
      final renew = tester.widget<InkWell>(find.ancestor(of: find.text(_l.deskE1ShowNewCode), matching: find.byType(InkWell)).first).onTap!;
      renew();
      await frames(tester);
      expect(find.byKey(inPersonOnlineKey), findsOneWidget);
      expect(fake.calls.where((c) => c == 'inPersonSend'), hasLength(2));
      renew();
      await frames(tester);
      expect(fake.calls.where((c) => c == 'inPersonSend'), hasLength(2));
      await close(tester);
    });
  }

  for (final server in [true, false]) {
    testWidgets('received, its page opened again: the stored answer is ${server ? 'sent again' : 'shown as a QR code'}', (tester) async {
      fake.inPersonNoMailbox = !server;
      await fake.inPersonReceive([InPersonStage.send.index]);
      session.transactionsValue = [fakeTx(id: 3, slateId: _firstSlate, status: TxStatus.awaitingConfirmation, epic1Via: Epic1Via.inPerson)];
      await pump(tester);
      final page = TxDetailsScreen(txKey: session.transactionsValue.single.key);
      unawaited(Navigator.of(tester.element(find.text('request'))).push(MaterialPageRoute<void>(builder: (_) => page)));
      await frames(tester);
      final again = find.text(server ? _l.txDetailsSendAgain : _l.qrShowReplyAsQr);
      await tester.ensureVisible(again);
      await tester.tap(again);
      await frames(tester);
      expect(find.byKey(inPersonCheckKey), server ? findsOneWidget : findsNothing);
      expect(find.text(_l.deskIpAnswerLead), server ? findsNothing : findsOneWidget);
      expect(fake.calls.where((c) => c == 'inPersonPost'), hasLength(server ? 1 : 0));
      if (!server) {
        // The code of the answer on screen, once the other phone has that answer.
        await tester.ensureVisible(find.byKey(inPersonCheckShowKey));
        await frames(tester);
        await tester.tap(find.byKey(inPersonCheckShowKey));
        await frames(tester);
        expect(tester.widget<InPersonCheck>(find.byKey(inPersonCheckKey)).code, fake.inPersonStored[_firstSlate]!.checkCode);
      }
      await close(tester);
    });
  }

  // The app ended after the answer came: only the open code screen read it.
  testWidgets('sent, its page opened after a restart: the stored answer is offered for the check, and only Matches pays, once', (tester) async {
    final code = await fake.inPersonSend(amount: BigInt.from(150000000), minimumConfirmations: BigInt.one);
    TxEntry row(TxStatus status) => fakeTx(id: code.txId, slateId: code.slateId, kind: TxKind.sent, status: status, amountDebited: BigInt.from(150700000), fee: BigInt.from(700000), cancellable: true, epic1Via: Epic1Via.inPerson);
    session.transactionsValue = [row(TxStatus.awaitingRecipient)];
    await pump(tester);
    final page = TxDetailsScreen(txKey: session.transactionsValue.single.key);
    unawaited(Navigator.of(tester.element(find.text('request'))).push(MaterialPageRoute<void>(builder: (_) => page)));
    await frames(tester);
    final check = find.text(_l.deskIpCheckTitle);
    expect(check, findsNothing);
    fake.answerCode(code.slateId);
    await frames(tester, n: 2, step: inPersonPollEveryForTest);
    expect(find.text(_l.deskIpStepReceived), findsOneWidget);
    expect(find.text(_l.phoneProgWaitingAnswer), findsNothing);
    await tester.ensureVisible(check);
    await tester.tap(check);
    await frames(tester);
    expect(find.byKey(inPersonCheckKey), findsOneWidget);
    expect(fake.calls, isNot(contains('inPersonFinalize')));
    session.transactionsValue = [row(TxStatus.awaitingConfirmation)];
    await press(tester, _l.deskIpMatches);
    await press(tester, _l.commonDone);
    expect(check, findsNothing);
    expect(fake.calls.where((c) => c == 'inPersonFinalize'), hasLength(1));
    await close(tester);
  });

  testWidgets('sent, its page after a restart: a second answer with the same check code is not offered to match', (tester) async {
    final code = await fake.inPersonSend(amount: BigInt.from(150000000), minimumConfirmations: BigInt.one);
    session.transactionsValue = [
      fakeTx(id: code.txId, slateId: code.slateId, kind: TxKind.sent, status: TxStatus.awaitingRecipient, amountDebited: BigInt.from(150700000), fee: BigInt.from(700000), cancellable: true, epic1Via: Epic1Via.inPerson),
    ];
    fake.answerCode(code.slateId);
    await pump(tester);
    unawaited(Navigator.of(tester.element(find.text('request'))).push(MaterialPageRoute<void>(builder: (_) => TxDetailsScreen(txKey: session.transactionsValue.single.key))));
    await frames(tester);
    fake.answerCode(code.slateId);
    final check = find.text(_l.deskIpCheckTitle);
    await tester.ensureVisible(check);
    await tester.tap(check);
    await frames(tester);
    expect(find.text(_l.deskE1SameCodeTwice), findsOneWidget);
    expect(find.text(_l.deskIpMatches), findsNothing);
    await close(tester);
  });

  group('the payment of a send code', () {
    /// A send code shown, its payment in the list; [cancelError] is what a cancel of it answers.
    Future<void> shown(WidgetTester tester, {WalletError? cancelError}) async {
      await pump(tester);
      await noPin(tester);
      await makeCode(tester, 'pay');
      session
        ..transactionsValue = [_sent(id: 2, slateId: _firstSlate)]
        ..cancelError = cancelError;
    }

    const failed = WalletError(kind: WalletErrorKind.io, message: 'disk full');

    testWidgets('is cancelled by Different, so its coins are free again', (tester) async {
      await shown(tester);
      fake.answerCode(_firstSlate);
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      await press(tester, _l.deskIpDifferent);
      expect(session.cancelledTxIds, [2]);
      expect(find.text(_l.deskE1PaymentStopped), findsOneWidget);
      expect(_waits, findsNothing);
      await close(tester);
    });

    testWidgets('that Different cannot cancel is said to wait in Activity', (tester) async {
      await shown(tester, cancelError: failed);
      fake.answerCode(_firstSlate);
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      await press(tester, _l.deskIpDifferent);
      expect(fake.calls, isNot(contains('inPersonFinalize')));
      expect(_waits, findsOneWidget);
      expect(_raw, findsNothing);
      expect(find.text(_l.deskE1PaymentStopped), findsNothing);
      await press(tester, _l.slateOpenPayment);
      expect(tester.widget<TxDetailsScreen>(find.byType(TxDetailsScreen)).txKey, session.transactionsValue.single.key);
      await close(tester);
    });

    testWidgets('to this wallet itself opens the side that pays, not the received one', (tester) async {
      await shown(tester, cancelError: failed);
      final received = fakeTx(id: 3, key: 'received', slateId: _firstSlate);
      session.transactionsValue = [received, _sent(id: 2, slateId: _firstSlate)];
      fake.answerCode(_firstSlate);
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      await press(tester, _l.deskIpDifferent);
      expect(session.cancelledTxIds, [2]);
      await press(tester, _l.slateOpenPayment);
      expect(tester.widget<TxDetailsScreen>(find.byType(TxDetailsScreen)).txKey, session.transactionsValue.last.key);
      await close(tester);
    });

    testWidgets('that the list does not hold yet: Different cancels the one the code was made with', (tester) async {
      await shown(tester);
      final made = (await fake.inPersonAnswers(_firstSlate)).txId;
      // Paid to this wallet itself, and only the received side is listed so far.
      session.transactionsValue = [fakeTx(id: made + 1, key: 'received', slateId: _firstSlate)];
      fake.answerCode(_firstSlate);
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      await press(tester, _l.deskIpDifferent);
      // The fake holds only what it lists, so its answer to the cancel says nothing here.
      expect(session.cancelledTxIds, [made]);
      await close(tester);
    });

    testWidgets('that Different is still cancelling is not said to have ended', (tester) async {
      final slow = _SlowCancel();
      session = slow;
      fake = session.epic1Fake;
      await shown(tester);
      fake.answerCode(_firstSlate);
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      await press(tester, _l.deskIpDifferent);
      expect(find.text(_l.deskE1PaymentStopped), findsNothing);
      expect(find.text(_l.deskTxCancelling), findsOneWidget);
      slow.gate.complete();
      await frames(tester);
      expect(find.text(_l.deskE1PaymentStopped), findsOneWidget);
      expect(session.cancelledTxIds, [2]);
      await close(tester);
    });

    testWidgets('is not said to have ended when the wallet locked before Different', (tester) async {
      await shown(tester);
      fake.answerCode(_firstSlate);
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp))).read(sessionProvider.notifier).lock();
      await press(tester, _l.deskIpDifferent);
      expect(session.cancelledTxIds, isEmpty);
      expect(_waits, findsOneWidget);
      expect(find.text(_l.deskE1PaymentStopped), findsNothing);
      expect(find.text(_l.slateOpenPayment), findsOneWidget);
      await close(tester);
    });

    testWidgets('being finished: Back keeps the page, and Sent then shows', (tester) async {
      final slow = _SlowFinish();
      fake = session.epic1Fake = slow;
      await shown(tester);
      fake.answerCode(_firstSlate);
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      await press(tester, _l.deskIpMatches);
      await tester.binding.handlePopRoute();
      await frames(tester);
      expect(find.byKey(inPersonCheckKey), findsOneWidget);
      expect(byTip(_l.commonClose), findsNothing);
      slow.gate.complete();
      await frames(tester);
      expect(find.text(_l.deskIpSent), findsOneWidget);
      await close(tester);
    });

    testWidgets('is cancelled before Show a new code makes the next one', (tester) async {
      await shown(tester);
      fake.answerCode(_firstSlate);
      fake.answerCode(_firstSlate);
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      await press(tester, _l.deskE1ShowNewCode);
      expect(session.cancelledTxIds, [2]);
      expect(fake.calls.where((c) => c == 'inPersonSend'), hasLength(2));
      await close(tester);
    });

    testWidgets('that cannot be cancelled gets no second code', (tester) async {
      await shown(tester, cancelError: failed);
      fake.answerCode(_firstSlate);
      fake.answerCode(_firstSlate);
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      await press(tester, _l.deskE1ShowNewCode);
      expect(fake.calls.where((c) => c == 'inPersonSend'), hasLength(1));
      expect(_waits, findsOneWidget);
      await close(tester);
    });

    testWidgets('finished and not taken by the network is not shown as sent', (tester) async {
      fake = session.epic1Fake = _NotPosted();
      await shown(tester);
      fake.answerCode(_firstSlate);
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      await press(tester, _l.deskIpMatches);
      expect(find.text(_l.slateNotPostedTitle), findsOneWidget);
      expect(find.text(_l.deskIpSent), findsNothing);
      await close(tester);
    });

    testWidgets('still being posted is not shown as sent until the network has it', (tester) async {
      fake = session.epic1Fake = _Posting();
      await shown(tester);
      fake.answerCode(_firstSlate);
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      session.transactionsValue = [_sent(id: 2, slateId: _firstSlate, status: TxStatus.awaitingConfirmation, posting: true)];
      await press(tester, _l.deskIpMatches);
      expect(find.text(_l.deskFinPosting), findsOneWidget);
      expect(find.text(_l.deskIpSent), findsNothing);
      Future<void> relists(TxEntry tx) async {
        session.transactionsValue = [tx];
        await ProviderScope.containerOf(tester.element(find.byType(MaterialApp))).read(homeProvider.notifier).relist();
        await frames(tester);
      }

      await relists(_sent(id: 2, slateId: _firstSlate, status: TxStatus.awaitingConfirmation, repostable: true));
      expect(find.text(_l.slateNotPostedTitle), findsOneWidget);
      expect(find.text(_l.deskFinPosting), findsNothing);
      await relists(_sent(id: 2, slateId: _firstSlate, status: TxStatus.awaitingConfirmation));
      expect(find.text(_l.deskIpSent), findsOneWidget);
      await close(tester);
    });
  });

  group('a request finished while the list still shows it unpaid', () {
    Future<void> finished(WidgetTester tester, FakeEpic1 wallet) async {
      fake = session.epic1Fake = wallet;
      await pump(tester);
      await makeCode(tester, 'request');
      session.transactionsValue = [_openRequest()];
      await ProviderScope.containerOf(tester.element(find.byType(MaterialApp))).read(homeProvider.notifier).relist();
      fake.answerCode(_firstSlate);
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      await press(tester, _l.deskIpMatches);
      expect(find.text(_l.paymentReceiving), findsNothing);
    }

    testWidgets('and not taken by the network says so', (tester) async {
      await finished(tester, _NotPosted());
      expect(find.text(_l.slateNotPostedTitle), findsOneWidget);
      await close(tester);
    });

    testWidgets('and still being posted says so', (tester) async {
      await finished(tester, _Posting());
      expect(find.text(_l.deskFinPosting), findsOneWidget);
      await close(tester);
    });
  });

  test('a finish is asked again only after an error the core gives before the payment is stored', () {
    // The node went offline before the post, the code was removed meanwhile, or an earlier finish
    // had stored the payment.
    for (final kind in [
      WalletErrorKind.networkOff,
      WalletErrorKind.codeExpired,
      WalletErrorKind.paymentExpired,
      WalletErrorKind.invalidSlate,
      WalletErrorKind.invoiceAlreadyPaid,
    ]) {
      expect(finishMayStand(WalletError(kind: kind, message: 'x')), isTrue, reason: kind.name);
    }
    for (final kind in [
      WalletErrorKind.nodeUnreachable,
      WalletErrorKind.invoiceChanged,
      WalletErrorKind.amountMismatch,
      WalletErrorKind.invoiceLockedAboveTip,
      WalletErrorKind.invoiceNotForThisChain,
      WalletErrorKind.invoiceNotFound,
    ]) {
      expect(finishMayStand(WalletError(kind: kind, message: 'x')), isFalse, reason: kind.name);
    }
  });

  for (final entry in ['pay', 'request']) {
    group('Matches that fails, $entry:', () {
      Future<void> fails(WidgetTester tester, WalletErrorKind kind) async {
        await pump(tester);
        await noPin(tester);
        await makeCode(tester, entry);
        session.transactionsValue = [_sent(id: 2, slateId: _firstSlate, status: TxStatus.awaitingConfirmation, repostable: true)];
        fake.answerCode(_firstSlate);
        await frames(tester, n: 2, step: inPersonPollEveryForTest);
        fake.failNext = WalletError(kind: kind, message: 'disk full');
        await press(tester, _l.deskIpMatches);
      }

      /// No question and no second code: only the way to the payment, and Close.
      Future<void> endsThere(WidgetTester tester) async {
        expect(find.text(_l.deskIpDifferent), findsNothing);
        expect(find.text(_l.deskIpMatches), findsNothing);
        expect(find.text(_l.deskE1ShowNewCode), findsNothing);
        expect(find.text(_l.deskE1PaymentStopped), findsNothing);
        expect(find.text(_l.commonClose), findsOneWidget);
        expect(_raw, findsNothing);
        await press(tester, _l.slateOpenPayment);
        await frames(tester);
        expect(tester.widget<TxDetailsScreen>(find.byType(TxDetailsScreen)).txKey, session.transactionsValue.single.key);
        await close(tester);
      }

      for (final (kind, text) in [(WalletErrorKind.notPosted, _l.errorNotPosted), (WalletErrorKind.inputsReorged, _l.errorInputsReorged)]) {
        testWidgets('${kind.name} is stored: its text, and the way to it', (tester) async {
          await fails(tester, kind);
          expect(find.text(text), findsOneWidget);
          await endsThere(tester);
        });
      }

      for (final kind in [WalletErrorKind.networkOff, WalletErrorKind.codeExpired]) {
        testWidgets('${kind.name} may come after it is stored: ends there', (tester) async {
          await fails(tester, kind);
          expect(find.textContaining(_l.deskSendNotConfirmed), entry == 'pay' ? findsOneWidget : findsNothing);
          await endsThere(tester);
        });
      }

      testWidgets('an error that does not tell whether it is stored ends there too', (tester) async {
        await fails(tester, WalletErrorKind.io);
        expect(find.textContaining(_l.deskSendNotConfirmed), entry == 'pay' ? findsOneWidget : findsNothing);
        await endsThere(tester);
      });

      testWidgets('an error raised before anything is stored asks again', (tester) async {
        await fails(tester, WalletErrorKind.nodeUnreachable);
        expect(find.text(_l.deskIpDifferent), findsOneWidget);
        expect(find.text(_l.deskIpMatches), findsOneWidget);
        expect(find.text(_l.slateOpenPayment), findsNothing);
        await close(tester);
      });
    });
  }

  group('an error that does not name the payment it left', () {
    void unnamed() => fake = session.epic1Fake = _Unnamed()
      ..stores = (amount) => session.transactionsValue = [_sent(id: 9, amount: amount), ...session.transactionsValue];

    testWidgets('Make code: it waits in Activity, and no second one is made', (tester) async {
      unnamed();
      await pump(tester);
      await noPin(tester);
      await makeCode(tester, 'pay');
      expect(_waits, findsOneWidget);
      expect(_raw, findsNothing);
      await press(tester, _l.deskIpMakeCode);
      expect(fake.calls.where((c) => c == 'inPersonSend'), hasLength(1));
      await close(tester);
    });

    testWidgets('Pay: it waits in Activity, and no second one is made', (tester) async {
      unnamed();
      await pump(tester);
      await noPin(tester);
      unawaited(openInPersonText(tester.element(find.text('pay')), base64Url.encode([InPersonStage.request.index, ...List.filled(32, 7)])));
      await frames(tester);
      await press(tester, _l.deskIpPayButton);
      expect(_waits, findsOneWidget);
      expect(_raw, findsNothing);
      await press(tester, _l.deskIpPayButton);
      expect(fake.calls.where((c) => c == 'inPersonPay'), hasLength(1));
      await close(tester);
    });
  });

  testWidgets('Pay whose wallet was locked and opened again while the PIN was asked pays nothing', (tester) async {
    await pump(tester);
    unawaited(openInPersonText(tester.element(find.text('pay')), base64Url.encode([InPersonStage.request.index, ...List.filled(32, 7)])));
    await frames(tester);
    await press(tester, _l.deskIpPayButton);
    expect(pinAsked, findsOneWidget);
    final other = FakeWalletSession();
    allowPinCheck(other);
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp))).read(sessionProvider.notifier)
      ..lock()
      ..unlocked(other);
    await answerPin(tester, settle: false);
    await frames(tester);
    expect(pinAsked, findsNothing);
    expect(fake.calls, isNot(contains('inPersonPay')));
    expect(other.epic1Fake.calls, isNot(contains('inPersonPay')));
    await close(tester);
  });

  testWidgets('Make code at a fee that rose makes none: the new fee shows, and the next press makes one', (tester) async {
    await pump(tester);
    await noPin(tester);
    await tester.tap(find.text('pay'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(inPersonAmountKey), '1.5');
    await frames(tester);
    final risen = fake.builtFee = session.fee + BigInt.from(300000);
    await press(tester, _l.deskIpMakeCode);
    expect(fake.approvedTx, isEmpty);
    expect(find.text(_l.errorFeeAboveMaximum(epicExact(_l, risen))), findsOneWidget);
    await press(tester, _l.deskIpMakeCode);
    expect(fake.approvedTx, hasLength(1));
    expect(fake.approvals.map((a) => a!.maxFee), [session.fee, risen]);
    expect(fake.approvals.map((a) => a!.slateId).toSet(), hasLength(1));
    await close(tester);
  });

  testWidgets('Pay of a request code at a fee that rose pays nothing: the new fee shows, and the next press pays', (tester) async {
    await pump(tester);
    await noPin(tester);
    unawaited(openInPersonText(tester.element(find.text('pay')), base64Url.encode([InPersonStage.request.index, ...List.filled(32, 7)])));
    await frames(tester);
    expect(find.text('${_l.txDetailsFee}: ${epicExact(_l, fake.inPersonFee!)}'), findsOneWidget, reason: 'the fee is on the review');
    final risen = fake.builtFee = fake.inPersonFee! + BigInt.from(300000);
    await press(tester, _l.deskIpPayButton);
    expect(find.text(_l.deskIpPayButton), findsOneWidget, reason: 'still the review');
    expect(find.text(_l.errorFeeAboveMaximum(epicExact(_l, risen))), findsOneWidget);
    await press(tester, _l.deskIpPayButton);
    expect(fake.approvals.map((a) => a!.maxFee), [BigInt.from(700000), risen]);
    expect(find.text(_l.deskIpPayButton), findsNothing);
    await close(tester);
  });

  testWidgets('Pay of a request code waits for its fee', (tester) async {
    fake.inPersonFee = null;
    session.feeError = const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'no node');
    await pump(tester);
    await noPin(tester);
    unawaited(openInPersonText(tester.element(find.text('pay')), base64Url.encode([InPersonStage.request.index, ...List.filled(32, 7)])));
    await frames(tester);
    await press(tester, _l.deskIpPayButton);
    expect(fake.calls, isNot(contains('inPersonPay')));
    session.feeError = null;
    await tester.tap(find.byKey(const ValueKey('pay-fee-retry')));
    await frames(tester);
    await press(tester, _l.deskIpPayButton);
    expect(fake.calls.where((c) => c == 'inPersonPay'), hasLength(1));
    await close(tester);
  });

  testWidgets('Make code that leaves its payment stored says so, and makes no second one', (tester) async {
    await pump(tester);
    await noPin(tester);
    await tester.tap(find.text('pay'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(inPersonAmountKey), '1.5');
    await frames(tester);
    fake.failNext = _stored;
    await press(tester, _l.deskIpMakeCode);
    expect(_waits, findsOneWidget);
    await press(tester, _l.deskIpMakeCode);
    // Nor by Done in the message field.
    await tester.showKeyboard(find.byKey(inPersonMessageKey));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await frames(tester);
    expect(fake.calls.where((c) => c == 'inPersonSend'), hasLength(1));
    expect(_waits, findsOneWidget);
    await close(tester);
  });

  testWidgets('Show a new code that leaves its payment stored says so, and makes no second one', (tester) async {
    await pump(tester);
    await noPin(tester);
    await tester.tap(find.text('pay'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(inPersonAmountKey), '1.5');
    await frames(tester);
    await press(tester, _l.deskIpMakeCode);
    session.transactionsValue = [_sent(id: 2, slateId: _firstSlate)];
    fake.answerCode(_firstSlate);
    fake.answerCode(_firstSlate);
    await frames(tester, n: 2, step: inPersonPollEveryForTest);
    fake.failNext = _stored;
    await press(tester, _l.deskE1ShowNewCode);
    expect(_waits, findsOneWidget);
    await press(tester, _l.deskE1ShowNewCode);
    expect(fake.calls.where((c) => c == 'inPersonSend'), hasLength(2));
    expect(_waits, findsOneWidget);
    await close(tester);
  });

  testWidgets('Pay of a request code that leaves its payment stored says so, and pays no second time', (tester) async {
    await pump(tester);
    await noPin(tester);
    unawaited(openInPersonText(tester.element(find.text('pay')), base64Url.encode([InPersonStage.request.index, ...List.filled(32, 7)])));
    await frames(tester);
    fake.failNext = _stored;
    await press(tester, _l.deskIpPayButton);
    expect(_waits, findsOneWidget);
    await press(tester, _l.deskIpPayButton);
    expect(fake.calls.where((c) => c == 'inPersonPay'), hasLength(1));
    expect(_waits, findsOneWidget);
    await close(tester);
  });

  /// A lock or a node move in the middle ends the call, maybe after the payment was stored:
  /// both leave the wallet alone while the hold is up, as for every other payment.
  group('the auto-lock and a node move wait for', () {
    late _Noting noting;

    Future<ProviderContainer> open(WidgetTester tester) async {
      fake = session.epic1Fake = noting = _Noting();
      await pump(tester);
      final c = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
      noting.holds = () => c.read(autoLockHoldProvider);
      return c;
    }

    testWidgets('a request code made, and its payment finished', (tester) async {
      final c = await open(tester);
      await makeCode(tester, 'request');
      expect(c.read(autoLockHoldProvider), 0, reason: 'the shown code waits for the other person: that holds nothing up');
      fake.answerCode(_firstSlate);
      await frames(tester, n: 2, step: inPersonPollEveryForTest);
      await tester.tap(find.text(_l.deskIpMatches));
      await frames(tester);
      expect(noting.held, {'request': 1, 'finalize': 1});
      expect(c.read(autoLockHoldProvider), 0);
      await close(tester);
    });

    testWidgets('a send code made', (tester) async {
      final c = await open(tester);
      await makeCode(tester, 'pay');
      expect(noting.held, {'send': 1});
      expect(c.read(autoLockHoldProvider), 0);
      await close(tester);
    });

    testWidgets('a scanned answer finished', (tester) async {
      final c = await open(tester);
      await fake.inPersonRequest(amount: BigInt.from(150000000));
      noting.held.clear();
      unawaited(openScannedInPerson(tester.element(find.text('request')), Uint8List.fromList(List.filled(32, 9))));
      await frames(tester);
      await tester.tap(find.text(_l.deskIpMatches));
      await frames(tester);
      expect(noting.held, {'finalize': 1});
      expect(c.read(autoLockHoldProvider), 0);
      await close(tester);
    });

    for (final (name, stage, button) in [('pay', InPersonStage.request, _l.deskIpPayButton), ('receive', InPersonStage.send, _l.deskIpReceiveButton)]) {
      testWidgets('$name, and its answer sent', (tester) async {
        final c = await open(tester);
        await noPin(tester);
        var ends = 0;
        c.listen(autoLockHoldProvider, (_, now) => ends += now == 0 ? 1 : 0);
        unawaited(openInPersonText(tester.element(find.text('pay')), base64Url.encode([stage.index, ...List.filled(32, 7)])));
        await frames(tester);
        await press(tester, button);
        await frames(tester);
        expect(noting.held.keys, [name, 'post']);
        expect(noting.held.values, everyElement(greaterThan(0)));
        expect(ends, 1, reason: 'a node move that waited starts when the hold ends: not between the payment and its answer');
        expect(c.read(autoLockHoldProvider), 0);
        await close(tester);
      });
    }
  });

  int count(String call) => fake.calls.where((c) => c == call).length;

  group('a payment under way', () {
    late _Slow slow;

    /// Opens the code of [stage] and presses [button]; the call stays under way.
    Future<void> start(WidgetTester tester, InPersonStage stage, String button, {bool noMailbox = false}) async {
      fake = session.epic1Fake = slow = _Slow()..inPersonNoMailbox = noMailbox;
      await pump(tester);
      await noPin(tester);
      unawaited(openInPersonText(tester.element(find.text('pay')), base64Url.encode([stage.index, ...List.filled(32, 7)])));
      await frames(tester);
      await press(tester, button);
      await frames(tester);
    }

    for (final (name, stage, button) in [('pay', InPersonStage.request, _l.deskIpPayButton), ('receive', InPersonStage.send, _l.deskIpReceiveButton)]) {
      testWidgets('$name: Back keeps the page, and the answer is sent once', (tester) async {
        await start(tester, stage, button);
        await tester.binding.handlePopRoute();
        await frames(tester);
        expect(find.byType(InPersonReviewScreen), findsOneWidget);
        expect(byTip(_l.commonClose), findsNothing);
        slow.gate.complete();
        await frames(tester);
        expect(count('inPersonPost'), 1);
        expect(find.byKey(inPersonCheckKey), findsOneWidget);
        await close(tester);
      });

      testWidgets('$name: with the app in the background and no frame drawn, the answer is sent once', (tester) async {
        await start(tester, stage, button);
        for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
          tester.binding.handleAppLifecycleStateChanged(state);
        }
        slow.gate.complete();
        // Runs what waits, draws nothing.
        for (var i = 0; i < 10; i++) {
          await tester.idle();
        }
        final sent = count('inPersonPost');
        for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
          tester.binding.handleAppLifecycleStateChanged(state);
        }
        await frames(tester);
        expect(sent, 1);
        expect(count('inPersonPost'), 1);
        expect(find.byKey(inPersonCheckKey), findsOneWidget);
        await close(tester);
      }, timeout: const Timeout(Duration(seconds: 20)));

      testWidgets('$name: with the page gone, the answer is sent once', (tester) async {
        await start(tester, stage, button);
        Navigator.of(tester.element(find.byType(InPersonReviewScreen))).popUntil((r) => r.isFirst);
        await frames(tester);
        slow.gate.complete();
        await frames(tester);
        expect(count('inPersonPost'), 1);
        await close(tester);
      });
    }

    testWidgets('pay: with the page gone, an answer that was not sent is said', (tester) async {
      await start(tester, InPersonStage.request, _l.deskIpPayButton);
      slow.postError = const WalletError(kind: WalletErrorKind.transportFailed, message: 'relay closed the socket');
      final c = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
      Navigator.of(tester.element(find.byType(InPersonReviewScreen))).popUntil((r) => r.isFirst);
      await frames(tester);
      slow.gate.complete();
      await frames(tester);
      expect(c.read(noticeProvider).latest?.title, _l.deskInvPayerNotDeliveredToast);
      await close(tester);
    });

    testWidgets('with no server for the answer, Back while it pays keeps the page: the answer then shows', (tester) async {
      await start(tester, InPersonStage.request, _l.deskIpPayButton, noMailbox: true);
      await tester.binding.handlePopRoute();
      await frames(tester);
      slow.gate.complete();
      await frames(tester);
      expect(find.byKey(inPersonAnswerQrKey), findsOneWidget);
      expect(count('inPersonPost'), 0);
      await close(tester);
    });

    testWidgets('a code being made: Back keeps the page, and the code then shows', (tester) async {
      fake = session.epic1Fake = slow = _Slow();
      await pump(tester);
      await noPin(tester);
      await tester.tap(find.text('pay'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(inPersonAmountKey), '1.5');
      await frames(tester);
      await tester.tap(find.text(_l.deskIpMakeCode));
      await frames(tester);
      await tester.binding.handlePopRoute();
      await frames(tester);
      expect(find.byType(InPersonFormScreen), findsOneWidget);
      slow.gate.complete();
      await frames(tester);
      expect(find.byType(InPersonCodeScreen), findsOneWidget);
      await close(tester);
    });

    testWidgets('an answer cut off by a lock does not read as a cancelled payment', (tester) async {
      await start(tester, InPersonStage.request, _l.deskIpPayButton);
      final hold = slow.inPersonPostHold = Completer<void>();
      slow.gate.complete();
      await frames(tester);
      expect(count('inPersonPost'), 1);
      slow.postError = const WalletError(kind: WalletErrorKind.cancelled, message: 'the session closed');
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp))).read(sessionProvider.notifier).lock();
      hold.complete();
      await frames(tester);
      expect(find.text(_l.deskIpAnswerUnsent), findsOneWidget);
      await close(tester);
    });
  });

  /// Opens the pasted send code [fill] and presses Receive.
  Future<void> receive(WidgetTester tester, {int fill = 7}) async {
    final code = base64Url.encode([InPersonStage.send.index, ...List.filled(32, fill)]);
    openInPersonText(tester.element(find.text('request')), code);
    await frames(tester);
    await tester.tap(find.text(_l.deskIpReceiveButton));
    await frames(tester);
  }

  /// Opens the status line's sheet.
  Future<void> details(WidgetTester tester) async {
    await tester.tap(find.byKey(inPersonOnlineKey));
    await frames(tester, n: 4);
    expect(find.text(_l.deskIpOnlineTitle), findsOneWidget);
  }

  testWidgets('online: one status line, no Paste or Scan; the sheet; the answer comes back', (tester) async {
    await pump(tester);
    await makeCode(tester, 'request');
    expect(find.byKey(inPersonOnlineKey), findsOneWidget);
    expect(find.text(_l.deskIpOnlineLine('relay.example.invalid')), findsOneWidget);
    expect(find.text(_l.deskIpWaiting), findsNothing);
    expect(find.text(_l.deskIpPasteAnswer), findsNothing);
    expect(find.text(_l.deskIpScanAnswer), findsNothing);
    await details(tester);
    expect(find.text('relay.example.invalid'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(inPersonOnlineStepKey)).data, _l.deskIpWaiting);
    expect(find.byKey(inPersonOnlineCancelKey), findsOneWidget);
    fake.answerCode(_firstSlate);
    await frames(tester, n: 2, step: inPersonPollEveryForTest);
    // The sheet follows: received, nothing left to cancel.
    expect(tester.widget<Text>(find.byKey(inPersonOnlineStepKey)).data, _l.deskIpStepReceived);
    expect(find.byKey(inPersonOnlineCancelKey), findsNothing);
    await tester.tap(find.text(_l.commonClose).last);
    await frames(tester, n: 4);
    expect(find.text(_l.deskIpCheckPayer('4821')), findsOneWidget);
    expect(find.byKey(inPersonOnlineKey), findsNothing);
    await close(tester);
  });

  testWidgets('online: the server down twice says so and brings Paste and Scan back; it keeps asking', (tester) async {
    fake.inPersonServerDown = true;
    await pump(tester);
    await makeCode(tester, 'request');
    await frames(tester, n: 1, step: inPersonPollEveryForTest);
    expect(find.text(_l.deskIpPasteAnswer), findsNothing);
    await frames(tester, n: 1, step: inPersonPollEveryForTest);
    expect(find.text(_l.deskIpOnlineDown), findsOneWidget);
    expect(find.text(_l.deskIpPasteAnswer), findsOneWidget);
    expect(find.text(_l.deskIpScanAnswer), findsOneWidget);
    fake.inPersonServerDown = false;
    fake.answerCode(_firstSlate);
    await frames(tester, n: 2, step: inPersonPollEveryForTest);
    expect(find.text(_l.deskIpCheckPayer('4821')), findsOneWidget);
    await close(tester);
  });

  testWidgets('cancel online reply: Paste and Scan come back, a late online answer is left, one finish', (tester) async {
    await pump(tester);
    await makeCode(tester, 'pay');
    await details(tester);
    expect(find.text(_l.deskIpOnlineCancelCode), findsOneWidget);
    await tester.tap(find.byKey(inPersonOnlineCancelKey));
    await frames(tester, n: 4);
    expect(find.byKey(inPersonOnlineKey), findsNothing);
    expect(find.text(_l.deskIpWaiting), findsOneWidget);
    expect(find.text(_l.deskIpPasteAnswer), findsOneWidget);
    final asks = count('inPersonAnswers');
    // The answer reaches the server after the cancel: nobody asks for it.
    fake.answerCode(_firstSlate);
    await frames(tester, n: 2, step: inPersonPollEveryForTest);
    expect(count('inPersonAnswers'), asks);
    expect(find.text(_l.deskIpCheckOther('4821')), findsNothing);
    // The same answer pasted: LEPIC's one record of it.
    fake.inPersonTakeKnown = true;
    clipboard(tester, 'BEGINEPICTX. answer. ENDEPICTX.');
    await tester.tap(find.text(_l.deskIpPasteAnswer));
    await frames(tester);
    expect(find.text(_l.deskIpCheckOther('4821')), findsOneWidget);
    await tester.tap(find.text(_l.deskIpMatches));
    await frames(tester);
    expect(find.text(_l.deskIpSent), findsWidgets);
    expect(count('inPersonFinalize'), 1);
    await close(tester);
  });

  testWidgets('an answer that lands while the cancel is pressed is left', (tester) async {
    final made = await fake.inPersonRequest(amount: BigInt.from(150000000));
    final watch = InPersonCodeWatch(wallet: fake, stage: InPersonStage.request, amount: BigInt.from(150000000), made: made);
    fake.answerCode(made.slateId);
    final asking = watch.poll();
    watch.cancelOnline();
    await asking;
    expect(watch.phase, InPersonPhase.waiting);
    expect(watch.step, InPersonOnlineStep.cancelled);
    expect(watch.manual, isTrue);
    watch.dispose();
  });

  for (final (name, ask) in [
    ('asked online', (InPersonCodeWatch w) => w.poll()),
    ('pasted', (InPersonCodeWatch w) => w.take('BEGINEPICTX. answer. ENDEPICTX.')),
  ]) {
    for (final failed in [false, true]) {
      testWidgets('an answer $name that finds the code expired after ${failed ? 'a finish that failed' : 'the finish'} changes nothing', (tester) async {
        final slow = _LateExpiry();
        final made = await slow.inPersonRequest(amount: BigInt.from(150000000));
        final watch = InPersonCodeWatch(wallet: slow, stage: InPersonStage.request, amount: BigInt.from(150000000), made: made);
        slow
          ..answerCode(made.slateId)
          ..inPersonTakeKnown = true
          ..late = true;
        final asking = ask(watch);
        await tester.pump();
        slow.late = false;
        expect(await watch.take('BEGINEPICTX. answer. ENDEPICTX.'), isTrue);
        if (failed) slow.failNext = const WalletError(kind: WalletErrorKind.notPosted, message: 'x');
        await watch.matches();
        final end = failed ? InPersonPhase.stored : InPersonPhase.done;
        expect(watch.phase, end);
        slow.gate.complete();
        await asking;
        expect(watch.phase, end);
        watch.dispose();
      });
    }
  }

  testWidgets('a paste after the online answer is the same answer: nothing changes, one finish', (tester) async {
    final made = await fake.inPersonRequest(amount: BigInt.from(150000000));
    final watch = InPersonCodeWatch(wallet: fake, stage: InPersonStage.request, amount: BigInt.from(150000000), made: made);
    fake.answerCode(made.slateId);
    await watch.poll();
    expect(watch.phase, InPersonPhase.check);
    expect(watch.step, InPersonOnlineStep.received);
    expect(watch.manual, isTrue);
    expect(watch.online, isFalse);
    fake.inPersonTakeKnown = true;
    expect(await watch.take('BEGINEPICTX. answer. ENDEPICTX.'), isTrue);
    expect(watch.phase, InPersonPhase.check);
    expect(watch.checkCode, '4821');
    await watch.matches();
    expect(watch.phase, InPersonPhase.done);
    expect(count('inPersonFinalize'), 1);
    watch.dispose();
  });

  testWidgets('answering online: Sending in place of the QR; a failed post shows the answer; Retry posts', (tester) async {
    final hold = fake.inPersonPostHold = Completer<void>();
    await pump(tester);
    await receive(tester);
    expect(find.text(_l.deskIpOnlineSending), findsOneWidget);
    expect(find.byKey(inPersonAnswerQrKey), findsNothing);
    expect(find.text(_l.deskIpAnswerLead), findsNothing);
    fake.inPersonServerDown = true;
    hold.complete();
    await frames(tester);
    expect(find.text(_l.deskIpAnswerUnsent), findsOneWidget);
    expect(find.text(_l.deskIpAnswerLead), findsOneWidget);
    expect(find.byKey(inPersonAnswerQrKey), findsOneWidget);
    expect(find.byKey(inPersonOnlineKey), findsNothing);
    fake.inPersonServerDown = false;
    await tester.tap(find.text(_l.commonRetry));
    await frames(tester);
    expect(find.byKey(inPersonCheckKey), findsOneWidget);
    expect(find.text(_l.deskIpAnswerLead), findsNothing);
    expect(count('inPersonPost'), 2);
    await close(tester);
  });

  testWidgets('answering online: Cancel while sending shows the answer; a late check code still shows', (tester) async {
    final hold = fake.inPersonPostHold = Completer<void>();
    await pump(tester);
    await receive(tester);
    await details(tester);
    expect(tester.widget<Text>(find.byKey(inPersonOnlineStepKey)).data, _l.deskIpStepPosting);
    expect(find.text(_l.deskIpOnlineCancelAnswer), findsOneWidget);
    await tester.tap(find.byKey(inPersonOnlineCancelKey));
    await frames(tester, n: 4);
    expect(find.text(_l.deskIpAnswerLead), findsOneWidget);
    expect(find.byKey(inPersonAnswerQrKey), findsOneWidget);
    expect(find.byKey(inPersonOnlineKey), findsNothing);
    hold.complete();
    await frames(tester);
    expect(find.byKey(inPersonCheckKey), findsOneWidget);
    expect(find.text(_l.deskIpAnswerLead), findsOneWidget);
    await close(tester);
  });

  testWidgets('answering with no Epicbox server: the answer QR at once, no post, no status line', (tester) async {
    fake.inPersonNoMailbox = true;
    await pump(tester);
    await receive(tester);
    expect(find.text(_l.deskIpAnswerLead), findsOneWidget);
    expect(find.byKey(inPersonAnswerQrKey), findsOneWidget);
    expect(find.byKey(inPersonOnlineKey), findsNothing);
    expect(fake.calls, isNot(contains('inPersonPost')));
    await close(tester);
  });

  /// The app ended between the payment and the post of its answer, or the post failed and the
  /// page was closed: LEPIC sends again only an answer that was posted once.
  group('a request paid before, opened again', () {
    late _PaidBefore paid;

    Future<void> openRequest(WidgetTester tester) async {
      await pump(tester);
      await noPin(tester);
      unawaited(openInPersonText(tester.element(find.text('pay')), base64Url.encode([InPersonStage.request.index, ...List.filled(32, 7)])));
      await frames(tester);
    }

    /// Opens the request of the first slate and pays it; [rows] are in the list only then, as
    /// for a payment made while its review was open.
    Future<void> payAgain(WidgetTester tester, List<TxEntry> rows) async {
      await openRequest(tester);
      session.transactionsValue = rows;
      await press(tester, _l.deskIpPayButton);
    }

    setUp(() => fake = session.epic1Fake = paid = _PaidBefore());

    TxEntry row({String slateId = _firstSlate, BigInt? amount, TxStatus status = TxStatus.awaitingRecipient}) =>
        _sent(id: 5, slateId: slateId, amount: amount ?? BigInt.from(100000000), status: status);

    testWidgets('its answer is sent, and the check code shows', (tester) async {
      await payAgain(tester, [row()]);
      expect(paid.posted, [_firstSlate]);
      expect(find.byKey(inPersonCheckKey), findsOneWidget);
      expect(find.text(_l.deskInvPayerAlreadyAnswered), findsNothing);
      expect(count('inPersonPay'), 1);
      await close(tester);
    });

    for (final (what, after, says) in [
      ('in a block', () => row(status: TxStatus.confirmed), _l.paymentSent),
      ('cancelled', () => row(status: TxStatus.cancelled), _l.deskCoCancelled),
      ('being recovered', () => copyTx(row(), note: null, recovery: const TxRecovery(state: RecoveryState.posted, needed: 10)), _l.txDetailsRecoveryWaiting),
    ]) {
      testWidgets('once it is $what the check code gives way to that', (tester) async {
        await payAgain(tester, [row()]);
        expect(find.byKey(inPersonCheckKey), findsOneWidget);
        final home = ProviderScope.containerOf(tester.element(find.byKey(inPersonCheckKey))).read(homeProvider.notifier);
        // A refresh that changes nothing keeps it.
        await home.relist();
        await frames(tester);
        expect(find.byKey(inPersonCheckKey), findsOneWidget);
        session.transactionsValue = [after()];
        await home.relist();
        await frames(tester);
        expect(find.byKey(inPersonCheckKey), findsNothing);
        expect(find.textContaining(says), findsWidgets);
        await close(tester);
      });
    }

    testWidgets('paid to a shop, now a request that names none: the refusal stands, nothing is sent', (tester) async {
      const shop = CheckoutMark(domain: 'shop.example');
      await paid.checkoutLog.markCheckout(_firstSlate, shop);
      await payAgain(tester, [row()]);
      expect(paid.posted, isEmpty);
      expect(find.byKey(inPersonCheckKey), findsNothing);
      expect(find.text(_l.deskInvPayerAlreadyAnswered), findsOneWidget);
      expect(paid.checkoutLog.book.checkouts[_firstSlate], shop);
      await close(tester);
    });

    testWidgets('while it is sent and when that fails: Retry, and no code the wallet cannot show', (tester) async {
      final hold = paid.inPersonPostHold = Completer<void>();
      await payAgain(tester, [row()]);
      expect(find.text(_l.deskIpOnlineSending), findsOneWidget);
      // Its sheet would offer to show the answer instead.
      expect(find.byKey(inPersonOnlineKey), findsNothing);
      paid.inPersonServerDown = true;
      hold.complete();
      await frames(tester);
      expect(find.text(_l.deskIpAnswerUnsent), findsOneWidget);
      expect(find.byKey(inPersonAnswerQrKey), findsNothing);
      expect(find.text(_l.deskIpAnswerLead), findsNothing);
      paid.inPersonServerDown = false;
      await press(tester, _l.commonRetry);
      expect(paid.posted, [_firstSlate, _firstSlate]);
      expect(find.byKey(inPersonCheckKey), findsOneWidget);
      await close(tester);
    });

    for (final (what, rows) in [
      ('confirmed', () => [row(status: TxStatus.confirmed)]),
      ('cancelled', () => [row(status: TxStatus.cancelled)]),
      ('of another amount', () => [row(amount: BigInt.from(200000000))]),
      ('not in the list', () => [row(slateId: 'another')]),
    ]) {
      testWidgets('one $what: already paid, and nothing is sent', (tester) async {
        await payAgain(tester, rows());
        expect(find.text(_l.deskInvPayerAlreadyAnswered), findsOneWidget);
        expect(paid.posted, isEmpty);
        await close(tester);
      });
    }

    group('its payment is in the list', () {
      TxEntry stored({TxDelivery? delivery}) => fakeTx(
        id: 5,
        slateId: _firstSlate,
        kind: TxKind.sent,
        status: TxStatus.awaitingRecipient,
        amountDebited: BigInt.from(100700000),
        fee: BigInt.from(700000),
        numInputs: 1,
        cancellable: true,
        flow: TxFlow.invoice,
        epic1Via: Epic1Via.inPerson,
        delivery: delivery,
      );

      /// Its page, by the code; no review, whose fee is asked over coins the payment holds.
      Future<void> openPage(WidgetTester tester, {TxDelivery? delivery}) async {
        session.transactionsValue = [stored(delivery: delivery)];
        await openRequest(tester);
        expect(find.byType(TxDetailsScreen), findsOneWidget);
        expect(find.text(_l.deskIpPayButton), findsNothing);
        await tester.scrollUntilVisible(find.byKey(inPersonSendAgainKey), 200, scrollable: find.byType(Scrollable).first);
      }

      testWidgets('the code opens it: not delivered, and Send again shows the check code', (tester) async {
        await openPage(tester);
        expect(find.text(_l.deskIpAnswerUnsent), findsOneWidget);
        expect(find.text(_l.reqAnswerWaitingHelp), findsNothing);
        await press(tester, _l.txDetailsSendAgain);
        expect(paid.posted, [_firstSlate]);
        expect(find.byKey(inPersonCheckKey), findsOneWidget);
        expect(count('inPersonPay'), 0);
        await close(tester);
      });

      testWidgets('sent before: it says so', (tester) async {
        await openPage(tester, delivery: TxDelivery.sent);
        expect(find.text(_l.deskIpStepSent), findsOneWidget);
        expect(find.text(_l.deskIpAnswerUnsent), findsNothing);
        await close(tester);
      });

      testWidgets('its code named no server: Send again says so, with no Retry', (tester) async {
        await openPage(tester);
        paid.failNext = const WalletError(kind: WalletErrorKind.inPersonNoMailbox, message: 'the code names no reply mailbox');
        await press(tester, _l.txDetailsSendAgain);
        expect(find.text(_l.deskIpNoServer), findsOneWidget);
        expect(find.text(_l.commonRetry), findsNothing);
        await close(tester);
      });
    });

    testWidgets('a request that names no server: already paid, and nothing is sent', (tester) async {
      paid.inPersonNoMailbox = true;
      await payAgain(tester, [row()]);
      expect(find.text(_l.deskInvPayerAlreadyAnswered), findsOneWidget);
      expect(paid.posted, isEmpty);
      await close(tester);
    });
  });

  testWidgets('an expired code says so', (tester) async {
    await pump(tester);
    final code = base64Url.encode([InPersonStage.request.index, ...List.filled(32, 9)]);
    fake.failNext = const WalletError(kind: WalletErrorKind.codeExpired, message: 'expired');
    final context = tester.element(find.text('request'));
    openInPersonText(context, code);
    await frames(tester);
    expect(find.text(_l.deskE1ErrCodeExpired), findsOneWidget);
    await close(tester);
  });
}

/// One poll interval and a little.
const inPersonPollEveryForTest = Duration(milliseconds: 3100);
