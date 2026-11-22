// SPDX-License-Identifier: Apache-2.0
/// What the node screens say about a node: one word, a state, the status light's second line
/// and the tooltip's lines, the local node's stage line and time left (§15.2). Pure, so the
/// status bar, the node card and the local node panel say the same thing.
library;

import '../../address_format.dart' show serviceHost;
import '../../builtin_node.dart' show NodeStartException;
import '../../node_failover.dart' show NodeFailover;
import '../../l10n.dart' show AppLocalizations, localDigits, localInt, percentText;
import '../widgets/status.dart' show EState, ShownState;
import 'desk_node.dart';
import '../../settings_file/host_settings.dart' show hostSettings;
import 'models.dart' show ServiceHealth;
import '../../text_join.dart';

/// One node as the status bar and the panels show it.
class NodeView {
  const NodeView({
    required this.word,
    required this.state,
    required this.host,
    this.marker,
    this.eta,
    this.lines = const [],
    this.standIn,
  });

  /// A node in [shown]: its one word and state (state_language.dart).
  NodeView.of(AppLocalizations l, ShownState shown, {required this.host, this.marker, this.eta, this.lines = const [], this.standIn}) : word = shown.word(l), state = EState.of(shown);

  /// Synced, Behind, Not answering, Checking, Starting, Syncing, Stalled, Failed, Stopped.
  final String word;
  final EState state;

  /// The status light's host part ([serviceHost] applied), or "Local node".
  final String host;

  /// After the host, never cut: "12 behind", "no answer", "12 %", "stalled".
  final String? marker;

  /// The whole sync's time left ([syncEtaText]), after the marker where there is room: the
  /// status popover and the Node page, not the status light.
  final String? eta;

  /// The tooltip's lines, only the known ones.
  final List<String> lines;

  /// The public node standing in for the local node while it is starting or syncing.
  final NodeStandIn? standIn;

  String get second => marker == null ? host : metaLine([host, marker]);
}

/// A public node the wallet reads through while the local node catches up ([percent], when
/// known) or makes no progress ([notSyncing]).
class NodeStandIn {
  const NodeStandIn({required this.host, this.percent, this.notSyncing = false});

  final String host;
  final String? percent;
  final bool notSyncing;

  /// "Using node.example.org · the local node is catching up".
  String tip(AppLocalizations l) => notSyncing ? l.deskNodeTipNotSyncing(host) : l.deskNodeTipCatchingUp(host);

  /// The status bar's "the local node is catching up 29%" after "Using public node".
  String detail(AppLocalizations l) => percent == null ? l.deskNodeCatchingUp : l.deskNodeCatchingUpPct(percent!);

  /// The node popover's note.
  String note(AppLocalizations l) => notSyncing
      ? l.deskNodeNotSyncingNote(notSyncingAfter.inMinutes)
      : percent == null
      ? l.deskNodeCatchingUpNote
      : l.deskNodeCatchingUpNotePct(percent!);
}

/// 2914414 → "2,914,414" (`2.914.414` in German), for text shown.
String digits(AppLocalizations l, int n) => localInt(l, n);

String hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// "12%" of an overall progress 0–1 (floored: never 100% before Synced), in [l]'s language.
String syncPercent(AppLocalizations l, double overall) => percentText(l, (overall * 100).floor().clamp(0, 99));

/// "12%" of an overall progress 0–1, always the English form.
@Deprecated("Use syncPercent, which writes the percent in the user's language")
String percent(double overall) => '${(overall * 100).floor().clamp(0, 99)}%';

/// The whole sync's rough time left as the status popover and the Node page say it: "about
/// 2 h 30 min left", or "Calculating time left…" until there is a measured rate (and while
/// it is too rough to show, [roundSyncEta]).
String syncEtaText(AppLocalizations l, Duration? etaTotal) {
  final d = etaTotal == null ? null : roundSyncEta(etaTotal);
  if (d == null) return l.deskNodeEtaCalculating;
  final time = d.isAboutAMinute
      ? l.deskNodeEtaMinute
      : d.hours == 0
      ? l.deskNodeEtaMinutes(d.minutes)
      : d.minutes == 0
      ? l.deskNodeEtaHours(d.hours)
      : l.deskNodeEtaHoursMinutes(d.hours, d.minutes);
  return l.deskNodeEtaLeft(time);
}

