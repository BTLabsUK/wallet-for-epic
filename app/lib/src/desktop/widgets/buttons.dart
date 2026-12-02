// SPDX-License-Identifier: Apache-2.0
import 'package:material_ui/material_ui.dart';

import 'selectable.dart';

import '../theme/tokens.dart';
import 'tip.dart';
import '../../trust_ids.dart' show TrustId;

/// [primarySoft] is the primary of a row of peers (a detail header's Send): the accent as a soft
/// tint with gold ink and a gold hairline, where a filled block would shout.
enum EBtnKind { primary, primarySoft, secondary, ghost, danger }

enum EBtnSize {
  /// [Ctl.inline] tall: inside a line of text, a row or a notice.
  inline,

  /// [Ctl.sm] tall: a row's control, toolbars.
  sm,

  /// [Ctl.md] tall: the page's main action, and every button of a dialog's footer.
  md,
}

/// Around a dialog's footer ([EDialog] puts it there): every [EButton] in it is [EBtnSize.md]
/// tall, so the labels share one baseline, and takes one of the footer's three faces:
/// outlined secondary, filled primary, outlined risk. A ghost or soft button becomes the
/// outlined secondary; [kind], when set, overrides the button's own (a second primary is
/// shown as a secondary: one filled button per dialog). Call sites cannot drift from it.
class EDialogActions extends InheritedWidget {
  const EDialogActions({super.key, required super.child, this.kind});

  final EBtnKind? kind;

  static EDialogActions? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<EDialogActions>();

  /// The face [kind] takes in a footer.
  static EBtnKind face(EBtnKind kind) => switch (kind) {
    EBtnKind.primary => EBtnKind.primary,
    EBtnKind.danger => EBtnKind.danger,
    EBtnKind.secondary || EBtnKind.ghost || EBtnKind.primarySoft => EBtnKind.secondary,
  };

  @override
  bool updateShouldNotify(EDialogActions oldWidget) => kind != oldWidget.kind;
}

/// A slot of a row or grid of buttons (a dialog's footer, Home's actions): the button in it
/// takes the slot's whole width.
class EButtonFill extends InheritedWidget {
  const EButtonFill({super.key, required super.child});

  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<EButtonFill>() != null;

  @override
  bool updateShouldNotify(EButtonFill oldWidget) => false;
}

/// A widget that draws one [EButton] ([button]), such as Show QR code: a modal's footer
/// measures its label as the button's own, so a label that does not fit stacks the footer
/// instead of being cut.
abstract interface class EButtonOf {
  EButton button(BuildContext context);
}

/// The one button. Kind sets the colour, size the height; see [Ctl] for the rule.
class EButton extends StatefulWidget {
  const EButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.kind = EBtnKind.secondary,
    this.size = EBtnSize.md,
    this.busy = false,
    this.expand = false,
    this.tooltip,
    this.tabStop = true,
    this.hit44 = false,
    this.autofocus = false,
    this.semanticsId,
  });

  const EButton.primary({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.size = EBtnSize.md,
    this.busy = false,
    this.expand = false,
    this.tooltip,
    this.tabStop = true,
    this.hit44 = false,
    this.autofocus = false,
    this.semanticsId,
  }) : kind = EBtnKind.primary;

  /// The side padding of a button of [size].
  static double padFor(EBtnSize size) => switch (size) {
    EBtnSize.inline => Sp.x2,
    EBtnSize.sm => Sp.x3,
    EBtnSize.md => Sp.x5,
  };

  /// How far the label sits inside the box of a button of [size] (padding and its 1 px edge):
  /// a row of bare buttons moves out by it, so the last label lines up with the content's edge.
  static double labelInset(EBtnSize size) => padFor(size) + 1;

  const EButton.ghost({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.size = EBtnSize.sm,
    this.busy = false,
    this.expand = false,
    this.tooltip,
    this.tabStop = true,
    this.hit44 = false,
    this.autofocus = false,
    this.semanticsId,
  }) : kind = EBtnKind.ghost;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final EBtnKind kind;
  final EBtnSize size;

  /// Spinner in the icon slot, label stays, presses ignored.
  final bool busy;

  /// Full width of the parent.
  final bool expand;
  final String? tooltip;

  /// False for a secondary action (Back, an inline helper): Tab skips it (see keyboard.dart).
  final bool tabStop;

  /// Keeps the drawn size and pads the hit area to [Ctl.md] tall (a 28 or 36 px button that is
  /// the only way on, as in the tour card). The layout height grows with it.
  final bool hit44;

  /// Takes the focus when it appears: the default button of a confirm, so Enter presses it.
  final bool autofocus;

  /// The stable test id for this control (`TrustIds`, lib/src/trust_ids.dart).
  final String? semanticsId;

  @override
  State<EButton> createState() => _EButtonState();
}

