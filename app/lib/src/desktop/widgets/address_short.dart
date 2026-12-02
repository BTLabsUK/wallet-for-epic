// SPDX-License-Identifier: Apache-2.0
import 'package:material_ui/material_ui.dart';

import '../../recipient.dart' show RecipientKind, epic1Shaped;

import '../desk_l10n.dart';
import '../../address_format.dart';
import '../data/addresses.dart';
import '../../text_join.dart' show metaSeparator;
import '../theme/tokens.dart';
import '../../ui/theme/epic1_mark.dart' show Epic1Tile;
import 'surfaces.dart';
import 'tip.dart';

/// An address in a list row: the first and last six of the checked part (`shortAddress`), the
/// compact form when the full short form does not fit. Never a tail ellipsis, which would eat
/// the last six. The whole address is in the tooltip and the screen-reader label; the widget
/// never copies (the row's detail view has the one copy control).
class EShortAddress extends StatelessWidget {
  const EShortAddress(this.address, {super.key, this.style, this.tooltip = true});

  final String address;
  final TextStyle? style;
  final bool tooltip;

  @override
  Widget build(BuildContext context) {
    final st = style ?? context.ts.mono(size: Fs.sm, color: context.dc.dim);
    final scaler = MediaQuery.textScalerOf(context);
    final dir = Directionality.of(context);
    Widget text = LayoutBuilder(
      builder: (context, box) {
        // Lists drop a link's scheme (http://, https://); the tooltip and Copy keep it.
        final link = RegExp(r'^\s*https?://', caseSensitive: false).hasMatch(address);
        var shown = shortAddress(displayCase(address), compact: link);
        if (!link && box.maxWidth.isFinite) {
          final tp = TextPainter(text: TextSpan(text: shown, style: st), textDirection: dir, textScaler: scaler, maxLines: 1)..layout();
          if (tp.width + addressDrawSlack > box.maxWidth) shown = shortAddress(displayCase(address), compact: true);
          tp.dispose();
        }
        return Text(shown, style: st, maxLines: 1, softWrap: false, overflow: TextOverflow.clip);
      },
    );
    text = Semantics(label: address, excludeSemantics: true, child: text);
    if (!tooltip) return text;
    return ETip.value(address, mono: true, child: text);
  }
}

/// The face of an epic1 link where a contact shows an avatar: the epic1 mark on a plain tile.
/// Never inside corner ticks.
class Epic1Face extends StatelessWidget {
  const Epic1Face({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    return ExcludeSemantics(
      child: Epic1Tile(size: size, fill: c.s3, ink: c.text, radius: Rad.sm, border: c.line),
    );
  }
}

/// An epic1 address cut in the middle, mono, its first seven and last six characters in the
/// accent: the parts people compare. The long cut gives way to the short one when the row is
/// narrow, or at once when [compact]. The whole address is the screen-reader label.
class Epic1ShortAddress extends StatelessWidget {
  const Epic1ShortAddress(this.address, {super.key, this.compact = false});

  final String address;
  final bool compact;

  static const _head = 7;
  static const _tail = 6;

  /// [address] with its first [lead] and last [trail] characters around "…", the ends marked.
  TextSpan _cut(TextStyle st, Color accent, {required int lead, required int trail}) {
    final shown = lead + trail < address.length ? '${address.substring(0, lead)}…${address.substring(address.length - trail)}' : address;
    if (shown.length < _head + _tail) return TextSpan(text: shown, style: st);
    final mark = st.copyWith(color: accent, fontWeight: FontWeight.w600);
    return TextSpan(
      style: st,
      children: [
        TextSpan(text: shown.substring(0, _head), style: mark),
        TextSpan(text: shown.substring(_head, shown.length - _tail)),
        TextSpan(text: shown.substring(shown.length - _tail), style: mark),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final st = context.ts.mono(size: Fs.sm, color: c.text);
    final short = _cut(st, c.accentText, lead: _head + 2, trail: _tail);
    Widget text(TextSpan span) => Text.rich(span, maxLines: 1, softWrap: false, overflow: TextOverflow.clip, semanticsLabel: address);
    if (compact) return text(short);
    final long = _cut(st, c.accentText, lead: 27, trail: 12);
    final scaler = MediaQuery.textScalerOf(context);
    final dir = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final tp = TextPainter(text: long, textDirection: dir, textScaler: scaler, maxLines: 1)..layout();
        final fits = tp.width + addressDrawSlack <= box.maxWidth;
        tp.dispose();
        return text(fits ? long : short);
      },
    );
  }
}

/// An address in full where a detail view shows it (never cut): the checked part in chunks
/// of as many characters as the column holds (measured from the mono style; [chunk] caps
/// it), one per line, its first and last six in the accent as on Receive; a server part
/// ("@epicbox.example.org") whole on its own line. No line holds fewer than six characters:
/// the chunk shrinks until the last line has them.
class EFullAddress extends StatelessWidget {
  const EFullAddress(this.address, {super.key, this.chunk = 26, this.size});

