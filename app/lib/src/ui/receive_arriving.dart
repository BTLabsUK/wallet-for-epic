// SPDX-License-Identifier: Apache-2.0
/// The sheet of every payment that arrives after the first, opened by Home over whatever is in
/// front: the small Lattice behind the mark, who and how much, the shared payment steps
/// ([paymentProgress]) and View payment or Close. It follows the payment while it is open, so the
/// steps move on by themselves.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../amount.dart' show epicUnit;
import '../l10n.dart';
import '../network_gate.dart' show NetGate;
import '../providers.dart';
import '../scan/scan_router.dart' show cleanUntrustedText;
import '../settings.dart' show clockProvider;
import '../trust_ids.dart';
import '../wallet_service.dart' show SlateRole, messageBy;
import '../watch_mode.dart' show BlockWait;
import 'common.dart';
import 'first_payment/lattice.dart';
import 'first_payment/moment_feedback.dart' show laterFeedbackProvider, paymentStill;
import 'kit/kit_button.dart';
import 'kit/kit_corner_marks.dart';
import 'kit/kit_sheet.dart';
import 'kit/kit_steps.dart';
import 'kit/kit_tokens.dart';
import 'pay_arrival.dart' show ArrivalDetails;
import 'payment_progress.dart';
import 'phone_motion.dart';
import 'theme/brand.dart' show EpicMark;
import 'theme/tokens.dart';

/// Opens the arriving-payment sheet for [txKey]. It comes up in 200 ms, with the light's start.
Future<void> showReceiveArrival(BuildContext context, String txKey) => showKitSheet<void>(
  context: context,
  motion: AnimationStyle(
    curve: const Cubic(0.2, 0.8, 0.2, 1),
    reverseCurve: PhoneMotion.exit,
    duration: PhoneMotion.of(const Duration(milliseconds: 200)),
    reverseDuration: PhoneMotion.of(PhoneMotion.sheetOut),
  ),
  builder: (_) => ReceiveArrivalSheet(txKey: txKey),
);

/// The sheet's content: the payment [txKey], read live from the wallet's history. The mark pulses,
/// the mesh lights up green from it and the amount rises; after 700 ms nothing moves and a faint
/// glow stays around the mark. [laterFeedbackProvider] is called once, at 220 ms. Under reduced
/// motion the final state fades in and the feedback comes at the start.
class ReceiveArrivalSheet extends ConsumerStatefulWidget {
  const ReceiveArrivalSheet({super.key, required this.txKey});

  final String txKey;

  @override
  ConsumerState<ReceiveArrivalSheet> createState() => _ReceiveArrivalSheetState();
}

class _ReceiveArrivalSheetState extends ConsumerState<ReceiveArrivalSheet> with SingleTickerProviderStateMixin {
  static const _total = 700.0;
  static const _feedbackAt = 220.0;

