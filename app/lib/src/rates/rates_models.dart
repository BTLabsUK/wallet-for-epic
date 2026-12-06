// SPDX-License-Identifier: Apache-2.0
/// Models of the signed rates API (`latest.json`, `currencies.json`, `history/<code>.json`).
///
/// The classes are plain data; `btlabs_public.dart` parses and verifies the payloads into them.
library;

import 'currency_sign.dart';

/// How far the price of EPIC can be trusted, as the server reports it.
enum EpicStatus {
  /// Two or more markets agree.
  ok,

  /// One market, or two that are far apart.
  degraded,

  /// No valid market for a while: the rates are the last good ones.
  stale,
}

/// The parsed `latest.json` payload: the price of 1 EPIC in every currency the server has.
class RatesSnapshot {
  /// Creates a snapshot.
  const RatesSnapshot({
    required this.asOf,
    required this.expiresAt,
    required this.epicUsd,
    required this.epicAsOf,
    required this.change24h,
    required this.volumeUsd24h,
    required this.markets,
    required this.status,
    required this.fxDate,
    required this.rates,
    required this.fxAgeDays,
    required this.serial,
  });

  /// When the server made the file.
  final DateTime asOf;

  /// After this the server no longer vouches for the file.
  final DateTime expiresAt;

  /// Price of 1 EPIC in US dollars.
  final double epicUsd;

  /// Time of the last good market price.
  final DateTime epicAsOf;

  /// Change over 24 hours as a fraction (-0.031 is -3.1 %); null when the server has none.
  final double? change24h;

  /// Traded volume over 24 hours in US dollars; null when the server has none.
  final double? volumeUsd24h;

  /// Number of markets behind the price.
  final int markets;

  /// Quality of the EPIC price.
  final EpicStatus status;

  /// Day of the exchange rates (`YYYY-MM-DD`).
  final String fxDate;

  /// Price of 1 EPIC per lower-case currency code. A currency without a rate is absent.
  final Map<String, double> rates;

  /// Age in days of the exchange rate of the codes whose rate is older than 3 days.
  final Map<String, int> fxAgeDays;

  /// Serial of the file (unix seconds, rises with every file).
  final int serial;

  /// Price of 1 EPIC in [code] (any case); null when the file has no rate for it.
  double? priceOf(String code) => rates[code.toLowerCase()];

  /// Age in days of the exchange rate behind [code]; 0 when it is current.
  int fxAgeOf(String code) => fxAgeDays[code.toLowerCase()] ?? 0;
}

/// What a currency is.
enum CurrencyKind {
  /// A national currency.
  fiat,

  /// A coin.
  crypto,

  /// A precious metal.
  metal,
}

/// One currency of the catalogue.
class Currency {
  /// Creates a currency.
  const Currency({
    required this.code,
    required this.kind,
    required this.digits,
    required this.symbol,
    required this.narrow,
    this.flag,
    required this.names,
    this.popular,
    this.countries = const [],
    this._mark,
  });

  final String? _mark;

  /// What an amount shows next to the figure: a sign (`$`, `zł`, `CA$`) or the upper-case code.
  /// Set by [CurrencyCatalog], which knows which signs are one currency's alone ([currencyMark]);
  /// a currency made by hand shows its code.
  String get mark => _mark ?? code.toUpperCase();

  /// This currency with [mark] set.
  Currency withMark(String mark) => Currency(
    code: code,
    kind: kind,
    digits: digits,
    symbol: symbol,
    narrow: narrow,
    flag: flag,
    names: names,
    popular: popular,
    countries: countries,
    mark: mark,
  );

  /// Lower-case code (`usd`).
  final String code;

  /// Fiat, crypto or metal.
  final CurrencyKind kind;

  /// Decimal places to show.
  final int digits;

  /// Symbol (`US$`).
  final String symbol;

  /// Short symbol (`$`).
  final String narrow;

  /// A flag-icons country code, or a coin icon id such as `crypto-btc`; null for none (the code
  /// tile).
  final String? flag;

  /// Name per language code; `en` is always there.
  final Map<String, String> names;

  /// Rank in the popular list (lower comes first); null when it is not popular.
  final int? popular;

  /// Lower-case ISO country codes that use it.
  final List<String> countries;
}

/// The catalogue of currencies: bundled, or a newer signed one from the API.
class CurrencyCatalog {
  /// Creates a catalogue of [list] (kept in the given order).
  CurrencyCatalog(List<Currency> list, {int serial = 0}) : this._(_withMarks(list), serial);

  CurrencyCatalog._(List<Currency> marked, this.serial)
    : list = List.unmodifiable(marked),
      byCode = Map.unmodifiable({for (final c in marked) c.code: c});

  /// A catalogue with nothing in it.
  static final CurrencyCatalog empty = CurrencyCatalog(const []);

  /// Every currency, in file order.
  final List<Currency> list;

