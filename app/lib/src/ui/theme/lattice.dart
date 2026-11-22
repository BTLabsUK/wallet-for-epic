// SPDX-License-Identifier: Apache-2.0
/// The BT Labs lattice: the pointy-top hex lattice of the BT Labs website's hero (lines and nodes,
/// brightest at the centre, fading to the edges), drawn still in the app's text colour at low
/// strength. A quiet graphic for the empty room under a short Recent activity list, on the
/// phone's Home and the desktop's Overview. Decorative: no text, no focus, no semantics.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../recent_activity.dart';

/// Below this much room the lattice draws nothing.
const double latticeMinHeight = 90;

/// The gap between the list above and the top of the lattice.
const double latticeInset = 8;

/// The cell size (hex circumradius) on the phone; the desktop's is [latticeCellDesktop].
const double latticeCellPhone = 24;
const double latticeCellDesktop = 30;

/// How strongly the lattice shows under a short list of [rows] payments: full on an empty
/// list, 75 % at one row, 40 % at three, off from [recentActivityCount] on (where the list
/// is full and "View all" shows). Null rows (still loading): off.
double latticeStrength(int? rows) {
  if (rows == null || showViewAll(rows)) return 0;
  // The approved steps (0, 1 and 3 rows, off at the full list), straight lines between them.
  const knots = <(int, double)>[(0, 1), (1, .75), (3, .4), (recentActivityCount, 0)];
  if (rows <= 0) return 1;
  for (var i = 1; i < knots.length; i++) {
    final (r1, s1) = knots[i];
    if (rows <= r1) {
      final (r0, s0) = knots[i - 1];
      return s0 + (s1 - s0) * (rows - r0) / (r1 - r0);
    }
  }
  return 0;
}

/// The lattice, filling the space it is given. [color] is the text colour of the theme
/// (`context.tokens.text`, `context.dc.text`); [strength] scales it (see [latticeStrength]).
/// [vignette] fades it out towards an ellipse touching the four sides (the desktop's wide
/// area). [gain] scales the lines' and nodes' own alpha: 1 is the dark theme's whisper; a
/// light page, where the same alpha reads as a smudge, draws it at 3 in a warm colour so it
/// reads as the lattice it is.
class BrandLattice extends StatelessWidget {
  const BrandLattice({
    super.key,
    required this.color,
    required this.strength,
    this.cell = latticeCellPhone,
    this.vignette = false,
    this.gain = 1,
  });

  final Color color;
  final double strength;
  final double cell;
  final bool vignette;
  final double gain;

  @override
  Widget build(BuildContext context) => strength <= 0
      // Off: nothing drawn, nothing kept.
      ? const SizedBox()
      : ExcludeSemantics(
    child: IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: LatticePainter(color: color, strength: strength, cell: cell, vignette: vignette, gain: gain),
        ),
      ),
    ),
  );
}

/// Paints [BrandLattice]; once per size, colour and strength.
class LatticePainter extends CustomPainter {
  const LatticePainter({
    required this.color,
    required this.strength,
    required this.cell,
    this.vignette = false,
    this.gain = 1,
  });

  final Color color;
  final double strength;
  final double cell;
  final bool vignette;
  final double gain;

  // The "Faint" strength: lines and nodes, a base plus a share of the vignette's weight.
  static const _line0 = .012, _line1 = .055, _node0 = .03, _node1 = .14;

  /// Whether a lattice of [size] draws anything at all.
  bool shows(Size size) => strength > 0 && size.width > 0 && size.height >= latticeMinHeight;

