// SPDX-License-Identifier: Apache-2.0
// Send and Receive (desktop): Send has no method strip, the address decides the method line, and
// Review leads to the password and the Payment sent modal, whose line follows the payment (a
// declined send says so) and whose method is Epicmail for a relay the status site marks. Receive
// has its switch and the Payment files card with one Open.
import 'dart:convert' show utf8;
import 'dart:typed_data' show Uint8List;

import 'package:epic_wallet/src/desktop/data/files.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/receive_screen.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/send_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/known_relays.dart' show recipientRelay;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/trust_ids.dart';
import 'package:epic_wallet/src/ui/epic1/epic1_sealed.dart' show epic1SealedKey;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'review_password.dart';

final _l = englishStrings;

class _Wallet extends MockDeskWallet {
  _Wallet() : super(delay: Duration.zero);

  final List<SendRequest> sent = [];

  /// Once set, the send still waiting for its recipient is listed as cancelled, declined by its
  /// receiver: the core's word after a `declined` notice.
  bool declined = false;

  /// Once set, the status site lists the relay of [_to] with its Epicmail mark.
  bool epicmail = false;

  /// Once set, signing a payment file answers as LEPIC does for one signed before.
  bool repeated = false;

  /// Once set, signing refuses with the two-sentence "not sent here" refusal.
  bool refuse = false;

  @override
  Future<ReceivedFile> receiveFile(String fileName) async {
    if (refuse) throw DeskError.l10n((l) => l.slateRefusedNotSent, fileRefusalNamed: true);
    final r = await super.receiveFile(fileName);
    return ReceivedFile(r.tx, r.response, repeated: repeated);
  }

  @override
  Future<List<EpicboxServer>> epicboxes() async => [
    ...await super.epicboxes(),
    if (epicmail) EpicboxServer(domain: recipientRelay(_to)!.host, epicmail: true),
  ];

  @override
  Future<SendResult> send(SendRequest request) {
    sent.add(request);
    return super.send(request);
  }

  @override
  Future<List<Tx>> transactions() async {
    final rows = await super.transactions();
    if (!declined) return rows;
    return [
      for (final t in rows)
        if (!t.incoming && t.state == TxState.waitingRecipient)
          Tx(id: t.id, slateId: t.slateId, direction: t.direction, state: TxState.cancelled, method: t.method, amount: t.amount, fee: t.fee, created: t.created, counterparty: t.counterparty, receiverDeclined: true)
        else
          t,
    ];
  }
}

const _to = 'esYb3kq9TzWmR8uPfVc2LdN6hJx4gA7sKeQ1oBnC5vD9rHtF3w@epicbox.epiccash.com';

/// The last [_pump]'s state, for a test that changes the wallet under the page.
late ProviderContainer _container;

Future<_Wallet> _pump(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(1280, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final wallet = _Wallet();
  final container = _container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(wallet)]);
  addTearDown(container.dispose);
  await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: Scaffold(body: screen)),
    ),
  );
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle();
  }
  return wallet;
}

/// Review, then the password the send asks for, then the confirm.
/// Opens the review and sends; [atReview] checks the review dialog before the send.
Future<void> _reviewAndSend(WidgetTester tester, {void Function()? atReview}) async {
  await tester.ensureVisible(find.widgetWithText(EButton, _l.deskSendReview));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(EButton, _l.deskSendReview));
  await tester.pumpAndSettle();
  expect(find.text(_l.deskSendReviewTitle), findsOneWidget);
  atReview?.call();
  await tester.enterText(find.descendant(of: find.widgetWithText(EField, _l.deskSendPassword), matching: find.byType(TextField)), 'secret-pass');
  await tester.pump();
  await tester.tap(find.byWidgetPredicate((w) => w is EButton && w.semanticsId == TrustIds.sendConfirm));
  await pumpSent(tester);
}

final _sent = find.byKey(const ValueKey('payment-sent'));

/// [text] on the Payment sent modal's status line.
Finder _now(String text) => find.descendant(of: find.byKey(const ValueKey('payment-sent-now')), matching: find.text(text));

SendScreen _send() => SendScreen(arg: SendArgs(recipient: _to, amount: '1', epicboxHealth: ServiceHealth.ok));

