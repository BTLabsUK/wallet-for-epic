// SPDX-License-Identifier: Apache-2.0
// Receive's code with epic1 and Legacy Epicbox both on: one card for either address, swapped
// from the switch in its head and from Show QR code among the other ways, both ways; the choice
// is kept for the next open and the next start.
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/receive_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/epic1.dart' show MailboxHealth, mailboxKey;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/payment_prefs.dart' show ReceiveCode;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'advanced_on.dart';

final _l = englishStrings;

const _epic1Card = ValueKey('e1-receive-panel');
const _epicboxPanel = ValueKey('rx-panel-epicbox');
const _epic1Panel = ValueKey('rx-panel-epic1');
const _ways = ValueKey('e1-other-ways');
const _switch = ValueKey('rx-code-switch');
const _show = ValueKey('rx-show-code');
const _epic1Code = ValueKey('rx-qr-image-epic1');
const _epicboxCode = ValueKey('rx-qr-image-epicbox');

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle();
  }
}

/// Receive over [wallet]'s settings: a new container each time, as a new start of the app.
Future<ProviderContainer> _pump(WidgetTester tester, MockDeskWallet wallet, {double width = 1440, ReceiveArgs args = const ReceiveArgs()}) async {
  tester.view.physicalSize = Size(width - 224, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(wallet)]);
  addTearDown(container.dispose);
  await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
  await tester.runAsync(() => advancedOn(container));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildDeskTheme(Brightness.dark),
        home: MediaQuery(
          data: MediaQueryData(size: Size(width - 224, 900)),
          child: Scaffold(body: ReceiveScreen(arg: args)),
        ),
      ),
    ),
  );
  await _settle(tester);
  return container;
}

/// Takes the page down: the relay-software provider's disposal timer runs before the test ends.
Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(Duration.zero);
}

Future<void> _press(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await _settle(tester);
}

/// Back to the top of the page, where the positions are compared: a press may have scrolled it.
Future<void> _top(WidgetTester tester) async {
  Scrollable.of(tester.element(find.byKey(_switch))).position.jumpTo(0);
  await tester.pump();
}

/// The mock wallet with one mailbox that answers: the epic1 side shows its listening line, as
/// the Legacy Epicbox side shows its server's. Without a mailbox the epic1 line says none can be
/// reached (an empty list counts as none since 3a88b15ac), a longer line than the other's.
MockDeskWallet _answering() {
  const host = 'box.example.org';
  final wallet = MockDeskWallet(delay: Duration.zero);
  wallet.epic1Fake
    ..mailboxShipped = const [host]
    ..mailboxHealth[mailboxKey(host)] = MailboxHealth(push: true, lastSuccess: DateTime(2026, 11, 20));
  return wallet;
}

Finder _segment(String label) => find.descendant(of: find.byKey(_switch), matching: find.text(label));

ReceiveCode _switchOn(WidgetTester tester) => tester.widget<ESegmented<ReceiveCode>>(find.byKey(_switch)).value;

/// The epic1 address is the card; the Legacy Epicbox address leads the other ways, with Show QR code.
void _expectEpic1(WidgetTester tester, ProviderContainer c) {
  expect(find.byKey(_epic1Card), findsOneWidget);
  expect(find.byKey(_epic1Code), findsOneWidget);
  expect(find.byKey(_epicboxCode), findsNothing);
  expect(find.byKey(_epic1Panel), findsNothing);
  expect(find.descendant(of: find.byKey(_epicboxPanel), matching: find.byKey(_show)), findsOneWidget);
  expect(find.byKey(_show), findsOneWidget);
  expect(_switchOn(tester), ReceiveCode.epic1);
  expect(c.read(deskProvider).settings.receiveCode, ReceiveCode.epic1);
}

/// The Epicbox address is the card; the epic1 address leads the other ways, with Show QR code.
void _expectEpicbox(WidgetTester tester, ProviderContainer c) {
  expect(find.byKey(_epicboxPanel), findsOneWidget);
  expect(find.byKey(_epicboxCode), findsOneWidget);
  expect(find.byKey(_epic1Code), findsNothing);
  expect(find.byKey(_epic1Card), findsNothing);
  expect(find.descendant(of: find.byKey(_epic1Panel), matching: find.byKey(_show)), findsOneWidget);
  expect(find.byKey(_show), findsOneWidget);
  expect(_switchOn(tester), ReceiveCode.epicbox);
  expect(c.read(deskProvider).settings.receiveCode, ReceiveCode.epicbox);
}

