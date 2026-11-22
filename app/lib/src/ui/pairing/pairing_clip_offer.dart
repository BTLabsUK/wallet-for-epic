// SPDX-License-Identifier: Apache-2.0
/// What the phone's pairing screens share around the three messages of Invite by message: the
/// steps on screen and the share sheet. The clipboard is read on a press only (Paste reply,
/// Paste finish link, Paste link, the field's paste icon), never by itself.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../slate_files.dart';
import '../common.dart';

/// The pairings whose message step is up (the inviter's wait for the reply, the joiner's reply
/// and wait for the finish link), each with whether it is the screen on top: a link for one on
/// top, pasted, leaves the next screen to that step, which moves on by itself.
final Map<String, bool Function()> pairingStepsOnScreen = {};

/// Shares one of the three messages ([text]) on the share sheet. Where there is none the screen
/// shows a copy button instead (`KitCopyButton`), which says Copied in place.
Future<void> sharePairingMessage(WidgetRef ref, String text) async {
  final files = ref.read(slateFilesProvider);
  if (files.canShareText) {
    await files.shareText(text);
  } else {
    await copySecretText(text);
  }
}
