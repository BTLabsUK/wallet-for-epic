// SPDX-License-Identifier: Apache-2.0
/// What the phone says while the wallet's Epicbox server does not answer, or this network blocks
/// it: one sentence and the link to Legacy Epicbox servers; blocked, Turn on Tor too. The same on
/// Home, Receive and Send's Review. The server changes only there, by the user's pick.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../advanced.dart' show NetworkMode, NetworkModeRestricted;
import '../connection_grace.dart' show connectionGraceProvider;
import '../connection_state.dart' show walletStatusProvider;
import '../l10n.dart';
import '../network_gate.dart' show NetBlock;
import '../providers.dart';
import '../settings.dart' show networkModeProvider;
import '../phone_tor.dart' show phoneTorProvider;
import '../tor_build.dart' show torBuilt;
import '../trust_ids.dart';
import 'home_slot.dart' show walletEmpty;
import 'net_block.dart' show watchNetBlock;
import 'network_mode_phone.dart' show chooseNetworkMode;
import 'notices.dart';
import 'server_list_sheet.dart' show relayMovedNoticeTag;
import 'server_picker.dart' show showEpicboxPicker;
import 'state_notices.dart';
import 'status.dart' show EpicboxState, epicboxDownText;
import 'theme/tokens.dart';
import 'tor_ui.dart' show torShown;

/// The keys of the link to the servers and of Turn on Tor, for tests.
const Key epicboxDownListKey = ValueKey('epicbox-down-list');
const Key epicboxDownTorKey = ValueKey('epicbox-down-tor');

/// Turn on Tor: Tor only, the mode that takes Epicbox through Tor. Null when it is in use, when
/// another mode holds Epicbox, or when the app has no Tor.
VoidCallback? epicboxTurnOnTor(BuildContext context, WidgetRef ref) {
  final tor = ref.watch(phoneTorProvider.select(torShown));
  final standard = ref.watch(networkModeProvider) == NetworkMode.standard;
  return torBuilt && tor && standard ? () => unawaited(chooseNetworkMode(context, ref, NetworkMode.torOnly)) : null;
}

/// The buttons under the sentence: [onRetry] (a listener that can be started again), the link to
/// the servers unless this is their list, and Turn on Tor while [blocked].
List<Widget> epicboxDownActions(BuildContext context, WidgetRef ref, {required bool blocked, bool list = true, VoidCallback? onRetry, String? retryId}) {
  final l = context.l10n;
  final style = TextButton.styleFrom(minimumSize: const Size(48, 48));
  final tor = blocked ? epicboxTurnOnTor(context, ref) : null;
  return [
    if (onRetry != null)
      TrustId(retryId, child: TextButton(style: style, onPressed: onRetry, child: Text(l.commonRetry))),
    if (list)
      TextButton(key: epicboxDownListKey, style: style, onPressed: () => showEpicboxPicker(context), child: Text(l.serverEpicboxTitle)),
    if (tor != null) TextButton(key: epicboxDownTorKey, style: style, onPressed: tor, child: Text(l.deskSendTurnOnTor)),
  ];
}

/// Under the server in use in the list, while this network blocks it: the sentence and Turn on Tor.
class EpicboxBlockedNote extends ConsumerWidget {
  const EpicboxBlockedNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        epicboxDownText(context.l10n, ref.watch(walletConfigProvider), blocked: true),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.tokens.dim),
      ),
      ...epicboxDownActions(context, ref, blocked: true, list: false),
    ],
  );
}

/// Home's notice while the state holds, the desktop Overview's (`state_notices.dart`); draws
/// nothing. None during the connection grace, while the mode holds Epicbox or for an empty wallet.
class EpicboxDownNotices extends ConsumerWidget {
  const EpicboxDownNotices({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Node only or Kill switch turns Epicbox off: a "new address" notice still up would announce
    // an address that nothing serves now.
    ref.listen<NetworkMode>(networkModeProvider, (_, mode) {
      if (mode.restricted) ref.read(noticeProvider.notifier).dismissTag(relayMovedNoticeTag);
    });
    final l = context.l10n;
    final epicbox = ref.watch(walletStatusProvider.select((s) => s.epicbox));
    final blocked = epicbox == EpicboxState.blocked;
    final quiet =
        watchNetBlock(context, ref) != NetBlock.none || ref.watch(connectionGraceProvider) || ref.watch(homeProvider.select(walletEmpty));
    final words = (blocked || epicbox == EpicboxState.offline) && !quiet
        ? epicboxDownText(l, ref.watch(walletConfigProvider), blocked: blocked)
        : null;
    final tor = blocked ? epicboxTurnOnTor(context, ref) : null;
    // After this frame: a provider is not changed while this one builds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      ref.read(stateNoticeSpellsProvider.notifier).follow(epicboxDownNoticeTag, words, () {
        ref
            .read(noticeProvider.notifier)
            .show(
              words!,
              level: NoticeLevel.warning,
              persistent: true,
              tag: epicboxDownNoticeTag,
              action: NoticeAction(l.serverEpicboxTitle, () => showEpicboxPicker(context)),
              secondary: tor == null ? null : NoticeAction(l.deskSendTurnOnTor, tor),
              event: true,
            );
      });
    });
    return const SizedBox.shrink();
  }
}
