// SPDX-License-Identifier: Apache-2.0
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../theme/tokens.dart';
import 'kit_headers.dart' show KitIconButton;
import 'kit_icons.dart';
import 'kit_support.dart';
import 'kit_tokens.dart';

/// One fixed line box for a field's text and hint, so the glyphs sit on the icon's centre line in
/// every renderer (the web's text metrics lower them otherwise).
StrutStyle _strut(double size) => StrutStyle(fontSize: size, height: 1.25, forceStrutHeight: true, leading: 0);

/// The search or address field (HANDOFF 7.4): 42 tall, radius 13, the quiet fill, a search
/// glyph, a [hint], and optionally a "Paste" text button and a scan icon at the end. The paste
/// and scan buttons show when their callbacks are set.
///
/// A page, sheet or dialog opened over it ends the typing: without that the field has focus
/// again when they close, and the keyboard comes up on its own. The text is the [controller]'s
/// and stays.
class KitSearchField extends StatefulWidget {
  const KitSearchField({
    super.key,
    required this.controller,
    this.focusNode,
    required this.hint,
    this.onChanged,
    this.onSubmitted,
    this.onPaste,
    this.onScan,
    this.onClear,
    this.icon = KitIcons.search,
    this.semanticsId,
    this.pasteId,
    this.scanId,
    this.clearId,
    this.fieldKey,
    this.textInputAction,
    this.keyboardType,
    this.margin = const EdgeInsets.symmetric(horizontal: Kit.gutter),
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onPaste;
  final VoidCallback? onScan;

  /// Empties the field: a clear mark at the end while it is set (the caller sets it only while
  /// the field has text).
  final VoidCallback? onClear;
  final IconData icon;
  final String? semanticsId;
  final String? pasteId;
  final String? scanId;
  final String? clearId;

  /// The key of the inner text field, for tests that type into it.
  final Key? fieldKey;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final EdgeInsetsGeometry margin;

  @override
  State<KitSearchField> createState() => _KitSearchFieldState();
}

class _KitSearchFieldState extends State<KitSearchField> {
  static const double _hit = 48;

  bool _front = true;

  /// How often something opened over the field. Each time the text field is a new one, so the
  /// route under it has no focus to give back.
  int _covered = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final front = ModalRoute.isCurrentOf(context) ?? true;
    if (_front && !front) _covered++;
    _front = front;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    return Padding(
      padding: widget.margin,
      // The pill is 42 tall; the row around it is 48, so the field is a full touch target.
      child: SizedBox(
        height: _hit,
        child: Stack(
          children: [
            Positioned.fill(
              top: (_hit - Kit.searchField) / 2,
              bottom: (_hit - Kit.searchField) / 2,
              child: DecoratedBox(decoration: BoxDecoration(color: t.fill, borderRadius: BorderRadius.circular(Kit.rSearch))),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
          children: [
            ExcludeSemantics(child: Icon(widget.icon, size: 20, color: t.faint)),
            const SizedBox(width: 9),
            Expanded(
              key: ValueKey(_covered),
              child: kitId(
                widget.semanticsId,
                TextField(
                  key: widget.fieldKey,
                  textInputAction: widget.textInputAction,
                  keyboardType: widget.keyboardType,
                  autocorrect: false,
                  enableSuggestions: false,
                  controller: widget.controller,
                  focusNode: widget.focusNode,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  style: KitType.body.copyWith(color: t.text),
                  strutStyle: _strut(KitType.body.fontSize ?? 15),
                  cursorColor: t.accent,
                  expands: true,
                  maxLines: null,
                  textAlignVertical: TextAlignVertical.center,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: widget.hint,
                    hintStyle: KitType.body.copyWith(color: t.faint),
                  ),
                ),
              ),
            ),
            if (widget.onPaste != null)
              kitId(
                widget.pasteId,
                Semantics(
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(Kit.rButtonSmall),
                    onTap: widget.onPaste,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: Kit.hitMin - 2, minWidth: Kit.hitMin),
                      child: Center(
                        widthFactor: 1,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(l.commonPaste, style: KitType.buttonSmall.copyWith(color: t.accentText)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.onScan != null)
              KitIconButton(icon: KitIcons.scan, label: l.sendScanButton, onPressed: widget.onScan, color: t.dim, semanticsId: widget.scanId),
            if (widget.onClear != null)
              KitIconButton(icon: KitIcons.close, label: l.historyClearSearch, onPressed: widget.onClear, color: t.faint, bare: true, glyphSize: 18, semanticsId: widget.clearId),
          ],
        ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The Who field of a flow (`.field` in wallet.css; Send-1): 52 tall at least, radius 16, the
/// quiet fill and a hair border (gold while the field has focus), a search glyph, the [hint], a
/// gold "Paste" and a gold scan mark without a fill. The buttons are 48 to touch, the frame's 40
/// drawn inside them.
class KitAddressField extends StatelessWidget {
  const KitAddressField({
    super.key,
    this.controller,
    this.focusNode,
    required this.hint,
    this.onChanged,
    this.onSubmitted,
    this.onPaste,
    this.onScan,
    this.semanticsId,
    this.pasteId,
    this.scanId,
    this.fieldKey,
    this.textInputAction,
    this.keyboardType,
    this.margin = EdgeInsets.zero,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onPaste;
  final VoidCallback? onScan;
  final String? semanticsId;
  final String? pasteId;
  final String? scanId;
  final Key? fieldKey;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final focus = focusNode;
    if (focus == null) return _field(context, false);
    return ListenableBuilder(listenable: focus, builder: (context, _) => _field(context, focus.hasFocus));
  }

  Widget _field(BuildContext context, bool on) {
    final t = context.tokens;
    final l = context.l10n;
    final text = KitType.body.copyWith(fontSize: 16, color: t.text);
    return Padding(
      padding: margin,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 2, 2, 2),
        decoration: BoxDecoration(
          color: t.fill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: on ? t.goldLine : t.hair),
        ),
        child: Row(
          children: [
            ExcludeSemantics(child: Icon(KitIcons.search, size: 18, color: t.faint)),
            const SizedBox(width: 10),
            Expanded(
              // The field fills the 48 inside the box, so the whole height takes a touch.
              child: SizedBox(
                height: Kit.hitTarget,
                child: kitId(
                  semanticsId,
                  TextField(
                    key: fieldKey,
                    textInputAction: textInputAction,
                    keyboardType: keyboardType,
                    autocorrect: false,
                    enableSuggestions: false,
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: onChanged,
                    onSubmitted: onSubmitted,
                    style: text,
                    strutStyle: _strut(16),
                    cursorColor: t.accent,
                    expands: true,
                    maxLines: null,
                    textAlignVertical: TextAlignVertical.center,
                    decoration: InputDecoration(
                      isCollapsed: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText: hint,
                      hintStyle: text.copyWith(color: t.faint),
                    ),
                  ),
                ),
              ),
            ),
            if (onPaste != null)
              kitId(
                pasteId,
                Semantics(
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(Kit.rButtonSmall),
                    onTap: onPaste,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: Kit.hitTarget, minWidth: Kit.hitTarget),
                      child: Center(
                        widthFactor: 1,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(l.commonPaste, style: KitType.body.copyWith(fontSize: 15, fontWeight: FontWeight.w500, color: t.accentText)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (onScan != null)
              KitIconButton(icon: KitIcons.scan, label: l.sendScanButton, onPressed: onScan, color: t.accentText, bare: true, glyphSize: 22, semanticsId: scanId),
          ],
        ),
      ),
    );
  }
}
