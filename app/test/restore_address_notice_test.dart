// SPDX-License-Identifier: Apache-2.0
/// The notice after a restore from the recovery phrase (address_notice.dart): the Epicbox address
/// changed, once per restore, on the phone's Home and the desktop's Overview. A new
/// wallet and a wallet from before never see it, and the next opening shows nothing.
library;

import 'dart:io';

import 'package:epic_wallet/src/address_notice.dart';
import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/app/routes.dart';
import 'package:epic_wallet/src/desktop/data/desk_address_notice.dart';
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/state.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/home_screen.dart';
import 'package:epic_wallet/src/restore_scan.dart';
import 'package:epic_wallet/src/ui/notices.dart' show NoticeAction, NoticeLevel, noticeKey, noticeLinkKey, noticeProvider;
import 'package:epic_wallet/src/ui/receive_screen.dart';
import 'package:epic_wallet/src/ui/restore_card.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart';
import 'package:epic_wallet/src/ui/settings_history.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:epic_wallet/src/ui/tour/phone_tour.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/vault.dart';
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_history_files.dart';

final _l = englishStrings;
const _password = 'test-pass-1234';

void main() {
  group('restore notice markers', () {
    test('a restore makes it due once; a new wallet and a wallet from before never', () async {
      final store = MemorySecretStore();
      expect(await restoreNoticeDue(store, chain: 'mainnet'), isFalse, reason: 'a wallet from before has no marker');
      await markNewWalletNoticesSeen(store, chain: 'mainnet', walletId: 'w2');
      expect(await restoreNoticeDue(store, chain: 'mainnet', walletId: 'w2'), isFalse, reason: 'new wallet');
      await markNewWalletNoticesSeen(store, chain: 'mainnet', restored: true);
      expect(await restoreNoticeDue(store, chain: 'mainnet'), isTrue);
      await markRestoreNoticeSeen(store, chain: 'mainnet');
      expect(await restoreNoticeDue(store, chain: 'mainnet'), isFalse, reason: 'seen');
    });

    test('a new wallet in place of a restored one that never opened shows nothing', () async {
      final store = MemorySecretStore();
      await markNewWalletNoticesSeen(store, chain: 'mainnet', restored: true);
      await markNewWalletNoticesSeen(store, chain: 'mainnet');
      expect(await restoreNoticeDue(store, chain: 'mainnet'), isFalse);
    });

    test('a store that cannot be read shows nothing', () async {
      expect(await restoreNoticeDue(_BrokenStore(), chain: 'mainnet'), isFalse);
    });

    for (final restored in [true, false]) {
      test('the phone vault marks a restore, not a new wallet (restored: $restored)', () async {
        final root = await Directory.systemTemp.createTemp('restore-notice-vault-');
        addTearDown(() => root.delete(recursive: true));
        final config = mainnetPreset.config(dataDir: root.path, nodeUrl: 'http://127.0.0.1:1');
        final store = MemorySecretStore();
        final service = FakeWalletService();
        final vault = WalletVault(store: store, biometrics: MemoryBiometricStore(), service: service);
        await vault.create(config, pin: '123456', mnemonic: restored ? service.phrase : null);
        expect(await restoreNoticeDue(store, chain: 'mainnet'), restored);
      });
    }
  });

  group('restore notice on the phone', () {
    final card = find.byKey(const ValueKey('home-slot-notice-$restoreAddressNoticeTag'));

    testWidgets('a restored wallet sees it once, words and a link; the link opens Receive', (tester) async {
      final store = MemorySecretStore()..values.addAll(newWalletNoticesSeen('mainnet', null, restored: true));
      final c = await _phoneHome(tester, store);
      expect(find.descendant(of: card, matching: find.textContaining(_l.deskRestoreAddrText)), findsOneWidget);
      expect(find.descendant(of: card, matching: find.byType(FilledButton)), findsNothing, reason: 'no button');
      expect(find.descendant(of: card, matching: find.text(_l.homeReceiveButton)), findsNothing);
      expect(store.values['restore_address_notice.mainnet.legacy'], addressNoticeSeen, reason: 'marked as it shows');
      final link = find.descendant(of: card, matching: find.byKey(noticeLinkKey));
      expect(find.descendant(of: link, matching: find.text(_l.deskRestoreAddrLink)), findsOneWidget);
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(find.byType(ReceiveScreen), findsOneWidget, reason: 'the link opens Receive');
      expect(card, findsNothing, reason: 'the link closes the notice');
      c.read(noticeProvider.notifier).clear();
      await _phoneClose(tester);

      // The next opening, on the same store: nothing.
      await _phoneHome(tester, store);
      expect(find.textContaining(_l.deskRestoreAddrText), findsNothing);
      await _phoneClose(tester);
    });

    testWidgets('a new wallet sees nothing', (tester) async {
      final store = MemorySecretStore()..values.addAll(newWalletNoticesSeen('mainnet', null));
      await _phoneHome(tester, store);
      expect(card, findsNothing);
      await _phoneClose(tester);
    });

    testWidgets('waits for the tour to close', (tester) async {
      final store = MemorySecretStore()..values.addAll(newWalletNoticesSeen('mainnet', null, restored: true));
      final c = await _phoneHome(tester, store, touring: true);
      expect(card, findsNothing);
      expect(store.values['restore_address_notice.mainnet.legacy'], isNot(addressNoticeSeen));
      c.read(phoneTourProvider.notifier).close();
      await tester.pumpAndSettle();
      expect(card, findsOneWidget);
      c.read(noticeProvider.notifier).clear();
      await _phoneClose(tester);
    });
  });

  group('Home keeps its cards apart', () {
    // The slot's card (the restore notice or another notice) over the Restore card of a restore
    // that has not finished: never touching, at the gap the cards keep.
    for (final width in [360.0, 412.0]) {
      for (final offer in [false, true]) {
        testWidgets('${offer ? 'another notice' : 'the restore notice'} over the Restore card at $width dp', (tester) async {
          final store = MemorySecretStore()..values.addAll(newWalletNoticesSeen('mainnet', null, restored: !offer));
          final c = await _phoneHome(tester, store, restoring: true, width: width);
          if (offer) {
            c.read(noticeProvider.notifier).show('Another notice', level: NoticeLevel.info, persistent: true, tag: 'other-notice', action: NoticeAction('Open', () {}));
            await tester.pumpAndSettle();
          }
          final slot = find.byKey(ValueKey('home-slot-notice-${offer ? 'other-notice' : restoreAddressNoticeTag}'));
          final restoreCard = find.byType(RestoreCard);
          expect(slot, findsOneWidget);
          expect(restoreCard, findsOneWidget);
          final above = tester.getRect(find.descendant(of: slot, matching: find.byKey(noticeKey)));
          final below = tester.getRect(restoreCard);
          expect(below.top - above.bottom, greaterThanOrEqualTo(homeCardGap - 0.5), reason: 'gap ${below.top - above.bottom} dp');
          c.read(noticeProvider.notifier).clear();
          await _phoneClose(tester);
        });
      }
    }
  });

  group('restore notice on the desktop', () {
    late Directory support;
    late MemorySecretStore secrets;
    late FakeWalletService service;

    setUp(() async {
      support = await Directory.systemTemp.createTemp('desk-restore-notice-');
      secrets = MemorySecretStore();
      service = FakeWalletService(password: _password);
    });

    tearDown(() => support.delete(recursive: true));

    LepicDeskWallet wallet() => LepicDeskWallet(
      service: service,
      walletDir: (chain) async {
        final d = Directory(WalletRegistry.firstWalletDir(support.path, chain));
        await d.create(recursive: true);
        return d.path;
      },
      secrets: secrets,
      filesDir: () async => support,
      nodePoll: const Duration(hours: 1),
      rememberDir: () async => Directory('${support.path}/remember'),
    );

    test('a restore marks its wallet; a new second wallet is not', () async {
      final w = wallet();
      await w.restoreWallet(password: _password, phrase: service.phrase.split(' '));
      expect(await restoreNoticeDue(secrets, chain: 'mainnet'), isTrue);
      await w.createWallet(name: 'Two', password: _password);
      final second = (await w.wallets()).map((e) => e.id).firstWhere((id) => !id.startsWith(WalletRegistry.legacyPrefix));
      expect(await restoreNoticeDue(secrets, chain: 'mainnet', walletId: second), isFalse);
      expect(await restoreNoticeDue(secrets, chain: 'mainnet'), isTrue, reason: 'the restored one still waits for its first opening');
      await w.dispose();
    });

    test('a restore on a server the user picked is not marked', () async {
      final w = wallet();
      await w.restoreWallet(password: _password, phrase: service.phrase.split(' '), epicbox: 'box2.epic.invalid');
      expect(await restoreNoticeDue(secrets, chain: 'mainnet'), isFalse);
      await w.dispose();
    });
  });

  group('restore notice on the desktop Overview', () {
    final card = find.byKey(const ValueKey('overview-notice-$restoreAddressNoticeTag'));

    Future<(ProviderContainer, MemorySecretStore, String)> openHome(WidgetTester tester, {required bool restored}) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final secrets = MemorySecretStore();
      final c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero)), secretStoreProvider.overrideWithValue(secrets)], retry: (_, _) => null);
      await tester.runAsync(() async {
        final n = c.read(deskProvider.notifier);
        await n.refresh();
        await n.saveSettings(c.read(deskProvider).settings.copyWith(tourSeen: true));
      });
      final network = c.read(deskProvider).account!.network;
      secrets.values.addAll(newWalletNoticesSeen(network, null, restored: restored));
      c.read(deskNavProvider.notifier).reset(DeskRoute.overview);
      await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const DeskApp()));
      await _settle(tester);
      return (c, secrets, 'restore_address_notice.$network.legacy');
    }

    testWidgets('shown once; the link opens Receive; not again', (tester) async {
      final (c, secrets, key) = await openHome(tester, restored: true);
      expect(card, findsOneWidget);
      expect(find.descendant(of: card, matching: find.textContaining(_l.deskRestoreAddrText)), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text(_l.homeReceiveButton)), findsNothing, reason: 'no button');
      expect(secrets.values[key], addressNoticeSeen, reason: 'marked as it shows');
      await tester.tap(find.descendant(of: card, matching: find.byKey(noticeLinkKey)));
      await _settle(tester);
      expect(c.read(deskNavProvider).route, DeskRoute.receive);

      // The next opening reads the store again: nothing.
      c.read(deskNavProvider.notifier).go(DeskRoute.overview);
      c.read(noticeProvider.notifier).clear();
      c.invalidate(deskRestoreNoticeProvider);
      await _settle(tester);
      expect(card, findsNothing);
      await _close(tester, c);
    });

    testWidgets('a new wallet sees nothing', (tester) async {
      final (c, secrets, key) = await openHome(tester, restored: false);
      expect(card, findsNothing);
      expect(find.textContaining(_l.deskRestoreAddrText), findsNothing);
      expect(secrets.values[key], addressNoticeSeen);
      await _close(tester, c);
    });
  });
}

