// SPDX-License-Identifier: Apache-2.0
// The wallet's Epicbox server does not answer, or this network blocks it, while another server
// is healthy: Home, Receive, Send and Settings say it and lead to Legacy Epicbox servers. No
// control names a server, and the other server shows nowhere outside its list. Home's notice
// keeps quiet where it has nothing to say.
import 'package:epic_wallet/src/address_notice.dart' show newWalletNoticesSeen;
import 'package:epic_wallet/src/connection_grace.dart';
import 'package:epic_wallet/src/connection_state.dart' show nodeSettleProvider;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/net/http.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/relay_directory.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/settings_file/settings_providers.dart' show hostSettingsProvider;
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/epicbox_down.dart';
import 'package:epic_wallet/src/ui/home_screen.dart';
import 'package:epic_wallet/src/ui/receive_screen.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart' show FakeQrScanner, qrScannerProvider;
import 'package:epic_wallet/src/ui/send_screen.dart';
import 'package:epic_wallet/src/ui/server_list_sheet.dart' show ServerListSheet;
import 'package:epic_wallet/src/ui/settings_history.dart' show historyFilesProvider;
import 'package:epic_wallet/src/ui/settings_screen.dart';
import 'package:epic_wallet/src/ui/theme/advanced.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_history_files.dart';

final _l = englishStrings;

const _inUse = 'box.epic.invalid';
const _other = 'box.stack.invalid';

class _OpenSession extends SessionNotifier {
  _OpenSession(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

class _Config extends WalletConfigNotifier {
  @override
  WalletConfig? build() =>
      mainnetPreset.config(dataDir: '/fake/wallets', nodeUrl: 'https://node', relay: const EpicboxRelay(host: _inUse));
}

class _Listener extends ListenerNotifier {
  _Listener(this.value);

  final ListenerState value;

  @override
  ListenerState build() => value;

  void put(ListenerState next) => state = next;
}

class _NoPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
}

/// The status site lists the server in use as down, or [inUseHealthy] (a network that blocks it
/// does not stop the site), and the other as healthy.
class _Directory implements RelayDirectory, NodeDirectory, NetworkDirectory {
  _Directory({required this.inUseHealthy});

  final bool inUseHealthy;

  @override
  Future<NetworkStatus> network(String chain) async => throw const NetError('down');

  @override
  Future<List<NodeStatus>> nodes(String chain) async => throw const NetError('down');

