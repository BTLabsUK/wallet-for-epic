// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:epic_wallet/src/log.dart';
import 'package:epic_wallet/src/presence/background_hold.dart';
import 'package:epic_wallet/src/presence/presence.dart';
import 'package:epic_wallet/src/presence/presence_platform.dart';
import 'package:epic_wallet/src/settings.dart' show clockProvider;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The platform, recording what presence asks of it into the shared [log].
class _Platform implements PresencePlatform {
  _Platform(this.log, {this.system = PresenceSystem.android});

  final List<String> log;
  @override
  final PresenceSystem system;
  PlatformSnapshot snapshot = const PlatformSnapshot(kind: 'wifi', network: 'wifi-1');

  /// While set, `state` answers only once it completes.
  Completer<void>? stateGate;
  final _events = StreamController<PlatformEvent>.broadcast(sync: true);

  void emit(PlatformEvent e) => _events.add(e);

  @override
  Stream<PlatformEvent> get events => _events.stream;

  @override
  Future<void> setLinger({required bool wanted, required Duration cap}) async => log.add('setLinger($wanted)');

  @override
  Future<void> setHold(HoldWant? want) async => log.add('setHold(${want?.reason.name ?? 'none'})');

  @override
  Future<void> release() async => log.add('release');

  @override
  Future<PlatformSnapshot> state() async {
    log.add('state');
    await stateGate?.future;
    return snapshot;
  }
}

/// The wallet's parts, recording each call into the shared [log].
class _Parts implements PresenceParts {
  _Parts(this.log);

  final List<String> log;
  bool locks = false;

  /// While set, `pauseNetwork` returns only once it completes.
  Completer<void>? pauseGate;

  /// While set, `refreshTor` returns only once it completes.
  Completer<void>? torGate;

  @override
  Future<void> pauseNetwork() async {
    log.add('pauseNetwork');
    await pauseGate?.future;
  }

  @override
  Future<void> resumeNetwork() async => log.add('resumeNetwork');
  @override
  Future<void> reconnectNetwork() async => log.add('reconnectNetwork');
  @override
  Future<void> refreshTor({required bool networkChanged}) async {
    log.add('refreshTor($networkChanged)');
    await torGate?.future;
  }

  @override
  Future<void> torNetworkLost() async => log.add('torNetworkLost');
  @override
  Future<void> deliveryWake({required bool open}) async => log.add('deliveryWake($open)');
  @override
  Future<void> dropNodeConnections() async => log.add('dropNodeConnections');
  @override
  Future<void> nodeRecheck() async => log.add('nodeRecheck');

  @override
  Future<bool> lockCheck(Duration away) async {
    log.add('lockCheck');
    return locks;
  }
}

class _Session extends Fake implements WalletSession {
  _Session(this.log);

  final List<String> log;

  @override
  void dispose() => log.add('dispose');
}

/// The open wallet's parts as the test sets them.
class _PartsNow extends Notifier<PresenceParts?> {
  _PartsNow(this.first);

  final PresenceParts? first;

  @override
  PresenceParts? build() => first;

  void set(PresenceParts? parts) => state = parts;
}

const _words = HoldWords(title: 't', text: 'x', stop: 's', channel: 'c');
const _linger = Duration(seconds: 50);
const _settle = Duration(milliseconds: 1500);

/// One app run: a container with the fakes, under fake time.
class _Run {
  _Run(this.async, {PresenceSystem system = PresenceSystem.android, bool walletOpen = true, this.setUp}) {
    platform = _Platform(log, system: system);
    setUp?.call(this);
    parts = _Parts(log);
    partsNow = NotifierProvider<_PartsNow, PresenceParts?>(() => _PartsNow(walletOpen ? parts : null));
    container = ProviderContainer(overrides: [
      presencePlatformProvider.overrideWithValue(platform),
      clockProvider.overrideWithValue(() => now),
      presencePartsProvider.overrideWith((ref) => ref.watch(partsNow)),
    ]);
    container.listen(presenceProvider, (_, _) {});
    async.flushMicrotasks();
  }

  final FakeAsync async;
  final void Function(_Run)? setUp;
  final log = <String>[];
  late final _Platform platform;
  late final _Parts parts;
  late final NotifierProvider<_PartsNow, PresenceParts?> partsNow;
  late final ProviderContainer container;
  DateTime now = DateTime.utc(2026, 12, 4, 12);

