// SPDX-License-Identifier: Apache-2.0
library;

import 'package:material_ui/material_ui.dart';

import '../theme/epic1_mark.dart' show Epic1Text;
import '../theme/tokens.dart';
import 'kit_icons.dart';
import 'kit_support.dart';
import 'kit_tokens.dart';

/// The three row heights: a list row, a settings row, a sheet row.
enum KitRowSize {
  list(Kit.rowList),
  settings(Kit.rowSettings),
  sheet(Kit.rowSheet);

  const KitRowSize(this.height);

  final double height;
}

/// A row of a [KitGroup] (HANDOFF 7.3): optional [leading] (a [KitAvatar] or [KitIconWell]), a
/// 15/500 [title], one [subtitle] line, and at the end a [value] (dim), a [trailing] widget (a
/// [KitSwitch], an amount), a tick when [selected] or a chevron when [chevron]. A row with
/// [onTap] reads as a button. The text keeps one line and ends in an ellipsis; the title
/// wraps to a second line before it is cut, so a large text size never hides it. At an
/// enlarged text size a [value] too wide for its room at the end moves under the title, where
/// it has the row's width and two lines.
class KitRow extends StatelessWidget {
  const KitRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.value,
    this.trailing,
    this.chevron = false,
    this.selected = false,
    this.onTap,
    this.size = KitRowSize.list,
    this.titleColor,
    this.semanticsId,
    this.semanticsLabel,
    this.toggled,
    this.subtitleLines = 1,
    this.subtitleWidget,
    this.valueColor,
    this.isChoice,
    this.titleStyle,
    this.minHeight,
    this.valueIcon,
    this.compact = false,
    this.titleMarks = false,
    this.titleWidget,
    this.enabled,
    this.valueWraps = false,
  });

  /// A row with a switch at the end. Tapping the row flips it.
  factory KitRow.toggle({
    Key? key,
    required String title,
    String? subtitle,
    Widget? leading,
    required bool value,
    required ValueChanged<bool>? onChanged,
    KitRowSize size = KitRowSize.settings,
    String? semanticsId,
    int subtitleLines = 1,
    bool titleMarks = false,
  }) => KitRow(
    key: key,
    title: title,
    titleMarks: titleMarks,
    subtitle: subtitle,
    subtitleLines: subtitleLines,
    leading: leading,
    size: size,
    // The row is the tap target: the switch's own 44 hit box overlays the row, never makes it taller.
    trailing: SizedBox(
      width: Kit.switchWidth,
      height: Kit.switchHeight,
      child: OverflowBox(
        maxHeight: Kit.hitMin,
        child: IgnorePointer(child: ExcludeSemantics(child: KitSwitch(value: value, onChanged: (_) {}))),
      ),
    ),
    onTap: onChanged == null ? null : () => onChanged(!value),
    semanticsId: semanticsId,
    toggled: value,
  );

  /// A row with a radio at the end: one of several choices that apply at once. Tapping the row
  /// chooses it; [selected] is whether it is the chosen one.
  factory KitRow.radio({
    Key? key,
    required String title,
    String? subtitle,
    Widget? leading,
    required bool selected,
    required VoidCallback? onChanged,
    KitRowSize size = KitRowSize.settings,
    String? semanticsId,
    int subtitleLines = 2,
    bool busy = false,
  }) => KitRow(
    key: key,
    title: title,
    subtitle: subtitle,
    subtitleLines: subtitleLines,
    leading: leading,
    size: size,
    trailing: ExcludeSemantics(child: busy && selected ? const _RadioBusy() : KitRadio(selected: selected)),
    onTap: onChanged,
    semanticsId: semanticsId,
    toggled: null,
    isChoice: selected,
  );

  final String title;
  final String? subtitle;
  final Widget? leading;

  /// A row taller than its [size]'s (the frames' 72 for rows with a two-line sheet reading).
  final double? minHeight;

  /// A dim value before the chevron ("Dark", "After 15 minutes").
  final String? value;
  final Widget? trailing;
  final bool chevron;

  /// A tick at the end: the chosen row of a picker.
  final bool selected;
  final VoidCallback? onTap;
  final KitRowSize size;
  final Color? titleColor;
  final String? semanticsId;
  final String? semanticsLabel;

  /// Set by [KitRow.toggle], so a screen reader hears a switch, not a button.
  final bool? toggled;

  /// How many lines the [subtitle] may take before it ends in an ellipsis: 1 in a list, 2 for the
  /// consequence line of a settings row; null lets it wrap to as many lines as it needs.
  final int? subtitleLines;

  /// A subtitle that is not plain text (a host in the mono face); [subtitle] is ignored then.
  final Widget? subtitleWidget;

  /// The colour of the [value] (a state word: green "Connected"); the dim colour by default.
  final Color? valueColor;

  /// Set by [KitRow.radio]: whether this choice is the chosen one (read as selected).
  final bool? isChoice;

  /// Changes of the title's style (an address in the mono face), over the 15/500 default.
  final TextStyle? titleStyle;

  /// A small icon before the [value] (the tick of "Backed up").
  final IconData? valueIcon;

  /// A tighter row (padding 8, 54 high) for the list of ways in a sheet.
  final bool compact;

  /// A drawn title in place of [title] (a name with a logo); [title] is still what a screen
  /// reader and a test find.
  final Widget? titleWidget;

  /// The title draws "epic1" as its brand mark (the epic1 switch).
  final bool titleMarks;

  /// Whether the row can be used. Null decides from the row: a row that is a control (it has a
  /// chevron, or a switch) but has no [onTap] is waiting for something and reads as off; a plain
  /// info row (title and value, no chevron) is never dimmed. Pass false for a button row that
  /// has neither (Recheck balance, Delete wallet) while it waits.
  final bool? enabled;

  /// A [value] too wide for its room at the end moves under the title at any text size, never
  /// cut (a currency's name, which runs long in some languages).
  final bool valueWraps;

  /// The widest a [value] is at the end of the row.
  static const double _valueRoom = 160;

  /// Whether [text] on one line is wider than [room].
  static bool _wider(String text, TextStyle style, TextScaler scaler, double room, TextDirection direction) {
    final painter = TextPainter(text: TextSpan(text: text, style: style), textDirection: direction, textScaler: scaler, maxLines: 1)..layout();
    final width = painter.width;
    painter.dispose();
    return width > room;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final valueStyle = KitType.rowValue.copyWith(color: valueColor ?? t.dim);
    final scaler = MediaQuery.textScalerOf(context);
    // The room at the end was drawn for the plain text size. A larger one that makes the value
    // wider than it puts the value under the title; at the plain size a long value is cut,
    // unless the row asks for [valueWraps].
    final under = value != null && (valueWraps || scaler.scale(100) > 100) && _wider(value!, valueStyle, scaler, _valueRoom - (valueIcon == null ? 0 : 20), Directionality.of(context));
    Widget valueLine(int lines) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (valueIcon != null) ...[ExcludeSemantics(child: Icon(valueIcon, size: 14, color: valueColor ?? t.dim)), const SizedBox(width: 6)],
        Flexible(
          child: Text(value!, style: valueStyle, maxLines: lines, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
    final end = <Widget>[
      if (value != null && !under)
        Flexible(
          flex: 0,
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: _valueRoom), child: valueLine(1)),
        ),
      ?trailing,
      if (selected) Icon(KitIcons.check, size: 22, color: t.accentText),
      if (chevron) Icon(KitIcons.chevron, size: 18, color: t.faint),
    ];
    final body = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight ?? (compact ? 54 : size.height)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: compact ? 8 : 10),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (titleWidget != null)
                    titleWidget!
                  else if (titleMarks)
                    Epic1Text(title, style: KitType.rowTitle.copyWith(color: titleColor ?? t.text).merge(titleStyle), maxLines: 2, overflow: TextOverflow.ellipsis)
                  else
                    Text(title, style: KitType.rowTitle.copyWith(color: titleColor ?? t.text).merge(titleStyle), maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (subtitleWidget != null || subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child:
                          subtitleWidget ??
                          Text(
                            subtitle!,
                            style: (subtitleLines == 1 ? KitType.rowSub : KitType.rowSubMulti).copyWith(color: t.dim),
                            maxLines: subtitleLines,
                            overflow: subtitleLines == null ? null : TextOverflow.ellipsis,
                          ),
                    ),
                  if (under) Padding(padding: const EdgeInsets.only(top: 3), child: valueLine(2)),
                ],
              ),
            ),
            for (var i = 0; i < end.length; i++) ...[SizedBox(width: i == 0 ? 10 : 6), end[i]],
          ],
        ),
      ),
    );
    // A control that cannot be used right now: dimmed, and read as disabled.
    final off = enabled == false || (enabled == null && onTap == null && (chevron || toggled != null));
    final row = off
        ? Opacity(
            opacity: Kit.disabledOpacity,
            child: Semantics(
              container: true,
              enabled: false,
              button: toggled == null,
              toggled: toggled,
              selected: isChoice ?? (selected ? true : null),
              label: semanticsLabel,
              hint: semanticsLabel == null ? null : subtitle,
              excludeSemantics: semanticsLabel != null,
              child: body,
            ),
          )
        : onTap == null
        ? Semantics(container: true, child: body)
        : Semantics(
            button: toggled == null,
            toggled: toggled,
            selected: isChoice ?? (selected ? true : null),
            label: semanticsLabel,
            // A given label is the whole reading: the texts inside would repeat it.
            hint: semanticsLabel == null ? null : subtitle,
            excludeSemantics: semanticsLabel != null,
            onTap: semanticsLabel == null ? null : onTap,
            child: InkWell(onTap: onTap, child: body),
          );
    return kitId(semanticsId, Material(type: MaterialType.transparency, child: row));
  }
}