  @override
  Future<List<RelayStatus>> relays(String chain) async => [
    RelayStatus(relay: const EpicboxRelay(host: _inUse), healthy: inUseHealthy, latencyMs: 41, verified: true),
    const RelayStatus(relay: EpicboxRelay(host: _other), healthy: true, verified: true),
  ];
}

Future<FakeWalletSession> _pump(
  WidgetTester tester,
  Widget home, {
  required bool blocked,
  bool epic1 = false,
  Duration grace = Duration.zero,
  int balance = 500000000,
  NetworkMode mode = NetworkMode.standard,
}) async {
  tester.view.physicalSize = const Size(412, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final session = FakeWalletSession(
    summary: WalletSummary(
      lastConfirmedHeight: BigInt.from(2499990),
      minimumConfirmations: BigInt.from(3),
      total: BigInt.from(balance),
      spendable: BigInt.from(balance),
      awaitingConfirmation: BigInt.zero,
      awaitingFinalization: BigInt.zero,
      immature: BigInt.zero,
      locked: BigInt.zero,
      validatedWithNode: true,
    ),
  );
  final store = MemorySecretStore()
    ..values['wallet.mainnet.backedUp'] = '1'
    ..values['app.advanced_prefs'] = AdvancedPrefs.none.encode()
    ..values.addAll(newWalletNoticesSeen('mainnet', null))
    ..values[AppSettingsNotifier.phoneTourSeenKey] = 'true';
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        connectionGraceLengthProvider.overrideWithValue(grace),
        nodeSettleProvider.overrideWithValue(Duration.zero),
        networkModeProvider.overrideWithValue(mode),
        relayProbeProvider.overrideWithValue(FakeRelayProbe()),
        relayDirectoryProvider.overrideWithValue(_Directory(inUseHealthy: blocked)),
        walletServiceProvider.overrideWithValue(FakeWalletService(session: session)),
        secretStoreProvider.overrideWithValue(store),
        biometricStoreProvider.overrideWithValue(MemoryBiometricStore()),
        updatePlatformProvider.overrideWithValue(null),
        priceSourceProvider.overrideWithValue(_NoPrice()),
        qrScannerProvider.overrideWithValue(FakeQrScanner()),
        slateFilesProvider.overrideWithValue(FakeSlateFiles()),
        historyFilesProvider.overrideWithValue(FakeHistoryFiles()),
        sessionProvider.overrideWith(() => _OpenSession(session)),
        walletConfigProvider.overrideWith(_Config.new),
        listenerProvider.overrideWith(() => _Listener(ListenerState(lost: true, blocked: blocked))),
        // Without it the classic Epicbox address is on top.
        if (!epic1) epic1PublicProvider.overrideWith((ref) async => null),
      ],
      child: MaterialApp(
        theme: buildWalletTheme(protocolLight, Brightness.light),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => AdvancedOptions(prefs: AdvancedPrefs(networkMode: mode), child: child!),
        home: home,
      ),
    ),
  );
  await _settle(tester);
  return session;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  for (final blocked in [false, true]) {
    final state = blocked ? 'blocked' : 'down';
    final sentence = blocked ? 'This network blocks $_inUse.' : '$_inUse is not answering. The wallet keeps trying.';

    /// The sentence, no button with a server in it, and [link] opens the list.
    Future<void> check(WidgetTester tester, FakeWalletSession session, Finder link) async {
      expect(find.textContaining(sentence, findRichText: true), findsWidgets);
      expect(find.textContaining(_other, findRichText: true), findsNothing);
      expect(
        find.descendant(
          of: find.byWidgetPredicate((w) => w is ButtonStyleButton),
          matching: find.textContaining('.invalid', findRichText: true),
        ),
        findsNothing,
      );
      await tester.ensureVisible(link);
      await tester.pump();
      await tester.tap(link);
      await _settle(tester);
      expect(find.byType(ServerListSheet), findsOneWidget);
      expect(session.serverSwitches, isEmpty);
      final c = ProviderScope.containerOf(tester.element(find.byType(ServerListSheet)));
      expect(c.read(hostSettingsProvider).epicboxUse, _inUse);
      // Its row reads as not answering, blocked too, where the status site calls it healthy.
      final row = find.bySemanticsLabel(RegExp('^${RegExp.escape(_inUse)}.*${_l.serverNotResponding}'));
      expect(row, findsOneWidget);
      expect(find.textContaining(_l.serverLatency('41'), findRichText: true), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(minutes: 1));
    }

    testWidgets('Home, $state', (tester) async {
      final s = await _pump(tester, const HomeScreen(), blocked: blocked);
      await check(tester, s, find.text(_l.serverEpicboxTitle).first);
    });

    testWidgets('Receive, $state', (tester) async {
      final s = await _pump(tester, const ReceiveScreen(), blocked: blocked);
      await check(tester, s, find.byKey(epicboxDownListKey));
    });

    testWidgets('Receive with the epic1 code on top, $state', (tester) async {
      final s = await _pump(tester, const ReceiveScreen(), blocked: blocked, epic1: true);
      expect(find.byKey(receiveEpic1AddressKey), findsOneWidget);
      await check(tester, s, find.byKey(epicboxDownListKey));
    });

    testWidgets('Send, $state', (tester) async {
      final s = await _pump(tester, Scaffold(body: SafeArea(child: SendView(onDone: () {}))), blocked: blocked);
      await tester.enterText(find.byType(EditableText).first, 'esYQPAVQzBWPPTTEbsfpaSpXEwHYEW1xFEhNkhQA7sPTfZcSkMDB@box.example');
      await _settle(tester);
      expect(find.byKey(sendEpicboxDownKey), findsOneWidget);
      await check(tester, s, find.byKey(epicboxDownListKey));
    });

    testWidgets('Settings, $state', (tester) async {
      final s = await _pump(tester, const SettingsSectionScreen(section: SettingsSection.privacyNetwork), blocked: blocked);
      await check(tester, s, find.byKey(settingsEpicboxKey));
    });
  }

  testWidgets("Home's notice: after the grace, until the server is back; none at balance 0 or in "
      'Offline', (tester) async {
    final notice = find.text('$_inUse is not answering. The wallet keeps trying.');
    Future<void> close() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(minutes: 1));
    }

    await _pump(tester, const HomeScreen(), blocked: false, grace: const Duration(seconds: 30));
    expect(notice, findsNothing);
    await tester.pump(const Duration(seconds: 30));
    await _settle(tester);
    expect(notice, findsOneWidget);
    final c = ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
    (c.read(listenerProvider.notifier) as _Listener).put(const ListenerState(connected: true));
    await _settle(tester);
    expect(notice, findsNothing);
    await close();

    await _pump(tester, const HomeScreen(), blocked: false, balance: 0);
    expect(notice, findsNothing);
    await close();

    await _pump(tester, const HomeScreen(), blocked: false, mode: NetworkMode.killSwitch);
    expect(notice, findsNothing);
    await close();
  });
}
