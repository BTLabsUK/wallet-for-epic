// SPDX-License-Identifier: Apache-2.0
/// How current the converted figures are: one value every place that shows a price reads.
library;

import 'rates_models.dart';

/// What the held rates allow, in the order they are checked: the first that applies wins.
enum PriceFreshness {
  /// Nothing to show an old price of: no rates were ever held.
  none,

  /// The file is past its `expires_at`, or the EPIC price is older than the maximum age.
  expired,

  /// The chosen currency is absent from the rates, or its exchange rate is more than
  /// [fxDropDays] days old.
  noRate,

  /// The EPIC market has no valid price (`epic.status == stale`).
  marketStopped,

  /// The held file is older than the old limit (`rates.old_min`).
  notUpdated,

  /// The exchange rate of the chosen currency is more than [fxOldDays] days old.
  rateOld,

  /// Nothing to say.
  current,
}

/// An exchange rate up to this many days old is shown as current; an older one "may be outdated".
const int fxOldDays = 4;

/// An exchange rate more than this many days old is not offered: the currency has no rate.
const int fxDropDays = 14;

/// The price of 1 EPIC in [code] that may be offered: none when the code is absent or its
/// exchange rate is more than [fxDropDays] days old.
double? offeredPrice(RatesSnapshot snapshot, String code) {
  if (snapshot.fxAgeOf(code) > fxDropDays) return null;
  return snapshot.priceOf(code);
}

/// The state of the converted figures for one currency.
class PriceState {
  /// Creates a state.
  const PriceState({required this.freshness, this.limited = false, this.price, this.asOf, this.currency = ''});

  /// Nothing held.
  static const PriceState none = PriceState(freshness: PriceFreshness.none);

  /// Which rule applied.
  final PriceFreshness freshness;

  /// The EPIC price rests on one market, or on two that are far apart (`epic.status == degraded`).
  final bool limited;

  /// The price of 1 EPIC in [currency]; null when there is none or it must not be shown.
  final double? price;

  /// The time the words name: the held file's time, the EPIC market's last time or the day of the
  /// currency's exchange rate, by [freshness].
  final DateTime? asOf;

  /// Lower-case code of the currency the state is for.
  final String currency;

  /// Whether a converted figure may be shown.
  bool get usable => price != null && (freshness == PriceFreshness.current || old);

  /// Whether the figures are shown with the old-price mark.
  bool get old =>
      freshness == PriceFreshness.notUpdated ||
      freshness == PriceFreshness.marketStopped ||
      freshness == PriceFreshness.rateOld;

  @override
  bool operator ==(Object other) =>
      other is PriceState &&
      other.freshness == freshness &&
      other.limited == limited &&
      other.price == price &&
      other.asOf == asOf &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(freshness, limited, price, asOf, currency);
}

/// The state of [snapshot] for [currency] (any case) at [now]. [oldAfter] is `rates.old_min`,
/// [maxAge] `rates.max_age_h`.
PriceState derivePriceState({
  required RatesSnapshot? snapshot,
  required String currency,
  required DateTime now,
  required Duration oldAfter,
  required Duration maxAge,
}) {
  final code = currency.toLowerCase();
  if (snapshot == null) return PriceState(freshness: PriceFreshness.none, currency: code);
  final utc = now.toUtc();
  final limited = snapshot.status == EpicStatus.degraded;
  PriceState state(PriceFreshness f, {double? price, DateTime? at}) =>
      PriceState(freshness: f, limited: limited, price: price, asOf: at ?? snapshot.asOf, currency: code);
  if (!utc.isBefore(snapshot.expiresAt) || utc.difference(snapshot.epicAsOf) > maxAge) {
    return state(PriceFreshness.expired);
  }
  final price = offeredPrice(snapshot, code);
  if (price == null) return state(PriceFreshness.noRate);
  if (snapshot.status == EpicStatus.stale) return state(PriceFreshness.marketStopped, price: price, at: snapshot.epicAsOf);
  if (utc.difference(snapshot.asOf) > oldAfter) return state(PriceFreshness.notUpdated, price: price);
  final age = snapshot.fxAgeOf(code);
  if (age > fxOldDays) return state(PriceFreshness.rateOld, price: price, at: fxDay(snapshot, age));
  return state(PriceFreshness.current, price: price);
}

/// The day of an exchange rate [ageDays] old: the file's `fx_date` minus the age, at midnight UTC.
/// The file's own `as_of` day when `fx_date` is not a date.
DateTime fxDay(RatesSnapshot snapshot, int ageDays) {
  final base = DateTime.tryParse(snapshot.fxDate);
  final day = base == null ? snapshot.asOf : DateTime.utc(base.year, base.month, base.day);
  return day.subtract(Duration(days: ageDays));
}

/// When the state of [snapshot] next changes by itself, at or after [now] (a limit the state
/// passes just after it, so a reading at the limit itself waits for it); null when it does not.
DateTime? nextPriceStateChange(RatesSnapshot snapshot, DateTime now, {required Duration oldAfter, required Duration maxAge}) {
  final utc = now.toUtc();
  final at = [
    snapshot.asOf.add(oldAfter),
    snapshot.expiresAt,
    snapshot.epicAsOf.add(maxAge),
  ].where((t) => !t.isBefore(utc)).toList()..sort();
  return at.isEmpty ? null : at.first;
}