class _EButtonState extends State<EButton> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final enabled = widget.onPressed != null && !widget.busy;
    final disabled = widget.onPressed == null;
    final footer = EDialogActions.maybeOf(context);
    final kind = footer == null ? widget.kind : EDialogActions.face(footer.kind ?? widget.kind);
    final size = footer == null ? widget.size : EBtnSize.md;
    final padH = EButton.padFor(size);
    final (height, fs, iconSize) = switch (size) {
      EBtnSize.inline => (Ctl.inline, Fs.sm, Ctl.iconSm),
      EBtnSize.sm => (Ctl.sm, Fs.sm, 18.u),
      EBtnSize.md => (Ctl.md, Fs.md, 18.u),
    };
    Color bg, fg, border;
    switch (kind) {
      case EBtnKind.primary:
        bg = _down ? c.accentDeep : (_hover ? Color.lerp(c.accent, c.text, 0.12)! : c.accent);
        fg = c.accentInk;
        border = Colors.transparent;
      case EBtnKind.primarySoft:
        bg = _down ? c.press : (_hover ? Color.lerp(c.accentSoft, c.accent, 0.12)! : c.accentSoft);
        fg = c.accentText;
        border = c.accent.withValues(alpha: 0.35);
      case EBtnKind.secondary:
        bg = _down ? c.press : (_hover ? c.s3 : c.s2);
        fg = c.text;
        border = _hover ? c.dim : c.lineField;
      case EBtnKind.ghost:
        bg = _down ? c.press : (_hover ? c.hover : Colors.transparent);
        fg = size == EBtnSize.inline ? c.accentText : (_hover ? c.text : c.dim);
        border = Colors.transparent;
      case EBtnKind.danger:
        bg = _hover ? c.riskSoft : Colors.transparent;
        fg = c.risk;
        border = c.risk;
    }
    // One disabled recipe for every kind: a flat fill, faint ink, no edge, so a
    // disabled primary never reads as an enabled outlined secondary. A ghost stays bare.
    if (disabled) {
      bg = kind == EBtnKind.ghost ? Colors.transparent : c.press;
      fg = c.faint;
      border = Colors.transparent;
    }
    final lead = widget.busy
        ? SizedBox.square(
            dimension: iconSize - 2,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : (widget.icon == null ? null : Icon(widget.icon, size: iconSize, color: fg));
    final face = AnimatedContainer(
      duration: Dur.fast,
      height: height,
      padding: EdgeInsets.symmetric(horizontal: padH),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Rad.sm),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: widget.expand || EButtonFill.of(context) ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (lead != null) ...[lead, SizedBox(width: size == EBtnSize.inline ? Sp.x1 : Sp.x2)],
          Flexible(
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: fs, fontWeight: FontWeight.w600, color: fg, height: 1.2),
            ),
          ),
        ],
      ),
    );
    // A label is never selected by a drag over the page (selectable.dart).
    Widget body = TrustId(widget.semanticsId, child: Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      // The tap a screen reader runs: excludeSemantics drops the GestureDetector's own.
      onTap: enabled ? widget.onPressed : null,
      child: FocusableActionDetector(
        enabled: enabled,
        autofocus: widget.autofocus,
        mouseCursor: enabled ? SystemMouseCursors.click : (widget.busy ? SystemMouseCursors.progress : SystemMouseCursors.forbidden),
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onPressed?.call())},
        child: Builder(
          builder: (context) {
            final focused = Focus.of(context).hasFocus;
            return GestureDetector(
              onTapDown: enabled ? (_) => setState(() => _down = true) : null,
              onTapUp: enabled ? (_) => setState(() => _down = false) : null,
              onTapCancel: () => setState(() => _down = false),
              onTap: enabled ? widget.onPressed : null,
              behavior: widget.hit44 ? HitTestBehavior.opaque : HitTestBehavior.deferToChild,
              child: widget.hit44
                  ? ConstrainedBox(
                      constraints: BoxConstraints(minHeight: Ctl.md),
                      child: Center(widthFactor: 1, child: FocusRing(focused: focused, child: NoSelect(child: face))),
                    )
                  : FocusRing(focused: focused, child: NoSelect(child: face)),
            );
          },
        ),
      ),
    ));
    if (widget.tooltip != null) body = ETip(widget.tooltip, child: body);
    return ExcludeFocusTraversal(excluding: !widget.tabStop, child: body);
  }
}

