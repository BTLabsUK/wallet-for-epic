// SPDX-License-Identifier: Apache-2.0
// "Linked to {name}": the provider (linked, not linked, no book, a book that does not read), the
// gold badge in Settings › Wallets, and the title bar chip and the switcher row.
import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/app/desk_window.dart';
import 'package:epic_wallet/src/desktop/data/linked_mark.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/devices/device_model.dart';
import 'package:epic_wallet/src/devices/device_store.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart' show Chain;
import 'package:epic_wallet/src/providers.dart' show secretStoreProvider;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:window_manager/window_manager.dart' show ResizeEdge;

final _l = englishStrings;

class _Store extends MemorySecretStore {
  _Store({this.broken = false});

  final bool broken;

  @override
  Future<String?> read(String key) async => broken ? throw StateError('locked') : super.read(key);
}

class _Window extends DeskWindow {
  final _state = ValueNotifier(const DeskWindowState());
  @override
  bool get frameless => true;
  @override
  bool get drawsFrame => true;
  @override
  ValueListenable<DeskWindowState> get state => _state;
  @override
  set onCloseRequested(Future<void> Function()? run) {}
  @override
  Future<void> minimize() async {}
  @override
  Future<void> toggleMaximize() async {}
  @override
  Future<void> startDragging() async {}
  @override
  Future<void> startResizing(ResizeEdge edge) async {}
  @override
  Future<void> destroy() async {}
}

Future<void> _link(SecretStore store, String id, String name) async {
  final ds = DeviceStore(store, chain: Chain.mainnet, walletId: id);
  final book = DeviceBook.fresh('This computer');
  await ds.save(
    book.copyWith(devices: [LinkedDevice(deviceId: 'a' * 32, name: name, pairings: const {}, linkedAt: DateTime(2026))]),
  );
}

void main() {
  const main = (id: 'legacy-mainnet', network: 'mainnet');
  const other = (id: '5a1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f', network: 'mainnet');

  group('linkedMarkProvider', () {
    test('the linked device name, none when not linked, none with no book or an unreadable one', () async {
      final store = MemorySecretStore();
      await _link(store, main.id, 'Phone');
      final c = ProviderContainer(overrides: [secretStoreProvider.overrideWithValue(store)]);
      addTearDown(c.dispose);
      expect(await c.read(linkedMarkProvider(main).future), 'Phone');
      expect(await c.read(linkedMarkProvider(other).future), isNull);
      // Reading never wrote a book for the wallet without one.
      expect(store.values.keys, ['devices.mainnet.legacy-mainnet']);

      final bad = ProviderContainer(overrides: [secretStoreProvider.overrideWithValue(_Store(broken: true))]);
      addTearDown(bad.dispose);
      expect(await bad.read(linkedMarkProvider(main).future), isNull);
    });
  });

  group('in the app', () {
    Future<void> pump(WidgetTester tester, {required DeskRoute start, String? name}) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = ProviderContainer(
        overrides: [
          deskWindowProvider.overrideWithValue(_Window()),
          deskStartProvider.overrideWithValue(start),
          linkedMarkProvider.overrideWith((ref, key) async => key.id == main.id ? (name ?? 'Phone') : null),
        ],
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const DeskApp()));
      await tester.pumpAndSettle();
    }

    testWidgets('Settings › Wallets: a gold badge on the linked wallet only', (tester) async {
      await pump(tester, start: DeskRoute.settingsWallets);
      expect(find.text(_l.devicesLinkedTo('Phone')), findsOneWidget);
    });

    testWidgets('a long device name does not overflow the row', (tester) async {
      await pump(tester, start: DeskRoute.settingsWallets, name: 'My very long device name ' * 8);
      expect(tester.takeException(), isNull);
      expect(find.byType(EBadge), findsWidgets);
    });

    testWidgets('title bar: the chip shows the devices glyph, the switcher row says who', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, start: DeskRoute.overview);
      expect(find.byKey(const ValueKey('bar-wallet-linked')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(_l.devicesLinkedTo('Phone'))), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('bar-wallet')));
      await tester.pumpAndSettle();
      expect(find.text(_l.devicesLinkedTo('Phone')), findsOneWidget);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  });
}
