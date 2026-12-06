// SPDX-License-Identifier: Apache-2.0
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/rates/rates_cache.dart';
import 'package:epic_wallet/src/rates/rates_client.dart';
import 'package:epic_wallet/src/rates/rates_providers.dart';
import 'package:epic_wallet/src/settings.dart' show clockProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/rates_fixture.dart';

/// A scripted rates server: [answers] in order, every ask logged.
class _Server {
  final List<RatesAnswer> answers = [];
  final List<Uri> asks = [];

  Future<RatesAnswer> call(Uri url, Duration timeout, int maxBytes, {String? ifNoneMatch}) async {
    asks.add(url);
    return answers.isEmpty ? const RatesAnswer.none() : answers.removeAt(0);
  }
}

ProviderContainer _container(_Server server, {RatesCache? cache, DateTime? now}) {
  final at = now ?? DateTime.utc(2026, 12, 3, 9, 20);
  final container = ProviderContainer(
    overrides: [
      ratesFetchProvider.overrideWithValue(server.call),
      ratesKeyringProvider.overrideWithValue(testRatesKeyring),
      ratesCacheProvider.overrideWithValue(cache ?? RatesCache(null)),
      clockProvider.overrideWithValue(() => at),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<RatesAnswer> _latest({int serial = 1796288400}) async => RatesAnswer(200, body: await signedRates(testRatesPayload(serial: serial)), etag: '"v1"');

void main() {
  test('the default source is the rates snapshot', () {
    expect(_container(_Server()).read(priceSourceProvider), isA<RatesPriceSource>());
  });

  test('one request serves every currency', () async {
    final server = _Server()..answers.add(await _latest());
    final source = _container(server).read(priceSourceProvider);
    expect(await source.price('usd'), 0.9782);
    expect(await source.price('eur'), 0.9044);
    expect(await source.price('JPY'), 146.5);
    final latest = server.asks.where((u) => u.path.endsWith('/latest.json'));
    expect(latest, hasLength(1), reason: 'the currency never reaches the server');
    expect(server.asks.every((u) => u.queryParameters.isEmpty && !u.path.contains('usd')), isTrue);
  });

  test('a currency the rates do not carry has no price', () async {
    final source = _container(_Server()..answers.add(await _latest())).read(priceSourceProvider);
    expect(await source.price('xyz'), isNull);
  });

  test('no answer and nothing kept: no price, and no throw', () async {
    expect(await _container(_Server()).read(priceSourceProvider).price('usd'), isNull);
  });

  test('an offline start prices from the kept rates', () async {
    final cache = RatesCache(null);
    final first = _container(_Server()..answers.add(await _latest()), cache: cache);
    await first.read(priceSourceProvider).price('usd');

    final offline = _container(_Server(), cache: cache);
    expect(await offline.read(priceSourceProvider).price('eur'), 0.9044);
  });

  test('rates past their age are no price', () async {
    final cache = RatesCache(null);
    await _container(_Server()..answers.add(await _latest()), cache: cache).read(priceSourceProvider).price('usd');
    final late = _container(_Server(), cache: cache, now: DateTime.utc(2026, 12, 3, 9, 20).add(const Duration(hours: 169)));
    expect(await late.read(priceSourceProvider).price('usd'), isNull);
  });

  test('a second ask soon after makes no request', () async {
    final server = _Server()..answers.add(await _latest());
    final source = _container(server).read(priceSourceProvider);
    await source.price('usd');
    await source.price('eur');
    expect(server.asks.where((u) => u.path.endsWith('/latest.json')), hasLength(1));
  });
}
