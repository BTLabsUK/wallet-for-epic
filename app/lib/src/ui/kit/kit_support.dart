// SPDX-License-Identifier: Apache-2.0
/// Helpers the kit parts share: the stable test id, the one press feedback and the look of a
/// quiet control on the ground.
library;

import 'package:material_ui/material_ui.dart';

import '../../trust_ids.dart';
import '../theme/tokens.dart';

/// [child] given its stable test id when [id] is set (`TrustIds.*`, given by the screen).
Widget kitId(String? id, Widget child) => id == null ? child : TrustId(id, child: child);

/// The fill and edge of a quiet control that stands straight on the ground, not on a card
/// (Home's Send and Receive, the status pill, a chip under the balance). Dark: the quiet fill
/// over a card's, a step above the ground, with no edge. Light: a card's white panel with its
/// warm hairline, since the quiet fill over white is a grey slab on the warm paper. Either way
/// it is as opaque as a card, so the ground's hex does not show through under the words.
({Color fill, Color? edge}) kitGroundQuiet(BuildContext context) {
  final t = context.tokens;
  return Theme.of(context).brightness == Brightness.dark ? (fill: Color.alphaBlend(t.fill, t.group), edge: null) : (fill: t.group, edge: t.hair);
}

/// A tap target that keeps the part's own look: no Material ripple box, a soft press tint.
class KitPress extends StatelessWidget {
  const KitPress({
    super.key,
    required this.onTap,
    required this.child,
    this.radius = 0,
    this.semanticsLabel,
    this.button = true,
    this.onLongPress,
  });

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget child;
  final double radius;
  final String? semanticsLabel;
  final bool button;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Semantics(
      button: button && onTap != null,
      enabled: onTap != null,
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: r,
        child: InkWell(borderRadius: r, onTap: onTap, onLongPress: onLongPress, child: child),
      ),
    );
  }
}
