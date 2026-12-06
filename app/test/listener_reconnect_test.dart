// SPDX-License-Identifier: Apache-2.0
// A listener that dropped heals by itself while the app is in front: LEPIC's own reconnect
// first, then a restart after listenerHealAfter. Presence alone reconnects the relays when the
// app comes back or the network changes (presence.dart), so nothing here restarts on a return.
// The listener's own state stays raw: a drop is `lost` at once, and walletStatusProvider
// decides when the status shows it.

import 'dart:async';

import 'package:epic_wallet/src/presence/background_hold.dart';
import 'package:epic_wallet/src/presence/presence.dart';
import 'package:epic_wallet/src/presence/presence_platform.dart';
import 'package:epic_wallet/src/presence/receive_watch.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/presence_fake.dart';

class _Harness {
  _Harness({bool phone = false}) {
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [if (phone) presencePlatformProvider.overrideWithValue(FakePresencePlatform())],
    );
  }

  final session = FakeWalletSession();
  late final ProviderContainer container;

  ListenerState get state => container.read(listenerProvider);

  void open(FakeAsync async) {
    container.listen(presenceProvider, (_, _) {});
    unawaited(container.read(sessionProvider.notifier).open(session));
    async.flushMicrotasks();
    container.listen(listenerProvider, (_, _) {}, fireImmediately: true);
    async.flushMicrotasks();
  }

  void event(FakeAsync async, ListenerEventKind kind) {
    session.listenerEvents.add(ListenerEvent(kind: kind, message: 'x'));
    async.flushMicrotasks();
  }

  void life(FakeAsync async, AppLifecycleState s) {
    unawaited(container.read(presenceProvider.notifier).lifecycle(s));
    async.flushMicrotasks();
  }

  void dispose() => container.dispose();
}

const _words = HoldWords(title: 't', text: 'x', stop: 's', channel: 'c');

void main() {
  test('nothing heals while the app is away; back in front the heal is armed again', () {
    fakeAsync((async) {
      final h = _Harness(phone: true);
      h.open(async);
      h.event(async, ListenerEventKind.connected);
      h.event(async, ListenerEventKind.disconnected);
      h.life(async, AppLifecycleState.hidden);
      expect(h.container.read(presenceProvider).presence, Presence.leaving);
      async.elapse(const Duration(minutes: 10));
      expect(h.session.listenerStops, 0, reason: 'not in front: presence reconnects on return');

      h.life(async, AppLifecycleState.resumed);
      expect(h.container.read(presenceProvider).presence, Presence.front);
      expect(h.session.listenerStops, 0, reason: 'a return alone restarts no listener');
      async.elapse(listenerHealAfter + const Duration(seconds: 1));
      expect(h.session.listenerStops, 1, reason: 'still lost in front: the heal runs');
      h.dispose();
    });
  });

  test('a received payment during the receive watch ends it and drops its hold', () {
    fakeAsync((async) {
      final h = _Harness(phone: true);
      h.open(async);
      h.container.read(receiveWatchProvider.notifier).start(_words);
      async.flushMicrotasks();
      expect(h.container.read(receiveWatchProvider), isNotNull);
      expect(h.container.read(backgroundHoldProvider).keys, [HoldReason.receive]);

      h.event(async, ListenerEventKind.connected);
      expect(h.container.read(receiveWatchProvider), isNotNull, reason: 'only a payment ends it');
      h.event(async, ListenerEventKind.received);
      expect(h.container.read(receiveWatchProvider), isNull);
      expect(h.container.read(backgroundHoldProvider), isEmpty);
      h.dispose();
    });
  });

  group('self-heal', () {
    test('a listener not connected for 30 s is restarted once', () {
      fakeAsync((async) {
        final h = _Harness();
        h.open(async);
        h.event(async, ListenerEventKind.connected);
        h.event(async, ListenerEventKind.disconnected);
        async.elapse(listenerHealAfter - const Duration(seconds: 1));
        expect(h.session.listenerStops, 0, reason: 'LEPIC retries on its own first');

        async.elapse(const Duration(seconds: 2));
        expect(h.session.listenerStops, 1);
        h.event(async, ListenerEventKind.stopped);
        expect(h.session.listenerStarts, 2);
        h.event(async, ListenerEventKind.connected);
        async.elapse(const Duration(minutes: 10));
        expect(h.session.listenerStops, 1, reason: 'connected again: nothing more');
        h.dispose();
      });
    });

    test('a connected listener is never restarted', () {
      fakeAsync((async) {
        final h = _Harness();
        h.open(async);
        h.event(async, ListenerEventKind.connected);
        async.elapse(const Duration(minutes: 10));
        expect(h.session.listenerStops, 0);
        expect(h.session.listenerStarts, 1);
        h.dispose();
      });
    });

    test('a first connection that fails, or a stream that ended, is retried with a '
        'growing wait', () {
      fakeAsync((async) {
        final h = _Harness();
        h.open(async);
        // Still making its first connection: LEPIC's to finish.
        async.elapse(listenerHealAfter * 2);
        expect(h.session.listenerStops, 0, reason: 'no word yet');
        // The first attempt failed.
        h.event(async, ListenerEventKind.disconnected);
        async.elapse(listenerHealAfter + const Duration(seconds: 1));
        expect(h.session.listenerStops, 1, reason: 'never connected');
        // The old listener never says stopped: the new one starts after the stop wait.
        async.elapse(listenerStopWait);
        expect(h.session.listenerStarts, 2);
        // The new listener fails too: the next try waits twice as long.
        h.event(async, ListenerEventKind.disconnected);
        async.elapse(listenerHealAfter);
        expect(h.session.listenerStops, 1);
        async.elapse(listenerHealAfter);
        expect(h.session.listenerStops, 2);
        // Never under the floor, never over the cap: at most one restart per listenerHealMax.
        for (var minute = 0; minute < 60; minute++) {
          async.elapse(listenerStopWait);
          h.event(async, ListenerEventKind.disconnected);
          async.elapse(const Duration(minutes: 1) - listenerStopWait);
        }
        final stops = h.session.listenerStops;
        expect(stops, lessThanOrEqualTo(2 + 60 ~/ listenerHealMax.inMinutes + 1));
        expect(stops, greaterThan(2));
        h.dispose();
      });
    });

    test('a listener that stopped on its own is started again', () {
      fakeAsync((async) {
        final h = _Harness();
        h.open(async);
        h.event(async, ListenerEventKind.stopped);
        expect(h.state.stopped, isTrue);
        async.elapse(listenerHealAfter + const Duration(seconds: 1));
        expect(h.session.listenerStops, 1, reason: 'a stopped listener is expected to run');
        h.dispose();
      });
    });
  });
}
