// SPDX-License-Identifier: Apache-2.0
// The state of the converted figures at the limits of section 12.8 of the currency design: "Not
// updated" after 30 minutes, hidden after 24 hours, an exchange rate "may be outdated" after 4
// days and not offered after 14.
import 'package:epic_wallet/src/rates/price_state.dart';
import 'package:epic_wallet/src/rates/rates_models.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _asOf = DateTime.utc(2026, 12, 3, 10);

RatesSnapshot _snapshot({EpicStatus status = EpicStatus.ok, Map<String, int> fxAge = const {}, Duration expiresIn = const Duration(hours: 48)}) =>
    RatesSnapshot(
      asOf: _asOf,
      expiresAt: _asOf.add(expiresIn),
      epicUsd: 1.03,
      epicAsOf: _asOf,
      change24h: 3.1,
      volumeUsd24h: 12000,
      markets: 3,
      status: status,
      fxDate: '2026-12-03',
      rates: const {'usd': 1.03, 'eur': 0.89, 'ves': 41.2, 'ars': 1010},
      fxAgeDays: fxAge,
      serial: 7,
    );

PriceState _at(Duration after, {String code = 'usd', RatesSnapshot? snapshot}) => derivePriceState(
  snapshot: snapshot ?? _snapshot(),
  currency: code,
  now: _asOf.add(after),
  oldAfter: const Duration(minutes: 30),
  maxAge: const Duration(hours: 24),
);

void main() {
  test('at 29 minutes the price is current', () {
    final s = _at(const Duration(minutes: 29));
    expect(s.freshness, PriceFreshness.current);
    expect(s.usable, isTrue);
    expect(s.old, isFalse);
    expect(s.price, 1.03);
  });

  test('at 31 minutes it is shown as not updated since the file\'s time', () {
    final s = _at(const Duration(minutes: 31));
    expect(s.freshness, PriceFreshness.notUpdated);
    expect(s.usable, isTrue);
    expect(s.old, isTrue);
    expect(s.asOf, _asOf);
  });

  test('at 25 hours the converted figures are hidden, even before the file expires', () {
    final s = _at(const Duration(hours: 25));
    expect(s.freshness, PriceFreshness.expired);
    expect(s.usable, isFalse);
    expect(s.price, isNull);
  });

  test('past expires_at the figures are hidden', () {
    final s = _at(const Duration(hours: 2), snapshot: _snapshot(expiresIn: const Duration(hours: 1)));
    expect(s.freshness, PriceFreshness.expired);
    expect(s.usable, isFalse);
  });

  test('an exchange rate up to 4 days old is current', () {
    final s = _at(const Duration(minutes: 5), code: 'ves', snapshot: _snapshot(fxAge: {'ves': 4}));
    expect(s.freshness, PriceFreshness.current);
  });

  test('an exchange rate 5 days old may be outdated, dated fx_date minus its age', () {
    final snapshot = _snapshot(fxAge: {'ves': 5});
    final s = _at(const Duration(minutes: 5), code: 'VES', snapshot: snapshot);
    expect(s.freshness, PriceFreshness.rateOld);
    expect(s.usable, isTrue);
    expect(s.old, isTrue);
    expect(s.asOf, DateTime.utc(2026, 11, 28));
    expect(offeredPrice(snapshot, 'ves'), 41.2);
  });

  test('an exchange rate 15 days old is not offered: the currency has no rate', () {
    final snapshot = _snapshot(fxAge: {'ves': 15});
    final s = _at(const Duration(minutes: 5), code: 'ves', snapshot: snapshot);
    expect(s.freshness, PriceFreshness.noRate);
    expect(s.usable, isFalse);
    expect(offeredPrice(snapshot, 'ves'), isNull);
    expect(offeredPrice(snapshot, 'eur'), 0.89, reason: 'other currencies are untouched');
  });

  test('a stopped market is shown from its own time; a degraded one only adds limited', () {
    final stopped = _at(const Duration(minutes: 5), snapshot: _snapshot(status: EpicStatus.stale));
    expect(stopped.freshness, PriceFreshness.marketStopped);
    expect(stopped.usable, isTrue);
    final degraded = _at(const Duration(minutes: 5), snapshot: _snapshot(status: EpicStatus.degraded));
    expect(degraded.freshness, PriceFreshness.current);
    expect(degraded.limited, isTrue);
  });

  test('a code absent from the rates has no rate; no file is none', () {
    expect(_at(Duration.zero, code: 'kpw').freshness, PriceFreshness.noRate);
    final none = derivePriceState(
      snapshot: null,
      currency: 'usd',
      now: _asOf,
      oldAfter: const Duration(minutes: 30),
      maxAge: const Duration(hours: 24),
    );
    expect(none.freshness, PriceFreshness.none);
  });

  test('the state next changes at 30 minutes, then at 24 hours', () {
    final s = _snapshot();
    const old = Duration(minutes: 30);
    const max = Duration(hours: 24);
    expect(nextPriceStateChange(s, _asOf.add(const Duration(minutes: 1)), oldAfter: old, maxAge: max), _asOf.add(old));
    expect(nextPriceStateChange(s, _asOf.add(const Duration(hours: 1)), oldAfter: old, maxAge: max), _asOf.add(max));
  });
}
