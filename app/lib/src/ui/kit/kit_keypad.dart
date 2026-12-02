// SPDX-License-Identifier: Apache-2.0
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../l10n.dart';
import '../theme/tokens.dart';
import 'kit_icons.dart';
import 'kit_support.dart';
import 'kit_tokens.dart';

/// The names a [KitKeypad] gives its keys for [KitKeypad.idFor]: '0'..'9', and these.
abstract final class KitKey {
  static const point = 'point';
  static const delete = 'delete';
  static const biometrics = 'biometrics';
}

/// A 3 × 4 keypad (HANDOFF 7.8, 7.7): 56 px keys of radius 16, Montserrat 26. The bottom-left
/// key is the decimal point when [decimal] is set, the biometrics key when [onBiometrics] is
/// set, else empty; the bottom-right key deletes, and held for [holdDelay] runs [onDeleteLong].
/// Each key gives a light tap as the finger lands and counts once as it lifts on the key,
/// however the finger moved in between ([_Key]). [idFor] names a key for testers by its
/// [KitKey] name or digit.
///
/// With [tileHeight] it is the PIN pad's block of key tiles: every key a rounded tile of that
/// height, 8 apart and 12 from the sides, digits at 28, at most [tilesMaxWidth] wide. Its size
/// depends on [tileHeight] alone, never on what the keys do: [tilesHeight].
///
/// With Android's gesture navigation the keys stand clear of the back strips at the screen's
/// sides ([sideRoom]).
class KitKeypad extends StatelessWidget {
  const KitKeypad({
    super.key,
    required this.onDigit,
    required this.onDelete,
    this.onPoint,
    this.onBiometrics,
    this.idFor,
    this.onDeleteLong,
    this.inset = 23,
    this.keyHeight = Kit.key,
    this.tileHeight,
    this.keepBiometrics = false,
  });

  /// How long the delete key is held before it clears every digit. Twice Flutter's long press:
  /// a slow, firm press (Android's own "Touch & hold delay" goes to 1.5 s) deletes one digit.
  static const Duration holdDelay = Duration(milliseconds: 1000);

  /// The room between two tiles, across and down.
  static const double tileGap = 8;

  /// The room either side of the tiles, at least ([sideRoom]).
  static const double tileInset = 12;

  /// The widest the block of tiles gets (a tablet, a phone on its side); it is centred beyond.
  static const double tilesMaxWidth = 440;

  /// The room either side of a keypad [width] wide, centred on the screen, whose keys stand
  /// [inset] in from its sides: more where Android's back gesture strips (gesture navigation,
  /// about 30 from each side; none with buttons) would reach the keys. A finger that lands in a
  /// strip and moves inward a little (6) is taken by the back gesture, and the press is lost.
  static double sideRoom(BuildContext context, double width, double inset) {
    final strips = MediaQuery.systemGestureInsetsOf(context);
    final margin = (MediaQuery.sizeOf(context).width - width) / 2;
    return math.max(inset, math.max(strips.left, strips.right) - margin);
  }

  /// The tile height for a screen [screenHeight] high: the rows spread with the screen, a row
  /// every 64 on a 640 screen, 72 on an 800 one and 84 from 934 up (a tenth less than a tenth
  /// of the height). Under 600 (a phone on its side, a split window) the rows shrink with the
  /// screen, down to 44.
  static double tileHeightFor(double screenHeight) {
    final pitch = screenHeight >= 600 ? (screenHeight * 0.09).clamp(64.0, 84.0) : (screenHeight * 64 / 600).clamp(44.0, 64.0);
    return pitch.roundToDouble() - tileGap;
  }

  /// The height of the block of tiles whose keys are [tileHeight] high.
  static double tilesHeight(double tileHeight) => 4 * tileHeight + 3 * tileGap;

  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;
  final VoidCallback? onDeleteLong;

  /// Shows the "." key and calls this when it is pressed.
  final VoidCallback? onPoint;

  /// Shows the biometrics key (when [onPoint] is null) and calls this.
  final VoidCallback? onBiometrics;
  final String? Function(String key)? idFor;

  /// Space either side of the grid, at least ([sideRoom]): the keys stand 5 further in, so 23
  /// puts them 28 from the edge.
  final double inset;

  /// How high each key is; less than [Kit.key] where a short window has no room for it.
  final double keyHeight;

  /// The key tiles of the PIN pad, each this high ([tileHeightFor]); [inset] is not used then.
  final double? tileHeight;

