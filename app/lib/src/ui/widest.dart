// SPDX-License-Identifier: Apache-2.0
/// A control as wide as the widest of the faces it can take (Copy, Copied, Not copied), so
/// nothing beside it moves when its label changes. The faces are laid out to measure and
/// nothing more: never painted, never hit, never read by a screen reader, and offstage for
/// finders in tests. The phone's copy parts and the desktop's `ECopyButton` use it.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// [child], laid out at the size of the largest of [room] (each of its faces). [child] fills
/// that size; give [room] the faces with no press and no focus.
class Widest extends MultiChildRenderObjectWidget {
  Widest({super.key, required Widget child, required List<Widget> room}) : super(children: [child, ...room]);

  @override
  MultiChildRenderObjectElement createElement() => _WidestElement(this);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWidest();
}

class _WidestElement extends MultiChildRenderObjectElement {
  _WidestElement(super.widget);

  @override
  void debugVisitOnstageChildren(ElementVisitor visitor) {
    // Only the control is on stage; the faces in its room are measures.
    var first = true;
    visitChildren((child) {
      if (first) visitor(child);
      first = false;
    });
  }
}

class _WidestData extends ContainerBoxParentData<RenderBox> {}

class _RenderWidest extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _WidestData>, RenderBoxContainerDefaultsMixin<RenderBox, _WidestData> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _WidestData) child.parentData = _WidestData();
  }

  /// The faces to measure: the room, or the control itself when there is none.
  Iterable<RenderBox> get _faces sync* {
    final first = firstChild;
    if (first == null) return;
    var face = childAfter(first);
    if (face == null) {
      yield first;
      return;
    }
    while (face != null) {
      yield face;
      face = childAfter(face);
    }
  }

  Size _room(BoxConstraints constraints, Size Function(RenderBox face, BoxConstraints loose) measure) {
    final loose = constraints.loosen();
    var width = 0.0;
    var height = 0.0;
    for (final face in _faces) {
      final size = measure(face, loose);
      width = math.max(width, size.width);
      height = math.max(height, size.height);
    }
    return constraints.constrain(Size(width, height));
  }

  @override
  void performLayout() {
    size = _room(constraints, (face, loose) {
      face.layout(loose, parentUsesSize: true);
      return face.size;
    });
    firstChild?.layout(BoxConstraints.tight(size));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _room(constraints, (face, loose) => face.getDryLayout(loose));

  double _widest(double Function(RenderBox face) measure) => _faces.fold(0, (m, face) => math.max(m, measure(face)));

  @override
  double computeMinIntrinsicWidth(double height) => _widest((f) => f.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) => _widest((f) => f.getMaxIntrinsicWidth(height));

  @override
  double computeMinIntrinsicHeight(double width) => _widest((f) => f.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) => _widest((f) => f.getMaxIntrinsicHeight(width));

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => firstChild?.getDistanceToActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = firstChild;
    if (child != null) context.paintChild(child, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => firstChild?.hitTest(result, position: position) ?? false;

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    final child = firstChild;
    if (child != null) visitor(child);
  }
}