void main() {
  testWidgets('the switch in the card head swaps the address both ways; the card, its code and the other ways stay in place', (tester) async {
    // Wide enough for the test font's "Legacy Epicbox address" on one line beside the switch, as
    // the app's fonts set it at any desktop width.
    final c = await _pump(tester, _answering(), width: 1800);
    _expectEpic1(tester, c);
    await _top(tester);
    final card = tester.getRect(find.byKey(_epic1Card));
    final code = tester.getRect(find.byKey(_epic1Code));
    final toggle = tester.getRect(find.byKey(_switch));
    final other = tester.getRect(find.byKey(_epicboxPanel));
    // The cards below the other address keep their place too.
    final ways = tester.getRect(find.byKey(_ways));
    // The other address is beside the card, among the other ways.
    expect(other.left, greaterThan(card.right));
    expect(ways.top, greaterThan(other.bottom));

    await _press(tester, _segment(_l.methodEpicbox));
    _expectEpicbox(tester, c);
    await _top(tester);
    final swapped = tester.getRect(find.byKey(_epicboxPanel));
    expect(swapped.topLeft, card.topLeft);
    expect(swapped.width, card.width);
    expect(tester.getRect(find.byKey(_epicboxCode)), code);
    expect(tester.getRect(find.byKey(_switch)), toggle);
    expect(tester.getRect(find.byKey(_epic1Panel)), other);
    expect(tester.getRect(find.byKey(_ways)), ways);
    // Pressing the address already shown changes nothing.
    await _press(tester, _segment(_l.methodEpicbox));
    _expectEpicbox(tester, c);

    await _press(tester, _segment(_l.deskE1SetSwitch));
    _expectEpic1(tester, c);
    await _top(tester);
    expect(tester.getRect(find.byKey(_epic1Card)).topLeft, card.topLeft);
    expect(tester.getRect(find.byKey(_epic1Code)), code);
    expect(tester.getRect(find.byKey(_epicboxPanel)), other);
    expect(tester.getRect(find.byKey(_ways)), ways);
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  testWidgets('Show QR code among the other ways swaps the address both ways', (tester) async {
    final c = await _pump(tester, MockDeskWallet(delay: Duration.zero));
    await _press(tester, find.byKey(_show));
    _expectEpicbox(tester, c);
    expect(find.descendant(of: find.byKey(_epic1Panel), matching: find.text(_l.receiveEpic1Label)), findsOneWidget);
    await _press(tester, find.byKey(_show));
    _expectEpic1(tester, c);
    expect(find.descendant(of: find.byKey(_epicboxPanel), matching: find.text(_l.deskSlSetupEpicboxOn)), findsOneWidget);
    await _close(tester);
  });

  testWidgets('the choice is kept: a new start opens Receive on the address last shown', (tester) async {
    final wallet = MockDeskWallet(delay: Duration.zero);
    var c = await _pump(tester, wallet);
    _expectEpic1(tester, c);
    await _press(tester, _segment(_l.methodEpicbox));
    await _close(tester);
    expect((await tester.runAsync(wallet.settings))!.receiveCode, ReceiveCode.epicbox);

    c = await _pump(tester, wallet);
    _expectEpicbox(tester, c);
    await _press(tester, find.byKey(_show));
    await _close(tester);
    expect((await tester.runAsync(wallet.settings))!.receiveCode, ReceiveCode.epic1);

    c = await _pump(tester, wallet);
    _expectEpic1(tester, c);
    await _close(tester);
  });

  testWidgets('Legacy Epicbox off: the epic1 card without the switch, and the kept choice left as it is', (tester) async {
    final wallet = MockDeskWallet(delay: Duration.zero);
    final c = await _pump(tester, wallet);
    await _press(tester, _segment(_l.methodEpicbox));
    final n = c.read(deskProvider.notifier);
    final s = c.read(deskProvider).settings;
    await tester.runAsync(() => n.saveSettings(s.copyWith(payments: s.payments.copyWith(epicbox: false))));
    await _settle(tester);
    expect(find.byKey(_epic1Card), findsOneWidget);
    expect(find.byKey(_switch), findsNothing);
    expect(find.byKey(_show), findsNothing);
    expect(find.byKey(_epicboxPanel), findsNothing);
    expect(c.read(deskProvider).settings.receiveCode, ReceiveCode.epicbox);
    await _close(tester);
  });

  for (final width in [1200.0, 1340.0, 1600.0]) {
    testWidgets('either address at $width px: nothing overflows', (tester) async {
      final c = await _pump(tester, MockDeskWallet(delay: Duration.zero), width: width);
      expect(tester.takeException(), isNull);
      await _press(tester, _segment(_l.methodEpicbox));
      _expectEpicbox(tester, c);
      expect(tester.takeException(), isNull);
      await _close(tester);
    });
  }

  testWidgets("the tour's Epicbox shot shows that address without saving a choice", (tester) async {
    final wallet = MockDeskWallet(delay: Duration.zero);
    final c = await _pump(tester, wallet, args: const ReceiveArgs(qr: RxQr.epicbox));
    expect(find.byKey(_epicboxCode), findsOneWidget);
    expect(find.byKey(_epic1Card), findsNothing);
    expect(c.read(deskProvider).settings.receiveCode, ReceiveCode.epic1);
    await _close(tester);
  });
}
