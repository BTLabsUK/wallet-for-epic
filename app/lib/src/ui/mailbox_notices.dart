// SPDX-License-Identifier: Apache-2.0
/// Home's warning while no epic1 mailbox can be reached: "No mailbox can be reached" with
/// Mailboxes, which opens the list, as on the desktop's Overview. It stays until one mailbox answers, then goes by itself;
/// closed, it shows again only after a mailbox answered and all failed once more.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../epic1.dart' show Mailbox;
import '../l10n.dart';
import '../mailboxes.dart';
import 'mailboxes_sheet.dart' show showMailboxesSheet;
import 'notices.dart';
import 'state_notices.dart';

/// The tag of the warning, so it replaces and clears itself.
const String noMailboxNoticeTag = 'no-mailbox';

/// The warning's notice while it stands; draws nothing. Sits in the shell beside the other
/// notice sources.
class MailboxNotices extends ConsumerStatefulWidget {
  const MailboxNotices({super.key});

  @override
  ConsumerState<MailboxNotices> createState() => _MailboxNoticesState();
}

class _MailboxNoticesState extends ConsumerState<MailboxNotices> {
  @override
  void initState() {
    super.initState();
    ref.listenManual<List<Mailbox>>(mailboxListProvider, (_, list) => _follow(list));
    // The words need the context: after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow(ref.read(mailboxListProvider)));
  }

  void _follow(List<Mailbox> list) {
    if (!mounted) return;
    final l = context.l10n;
    final down = noMailboxReachable(list, told: ref.read(mailboxListProvider.notifier).told);
    // Once per failing spell (state_notices.dart): a rebuilt list does not bring a closed warning back.
    ref.read(stateNoticeSpellsProvider.notifier).follow(noMailboxNoticeTag, down ? l.deskMbNoneReachableTitle : null, () {
      ref.read(noticeProvider.notifier).show(
        l.deskMbNoneReachableText,
        title: l.deskMbNoneReachableTitle,
        level: NoticeLevel.warning,
        persistent: true,
        tag: noMailboxNoticeTag,
        action: NoticeAction(l.deskMbTitle, () => showMailboxesSheet(context)),
        event: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
