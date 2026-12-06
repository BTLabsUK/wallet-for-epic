// SPDX-License-Identifier: Apache-2.0
/// The node and Epicbox statuses the phone shows, settled: a status that leaves online for
/// offline, or for syncing, shows only once it has lasted [statusSettle]. Short node drops that
/// mend, and short refreshes, show nothing; a lost Epicbox connection reads connecting while
/// it is retried; a way back to online or connecting shows at once.
/// The header icons, the network status card and Receive all read [walletStatusProvider], so
/// they never disagree and nothing debounces twice.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_log.dart';
import 'node_failover_engine.dart' show FailoverSearch;
import 'node_failover_phone.dart' show nodeFailoverWatchProvider;
import 'phone_tor.dart';
import 'presence/presence.dart' show Presence, presenceProvider;
import 'tor_phone.dart' show phoneTorState;
import 'tor_routes.dart';
import 'providers.dart';
import 'ui/status.dart';

/// How long node offline, node syncing and Epicbox offline must last before they show.
/// LEPIC's listener retries a dropped connection after 0.5–1 s and again 1–2 s later, so a
/// blip mends within it; a relay or node that is really gone shows after 5 s.
const Duration statusSettle = Duration(seconds: 5);

/// How long the node must fail before it reads offline: a slow or lost answer inside this
/// window is a network blip (the owner 2026-11-01, "connection warnings"). After [statusSettle] the
/// status reads connecting (amber); only after [nodeSettle] it reads offline, shows red and lets
/// node failover start.
const Duration nodeSettle = Duration(seconds: 25);

/// Whether the node has failed for [nodeSettle] without a break (the settled status says so).
final nodeDownSettledProvider = NotifierProvider<NodeDownSettled, bool>(NodeDownSettled.new);

class NodeDownSettled extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(sessionProvider);
    return false;
  }

  void set(bool to) => state = to;
}

/// [nodeSettle]; a test gives it another length.
final nodeSettleProvider = Provider<Duration>((ref) => nodeSettle);

/// How long after tor came up the relay's first connection over it may take before a lost
/// one reads as offline again: a tor just up often fails its first connection to
/// an onion, and builds a circuit to the relay in up to about half a minute.
const Duration torRelayGrace = Duration(seconds: 60);

/// The statuses as they are this moment, from the node's tip, the refresh, the balances and
/// the listener ([walletStatus]). The UI reads [walletStatusProvider] instead.
final rawWalletStatusProvider = Provider<WalletStatus>((ref) {
  final home = ref.watch(homeProvider);
  final data = home.value;
  final syncing = data != null && (home.isLoading || data.syncing);
  return walletStatus(
    tip: ref.watch(nodeTipProvider),
    syncing: syncing,
    percent: syncing ? ref.watch(syncProgressProvider) : null,
    summary: data?.summary,
    listener: ref.watch(listenerProvider),
    // The phone's Tor controller runs from Home on; the status never starts it itself.
    waitingForTor:
        ref.exists(phoneTorProvider) &&
        torWay(TorRoute.epicbox, phoneTorState(ref.watch(phoneTorProvider))) ==
            TorWay.wait,
  );
});

/// What node failover is doing for the open wallet (`node_failover_phone.dart` writes it): while
/// it searches, a node that reads offline is shown as connecting.
final nodeFailoverSearchProvider = NotifierProvider<NodeFailoverSearchState, FailoverSearch>(
  NodeFailoverSearchState.new,
);

class NodeFailoverSearchState extends Notifier<FailoverSearch> {
  @override
  FailoverSearch build() {
    ref.watch(sessionProvider);
    return FailoverSearch.idle;
  }

  void set(FailoverSearch to) => state = to;
}

/// [rawWalletStatusProvider], settled by [statusSettle]. While node failover searches
/// ([nodeFailoverSearchProvider]), a settled offline node reads connecting.
final walletStatusProvider =
    NotifierProvider<WalletStatusNotifier, WalletStatus>(
      WalletStatusNotifier.new,
    );

class WalletStatusNotifier extends Notifier<WalletStatus> {
  /// Runs while the raw node status is offline or syncing and the shown one is not yet.
  Timer? _node;

