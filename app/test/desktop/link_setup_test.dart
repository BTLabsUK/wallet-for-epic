// SPDX-License-Identifier: Apache-2.0
// Link to another device at first setup, on the desktop: the door on Welcome and the card under
// Settings › Wallets › Add a wallet open the intro; Continue opens Restore in link mode (a
// three-step rail, the link lead); Back from the phrase returns to the intro; the link dialog
// opened for a first setup says Link later where it said Cancel, and Link later closes it with
// the wallet still open.
import 'package:epic_wallet/src/desktop/app/screens.dart' show deskScreen;
import 'package:epic_wallet/src/desktop/app/desk_app.dart' show DeskTextScaler;
import 'package:epic_wallet/src/desktop/data/desk_node.dart';
import 'package:epic_wallet/src/desktop/data/desk_store.dart';
import 'package:epic_wallet/src/desktop/data/devices_state.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/devices/link_flow.dart';
import 'package:epic_wallet/src/desktop/screens/onboarding/restore_screen.dart' show RestoreLink;
import 'package:epic_wallet/src/desktop/screens/settings/settings_wallets.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/devices/device_service.dart' show LinkPhase;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/network_gate.dart' show NetGate;
import 'package:epic_wallet/src/providers.dart' show secretStoreProvider;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pair_shot_fonts.dart';

