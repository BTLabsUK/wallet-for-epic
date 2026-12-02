// SPDX-License-Identifier: Apache-2.0
// The shell on windows of each width class (docs/design/adaptive-layout.md): the tab bar on a
// phone, the side rail from 600 wide, and from two panes on a row's page beside its list: it
// opens in the second pane, another row replaces it, back closes it first, and it moves over
// the shell when the window narrows to one pane. Where the system keeps a side column (the
// iPhone Duo), the rail stands inside it at any width.
import 'dart:async';
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:epic_wallet/src/address_notice.dart' show newWalletNoticesSeen;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/home_screen.dart';
import 'package:epic_wallet/src/ui/home_tab.dart';
import 'package:epic_wallet/src/ui/kit/kit_icons.dart';
import 'package:epic_wallet/src/ui/kit/kit_rail.dart';
import 'package:epic_wallet/src/ui/kit/kit_tab_bar.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart' show FakeQrScanner, qrScannerProvider;
import 'package:epic_wallet/src/ui/settings_history.dart' show historyFilesProvider;
import 'package:epic_wallet/src/ui/settings_screen.dart';
import 'package:epic_wallet/src/ui/theme/advanced.dart';
import 'package:epic_wallet/src/ui/theme/brand.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:epic_wallet/src/ui/tour/phone_tour.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_history_files.dart';

final _l = englishStrings;

const _phone = Size(412, 915);
const _tabletUpright = Size(800, 1280);
const _tabletWide = Size(1280, 800);

/// The iPhone Duo: the outer display and the inner one on its side, each with the system's
/// side column as a safe-area inset on the right.
const _duoOuter = Size(466, 678);
const _duoInnerWide = Size(951, 669);
const _duoColumn = FakeViewPadding(right: 84, bottom: 21);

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

void _resize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
}

/// The shell with a wallet open and the first-unlock tour seen, in a window of [size] dp with
/// the safe-area insets [padding].
Future<void> _pump(WidgetTester tester, Size size, {TextDirection? direction, FakeViewPadding? padding}) async {
  _resize(tester, size);
  if (padding != null) tester.view.padding = padding;
  addTearDown(tester.view.reset);
  final session = FakeWalletSession();
  final config = mainnetPreset.config(dataDir: '/fake/wallets', nodeUrl: 'https://node');
  final store = MemorySecretStore()
    ..values['wallet.${config.chain.name}.backedUp'] = '1'
    ..values['app.advanced_prefs'] = AdvancedPrefs.none.encode()
    ..values.addAll(newWalletNoticesSeen(config.chain.name, null))
    ..values[AppSettingsNotifier.phoneTourSeenKey] = 'true';
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        phoneTourAutoProvider.overrideWithValue(false),
        relayProbeProvider.overrideWithValue(FakeRelayProbe()),
        walletServiceProvider.overrideWithValue(FakeWalletService(session: session)),
        secretStoreProvider.overrideWithValue(store),
        biometricStoreProvider.overrideWithValue(MemoryBiometricStore()),
        updatePlatformProvider.overrideWithValue(null),
        priceSourceProvider.overrideWithValue(_NoPrice()),
        qrScannerProvider.overrideWithValue(FakeQrScanner()),
        slateFilesProvider.overrideWithValue(FakeSlateFiles()),
        historyFilesProvider.overrideWithValue(FakeHistoryFiles()),
        sessionProvider.overrideWith(() => _OpenSession(session)),
        walletConfigProvider.overrideWith(() => _Config(config)),
      ],
      child: MaterialApp(
        theme: buildWalletTheme(protocolLight, Brightness.light),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) {
          final app = AdvancedOptions(prefs: AdvancedPrefs.none, child: child!);
          return direction == null ? app : Directionality(textDirection: direction, child: app);
        },
        home: const HomeScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// A shell tab by its word, in the tab bar or the rail.
Future<void> _goTab(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(KitTab, label));
  await tester.pumpAndSettle();
}

Future<void> _openSection(WidgetTester tester, SettingsSection section) async {
  await tester.tap(find.byKey(settingsGroupKey(section)));
  await tester.pumpAndSettle();
}

Finder _page(SettingsSection section) => find.byKey(settingsSectionKey(section));

/// The back link in the header of the section page on show.
Finder get _backLink => find.descendant(of: find.byType(SettingsSectionScreen), matching: find.byIcon(KitIcons.backLink));

ShellTab _tab(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(HomeScreen))).read(shellTabProvider);