void main() {
  testWidgets('Send: no method strip, the method line follows the address, Review sends', (tester) async {
    final wallet = await _pump(tester, _send());
    expect(find.byType(ESegmented<TxMethod?>), findsNothing);
    expect(find.text('Payment method'), findsNothing);
    expect(find.byKey(const ValueKey('send-route-epicbox')), findsOneWidget);
    await _reviewAndSend(tester);
    expect(wallet.sent, hasLength(1));
    expect(wallet.sent.single.method, TxMethod.epicbox);
    // The Payment sent modal over the emptied form: the address short, the method, the amount.
    expect(_sent, findsOneWidget);
    expect(find.descendant(of: _sent, matching: find.text(_l.deskPaySentTitle)), findsOneWidget);
    expect(find.descendant(of: _sent, matching: find.text(_l.methodEpicbox)), findsOneWidget);
    expect(find.descendant(of: _sent, matching: find.byType(EShortAddress)), findsOneWidget);
    expect(_now(_l.deskPaySentWaiting), findsOneWidget);
    expect(find.descendant(of: _sent, matching: find.byKey(epic1SealedKey)), findsNothing, reason: 'a plain Epicbox payment is not sealed');
    expect(find.byKey(const ValueKey('send-route-epicbox')), findsNothing, reason: 'To is empty again');

    // Done closes it; the form is ready for the next payment.
    await tester.tap(find.byKey(const ValueKey('payment-sent-done')));
    await tester.pumpAndSettle();
    expect(_sent, findsNothing);
    expect(find.widgetWithText(EButton, _l.deskSendReview), findsOneWidget);
  });

  testWidgets('an Epicbox payment through a relay the status site marks is named Epicmail', (tester) async {
    final wallet = await _pump(tester, _send());
    final via = find.byKey(const ValueKey('send-summary-via'));
    expect(find.descendant(of: via, matching: find.text(_l.methodEpicbox)), findsOneWidget);
    expect(find.descendant(of: via, matching: find.byIcon(EIcons.epicbox)), findsNothing);

    wallet.epicmail = true;
    await tester.runAsync(() => _container.read(deskProvider.notifier).refresh());
    await tester.pumpAndSettle();
    expect(find.descendant(of: via, matching: find.text(_l.relayNameEpicmail)), findsOneWidget);
    expect(find.descendant(of: via, matching: find.byIcon(EIcons.epicbox)), findsOneWidget);
    // The line under the address names it the same way.
    final route = find.byKey(const ValueKey('send-route-epicbox'));
    expect(find.descendant(of: route, matching: find.text(_l.relayNameEpicmail)), findsOneWidget);
    expect(find.descendant(of: route, matching: find.text(_l.methodEpicbox)), findsNothing);

    await _reviewAndSend(
      tester,
      atReview: () {
        // Check and send's Via row too.
        final reviewVia = find.byKey(const ValueKey('send-review-via'));
        expect(find.descendant(of: reviewVia, matching: find.text(_l.relayNameEpicmail)), findsOneWidget);
        expect(find.descendant(of: reviewVia, matching: find.text(_l.methodEpicbox)), findsNothing);
      },
    );
    expect(find.descendant(of: _sent, matching: find.text(_l.relayNameEpicmail)), findsOneWidget);
    expect(find.descendant(of: _sent, matching: find.text(_l.methodEpicbox)), findsNothing);
  });

  testWidgets('View in Activity in the modal goes to the payment', (tester) async {
    await _pump(tester, _send());
    await _reviewAndSend(tester);
    await tester.tap(find.byKey(const ValueKey('payment-sent-activity')));
    await tester.pumpAndSettle();
    expect(_sent, findsNothing);
    final at = _container.read(deskNavProvider);
    expect(at.route, DeskRoute.activity);
    expect(at.arg, isA<int>());
  });

  testWidgets('a send its receiver declines: the modal says Declined by the receiver', (tester) async {
    final wallet = await _pump(tester, _send());
    await _reviewAndSend(tester);
    expect(_now(_l.deskPaySentWaiting), findsOneWidget);
    // The receiver's `declined` notice: the core cancelled the send, the list says so.
    wallet.declined = true;
    await tester.runAsync(() => _container.read(deskProvider.notifier).refresh());
    await tester.pumpAndSettle();
    expect(_now(_l.txStatusReceiverDeclined), findsOneWidget);
    expect(find.descendant(of: _sent, matching: find.byType(ESpinner)), findsNothing);
    // The way on stays: the row under Activity, and Done.
    expect(find.widgetWithText(EButton, _l.deskSendViewTx), findsOneWidget);
    expect(find.widgetWithText(EButton, _l.commonDone), findsOneWidget);
  });

  testWidgets('Receive: the switch and the Payment files card with one Open for every file', (tester) async {
    await _pump(tester, const ReceiveScreen());
    expect(find.byKey(const ValueKey('rx-switch-epicbox')), findsOneWidget);
    expect(find.text(_l.deskRecvFiles), findsOneWidget);
    expect(find.byKey(const ValueKey('rx-files-open')), findsOneWidget);
    expect(find.text(_l.postFinishedTitle), findsNothing);
    expect(find.textContaining('closed'), findsNothing);
  });

  /// Opens one payment file ([_pay]) through the card's Open and lets the signing finish.
  Future<void> openPayment(WidgetTester tester, _Wallet wallet) async {
    await tester.tap(find.byKey(const ValueKey('rx-files-open')));
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('Receive card: a payment file signed before says Signed before', (tester) async {
    final w = await _pumpFiles(tester);
    w.repeated = true;
    await openPayment(tester, w);
    expect(find.textContaining('Signed before. Response saved again to'), findsWidgets);
    expect(find.textContaining('Signed. Response saved to'), findsNothing);
  });

  testWidgets('Receive card: a two-sentence refusal keeps its final period', (tester) async {
    final w = await _pumpFiles(tester);
    w.refuse = true;
    await openPayment(tester, w);
    expect(find.textContaining(_l.slateRefusedNotSent), findsOneWidget);
  });
}

final _pay = Uint8List.fromList(utf8.encode('{"ver":"4:3","id":"0436430c-2b02-624c-2032-570501212b00","sta":"S1"}'));

class _Pick implements DeskFiles {
  @override
  Future<String?> pickSlate({required String title}) async => null;

  @override
  Future<List<PickedSlate>> pickSlates({required String title}) async => [(name: 'pay.tx', path: 'pay.tx', bytes: _pay)];
}

Future<_Wallet> _pumpFiles(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1280, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final wallet = _Wallet();
  final container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(wallet), deskFilesProvider.overrideWithValue(_Pick())]);
  addTearDown(container.dispose);
  await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: const Scaffold(body: ReceiveScreen()))));
  await tester.pumpAndSettle();
  return wallet;
}
