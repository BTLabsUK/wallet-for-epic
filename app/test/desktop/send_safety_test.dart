// SPDX-License-Identifier: Apache-2.0
// A send that ends badly never leaves the review spinning, and never invites a second payment
// while the first may be waiting.
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/send_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sample_services.dart';
import 'review_password.dart';

final _l = englishStrings;

/// The mock wallet, with [send] and [transactions] scripted.
class _Wallet extends MockDeskWallet {
  _Wallet() : super(delay: Duration.zero);

  Object? sendThrows;
  SendResult? sendReturns;
  bool returnsOnce = false;
  bool listsFail = false;
  int sends = 0;
  final requests = <SendRequest>[];

  @override
  Future<SendResult> send(SendRequest request) async {
    sends++;
    requests.add(request);
    if (sendThrows != null) throw sendThrows!;
    final r = sendReturns;
    if (returnsOnce) sendReturns = null;
    return r ?? super.send(request);
  }

  @override
  Future<List<Tx>> transactions() async {
    if (listsFail) throw const DeskError('The wallet is locked');
    return super.transactions();
  }
}

void main() {
  late _Wallet wallet;
  late ProviderContainer container;

  setUp(() {
    wallet = _Wallet();
    container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(wallet)]);
  });

  tearDown(() => container.dispose());

  Future<void> review(WidgetTester tester, {String recipient = 'esXyz1234567890abcdefghijk@box.epic.invalid', String? message, Size size = const Size(1280, 900)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          home: Scaffold(
            body: SendScreen(
              arg: SendArgs(step: SendStep.review, recipient: recipient, amount: '1', message: message, epicboxHealth: ServiceHealth.ok),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(_l.deskSendReviewTitle), findsOneWidget);
  }

  testWidgets('a send that throws closes the review and points to Activity', (tester) async {
    wallet.sendThrows = StateError('socket closed');
    await review(tester);
    await enterReviewPassword(tester);
    await tester.tap(find.text('Send 1.0\u00a0EPIC'));
    await tester.pumpAndSettle();
    expect(find.text(_l.deskSendReviewTitle), findsNothing);
    expect(find.text(_l.deskSendNotConfirmed), findsOneWidget);
    expect(find.text('View in Activity'), findsOneWidget);
    expect(find.text(_l.deskSendReviewAgain), findsNothing);
    expect(wallet.sends, 1);
  });

  testWidgets('windows C5: View in Activity opens Activity', (tester) async {
    wallet.sendThrows = StateError('socket closed');
    await review(tester);
    await enterReviewPassword(tester);
    await tester.tap(find.text('Send 1.0\u00a0EPIC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View in Activity'));
    await tester.pump();
    expect(container.read(deskNavProvider).route, DeskRoute.activity);
  });

  testWidgets('windows C5: a file send with no folder for its file offers another folder and writes there', (tester) async {
    wallet
      ..sendReturns = SendFailed.l10n((l) => l.sendTorNothingSent(l.deskSetBackupWriteFailed), chooseFolder: true)
      ..returnsOnce = true;
    final picker = deskPickSendFolder;
    addTearDown(() => deskPickSendFolder = picker);
    deskPickSendFolder = () async => '/home/me/payments';
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          home: const Scaffold(body: SendScreen(arg: SendArgs(method: TxMethod.file, step: SendStep.review, amount: '1'))),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterReviewPassword(tester);
    await tester.tap(find.text('Send 1.0\u00a0EPIC'));
    await tester.pumpAndSettle();
    expect(find.text('The file could not be written. Choose another folder. Nothing was sent.'), findsOneWidget);
    // Nothing waits in Activity: no View in Activity, the folder instead.
    expect(find.text('View in Activity'), findsNothing);
    expect(wallet.requests.single.folder, isNull);
    await tester.tap(find.byKey(const ValueKey('send-choose-folder')));
    await tester.pumpAndSettle();
    expect(find.text(_l.deskSendReviewTitle), findsOneWidget);
    await enterReviewPassword(tester);
    await tester.tap(find.text('Send 1.0\u00a0EPIC'));
    await pumpSent(tester);
    expect(wallet.requests.last.folder, '/home/me/payments');
    expect(wallet.requests.last.method, TxMethod.file);
  });

  testWidgets('a payment waiting in Activity offers no second review', (tester) async {
    wallet.sendReturns = const SendFailed('Not delivered. The payment waits in Activity; cancel it there to free the coins.', inActivity: true);
    await review(tester);
    await enterReviewPassword(tester);
    await tester.tap(find.text('Send 1.0\u00a0EPIC'));
    await tester.pumpAndSettle();
    expect(find.text('View in Activity'), findsOneWidget);
    expect(find.text(_l.deskSendReviewAgain), findsNothing);
  });

  testWidgets('a server the app does not know is named in a warning, and the send goes on', (tester) async {
    await review(tester, recipient: 'esXyz1234567890abcdefghijk@epicbox.stackwalle');
    expect(find.text(_l.deskSendRelayUnknownTitle), findsOneWidget);
    expect(find.textContaining('epicbox.stackwalle is not a known Epicbox server'), findsOneWidget);
    await enterReviewPassword(tester);
    await tester.tap(find.text('Send 1.0\u00a0EPIC'));
    await pumpSent(tester);
    expect(wallet.sends, 1, reason: 'a warning, not a block');
  });

  testWidgets('in a small window the unknown-server warning shows and nothing runs under the password', (tester) async {
    await review(tester, recipient: 'esXyz1234567890abcdefghijk@example.com', message: 'n6-win-relay', size: const Size(803, 691));
    final password = tester.getRect(find.widgetWithText(EField, 'Password'));
    // The facts scroll in the body, which ends above the pinned password field.
    final message = find.descendant(of: find.byType(EDialog), matching: find.text('n6-win-relay'));
    final body = tester.getRect(find.ancestor(of: message, matching: find.byType(Scrollable)).first);
    expect(body.bottom, lessThanOrEqualTo(password.top));
    // The warning comes first, in view without scrolling.
    final warning = tester.getRect(find.byKey(const ValueKey('send-review-relay-unknown')));
    expect(warning.top, greaterThanOrEqualTo(body.top));
    expect(warning.bottom, lessThanOrEqualTo(body.bottom));
  });

  testWidgets('a server the app lists raises no warning', (tester) async {
    await review(tester);
    expect(find.text(_l.deskSendRelayUnknownTitle), findsNothing);
  });

  testWidgets('the server of a known service raises no warning', (tester) async {
    useSampleServices();
    await review(tester, recipient: 'esXyz1234567890abcdefghijk@$sampleRelay');
    expect(find.text(_l.deskSendRelayUnknownTitle), findsNothing);
    expect(find.textContaining('is not a known Epicbox server'), findsNothing);
  });

  testWidgets('a plain refusal still offers Review again', (tester) async {
    wallet.sendReturns = const SendFailed('Not enough EPIC');
    await review(tester);
    await enterReviewPassword(tester);
    await tester.tap(find.text('Send 1.0\u00a0EPIC'));
    await tester.pumpAndSettle();
    expect(find.text(_l.deskSendReviewAgain), findsOneWidget);
  });

  test('the send result stands when the lists cannot reload after it', () async {
    await container.read(deskProvider.notifier).refresh();
    wallet.sendReturns = const SendFailed('Not enough EPIC');
    wallet.listsFail = true;
    final c = container.read(deskProvider.notifier);
    final r = await c.send(const SendRequest(method: TxMethod.epicbox, amount: 1, to: 'x'));
    expect(r, isA<SendFailed>());
    expect(c.sending, 0);
  });

  test('a send in flight is counted, so Quit can wait', () async {
    await container.read(deskProvider.notifier).refresh();
    final c = container.read(deskProvider.notifier);
    final pending = c.send(const SendRequest(method: TxMethod.epicbox, amount: 1, to: 'x'));
    expect(c.sending, 1);
    await pending;
    expect(c.sending, 0);
  });
}