/// The rounded square behind a row's icon: 40 px, radius 13, the quiet fill.
class KitIconWell extends StatelessWidget {
  const KitIconWell(IconData this.icon, {super.key, this.color, this.size = Kit.avatar, this.iconSize = 22, this.radius = Kit.rAvatar}) : child = null;

  /// A well around any mark (the brand's, on the hub's wallet card).
  const KitIconWell.child(Widget this.child, {super.key, this.size = Kit.avatar, this.radius = Kit.rAvatar})
    : icon = null,
      color = null,
      iconSize = 22;

  final IconData? icon;
  final Widget? child;
  final Color? color;
  final double size;
  final double iconSize;

  /// The corner radius: 13 for the 40 well, 15 for the 46 one of the file cards.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: t.raised, borderRadius: BorderRadius.circular(radius)),
      child: ExcludeSemantics(child: child ?? Icon(icon, size: iconSize, color: color ?? t.dim)),
    );
  }
}

/// The switch of a settings row: 50 × 30, a 24 px knob; on is the text colour with a ground
/// knob, as the desktop's. Gold is the brand and the primary action only.
class KitSwitch extends StatelessWidget {
  const KitSwitch({super.key, required this.value, required this.onChanged, this.semanticsId, this.semanticsLabel});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticsId;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final enabled = onChanged != null;
    const pad = (Kit.switchHeight - Kit.switchKnob) / 2;
    final track = AnimatedContainer(
      duration: reduce ? Duration.zero : const Duration(milliseconds: 160),
      width: Kit.switchWidth,
      height: Kit.switchHeight,
      padding: const EdgeInsets.all(pad),
      alignment: value ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: value ? t.text : t.fill,
        borderRadius: BorderRadius.circular(Kit.rPill),
        border: Border.all(color: value ? t.text : t.hair2),
      ),
      child: Container(
        width: Kit.switchKnob - 2,
        height: Kit.switchKnob - 2,
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(color: value ? t.bg : t.dim, shape: BoxShape.circle),
      ),
    );
    return kitId(
      semanticsId,
      Semantics(
        toggled: value,
        enabled: enabled,
        label: semanticsLabel,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: Opacity(
          opacity: enabled ? 1 : Kit.disabledOpacity,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? () => onChanged!(!value) : null,
            child: SizedBox(width: Kit.switchWidth, height: Kit.hitMin, child: Center(child: track)),
          ),
        ),
      ),
    );
  }
}

/// The radio's place while its choice is being applied: a ring turning, the radio's size.
class _RadioBusy extends StatelessWidget {
  const _RadioBusy();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: Kit.radio,
    height: Kit.radio,
    child: Padding(
      padding: const EdgeInsets.all(2),
      child: CircularProgressIndicator(strokeWidth: 2, color: context.tokens.accentText),
    ),
  );
}

/// The radio of a [KitRow.radio]: a 22 px ring, with a filled dot when chosen.
class KitRadio extends StatelessWidget {
  const KitRadio({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: Kit.radio,
      height: Kit.radio,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: selected ? t.text : t.hair2, width: 1.5),
      ),
      child: selected ? Container(width: Kit.radioDot, height: Kit.radioDot, decoration: BoxDecoration(color: t.text, shape: BoxShape.circle)) : null,
    );
  }
}
