// SPDX-License-Identifier: Apache-2.0
/// Home's notices while the network stands still, the desktop Overview's (`state_notices.dart`):
/// the node not answering (or no node in the list) with Node settings, and Tor only waiting for
/// Tor with Change. Each stays in Home's slot while its state holds and goes by itself after;
/// closed, it shows again only in the next spell.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../address_format.dart' show shownUrl;
import '../connection_state.dart' show nodeDownSettledProvider, walletStatusProvider;
import '../l10n.dart';
import '../network_gate.dart' show NetBlock;
import '../providers.dart' show walletConfigProvider;
import '../settings_file/settings_providers.dart' show hostSettingsProvider;
import 'net_block.dart' show watchNetBlock;
import 'network_mode_phone.dart' show openNetworkSection;
import 'notices.dart';
import 'server_picker.dart' show showNodePicker;
import 'state_notices.dart';
import 'status.dart' show NodeState;

/// Raises and clears the notices; draws nothing. Sits on Home beside the other notice sources.
class NodeNotices extends ConsumerWidget {
  const NodeNotices({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final block = watchNetBlock(context, ref, node: true);
    final node = ref.watch(walletStatusProvider.select((s) => s.node));
    // Not answering for the node's settle time, failover done (it reads connecting while it
    // searches); a node behind says so on its status, not here.
    final down = block == NetBlock.none && node.state == NodeState.offline && node.behind == null && ref.watch(nodeDownSettledProvider);
    final none = ref.watch(hostSettingsProvider.select((h) => h.nodeUrls.isEmpty));
    final url = shownUrl(ref.watch(walletConfigProvider.select((c) => c?.nodeUrl)) ?? '');
    final (String, String)? nodeWords = !down ? null : (none ? (l.deskSlNoNodeTitle, l.deskSlNoNodeText) : (l.deskOvCantReachNode(url), l.deskOvCantReachNodeText));
    final tor = block == NetBlock.waitingForTor;
    // After this frame: a provider is not changed while this one builds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      final spells = ref.read(stateNoticeSpellsProvider.notifier);
      final notices = ref.read(noticeProvider.notifier);
      spells.follow(nodeDownNoticeTag, nodeWords == null ? null : '${nodeWords.$1}\n${nodeWords.$2}', () {
        notices.show(
          nodeWords!.$2,
          title: nodeWords.$1,
          level: NoticeLevel.warning,
          persistent: true,
          tag: nodeDownNoticeTag,
          action: NoticeAction(l.deskOvNodeSettings, () => showNodePicker(context)),
          event: true,
        );
      });
      spells.follow(waitingForTorNoticeTag, tor ? l.netBlockWaitingForTorLong : null, () {
        notices.show(
          l.netBlockWaitingForTorLong,
          level: NoticeLevel.info,
          persistent: true,
          tag: waitingForTorNoticeTag,
          action: NoticeAction(l.netChangeLink, () => openNetworkSection(context)),
          event: true,
        );
      });
    });
    return const SizedBox.shrink();
  }
}
