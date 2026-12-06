// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:epic_wallet/src/log.dart';
import 'package:epic_wallet/src/presence/background_hold.dart';
import 'package:epic_wallet/src/presence/presence_platform.dart';
import 'package:epic_wallet/src/settings.dart' show clockProvider;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records every call into [log]; a want shows as its reason and minutes left.
class _Platform implements PresencePlatform {
  _Platform(this.log, this.now);

  final List<String> log;
  final DateTime Function() now;
  final _events = StreamController<PlatformEvent>.broadcast(sync: true);

  @override
  PresenceSystem get system => PresenceSystem.android;

  @override
  Stream<PlatformEvent> get events => _events.stream;

  @override
  Future<void> setLinger({required bool wanted, required Duration cap}) async => log.add('setLinger');

  @override
  Future<void> setHold(HoldWant? want) async => log.add(
    want == null ? 'setHold(none)' : 'setHold(${want.reason.name}, ${want.until.difference(now()).inMinutes})',
  );

  @override
  Future<void> release() async => log.add('release');

  @override
  Future<PlatformSnapshot> state() async {
    log.add('state');
    return const PlatformSnapshot();
  }
}

class _Session extends Fake implements WalletSession {
  _Session(this.log);

  final List<String> log;

  @override
  void dispose() => log.add('dispose');
}

const _words = HoldWords(title: 't', text: 'x', stop: 's', channel: 'c');

void _run(void Function(FakeAsync async, _Run r) body) {
  fakeAsync((async) {
    final r = _Run(async);
    body(async, r);
    r.container.dispose();
  });
}

class _Run {
  _Run(this.async) {
    platform = _Platform(log, () => now);
    container = ProviderContainer(overrides: [
      presencePlatformProvider.overrideWithValue(platform),
      clockProvider.overrideWithValue(() => now),
    ]);
    container.listen(backgroundHoldProvider, (_, _) {});
  }

  final FakeAsync async;
  final log = <String>[];
  late final _Platform platform;
  late final ProviderContainer container;
  DateTime now = DateTime.utc(2026, 12, 4, 12);

  BackgroundHoldNotifier get hold => container.read(backgroundHoldProvider.notifier);
  Map<HoldReason, HoldWant> get wants => container.read(backgroundHoldProvider);

  void want(HoldReason reason, Duration left) {
    unawaited(hold.want(HoldWant(reason: reason, until: now.add(left), words: _words)));
    async.flushMicrotasks();
  }

  /// The platform reports its hold [state].
  void platformSays(HoldState state, {String why = ''}) {
    platform._events.add(HoldEvent(state, reason: HoldReason.send, why: why));
    async.flushMicrotasks();
  }

  void drop(HoldReason reason) {
    unawaited(hold.drop(reason, 'test'));
    async.flushMicrotasks();
  }

