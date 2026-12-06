// SPDX-License-Identifier: Apache-2.0
import 'dart:async';
import 'dart:math';

import 'package:epic_wallet/src/btlabs_public.dart';
import 'package:epic_wallet/src/rates/rates_cache.dart';
import 'package:epic_wallet/src/rates/rates_client.dart';
import 'package:epic_wallet/src/rates/rates_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixed_random.dart';
import '../support/rates_fixture.dart';

/// A scripted server: answers are taken from [queue] in order; every ask is logged.
class _Server {
  final List<RatesAnswer> queue = [];
  final List<({Uri url, String? ifNoneMatch})> asks = [];
  Future<void>? gate;

  Future<RatesAnswer> call(Uri url, Duration timeout, int maxBytes, {String? ifNoneMatch}) async {
    asks.add((url: url, ifNoneMatch: ifNoneMatch));
    if (gate != null) await gate;
    return queue.isEmpty ? const RatesAnswer.none() : queue.removeAt(0);
  }
}

class _Clock {
  DateTime t = DateTime.utc(2026, 12, 3, 9, 20);
  DateTime call() => t;
  void advance(Duration d) => t = t.add(d);
}

RatesClient _client(_Server server, _Clock clock, {RatesCache? cache, Duration refreshEvery = const Duration(minutes: 5)}) => RatesClient(
  fetch: server.call,
  keyring: testRatesKeyring,
  cache: cache ?? RatesCache(null),
  now: clock.call,
  timeout: const Duration(seconds: 5),
  maxAge: const Duration(hours: 168),
  refreshEvery: refreshEvery,
  latestUrl: 'https://rates.test/latest.json',
  currenciesUrl: 'https://rates.test/currencies.json',
  historyUrl: 'https://rates.test/history/{code}.json',
  dailyUrl: 'https://rates.test/daily/{code}.json',
);

Future<RatesAnswer> _ok(Object payload, {String? etag, String type = ratesType}) async =>
    RatesAnswer(200, body: await signedRates(payload, payloadType: type), etag: etag);