  /// Runs while the raw Epicbox status is offline and the shown one is not yet.
  Timer? _epicbox;

  /// The relay's connection waited for Tor and has not been up over it since ([_heldForTor]).
  bool _torWaited = false;

  /// Runs while the raw node reads offline and [offlineSettled] is not yet.
  Timer? _nodeDown;

  /// The node has read offline for [nodeSettle] without a break.
  bool _offlineSettled = false;

  /// Whether a node reading offline has lasted [nodeSettle]: node failover starts only then.
  bool get offlineSettled => _offlineSettled;

  /// Sets [_offlineSettled] and tells [nodeDownSettledProvider] a microtask later.
  void _setSettled(bool to) {
    if (_offlineSettled == to) return;
    _offlineSettled = to;
    scheduleMicrotask(() {
      if (ref.mounted) ref.read(nodeDownSettledProvider.notifier).set(to);
    });
  }

  /// Runs from tor up until [torRelayGrace] while [_torWaited].
  Timer? _torGrace;

  /// The app left the front and has not finished a return ([presenceProvider]): no settle timer
  /// runs, so none fires on a thaw with what it read before the app left. The return settles
  /// again from the status as it is then.
  bool _away = false;

  void _stopTimers() {
    _node?.cancel();
    _epicbox?.cancel();
    _torGrace?.cancel();
    _nodeDown?.cancel();
    _node = _epicbox = _torGrace = _nodeDown = null;
  }

  /// Counts the builds. The notifier lives on across rebuilds, so `ref.mounted` stays true
  /// after a new wallet replaced a build: a settle queued by the old one checks this.
  int _build = 0;

  /// The settled status before the failover search is laid over it ([_overlay]).
  late WalletStatus _base;

  @override
  WalletStatus build() {
    // A new wallet starts over; within one, the raw status only feeds this.
    ref.watch(sessionProvider);
    final gen = ++_build;
    ref.onDispose(() {
      _stopTimers();
      _offlineSettled = false;
      _torWaited = false;
    });
    ref.listen(presenceProvider.select((p) => p.presence == Presence.front), (_, front) {
      if (front) return;
      _away = true;
      _stopTimers();
    });
    ref.listen(presenceProvider.select((p) => p.returned), (_, _) {
      _away = false;
      if (gen == _build && ref.mounted) _settle(_heldForTor(ref.read(rawWalletStatusProvider)));
    });
    // The raw status may be rebuilt while a widget builds, when no provider may change: the
    // settled one follows a microtask later.
    ref.listen(
      rawWalletStatusProvider,
      (_, raw) => scheduleMicrotask(() {
        if (gen == _build && ref.mounted) _settle(_heldForTor(raw));
      }),
    );
    ref.listen(
      nodeFailoverSearchProvider,
      (_, _) => scheduleMicrotask(() {
        if (gen == _build && ref.mounted) _publish();
      }),
    );
    final raw = _heldForTor(ref.read(rawWalletStatusProvider));
    // Nothing shown yet: what waits for the settle time starts as connecting.
    final first = _settle(raw, (
      node: NodeStatus(NodeState.connecting, height: raw.node.height),
      epicbox: raw.epicbox == null ? null : EpicboxState.connecting,
    ));
    _base = first;
    _loggedEpicbox = first.epicbox;
    return _overlay(first);
  }

  /// A search for a node that answers reads connecting, not offline: one is about to be used.
  /// A node behind stays as it is (it answers), and so does a search that found nothing.
  WalletStatus _overlay(WalletStatus settled) {
    final node = settled.node;
    if (node.state != NodeState.offline ||
        node.behind != null ||
        ref.read(nodeFailoverSearchProvider) != FailoverSearch.searching) {
      return settled;
    }
    return (
      node: NodeStatus(NodeState.connecting, tip: node.tip, height: node.height),
      epicbox: settled.epicbox,
    );
  }

  /// Shows the settled status with the search laid over it.
  void _publish() {
    final next = _overlay(_base);
    _logFlips(state, next);
    state = next;
  }

