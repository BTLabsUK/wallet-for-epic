// SPDX-License-Identifier: Apache-2.0
/// Copy on the phone. The pressed control confirms it in place: its glyph turns to a tick and
/// its label to Copied for [kitCopiedFor], then both go back. No notice is raised; a screen
/// reader hears Copied, as the control sits in a live region. A copy the clipboard refused
/// shows nothing (it is logged by [copyText]). The swap is instant, so reduced motion needs
/// nothing of its own. The desktop's twin is `ECopyButton`.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../common.dart' show copySecretText, copyText;
import '../theme/tokens.dart';
import '../widest.dart';
import 'kit_button.dart';
import 'kit_headers.dart';
import 'kit_icons.dart';
import 'kit_tokens.dart';

/// How long a control says Copied.
const Duration kitCopiedFor = Duration(milliseconds: 1500);

/// The text to copy, read at the press: null copies nothing (the text could not be made).
typedef KitCopyText = FutureOr<String?> Function();

/// Builds the control: [copied] while it says Copied, [copy] for its press.
typedef KitCopyBuilder = Widget Function(BuildContext context, bool copied, VoidCallback copy);

/// The copy and the Copied moment, for a control of its own shape (a row that copies on a tap,
/// with [KitCopiedMark] in place of its copy glyph). [KitCopyButton] and [KitCopyIconButton] are
/// the usual controls.
class KitCopy extends StatefulWidget {
  const KitCopy({super.key, required this.text, required this.builder, this.secret = false, this.onCopied});

  final KitCopyText text;

  /// Secret text (a payment file, pairing words, a link code): marked sensitive on Android and
  /// cleared after a while ([copySecretText]).
  final bool secret;

  /// After a copy that worked (the explorer check after copying its link).
  final VoidCallback? onCopied;

  final KitCopyBuilder builder;

  @override
  State<KitCopy> createState() => _KitCopyState();
}

class _KitCopyState extends State<KitCopy> {
  bool _copied = false;
  bool _busy = false;
  Timer? _back;

  Future<void> _copy() async {
    if (_busy) return;
    _busy = true;
    try {
      final text = await widget.text();
      if (text == null || !mounted) return;
      final ok = widget.secret ? await copySecretText(text) : await copyText(text);
      if (!ok || !mounted) return;
      widget.onCopied?.call();
      _back?.cancel();
      setState(() => _copied = true);
      _back = Timer(kitCopiedFor, () {
        if (mounted) setState(() => _copied = false);
      });
    } finally {
      _busy = false;
    }
  }

  @override
  void dispose() {
    _back?.cancel();
    super.dispose();
  }

  @override
  // One node, a live region: the control's own label (a button's, a row's) merges into it, so
  // Copied is heard when it shows.
  Widget build(BuildContext context) => Semantics(container: true, liveRegion: true, child: widget.builder(context, _copied, _copy));
}

/// A [KitButton] that copies [text]: [label] and [icon] become Copied and a tick for a moment.
/// One that does not fill its row ([expand] false) keeps the width of the wider of its two
/// labels, so nothing beside it moves. Without [text] it is off.
class KitCopyButton extends StatelessWidget {
  const KitCopyButton({
    super.key,
    required this.text,
    required this.label,
    this.kind = KitButtonKind.quiet,
    this.small = false,
    this.expand = true,
    this.icon = KitIcons.copy,
    this.semanticsId,
    this.secret = false,
    this.onCopied,
  });

  final KitCopyText? text;
  final String label;
  final KitButtonKind kind;
  final bool small;
  final bool expand;
  final IconData icon;
  final String? semanticsId;
  final bool secret;
  final VoidCallback? onCopied;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    if (text == null) return KitButton(label: label, icon: icon, kind: kind, small: small, expand: expand, semanticsId: semanticsId, onPressed: null);
    return KitCopy(
      text: text,
      secret: secret,
      onCopied: onCopied,
      builder: (context, copied, copy) {
        final done = context.l10n.scanCopied;
        final button = KitButton(
          label: copied ? done : label,
          icon: copied ? KitIcons.check : icon,
          kind: kind,
          small: small,
          expand: expand,
          semanticsId: semanticsId,
          onPressed: copy,
        );
        if (expand) return button;
        // The room of both labels, measured unseen; the button fills it.
        Widget room(String l, IconData i) =>
            ExcludeFocus(child: KitButton(label: l, icon: i, kind: kind, small: small, expand: false, onPressed: null));
        final sized = Widest(room: [room(label, icon), room(done, KitIcons.check)], child: button);
        return small ? KitHitReach(child: sized) : sized;
      },
    );
  }
}

/// A [KitIconButton] that copies [text]: the glyph turns to a tick, and the spoken name and the
/// tooltip to Copied, for a moment. Without [text] it is off.
class KitCopyIconButton extends StatelessWidget {
  const KitCopyIconButton({
    super.key,
    required this.text,
    required this.label,
    this.color,
    this.semanticsId,
    this.filled = false,
    this.bare = false,
    this.glyphSize,
    this.secret = false,
    this.onCopied,
  });

  final KitCopyText? text;

  /// The spoken name and the tooltip ("Copy", "Copy address").
  final String label;
  final Color? color;
  final String? semanticsId;
  final bool filled;
  final bool bare;
  final double? glyphSize;
  final bool secret;

  /// After a copy that worked.
  final VoidCallback? onCopied;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    Widget button(bool copied, VoidCallback? copy) => KitIconButton(
      icon: copied ? KitIcons.check : KitIcons.copy,
      label: copied ? context.l10n.scanCopied : label,
      color: copied ? context.tokens.ok : color,
      semanticsId: semanticsId,
      filled: filled,
      bare: bare,
      glyphSize: glyphSize,
      onPressed: copy,
    );
    if (text == null) return button(false, null);
    return KitCopy(text: text, secret: secret, onCopied: onCopied, builder: (context, copied, copy) => button(copied, copy));
  }
}

/// What a row that copies on a tap shows at its end: [idle] (its copy glyph or hint), or while
/// [copied] a tick and Copied. The row's own size does not change; its text may take the room.
class KitCopiedMark extends StatelessWidget {
  const KitCopiedMark({super.key, required this.copied, required this.idle, this.size = 16});

  final bool copied;
  final Widget idle;

  /// The tick's size, the copy glyph's where it is drawn other than 16.
  final double size;

  @override
  Widget build(BuildContext context) {
    if (!copied) return idle;
    final t = context.tokens;
    // A wrap, so a narrow slot or a large text size puts Copied under the tick, not past the edge.
    return Wrap(
      spacing: 4,
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(KitIcons.check, size: size, color: t.ok),
        Text(context.l10n.scanCopied, style: KitType.rowSub.copyWith(color: t.ok, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

/// The label of a copy button drawn by Material (a sheet's text button): [idle], or Copied while
/// [copied], in the room of the wider of the two so the button keeps its width.
class KitCopyLabel extends StatelessWidget {
  const KitCopyLabel({super.key, required this.copied, required this.idle});

  final bool copied;
  final String idle;

  @override
  Widget build(BuildContext context) {
    final done = context.l10n.scanCopied;
    return Widest(
      room: [Text(idle, maxLines: 1), Text(done, maxLines: 1)],
      child: Center(child: Text(copied ? done : idle, maxLines: 1)),
    );
  }
}
