// SPDX-License-Identifier: Apache-2.0
library;

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../desktop/theme/tokens.dart' show Motion;
import '../../l10n.dart';
import '../first_payment/moment_feedback.dart' show watchPaymentStill;
import '../motion_switches.dart';
import '../theme/tokens.dart';

/// The progress of a sent payment: one cell of the ground's mesh, pointed top. While [busy] a dash
/// travels round it; else [sides] of the six are drawn, from the top, clockwise, and a new one
/// draws itself in. Under reduced motion, or with "Payment animations" off, the dash turns slowly
/// and a new side is simply there.
class KitHexagon extends ConsumerStatefulWidget {
  /// Beside a line of text: 16, or 14 in a payment row.
  const KitHexagon({super.key, this.size = 16, this.sides = 0, this.busy = false, this.color})
    : stroke = 13,
      dash = 1.5,
      turn = const Duration(milliseconds: 1100);

  /// Round the mark of the page of a sent payment: a thin line, its dash one side long.
  const KitHexagon.seal({super.key, this.busy = false})
    : size = 116,
      sides = 0,
      color = null,
      stroke = 2.2,
      dash = 1,
      turn = const Duration(milliseconds: 1400);

  final double size;

  /// 0 to 6; a part of a side when the payment needs another count of blocks than six.
  final double sides;
  final bool busy;

  /// Null for the info colour.
  final Color? color;

  /// In the shape's own units, 120 across.
  final double stroke;

  /// The length of the travelling dash, in sides, and the time of one turn.
  final double dash;
  final Duration turn;

  @override
  ConsumerState<KitHexagon> createState() => _KitHexagonState();
}

class _KitHexagonState extends ConsumerState<KitHexagon> with TickerProviderStateMixin {
  static const _stillTurn = Duration(milliseconds: 3200);
  static const _drawIn = Duration(milliseconds: 320);

  // preserve: the slow turn is this mark's own reduced motion.
  late final AnimationController _turn = AnimationController(vsync: this, animationBehavior: AnimationBehavior.preserve);
  late final AnimationController _draw = AnimationController(vsync: this, duration: _drawIn, value: 1);
  late double _from = widget.sides;
  bool _still = false;

  double get _sides => _from + (widget.sides - _from) * Motion.easeOut.transform(_draw.value);

  void _sync({required bool still}) {
    final time = still ? _stillTurn : widget.turn;
    if (widget.busy && sendHexagonMoves) {
      if (_turn.isAnimating && _turn.duration == time) return;
      _turn
        ..duration = time
        ..repeat();
    } else if (_turn.isAnimating) {
      _turn.stop();
    }
  }

  @override
  void didUpdateWidget(KitHexagon old) {
    super.didUpdateWidget(old);
    if (old.sides == widget.sides) return;
    _from += (old.sides - _from) * Motion.easeOut.transform(_draw.value);
    // A count that went back (a reorganised chain) is simply shown.
    if (_still || widget.sides < _from) {
      _from = widget.sides;
      _draw.value = 1;
    } else {
      _draw.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    _still = watchPaymentStill(context, ref);
    _sync(still: _still);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _HexagonPainter(color: t.hair2, stroke: widget.stroke)),
              AnimatedOpacity(
                opacity: widget.busy || widget.sides > 0 ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: CustomPaint(
                  painter: _HexagonPainter(
                    color: widget.color ?? t.info,
                    stroke: widget.stroke,
                    repaint: Listenable.merge([_turn, _draw]),
                    // A dash that ends stays where it is while it fades.
                    piece: () => widget.busy || widget.sides == 0 ? (_turn.value * 6, widget.dash) : (0, _sides),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// [piece] of the hexagon, as its start and its length in sides; the whole of it when null.
class _HexagonPainter extends CustomPainter {
  _HexagonPainter({required this.color, required this.stroke, this.piece, super.repaint});

  final Color color;
  final double stroke;
  final (double, double) Function()? piece;

  static const _half = 46.77;
  static final _path = Path()
    ..moveTo(60, 6)
    ..lineTo(60 + _half, 33)
    ..lineTo(60 + _half, 87)
    ..lineTo(60, 114)
    ..lineTo(60 - _half, 87)
    ..lineTo(60 - _half, 33)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas.scale(size.width / 120);
    final (start, length) = piece?.call() ?? (0.0, 6.0);
    if (length >= 6) {
      canvas.drawPath(_path, ink);
      return;
    }
    if (length <= 0) return;
    final line = _path.computeMetrics().first;
    final side = line.length / 6;
    final end = start + length;
    final drawn = line.extractPath(start * side, math.min(end, 6) * side);
    if (end > 6) drawn.extendWithPath(line.extractPath(0, (end - 6) * side), Offset.zero);
    canvas.drawPath(drawn, ink);
  }

  @override
  bool shouldRepaint(_HexagonPainter old) => old.color != color || old.stroke != stroke || piece != null;
}

/// "Sending…" with the travelling side before it, read out when it appears.
class SendingLine extends StatelessWidget {
  const SendingLine({super.key, required this.style});

  final TextStyle style;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const KitHexagon(busy: true),
        const SizedBox(width: 8),
        Flexible(child: Text(context.l10n.sendSending, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)),
      ],
    ),
  );
}
