// SPDX-License-Identifier: Apache-2.0
library;

import 'dart:math' as math;
import 'dart:ui' show DisplayFeatureType;

import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../adaptive.dart';
import '../theme/brand.dart';
import '../theme/tokens.dart';
import 'kit_connection_dot.dart';
import 'kit_status_pill.dart';
import 'kit_support.dart';
import 'kit_tab_bar.dart';
import 'kit_tokens.dart';

/// The side rail of the phone shell on a medium or expanded window, in place of the
/// [KitTabBar] and with its parts: the Epic mark, the raised Scan button, the four tabs of
/// [items] (glyph over word, the [selected] one gold) and, at the foot, [status] (a
/// [KitRailStatus]). It stands at the start edge, [width] wide plus the safe-area inset there,
/// and scrolls when the window is too short for it.
///
/// Where the system keeps a [SideColumn] (the iPhone Duo), the rail stands inside it, on its
/// side in any language and as wide as it: no mark, and the parts at the foot, so the top stays
/// clear for the system's status bar and camera.
class KitRail extends StatelessWidget {
  const KitRail({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.onScan,
    required this.scanLabel,
    this.scanId,
    this.status,
  });

  final List<KitTabItem> items;
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onScan;
  final String scanLabel;
  final String? scanId;
  final Widget? status;

  /// The rail without the inset of the edge it stands at.
  static const double width = 80;

  /// The rail stands at the window's right edge: the system's side column when there is one,
  /// else the start edge. Read where the window's insets are whole.
  static bool onRight(BuildContext context) =>
      SideColumn.of(context)?.right ?? Directionality.of(context) == TextDirection.rtl;

  /// The room the rail takes at its edge: the side column, or [width] plus the inset there.
  /// Read where the window's insets are whole.
  static double extent(BuildContext context) {
    final column = SideColumn.of(context);
    if (column != null) return math.max(column.width, width);
    final inset = MediaQuery.paddingOf(context);
    return width + (onRight(context) ? inset.right : inset.left);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final inset = MediaQuery.paddingOf(context);
    final column = SideColumn.of(context);
    final right = onRight(context);
    final hair = BorderSide(color: t.hair);
    // The column's inset is the rail's own room; at the start edge the inset is added.
    final room = extent(context);
    final pad = column == null ? room - width : 0.0;
    var top = inset.top;
    if (column != null) {
      // A camera the system reports inside the column (flutter/flutter#193025): stay under it.
      final edge = right ? MediaQuery.sizeOf(context).width - column.width : column.width;
      for (final f in MediaQuery.displayFeaturesOf(context)) {
        if (f.type == DisplayFeatureType.cutout && (f.bounds.center.dx > edge) == right) top = math.max(top, f.bounds.bottom);
      }
    }
    // The tab bar's surface, with the hairline on the body's side.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.bg.withValues(alpha: 0.84),
        border: Border(left: right ? hair : BorderSide.none, right: right ? BorderSide.none : hair),
      ),
      child: Padding(
        padding: EdgeInsets.only(left: right ? 0 : pad, right: right ? pad : 0, top: top, bottom: inset.bottom),
        child: SizedBox(
          width: room - pad,
          child: CustomScrollView(
            slivers: [
              // As tall as the window when it fits (the status at the foot), scrolling when not.
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 14),
                    if (column == null) ...[
                      Semantics(
                        label: context.l10n.shellTitle,
                        image: true,
                        excludeSemantics: true,
                        child: const Center(child: EpicMark(size: 26)),
                      ),
                      const SizedBox(height: 18),
                    ] else
                      const Spacer(),
                    KitScanButton(onTap: onScan, label: scanLabel, id: scanId, top: 0),
                    const SizedBox(height: 8),
                    for (var i = 0; i < items.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: KitTab(item: items[i], selected: i == selected, onTap: () => onSelect(i)),
                      ),
                    if (column == null) const Spacer(),
                    ?status,
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The connection state at the foot of the [KitRail]: what the [KitStatusPill] says, stacked to
/// fit the rail. The dot over the state's [label]; off Normal the mode's glyph [modeMark]
/// stands before the dot, and a mode that connects to nothing ([showState] false) shows the
/// glyph alone. A screen reader hears the pill's words. [onTap] opens the connections sheet.
class KitRailStatus extends StatelessWidget {
  const KitRailStatus({
    super.key,
    required this.ready,
    this.connecting = false,
    required this.label,
    required this.onTap,
    this.modeMark,
    this.modeName,
    this.showState = true,
    this.semanticsId,
  });

  final bool ready;

  /// The first connection is on its way: blue dot, plain word.
  final bool connecting;
  final String label;
  final VoidCallback onTap;
  final IconData? modeMark;
  final String? modeName;
  final bool showState;
  final String? semanticsId;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final mode = modeMark != null && modeName != null;
    return kitId(
      semanticsId,
      Semantics(
        button: true,
        label: !mode ? label : (showState ? '$modeName, $label' : modeName!),
        excludeSemantics: true,
        onTap: onTap,
        child: KitPress(
          onTap: onTap,
          button: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Kit.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // The dot's halo reaches 3 past it; the row is as tall as the glyph either way.
                  SizedBox(
                    height: KitStatusPill.modeMarkSize,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (mode) Icon(modeMark, size: KitStatusPill.modeMarkSize, color: t.dim),
                        if (mode && showState) const SizedBox(width: 8),
                        if (showState) KitConnectionDot(ready: ready, connecting: connecting),
                      ],
                    ),
                  ),
                  if (showState) ...[
                    const SizedBox(height: 5),
                    Text(
                      label,
                      style: KitType.tabLabel.copyWith(color: ready || connecting ? t.dim : t.warn),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