/// [i]'s latency as shown, or null: while Tor is on ([torOn]) a figure this computer measured
/// directly is never shown, only one over Tor or the monitor's.
int? shownLatency(NodeInfo i, {bool torOn = false}) =>
    torOn && !i.latencyOverTor && !i.latencyFromMonitor && !isLocalNodeUrl(i.url) ? null : i.latencyMs;

/// Where an own node is, after "Your node · ": this computer, home network, VPN, or the host
/// of an own server.
String ownWhere(AppLocalizations l, NodeClass c, String url) => switch (c) {
  NodeClass.thisComputer => l.deskOwnClassThisComputer,
  NodeClass.homeNetwork => l.deskOwnClassHome,
  NodeClass.vpn => l.deskOwnClassVpn,
  NodeClass.ownServer || NodeClass.public => nodeHost(url),
};

/// "Your node · home network".
String ownLabel(AppLocalizations l, NodeClass c, String url) => l.deskOwnLabel(ownWhere(l, c, url));

/// [url]'s class as the screens show it: the info's (it knows an unlisted https node), else
/// the address's.
NodeClass shownClass(String url, NodeInfo? info, {bool mine = false}) => info?.nodeClass ?? nodeClassOf(url, mine: mine);

/// `192.168.1.24:<port>`: an own node's address with its port, no scheme.
String ownAddress(String url) {
  final u = Uri.tryParse(url.contains('://') ? url : 'http://$url');
  if (u == null || u.host.isEmpty) return url;
  final host = u.host.contains(':') ? '[${u.host}]' : u.host;
  return u.hasPort ? '$host:${u.port}' : host;
}

/// Whether [info] reads the node as behind the network (the amber "N behind").
bool nodeReadsBehind(String url, NodeInfo? info, {bool mine = false}) {
  if (info == null) return false;
  final behind = info.blocksBehind;
  final own = shownClass(url, info, mine: mine).own;
  return (behind != null && behind > syncedWithinBlocks) || (own && info.head == NodeHead.behind);
}

