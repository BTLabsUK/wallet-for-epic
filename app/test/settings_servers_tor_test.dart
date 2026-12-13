// SPDX-License-Identifier: Apache-2.0
// Settings › Privacy & network's Node and Epicbox rows and their picker sheets say what the Tor
// switch does to the node and Epicbox: nothing with Tor off, "Over Tor", or "Waiting for Tor" while Tor starts or is
// not connected.
import 'dart:io';

import 'package:epic_wallet/src/settings_file/host_settings.dart' show hostSettings;
import 'package:epic_wallet/src/dev_networks.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/phone_tor.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/relay_directory.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/settings.dart' show networkModeProvider;
import 'package:epic_wallet/src/tor_routes.dart';
import 'package:epic_wallet/src/ui/settings_screen.dart';
import 'package:epic_wallet/src/ui/kit/kit_icons.dart' show KitIcons;
import 'package:epic_wallet/src/ui/kit/kit_row.dart' show KitRow;
import 'package:epic_wallet/src/ui/network_menu.dart';
import 'package:epic_wallet/src/ui/server_list_sheet.dart';
import 'package:epic_wallet/src/ui/server_picker.dart';
import 'package:epic_wallet/src/ui/theme/advanced.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:epic_wallet/src/ui/tor_ui.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:epic_wallet/src/server_list_file.dart' show useServerValues;

final _l = englishStrings;

class _Tor extends PhoneTor {
  _Tor(this.value);

  final PhoneTorState value;

  @override
  PhoneTorState build() => value;
}

class _OpenSession extends SessionNotifier {
  @override
  WalletSession? build() => FakeWalletSession();
}

class _NoRelays implements RelayDirectory {
  @override
  Future<List<RelayStatus>> relays(String chain) async => const [];
}