/// A restore whose scan has not finished: Home shows its Restore card.
class _Restoring extends RestoreScanNotifier {
  @override
  RestoreScanState build() => const RestoreScanState(required: true);

  @override
  Future<void> check({bool retry = false, bool afterOwn = false}) async {}
}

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

/// The phone's Home after an unlock, on [store]; the tour seen, or open with [touring].
Future<ProviderContainer> _phoneHome(WidgetTester tester, MemorySecretStore store, {bool touring = false, bool restoring = false, double width = 412}) async {
  tester.view.physicalSize = Size(width, 915) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  // Coins: at 0 Home shows no notices.
  final session = FakeWalletSession(
    summary: WalletSummary(
      lastConfirmedHeight: BigInt.from(100),
      minimumConfirmations: BigInt.from(10),
      total: BigInt.from(100000000),
      spendable: BigInt.from(100000000),
      awaitingConfirmation: BigInt.zero,
      awaitingFinalization: BigInt.zero,
      immature: BigInt.zero,
      locked: BigInt.zero,
      validatedWithNode: true,
    ),
  );
  final config = mainnetPreset.config(dataDir: '/fake/wallets', nodeUrl: 'https://node');
  store.values['wallet.${config.chain.name}.backedUp'] = '1';
  store.values[AppSettingsNotifier.phoneTourSeenKey] = 'true';
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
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
      if (restoring) restoreScanProvider.overrideWith(_Restoring.new),
    ],
  );
  if (touring) container.read(phoneTourProvider.notifier).open();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildWalletTheme(protocolLight, Brightness.light),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  _phone = container;
  return container;
}

/// The container of the last [_phoneHome].
ProviderContainer? _phone;

Future<void> _phoneClose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  _phone?.dispose();
  _phone = null;
  await tester.pump(const Duration(seconds: 10));
}

/// Takes the app and [c] down and lets their timers run out.
Future<void> _close(WidgetTester tester, ProviderContainer c) async {
  await tester.pumpWidget(const SizedBox());
  c.dispose();
  await tester.pump(const Duration(seconds: 10));
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

class _BrokenStore implements SecretStore {
  @override
  Future<String?> read(String key) => throw StateError('keyring locked');

  @override
  Future<void> write(String key, String value) => throw StateError('keyring locked');

  @override
  Future<void> delete(String key) => throw StateError('keyring locked');
}
