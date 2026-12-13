// SPDX-License-Identifier: Apache-2.0
/// The "Payment sent" moment, full screen, after every send.
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../amount.dart' show epicFor, epicUnit;
import '../../desktop/theme/tokens.dart' show Motion;
import '../../l10n.dart';
import '../../scan/scan_router.dart' show cleanUntrustedText;
import '../common.dart' show serverOnOwnLine;
import '../kit/kit_brand_tile.dart';
import '../kit/kit_ground.dart';
import '../kit/kit_tokens.dart';
import '../pay_arrival.dart' show HoldsArrivals;
import '../theme/tokens.dart';
import 'lattice.dart';
import 'moment_feedback.dart';
import 'send_mark.dart';

/// Shows "Payment sent" over the page of [context] and returns once it has left: by itself after
/// 1600 ms, or sooner on a tap. Shown only where the user sees it: with the app in front and
/// [context]'s page on top.
Future<void> showPaymentSent(BuildContext context, {required BigInt amount, String? name}) async {
  final front = WidgetsBinding.instance.lifecycleState;
  if (front != null && front != AppLifecycleState.resumed) return;
  if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
  await Navigator.of(context, rootNavigator: true).push<void>(
    PageRouteBuilder<void>(
      // The page fades by itself, over the one under it.
      opaque: false,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (_, _, _) => SentMomentPage(amount: amount, name: name),
    ),
  );
}

/// The full-screen "Payment sent" page. The mark pulses and its arrow leaves and comes back, a beam
/// of the ground's mesh runs toward the top right, the amount lands; from 1400 ms the page fades
/// out. [sentFeedbackProvider] is called once, at 200 ms. Under reduced motion the final state
/// fades in and the feedback comes at the start.
///
/// [name] can come from outside: it is shown as plain text, without control or direction marks.
class SentMomentPage extends ConsumerStatefulWidget {
  const SentMomentPage({super.key, required this.amount, this.name});

  final BigInt amount;
  final String? name;

  @override
  ConsumerState<SentMomentPage> createState() => _SentMomentPageState();
}

