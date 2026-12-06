// SPDX-License-Identifier: Apache-2.0
/// Writes an amount or a price in a currency, one way on the phone and the desktop: `$1,234.50`,
/// `¥146,500`, `1,943.79 zł`, `0.00001748 BTC`. `fiatText` (price.dart) is the same for an
/// amount of EPIC at a price.
library;

import 'dart:math' as math;

import '../text_join.dart' show noBreakSpace;
import 'currency_sign.dart';
import 'rates_models.dart';

/// An amount or a price in a currency, written one way on phone and desktop: the currency's own
/// sign before the figure (`$531.12`, `CA$741.30`) or its code after a no-break space
/// (`468.57 CHF`, `1,943.79 zł`), decimals from the catalogue (JPY 0, KWD 3, BTC 8). The figure is
/// plain (`,` between thousands, `.` decimal); callers pass it through `localDigits`.
abstract final class MoneyFormat {
  /// [value] with [digits] decimals and `,` between thousands; a `-` for a negative value that
  /// does not round to zero.
  static String figure(double value, int digits) {
    final places = digits.clamp(0, 12);
    final fixed = value.abs().toStringAsFixed(places);
    final dot = fixed.indexOf('.');
    final whole = dot < 0 ? fixed : fixed.substring(0, dot);
    final grouped = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(',');
      grouped.write(whole[i]);
    }
    final isZero = !fixed.contains(RegExp(r'[1-9]'));
    final sign = value < 0 && !isZero ? '-' : '';
    return '$sign$grouped${dot < 0 ? '' : fixed.substring(dot)}';
  }

  /// [text] (a figure) with the mark of [c]: before it when the mark holds a currency sign, else
  /// after it behind a no-break space. A leading `-` stays in front of a sign.
  static String withMark(Currency c, String text) {
    final mark = c.mark;
    if (!markHasSign(mark)) return '$text$noBreakSpace$mark';
    return text.startsWith('-') ? '-$mark${text.substring(1)}' : '$mark$text';
  }

  /// An amount of [value] in [c], with the currency's decimals. A non-zero amount that rounds to
  /// zero shows the smallest step: `< $0.01`, `< ¥1`, `< 0.00000001 BTC`. With [short], a value
  /// from 1,000 drops its decimals, cut off and not rounded (`$8,819,999`).
  static String amount(Currency c, double value, {bool short = false}) {
    final digits = c.digits;
    if (short && digits > 0 && value.abs() >= 1000) {
      return withMark(c, figure(value.truncateToDouble(), 0));
    }
    final step = math.pow(10, -digits).toDouble();
    if (value != 0 && value.abs() < step / 2) {
      return '<$noBreakSpace${withMark(c, figure(step, digits))}';
    }
    return withMark(c, figure(value, digits));
  }

  /// How many decimals the price of 1 EPIC shows: four significant digits, never fewer than the
  /// currency's own, at most 8.
  static int unitDigits(Currency c, double price) {
    if (price <= 0 || !price.isFinite) return c.digits.clamp(0, 8);
    var exp = (math.log(price) / math.ln10).floor();
    if (math.pow(10, exp + 1) <= price) exp++;
    if (math.pow(10, exp) > price) exp--;
    return math.max(c.digits, 4 - exp - 1).clamp(0, 8);
  }

  /// The price of 1 EPIC in [c] with its mark: `$0.9782`, `3.580 zł`.
  static String unitPrice(Currency c, double price) => withMark(c, number(c, price));

  /// The price of 1 EPIC in [c] without a mark (the picker's price column).
  static String number(Currency c, double price) => figure(price, unitDigits(c, price));
}
