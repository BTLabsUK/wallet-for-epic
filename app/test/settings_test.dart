// SPDX-License-Identifier: Apache-2.0
import 'dart:async';
import 'dart:io' show File;

import 'package:epic_wallet/src/settings_file/host_settings.dart' show HostSettings, hostSettings;
import 'package:epic_wallet/src/settings_file/settings_backend.dart' show StoreSettingsBackend;
import 'package:epic_wallet/src/settings_file/settings_controller.dart' show SettingsFileController;
import 'package:epic_wallet/src/settings_file/settings_providers.dart' show settingsFileProvider;
import 'package:epic_wallet/src/app.dart';
import 'package:epic_wallet/src/app_log.dart' show AppLog, MemoryLogSink;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/phone_tor.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/ui/kit/kit_icons.dart';
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/pairing/pair_screen.dart' show pairNameFieldKey;
import 'package:epic_wallet/src/relay_directory.dart';
import 'package:epic_wallet/src/address_notice.dart' show newWalletNoticesSeen, restoreNoticeDue;
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart' show FakeRelayProbe, relayProbeProvider;
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/tor_licence.dart';
import 'package:epic_wallet/src/tor_location.dart';
import 'package:epic_wallet/src/ui/help_screen.dart';
import 'package:epic_wallet/src/ui/kit/kit_row.dart' show KitRow;
import 'package:epic_wallet/src/ui/language_flag.dart';
import 'package:epic_wallet/src/ui/first_run_screen.dart';
import 'package:epic_wallet/src/ui/restore_screen.dart';
import 'package:epic_wallet/src/ui/scan_start.dart';
import 'package:epic_wallet/src/ui/scan_result_dialog.dart' show ScanResultBody;
import 'package:epic_wallet/src/ui/tx_details_screen.dart' show TxDetailsScreen;
import 'package:epic_wallet/src/amount.dart' show epicFor;
import 'package:epic_wallet/src/ui/month_picker.dart';
import 'package:epic_wallet/src/first_start.dart' show firstStartDone, firstStartKey;
import 'package:epic_wallet/src/start_month.dart' show StartMonth;
import 'package:epic_wallet/src/ui/scan_screen.dart';
import 'package:epic_wallet/src/ui/server_list_sheet.dart'
    show
        ServerListSheet,
        serverListAddKey,
        serverListFieldKey,
        serverListFootKey,
        serverListRowKey,
        serverListSwitchKey;
import 'package:epic_wallet/src/ui/pairing/pair_check.dart' show confirmRemovePairingKey;
import 'package:epic_wallet/src/ui/settings_invoices.dart';
import 'package:epic_wallet/src/ui/settings_history.dart';
import 'support/fake_history_files.dart';
import 'package:epic_wallet/src/history/backup_summary.dart';
import 'package:epic_wallet/src/ui/settings_pin.dart';
import 'package:epic_wallet/src/ui/network_mode_phone.dart' show networkModeRowKey, networkSectionKey;
import 'package:epic_wallet/src/address_format.dart' show shownUrl;
import 'package:epic_wallet/src/ui/settings_screen.dart';
import 'package:epic_wallet/src/ui/home_slot.dart' show updateLineKey;
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:epic_wallet/src/tor_build.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:epic_wallet/src/advanced.dart' show NetworkMode;
import 'package:epic_wallet/src/ui/kit/kit_tab_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pin_pad.dart';
import 'support/presence_fake.dart';
import 'support/settings_modes.dart' show useNetworkModeFile;
import 'support/test_settings.dart' show testConfig, testSettingsText;
import 'support/tips.dart';

final _l = englishStrings;

const _mainnetDir = '/fake/wallets/mainnet';
const _pin = '123456';

class _NoRelays implements RelayDirectory {
  @override
  Future<List<RelayStatus>> relays(String chain) async => const [];
}

class _FixedPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
}

/// A fake whose scan runs until the test ends it, and which records the start height.
/// One EPIC to spend: at 0 Home shows no notices.
final _withCoins = WalletSummary(
  lastConfirmedHeight: BigInt.from(100),
  minimumConfirmations: BigInt.from(10),
  total: BigInt.from(100000000),
  spendable: BigInt.from(100000000),
  awaitingConfirmation: BigInt.zero,
  awaitingFinalization: BigInt.zero,
  immature: BigInt.zero,
  locked: BigInt.zero,
  validatedWithNode: true,
);

class _ScanSession extends FakeWalletSession {
  StreamController<ScanProgress>? controller;
  BigInt? lastStart;

  /// Every [scan] call, scripted or not.
  int scans = 0;

  /// When set, the transaction list answers only once it completes.
  Completer<void>? listWait;

  @override
  Future<List<TxEntry>> transactions({required bool refresh}) async {
    await listWait?.future;
    return super.transactions(refresh: refresh);
  }

  @override
  Stream<ScanProgress> scan({BigInt? startHeight, bool deleteUnconfirmed = false}) {
    lastStart = startHeight;
    scans++;
    final c = controller;
    return c == null ? super.scan(startHeight: startHeight, deleteUnconfirmed: deleteUnconfirmed) : c.stream;
  }

  /// The core ends a stopped scan's stream.
  @override
  void cancelScan() {
    super.cancelScan();
    unawaited(controller?.close());
  }
}

/// What the update check finds, and how often the app asked. With [offer], every opening
/// finds it, through the phases the real check passes.
class _UpdateScript {
  /// Null: the real rule ([UpdateNotifier.supported]: this build has an updater and a platform).
  bool? supported = false;
  AvailableUpdate? offer;
  int checks = 0;
  int installs = 0;
}

class _ScriptedUpdates extends UpdateNotifier {
  _ScriptedUpdates(this.script);

  final _UpdateScript script;

  @override
  bool get supported => script.supported ?? super.supported;

  @override
  Future<void> checkOnOpening() async {
    script.checks++;
    final offer = script.offer;
    if (offer == null) return;
    state = UpdateState(UpdatePhase.checking, update: state.update);
    await Future<void>.delayed(Duration.zero);
    state = UpdateState(UpdatePhase.available, update: offer);
  }

  @override
  Future<void> install() async => script.installs++;

  void set(UpdateState value) => state = value;
}

final _update = AvailableUpdate(
  versionName: '1.6.1',
  notes: '',
  apk: ReleaseApk(
    abi: 'arm64-v8a',
    versionCode: 23,
    url: Uri.parse('https://example.org/app.apk'),
    sha256: '',
    size: 1,
  ),
);

class _Harness {
  _Harness({
    bool sealed = true,
    bool walletExists = true,
    bool advanced = false,
    bool scanSupported = false,
    this.tor = false,
  }) : scanner = FakeQrScanner(supported: scanSupported) {
    if (advanced) store.values['app.advanced'] = 'true';
    if (sealed) {
      store.values['wallet.mainnet.pinSealed'] = fakeSealedPassword(_pin);
      store.values.addAll(newWalletNoticesSeen('mainnet', null));
    }
    // Home's recovery phrase reminder (a notice, due once a day) was shown today: it is not
    // what these tests look at, and an open dock would move the rows they measure.
    store.values['wallet.mainnet.backupNoticeAt'] = '${now.millisecondsSinceEpoch}';
    service = FakeWalletService(
      existingWallets: walletExists ? {_mainnetDir} : {},
      session: session,
    );
  }

  final store = MemorySecretStore();

  /// The open settings.toml; null: none, as in most tests.
  SettingsFileController? settingsFile;

  /// The phone's installer side; null as off Android.
  UpdatePlatform? updatePlatform;
  final bio = MemoryBiometricStore(available: false);
  final files = FakeHistoryFiles();
  final session = _ScanSession();
  final FakeQrScanner scanner;