/// A remote node from its [NodeInfo] (null: nothing known yet). [health] is the wallet's own
/// view when the info has not come in. A node the wallet itself reaches ([health] ok: its tip
/// check or a sync answered) is never "Not answering" because the info probe failed, as one
/// over Tor can while the wallet syncs through it.
NodeView remoteNodeView(AppLocalizations l, String url, NodeInfo? info, {ServiceHealth? health, DateTime? downSince, bool torOn = false, bool mine = false, bool behindSettled = true}) {
  // An own node: "Your node" in the status bar, "Your node · 192.168.1.24:<port>" in the tooltip.
  final own = shownClass(url, info, mine: mine).own;
  final full = own ? metaLine([l.deskOwnYourNode, ownAddress(url)]) : nodeHost(url);
  final host = own ? l.deskOwnYourNode : serviceHost('Node', full); // l10n-ok: serviceHost's kind key
  final probeFailed = info?.state == NodeHealthState.down || info?.source == NodeInfoSource.none;
  if (probeFailed && health == ServiceHealth.ok) return NodeView.of(l, ShownState.synced, host: host, lines: [full]);
  // A blip (the wallet reads the node as checking) is not "Not answering" yet.
  if (probeFailed && health == ServiceHealth.checking) return NodeView.of(l, ShownState.checking, host: host, lines: [full]);
  // A slow answer is an answer: the probe failing beside it does not make the node silent.
  if (probeFailed && health == ServiceHealth.slow) return NodeView.of(l, ShownState.slow, host: host, lines: [full]);
  final down = health == ServiceHealth.down || probeFailed;
  if (down) {
    return NodeView.of(l, ShownState.notAnswering,
      host: host,
      marker: l.deskNodeMarkerNoAnswer,
      lines: [downSince == null ? full : l.deskNodeHostSince(full, hhmm(downSince)), l.deskNodeNotAnsweringLine],
    );
  }
  if (info == null) return NodeView.of(l, ShownState.checking, host: host, lines: [full]);
  final behind = info.blocksBehind;
  // An own node that is syncing: its own word, how far it has to go.
  if (own && info.head == NodeHead.syncing) {
    final h = info.height;
    return NodeView.of(l, ShownState.syncing,
      host: host,
      marker: behind != null && behind > 0 ? l.deskNodeMarkerBehind(digits(l, behind)) : null,
      lines: [
        metaLine([full, if (h != null && info.networkHeight != null) l.deskNodeHeightOf(digits(l, h), digits(l, info.networkHeight!))]),
        l.deskOwnSyncingLine,
      ],
    );
  }
  final h = info.height;
  final old = info.updateAvailable == true;
  final latency = shownLatency(info, torOn: torOn);
  final second = metaLine([
    if (latency != null) info.latencyOverTor ? l.deskNodeLatencyOverTor(digits(l, latency)) : l.deskNodeLatency(digits(l, latency)),
    if (info.version != null) 'v${info.version}',
    if (old && own && info.releasedVersion != null) l.deskNodeNewerOut(info.releasedVersion!),
  ]);
  if (nodeReadsBehind(url, info, mine: mine)) {
    // Behind for a moment is a node catching up: amber only once it has lasted.
    if (!behindSettled) return NodeView.of(l, ShownState.checking, host: host, lines: [full]);
    return NodeView.of(l, ShownState.behind,
      host: host,
      marker: behind == null ? null : l.deskNodeMarkerBehind(digits(l, behind)),
      lines: [
        metaLine([full, if (h != null && info.networkHeight != null) l.deskNodeHeightOf(digits(l, h), digits(l, info.networkHeight!))]),
        l.deskNodeBehindLine,
      ],
    );
  }
  return NodeView.of(l, ShownState.synced,
    host: host,
    lines: [
      metaLine([full, if (h != null) digits(l, h), if (behind != null) l.deskNodeAtTip]),
      if (second.isNotEmpty) second,
    ],
  );
}

/// The user's own node [url] as the Node page shows it, the one state its field's dot and its
/// panel's line both read (#76). [health] is the wallet's view of the node in use; it
/// speaks for the own node only while no public node stands in for it ([standIn] names the
/// node it stands in for): with one standing in, the own node's own answer ([info]) decides,
/// so a node that does not answer reads Not answering, never the stand-in's Synced.
NodeView ownNodeView(AppLocalizations l, String url, NodeInfo? info, {ServiceHealth? health, NodeFailover? standIn, bool mine = false}) {
  final standing = standIn != null && standIn.chosen == url;
  return remoteNodeView(l, url, info, health: !standing && health == ServiceHealth.ok ? health : null, mine: mine);
}

/// A node URL on this computer (the local node's own address).
bool isLocalNodeUrl(String url) {
  final h = nodeHost(url).toLowerCase();
  return h == '127.0.0.1' || h == 'localhost' || h == '::1' || h == '[::1]' || h == '0.0.0.0';
}