  final String address;

  /// The most characters on a line; the column's width may give fewer.
  final int chunk;
  final double? size;

  /// The characters per line for [key] in a column [width] wide where one glyph is
  /// [glyph] wide: the most that fit (at most [max]), reduced until the last line
  /// holds at least six (or every line, when the key is short).
  static int chunkFor(int keyLength, double width, double glyph, int max) {
    var n = glyph <= 0 || !width.isFinite ? max : (width / glyph).floor().clamp(6, max);
    while (n > 6 && keyLength > n && keyLength % n != 0 && keyLength % n < 6) {
      n--;
    }
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final base = context.ts.mono(size: size ?? Fs.xs, color: c.text);
    final hl = base.copyWith(color: c.accentText, fontWeight: FontWeight.w600);
    final (key, rest) = splitAddress(address);
    // A link: host:port marked as one token and never broken inside, a line only before the
    // path (address_format.dart).
    if (RegExp(r'^\s*[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(address)) {
      return Semantics(
        label: address,
        excludeSemantics: true,
        child: Text.rich(
          addressSpan(address, style: base, mark: hl, quiet: TextStyle(color: c.dim), joined: true),
          softWrap: true,
        ),
      );
    }
    final mark = key.length > 12;
    final scaler = MediaQuery.textScalerOf(context);
    final dir = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final tp = TextPainter(text: TextSpan(text: '0', style: base), textDirection: dir, textScaler: scaler, maxLines: 1)..layout();
        final glyph = tp.width;
        tp.dispose();
        final n = chunkFor(key.length, box.maxWidth - addressDrawSlack, glyph, chunk);
        final spans = <TextSpan>[];
        var i = 0;
        while (i < key.length) {
          // The next stop: a chunk's end or the edge of a highlighted end.
          final stops = [((i ~/ n) + 1) * n, if (mark && i < 6) 6, if (mark && i < key.length - 6) key.length - 6, key.length];
          final end = stops.reduce((a, b) => a < b ? a : b);
          final lit = mark && (i < 6 || i >= key.length - 6);
          spans.add(TextSpan(text: key.substring(i, end), style: lit ? hl : null));
          i = end;
          if (i < key.length && i % n == 0) spans.add(const TextSpan(text: '\n'));
        }
        if (rest.isNotEmpty) spans.add(TextSpan(text: rest.startsWith('@') ? '\n$rest' : rest, style: base.copyWith(color: c.dim)));
        return Semantics(
          label: address,
          excludeSemantics: true,
          child: Text.rich(TextSpan(style: base, children: spans), softWrap: true),
        );
      },
    );
  }
}

/// [address] as the part people check and the server or kind after it: `(key, @host)`,
/// `(onion label, .onion)`, or `(address, '')`.
(String, String) splitAddress(String address) {
  final at = address.indexOf('@');
  final onion = at < 0 && address.toLowerCase().endsWith('.onion');
  final cut = at > 0 ? at : (onion ? address.length - 6 : address.length);
  return (address.substring(0, cut), address.substring(cut));
}