  PresenceState get state => container.read(presenceProvider);
  BackgroundHoldNotifier get hold => container.read(backgroundHoldProvider.notifier);

  /// The log from here on.
  List<String> take() {
    final out = [...log];
    log.clear();
    return out;
  }

  void life(AppLifecycleState s) {
    unawaited(container.read(presenceProvider.notifier).lifecycle(s));
    async.flushMicrotasks();
  }

  void emit(PlatformEvent e) {
    platform.emit(e);
    async.flushMicrotasks();
  }

  /// Time passes, timers and clock alike.
  void pass(Duration d) {
    now = now.add(d);
    async.elapse(d);
  }

  void wantSend() {
    unawaited(hold.want(HoldWant(reason: HoldReason.send, until: now.add(const Duration(minutes: 30)), words: _words)));
    async.flushMicrotasks();
  }

  void setParts(PresenceParts? p) {
    container.read(partsNow.notifier).set(p);
    container.read(presencePartsProvider);
    async.flushMicrotasks();
  }

  void close() => container.dispose();
}

void _run(void Function(_Run r) body, {PresenceSystem system = PresenceSystem.android, void Function(_Run)? setUp}) {
  fakeAsync((async) {
    final r = _Run(async, system: system, setUp: setUp);
    body(r);
    r.close();
  });
}

const _back = ['state', 'lockCheck'];
const _tail = ['deliveryWake(true)', 'dropNodeConnections', 'nodeRecheck'];