class _SentMomentPageState extends ConsumerState<SentMomentPage>
    with SingleTickerProviderStateMixin, HoldsArrivals<SentMomentPage> {
  static const _total = 1600.0;
  static const _feedbackAt = 200.0;

  /// The curve the amount lands with, and the one of the arrow.
  static const _land = Cubic(0.2, 0.8, 0.2, 1);
  static const _glide = Cubic(0.4, 0, 0.2, 1);

  // preserve: the page stays 1600 ms with animations off too.
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
    animationBehavior: AnimationBehavior.preserve,
  )
    ..addListener(_tick)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _leave();
    });
  final _scroll = ScrollController();
  final _canvas = GlobalKey();
  final _mark = GlobalKey();

  bool _started = false;
  bool _still = false;
  bool _felt = false;
  bool _left = false;

  double get _ms => _run.value * _total;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _still = paymentStill(context, ref);
    _run.forward();
    if (_still) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _feel();
      });
    }
  }

  void _tick() {
    if (!_still && _ms >= _feedbackAt) _feel();
  }

  void _feel() {
    if (_felt) return;
    _felt = true;
    ref.read(sentFeedbackProvider)();
  }

  void _leave() {
    if (_left || !mounted) return;
    _left = true;
    final route = ModalRoute.of(context);
    if (route == null) return;
    // Something can have opened over it.
    route.isCurrent ? Navigator.of(context).pop() : Navigator.of(context).removeRoute(route);
  }

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    final ends = {LogicalKeyboardKey.escape, LogicalKeyboardKey.enter, LogicalKeyboardKey.numpadEnter, LogicalKeyboardKey.space};
    if (!ends.contains(event.logicalKey)) return KeyEventResult.ignored;
    if (event is KeyDownEvent) _leave();
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _run.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// How far the stretch [from]..[to] (ms) has run, 0 to 1; the end of it in the still version.
  double _part(double from, double to, [Curve curve = Motion.easeOut]) =>
      _still ? 1 : curve.transform(((_ms - from) / (to - from)).clamp(0.0, 1.0));

  double get _page {
    final shown = (_ms / (_still ? 200 : 140)).clamp(0.0, 1.0);
    return shown * (1 - Motion.easeOut.transform(((_ms - 1400) / 200).clamp(0.0, 1.0)));
  }

  double get _pulse => _still ? 1 : _ms < 120 ? 0.95 + 0.10 * _part(0, 120) : 1.05 - 0.05 * _part(120, 240);

  /// The arrow leaves to the top right and comes back in from the bottom left.
  Widget _arrow(Widget icon) => AnimatedBuilder(
    animation: _run,
    child: icon,
    builder: (context, child) {
      final out = _part(0, 115, _glide), back = _part(125, 240, _glide);
      final gone = _still || _ms >= 120;
      return Transform.translate(
        offset: gone ? const Offset(-9, 9) * (1 - back) : const Offset(9, -9) * out,
        child: Opacity(opacity: gone ? back : 1 - out, child: child),
      );
    },
  );

  /// The amount lands from the bottom left, a touch past its place, then settles.
  Widget _landing(Widget figure) => AnimatedBuilder(
    animation: _run,
    child: figure,
    builder: (context, child) {
      final up = _part(200, 300, _land), settle = _part(300, 440, _land);
      return Transform.translate(
        offset: Offset(-8 + 9 * up - settle, 12 - 13 * up + settle),
        child: Transform.scale(
          scale: 0.94 + 0.08 * up - 0.02 * settle,
          child: Opacity(opacity: up, child: child),
        ),
      );
    },
  );

  Offset? _centre(Size _) {
    final mark = _mark.currentContext?.findRenderObject();
    final canvas = _canvas.currentContext?.findRenderObject();
    if (mark is! RenderBox || canvas is! RenderBox || !mark.hasSize) return null;
    return mark.localToGlobal(mark.size.center(Offset.zero), ancestor: canvas);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final name = cleanUntrustedText(widget.name ?? '');
    final amount = epicFor(l, widget.amount, unit: false);
    final line = name == null ? epicUnit : l.paymentAmountTo(epicUnit, name);
    // The beam runs behind the words.
    final clear = [for (final blur in const [2.0, 10.0, 22.0]) Shadow(color: t.bg, blurRadius: blur)];

    final words = Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 40, bottom: 16),
          child: Text(
            l.paymentSent,
            textAlign: TextAlign.center,
            style: KitType.doneTitle.copyWith(color: t.text, shadows: clear),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              key: _mark,
              children: [
                AnimatedBuilder(
                  animation: _run,
                  child: const RepaintBoundary(child: KitBrandTile()),
                  builder: (context, child) => Transform.scale(scale: _pulse, child: child),
                ),
                Positioned(right: 2, bottom: 2, child: SentBadge(size: 34, arrow: _arrow)),
              ],
            ),
            const SizedBox(height: 24),
            _landing(
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  amount,
                  maxLines: 1,
                  softWrap: false,
                  style: KitType.amountEntry.copyWith(color: t.text, shadows: clear),
                ),
              ),
            ),
            const SizedBox(height: 8),
            AnimatedBuilder(
              animation: _run,
              builder: (context, child) => Opacity(opacity: _part(320, 480, Curves.linear), child: child),
              child: Text(
                serverOnOwnLine(line),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: KitType.flowTitle.copyWith(color: t.dim, shadows: clear),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );

    return Focus(
      autofocus: true,
      onKeyEvent: _key,
      child: AnimatedBuilder(
        animation: _run,
        builder: (context, child) => Opacity(opacity: _page, alwaysIncludeSemantics: true, child: child),
        child: Semantics(
          container: true,
          liveRegion: true,
          label: name == null ? '${l.paymentSent}, $amount $epicUnit' : '${l.paymentSent}, $amount $line',
          onTap: _leave,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _leave,
            child: KitGround(
              child: Scaffold(
                resizeToAvoidBottomInset: false,
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Outside the safe area: the canvas starts where the ground's hex does.
                    if (!_still)
                      RepaintBoundary(
                        child: CustomPaint(
                          key: _canvas,
                          painter: LatticePainter(
                            wave: LatticeWave.sent,
                            ms: () => _ms,
                            centre: _centre,
                            color: t.text,
                            repaint: Listenable.merge([_run, _scroll]),
                          ),
                        ),
                      ),
                    SafeArea(
                      child: LayoutBuilder(
                        builder: (context, room) => SingleChildScrollView(
                          controller: _scroll,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: room.maxHeight, minWidth: double.infinity),
                            child: words,
                          ),
                        ),
                      ),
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
