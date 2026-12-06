// SPDX-License-Identifier: Apache-2.0
/// The line under Home's balance: the balance's value (`≈ $1,327.13`), and after a tap the price
/// of one EPIC (`1 EPIC = $1.03`); a second tap swaps back.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../amount.dart';
import '../l10n.dart';
import '../rates/money_format.dart';
import '../rates/rates_models.dart' show Currency;
import '../text_join.dart';
import '../trust_ids.dart';
import 'common.dart' show phoneFiat;
import 'kit/kit_button.dart' show KitHitReach;
import 'kit/kit_icons.dart';
import 'kit/kit_support.dart';
import 'kit/kit_tokens.dart';
import 'shell_header.dart' show fiatValueKey;
import 'theme/tokens.dart';

/// Whether Home's value line shows the price of one EPIC in place of the balance's value. Kept
/// while the app runs and stored nowhere: every start shows the value first.
final homeValueShowsPriceProvider = NotifierProvider<HomeValueShowsPrice, bool>(HomeValueShowsPrice.new);

class HomeValueShowsPrice extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

/// How long the swap takes, and how far a text travels while it leaves or arrives.
const Duration _swapTime = Duration(milliseconds: 220);
const Curve _swapCurve = Curves.easeOutCubic;
const double _swapShift = 6;

/// How far the line dims under a finger, and how fast it dims and comes back.
const double _heldOpacity = 0.5;
const Duration _holdTime = Duration(milliseconds: 80);
const Duration _releaseTime = Duration(milliseconds: 180);

/// `1 EPIC = $1.03`, the price of one EPIC in the chosen currency. Null without a price.
String? homePriceText(AppLocalizations l, ({bool hidden, double? price, Currency currency}) display) {
  final price = display.price;
  if (price == null) return null;
  final one = localDigits(l, MoneyFormat.unitPrice(display.currency, price));
  return '${withUnit(localDigits(l, '1'), epicUnit)} = $one'; // l10n-ok: digits and units
}

/// Home's value line for [balance]. It takes one line of 15 dim text in the layout, whatever it
/// shows, so nothing around it moves when it swaps.
///
/// * With a price and amounts shown: the value with the swap mark after it, one tap target
///   [Kit.touchMin] tall that reaches past the line without taking room. A tap swaps to the
///   price, the next one back. Under a finger the line dims and nothing else is drawn: the
///   swap is the answer to the tap, and a tint that tall would lie over the figure.
/// * With amounts hidden: the price alone, as plain text. It says nothing about the balance.
/// * Without a price (prices off, no connection to the feed yet, a restricted network mode):
///   nothing. The caller leaves the line out.
///
/// The widget must be a direct child of the column it stands in: only then do taps above and
/// below the line reach it ([KitHitReach]).
class HomeValueLine extends ConsumerStatefulWidget {
  const HomeValueLine({super.key, required this.balance, required this.display});

  final BigInt balance;
  final ({bool hidden, double? price, Currency currency}) display;

  @override
  ConsumerState<HomeValueLine> createState() => _HomeValueLineState();
}

class _HomeValueLineState extends ConsumerState<HomeValueLine> {
  /// A finger is on the line.
  bool _held = false;

  @override
  void didUpdateWidget(HomeValueLine old) {
    super.didUpdateWidget(old);
    // The target goes away with the amounts, and takes the finger's end with it.
    if (widget.display.hidden != old.display.hidden) _held = false;
  }