/// The trailing control of a Settings row: [Ctl.rowW] wide, or [Ctl.rowWide] with
/// [wide] (segmented choices, server pickers), so every row control of a card has one of two
/// widths and the same right edge. The child fills it: an [EButton] of [EBtnSize.sm] (its icon
/// and label centred in the width), an [ESelect] or [EInput] with `size: EBtnSize.sm`, an
/// `ESegmented(stretch: true)`.
class ERowControl extends StatelessWidget {
  const ERowControl({super.key, required this.child, this.wide = false});

  final Widget child;
  final bool wide;

  @override
  Widget build(BuildContext context) => SizedBox(width: wide ? Ctl.rowWide : Ctl.rowW, child: child);
}

/// Icon-only button. Always has a label for screen readers and a tooltip.
class EIconButton extends StatefulWidget {
  const EIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.size = EBtnSize.sm,
    this.selected = false,
    this.color,
    this.tabStop = true,
    this.semanticsId,
  });

  final String? semanticsId;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final EBtnSize size;
  final bool selected;
  final Color? color;

  /// False for a secondary icon (eye, info, copy, QR, clear, close): Tab skips it; screen
  /// readers still press it (see keyboard.dart). Icons inside an [EInput] are never stops.
  final bool tabStop;

  @override
  State<EIconButton> createState() => _EIconButtonState();
}

class _EIconButtonState extends State<EIconButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final dim = switch (widget.size) {
      EBtnSize.inline => Ctl.inline,
      EBtnSize.sm => Ctl.sm,
      EBtnSize.md => Ctl.md,
    };
    final enabled = widget.onPressed != null;
    final fg = !enabled
        ? c.faint
        : widget.selected
        ? c.accentText
        : (widget.color ?? (_hover ? c.text : c.dim));
    return ExcludeFocusTraversal(
      excluding: !widget.tabStop,
      child: ETip(
        widget.label,
        child: TrustId(widget.semanticsId, child: Semantics(
          button: true,
          label: widget.label,
          selected: widget.selected,
          excludeSemantics: true,
          onTap: widget.onPressed,
          child: EPressable(
            enabled: enabled,
            cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
            onHover: (v) => setState(() => _hover = v),
            onTap: widget.onPressed,
            builder: (context, focused) => FocusRing(
              focused: focused,
              child: AnimatedContainer(
                duration: Dur.fast,
                width: dim,
                height: dim,
                decoration: BoxDecoration(
                  color: _hover && enabled ? c.hover : Colors.transparent,
                  borderRadius: BorderRadius.circular(Rad.sm),
                ),
                child: Icon(
                  widget.icon,
                  size: widget.size == EBtnSize.inline ? Ctl.iconSm : Ctl.icon,
                  color: fg,
                ),
              ),
            ),
          ),
        )),
      ),
    );
  }
}

/// A text link styled as the accent, underlined; for "Forgot password?" style actions.
class ELink extends StatefulWidget {
  const ELink({super.key, required this.label, this.onPressed, this.dim = false, this.tabStop = true, this.semanticsId});

  final String? semanticsId;

  final String label;
  final VoidCallback? onPressed;

  /// False for a link beside a field ("Available …"): Tab skips it (see keyboard.dart).
  final bool tabStop;

  /// Dim colour (auth screens' alternatives) instead of the accent.
  final bool dim;

  @override
  State<ELink> createState() => _ELinkState();
}

class _ELinkState extends State<ELink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final color = widget.dim ? (_hover ? c.text : c.dim) : c.accentText;
    return ExcludeFocusTraversal(
      excluding: !widget.tabStop,
      // One node with the label, as EButton: the id names it, not the focus node inside.
      child: TrustId(widget.semanticsId, child: Semantics(
        link: true,
        label: widget.label,
        excludeSemantics: true,
        onTap: widget.onPressed,
        child: EPressable(
          onHover: (v) => setState(() => _hover = v),
          onTap: widget.onPressed,
          builder: (context, focused) => FocusRing(
            focused: focused,
            child: NoSelect(
              child: Text(
                widget.label,
                style: TextStyle(
                  color: color,
                  fontSize: Fs.sm,
                  fontWeight: widget.dim ? FontWeight.w400 : FontWeight.w600,
                  decoration: TextDecoration.underline,
                  decorationColor: _hover ? color : color.withValues(alpha: 0.45),
                ),
              ),
            ),
          ),
      )),
      ),
    );
  }
}

