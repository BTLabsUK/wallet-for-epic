// SPDX-License-Identifier: Apache-2.0
/// Help › Example: savings and spending: the picture of the two devices. The computer holds
/// Savings and Spending, the phone Spending only, and a dashed line joins the two Spendings.
/// Shared by the phone and the desktop, in the colours [SyncHelpStyle.of] reads from the theme.
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'sync_help.dart' show SyncHelpStyle;

/// The drawing, for tests.
const Key linkExampleDrawingKey = ValueKey('linkExampleDrawing');

class LinkExampleDiagram extends StatelessWidget {
  const LinkExampleDiagram({super.key, this.maxWidth = 520});

  /// The picture never grows past this; it sits at the start of the line.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    // Desktop screens may run without the delegate (their `context.l10n` falls back the same way).
    final l = Localizations.of<AppLocalizations>(context, AppLocalizations) ?? englishStrings;
    final s = SyncHelpStyle.of(context);
    final gold = s.accent;
    final link = s.u(s.desk ? 64 : 40);
    Widget head(IconData icon, String name) => Row(
      children: [
        Icon(icon, size: s.u(16), color: s.dim),
        SizedBox(width: s.u(6)),
        Flexible(child: Text(name, style: s.label.copyWith(fontSize: s.u(13)), maxLines: 1, overflow: TextOverflow.ellipsis)),
      ],
    );
    Widget wallet(String? name, String line, {bool on = false}) {
      final body = Padding(
        padding: EdgeInsets.symmetric(horizontal: s.u(s.desk ? 10 : 8), vertical: s.u(8)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (name != null) Text(name, style: s.body.copyWith(fontSize: s.u(14), fontWeight: FontWeight.w600, color: s.text, height: 1.3)),
            Text(line, style: s.small.copyWith(fontSize: s.u(s.desk ? 12.5 : 12), color: s.dim, height: 1.3)),
          ],
        ),
      );
      final radius = BorderRadius.circular(s.u(10));
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: s.u(s.desk ? 62 : 52)),
        child: name == null
            ? CustomPaint(painter: _Dashed(color: s.lineStrong, radius: s.u(10)), child: Align(alignment: Alignment.centerLeft, child: body))
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: on ? s.accentSoft : s.surfaceHi,
                  border: Border.all(color: on ? gold : s.lineStrong),
                  borderRadius: radius,
                ),
                child: Align(alignment: Alignment.centerLeft, child: body),
              ),
      );
    }

    Widget row(Widget left, Widget middle, Widget right) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Expanded(child: left), SizedBox(width: link, child: middle), Expanded(child: right)],
      ),
    );

    final computer = l.devicesExampleDesktop;
    final phone = l.devicesExamplePhone;
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: s.u(maxWidth)),
        child: Semantics(
          key: linkExampleDrawingKey,
          image: true,
          label: l.devicesExampleDrawing,
          child: ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(color: s.surface, border: Border.all(color: s.lineStrong), borderRadius: BorderRadius.circular(s.u(16))),
              child: Padding(
                padding: EdgeInsets.all(s.u(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    row(head(Icons.monitor_outlined, computer), const SizedBox.shrink(), head(Icons.smartphone_outlined, phone)),
                    SizedBox(height: s.u(10)),
                    row(wallet(l.devicesExampleSavings, l.devicesExampleNotLinked), const SizedBox.shrink(), wallet(null, l.devicesExampleNotHere)),
                    SizedBox(height: s.u(8)),
                    row(
                      wallet(l.devicesExampleSpending, l.devicesLinkedTo(phone), on: true),
                      // The link: a dashed gold line at the cards' middle, its word over it.
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // A long word shrinks to the gap rather than cover the cards.
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(l.devicesExampleLinked, maxLines: 1, style: s.label.copyWith(fontSize: s.u(11.5), color: gold, height: 1.3)),
                          ),
                          SizedBox(height: s.u(4)),
                          CustomPaint(size: Size(link, 2), painter: _DashedLine(gold)),
                          // Balances the word, so the line sits at the cards' middle.
                          SizedBox(height: s.u(4) + s.u(11.5) * 1.3),
                        ],
                      ),
                      wallet(l.devicesExampleSpending, l.devicesLinkedTo(computer), on: true),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The empty place: a dashed rounded edge, no fill.
class _Dashed extends CustomPainter {
  const _Dashed({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(0.5), Radius.circular(radius)));
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 7) {
        canvas.drawPath(m.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashed old) => old.color != color || old.radius != radius;
}

/// The link between the two Spendings: a 2 px dashed line across the gap.
class _DashedLine extends CustomPainter {
  const _DashedLine(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, y), Offset((x + 4).clamp(0, size.width), y), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLine old) => old.color != color;
}
