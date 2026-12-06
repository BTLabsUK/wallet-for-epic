// SPDX-License-Identifier: Apache-2.0
import 'package:material_ui/material_ui.dart';

import '../../ui/steady_selection.dart' show SteadySelection;
import '../theme/tokens.dart';

/// Shows [child] when [open]; animates height and opacity together, symmetrically.
///
/// Opening and closing each take [Motion.expand], measured from the state change: ease-out
/// opening, ease-in closing. The fade starts [Motion.fadeLag] ms after the height on the way
/// in and ends that much before it on the way out, so the content never pops. With
/// `MediaQuery.disableAnimations` the widget swaps in one frame, both ways. The child stays
/// mounted while closing (the size transition needs it) and is [Offstage] once fully closed,
/// so it takes no focus and no semantics, and its own animations stop ([TickerMode]).
class ExpandFade extends StatefulWidget {
  const ExpandFade({super.key, required this.open, required this.child, this.reveal = false});

  final bool open;
  final Widget child;

  /// Once open, scrolls the enclosing scroll views just enough to show the whole panel: a
  /// choice that opens under the fold of a card's scroll area is otherwise never seen.
  final bool reveal;

  @override
  State<ExpandFade> createState() => _ExpandFadeState();
}

class _ExpandFadeState extends State<ExpandFade> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Motion.expand,
    reverseDuration: Motion.expand,
    value: widget.open ? 1 : 0,
  );
  // A reverse curve is applied to the controller's value (1 → 0), not to elapsed time, so
  // the time-domain "ease-in while closing" is the flipped curve. The fade's interval is in
  // value space too: on the way out it must reach 0 at value fadeLag/240, i.e. 40 ms before
  // the height does.
  late final Animation<double> _size = CurvedAnimation(
    parent: _c,
    curve: Motion.easeOut,
    reverseCurve: Motion.easeIn.flipped,
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _c,
    curve: Interval(_lag, 1, curve: Motion.easeOut),
    reverseCurve: Interval(_lag, 1, curve: Motion.easeIn.flipped),
  );
  static final double _lag = Motion.fadeLag / Motion.expand.inMilliseconds;

  @override
  void didUpdateWidget(ExpandFade old) {
    super.didUpdateWidget(old);
    if (old.open == widget.open) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = widget.open ? 1 : 0;
      if (widget.open && widget.reveal) _revealAfterLayout(instant: true);
    } else if (widget.open) {
      final opening = _c.forward();
      if (widget.reveal) opening.then((_) => _revealAfterLayout(instant: false));
    } else {
      _c.reverse();
    }
  }

  /// After the frame that lays the panel out at its full height: the controller completes
  /// before that layout, and a measure then falls short by the last step of the animation.
  void _revealAfterLayout({required bool instant}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.open) return;
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: instant ? Duration.zero : Dur.base,
        curve: Motion.easeOut,
      );
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// The folded content stays laid out (Offstage), so its text would still answer a drag over
  /// whatever is drawn in its place: a closed panel leaves the page's selection (selectable.dart)
  /// and an open one joins it, through one container that is never remounted.
  final _selection = StaticSelectionContainerDelegate();

  @override
  void dispose() {
    _selection.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registrar = SelectionContainer.maybeOf(context);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => Offstage(
        offstage: _c.isDismissed,
        // Offstage alone keeps the folded controls in the Tab order; a closing panel leaves
        // the Tab order and the semantics tree at once.
        child: ExcludeFocus(
          excluding: !widget.open,
          child: ExcludeSemantics(
            excluding: !widget.open,
            child: TickerMode(enabled: !_c.isDismissed, child: child!),
          ),
        ),
      ),
      child: SizeTransition(
        sizeFactor: _size,
        // Pinned at the top while the height changes.
        alignment: AlignmentDirectional.topStart,
        child: FadeTransition(
          opacity: _fade,
          child: widget.open && registrar != null
              ? SelectionContainer(registrar: registrar, delegate: _selection, child: SteadySelection(child: widget.child))
              : SelectionContainer.disabled(child: widget.child),
        ),
      ),
    );
  }
}