/// The 2 px accent outline every focusable control shows on keyboard focus.
class FocusRing extends StatelessWidget {
  const FocusRing({super.key, required this.focused, required this.child, this.radius});

  final bool focused;
  final Widget child;

  /// Defaults to [Rad.sm].
  final double? radius;

  @override
  Widget build(BuildContext context) {
    if (!focused) return child;
    final c = context.dc;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular((radius ?? Rad.sm) + 2),
        border: Border.all(color: c.accent, width: 2, strokeAlign: BorderSide.strokeAlignOutside),
      ),
      child: child,
    );
  }
}

/// The focus, hover, keyboard and click wiring of a hand-built control: Enter or Space (and
/// any [shortcuts]) and a click run [onTap]; [builder] draws the face and is told whether the
/// control has focus. Semantics and the TrustId stay with the caller.
class EPressable extends StatelessWidget {
  const EPressable({
    super.key,
    required this.onTap,
    required this.builder,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    this.cursor = SystemMouseCursors.click,
    this.onHover,
    this.onPress,
    this.shortcuts,
    this.actions,
    this.behavior,
    this.tapKey,
  });

  final VoidCallback? onTap;
  final Widget Function(BuildContext context, bool focused) builder;
  final bool enabled;
  final FocusNode? focusNode;
  final bool autofocus;
  final MouseCursor cursor;

  /// The pointer is over it (the hover highlight).
  final ValueChanged<bool>? onHover;

  /// A press starts (true), or ends or is cancelled (false).
  final ValueChanged<bool>? onPress;

  final Map<ShortcutActivator, Intent>? shortcuts;

  /// Actions beside the ActivateIntent that runs [onTap].
  final Map<Type, Action<Intent>>? actions;

  final HitTestBehavior? behavior;

  /// The key of the gesture detector inside.
  final Key? tapKey;

  @override
  Widget build(BuildContext context) {
    final press = onPress;
    return FocusableActionDetector(
      enabled: enabled,
      focusNode: focusNode,
      autofocus: autofocus,
      mouseCursor: cursor,
      onShowHoverHighlight: onHover,
      shortcuts: shortcuts,
      actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onTap?.call()), ...?actions},
      child: Builder(
        builder: (context) => GestureDetector(
          key: tapKey,
          behavior: behavior,
          onTap: onTap,
          onTapDown: press == null ? null : (_) => press(true),
          onTapUp: press == null ? null : (_) => press(false),
          onTapCancel: press == null ? null : () => press(false),
          child: builder(context, Focus.of(context).hasFocus),
        ),
      ),
    );
  }
}

/// The desktop's [InkWell]: the hand cursor while it is enabled, the arrow when it has no
/// handler. Flutter's own [InkWell] shows the arrow on every desktop platform (its default
/// cursor is only a hand on the web), so a tappable row, card or expander built on a plain
/// InkWell reads as dead. Use this for every tap target that is not a kit button; a test
/// (test/desktop/hand_cursor_test.dart) fails on a plain InkWell in the desktop UI.
class EInkWell extends StatelessWidget {
  const EInkWell({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
    this.onHover,
    this.borderRadius,
    this.customBorder,
    this.focusColor,
    this.hoverColor,
    this.overlayColor,
    this.canRequestFocus = true,
    this.autofocus = false,
    this.focusNode,
    this.excludeFromSemantics = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSecondaryTap;
  final ValueChanged<bool>? onHover;
  final BorderRadius? borderRadius;
  final ShapeBorder? customBorder;
  final Color? focusColor;
  final Color? hoverColor;
  final WidgetStateProperty<Color?>? overlayColor;
  final bool canRequestFocus;
  final bool autofocus;
  final FocusNode? focusNode;
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    onLongPress: onLongPress,
    onSecondaryTap: onSecondaryTap,
    onHover: onHover,
    borderRadius: borderRadius,
    customBorder: customBorder,
    focusColor: focusColor,
    hoverColor: hoverColor,
    overlayColor: overlayColor,
    canRequestFocus: canRequestFocus,
    autofocus: autofocus,
    focusNode: focusNode,
    excludeFromSemantics: excludeFromSemantics,
    mouseCursor: WidgetStateMouseCursor.clickable,
    child: child,
  );
}
