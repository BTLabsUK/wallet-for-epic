// SPDX-License-Identifier: Apache-2.0
import 'package:epic_wallet/src/amount.dart';
import 'package:epic_wallet/src/price.dart' show fiatText;
import 'package:epic_wallet/src/rates/currency_sign.dart';
import 'package:epic_wallet/src/rates/money_format.dart';
import 'package:epic_wallet/src/rates/rates_models.dart';
import 'package:flutter_test/flutter_test.dart';

BigInt _epic(int n) => BigInt.from(n) * atomicPerEpic;

Currency _c(String code, {int digits = 2, String symbol = '', String narrow = '', CurrencyKind kind = CurrencyKind.fiat}) =>
    Currency(code: code, kind: kind, digits: digits, symbol: symbol.isEmpty ? code.toUpperCase() : symbol, narrow: narrow.isEmpty ? code.toUpperCase() : narrow, flag: code, names: {'en': code});

/// A small catalogue with the shapes the mark rule tells apart.
final CurrencyCatalog _catalog = CurrencyCatalog([
  _c('usd', symbol: r'$', narrow: r'$'),
  _c('cad', symbol: r'CA$', narrow: r'$'),
  _c('aud', symbol: r'A$', narrow: r'$'),
  _c('eur', symbol: '€', narrow: '€'),
  _c('gbp', symbol: '£', narrow: '£'),
  _c('jpy', digits: 0, symbol: '¥', narrow: '¥'),
  _c('cny', symbol: 'CN¥', narrow: '¥'),
  _c('krw', digits: 0, symbol: '₩', narrow: '₩'),
  _c('pln', symbol: 'PLN', narrow: 'zł'),
  _c('chf'),
  _c('kwd', digits: 3),
  _c('zar', symbol: 'ZAR', narrow: 'R'),
  _c('btc', digits: 8, kind: CurrencyKind.crypto),
  _c('xau', kind: CurrencyKind.metal),
  _c('xyz', symbol: '\u{1F4B1}', narrow: '\u{1F4B1}'),
]);

Currency _of(String code) => _catalog.of(code)!;

void main() {
  group('the mark of a currency', () {
    test('a sign that is one currency\'s alone is shown', () {
      expect(_of('usd').mark, r'$');
      expect(_of('eur').mark, '€');
      expect(_of('gbp').mark, '£');
      expect(_of('krw').mark, '₩');
      expect(_of('pln').mark, 'zł');
    });

    test('a shared narrow sign gives way to the symbol', () {
      expect(_of('cad').mark, r'CA$');
      expect(_of('aud').mark, r'A$');
      expect(_of('cny').mark, 'CN¥');
      expect(_of('jpy').mark, '¥', reason: 'JPY\'s ¥ is shared with CNY\'s narrow sign, so its symbol wins; same sign');
    });

    test('one ASCII letter, no sign and no symbol give the code', () {
      expect(_of('zar').mark, 'ZAR');
      expect(_of('chf').mark, 'CHF');
      expect(_of('kwd').mark, 'KWD');
    });

    test('crypto and metals show the code', () {
      expect(_of('btc').mark, 'BTC');
      expect(_of('xau').mark, 'XAU');
    });

    test('a sign no bundled font draws gives the code', () {
      expect(_of('xyz').mark, 'XYZ');
      expect(isDrawableMark('€'), isTrue);
      expect(isDrawableMark('₿'), isTrue);
      expect(isDrawableMark('฿'), isTrue);
      expect(isDrawableMark('zł'), isTrue);
      expect(isDrawableMark('\u{1F4B1}'), isFalse);
    });
  });

  group('amount', () {
    test('a sign goes before the figure, no space', () {
      expect(MoneyFormat.amount(_of('usd'), 531.12), r'$531.12');
      expect(MoneyFormat.amount(_of('cad'), 741.3), r'CA$741.30');
      expect(MoneyFormat.amount(_of('jpy'), 79456.4), '¥79,456');
      expect(MoneyFormat.amount(_of('krw'), 741200), '₩741,200');
    });

    test('a mark without a sign goes after the figure behind a no-break space', () {
      expect(MoneyFormat.amount(_of('pln'), 1943.79), '1,943.79 zł');
      expect(MoneyFormat.amount(_of('chf'), 468.57), '468.57 CHF');
      expect(MoneyFormat.amount(_of('kwd'), 162.996), '162.996 KWD');
      expect(MoneyFormat.amount(_of('btc'), 0.00949091), '0.00949091 BTC');
    });

    test('a non-zero amount that rounds to zero shows the smallest step', () {
      expect(MoneyFormat.amount(_of('usd'), 0.004), '< \$0.01');
      expect(MoneyFormat.amount(_of('jpy'), 0.3), '< ¥1');
      expect(MoneyFormat.amount(_of('btc'), 0.000000004), '< 0.00000001 BTC');
      expect(MoneyFormat.amount(_of('usd'), 0), r'$0.00');
    });

    test('a negative amount keeps its minus in front of the sign', () {
      expect(MoneyFormat.amount(_of('usd'), -12.5), r'-$12.50');
      expect(MoneyFormat.amount(_of('chf'), -12.5), '-12.50 CHF');
    });

    test('short drops the decimals from 1,000, cut off', () {
      expect(MoneyFormat.amount(_of('usd'), 999.99, short: true), r'$999.99');
      expect(MoneyFormat.amount(_of('usd'), 1000.99, short: true), r'$1,000');
      expect(MoneyFormat.amount(_of('usd'), 8819999.99, short: true), r'$8,819,999');
      expect(MoneyFormat.amount(_of('chf'), 2001.98, short: true), '2,001\u00a0CHF');
    });
  });

  group('price of 1 EPIC', () {
    test('four significant digits, never fewer decimals than the currency', () {
      expect(MoneyFormat.unitPrice(_of('usd'), 0.9782), r'$0.9782');
      expect(MoneyFormat.unitPrice(_of('jpy'), 146.3), '¥146.3');
      expect(MoneyFormat.unitPrice(_of('krw'), 1365.0), '₩1,365');
      expect(MoneyFormat.unitPrice(_of('pln'), 3.58), '3.580 zł');
      expect(MoneyFormat.unitPrice(_of('btc'), 0.00001748), '0.00001748 BTC');
      expect(MoneyFormat.unitPrice(_of('kwd'), 0.3002), '0.3002 KWD');
      expect(MoneyFormat.unitPrice(_of('chf'), 0.863), '0.8630 CHF');
    });

    test('the number alone has no mark', () {
      expect(MoneyFormat.number(_of('pln'), 3.58), '3.580');
    });

    test('a price of zero or beyond reach keeps the currency\'s decimals', () {
      expect(MoneyFormat.unitDigits(_of('usd'), 0), 2);
      expect(MoneyFormat.unitDigits(_of('usd'), double.nan), 2);
      expect(MoneyFormat.unitDigits(_of('usd'), 1e-12), 8);
    });
  });

  group('fiatText', () {
    test('an amount of EPIC at a price, in the currency', () {
      expect(fiatText(_epic(3000), 0.41, _of('usd')), r'$1,230.00');
      expect(fiatText(_epic(1), 0.00000512, _of('btc')), '0.00000512 BTC');
      expect(fiatText(_epic(1000), 146.5, _of('jpy')), '¥146,500');
      expect(fiatText(_epic(10), 1.2345, _of('kwd')), '12.345 KWD');
    });
  });
}
