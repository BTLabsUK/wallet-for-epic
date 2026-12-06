// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../trust_ids.dart';
import '../desk_l10n.dart';

import '../theme/icons.dart';
import '../theme/tokens.dart';
import '../../ui/theme/dialog_metrics.dart';
import '../../ui/notices.dart' show NoticeScope, NoticeScopeLine;
import '../../ui/steady_selection.dart' show SteadySelectionScrollBehavior;
import '../../ui/theme/epic1_mark.dart';
import 'buttons.dart';
import 'desk_notices.dart';
import 'modal.dart';
import 'selectable.dart';
import 'surfaces.dart';

export '../../ui/theme/dialog_metrics.dart' show DialogWidth, DialogMetrics;
export 'desk_notices.dart';

/// Opens an [EDialog] over a scrim. Returns what the dialog pops.
Future<T?> showEDialog<T>(BuildContext context, {required WidgetBuilder builder, bool dismissible = true}) =>
    showDialog<T>(context: context, barrierDismissible: dismissible, barrierColor: context.dc.scrim, builder: builder);

/// Opens an [EDrawer] from the end edge.
Future<T?> showEDrawer<T>(BuildContext context, {required WidgetBuilder builder}) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: true,
  barrierLabel: context.l10n.commonClose,
  barrierColor: context.dc.scrim,
  transitionDuration: Dur.slow,
  pageBuilder: (context, _, _) => Align(alignment: Alignment.centerRight, child: builder(context)),
  transitionBuilder: (context, anim, _, child) => FadeTransition(
    opacity: anim,
    child: SlideTransition(
      position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
      child: child,
    ),
  ),
);

/// The one desktop dialog, centred: Close in the corner, the [tone]'s mark (a ticked
/// tile with [icon], or the tone's glyph), the title, one sentence ([description]), the body at
/// the dialog's full width, the footer, and a strip that says what Esc and Enter do. The tone
/// also draws a hairline and a soft light at the top edge; neutral wears the brand gold.
///
/// The footer is laid out here, so call sites cannot drift: all buttons [EBtnSize.md] tall;
/// ghost and soft buttons show as the outlined secondary; a destructive [EBtnKind.danger]
/// keeps the outlined risk style and the filled primary comes last; only one primary is filled
/// (an earlier one shows as a secondary). The buttons share one row, the main one wider than
/// the others and last; past three, the first ones sit in a row above ([EModalButtons]).
/// Pass plain `EButton`s (secondary), one `EButton.primary` or `EButton(kind: danger)`;
/// their `size` is ignored here.
class EDialog extends StatelessWidget {
  const EDialog({
    super.key,
    required this.title,
    this.description,
    this.titleTrailing,
    this.icon,
    this.iconWidget,
    this.epic1Mark = false,
    this.tone = ETone.neutral,
    this.body,
    this.actions = const [],
    this.size = DialogWidth.standard,
    this.dismissible = true,
    this.foot,
    this.keys = const [],
    this.minBodyHeight,
    this.minFootHeight,
    this.fitBody,
  });

  /// The body is laid out in the room the window leaves it, without scrolling, while that room
  /// is at least this tall: a QR code sizes itself to the window, never under the scroll fade
  /// or below the fold. A shorter room scrolls it, without the fade.
  final double? fitBody;

  /// The body is at least this tall, so a flow of steps in one window keeps one size (the
  /// pairing window): the steps share it, and the body still scrolls when the window is short.
  final double? minBodyHeight;

  /// The buttons' area is at least this tall (buttons on top, room below), so a step with one
  /// row of buttons keeps the frame of a step whose footer stacks.
  final double? minFootHeight;

  /// More [EKeyHint]s for the strip, after Esc (a list's ↑ ↓, what Enter takes).
  final List<Widget> keys;

  final String title;

  /// Inline after the last word of the title (a verified check), wrapping with it.
  final Widget? titleTrailing;
  final String? description;
  final IconData? icon;

  /// A widget in the mark's place (a server's tile), instead of the glyph.
  final Widget? iconWidget;

  /// The epic1 mark on a plain tile in the mark's place ([EModalMark.epic1]).
  final bool epic1Mark;
  final ETone tone;
  final Widget? body;

  /// Pinned under the scrolling body, above the buttons: a field the dialog focuses (a
  /// password), so its focus never scrolls the body's first lines out of a short window.
  final Widget? foot;
  final List<Widget> actions;

  /// Standard or wide: the dialog widths are a fixed set.
  final DialogWidth size;

  /// The dialog's width at the current scale.
  double get width => switch (size) {
    DialogWidth.standard => 480.u,
    DialogWidth.wide => 600.u,
  };
  final bool dismissible;