  @override
  Widget build(BuildContext context) {
    final balance = widget.balance;
    final display = widget.display;
    final l = context.l10n;
    final t = context.tokens;
    final price = homePriceText(l, display);
    if (price == null) return const SizedBox.shrink();
    final value = phoneFiat(l, balance, display, approx: true);
    final swappable = value != null;
    final showsPrice = !swappable || ref.watch(homeValueShowsPriceProvider);
    final text = showsPrice ? price : value;
    final still = MediaQuery.disableAnimationsOf(context);
    final time = still ? Duration.zero : _swapTime;
    final style = KitType.body.copyWith(color: t.dim, height: 1.3);
    final lineHeight = MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    final reach = math.max(0.0, (Kit.touchMin - lineHeight) / 2);
    void swap() => ref.read(homeValueShowsPriceProvider.notifier).toggle();

    final swapText = _SwapText(text: text, price: showsPrice, style: style, still: still);
    final line = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The text's box glides to the new width, so the mark after it slides and never jumps.
        // With reduced motion there is no glide (and no AnimatedSize: it cannot take no time).
        Flexible(
          child: still
              ? swapText
              : AnimatedSize(duration: _swapTime, curve: _swapCurve, clipBehavior: Clip.none, child: swapText),
        ),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: swappable ? 1 : 0),
          duration: time,
          curve: _swapCurve,
          builder: (context, shown, mark) => shown <= 0
              ? const SizedBox.shrink()
              : Opacity(
                  opacity: shown.clamp(0.0, 1.0),
                  child: Align(alignment: AlignmentDirectional.centerStart, widthFactor: shown.clamp(0.0, 1.0), child: mark),
                ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 6),
            child: Icon(KitIcons.swap, size: 15, color: t.dim),
          ),
        ),
      ],
    );
    return KitHitReach(
      min: Kit.touchMin,
      child: Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // The tap target and its pressed tint, taller than the line and out of the layout.
            Positioned(
              left: 0,
              right: 0,
              top: -reach,
              bottom: -reach,
              child: swappable
                  ? kitId(
                      TrustIds.homeValue,
                      Semantics(
                        button: true,
                        label: text,
                        hint: showsPrice ? l.phoneHomeShowValue : l.phoneHomeShowPrice,
                        excludeSemantics: true,
                        onTap: swap,
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(Kit.rButtonSmall),
                            splashFactory: NoSplash.splashFactory,
                            highlightColor: Colors.transparent,
                            onHighlightChanged: (held) => setState(() => _held = held),
                            onTap: swap,
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            IgnorePointer(
              child: ExcludeSemantics(
                excluding: swappable,
                child: AnimatedOpacity(
                  opacity: _held && swappable ? _heldOpacity : 1,
                  duration: still ? Duration.zero : (_held ? _holdTime : _releaseTime),
                  curve: Curves.easeOut,
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: line),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One line of [text] that crossfades when it changes between the value and the price
/// ([price]): the text that leaves fades out and drifts [_swapShift] away, the new one fades in
/// from the other side and ends where the old one stood, so the baseline does not move. To the
/// price the line rolls up, back to the value it rolls down. A new figure of the same kind (the
/// price moved) just replaces the old one. With [still] (reduced motion) every change is at once.
class _SwapText extends StatefulWidget {
  const _SwapText({required this.text, required this.price, required this.style, required this.still});

  final String text;
  final bool price;
  final TextStyle style;
  final bool still;

  @override
  State<_SwapText> createState() => _SwapTextState();
}

class _SwapTextState extends State<_SwapText> with SingleTickerProviderStateMixin {
  /// 0 with the value in place, 1 with the price in place. It holds the eased position, so a
  /// tap in the middle of a swap turns round from where the texts are.
  late final AnimationController _at = AnimationController(vsync: this, value: widget.price ? 1 : 0);

  /// The last text of the kind that is not shown: what leaves during a swap.
  String? _other;

  @override
  void didUpdateWidget(_SwapText old) {
    super.didUpdateWidget(old);
    if (old.price == widget.price) return;
    _other = old.text;
    final end = widget.price ? 1.0 : 0.0;
    if (widget.still) {
      _at.value = end;
    } else {
      _at.animateTo(end, duration: _swapTime, curve: _swapCurve);
    }
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  Widget _layer(String text, {required bool price, Key? key}) {
    final at = _at.value;
    // The two fades overlap in the middle, so the line never goes empty.
    final opacity = price ? (at - 0.2) / 0.8 : 1 - at / 0.8;
    final dy = price ? _swapShift * (1 - at) : -_swapShift * at;
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, dy),
        child: Text(
          text,
          key: key,
          textAlign: TextAlign.center,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: widget.style,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _at,
    builder: (context, _) {
      final other = _other;
      final moving = _at.value != (widget.price ? 1.0 : 0.0);
      return Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // The text that leaves takes no room: the line already has the new text's size.
          if (moving && other != null)
            Positioned.fill(
              child: ExcludeSemantics(
                child: OverflowBox(
                  minWidth: 0,
                  maxWidth: double.infinity,
                  child: _layer(other, price: !widget.price),
                ),
              ),
            ),
          _layer(widget.text, price: widget.price, key: fiatValueKey),
        ],
      );
    },
  );
}
