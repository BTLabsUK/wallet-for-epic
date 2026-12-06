// SPDX-License-Identifier: Apache-2.0
// The price of 1 EPIC at a payment's time for the History CSV: which series answers and the
// decimal text it is written as.
import 'package:epic_wallet/src/history/tx_rates.dart';
import 'package:epic_wallet/src/rates/rates_models.dart';
import 'package:flutter_test/flutter_test.dart';

RatesHistory _file(Map<String, HistorySeries> series) => RatesHistory(
  code: 'eur',
  asOf: DateTime.utc(2026, 12, 3),
  expiresAt: DateTime.utc(2026, 12, 4),
  serial: 1,
  series: series,
);

void main() {
  group('seriesPriceAt', () {
    const s = HistorySeries(step: 300, start: 1000200, values: [1.0, null, 3.0]);

    test('a time takes the point of the bucket it falls in', () {
      expect(seriesPriceAt(s, 1000200), 1.0);
      expect(seriesPriceAt(s, 1000499), 1.0);
      expect(seriesPriceAt(s, 1000800), 3.0);
      expect(seriesPriceAt(s, 1001099), 3.0);
    });

    test('a gap, a time before the start or after the end has no price', () {
      expect(seriesPriceAt(s, 1000500), isNull);
      expect(seriesPriceAt(s, 1000199), isNull);
      expect(seriesPriceAt(s, 1001100), isNull);
      expect(seriesPriceAt(null, 1000200), isNull);
    });

    test('a zero, negative or broken value or step is no price', () {
      expect(seriesPriceAt(const HistorySeries(step: 300, start: 0, values: [0.0]), 10), isNull);
      expect(seriesPriceAt(const HistorySeries(step: 300, start: 0, values: [-1.0]), 10), isNull);
      expect(seriesPriceAt(const HistorySeries(step: 300, start: 0, values: [double.nan]), 10), isNull);
      expect(seriesPriceAt(const HistorySeries(step: 0, start: 0, values: [1.0]), 0), isNull);
    });
  });

  group('priceAt', () {
    const t = 86400 * 20000 + 50;
    HistorySeries one(double v) => HistorySeries(step: 86400, start: 86400 * 20000, values: [v]);

    test('the finest series that has the time answers: 1d, 7d, 30d, daily all, then 1y', () {
      final full = _file({'1d': one(1), '7d': one(7), '30d': one(30), '1y': one(365), 'all': one(999)});
      final daily = _file({'all': one(2)});
      expect(priceAt(t, history: full, daily: daily), 1);
      expect(priceAt(t, history: _file({'7d': one(7), '30d': one(30), '1y': one(365)}), daily: daily), 7);
      expect(priceAt(t, history: _file({'30d': one(30), '1y': one(365)}), daily: daily), 30);
      expect(priceAt(t, history: _file({'1y': one(365)}), daily: daily), 2);
      expect(priceAt(t, history: _file({'1y': one(365)})), 365);
      expect(priceAt(t, daily: daily), 2);
    });

    test('a gap in a finer series falls through to the next', () {
      const gap = HistorySeries(step: 86400, start: 86400 * 20000, values: [null]);
      expect(priceAt(t, history: _file({'1d': gap, '1y': one(365)}), daily: _file({'all': one(2)})), 2);
    });

    test("never the history's all series, and nothing at all is null", () {
      expect(priceAt(t, history: _file({'all': one(999)})), isNull);
      expect(priceAt(t, history: _file({'all': one(999)}), daily: _file({'1y': one(5)})), isNull);
      expect(priceAt(t), isNull);
      expect(const TxRates(currency: 'eur').at(t), isNull);
      expect(TxRates(currency: 'eur', daily: _file({'all': one(2)})).at(t), 2);
    });
  });

  test('plainDecimal never writes an exponent', () {
    expect(plainDecimal(0.0000180968), '0.0000180968');
    expect(plainDecimal(1.80968e-5), '0.0000180968');
    expect(plainDecimal(1e-7), '0.0000001');
    expect(plainDecimal(-2.5e-6), '-0.0000025');
    expect(plainDecimal(0.0123), '0.0123');
    expect(plainDecimal(3.0), '3.0');
    expect(plainDecimal(1234.5), '1234.5');
    expect(plainDecimal(1e21), '1000000000000000000000.0');
    expect(plainDecimal(1.5e22), '15000000000000000000000.0');
  });
}
