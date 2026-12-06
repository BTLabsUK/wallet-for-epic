// SPDX-License-Identifier: Apache-2.0
import 'dart:io';

import 'package:epic_wallet/src/btlabs_public.dart';
import 'package:epic_wallet/src/rates/rates_models.dart';
import 'package:flutter_test/flutter_test.dart';

CurrencyCatalog _bundled() => parseBundledCurrencies(File('assets/currencies/currencies.json').readAsStringSync())!;

void main() {
  final catalog = _bundled();

  test('the bundled file has the 14 currencies of the first release, in six languages', () {
    expect(catalog.list.map((c) => c.code), ['usd', 'eur', 'gbp', 'btc', 'jpy', 'cny', 'cad', 'aud', 'chf', 'inr', 'brl', 'krw', 'pln', 'try']);
    for (final c in catalog.list) {
      expect(c.names.keys, containsAll(['en', 'de', 'pl', 'ru', 'th', 'zh']), reason: c.code);
    }
  });

  group('search', () {
    test('by code, in any case', () {
      expect(catalog.search('pln', 'en').first.code, 'pln');
      expect(catalog.search('PLN', 'en').first.code, 'pln');
      expect(catalog.search(' eur ', 'en').first.code, 'eur');
    });

    test('by Polish name, with or without the accents', () {
      expect(catalog.search('złoty', 'pl').map((c) => c.code), contains('pln'));
      expect(catalog.search('zloty', 'pl').map((c) => c.code), contains('pln'));
      expect(catalog.search('dolar', 'pl').map((c) => c.code), contains('usd'));
    });

    test('by Russian name', () {
      expect(catalog.search('рубль', 'ru'), isEmpty, reason: 'the ruble is not in the first 14');
      expect(catalog.search('евро', 'ru').map((c) => c.code), ['eur']);
      expect(catalog.search('юань', 'ru').map((c) => c.code), contains('cny'));
    });

    test('by Chinese name', () {
      expect(catalog.search('美元', 'zh').map((c) => c.code), contains('usd'));
      expect(catalog.search('欧元', 'zh').map((c) => c.code), contains('eur'));
    });

    test('a name in another language than the one asked for still finds the English one', () {
      expect(catalog.search('euro', 'pl').map((c) => c.code), contains('eur'));
      expect(catalog.search('swiss', 'zh').map((c) => c.code), contains('chf'));
    });

    test('by symbol or narrow symbol', () {
      expect(catalog.search('€', 'en').map((c) => c.code), ['eur']);
      expect(catalog.search('₩', 'en').map((c) => c.code), ['krw']);
      expect(catalog.search('zł', 'pl').map((c) => c.code), contains('pln'));
      expect(catalog.search(r'$', 'en').first.code, 'usd', reason: 'the most popular dollar first');
    });

    test('no match gives an empty list; an empty query gives the whole list', () {
      expect(catalog.search('qqqq', 'en'), isEmpty);
      expect(catalog.search('', 'en'), hasLength(14));
    });
  });

  group('names', () {
    test('the name in the language asked for', () {
      expect(catalog.name('pln', 'pl'), isNot(catalog.name('pln', 'en')));
      expect(catalog.name('eur', 'de'), isNotEmpty);
    });

    test('a language the file does not have falls back to English', () {
      expect(catalog.name('eur', 'fr'), catalog.name('eur', 'en'));
    });

    test('a code the catalogue does not have is shown in capitals', () {
      expect(catalog.name('zzz', 'en'), 'ZZZ');
      expect(catalog.has('zzz'), isFalse);
      expect(catalog.has('USD'), isTrue);
    });
  });
}