Future<void> _pump(
  WidgetTester tester,
  Widget screen,
  PhoneTorState tor, {
  MemorySecretStore? store,
  bool dev = false,
  bool advanced = false,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        walletServiceProvider.overrideWithValue(FakeWalletService()),
        secretStoreProvider.overrideWithValue(store ?? MemorySecretStore()),
        updatePlatformProvider.overrideWithValue(null),
        relayDirectoryProvider.overrideWithValue(_NoRelays()),
        sessionProvider.overrideWith(_OpenSession.new),
        phoneTorProvider.overrideWith(() => _Tor(tor)),
        devNetworksProvider.overrideWithValue(dev),
        ...overrides,
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) =>
            AdvancedOptions(prefs: advanced ? AdvancedPrefs.all : AdvancedPrefs.none, child: child!),
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _row(TorRoute route) =>
    find.byKey(route == TorRoute.node ? settingsNodeKey : settingsEpicboxKey);

/// The mode the test flips.
final _modeSource = NotifierProvider<_ModeSource, NetworkMode>(_ModeSource.new);

class _ModeSource extends Notifier<NetworkMode> {
  @override
  NetworkMode build() => NetworkMode.standard;

  void set(NetworkMode mode) => state = mode;
}

const _states = [
  (PhoneTorState(phase: PhoneTorPhase.off), null, null),
  (
    PhoneTorState(receiving: true, phase: PhoneTorPhase.starting),
    'Waiting for Tor',
    'info',
  ),
  (
    PhoneTorState(receiving: true, phase: PhoneTorPhase.ready),
    'Over Tor',
    'ok',
  ),
  (
    PhoneTorState(
      receiving: true,
      phase: PhoneTorPhase.failed,
      failure: TorFailure.network,
    ),
    'Waiting for Tor',
    'risk',
  ),
];

Color _colour(WalletTokens t, String name) => switch (name) {
  'ok' => t.ok,
  'info' => t.info,
  _ => t.risk,
};

void main() {
  group('the Node and Epicbox rows are the pickers (one place to change servers)', () {
    final store = MemorySecretStore({
      'app.network': 'mainnet',
    });
    const off = PhoneTorState(phase: PhoneTorPhase.off);

    // The servers in use are the first of each list in the settings.
    setUp(() => hostSettings = hostSettings.withValues(useServerValues(hostSettings, node: 'https://node.net.invalid:3413', relay: 'box.stack.invalid')));

    Future<void> openPage(WidgetTester tester) async {
      await _pump(tester, const SettingsScreen(section: SettingsSection.privacyNetwork), off, store: store);
      await tester.scrollUntilVisible(
        find.byKey(settingsNodeKey),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('they show the server in use', (tester) async {
      await openPage(tester);
      expect(
        find.descendant(of: find.byKey(settingsNodeKey), matching: find.text(_l.netStatusNode)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byKey(settingsNodeKey), matching: find.text('node.net.invalid:3413')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byKey(settingsEpicboxKey), matching: find.text(_l.netStatusLegacyEpicbox)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byKey(settingsEpicboxKey), matching: find.text('box.stack.invalid')),
        findsOneWidget,
      );
    });

    for (final (key, kind) in [
      (settingsNodeKey, ServerKind.node),
      (settingsEpicboxKey, ServerKind.relay),
    ]) {
      testWidgets('${kind.name}: a tap opens its picker sheet, not a page', (tester) async {
        await openPage(tester);
        await tester.ensureVisible(find.byKey(key));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(key));
        await tester.pumpAndSettle();
        final sheet = find.byType(ServerListSheet);
        expect(sheet, findsOneWidget);
        expect(tester.widget<ServerListSheet>(sheet).kind, kind);
        // The sheet is a modal route over the page: closing it lands on the same page.
        // The header's close comes before the field's clear button, which is a close icon too.
        await tester.tap(find.byIcon(KitIcons.close).first);
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);
        expect(find.byKey(key), findsOneWidget);
      });
    }

    for (final (dev, advanced) in [(false, true), (true, false), (true, true)]) {
      testWidgets('the Network row: development builds ($dev) with Advanced ($advanced)', (tester) async {
        await _pump(
          tester,
          const SettingsScreen(section: SettingsSection.privacyNetwork),
          off,
          store: store,
          dev: dev,
          advanced: advanced,
        );
        await tester.scrollUntilVisible(
          find.byKey(settingsEpicboxKey),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        // The page is a lazy list: scroll to its end so the row is built where there is one.
        await tester.fling(find.byType(Scrollable).first, const Offset(0, -3000), 3000);
        await tester.pumpAndSettle();
        final row = find.widgetWithText(KitRow, _l.settingsAboutNetwork);
        expect(row, dev && advanced ? findsOneWidget : findsNothing);
        if (dev && advanced) {
          await tester.tap(row);
          await tester.pumpAndSettle();
          expect(find.byKey(networkChoiceKey(floonetPreset)), findsOneWidget);
        }
      });
    }

    test('the old Node and Epicbox page is gone', () {
      expect(File('lib/src/ui/setup_screen.dart').existsSync(), isFalse);
    });
  });

  for (final (tor, word, colour) in _states) {
    for (final route in [TorRoute.node, TorRoute.epicbox]) {
      testWidgets(
        'Privacy & network › ${route.name} row, Tor ${tor.phase.name}: ${word ?? 'no Tor line'}',
        (tester) async {
          await _pump(tester, const SettingsScreen(section: SettingsSection.privacyNetwork), tor);
          await tester.scrollUntilVisible(
            _row(route),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          final row = _row(route);
          expect(row, findsOneWidget);
          // One row per server on the page: the status card's, nothing repeated below it.
          expect(find.text(route == TorRoute.node ? _l.netStatusNode : _l.netStatusLegacyEpicbox), findsOneWidget);
          if (word == null) {
            for (final w in ['Over Tor', 'Waiting for Tor']) {
              expect(find.descendant(of: row, matching: find.text(w)), findsNothing);
            }
            expect(
              find.descendant(of: row, matching: find.byIcon(torIcon)),
              findsNothing,
            );
            return;
          }
          final text = find.descendant(of: row, matching: find.text(word));
          expect(text, findsOneWidget);
          final t = tester.element(row).tokens;
          expect(tester.widget<Text>(text).style?.color, _colour(t, colour!));
        },
      );
    }

    for (final (route, title) in [
      (TorRoute.node, 'Node'),
      (TorRoute.epicbox, 'Epicbox'),
    ]) {
      testWidgets(
        '$title picker sheet, Tor ${tor.phase.name}: ${word ?? 'no Tor line'}',
        (tester) async {
          await _pump(tester, const SettingsScreen(section: SettingsSection.privacyNetwork), tor);
          await tester.scrollUntilVisible(
            _row(route),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.tap(_row(route));
          await tester.pumpAndSettle();
          expect(find.byType(ServerListSheet), findsOneWidget);
          final lines = find.descendant(
            of: find.byType(ServerListSheet),
            matching: find.byWidgetPredicate(
              (w) => w is TorWayLine && w.route == route,
            ),
          );
          // The line is there to be filled: with Tor off it says nothing.
          expect(
            find.descendant(of: lines, matching: find.byType(Text)),
            word == null ? findsNothing : findsOneWidget,
          );
        },
      );
    }
  }

  // The bug: "Over Tor" stayed on the rows after the connection mode changed.
  testWidgets('the badges follow the connection mode as it changes, Tor up', (tester) async {
    const up = PhoneTorState(receiving: true, phase: PhoneTorPhase.ready);
    await _pump(
      tester,
      const SettingsScreen(section: SettingsSection.privacyNetwork),
      up,
      overrides: [networkModeProvider.overrideWith((ref) => ref.watch(_modeSource))],
    );
    await tester.scrollUntilVisible(_row(TorRoute.node), 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(_row(TorRoute.node)));

    bool badge(TorRoute route) =>
        find.descendant(of: _row(route), matching: find.text('Over Tor')).evaluate().isNotEmpty;

    // Every switch direction, one after another: node, epicbox badge after each.
    const steps = [
      (NetworkMode.standard, true, true),
      (NetworkMode.nodeOnly, true, false),
      (NetworkMode.killSwitch, false, false),
      (NetworkMode.torOnly, true, true),
      (NetworkMode.nodeOnly, true, false),
      (NetworkMode.standard, true, true),
      (NetworkMode.killSwitch, false, false),
      (NetworkMode.nodeOnly, true, false),
      (NetworkMode.torOnly, true, true),
      (NetworkMode.killSwitch, false, false),
      (NetworkMode.standard, true, true),
      (NetworkMode.torOnly, true, true),
    ];
    for (final (mode, node, epicbox) in steps) {
      container.read(_modeSource.notifier).set(mode);
      await tester.pumpAndSettle();
      expect(badge(TorRoute.node), node, reason: 'node badge in ${mode.name}');
      expect(badge(TorRoute.epicbox), epicbox, reason: 'epicbox badge in ${mode.name}');
    }
  });
}
