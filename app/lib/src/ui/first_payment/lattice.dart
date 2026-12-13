// SPDX-License-Identifier: Apache-2.0
/// The Lattice: the ground's own hex mesh lights up outward from one point when a payment arrives,
/// and toward the top right when one is sent.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme/lattice.dart' show hexCellPhone;

/// How the light runs over the mesh. Times are in ms from the start, distances in px.
@immutable
class LatticeWave {
  const LatticeWave({
    required this.start,
    required this.run,
    required this.reach,
    required this.rise,
    required this.decay,
    required this.edge,
    this.rest = 0,
    this.restReach = 1,
    this.softEdge = 0,
    this.accel,
    this.inward = false,
    this.heading,
    this.core = 0,
    this.strength = 1,
    this.every = 0,
    this.count = 1,
  });

  /// The full-screen moment: lit from 100 to 1000, dark again by 1400 but for the rest glow.
  static const page = LatticeWave(
    start: 100,
    run: 900,
    reach: 540,
    rise: 60,
    decay: 340,
    edge: 0.55,
    rest: 0.32,
    restReach: 150,
    softEdge: 60,
  );

  /// The small one behind the arrival sheet of a later payment: over at 700 but for the rest glow.
  static const later = LatticeWave(
    start: 60,
    run: 400,
    reach: 260,
    rise: 50,
    decay: 190,
    edge: 0.55,
    rest: 0.32,
    restReach: 70,
  );

  /// Where a sent payment goes: toward the top right, as its arrow.
  static const _away = Offset(0.47, -0.88);

  /// "Payment sent": the beam leaves the mark from 120 to 1000 and is dark by 1400.
  static const sent = LatticeWave(
    start: 120,
    run: 580,
    reach: 520,
    rise: 60,
    decay: 240,
    edge: 0.7,
    accel: 1.8,
    heading: _away,
    core: 70,
  );

  /// Waiting for the other wallet: a quiet wave leaves the mark five times, then rests.
  static const waiting = LatticeWave(
    start: 0,
    run: 900,
    reach: 170,
    rise: 80,
    decay: 420,
    edge: 0,
    accel: 1.3,
    heading: _away,
    core: 40,
    strength: 0.42,
    every: 1600,
    count: 5,
  );

  /// The answer came: one wave runs back into the mark, over at 620.
  static const answer = LatticeWave(
    start: 0,
    run: 380,
    reach: 190,
    rise: 50,
    decay: 170,
    edge: 0.3,
    accel: 1.6,
    inward: true,
    heading: _away,
    core: 40,
    strength: 0.8,
  );

  final double start;
  final double run;
  final double reach;

  /// How long one point of the mesh takes to light up, then to fade.
  final double rise;
  final double decay;

  /// The brightness left at [reach], of the 1 at the centre.
  final double edge;

  /// The glow that stays: its brightness at the centre, and where it has fallen to 0.
  final double rest;
  final double restReach;

  /// The last stretch before [reach], where the light runs out softly, so a wide window shows no
  /// ring where the mesh ends; 0 for none.
  final double softEdge;

  /// The front starts slowly and speeds up: it is at `d` at `start + run * (d / reach)^(1 / accel)`.
  /// Null keeps the receiving curve.
  final double? accel;

  /// The far end lights first and the light runs back to the centre.
  final bool inward;

  /// A wave that runs one way, along this unit vector, in a cone around it; null runs all round.
  final Offset? heading;

  /// Inside this distance a wave with a [heading] lights all round, less with the distance.
  final double core;

  /// Scales the whole light.
  final double strength;

  /// A wave that plays [count] times, one every [every] ms; 0 plays once.
  final double every;
  final int count;

  /// The cosines where the cone has its full light, and none.
  static const _coneFull = 0.94;
  static const _coneNone = 0.669;

