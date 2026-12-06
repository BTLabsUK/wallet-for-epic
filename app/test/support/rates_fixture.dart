// SPDX-License-Identifier: Apache-2.0
// Test helper: signed rates API files (`latest.json`, `currencies.json`, `history/<code>.json`),
// signed with the committed TEST keys of test/fixtures/rates. Never trusted by a release build.
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:epic_wallet/src/btlabs_public.dart';

import 'btlabs_sign.dart';

/// The test keyring: rank 1 (signs) and rank 2 (revokes).
final Keyring testRatesKeyring = Keyring.parse(File('test/fixtures/rates/keyring.json').readAsStringSync());

/// Test key A (rank 1): seed 32 x 0x61.
Future<SimpleKeyPair> testRatesKeyA() => testKeyFromSeed(List<int>.filled(32, 0x61));

/// Test key B (rank 2): seed 32 x 0x62.
Future<SimpleKeyPair> testRatesKeyB() => testKeyFromSeed(List<int>.filled(32, 0x62));

/// A key that is in no keyring.
Future<SimpleKeyPair> testRatesStrangerKey() => testKeyFromSeed(List<int>.filled(32, 0x6f));

/// The payload of a `latest.json`: valid by default, as of 2026-12-03 09:10, valid two days.
Map<String, Object?> testRatesPayload({
  int serial = 1796288400,
  String asOf = '2026-12-03T09:10:00Z',
  String expiresAt = '2026-12-05T09:10:00Z',
  double usd = 0.9782,
  String status = 'ok',
  Map<String, Object?>? rates,
  Map<String, Object?>? fxAgeDays,
  double? change24h = -0.031,
}) => {
  'schema': 1,
  'serial': serial,
  'as_of': asOf,
  'expires_at': expiresAt,
  'epic': {
    'usd': usd,
    'as_of': asOf,
    'change_24h': change24h,
    'volume_usd_24h': 15320.5,
    'markets': 4,
    'status': status,
  },
  'fx_date': '2026-12-02',
  'rates': rates ?? {'usd': usd, 'eur': 0.9044, 'jpy': 146.5, 'pln': 3.91, 'btc': 0.00001748},
  'fx_age_days': fxAgeDays ?? {'pln': 9},
};

/// A payload of `currencies.json`.
Map<String, Object?> testCurrenciesPayload({int serial = 1796280000, String expiresAt = '2027-12-03T00:00:00Z'}) => {
  'schema': 1,
  'serial': serial,
  'expires_at': expiresAt,
  'currencies': [
    {
      'code': 'usd', 'kind': 'fiat', 'digits': 2, 'symbol': 'US\$', 'narrow': '\$', 'flag': 'us',
      'names': {'en': 'US dollar', 'de': 'US-Dollar', 'pl': 'dolar amerykański', 'ru': 'доллар США', 'th': 'ดอลลาร์สหรัฐ', 'zh': '美元'},
      'popular': 1, 'countries': ['us'],
    },
    {
      'code': 'xyz', 'kind': 'fiat', 'digits': 2, 'symbol': 'XYZ', 'narrow': 'X', 'flag': 'xx',
      'names': {'en': 'Test unit'},
    },
  ],
};

/// A payload of `history/eur.json`.
Map<String, Object?> testHistoryPayload({String code = 'eur', int serial = 1796288400}) => {
  'schema': 1,
  'serial': serial,
  'expires_at': '2026-12-10T09:10:00Z',
  'code': code,
  'as_of': '2026-12-03T09:10:00Z',
  'series': {
    '1d': {'step': 300, 'start': 1796202000, 'v': [0.91, 0.912, null]},
    '7d': {'step': 3600, 'start': 1795683600, 'v': <Object?>[]},
  },
};

/// [payload] (JSON-encoded, or the bytes as given) signed into an envelope by test key A unless
/// [keys] names others.
Future<String> signedRates(
  Object payload, {
  List<SimpleKeyPair>? keys,
  String payloadType = ratesType,
}) async {
  final bytes = payload is List<int> ? payload : utf8.encode(jsonEncode(payload));
  return signBtlabsEnvelope(bytes, keys ?? [await testRatesKeyA()], payloadType: payloadType);
}
