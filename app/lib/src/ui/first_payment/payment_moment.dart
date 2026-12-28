// SPDX-License-Identifier: Apache-2.0
/// The "Payment received" moment: the full-screen page of the first payment. Later ones open the
/// arrival sheet (receive_arriving.dart).
library;

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../amount.dart' show epicUnit;
import '../../desktop/theme/tokens.dart' show Motion;
import '../../l10n.dart';
import '../../scan/scan_router.dart' show cleanUntrustedText;
import '../common.dart' show serverOnOwnLine;
import '../kit/kit_brand_tile.dart';
import '../kit/kit_button.dart';
import '../kit/kit_ground.dart';
import '../kit/kit_tokens.dart';
import '../theme/tokens.dart';
import 'lattice.dart';
import 'moment_feedback.dart';

/// The full-screen page of the first payment, under [title]. The mark pulses, the ground's mesh
/// lights up green from it, the amount rises; after 1400 ms nothing moves. [momentFeedbackProvider] is called once,
/// at 240 ms. Under reduced motion the final state fades in and the feedback comes at the start.
///
/// One of [onView] (View payment) and [onClose] (Close or the system's back) runs, once; both work
/// from the first frame. [from] and [message] come from outside: they are shown as plain text,
/// without control or direction marks.
class PaymentMomentPage extends ConsumerStatefulWidget {
  const PaymentMomentPage({
    super.key,
    required this.amount,
    required this.title,
    required this.onView,
    required this.onClose,
    this.from,
    this.message,
  });

  /// Already formatted, with its sign: "+5".
  final String amount;

  /// What the payment is now ([arrivalTitle]); it can change while the page is open.
  final String title;
  final String? from;
  final String? message;
  final VoidCallback onView;
  final VoidCallback onClose;

  @override
  ConsumerState<PaymentMomentPage> createState() => _PaymentMomentPageState();
}