  /// Shows [raw] where it may show now, keeps [shown] (the current state) where it must
  /// first last, and starts or stops the timers to match. Returns the new state.
  WalletStatus _settle(WalletStatus raw, [WalletStatus? shown]) {
    final before = shown ?? _base;
    // A node that does not answer (not one that is behind) first reads connecting, and
    // offline once it has failed for [nodeSettle].
    final rawOffline = raw.node.state == NodeState.offline && raw.node.behind == null;
    if (!rawOffline) {
      _nodeDown?.cancel();
      _nodeDown = null;
      _setSettled(false);
    } else if (!_offlineSettled && ref.read(nodeSettleProvider) <= Duration.zero) {
      _setSettled(true);
    } else if (!_offlineSettled) {
      _nodeDown ??= Timer(ref.read(nodeSettleProvider), () {
        _nodeDown = null;
        _setSettled(true);
        if (!ref.mounted) return;
        _show(node: _heldForTor(ref.read(rawWalletStatusProvider)).node);
      });
    }
    final holdOffline = rawOffline && !_offlineSettled;
    final node = holdOffline || _waits(raw.node.state, before.node.state)
        ? before.node
        : raw.node;
    // A lost connection is retried at once: until offline has lasted, it reads connecting,
    // never the online it no longer is.
    final epicbox = _epicboxWaits(raw.epicbox, before.epicbox)
        ? EpicboxState.connecting
        : raw.epicbox;

    if (identical(node, raw.node) || (holdOffline && node.state == NodeState.connecting)) {
      _node?.cancel();
      _node = null;
    } else {
      _node ??= Timer(statusSettle, () {
        _node = null;
        if (!ref.mounted) return;
        final now = _heldForTor(ref.read(rawWalletStatusProvider)).node;
        final blip = _nodeDown != null && !_offlineSettled && now.state == NodeState.offline && now.behind == null;
        _show(node: blip ? NodeStatus(NodeState.connecting, tip: now.tip, height: now.height) : now);
      });
    }
    if (epicbox == raw.epicbox) {
      _epicbox?.cancel();
      _epicbox = null;
    } else {
      _epicbox ??= Timer(statusSettle, () {
        _epicbox = null;
        if (!ref.mounted) return;
        _show(epicbox: _heldForTor(ref.read(rawWalletStatusProvider)).epicbox);
      });
    }

    if (_away) _stopTimers();
    final next = (node: node, epicbox: epicbox);
    if (shown == null) {
      _base = next;
      _publish();
    }
    return next;
  }

  /// turning Tor on, or opening a wallet with it on, drops the relay connection on
  /// purpose, and the first connection over a tor just up often fails once. From the wait for
  /// Tor until the relay is up over it, at most [torRelayGrace] after tor came up, a lost
  /// connection reads as connecting, as while tor starts ([rawWalletStatusProvider]).
  WalletStatus _heldForTor(WalletStatus raw) {
    // The phone's Tor controller runs from Home on; the status never starts it itself.
    final way = ref.exists(phoneTorProvider)
        ? torWay(TorRoute.epicbox, phoneTorState(ref.read(phoneTorProvider)))
        : null;
    if (way == TorWay.wait) {
      _torWaited = true;
      _torGrace?.cancel();
      _torGrace = null;
      return raw;
    }
    if (!_torWaited) return raw;
    if (way != TorWay.overTor ||
        raw.epicbox == EpicboxState.online ||
        raw.epicbox == null) {
      _torWaited = false;
      _torGrace?.cancel();
      _torGrace = null;
      return raw;
    }
    _torGrace ??= Timer(torRelayGrace, () {
      _torGrace = null;
      _torWaited = false;
      if (ref.mounted) _settle(ref.read(rawWalletStatusProvider));
    });
    return raw.epicbox == EpicboxState.offline
        ? (node: raw.node, epicbox: EpicboxState.connecting)
        : raw;
  }

  void _show({NodeStatus? node, EpicboxState? epicbox}) {
    _base = (
      node: node ?? _base.node,
      epicbox: node != null ? _base.epicbox : epicbox,
    );
    _publish();
  }

  /// A node status that must last before it shows: offline or syncing, while the shown one is
  /// neither. Once one shows, the next (syncing to offline, a new percent) shows at once.
  static bool _waits(NodeState raw, NodeState shown) {
    bool slow(NodeState s) => s == NodeState.offline || s == NodeState.syncing;
    return slow(raw) && !slow(shown);
  }

