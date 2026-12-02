// SPDX-License-Identifier: Apache-2.0
/// What the Advanced network mode says to a screen with a network action: one answer
/// ([watchNetBlock]), one reason line ([NetBlockNote]) for Send, Recheck balance, feedback and
/// the rest, so they all say the same thing. The rule itself is `netBlockFor`.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n.dart';
import '../network_gate.dart';
import '../payment_prefs.dart' show MethodKind;
import 'method_icons.dart' show MethodIcons;
import '../providers.dart' show homeProvider, localNodeProvider;
import '../settings.dart' show appSettingsProvider;
import '../phone_tor.dart';
import '../tor_phone.dart';
import 'info_hint.dart' show showInfoSheet;
import 'network_mode_phone.dart' show openNetworkSection;
import 'settings_sections.dart' show SettingsSection, openSettingsSection;
import 'theme/advanced.dart';
import 'theme/tokens.dart';

/// The key of a [NetBlockNote], for tests.
const Key netBlockNoteKey = ValueKey('net-block-note');

/// The key of the Offline line that the local node has no peers, for tests.
const Key offlineNoPeersKey = ValueKey('offline-no-peers');

/// The key of an [OfflineNodeNote], for tests.
const Key offlineNodeNoteKey = ValueKey('offline-node-note');

/// Node only on a node that is not local, for a transaction file or QR Payment action, which
/// runs there ([nodeOnlyUsesNode]). Rebuilds when the mode or the node changes.
bool watchOfflineUsesNode(BuildContext context, WidgetRef ref) =>
    nodeOnlyUsesNode(AdvancedOptions.of(context).networkMode, localNode: ref.watch(localNodeProvider));

/// The line under a transaction file or QR Payment action while Offline on a node that is not
/// local: "Uses the node" with an info icon; a tap opens the sheet with the whole explanation
/// (reads the chain and posts; a local node for the most privacy). A warning, never a block.
class OfflineNodeNote extends StatelessWidget {
  const OfflineNodeNote({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    void open() => showInfoSheet(
      context,
      title: l.advModeNodeOnly,
      text: l.netOfflineNodeHint,
      icon: Icons.info_outline,
    );
    return Semantics(
      key: offlineNodeNoteKey,
      button: true,
      label: l.netOfflineNodeLine,
      hint: l.netOfflineNodeHint,
      excludeSemantics: true,
      onTap: open,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.info_outline, size: 16, color: t.info),
              const SizedBox(width: 6),
              Text(
                l.netOfflineNodeLine,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: t.info),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the mode allows a payment by File Transfer or QR Payment: making, signing and finishing
/// it. Kill switch allows them (the finished payment is posted from another device) once the
/// wallet has refreshed against a node at least once; before, it can't know the chain and says
/// so. Otherwise as [watchNetBlock] with `node: true`.
NetBlock watchPaymentBlock(BuildContext context, WidgetRef ref) {
  final block = watchNetBlock(context, ref, node: true);
  if (block != NetBlock.killSwitch) return block;
  final summary = ref.watch(homeProvider.select((h) => h.value?.summary));
  return summary != null && summary.lastConfirmedHeight == BigInt.zero ? NetBlock.killSwitch : NetBlock.none;
}

/// What the stored network mode and Tor allow now. Rebuilds when either changes. [node] for
/// an action that reaches only the node in use, which Node only lets run.
/// [method] for an action by one payment method: its switch on Settings › Transactions counts
/// too ([NetBlock.epicboxOff], [NetBlock.methodOff]); [epicbox] is `method: epicbox`.
NetBlock watchNetBlock(
  BuildContext context,
  WidgetRef ref, {
  bool node = false,
  bool epicbox = false,
  MethodKind? method,
}) {
  final m = method ?? (epicbox ? MethodKind.epicbox : null);
  // Until the settings are read, nothing is off.
  final on = m == null || ref.watch(appSettingsProvider.select((s) => s.value?.payments.offers(m) ?? true));
  return netBlockFor(
    AdvancedOptions.of(context).networkMode,
    phoneTorState(ref.watch(phoneTorProvider)),
    node: node,
    epicbox: m != MethodKind.epicbox || on,
    offered: m == MethodKind.epicbox || on,
  );
}

/// The one-line reason a network action is off, null when nothing stops it.
String? netBlockReason(AppLocalizations l, NetBlock block) => switch (block) {
  NetBlock.none => null,
  NetBlock.nodeOnly => l.netBlockNodeOnly,
  NetBlock.killSwitch => l.netBlockKillSwitch,
  NetBlock.waitingForTor => l.netBlockWaitingForTorLong,
  NetBlock.epicboxOff => l.netBlockEpicboxOff,
  // The screen names the method it asked about ([methodOffReason]).
  NetBlock.methodOff => null,
};

/// The reason an action by [m] is off: its switch on Settings › Transactions.
String methodOffReason(AppLocalizations l, MethodKind m) =>
    m == MethodKind.epicbox ? l.netBlockEpicboxOff : l.netBlockMethodOff(MethodIcons.fullName(l, m));

/// The reason line under a disabled network action. Offline opens the Advanced page, where the
/// mode is changed, a method off (Epicbox or another) the Transactions page; nothing shows when
/// [block] is [NetBlock.none], nor for [NetBlock.methodOff] without a [line] (the screen names
/// the method, [methodOffReason]).
class NetBlockNote extends StatelessWidget {
  const NetBlockNote(this.block, {super.key, this.line});

  final NetBlock block;

  /// Replaces the standard reason (Receive says it can't receive).
  final String? line;

  @override
  Widget build(BuildContext context) {
    final text = line ?? netBlockReason(context.l10n, block);
    if (text == null) return const SizedBox.shrink();
    final t = context.tokens;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: block == NetBlock.waitingForTor ? t.info : t.dim,
    );
    return Semantics(
      key: netBlockNoteKey,
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: block.byMode || block == NetBlock.epicboxOff || block == NetBlock.methodOff
            ? InkWell(
                onTap: () => block.byMode
                    ? openNetworkSection(context)
                    : openSettingsSection(context, SettingsSection.transactions),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      Text(text, textAlign: TextAlign.center, style: style),
                      // The way to the Network section, where the mode is changed.
                      if (block.byMode)
                        Text(
                          context.l10n.netChangeLink,
                          style: style?.copyWith(color: t.accentText, decoration: TextDecoration.underline),
                        ),
                    ],
                  ),
                ),
              )
            : Text(text, textAlign: TextAlign.center, style: style),
      ),
    );
  }
}
