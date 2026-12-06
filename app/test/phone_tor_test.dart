// SPDX-License-Identifier: Apache-2.0
import 'dart:async';
import 'dart:io';

import 'package:epic_wallet/src/rates/rates_client.dart' show fetchRatesFile;
import 'package:epic_wallet/src/settings_file/host_settings.dart' show appConfig;
import 'package:epic_wallet/src/net/http.dart';
import 'package:epic_wallet/src/net/tor_net.dart';
import 'package:epic_wallet/src/net/tor_switch.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/phone_tor.dart';
import 'package:epic_wallet/src/presence/app_parts.dart';
import 'package:epic_wallet/src/presence/presence.dart';
import 'package:epic_wallet/src/presence/presence_platform.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/advanced.dart' show NetworkMode;
import 'package:epic_wallet/src/network_gate.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/settings.dart' show networkModeProvider;
import 'package:epic_wallet/src/tor_location.dart';
import 'package:epic_wallet/src/tor_phone.dart';
import 'package:epic_wallet/src/tor_routes.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:epic_wallet/src/tor_build.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/presence_fake.dart';
import 'support/route_session.dart';

const _bundle = TorBundle(binary: '/data/app/lib/arm64/libtor.so');

final _config = mainnetPreset.config(
  dataDir: '/fake/wallets/mainnet',
  nodeUrl: 'https://node',
);

class _Config extends WalletConfigNotifier {
  @override
  WalletConfig? build() => _config;
}

/// The network mode the tests flip (the app's comes from settings.toml).
final _modeSource = NotifierProvider<_ModeSource, NetworkMode>(_ModeSource.new);

class _ModeSource extends Notifier<NetworkMode> {
  @override
  NetworkMode build() => NetworkMode.standard;

  void set(NetworkMode mode) {
    NetGate.set(mode);
    state = mode;
  }
}

