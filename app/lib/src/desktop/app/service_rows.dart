// SPDX-License-Identifier: Apache-2.0
/// The services' status items: Node, then Epicbox, Mailboxes, HTTP and Tor, each with a name, one word
/// for its state and the lines of its hover card. The status bar draws them as its lights
/// (`status_bar.dart`), the phone-width top bar as glyphs; a click opens that service's
/// popover or settings.
library;

import '../../state_language.dart' show torShownState;
import '../../advanced.dart' show NetworkMode, NetworkModeRestricted;
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../desk_l10n.dart';
import '../data/desk_node.dart';
import '../data/net_mode_view.dart';
import 'desk_failover.dart';
import 'status_popover.dart' show graceRailItems;
import '../../connection_grace.dart' show connectionGraceProvider;
import '../../epic1.dart' show Mailbox;
import '../../mailboxes.dart' show MailboxReach, mailboxReach;
import '../../relay_alias.dart' show mailboxName;
import '../data/server_lists.dart' show shownHost;
import '../data/node_view.dart';
import '../data/tor_view.dart' as tor_view;
import '../data/tor_view.dart' hide isLocalNodeUrl;
import '../data/node_switch.dart' show deskNodeSwitchProvider, nodeSwitchView;
import '../../ui/network_mode_text.dart' show statusOffByModeWord;
import '../screens/settings/prefs.dart';
import '../screens/settings/settings_http.dart' show httpRun;
import '../screens/settings/settings_mailboxes.dart' show deskMailboxListProvider;
import '../widgets/http_reach.dart' show deskHttpReachClosedProvider;
import '../widgets/kit.dart';

/// One row's content, whatever the service.
class ServiceItem {
  const ServiceItem({
    required this.icon,
    required this.name,
    required this.word,
    required this.state,
    required this.second,
    this.marker,
    this.lines = const [],
    this.note,
    required this.open,
    required this.jump,
    this.byMode = false,
    this.standIn,
  });

  final IconData icon;
  final String name;
  final String word;
  final EState state;

  /// The line under the name: a host or a status word; "–" when off.
  final String second;

  /// After [second], never cut ("12 %", "no answer").
  final String? marker;
  final List<String> lines;

  /// Prose under the lines, wrapped at a reading width (the Tor row's explanation).
  final String? note;

  /// The hover card's last line: where a click goes.
  final String open;
  final SettingsJump jump;

  /// The mode turned this service off: a click opens the Network section ([opens]).
  final bool byMode;

  /// The node row only: the public node standing in for the local node.
  final NodeStandIn? standIn;

  /// The row of a service the network mode turns off: neutral, "Off (Node only)", nothing is
  /// being checked; a click opens the Network section, not the service's switch.
  ServiceItem offByMode(AppLocalizations l, NetworkMode mode) => ServiceItem(
    icon: icon,
    name: name,
    word: statusOffByModeWord(l, mode),
    state: EState.off,
    second: statusOffByModeWord(l, mode),
    lines: [l.statusOffByModeDetailNet],
    open: l.deskRailOpenNetworkPrivacy,
    jump: jump,
    byMode: true,
  );

  /// Where a click goes: the service's own switch, or the Network section when the mode turned
  /// the service off (its own switch would not help).
  SettingsJump get opens => byMode ? SettingsJump.network : jump;
}