  /// A bundled tor on this device, so the Tor switch is offered.
  final bool tor;
  final updates = _UpdateScript();
  int cleanups = 0;
  late final FakeWalletService service;
  DateTime now = DateTime(2026, 9, 30, 12);
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          walletServiceProvider.overrideWithValue(service),
          walletDirProvider.overrideWithValue(
            (chain) async => '/fake/wallets/${chain.name}',
          ),
          secretStoreProvider.overrideWithValue(store),
          if (settingsFile case final file?) settingsFileProvider.overrideWithValue(file),
          biometricStoreProvider.overrideWithValue(bio),
          updatePlatformProvider.overrideWithValue(updatePlatform),
          updateProvider.overrideWith(() => _ScriptedUpdates(updates)),
          relayDirectoryProvider.overrideWithValue(_NoRelays()),
          relayProbeProvider.overrideWithValue(FakeRelayProbe()),
          slateFilesProvider.overrideWithValue(FakeSlateFiles()),
          historyFilesProvider.overrideWithValue(files),
          priceSourceProvider.overrideWithValue(_FixedPrice()),
          clockProvider.overrideWithValue(() => now),
          qrScannerProvider.overrideWithValue(scanner),
          sharedFilesCleanupProvider.overrideWithValue(() async => cleanups++),
          ...phonePresence(),
          if (tor)
            torBundleFinderProvider.overrideWithValue(
              () async => const TorBundle(binary: '/data/app/lib/arm64/libtor.so'),
            ),
        ],
        child: const WalletApp(),
      ),
    );
    await tester.pumpAndSettle();
    container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    // Home screens may keep refresh timers; unmounting cancels them.
    addTearDown(() => tester.pumpWidget(const SizedBox()));
  }

  Future<void> unlock(WidgetTester tester) async {
    expect(find.text(_l.unlockTitle), findsOneWidget);
    await typePin(tester, _pin);
    await tester.pumpAndSettle();
    expect(container.read(sessionProvider), isNotNull);
  }

  /// [openSettings] for screens with endless animations, such as a running scan.
  Future<void> openSettingsNow(
    WidgetTester tester, [
    SettingsSection? section,
  ]) async {
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => SettingsScreen(section: section),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// The Settings hub, or with [section] that page over it.
  Future<void> openSettings(
    WidgetTester tester, [
    SettingsSection? section,
  ]) async {
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => SettingsScreen(section: section),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

/// Back one page: the pages' own back link is not a Material BackButton.
Future<void> _back(WidgetTester tester) async {
  await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
  await tester.pumpAndSettle();
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

/// A tap on the widget with [key], scrolled into view first.
Future<void> _tapKey(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await _reveal(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Settings tab › Security › Lock wallet.
Future<void> _lockFromSettings(WidgetTester tester) async {
  await tester.tap(find.descendant(of: find.byType(KitTabBar), matching: find.text('Settings')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(settingsGroupKey(SettingsSection.security)));
  await tester.pumpAndSettle();
  await _tapText(tester, _l.phoneSettingsLockNow);
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await _reveal(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String label, String text) async {
  // The restore screen's phrase box has no label of its own (its hint sits inside it).
  final field = label == _l.restorePhraseLabel ? find.byType(TextField) : find.widgetWithText(TextField, label);
  // The choose and repeat steps of a PIN take their digits on the wallet's keypad.
  if (field.evaluate().isEmpty && pinPad.evaluate().isNotEmpty) {
    await typePin(tester, text);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    return;
  }
  await _reveal(tester, field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> _states(
  WidgetTester tester,
  List<AppLifecycleState> states, {
  required bool settle,
}) async {
  for (final state in states) {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }
  // A running scan animates forever, so its tests only pump.
  if (settle) await tester.pumpAndSettle();
}

/// Resumed to paused, the way a phone goes through the states.
Future<void> _leave(WidgetTester tester, {bool settle = true}) =>
    _states(tester, const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ], settle: settle);

/// Paused back to resumed.
Future<void> _return(WidgetTester tester, {bool settle = true}) =>
    _states(tester, const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ], settle: settle);

void main() {
  // An asset read inside an earlier test's fake clock never completes; the next test reads it again.
  setUp(() {
    rootBundle.evict(torSourceAsset);
    rootBundle.evict(torLicenceAsset);
  });

  group('AppSettings', () {
    test('defaults, and every setting persists in the store', () async {
      final store = MemorySecretStore();
      ProviderContainer make() => ProviderContainer(
        overrides: [secretStoreProvider.overrideWithValue(store)],
      );
      final first = make();
      final defaults = await first.read(appSettingsProvider.future);
      expect(defaults.themeMode, ThemeMode.system);
      expect(defaults.fiatCurrency, 'usd');
      expect(defaults.showFiat, isTrue);
      expect(defaults.hideBalances, isFalse);
      expect(defaults.autoLockMinutes, 15);

      final n = first.read(appSettingsProvider.notifier);
      await n.setThemeMode(ThemeMode.dark);
      await n.setFiatCurrency('EUR');
      await n.setShowFiat(false);
      await n.setHideBalances(true);
      await n.setAutoLockMinutes(null);
      first.dispose();

      final second = make();
      final saved = await second.read(appSettingsProvider.future);
      expect(saved.themeMode, ThemeMode.dark);
      expect(saved.fiatCurrency, 'eur');
      expect(saved.showFiat, isFalse);
      expect(saved.hideBalances, isTrue);
      expect(saved.autoLockMinutes, isNull);
      await second.read(appSettingsProvider.notifier).setAutoLockMinutes(0);
      second.dispose();

      // An old "immediately" reads as the shortest choice, a minute; more than an hour as 60.
      final third = make();
      expect((await third.read(appSettingsProvider.future)).autoLockMinutes, 1);
      await third.read(appSettingsProvider.notifier).setAutoLockMinutes(90);
      third.dispose();
      final fourth = make();
      expect((await fourth.read(appSettingsProvider.future)).autoLockMinutes, 60);
      fourth.dispose();
    });
  });

  group('restore by date', () {
    test('estimates a height before the real one', () {
      // get_header on node.lab.invalid: height 3,500,000 at 2026-04-21T08:33:26Z and
      // 1,000,000 at 2021-07-12T19:08:50Z.
      final h1 = mainnetHeightForDate(DateTime.utc(2026, 4, 21, 8, 33, 26));
      expect(h1 < BigInt.from(3500000), isTrue);
      expect(h1 > BigInt.from(3500000 - 30000), isTrue);
      final h2 = mainnetHeightForDate(DateTime.utc(2021, 7, 12, 19, 8, 50));
      expect(h2 < BigInt.from(1000000), isTrue);
      expect(mainnetHeightForDate(DateTime.utc(2019, 9, 1)), BigInt.one);
    });

    testWidgets('scans from the date, then offers a history import', (
      tester,
    ) async {
      final h = _Harness(sealed: false, walletExists: false);
      await h.pump(tester);
      await _tapKey(tester, firstRunMoreKey);
      await _tapKey(tester, firstRunRestoreKey);
      await _enter(tester, _l.restorePhraseLabel, h.service.phrase);
      // From the start until the month the wallet was made is picked, with the tip under it.
      await _reveal(tester, find.byKey(ScanStart.changeKey));
      expect(find.descendant(of: find.byKey(ScanStart.changeKey), matching: find.text(_l.restoreScanFromStart)), findsOneWidget);
      expect(find.byKey(ScanStart.tipKey), findsOneWidget);
      expect(find.text(_l.scanStartTip), findsOneWidget);
      // The row opens the shared month sheet at once, not an inline panel.
      await _tapKey(tester, ScanStart.changeKey);
      expect(find.byType(StartMonthPicker), findsOneWidget);
      // Year and month, no day: with no month chosen the picker opens on 2019; two years on, July.
      expect(find.text('2019'), findsOneWidget);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byKey(StartMonthPicker.laterKey));
        await tester.pump();
      }
      await tester.tap(find.byKey(StartMonthPicker.monthKey(const StartMonth(2021, 7))));
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byKey(ScanStart.changeKey), matching: find.text('July 2021')), findsOneWidget);
      expect(find.byType(StartMonthPicker), findsNothing);
      // A month picked: the restore note replaces the tip.
      expect(find.byKey(ScanStart.tipKey), findsNothing);
      expect(find.text(_l.phoneRestoreStartNote), findsOneWidget);
      // An old month: no warning that coins may be missed.
      expect(find.byKey(StartMonthRecent.recentKey), findsNothing);
      await _tapText(tester, 'Continue');
      await _enter(tester, 'PIN', _pin);
      await _enter(tester, 'Repeat PIN', _pin);

      expect(h.session.lastStart, mainnetHeightForDate(DateTime(2021, 7)));
      expect(find.text(_l.restoreDoneTitle), findsOneWidget);
      // The restored wallet may live on another device too: the offer to link one stays here.
      expect(find.text(_l.offerLinkRestore), findsOneWidget);
      expect(find.text(_l.phoneRestoreDoneBody), findsOneWidget);

      h.files.picks.add(await h.session.exportHistory());
      await _tapText(tester, 'Import wallet data');
      expect(find.text(englishStrings.historyBackupImportedTitle), findsOneWidget);
      await _tapText(tester, 'Done');
      expect(find.byType(RestoreScreen), findsNothing);
    });

    group('the Legacy Epicbox server', () {
      const key = 'app.settingsToml';
      const other = 'box.stack.invalid';

      /// The restore screen of a new install with an open settings.toml, the phrase typed.
      Future<_Harness> restoring(WidgetTester tester) async {
        final h = _Harness(sealed: false, walletExists: false);
        final file = await SettingsFileController.open(
          backend: StoreSettingsBackend(h.store, writesShippedFirst: true),
          shippedText: testSettingsText(),
          config: testConfig(),
        );
        h.settingsFile = file;
        // Not awaited: its queue lives in the test's fake time.
        addTearDown(() => unawaited(file.close()));
        expect(h.store.values[key], testSettingsText());
        await h.pump(tester);
        await _tapKey(tester, firstRunMoreKey);
        await _tapKey(tester, firstRunRestoreKey);
        await _enter(tester, _l.restorePhraseLabel, h.service.phrase);
        return h;
      }

      Future<void> pick(WidgetTester tester) async {
        await _tapKey(tester, restoreServerKey);
        await tester.tap(find.byKey(serverListRowKey(other)));
        await tester.pumpAndSettle();
        expect(find.descendant(of: find.byKey(restoreServerKey), matching: find.text(other)), findsOneWidget);
      }

      Future<void> finish(WidgetTester tester) async {
        await _tapText(tester, 'Continue');
        await _enter(tester, 'PIN', _pin);
        await _enter(tester, 'Repeat PIN', _pin);
      }

      testWidgets('left alone: the one in use, and settings.toml stays as it is', (tester) async {
        final h = await restoring(tester);
        await _reveal(tester, find.byKey(restoreServerKey));
        expect(find.descendant(of: find.byKey(restoreServerKey), matching: find.text('box.epic.invalid')), findsOneWidget);
        expect(find.text(_l.slRestoreHint), findsOneWidget);
        await finish(tester);
        expect(find.text(_l.restoreDoneTitle), findsOneWidget);
        expect(h.service.createdConfig!.epicboxDomain, 'box.epic.invalid');
        expect(h.store.values[key], testSettingsText());
        expect(await restoreNoticeDue(h.store, chain: 'mainnet'), isFalse, reason: 'restored on the server shown: the old address is kept');
      });

      testWidgets('picked: first in settings.toml once the wallet is made, and the wallet listens there', (tester) async {
        final h = await restoring(tester);
        await pick(tester);
        expect(h.store.values[key], testSettingsText(), reason: 'a pick alone writes nothing');
        await finish(tester);
        expect(find.text(_l.restoreDoneTitle), findsOneWidget);
        expect(h.session.openedConfig!.epicboxDomain, other);
        expect(h.container.read(walletConfigProvider)!.epicboxDomain, other);
        expect(await restoreNoticeDue(h.store, chain: 'mainnet'), isFalse, reason: 'the old address is kept: nothing changed');
        // As the next start reads it.
        expect(HostSettings.fromText(h.store.values[key]!, config: testConfig()).epicboxUse, other);
      });

      testWidgets('a restore that fails, or is left, writes nothing', (tester) async {
        final h = await restoring(tester);
        await pick(tester);
        await _tapText(tester, 'Continue');
        h.service.createGate = Completer<void>()
          ..future.ignore()
          ..completeError(const WalletError(kind: WalletErrorKind.walletBusy, message: 'busy'));
        await _enter(tester, 'PIN', _pin);
        await _enter(tester, 'Repeat PIN', _pin);
        expect(find.text(_l.restoreDoneTitle), findsNothing);
        expect(h.service.createdConfig, isNull);
        expect(h.store.values[key], testSettingsText());
        await _back(tester);
        await _back(tester);
        expect(h.store.values[key], testSettingsText());
      });

      testWidgets('no server in the list: the row says so and the restore works', (tester) async {
        final h = await restoring(tester);
        await h.settingsFile!.setAll({'epicbox.servers': <String>[]});
        await tester.pumpAndSettle();
        await _reveal(tester, find.byKey(restoreServerKey));
        expect(find.descendant(of: find.byKey(restoreServerKey), matching: find.text(_l.deskSlNoEpicboxTitle)), findsOneWidget);
        await finish(tester);
        expect(find.text(_l.restoreDoneTitle), findsOneWidget);
      });
    });
  });

  group('theme', () {
    testWidgets('applies the saved theme and follows changes', (tester) async {
      final h = _Harness();
      h.store.values['app.theme'] = 'dark';
      await h.pump(tester);
      MaterialApp app() => tester.widget(find.byType(MaterialApp));
      expect(app().themeMode, ThemeMode.dark);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.display);
      await _tapText(tester, _l.settingsTheme);
      await _tapText(tester, _l.settingsThemeLight);
      expect(app().themeMode, ThemeMode.light);
      expect(h.store.values['app.theme'], 'light');
    });
  });

  group('language', () {
    testWidgets('follows the system until one is picked by its own name', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      MaterialApp app() => tester.widget(find.byType(MaterialApp));
      expect(app().locale, isNull);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.display);
      // The theme and the language both follow the system.
      expect(find.text('System'), findsNWidgets(2));
      await _tapText(tester, 'Language');
      for (final language in appLanguages) {
        expect(find.text(language.name), findsOneWidget);
      }
      // A flag by each language's name; the system row has a globe instead.
      expect(find.byType(LanguageFlag), findsNWidgets(appLanguages.length));
      await _tapText(tester, 'Deutsch');
      expect(h.store.values['app.language'], 'de');
      expect(h.container.read(appSettingsProvider).value?.language, 'de');
      expect(app().locale, const Locale('de'));
    });
  });

  group('language on first run', () {
    // The language the app's screens speak after the first frame, with [system] as the phone's
    // languages and [saved] as the stored choice.
    Future<String> uiLanguage(
      WidgetTester tester,
      List<Locale> system, {
      String? saved,
    }) async {
      tester.platformDispatcher.localesTestValue = system;
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final h = _Harness();
      if (saved != null) h.store.values['app.language'] = saved;
      await h.pump(tester);
      return AppLocalizations.of(tester.element(find.byType(Navigator).first))
          .localeName;
    }

    testWidgets('a system language the app has is the language', (tester) async {
      expect(await uiLanguage(tester, [const Locale('de', 'DE')]), 'de');
    });

    testWidgets('the first of the system languages the app has wins', (
      tester,
    ) async {
      expect(
        await uiLanguage(tester, [const Locale('ja'), const Locale('th')]),
        'th',
      );
    });

    testWidgets('a system language the app lacks gives English', (tester) async {
      expect(await uiLanguage(tester, [const Locale('ja')]), 'en');
    });

    testWidgets('an explicit choice beats the system', (tester) async {
      expect(
        await uiLanguage(tester, [const Locale('de')], saved: 'pl'),
        'pl',
      );
    });
  });

  group('hub', () {
    testWidgets('shows the groups in order, and each opens its page', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester);
      final order = [
        // The wallet first, then the places a person sets; Advanced is last.
        settingsGroupKey(SettingsSection.wallet),
        settingsGroupKey(SettingsSection.security),
        settingsGroupKey(SettingsSection.transactions),
        settingsGroupKey(SettingsSection.display),
        settingsGroupKey(SettingsSection.privacyNetwork),
        settingsLinkedDevicesKey,
        settingsHelpKey,
        settingsGroupKey(SettingsSection.advanced),
      ];
      var last = -1.0;
      for (final key in order) {
        expect(find.byKey(key), findsOneWidget, reason: '$key');
        final top = tester.getTopLeft(find.byKey(key)).dy;
        expect(top, greaterThan(last), reason: '$key');
        last = top;
      }
      // About is reached from Help, not from the hub.
      expect(find.byKey(settingsGroupKey(SettingsSection.about)), findsNothing);
      for (final section in SettingsSection.values.where((s) => s != SettingsSection.about)) {
        await _reveal(tester, find.byKey(settingsGroupKey(section)));
        await tester.tap(find.byKey(settingsGroupKey(section)));
        await tester.pumpAndSettle();
        expect(find.byKey(settingsSectionKey(section)), findsOneWidget);
        await _back(tester);
      }
      await _reveal(tester, find.byKey(settingsHelpKey));
      await tester.tap(find.byKey(settingsHelpKey));
      await tester.pumpAndSettle();
      expect(find.byType(HelpScreen), findsOneWidget);
    });

    testWidgets('Security starts with the recovery phrase and ends with Lock now; '
        'This wallet ends with Delete', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.security);
      List<String> titles() => tester
          .widgetList<KitRow>(find.byType(KitRow))
          .map((r) => r.title)
          .toList();
      expect(titles().first, _l.backupTitle);
      await _reveal(tester, find.text(_l.phoneSettingsLockNow));
      expect(titles().last, _l.phoneSettingsLockNow);
      await _back(tester);
      await _back(tester);
      await h.openSettings(tester, SettingsSection.wallet);
      await _reveal(tester, find.text(_l.settingsDeleteWallet));
      expect(titles().last, _l.settingsDeleteWallet);
    });

    testWidgets('Privacy & network opens at once with the Connection mode '
        'rows under the Network header', (tester) async {
      final h = _Harness(tor: true);
      await h.pump(tester);
      await h.unlock(tester);
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const SettingsScreen(privacy: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(settingsSectionKey(SettingsSection.privacyNetwork)),
        findsOneWidget,
      );
      expect(find.byKey(networkSectionKey), findsOneWidget);
      // Tor only is the one whole-wallet Tor control; there is no Tor switch.
      // Without Tor there is no Tor only row; Standard heads the modes.
      final mode = networkModeRowKey(torBuilt ? NetworkMode.torOnly : NetworkMode.standard);
      expect(find.byKey(mode), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(mode)).dy,
        greaterThan(tester.getTopLeft(find.byKey(networkSectionKey)).dy),
      );
    });
  });

  group('updates on opening', () {
    testWidgets('checks at start, on unlock and on a resume, never between', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      // Locked at start: the unlock is the opening.
      expect(h.updates.checks, 0);
      await h.unlock(tester);
      expect(h.updates.checks, 1);

      // Time on screen and a trip to Settings check nothing.
      await tester.pump(const Duration(minutes: 10));
      await h.openSettings(tester);
      await _back(tester);
      await tester.pumpAndSettle();
      expect(h.updates.checks, 1);

      // Opened again without an unlock.
      await _leave(tester);
      h.now = h.now.add(const Duration(minutes: 1));
      await _return(tester);
      expect(h.updates.checks, 2);

      // A system dialog (inactive and back) and a file picker are not openings.
      await _states(tester, const [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ], settle: true);
      final hold = Completer<void>();
      unawaited(
        h.container
            .read(autoLockHoldProvider.notifier)
            .during(() => hold.future),
      );
      await _leave(tester);
      await _return(tester);
      hold.complete();
      await tester.pumpAndSettle();
      expect(h.updates.checks, 2);

      // Away past the timeout: it locks, and the unlock checks once.
      await _leave(tester);
      h.now = h.now.add(const Duration(minutes: 15));
      await _return(tester);
      expect(h.container.read(sessionProvider), isNull);
      expect(h.updates.checks, 2);
      await h.unlock(tester);
      expect(h.updates.checks, 3);
    });

    testWidgets(
      'the card offers a version once: seen as it shows, not again after reopening or after '
      'lock and unlock, while the line stays on Home; a newer version shows again',
      (tester) async {
        final h = _Harness()..updates.offer = _update;
        h.session.summaryValue = _withCoins;
        await h.pump(tester);
        await h.unlock(tester);
        Finder notice([String version = '1.6.1']) => find.descendant(
          of: find.byKey(noticeKey),
          matching: find.text('Version $version is available.'),
        );
        Finder line() => find.byKey(updateLineKey);
        expect(notice(), findsOneWidget);
        expect(h.store.values[updateNoticeDismissedKey], '1.6.1');
        expect(line(), findsNothing, reason: 'the card says it while it shows');
        await tester.tap(
          find.descendant(
            of: find.byKey(noticeKey),
            matching: byTip(_l.commonClose),
          ),
        );
        await tester.pumpAndSettle();
        expect(notice(), findsNothing);
        expect(line(), findsOneWidget);
        expect(find.descendant(of: line(), matching: find.text('Version 1.6.1 is available.')), findsOneWidget);

        await _leave(tester);
        await _return(tester);
        expect(notice(), findsNothing);
        expect(line(), findsOneWidget);
        await _lockFromSettings(tester);
        await h.unlock(tester);
        expect(notice(), findsNothing);
        expect(line(), findsOneWidget);

        h.updates.offer = AvailableUpdate(
          versionName: '1.6.2',
          notes: '',
          apk: _update.apk,
        );
        await _leave(tester);
        await _return(tester);
        expect(notice('1.6.2'), findsOneWidget);
        h.container.read(noticeProvider.notifier).clear();
      },
    );

    testWidgets('an update shows on Home: nothing on the Settings tab; the line on Home installs', (
      tester,
    ) async {
      final h = _Harness()
        ..updates.supported = true
        ..updates.offer = _update;
      h.session.summaryValue = _withCoins;
      await h.pump(tester);
      await h.unlock(tester);
      Finder notice() => find.descendant(
        of: find.byKey(noticeKey),
        matching: find.text('Version 1.6.1 is available.'),
      );
      Finder line() => find.byKey(updateLineKey);
      expect(notice(), findsOneWidget);
      expect(find.byType(Badge), findsNothing);
      // The card passes; the line stays.
      h.container.read(noticeProvider.notifier).clear();
      await tester.pumpAndSettle();
      expect(line(), findsOneWidget);
      await tester.tap(find.descendant(of: find.byType(KitTabBar), matching: find.text('Settings')));
      await tester.pumpAndSettle();
      expect(line(), findsNothing);
      expect(find.textContaining('1.6.1'), findsNothing);
      expect(find.textContaining('Update to'), findsNothing);
      expect(find.text(_l.updateInstallButton), findsNothing);
      expect(find.byType(Badge), findsNothing);
      await tester.tap(find.descendant(of: find.byType(KitTabBar), matching: find.text('Home')));
      await tester.pumpAndSettle();
      expect(line(), findsOneWidget);
      await tester.tap(find.descendant(of: line(), matching: find.text(_l.updateInstallButton)));
      await tester.pumpAndSettle();
      expect(h.updates.installs, 1);
    });
  });

  group('auto-lock', () {
    testWidgets('locks after the timeout, not before', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);

      // The default is 15 minutes away.
      await _leave(tester);
      h.now = h.now.add(const Duration(minutes: 14));
      await _return(tester);
      expect(h.container.read(sessionProvider), isNotNull);

      await _leave(tester);
      h.now = h.now.add(const Duration(minutes: 15));
      await _return(tester);
      expect(h.container.read(sessionProvider), isNull);
      expect(find.text(_l.unlockTitle), findsOneWidget);
    });

    testWidgets('never, and the shortest choice (a minute)', (tester) async {
      final h = _Harness();
      h.store.values['app.auto_lock'] = 'never';
      await h.pump(tester);
      await h.unlock(tester);
      await _leave(tester);
      h.now = h.now.add(const Duration(days: 1));
      await _return(tester);
      expect(h.container.read(sessionProvider), isNotNull);

      await h.container
          .read(appSettingsProvider.notifier)
          .setAutoLockMinutes(1);
      await _leave(tester);
      h.now = h.now.add(const Duration(seconds: 59));
      await _return(tester);
      expect(h.container.read(sessionProvider), isNotNull);
      await _leave(tester);
      h.now = h.now.add(const Duration(minutes: 1));
      await _return(tester);
      expect(h.container.read(sessionProvider), isNull);
    });

    testWidgets('waits for a running scan to finish', (tester) async {
      final h = _Harness();
      h.session.controller = StreamController<ScanProgress>();
      await h.pump(tester);
      await h.unlock(tester);
      unawaited(h.container.read(scanProvider.notifier).run());
      await tester.pump();
      expect(h.container.read(scanProvider).running, isTrue);

      // Away, the scan pauses (Android cuts the network); back, it goes on as a new scan.
      await _leave(tester, settle: false);
      expect(h.container.read(scanProvider).paused, isTrue);
      h.session.controller = StreamController<ScanProgress>();
      h.now = h.now.add(const Duration(minutes: 20));
      await _return(tester, settle: false);
      await tester.pump();
      expect(h.container.read(sessionProvider), isNotNull);
      expect(h.session.scans, 2);

      h.session.controller!.add(
        const ScanProgress(percent: 100, message: 'Done', finished: true),
      );
      await h.session.controller!.close();
      await tester.pumpAndSettle();
      expect(h.container.read(sessionProvider), isNull);
      expect(find.text(_l.unlockTitle), findsOneWidget);
    });

    testWidgets('a trip to the file picker does not count', (tester) async {
      final h = _Harness();
      h.store.values['app.auto_lock'] = '1';
      await h.pump(tester);
      await h.unlock(tester);
      final hold = Completer<void>();
      unawaited(
        h.container
            .read(autoLockHoldProvider.notifier)
            .during(() => hold.future),
      );
      await _leave(tester);
      h.now = h.now.add(const Duration(minutes: 10));
      await _return(tester);
      hold.complete();
      await tester.pumpAndSettle();
      expect(h.container.read(sessionProvider), isNotNull);
    });

    testWidgets('a resume does not drain the payments address: the listener takes payments', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      // Opening drained once; the listener has not connected yet.
      expect(h.session.drainPaymentCalls, 1);

      await _leave(tester);
      h.now = h.now.add(const Duration(minutes: 2));
      await _return(tester);
      expect(h.session.drainPaymentCalls, 1, reason: 'presence resumes the relays; no drain on resume');

      h.session.listenerEvents.add(const ListenerEvent(kind: ListenerEventKind.connected, message: 'a'));
      await tester.pumpAndSettle();
      await _leave(tester);
      h.now = h.now.add(const Duration(minutes: 2));
      await _return(tester);
      expect(h.session.drainPaymentCalls, 1);
      await tester.pump(const Duration(minutes: 2));
    });

    testWidgets('closes the wallet in the background once the time passes', (tester) async {
      final h = _Harness();
      h.store.values['app.auto_lock'] = '1';
      (AppLog.sink as MemoryLogSink).entries.clear();
      await h.pump(tester);
      await h.unlock(tester);
      expect(h.session.listenerEvents.hasListener, isTrue);

      // Android keeps the app alive: no resume comes.
      await _leave(tester, settle: false);
      await tester.pump(const Duration(seconds: 59));
      expect(h.container.read(sessionProvider), isNotNull);
      await tester.pump(const Duration(seconds: 1));
      expect(h.container.read(sessionProvider), isNull);
      expect(h.session.disposeCalls, 1);
      expect(h.container.read(lockReasonProvider), LockReason.timeout);
      expect(
        (AppLog.sink as MemoryLogSink).lines.where((l) => l.endsWith('dart.session: auto-lock in background')),
        hasLength(1),
      );

      // Nothing of the session runs on: the listener's stream is let go, and a drain or a
      // restart asked now does nothing.
      expect(h.session.listenerEvents.hasListener, isFalse);
      final starts = h.session.listenerStarts;
      final drains = h.session.drainPaymentCalls;
      await h.container.read(paymentsDrainProvider.notifier).drain();
      await h.container.read(listenerProvider.notifier).restart();
      await tester.pump(const Duration(minutes: 1));
      expect(h.session.listenerStarts, starts);
      expect(h.session.drainPaymentCalls, drains);

      // Back, the unlock screen.
      h.now = h.now.add(const Duration(minutes: 2));
      await _return(tester);
      expect(h.container.read(sessionProvider), isNull);
      expect(find.text(_l.unlockTitle), findsOneWidget);
    });

    testWidgets('no background lock during a trip to the file picker', (tester) async {
      final h = _Harness();
      h.store.values['app.auto_lock'] = '1';
      await h.pump(tester);
      await h.unlock(tester);
      final hold = Completer<void>();
      unawaited(h.container.read(autoLockHoldProvider.notifier).during(() => hold.future));
      await _leave(tester);
      h.now = h.now.add(const Duration(minutes: 2));
      await tester.pump(const Duration(minutes: 2));
      expect(h.container.read(sessionProvider), isNotNull);
      expect(h.session.disposeCalls, 0);
      await _return(tester);
      hold.complete();
      await tester.pumpAndSettle();
      expect(h.container.read(sessionProvider), isNotNull);
    });

    testWidgets('no background lock mid-scan: it locks once the scan ends', (tester) async {
      final h = _Harness();
      h.store.values['app.auto_lock'] = '1';
      h.session.controller = StreamController<ScanProgress>();
      await h.pump(tester);
      await h.unlock(tester);
      unawaited(h.container.read(scanProvider.notifier).run());
      await tester.pump();

      await _leave(tester, settle: false);
      expect(h.container.read(scanProvider).paused, isTrue);
      h.now = h.now.add(const Duration(minutes: 2));
      await tester.pump(const Duration(minutes: 2));
      expect(h.container.read(sessionProvider), isNotNull);
      expect(h.session.disposeCalls, 0);

      h.session.controller = StreamController<ScanProgress>();
      await _return(tester, settle: false);
      await tester.pump();
      expect(h.container.read(sessionProvider), isNotNull);
      h.session.controller!.add(const ScanProgress(percent: 100, message: 'Done', finished: true));
      await h.session.controller!.close();
      await tester.pumpAndSettle();
      expect(h.container.read(sessionProvider), isNull);
      expect(find.text(_l.unlockTitle), findsOneWidget);
    });

    testWidgets('a recheck the app started by itself does not hold the lock; it runs again after the unlock', (tester) async {
      final h = _Harness();
      h.store.values['app.auto_lock'] = '1';
      h.session.controller = StreamController<ScanProgress>();
      await h.pump(tester);
      await h.unlock(tester);
      final before = h.session.scans;
      h.session.invoiceEventsController.add(const InvoiceEvent(kind: InvoiceEventKind.receiveSuperseded, slateId: 'x'));
      await tester.pump();
      await tester.pump();
      expect(h.container.read(scanProvider).running, isTrue);
      expect(h.session.scans, before + 1);

      await _leave(tester, settle: false);
      h.now = h.now.add(const Duration(minutes: 2));
      await tester.pump(const Duration(minutes: 2));
      expect(h.container.read(sessionProvider), isNull);

      h.session.controller = null;
      await _return(tester);
      await h.unlock(tester);
      expect(h.session.scans, before + 2);
      expect(h.container.read(scanProvider).running, isFalse);
    });

    testWidgets('a payment under way when the scan ends: it locks once the payment is done', (tester) async {
      final h = _Harness();
      h.store.values['app.auto_lock'] = '1';
      h.session.controller = StreamController<ScanProgress>();
      await h.pump(tester);
      await h.unlock(tester);
      unawaited(h.container.read(scanProvider.notifier).run());
      await tester.pump();
      await _leave(tester, settle: false);
      h.now = h.now.add(const Duration(minutes: 2));
      await tester.pump(const Duration(minutes: 2));
      h.session.controller = StreamController<ScanProgress>();
      await _return(tester, settle: false);
      await tester.pump();

      final paying = Completer<void>();
      unawaited(h.container.read(autoLockHoldProvider.notifier).payment(() => paying.future));
      h.session.controller!.add(const ScanProgress(percent: 100, message: 'Done', finished: true));
      await h.session.controller!.close();
      await tester.pumpAndSettle();
      expect(h.container.read(sessionProvider), isNotNull, reason: 'the wallet locked under the payment');
      expect(h.session.disposeCalls, 0);

      paying.complete();
      await tester.pumpAndSettle();
      expect(h.container.read(sessionProvider), isNull);
      expect(find.text(_l.unlockTitle), findsOneWidget);
    });

    // A payment holds the lock up only while it runs; the time away counts from the leaving.
    group('the app is left while a payment runs', () {
      Future<(_Harness, Completer<void>)> leaving(WidgetTester tester) async {
        final h = _Harness();
        h.store.values['app.auto_lock'] = '1';
        await h.pump(tester);
        await h.unlock(tester);
        final paying = Completer<void>();
        unawaited(h.container.read(autoLockHoldProvider.notifier).payment(() => paying.future));
        await _leave(tester, settle: false);
        return (h, paying);
      }

      Future<void> away(WidgetTester tester, _Harness h, Duration time) async {
        h.now = h.now.add(time);
        await tester.pump(time);
      }

      testWidgets('the time passes first: it locks once the payment is done', (tester) async {
        final (h, paying) = await leaving(tester);
        await away(tester, h, const Duration(minutes: 5));
        expect(h.container.read(sessionProvider), isNotNull, reason: 'the payment is not cut');
        paying.complete();
        // The lock runs in a timer of its own, so the clock must move.
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();
        expect(h.container.read(sessionProvider), isNull);
        expect(h.container.read(lockReasonProvider), LockReason.timeout);
        await _return(tester);
        expect(find.text(_l.unlockTitle), findsOneWidget);
      });

      testWidgets('the payment is done first: it locks when the time since the leaving passed', (tester) async {
        final (h, paying) = await leaving(tester);
        await away(tester, h, const Duration(seconds: 40));
        paying.complete();
        await away(tester, h, const Duration(seconds: 19));
        expect(h.container.read(sessionProvider), isNotNull);
        await away(tester, h, const Duration(seconds: 1));
        expect(h.container.read(sessionProvider), isNull);
        await _return(tester);
      });

      testWidgets('back after the time while it still runs: it locks once the payment is done', (tester) async {
        final (h, paying) = await leaving(tester);
        h.now = h.now.add(const Duration(minutes: 5));
        await _return(tester);
        expect(h.container.read(sessionProvider), isNotNull);
        paying.complete();
        await tester.pumpAndSettle();
        expect(h.container.read(sessionProvider), isNull);
        expect(find.text(_l.unlockTitle), findsOneWidget);
      });

      testWidgets('back before the time: it stays open', (tester) async {
        final (h, paying) = await leaving(tester);
        await away(tester, h, const Duration(seconds: 30));
        await _return(tester);
        h.now = h.now.add(const Duration(minutes: 5));
        paying.complete();
        await tester.pumpAndSettle();
        expect(h.container.read(sessionProvider), isNotNull);
      });

      testWidgets('how the payment ended, said right before the lock it held up, is said again after the unlock', (tester) async {
        final (h, paying) = await leaving(tester);
        final say = noticeWhenOpen(h.container);
        await away(tester, h, const Duration(minutes: 5));
        say('It ended.', level: NoticeLevel.error);
        paying.complete();
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();
        expect(h.container.read(sessionProvider), isNull);
        expect(h.container.read(noticeProvider).latest, isNull, reason: 'nothing over the unlock screen');
        await _return(tester);
        h.container.read(noticeProvider.notifier).clear();
        await h.unlock(tester);
        expect(h.container.read(noticeProvider).latest?.text, 'It ended.');

        // Once: the next lock and unlock say nothing.
        h.container.read(noticeProvider.notifier).clear();
        h.container.read(sessionProvider.notifier)
          ..lock()
          ..unlocked(h.session);
        await tester.pumpAndSettle();
        expect(h.container.read(noticeProvider).latest, isNull);
      });

      testWidgets('how the payment ended, on screen for a while before a lock, is not said again', (tester) async {
        final h = _Harness();
        await h.pump(tester);
        await h.unlock(tester);
        noticeWhenOpen(h.container)('It ended.', level: NoticeLevel.error);
        await away(tester, h, const Duration(seconds: 10));
        h.container.read(noticeProvider.notifier).clear();
        h.container.read(sessionProvider.notifier)
          ..lock()
          ..unlocked(h.session);
        await tester.pumpAndSettle();
        expect(h.container.read(noticeProvider).latest, isNull);
      });
    });

    testWidgets('a return before the time stops the background timer', (tester) async {
      final h = _Harness();
      h.store.values['app.auto_lock'] = '1';
      await h.pump(tester);
      await h.unlock(tester);
      await _leave(tester, settle: false);
      h.now = h.now.add(const Duration(seconds: 50));
      await tester.pump(const Duration(seconds: 50));
      await _return(tester);
      expect(h.container.read(sessionProvider), isNotNull);

      // On screen, the time away is over: nothing fires later.
      h.now = h.now.add(const Duration(minutes: 2));
      await tester.pump(const Duration(minutes: 2));
      expect(h.container.read(sessionProvider), isNotNull);
      expect(h.session.disposeCalls, 0);
    });

    testWidgets('the setting at the time of leaving counts', (tester) async {
      final h = _Harness();
      h.store.values['app.auto_lock'] = '1';
      await h.pump(tester);
      await h.unlock(tester);
      await _leave(tester, settle: false);
      // A change while away (another path to the store) waits for the next time away.
      await h.container.read(appSettingsProvider.notifier).setAutoLockMinutes(15);
      await tester.pump(const Duration(minutes: 1));
      expect(h.container.read(sessionProvider), isNull);
      h.now = h.now.add(const Duration(minutes: 1));
      await _return(tester);
      expect(find.text(_l.unlockTitle), findsOneWidget);
    });
  });

  group('biometric unlock', () {
    _Harness withBiometrics({bool succeed = true}) {
      final h = _Harness();
      h.bio
        ..available = true
        ..succeed = succeed
        ..values['wallet.mainnet.pin'] = _pin;
      h.store.values['wallet.mainnet.pinBiometrics'] = '1';
      return h;
    }

    testWidgets('a cold start prompts once', (tester) async {
      final h = withBiometrics();
      await h.pump(tester);
      expect(h.bio.prompts, 1);
      expect(h.container.read(sessionProvider), isNotNull);
    });

    testWidgets('Lock wallet waits for a tap on Use biometrics', (
      tester,
    ) async {
      final h = withBiometrics();
      await h.pump(tester);
      expect(h.bio.prompts, 1);

      await _lockFromSettings(tester);
      expect(h.container.read(sessionProvider), isNull);
      expect(find.text(_l.unlockTitle), findsOneWidget);
      expect(pinPad, findsOneWidget);
      expect(h.bio.prompts, 1);

      await tester.tap(pinBiometricsKey);
      await tester.pumpAndSettle();
      expect(h.bio.prompts, 2);
      expect(h.container.read(sessionProvider), isNotNull);
    });

    testWidgets('a dismissed prompt is not offered again on a return', (
      tester,
    ) async {
      final h = withBiometrics(succeed: false);
      await h.pump(tester);
      expect(h.bio.prompts, 1);
      expect(find.text(_l.unlockTitle), findsOneWidget);

      await _leave(tester);
      h.now = h.now.add(const Duration(minutes: 10));
      await _return(tester);
      expect(h.bio.prompts, 1);
      expect(find.text(_l.unlockTitle), findsOneWidget);
    });

    testWidgets('the auto-lock timeout prompts again', (tester) async {
      final h = withBiometrics();
      await h.pump(tester);
      expect(h.bio.prompts, 1);

      await _leave(tester);
      h.now = h.now.add(const Duration(minutes: 15));
      await _return(tester);
      expect(h.bio.prompts, 2);
      expect(h.container.read(sessionProvider), isNotNull);
    });
  });

  group('security', () {
    testWidgets('change PIN asks for the current PIN and a new one twice', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.security);
      await _tapText(tester, _l.settingsChangePin);

      // The current PIN, the new one and its repeat are typed on one pad that stays put.
      expect(find.byType(TextField), findsNothing);
      expect(find.text(_l.settingsPinEnterCurrent), findsOneWidget);
      final at = tester.getRect(pinPad);
      await _enter(tester, 'Current PIN', '000000');
      expect(find.textContaining('Wrong PIN'), findsOneWidget);
      expect(tester.getRect(pinPad), at, reason: 'the message has its room');
      await _enter(tester, 'Current PIN', _pin);
      expect(find.text(_l.settingsPinChooseNew(6)), findsOneWidget);
      expect(tester.getRect(pinPad), at);
      await _enter(tester, 'New PIN', '654321');
      expect(find.text(_l.pinConfirmTitle), findsOneWidget);
      expect(tester.getRect(pinPad), at);
      await _enter(tester, 'Repeat PIN', '654321');

      // Back on settings, the quiet line over the page, and gone after a while.
      expect(find.byType(ChangePinScreen), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(noticeQuietKey),
          matching: find.text(_l.settingsPinChanged),
        ),
        findsOneWidget,
      );
      final docked = tester.getTopLeft(find.text('Change PIN'));
      // The notice is a toast over the screen: its dock takes no room.
      expect(tester.getSize(find.byType(NoticeDock)).height, 0);
      await tester.pump(noticeDuration(NoticeLevel.success));
      await tester.pumpAndSettle();
      expect(find.text(_l.settingsPinChanged), findsNothing);
      // The toast left, and the row under the finger stayed where it was.
      expect(tester.getTopLeft(find.text('Change PIN')), docked);
      expect(
        h.store.values['wallet.mainnet.pinSealed'],
        fakeSealedPassword('654321'),
      );
      expect(h.service.confirmedPinChanges.last, fakeSealedPassword('654321'));
    });

    testWidgets('Delete wallet names the open payments, and nothing when none is open or the list fails', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.wallet);
      Future<void> shows(Matcher line) async {
        await _tapText(tester, _l.settingsDeleteWallet);
        expect(find.byType(DeleteWalletDialog), findsOneWidget);
        expect(find.textContaining('Open payments'), line);
        await _tapText(tester, _l.settingsDeleteKeep);
      }

      h.session.transactionsValue = [
        fakeTx(key: 's:a', id: 37, kind: TxKind.sent, status: TxStatus.awaitingConfirmation),
        fakeTx(key: 's:b', id: 38, kind: TxKind.sent, status: TxStatus.confirmed),
      ];
      await shows(findsOneWidget);
      h.session.transactionsValue = [];
      await shows(findsNothing);
      // A list that cannot be read.
      h.session.transactionsValue = <Object>['x'].cast<TxEntry>();
      await shows(findsNothing);
    });

    testWidgets('delete needs the warning, the word and the PIN', (
      tester,
    ) async {
      final h = _Harness();
      // History backup records of this network, and one of another network that must stay.
      h.store.values['app.history_exported.mainnet'] = '1790000000';
      h.store.values['app.history_reminder_dismissed.mainnet'] = '1790000001';
      h.store.values['app.history_exported.floonet'] = '1790000002';
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.wallet);
      await _tapText(tester, _l.settingsDeleteWallet);

      // The destructive confirm is the outlined risk style (one dialog anatomy).
      DangerButton deleteButton() =>
          tester.widget(find.widgetWithText(DangerButton, 'Delete wallet'));
      expect(deleteButton().onPressed, isNull);
      await tester.tap(find.text(_l.settingsDeleteHavePhrase));
      await tester.pump();
      expect(deleteButton().onPressed, isNull);
      await _enter(tester, 'Type “delete” to confirm', 'delet');
      expect(deleteButton().onPressed, isNull);
      await _enter(tester, 'Type “delete” to confirm', 'delete');
      expect(deleteButton().onPressed, isNotNull);
      await tester.tap(find.text('Delete wallet').last);
      await tester.pumpAndSettle();

      // Cancelling the PIN keeps the wallet.
      await _tapText(tester, 'Cancel');
      expect(h.service.deletedWallets, isEmpty);

      await _tapText(tester, 'Delete wallet');
      await tester.tap(find.text(_l.settingsDeleteHavePhrase));
      await _enter(tester, 'Type “delete” to confirm', 'delete');
      await tester.tap(find.text('Delete wallet').last);
      await tester.pumpAndSettle();
      await _enter(tester, 'PIN', _pin);

      expect(h.service.deletedWallets, [_mainnetDir]);
      expect(h.cleanups, 1);
      expect(h.store.values['wallet.mainnet.pinSealed'], isNull);
      // A new wallet on this network starts without the deleted one's backup dates.
      expect(h.store.values['app.history_exported.mainnet'], isNull);
      expect(h.store.values['app.history_reminder_dismissed.mainnet'], isNull);
      expect(h.store.values['app.history_exported.floonet'], '1790000002');
      final settings = h.container.read(appSettingsProvider).value!;
      expect(settings.historyExportedAt, {'floonet': 1790000002});
      expect(settings.historyReminderDismissedAt, isEmpty);
      expect(h.container.read(sessionProvider), isNull);
      expect(find.byKey(firstRunCreateKey), findsOneWidget);
    });
  });

  group('history backup', () {
    testWidgets('exports the backup and the CSV, and imports', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.wallet);

      await _tapText(tester, _l.settingsExportHistory);
      // Share comes first: the copy that matters is the one off this phone.
      // What the file holds, that it is not the recovery phrase, and the order of a restore.
      expect(find.text(backupFileNote(englishStrings)), findsOneWidget);
      expect(backupFileNote(englishStrings), contains('enter the recovery phrase first'));
      expect(
        tester.getTopLeft(find.text(_l.historyBackupShare)).dy <
            tester.getTopLeft(find.text('Save to device')).dy,
        isTrue,
      );
      await _tapText(tester, 'Save to device');
      expect(h.files.saved.single.name, 'epic-wallet-data-20260930.wfeh');
      expect(h.files.saved.single.bytes, isNotEmpty);
      expect(
        find.text('Saved epic-wallet-data-20260930.wfeh'),
        findsOneWidget,
      );

      await _tapText(tester, _l.phoneSettingsCsv);
      expect(find.textContaining('not encrypted'), findsWidgets);
      await tester.tap(find.widgetWithText(FilledButton, 'Export CSV'));
      await tester.pumpAndSettle();
      await _tapText(tester, 'Share');
      expect(h.files.shared.single.name, 'epic-payments-20260930.csv');
      expect(h.files.saved, hasLength(1));

      h.files.picks.add(h.files.saved.first.bytes);
      await _tapText(tester, 'Import wallet data');
      expect(find.text(englishStrings.historyBackupImportedTitle), findsOneWidget);
      await _tapText(tester, 'Done');

      // A cancelled pick does nothing.
      await _tapText(tester, 'Import wallet data');
      expect(find.text(englishStrings.historyBackupImportedTitle), findsNothing);

      h.session.importError = const WalletError(
        kind: WalletErrorKind.invalidArgument,
        message: 'This history file belongs to a different wallet',
      );
      h.files.picks.add(Uint8List.fromList([1, 2, 3]));
      await _tapText(tester, 'Import wallet data');
      // An error notice, not a dialog.
      expect(find.byType(AlertDialog), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(noticeKey),
          matching: find.text(
            'Could not import the wallet data. '
            'This file belongs to a different wallet.',
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('saves straight to the device where nothing can share', (
      tester,
    ) async {
      final h = _Harness();
      h.files.canShare = false;
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.wallet);
      await _tapText(tester, _l.settingsExportHistory);
      expect(find.text('Share'), findsNothing);
      expect(h.files.saved.single.name, 'epic-wallet-data-20260930.wfeh');
    });

    testWidgets('dismissing the choice exports nothing', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.wallet);
      await _tapText(tester, _l.settingsExportHistory);
      await tester.tapAt(const Offset(200, 100));
      await tester.pumpAndSettle();
      expect(h.files.saved, isEmpty);
      expect(h.files.shared, isEmpty);
    });

    test('one summary says what came back', () {
      expect(
        backupRestoredText(englishStrings, payments: 12, notes: 1, contacts: 4, pairings: 2, invoices: 3, settings: true),
        'Imported: 12 payments, 1 note, 4 contacts, 2 pairings, 3 invoices and settings.',
      );
      expect(backupRestoredText(englishStrings, contacts: 1), 'Imported: 1 contact.');
      expect(
        backupRestoredText(englishStrings, payments: 2, alreadyHere: 3),
        'Imported: 2 payments. 3 records were already here.',
      );
      expect(backupRestoredText(englishStrings, alreadyHere: 3), 'The file held nothing new.');
    });
  });

  group('wallet', () {
    testWidgets('Recheck balance without Recheck from a height: from the start by default, or a month', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.wallet);

      await _tapText(tester, _l.settingsRescan);
      // The shared scan-start line (scan_start.dart): from the start, with the tip; the calendar
      // opens the month only, the height stays behind the Advanced switch.
      expect(find.text(_l.restoreScanningFromStart), findsOneWidget);
      expect(find.text(_l.scanStartTip), findsOneWidget);
      // Delete unconfirmed is behind More options at every level; only the height needs Advanced.
      expect(find.text(_l.settingsRescanMoreOptions), findsOneWidget);
      expect(find.byKey(rescanDeleteKey), findsNothing, reason: 'behind More options');
      await _tapKey(tester, ScanStart.changeKey);
      // The same month sheet as Restore's; the height stays behind the Advanced switch, so the
      // sheet has no link to it.
      expect(find.byType(StartMonthPicker), findsOneWidget);
      expect(find.byKey(StartMonthPicker.otherKey), findsNothing);
      expect(find.text(_l.phoneRestoreUseHeight), findsNothing);
      await _tapKey(tester, StartMonthPicker.monthKey(const StartMonth(2019, 11)));
      expect(find.text(_l.restoreScanningFrom('November 2019')), findsOneWidget);
      expect(find.text(_l.scanStartTip), findsNothing);
      await _tapText(tester, _l.settingsRescanButton);
      expect(h.session.lastStart, const StartMonth(2019, 11).height);

      // A new Recheck starts from the start again; the info offers no Scan from the start then.
      await _tapText(tester, _l.settingsRescan);
      expect(find.text(_l.restoreScanningFromStart), findsOneWidget);
      await _tapKey(tester, ScanStart.infoKey);
      expect(find.text(_l.scanStartInfo), findsOneWidget);
      expect(find.byKey(ScanStart.fromStartKey), findsNothing);
      await _tapText(tester, _l.commonClose);
      await _tapText(tester, _l.settingsRescanButton);
      expect(h.session.lastStart, BigInt.zero);
      expect(h.session.scanCalls, 2);
    });

    testWidgets('Kill switch: Recheck balance waits, with the reason', (
      tester,
    ) async {
      final h = _Harness();
      h.store.values['app.advanced_prefs'] = 'outputs|standard';
      useNetworkModeFile(NetworkMode.killSwitch);
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.wallet);
      await _reveal(tester, find.text(_l.settingsRescan));
      expect(find.text(_l.recheckOffKill), findsOneWidget);
      await _tapText(tester, _l.settingsRescan);
      expect(find.byType(AlertDialog), findsNothing);
      expect(h.session.scanCalls, 0);
    });

    testWidgets('rescans from a height or from the start', (tester) async {
      final h = _Harness(advanced: true);
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.wallet);

      await _tapText(tester, _l.settingsRescan);
      await _tapKey(tester, ScanStart.changeKey);
      await _tapText(tester, _l.phoneRestoreUseHeight);
      // An empty height is the start; a typed one shows on the line.
      expect(find.text(_l.restoreScanningFromStart), findsOneWidget);
      await _enter(tester, _l.restoreStartHeightLabel, '3000000');
      expect(find.text(_l.restoreScanningFromBlock('3,000,000')), findsOneWidget);
      await _tapText(tester, 'Recheck');
      expect(h.session.lastStart, BigInt.from(3000000));

      // A new Recheck starts from the start.
      await _tapText(tester, 'Recheck balance');
      expect(find.text(_l.restoreScanningFromStart), findsOneWidget);
      await _tapText(tester, 'Recheck');
      expect(h.session.lastStart, BigInt.zero);
      expect(h.session.scanCalls, 2);
      expect(h.session.scanDeleteUnconfirmed, isFalse);

      // Delete unconfirmed scans the whole chain: the core refuses any start height with it.
      await _tapText(tester, 'Recheck balance');
      await _tapKey(tester, ScanStart.changeKey);
      await _tapText(tester, _l.phoneRestoreUseHeight);
      await _enter(tester, _l.restoreStartHeightLabel, '3000000');
      await _tapKey(tester, rescanMoreKey);
      await _tapKey(tester, rescanDeleteKey);
      expect(find.text(_l.deskSetRescanDeleteHint), findsOneWidget);
      expect(find.byKey(ScanStart.changeKey), findsNothing);
      expect(find.text(_l.restoreScanningFromStart), findsOneWidget);
      await _tapText(tester, 'Recheck');
      expect(h.session.lastStart, isNull);
      expect(h.session.scanDeleteUnconfirmed, isTrue);
      expect(h.session.scanCalls, 3);
    });

    testWidgets('Delete unconfirmed names the open payments first; none open asks nothing', (tester) async {
      final h = _Harness();
      final open = fakeTx(key: 's:a', id: 37, kind: TxKind.sent, status: TxStatus.awaitingConfirmation);
      h.session.transactionsValue = [open];
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.wallet);
      Future<void> pick() async {
        await _tapText(tester, _l.settingsRescan);
        await _tapKey(tester, rescanMoreKey);
        await _tapKey(tester, rescanDeleteKey);
        await _tapText(tester, _l.settingsRescanButton);
      }

      // Counted at the press: a payment sent since the page opened is in it.
      h.session.transactionsValue = [open, fakeTx(key: 's:b', id: 38, kind: TxKind.sent, status: TxStatus.awaitingRecipient)];
      await pick();
      expect(find.text('${_l.deskSetRescanDeleteHint}\n\n${_l.openPayments(2)}'), findsOneWidget);
      await _tapText(tester, _l.commonCancel);
      expect(h.session.scanCalls, 0);
      await pick();
      await _tapText(tester, _l.settingsRescanButton);
      expect(h.session.scanCalls, 1);
      expect(h.session.scanDeleteUnconfirmed, isTrue);

      h.session.transactionsValue = [];
      // The refresh after the scan opened the sheet of a payment new to the list.
      await _tapText(tester, _l.commonClose);
      await pick();
      expect(find.byType(AlertDialog), findsNothing);
      expect(h.session.scanCalls, 2);
    });

    testWidgets('a second press while the open payments are counted opens nothing', (tester) async {
      final h = _Harness();
      h.session.transactionsValue = [fakeTx(key: 's:a', id: 37, kind: TxKind.sent, status: TxStatus.awaitingConfirmation)];
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.wallet);
      await _tapText(tester, _l.settingsRescan);
      await _tapKey(tester, rescanMoreKey);
      await _tapKey(tester, rescanDeleteKey);
      h.session.listWait = Completer<void>();
      await _tapText(tester, _l.settingsRescanButton);
      expect(find.byType(AlertDialog), findsNothing);
      await _tapText(tester, _l.settingsRescan);
      expect(find.byType(AlertDialog), findsNothing);
      h.session.listWait!.complete();
      await tester.pumpAndSettle();
      expect(find.textContaining(_l.openPayments(1)), findsOneWidget);
      await _tapText(tester, _l.commonCancel);
      expect(find.byType(AlertDialog), findsNothing);
      expect(h.session.scanCalls, 0);
      // Answered: the row opens again.
      await _tapText(tester, _l.settingsRescan);
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    group('the report of a scan from the start', () {
      final locks = BigInt.from(320000000);
      List<ScanProgress> finishing(ScanReport report, {int unlocked = 1, int deleted = 2}) => [
        const ScanProgress(percent: 50, message: 'Scanning', finished: false),
        ScanProgress(percent: 100, message: 'Done', finished: true, result: ScanResult(found: 4, restored: 1, unlocked: unlocked, deleted: deleted, report: report)),
      ];

      /// Runs Recheck balance from the start, with Delete unconfirmed when [delete]: under More
      /// options, with no Advanced setting on.
      Future<_Harness> scanWith(WidgetTester tester, ScanReport report, {bool delete = false, int freed = 1}) async {
        final h = _Harness();
        h.session.transactionsValue = [
          fakeTx(key: 's:coffee', id: 37, kind: TxKind.sent, status: TxStatus.awaitingConfirmation, amountDebited: locks, label: 'Coffee beans'),
        ];
        h.session.scanEvents = finishing(report, unlocked: freed, deleted: freed);
        await h.pump(tester);
        await h.unlock(tester);
        await h.openSettings(tester, SettingsSection.wallet);
        await _tapText(tester, _l.settingsRescan);
        if (delete) {
          await _tapKey(tester, rescanMoreKey);
          await _tapKey(tester, rescanDeleteKey);
        }
        await _tapText(tester, _l.settingsRescanButton);
        if (delete) await _tapText(tester, _l.settingsRescanButton);
        expect(h.session.lastStart, delete ? isNull : BigInt.zero);
        expect(find.byType(ScanResultBody), findsOneWidget, reason: 'the result replaces the toast');
        expect(find.text(_l.settingsRescanFinished), findsOneWidget);
        return h;
      }

      testWidgets('clean: the counts and the balance on the network, no list', (tester) async {
        await scanWith(tester, ScanReport(decided: true, onChain: BigInt.from(115673215000)));
        expect(find.text(_l.deskSetRescanFound), findsOneWidget);
        expect(find.text('4'), findsOneWidget);
        expect(find.text(_l.deskSetRescanDeleted), findsNothing, reason: 'no Delete unconfirmed');
        expect(find.text(_l.scanOnNetwork(epicFor(_l, BigInt.from(115673215000)))), findsOneWidget);
        expect(find.text(_l.scanOpenTitle), findsNothing);
        expect(find.text(_l.scanUndecided), findsNothing);
        await _tapText(tester, _l.commonDone);
        expect(find.byType(ScanResultBody), findsNothing);
      });

      testWidgets('open payments: title, status and amounts; a row opens the payment', (tester) async {
        await scanWith(
          tester,
          ScanReport(decided: true, onChain: BigInt.one, conflicts: [
            ScanConflict(txId: 37, action: ScanAction.listed, locked: locks),
            ScanConflict(txId: 999, action: ScanAction.listed, change: BigInt.from(10000000)),
          ]),
        );
        expect(find.text(_l.scanOpenTitle), findsOneWidget);
        expect(find.text('Coffee beans'), findsOneWidget);
        expect(find.text('${_l.scanStatusOpen} · ${_l.scanLocks(epicFor(_l, locks))}'), findsOneWidget);
        expect(find.text(_l.scanPaymentFallback('999')), findsOneWidget);
        expect(find.text('${_l.scanStatusOpen} · ${_l.scanCountsChange(epicFor(_l, BigInt.from(10000000)))}'), findsOneWidget);
        await _tapKey(tester, const ValueKey('scan-open-37'));
        expect(find.byType(ScanResultBody), findsNothing);
        expect(find.byType(TxDetailsScreen), findsOneWidget);
      });

      testWidgets('Delete unconfirmed: its counts, and what it did with each payment', (tester) async {
        await scanWith(
          tester,
          ScanReport(decided: true, onChain: BigInt.one, conflicts: [
            ScanConflict(txId: 37, action: ScanAction.spendingBack, locked: locks),
            ScanConflict(txId: 901, action: ScanAction.cancelled, cancelled: CancelOutcome.cancelled),
            ScanConflict(txId: 902, action: ScanAction.confirmed),
            ScanConflict(txId: 903, action: ScanAction.kept, kept: ScanKept.spendBackRefused),
          ]),
          delete: true,
        );
        expect(find.text(_l.deskSetRescanDeleted), findsOneWidget);
        expect(find.text('${_l.scanStatusSpendingBack} · ${_l.scanLocks(epicFor(_l, locks))}'), findsOneWidget);
        expect(find.text(_l.scanStatusCancelled), findsOneWidget);
        expect(find.text(_l.scanStatusConfirmed), findsOneWidget);
        expect(find.text('Kept: the node refused the recovery'), findsOneWidget);
        // A kept row: no "were cancelled" sentence above it (the list says what happened).
        expect(find.byKey(const ValueKey('scan-deleted')), findsNothing);
      });

      testWidgets('Delete unconfirmed that ended one payment and kept one: no sentence, the rows say it', (tester) async {
        await scanWith(
          tester,
          ScanReport(decided: true, onChain: BigInt.one, conflicts: [
            ScanConflict(txId: 901, action: ScanAction.cancelled, cancelled: CancelOutcome.cancelled),
            ScanConflict(txId: 37, action: ScanAction.kept, kept: ScanKept.inPool),
          ]),
          delete: true,
        );
        expect(find.text(_l.scanStatusCancelled), findsOneWidget);
        expect(find.text('Kept: the network still has it'), findsOneWidget);
        expect(find.byKey(const ValueKey('scan-deleted')), findsNothing);
      });

      testWidgets('Delete unconfirmed that kept every listed payment, counts above zero: no sentence', (tester) async {
        await scanWith(
          tester,
          ScanReport(decided: true, onChain: BigInt.one, conflicts: [
            ScanConflict(txId: 37, action: ScanAction.kept, kept: ScanKept.inPool),
          ]),
          delete: true,
        );
        expect(find.text('Kept: the network still has it'), findsOneWidget);
        expect(find.byKey(const ValueKey('scan-deleted')), findsNothing);
      });

      testWidgets('Delete unconfirmed that ended every listed payment: the cancelled sentence', (tester) async {
        await scanWith(
          tester,
          ScanReport(decided: true, onChain: BigInt.one, conflicts: [
            ScanConflict(txId: 901, action: ScanAction.cancelled, cancelled: CancelOutcome.cancelled),
          ]),
          delete: true,
        );
        expect(find.text(_l.deskSetRescanCancelled), findsOneWidget);
      });

      // One rule with the desktop: "none found" only when the list is empty.
      testWidgets('Delete unconfirmed that kept a payment: no "none found" above its row', (tester) async {
        await scanWith(
          tester,
          ScanReport(decided: true, onChain: BigInt.one, conflicts: [
            ScanConflict(txId: 37, action: ScanAction.kept, kept: ScanKept.inPool),
          ]),
          delete: true,
          freed: 0,
        );
        expect(find.text('Kept: the network still has it'), findsOneWidget);
        expect(find.byKey(const ValueKey('scan-deleted')), findsNothing);
        expect(find.text(_l.deskSetRescanNoneFound), findsNothing);
      });

      testWidgets('Delete unconfirmed with nothing open: none found', (tester) async {
        await scanWith(tester, ScanReport(decided: true, onChain: BigInt.one), delete: true, freed: 0);
        expect(find.text(_l.deskSetRescanNoneFound), findsOneWidget);
      });

      testWidgets('undecided: Run the scan again, above the list', (tester) async {
        await scanWith(
          tester,
          ScanReport(decided: false, onChain: BigInt.one, conflicts: [ScanConflict(txId: 37, action: ScanAction.listed)]),
        );
        expect(find.text(_l.scanUndecided), findsOneWidget);
        expect(tester.getTopLeft(find.text(_l.scanUndecided)).dy, lessThan(tester.getTopLeft(find.text(_l.scanOpenTitle)).dy));
      });

      testWidgets('a scan from a height has no report: the toast as before', (tester) async {
        final h = _Harness(advanced: true);
        await h.pump(tester);
        await h.unlock(tester);
        await h.openSettings(tester, SettingsSection.wallet);
        await _tapText(tester, _l.settingsRescan);
        await _tapKey(tester, ScanStart.changeKey);
        await _tapText(tester, _l.phoneRestoreUseHeight);
        await _enter(tester, _l.restoreStartHeightLabel, '3000000');
        await _tapText(tester, _l.settingsRescanButton);
        expect(h.session.lastStart, BigInt.from(3000000));
        expect(find.byType(ScanResultBody), findsNothing);
        expect(find.text(_l.settingsRescanFinished), findsOneWidget);
      });
    });
  });

  // The first screen has Create and More options, which holds Restore; Delete leads back there,
  // and Settings › Wallet restores through Delete's own warning and PIN.
  group('restore is a first-class choice', () {
    testWidgets(
      'first run has Create and More options in view at 360×760 and text scale 1.3 with a '
      'keyboard-sized inset; Restore is one tap behind',
      (tester) async {
        final h = _Harness(sealed: false, walletExists: false);
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await h.pump(tester);
        // 360×760 dp; the lower 300 dp as a keyboard would take them.
        tester.view.physicalSize = const Size(1080, 2280);
        tester.view.viewInsets = const FakeViewPadding(bottom: 900);
        await tester.pumpAndSettle();

        expect(find.byType(FirstRunScreen), findsOneWidget);
        expect(pinPad, findsNothing);
        // Both whole buttons inside the part of the screen the keyboard leaves, unscrolled.
        for (final key in [firstRunCreateKey, firstRunMoreKey]) {
          final rect = tester.getRect(find.byKey(key));
          expect(rect.top, greaterThanOrEqualTo(0));
          expect(rect.bottom, lessThanOrEqualTo(760 - 300), reason: 'under the keyboard');
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(360));
        }
        tester.view.resetViewInsets();
        await tester.tap(find.byKey(firstRunMoreKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(firstRunRestoreKey));
        await tester.pumpAndSettle();
        expect(find.byType(RestoreScreen), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);
      },
    );

    testWidgets('after Delete the first screen offers Create and Restore', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.wallet);
      await _tapText(tester, _l.settingsDeleteWallet);
      await tester.tap(find.text(_l.settingsDeleteHavePhrase));
      await _enter(tester, 'Type “delete” to confirm', 'delete');
      await tester.tap(find.text('Delete wallet').last);
      await tester.pumpAndSettle();
      await _enter(tester, 'PIN', _pin);

      expect(h.service.deletedWallets, [_mainnetDir]);
      expect(find.byType(FirstRunScreen), findsOneWidget);
      expect(find.byKey(firstRunCreateKey), findsOneWidget);
      expect(find.widgetWithText(TextField, 'PIN'), findsNothing);
      await tester.tap(find.byKey(firstRunMoreKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(firstRunRestoreKey));
      await tester.pumpAndSettle();
      expect(find.byType(RestoreScreen), findsOneWidget);
    });

    // The phrase comes first; the wallet goes only once it checks out and the warning and
    // the PIN confirmed, and the restored wallet keeps the PIN.
    testWidgets(
      'Settings › Wallet › Restore from a phrase asks for the phrase first, then the delete '
      'warning and the PIN, and replaces the wallet in one step',
      (tester) async {
        final h = _Harness();
        await h.pump(tester);
        await h.unlock(tester);
        await h.openSettings(tester, SettingsSection.wallet);
        await _reveal(tester, find.byKey(settingsRestoreKey));
        // Next to Delete, in the row's normal colour.
        expect(find.text(_l.phoneSettingsRestore), findsOneWidget);
        expect(find.text(_l.settingsDeleteWallet), findsOneWidget);

        h.session.transactionsValue = [fakeTx(key: 's:a', id: 37, kind: TxKind.sent, status: TxStatus.awaitingConfirmation)];
        // The phrase first; Back leaves the wallet as it is.
        await _tapText(tester, _l.phoneSettingsRestore);
        expect(find.byType(RestoreScreen), findsOneWidget);
        expect(find.byType(DeleteWalletDialog), findsNothing);
        await tester.tap(find.byIcon(KitIcons.back));
        await tester.pumpAndSettle();
        expect(find.byType(RestoreScreen), findsNothing);
        expect(find.text('Delete wallet'), findsOneWidget);
        expect(h.container.read(sessionProvider), isNotNull);

        // A phrase that does not check out never reaches the warning.
        await _tapText(tester, _l.phoneSettingsRestore);
        await _enter(tester, 'Recovery phrase', 'abandon abandon abandon');
        await _tapText(tester, 'Continue');
        expect(find.textContaining('This phrase has 3 words.'), findsOneWidget);
        expect(find.byType(DeleteWalletDialog), findsNothing);

        await _enter(tester, 'Recovery phrase', h.service.phrase);
        await _tapText(tester, 'Continue');
        expect(find.byType(DeleteWalletDialog), findsOneWidget);
        expect(
          find.textContaining('This wallet is removed and the wallet of the typed phrase'),
          findsOneWidget,
        );
        expect(find.text(_l.openPaymentsRestore(1)), findsOneWidget);
        // Keep wallet: nothing deleted, the phrase still there.
        await _tapText(tester, 'Keep wallet');
        expect(h.service.deletedWallets, isEmpty);
        expect(find.text(h.service.phrase), findsOneWidget);

        // The extra paragraph makes the dialog scroll on a 360 dp phone: the checkbox is
        // scrolled into view first, as a user would.
        final havePhrase = find.text(_l.settingsDeleteHavePhrase);
        Future<void> confirm() async {
          await _tapText(tester, 'Continue');
          expect(find.byType(DeleteWalletDialog), findsOneWidget);
          await tester.ensureVisible(havePhrase);
          await tester.pumpAndSettle();
          await tester.tap(havePhrase);
          await _enter(tester, 'Type “delete” to confirm', 'delete');
          await tester.tap(find.text('Delete wallet').last);
          await tester.pumpAndSettle();
        }

        // Cancelling the PIN keeps the wallet too.
        await confirm();
        await _tapText(tester, 'Cancel');
        expect(h.service.deletedWallets, isEmpty);
        expect(h.container.read(sessionProvider), isNotNull);

        await confirm();
        expect(find.textContaining('The restored wallet keeps the same PIN.'), findsOneWidget);
        await _enter(tester, 'PIN', _pin);

        // Deleted and restored in one step, with the same PIN; the scan then runs.
        expect(h.service.deletedWallets, [_mainnetDir]);
        expect(h.service.createdMnemonic, h.service.phrase);
        expect(h.service.createdPin, _pin);
        expect(h.store.values['wallet.mainnet.pinSealed'], fakeSealedPassword(_pin));
        expect(h.cleanups, 1);
        expect(h.session.scanCalls, 1);
        expect(find.text('Import wallet data'), findsOneWidget);
        expect(find.byType(FirstRunScreen), findsNothing);
      },
    );

    // A delete that fails after the wallet closed leaves for the launch screen.
    // The automatic restore scan never holds a delete: it is stopped first. A Recheck the user
    // started still is.
    testWidgets('Delete stops the automatic restore scan; a running Recheck still waits', (tester) async {
      final h = _Harness();
      h.session
        ..restoreScanPending = true
        ..controller = StreamController<ScanProgress>();
      await h.pump(tester);
      await typePin(tester, _pin);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(h.container.read(scanProvider).running, isTrue);
      expect(h.session.lastStart, isNull, reason: 'the automatic scan from block 0');
      // The running scan animates: frames instead of settling.
      Future<void> frames() async {
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await h.openSettingsNow(tester, SettingsSection.wallet);
      final delete = find.text('Delete wallet');
      await tester.ensureVisible(delete);
      await frames();
      await tester.tap(delete);
      await frames();
      await tester.tap(find.text(_l.settingsDeleteHavePhrase));
      await tester.enterText(find.widgetWithText(TextField, 'Type “delete” to confirm'), 'delete');
      await frames();
      await tester.tap(find.text('Delete wallet').last);
      await frames();
      await typePin(tester, _pin);
      await frames();
      await tester.pumpAndSettle();

      expect(h.session.scanCancels, 1);
      expect(h.service.deletedWallets, [_mainnetDir]);
      expect(find.byType(FirstRunScreen), findsOneWidget);
      // The stopped scan did not start again.
      expect(h.session.scans, 1);
    });

    testWidgets('Delete waits for a Recheck the user started', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      h.session.controller = StreamController<ScanProgress>();
      await h.openSettings(tester, SettingsSection.wallet);
      await _tapText(tester, _l.settingsRescan);
      await tester.tap(find.text(_l.settingsRescanButton));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(h.container.read(scanProvider).running, isTrue);
      await tester.tap(find.text('Delete wallet').last);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text(_l.settingsDeleteDuringScan), findsOneWidget);
      expect(find.byType(DeleteWalletDialog), findsNothing);
      expect(h.session.scanCancels, 0);
      await h.session.controller!.close();
      await tester.pumpAndSettle();
    });

    testWidgets('a delete that fails returns to the launch screen with the reason', (tester) async {
      final h = _Harness();
      h.service.deleteError = const WalletError(kind: WalletErrorKind.walletBusy, message: 'busy');
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.wallet);
      await _tapText(tester, _l.settingsDeleteWallet);
      await tester.tap(find.text(_l.settingsDeleteHavePhrase));
      await _enter(tester, 'Type “delete” to confirm', 'delete');
      await tester.tap(find.text('Delete wallet').last);
      await tester.pumpAndSettle();
      await _enter(tester, 'PIN', _pin);

      expect(h.service.deletedWallets, isEmpty);
      expect(h.container.read(sessionProvider), isNull);
      expect(find.byType(SettingsScreen), findsNothing);
      // The wallet is still there: its unlock screen, with the reason in a notice.
      expect(find.text(_l.biometricPromptTitle), findsOneWidget);
      expect(find.textContaining('Wallet not deleted.'), findsOneWidget);
    });
  });

  group('delete while scanning', () {
    testWidgets('is refused with a plain reason', (tester) async {
      final h = _Harness();
      h.session.controller = StreamController<ScanProgress>();
      await h.pump(tester);
      await h.unlock(tester);
      unawaited(h.container.read(scanProvider.notifier).run());
      await tester.pump();
      await h.openSettingsNow(tester, SettingsSection.wallet);
      final tile = find.text('Delete wallet');
      await tester.scrollUntilVisible(
        tile,
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.scrollUntilVisible(tile, 300, scrollable: find.byType(Scrollable).first);
      await tester.pump();
      await tester.tap(tile);
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.text(englishStrings.settingsDeleteDuringScan),
        findsOneWidget,
      );
      expect(find.byType(DeleteWalletDialog), findsNothing);
      expect(h.service.deletedWallets, isEmpty);
      await h.session.controller!.close();
      await tester.pumpAndSettle();
    });
  });

  group('invoices', () {
    final l = lookupAppLocalizations(const Locale('en'));
    // A valid epicbox address with a key made of [c].
    String addr(String c) => '${'es$c'.padRight(52, c)}@box.epic.invalid';
    final shop = addr('S');

    /// Settings › Wallet › Invoices, after [seed] paired the session's contacts.
    Future<_Harness> openInvoices(
      WidgetTester tester, {
      bool advanced = false,
      Future<void> Function(_Harness h)? seed,
    }) async {
      final h = _Harness(advanced: advanced);
      await seed?.call(h);
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.transactions);
      await _tapText(tester, 'Invoices');
      expect(find.byType(InvoiceSettingsScreen), findsOneWidget);
      return h;
    }

    /// A saved contact [name] paired as [state], with Allow invoices [allow].
    Future<PairingRecord> paired(
      _Harness h,
      String name, {
      PairingState state = PairingState.verified,
      bool allow = false,
      bool saved = true,
    }) async {
      String? id;
      if (saved) {
        await h.session.saveContact(contact: Contact(id: '', name: name, address: shop));
        id = (await h.session.contacts()).firstWhere((c) => c.name == name).id;
      }
      return h.session.pairing.seedPaired(
        name: name,
        state: state,
        allowInvoices: allow,
        contactId: id,
        paymentsAddress: shop,
        peerProfile: 2,
      );
    }

    // An info notice: the card.
    Finder notice(String text) =>
        find.descendant(of: find.byKey(noticeKey), matching: find.text(text));

    testWidgets('the section is hidden on a core without invoices', (
      tester,
    ) async {
      final h = _Harness(advanced: true);
      h.session.invoicesSupported = false;
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.transactions);
      expect(find.text(_l.settingsInvoices), findsNothing);
      expect(find.text(_l.phoneSettingsInvoicesLine), findsNothing);
    });

    testWidgets('the section says who may ask you to pay', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.transactions);
      await _reveal(tester, find.text(_l.phoneSettingsInvoicesLine));
      expect(find.text(_l.phoneSettingsInvoicesLine), findsOneWidget);
    });

    testWidgets('no pairings: the empty state offers Pair with a shop or exchange', (tester) async {
      await openInvoices(tester);
      expect(find.text(l.invSetEmpty), findsOneWidget);
      await tester.tap(find.byKey(invoiceSettingsPairKey));
      // No name is asked: the code shows at once.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text(l.pairTitle), findsWidgets);
      expect(find.byKey(pairNameFieldKey), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing, reason: 'the code shows at once');
    });

    testWidgets('a verified contact is switched on and off; off declines its requests', (tester) async {
      late PairingRecord r;
      final h = await openInvoices(tester, seed: (h) async => r = await paired(h, 'Northwind', allow: true));
      expect(find.text('Northwind'), findsOneWidget);
      expect(find.text(l.invSetAllowed), findsOneWidget);
      h.session.relayInvoice(from: shop, slateId: 'i1', amount: BigInt.from(100));
      await h.session.collectInvoices();
      await tester.tap(find.byKey(invoiceSettingsSwitchKey(r.id)));
      await tester.pumpAndSettle();
      // The invoice's own arrival card is in front: cards never replace each other.
      expect(notice(l.invoiceNoticeReceived), findsOneWidget);
      await tester.tap(find.byKey(noticeCloseKey));
      await tester.pumpAndSettle();
      expect(notice('${l.invSetSwitchedOff('Northwind')} ${l.invSetDeclinedCount(1)}'), findsOneWidget);
      expect(h.session.declinedInvoices, ['i1']);
      expect(find.text(l.invSetOff), findsOneWidget);
      await tester.tap(find.byKey(invoiceSettingsSwitchKey(r.id)));
      await tester.pumpAndSettle();
      expect((await h.session.pairing.pairing(r.id))!.allowInvoices, isTrue);
    });

    testWidgets('a contact not verified cannot be allowed until the words are checked', (tester) async {
      late PairingRecord r;
      await openInvoices(tester, seed: (h) async => r = await paired(h, 'Tom', state: PairingState.paired));
      expect(find.text(l.contactCheckWordsFirst), findsOneWidget);
      final sw = tester.widget<Switch>(find.byKey(invoiceSettingsSwitchKey(r.id)));
      expect(sw.onChanged, isNull);
      expect(sw.value, isFalse);
      await tester.tap(find.byKey(invoiceSettingsMenuKey(r.id)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.noticeCheckWords).last);
      await tester.pumpAndSettle();
      expect(find.text(l.sasMatch), findsOneWidget);
    });

    testWidgets('keys changed: the risk badge, paused, and Check the words; never allowed', (tester) async {
      late PairingRecord r;
      await openInvoices(tester, seed: (h) async => r = await paired(h, 'Marta', state: PairingState.keysChanged));
      expect(find.text(l.trustKeysChanged), findsOneWidget);
      expect(find.text(l.contactKeysChangedPaused), findsOneWidget);
      expect(find.text(l.contactCheckWordsFirst), findsNothing, reason: 'not the paired text');
      final sw = tester.widget<Switch>(find.byKey(invoiceSettingsSwitchKey(r.id)));
      expect(sw.onChanged, isNull);
      expect(sw.value, isFalse);
      await tester.tap(find.byKey(invoiceSettingsMenuKey(r.id)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.noticeCheckWords).last);
      await tester.pumpAndSettle();
      expect(find.text(l.sasMatch), findsOneWidget);
    });

    testWidgets('a pairing whose contact is gone offers Add to contacts and Remove pairing', (tester) async {
      final h = await openInvoices(tester, seed: (h) async => paired(h, 'Marta', saved: false));
      expect(find.text(l.pairNotInContacts), findsOneWidget);
      final marta = (await h.session.pairing.pairings()).single;
      h.session.transactionsValue = [fakeTx(key: 's:a', id: 37, kind: TxKind.sent, status: TxStatus.awaitingRecipient, pairingId: marta.id)];
      await tester.tap(find.byKey(invoiceSettingsMenuKey(marta.id)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.contactRemovePairing).last);
      await tester.pumpAndSettle();
      expect(find.text(l.contactRemovePairingTitle('Marta')), findsOneWidget, reason: 'asks first');
      expect(find.textContaining(l.openPaymentsWith('Marta', 1)), findsOneWidget);
      await tester.tap(find.byKey(confirmRemovePairingKey));
      await tester.pumpAndSettle();
      expect(await h.session.pairing.pairings(), isEmpty);
    });

    testWidgets('Time to pay is a readout under Advanced only', (tester) async {
      await openInvoices(tester);
      expect(find.text(l.invSetTimeToPay), findsNothing);
    });

    testWidgets('Advanced shows how long an invoice stays payable', (tester) async {
      await openInvoices(tester, advanced: true);
      await _reveal(tester, find.text(l.invSetTimeToPay));
      expect(find.text(l.invSetTimeToPayHint(invoiceExpiry.inHours)), findsOneWidget);
    });
  });

  group('about', () {
    testWidgets('About shows the source code link from app-config.toml', (
      tester,
    ) async {
      registerTorLicence();
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.about);
      expect(projectRepoUrl, isNotNull);
      expect(find.text(_l.settingsLicences), findsOneWidget);
      await _reveal(tester, find.text(_l.settingsSourceCode));
      expect(find.text(_l.settingsSourceCode), findsOneWidget);
      // The site link reads as its address.
      expect(find.text(shownUrl(epicCashUrl!)), findsOneWidget, reason: 'the other links stay');
      // Back up to Licences.
      await tester.scrollUntilVisible(
        find.byKey(settingsLicencesKey),
        -200,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      // The row is a link to the web page of full texts, not a screen of the app.
      expect(find.byKey(settingsLicencesKey), findsOneWidget);
    });

    testWidgets('Licences is an external link: a tap stays on About, nothing opens in the app', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.about);
      await _reveal(tester, find.byKey(settingsLicencesKey));
      expect(hostSettings.linkLicences, isNotNull);
      expect(find.text(_l.settingsLicences), findsOneWidget);
      await tester.tap(find.byKey(settingsLicencesKey));
      await tester.pump(const Duration(milliseconds: 500));
      // Still on About: nothing opens inside the app.
      expect(find.text(_l.settingsLicences), findsOneWidget);
    });

    testWidgets('About shows no Tor source note: it is on the Licences page', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.about);
      await _reveal(tester, find.byKey(settingsLicencesKey));
      expect(find.textContaining('GNU General Public License'), findsNothing);
    });
  });

  testWidgets('About offers Check for updates wherever the updater runs, with Tor and without', (tester) async {
    final h = _Harness()
      ..updates.supported = null
      ..updatePlatform = _NoInstaller();
    await h.pump(tester);
    await h.unlock(tester);
    await h.openSettings(tester, SettingsSection.about);
    // Every build from our own page has it, the build without Tor too; a store build none.
    expect(find.text(_l.settingsCheckUpdates), inAppUpdates ? findsOneWidget : findsNothing);
    expect(h.container.read(updateProvider.notifier).supported, inAppUpdates);
  });

  group('a notice under the finger', () {
    // Phone sizes in dp: a 411 x 914 and a 360 x 740, where the hub and About fit on screen
    // or nearly so and cannot scroll by themselves.
    const phones = [(w: 411.0, h: 914.0), (w: 360.0, h: 740.0), (w: 360.0, h: 640.0)];

    for (final phone in phones) {
      for (final page in [null, SettingsSection.about]) {
        testWidgets(
          '${page?.name ?? 'hub'} at ${phone.w.round()}x${phone.h.round()}: opening and closing a notice moves no row',
          (tester) async {
            final h = _Harness();
            h.updates.supported = true;
            await h.pump(tester);
            await h.unlock(tester);
            tester.view.devicePixelRatio = 2;
            tester.view.physicalSize = Size(phone.w * 2, phone.h * 2);
            await h.openSettings(tester, page);
            final rows = page == null
                ? [
                    find.byKey(settingsGroupKey(SettingsSection.privacyNetwork)),
                    find.byKey(settingsGroupKey(SettingsSection.display)),
                  ]
                : [find.text(_l.serverFactVersion), find.text('Check for updates')];
            for (final row in rows) {
              expect(row, findsOneWidget);
            }
            final before = [for (final row in rows) tester.getCenter(row)];
            // A finger on the list led to the notice (a press, let go without a tap).
            final press = await tester.startGesture(before.first);
            await press.cancel();
            h.container
                .read(noticeProvider.notifier)
                .show('Notifications off', level: NoticeLevel.info);
            await tester.pump();
            // Every frame of the dock opening, then settled.
            for (var i = 0; i < 12; i++) {
              await tester.pump(const Duration(milliseconds: 30));
              for (var r = 0; r < rows.length; r++) {
                expect(
                  tester.getCenter(rows[r]).dy,
                  moreOrLessEquals(before[r].dy, epsilon: 1),
                  reason: 'open, frame $i',
                );
              }
            }
            await tester.pumpAndSettle(const Duration(milliseconds: 50));
            expect(find.byKey(noticeKey), findsOneWidget);
            expect(tester.getSize(find.byType(NoticeDock).last).height, 0);
            for (var r = 0; r < rows.length; r++) {
              expect(tester.getCenter(rows[r]).dy, moreOrLessEquals(before[r].dy, epsilon: 1));
            }
            // Closing does not move them either.
            await tester.pump(noticeDuration(NoticeLevel.info));
            await tester.pumpAndSettle(const Duration(milliseconds: 50));
            expect(find.text('Notifications off'), findsNothing);
            for (var r = 0; r < rows.length; r++) {
              expect(tester.getCenter(rows[r]).dy, moreOrLessEquals(before[r].dy, epsilon: 1));
            }
          },
        );
      }
    }
  });

  group('wording', () {
    testWidgets('says where prices come from when they are turned on', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.display);
      expect(find.text(englishStrings.settingsPricesOnNotice), findsNothing);
      await _tapText(tester, _l.settingsShowPrices);
      expect(h.store.values['app.show_fiat'], 'false');
      expect(find.text(englishStrings.settingsPricesOnNotice), findsNothing);
      await _tapText(tester, _l.settingsShowPrices);
      expect(find.text(englishStrings.settingsPricesOnNotice), findsOneWidget);
    });

    testWidgets('lists the wallet rows, each with one short line at most', (tester) async {
      final h = _Harness(advanced: true);
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.wallet);
      for (final title in [
        _l.phoneSettingsExport,
        _l.phoneSettingsImport,
        _l.phoneSettingsCsv,
        _l.settingsRescan,
        _l.settingsDeleteWallet,
      ]) {
        await _reveal(tester, find.text(title));
        expect(find.text(title), findsOneWidget, reason: title);
      }
      // Delete wallet carries no line.
      expect(
        find.descendant(
          of: find.widgetWithText(KitRow, _l.settingsDeleteWallet),
          matching: find.byType(Text),
        ),
        findsOneWidget,
      );
      await _back(tester);
      await tester.pumpAndSettle();
      await _back(tester);
      await tester.pumpAndSettle();
      // The Node and Epicbox rows show their server as a state line, so only the plain words
      // are checked on the Privacy & network page.
      await h.openSettings(tester, SettingsSection.privacyNetwork);
      await _reveal(tester, find.byKey(settingsEpicboxKey));
      expect(find.textContaining('relay'), findsNothing);
      expect(find.textContaining('Relay'), findsNothing);
      // Mailboxes are named by their own row and by the two connection mode lines, nowhere else.
      expect(find.text(_l.phoneSettingsModeNormalLine), findsOneWidget);
      expect(find.text(_l.phoneSettingsModeNodeLine), findsOneWidget);
      expect(find.textContaining('ailbox'), findsNWidgets(3));
      expect(find.descendant(of: find.byKey(settingsRelaysKey), matching: find.text(_l.deskMbTitle)), findsOneWidget);
    });

    testWidgets('the Epicbox row opens the picker, which calls the relay an epicbox server', (
      tester,
    ) async {
      final h = _Harness(advanced: true);
      await h.pump(tester);
      await h.unlock(tester);
      await h.openSettings(tester, SettingsSection.privacyNetwork);
      await _reveal(tester, find.byKey(settingsEpicboxKey));
      await tester.tap(find.byKey(settingsEpicboxKey));
      await tester.pumpAndSettle();
      expect(find.byType(ServerListSheet), findsOneWidget);
      expect(
        find.descendant(of: find.byType(ServerListSheet), matching: find.text('Legacy Epicbox servers')),
        findsOneWidget,
      );
      // The warning names the address, not a relay or a mailbox.
      expect(find.textContaining('relay'), findsNothing);
      expect(find.descendant(of: find.byType(ServerListSheet), matching: find.textContaining('ailbox')), findsNothing);
      await tester.enterText(find.byKey(serverListFieldKey), 'mail.example.com');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(serverListAddKey));
      await tester.pumpAndSettle();
      // The foot offers the switch; it asks first, naming the address, not a relay or a mailbox.
      await tester.tap(
        find.descendant(of: find.byKey(serverListFootKey), matching: find.text('Switch')),
      );
      await tester.pumpAndSettle();
      // The confirm says the address changes (the sheet's own warning says it too).
      expect(find.text('Switching changes the Legacy Epicbox address.'), findsWidgets);
      expect(find.byKey(serverListSwitchKey), findsOneWidget);
      expect(find.textContaining('relay'), findsNothing);
      // The mailbox words are on the page behind: the Mailboxes row and the two mode lines.
      expect(find.textContaining('ailbox'), findsNWidgets(3));
      expect(find.descendant(of: find.byKey(settingsRelaysKey), matching: find.text(_l.deskMbTitle)), findsOneWidget);
    });
  });

  group('advanced options', () {
    /// Every text built on the page in front: the pages are short enough to build whole.
    Set<String> pageTexts(WidgetTester tester) => tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .toSet();

    testWidgets('the Advanced page saves a switch, and Recheck from a height follows', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await h.unlock(tester);
      // Off: Recheck balance only confirms; Node and Epicbox stay for everyone.
      await h.openSettings(tester, SettingsSection.privacyNetwork);
      final privacy = pageTexts(tester);
      for (final kept in ['Node', 'Legacy Epicbox']) {
        expect(privacy, contains(kept), reason: kept);
      }
      await h.openSettings(tester, SettingsSection.advanced);
      expect(h.store.values['app.advanced_prefs'], isNull);
      await _tapText(tester, 'Recheck from a height');
      expect(h.store.values['app.advanced_prefs'], 'recheckFromHeight|standard');
      await h.openSettings(tester, SettingsSection.wallet);
      await _tapText(tester, 'Recheck balance');
      await _tapKey(tester, ScanStart.changeKey);
      expect(find.byKey(StartMonthPicker.otherKey), findsOneWidget);
      await _tapKey(tester, StartMonthPicker.monthKey(const StartMonth(2019, 11)));
      await _tapText(tester, 'Cancel');

      // Off again: the page's own reset.
      await h.openSettings(tester, SettingsSection.advanced);
      await _tapText(tester, 'Hide everything again');
      expect(h.store.values['app.advanced_prefs'], '|standard');
      await h.openSettings(tester, SettingsSection.wallet);
      await _tapText(tester, 'Recheck balance');
      await _tapKey(tester, ScanStart.changeKey);
      expect(find.byType(StartMonthPicker), findsOneWidget);
      expect(find.byKey(StartMonthPicker.otherKey), findsNothing);
    });

    // Every width gets the same Settings rows (Connection servers on the tablet as on the
    // phone, whatever Pairing is set to).
    group('the same rows at every width', () {
      // Width classes in dp: phone, foldable / small tablet, tablet portrait and landscape.
      const sizes = [(w: 411.0, h: 914.0), (w: 673.0, h: 841.0), (w: 800.0, h: 1280.0), (w: 1280.0, h: 800.0)];

      // Every keyed widget and text a page builds, scrolled from top to bottom.
      Future<Set<String>> pageRows(WidgetTester tester) async {
        final rows = <String>{};
        void collect() {
          for (final e in find.byWidgetPredicate((w) => w.key is ValueKey<String> || w is Text).evaluate()) {
            final w = e.widget;
            rows.add(w is Text ? 'text:${w.data ?? w.textSpan?.toPlainText()}' : 'key:${(w.key! as ValueKey<String>).value}');
          }
        }

        final list = find.byType(Scrollable).first;
        collect();
        for (var i = 0; i < 40; i++) {
          final pos = tester.state<ScrollableState>(list).position;
          if (pos.pixels >= pos.maxScrollExtent) break;
          await tester.drag(list, const Offset(0, -300));
          await tester.pumpAndSettle();
          collect();
        }
        return rows;
      }

      testWidgets('every Settings page: tablet and foldable show what the phone shows', (
        tester,
      ) async {
        final h = _Harness(advanced: true);
        await h.pump(tester);
        await h.unlock(tester);
        Map<SettingsSection?, Set<String>>? phone;
        for (final size in sizes) {
          tester.view.devicePixelRatio = 2;
          tester.view.physicalSize = Size(size.w * 2, size.h * 2);
          final pages = <SettingsSection?, Set<String>>{};
          for (final section in [null, ...SettingsSection.values]) {
            await h.openSettings(tester, section);
            pages[section] = await pageRows(tester);
            if (section == SettingsSection.advanced) {
              // No Connection servers row: they are the first of the Epicbox list.
              expect(pages[section], isNot(contains('key:adv-connection-servers')), reason: '$size');
              // Invoices has no switch any more: whether they arrive is each contact's Allow invoices.
              expect(pages[section], isNot(contains('key:adv-invoices')), reason: 'adv-invoices at $size');
              // Linked devices has no switch any more (item 10).
              expect(pages[section], isNot(contains('key:adv-linkedDevices')), reason: '$size');
              // The network mode and failover moved to Network & privacy.
              for (final row in ['adv-mode-standard', 'adv-nodeFailover']) {
                expect(pages[section], isNot(contains('key:$row')), reason: '$row at $size');
              }
            }
            if (section == SettingsSection.privacyNetwork) {
              for (final row in ['adv-mode-standard', 'adv-mode-nodeOnly', 'adv-mode-killSwitch', 'adv-nodeFailover']) {
                expect(pages[section], contains('key:$row'), reason: '$row at $size');
              }
            }
            tester.state<NavigatorState>(find.byType(Navigator).first).pop();
            await tester.pumpAndSettle();
          }
          phone ??= pages;
          for (final section in pages.keys) {
            expect(pages[section], phone[section], reason: '${section?.name ?? 'hub'} at ${size.w.round()}x${size.h.round()}');
          }
        }
      });
    });

    testWidgets('restore scans from the start by default, at level 1', (tester) async {
      final h = _Harness(sealed: false, walletExists: false);
      h.store.values[firstStartKey] = firstStartDone;
      await h.pump(tester);
      await _tapKey(tester, firstRunMoreKey);
      await _tapKey(tester, firstRunRestoreKey);
      // The start is a row with its value; the tip sits under it.
      expect(find.descendant(of: find.byKey(ScanStart.changeKey), matching: find.text(_l.restoreScanFromStart)), findsOneWidget);
      expect(find.text(_l.scanStartTip), findsOneWidget);
      expect(find.byKey(ScanStart.changeKey), findsOneWidget);
      expect(find.byKey(ScanStart.infoKey), findsOneWidget);
      // Scan from the start lives in the info sheet; the choices are folded away.
      expect(find.byKey(ScanStart.fromStartKey), findsNothing);
      expect(find.byKey(ScanStart.byKey), findsNothing);
      await _enter(tester, _l.restorePhraseLabel, h.service.phrase);
      await _tapText(tester, _l.commonContinue);
      await _enter(tester, 'PIN', _pin);
      await _enter(tester, 'Repeat PIN', _pin);
      expect(h.service.createdRestoreFrom, isNull);
      expect(h.session.scanCalls, 1);
      expect(h.session.lastStart, isNull);
    });

    testWidgets('Scan from the start restores with no start height, and the month comes back', (tester) async {
      final h = _Harness(sealed: false, walletExists: false);
      h.store.values[firstStartKey] = firstStartDone;
      await h.pump(tester);
      await _tapKey(tester, firstRunMoreKey);
      await _tapKey(tester, firstRunRestoreKey);
      // From the start by default: the info sheet has nothing more to offer.
      await _tapKey(tester, ScanStart.infoKey);
      expect(find.text(_l.scanStartInfoTitle), findsOneWidget);
      expect(find.text(_l.scanStartInfo), findsOneWidget);
      expect(find.byKey(ScanStart.fromStartKey), findsNothing);
      await _tapText(tester, _l.commonClose);
      // A month: the row opens the month sheet; under the row the restore note stands.
      await _tapKey(tester, ScanStart.changeKey);
      expect(find.byType(StartMonthPicker), findsOneWidget);
      await _tapKey(tester, StartMonthPicker.monthKey(const StartMonth(2019, 11)));
      expect(find.descendant(of: find.byKey(ScanStart.changeKey), matching: find.text('November 2019')), findsOneWidget);
      expect(find.text(_l.phoneRestoreStartNote), findsOneWidget);
      // And back to the start through the info sheet.
      await _tapKey(tester, ScanStart.infoKey);
      await _tapKey(tester, ScanStart.fromStartKey);
      expect(find.descendant(of: find.byKey(ScanStart.changeKey), matching: find.text(_l.restoreScanFromStart)), findsOneWidget);
      expect(find.text(_l.scanStartTip), findsOneWidget);
      expect(find.byType(StartMonthPicker), findsNothing);
      await _enter(tester, _l.restorePhraseLabel, h.service.phrase);
      await _tapText(tester, _l.commonContinue);
      await _enter(tester, 'PIN', _pin);
      await _enter(tester, 'Repeat PIN', _pin);
      expect(h.service.createdRestoreFrom, isNull);
      expect(h.session.scanCalls, 1);
      // No start height: the core scans a restored wallet from block 1.
      expect(h.session.lastStart, isNull);
    });

    testWidgets('restore offers the month and the height at level 1, behind the calendar', (tester) async {
      // Advanced is off: Restore is a one-off, so the choice is not behind a switch.
      final h = _Harness(sealed: false, walletExists: false);
      h.store.values[firstStartKey] = firstStartDone;
      await h.pump(tester);
      await _tapKey(tester, firstRunMoreKey);
      await _tapKey(tester, firstRunRestoreKey);
      expect(find.byKey(ScanStart.changeKey), findsOneWidget);
      await _tapKey(tester, ScanStart.changeKey);
      // The month sheet, with the way to a block height under the months.
      expect(find.byType(StartMonthPicker), findsOneWidget);
      expect(find.byKey(StartMonthPicker.otherKey), findsOneWidget);
      expect(find.text('2019'), findsOneWidget);
      await _tapText(tester, _l.phoneRestoreUseHeight);
      expect(
        find.widgetWithText(TextField, _l.restoreStartHeightLabel),
        findsOneWidget,
      );
      // And back: the month sheet opens again.
      await _tapKey(tester, ScanStart.monthKey);
      expect(find.byType(StartMonthPicker), findsOneWidget);
    });
  });
}

/// An Android platform side that is never asked to install.
class _NoInstaller implements UpdatePlatform {
  @override
  Future<InstalledApp> installedApp() async =>
      const InstalledApp(packageName: 'uk.btlabs.btwallet', versionCode: 1, versionName: '1.0.0', abis: ['arm64-v8a']);

  @override
  Future<String> install(File apk) => throw UnimplementedError();

  @override
  Future<void> requestInstallPermission() async {}

  @override
  Stream<({String status, String? message})> get installEvents => const Stream.empty();
}
