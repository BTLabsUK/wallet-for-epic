// SPDX-License-Identifier: Apache-2.0
/// The hex: the app's one background motif. The pointy-top hex lattice of the BT Labs website's
/// hero as plain lines of one weight with a small node on each corner, drawn still and faint
/// behind every view, on the phone and the desktop, in dark and in light. Decorative: no text,
/// no focus, no semantics.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// The cell size (hex circumradius) on the phone and on the desktop.
const double hexCellPhone = 24;
const double hexCellDesktop = 30;

/// The hex's alpha where it is strongest, for the dark and the light theme. The lines draw at
/// 62 % of it and the nodes at 110 %: faint by design, a texture and never a picture.
double hexAlpha({required bool dark}) => dark ? .085 : .1;

/// How the hex fades over the space it fills.
enum HexFade {
  /// The phone's ground: full at the top, 72 % at 30 % of the height, half from 60 % down.
  down,

  /// The desktop's ground: full at the top centre, 75 % half way out, half from 62 % of the
  /// width on.
  out,

  /// A panel's field: full at its top left corner, gone 90 % of its longer side away.
  corner,
}

/// Paints the hex over the space it is given, on no background of its own. [color] carries
/// the alpha of the strongest point ([hexAlpha]).
class HexPainter extends CustomPainter {
  const HexPainter({required this.color, required this.cell, required this.fade});

  final Color color;
  final double cell;
  final HexFade fade;

  /// The fade as the paint's own shader: [color] at [gain] times its alpha, scaled by the
  /// fade. No layer and no mask to composite.
  ui.Shader _shade(Size size, double gain) {
    Color at(double share) => color.withValues(alpha: (color.a * gain * share).clamp(0, 1));
    return switch (fade) {
      HexFade.down => ui.Gradient.linear(Offset.zero, Offset(0, size.height), [at(1), at(.72), at(.5)], const [0, .3, .6]),
      HexFade.out => ui.Gradient.radial(Offset(size.width / 2, 40), size.width * .62, [at(1), at(.75), at(.5)], const [0, .5, 1]),
      HexFade.corner => ui.Gradient.radial(Offset.zero, size.longestSide * .9, [at(1), at(0)]),
    };
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || color.a <= 0 || cell <= 0) return;
    final r = cell, hw = math.sqrt(3) * r, vs = 1.5 * r;
    final lines = Path();
    final nodes = Path();
    // Each hex draws its upper left, upper right and right edge, and the nodes at its top and
    // upper right corner: every edge and every corner of the lattice once.
    final jTo = (size.height / vs).ceil() + 1, iTo = (size.width / hw).ceil() + 1;
    for (var j = -1; j <= jTo; j++) {
      for (var i = -1; i <= iTo; i++) {
        // Corners on whole pixels: an upright edge then lies between two pixel columns and draws
        // as soft as the slanted ones (at a random offset some would be crisp, some not).
        final x = i * hw + (j.isOdd ? hw / 2 : 0), cy = j * vs;
        final cx = x.roundToDouble(), left = (x - hw / 2).roundToDouble(), right = (x + hw / 2).roundToDouble();
        lines
          ..moveTo(left, cy - r / 2)
          ..lineTo(cx, cy - r)
          ..lineTo(right, cy - r / 2)
          ..lineTo(right, cy + r / 2);
        nodes
          ..addRect(Rect.fromLTWH(cx - 1, cy - r - 1, 2, 2))
          ..addRect(Rect.fromLTWH(right - 1, cy - r / 2 - 1, 2, 2));
      }
    }
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawPath(
        lines,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..shader = _shade(size, .62),
      )
      ..drawPath(nodes, Paint()..shader = _shade(size, 1.1))
      ..restore();
  }

  @override
  bool shouldRepaint(HexPainter old) => old.color != color || old.cell != cell || old.fade != fade;
}

/// [child] over the hex. The hex has a layer of its own and so has [child]: it is recorded
/// once for a size and a colour, and neither a light that moves under it nor a page that
/// scrolls over it draws it again.
class HexGround extends StatelessWidget {
  const HexGround({super.key, required this.color, required this.cell, required this.fade, required this.child});

  final Color color;
  final double cell;
  final HexFade fade;
  final Widget child;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: HexPainter(color: color, cell: cell, fade: fade),
      child: RepaintBoundary(child: child),
    ),
  );
}