  /// The light at distance [d] at [ms], 0 to 1. For a wave with a [heading], [cos] is the cosine
  /// of the angle between it and the point.
  double level(double ms, double d, [double cos = 1]) {
    final accel = this.accel;
    if (accel != null) return _directed(ms, d, cos, accel);
    if (d >= reach) return 0;
    final lit = ms - (start + run * (1 - math.sqrt(1 - d / reach)));
    if (lit <= 0) return 0;
    final up = math.min(1.0, lit / rise);
    final flash = lit < rise ? up : math.pow(math.max(0.0, 1 - (lit - rise) / decay), 2).toDouble();
    final stays = math.max(0.0, 1 - d / restReach) * rest;
    final soft = softEdge == 0 ? 1.0 : math.min(1.0, (reach - d) / softEdge);
    return math.max(stays * up, flash * (1 - (1 - edge) * d / reach) * soft);
  }

  double _directed(double ms, double d, double cos, double accel) {
    if (d > reach || ms < 0) return 0;
    var now = ms;
    if (every > 0) {
      final n = now ~/ every;
      if (n >= count) return 0;
      now -= n * every;
    }
    final way = heading == null ? 1.0 : math.max(_smooth((cos - _coneNone) / (_coneFull - _coneNone)), core == 0 ? 0.0 : 1 - d / core);
    if (way <= 0) return 0;
    final x = d / reach;
    final at = math.pow(x, 1 / accel).toDouble();
    final lit = now - (start + run * (inward ? 1 - at : at));
    if (lit <= 0) return 0;
    final flash = lit < rise ? lit / rise : math.pow(math.max(0.0, 1 - (lit - rise) / decay), 2).toDouble();
    return flash * (1 - (1 - edge) * x) * way * strength;
  }

  static double _smooth(double x) {
    final c = x.clamp(0.0, 1.0);
    return c * c * (3 - 2 * c);
  }
}

/// Paints the lit mesh around [centre], on the same lines as the ground's hex (`HexPainter`) when
/// the canvas starts at the ground's corner. The mesh is two paths built once per size; a frame is
/// two draws with a radial gradient that holds the wave's light, so it costs the same however many
/// lines there are, with no blur and no layer. A wave with a heading has no such gradient: its lit
/// lines are drawn in [_shades] shades, one draw each.
class LatticePainter extends CustomPainter {
  LatticePainter({
    required this.wave,
    required this.ms,
    required this.centre,
    required this.color,
    this.strength,
    this.glow,
    this.glowLevel,
    required Listenable super.repaint,
  });

  final LatticeWave wave;

  /// The time now, in ms from the start.
  final double Function() ms;

  /// The middle of the light, in the canvas; null while it is not laid out.
  final Offset? Function(Size size) centre;
  final Color color;

  /// Scales the whole light (the fade-in under reduced motion); null is 1.
  final double Function()? strength;

  /// A soft disc under the mesh in this colour (the mark's gold pulse), as bright as [glowLevel].
  final Color? glow;
  final double Function()? glowLevel;

  static const _stops = 48;
  static const _glowRadius = 130.0;
  static const _shades = 16;
  static final List<double> _offsets = [for (var i = 0; i <= _stops; i++) i / _stops];

  @override
  void paint(Canvas canvas, Size size) {
    final at = centre(size);
    if (at == null || size.isEmpty) return;
    final gold = glow;
    final goldNow = glowLevel?.call() ?? 0;
    if (gold != null && goldNow > 0) {
      canvas.drawCircle(
        at,
        _glowRadius,
        Paint()
          ..shader = ui.Gradient.radial(
            at,
            _glowRadius,
            [for (final share in const [1.0, 0.45, 0.0]) gold.withValues(alpha: gold.a * goldNow * share)],
            const [0.35, 0.65, 1.0],
          ),
      );
    }
    final now = ms();
    final gain = 0.95 * (strength?.call() ?? 1);
    if (wave.heading case final heading?) {
      _paintHeading(canvas, _Mesh.of(size), at, heading, now, gain);
      return;
    }
    var lit = false;
    final colors = [
      for (final o in _offsets)
        () {
          final level = wave.level(now, o * wave.reach) * gain;
          if (level > 0) lit = true;
          return color.withValues(alpha: color.a * level);
        }(),
    ];
    if (!lit) return;
    final mesh = _Mesh.of(size);
    final shader = ui.Gradient.radial(at, wave.reach, colors, _offsets);
    canvas.drawPath(
      mesh.lines,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..shader = shader,
    );
    canvas.drawPath(mesh.nodes, Paint()..shader = shader);
  }