/// The Epicbox, HTTP and Tor rows of a status (null: nothing known yet).
List<ServiceItem> receivingRailItems(AppLocalizations l, ServiceStatus? st, DeskSettings settings, {bool reachClosed = false}) {
  final eb = st?.epicboxHealth ?? ServiceHealth.checking;
  final ebHost = st == null ? null : shownHost(st.epicbox);
  var tor = netTorState(settings, st);
  final ebWay = torWay(TorRoute.epicbox, tor);
  final ebWaits = eb != ServiceHealth.off && epicboxWaitsForTor(settings, st);
  final blocked = st != null && st.epicboxBlocked && eb == ServiceHealth.down && !ebWaits;
  // One word per state (state_language.dart): a connection is Connected, never On (#29).
  final ebWord = switch (eb) {
    // Tor failed: Epicbox is not connected (as its Receive line), Tor's own row says why.
    _ when ebWaits && ebWay == TorWay.blocked => ShownState.notConnected.word(l),
    _ when ebWaits => ShownState.waitingTor.word(l),
    _ when blocked => l.deskEpicboxBlockedWord,
    ServiceHealth.ok => ShownState.connected.word(l),
    ServiceHealth.checking => ShownState.connecting.word(l),
    ServiceHealth.slow => ShownState.slow.word(l),
    ServiceHealth.down => ShownState.notAnswering.word(l),
    ServiceHealth.off => ShownState.off.word(l),
  };
  const ebName = 'Epicbox'; // l10n-ok: product name
  final items = [
    ServiceItem(
      icon: EIcons.epicbox,
      name: ebName,
      word: st == null ? ShownState.checking.word(l) : ebWord,
      state: st == null
          ? EState.of(ShownState.checking)
          : ebWaits
          ? (ebWay == TorWay.blocked ? EState.risk : EState.active)
          : stateOf(eb),
      // Tor only says what it waits for on the row itself; the other modes keep the host.
      second: ebWaits && settings.advanced.networkMode == NetworkMode.torOnly
          ? ebWord
          : eb == ServiceHealth.off || ebHost == null
          ? '–'
          : serviceHost('Epicbox', ebHost), // l10n-ok: product name
      lines: [
        if (eb != ServiceHealth.off && ebHost != null) ebHost,
        if (eb != ServiceHealth.off && ebWay == TorWay.overTor) l.deskRailOverTor,
        if (ebWaits) l.deskRailWaitsForTor,
        if (blocked) l.epicboxBlockedBody(ebHost ?? '') else if (eb == ServiceHealth.down && !ebWaits) l.epicboxDownBody(ebHost ?? ''),
      ],
      open: l.deskRailOpenEpicbox(ebName),
      jump: SettingsJump.epicbox,
    ),
  ];
  // Settings › Transactions › Direct; a listener that is on, starting or failed keeps its row.
  // Always listed: off, its row and the bar's glyph say so and open the switch.
  final run = httpRun(st);
  final public = settings.publicMode;
  items.add(
    ServiceItem(
      icon: EIcons.http,
      name: l.methodDirectHttp,
      word: switch (run) {
        HttpRun.on => ShownState.receiving.word(l),
        HttpRun.busy => ShownState.starting.word(l),
        HttpRun.failed => ShownState.notReceiving.word(l),
        HttpRun.off => ShownState.off.word(l),
      },
      state: switch (run) {
        // Listening, but the internet does not reach the port: not a green On.
        HttpRun.on => reachClosed ? EState.warn : EState.ok,
        HttpRun.busy => EState.active,
        HttpRun.failed => EState.risk,
        HttpRun.off => EState.off,
      },
      second: switch (run) {
        HttpRun.on => public ? l.deskRailReceivingInternet : l.deskRailReceivingLocal,
        HttpRun.busy => l.deskRailStarting,
        HttpRun.failed => st?.httpProblem == HttpProblem.portInUse || st?.httpProblem == HttpProblem.portUnavailable ? l.deskRailPortInUse : l.deskRailStopped,
        HttpRun.off => '–',
      },
      lines: [
        if (run != HttpRun.off) public ? l.deskRailPortInternet('${settings.httpPort}') : l.deskRailPortLocal('${settings.httpPort}'),
        if (run == HttpRun.failed && st?.httpProblem != null) httpProblemText(l, st!.httpProblem!, st.httpProblemPort ?? settings.httpPort),
      ],
      open: l.deskRailOpenHttp,
      jump: SettingsJump.http,
    ),
  );
  if (DeskFeatures.tor) {
    // The one Tor switch, always shown: Off, Starting, Connected, Not connected. A click opens
    // Settings › Privacy, where the switch is. With it off, Link · Tor may run tor for
    // payments alone (item 2): the row then shows that tor, "For payments".
    final included = st?.torIncluded ?? true;
    final forPay = included && tor == TorState.off && torPayWantedIn(settings);
    if (forPay) tor = torProcessState(settings, st);
    final word = included ? torWord(l, tor) : l.deskRailTorNotInBuild;
    items.add(
      ServiceItem(
        icon: EIcons.tor,
        name: 'Tor', // l10n-ok: product name
        word: word,
        // Tor's word and dot from its one state (torShownState), as everywhere.
        state: !included ? EState.off : EState.of(torShownState(tor)),
        second: tor == TorState.starting ? l.deskRailStartingDots : (forPay ? l.deskRailTorForPayments : word),
        marker: tor == TorState.starting ? percentText(l, st?.torProgress ?? 0) : null,
        note: included ? torNetworkHint(l) : null,
        lines: [
          if (tor == TorState.failed && st?.torProblem != null) st!.torProblem!,
          if (tor == TorState.on && st?.tor == ServiceHealth.slow) l.deskRailTorSlow(st?.torProblem ?? l.deskRailTorNoAddress),
        ],
        open: l.deskRailOpenNetworkPrivacy,
        jump: SettingsJump.network,
      ),
    );
  }
  // Node only keeps the node and the Tor that carries it; Epicbox and Link are off. Kill
  // switch turns every service off.
  final mode = settings.advanced.networkMode;
  return mode.restricted ? [for (final i in items) mode == NetworkMode.nodeOnly && i.icon == EIcons.tor ? i : i.offByMode(l, mode)] : items;
}

