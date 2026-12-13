// SPDX-License-Identifier: Apache-2.0
// Settings has a row for the tour on a fresh install, on every launch until the tour was seen or the row
// closed: never after an update of an install that has data (wallets, settings, the first-start answer),
// whatever older version wrote it. Settling it changes nothing else in the store.
import 'package:epic_wallet/src/first_run_tour.dart';
import 'package:epic_wallet/src/first_start.dart' show firstStartKey, firstStartPending, settleFirstStart;
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/ui/tour/phone_tour.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _seenKey = AppSettingsNotifier.phoneTourSeenKey;

/// A launch as `main.dart` runs it: the tour settled first, then the first start, then the settings;
/// returns whether the settings say the tour is unseen.
Future<bool> _launch(MemorySecretStore store) async {
  final due = await settlePhoneFirstRunTour(store);
  await settleFirstStart(read: store.read, write: store.write);
  if (due) await keepPhoneTourDue(store);
  final c = ProviderContainer(
    overrides: [secretStoreProvider.overrideWithValue(store), phonePaymentsProvider.overrideWithValue(true)],
    retry: (_, _) => null,
  );
  addTearDown(c.dispose);
  return !(await c.read(appSettingsProvider.future)).phoneTourSeen;
}

class _Broken implements SecretStore {
  @override
  Future<String?> read(String key) => throw StateError('keystore');

  @override
  Future<void> write(String key, String value) => throw StateError('keystore');

  @override
  Future<void> delete(String key) => throw StateError('keystore');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a fresh install: the row is there on every launch until the tour was seen', () async {
    final store = MemorySecretStore();
    expect(await _launch(store), isTrue);
    expect(store.values[firstStartKey], firstStartPending, reason: 'still a first start');
    store.values['wallet.mainnet.pinSealed'] = 'sealed';
    expect(await _launch(store), isTrue);
    store.values[_seenKey] = 'true';
    expect(await _launch(store), isFalse);
  });

  group('an update of an install with data has no row', () {
    // What each older version left without the tour's flag: a wallet from before the tour
    // (26.10.23), settings, the first-start answer.
    for (final (name, key, value) in [
      ('a sealed wallet PIN', 'wallet.mainnet.pinSealed', 'sealed'),
      ('settings only', 'app.advanced_prefs', ''),
      ('the settings marker', 'app.qr_method_seen', 'true'),
      ('the network', 'app.network', 'mainnet'),
      ('a first-start answer', firstStartKey, '1'),
      ('a pending first-start step', firstStartKey, firstStartPending),
    ]) {
      test(name, () async {
        final store = MemorySecretStore()..values[key] = value;
        final before = Map.of(store.values);
        expect(await _launch(store), isFalse);
        expect(store.values[_seenKey], 'true');
        // Only the flag was added; what was there is as it was.
        for (final e in before.entries) {
          expect(store.values[e.key], e.value, reason: e.key);
        }
      });
    }

    test('a tour seen or skipped before stays seen, its flag untouched', () async {
      final store = MemorySecretStore()
        ..values[_seenKey] = 'true'
        ..values['wallet.mainnet.pinSealed'] = 'sealed';
      expect(await settlePhoneFirstRunTour(store), isFalse);
      expect(await _launch(store), isFalse);
      expect(store.values[_seenKey], 'true');
    });
  });

  test('a store that cannot be read is left alone and nothing throws', () async {
    expect(await settlePhoneFirstRunTour(_Broken()), isFalse);
  });

  test('Help › Show the tour again still opens it on an updated install', () async {
    final store = MemorySecretStore()..values['wallet.mainnet.pinSealed'] = 'sealed';
    await settlePhoneFirstRunTour(store);
    final c = ProviderContainer(overrides: [secretStoreProvider.overrideWithValue(store), phonePaymentsProvider.overrideWithValue(true)]);
    addTearDown(c.dispose);
    c.read(phoneTourProvider.notifier).open();
    expect(c.read(phoneTourProvider).open, isTrue);
  });
}
