// SPDX-License-Identifier: Apache-2.0
import 'package:epic_wallet/src/password_estimate.dart';
import 'package:epic_wallet/src/password_lists.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

const _minute = 60.0, _hour = 3600.0, _day = 86400.0, _month = 2629800.0, _year = 31557600.0;

final _en = englishStrings;

/// The English words for [seconds] of guessing.
String _words(double seconds) => crackTimeText(_en, crackTimeOf(seconds));

void main() {
  group('crackTimeText', () {
    test('under a minute', () {
      expect(_words(0), 'under a minute to crack');
      expect(_words(59.9), 'under a minute to crack');
    });

    test('minutes, rounded to one figure, rolling into hours', () {
      expect(_words(_minute), 'about 1 minute to crack');
      expect(_words(2 * _minute), 'about 2 minutes to crack');
      expect(_words(14 * _minute), 'about 10 minutes to crack');
      expect(_words(56 * _minute), 'about 1 hour to crack');
    });

    test('hours, days, months', () {
      expect(_words(_hour), 'about 1 hour to crack');
      expect(_words(5 * _hour), 'about 5 hours to crack');
      expect(_words(_day), 'about 1 day to crack');
      expect(_words(3 * _day), 'about 3 days to crack');
      expect(_words(_month), 'about 1 month to crack');
      expect(_words(4 * _month), 'about 4 months to crack');
      expect(_words(11.8 * _month), 'about 1 year to crack');
    });

    test('years up to 1,000, then more than 1,000', () {
      expect(_words(_year), 'about 1 year to crack');
      expect(_words(7 * _year), 'about 7 years to crack');
      expect(_words(300 * _year), 'about 300 years to crack');
      expect(_words(960 * _year), 'about 1,000 years to crack');
      expect(_words(999.9 * _year), 'about 1,000 years to crack');
      expect(_words(1000 * _year), 'more than 1,000 years to crack');
      expect(_words(double.infinity), 'more than 1,000 years to crack');
    });
  });

  test('characterCount: 1 character, N characters', () {
    expect(characterCount(_en, 1), '1 character');
    expect(characterCount(_en, 2), '2 characters');
    expect(characterCount(_en, 14), '14 characters');
  });

  test('parseWordLists keeps each list apart and skips unknown kinds', () {
    final lists = parseWordLists('@commonWords\nalpha\nbeta\n@names\nanna\n@wordSequences\nx\n@names\nnowak\n');
    expect(lists, hasLength(3));
    expect(lists.first.values.single, ['alpha', 'beta']);
    expect(lists.map((d) => d.keys.single.name), ['commonWords', 'names', 'names']);
  });

  test('the estimator still runs without word lists', () {
    final e = PasswordEstimator(const {});
    expect(e.crackTime('aaaaaaaa'), const CrackTime.underMinute());
    expect(e.guesses('x8F!q2Lm#9Rt'), greaterThan(1e10));
  });

  group('with the shipped word lists', () {
    late PasswordEstimator e;
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      e = await loadPasswordEstimator();
    });

    test('common passwords and words of each language are quick', () {
      for (final p in ['password', 'Password1!', 'qwertz123', 'Schmetterling', 'Kochamcie1', 'epiccash2024']) {
        expect(e.crackTime(p), const CrackTime.underMinute(), reason: p);
      }
    });

    test('long passphrases are slow', () {
      expect(e.crackTime('correct horse battery staple'), const CrackTime.overThousandYears());
      expect(e.guesses('Tr0ub4dor&3'), greaterThan(1e9));
    });
  });
  test('the hint is in the UI language: Polish plural forms', () {
    final pl = lookupAppLocalizations(const Locale('pl'));
    expect(characterCount(pl, 1), '1 znak');
    expect(characterCount(pl, 3), '3 znaki');
    expect(characterCount(pl, 10), '10 znaków');
    expect(crackTimeText(pl, const CrackTime.underMinute()), 'poniżej minuty do złamania');
    expect(crackTimeText(pl, const CrackTime.about(1, CrackUnit.minute)), 'około 1 minuty do złamania');
    expect(crackTimeText(pl, const CrackTime.about(5, CrackUnit.hour)), 'około 5 godzin do złamania');
    expect(crackTimeText(pl, const CrackTime.about(22, CrackUnit.year)), 'około 22 lat do złamania');
    expect(crackTimeText(pl, const CrackTime.overThousandYears()), 'ponad 1000 lat do złamania');
  });
}
