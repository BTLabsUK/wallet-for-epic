// SPDX-License-Identifier: Apache-2.0
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../theme/tokens.dart';
import 'kit_icons.dart';
import 'kit_support.dart';
import 'kit_tokens.dart';

/// The gold-outlined pill that switches an amount's unit: the swap glyph and the unit a tap
/// gives ("⇅ USD", "⇅ EPIC"). Drawn only; the line it ends is the tap target.
class KitSwapPill extends StatelessWidget {
  const KitSwapPill(this.to, {super.key});

  final String to;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: ShapeDecoration(shape: StadiumBorder(side: BorderSide(color: t.goldLine))),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9, 5, 12, 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(KitIcons.swap, size: 14, color: t.accentText),
            const SizedBox(width: 5),
            Text(to, maxLines: 1, style: KitType.buttonSmall.copyWith(color: t.accentText)),
          ],
        ),
      ),
    );
  }
}

/// The other currency under an amount ("≈ $25.82 ⇅", `.lbl`, Receive-2 and Send-2): 15 dim text
/// and the 15 swap glyph, one tap target 44 tall. With [swapTo] the line ends in the
/// [KitSwapPill] naming the unit a tap gives, as on Send's keypad. Without [onSwap] it is the
/// text alone. [start] puts it at the start of the line, under a text field, instead of centred.
class KitFiatSwap extends StatelessWidget {
  const KitFiatSwap({super.key, required this.text, this.onSwap, this.swapTo, this.semanticsId, this.start = false});

  final String text;
  final VoidCallback? onSwap;
  final String? swapTo;
  final String? semanticsId;
  final bool start;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(text, maxLines: 1, style: KitType.body.copyWith(color: t.dim, height: 1.2)),
          ),
        ),
        if (onSwap != null && swapTo != null) ...[
          const SizedBox(width: 10),
          KitSwapPill(swapTo!),
        ] else if (onSwap != null) ...[
          const SizedBox(width: 6),
          Icon(KitIcons.swap, size: 15, color: t.dim),
        ],
      ],
    );
    final child = SizedBox(
      height: Kit.hitMin,
      child: Center(widthFactor: 1, child: row),
    );
    final align = start ? AlignmentDirectional.centerStart : AlignmentDirectional.center;
    if (onSwap == null) return Align(alignment: align, child: child);
    return kitId(
      semanticsId,
      Align(
        alignment: align,
        child: KitPress(
          onTap: onSwap,
          radius: Kit.rButtonSmall,
          semanticsLabel: '$text. ${context.l10n.phoneKitSwapCurrency}',
          // Under a field the text lines up with the field's own text.
          child: Padding(padding: EdgeInsetsDirectional.only(start: start ? 0 : 12, end: 12), child: child),
        ),
      ),
    );
  }
}
