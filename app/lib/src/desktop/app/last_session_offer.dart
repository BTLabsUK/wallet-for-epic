// SPDX-License-Identifier: Apache-2.0
/// The desktop's "The app closed unexpectedly last time. Send the log?" notice
/// (`last_session.dart`): once per incident, when the shell first shows after unlock, in
/// Overview's slot until Send, Not now or close, as on the phone (`ui/last_session_offer.dart`).
/// Send opens Report a problem with that session's log; nothing leaves until the user sends it
/// there.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../feedback.dart' show lastSessionProvider;
import '../../last_session.dart';
import '../../ui/notices.dart';
import '../desk_l10n.dart';
import '../screens/settings/report_problem.dart' show showReportProblemDialog;

/// Shows the notice when a kept last session waits for it, and marks it offered.
Future<void> offerDeskLastSessionReport(BuildContext context, WidgetRef ref) async {
  final source = ref.read(lastSessionProvider);
  if (source == null || !source.due) return;
  final kept = await source.read();
  if (kept == null || !context.mounted) return;
  // Offered once, whatever the answer: no second notice for the same end.
  source.offered();
  final l = context.l10n;
  ref
      .read(noticeProvider.notifier)
      .show(
        kept.end == LastSessionEnd.froze ? l.deskLastSessionFroze : l.deskLastSessionClosed,
        level: NoticeLevel.info,
        persistent: true,
        secondary: NoticeAction(l.deskLastSessionNotNow, () {}),
        action: NoticeAction(l.deskLastSessionSend, () {
          if (context.mounted) showReportProblemDialog(context, lastSession: kept);
        }),
        event: true,
      );
}
