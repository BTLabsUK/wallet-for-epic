// SPDX-License-Identifier: Apache-2.0
/// The phone app on mid-size screens (docs/design/adaptive-layout.md): width classes read from
/// the window, the content column's width, and where the shell's body splits into two panes.
///
/// Rules: a screen never reads orientation or device type, only [WidthClass.of]. A pane is a
/// window: [SplitPanes] gives each pane its own size, insets and display features, so a screen
/// shown in a pane lays out as it does on a phone of that size. Below [WidthClass.mediumMin]
/// nothing here changes a thing.
library;

import 'dart:math' as math;
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:material_ui/material_ui.dart';

/// How wide the window is: compact (a phone), medium (a small tablet, the iPhone Duo's inner
/// display upright), expanded (a tablet on its side, a large tablet, the Duo's inner display
/// on its side).
enum WidthClass {
  compact,
  medium,
  expanded;

  /// The narrowest medium window, in logical pixels.
  static const double mediumMin = 600;

  /// The narrowest expanded window, in logical pixels.
  static const double expandedMin = 840;

  static WidthClass forWidth(double width) => width >= expandedMin
      ? expanded
      : width >= mediumMin
      ? medium
      : compact;

  /// The class of the window [context] lays out in (a pane's own size inside [SplitPanes]).
  static WidthClass of(BuildContext context) =>
      forWidth(MediaQuery.sizeOf(context).width);

  /// The shell shows the side rail in place of the bottom tab bar.
  bool get rail => this != compact;
}

/// The widest a column of content gets: forms, flows, lists. The phone layout's 600 cap.
const double contentMaxWidth = 600;

/// The space between two panes; a hinge or fold wider than this is the space itself.
const double paneGutter = 24;

/// The narrowest pane worth showing; a split that would leave less falls back to the middle.
const double paneMinWidth = 320;

/// The narrowest safe-area inset on one side that counts as a system side column.
const double sideColumnMin = 44;

/// A column the system keeps on one side of the window: the iPhone Duo's outer display and its
/// inner display on its side put the status bar and the camera there, and Apple's guidelines
/// put the app's tab bar and navigation there too. Read from the safe-area insets alone: one
/// side inset at least [sideColumnMin] and that much wider than the other side. An iPhone on
/// its side (both sides inset) and a phone upright have none.
@immutable
class SideColumn {
  const SideColumn._(this.right, this.width);

  /// The column is on the right edge of the window (in any language).
  final bool right;

  /// Its width: the inset on that side.
  final double width;

  static SideColumn? forPadding(EdgeInsets padding) {
    final l = padding.left, r = padding.right;
    if (r - l >= sideColumnMin) return SideColumn._(true, r);
    if (l - r >= sideColumnMin) return SideColumn._(false, l);
    return null;
  }

  /// The side column of [context]'s window, from its padding.
  static SideColumn? of(BuildContext context) =>
      forPadding(MediaQuery.paddingOf(context));

  @override
  bool operator ==(Object other) =>
      other is SideColumn && other.right == right && other.width == width;

  @override
  int get hashCode => Object.hash(right, width);
}

/// The shell shows the side rail: at medium and expanded widths, and in a system side column
/// at any width (the iPhone Duo's outer display is compact).
bool showsRail(BuildContext context) =>
    WidthClass.of(context).rail || SideColumn.of(context) != null;

/// [child] at most [contentMaxWidth] wide, in the middle of what it gets, with its own height.
/// For chrome that runs edge to edge on a phone (a flow's header, a step strip, a tab title) so
/// it lines up with the content under it. On a compact window it returns [child] untouched.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (WidthClass.of(context) == WidthClass.compact) return child;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: contentMaxWidth),
        child: child,
      ),
    );
  }
}

/// Where the shell's body splits into two panes: the [first] and [second] pane's rectangles in
/// window coordinates, side by side ([axis] horizontal) or one above the other (vertical, a
/// horizontal fold). [first] is the start pane (left in a left-to-right language).
@immutable
class PaneSplit {
  const PaneSplit({
    required this.axis,
    required this.first,
    required this.second,
  });

  final Axis axis;
  final Rect first;
  final Rect second;

