// SPDX-License-Identifier: Apache-2.0
// Unlock's form fits the window the app opens in on a 1400x950 screen (80% of the work area,
// 1120x760) without scrolling, the Enter strip included; a smaller window scrolls to it.
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/remember.dart';
import 'package:epic_wallet/src/desktop/screens/onboarding/unlock_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  rememberAutoTried = true;
  final container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero))]);
  addTearDown(container.dispose);
  container.read(deskNavProvider.notifier).reset(DeskRoute.unlock);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: const Scaffold(body: UnlockScreen())),
  ));
  for (var i = 0; i < 50; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(find.byType(EAuthCard), findsOneWidget, reason: 'the password form');
}

Future<void> _end(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(minutes: 5));
}

ScrollPosition _scroll(WidgetTester tester) => tester
    .state<ScrollableState>(find.ancestor(of: find.byType(EAuthCard), matching: find.byType(Scrollable)).first)
    .position;

void main() {
  testWidgets('1120x760: the form and its Enter strip fit, nothing scrolls', (tester) async {
    await _pump(tester, const Size(1120, 760));
    expect(_scroll(tester).maxScrollExtent, 0);
    expect(tester.getRect(find.byType(EAuthCard)).bottom, lessThanOrEqualTo(760));
    expect(tester.takeException(), isNull);
    await _end(tester);
  });

  testWidgets('a smaller window scrolls to Unlock, nothing overflows', (tester) async {
    await _pump(tester, const Size(1000, 560));
    expect(tester.takeException(), isNull);
    final unlock = find.widgetWithText(EButton, 'Unlock');
    await tester.ensureVisible(unlock);
    await tester.pump();
    expect(tester.getRect(unlock).bottom, lessThanOrEqualTo(560));
    await _end(tester);
  });
}