  /// The currency of a lower-case code.
  final Map<String, Currency> byCode;

  /// Serial of the file it came from (0 for none).
  final int serial;

  /// Whether [code] (any case) is in the catalogue.
  bool has(String code) => byCode.containsKey(code.toLowerCase());

  /// The currency of [code] (any case), or null.
  Currency? of(String code) => byCode[code.toLowerCase()];

  /// Name of [code] in [languageCode], else in English, else the upper-case code.
  String name(String code, String languageCode) {
    final c = byCode[code.toLowerCase()];
    if (c == null) return code.toUpperCase();
    return c.names[languageCode] ?? c.names['en'] ?? code.toUpperCase();
  }

  /// Currencies whose code, name in [languageCode], English name, symbol or narrow symbol
  /// matches [query], ignoring case and accents. One flat list, the best rule first: 0 the code
  /// equals the query, 1 the code starts with it, 2 a word of a name starts with it, 3 the
  /// symbol or narrow symbol equals it, 4 a name contains it. Ties: popular ones first, then
  /// the name A to Z. An empty query gives the whole list.
  List<Currency> search(String query, String languageCode) {
    final q = foldSearchText(query.trim());
    if (q.isEmpty) return list;
    final hits = <(int, String, Currency)>[];
    for (final c in list) {
      final code = c.code;
      final local = foldSearchText(c.names[languageCode] ?? '');
      final english = foldSearchText(c.names['en'] ?? '');
      int? rank;
      if (code == q) {
        rank = 0;
      } else if (code.startsWith(q)) {
        rank = 1;
      } else if (_wordStart(local, q) || _wordStart(english, q)) {
        rank = 2;
      } else if (foldSearchText(c.symbol) == q || foldSearchText(c.narrow) == q) {
        rank = 3;
      } else if (local.contains(q) || english.contains(q)) {
        rank = 4;
      }
      if (rank != null) hits.add((rank, local.isEmpty ? english : local, c));
    }
    hits.sort((a, b) {
      if (a.$1 != b.$1) return a.$1.compareTo(b.$1);
      final pa = a.$3.popular ?? 1 << 20;
      final pb = b.$3.popular ?? 1 << 20;
      return pa != pb ? pa.compareTo(pb) : a.$2.compareTo(b.$2);
    });
    return [for (final h in hits) h.$3];
  }
}

List<Currency> _withMarks(List<Currency> list) => [for (final c in list) c.withMark(currencyMark(c, list))];

bool _wordStart(String text, String q) =>
    text.startsWith(q) || text.contains(' $q') || text.contains('-$q') || text.contains('($q');

const _foldGroups = {
  'a': 'àáâãäåāăą',
  'c': 'çćĉċč',
  'd': 'ďđ',
  'e': 'èéêëēĕėęě',
  'g': 'ĝğġģ',
  'h': 'ĥħ',
  'i': 'ìíîïĩīĭįı',
  'j': 'ĵ',
  'k': 'ķ',
  'l': 'ĺļľŀł',
  'n': 'ñńņň',
  'o': 'òóôõöøōŏő',
  'r': 'ŕŗř',
  's': 'śŝşšș',
  't': 'ţťțŧ',
  'u': 'ùúûüũūŭůűų',
  'w': 'ŵ',
  'y': 'ýÿŷ',
  'z': 'źżž',
  'ae': 'æ',
  'ss': 'ß',
  'oe': 'œ',
  'е': 'ё',
};
final Map<int, String> _fold = {
  for (final e in _foldGroups.entries)
    for (final r in e.value.runes) r: e.key,
};

/// Lower-case [s] and strip accents the catalogue's languages use, so `Złoty` finds `zloty`.
/// `ß` becomes `ss`, `æ` `ae` and `œ` `oe`; the Cyrillic `ё` becomes `е`.
String foldSearchText(String s) {
  final out = StringBuffer();
  for (final r in s.toLowerCase().runes) {
    out.write(_fold[r] ?? String.fromCharCode(r));
  }
  return out.toString();
}

/// One time range of a price history.
class HistorySeries {
  /// Creates a series.
  const HistorySeries({required this.step, required this.start, required this.values});

  /// Seconds between two points.
  final int step;

  /// Unix time of the first point.
  final int start;

  /// Price of 1 EPIC per step; null where the server has no value.
  final List<double?> values;
}

/// The parsed `history/<code>.json` payload.
class RatesHistory {
  /// Creates a history.
  const RatesHistory({required this.code, required this.asOf, required this.expiresAt, required this.serial, required this.series});

  /// Lower-case currency code.
  final String code;

  /// When the server made the file.
  final DateTime asOf;

  /// After this the file is stale.
  final DateTime expiresAt;

  /// Serial of the file.
  final int serial;

  /// Series per range: `1d`, `7d`, `30d`, `1y`, `all`.
  final Map<String, HistorySeries> series;
}
