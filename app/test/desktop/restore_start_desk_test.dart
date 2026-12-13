// SPDX-License-Identifier: Apache-2.0
// Restore's start on the desktop: the start of the chain (no start height) unless the user
// picks the month the wallet was made or a height; "Scan from the start" goes back to it.
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/state.dart';
import 'package:epic_wallet/src/desktop/screens/onboarding/restore_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/motion.dart';
import 'package:epic_wallet/src/desktop/widgets/server_list_panel.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/desktop/widgets/kit.dart' show EDialog, EStartMonthField, EStartMonthPicker;
import 'package:epic_wallet/src/start_month.dart' show StartMonth;
import 'package:epic_wallet/src/ui/scan_start.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

final _l = englishStrings;

const _v12 = 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';

Future<MockDeskWallet> _pump(WidgetTester tester, {Size size = const Size(1280, 900)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = MockDeskWallet(delay: Duration.zero);
  final container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(api)]);
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: const Scaffold(body: RestoreScreen())),
    ),
  );
  await tester.pump();
  return api;
}

Future<void> _wait(WidgetTester tester, [int ms = 600]) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The phrase pasted and Continue: the password step.
Future<void> _toAccount(WidgetTester tester) async {
  await tester.enterText(find.byType(EditableText).first, _v12);
  await _wait(tester);
  await tester.tap(find.text(_l.commonContinue));
  await _wait(tester);
  expect(find.byKey(const ValueKey('wallet-name-title')), findsOneWidget);
}

/// The card body's scroll: the first vertical one (each word field scrolls sideways inside it).
ScrollPosition _body(WidgetTester tester) => tester
    .stateList<ScrollableState>(find.byType(Scrollable))
    .firstWhere((s) => s.position.axis == Axis.vertical)
    .position;

Future<void> _restore(WidgetTester tester) async {
  await tester.enterText(find.byType(EditableText).at(0), 'password-1234');
  await tester.enterText(find.byType(EditableText).at(1), 'password-1234');
  await tester.pump();
  await tester.ensureVisible(find.text(_l.deskOnbRestoreSide).last);
  await tester.tap(find.text(_l.deskOnbRestoreSide).last);
  await _wait(tester);
}