void main() {
  testWidgets('a phone keeps the tab bar, and a row pushes its page over the shell', (tester) async {
    await _pump(tester, _phone);
    expect(find.byType(KitTabBar), findsOneWidget);
    expect(find.byType(KitRail), findsNothing);

    await _goTab(tester, _l.settingsTitle);
    expect(find.text(_l.paneSettingsEmpty), findsNothing);
    await _openSection(tester, SettingsSection.security);
    expect(_page(SettingsSection.security), findsOneWidget);
    expect(_backLink, findsOneWidget);
    // The page covers the whole window, the tab bar too.
    expect(tester.getSize(_page(SettingsSection.security)), _phone);
    expect(find.byType(KitTabBar).hitTestable(), findsNothing);

    await tester.tap(_backLink);
    await tester.pumpAndSettle();
    expect(_page(SettingsSection.security), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('an upright tablet shows the rail and one pane', (tester) async {
    await _pump(tester, _tabletUpright);
    expect(find.byType(KitTabBar), findsNothing);
    expect(tester.getRect(find.byType(KitRail)), const Rect.fromLTWH(0, 0, KitRail.width, 1280));
    expect(find.byKey(kitScanButtonKey), findsOneWidget);
    expect(find.byType(KitRailStatus), findsOneWidget);

    await _goTab(tester, _l.settingsTitle);
    expect(_tab(tester), ShellTab.settings);
    // The list starts where the rail ends.
    expect(tester.getRect(find.byType(SettingsScreen)).left, KitRail.width);
    expect(find.text(_l.paneSettingsEmpty), findsNothing);

    await _openSection(tester, SettingsSection.security);
    expect(tester.getSize(_page(SettingsSection.security)), _tabletUpright);
    expect(_backLink, findsOneWidget);
  });

  testWidgets('a wide tablet opens a row beside its list', (tester) async {
    await _pump(tester, _tabletWide);
    expect(find.byType(KitTabBar), findsNothing);
    expect(find.byType(KitRail), findsOneWidget);

    await _goTab(tester, _l.settingsTitle);
    expect(find.text(_l.paneSettingsEmpty), findsOneWidget);
    final list = tester.getRect(find.byType(SettingsScreen));
    expect(list.left, KitRail.width);
    expect(list.right, lessThan(680));

    await _openSection(tester, SettingsSection.security);
    expect(find.text(_l.paneSettingsEmpty), findsNothing);
    final page = tester.getRect(_page(SettingsSection.security));
    expect(page.left, greaterThan(list.right));
    expect(page.right, 1280);
    // The list and the rail stay, and the list is the way back.
    expect(find.byType(SettingsScreen).hitTestable(), findsOneWidget);
    expect(find.byType(KitRail).hitTestable(), findsOneWidget);
    expect(_backLink, findsNothing);

    // Another row takes the pane.
    await _openSection(tester, SettingsSection.display);
    expect(_page(SettingsSection.display), findsOneWidget);
    expect(_page(SettingsSection.security), findsNothing);

    // Back closes the page first, then leaves the tab.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_page(SettingsSection.display), findsNothing);
    expect(find.text(_l.paneSettingsEmpty), findsOneWidget);
    expect(_tab(tester), ShellTab.settings);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_tab(tester), ShellTab.home);
  });

  testWidgets('the open page moves over the shell when the window narrows to one pane', (tester) async {
    await _pump(tester, _tabletWide);
    await _goTab(tester, _l.settingsTitle);
    await _openSection(tester, SettingsSection.security);
    expect(_backLink, findsNothing);

    _resize(tester, _tabletUpright);
    await tester.pumpAndSettle();
    expect(tester.getSize(_page(SettingsSection.security)), _tabletUpright);
    expect(_backLink, findsOneWidget);

    await tester.tap(_backLink);
    await tester.pumpAndSettle();
    expect(_page(SettingsSection.security), findsNothing);
    expect(find.byType(SettingsScreen).hitTestable(), findsOneWidget);
    expect(_tab(tester), ShellTab.settings);

    // Wide again: the pane is empty, a row opens in it.
    _resize(tester, _tabletWide);
    await tester.pumpAndSettle();
    expect(find.text(_l.paneSettingsEmpty), findsOneWidget);
    await _openSection(tester, SettingsSection.display);
    expect(tester.getRect(_page(SettingsSection.display)).right, 1280);
    expect(_backLink, findsNothing);
  });

  testWidgets('the rail stands on the right in a right-to-left language', (tester) async {
    await _pump(tester, _tabletUpright, direction: TextDirection.rtl);
    expect(tester.getRect(find.byType(KitRail)), const Rect.fromLTWH(800 - KitRail.width, 0, KitRail.width, 1280));
  });

  testWidgets('a compact window with a side column shows the rail inside it', (tester) async {
    await _pump(tester, _duoOuter, padding: _duoColumn);
    expect(find.byType(KitTabBar), findsNothing);
    final rail = find.byType(KitRail);
    // As wide as the column: its inset is used up, and the body ends where it starts.
    expect(tester.getRect(rail), const Rect.fromLTWH(466 - 84, 0, 84, 678));
    expect(tester.getRect(find.byType(HomeTab)).right, 466 - 84);
    // No mark, and no status: Home's header shows both on a compact window.
    expect(find.descendant(of: rail, matching: find.byType(EpicMark)), findsNothing);
    expect(find.byType(KitRailStatus), findsNothing);
    // The parts stand at the foot, clear of the system's status bar at the column's top.
    expect(tester.getRect(find.byKey(kitScanButtonKey)).top, greaterThan(160));
    final last = tester.getRect(find.widgetWithText(KitTab, _l.settingsTitle));
    expect(last.bottom, inInclusiveRange(678 - 21 - 16, 678 - 21));

    // A row's page covers the window as on a phone.
    await _goTab(tester, _l.settingsTitle);
    expect(tester.getRect(find.byType(SettingsScreen)).right, 466 - 84);
    await _openSection(tester, SettingsSection.security);
    expect(tester.getSize(_page(SettingsSection.security)), _duoOuter);
    expect(_backLink, findsOneWidget);
  });

  testWidgets('the rail stays in the side column in a right-to-left language', (tester) async {
    await _pump(tester, _duoOuter, padding: _duoColumn, direction: TextDirection.rtl);
    expect(find.byType(KitTabBar), findsNothing);
    expect(tester.getRect(find.byType(KitRail)), const Rect.fromLTWH(466 - 84, 0, 84, 678));
    expect(tester.getRect(find.byType(HomeTab)), const Rect.fromLTWH(0, 0, 466 - 84, 678));
  });

  testWidgets('a wide window with a side column keeps the status and the two panes', (tester) async {
    await _pump(tester, _duoInnerWide, padding: _duoColumn);
    expect(tester.getRect(find.byType(KitRail)), const Rect.fromLTWH(951 - 84, 0, 84, 669));
    expect(find.byType(KitRailStatus), findsOneWidget);

    await _goTab(tester, _l.settingsTitle);
    expect(tester.getRect(find.byType(SettingsScreen)).left, 0);
    await _openSection(tester, SettingsSection.security);
    // The page ends where the column starts, and the list stays beside it.
    expect(tester.getRect(_page(SettingsSection.security)).right, 951 - 84);
    expect(find.byType(SettingsScreen).hitTestable(), findsOneWidget);
    expect(_backLink, findsNothing);
  });

  testWidgets('the rail keeps under a camera the system reports in the side column', (tester) async {
    tester.view.displayFeatures = const [
      DisplayFeature(bounds: Rect.fromLTWH(400, 20, 40, 380), type: DisplayFeatureType.cutout, state: DisplayFeatureState.unknown),
    ];
    await _pump(tester, _duoOuter, padding: _duoColumn);
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.byKey(kitScanButtonKey)).top, greaterThanOrEqualTo(400));
  });

  testWidgets('the panes follow the window while a page covers the shell', (tester) async {
    await _pump(tester, _phone);
    // A tablet turned or a phone unfolded with a page open over the shell: the shell is built
    // for the new window before it is laid out again, and Home's panes must lie inside it.
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold())));
    await tester.pumpAndSettle();
    for (final size in [_tabletUpright, _tabletWide, _duoInnerWide, _tabletWide]) {
      _resize(tester, size);
      await tester.pump();
      expect(tester.takeException(), isNull, reason: '$size');
    }
    navigator.pop();
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(HomeTab)), const Rect.fromLTWH(KitRail.width, 0, 1280 - KitRail.width, 800));
  });

  testWidgets('the rail scrolls in a window too short for it', (tester) async {
    await _pump(tester, const Size(951, 300));
    expect(tester.takeException(), isNull);
    final rail = find.descendant(of: find.byType(KitRail), matching: find.byType(Scrollable));
    expect(tester.state<ScrollableState>(rail).position.maxScrollExtent, greaterThan(0));
  });
}
