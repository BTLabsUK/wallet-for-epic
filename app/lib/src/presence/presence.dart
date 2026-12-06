// SPDX-License-Identifier: Apache-2.0
/// Presence: the one owner of the app's lifecycle and network state on the phones (design
/// section 3). LEPIC's relays are paused exactly when the app is away or the system blocks its
/// network; [PresenceNotifier] alone tells LEPIC so.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_log.dart';
import '../phone_tor.dart' show PhoneTorTiming, phoneTorTimingProvider;
import '../settings.dart' show clockProvider;
import '../settings_file/host_settings.dart' show appConfig;
import 'background_hold.dart';
import 'presence_platform.dart';
import 'relay_log.dart';

export 'presence_platform.dart' show Link;

/// Where the app is: in front; leaving, while the platform's short grace runs; held in the
/// background by a hold; or away, with nothing keeping it running.
enum Presence { front, leaving, held, away }

/// What presence knows. [returned] counts the returns to the front; others listen to it.
@immutable
class PresenceState {
  const PresenceState({
    this.presence = Presence.front,
    this.link = Link.up,
    this.kind = 'unknown',
    this.network = '',
    this.returned = 0,
  });

  final Presence presence;
  final Link link;

  /// wifi, cellular, ethernet, vpn, other or unknown.
  final String kind;

  /// The platform's opaque id of the network in use.
  final String network;
  final int returned;

  /// Whether LEPIC's relays are to be paused.
  bool get paused => presence == Presence.away || link == Link.blocked;

  PresenceState copyWith({Presence? presence, Link? link, String? kind, String? network, int? returned}) =>
      PresenceState(
        presence: presence ?? this.presence,
        link: link ?? this.link,
        kind: kind ?? this.kind,
        network: network ?? this.network,
        returned: returned ?? this.returned,
      );

  @override
  bool operator ==(Object other) =>
      other is PresenceState &&
      other.presence == presence &&
      other.link == link &&
      other.kind == kind &&
      other.network == network &&
      other.returned == returned;

  @override
  int get hashCode => Object.hash(presence, link, kind, network, returned);

  @override
  String toString() => 'PresenceState(${presence.name}, ${link.name}, $kind, $network, $returned)';
}

/// What presence drives in the open wallet and around it. Null in [presencePartsProvider] while
/// no wallet is open.
abstract class PresenceParts {
  Future<void> pauseNetwork();
  Future<void> resumeNetwork();
  Future<void> reconnectNetwork();
  Future<void> refreshTor({required bool networkChanged});
  Future<void> torNetworkLost();
  Future<void> deliveryWake({required bool open});
  Future<void> dropNodeConnections();

  /// One node recheck, with one failover kick.
  Future<void> nodeRecheck();

  /// The auto-lock check on return after [away]; true when it locked (the session closes and
  /// the rest of the return is the unlock's).
  Future<bool> lockCheck(Duration away);
}

/// One return: how long the app was away, and whether a hold kept it running meanwhile.
typedef _Back = ({Duration away, bool wasHeld});

/// The open wallet's parts; a new value is a new session.
final presencePartsProvider = Provider<PresenceParts?>((ref) => null);

final presenceProvider = NotifierProvider<PresenceNotifier, PresenceState>(PresenceNotifier.new);

/// Owns the lifecycle observer, the platform's link and hold events, the leave and return
/// sequences, and what LEPIC was told ([_apply]).
class PresenceNotifier extends Notifier<PresenceState> {
  PresenceParts? _parts;

  /// LEPIC was told to pause (and not told to resume since).
  bool _told = false;
  Future<void>? _applying;
  Timer? _linger;
  Timer? _settle;
  DateTime? _leftAt;

  /// The network the last refresh was for.
  String _settled = '';
  bool _holdRunning = false;
  bool _returning = false;

  /// A return that came while [_return] ran, after a leave during it: it runs next.
  _Back? _returnAgain;

  /// The return waits for the platform's state: link events queued before its answer are
  /// stale and dropped.
  bool _snapshotDue = false;

  PresencePlatform get _platform => ref.read(presencePlatformProvider);
  bool get _phone => _platform.system != PresenceSystem.desktop;

