// SPDX-License-Identifier: Apache-2.0
library;

import 'package:material_ui/material_ui.dart';

/// The favourite star, outlined or filled, drawn from Lucide's star (24-unit box, 2-unit
/// stroke, round joins). The icon font holds the outline only, so both looks are painted here
/// and match each other.
class KitStar extends StatelessWidget {
  const KitStar({super.key, required this.filled, required this.color, this.size = 20});

  final bool filled;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _StarPainter(filled: filled, color: color)),
  );
}

class _StarPainter extends CustomPainter {
  const _StarPainter({required this.filled, required this.color});

  final bool filled;
  final Color color;

  // The tips and the inner corners of Lucide's star, clockwise from the top.
  static const List<Offset> _points = [
    Offset(12, 2.3),
    Offset(15.3, 7.9),
    Offset(21.9, 9.3),
    Offset(17.7, 14.1),
    Offset(18.2, 20.9),
    Offset(12, 18.3),
    Offset(5.8, 20.9),
    Offset(6.3, 14.1),
    Offset(2.1, 9.3),
    Offset(8.7, 7.9),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.shortestSide / 24;
    final path = Path()..addPolygon([for (final p in _points) p * k], true);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * k
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    if (filled) canvas.drawPath(path, Paint()..color = color..isAntiAlias = true);
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.filled != filled || old.color != color;
}
