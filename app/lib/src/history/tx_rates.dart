// SPDX-License-Identifier: Apache-2.0
/// The price of 1 EPIC at the time of each payment, for the History CSV's rate columns
/// (`rate_currency`, `rate_at_tx_time`, `value_at_tx_time`). Rules only: the files come from
/// `RatesClient.history` and `RatesClient.daily`, fetched once per export.
library;

import '../rates/rates_models.dart';

/// The price in [series] of the bucket [unix] falls in: the bucket is `unix - unix % step`, its
/// point `(bucket - start) / step`. Null when the time is outside the series, the point is a gap,
/// or the value is not a price above zero.
double? seriesPriceAt(HistorySeries? series, int unix) {
  if (series == null || series.step <= 0) return null;
  final bucket = unix - unix % series.step;
  if (bucket < series.start) return null;
  final i = (bucket - series.start) ~/ series.step;
  if (i >= series.values.length) return null;
  final v = series.values[i];
  return v != null && v.isFinite && v > 0 ? v : null;
}

/// The price of 1 EPIC at [unix] from the finest series that has it: [history]'s `1d`, `7d`,
/// `30d`, then [daily]'s `all`, then [history]'s `1y`. Never [history]'s `all` (a point a week).
/// Null when none has it: no guess, no later price.
double? priceAt(int unix, {RatesHistory? history, RatesHistory? daily}) {
  for (final s in [
    history?.series['1d'],
    history?.series['7d'],
    history?.series['30d'],
    daily?.series['all'],
    history?.series['1y'],
  ]) {
    final v = seriesPriceAt(s, unix);
    if (v != null) return v;
  }
  return null;
}

/// The past prices of one currency for an export.
class TxRates {
  const TxRates({required this.currency, this.history, this.daily});

  /// Lower-case currency code.
  final String currency;

  /// `history/<code>.json`; null when it could not be had.
  final RatesHistory? history;

  /// `daily/<code>.json`; null when it could not be had.
  final RatesHistory? daily;

  /// See [priceAt].
  double? at(int unix) => priceAt(unix, history: history, daily: daily);
}

final RegExp _exponent = RegExp(r'^(-?)(\d+)(?:\.(\d+))?e([+-]?\d+)$');

/// [value] as a plain decimal up to its last significant digit, never in exponent notation:
/// `0.0000180968`, not `1.80968e-5`. Ungrouped, `.` decimals, at least one decimal.
String plainDecimal(double value) {
  final text = value.toString();
  final m = _exponent.firstMatch(text);
  if (m == null) return text;
  final whole = m[2]!;
  final fraction = m[3] ?? '';
  final digits = '$whole$fraction';
  final point = whole.length + int.parse(m[4]!);
  final String body;
  if (point <= 0) {
    body = '0.${'0' * -point}$digits';
  } else if (point >= digits.length) {
    body = '$digits${'0' * (point - digits.length)}.0';
  } else {
    body = '${digits.substring(0, point)}.${digits.substring(point)}';
  }
  return '${m[1]}$body';
}