/// The local node (§16). [fallbackUrl] is the public node the wallet actually reads through
/// meanwhile (the wallet's own node URL when it is not the local one): the second line then
/// names that node, whatever the local node's phase, and the tooltip says which is which.
/// [notSyncing]: the node has made no progress for [notSyncingAfter] (`deskNodeNotSyncingProvider`).
NodeView localNodeView(AppLocalizations l, LocalNodeState? s, {String? fallbackUrl, bool notSyncing = false}) {
  final name = l.deskNodeLocal;
  final fallback = fallbackUrl == null || isLocalNodeUrl(fallbackUrl) ? null : nodeHost(fallbackUrl);
  final host = fallback != null ? serviceHost('Node', fallback) : name; // l10n-ok: serviceHost's row key
  if (s == null) return NodeView.of(l, ShownState.checking, host: host, lines: [name]);
  final p = s.progress;
  switch (s.phase) {
    case LocalNodePhase.starting:
      return NodeView.of(l, ShownState.starting,
        host: host,
        marker: l.deskNodeMarkerStarting,
        standIn: fallback == null ? null : NodeStandIn(host: fallback),
        lines: [name, l.deskNodeConnectingPeers, if (fallback != null) l.deskNodeUsingUntilSynced(fallback)],
      );
    case LocalNodePhase.syncing:
      final pct = p?.overall == null ? null : syncPercent(l, p!.overall!);
      final standIn = fallback == null ? null : NodeStandIn(host: fallback, percent: pct, notSyncing: notSyncing);
      if (notSyncing) {
        // Amber, not red: the wallet works through the public node meanwhile.
        return NodeView(
          word: ShownState.stalled.word(l),
          state: fallback == null ? EState.of(ShownState.stalled) : EState.warn,
          host: host,
          marker: l.deskNodeMarkerNotSyncing,
          standIn: standIn,
          lines: [
            metaLine([name, if (s.height != null) digits(l, s.height!)]),
            l.deskNodeNotSyncingNote(notSyncingAfter.inMinutes),
            if (fallback != null) l.deskNodeUsingMeanwhile(fallback),
          ],
        );
      }
      return NodeView.of(l, ShownState.syncing,
        standIn: standIn,
        host: host,
        marker: pct,
        eta: syncEtaText(l, s.etaTotal),
        lines: [
          metaLine([name, ?pct, syncEtaText(l, s.etaTotal)]),
          metaLine([if (p != null) stageLine(l, p), if (s.peers != null) l.deskNodePeers(s.peers!)]),
          fallback != null ? l.deskNodeUsingUntilSynced(fallback) : l.deskNodeNothingUntilSynced,
        ].where((line) => line.isNotEmpty).toList(),
      );
    case LocalNodePhase.synced:
      return NodeView.of(l, ShownState.synced,
        host: host,
        lines: [
          metaLine([name, if (s.height != null) digits(l, s.height!), l.deskNodeAtTip]),
          metaLine([if (s.peers != null) l.deskNodePeers(s.peers!), if (s.version != null) 'v${s.version}', if (s.uptime != null) l.deskNodeRunning(duration(l, s.uptime!))]),
          if (fallback != null) l.deskNodeStillUsing(fallback),
        ],
      );
    case LocalNodePhase.error:
      if (s.stalled) {
        return NodeView.of(l, ShownState.stalled,
          host: host,
          marker: l.deskNodeMarkerStalled,
          lines: [
            metaLine([name, if (s.height != null) digits(l, s.height!)]),
            l.deskNodeNoProgress,
            if (fallback != null) l.deskNodeUsingMeanwhile(fallback),
          ],
        );
      }
      return NodeView.of(l, ShownState.failed, host: host, marker: l.deskNodeMarkerFailed, lines: [name, failureLine(l, s), if (fallback != null) l.deskNodeUsingMeanwhile(fallback)]);
    case LocalNodePhase.stopped:
      return NodeView.of(l, ShownState.stopped,
        host: host,
        marker: l.deskNodeMarkerStopped,
        lines: [name, l.deskNodeStartIt, if (fallback != null) l.deskNodeUsingMeanwhile(fallback)],
      );
  }
}

/// Why the local node failed, as a detail after the word (§19).
String failureLine(AppLocalizations l, LocalNodeState s) => switch (s.failure) {
  NodeFailure.portInUse => l.deskNodeFailPort('${hostSettings.localNodeApiPort}'),
  NodeFailure.diskLow => l.deskNodeFailDisk,
  NodeFailure.binaryMissing => l.deskNodeFailMissing,
  NodeFailure.exited => switch (_exitCode(s.reason)) { final code? => l.deskNodeFailExitedCode(code), _ => l.deskNodeFailExited },
  _ => s.reason ?? l.deskNodeFailDefault,
};

/// Why a start of the local node failed, as a detail ([failureLine]'s words; the exception's
/// message is English, for logs).
String startFailureLine(AppLocalizations l, NodeStartException e) => switch (e.failure) {
  NodeFailure.portInUse => l.deskNodeFailPort('${e.port ?? hostSettings.localNodeApiPort}'),
  NodeFailure.diskLow => l.deskNodeFailDisk,
  NodeFailure.binaryMissing => l.deskNodeFailMissing,
  NodeFailure.exited => switch (_exitCode(e.message)) { final code? => l.deskNodeFailExitedCode(code), _ => l.deskNodeFailExited },
  _ => l.deskNodeFailDefault,
};

