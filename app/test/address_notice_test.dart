// SPDX-License-Identifier: Apache-2.0
/// When the notices about a changed address fire (address_notice.dart): once for a wallet from
/// before the update, never for one made or restored on this version, the Tor one never without
/// Tor; and on the desktop's Home, one at a time, the epic1 one first.
library;

import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:epic_wallet/src/address_notice.dart';
import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/app/routes.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/desktop/data/desk_address_notice.dart';
import 'package:epic_wallet/src/desktop/data/desk_store.dart';
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/state.dart';
import 'package:epic_wallet/src/providers.dart' show secretStoreProvider;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/ui/notices.dart' show noticeCloseKey, noticeProvider;
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart' as core;

const _password = 'test-pass-1234';

void main() {
  group('address notices', () {
    for (final n in AddressNotice.values) {
      test('${n.name}: an existing wallet sees it once', () async {
        final store = MemorySecretStore();
        expect(await addressNoticeDue(store, n, chain: 'mainnet', torBuilt: true), isTrue);
        // Shown (or closed): marked.
        await markAddressNoticeSeen(store, n, chain: 'mainnet');
        // The next launch reads the same store: still not due.
        expect(await addressNoticeDue(store, n, chain: 'mainnet', torBuilt: true), isFalse);
      });
    }

    test('a wallet made or restored on this version sees none of them', () async {
      final store = MemorySecretStore();
      // Creation and restore write every marker before the wallet first opens.
      await markNewWalletNoticesSeen(store, chain: 'mainnet', walletId: 'w2');
      for (final n in AddressNotice.values) {
        expect(await addressNoticeDue(store, n, chain: 'mainnet', walletId: 'w2', torBuilt: true), isFalse, reason: n.name);
      }
      expect(newWalletNoticesSeen('mainnet', 'w2'), store.values);
    });

    test('each wallet and each notice decides for itself', () async {
      final store = MemorySecretStore();
      await markAddressNoticeSeen(store, AddressNotice.epic1, chain: 'mainnet', walletId: 'w2');
      expect(await addressNoticeDue(store, AddressNotice.epic1, chain: 'mainnet', torBuilt: true), isTrue);
      expect(await addressNoticeDue(store, AddressNotice.epic1, chain: 'floonet', walletId: 'w2', torBuilt: true), isTrue);
      expect(await addressNoticeDue(store, AddressNotice.epic1, chain: 'mainnet', walletId: 'w2', torBuilt: true), isFalse);
      expect(await addressNoticeDue(store, AddressNotice.onion, chain: 'mainnet', walletId: 'w2', torBuilt: true), isTrue);
    });

    test('a build without Tor shows no Tor notice and still the epic1 one', () async {
      final store = MemorySecretStore();
      expect(await addressNoticeDue(store, AddressNotice.onion, chain: 'mainnet', torBuilt: false), isFalse);
      expect(await addressNoticeDue(store, AddressNotice.epic1, chain: 'mainnet', torBuilt: false), isTrue);
    });

    test('a store that cannot be read shows nothing', () async {
      for (final n in AddressNotice.values) {
        expect(await addressNoticeDue(_BrokenStore(), n, chain: 'mainnet', torBuilt: true), isFalse);
      }
    });

    test('the marker keys name the notice, the chain and the wallet', () {
      expect(AddressNotice.epic1.key('mainnet', null), 'epic1_address_notice.mainnet.legacy');
      expect(AddressNotice.epic1.key('mainnet', 'w2'), 'epic1_address_notice.mainnet.w2');
      // The Tor notice's key is the one its earlier builds wrote: a wallet that saw it stays done.
      expect(AddressNotice.onion.key('mainnet', null), 'onion_notice.mainnet.legacy');
    });
  });

  group('address notices on the desktop', () {
    late Directory support;
    late MemorySecretStore secrets;
    late core.FakeWalletService service;

    setUp(() async {
      support = await Directory.systemTemp.createTemp('desk-address-notice-');
      secrets = MemorySecretStore();
      service = core.FakeWalletService(password: _password);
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

    ProviderContainer container(LepicDeskWallet w) {
      final c = ProviderContainer(
        overrides: [
          deskApiProvider.overrideWithValue(w),
          deskStoreProvider.overrideWithValue(DeskStore(secrets)),
          secretStoreProvider.overrideWithValue(secrets),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('a new wallet opens without them; an updated one sees each until OK, then never', () async {
      final w = wallet();
      await w.createWallet(password: _password);
      expect(await w.unlock(_password), isTrue);
      final c = container(w);
      await c.read(deskProvider.notifier).refresh();
      expect(c.read(deskProvider).account, isNotNull);
      for (final n in AddressNotice.values) {
        expect(await c.read(deskAddressNoticeProvider(n).future), isFalse, reason: n.name);
      }

      // The same wallet as an update finds it: no marker.
      secrets.values.remove(AddressNotice.epic1.key('mainnet', null));
      c.invalidate(deskAddressNoticeProvider(AddressNotice.epic1));
      expect(await c.read(deskAddressNoticeProvider(AddressNotice.epic1).future), isTrue);
      await c.read(deskAddressNoticeProvider(AddressNotice.epic1).notifier).dismiss();
      expect(secrets.values[AddressNotice.epic1.key('mainnet', null)], addressNoticeSeen);
      c.invalidate(deskAddressNoticeProvider(AddressNotice.epic1));
      expect(await c.read(deskAddressNoticeProvider(AddressNotice.epic1).future), isFalse);
      await w.dispose();
    });

    test('a restored first wallet and a second wallet are marked at birth', () async {
      final w = wallet();
      await w.restoreWallet(password: _password, phrase: service.phrase.split(' '));
      for (final n in AddressNotice.values) {
        expect(await addressNoticeDue(secrets, n, chain: 'mainnet', torBuilt: true), isFalse, reason: n.name);
      }
      await w.createWallet(name: 'Two', password: _password);
      final ids = [for (final e in await w.wallets()) e.id];
      expect(ids, hasLength(2));
      for (final id in ids) {
        final walletId = id.startsWith(WalletRegistry.legacyPrefix) ? null : id;
        for (final n in AddressNotice.values) {
          expect(await addressNoticeDue(secrets, n, chain: 'mainnet', walletId: walletId, torBuilt: true), isFalse, reason: '$id ${n.name}');
        }
      }
      await w.dispose();
    });
  });
  group('address notices on the desktop Home', () {
    late ProviderContainer c;
    late MemorySecretStore secrets;

    /// Home of the mock wallet, which is from before the update: no marker in [secrets] but
    /// the Tor one, so only the epic1 notice is due.
    Future<String> openHome(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      secrets = MemorySecretStore();
      c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero)), secretStoreProvider.overrideWithValue(secrets)], retry: (_, _) => null);
      await tester.runAsync(() async {
        final n = c.read(deskProvider.notifier);
        await n.refresh();
        await n.saveSettings(c.read(deskProvider).settings.copyWith(tourSeen: true));
      });
      final account = c.read(deskProvider).account!;
      secrets.values[AddressNotice.onion.key(account.network, null)] = addressNoticeSeen;
      c.read(deskNavProvider.notifier).reset(DeskRoute.overview);
      await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const DeskApp()));
      await settle(tester);
      return AddressNotice.epic1.key(account.network, null);
    }

    // The engine's card in Overview's slot, tagged: the phone's notice.
    final card = find.byKey(const ValueKey('overview-notice-$epic1AddressNoticeTag'));

    testWidgets('shown once; Receive opens Receive and closes it for good', (tester) async {
      final key = await openHome(tester);
      expect(card, findsOneWidget);
      expect(find.descendant(of: card, matching: find.text(englishStrings.deskE1AddrChangedPhTitle)), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text(englishStrings.deskE1AddrChangedText)), findsOneWidget);
      // Marked seen as it shows.
      expect(secrets.values[key], addressNoticeSeen);
      await tester.tap(find.descendant(of: card, matching: find.text(englishStrings.homeReceiveButton)));
      await settle(tester);
      expect(c.read(deskNavProvider).route, DeskRoute.receive);

      c.read(deskNavProvider.notifier).go(DeskRoute.overview);
      c.invalidate(deskAddressNoticeProvider(AddressNotice.epic1));
      await settle(tester);
      expect(card, findsNothing);
      c.read(noticeProvider.notifier).clear();
      await close(tester, c);
    });

    testWidgets('Close closes it for good', (tester) async {
      final key = await openHome(tester);
      await tester.tap(find.descendant(of: card, matching: find.byKey(noticeCloseKey)));
      await settle(tester);
      expect(card, findsNothing);
      expect(secrets.values[key], addressNoticeSeen);
      c.read(noticeProvider.notifier).clear();
      await close(tester, c);
    });
  });
}

/// Takes the app and [c] down and lets their timers run out.
Future<void> close(WidgetTester tester, ProviderContainer c) async {
  await tester.pumpWidget(const SizedBox());
  c.dispose();
  await tester.pump(const Duration(seconds: 10));
}

Future<void> settle(WidgetTester tester) async {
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
