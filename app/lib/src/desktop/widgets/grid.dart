// SPDX-License-Identifier: Apache-2.0
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/tokens.dart';

/// The two columns of a page that pairs what it acts on with a side column (Receive and its
/// other ways, Send and its Summary; docs/desktop-ui.md, Two-column pages): [main] on the left
/// at 7 of 12, [side] on the right at 5 of 12, [Sp.col] apart. Both start on one line and
/// keep their own height. The page caps its content at [Max.columns].
class PageColumns extends StatelessWidget {
  const PageColumns({super.key, required this.main, required this.side});

  final Widget main;
  final Widget side;

  static const _mainFlex = 7;
  static const _sideFlex = 5;

  /// The side column's width in a row [width] wide.
  static double sideWidth(double width) => (width - Sp.col) * _sideFlex / (_mainFlex + _sideFlex);

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(flex: _mainFlex, child: main),
      SizedBox(width: Sp.col),
      Expanded(flex: _sideFlex, child: side),
    ],
  );
}

/// Two panels side by side as one unit: [main] takes
/// the width left over, [side] is [sideWidth] wide, [gap] apart ([Sp.col] by default). Both get
/// the taller one's height, so they share their top and bottom edges.
///
/// Under a bounded height (a page that hands its height down, `EPage(scroll: false)`) the unit
/// is at most that tall: each child sizes itself up to it (a panel taller than that scrolls
/// inside itself, `EPanel(scroll: true)`), then both are stretched to the taller. Under an
/// unbounded height (inside a scrolling page) the children must size themselves without a
/// [Flexible].
class PanelRow extends MultiChildRenderObjectWidget {
  PanelRow({super.key, required Widget main, required Widget side, required this.sideWidth, this.gap, this.maxSideFraction = 1}) : super(children: [main, side]);

  final double sideWidth;
  final double? gap;

  /// The side never takes more than this share of the row (a large interface scale on a small
  /// window), so the main column keeps room for its rows.
  final double maxSideFraction;

  @override
  RenderPanelRow createRenderObject(BuildContext context) => RenderPanelRow(sideWidth, gap ?? Sp.col, Directionality.of(context), maxSideFraction);

  @override
  void updateRenderObject(BuildContext context, RenderPanelRow renderObject) {
    renderObject
      ..sideWidth = sideWidth
      ..gap = gap ?? Sp.col
      ..textDirection = Directionality.of(context)
      ..maxSideFraction = maxSideFraction;
  }
}

class _PanelRowData extends ContainerBoxParentData<RenderBox> {}

class RenderPanelRow extends RenderBox with ContainerRenderObjectMixin<RenderBox, _PanelRowData>, RenderBoxContainerDefaultsMixin<RenderBox, _PanelRowData> {
  RenderPanelRow(this._sideWidth, this._gap, this._textDirection, this._maxSideFraction);
  double _sideWidth;
  set sideWidth(double v) {
    if (v == _sideWidth) return;
    _sideWidth = v;
    markNeedsLayout();
  }

  double _gap;
  set gap(double v) {
    if (v == _gap) return;
    _gap = v;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection v) {
    if (v == _textDirection) return;
    _textDirection = v;
    markNeedsLayout();
  }

  double _maxSideFraction;
  set maxSideFraction(double v) {
    if (v == _maxSideFraction) return;
    _maxSideFraction = v;
    markNeedsLayout();
  }

  RenderBox get _main => firstChild!;
  RenderBox get _side => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PanelRowData) child.parentData = _PanelRowData();
  }

  /// The side's width in a row [width] wide (whole pixels).
  double _sideOf(double width) => width.isFinite ? math.min(_sideWidth, (width * _maxSideFraction).floorToDouble()) : _sideWidth;
  double _mainOf(double width) => math.max(0, width - _sideOf(width) - _gap);

  @override
  double computeMinIntrinsicWidth(double height) => _main.getMinIntrinsicWidth(height) + _gap + _sideWidth;

  @override
  double computeMaxIntrinsicWidth(double height) => _main.getMaxIntrinsicWidth(height) + _gap + _sideWidth;

  @override
  double computeMinIntrinsicHeight(double width) => math.max(_main.getMinIntrinsicHeight(_mainOf(width)), _side.getMinIntrinsicHeight(_sideOf(width)));

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(_main.getMaxIntrinsicHeight(_mainOf(width)), _side.getMaxIntrinsicHeight(_sideOf(width)));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final w = constraints.maxWidth;
    final mainW = _mainOf(w);
    final sideW = _sideOf(w);
    final m = _main.getDryLayout(BoxConstraints(minWidth: mainW, maxWidth: mainW, maxHeight: constraints.maxHeight));
    final s = _side.getDryLayout(BoxConstraints(minWidth: sideW, maxWidth: sideW, maxHeight: constraints.maxHeight));
    return constraints.constrain(Size(w, math.max(m.height, s.height)));
  }

  @override
  void performLayout() {
    assert(constraints.hasBoundedWidth, 'PanelRow needs a bounded width');
    final w = constraints.maxWidth;
    final mainW = _mainOf(w);
    final sideW = _sideOf(w);
    final cap = constraints.maxHeight;
    // First pass: each at its own height, up to the cap.
    _main.layout(BoxConstraints(minWidth: mainW, maxWidth: mainW, maxHeight: cap), parentUsesSize: true);
    _side.layout(BoxConstraints(minWidth: sideW, maxWidth: sideW, maxHeight: cap), parentUsesSize: true);
    final h = constraints.constrainHeight(math.max(_main.size.height, _side.size.height));
    // Second pass: the shorter one stretched to the taller. At least that tall rather than
    // exactly, so the column stays no relayout boundary: when its content grows (an error line
    // in a form), this row measures both again.
    if (_main.size.height != h) _main.layout(BoxConstraints(minWidth: mainW, maxWidth: mainW, minHeight: h, maxHeight: cap), parentUsesSize: true);
    if (_side.size.height != h) _side.layout(BoxConstraints(minWidth: sideW, maxWidth: sideW, minHeight: h, maxHeight: cap), parentUsesSize: true);
    final ltr = _textDirection == TextDirection.ltr;
    (_main.parentData! as _PanelRowData).offset = Offset(ltr ? 0 : w - mainW, 0);
    (_side.parentData! as _PanelRowData).offset = Offset(ltr ? w - sideW : 0, 0);
    size = Size(w, h);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);
}