final _l = englishStrings;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadShotFonts);
  late MockDeskWallet wallet;
  late ProviderContainer container;

  setUp(() {
    wallet = MockDeskWallet(delay: Duration.zero);
    container = ProviderContainer(
      overrides: [
        deskApiProvider.overrideWithValue(wallet),
        deskNodeProvider.overrideWithValue(MockDeskNode()),
        deskStoreProvider.overrideWithValue(DeskStore(MemorySecretStore())),
        secretStoreProvider.overrideWithValue(MemorySecretStore()),
        deskDeviceClockProvider.overrideWithValue(() => wallet.pairing.clock()),
        deskStartProvider.overrideWithValue(DeskRoute.welcome),
      ],
    );
  });

  tearDown(() {
    NetGate.releaseFirstStart();
    container.dispose();
  });

  Future<void> settle(WidgetTester tester, [int n = 6]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    }
  }

  /// [home] under the app's theme and text scale, in a [size] window.
  Future<void> pump(WidgetTester tester, Widget home, {Size size = const Size(1280, 800)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(data: mq.copyWith(textScaler: DeskTextScaler(mq.textScaler, deskScale)), child: child!);
          },
          home: Scaffold(body: home),
        ),
      ),
    );
    await settle(tester);
  }

  /// The screen of the current place, as the app's bare frame shows it.
  Widget routed() => Consumer(builder: (context, ref, _) => deskScreen(ref.watch(deskNavProvider)));

  Future<void> end(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  DeskLocation place() => container.read(deskNavProvider);

  /// The intro, from wherever it was opened, then Continue: Restore in link mode.
  Future<void> expectIntroThenRestore(WidgetTester tester) async {
    expect(place().route, DeskRoute.linkIntro);
    expect(find.text(_l.linkSetupLead), findsOneWidget);
    expect(find.text(_l.linkSetupLimit), findsOneWidget);
    expect(find.text(_l.linkSetupStepsTitle), findsOneWidget);
    for (final s in [_l.linkSetupStepPhrase, _l.deskLinkSetupStepPassword, _l.linkSetupStepLink]) {
      expect(find.text(s), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey('link-intro-continue')));
    await settle(tester);
    expect(place().route, DeskRoute.restore);
    expect(place().arg, isA<RestoreLink>());
    // Three steps: the phrase, the password, the link; the lead is the link's.
    expect(find.text(_l.deskOnbStepPhrase), findsWidgets);
    expect(find.text(_l.deskOnbStepPassword), findsOneWidget);
    expect(find.text(_l.deskLinkSetupStepLink), findsOneWidget);
    expect(find.text(_l.linkSetupPhraseLead), findsOneWidget);
    expect(find.text(_l.deskOnbRestoreWordsLead), findsOneWidget, reason: 'the fill-the-boxes line stays under it');
  }

  testWidgets('the Welcome door opens the intro; Continue opens Restore in link mode; Back returns to the intro', (tester) async {
    await pump(tester, routed());
    final door = find.byKey(const ValueKey('door-link'));
    expect(door, findsOneWidget);
    expect(find.text(_l.linkSetupTitle), findsWidgets);
    expect(find.text(_l.linkSetupSub), findsOneWidget);
    // Third of four: after Restore, before Import.
    expect(tester.getTopLeft(door).dy, greaterThan(tester.getTopLeft(find.byKey(const ValueKey('door-restore'))).dy));
    expect(tester.getTopLeft(door).dy, lessThan(tester.getTopLeft(find.byKey(const ValueKey('door-import'))).dy));
    await tester.tap(door);
    await settle(tester);
    await expectIntroThenRestore(tester);

    await tester.tap(find.byKey(const ValueKey('onb-back')));
    await settle(tester);
    expect(place().route, DeskRoute.linkIntro, reason: 'Back from the phrase is the intro, not Welcome');
    expect(find.text(_l.linkSetupLead), findsOneWidget);

    // Back from the intro is Welcome.
    await tester.tap(find.byKey(const ValueKey('onb-back')));
    await settle(tester);
    expect(place().route, DeskRoute.welcome);
    await end(tester);
  });

  testWidgets('Add a wallet in Settings › Wallets has the same card; it opens the intro', (tester) async {
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    await pump(tester, const SettingsWalletsScreen(), size: const Size(1600, 900));
    final card = find.byKey(const ValueKey('wallets-add-link'));
    expect(card, findsOneWidget);
    expect(find.text(_l.linkSetupSub), findsOneWidget);
    await tester.ensureVisible(card);
    await tester.tap(card);
    await settle(tester);
    expect(place().route, DeskRoute.linkIntro);
    await end(tester);
  });

  testWidgets('the intro and Restore in link mode fit a 360px window', (tester) async {
    container.read(deskNavProvider.notifier).go(DeskRoute.linkIntro);
    await pump(tester, routed(), size: const Size(360, 700));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('link-intro-continue')));
    await settle(tester);
    expect(place().route, DeskRoute.restore);
    expect(tester.takeException(), isNull);
    await end(tester);
  });

  testWidgets('the first-setup link dialog says Link later, which closes it; the wallet stays open', (tester) async {
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    final account = container.read(deskProvider).account;
    expect(account, isNotNull);
    final service = container.read(deskDeviceServiceProvider)!;
    await tester.runAsync(service.load);
    late BuildContext ctx;
    await pump(tester, Builder(builder: (c) {
      ctx = c;
      return const SizedBox();
    }));
    showDeskLinkDevice(ctx, firstSetup: true);
    await settle(tester);
    expect(service.link?.phase, LinkPhase.waiting);
    expect(find.byKey(deskLinkCodeKey), findsOneWidget);
    expect(find.descendant(of: find.byKey(deskLinkCancelKey), matching: find.text(_l.linkSetupLater)), findsOneWidget);
    expect(find.text(_l.commonCancel), findsNothing);

    await tester.tap(find.byKey(deskLinkCancelKey));
    await settle(tester);
    expect(find.byKey(deskLinkCancelKey), findsNothing, reason: 'the dialog is closed');
    expect(service.link, isNull, reason: 'nothing is left waiting');
    expect(service.book.devices, isEmpty, reason: 'and nothing is linked');
    expect(container.read(deskProvider).account?.id, account!.id, reason: 'the wallet is still open');
    await end(tester);
  });

  testWidgets('the same dialog from Settings keeps Cancel', (tester) async {
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    final service = container.read(deskDeviceServiceProvider)!;
    await tester.runAsync(service.load);
    late BuildContext ctx;
    await pump(tester, Builder(builder: (c) {
      ctx = c;
      return const SizedBox();
    }));
    showDeskLinkDevice(ctx);
    await settle(tester);
    expect(find.descendant(of: find.byKey(deskLinkCancelKey), matching: find.text(_l.commonCancel)), findsOneWidget);
    expect(find.text(_l.linkSetupLater), findsNothing);
    await tester.tap(find.byKey(deskLinkCancelKey));
    await settle(tester);
    await end(tester);
  });
}
