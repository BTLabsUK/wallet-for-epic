// SPDX-License-Identifier: Apache-2.0
/// The notice a wallet from before an update sees once about an address it changed
/// (address_notice.dart), as on the phone (`ui/home_screen.dart`): one per opening, the epic1
/// one first, raised into Overview's slot ([noticeProvider]) and marked seen as it shows. It
/// stays there until closed or its action. Not during the tour, and the Tor one only for a
/// wallet that receives over Tor. The Epicbox server offer is a toast ([DeskRelayNotice],
/// relay_offer.dart), not a card here. After a restore from the phrase, a notice that the
/// Epicbox address changed, once, instead ([deskRestoreNoticeProvider]): its words and a link
/// to Receive, no button.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../address_notice.dart';
import '../../ui/notices.dart';
import '../data/desk_address_notice.dart';
import '../../tor_routes.dart' show TorState;
import '../data/net_mode_view.dart' show deskNetTor;
import '../desk_l10n.dart';
import '../widgets/kit.dart';
import 'tour.dart' show deskTourProvider;

/// The address notice to show now, the epic1 one first; null when none is due. The Tor one
/// waits while the wallet does not receive over Tor.
final _dueProvider = Provider<AddressNotice?>((ref) {
  for (final n in AddressNotice.values) {
    if (!(ref.watch(deskAddressNoticeProvider(n)).value ?? false)) continue;
    if (n == AddressNotice.onion) {
      final st = ref.watch(deskProvider);
      if (!st.settings.payments.linkTor && deskNetTor(st) == TorState.off) continue;
    }
    return n;
  }
  return null;
});

/// After a restore from the phrase: null when no notice is due; else whether to show it, false
/// while Legacy Epicbox is off (the notice is dropped).
final _restoreDueProvider = Provider<bool?>((ref) {
  if (!(ref.watch(deskRestoreNoticeProvider).value ?? false)) return null;
  return ref.watch(deskProvider.select((s) => s.settings.payments.epicbox));
});

/// Whether this opening of the wallet raised its address notice: one per opening.
final _raisedProvider = NotifierProvider<_Raised, bool>(_Raised.new);

class _Raised extends Notifier<bool> {
  @override
  bool build() {
    // Another wallet, or the same one opened again: a new opening.
    ref.watch(deskProvider.select((s) => s.account?.id));
    return false;
  }

  void mark() => state = true;
}

/// Raises the due address notice into the slot; draws nothing itself.
class DeskShellNotices extends ConsumerStatefulWidget {
  const DeskShellNotices({super.key});

  @override
  ConsumerState<DeskShellNotices> createState() => _DeskShellNoticesState();
}

class _DeskShellNoticesState extends ConsumerState<DeskShellNotices> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(_restoreDueProvider, (_, show) => _raiseRestore(show), fireImmediately: true);
    ref.listenManual(_dueProvider, (_, due) => _raise(due), fireImmediately: true);
    ref.listenManual(deskTourProvider.select((t) => t.open), (_, _) {
      _raiseRestore(ref.read(_restoreDueProvider));
      _raise(ref.read(_dueProvider));
    });
  }

  /// After a restore, once: the Legacy Epicbox address may differ from the one saved elsewhere
  /// (an exchange).
  void _raiseRestore(bool? show) {
    if (show == null || ref.read(_raisedProvider) || ref.read(deskTourProvider).open) return;
    ref.read(_raisedProvider.notifier).mark();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ref.read(deskRestoreNoticeProvider.notifier).dismiss());
      if (!show) return;
      final l = context.l10n;
      ref.read(noticeProvider.notifier).show(
        l.deskRestoreAddrText,
        level: NoticeLevel.info,
        persistent: true,
        tag: restoreAddressNoticeTag,
        link: NoticeAction(l.deskRestoreAddrLink, () => ref.read(deskNavProvider.notifier).go(DeskRoute.receive)),
        event: true,
      );
    });
  }

  void _raise(AddressNotice? due) {
    if (due == null || ref.read(_raisedProvider) || ref.read(deskTourProvider).open) return;
    ref.read(_raisedProvider.notifier).mark();
    // After this frame: a provider is not changed while another one notifies.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ref.read(deskAddressNoticeProvider(due).notifier).dismiss());
      final l = context.l10n;
      final notices = ref.read(noticeProvider.notifier);
      switch (due) {
        case AddressNotice.epic1:
          notices.show(
            l.deskE1AddrChangedText,
            title: l.deskE1AddrChangedPhTitle,
            level: NoticeLevel.info,
            persistent: true,
            tag: epic1AddressNoticeTag,
            action: NoticeAction(l.homeReceiveButton, () => ref.read(deskNavProvider.notifier).go(DeskRoute.receive)),
            event: true,
          );
        case AddressNotice.onion:
          notices.show(l.torAddressChangedTitle, level: NoticeLevel.info, persistent: true, tag: onionNoticeTag, event: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