/// The width [EShortAddress] takes for [address] in [style] when it is not squeezed: the full
/// short form. Rows use it to give the address its own width before the note.
double shortAddressWidth(BuildContext context, String address, TextStyle style) {
  final tp = TextPainter(
    text: TextSpan(text: shortAddress(address), style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final w = tp.width;
  tp.dispose();
  // A few pixels over the measure: Windows draws monospace a little wider than measured, which
  // clipped the last letter of the domain.
  return w.ceilToDouble() + addressDrawSlack;
}


/// The kind badge of an address row: Epicbox, Link · HTTP or Link · Tor, each
/// with its glyph.
class EKindTag extends StatelessWidget {
  const EKindTag(this.kind, {super.key, this.compact = false}) : epic1 = false;

  /// The tag of [address] as written: an epic1 link gets its own badge.
  EKindTag.of(String address, {super.key, this.compact = false})
      : epic1 = epic1Shaped(address.trim()),
        kind = addressKindOf(address);

  final AddressKind kind;

  /// An epic1 link: not an [AddressKind], tagged with its own badge.
  final bool epic1;

  /// The glyph alone, its name in the tooltip: list rows.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (epic1) return EBadge.kind(RecipientKind.epic1, l: l, compact: compact);
    return switch (kind) {
      AddressKind.epicbox => EBadge.kind(RecipientKind.epicbox, l: l, compact: compact),
      AddressKind.http => EBadge.kind(RecipientKind.http, l: l, compact: compact),
      AddressKind.tor => EBadge.kind(RecipientKind.tor, l: l, compact: compact),
      AddressKind.none => EBadge(l.deskKitUnknown),
    };
  }
}

/// The two text lines of a row that carries an address: name, [nameTrailing] and
/// the kind tag; then the short address and the note. When the row is narrow the note gives way
/// first (down to 12 characters), then the address falls to its compact form, then the note
/// goes. Nothing wraps. A contact with several [addresses] shows its default one short, then
/// their kind tags; a row too narrow for both shows the tags alone.
class EAddressLines extends StatelessWidget {
  const EAddressLines({super.key, required this.name, required this.address, this.addresses, this.note, this.nameTrailing, this.full = false});

  /// The contact list's row: the kind badge with its short name beside the glyph,
  /// as on the phone, and the note as a third line instead of after the address.
  final bool full;

  final String name;
  final String address;

  /// Every address of the contact, when it can have several; [address] is the first.
  final List<String>? addresses;
  final String? note;
  final Widget? nameTrailing;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    final aStyle = ts.mono(size: Fs.sm, color: c.dim);
    final nStyle = ts.small.copyWith(color: c.faint);
    final n = note?.split('\n').first.trim() ?? '';
    final several = (addresses?.length ?? 0) > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            // The name gives way; the kind tag keeps its whole word (#14): a cut "Epicb…" beside
            // empty room read as broken.
            Flexible(
              child: Text(name, style: ts.strong, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            ?nameTrailing,
            // A contact with no address (paired only) has no kind to tag.
            if (address.trim().isNotEmpty && !several) ...[
              SizedBox(width: Sp.x2),
              EKindTag.of(address, compact: !full),
            ],
          ],
        ),
        const SizedBox(height: 2),
        LayoutBuilder(
          builder: (context, box) {
            if (full) {
              // The address (its tags when several), then the note as its own line.
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (several)
                    Row(children: [for (final a in addresses!) ...[Flexible(child: EKindTag.of(a)), SizedBox(width: Sp.x1)]])
                  else if (address.trim().isNotEmpty)
                    EShortAddress(address, style: aStyle),
                  if (n.isNotEmpty) ...[const SizedBox(height: 2), Text(n, style: nStyle, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis)],
                ],
              );
            }
            if (address.trim().isEmpty) return Text(n, style: nStyle, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis);
            if (several) {
              // The default address, short, before the tags when the row has room for both
              //; a narrow row keeps the tags alone.
              final tags = addresses!.length * (22.u + Sp.x1);
              final withAddress = _width(context, shortAddress(address, compact: true), aStyle) + 1 + Sp.x2 + tags <= box.maxWidth;
              return Row(
                children: [
                  if (withAddress) ...[Flexible(child: EShortAddress(address, style: aStyle)), SizedBox(width: Sp.x2)],
                  for (final a in addresses!) ...[EKindTag.of(a, compact: true), SizedBox(width: Sp.x1)],
                  if (n.isNotEmpty) Flexible(child: Text('$metaSeparator$n', style: nStyle, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis)),
                ],
              );
            }
            if (n.isEmpty) return EShortAddress(address, style: aStyle);
            final noteMin = _width(context, '$metaSeparator${n.length > 12 ? n.substring(0, 12) : n}', nStyle);
            final fullW = shortAddressWidth(context, address, aStyle);
            final compact = _width(context, shortAddress(address, compact: true), aStyle) + 1;
            final double? w = fullW + noteMin <= box.maxWidth ? fullW : (compact + noteMin <= box.maxWidth ? compact : null);
            if (w == null) return EShortAddress(address, style: aStyle);
            return Row(
              children: [
                SizedBox(width: w, child: EShortAddress(address, style: aStyle)),
                Flexible(child: Text('$metaSeparator$n', style: nStyle, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis)),
              ],
            );
          },
        ),
      ],
    );
  }

  static double _width(BuildContext context, String text, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = tp.width;
    tp.dispose();
    return w.ceilToDouble();
  }
}