  static bool _epicboxWaits(EpicboxState? raw, EpicboxState? shown) =>
      raw == EpicboxState.offline &&
      shown != EpicboxState.offline &&
      shown != null;

  /// The Epicbox status the log last named: a drop that mends reads connecting and online
  /// again, which it does not name twice.
  EpicboxState? _loggedEpicbox;

  /// One log line when a shown status turns offline or back, with what it rests on.
  void _logFlips(WalletStatus before, WalletStatus after) {
    final node = after.node.state;
    if (node != before.node.state &&
        (node == NodeState.offline || before.node.state == NodeState.offline)) {
      logInfo(
        'status',
        'node ${node.name} (source: node tip and refresh'
            '${after.node.validated ? '' : ', balances not checked'})',
      );
    }
    final epicbox = after.epicbox;
    if (epicbox != before.epicbox &&
        epicbox != _loggedEpicbox &&
        (epicbox == EpicboxState.offline ||
            epicbox == EpicboxState.online ||
            epicbox == null)) {
      _loggedEpicbox = epicbox;
      logInfo(
        'status',
        'epicbox ${epicbox?.name ?? 'stopped'} (source: listener socket)',
      );
    }
  }
}

/// When the node is asked again after the network returns or the app resumes while it reads
/// offline: at once, then twice more while a new network settles (DNS, a first route).
const List<Duration> nodeRecheckDelays = [
  Duration.zero,
  Duration(seconds: 3),
  Duration(seconds: 10),
];

/// Clears a stale node offline after a network change or a resume without waiting for the
/// next minute's refresh: asks the node's tip ([nodeRecheckDelays]) and, once it answers,
/// refreshes the balances so the ones the node could not check are checked again. Alive for
/// the app's life (`WalletApp`); presence calls [NodeRecheckNotifier.recheck] on a return and
/// after a network change. Does nothing while the node reads anything but offline.
///
/// While the Tor switch is on the node is asked once tor has renewed its connections after
/// the network change ([torRenewalsProvider]), whatever the node reads: the renewal closes
/// every connection through tor, so a question asked before it fails, and one asked after it
/// goes out on the new circuits at once.
final nodeRecheckProvider = NotifierProvider<NodeRecheckNotifier, void>(
  NodeRecheckNotifier.new,
);

class NodeRecheckNotifier extends Notifier<void> {
  /// Bumped by each recheck and by a new wallet: an older run stops.
  int _run = 0;

  @override
  void build() {
    final session = ref.watch(sessionProvider);
    ref.onDispose(() => _run++);
    if (session == null) return;
    ref.listen(torRenewalsProvider, (_, _) {
      unawaited(recheck('tor renewed', evenOnline: true));
    });
  }

  bool get _offline =>
      ref.read(rawWalletStatusProvider).node.state == NodeState.offline;

  /// [evenOnline]: asks a node that reads online too.
  Future<void> recheck(String why, {bool evenOnline = false}) async {
    if (ref.read(sessionProvider) == null) return;
    // A failover round waiting for its backoff runs now (`node_failover_phone.dart`).
    if (ref.exists(nodeFailoverWatchProvider)) ref.read(nodeFailoverWatchProvider.notifier).kick(why);
    if (!(evenOnline || _offline)) return;
    final run = ++_run;
    logInfo('status', 'node recheck on $why');
    for (final delay in nodeRecheckDelays) {
      if (delay > Duration.zero) await Future<void>.delayed(delay);
      if (!ref.mounted || run != _run) return;
      ref.invalidate(nodeTipProvider);
      // Held while asked: nothing else may watch the tip at this moment.
      final tip = ref.listen(nodeTipProvider.future, (_, _) {});
      try {
        await tip.read();
      } catch (_) {
        continue;
      } finally {
        tip.close();
      }
      if (!ref.mounted || run != _run) return;
      logInfo('status', 'node answers again');
      if (ref.exists(homeProvider) && _offline) {
        unawaited(
          ref.read(homeProvider.notifier).reload().catchError((Object _) {}),
        );
      }
      return;
    }
    logInfo('status', 'node still unreachable; the minute refresh tries again');
  }
}
