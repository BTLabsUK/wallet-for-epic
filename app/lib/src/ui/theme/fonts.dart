// SPDX-License-Identifier: Apache-2.0
import 'dart:io' show Platform;
import 'dart:ui' show FontFeature;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show InlineSpan, TextSpan, TextStyle;
import 'package:flutter/services.dart';

/// The phone's body face: Inter, with the frames' `cv11` (single-storey a). Every phone text style that is not a title or an amount carries it.
/// Its figures are proportional: Inter's tabular set (`tnum`) also swaps the hyphen, the space, the brackets and the punctuation for
/// forms as wide as a digit, which sets "re-check" and "epic1-Adresse" with a gap. Titles and amounts keep tabular figures in their own faces.
const String interFamily = 'Inter';
const List<FontFeature> interFeatures = [FontFeature('cv11')];

const List<FontFeature> _interTabular = [FontFeature.tabularFigures(), FontFeature('cv11')];
final RegExp _figures = RegExp(r'[0-9]+');

/// [text] as a span whose digits alone are tabular, for a body text whose number changes in place (a countdown, a percentage): the
/// words beside it hold still, and the hyphens and the punctuation keep their own widths. For `Text.rich`.
TextSpan tabularFigures(String text) {
  final spans = <InlineSpan>[];
  var at = 0;
  for (final m in _figures.allMatches(text)) {
    if (m.start > at) spans.add(TextSpan(text: text.substring(at, m.start)));
    spans.add(TextSpan(text: m.group(0), style: const TextStyle(fontFeatures: _interTabular)));
    at = m.end;
  }
  if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
  return TextSpan(children: spans);
}

/// The Chinese UI's characters (and the language names), for installs without a CJK font.
const String cjkFamily = 'NotoSansSCSubset';

/// The currency signs Inter and Thai lack (lib/src/rates/currency_signs.dart lists them).
const String currencyFamily = 'NotoSansCurrency';

/// Every bundled fallback, in order: Thai, currency signs, then Chinese. The pairing pictures
/// are SVGs (ui/sas_picture.dart) and need no font.
const List<String> bundledFallback = ['NotoSansThai', currencyFamily, cjkFamily];

/// [bundledFallback] where the phone theme needs it: never on Android, which has Thai in its own
/// fonts, and where any fallback list moved body text off Roboto on Android 11 to a font that
/// draws Polish ś, ć, ń, ź and ż as a letter with a loose accent. The real system is
/// asked, not the target platform, so tests and tours on a desktop host keep the bundled font.
List<String>? get phoneFontFallback => !kIsWeb && Platform.isAndroid ? null : bundledFallback;

/// The bundled fonts' OFL texts, the language flags' MIT text and the pairing pictures' notice, keyed by the package name the
/// licences page shows.
const Map<String, String> fontLicenceAssets = {
  'Montserrat': 'assets/fonts/OFL-Montserrat.txt',
  'JetBrains Mono': 'assets/fonts/OFL-JetBrainsMono.txt',
  'Noto Sans Thai': 'assets/fonts/OFL-NotoSansThai.txt',
  'Noto Sans SC (subset)': 'assets/fonts/OFL-NotoSansSC.txt',
  'Noto Sans currency signs (subset)': 'assets/fonts/OFL-NotoSansCurrency.txt',
  'cryptocurrency-icons': 'assets/coins/LICENSE-cryptocurrency-icons.txt',
  'Geist and Geist Mono (subset)': 'assets/fonts/OFL-Geist.txt',
  'Inter (subset)': 'assets/fonts/OFL-Inter.txt',
  'Lucide icons (subset)': 'assets/fonts/LICENSE-Lucide.txt',
  'flag-icons': 'assets/flags/LICENSE-flag-icons.txt',
  'Noto Emoji (pairing pictures)': 'assets/sas/LICENSE.txt',
  'Status icons (Bootstrap Icons, Carbon, Material Symbols)': 'assets/licenses/status-icons.txt',
};

/// The licences screens' line for the language flags: a proper name and a licence, English as
/// the licence texts themselves.
const String flagsLicenceNote = 'Language flags from flag-icons: MIT licence.';

/// The licences screens' line for the pairing pictures (assets/sas, ui/sas_picture.dart), in
/// English like [flagsLicenceNote].
const String sasPicturesLicenceNote = 'Pairing pictures from Noto Emoji: Apache 2.0 licence.';

/// Adds the bundled fonts' licences to [LicenseRegistry], as OFL 1.1 requires when the fonts
/// are redistributed, the flag-icons MIT text and the Noto Emoji notice of the pairing pictures. They appear on the licences page next to the
/// packages'.
void registerFontLicences() {
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: name, value: asset) in fontLicenceAssets.entries) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString(asset));
    }
  });
}