  /// With [tileHeight]: the biometrics key stays while [onBiometrics] is null (it then does
  /// nothing), so it does not come and go while a check runs.
  final bool keepBiometrics;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    if (tileHeight != null) return _tiles(context, tileHeight!);
    Widget cell(Widget? child) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: SizedBox(height: keyHeight, child: child),
      ),
    );
    Widget key(String id, Widget face, VoidCallback? onTap, String label, {VoidCallback? onLong}) => cell(
      kitId(
        idFor?.call(id),
        Semantics(
          button: true,
          label: label,
          excludeSemantics: true,
          onTap: onTap,
          child: _Key(onTap: onTap, onHold: onLong, child: face),
        ),
      ),
    );
    Widget digit(String d) => key(
      d,
      Text(
        d,
        style: KitType.keypad.copyWith(color: t.text),
        textScaler: TextScaler.noScaling,
      ),
      () => onDigit(d),
      d,
    );
    final bottomLeft = onPoint != null
        ? key(
            KitKey.point,
            Text(
              '.',
              style: KitType.keypad.copyWith(color: t.text),
              textScaler: TextScaler.noScaling,
            ),
            onPoint,
            '.',
          )
        : onBiometrics != null
        ? key(KitKey.biometrics, Icon(KitIcons.fingerprint, size: 28, color: t.accentText), onBiometrics, l.pinUseBiometrics)
        : cell(null);
    // The keys stand 5 in from their cells.
    return LayoutBuilder(
      builder: (context, box) => Padding(
        padding: EdgeInsets.symmetric(horizontal: sideRoom(context, box.maxWidth, inset + 5) - 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final row in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(children: [for (final d in row) digit(d)]),
              ),
            Row(
              children: [
                bottomLeft,
                digit('0'),
                key(KitKey.delete, Icon(KitIcons.backspace, size: 26, color: t.text), onDelete, l.phoneKitDeleteDigit, onLong: onDeleteLong),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tiles(BuildContext context, double height) {
    final t = context.tokens;
    final l = context.l10n;
    final digitStyle = KitType.keypad.copyWith(fontSize: 28, color: t.text);
    Widget tile(String id, Widget face, VoidCallback? onTap, String label, {VoidCallback? onLong, bool quiet = false}) => Expanded(
      child: SizedBox(
        height: height,
        child: kitId(
          idFor?.call(id),
          Semantics(
            button: true,
            label: label,
            excludeSemantics: true,
            onTap: onTap,
            child: _Key(tile: true, quiet: quiet, onTap: onTap, onHold: onLong, child: face),
          ),
        ),
      ),
    );
    Widget digit(String d) => tile(d, Text(d, style: digitStyle, textScaler: TextScaler.noScaling), () => onDigit(d), d);
    Widget row(List<Widget> keys) => Row(
      children: [
        for (final (i, key) in keys.indexed) ...[if (i > 0) const SizedBox(width: tileGap), key],
      ],
    );
    final bottomLeft = onBiometrics != null || keepBiometrics
        ? tile(KitKey.biometrics, Icon(KitIcons.fingerprint, size: 28, color: t.accentText), onBiometrics, l.pinUseBiometrics, quiet: true)
        : Expanded(child: SizedBox(height: height));
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: tilesMaxWidth),
        child: LayoutBuilder(
          builder: (context, box) => Padding(
            padding: EdgeInsets.symmetric(horizontal: sideRoom(context, box.maxWidth, tileInset)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final digits in const [
                  ['1', '2', '3'],
                  ['4', '5', '6'],
                  ['7', '8', '9'],
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: tileGap),
                    child: row([for (final d in digits) digit(d)]),
                  ),
                row([
                  bottomLeft,
                  digit('0'),
                  tile(KitKey.delete, Icon(KitIcons.backspace, size: 28, color: t.text), onDelete, l.phoneKitDeleteDigit, onLong: onDeleteLong, quiet: true),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One key of a [KitKeypad]. The key takes the touch as the finger lands: a light tap
/// ([HapticFeedback.lightImpact], the key click Android's own PIN pad gives) and the press drawn.
/// It counts once, when the finger lifts on the key or within [_slip] of it, however far the
/// finger moved in between; lifted further off, nothing counts (the press is called off, as
/// WCAG 2.5.2 asks). A tap recogniser's usual slop (8 on Android, about a millimetre) would
/// drop a press whose finger rolled a little; a scroll or swipe that claims the touch first
/// still takes it. [onHold], when given, runs instead once the finger has stayed down for
/// [KitKeypad.holdDelay].
///
/// With [tile], the PIN pad's tile: a ground a shade off the page (the text colour at 7%; the
/// two function keys, [quiet], at 2.5%) with a hairline, radius 16; a press darkens it and
/// draws it in a little (not under reduced motion). Without, the key has no ground and a press
/// tints it. The press shows for as long as the finger is down and never shorter than the eye
/// needs; nothing spreads from the touch, so a row of quick digits does not flash.
class _Key extends StatefulWidget {
  const _Key({required this.child, required this.onTap, this.onHold, this.tile = false, this.quiet = false});

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onHold;
  final bool tile;
  final bool quiet;

  /// How far past its edge a finger may lift and still press the key.
  static const double _slip = kTouchSlop;

  @override
  State<_Key> createState() => _KeyState();
}

class _KeyState extends State<_Key> with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(vsync: this, duration: const Duration(milliseconds: 90));
  bool _held = false;
  Timer? _hold;

  /// The hold ran [_Key.onHold]: the lift does not press the key too.
  bool _holdDone = false;

  @override
  void dispose() {
    _hold?.cancel();
    _press.dispose();
    super.dispose();
  }

  void _down(TapDownDetails _) {
    _held = true;
    _holdDone = false;
    _press.forward();
    HapticFeedback.lightImpact();
    final onHold = widget.onHold;
    if (onHold != null) {
      _hold?.cancel();
      _hold = Timer(KitKeypad.holdDelay, () {
        if (!mounted || !_held) return;
        _holdDone = true;
        HapticFeedback.lightImpact();
        onHold();
      });
    }
  }

  /// Lets go: the press is shown in full first, however short the touch was.
  void _up() {
    _held = false;
    _hold?.cancel();
    _press.forward().whenCompleteOrCancel(() {
      if (mounted && !_held) _press.reverse();
    });
  }

  void _lift(TapUpDetails details) {
    _up();
    if (_holdDone) return;
    final box = context.findRenderObject() as RenderBox?;
    final on = box != null && (Offset.zero & box.size).inflate(_Key._slip).contains(details.localPosition);
    if (on) widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final still = MediaQuery.disableAnimationsOf(context) || !widget.tile;
    final radius = BorderRadius.circular(Kit.rButton);
    final rest = widget.tile ? t.text.withValues(alpha: widget.quiet ? 0.025 : 0.07) : t.text.withValues(alpha: 0);
    final pressed = t.text.withValues(alpha: widget.tile ? 0.16 : 0.1);
    final line = widget.tile ? Border.all(color: t.text.withValues(alpha: widget.quiet ? 0.07 : 0.06)) : null;
    final face = AnimatedBuilder(
      animation: _press,
      builder: (context, child) {
        final v = Curves.easeOut.transform(_press.value);
        return Transform.scale(
          scale: still ? 1 : 1 - 0.03 * v,
          child: DecoratedBox(
            decoration: BoxDecoration(color: Color.lerp(rest, pressed, v), borderRadius: radius, border: line),
            child: child,
          ),
        );
      },
      child: Center(child: widget.child),
    );
    if (widget.onTap == null) return face;
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: {
        TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
          // No slop: the finger may move while it is down; where it lifts decides ([_lift]).
          () => TapGestureRecognizer(debugOwner: this, preAcceptSlopTolerance: null, postAcceptSlopTolerance: null),
          (r) => r
            ..onTapDown = _down
            ..onTapUp = _lift
            ..onTapCancel = _up,
        ),
      },
      child: face,
    );
  }
}

/// The PIN's six dots (HANDOFF 7.8): 14 px, 16 apart, an outline when empty and gold when
/// filled. [filled] counts the digits typed; [error] draws the outline in risk. [drawn], when
/// given, is how many are drawn filled (the pad draws a refused PIN's dots while they shake);
/// what is read out stays [filled].
class KitPinDots extends StatelessWidget {
  const KitPinDots({super.key, required this.filled, this.total = 6, this.error = false, this.drawn});

  final int filled;
  final int total;
  final bool error;
  final int? drawn;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final on = drawn ?? filled;
    return Semantics(
      label: context.l10n.phoneKitPinDigits(filled, total),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 16),
            AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 120),
              width: Kit.pinDot,
              height: Kit.pinDot,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < on ? (error ? t.risk : t.accent) : Colors.transparent,
                border: Border.all(color: i < on ? (error ? t.risk : t.accent) : (error ? t.risk : t.faint), width: 1.5),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