  void _paintHeading(Canvas canvas, _Mesh mesh, Offset at, Offset heading, double now, double gain) {
    void draw(Float32List points, {required int step, required ui.PointMode mode, required double width}) {
      final shades = List.generate(_shades, (_) => <double>[]);
      for (var i = 0; i < points.length; i += step) {
        // A line is as bright as its middle.
        final dx = (step == 4 ? (points[i] + points[i + 2]) / 2 : points[i]) - at.dx;
        final dy = (step == 4 ? (points[i + 1] + points[i + 3]) / 2 : points[i + 1]) - at.dy;
        if (dx.abs() > wave.reach || dy.abs() > wave.reach) continue;
        final d = math.sqrt(dx * dx + dy * dy);
        final cos = d == 0 ? 1.0 : (dx * heading.dx + dy * heading.dy) / d;
        final level = wave.level(now, d, cos) * gain;
        if (level < 0.012) continue;
        shades[math.min(_shades - 1, (level * _shades).floor())].addAll(points.getRange(i, i + step));
      }
      for (var s = 0; s < _shades; s++) {
        if (shades[s].isEmpty) continue;
        canvas.drawRawPoints(
          mode,
          Float32List.fromList(shades[s]),
          Paint()
            ..color = color.withValues(alpha: color.a * (s + 0.5) / _shades)
            ..strokeWidth = width
            ..strokeCap = mode == ui.PointMode.points ? StrokeCap.square : StrokeCap.butt,
        );
      }
    }

    draw(mesh.edges, step: 4, mode: ui.PointMode.lines, width: 1.4);
    draw(mesh.corners, step: 2, mode: ui.PointMode.points, width: 2.5);
  }

  @override
  bool shouldRepaint(LatticePainter old) =>
      old.color != color || old.glow != glow || old.wave != wave;

  @override
  bool? hitTest(Offset position) => false;
}

/// The hex mesh for one canvas size, with the geometry of the ground's `HexPainter`.
class _Mesh {
  _Mesh._(this.size) {
    const r = hexCellPhone;
    final hw = math.sqrt(3) * r;
    const vs = 1.5 * r;
    final rows = (size.height / vs).ceil() + 1;
    final columns = (size.width / hw).ceil() + 1;
    for (var j = -1; j <= rows; j++) {
      for (var i = -1; i <= columns; i++) {
        final x = i * hw + (j.isOdd ? hw / 2 : 0);
        final cy = j * vs;
        final cx = x.roundToDouble();
        final left = (x - hw / 2).roundToDouble();
        final right = (x + hw / 2).roundToDouble();
        lines
          ..moveTo(left, cy - r / 2)
          ..lineTo(cx, cy - r)
          ..lineTo(right, cy - r / 2)
          ..lineTo(right, cy + r / 2);
        _edges
          ..addAll([left, cy - r / 2, cx, cy - r])
          ..addAll([cx, cy - r, right, cy - r / 2])
          ..addAll([right, cy - r / 2, right, cy + r / 2]);
        _corners.addAll([cx, cy - r, right, cy - r / 2]);
        nodes
          ..addRect(Rect.fromCenter(center: Offset(cx, cy - r), width: 2.5, height: 2.5))
          ..addRect(Rect.fromCenter(center: Offset(right, cy - r / 2), width: 2.5, height: 2.5));
      }
    }
  }

  /// The mesh last used: one moment plays at a time.
  static _Mesh? _last;
  static _Mesh of(Size size) {
    final last = _last;
    return last != null && last.size == size ? last : _last = _Mesh._(size);
  }

  final Size size;
  final Path lines = Path();
  final Path nodes = Path();

  /// The same lines and nodes as points: x1, y1, x2, y2 for each line; x, y for each node.
  final List<double> _edges = [];
  final List<double> _corners = [];
  late final Float32List edges = Float32List.fromList(_edges);
  late final Float32List corners = Float32List.fromList(_corners);
}