  @override
  void paint(Canvas canvas, Size size) {
    if (!shows(size)) return;
    final area = Offset.zero & size;
    canvas
      ..save()
      ..clipRect(area)
      ..saveLayer(area, Paint()..color = color.withValues(alpha: strength.clamp(0, 1)))
      ..translate(0, latticeInset);
    final w = size.width, h = size.height - latticeInset;
    _lattice(canvas, w, h);
    if (vignette) {
      // An ellipse touching the four sides: opaque to half way, gone at its edge.
      final unit = Rect.fromLTRB(-1, -1, 1, 1);
      canvas
        ..save()
        ..translate(w / 2, h / 2)
        ..scale(w / 2, h / 2)
        ..drawRect(
          unit,
          Paint()
            ..blendMode = BlendMode.dstIn
            ..shader = RadialGradient(
              colors: [color, color.withValues(alpha: 0)],
              stops: const [.5, 1],
            ).createShader(unit),
        )
        ..restore();
    }
    canvas
      ..restore()
      ..restore();
  }

  void _lattice(Canvas canvas, double w, double h) {
    final r = cell;
    final hw = math.sqrt(3) * r, vs = 1.5 * r, cx0 = w / 2, cy0 = h * .45;
    // Vertices shared by neighbouring hexes are one node, each edge drawn once.
    final ids = <int, int>{};
    final xs = <double>[], ys = <double>[];
    final seen = <int>{};
    final from = <int>[], to = <int>[];
    int node(double x, double y) {
      final k = ((x * 4).round() + 100000) * 200000 + (y * 4).round() + 100000;
      return ids.putIfAbsent(k, () {
        xs.add(x);
        ys.add(y);
        return xs.length - 1;
      });
    }

    final jFrom = -(cy0 / vs).ceil() - 1, jTo = ((h - cy0) / vs).ceil() + 1;
    final iFrom = -(cx0 / hw).ceil() - 1, iTo = ((w - cx0) / hw).ceil() + 1;
    for (var j = jFrom; j <= jTo; j++) {
      for (var i = iFrom; i <= iTo; i++) {
        final cx = cx0 + i * hw + (j.isOdd ? hw / 2 : 0), cy = cy0 + j * vs;
        final v = [
          for (var k = 0; k < 6; k++)
            node(cx + r * math.cos((60 * k - 90) * math.pi / 180), cy + r * math.sin((60 * k - 90) * math.pi / 180)),
        ];
        for (var k = 0; k < 6; k++) {
          final p = v[k], q = v[(k + 1) % 6];
          if (seen.add(p < q ? p * 1000000 + q : q * 1000000 + p)) {
            from.add(p);
            to.add(q);
          }
        }
      }
    }

    // Brightest in the middle of the free space, gone at the sides and near the list above.
    double weight(double x, double y) {
      final dx = (x - w / 2) / (w * .6), dy = (y - cy0) / (h * .62);
      var v = 1 - math.sqrt(dx * dx + dy * dy);
      v = v < 0 ? 0 : v * v * (3 - 2 * v);
      return v * (y / 36).clamp(0, 1);
    }

    final nk = [for (var i = 0; i < xs.length; i++) weight(xs[i], ys[i])];

    // Lines in ten bands of weight, one path and one alpha each.
    final bands = List.generate(10, (_) => Path());
    for (var e = 0; e < from.length; e++) {
      final p = from[e], q = to[e];
      final band = math.min(9, ((nk[p] + nk[q]) / 2 * 10).floor());
      bands[band]
        ..moveTo(xs[p], ys[p])
        ..lineTo(xs[q], ys[q]);
    }
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var k = 0; k < bands.length; k++) {
      final wk = (k + .5) / 10;
      if (wk < .05) continue;
      canvas.drawPath(bands[k], line..color = color.withValues(alpha: (color.a * gain * (_line0 + _line1 * wk)).clamp(0, 1)));
    }

    // A 2 px node on each vertex.
    final dot = Paint();
    for (var i = 0; i < xs.length; i++) {
      if (nk[i] < .03) continue;
      canvas.drawRect(
        Rect.fromLTWH(xs[i] - 1, ys[i] - 1, 2, 2),
        dot..color = color.withValues(alpha: (color.a * gain * (_node0 + _node1 * nk[i])).clamp(0, 1)),
      );
    }
  }

  @override
  bool shouldRepaint(LatticePainter old) =>
      old.color != color || old.strength != strength || old.cell != cell || old.vignette != vignette || old.gain != gain;
}