class _Harness {
  _Harness({TorBundle? bundle = _bundle, Duration startStall = const Duration(minutes: 5)}) {
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        secretStoreProvider.overrideWithValue(store),
        networkModeProvider.overrideWith((ref) => ref.watch(_modeSource)),
        walletConfigProvider.overrideWith(_Config.new),
        torBundleFinderProvider.overrideWithValue(() async => bundle),
        presencePlatformProvider.overrideWithValue(platform),
        presencePartsProvider.overrideWith(appPresenceParts),
        phoneTorTimingProvider.overrideWithValue(
          PhoneTorTiming(
            backoff: backoff,
            sendWait: Duration(milliseconds: 600),
            networkSettle: Duration(milliseconds: 30),
            awayRenew: const Duration(milliseconds: 50),
            startStall: startStall,
          ),
        ),
      ],
    );
    container.listen(presenceProvider, (_, _) {});
    container.listen(phoneTorProvider, (_, _) {}, fireImmediately: true);
  }

  /// The restart waits; a test may lengthen a step before the restart that uses it.
  final backoff = [
    const Duration(milliseconds: 20),
    const Duration(milliseconds: 60),
    const Duration(milliseconds: 120),
  ];
  final store = MemorySecretStore();
  final session = RouteSession();
  /// The phone's presence platform: the lifecycle reaches presence through the binding, and
  /// the network through [networkBack] and [networkLost].
  final platform = FakePresencePlatform();
  late final ProviderContainer container;
  int _networks = 0;

  /// Another network is up (presence refreshes tor after its settle time).
  void networkBack() => platform.network('net-${++_networks}');

  void networkLost() => platform.emit(const LinkEvent(Link.lost));

  PhoneTorState get state => container.read(phoneTorProvider);
  PhoneTor get tor => container.read(phoneTorProvider.notifier);
  String get key => PhoneTor.receivingKey(_config);

  /// Unlocks and waits for the controller to read the bundle, onion and setting.
  Future<void> unlock() async {
    container.read(sessionProvider.notifier).unlocked(session);
    await until((s) => s.onion != null || s.phase == PhoneTorPhase.unavailable);
  }

  void emit(TorEventKind kind, {int? progress, TorFailure? failure}) =>
      session.torEvents.add(
        TorEvent(
          kind: kind,
          progress: progress,
          failure: failure,
          onion: kind == TorEventKind.ready ? session.onion : null,
        ),
      );

  Future<void> until(bool Function(PhoneTorState) ok) async {
    final end = DateTime.now().add(const Duration(seconds: 3));
    while (!ok(state)) {
      if (DateTime.now().isAfter(end)) fail('never reached; now $state');
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  Future<void> settle([int ms = 30]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  void dispose() => container.dispose();
}

void _lifecycle(List<AppLifecycleState> states) {
  for (final s in states) {
    WidgetsBinding.instance.handleAppLifecycleStateChanged(s);
  }
}

void _background() => _lifecycle(const [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
  AppLifecycleState.paused,
]);

void _foreground() => _lifecycle(const [
  AppLifecycleState.hidden,
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
]);

void main() {
  // Tor's own behaviour: nothing of it is in the build without Tor.
  if (!torBuilt) {
    test('Tor', () {}, skip: 'no Tor in this build');
    return;
  }
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Harness h;

  setUp(() {
    _lifecycle(const [AppLifecycleState.resumed]);
    h = _Harness();
  });
  tearDown(() => h.dispose());

  test('locked: off, no onion', () {
    expect(h.state, PhoneTorState.unread);
  });

  test('unlock with receiving on starts tor; events move the phase', () async {
    h.store.values[h.key] = 'true';
    await h.unlock();
    expect(h.session.torStarts.single.torBinary, _bundle.binary);
    expect(h.state.phase, PhoneTorPhase.starting);
    expect(h.state.receiving, isTrue);
    expect(h.state.onion, h.session.onion);
    h.emit(TorEventKind.starting, progress: 40);
    await h.until((s) => s.progress == 40);
    h.emit(TorEventKind.bootstrapped);
    await h.until((s) => s.phase == PhoneTorPhase.connected);
    expect(h.state.canSend, isTrue);
    h.emit(TorEventKind.ready);
    await h.until((s) => s.phase == PhoneTorPhase.ready);
  });

  test(
    'unlock with receiving off does not start; the onion is known',
    () async {
      await h.unlock();
      await h.settle();
      expect(h.session.torStarts, isEmpty);
      expect(h.state.phase, PhoneTorPhase.off);
      expect(h.state.onion, h.session.onion);
      expect(h.state.receiving, isFalse);
    },
  );

  test('no bundle: unavailable, sends throw torNotRunning', () async {
    h.dispose();
    h = _Harness(bundle: null);
    h.store.values[h.key] = 'true';
    await h.unlock();
    expect(h.state.phase, PhoneTorPhase.unavailable);
    expect(h.session.torStarts, isEmpty);
    expect(phoneTorState(h.state), torBuilt ? TorState.failed : TorState.off);
    await expectLater(
      h.tor.ensureForSend(),
      throwsA(
        isA<WalletError>().having(
          (e) => e.kind,
          'kind',
          WalletErrorKind.torNotRunning,
        ),
      ),
    );
  });

  test('the switch turned on has the wallet expect tor before the listener can start again', () async {
    await h.unlock();
    h.session.routeLog.clear();
    await h.tor.setReceiving(true);
    expect(h.session.routeLog, containsAllInOrder(['epicboxOverTor:true', 'expectTor', 'startTor']));
    h.session.routeLog.clear();
    await h.tor.setReceiving(false);
    expect(h.session.routeLog, isNot(contains('expectTor')));
  });

  test('setReceiving persists per wallet and starts, then stops', () async {
    await h.unlock();
    await h.tor.setReceiving(true);
    expect(h.store.values[h.key], 'true');
    expect(h.key, contains('mainnet'));
    expect(h.session.torStarts, hasLength(1));
    expect(h.state.phase, PhoneTorPhase.starting);
    await h.tor.setReceiving(false);
    expect(h.store.values[h.key], 'false');
    expect(h.session.torStops, 1);
    expect(h.state.phase, PhoneTorPhase.off);
    expect(h.state.receiving, isFalse);
  });

  test('Tor only to Normal: the switch, the routes and tor follow at once', () async {
    addTearDown(() => NetGate.set(NetworkMode.standard));
    await h.unlock();
    final mode = h.container.read(_modeSource.notifier);
    mode.set(NetworkMode.torOnly);
    await h.until((s) => s.receiving);
    expect(h.store.values[h.key], 'true');
    expect(h.session.nodeAndHttpOverTorValue, isTrue);
    expect(h.session.torStarts, hasLength(1));
    final stops = h.session.torStops;

    mode.set(NetworkMode.standard);
    await h.until((s) => !s.receiving);
    await h.settle();
    expect(h.store.values[h.key], 'false');
    expect(h.session.nodeAndHttpOverTorValue, isFalse);
    expect(h.session.epicboxOverTorValue, isFalse);
    expect(h.session.torStops, stops + 1);
    expect(h.state.phase, PhoneTorPhase.off);

    // And back: Tor only turns it all on again.
    mode.set(NetworkMode.torOnly);
    await h.until((s) => s.receiving);
    expect(h.session.nodeAndHttpOverTorValue, isTrue);
    expect(h.session.epicboxOverTorValue, isTrue);
  });

  test('Normal with the switch on keeps it on', () async {
    await h.unlock();
    await h.tor.setReceiving(true);
    h.container.read(_modeSource.notifier).set(NetworkMode.nodeOnly);
    await h.settle();
    h.container.read(_modeSource.notifier).set(NetworkMode.standard);
    await h.settle();
    expect(h.state.receiving, isTrue);
    expect(h.store.values[h.key], 'true');
  });

  /// Lets what is applied finish: tor that is starting comes up, until the change is over.
  Future<void> drain() async {
    final end = DateTime.now().add(const Duration(seconds: 3));
    var quiet = 0;
    while (quiet < 4) {
      if (DateTime.now().isAfter(end)) fail('never settled; now ${h.state}');
      if (h.state.phase == PhoneTorPhase.starting) h.emit(TorEventKind.bootstrapped);
      await h.settle(10);
      quiet = h.state.changing || h.state.phase == PhoneTorPhase.starting ? 0 : quiet + 1;
    }
  }

  test('rapid taps on the Tor switch: the controls wait, the last tap is what stays', () async {
    await h.unlock();
    final taps = [
      h.tor.setReceiving(true),
      h.tor.setReceiving(false),
      h.tor.setReceiving(true),
      h.tor.setReceiving(false),
      h.tor.setReceiving(true),
    ];
    expect(h.state.changing, isTrue, reason: 'from the first tap the switch is held');
    await Future.wait(taps);
    await drain();
    expect(h.state.receiving, isTrue);
    expect(h.store.values[h.key], 'true');
    expect(h.state.changing, isFalse);
    expect(h.state.phase, isNot(PhoneTorPhase.off));
    // Starts and stops pair up: tor runs once, never twice at the same time.
    expect(h.session.torStarts.length - h.session.torStops, 1);

    final off = [h.tor.setReceiving(false), h.tor.setReceiving(true), h.tor.setReceiving(false)];
    await Future.wait(off);
    await drain();
    expect(h.state.receiving, isFalse);
    expect(h.store.values[h.key], 'false');
    expect(h.state.changing, isFalse);
    expect(h.state.phase, PhoneTorPhase.off);
    expect(h.session.torStarts.length - h.session.torStops, 0);
  });

  test('the Tor switch is held while tor starts and free once it is up', () async {
    await h.unlock();
    await h.tor.setReceiving(true);
    expect(h.state.phase, PhoneTorPhase.starting);
    expect(h.state.changing, isTrue);
    h.emit(TorEventKind.bootstrapped);
    await h.until((s) => !s.changing);
    expect(h.state.phase, PhoneTorPhase.connected);
  });

  test('a tor that fails to start frees the switch', () async {
    await h.unlock();
    await h.tor.setReceiving(true);
    expect(h.state.changing, isTrue);
    await h.settle();
    h.emit(TorEventKind.failed, failure: TorFailure.network);
    h.emit(TorEventKind.stopped);
    await h.until((s) => !s.changing);
    expect(h.state.receiving, isTrue);
    expect(h.state.phase, PhoneTorPhase.failed);
    expect(h.state.failure, TorFailure.network);
  });

  group('the Epicbox listener follows the route', () {
    const connected = ListenerEvent(kind: ListenerEventKind.connected, message: 'addr');

    /// The wallet's listener, kept alive as the app does. Its first connection is still
    /// being made (no event yet).
    Future<void> openListener() async {
      await h.unlock();
      h.container.listen(listenerProvider, (_, _) {}, fireImmediately: true);
      await h.settle();
      expect(h.container.read(listenerProvider).connected, isFalse);
    }

    /// The core ends the old listener with a `stopped` event; the new one starts after it.
    Future<void> tick({bool ends = true}) async {
      await drain();
      await h.settle(30);
      if (ends) h.session.listenerEvents.add(const ListenerEvent(kind: ListenerEventKind.stopped, message: ''));
      await h.settle(60);
    }

    test('Tor off while the listener is still connecting: it starts again and ends connected', () async {
      await openListener();
      await h.tor.setReceiving(true);
      await tick();
      expect(h.container.read(listenerProvider).connected, isFalse);
      final starts = h.session.listenerStarts;

      await h.tor.setReceiving(false);
      await tick();
      expect(h.session.epicboxOverTorValue, isFalse);
      expect(h.session.listenerStarts, greaterThan(starts), reason: 'a listener begun for the Tor route is moved');
      h.session.listenerEvents.add(connected);
      await h.settle();
      expect(h.container.read(listenerProvider).connected, isTrue, reason: 'the pill goes green');
    });

    test('Tor on while the listener is not connected: it starts again on the Tor route', () async {
      await openListener();
      final starts = h.session.listenerStarts;
      await h.tor.setReceiving(true);
      await tick();
      expect(h.session.epicboxOverTorValue, isTrue);
      expect(h.session.listenerStarts, greaterThan(starts));
      h.session.listenerEvents.add(connected);
      await h.settle();
      expect(h.container.read(listenerProvider).connected, isTrue);
    });

    /// The group the listener last started in.
    String lastGroup() => h.session.listenerVia.last.$1;

    Future<void> connect() async {
      h.session.listenerEvents.add(connected);
      await h.settle();
      expect(h.container.read(listenerProvider).connected, isTrue);
    }

    test('Tor on while the listener is connected: it starts again through tor, in pay', () async {
      await openListener();
      await connect();
      expect(lastGroup(), 'main');
      final starts = h.session.listenerStarts;
      await h.tor.setReceiving(true);
      await tick();
      expect(h.session.listenerStarts, starts + 1);
      expect(lastGroup(), 'pay');
      final log = h.session.routeLog;
      expect(log.lastIndexOf('expectTor'), lessThan(log.lastIndexOf('listener')),
          reason: 'the restart reads the route after tor is expected');
      await connect();
    });

    test('Tor off while the listener is connected: it starts again directly, in main', () async {
      await openListener();
      await h.tor.setReceiving(true);
      await tick();
      await connect();
      expect(lastGroup(), 'pay');
      final starts = h.session.listenerStarts;
      await h.tor.setReceiving(false);
      await tick();
      expect(h.session.epicboxOverTorValue, isFalse);
      expect(h.session.listenerStarts, starts + 1);
      expect(lastGroup(), 'main');
      await connect();
    });

    test('Tor on while the stop after a send still runs: the listener starts again through tor, in pay', () async {
      await openListener();
      await h.tor.setReceiving(true);
      await tick();
      h.emit(TorEventKind.ready);
      await h.until((s) => s.phase == PhoneTorPhase.ready);
      await connect();
      // Off during a send: tor stops once the send is done, and the switch goes on meanwhile.
      final send = Completer<void>();
      final sending = h.tor.whileSending(() => send.future);
      await h.settle();
      await h.tor.setReceiving(false);
      await tick();
      final gate = h.session.torStopGate = Completer<void>();
      send.complete();
      await h.until((s) => s.phase == PhoneTorPhase.off);
      final stops = h.session.listenerStops;
      final on = h.tor.setReceiving(true);
      await h.settle(30);
      // A restart while the stop still runs: the core ends the old listener before tor is back.
      if (h.session.listenerStops > stops) {
        h.session.listenerEvents.add(const ListenerEvent(kind: ListenerEventKind.stopped, message: ''));
        await h.settle(60);
      }
      gate.complete();
      await sending;
      await on;
      await tick();
      expect(h.session.epicboxOverTorValue, isTrue);
      expect(lastGroup(), 'pay');
      final log = h.session.routeLog;
      expect(log.lastIndexOf('expectTor'), lessThan(log.lastIndexOf('listener')),
          reason: 'the restart reads the route after tor is expected');
    });

    for (final (name, event) in [
      ('paused', const ListenerEvent(kind: ListenerEventKind.paused, message: '')),
      ('stopped', const ListenerEvent(kind: ListenerEventKind.stopped, message: '')),
    ]) {
      test('a $name listener is not started again when the route changes', () async {
        await openListener();
        await connect();
        h.session.listenerEvents.add(event);
        await h.settle();
        final starts = h.session.listenerStarts;
        await h.tor.setReceiving(true);
        await tick(ends: false);
        await h.tor.setReceiving(false);
        await tick(ends: false);
        expect(h.session.listenerStarts, starts);
      });
    }

    test('an offline listener (Node only) is not started again when the route changes', () async {
      addTearDown(() => NetGate.set(NetworkMode.standard));
      await openListener();
      await connect();
      h.container.read(_modeSource.notifier).set(NetworkMode.nodeOnly);
      await drain();
      expect(h.container.read(listenerProvider).offline, isTrue);
      final starts = h.session.listenerStarts;
      await h.tor.setReceiving(true);
      await tick(ends: false);
      await h.tor.setReceiving(false);
      await tick(ends: false);
      expect(h.session.listenerStarts, starts);
    });

    test('a route handed over again unchanged leaves a connected listener alone', () async {
      await openListener();
      await h.tor.setReceiving(true);
      await tick();
      await connect();
      final starts = h.session.listenerStarts;
      await h.tor.setReceiving(true);
      await tick(ends: false);
      expect(h.session.listenerStarts, starts);
      expect(h.container.read(listenerProvider).connected, isTrue);
    });
  });

  // Every mode change followed at once by another: the last one chosen is the one that stays.
  for (final from in NetworkMode.values) {
    for (final to in NetworkMode.values) {
      if (from == to) continue;
      for (final switchOn in [false, true]) {
        test('${from.name} then ${to.name} in a row, Tor switch ${switchOn ? 'on' : 'off'}', () async {
          addTearDown(() => NetGate.set(NetworkMode.standard));
          await h.unlock();
          final mode = h.container.read(_modeSource.notifier);
          if (switchOn) {
            await h.tor.setReceiving(true);
            await drain();
          }
          // A third mode first, so the pair is never the first change.
          final via = NetworkMode.values.firstWhere((m) => m != from && m != to);
          mode.set(via);
          mode.set(from);
          mode.set(to);
          await drain();
          expect(h.container.read(networkModeProvider), to);
          expect(h.state.changing, isFalse, reason: 'the change is over');
          final stored = h.store.values[h.key] == 'true';
          expect(h.state.receiving, stored, reason: 'the shown switch is the saved one');
          if (to == NetworkMode.torOnly) expect(h.state.receiving, isTrue);
          final running = h.session.torStarts.length - h.session.torStops;
          if (to == NetworkMode.killSwitch || !h.state.receiving) {
            expect(h.state.phase, PhoneTorPhase.off, reason: 'tor is wanted by nothing');
            expect(running, 0);
          } else {
            expect(h.state.phase, isNot(PhoneTorPhase.off));
            expect(running, 1);
          }
          expect(h.session.nodeAndHttpOverTorValue ?? false, h.state.receiving || to == NetworkMode.torOnly);
        });
      }
    }
  }

  test('ensureForSend starts tor and completes once bootstrapped', () async {
    await h.unlock();
    var done = false;
    final send = h.tor.ensureForSend().then((_) => done = true);
    await h.settle();
    expect(h.session.torStarts, hasLength(1));
    expect(done, isFalse);
    h.emit(TorEventKind.bootstrapped);
    await send;
    expect(done, isTrue);
    // Already up: completes at once, no second start.
    await h.tor.ensureForSend();
    expect(h.session.torStarts, hasLength(1));
  });

  test('ensureForSend throws torNotRunning when tor fails', () async {
    await h.unlock();
    final send = h.tor.ensureForSend();
    await h.settle();
    h.emit(TorEventKind.failed, failure: TorFailure.network);
    h.emit(TorEventKind.stopped);
    await expectLater(
      send,
      throwsA(
        isA<WalletError>().having(
          (e) => e.kind,
          'kind',
          WalletErrorKind.torNotRunning,
        ),
      ),
    );
    expect(h.state.phase, PhoneTorPhase.failed);
    expect(h.state.failure, TorFailure.network);
  });

  test('ensureForSend throws when tor takes too long', () async {
    await h.unlock();
    await expectLater(h.tor.ensureForSend(), throwsA(isA<WalletError>()));
  });

  test('a listener failure leaves tor connected for sends', () async {
    await h.unlock();
    final send = h.tor.ensureForSend();
    await h.settle();
    h.emit(TorEventKind.bootstrapped);
    h.emit(TorEventKind.failed, failure: TorFailure.listener);
    await send;
    await h.until((s) => s.failure == TorFailure.listener);
    expect(h.state.phase, PhoneTorPhase.connected);
  });

  test('receiving off during a Tor send stops tor after the send', () async {
    await h.tor.setReceiving(true);
    await h.unlock();
    h.emit(TorEventKind.ready);
    await h.until((s) => s.phase == PhoneTorPhase.ready);
    final gate = Completer<void>();
    final sending = h.tor.whileSending(() => gate.future);
    await h.settle();
    await h.tor.setReceiving(false);
    expect(h.session.torStops, 0);
    expect(h.state.phase, PhoneTorPhase.ready);
    gate.complete();
    await sending;
    expect(h.session.torStops, 1);
    expect(h.state.phase, PhoneTorPhase.off);
  });

  test('tor started for a send keeps running with receiving off', () async {
    await h.unlock();
    final send = h.tor.ensureForSend();
    await h.settle();
    h.emit(TorEventKind.bootstrapped);
    await send;
    await h.settle(60);
    expect(h.session.torStops, 0);
    expect(h.state.phase, PhoneTorPhase.connected);
  });

  test('tor that stopped is restarted with growing backoff', () async {
    h.store.values[h.key] = 'true';
    await h.unlock();
    final starts = <DateTime>[DateTime.now()];
    for (var i = 1; i <= 3; i++) {
      h.emit(TorEventKind.failed, failure: TorFailure.network);
      h.emit(TorEventKind.stopped);
      await h.until((s) => s.phase == PhoneTorPhase.failed);
      await h.until((s) => s.phase == PhoneTorPhase.starting);
      starts.add(DateTime.now());
      expect(h.session.torStarts, hasLength(i + 1));
    }
    final gaps = [
      for (var i = 1; i < starts.length; i++)
        starts[i].difference(starts[i - 1]),
    ];
    expect(gaps[0], greaterThanOrEqualTo(const Duration(milliseconds: 20)));
    expect(gaps[1], greaterThanOrEqualTo(const Duration(milliseconds: 60)));
    expect(gaps[2], greaterThanOrEqualTo(const Duration(milliseconds: 120)));
    // Connected again: the next failure waits the first step again. The later steps now last
    // longer than [_Harness.until] waits, so a restart at all is the first step: a real-time
    // bound between 20 and 120 ms does not hold on a busy machine.
    h.backoff[1] = h.backoff[2] = const Duration(minutes: 1);
    h.emit(TorEventKind.bootstrapped);
    await h.until((s) => s.phase == PhoneTorPhase.connected);
    h.emit(TorEventKind.stopped);
    await h.until((s) => s.phase == PhoneTorPhase.starting);
  });

  test('no restart while in the background; resume restarts', () async {
    h.store.values[h.key] = 'true';
    await h.unlock();
    h.emit(TorEventKind.ready);
    await h.until((s) => s.phase == PhoneTorPhase.ready);
    _background();
    h.emit(TorEventKind.stopped);
    await h.until((s) => s.phase == PhoneTorPhase.failed);
    await h.settle(80);
    expect(h.session.torStarts, hasLength(1));
    _foreground();
    await h.until((s) => s.phase == PhoneTorPhase.starting);
    expect(h.session.torStarts, hasLength(2));
  });

  test(
    'resume: refreshTor says tor is not running, so it is restarted',
    () async {
      h.store.values[h.key] = 'true';
      await h.unlock();
      h.emit(TorEventKind.ready);
      await h.until((s) => s.phase == PhoneTorPhase.ready);
      _background();
      // Tor died while frozen and said nothing.
      h.session.torStatusValue = TorStatus.off;
      _foreground();
      await h.until((s) => s.phase == PhoneTorPhase.starting);
      expect(h.session.torStarts, hasLength(2));
    },
  );

  test('resume with tor running and fine leaves it alone', () async {
    h.store.values[h.key] = 'true';
    await h.unlock();
    h.emit(TorEventKind.ready);
    await h.until((s) => s.phase == PhoneTorPhase.ready);
    h.session.torStatusValue = TorStatus(
      kind: TorStatusKind.ready,
      onion: h.session.onion,
    );
    _background();
    _foreground();
    await h.settle(60);
    expect(h.session.torStarts, hasLength(1));
    expect(h.state.phase, PhoneTorPhase.ready);
    expect(h.session.torRefreshes, [false]);
    expect(h.container.read(torRenewalsProvider), 0, reason: 'nothing renewed');
  });

  test('back after a long time away renews the tor connections', () async {
    h.store.values[h.key] = 'true';
    await h.unlock();
    h.emit(TorEventKind.ready);
    await h.until((s) => s.phase == PhoneTorPhase.ready);
    h.session.torStatusValue = TorStatus(
      kind: TorStatusKind.ready,
      onion: h.session.onion,
    );
    _background();
    await h.settle(80);
    _foreground();
    await h.settle(60);
    expect(h.session.torRefreshes, [true]);
    expect(h.session.torStarts, hasLength(1));
  });

  test('network regained while tor runs refreshes its connections', () async {
    h.store.values[h.key] = 'true';
    await h.unlock();
    h.emit(TorEventKind.ready);
    await h.until((s) => s.phase == PhoneTorPhase.ready);
    h.session.torStatusValue = TorStatus(
      kind: TorStatusKind.ready,
      onion: h.session.onion,
    );
    expect(h.container.read(torRenewalsProvider), 0);
    h.networkBack();
    await h.settle(100);
    expect(h.session.torRefreshes, [true]);
    expect(h.session.torStarts, hasLength(1));
    expect(h.state.phase, PhoneTorPhase.ready);
    // the node is asked again on the new circuits.
    expect(h.container.read(torRenewalsProvider), 1);
  });

  test("a refresh after a network change moves the app's requests to tor's new SOCKS port", () async {
    // tor reopens its SOCKS port (auto) when its network is turned off and on; the
    // app's own requests (update check, price) kept the old port and failed at once.
    h.store.values[h.key] = 'true';
    await h.unlock();
    h.session.torEvents.add(TorEvent(kind: TorEventKind.ready, onion: h.session.onion, socksPort: 40001));
    await h.until((s) => s.phase == PhoneTorPhase.ready);
    expect(h.state.socksPort, 40001);
    h.session.torStatusValue = TorStatus(kind: TorStatusKind.ready, onion: h.session.onion, socksPort: 40002);
    h.networkBack();
    await h.until((s) => s.socksPort == 40002);
    expect(phoneTorSocks(h.state), const SocksProxy('127.0.0.1', 40002));
    expect(h.state.phase, PhoneTorPhase.ready);
  });

  test('network regained restarts a failed tor', () async {
    h.store.values[h.key] = 'true';
    await h.unlock();
    _background();
    h.emit(TorEventKind.failed, failure: TorFailure.network);
    h.emit(TorEventKind.stopped);
    await h.until((s) => s.phase == PhoneTorPhase.failed);
    _lifecycle(const [AppLifecycleState.hidden]);
    // Not visible yet; the network event alone does not run while in background.
    h.networkBack();
    await h.settle(100);
    expect(h.session.torStarts, hasLength(1));
    // Visible again (inactive) is the return; resumed adds nothing.
    _lifecycle(const [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await h.until((s) => s.phase == PhoneTorPhase.starting);
    h.emit(TorEventKind.failed, failure: TorFailure.network);
    h.emit(TorEventKind.stopped);
    await h.until((s) => s.phase == PhoneTorPhase.failed);
    // The backoff restart may come before the network's (on a busy machine): the network then
    // refreshes the tor being started, which LEPIC answers without an error.
    h.session.torStatusValue = const TorStatus(kind: TorStatusKind.starting);
    h.networkBack();
    await h.until((s) => s.phase == PhoneTorPhase.starting);
    expect(h.session.torStarts, hasLength(3));
  });

  test(
    'a slow start is left to LEPIC; when it gives up, tor is restarted',
    () async {
      h.store.values[h.key] = 'true';
      await h.unlock();
      h.emit(TorEventKind.starting, progress: 10);
      await h.until((s) => s.progress == 10);
      // No progress for a while: the app does not stop it (LEPIC's deadlines decide).
      await h.settle(250);
      expect(h.session.torStops, 0);
      expect(h.session.torStarts, hasLength(1));
      expect(h.state.phase, PhoneTorPhase.starting);
      // LEPIC's deadline passed: failed (network) and stopped, then the backoff restart.
      h.emit(TorEventKind.failed, failure: TorFailure.network);
      h.emit(TorEventKind.stopped);
      await h.until((s) => s.phase == PhoneTorPhase.failed);
      await h.until((s) => s.phase == PhoneTorPhase.starting);
      expect(h.session.torStarts, hasLength(2));
    },
  );

  test('a start while tor is still stopping waits for the stop', () async {
    h.store.values[h.key] = 'true';
    await h.unlock();
    h.emit(TorEventKind.ready);
    await h.until((s) => s.phase == PhoneTorPhase.ready);
    final gate = h.session.torStopGate = Completer<void>();
    final stopping = h.tor.setReceiving(false);
    await h.until((s) => s.phase == PhoneTorPhase.off);
    final send = h.tor.ensureForSend();
    await h.settle();
    expect(h.session.torStarts, hasLength(1));
    expect(h.state.phase, PhoneTorPhase.starting);
    gate.complete();
    await stopping;
    await h.until((_) => h.session.torStarts.length == 2);
    // The old tor's `stopped` did not end the new start.
    expect(h.state.phase, PhoneTorPhase.starting);
    h.emit(TorEventKind.bootstrapped);
    await send;
    expect(h.state.phase, PhoneTorPhase.connected);
  });

  test('a refresh that answers late leaves a newer tor alone', () async {
    h.store.values[h.key] = 'true';
    await h.unlock();
    h.emit(TorEventKind.ready);
    await h.until((s) => s.phase == PhoneTorPhase.ready);
    final gate = h.session.torRefreshGate = Completer<void>();
    _background();
    _foreground();
    await h.settle();
    expect(h.session.torRefreshes, [false]);
    // The tor ends while the refresh waits, and is restarted.
    h.emit(TorEventKind.stopped);
    await h.until((_) => h.session.torStarts.length == 2);
    h.session.torStatusValue = TorStatus.off;
    gate.complete();
    await h.settle(100);
    expect(h.session.torStarts, hasLength(2));
    expect(h.state.phase, PhoneTorPhase.starting);
  });

  test('a send from before a lock does not upset the count after it', () async {
    h.store.values[h.key] = 'true';
    await h.unlock();
    h.emit(TorEventKind.ready);
    await h.until((s) => s.phase == PhoneTorPhase.ready);
    final old = Completer<void>();
    final oldSend = h.tor.whileSending(() => old.future);
    await h.settle();
    h.container.read(sessionProvider.notifier).lock();
    await h.unlock();
    h.emit(TorEventKind.ready);
    await h.until((s) => s.phase == PhoneTorPhase.ready);
    old.complete();
    await oldSend;
    final gate = Completer<void>();
    final sending = h.tor.whileSending(() => gate.future);
    await h.settle();
    final stops = h.session.torStops;
    await h.tor.setReceiving(false);
    // A send runs: tor stops only after it.
    expect(h.session.torStops, stops);
    gate.complete();
    await sending;
    expect(h.session.torStops, stops + 1);
    expect(h.state.phase, PhoneTorPhase.off);
  });

  test('network lost turns a running tor\'s network off; its return refreshes it', () async {
    h.store.values[h.key] = 'true';
    await h.unlock();
    h.emit(TorEventKind.ready);
    await h.until((s) => s.phase == PhoneTorPhase.ready);
    h.session.torStatusValue = TorStatus(
      kind: TorStatusKind.ready,
      onion: h.session.onion,
    );
    h.networkLost();
    await h.settle(10);
    expect(h.session.torNetworkLosses, 1, reason: 'at once, not after the settle time');
    expect(h.session.torRefreshes, isEmpty);
    h.networkBack();
    await h.settle(100);
    expect(h.session.torRefreshes, [true]);
    expect(h.session.torNetworkLosses, 1);
    expect(h.state.phase, PhoneTorPhase.ready);
  });

  test('network lost with Tor off asks nothing of tor', () async {
    await h.unlock();
    h.networkLost();
    await h.settle(10);
    expect(h.session.torNetworkLosses, 0);
  });

  test('a network flap refreshes tor once', () async {
    h.store.values[h.key] = 'true';
    await h.unlock();
    h.emit(TorEventKind.ready);
    await h.until((s) => s.phase == PhoneTorPhase.ready);
    h.session.torStatusValue = TorStatus(
      kind: TorStatusKind.ready,
      onion: h.session.onion,
    );
    h
      ..networkBack()
      ..networkLost()
      ..networkBack();
    await h.settle(10);
    expect(h.session.torRefreshes, isEmpty);
    await h.settle(100);
    expect(h.session.torRefreshes, [true]);
  });

  // after a burst of network changes tor stayed "Starting…" for good and no
  // network event came to wake it. A start that never connects is stopped and started again.
  test('a start that never connects is started again', () async {
    final s = _Harness(startStall: const Duration(milliseconds: 150));
    addTearDown(s.container.dispose);
    s.store.values[s.key] = 'true';
    await s.unlock();
    expect(s.session.torStarts, hasLength(1));
    s.emit(TorEventKind.starting, progress: 10);
    await s.until((st) => st.progress == 10);
    final end = DateTime.now().add(const Duration(seconds: 3));
    while (s.session.torStarts.length < 2) {
      if (DateTime.now().isAfter(end)) fail('never started again');
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(s.session.torStops, greaterThanOrEqualTo(1));
    // Connected this time: no further restart.
    s.emit(TorEventKind.bootstrapped);
    await s.until((st) => st.phase == PhoneTorPhase.connected);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(s.session.torStarts, hasLength(2));
  });

  test('retry stops and starts again', () async {
    h.store.values[h.key] = 'true';
    await h.unlock();
    h.emit(TorEventKind.failed, failure: TorFailure.clock);
    h.emit(TorEventKind.stopped);
    await h.until((s) => s.phase == PhoneTorPhase.failed);
    await h.tor.retry();
    expect(h.state.phase, PhoneTorPhase.starting);
    expect(h.state.failure, isNull);
  });

  test('lock resets the state; a pending send fails', () async {
    h.store.values[h.key] = 'true';
    await h.unlock();
    final send = h.tor.ensureForSend().then<Object?>(
      (_) => null,
      onError: (Object e) => e,
    );
    h.container.read(sessionProvider.notifier).lock();
    expect(h.state, PhoneTorState.unread);
    expect(await send, isA<WalletError>());
    // Events of the old tor change nothing.
    h.emit(TorEventKind.ready);
    await h.settle();
    expect(h.state.phase, PhoneTorPhase.off);
    // The setting stays for the next unlock.
    await h.unlock();
    expect(h.state.receiving, isTrue);
    expect(h.session.torStarts, hasLength(2));
  });

  test('the phone Tor in the one switch\'s words', () {
    // The switch off: every phase reads off (a tor started for one send is that send's own).
    for (final phase in PhoneTorPhase.values) {
      expect(phoneTorState(PhoneTorState(phase: phase)), TorState.off, reason: phase.name);
    }
    expect(
      {
        for (final phase in PhoneTorPhase.values)
          phase: phoneTorState(PhoneTorState(receiving: true, phase: phase)),
      },
      {
        // No bundle with the switch on fails closed: Tor failed, never direct.
        PhoneTorPhase.unavailable: torBuilt ? TorState.failed : TorState.off,
        PhoneTorPhase.off: TorState.starting,
        PhoneTorPhase.starting: TorState.starting,
        PhoneTorPhase.connected: TorState.on,
        PhoneTorPhase.ready: TorState.on,
        PhoneTorPhase.failed: TorState.failed,
      },
    );
  });

  // RC3: with Tor on, the phone asked GitHub Pages and CoinGecko directly in its first seconds.
  group('Tor saved on at launch', () {
    late HttpOverrides? before;
    late _Recorder recorder;

    setUp(() {
      before = HttpOverrides.current;
      recorder = _Recorder();
      HttpOverrides.global = recorder;
    });
    tearDown(() {
      HttpOverrides.global = before;
      TorNet.useDirect();
      TorSwitch.on = false;
    });

    // The app's own requests as the phone makes them: the update manifest and the rates.
    Future<void> ask() async {
      try {
        await httpGet(Uri.parse('https://btlabs-epic.github.io/update.json'));
      } on NetError {
        // Waiting for tor: refused before anything is opened.
      }
      await fetchRatesFile(Uri.parse(appConfig.ratesLatest!), const Duration(seconds: 5), 1 << 16);
    }

    test('no request leaves before tor has connected, then they go through it', () async {
      h.store.values[h.key] = 'true';
      phoneTorAtLaunch(savedOn: await PhoneTor.savedOn(h.store));
      await ask();
      // As the home screen does from unlock on.
      h.container.listen(phoneTorProvider, (_, s) => phoneTorFollow(s), fireImmediately: true);
      await ask();
      // The opening wallet, its switch not read yet: still nothing direct.
      h.container.read(sessionProvider.notifier).unlocked(h.session);
      expect(h.state.settled, isFalse);
      await ask();
      await h.until((s) => s.phase == PhoneTorPhase.starting);
      await ask();
      expect(recorder.opened, isEmpty);
      expect(TorNet.mode, TorNetMode.waiting);

      h.session.torEvents.add(const TorEvent(kind: TorEventKind.bootstrapped, socksPort: 9150));
      await h.until((s) => s.canSend);
      expect(TorNet.mode, TorNetMode.tor);
      await ask();
      // Only the two asks above are made (the rates from the configured address, no other price
      // host), through tor's SOCKS port.
      expect(
        recorder.opened.map((u) => u.toString()).toSet(),
        {'https://btlabs-epic.github.io/update.json', appConfig.ratesLatest!},
      );
    });

    test('saved off: direct from launch and after unlock', () async {
      phoneTorAtLaunch(savedOn: await PhoneTor.savedOn(h.store));
      expect(TorNet.mode, TorNetMode.direct);
      h.container.listen(phoneTorProvider, (_, s) => phoneTorFollow(s), fireImmediately: true);
      await h.unlock();
      expect(TorNet.mode, TorNetMode.direct);
      await ask();
      expect(recorder.opened.map((u) => u.host), contains(Uri.parse(appConfig.ratesLatest!).host));
    });

    test('on for any network counts', () async {
      final store = MemorySecretStore({'phone.tor_receiving.floonet.legacy': 'true'});
      expect(await PhoneTor.savedOn(store), isTrue);
      expect(await PhoneTor.savedOn(MemorySecretStore()), isFalse);
    });
  });
}

/// Records every request opened; none is answered.
class _Recorder extends HttpOverrides {
  final opened = <Uri>[];

  @override
  HttpClient createHttpClient(SecurityContext? context) => _RecordingClient(opened);
}

class _RecordingClient implements HttpClient {
  _RecordingClient(this.opened);

  final List<Uri> opened;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    opened.add(url);
    throw const SocketException('recorded');
  }

  @override
  void close({bool force = false}) {}

  // The settings a client gets (timeouts, proxy, connection factory) change nothing here.
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