class _PaymentMomentPageState extends ConsumerState<PaymentMomentPage>
    with SingleTickerProviderStateMixin {
  static const _total = 1400.0;
  static const _feedbackAt = 240.0;
  static const _reducedFade = Duration(milliseconds: 200);

  // preserve: the reduced-motion fade is this page's own, the framework must not shorten it.
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
    animationBehavior: AnimationBehavior.preserve,
  )..addListener(_tick);
  final _scroll = ScrollController();
  final _focus = FocusScopeNode(debugLabel: 'payment moment');
  final _canvas = GlobalKey();
  final _mark = GlobalKey();
  late final Listenable _repaint = Listenable.merge([_run, _scroll]);

  bool _started = false;
  bool _reduced = false;
  bool _felt = false;
  bool _left = false;
  bool _viewFocused = true;

  double get _ms => _reduced ? _total : _run.value * _total;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduced = paymentStill(context, ref);
    if (_reduced) _run.duration = _reducedFade;
    _run.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_reduced) _feel();
      // To View payment, the first control.
      _focus.nextFocus();
    });
  }

  void _tick() {
    if (!_reduced && _ms >= _feedbackAt) _feel();
  }

  void _feel() {
    if (_felt) return;
    _felt = true;
    ref.read(momentFeedbackProvider)();
  }

  void _leave(VoidCallback then) {
    if (_left) return;
    _left = true;
    then();
  }

  @override
  void dispose() {
    _run.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// How far the stretch [from]..[to] (ms) has run, 0 to 1.
  double _part(double from, double to, [Curve curve = Motion.easeOut]) =>
      curve.transform(((_ms - from) / (to - from)).clamp(0.0, 1.0));

  double get _pulse => _ms < 120
      ? 0.94 + 0.12 * _part(0, 120)
      : 1.06 - 0.06 * _part(120, Motion.expand.inMilliseconds.toDouble());

  double get _gold => math.sin(math.pi * _part(0, 340, Curves.linear)) * 0.45;

  /// The middle of the mark in the mesh's canvas, wherever the content is scrolled to.
  Offset? _centre(Size _) {
    final mark = _mark.currentContext?.findRenderObject();
    final canvas = _canvas.currentContext?.findRenderObject();
    if (mark is! RenderBox || canvas is! RenderBox || !mark.hasSize) return null;
    return mark.localToGlobal(mark.size.center(Offset.zero), ancestor: canvas);
  }

  Widget _fade(double from, double to, Widget child, {double rise = 0, double? riseTo}) =>
      AnimatedBuilder(
        animation: _run,
        child: child,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, rise * (1 - _part(from, riseTo ?? to))),
          child: Opacity(opacity: _part(from, to, Curves.linear), child: child),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final from = cleanUntrustedText(widget.from ?? '');
    final message = cleanUntrustedText(widget.message ?? '');
    final fromLine = from == null ? null : l.phoneRecvArrivalFrom(from);
    final spoken = [
      '${widget.title}, ${widget.amount} EPIC',
      ?fromLine,
      ?message,
    ].join('. ');

    final words = Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 40, bottom: 16),
          child: Text(
            widget.title,
            textAlign: TextAlign.center,
            style: KitType.doneTitle.copyWith(color: t.text),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              key: _mark,
              animation: _run,
              child: const RepaintBoundary(child: KitBrandTile()),
              builder: (context, child) => Transform.scale(scale: _pulse, child: child),
            ),
            const SizedBox(height: 24),
            _fade(
              180,
              280,
              rise: 14,
              riseTo: 420,
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.amount,
                  maxLines: 1,
                  softWrap: false,
                  style: KitType.amountEntry.copyWith(color: t.txReceived),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _fade(
              300,
              460,
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    fromLine == null ? epicUnit : serverOnOwnLine('$epicUnit $fromLine'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: KitType.flowTitle.copyWith(color: t.txReceived),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      message,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: KitType.body.copyWith(color: t.dim),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        // Keeps the mark and the amount in the middle, between the headline and the buttons.
        const SizedBox(height: 24),
      ],
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(widget.onClose);
      },
      child: FocusScope(
        node: _focus,
        autofocus: true,
        child: KitGround(
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: Stack(
              fit: StackFit.expand,
              children: [
                // Outside the safe area: the canvas starts where the ground's hex does.
                RepaintBoundary(
                  child: CustomPaint(
                    key: _canvas,
                    painter: LatticePainter(
                      wave: LatticeWave.page,
                      ms: () => _ms,
                      centre: _centre,
                      color: t.txReceived,
                      strength: () => _reduced ? _run.value : 1,
                      glow: t.accent,
                      glowLevel: () => _gold,
                      repaint: _repaint,
                    ),
                  ),
                ),
                RepaintBoundary(
                  child: SafeArea(
                    child: Column(
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, room) => SingleChildScrollView(
                              controller: _scroll,
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: room.maxHeight,
                                  minWidth: double.infinity,
                                ),
                                child: Semantics(
                                  container: true,
                                  liveRegion: true,
                                  label: spoken,
                                  excludeSemantics: true,
                                  child: AnimatedBuilder(
                                    animation: _run,
                                    child: words,
                                    builder: (context, child) =>
                                        Opacity(opacity: _reduced ? _run.value : 1, child: child),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // A screen reader starts here, where the focus is.
                              Focus(
                                canRequestFocus: false,
                                skipTraversal: true,
                                includeSemantics: false,
                                onFocusChange: (on) => setState(() => _viewFocused = on),
                                child: Semantics(
                                  focusable: true,
                                  focused: _viewFocused,
                                  child: KitButton(
                                    label: l.phoneRecvViewPayment,
                                    onPressed: () => _leave(widget.onView),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              KitButton(
                                label: l.commonClose,
                                kind: KitButtonKind.ghost,
                                onPressed: () => _leave(widget.onClose),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