String? _exitCode(String? reason) => RegExp(r'(?:exit code|code)\s*(-?\d+)').firstMatch(reason ?? '')?[1];

/// The stage's name for the panel's detail.
String stageName(AppLocalizations l, SyncStage s) => switch (s) {
  SyncStage.waitingForPeers => l.deskNodeStageWaiting,
  SyncStage.headers => l.deskNodeStageHeaders,
  SyncStage.chainStateDownload => l.deskNodeStageChainDownload,
  SyncStage.chainStateKernels => l.deskNodeStageKernels,
  SyncStage.chainStateRangeProofs => l.deskNodeStageRangeProofs,
  SyncStage.chainStateProcessing => l.deskNodeStageProcessing,
  SyncStage.blocks => l.deskNodeStageBlocks,
  SyncStage.compacting => l.deskNodeStageCompacting,
  SyncStage.shuttingDown => l.deskNodeStageStopping,
  SyncStage.synced || SyncStage.unknown => l.deskNodeStageSyncing,
};

String _gb(int bytes) => (bytes / 1e9).toStringAsFixed(1);

String _millions(int n) => (n / 1e6).toStringAsFixed(1);

/// The stage line: the stage in its own units, never a second percentage (§15.2).
String stageLine(AppLocalizations l, SyncProgress p) {
  final d = p.done, t = p.total;
  final known = d != null && t != null && t > 0;
  return switch (p.stage) {
    SyncStage.waitingForPeers => l.deskNodeLineWaiting,
    SyncStage.headers => known ? l.deskNodeLineHeaders(digits(l, d), digits(l, t)) : l.deskNodeLineHeadersBare,
    SyncStage.chainStateDownload => known ? l.deskNodeLineChain(localDigits(l, _gb(d)), localDigits(l, _gb(t))) : l.deskNodeLineChainBare,
    SyncStage.chainStateKernels => known ? l.deskNodeLineKernels(_millions(d), _millions(t)) : l.deskNodeLineKernelsBare,
    SyncStage.chainStateRangeProofs => known ? l.deskNodeLineRangeProofs(_millions(d), _millions(t)) : l.deskNodeLineRangeProofsBare,
    SyncStage.chainStateProcessing => l.deskNodeLineProcessing,
    SyncStage.blocks => known ? l.deskNodeLineBlocks(digits(l, d), digits(l, t)) : l.deskNodeLineBlocksBare,
    SyncStage.compacting => l.deskNodeLineCompacting,
    SyncStage.shuttingDown => l.deskNodeLineStopping,
    SyncStage.synced || SyncStage.unknown => l.deskNodeLineSyncing,
  };
}

/// "5 d 7 h", "9 h 40 min", "9 h", "2 min".
String duration(AppLocalizations l, Duration d) {
  final days = d.inDays, h = d.inHours, m = d.inMinutes % 60;
  if (days > 0) return l.deskNodeDurationDh(days, h % 24);
  if (h > 0) return m == 0 ? l.deskNodeDurationH(h) : l.deskNodeDurationHm(h, m);
  return l.deskNodeDurationM(d.inMinutes);
}

/// "5.2 GB", "820 MB".
/// `1.2 GB` or `640 MB`, in [l]'s decimal separator when given (`1,2 GB`).
String bytesText(int b, [AppLocalizations? l]) {
  final gb = _gb(b);
  return b >= 1e9 ? '${l == null ? gb : localDigits(l, gb)} GB' : '${(b / 1e6).round()} MB';
}

/// The step of the sync strip a stage belongs to: 0 headers, 1 chain state, 2 blocks, 3 synced;
/// null while waiting for peers.
int? stripStep(SyncStage s) => switch (s) {
  SyncStage.waitingForPeers => null,
  SyncStage.headers => 0,
  SyncStage.chainStateDownload || SyncStage.chainStateKernels || SyncStage.chainStateRangeProofs || SyncStage.chainStateProcessing => 1,
  SyncStage.blocks => 2,
  SyncStage.synced => 3,
  _ => null,
};