/// Where the first-run mesh is strongest on the phone (right of the middle, in the upper
/// third) and how far it reaches, as shares of the width and the height.
const Alignment meshFocusPhone = Alignment(.4, -.4);
const Size meshReachPhone = Size(.95, .46);

/// The same on the desktop: behind the right column of the Welcome screen.
const Alignment meshFocusDesktop = Alignment(.42, -.04);
const Size meshReachDesktop = Size(.36, .6);

/// The mesh's line alpha at its strongest, for the dark and the light theme. Faint by
/// design: the lines blend into the ground and are gone well before the edges.
double meshAlpha({required bool dark}) => dark ? .08 : .075;

/// The first-run mesh: the lattice's hexes as plain lines of one weight with a small node on
/// each corner, strongest at [focus] and fading out in a long soft falloff that ends [reach]
/// (shares of the width and the height) away from it. The ground of Welcome and of the steps
/// that follow it (PIN, phrase, restore), on the phone and the desktop. [color] carries the
/// alpha of the strongest point. Painted on the canvas it is given: no background of its own.
void paintHexMesh(
  Canvas canvas,
  Size size, {
  required Color color,
  required double cell,
  required Alignment focus,
  required Size reach,
}) {
  if (size.isEmpty || color.a <= 0) return;
  final area = Offset.zero & size;
  final r = cell, hw = math.sqrt(3) * r, vs = 1.5 * r;
  final c = focus.alongSize(size);
  final rx = reach.width * size.width, ry = reach.height * size.height;
  if (rx <= 0 || ry <= 0) return;
  // Only the hexes the falloff can reach.
  final box = Rect.fromLTRB(c.dx - rx, c.dy - ry, c.dx + rx, c.dy + ry).intersect(area);
  if (box.isEmpty) return;
  final lines = Path();
  final nodes = Path();
  // Each hex draws its upper left, upper right and right edge, and the nodes at its top and
  // upper right corner: every edge and every corner of the lattice once.
  final jFrom = (box.top / vs).floor() - 1, jTo = (box.bottom / vs).ceil() + 1;
  final iFrom = (box.left / hw).floor() - 1, iTo = (box.right / hw).ceil() + 1;
  for (var j = jFrom; j <= jTo; j++) {
    for (var i = iFrom; i <= iTo; i++) {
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
  final solid = color.withValues(alpha: 1);
  canvas
    ..save()
    ..clipRect(box)
    ..saveLayer(box, Paint()..color = color)
    ..drawPath(
      lines,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = solid.withValues(alpha: .62),
    )
    ..drawPath(nodes, Paint()..color = solid)
    // The falloff: an ellipse around the focus, full in the middle, a long tail to nothing.
    ..translate(c.dx, c.dy)
    ..scale(rx, ry)
    ..drawRect(
      Rect.fromLTRB(-2, -2, 2, 2),
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          const [Color(0xFF000000), Color(0xB3000000), Color(0x47000000), Color(0x00000000)],
          const [0, .3, .62, 1],
        ),
    )
    ..restore()
    ..restore();
}

/// Paints [paintHexMesh] over the space it is given.
class HexMeshPainter extends CustomPainter {
  const HexMeshPainter({required this.color, required this.cell, required this.focus, required this.reach});

  final Color color;
  final double cell;
  final Alignment focus;
  final Size reach;

  @override
  void paint(Canvas canvas, Size size) => paintHexMesh(canvas, size, color: color, cell: cell, focus: focus, reach: reach);

  @override
  bool shouldRepaint(HexMeshPainter old) => old.color != color || old.cell != cell || old.focus != focus || old.reach != reach;
}