  /// The split for a body at [body] (window coordinates; the rail and the start inset left
  /// out) in a [window]-sized window, or null for one pane.
  ///
  /// A hinge or a half-opened fold that crosses the body splits it there, at any width but
  /// compact. Otherwise an expanded window splits at the window's middle, so on a device that
  /// folds without saying so (the iPhone Duo today) the gutter still sits on the fold.
  static PaneSplit? forBody({
    required Rect body,
    required Size window,
    required List<DisplayFeature> features,
    required TextDirection direction,
  }) {
    final width = WidthClass.forWidth(window.width);
    if (width == WidthClass.compact) return null;
    for (final f in features) {
      if (f.type == DisplayFeatureType.cutout) continue;
      final flat = f.state != DisplayFeatureState.postureHalfOpened;
      if (f.bounds.shortestSide <= 0 && flat) continue;
      final b = f.bounds;
      if (b.height >= b.width) {
        // An upright hinge: side by side.
        final half = math.max(b.width, paneGutter) / 2;
        final a = b.center.dx - half, z = b.center.dx + half;
        if (a - body.left < paneMinWidth || body.right - z < paneMinWidth) {
          continue;
        }
        return _sideBySide(body, a, z, direction);
      }
      // A level fold (the Duo's inner display upright, half open): one pane above the other.
      final half = math.max(b.height, paneGutter) / 2;
      final a = b.center.dy - half, z = b.center.dy + half;
      if (a - body.top < paneMinWidth || body.bottom - z < paneMinWidth) {
        continue;
      }
      return PaneSplit(
        axis: Axis.vertical,
        first: Rect.fromLTRB(body.left, body.top, body.right, a),
        second: Rect.fromLTRB(body.left, z, body.right, body.bottom),
      );
    }
    if (width != WidthClass.expanded) return null;
    var mid = window.width / 2;
    if (mid - paneGutter / 2 - body.left < paneMinWidth ||
        body.right - mid - paneGutter / 2 < paneMinWidth) {
      mid = body.center.dx;
    }
    return _sideBySide(
      body,
      mid - paneGutter / 2,
      mid + paneGutter / 2,
      direction,
    );
  }

  static PaneSplit _sideBySide(
    Rect body,
    double a,
    double z,
    TextDirection direction,
  ) {
    final left = Rect.fromLTRB(body.left, body.top, a, body.bottom);
    final right = Rect.fromLTRB(z, body.top, body.right, body.bottom);
    return direction == TextDirection.ltr
        ? PaneSplit(axis: Axis.horizontal, first: left, second: right)
        : PaneSplit(axis: Axis.horizontal, first: right, second: left);
  }

  /// The split the shell set for [context]'s body, or null for one pane.
  static PaneSplit? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PaneSplitScope>()?.split;

  @override
  bool operator ==(Object other) =>
      other is PaneSplit &&
      other.axis == axis &&
      other.first == first &&
      other.second == second;

  @override
  int get hashCode => Object.hash(axis, first, second);
}

/// Set by the shell around its body: the body's rectangle in the window and its [split].
class PaneSplitScope extends InheritedWidget {
  const PaneSplitScope({
    super.key,
    required this.body,
    required this.split,
    required super.child,
  });

  final Rect body;
  final PaneSplit? split;

  @override
  bool updateShouldNotify(PaneSplitScope old) =>
      old.body != body || old.split != split;
}

/// Two screens in the shell's body, split where [PaneSplit.of] says; with no split, [first]
/// alone. Fills the body. Each pane gets a [MediaQuery] of its own: its size, the insets on its
/// outer edges only, the display features inside it. So a screen in a pane, its sheets and its
/// own [WidthClass.of] behave as on a phone that size.
class SplitPanes extends StatelessWidget {
  const SplitPanes({super.key, required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PaneSplitScope>();
    final split = scope?.split;
    if (scope == null || split == null) return first;
    final media = MediaQuery.of(context);
    Widget pane(Rect at, Widget child) => Positioned.fromRect(
      rect: at.shift(-scope.body.topLeft),
      child: MediaQuery(
        data: media.removeDisplayFeatures(at).copyWith(size: at.size),
        child: child,
      ),
    );
    return Stack(
      children: [pane(split.first, first), pane(split.second, second)],
    );
  }
}
