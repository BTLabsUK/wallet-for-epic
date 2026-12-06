// SPDX-License-Identifier: Apache-2.0
/// The mark a currency shows next to an amount (`$`, `zł`, `CHF`) and where it goes.
library;

import 'rates_models.dart';

/// Whether every character of [s] is drawn by a bundled font: Inter (Basic Latin, Latin-1,
/// Latin Extended-A, Cyrillic), Noto Sans Thai (฿) or the currency-sign font
/// (`assets/fonts/NotoSansCurrency.ttf`, `tool/fonts_subset.py currency`: U+20A0 to U+20BF and
/// ɱ Ξ ֏ ؋ ৳ ៛ and the narrow no-break space). A mark with another character shows the code
/// instead, so a missing-glyph box never ships.
bool isDrawableMark(String s) {
  for (final r in s.runes) {
    final ok =
        (r >= 0x20 && r <= 0x7E) ||
        (r >= 0xA0 && r <= 0x17F) ||
        (r >= 0x400 && r <= 0x45F) ||
        (r >= 0x20A0 && r <= 0x20BF) ||
        _extraSigns.contains(r);
    if (!ok) return false;
  }
  return s.isNotEmpty;
}

const Set<int> _extraSigns = {0x271, 0x39E, 0x58F, 0x60B, 0x9F3, 0x17DB, 0xE3F, 0x202F};

final RegExp _currencySign = RegExp(r'\p{Sc}', unicode: true);
final RegExp _oneAsciiLetter = RegExp(r'^[A-Za-z]$');

/// Whether [mark] holds a currency sign (Unicode category Sc): such a mark goes before the number
/// with no space, any other after it.
bool markHasSign(String mark) => _currencySign.hasMatch(mark);

/// The mark of [c] among [all] (the whole catalogue):
/// a crypto or a metal shows its code; a fiat currency shows its narrow sign when it differs from the
/// code, no other currency has it as its narrow sign or symbol and it is not one ASCII letter
/// (`$` is USD's alone, so every other dollar keeps its prefix, `CA$`); else its symbol when that
/// differs from the code; else the code. A sign no bundled font draws gives the code.
String currencyMark(Currency c, Iterable<Currency> all) {
  final code = c.code.toUpperCase();
  if (c.kind != CurrencyKind.fiat) return code;
  int count(String s) => all.where((x) => x.narrow == s || x.symbol == s).length;
  final narrow = c.narrow;
  if (narrow.isNotEmpty && narrow.toUpperCase() != code && count(narrow) == 1 && !_oneAsciiLetter.hasMatch(narrow)) {
    return isDrawableMark(narrow) ? narrow : code;
  }
  final symbol = c.symbol;
  if (symbol.isNotEmpty && symbol.toUpperCase() != code) return isDrawableMark(symbol) ? symbol : code;
  return code;
}
