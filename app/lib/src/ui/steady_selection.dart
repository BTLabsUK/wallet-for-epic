// SPDX-License-Identifier: Apache-2.0
import 'dart:async' show scheduleMicrotask;

import 'package:flutter/rendering.dart' show Selectable, SelectionRegistrar;
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:material_ui/material_ui.dart';

/// Keeps a text that changes under a selection from breaking the selection container above it.
///
/// Every [Text] under a [SelectionArea] is a small selection container of its own. When its words
/// change it is empty until Flutter adds the new words back in a post-frame callback. A selection
/// event that reaches it in that moment (the auto-scroll of a drag selection runs from a
/// post-frame callback) makes it leave its parent container's list there and then. Flutter (3.47
/// to 3.50 at least) clears a container's children in a for-in loop over that list, so it threw
/// "Concurrent modification during iteration" from `handleClearSelection`.
///
/// This puts [child] under a registrar that passes everything to the container above, except that
/// a child leaving during post-frame callbacks leaves just after the frame, or not at all if it
/// came back in the meantime. Used under every scroller ([SteadySelectionScrollBehavior]) and
/// under the app's own selection containers.
class SteadySelection extends StatefulWidget {
  const SteadySelection({super.key, required this.child});

  final Widget child;

  @override
  State<SteadySelection> createState() => _SteadySelectionState();
}

class _SteadySelectionState extends State<SteadySelection> {
  _SteadyRegistrar? _registrar;

  @override
  Widget build(BuildContext context) {
    final parent = SelectionContainer.maybeOf(context);
    if (parent == null) return widget.child;
    if (_registrar?.parent != parent) _registrar = _SteadyRegistrar(parent);
    return SelectionRegistrarScope(registrar: _registrar!, child: widget.child);
  }
}

class _SteadyRegistrar implements SelectionRegistrar {
  _SteadyRegistrar(this.parent);

  final SelectionRegistrar parent;
  final _leaving = <Selectable>{};

  @override
  void add(Selectable selectable) {
    if (_leaving.remove(selectable)) return; // never left the parent
    parent.add(selectable);
  }

  @override
  void remove(Selectable selectable) {
    if (SchedulerBinding.instance.schedulerPhase != SchedulerPhase.postFrameCallbacks) {
      _leaving.remove(selectable);
      parent.remove(selectable);
      return;
    }
    if (!_leaving.add(selectable)) return;
    scheduleMicrotask(() {
      if (_leaving.remove(selectable)) parent.remove(selectable);
    });
  }
}

/// The stock scroll behaviour with every scroller's content in a [SteadySelection].
class SteadySelectionScrollBehavior extends MaterialScrollBehavior {
  const SteadySelectionScrollBehavior();

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) =>
      super.buildOverscrollIndicator(context, SteadySelection(child: child), details);
}
