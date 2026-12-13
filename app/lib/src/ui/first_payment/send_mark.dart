// SPDX-License-Identifier: Apache-2.0
/// The mark of a sent payment: the brand tile with its arrow, inside the hexagon, and the waves of
/// the mesh that leave it while the other wallet is awaited.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../kit/kit_hexagon.dart';
import '../kit/kit_icons.dart';
import '../motion_switches.dart';
import '../theme/brand.dart' show EpicMark;
import '../theme/tokens.dart';
import 'lattice.dart';
import 'moment_feedback.dart';

/// The round arrow badge of a sent payment, at the corner of the brand tile. [arrow] moves the
/// arrow inside it.
class SentBadge extends StatelessWidget {
  const SentBadge({super.key, required this.size, this.arrow});

  final double size;
  final Widget Function(Widget arrow)? arrow;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final icon = Icon(KitIcons.send, size: size * 0.6, color: t.txSent);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: t.bg,
          shape: BoxShape.circle,
          border: Border.all(color: t.hair2, strokeAlign: BorderSide.strokeAlignOutside),
        ),
        child: arrow?.call(icon) ?? icon,
      ),
    );
  }
}

/// The head of a sent payment's page, 116 square. One side of the hexagon travels while the wallet
/// posts the payment ([posting]).
class SendMark extends StatelessWidget {
  const SendMark({super.key, this.posting = false});

  final bool posting;

  static const double size = 116;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final dark = Theme.of(context).brightness == Brightness.dark;
    const tile = 56.0;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            KitHexagon.seal(busy: posting),
            Container(
              width: tile,
              height: tile,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: t.surfaceHi,
                border: Border.all(color: t.hair2),
                borderRadius: BorderRadius.circular(tile * 0.27),
                boxShadow: [BoxShadow(color: t.accent.withValues(alpha: dark ? 0.16 : 0.10), blurRadius: 30)],
              ),
              child: EpicMark(size: tile * 0.54 / EpicMark.aspect),
            ),
            const Positioned(right: 20, bottom: 20, child: SentBadge(size: 24)),
          ],
        ),
      ),
    );
  }
}

/// What the mesh round the mark of a sent payment shows.
enum SendWave {
  /// Nothing.
  idle,

  /// The other wallet is awaited: a quiet wave leaves the mark five times, then rests.
  waiting,

  /// Its answer is here: coming from [waiting], one wave runs back into the mark.
  answered,
}

/// [child] with the mesh's waves behind it, around [mark]. It starts at the screen's top left, so
/// the waves lie on the ground's own hex. Nothing moves until [active], under reduced motion, or
/// with "Payment animations" off.
class SendWaves extends ConsumerStatefulWidget {
  const SendWaves({super.key, required this.wave, required this.mark, required this.child, this.active = true});

  final SendWave wave;

  /// On the [SendMark] inside [child].
  final GlobalKey mark;

  /// False while something covers the page.
  final bool active;
  final Widget child;

  @override
  ConsumerState<SendWaves> createState() => _SendWavesState();
}

class _SendWavesState extends ConsumerState<SendWaves> with SingleTickerProviderStateMixin {
  static const _waiting = Duration(milliseconds: 8000);
  static const _answer = Duration(milliseconds: 620);

  late final AnimationController _run = AnimationController(vsync: this);
  final _canvas = GlobalKey();
  LatticeWave _shown = LatticeWave.waiting;

  /// The last state a wave was played or passed over for.
  SendWave _at = SendWave.idle;

  void _sync({required bool still}) {
    final wave = widget.wave;
    if (still || !sendHexagonMoves) {
      _at = wave;
      if (_run.value > 0) _run.value = 0;
      return;
    }
    if (!widget.active || wave == _at) return;
    final before = _at;
    _at = wave;
    if (wave == SendWave.waiting) {
      _play(LatticeWave.waiting, _waiting);
    } else if (wave == SendWave.answered && before == SendWave.waiting) {
      _play(LatticeWave.answer, _answer);
    } else {
      _run.value = 0;
    }
  }

  void _play(LatticeWave wave, Duration time) {
    _shown = wave;
    _run
      ..duration = time
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  Offset? _centre(Size _) {
    final mark = widget.mark.currentContext?.findRenderObject();
    final canvas = _canvas.currentContext?.findRenderObject();
    if (mark is! RenderBox || canvas is! RenderBox || !mark.hasSize) return null;
    return mark.localToGlobal(mark.size.center(Offset.zero), ancestor: canvas);
  }

  @override
  Widget build(BuildContext context) {
    _sync(still: watchPaymentStill(context, ref));
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              key: _canvas,
              painter: LatticePainter(
                wave: _shown,
                // Nothing is lit before the start and after the end.
                ms: () => _run.isAnimating ? _run.value * _run.duration!.inMilliseconds : -1,
                centre: _centre,
                color: context.tokens.text,
                repaint: _run,
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}