/// The epic1 mailboxes' row: the [list] the wallet reads, apart from the Epicbox server of the
/// legacy address.
ServiceItem mailboxRailItem(AppLocalizations l, ServiceStatus? st, DeskSettings settings, List<Mailbox> list, {bool noneReachable = false}) {
  final mode = settings.advanced.networkMode;
  final way = torWay(TorRoute.epicbox, netTorState(settings, st));
  final reach = mailboxReach(list, noneReachable: noneReachable);
  final (shown, state) = switch (reach) {
    _ when st == null => (ShownState.checking, EState.of(ShownState.checking)),
    _ when way == TorWay.blocked => (ShownState.notConnected, EState.risk),
    _ when way == TorWay.wait => (ShownState.waitingTor, EState.active),
    MailboxReach.listening => (ShownState.connected, EState.ok),
    MailboxReach.connecting => (ShownState.connecting, EState.active),
    MailboxReach.none => (ShownState.notConnected, EState.risk),
  };
  final waits = way == TorWay.wait || way == TorWay.blocked;
  final item = ServiceItem(
    icon: EIcons.mailboxes,
    name: l.deskMbTitle,
    word: shown.word(l),
    state: state,
    second: l.deskMbCount(list.length),
    lines: [
      for (final m in list) mailboxName(m.host),
      if (way == TorWay.overTor) l.deskRailOverTor,
      if (waits) l.deskRailWaitsForTor else if (st != null && reach == MailboxReach.none) l.deskRecvNoMailbox,
    ],
    open: l.deskRailOpenEpicbox(l.deskMbTitle),
    jump: SettingsJump.mailboxes,
  );
  return mode.restricted ? item.offByMode(l, mode) : item;
}

/// The Node row from a [NodeView].
ServiceItem nodeRailItem(AppLocalizations l, NodeView v) => ServiceItem(
  icon: EIcons.node,
  // "Public node · 29%": the node the wallet reads through, not the local one catching up.
  name: v.standIn == null ? l.deskRailNode : l.deskBarPublicNode,
  standIn: v.standIn,
  word: v.word,
  state: v.state,
  second: v.host,
  marker: v.marker,
  lines: v.lines,
  open: l.deskRailOpenNode,
  jump: SettingsJump.node,
);

/// How often a remote node is asked again: the network's tip (the "behind" check),
/// the version and the latency. The node's own height and whether it answers come with every
/// wallet status; the info is also asked again when the node changes or answers again.
const Duration serviceNodeRefresh = Duration(minutes: 5);

/// The services: Node, Epicbox, HTTP, Tor. Their icons side by side (the phone-width top bar),
/// or, with [builder], laid out another way (the status bar).
class ServiceRows extends ConsumerStatefulWidget {
  const ServiceRows({super.key, this.builder});

  /// Lays the rows out another way (the status bar's lights); the rows' content stays this one.
  final Widget Function(BuildContext context, List<ServiceItem> items)? builder;

  @override
  ConsumerState<ServiceRows> createState() => _ServiceRowsState();
}

