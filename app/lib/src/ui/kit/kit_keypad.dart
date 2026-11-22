// SPDX-License-Identifier: Apache-2.0
library;

import 'package:flutter/material.dart';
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
/// set, else empty; the bottom-right key deletes. Each key gives a light tap. [idFor] names a
/// key for testers by its [KitKey] name or digit.
///
/// With [tileHeight] it is the PIN pad's block of key tiles: every key a rounded tile of that
/// height, 8 apart and 12 from the sides, digits at 28, at most [tilesMaxWidth] wide. Its size
/// depends on [tileHeight] alone, never on what the keys do: [tilesHeight].
class KitKeypad extends StatelessWidget {
  const KitKeypad({super.key, required this.onDigit, required this.onDelete, this.onPoint, this.onBiometrics, this.idFor, this.onDeleteLong, this.inset = 23, this.tileHeight, this.keepBiometrics = false});

  /// The room between two tiles, across and down.
  static const double tileGap = 8;

  /// The room either side of the tiles.
  static const double tileInset = 12;

  /// The widest the block of tiles gets (a tablet, a phone on its side); it is centred beyond.
  static const double tilesMaxWidth = 440;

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

  /// Space either side of the grid: the keys stand 5 further in, so 23 puts them 28 from the edge.
  final double inset;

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
        child: SizedBox(height: Kit.key, child: child),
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
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(Kit.rButton),
            child: InkWell(
              borderRadius: BorderRadius.circular(Kit.rButton),
              onTap: onTap == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onTap();
                    },
              onLongPress: onLong,
              child: Center(child: face),
            ),
          ),
        ),
      ),
    );
    Widget digit(String d) =>
        key(d, Text(d, style: KitType.keypad.copyWith(color: t.text), textScaler: TextScaler.noScaling), () => onDigit(d), d);
    final bottomLeft = onPoint != null
        ? key(KitKey.point, Text('.', style: KitType.keypad.copyWith(color: t.text), textScaler: TextScaler.noScaling), onPoint, '.')
        : onBiometrics != null
        ? key(KitKey.biometrics, Icon(KitIcons.fingerprint, size: 28, color: t.accentText), onBiometrics, l.pinUseBiometrics)
        : cell(null);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
          ])
            Padding(padding: const EdgeInsets.only(bottom: 2), child: Row(children: [for (final d in row) digit(d)])),
          Row(
            children: [
              bottomLeft,
              digit('0'),
              key(KitKey.delete, Icon(KitIcons.backspace, size: 26, color: t.text), onDelete, l.phoneKitDeleteDigit, onLong: onDeleteLong),
            ],
          ),
        ],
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
            child: _KeyTile(quiet: quiet, onTap: onTap, onLongPress: onLong, child: face),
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: tileInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final digits in const [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
              ])
                Padding(padding: const EdgeInsets.only(bottom: tileGap), child: row([for (final d in digits) digit(d)])),
              row([
                bottomLeft,
                digit('0'),
                tile(KitKey.delete, Icon(KitIcons.backspace, size: 28, color: t.text), onDelete, l.phoneKitDeleteDigit, onLong: onDeleteLong, quiet: true),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// One tile of the PIN pad: a ground a shade off the page (the text colour at 7%; the two
/// function keys, [quiet], at 2.5%) with a hairline, radius 16. A press darkens it and draws
/// it in a little (not under reduced motion), for as long as the finger is down and never
/// shorter than the eye needs; nothing spreads from the touch, so a row of quick digits does
/// not flash.
class _KeyTile extends StatefulWidget {
  const _KeyTile({required this.child, required this.onTap, this.onLongPress, this.quiet = false});

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool quiet;

  @override
  State<_KeyTile> createState() => _KeyTileState();
}

class _KeyTileState extends State<_KeyTile> with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(vsync: this, duration: const Duration(milliseconds: 90));
  bool _held = false;

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _down() {
    _held = true;
    _press.forward();
  }

  /// Lets go: the press is shown in full first, however short the touch was.
  void _up() {
    _held = false;
    _press.forward().whenCompleteOrCancel(() {
      if (mounted && !_held) _press.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final still = MediaQuery.disableAnimationsOf(context);
    final radius = BorderRadius.circular(Kit.rButton);
    final rest = t.text.withValues(alpha: widget.quiet ? 0.025 : 0.07);
    final pressed = t.text.withValues(alpha: 0.16);
    final line = t.text.withValues(alpha: widget.quiet ? 0.07 : 0.06);
    final onTap = widget.onTap;
    return AnimatedBuilder(
      animation: _press,
      builder: (context, child) {
        final v = Curves.easeOut.transform(_press.value);
        return Transform.scale(
          scale: still ? 1 : 1 - 0.03 * v,
          child: DecoratedBox(
            decoration: BoxDecoration(color: Color.lerp(rest, pressed, v), borderRadius: radius, border: Border.all(color: line)),
            child: child,
          ),
        );
      },
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          onTapDown: onTap == null ? null : (_) => _down(),
          onTapCancel: onTap == null ? null : _up,
          onTap: onTap == null
              ? null
              : () {
                  _up();
                  HapticFeedback.selectionClick();
                  onTap();
                },
          onLongPress: widget.onLongPress,
          child: Center(child: widget.child),
        ),
      ),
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