void main() {
  test('front to background to front pauses once and resumes once', () {
    _run((r) {
      r.take();
      r.life(AppLifecycleState.hidden);
      expect(r.state.presence, Presence.leaving);
      r.pass(_linger);
      expect(r.state.presence, Presence.away);
      expect(r.take(), ['pauseNetwork', 'release']);
      r.life(AppLifecycleState.resumed);
      expect(r.take(), [..._back, 'resumeNetwork', 'refreshTor(true)', ..._tail]);
      expect(r.state.presence, Presence.front);
      expect(r.state.returned, 1);
    });
  });

  // Device tests count the returns and their mail checks from these lines.
  test('each return logs its start, one mail check and its end', () {
    final log = MemoryLogSink();
    AppLog.use(log);
    addTearDown(() => AppLog.use(MemoryLogSink()));
    final from = log.lines.length;
    _run((r) {
      r.life(AppLifecycleState.hidden);
      r.pass(_linger);
      r.life(AppLifecycleState.resumed);
      r.pass(const Duration(seconds: 5));
      r.parts.torGate = Completer<void>();
      r.life(AppLifecycleState.hidden);
      r.pass(const Duration(seconds: 5));
      r.life(AppLifecycleState.resumed);
      r.life(AppLifecycleState.hidden);
      r.life(AppLifecycleState.resumed);
      r.parts.torGate!.complete();
      r.async.flushMicrotasks();
      r.pass(const Duration(seconds: 5));
    });
    final line = RegExp(r'(return start \(\w+\)|return again|return mail check|returned \(\d+ ms\))$');
    expect([for (final l in log.lines.skip(from)) ?line.firstMatch(l)?.group(1)?.replaceAll(RegExp(r'\d+ ms'), 'n ms')], [
      'return start (away)',
      'return mail check',
      'returned (n ms)',
      'return start (leaving)',
      'return again',
      'return mail check',
      'returned (n ms)',
      'return mail check',
      'returned (n ms)',
    ]);
  });

  test('the report names the lifecycle trigger, the return state and the native lines', () {
    final log = MemoryLogSink();
    AppLog.use(log);
    addTearDown(() => AppLog.use(MemoryLogSink()));
    final from = log.lines.length;
    _run((r) {
      r.life(AppLifecycleState.hidden);
      r.emit(LogEvent('service: linger started', at: r.now));
      r.emit(LogEvent('service: stopped', at: r.now.subtract(const Duration(seconds: 40))));
      r.pass(const Duration(seconds: 5));
      r.life(AppLifecycleState.resumed);
    });
    final text = log.lines.skip(from).join('\n');
    expect(text, contains('left on hidden'));
    expect(text, contains('back on resumed after 5 s'));
    expect(text, contains('return state: link up (wifi)'));
    expect(text, contains('mail check done'));
    expect(text, contains('dart.native: service: linger started\n'));
    expect(text, contains(RegExp(r'dart\.native: service: stopped \[written [\d:.]+Z, 40 s late\]')));
  });

  test('a short switch changes nothing', () {
    _run((r) {
      r.take();
      r.life(AppLifecycleState.hidden);
      r.pass(const Duration(seconds: 5));
      r.life(AppLifecycleState.resumed);
      expect(r.take(), [..._back, 'refreshTor(false)', ..._tail]);
      r.pass(const Duration(minutes: 2));
      expect(r.take(), isEmpty);
    });
  });

  test('inactive alone changes nothing', () {
    _run((r) {
      r.take();
      r.life(AppLifecycleState.inactive);
      r.pass(const Duration(minutes: 2));
      r.life(AppLifecycleState.resumed);
      expect(r.take(), isEmpty);
      expect(r.state.presence, Presence.front);
      expect(r.state.returned, 0);
    });
  });

  // Split screen started from Recents: the activity stops, then shows again without focus.
  test('inactive after a leave is a return: the app is visible again', () {
    final log = MemoryLogSink();
    AppLog.use(log);
    addTearDown(() => AppLog.use(MemoryLogSink()));
    final from = log.lines.length;
    _run((r) {
      r.take();
      r.life(AppLifecycleState.hidden);
      r.life(AppLifecycleState.paused);
      r.pass(const Duration(seconds: 5));
      r.life(AppLifecycleState.inactive);
      expect(r.state.presence, Presence.front);
      expect(r.take(), [..._back, 'refreshTor(false)', ..._tail]);
      r.pass(_linger * 2);
      expect(r.take(), isEmpty);
      expect(r.state.presence, Presence.front);
    });
    final line = RegExp(r'(return start|return mail check|returned) ');
    final found = [for (final l in log.lines.skip(from)) ?line.firstMatch('$l ')?.group(1)];
    expect(found, ['return start', 'return mail check', 'returned']);
  });

  test('inactive after the pause resumes the relays', () {
    _run((r) {
      r.take();
      r.life(AppLifecycleState.hidden);
      r.life(AppLifecycleState.paused);
      r.pass(_linger);
      expect(r.take(), ['pauseNetwork', 'release']);
      r.life(AppLifecycleState.inactive);
      expect(r.take(), [..._back, 'resumeNetwork', 'refreshTor(true)', ..._tail]);
      expect(r.state.presence, Presence.front);
    });
  });

  test('the resumed after inactive changes nothing', () {
    final log = MemoryLogSink();
    AppLog.use(log);
    addTearDown(() => AppLog.use(MemoryLogSink()));
    _run((r) {
      r.take();
      r.life(AppLifecycleState.hidden);
      r.life(AppLifecycleState.paused);
      r.pass(_linger);
      expect(r.take(), ['pauseNetwork', 'release']);
      final from = log.lines.length;
      final returned = r.state.returned;
      r.life(AppLifecycleState.hidden);
      r.life(AppLifecycleState.inactive);
      r.life(AppLifecycleState.resumed);
      r.pass(const Duration(seconds: 5));
      expect(r.take(), [..._back, 'resumeNetwork', 'refreshTor(true)', ..._tail]);
      expect(r.state.returned, returned + 1);
      final line = RegExp(r'(return start|return again|return mail check|returned) ');
      final found = [for (final l in log.lines.skip(from)) ?line.firstMatch('$l ')?.group(1)];
      expect(found, ['return start', 'return mail check', 'returned']);
    });
  });

  test('screen off and on behaves as background and return', () {
    _run((r) {
      r.take();
      r.life(AppLifecycleState.inactive);
      r.life(AppLifecycleState.hidden);
      r.life(AppLifecycleState.paused);
      r.pass(_linger);
      expect(r.take(), ['pauseNetwork', 'release']);
      r.life(AppLifecycleState.hidden);
      r.life(AppLifecycleState.inactive);
      r.life(AppLifecycleState.resumed);
      expect(r.take(), [..._back, 'resumeNetwork', 'refreshTor(true)', ..._tail]);
      expect(r.state.returned, 1);
    });
  });

  test('blocked pauses at once and unblocked resumes when not away', () {
    _run((r) {
      r.take();
      r.emit(const LinkEvent(Link.blocked, kind: 'wifi', network: 'wifi-1'));
      expect(r.state.paused, isTrue);
      expect(r.take(), ['pauseNetwork']);
      r.emit(const LinkEvent(Link.up, kind: 'wifi', network: 'wifi-1'));
      expect(r.take(), ['resumeNetwork']);
      r.pass(const Duration(seconds: 5));
      expect(r.take(), isEmpty);
    });
  });

  test('unblocked while away stays paused', () {
    _run((r) {
      r.life(AppLifecycleState.hidden);
      r.pass(_linger);
      r.take();
      r.emit(const LinkEvent(Link.blocked, kind: 'wifi', network: 'wifi-1'));
      r.emit(const LinkEvent(Link.up, kind: 'wifi', network: 'wifi-1'));
      r.pass(const Duration(seconds: 5));
      expect(r.take(), isEmpty);
      expect(r.state.paused, isTrue);
    });
  });

  test('link lost does not pause and tells tor', () {
    _run((r) {
      r.take();
      r.emit(const LinkEvent(Link.lost));
      r.emit(const LinkEvent(Link.lost));
      r.pass(const Duration(seconds: 5));
      expect(r.take(), ['torNetworkLost']);
      expect(r.state.paused, isFalse);
    });
  });

  test('a change of link or network is logged once, a repeat is not', () {
    final log = MemoryLogSink();
    AppLog.use(log);
    addTearDown(() => AppLog.use(MemoryLogSink()));
    final from = log.lines.length;
    _run((r) {
      r.emit(const LinkEvent(Link.lost));
      r.emit(const LinkEvent(Link.lost));
      r.emit(const LinkEvent(Link.up, kind: 'wifi', network: 'wifi-1'));
      r.emit(const LinkEvent(Link.up, kind: 'wifi', network: 'wifi-1'));
      r.emit(const LinkEvent(Link.up, kind: 'cellular', network: 'cell-1'));
      r.emit(const LinkEvent(Link.blocked, kind: 'cellular', network: 'cell-1'));
    });
    final line = RegExp(r'link \w+ -> .*');
    expect([for (final l in log.lines.skip(from)) ?line.firstMatch(l)?.group(0)], [
      'link up -> lost (unknown)',
      'link lost -> up (wifi)',
      'link up -> up (cellular)',
      'link up -> blocked (cellular)',
    ]);
  });

  test('link up on another network reconnects once after the settle', () {
    _run((r) {
      r.take();
      r.emit(const LinkEvent(Link.up, kind: 'cellular', network: 'cell-1'));
      r.pass(const Duration(seconds: 1));
      r.emit(const LinkEvent(Link.up, kind: 'wifi', network: 'wifi-2'));
      r.pass(const Duration(seconds: 1));
      expect(r.take(), isEmpty);
      r.pass(_settle);
      expect(r.take(), ['refreshTor(true)', 'reconnectNetwork', 'nodeRecheck']);
      r.pass(const Duration(seconds: 10));
      expect(r.take(), isEmpty);
    });
  });

  test('link up on the same network does nothing', () {
    _run((r) {
      r.take();
      r.emit(const LinkEvent(Link.up, kind: 'wifi', network: 'wifi-1'));
      r.pass(const Duration(seconds: 5));
      expect(r.take(), isEmpty);
    });
  });

  // Beyond the plan: a drop and return to the same network still refreshes, once.
  test('link lost then up on the same network refreshes once after the settle', () {
    _run((r) {
      r.take();
      r.emit(const LinkEvent(Link.lost));
      r.emit(const LinkEvent(Link.up, kind: 'wifi', network: 'wifi-1'));
      r.pass(_settle);
      r.pass(const Duration(seconds: 5));
      expect(r.take(), ['torNetworkLost', 'refreshTor(true)', 'reconnectNetwork', 'nodeRecheck']);
    });
  });

  // Blocked, then lost, then up: the relays resume and reconnect once the network settles.
  for (final held in [false, true]) {
    test('blocked, lost, up resumes and reconnects after the settle${held ? ' (held)' : ''}', () {
      _run((r) {
        if (held) {
          r.wantSend();
          r.life(AppLifecycleState.hidden);
          r.emit(const HoldEvent(HoldState.started, reason: HoldReason.send));
          expect(r.state.presence, Presence.held);
        }
        r.take();
        r.emit(const LinkEvent(Link.blocked, kind: 'wifi', network: 'wifi-1'));
        expect(r.take(), ['pauseNetwork']);
        r.emit(const LinkEvent(Link.lost));
        expect(r.take(), ['resumeNetwork', 'torNetworkLost']);
        expect(r.state.paused, isFalse);
        r.emit(const LinkEvent(Link.up, kind: 'cellular', network: 'cell-1'));
        r.pass(_settle);
        r.pass(const Duration(seconds: 5));
        expect(r.take(), ['refreshTor(true)', 'reconnectNetwork', 'nodeRecheck']);
      });
    });
  }

  test('a wanted hold keeps the app held and never pauses', () {
    _run((r) {
      r.take();
      r.wantSend();
      expect(r.take(), ['setHold(send)']);
      r.life(AppLifecycleState.hidden);
      r.emit(const HoldEvent(HoldState.started, reason: HoldReason.send));
      expect(r.state.presence, Presence.held);
      r.pass(const Duration(minutes: 10));
      expect(r.take(), isEmpty);
      expect(r.state.paused, isFalse);
    });
  });

  test('a return while the linger pause runs does not release', () {
    _run((r) {
      r.take();
      r.parts.pauseGate = Completer<void>();
      r.life(AppLifecycleState.hidden);
      r.pass(_linger);
      expect(r.take(), ['pauseNetwork']);
      r.life(AppLifecycleState.resumed);
      r.parts.pauseGate!.complete();
      r.async.flushMicrotasks();
      r.pass(const Duration(seconds: 5));
      expect(r.take(), [..._back, 'resumeNetwork', 'refreshTor(true)', ..._tail]);
      expect(r.state.presence, Presence.front);
    });
  });

  test('hold refused falls back to linger then pause', () {
    _run((r) {
      r.wantSend();
      r.take();
      r.life(AppLifecycleState.hidden);
      r.emit(const HoldEvent(HoldState.refused, reason: HoldReason.send, why: 'error'));
      expect(r.state.presence, Presence.leaving);
      r.pass(_linger - const Duration(seconds: 1));
      expect(r.take(), isEmpty);
      r.pass(const Duration(seconds: 1));
      expect(r.take(), ['pauseNetwork', 'release']);
    });
  });

  for (final why in ['cap', 'user']) {
    test('hold ended by the system pauses after the linger ($why)', () {
      _run((r) {
        r.wantSend();
        r.life(AppLifecycleState.hidden);
        r.emit(const HoldEvent(HoldState.started, reason: HoldReason.send));
        r.pass(const Duration(minutes: 5));
        r.take();
        r.emit(HoldEvent(HoldState.ended, reason: HoldReason.send, why: why));
        expect(r.state.presence, Presence.leaving);
        r.pass(_linger - const Duration(seconds: 1));
        // The user's Stop drops the want, which the platform hears.
        expect(r.take(), [if (why == 'user') 'setHold(none)']);
        r.pass(const Duration(seconds: 1));
        expect(r.take(), ['pauseNetwork', 'release']);
      });
    });
  }

  // Changed from the plan's list by the lead: the system's time is up (iOS's expiry), so the
  // app pauses and releases at once, with no linger.
  test('hold ended by the system at its limit pauses and releases at once', () {
    _run((r) {
      r.wantSend();
      r.life(AppLifecycleState.hidden);
      r.emit(const HoldEvent(HoldState.started, reason: HoldReason.send));
      r.pass(const Duration(minutes: 5));
      r.take();
      r.emit(const HoldEvent(HoldState.ended, reason: HoldReason.send, why: 'limit'));
      expect(r.state.presence, Presence.away);
      expect(r.take(), ['pauseNetwork', 'release']);
      r.pass(_linger);
      expect(r.take(), isEmpty);
    });
  });

  // Beyond the plan: iOS's background task can expire during the linger too.
  test('the limit during the linger pauses and releases at once', () {
    _run((r) {
      r.take();
      r.life(AppLifecycleState.hidden);
      r.pass(const Duration(seconds: 5));
      r.emit(const HoldEvent(HoldState.ended, reason: HoldReason.send, why: 'limit'));
      expect(r.take(), ['pauseNetwork', 'release']);
      r.pass(_linger);
      expect(r.take(), isEmpty);
    }, system: PresenceSystem.ios);
  });

  test('a hold end that arrives in front is ignored', () {
    _run((r) {
      r.wantSend();
      r.emit(const HoldEvent(HoldState.started, reason: HoldReason.send));
      r.emit(const HoldEvent(HoldState.ended, reason: HoldReason.send, why: 'limit'));
      expect(r.state.presence, Presence.front);
      r.take();
      r.life(AppLifecycleState.hidden);
      expect(r.state.presence, Presence.held);
      r.pass(_linger * 2);
      expect(r.take(), isEmpty);
    });
  });

  test('a hold dropped in the background lingers then pauses', () {
    _run((r) {
      r.wantSend();
      r.life(AppLifecycleState.hidden);
      r.emit(const HoldEvent(HoldState.started, reason: HoldReason.send));
      r.take();
      unawaited(r.hold.drop(HoldReason.send, 'sent'));
      r.async.flushMicrotasks();
      expect(r.state.presence, Presence.leaving);
      r.pass(_linger);
      expect(r.take(), ['setHold(none)', 'pauseNetwork', 'release']);
    });
  });

  test('return from held does not resume or reconnect', () {
    _run((r) {
      r.wantSend();
      r.life(AppLifecycleState.hidden);
      r.emit(const HoldEvent(HoldState.started, reason: HoldReason.send));
      r.pass(const Duration(minutes: 10));
      r.take();
      r.life(AppLifecycleState.resumed);
      expect(r.take(), [..._back, 'refreshTor(true)', ..._tail]);
      expect(r.state.returned, 1);
    });
  });

  test('a return after a linger timer that could not run reconnects', () {
    _run((r) {
      r.take();
      r.life(AppLifecycleState.hidden);
      r.now = r.now.add(const Duration(seconds: 60));
      r.life(AppLifecycleState.resumed);
      expect(r.take(), [..._back, 'reconnectNetwork', 'refreshTor(true)', ..._tail]);
      r.pass(const Duration(minutes: 2));
      expect(r.take(), isEmpty);
    });
  });

  test("link events queued before the return's state answer are dropped", () {
    _run((r) {
      r.life(AppLifecycleState.hidden);
      r.pass(_linger);
      r.take();
      r.platform.snapshot = const PlatformSnapshot(kind: 'cellular', network: 'cell-1');
      r.platform.stateGate = Completer<void>();
      r.life(AppLifecycleState.resumed);
      r.emit(const LinkEvent(Link.lost));
      r.emit(const LinkEvent(Link.up, kind: 'wifi', network: 'wifi-9'));
      r.emit(const LinkEvent(Link.blocked, kind: 'wifi', network: 'wifi-9'));
      r.platform.stateGate!.complete();
      r.async.flushMicrotasks();
      r.pass(const Duration(seconds: 10));
      expect(r.take(), [..._back, 'resumeNetwork', 'refreshTor(true)', ..._tail]);
      expect(r.state.network, 'cell-1');
    });
  });

  // A leave and a return while the return sequence runs: the last state wins.
  test('a return during the return sequence keeps the app in front and runs again', () {
    _run((r) {
      r.life(AppLifecycleState.hidden);
      r.pass(_linger);
      r.take();
      r.parts.torGate = Completer<void>();
      r.life(AppLifecycleState.resumed);
      expect(r.take(), [..._back, 'resumeNetwork', 'refreshTor(true)']);
      r.life(AppLifecycleState.hidden);
      r.pass(const Duration(seconds: 5));
      r.life(AppLifecycleState.resumed);
      expect(r.state.presence, Presence.front);
      r.parts.torGate!.complete();
      r.async.flushMicrotasks();
      r.pass(_linger * 2);
      expect(r.take(), [..._tail, ..._back, 'refreshTor(false)', ..._tail]);
      expect(r.state.presence, Presence.front);
      expect(r.state.paused, isFalse);
      expect(r.state.returned, 2);
    });
  });

  test('an unblock that arrives during the return sequence resumes the relays', () {
    _run((r) {
      r.life(AppLifecycleState.hidden);
      r.pass(_linger);
      r.take();
      r.platform.snapshot = const PlatformSnapshot(link: Link.blocked, kind: 'wifi', network: 'wifi-1');
      r.parts.torGate = Completer<void>();
      r.life(AppLifecycleState.resumed);
      expect(r.take(), [..._back, 'refreshTor(true)']);
      expect(r.state.paused, isTrue);
      r.emit(const LinkEvent(Link.up, kind: 'wifi', network: 'wifi-1'));
      r.parts.torGate!.complete();
      r.async.flushMicrotasks();
      r.pass(const Duration(seconds: 10));
      expect(r.take(), ['resumeNetwork', ..._tail]);
      expect(r.state.paused, isFalse);
    });
  });

  // Beyond the plan: the return closes a session kept past a background lock before the lock
  // check, so the unlock that may follow opens the wallet's files alone.
  test('a return closes the kept session before the lock check', () {
    _run((r) {
      r.wantSend();
      r.life(AppLifecycleState.hidden);
      r.emit(const HoldEvent(HoldState.started, reason: HoldReason.send));
      r.hold.keep(_Session(r.log));
      r.take();
      r.life(AppLifecycleState.resumed);
      expect(r.take().take(4), ['dispose', 'setHold(none)', 'state', 'lockCheck']);
      expect(r.hold.holding, isFalse);
      // The send want goes with the kept session: the next unlock counts the sends again.
      expect(r.container.read(backgroundHoldProvider), isEmpty);
    });
  });

  test('after a lock the next session is not told to resume', () {
    _run((r) {
      r.life(AppLifecycleState.hidden);
      r.pass(_linger);
      r.take();
      r.parts.locks = true;
      r.life(AppLifecycleState.resumed);
      r.setParts(null);
      r.setParts(_Parts(r.log));
      r.pass(const Duration(seconds: 10));
      expect(r.take(), [..._back, 'setLinger(false)', 'setLinger(true)']);
      expect(r.state.returned, 1);
    });
  });

  test('a lock while held keeps the session until the hold ends', () {
    _run((r) {
      r.wantSend();
      r.life(AppLifecycleState.hidden);
      r.emit(const HoldEvent(HoldState.started, reason: HoldReason.send));
      r.take();
      expect(r.hold.keep(_Session(r.log)), isTrue);
      r.setParts(null);
      r.pass(const Duration(minutes: 5));
      expect(r.take(), ['setLinger(false)']);
      unawaited(r.hold.drop(HoldReason.send, 'sent'));
      r.async.flushMicrotasks();
      expect(r.take(), ['setHold(none)', 'dispose']);
      expect(r.hold.holding, isFalse);
    });
  });

  test('cold start reads the platform state, clears a stale hold and tells LEPIC nothing', () {
    _run((r) {
      expect(r.take(), ['state', 'setHold(none)', 'setLinger(true)']);
      expect(r.state, const PresenceState(kind: 'cellular', network: 'cell-1'));
    }, setUp: (r) => r.platform.snapshot = const PlatformSnapshot(
      kind: 'cellular',
      network: 'cell-1',
      hold: PlatformHold.hold,
    ));
  });

  // Beyond the plan: a start with the network blocked is the one start that tells LEPIC.
  test('cold start with the network blocked pauses', () {
    _run((r) {
      expect(r.take(), ['state', 'setLinger(true)', 'pauseNetwork']);
    }, setUp: (r) => r.platform.snapshot = const PlatformSnapshot(link: Link.blocked, network: 'wifi-1'));
  });

  // Beyond the plan: _apply runs one call at a time and the last wanted state wins.
  test('pause and resume are serialised and the latest wanted state wins', () {
    _run((r) {
      r.take();
      r.parts.pauseGate = Completer<void>();
      r.emit(const LinkEvent(Link.blocked, network: 'wifi-1'));
      r.emit(const LinkEvent(Link.up, network: 'wifi-1'));
      r.emit(const LinkEvent(Link.blocked, network: 'wifi-1'));
      r.parts.pauseGate!.complete();
      r.async.flushMicrotasks();
      expect(r.take(), ['pauseNetwork']);
      r.parts.pauseGate = Completer<void>();
      r.emit(const LinkEvent(Link.up, network: 'wifi-1'));
      r.emit(const LinkEvent(Link.blocked, network: 'wifi-1'));
      r.emit(const LinkEvent(Link.up, network: 'wifi-1'));
      r.parts.pauseGate!.complete();
      r.async.flushMicrotasks();
      expect(r.take(), ['resumeNetwork', 'pauseNetwork', 'resumeNetwork']);
    });
  });

  test('desktop stays front', () {
    _run((r) {
      for (final s in AppLifecycleState.values) {
        r.life(s);
        r.pass(const Duration(minutes: 2));
      }
      r.emit(const LinkEvent(Link.blocked));
      expect(r.take(), isEmpty);
      expect(r.state, const PresenceState());
    }, system: PresenceSystem.desktop);
  });
}
