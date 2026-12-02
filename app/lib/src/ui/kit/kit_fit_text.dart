// SPDX-License-Identifier: Apache-2.0
library;

import 'package:material_ui/material_ui.dart';

import '../theme/epic1_mark.dart' show Epic1Text;

/// A title or label that follows the system text size as far as its room allows. At an enlarged
/// text size it takes the largest size, from the enlarged one down to the drawn one, at which
/// the text fits in [maxLines] lines (and [maxHeight], where the place has a fixed height) with
/// no word broken in the middle. At the plain text size, and for a text that fits, nothing
/// changes. A text that does not fit even at the drawn size is cut with an ellipsis.
class KitFitText extends StatelessWidget {
  const KitFitText(this.text, {super.key, required this.style, this.maxLines, this.maxHeight, this.textAlign, this.marks = false});

  final String text;

  /// The drawn style; its `fontSize` is the smallest size used.
  final TextStyle style;

  /// The most lines the text takes; null for as many as it needs.
  final int? maxLines;

  /// The height the text has, where its place does not grow (a header bar).
  final double? maxHeight;
  final TextAlign? textAlign;

  /// Whether the name epic1 is drawn as its wordmark ([Epic1Text]).
  final bool marks;

  /// Words of the scripts written with spaces between words. A text in another script (Chinese,
  /// Thai) breaks between any two characters, so it has no word to keep whole.
  static final RegExp _spacedWord = RegExp(r'[\p{Script=Latin}\p{Script=Cyrillic}\p{Script=Greek}\p{N}\p{M}]{2,}', unicode: true);

  /// Whether [text] at [size] fits [width]: its lines, its height and each word on one line.
  static bool _fits(String text, TextStyle style, double size, double width, int? maxLines, double? maxHeight, TextDirection direction) {
    final at = _at(style, size);
    final painter = TextPainter(text: TextSpan(text: text, style: at), textDirection: direction, textScaler: TextScaler.noScaling)..layout(maxWidth: width);
    var ok = (maxLines == null || painter.computeLineMetrics().length <= maxLines) && (maxHeight == null || painter.height <= maxHeight);
    if (ok) {
      for (final word in _spacedWord.allMatches(text)) {
        painter
          ..text = TextSpan(text: word.group(0), style: at)
          ..layout();
        if (painter.width > width) {
          ok = false;
          break;
        }
      }
    }
    painter.dispose();
    return ok;
  }

  /// [style] at [size], its letter spacing kept in proportion.
  static TextStyle _at(TextStyle style, double size) {
    final drawn = style.fontSize!;
    final spacing = style.letterSpacing;
    return style.copyWith(fontSize: size, letterSpacing: spacing == null ? null : spacing * size / drawn);
  }

  /// The size [text] takes in [width]: between the drawn size and the one [scaler] asks for.
  static double sizeFor(String text, TextStyle style, TextScaler scaler, double width, {int? maxLines, double? maxHeight, TextDirection direction = TextDirection.ltr}) {
    final drawn = style.fontSize!;
    final asked = scaler.scale(drawn);
    if (asked <= drawn || !width.isFinite) return asked;
    if (_fits(text, style, asked, width, maxLines, maxHeight, direction)) return asked;
    // Half-pixel steps are finer than the eye; seven halvings cover any text size setting.
    var low = drawn;
    var high = asked;
    for (var i = 0; i < 7 && high - low > 0.5; i++) {
      final mid = (low + high) / 2;
      if (_fits(text, style, mid, width, maxLines, maxHeight, direction)) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return low;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scaler = MediaQuery.textScalerOf(context);
      final drawn = style.fontSize!;
      final size = sizeFor(text, style, scaler, box.maxWidth, maxLines: maxLines, maxHeight: maxHeight, direction: Directionality.of(context));
      // At the drawn size a fixed height may hold fewer lines than [maxLines].
      var lines = maxLines;
      if (maxHeight != null && lines != null) {
        final line = size * (style.height ?? 1.2);
        lines = (maxHeight! / line).floor().clamp(1, lines);
      }
      final at = size == drawn ? style : _at(style, size);
      final overflow = lines == null ? null : TextOverflow.ellipsis;
      return MediaQuery.withNoTextScaling(
        child: marks
            ? Epic1Text(text, style: at, maxLines: lines, overflow: overflow, textAlign: textAlign)
            : Text(text, style: at, maxLines: lines, overflow: overflow, textAlign: textAlign),
      );
    },
  );
}