  // preserve: the reduced-motion fade is this sheet's own, the framework must not shorten it.
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    animationBehavior: AnimationBehavior.preserve,
  )..addListener(_tick);

  /// Counts the content's scrolling, so the glow stays with the mark.
  final _scrolled = ValueNotifier(0);
  late final Listenable _repaint = Listenable.merge([_run, _scrolled]);
  final _canvas = GlobalKey();
  final _mark = GlobalKey();

  bool _started = false;
  bool _reduced = false;
  bool _felt = false;

  double get _ms => _reduced ? _total : _run.value * _total;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduced = paymentStill(context, ref);
    if (_reduced) {
      _run.duration = const Duration(milliseconds: 200);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _feel();
      });
    }
    _run.forward();
  }

  void _tick() {
    if (!_reduced && _ms >= _feedbackAt) _feel();
  }

  void _feel() {
    if (_felt) return;
    _felt = true;
    ref.read(laterFeedbackProvider)();
  }

  @override
  void dispose() {
    _run.dispose();
    _scrolled.dispose();
    super.dispose();
  }

  /// How far the stretch [from]..[to] (ms) has run, 0 to 1.
  double _part(double from, double to, [Curve curve = Curves.easeOut]) =>
      curve.transform(((_ms - from) / (to - from)).clamp(0.0, 1.0));

  /// The middle of the mark in the mesh's canvas, wherever the content is scrolled to.
  Offset? _centre(Size _) {
    final mark = _mark.currentContext?.findRenderObject();
    final canvas = _canvas.currentContext?.findRenderObject();
    if (mark is! RenderBox || canvas is! RenderBox || !mark.hasSize) return null;
    return mark.localToGlobal(mark.size.center(Offset.zero), ancestor: canvas);
  }

  /// The Epic mark on its 42 tile, in a 64 box with corner marks. The tile swells with its glow
  /// and settles in 200 ms.
  Widget _tile(WalletTokens t, {required bool dark}) {
    const size = 42.0;
    final glow = t.accent.withValues(alpha: dark ? 0.32 : 0.28);
    final start = BoxShadow(color: glow);
    final peak = BoxShadow(color: glow, blurRadius: 54.5, spreadRadius: 10);
    final rest = dark
        ? BoxShadow(color: glow, blurRadius: 37)
        : BoxShadow(color: t.shadow.withValues(alpha: 0.08), blurRadius: 18, offset: const Offset(0, 6));
    return ExcludeSemantics(
      child: Padding(
        key: _mark,
        padding: const EdgeInsets.all(11),
        child: KitCornerMarks(
          inset: 11,
          arm: 10,
          color: t.tick,
          child: AnimatedBuilder(
            animation: _run,
            child: Center(child: EpicMark(size: size * 0.54 / EpicMark.aspect)),
            builder: (context, child) {
              final up = _part(0, 100), down = _part(100, 200);
              return Transform.scale(
                scale: 0.94 + 0.12 * up - 0.06 * down,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: t.surfaceHi,
                    border: Border.all(color: t.hair2),
                    borderRadius: BorderRadius.circular(size * 0.27),
                    boxShadow: [down > 0 ? BoxShadow.lerp(peak, rest, down)! : BoxShadow.lerp(start, peak, up)!],
                  ),
                  child: child,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Fades [child] in over [from]..[to], rising and growing a little with [rise].
  Widget _enter(double from, double to, Widget child, {Curve curve = Curves.easeOut, bool rise = false}) =>
      AnimatedBuilder(
        animation: _run,
        child: child,
        builder: (context, child) {
          final at = _part(from, to, curve);
          final faded = Opacity(opacity: at, alwaysIncludeSemantics: true, child: child);
          if (!rise) return faded;
          return Transform.translate(
            offset: Offset(0, 8 * (1 - at)),
            child: Transform.scale(scale: 0.94 + 0.06 * at, child: faded),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final tx = ref.watch(homeProvider.select((h) => h.value?.transactions.where((x) => x.key == widget.txKey).firstOrNull));
    final close = KitButton(
      label: l.commonClose,
      kind: KitButtonKind.ghost,
      onPressed: () => Navigator.of(context).pop(),
      semanticsId: TrustIds.receiveArriveDone,
    );
    if (tx == null) return KitSheet(secondary: close);
    final hidden = amountDisplay(ref).hidden;
    final name = txPartyName(ref, tx);
    final who = cleanUntrustedText(txPartyShown(ref, tx, name: name) ?? '');
    final tip = tipHeight(ref);
    final now = ref.watch(clockProvider)();
    final target = confirmationsTargetOf(ref);
    final progress = paymentProgress(
      l,
      tx,
      tip,
      now: now,
      who: name,
      target: target,
      wait: tip == null ? BlockWait.none : ref.read(blockWatchProvider).waitOf(tx, now: now, tip: tip),
      killSwitch: NetGate.killSwitch,
    );
    // Written by the sender: shown as plain text, and not with the amounts hidden (it may name
    // one).
    final message = hidden ? null : cleanUntrustedText(messageBy(tx.messages, SlateRole.sender) ?? '');
    final amount = signedEpic(l, tx, hidden: hidden);
    final number = amount.endsWith(epicUnit) ? amount.substring(0, amount.length - epicUnit.length).trimRight() : amount;
    final content = Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Semantics(
                header: true,
                child: Text(
                  arrivalTitle(l, tx, tip, target: target),
                  textAlign: TextAlign.center,
                  style: KitType.sheetTitle.copyWith(color: t.text),
                ),
              ),
              const SizedBox(height: 14),
              _tile(t, dark: Theme.of(context).brightness == Brightness.dark),
              const SizedBox(height: 12),
              Semantics(
                container: true,
                liveRegion: true,
                label: who == null ? amount : l.payArrivalFrom(amount, who),
                excludeSemantics: true,
                child: _enter(
                  160,
                  260,
                  rise: true,
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      number,
                      style: KitType.amountOnPage.copyWith(
                        color: t.txReceived,
                        fontSize: 38,
                        height: 1.1,
                        letterSpacing: -1.52,
                      ),
                      maxLines: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              _enter(
                260,
                380,
                curve: Curves.ease,
                Column(
                  children: [
                    ExcludeSemantics(
                      child: Text(
                        who == null ? epicUnit : serverOnOwnLine('$epicUnit ${l.phoneRecvArrivalFrom(who)}'),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: KitType.rowTitle.copyWith(color: t.text),
                      ),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: KitType.body.copyWith(color: t.dim),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        // The steps bring 14 at the sides and 12 above and below: with the rest, the sheet's 20.
        if (progress != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
            child: KitSteps(steps: progress.steps, card: false),
          )
        else
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              txStatusLabel(l, tx, tip, target: confirmationsTargetOf(ref), now: now),
              style: KitType.body.copyWith(color: t.dim),
            ),
          ),
      ],
    );
    return TrustId(
      TrustIds.receiveArriveSheet,
      child: NotificationListener<ScrollNotification>(
        onNotification: (_) {
          _scrolled.value++;
          return false;
        },
        child: KitSheet(
          primary: KitButton(
            label: l.phoneRecvViewPayment,
            semanticsId: TrustIds.receiveArriveView,
            onPressed: () {
              final navigator = Navigator.of(context);
              navigator.pop();
              navigator.push(MaterialPageRoute<void>(builder: (_) => ArrivalDetails(txKey: tx.key)));
            },
          ),
          secondary: close,
          actionsTop: 0,
          buttonsGap: 4,
          backdrop: Stack(
            clipBehavior: Clip.none,
            children: [
              // 12 higher than the sheet: there the mesh's rows lie as in the design.
              Positioned(
                left: 0,
                right: 0,
                top: -12,
                bottom: 0,
                child: RepaintBoundary(
                  child: CustomPaint(
                    key: _canvas,
                    painter: LatticePainter(
                      wave: LatticeWave.later,
                      ms: () => _ms,
                      centre: _centre,
                      color: t.txReceived,
                      strength: () => _reduced ? _run.value : 1,
                      repaint: _repaint,
                    ),
                  ),
                ),
              ),
            ],
          ),
          child: AnimatedBuilder(
            animation: _run,
            child: content,
            builder: (context, child) =>
                Opacity(opacity: _reduced ? _run.value : 1, alwaysIncludeSemantics: true, child: child),
          ),
        ),
      ),
    );
  }
}