void main() {
  group('jitter', () {
    test('stays within plus and minus 20 percent', () {
      const base = Duration(minutes: 5);
      final random = Random(7);
      var low = base, high = base;
      for (var i = 0; i < 2000; i++) {
        final d = jittered(base, random);
        expect(d, greaterThanOrEqualTo(base * 0.8));
        expect(d, lessThanOrEqualTo(base * 1.2));
        if (d < low) low = d;
        if (d > high) high = d;
      }
      expect(low, lessThan(base * 0.85));
      expect(high, greaterThan(base * 1.15));
    });

    test('the injected source decides the ends', () {
      const base = Duration(minutes: 10);
      expect(jittered(base, FixedRandom(0)), const Duration(minutes: 8));
      expect(jittered(base, FixedRandom(0.5)), base);
      expect(jittered(base, FixedRandom(0.999999999)).inSeconds, inInclusiveRange(719, 720));
    });
  });

  group('latest.json', () {
    test('a valid envelope is accepted and kept with its ETag', () async {
      final server = _Server()..queue.add(await _ok(testRatesPayload(), etag: '"a1"'));
      final cache = RatesCache(null);
      final r = await _client(server, _Clock(), cache: cache).refresh();
      expect(r.snapshot?.serial, 1796288400);
      expect(r.snapshot?.priceOf('EUR'), 0.9044);
      expect((await cache.read(ratesLatestSlot))?.etag, '"a1"');
      expect(server.asks.single.ifNoneMatch, isNull);
    });

    test('an older serial, an unknown key, an expired file and a wrong type are refused and the cache stays', () async {
      final server = _Server()..queue.add(await _ok(testRatesPayload(), etag: '"a1"'));
      final cache = RatesCache(null);
      final client = _client(server, _Clock(), cache: cache);
      await client.refresh();
      final kept = (await cache.read(ratesLatestSlot))!.envelope;

      server.queue.addAll([
        await _ok(testRatesPayload(serial: 1796288399)),
        RatesAnswer(200, body: await signedRates(testRatesPayload(serial: 1796288500), keys: [await testRatesStrangerKey()])),
        await _ok(testRatesPayload(serial: 1796288600, asOf: '2026-12-03T08:00:00Z', expiresAt: '2026-12-03T09:00:00Z')),
        await _ok(testRatesPayload(serial: 1796288700), type: currenciesType),
      ]);
      final reasons = [
        RejectReason.rollback,
        RejectReason.unknownKey,
        RejectReason.expired,
        RejectReason.wrongType,
      ];
      for (final reason in reasons) {
        final r = await client.refresh();
        expect(r.snapshot, isNull, reason: reason.code);
        expect(r.refused, reason);
      }
      expect((await cache.read(ratesLatestSlot))!.envelope, kept);
    });

    test('a start offline shows the kept rates with their age; over-age rates are not shown', () async {
      final cache = RatesCache(null);
      final clock = _Clock();
      await _client(_Server()..queue.add(await _ok(testRatesPayload())), clock, cache: cache).refresh();

      final offline = _client(_Server(), clock, cache: cache);
      final cached = await offline.loadCached();
      expect(cached, isNotNull);
      expect(clock.t.difference(cached!.asOf), const Duration(minutes: 10));
      expect((await offline.refresh()).offline, isTrue);

      clock.advance(const Duration(hours: 169));
      expect(await offline.loadCached(), isNull);
    });
  });

  group('not throttled', () {
    test('every ask sends the stored ETag and a 304 keeps the snapshot', () async {
      final server = _Server()..queue.add(await _ok(testRatesPayload(), etag: '"v1"'));
      final clock = _Clock();
      final cache = RatesCache(null);
      final client = _client(server, clock, cache: cache);
      await client.refresh();

      server.queue.add(const RatesAnswer(304));
      clock.advance(const Duration(minutes: 5));
      final r = await client.refresh();
      expect(server.asks.last.ifNoneMatch, '"v1"');
      expect(r.snapshot?.serial, 1796288400);
      expect(r.refused, isNull);
      final kept = (await cache.read(ratesLatestSlot))!;
      expect(kept.etag, '"v1"');
      expect(kept.checkedAt, clock.t);
    });

    test('a 304 for rates past their age is not shown', () async {
      final server = _Server()..queue.add(await _ok(testRatesPayload(), etag: '"v1"'));
      final clock = _Clock();
      final client = _client(server, clock);
      await client.refresh();
      clock.advance(const Duration(hours: 169));
      server.queue.add(const RatesAnswer(304));
      final r = await client.refresh();
      expect(r.snapshot, isNull);
      expect(r.refused, RejectReason.expired);
    });

    test('a 429 with Retry-After holds the file back for that long and keeps the snapshot', () async {
      final server = _Server()..queue.add(await _ok(testRatesPayload(), etag: '"v1"'));
      final clock = _Clock();
      final cache = RatesCache(null);
      final client = _client(server, clock, cache: cache);
      await client.refresh();

      server.queue.add(const RatesAnswer(429, retryAfter: Duration(seconds: 90)));
      expect((await client.refresh()).offline, isTrue);
      expect(client.holdUntil(ratesLatestSlot), clock.t.add(const Duration(seconds: 90)));
      final asks = server.asks.length;

      clock.advance(const Duration(seconds: 89));
      expect((await client.refresh()).offline, isTrue);
      expect(server.asks.length, asks, reason: 'no request while held back');
      expect((await client.loadCached())?.serial, 1796288400);

      clock.advance(const Duration(seconds: 2));
      server.queue.add(await _ok(testRatesPayload(serial: 1796288999), etag: '"v2"'));
      expect((await client.refresh()).snapshot?.serial, 1796288999);
      expect(client.holdUntil(ratesLatestSlot), isNull);
    });

    test('without Retry-After a 5xx backs off 1, 2, 4 minutes and stops at the refresh interval', () async {
      final server = _Server();
      final clock = _Clock();
      final client = _client(server, clock, refreshEvery: const Duration(minutes: 5));
      final waits = <int>[];
      for (var i = 0; i < 6; i++) {
        server.queue.add(RatesAnswer(i.isEven ? 503 : 500));
        await client.refresh();
        final until = client.holdUntil(ratesLatestSlot)!;
        waits.add(until.difference(clock.t).inMinutes);
        clock.t = until;
      }
      expect(waits, [1, 2, 4, 5, 5, 5]);
    });

    test('a good answer ends the back-off', () async {
      final server = _Server();
      final clock = _Clock();
      final client = _client(server, clock);
      server.queue.add(const RatesAnswer(500));
      await client.refresh();
      clock.advance(const Duration(minutes: 1));
      server.queue.add(await _ok(testRatesPayload()));
      expect((await client.refresh()).snapshot, isNotNull);
      server.queue.add(const RatesAnswer(500));
      clock.advance(const Duration(minutes: 5));
      await client.refresh();
      expect(client.holdUntil(ratesLatestSlot)!.difference(clock.t), const Duration(minutes: 1));
    });

    test('concurrent calls make one request and share the answer', () async {
      final server = _Server()..queue.add(await _ok(testRatesPayload()));
      final release = Completer<void>();
      server.gate = release.future;
      final client = _client(server, _Clock());
      final calls = [client.refresh(), client.refresh(), client.refresh()];
      await Future<void>.delayed(Duration.zero);
      release.complete();
      final results = await Future.wait(calls);
      expect(server.asks, hasLength(1));
      expect(results.map((r) => r.snapshot?.serial), everyElement(1796288400));
      server.gate = null;
      server.queue.add(const RatesAnswer(304));
      await client.refresh();
      expect(server.asks, hasLength(2), reason: 'a call after the first finished asks again');
    });
  });

  group('currencies.json', () {
    test('is asked for once a day, with the stored ETag', () async {
      final server = _Server()..queue.add(await _ok(testCurrenciesPayload(), etag: '"c1"', type: currenciesType));
      final clock = _Clock();
      final client = _client(server, clock);
      final first = await client.refreshCatalog();
      expect(first?.has('xyz'), isTrue);

      clock.advance(const Duration(hours: 23));
      expect(await client.refreshCatalog(), isNull);
      expect(server.asks, hasLength(1));

      clock.advance(const Duration(hours: 2));
      server.queue.add(const RatesAnswer(304));
      expect(await client.refreshCatalog(), isNull);
      expect(server.asks, hasLength(2));
      expect(server.asks.last.ifNoneMatch, '"c1"');

      clock.advance(const Duration(hours: 5));
      expect(await client.refreshCatalog(), isNull);
      expect(server.asks, hasLength(2), reason: 'the 304 counts as a check');
    });

    test('a 429 holds it back', () async {
      final server = _Server()..queue.add(const RatesAnswer(429, retryAfter: Duration(minutes: 30)));
      final clock = _Clock();
      final client = _client(server, clock);
      expect(await client.refreshCatalog(), isNull);
      clock.advance(const Duration(minutes: 29));
      expect(await client.refreshCatalog(), isNull);
      expect(server.asks, hasLength(1));
    });

    test('a currency without a flag is read with none; a bad flag is refused', () async {
      Map<String, Object?> withFlag(Object? flag) {
        final p = testCurrenciesPayload();
        final list = [for (final c in p['currencies']! as List) Map<String, Object?>.of(c as Map<String, Object?>)];
        if (flag == null) {
          list[1].remove('flag');
        } else {
          list[1]['flag'] = flag;
        }
        return {...p, 'currencies': list};
      }

      final now = DateTime.utc(2026, 12, 3, 10);
      final none = await verifyCurrencies(await signedRates(withFlag(null), payloadType: currenciesType), keyring: testRatesKeyring, now: now);
      expect(none, isA<Accepted<CurrencyCatalog>>(), reason: '$none');
      final catalog = (none as Accepted<CurrencyCatalog>).manifest;
      expect(catalog.of('xyz')!.flag, isNull);
      expect(catalog.of('usd')!.flag, 'us');

      final bad = await verifyCurrencies(await signedRates(withFlag('US flag'), payloadType: currenciesType), keyring: testRatesKeyring, now: now);
      expect(bad, isA<Rejected<CurrencyCatalog>>());
      final number = await verifyCurrencies(await signedRates(withFlag(7), payloadType: currenciesType), keyring: testRatesKeyring, now: now);
      expect(number, isA<Rejected<CurrencyCatalog>>());
    });
  });

  group('history', () {
    test('is fetched only when asked for and held in memory', () async {
      final server = _Server()..queue.add(await _ok(testHistoryPayload(), etag: '"h1"', type: ratesHistoryType));
      final clock = _Clock();
      final client = _client(server, clock);
      expect(server.asks, isEmpty);
      final h = await client.history('EUR');
      expect(h?.code, 'eur');
      expect(server.asks.single.url.toString(), 'https://rates.test/history/eur.json');
      expect(await client.history('eur'), same(h));
      expect(server.asks, hasLength(1));

      clock.advance(ratesHistoryHold + const Duration(seconds: 1));
      server.queue.add(const RatesAnswer(304));
      expect(await client.history('eur'), same(h));
      expect(server.asks.last.ifNoneMatch, '"h1"');
    });

    test('a code that is not a currency code is never requested', () async {
      final server = _Server();
      expect(await _client(server, _Clock()).history('../x'), isNull);
      expect(server.asks, isEmpty);
    });

    test('daily prices are their own file: own address, own copy, and a 404 is none', () async {
      final daily = {
        ...testHistoryPayload(),
        'series': {
          'all': {'step': 86400, 'start': 1764806400, 'v': [0.0123, null, 0.0125]},
        },
      };
      final server = _Server()
        ..queue.add(await _ok(testHistoryPayload(), type: ratesHistoryType))
        ..queue.add(await _ok(daily, type: ratesHistoryType));
      final client = _client(server, _Clock());
      final h = await client.history('eur');
      final d = await client.daily('eur');
      expect(server.asks.map((a) => a.url.toString()), [
        'https://rates.test/history/eur.json',
        'https://rates.test/daily/eur.json',
      ]);
      expect(h?.series.keys, containsAll(['1d', '7d']));
      expect(d?.series['all']?.values, [0.0123, null, 0.0125]);
      expect(await client.history('eur'), same(h));
      expect(await client.daily('eur'), same(d));
      expect(server.asks, hasLength(2));

      server.queue.add(const RatesAnswer(404));
      expect(await client.daily('usd'), isNull);
      expect(server.asks.last.url.toString(), 'https://rates.test/daily/usd.json');
    });
  });
}
