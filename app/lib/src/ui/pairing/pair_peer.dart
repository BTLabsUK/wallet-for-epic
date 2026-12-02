// SPDX-License-Identifier: Apache-2.0
/// Who a pairing is with, and where it stands: the block the phone's wait, domain check and
/// Verified-by-domain steps share, so the contact stays in place while its one status line
/// changes.
library;

import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../key_picture.dart';
import '../key_picture.dart';
import '../kit/kit_icons.dart';
import '../kit/kit_tokens.dart';
import '../status_icons.dart';
import '../theme/tokens.dart';
import 'pairing_parts.dart';

/// The mark before a [PairPeerBlock]'s status.
enum PairPeerMark {
  /// At work now (a few seconds): a spinner.
  busy,

  /// A wait that can last: a still glyph.
  waiting,

  /// Verified: the green check.
  verified,
}

/// The contact of a pairing, centred: its key picture (the initials tile when the invite gave
/// no key), its [name], one [status] line led by [mark], and a dim [note] under it. The status
/// and the note fade when they change; with reduced motion they change at once. [compact] is
/// the block over more content (an answer to hand over): one row at the top, as the word check
/// names its contact, so the content under it stays on the first screen.
class PairPeerBlock extends StatelessWidget {
  const PairPeerBlock({
    super.key,
    required this.name,
    required this.status,
    required this.mark,
    this.inviteKey,
    this.note,
    this.statusKey,
    this.compact = false,
  });

  final String name;
  final String status;
  final PairPeerMark mark;

  /// The key the invite carried: its picture. Null shows the initials.
  final Uint8List? inviteKey;
  final String? note;

  /// On the status text, for tests.
  final Key? statusKey;
  final bool compact;

  /// The picture's side; [compactPicture] in a compact block.
  static const double picture = 72;
  static const double compactPicture = 48;

  /// Room above the picture: a passing notice floats over the top of a screen, and the
  /// contact stays clear of it.
  static const double top = 56;

  /// How long the status takes to change.
  static const Duration change = Duration(milliseconds: 240);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final key = inviteKey;
    final note = this.note;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final side = compact ? compactPicture : picture;
    final align = compact ? TextAlign.start : TextAlign.center;
    final Widget lead = switch (mark) {
      PairPeerMark.busy => SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: t.info)),
      PairPeerMark.waiting => Icon(KitIcons.hourglass, size: 18, color: t.dim),
      PairPeerMark.verified => Icon(EpicGlyphs.verified, size: 20, color: t.ok),
    };
    final Widget face = key != null ? KeyPictureView(picture: KeyPicture.of(key), size: side, framed: true) : PairAvatar(name: name, size: side);
    final Widget title = Semantics(
      header: true,
      child: Text(name, textAlign: align, maxLines: 2, overflow: TextOverflow.ellipsis, style: KitType.sheetTitle.copyWith(color: t.text)),
    );
    final Widget state = AnimatedSwitcher(
      duration: reduced ? Duration.zero : change,
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (current, previous) =>
          Stack(alignment: compact ? AlignmentDirectional.topStart : Alignment.topCenter, children: [...previous, ?current]),
      child: Column(
        key: ValueKey('${mark.name} $status'),
        crossAxisAlignment: compact ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Semantics(
            liveRegion: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(child: SizedBox.square(dimension: 20, child: Center(child: lead))),
                SizedBox(width: compact ? 6 : 8),
                Flexible(
                  child: Text(
                    status,
                    key: statusKey,
                    textAlign: align,
                    style: (compact ? KitType.rowSub : KitType.rowTitle).copyWith(color: compact ? t.dim : t.text),
                  ),
                ),
              ],
            ),
          ),
          if (note != null) ...[
            const SizedBox(height: 12),
            Text(note, textAlign: align, style: KitType.body.copyWith(color: t.dim)),
          ],
        ],
      ),
    );
    if (compact) {
      return Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 4),
        child: Row(
          children: [
            face,
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, const SizedBox(height: 2), state]),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, top, 4, 8),
      child: Column(children: [face, const SizedBox(height: 16), title, const SizedBox(height: 10), state]),
    );
  }
}