  /// The tile's glyph when no [icon] is given.
  static IconData toneIcon(ETone tone) => tone.icon;


  /// What Enter does, for the key strip: the label of a primary that takes the focus when the
  /// dialog opens ([EButton.autofocus]); null when Enter belongs to a field or to nothing.
  String? get _enterLabel {
    for (final a in actions.reversed) {
      if (a is EButton && a.kind == EBtnKind.primary) return a.autofocus && a.onPressed != null ? a.label : null;
    }
    return null;
  }

  Widget _body(ModalMetrics m) => Padding(
    padding: EdgeInsets.fromLTRB(m.padX, m.bodyTop, m.padX, 0),
    child: minBodyHeight == null ? body : ConstrainedBox(constraints: BoxConstraints(minHeight: minBodyHeight!), child: body),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    final l = context.l10n;
    final m = ModalMetrics.of(context);
    final short = m.short;
    final padX = m.padX;
    final enter = _enterLabel;
    final strip = dismissible || enter != null || keys.isNotEmpty;
    final dialog = Dialog(
      backgroundColor: c.modal,
      insetPadding: EdgeInsets.all(Sp.x5),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Rad.lg),
        side: BorderSide(color: c.lineStrong),
      ),
      // The dialog's text is selectable and copyable (selectable.dart).
      child: DeskSelectable(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: Stack(
            children: [
              // The tone at the top edge: a hairline and a soft light under it. Painted once.
              ...modalGlow(context, tone),
              // The title and the buttons stay in view; the body scrolls between them when the
              // window is too short (a long message pushed Send off the screen; a short
              // window at a large scale must not overflow either, and a field scrolled into view
              // must not take the title with it).
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // A long description in a very short window scrolls by itself, never overflows.
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.4),
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(padX, m.padTop, padX, 0),
                        child: Column(
                          children: [
                            EModalMark(tone: tone, icon: icon ?? toneIcon(tone), short: short, epic1: epic1Mark, child: iconWidget),
                            // Room between the mark, the title and what follows, the same in every modal.
                            SizedBox(height: m.markGap),
                            Semantics(
                              header: true,
                              child: titleTrailing == null
                                  ? Epic1Text(title, style: ts.h2, textAlign: TextAlign.center)
                                  : Text.rich(
                                      TextSpan(
                                        text: title,
                                        children: [const TextSpan(text: ' '), WidgetSpan(alignment: PlaceholderAlignment.middle, child: titleTrailing!)],
                                      ),
                                      style: ts.h2,
                                      textAlign: TextAlign.center,
                                    ),
                            ),
                            if (description != null) ...[
                              SizedBox(height: Sp.x2),
                              ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: ModalMetrics.leadWidth),
                                child: Text(description!, style: ts.bodyDim, textAlign: TextAlign.center),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (body != null)
                    Flexible(
                      child: fitBody == null
                          ? SingleChildScrollView(child: _body(m))
                          : LayoutBuilder(
                              builder: (context, room) => room.maxHeight >= fitBody! + m.bodyTop
                                  ? _body(m)
                                  : ScrollConfiguration(behavior: const SteadySelectionScrollBehavior(), child: SingleChildScrollView(child: _body(m))),
                            ),
                    ),
                  if (foot != null) Padding(padding: EdgeInsets.fromLTRB(padX, Sp.x4, padX, 0), child: foot),
                  // What the user does in the dialog is answered here, never behind it.
                  NoticeScopeLine(skin: deskNoticeSkin(context), padding: EdgeInsets.fromLTRB(padX, Sp.x4, padX, 0)),
                  if (actions.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.fromLTRB(padX, m.footTop, padX, 0),
                      child: minFootHeight == null
                          ? EModalButtons(actions: actions)
                          : ConstrainedBox(constraints: BoxConstraints(minHeight: minFootHeight!), child: EModalButtons(actions: actions)),
                    ),
                  if (strip)
                    EModalKeys(
                      padX: m.padRaw,
                      short: short,
                      hints: [
                        if (dismissible) EKeyHint(keys: l.deskSetFrameEscKey, does: l.commonClose),
                        ...keys,
                        if (enter != null) EKeyHint(keys: l.deskSetSearchKeyEnter, does: enter),
                      ],
                    )
                  else
                    SizedBox(height: m.padEnd),
                ],
              ),
              if (dismissible)
                PositionedDirectional(
                  top: 10.u,
                  end: 10.u,
                  child: EIconButton(semanticsId: TrustIds.dialogClose, icon: EIcons.close, label: l.deskKitCloseEsc, tabStop: false, onPressed: () => Navigator.of(context).maybePop()),
                ),
            ],
          ),
        ),
      ),
    );
    final framed = NoticeScope(child: dialog);
    if (!dismissible) return framed;
    return _EscCloses(child: framed);
  }
}

