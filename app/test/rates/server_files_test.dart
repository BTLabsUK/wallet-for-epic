// SPDX-License-Identifier: Apache-2.0
// The files the rates collector really writes (a dry run of epic-status `rates collect` on
// 2026-12-03, re-signed with the committed test key A) pass the wallet's verifiers and parse into
// the values the server put in them. Catches a drift between the server's contract and the app's.
import 'dart:io';

import 'package:epic_wallet/src/btlabs_public.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/rates_fixture.dart';

String _file(String name) => File('test/fixtures/rates/server/$name').readAsStringSync();

final DateTime _now = DateTime.utc(2026, 12, 3, 10);

void main() {
  test('latest.json verifies and gives EPIC in every served currency', () async {
    final r = await verifyRates(_file('latest.json'), keyring: testRatesKeyring, now: _now);
    expect(r, isA<Accepted>(), reason: '$r');
    final s = (r as Accepted).manifest;
    expect(s.epicUsd, closeTo(0.975995, 1e-9));
    expect(s.rates.length, greaterThan(150));
    expect(s.rates['usd'], closeTo(0.975995, 1e-9));
    for (final code in ['eur', 'gbp', 'pln', 'jpy', 'chf', 'btc', 'xau']) {
      expect(s.rates[code], isNotNull, reason: code);
    }
  });

  test('currencies.json verifies and names a currency in all six languages', () async {
    final r = await verifyCurrencies(_file('currencies.json'), keyring: testRatesKeyring, now: _now);
    expect(r, isA<Accepted>(), reason: '$r');
    final c = (r as Accepted).manifest;
    expect(c.list.length, greaterThan(150));
    final pln = c.byCode['pln']!;
    expect(pln.names.keys.toSet(), containsAll(<String>{'en', 'de', 'pl', 'ru', 'th', 'zh'}));
    expect(c.byCode['btc'], isNotNull);
  });

  test('history/usd.json verifies and holds every range', () async {
    final r = await verifyRatesHistory(_file('history-usd.json'), keyring: testRatesKeyring, now: _now);
    expect(r, isA<Accepted>(), reason: '$r');
    final h = (r as Accepted).manifest;
    expect(h.series.keys.toSet(), containsAll(<String>{'1d', '7d', '30d', '1y', 'all'}));
    expect(h.series['1y']!.values.whereType<double>(), isNotEmpty);
  });
}