/// The OS text scale a glyph row follows before it would outgrow its height.
const double serviceMaxTextScale = 1.2;

/// The clock the "since" time of a node that does not answer reads (tests set it).
DateTime Function() serviceClock = DateTime.now;

class _ServiceRowsState extends ConsumerState<ServiceRows> {
  Timer? _refresh;
  String? _url;

  /// When the wallet's node stopped answering; null while it answers.
  DateTime? _downSince;

  /// When the node began to read behind; null while it does not.
  DateTime? _behindSince;
  Timer? _behindTimer;

  @override
  void initState() {
    super.initState();
    _refresh = Timer.periodic(serviceNodeRefresh, (_) {
      final u = _url;
      if (mounted && u != null) ref.invalidate(deskNodeInfoProvider(u));
    });
  }

  @override
  void dispose() {
    _refresh?.cancel();
    _behindTimer?.cancel();
    super.dispose();
  }

  /// The node is on this computer: never over Tor, so Tor only does not hold it.
  bool _localNode(SettingsPrefs prefs, ServiceStatus? status) =>
      status != null && tor_view.isLocalNodeUrl((prefs.typedNode ?? status.node).url);

  /// Notes when the node began to read down (the row's "since"); [deskNodeHealthProvider] holds the
  /// blip back, so the row says Not answering only once the node has been down for its window.
  void _trackDown(ServiceHealth raw) {
    if (raw == ServiceHealth.down) {
      _downSince ??= serviceClock();
    } else {
      _downSince = null;
    }
  }

  /// Whether a node reading [behind] has done so for [window]; arms a rebuild for when it has.
  bool _behindSettled(bool behind, Duration window) {
    if (!behind) {
      _behindSince = null;
      _behindTimer?.cancel();
      _behindTimer = null;
      return true;
    }
    final since = _behindSince ??= serviceClock();
    final rest = window - serviceClock().difference(since);
    if (rest <= Duration.zero) return true;
    _behindTimer ??= Timer(rest, () {
      _behindTimer = null;
      if (mounted) setState(() {});
    });
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // The node answers the wallet again: what it says of itself is asked again too.
    ref.listen(deskProvider.select((s) => s.status?.nodeHealth), (was, now) {
      final u = _url;
      if (u != null && was != null && was != ServiceHealth.ok && now == ServiceHealth.ok) ref.invalidate(deskNodeInfoProvider(u));
    });
    final status = ref.watch(deskProvider.select((s) => s.status));
    final settings = ref.watch(deskProvider.select((s) => s.settings));
    final prefs = ref.watch(settingsPrefsProvider);
    final p = ref.read(settingsPrefsProvider.notifier);
    final NodeView node;
    if (prefs.builtin) {
      _url = null;
      // The node the wallet actually reads through: the public fallback until the local node
      // takes over, whatever the local node's phase.
      node = localNodeView(context.l10n, ref.watch(deskLocalNodeProvider).value, fallbackUrl: status?.node.url, notSyncing: ref.watch(deskNodeNotSyncingProvider));
    } else if (status == null) {
      _url = null;
      node = NodeView.of(l, ShownState.checking, host: '–');
    } else {
      final url = (prefs.typedNode ?? status.node).url;
      _url = url;
      _trackDown(status.nodeHealth);
      final health = ref.watch(deskNodeHealthProvider) ?? status.nodeHealth;
      final torState = netTorState(settings, status);
      final info = ref.watch(deskNodeInfoProvider(url)).value;
      final shownInfo = info?.withNodeHeight(status.nodeHeight);
      final behindSettled = _behindSettled(nodeReadsBehind(url, shownInfo), ref.watch(nodeBlipWindowProvider));
      final v = remoteNodeView(
        context.l10n,
        url,
        shownInfo,
        behindSettled: behindSettled,
        health: health,
        downSince: health == ServiceHealth.down ? _downSince : null,
        torOn: torState != TorState.off,
      );
      final tor = torNodeLines(context.l10n, url, torState);
      // Node failover: the chosen node, under the one standing in for it this session.
      final failover = ref.watch(deskFailoverProvider);
      final instead = failover == null ? const <String>[] : [l.deskNodeFailoverInsteadOf(nodeHost(failover.chosen))];
      node = tor.isEmpty && instead.isEmpty
          ? v
          : NodeView(word: v.word, state: v.state, host: v.host, marker: v.marker, lines: [...instead, ...v.lines, ...tor]);
    }
    // A node switch the user started says what happens at once, before the wallet has moved.
    final moving = ref.watch(deskNodeSwitchProvider);
    var nodeItem = nodeRailItem(l, moving == null ? node : nodeSwitchView(l, moving));
    final netMode = settings.advanced.networkMode;
    if (netMode == NetworkMode.killSwitch) {
      nodeItem = nodeItem.offByMode(l, netMode);
    } else if (netMode == NetworkMode.torOnly && netTorState(settings, status) != TorState.on && !(prefs.builtin || _localNode(prefs, status))) {
      // Tor only, Tor not up yet: the node waits for it and goes nowhere else.
      nodeItem = ServiceItem(
        icon: nodeItem.icon,
        name: nodeItem.name,
        word: l.deskRailWaitingTor,
        state: EState.active,
        second: l.deskRailWaitingTor,
        lines: [l.deskRailWaitsForTor],
        open: nodeItem.open,
        jump: nodeItem.jump,
      );
    }
    final reachClosed = settings.publicMode && httpRun(status) == HttpRun.on && ref.watch(deskHttpReachClosedProvider);
    // Right after the start and a return to the front, servers that do not answer yet read
    // Connecting (item 11, connection_grace.dart).
    final receiving = receivingRailItems(l, status, settings, reachClosed: reachClosed);
    if (ref.watch(deskEpic1OnProvider)) {
      final list = ref.watch(deskMailboxListProvider);
      receiving.insert(1, mailboxRailItem(l, status, settings, list, noneReachable: ref.read(deskMailboxListProvider.notifier).noneReachable));
    }
    final items = graceRailItems(l, [nodeItem, ...receiving], grace: ref.watch(connectionGraceProvider));
    if (widget.builder != null) return widget.builder!(context, items);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (final i in items) SizedBox(width: Ctl.md, child: ServiceRow(item: i, onTap: () => p.jumpTo(i.opens)))],
    );
  }
}