  void pass(Duration d) {
    now = now.add(d);
    async.elapse(d);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a want reaches the platform as setHold with no permission step', () {
    _run((async, r) {
      r.want(HoldReason.send, const Duration(minutes: 30));
      expect(r.log, ['setHold(send, 30)']);
      expect(r.wants.keys, [HoldReason.send]);
    });
  });

  test('the platform gets the want with the latest deadline', () {
    _run((async, r) {
      r.want(HoldReason.send, const Duration(minutes: 30));
      r.want(HoldReason.receive, const Duration(minutes: 15));
      r.want(HoldReason.receive, const Duration(minutes: 40));
      expect(r.log, ['setHold(send, 30)', 'setHold(receive, 40)']);
    });
  });

  test('dropping one reason keeps the other', () {
    _run((async, r) {
      r.want(HoldReason.send, const Duration(minutes: 30));
      r.want(HoldReason.receive, const Duration(minutes: 40));
      r.drop(HoldReason.receive);
      expect(r.log, ['setHold(send, 30)', 'setHold(receive, 40)', 'setHold(send, 30)']);
      expect(r.wants.keys, [HoldReason.send]);
      r.drop(HoldReason.send);
      expect(r.log.last, 'setHold(none)');
      expect(r.wants, isEmpty);
    });
  });

  test('a want past its deadline is dropped', () {
    _run((async, r) {
      r.want(HoldReason.send, Duration.zero);
      r.want(HoldReason.receive, const Duration(seconds: -1));
      expect(r.log, isEmpty);
      expect(r.wants, isEmpty);
    });
  });

  // Beyond the plan: a want ends at its deadline; the other stays wanted.
  test('a want ends at its deadline', () {
    _run((async, r) {
      r.want(HoldReason.receive, const Duration(minutes: 15));
      r.want(HoldReason.send, const Duration(minutes: 30));
      r.pass(const Duration(minutes: 15));
      expect(r.wants.keys, [HoldReason.send]);
      r.pass(const Duration(minutes: 15));
      expect(r.log, ['setHold(receive, 15)', 'setHold(send, 30)', 'setHold(none)']);
      expect(r.wants, isEmpty);
    });
  });

  // A refusal reaches Dart before presence sees the app leave the front; only this line logs it.
  test('a hold the platform refused or ended is logged, an end in front is not', () {
    final log = MemoryLogSink();
    AppLog.use(log);
    addTearDown(() => AppLog.use(MemoryLogSink()));
    final from = log.lines.length;
    _run((async, r) {
      r.platformSays(HoldState.refused, why: 'error');
      r.platformSays(HoldState.ended, why: 'limit');
      r.platformSays(HoldState.ended, why: 'front');
    });
    final line = RegExp(r'(hold .* by the platform .*)$');
    expect([for (final l in log.lines.skip(from)) ?line.firstMatch(l)?.group(1)], [
      'hold send refused by the platform (error)',
      'hold send ended by the platform (limit)',
    ]);
  });

  // Beyond the plan: the user's Stop ends the platform's hold; the wants go with it.
  test("the user's Stop drops every want", () {
    _run((async, r) {
      r.want(HoldReason.receive, const Duration(minutes: 15));
      r.want(HoldReason.send, const Duration(minutes: 30));
      r.platform._events.add(const HoldEvent(HoldState.ended, reason: HoldReason.send, why: 'user'));
      async.flushMicrotasks();
      expect(r.wants, isEmpty);
      expect(r.log.last, 'setHold(none)');
    });
  });

  test('keep answers false while no hold is wanted', () {
    _run((async, r) {
      expect(r.hold.keep(_Session(r.log)), isFalse);
      expect(r.hold.holding, isFalse);
    });
  });

  test('keep answers false while the platform has not started the hold or refused it', () {
    _run((async, r) {
      r.want(HoldReason.send, const Duration(minutes: 30));
      expect(r.hold.keep(_Session(r.log)), isFalse, reason: 'not started yet');
      r.platformSays(HoldState.refused, why: 'not allowed');
      expect(r.hold.keep(_Session(r.log)), isFalse, reason: 'refused: the app is not held');
      expect(r.hold.holding, isFalse);
      r.platformSays(HoldState.started);
      expect(r.hold.keep(_Session(r.log)), isTrue);
    });
  });

  test("the kept session's listener goes on until the session closes", () {
    _run((async, r) {
      r.want(HoldReason.send, const Duration(minutes: 30));
      r.platformSays(HoldState.started);
      final session = _Session(r.log);
      final listener = StreamController<ListenerEvent>.broadcast(sync: true);
      final heard = <ListenerEventKind>[];
      r.hold.heldEvents.listen((e) => heard.add(e.kind));
      final other = listener.stream.listen((_) => heard.add(ListenerEventKind.error));
      expect(r.hold.adopt(session, other), isFalse, reason: 'nothing kept yet');
      r.hold.keep(session);
      expect(r.hold.heldSession, same(session));
      expect(r.hold.adopt(_Session(r.log), other), isFalse, reason: 'another session');
      unawaited(other.cancel());
      expect(r.hold.adopt(session, listener.stream.listen((_) {})), isTrue);
      listener.add(const ListenerEvent(kind: ListenerEventKind.received, message: 'x'));
      expect(heard, [ListenerEventKind.received]);
      unawaited(r.hold.closeHeld('return'));
      async.flushMicrotasks();
      expect(listener.hasListener, isFalse);
      expect(r.hold.heldSession, isNull);
      expect(r.log.last, 'setHold(none)');
    });
  });

  group('the held session closes', () {
    test('when the hold ends', () {
      _run((async, r) {
        r.want(HoldReason.send, const Duration(minutes: 30));
        r.platformSays(HoldState.started);
        expect(r.hold.keep(_Session(r.log)), isTrue);
        r.pass(const Duration(minutes: 10));
        expect(r.log, ['setHold(send, 30)']);
        r.drop(HoldReason.send);
        expect(r.log, ['setHold(send, 30)', 'setHold(none)', 'dispose']);
        expect(r.hold.holding, isFalse);
      });
    });

    test('when the platform ends or refuses the hold', () {
      _run((async, r) {
        r.want(HoldReason.send, const Duration(minutes: 30));
        r.platformSays(HoldState.started);
        r.hold.keep(_Session(r.log));
        r.platformSays(HoldState.ended, why: 'cap');
        expect(r.log, ['setHold(send, 30)', 'dispose', 'setHold(none)']);
        expect(r.hold.holding, isFalse);
        expect(r.wants, isEmpty, reason: 'the send want goes with the kept session');
      });
    });

    test('before an unlock, once', () {
      _run((async, r) {
        r.want(HoldReason.send, const Duration(minutes: 30));
        r.platformSays(HoldState.started);
        r.hold.keep(_Session(r.log));
        unawaited(r.hold.closeHeld('unlock'));
        unawaited(r.hold.closeHeld('unlock'));
        async.flushMicrotasks();
        expect(r.log, ['setHold(send, 30)', 'dispose', 'setHold(none)']);
        expect(r.wants, isEmpty, reason: 'the send want goes with the kept session');
      });
    });

    // Beyond the plan: a second lock replaces the kept session and closes the first.
    test('when a second lock replaces it', () {
      _run((async, r) {
        r.want(HoldReason.send, const Duration(minutes: 30));
        r.platformSays(HoldState.started);
        r.hold.keep(_Session(r.log));
        r.hold.keep(_Session(r.log));
        async.flushMicrotasks();
        expect(r.log, ['setHold(send, 30)', 'dispose']);
        expect(r.hold.holding, isTrue);
        expect(r.wants.keys, [HoldReason.send], reason: 'a replaced session keeps the want');
      });
    });
  });
}