/// A key and what it does, for the strip at a dialog's foot and wherever keys are named. One
/// run of text (the key as a chip inside it), so a button's own label stays the only plain text
/// with those words.
class EKeyHint extends StatelessWidget {
  const EKeyHint({super.key, required this.keys, required this.does});

  final String keys;
  final String does;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            // As wide as the key's name (a Container with an alignment would take the whole line).
            child: Container(
              constraints: BoxConstraints(minWidth: 20.u),
              height: 20.u,
              margin: EdgeInsetsDirectional.only(end: Sp.x1p5),
              padding: EdgeInsets.symmetric(horizontal: Sp.x1p5),
              decoration: BoxDecoration(
                color: c.s2,
                borderRadius: BorderRadius.circular(Rad.xs),
                border: Border(top: BorderSide(color: c.lineStrong), left: BorderSide(color: c.lineStrong), right: BorderSide(color: c.lineStrong), bottom: BorderSide(color: c.lineStrong, width: 2)),
              ),
              child: Center(widthFactor: 1, child: Text(keys, style: ts.mono(size: Fs.xs, color: c.dim, weight: FontWeight.w500))),
            ),
          ),
          TextSpan(text: does),
        ],
      ),
      style: ts.caption.copyWith(color: c.faint),
    );
  }
}

/// Esc closes a dialog that shows Close, also one opened with a barrier that does not dismiss
/// (a click outside must not lose the typing; Esc is deliberate). A PopScope in the dialog
/// still holds it while busy. With no field focused the dialog itself takes the focus, so Esc
/// reaches it.
class _EscCloses extends StatefulWidget {
  const _EscCloses({required this.child});

  final Widget child;

  @override
  State<_EscCloses> createState() => _EscClosesState();
}

class _EscClosesState extends State<_EscCloses> {
  final _node = FocusNode(debugLabel: 'dialog', skipTraversal: true);

  @override
  void initState() {
    super.initState();
    // After the dialog's own autofocus has had its turn.
    Future<void>.delayed(Duration.zero, () {
      if (mounted && !_node.hasFocus && (ModalRoute.of(context)?.isCurrent ?? false)) _node.requestFocus();
    });
    FocusManager.instance.addListener(_refocus);
  }

  /// When the focus falls back to nothing or to a scope around the dialog (a system window,
  /// such as the Save dialog, took it and gave it back; a focused control went away), the
  /// dialog takes it again so Esc and Tab still work. Focus inside the dialog or in a menu it
  /// opened is left alone.
  void _refocus() {
    if (!mounted || _node.hasFocus) return;
    final f = FocusManager.instance.primaryFocus;
    final lost = f == null || (f is FocusScopeNode && _node.ancestors.contains(f));
    if (!lost || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    scheduleMicrotask(() {
      if (mounted && !_node.hasFocus) _node.requestFocus();
    });
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_refocus);
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Actions(
    actions: {DismissIntent: CallbackAction<DismissIntent>(onInvoke: (_) => Navigator.of(context).maybePop())},
    child: Focus(focusNode: _node, child: widget.child),
  );
}

/// A side sheet: head with title and close, scrolling body, foot with actions.
class EDrawer extends StatelessWidget {
  const EDrawer({super.key, required this.title, required this.body, this.actions = const [], this._width});

  final String title;
  final Widget body;
  final List<Widget> actions;
  final double? _width;
  double get width => _width ?? 420.u;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    return NoticeScope(
      child: Material(
      color: c.s1,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: c.lineStrong)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: Ctl.topbar,
              padding: EdgeInsets.only(left: Sp.x6, right: Sp.x3),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: c.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(header: true, child: Text(title, style: context.ts.h3)),
                  ),
                  EIconButton(semanticsId: TrustIds.dialogClose, icon: EIcons.close, label: context.l10n.deskKitCloseEsc, tabStop: false, onPressed: () => Navigator.of(context).maybePop()),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(Sp.x6),
                child: DeskSelectable(child: body),
              ),
            ),
            NoticeScopeLine(skin: deskNoticeSkin(context), padding: EdgeInsets.fromLTRB(Sp.x6, 0, Sp.x6, Sp.x4)),
            if (actions.isNotEmpty)
              Container(
                padding: EdgeInsets.symmetric(horizontal: Sp.x6, vertical: Sp.x4),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: c.line)),
                ),
                child: Wrap(alignment: WrapAlignment.end, spacing: Sp.x3, children: actions),
              ),
          ],
        ),
      ),
      ),
    );
  }
}
