// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:epic_wallet/src/models.dart' show ListenerEvent, ListenerEventKind;
import 'package:epic_wallet/src/presence/background_hold.dart';
import 'package:epic_wallet/src/presence/presence_platform.dart';
import 'package:epic_wallet/src/presence/receive_watch.dart';
import 'package:epic_wallet/src/settings.dart' show clockProvider;
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records the holds it is told, with the minutes left.
class _Platform implements PresencePlatform {
  _Platform(this.log, this.now);

  final List<String> log;
  final DateTime Function() now;

  @override
  PresenceSystem get system => PresenceSystem.android;

  @override
  Stream<PlatformEvent> get events => const Stream.empty();

  @override
  Future<void> setLinger({required bool wanted, required Duration cap}) async => log.add('setLinger');

  @override
  Future<void> setHold(HoldWant? want) async => log.add(
    want == null ? 'setHold(none)' : 'setHold(${want.reason.name}, ${want.until.difference(now()).inMinutes})',
  );

  @override
  Future<void> release() async => log.add('release');

  @override
  Future<PlatformSnapshot> state() async => const PlatformSnapshot();
}

const _words = HoldWords(title: 't', text: 'x', stop: 's', channel: 'c');

ListenerEvent _event(ListenerEventKind kind) => ListenerEvent(kind: kind, message: '');

void _run(void Function(_Run r) body) {
  fakeAsync((async) {
    final r = _Run(async);
    body(r);
    r.container.dispose();
  });
}

class _Run {
  _Run(this.async) {
    container = ProviderContainer(overrides: [
      presencePlatformProvider.overrideWithValue(_Platform(log, () => now)),
      clockProvider.overrideWithValue(() => now),
    ]);
    container.listen(receiveWatchProvider, (_, _) {});
  }

  final FakeAsync async;
  final log = <String>[];
  late final ProviderContainer container;
  DateTime now = DateTime.utc(2026, 12, 4, 12);

  ReceiveWatchNotifier get watch => container.read(receiveWatchProvider.notifier);
  DateTime? get until => container.read(receiveWatchProvider);

  void start() {
    watch.start(_words);
    async.flushMicrotasks();
  }

  void heard(ListenerEventKind kind) {
    watch.heard(_event(kind));
    async.flushMicrotasks();
  }

  void pass(Duration d) {
    now = now.add(d);
    async.elapse(d);
  }
}

void main() {
  test('start sets a 15 minute hold', () {
    _run((r) {
      r.start();
      expect(r.until, r.now.add(const Duration(minutes: 15)));
      expect(r.log, ['setHold(receive, 15)']);
      expect(r.container.read(backgroundHoldProvider)[HoldReason.receive]?.words, _words);
    });
  });

  test('a second start restarts the window', () {
    _run((r) {
      r.start();
      r.pass(const Duration(minutes: 10));
      r.start();
      expect(r.until, r.now.add(const Duration(minutes: 15)));
      r.pass(const Duration(minutes: 10));
      expect(r.until, isNotNull);
      r.pass(const Duration(minutes: 5));
      expect(r.until, isNull);
      expect(r.log, ['setHold(receive, 15)', 'setHold(receive, 15)', 'setHold(none)']);
    });
  });

  test('the first received event ends it', () {
    _run((r) {
      r.start();
      r.heard(ListenerEventKind.received);
      expect(r.until, isNull);
      r.heard(ListenerEventKind.received);
      r.pass(const Duration(minutes: 20));
      expect(r.log, ['setHold(receive, 15)', 'setHold(none)']);
    });
  });

  test('the deadline ends it', () {
    _run((r) {
      r.start();
      r.pass(const Duration(minutes: 15) - const Duration(seconds: 1));
      expect(r.until, isNotNull);
      r.pass(const Duration(seconds: 1));
      expect(r.until, isNull);
      expect(r.log, ['setHold(receive, 15)', 'setHold(none)']);
      expect(r.container.read(backgroundHoldProvider), isEmpty);
    });
  });

  test('events for a send do not end it', () {
    _run((r) {
      r.start();
      for (final kind in ListenerEventKind.values) {
        if (kind != ListenerEventKind.received) r.heard(kind);
      }
      expect(r.until, isNotNull);
      expect(r.log, ['setHold(receive, 15)']);
    });
  });
}
