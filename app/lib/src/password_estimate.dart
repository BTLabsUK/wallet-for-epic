// SPDX-License-Identifier: Apache-2.0
// The crack-time estimate under a new wallet password: zxcvbnm (a Dart port of zxcvbn-ts) with
// the word lists in assets/passwords. Pure Dart; computed on the device only. The password and
// its estimate are never logged, stored or sent.
//
// zxcvbnm 1.1.1's `Zxcvbnm.call` copies its Options on every call, and the copy re-ranks every
// dictionary (about 200 ms a keystroke). [PasswordEstimator] keeps one Options, so the ranking
// is built once and each call only matches. Same steps as `Zxcvbnm.async`, minus the copy. It
// imports zxcvbnm's src/, which is why the version is pinned exactly in pubspec.yaml.
// ignore_for_file: implementation_imports

import 'dart:math' as math;

import 'package:zxcvbnm/src/helper.dart';
import 'package:zxcvbnm/src/matching.dart';
import 'package:zxcvbnm/src/options.dart';
import 'package:zxcvbnm/src/scoring.dart';

import '../l10n/app_localizations.dart';

/// Guesses a second an offline attacker gets against a stolen wallet file.
///
/// LEPIC seals the seed with Argon2id v0x13, m = 64 MiB, t = 3, p = 1
/// (`KdfParams::DEFAULT`, lepic-keychain/src/vault/kdf.rs). hashcat 7.0.0 (mode 34000) runs
/// exactly those settings at about 1,700 guesses/s on one RTX 4090; the attack is bound by
/// memory bandwidth (about 0.6 GB read and written a guess against about 1 TB/s). 1e5/s is
/// about 60 such GPUs, some $20 an hour rented. If the KDF cost changes, scale this by the
/// ratio: doubling the memory or the passes halves it.
const double attackerGuessesPerSecond = 1e5;

/// Words of this app a targeted attacker tries first.
const List<String> appWords = ['epic', 'epiccash', 'epic cash', 'wallet', 'lepic', 'blacktyger'];

/// The kinds of list in the asset files, by the name after `@`.
const Map<String, Dictionary> _kinds = {
  'passwords': Dictionary.passwords,
  'diceware': Dictionary.diceware,
  'commonWords': Dictionary.commonWords,
  'names': Dictionary.names,
  'wikipedia': Dictionary.wikipedia,
};

/// Reads one word-list file (tool/password_lists.sh): a line `@<kind>` starts a list of that
/// kind, ranked by order. Unknown kinds are skipped.
Set<Dictionaries> parseWordLists(String text) {
  final out = <Dictionaries>{};
  List<String>? list;
  for (final line in text.split('\n')) {
    if (line.startsWith('@')) {
      final kind = _kinds[line.substring(1)];
      list = kind == null ? null : <String>[];
      if (kind != null) out.add({kind: list!});
    } else if (line.isNotEmpty) {
      list?.add(line);
    }
  }
  return out;
}

class PasswordEstimator {
  /// Ranks [dictionaries] and [userInputs] now (a fraction of a second for all five
  /// languages), so that each call only matches.
  PasswordEstimator(Set<Dictionaries> dictionaries, {List<String> userInputs = appWords})
    : _options = Options(
        dictionaries: {
          ...dictionaries,
          {Dictionary.userInputs: userInputs},
        },
      ) {
    _options.rankedDictionaries;
    _options.trieNodeRoot;
  }

  final Options _options;

  /// zxcvbn's estimate of the guesses needed. Only the first 256 characters count.
  double guesses(String password) {
    final used = password.length > _options.maxLength ? password.substring(0, _options.maxLength) : password;
    final matches = synchronousMatches(OmniMatcher(_options).match(used));
    return mostGuessableMatchSequence(used, matches).guesses;
  }

  /// The time for [password], e.g. about 300 years; [crackTimeText] words it.
  CrackTime crackTime(String password) => crackTimeOf(guesses(password) / attackerGuessesPerSecond);
}

/// "1 character", "14 characters", in the app's language.
String characterCount(AppLocalizations l, int n) => l.passwordCharacterCount(n);

/// The units a crack time is shown in.
enum CrackUnit { minute, hour, day, month, year }

/// A crack time as shown: under a minute ([unit] null), about [count] [unit]s, or more than
/// 1,000 years ([over]).
final class CrackTime {
  const CrackTime.underMinute() : unit = null, count = 0, over = false;
  const CrackTime.about(this.count, CrackUnit this.unit) : over = false;
  const CrackTime.overThousandYears() : unit = CrackUnit.year, count = 1000, over = true;

  final CrackUnit? unit;
  final int count;
  final bool over;

  @override
  bool operator ==(Object other) => other is CrackTime && other.unit == unit && other.count == count && other.over == over;

  @override
  int get hashCode => Object.hash(unit, count, over);

  @override
  String toString() => over ? 'CrackTime(>1000 years)' : unit == null ? 'CrackTime(<1 minute)' : 'CrackTime($count ${unit!.name})';
}

/// [t] in words: "under a minute to crack", "about 300 years to crack".
String crackTimeText(AppLocalizations l, CrackTime t) {
  if (t.over) return l.passwordCrackOverThousandYears;
  return switch (t.unit) {
    null => l.passwordCrackUnderMinute,
    CrackUnit.minute => l.passwordCrackMinutes(t.count),
    CrackUnit.hour => l.passwordCrackHours(t.count),
    CrackUnit.day => l.passwordCrackDays(t.count),
    CrackUnit.month => l.passwordCrackMonths(t.count),
    CrackUnit.year => l.passwordCrackYears(t.count),
  };
}

const double _minute = 60, _hour = 3600, _day = 86400, _month = 2629800, _year = 31557600;

/// The displayed time for [seconds] of guessing: under a minute, about N minutes, hours, days,
/// months or years (one significant figure, at most 1,000), or more than 1,000 years. Rounding
/// up to the next unit's size moves to that unit: 59.6 minutes reads "about 1 hour".
CrackTime crackTimeOf(double seconds) {
  if (seconds.isNaN || seconds < _minute) return const CrackTime.underMinute();
  if (seconds >= 1000 * _year) return const CrackTime.overThousandYears();
  const units = [(_minute, CrackUnit.minute, 60), (_hour, CrackUnit.hour, 24), (_day, CrackUnit.day, 30), (_month, CrackUnit.month, 12), (_year, CrackUnit.year, 0)];
  for (var i = 0; i < units.length; i++) {
    final (size, unit, next) = units[i];
    final nextSize = i + 1 < units.length ? units[i + 1].$1 : double.infinity;
    if (seconds >= nextSize) continue;
    final value = seconds / size;
    final n = _roughly(value);
    if (next > 0 && (n >= next || value.round() >= next)) return CrackTime.about(1, units[i + 1].$2);
    return CrackTime.about(math.min(n, 1000), unit);
  }
  return const CrackTime.overThousandYears();
}

/// One significant figure: 7, 30, 300. The estimate is no more precise than that.
int _roughly(double value) {
  if (value < 1) return 1;
  final magnitude = math.pow(10, (math.log(value) / math.ln10).floor()).toInt();
  return math.max(1, (value / magnitude).round()) * magnitude;
}
