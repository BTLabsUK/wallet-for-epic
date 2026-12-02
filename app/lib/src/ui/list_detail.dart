// SPDX-License-Identifier: Apache-2.0
/// A list and the page a row opens, side by side where the shell's body has two panes
/// (docs/design/adaptive-layout.md). With one pane nothing changes: the list fills the body and
/// a row pushes its page over the shell, as on a phone.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'phone_motion.dart';

/// [list] with the page it opens beside it. With no [PaneSplit] it is [list] alone. With one,
/// [list] is the first pane and the second holds the page a row opened with [openDetail], in a
/// navigator of its own (what that page pushes stays in the pane), or [placeholder] while
/// nothing is open. When the split goes with a page open, the page moves over the shell as a
/// full-screen route.
class ListDetail extends StatefulWidget {
  const ListDetail({super.key, required this.list, required this.placeholder});

  final Widget list;
  final Widget placeholder;

  @override
  State<ListDetail> createState() => ListDetailState();
}

class ListDetailState extends State<ListDetail> {
  /// The list keeps its state when the split comes or goes.
  final _list = GlobalKey();
  final _pane = GlobalKey<NavigatorState>();

  /// The page on show in the pane, and its turn: a page opened later is a new page.
  WidgetBuilder? _open;
  int _turn = 0;
  Completer<void>? _closed;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_open != null && PaneSplit.of(context) == null) _moveOut();
  }

  @override
  void dispose() {
    _closed?.complete();
    super.dispose();
  }

  /// The system's back: the pane's top page leaves (the opened page last). False when the pane
  /// has nothing to close.
  bool back() {
    final pane = _pane.currentState;
    if (pane == null || !pane.canPop()) return false;
    unawaited(pane.maybePop());
    return true;
  }

  Future<void> _show(WidgetBuilder builder) {
    _closed?.complete();
    final closed = _closed = Completer<void>();
    setState(() {
      _open = builder;
      _turn++;
    });
    return closed.future;
  }

  /// Shows the page [builder] makes in the second pane, in place of the one there, and says
  /// so. With one pane it does nothing and says false: the caller opens the page over the shell.
  bool show(WidgetBuilder builder) {
    if (PaneSplit.of(context) == null) return false;
    unawaited(_show(builder));
    return true;
  }

  void _close() {
    if (_open == null) return;
    setState(() => _open = null);
    _closed?.complete();
    _closed = null;
  }

  /// The split went (the window narrowed, the phone folded): the open page goes on over the
  /// shell, there at once. What it had pushed inside the pane is dropped.
  void _moveOut() {
    final builder = _open!, closed = _closed;
    _open = null;
    _closed = null;
    final navigator = Navigator.of(context);
    // After this frame: no route is pushed during a build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!navigator.mounted) {
        closed?.complete();
        return;
      }
      unawaited(navigator.push<void>(_MovedRoute(builder)).whenComplete(() => closed?.complete()));
    });
  }

  @override
  Widget build(BuildContext context) {
    final split = PaneSplit.of(context) != null;
    final list = _ListScope(key: _list, pane: split ? this : null, child: widget.list);
    if (!split) return list;
    final open = _open;
    return SplitPanes(
      first: list,
      // A semantics container of its own around the pane. Each of its routes has a barrier that
      // blocks the semantics of what was painted before it in the same container. Without this
      // node that is the list, and a screen reader cannot reach the list in two panes.
      second: Semantics(
        container: true,
        child: Navigator(
          key: _pane,
          pages: [
            // Blank under an open page, so a page that replaces another fades in over nothing.
            _PanePage(key: const ValueKey('placeholder'), builder: (_) => open == null ? widget.placeholder : const SizedBox.shrink()),
            if (open != null) _PanePage(key: ValueKey(_turn), builder: open, detail: true),
          ],
          onDidRemovePage: (page) {
            if (page.key == ValueKey(_turn)) _close();
          },
        ),
      ),
    );
  }
}

/// Opens the page [builder] makes. From a row of a [ListDetail]'s list shown in two panes, the
/// page takes the second pane in place of the one there. From anywhere else (one pane, a page
/// inside the second pane, a screen outside the lists) it is pushed on [context]'s navigator.
/// Completes when the page has closed or another took its place.
Future<void> openDetail(BuildContext context, WidgetBuilder builder) {
  final pane = context.getInheritedWidgetOfExactType<_ListScope>()?.pane;
  return pane != null ? pane._show(builder) : Navigator.of(context).push<void>(MaterialPageRoute<void>(builder: builder));
}

/// Whether [context] is on the page a [ListDetail] shows beside its list. The list is that
/// page's way back, so its header shows no back link.
bool isPaneRoot(BuildContext context) {
  final page = ModalRoute.settingsOf(context);
  return page is _PanePage && page.detail;
}

/// Marks the list side of a [ListDetail]; [pane] is set while the body has two panes.
class _ListScope extends InheritedWidget {
  const _ListScope({super.key, required this.pane, required super.child});

  final ListDetailState? pane;

  // Read when a row is pressed, never depended on.
  @override
  bool updateShouldNotify(_ListScope old) => false;
}

/// A page of the second pane: the placeholder, or the opened page ([detail]).
class _PanePage extends Page<void> {
  const _PanePage({required LocalKey super.key, required this.builder, this.detail = false});

  final WidgetBuilder builder;
  final bool detail;

  @override
  Route<void> createRoute(BuildContext context) => _PaneRoute(this);
}

/// Fades in: the page appears in its place beside the list, it does not travel.
class _PaneRoute extends PageRoute<void> {
  _PaneRoute(_PanePage page) : super(settings: page);

  @override
  Duration get transitionDuration => PhoneMotion.of(PhoneMotion.pop);

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      (settings as _PanePage).builder(context);

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) =>
      FadeTransition(opacity: animation, child: child);
}

/// The route of a page that left its pane: it was on show already, so it does not animate in.
class _MovedRoute extends MaterialPageRoute<void> {
  _MovedRoute(WidgetBuilder builder) : super(builder: builder);

  @override
  Duration get transitionDuration => Duration.zero;
}