  @override
  PresenceState build() {
    _parts = ref.read(presencePartsProvider);
    ref.listen<PresenceParts?>(presencePartsProvider, (_, next) => _partsChanged(next));
    if (!_phone) return const PresenceState();
    ref.read(relayLogProvider);
    ref.listen<Map<HoldReason, HoldWant>>(backgroundHoldProvider, (_, next) {
      if (next.isEmpty) _holdGone('no hold wanted');
    });
    final life = LifecycleWatch.start((s) => unawaited(lifecycle(s)));
    final events = _platform.events.listen(_onEvent);
    ref.onDispose(() {
      life?.dispose();
      unawaited(events.cancel());
      _linger?.cancel();
      _settle?.cancel();
    });
    unawaited(_start());
    return const PresenceState();
  }

  /// A lifecycle change; the observer calls it. `inactive` in front changes nothing. After a
  /// leave it means the app is visible again without focus (split screen), so it is a return.
  Future<void> lifecycle(AppLifecycleState s) async {
    if (!_phone) return;
    switch (s) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _leave(s.name);
      case AppLifecycleState.resumed || AppLifecycleState.inactive:
        await _return(s.name);
      case AppLifecycleState.detached:
        break;
    }
  }

  /// Cold start: the platform's values, a hold left from an earlier run cleared.
  Future<void> _start() async {
    final snap = await _platform.state();
    if (!ref.mounted) return;
    _settled = snap.network;
    state = state.copyWith(link: snap.link, kind: snap.kind, network: snap.network);
    logInfo('presence', 'start: link ${snap.link.name} (${snap.kind}), platform hold ${snap.hold.name}');
    if (snap.hold == PlatformHold.hold) {
      logInfo('presence', 'stale hold cleared');
      await _platform.setHold(null);
    }
    if (_parts != null) await _platform.setLinger(wanted: true, cap: _lingerTime);
    await _apply('start');
  }

  void _leave(String by) {
    if (state.presence != Presence.front) return;
    _leftAt = _now();
    if (_holdRunning) return _set(Presence.held, 'left on $by, hold running');
    _set(Presence.leaving, 'left on $by');
    _startLinger();
  }

  void _startLinger() {
    _linger?.cancel();
    _linger = Timer(_lingerTime, _lingerOver);
  }

  void _lingerOver() {
    _linger = null;
    if (state.presence != Presence.leaving) return;
    _set(Presence.away, 'linger over after ${_lingerTime.inSeconds} s');
    // A return while the pause ran keeps the platform's grace: release only if still away.
    unawaited(_apply('away').then((_) {
      if (ref.mounted && state.presence == Presence.away) return _platform.release();
    }));
  }

  /// The hold ended or is no longer wanted: the grace runs, then the app is away.
  void _holdGone(String why) {
    _holdRunning = false;
    if (state.presence != Presence.held) return;
    _set(Presence.leaving, why);
    _startLinger();
  }

  /// The system's time in the background is used up (iOS's background task expired, or a
  /// limit that leaves no grace): away at once.
  void _timeUp(String why) {
    _holdRunning = false;
    if (state.presence != Presence.held && state.presence != Presence.leaving) return;
    _linger?.cancel();
    _set(Presence.leaving, why);
    _lingerOver();
  }

  /// The return sequence (design section 3), in its order. A leave and a return while it
  /// runs put the app in front at once and run the sequence again once this one ends, so the
  /// last lifecycle state wins.
  Future<void> _return(String by) async {
    if (state.presence == Presence.front) return;
    final left = _leftAt;
    final _Back back = (
      away: left == null ? Duration.zero : _now().difference(left),
      wasHeld: state.presence == Presence.held,
    );
    final from = state.presence;
    _stopTimers();
    _set(Presence.front, 'back on $by after ${back.away.inSeconds} s');
    if (_returning) {
      logInfo('presence', 'return again');
      _returnAgain = back;
      return;
    }
    logInfo('presence', 'return start (${from.name})');
    _returning = true;
    try {
      _Back? next = back;
      while (next != null) {
        await _returnSteps(next);
        if (!ref.mounted) return;
        // Left again and not back: that leave goes on.
        next = state.presence == Presence.front ? _returnAgain : null;
        _returnAgain = null;
      }
    } finally {
      _returning = false;
      _returnAgain = null;
      _snapshotDue = false;
    }
  }

  Future<void> _returnSteps(_Back back) async {
    final took = Stopwatch()..start();
    _snapshotDue = true;
    await ref.read(backgroundHoldProvider.notifier).closeHeld('return');
    if (!ref.mounted) return;
    final snap = await _platform.state();
    _snapshotDue = false;
    if (!ref.mounted) return;
    final networkChanged = snap.network != _settled;
    _settled = snap.network;
    logInfo(
      'presence',
      'return state: link ${snap.link.name} (${snap.kind})'
          '${networkChanged ? ', network changed' : ''}, platform hold ${snap.hold.name}'
          '${state.link == snap.link ? '' : ', was ${state.link.name}'}',
    );
    state = state.copyWith(link: snap.link, kind: snap.kind, network: snap.network);
    final parts = _parts;
    if (parts != null && !await _lockCheck(parts, back.away)) {
      await _rejoin(away: back.away, wasHeld: back.wasHeld, networkChanged: networkChanged);
    }
    if (!ref.mounted) return;
    state = state.copyWith(returned: state.returned + 1);
    logInfo('presence', 'returned (${took.elapsedMilliseconds} ms)');
  }

  void _stopTimers() {
    _linger?.cancel();
    _linger = null;
    _settle?.cancel();
    _settle = null;
    _holdRunning = false;
    _leftAt = null;
  }

  /// Return steps 3 to 6: relays, Tor, delivery, node.
  Future<void> _rejoin({required Duration away, required bool wasHeld, required bool networkChanged}) async {
    final wasPaused = _told;
    await _apply('return');
    if (!wasPaused && !wasHeld && away >= _lingerTime) {
      logInfo('presence', 'reconnect (the grace could not end in time)');
      await _do('reconnect', (p) => p.reconnectNetwork());
    }
    final renew = networkChanged || away >= _timing.awayRenew;
    await _do('tor refresh', (p) => p.refreshTor(networkChanged: renew));
    logInfo('presence', 'return mail check');
    final mail = Stopwatch()..start();
    await _do('delivery wake', (p) => p.deliveryWake(open: true));
    logInfo('presence', 'mail check done (${mail.elapsedMilliseconds} ms)');
    logInfo('presence', 'node: connections dropped, recheck started');
    await _do('node drop', (p) => p.dropNodeConnections());
    await _do('node recheck', (p) => p.nodeRecheck());
  }

  Future<bool> _lockCheck(PresenceParts parts, Duration away) async {
    try {
      final locked = await parts.lockCheck(away);
      if (locked) logInfo('presence', 'locked on return');
      return locked;
    } catch (e) {
      logWarn('presence', 'lock check failed: ${e.runtimeType}');
      return false;
    }
  }

  /// A new session runs unpaused, and a lock ended the old one's pause: what LEPIC was told
  /// is forgotten.
  void _partsChanged(PresenceParts? next) {
    _parts = next;
    _told = false;
    logInfo('presence', next == null ? 'wallet closed' : 'wallet open');
    if (!_phone) return;
    unawaited(_platform.setLinger(wanted: next != null, cap: _lingerTime));
    if (next != null) unawaited(_apply('wallet open'));
  }

  void _onEvent(PlatformEvent event) {
    switch (event) {
      case LinkEvent():
        _onLink(event);
      case HoldEvent():
        _onHold(event);
      case LogEvent():
        _onNativeLog(event);
    }
  }

  /// A line the native side wrote (Android's service, iOS's background task), in the app's
  /// log with the tag `native`. One that arrives more than 2 s after it was written was queued
  /// while the app was frozen: its own time is added, so the report orders it right.
  void _onNativeLog(LogEvent event) {
    final at = event.at;
    final late = at == null ? Duration.zero : _now().toUtc().difference(at);
    final when = late > const Duration(seconds: 2)
        ? ' [written ${logTimestamp(at!).substring(11)}, ${late.inSeconds} s late]'
        : '';
    logInfo('native', '${event.text}$when');
  }

  void _onHold(HoldEvent event) {
    switch (event.state) {
      case HoldState.started:
        _holdRunning = true;
        if (state.presence != Presence.leaving) return;
        _linger?.cancel();
        _linger = null;
        _set(Presence.held, 'hold started');
      case HoldState.refused || HoldState.ended:
        final why = 'hold ${event.state.name}: ${event.why}';
        // In front no hold is needed, and a late event of the last background stay (iOS's
        // expiry delivered after the return) must not end a hold that started since.
        if (event.why == 'front' || state.presence == Presence.front) return;
        if (event.why == 'limit') return _timeUp(why);
        _holdGone(why);
    }
  }

  /// Link events queued while the app was frozen arrive at the return, before the answer to
  /// its state call (replies and events keep their order): the snapshot supersedes them. Later
  /// ones, during the rest of the return too, apply as usual.
  void _onLink(LinkEvent event) {
    if (_snapshotDue) return;
    final before = state.link;
    if (event.link != before || event.network != state.network) {
      logInfo('presence', 'link ${before.name} -> ${event.link.name} (${event.kind})');
    }
    state = state.copyWith(link: event.link, kind: event.kind, network: event.network);
    // Each link event tells LEPIC what it now wants first: blocked pauses, and blocked to lost
    // or up resumes unless the app is away. A settle armed after it finds the relays resumed.
    unawaited(_apply('link ${event.link.name}'));
    switch (event.link) {
      case Link.blocked:
        _settle?.cancel();
      case Link.lost:
        _settle?.cancel();
        if (before == Link.lost) return;
        unawaited(_do('tor network lost', (p) => p.torNetworkLost()));
      case Link.up:
        if (before == Link.lost || event.network != _settled) _armSettle();
    }
  }

  /// A flap refreshes once: the network must stay up for the settle time.
  void _armSettle() {
    _settle?.cancel();
    _settle = Timer(_timing.networkSettle, () => unawaited(_afterSettle()));
  }

  Future<void> _afterSettle() async {
    _settle = null;
    if (_told || state.link != Link.up) return;
    _settled = state.network;
    if (_parts == null) return;
    logInfo('presence', 'reconnect (network ${state.kind})');
    await _do('tor refresh', (p) => p.refreshTor(networkChanged: true));
    await _do('reconnect', (p) => p.reconnectNetwork());
    await _do('node recheck', (p) => p.nodeRecheck());
  }

  /// Tells LEPIC to pause or resume when the wanted state differs from what it was told. The
  /// only caller of pauseNetwork and resumeNetwork; one call at a time, and the loop reads the
  /// state again after each, so the latest wanted state wins.
  Future<void> _apply(String why) {
    final running = _applying;
    if (running != null) return running;
    if (_parts == null || state.paused == _told) return Future.value();
    return _applying = _applyLoop(why);
  }

  Future<void> _applyLoop(String firstWhy) async {
    var why = firstWhy;
    try {
      for (;;) {
        final parts = _parts;
        final want = state.paused;
        if (parts == null || want == _told) return;
        _told = want;
        logInfo('presence', '${want ? 'pause' : 'resume'} relays ($why)');
        try {
          await (want ? parts.pauseNetwork() : parts.resumeNetwork());
        } catch (e) {
          logWarn('presence', '${want ? 'pause' : 'resume'} failed: ${e.runtimeType}');
        }
        why = 'changed meanwhile';
      }
    } finally {
      _applying = null;
    }
  }

  Future<void> _do(String what, Future<void> Function(PresenceParts) call) async {
    final parts = _parts;
    if (parts == null) return;
    try {
      await call(parts);
    } catch (e) {
      logWarn('presence', '$what failed: ${e.runtimeType}');
    }
  }

  void _set(Presence next, String why) {
    if (state.presence == next) return;
    logInfo('presence', '${state.presence.name} -> ${next.name} ($why)');
    state = state.copyWith(presence: next);
  }

  Duration get _lingerTime => switch (_platform.system) {
    PresenceSystem.android => appConfig.presenceLingerAndroid,
    PresenceSystem.ios => appConfig.presenceLingerIos,
    PresenceSystem.desktop => Duration.zero,
  };

  DateTime _now() => ref.read(clockProvider)();

  PhoneTorTiming get _timing => ref.read(phoneTorTimingProvider);
}
