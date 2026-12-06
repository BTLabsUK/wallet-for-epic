// SPDX-License-Identifier: Apache-2.0
// The currency setting of a wallet made before the catalogue: every old code and an absent key load
// as stored, and nothing is written to the store by loading.
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart' show secretStoreProvider;
import 'package:epic_wallet/src/rates/rates_providers.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/wallet_service.dart' show Chain;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ProviderContainer _container(MemorySecretStore store, {Chain? chain = Chain.mainnet}) {
  final container = ProviderContainer(
    overrides: [
      secretStoreProvider.overrideWithValue(store),
      priceChainProvider.overrideWithValue(chain),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// The 14 currencies of the first release, which a stored setting may hold.
const _oldCodes = ['usd', 'eur', 'gbp', 'btc', 'jpy', 'cny', 'cad', 'aud', 'chf', 'inr', 'brl', 'krw', 'pln', 'try'];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('each of the 14 old codes loads unchanged', () {
    for (final code in _oldCodes) {
      test(code, () async {
        final store = MemorySecretStore({'app.fiat': code});
        final before = Map<String, String>.of(store.values);
        final container = _container(store);
        expect((await container.read(appSettingsProvider.future)).fiatCurrency, code);
        expect(store.values, before, reason: 'nothing is written on launch');
        await container.read(currencyCatalogProvider.future);
        expect((await container.read(fiatChoiceProvider.future)).currency, code);
        expect(store.values, before);
      });
    }
  });

  test('an absent key loads as usd, shown, no favourites, and writes nothing', () async {
    final store = MemorySecretStore();
    final container = _container(store);
    final s = await container.read(appSettingsProvider.future);
    expect((s.fiatCurrency, s.showFiat, s.fiatFavourites.isEmpty), ('usd', true, true));
    expect(store.values, isEmpty);
  });

  test('the desktop default stays usd, on mainnet only', () async {
    final main = _container(MemorySecretStore());
    expect(await main.read(fiatChoiceProvider.future), (show: true, currency: 'usd'));
    final test = _container(MemorySecretStore(), chain: Chain.floonet);
    expect((await test.read(fiatChoiceProvider.future)).show, isFalse);
  });

  test('the desktop reads the currency and the switch the user set', () async {
    final container = _container(MemorySecretStore({'app.fiat': 'pln', 'app.show_fiat': 'false'}));
    await container.read(currencyCatalogProvider.future);
    final choice = await container.read(fiatChoiceProvider.future);
    expect((choice.show, choice.currency), (false, 'pln'));
  });

  test('a code the catalogue lacks is kept as stored and shown as usd', () async {
    final store = MemorySecretStore({'app.fiat': 'zzz'});
    final container = _container(store);
    await container.read(currencyCatalogProvider.future);
    expect((await container.read(appSettingsProvider.future)).fiatCurrency, 'zzz');
    expect((await container.read(fiatChoiceProvider.future)).currency, 'usd');
    expect(store.values, {'app.fiat': 'zzz'});
  });

  group('favourites', () {
    test('are read as stored, lower-cased, without blanks or repeats', () async {
      final container = _container(MemorySecretStore({'app.fiat_favourites': 'PLN, eur,,pln ,gbp'}));
      expect((await container.read(appSettingsProvider.future)).fiatFavourites, ['pln', 'eur', 'gbp']);
    });

    test('setFiatFavourites stores them comma-separated and keeps the order', () async {
      final store = MemorySecretStore();
      final container = _container(store);
      await container.read(appSettingsProvider.future);
      await container.read(appSettingsProvider.notifier).setFiatFavourites(['eur', 'PLN', 'eur']);
      expect(store.values['app.fiat_favourites'], 'eur,pln');
      expect(container.read(appSettingsProvider).value?.fiatFavourites, ['eur', 'pln']);
      await container.read(appSettingsProvider.notifier).setFiatFavourites([]);
      expect(store.values['app.fiat_favourites'], '');
    });
  });
}