/// A service as its glyph with the state, 40 high; hover shows its card, a click its settings.
class ServiceRow extends StatefulWidget {
  const ServiceRow({super.key, required this.item, required this.onTap});

  final ServiceItem item;
  final VoidCallback onTap;

  @override
  State<ServiceRow> createState() => _RailRowState();
}

class _RailRowState extends State<ServiceRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    final i = widget.item;
    final card = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            EStateDot(i.state),
            SizedBox(width: Sp.x2),
            Text(metaLine([i.name, i.word]), style: ts.small.copyWith(color: c.text, fontWeight: FontWeight.w600)),
          ],
        ),
        SizedBox(height: Sp.x1),
        for (final l in i.lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 1),
            child: Text(l, style: ts.mono(size: Fs.xs, color: c.dim)),
          ),
        SizedBox(height: Sp.x2),
        Text(i.open, style: ts.caption.copyWith(color: c.accentText)),
      ],
    );
    final content = Center(child: EStatusGlyph(icon: i.icon, state: i.state, label: '${i.name}: ${i.word}', size: 16.u));
    return ETip.card(
      card,
      child: Semantics(
        button: true,
        label: '${i.open}: ${i.word}',
        // One line each: '. ' would add full stops in Thai and Chinese.
        hint: [...i.lines, ?i.note].join('\n'),
        excludeSemantics: true,
        child: EInkWell(
          onTap: widget.onTap,
          onHover: (v) => setState(() => _hover = v),
          borderRadius: BorderRadius.circular(Rad.sm),
          child: Container(
            height: 40.u,
            decoration: BoxDecoration(color: _hover ? c.hover : null, borderRadius: BorderRadius.circular(Rad.sm)),
            // The row is 40 u in every state; the OS text scale follows up to the size where
            // the two lines still fit (the interface scale is already in `u`).
            child: MediaQuery.withClampedTextScaling(maxScaleFactor: serviceMaxTextScale * deskScale, child: content),
          ),
        ),
      ),
    );
  }
}
