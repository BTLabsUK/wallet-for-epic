// SPDX-License-Identifier: Apache-2.0
// The desktop wakes the core's delivery once the shell shows, on each resume of the window and
// on Refresh; never on pause.
import 'package:epic_wallet/src/desktop/app/routes.dart' show DeskRoute, deskNavProvider;
import 'package:epic_wallet/src/desktop/app/shell.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/state.dart' show deskApiProvider, deskProvider;
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<(MockDeskWallet, ProviderContainer)> _shell(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = MockDeskWallet(delay: Duration.zero);
  final c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(api)]);
  addTearDown(c.dispose);
  await tester.runAsync(() => c.read(deskProvider.notifier).refresh());
  c.read(deskNavProvider.notifier).reset(DeskRoute.settingsAbout);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildDeskTheme(Brightness.dark),
        home: Consumer(builder: (_, ref, _) => DeskShell(at: ref.watch(deskNavProvider))),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  return (api, c);
}

void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('the shell wakes the delivery when it shows and on each resume, never on pause', (tester) async {
    final (api, _) = await _shell(tester);
    expect(api.pairing.wakes, [(open: true, quiet: false)]);
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    expect(api.pairing.wakes, hasLength(1));
    for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    expect(api.pairing.wakes, [(open: true, quiet: false), (open: true, quiet: false)]);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('Refresh wakes the delivery beside the node', (tester) async {
    final (api, c) = await _shell(tester);
    final before = api.pairing.wakes.length;
    await tester.runAsync(() => c.read(deskProvider.notifier).syncNow());
    expect(api.pairing.wakes.skip(before), [(open: false, quiet: false)]);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