Future<void> _end(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('mainnet restores from the start by default, with the tip', (tester) async {
    final api = await _pump(tester);
    await _toAccount(tester);
    expect(find.text(_l.restoreScanningFromStart), findsOneWidget);
    expect(find.text(_l.scanStartTip), findsOneWidget);
    expect(find.byKey(ScanStart.changeKey), findsOneWidget);
    expect(find.byKey(ScanStart.infoKey), findsOneWidget);
    await tester.tap(find.byKey(ScanStart.infoKey));
    await _wait(tester, 300);
    expect(find.text(_l.scanStartInfo), findsOneWidget);
    expect(find.byKey(ScanStart.fromStartKey), findsNothing, reason: 'already from the start');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _wait(tester, 300);
    await _restore(tester);
    expect(find.byType(EDialog), findsNothing, reason: 'the server left alone: no question');
    expect(api.restoreStartHeight, isNull);
    expect(api.restoreEpicbox, 'box.epic.invalid', reason: 'restored on the server shown');
    await _end(tester);
  });

  for (final use in [false, true]) {
    testWidgets('another server picked with other wallets here: asked before the restore, ${use ? 'Use moves them' : 'Keep does not'}', (tester) async {
      final api = await _pump(tester);
      final wallets = (await tester.runAsync(api.wallets))!.length;
      await _toAccount(tester);
      expect(find.text(_l.slRestoreHint), findsOneWidget);
      final panel = tester.widget<ServerListPanel>(find.byType(ServerListPanel));
      expect(panel.value, 'box.epic.invalid', reason: 'the server in use is preselected');
      await panel.onChoose('box.stack.invalid');
      await tester.pump();
      await _restore(tester);
      expect(find.descendant(of: find.byType(EDialog), matching: find.text('${_l.deskSlMovesAll('box.stack.invalid')} ${_l.slSwitchBody}')), findsOneWidget);
      expect(await tester.runAsync(api.wallets), hasLength(wallets), reason: 'nothing is restored before the answer');
      await tester.tap(find.byKey(ValueKey(use ? 'server-list-switch' : 'server-list-cancel')));
      await _wait(tester);
      expect(await tester.runAsync(api.wallets), hasLength(wallets + 1));
      expect(api.restoreEpicbox, use ? 'box.stack.invalid' : isNull, reason: 'Keep: not on the server picked, so the address notice is due');
      await _end(tester);
    });
  }

  testWidgets('a picked month is the start, and Scan from the start goes back', (tester) async {
    final api = await _pump(tester);
    await _toAccount(tester);
    await tester.ensureVisible(find.byKey(ScanStart.changeKey));
    await tester.tap(find.byKey(ScanStart.changeKey));
    await _wait(tester, 1200);
    await tester.ensureVisible(find.byKey(EStartMonthField.fieldKey));
    await tester.tap(find.byKey(EStartMonthField.fieldKey));
    await _wait(tester, 600);
    // Nothing chosen: the popover opens on the first year.
    expect(find.text('2019'), findsOneWidget);
    await tester.tap(find.byKey(EStartMonthPicker.monthKey(const StartMonth(2019, 11))));
    await _wait(tester, 600);
    expect(find.text(_l.restoreScanningFrom('November 2019')), findsOneWidget);
    expect(find.text(_l.scanStartTip), findsNothing);
    await tester.tap(find.byKey(ScanStart.infoKey));
    await _wait(tester, 300);
    await tester.tap(find.byKey(ScanStart.fromStartKey));
    await _wait(tester, 300);
    expect(find.text(_l.restoreScanningFromStart), findsOneWidget);
    await tester.tap(find.byKey(ScanStart.changeKey));
    await _wait(tester, 1200);
    await tester.tap(find.byKey(EStartMonthField.fieldKey));
    await _wait(tester, 600);
    await tester.tap(find.byKey(EStartMonthPicker.monthKey(const StartMonth(2019, 11))));
    await _wait(tester, 600);
    await _restore(tester);
    expect(api.restoreStartHeight, const StartMonth(2019, 11).height);
    await _end(tester);
  });

  // The window the app opens in on a 1400x950 screen: the card body is short, the start line
  // sits at its fold.
  const small = Size(1120, 760);

  testWidgets('the password step opens at the top of its card, wherever the phrase step was', (tester) async {
    // Short enough that both steps' bodies scroll.
    await _pump(tester, size: const Size(1120, 620));
    await tester.enterText(find.byType(EditableText).first, _v12);
    await _wait(tester);
    final words = _body(tester);
    words.jumpTo(words.maxScrollExtent);
    await tester.pump();
    expect(words.pixels, greaterThan(0), reason: 'the phrase step scrolls at this size');
    await tester.tap(find.text(_l.commonContinue));
    await _wait(tester);
    expect(find.byKey(const ValueKey('wallet-name-title')), findsOneWidget);
    expect(_body(tester).maxScrollExtent, greaterThan(0), reason: 'room to keep an old offset');
    expect(_body(tester).pixels, 0);
    await _end(tester);
  });

  testWidgets('Change the start opens its choice into view', (tester) async {
    await _pump(tester, size: small);
    await _toAccount(tester);
    final change = find.byKey(ScanStart.changeKey);
    await tester.ensureVisible(change);
    await tester.pump();
    await tester.tap(change);
    // The panel opens, then the card scrolls to it.
    await _wait(tester, 1200);
    final panel = find.ancestor(of: find.byKey(ScanStart.byKey), matching: find.byType(ExpandFade));
    expect(panel, findsOneWidget);
    final view = tester.getRect(find.ancestor(of: change, matching: find.byType(Scrollable)).first);
    expect(tester.getRect(panel).bottom, lessThanOrEqualTo(view.bottom + 0.5));
    await _end(tester);
  });
}
