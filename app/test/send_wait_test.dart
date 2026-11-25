// SPDX-License-Identifier: Apache-2.0
// Sends waiting for their answer (send_wait.dart): which sends wait, the system told to keep the
// app running while one waits, the background collect while away, the collect on the return to
// the front, and the collect run once for callers that come together (Cancel).
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_wait.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2026, 11, 25, 1, 50);

TxEntry _tx({
  String key = 's:1',
  TxKind kind = TxKind.sent,
  TxStatus status = TxStatus.awaitingRecipient,
  TxSource source = TxSource.wallet,
  String? transport = 'epicbox',
  Duration age = const Duration(seconds: 5),
  bool posting = false,
  bool undelivered = false,
}) => TxEntry(
  key: key,
  kind: kind,
  status: status,
  source: source,
  createdAtUnix: _now.subtract(age).millisecondsSinceEpoch ~/ 1000,
  timeUnix: _now.subtract(age).millisecondsSinceEpoch ~/ 1000,
  confirmed: status == TxStatus.confirmed,
  amountCredited: BigInt.zero,
  amountDebited: BigInt.from(250),
  numInputs: 1,
  numOutputs: 1,
  outputCommits: const [],
  transport: transport,
  cancellable: status == TxStatus.awaitingRecipient,
  repostable: false,
  recoverable: false,
  posting: posting,
  undelivered: undelivered,
);

class _FakePlatform extends SendWaitPlatform {
  final calls = <String>[];
  String? title;

  @override
  Future<void> prepare() async => calls.add('prepare');

  @override
  Future<void> setWaiting(bool waiting, {String? title, String? text, String? channel}) async {
    calls.add('setWaiting($waiting)');
    if (waiting) this.title = title;
  }
}

class _OpenSession extends SessionNotifier {
  _OpenSession(this.session);
  final WalletSession session;
  @override
  WalletSession? build() => session;
}

/// Home from the session's stored rows only: no node, no background sync.
class _Home extends HomeNotifier {
  @override
  Future<HomeData> build() async {
    final s = ref.watch(sessionProvider)!;
    return HomeData(
      summary: FakeWalletSession.emptySummary,
      transactions: await s.transactions(refresh: false),
      session: s,
    );
  }
}

void main() {
  group('which sends wait', () {
    test('an Epicbox send delivered to the relay, not answered, under 30 minutes old', () {
      expect(awaitsAnswer(_tx(), _now), isTrue);
      expect(awaitsAnswer(_tx(age: const Duration(minutes: 29)), _now), isTrue);
      expect(awaitsAnswer(_tx(age: const Duration(minutes: 31)), _now), isFalse);
    });

    test('answered and still posting waits; finalized and posted does not', () {
      expect(awaitsAnswer(_tx(status: TxStatus.awaitingConfirmation, posting: true), _now), isTrue);
      expect(awaitsAnswer(_tx(status: TxStatus.awaitingConfirmation), _now), isFalse);
      expect(awaitsAnswer(_tx(status: TxStatus.confirmed), _now), isFalse);
      expect(awaitsAnswer(_tx(status: TxStatus.cancelled), _now), isFalse);
    });

    test('not delivered, not Epicbox, not a send, or not this wallet: no wait', () {
      expect(awaitsAnswer(_tx(undelivered: true), _now), isFalse);
      expect(awaitsAnswer(_tx(transport: 'file'), _now), isFalse);
      expect(awaitsAnswer(_tx(transport: 'tor'), _now), isFalse);
      expect(awaitsAnswer(_tx(kind: TxKind.received), _now), isFalse);
      expect(awaitsAnswer(_tx(source: TxSource.imported), _now), isFalse);
    });

    test('before Cancel the mailbox is read for a waiting send of any age', () {
      expect(answerMayWait(_tx(age: const Duration(days: 3))), isTrue);
      expect(answerMayWait(_tx(status: TxStatus.awaitingConfirmation, posting: true)), isFalse);
      expect(answerMayWait(_tx(undelivered: true)), isFalse);
      expect(answerMayWait(_tx(transport: 'http')), isFalse);
    });

    test('counts only the waiting ones', () {
      expect(
        waitingSends([_tx(), _tx(key: 's:2', status: TxStatus.confirmed), _tx(key: 's:3', undelivered: true)], _now),
        1,
      );
    });

    test('kept alive only while one waits and the app is away', () {
      expect(const SendWait(waiting: 1, away: true).keepsAlive, isTrue);
      expect(const SendWait(waiting: 1).keepsAlive, isFalse);
      expect(const SendWait(away: true).keepsAlive, isFalse);
    });
  });

  group('the notifier', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    void life(AppLifecycleState s) => TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(s);

    void away() {
      life(AppLifecycleState.inactive);
      life(AppLifecycleState.hidden);
      life(AppLifecycleState.paused);
    }

    void back() {
      final now = TestWidgetsFlutterBinding.instance.lifecycleState;
      if (now == AppLifecycleState.resumed) return;
      if (now == AppLifecycleState.paused) life(AppLifecycleState.hidden);
      life(AppLifecycleState.inactive);
      life(AppLifecycleState.resumed);
    }

    /// Lets the first drain (the wallet open) and the first Home read finish.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
    }

    late FakeWalletSession session;
    late _FakePlatform platform;
    late ProviderContainer c;

    Future<void> open(WidgetTester tester, List<TxEntry> txs) async {
      back();
      session = FakeWalletSession(transactions: txs);
      platform = _FakePlatform();
      c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          sessionProvider.overrideWith(() => _OpenSession(session)),
          homeProvider.overrideWith(_Home.new),
          sendWaitPlatformProvider.overrideWithValue(platform),
          clockProvider.overrideWithValue(() => _now),
          secretStoreProvider.overrideWithValue(MemorySecretStore()),
        ],
      );
      c.listen(sendWaitProvider, (_, _) {});
      c.listen(homeProvider, (_, _) {});
      c.listen(paymentsDrainProvider, (_, _) {});
      await settle(tester);
    }

    Future<void> close(WidgetTester tester) async {
      await settle(tester);
      c.dispose();
      await settle(tester);
    }

    testWidgets('a send just out: counted at once, the system told once, with the notification title', (tester) async {
      await open(tester, const []);
      expect(c.read(sendWaitProvider).waiting, 0);
      expect(platform.calls, isEmpty);

      c.read(sendWaitProvider.notifier).sent(_tx());
      expect(c.read(sendWaitProvider).waiting, 1);
      expect(platform.calls, ['prepare', 'setWaiting(true)']);
      expect(platform.title, 'Waiting for payment answer');

      // A file send does not wait.
      c.read(sendWaitProvider.notifier).sent(_tx(key: 's:2', transport: 'file'));
      expect(platform.calls, ['prepare', 'setWaiting(true)']);
      await close(tester);
      expect(platform.calls.last, 'setWaiting(false)');
    });

    testWidgets('away: collects every tick until the payment is finalized, then lets go', (tester) async {
      await open(tester, [_tx()]);
      expect(c.read(sendWaitProvider).waiting, 1, reason: 'counted from Home');
      expect(platform.calls, ['prepare', 'setWaiting(true)']);

      away();
      expect(c.read(sendWaitProvider).keepsAlive, isTrue);
      final drains = session.drainPaymentCalls;
      await tester.pump(sendWaitTick);
      await settle(tester);
      expect(session.drainPaymentCalls, drains + 1, reason: 'the listener is down: the tick drains');
      expect(c.read(sendWaitProvider).waiting, 1);

      // The answer came and the payment is finalized and posted.
      session.transactionsValue = [_tx(status: TxStatus.awaitingConfirmation)];
      await tester.pump(sendWaitTick);
      await settle(tester);
      expect(c.read(sendWaitProvider).waiting, 0);
      expect(c.read(sendWaitProvider).keepsAlive, isFalse);
      expect(platform.calls.last, 'setWaiting(false)');

      // No more ticks.
      final after = session.drainPaymentCalls;
      await tester.pump(sendWaitTick * 3);
      expect(session.drainPaymentCalls, after);
      await close(tester);
    });

    testWidgets('back to the front with a send waiting: the mailbox is read at once', (tester) async {
      await open(tester, [_tx()]);
      away();
      final drains = session.drainPaymentCalls;
      back();
      await settle(tester);
      expect(c.read(sendWaitProvider).away, isFalse);
      expect(session.drainPaymentCalls, drains + 1);
      // In front, no background ticks.
      await tester.pump(sendWaitTick * 2);
      expect(session.drainPaymentCalls, drains + 1);
      await close(tester);
    });

    testWidgets('back to the front with nothing waiting: no read', (tester) async {
      await open(tester, const []);
      away();
      final drains = session.drainPaymentCalls;
      back();
      await settle(tester);
      expect(session.drainPaymentCalls, drains);
      await close(tester);
    });

    testWidgets('callers that come together share one read, and each waits for it', (tester) async {
      await open(tester, [_tx()]);
      final drains = session.drainPaymentCalls;
      final n = c.read(sendWaitProvider.notifier);
      var done = 0;
      n.collect('cancel').then((_) => done++);
      n.collect('open').then((_) => done++);
      await settle(tester);
      expect(done, 2);
      expect(session.drainPaymentCalls, drains + 1);
      await close(tester);
    });

    testWidgets('the wallet locked: the system is told nothing waits', (tester) async {
      await open(tester, [_tx()]);
      expect(platform.calls.last, 'setWaiting(true)');
      c.read(sessionProvider.notifier).lock();
      await settle(tester);
      expect(platform.calls.last, 'setWaiting(false)');
      expect(c.read(sendWaitProvider).waiting, 0);
      await close(tester);
    });
  });

  group('the auto-lock while a send waits', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    void life(AppLifecycleState s) => TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(s);

    void away() {
      life(AppLifecycleState.inactive);
      life(AppLifecycleState.hidden);
      life(AppLifecycleState.paused);
    }

    void back() {
      final now = TestWidgetsFlutterBinding.instance.lifecycleState;
      if (now == AppLifecycleState.resumed) return;
      if (now == AppLifecycleState.paused) life(AppLifecycleState.hidden);
      life(AppLifecycleState.inactive);
      life(AppLifecycleState.resumed);
    }

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
    }

    late FakeWalletSession session;
    late _FakePlatform platform;
    late ProviderContainer c;

    Future<void> open(WidgetTester tester, List<TxEntry> txs) async {
      back();
      session = FakeWalletSession(transactions: txs);
      platform = _FakePlatform();
      c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          sessionProvider.overrideWith(() => _OpenSession(session)),
          homeProvider.overrideWith(_Home.new),
          sendWaitPlatformProvider.overrideWithValue(platform),
          clockProvider.overrideWithValue(() => _now),
          secretStoreProvider.overrideWithValue(MemorySecretStore()),
        ],
      );
      c.listen(sendWaitProvider, (_, _) {});
      c.listen(homeProvider, (_, _) {});
      c.listen(paymentsDrainProvider, (_, _) {});
      await settle(tester);
    }

    /// The lock app.dart runs when the auto-lock time passes in the background.
    void lockAway() => c.read(sessionProvider.notifier).lock(handOff: c.read(sendWaitProvider.notifier).hold);

    Future<void> close(WidgetTester tester) async {
      await settle(tester);
      c.dispose();
      await settle(tester);
    }

    testWidgets('locks on time; the session goes on collecting until the payment is finalized', (tester) async {
      await open(tester, [_tx()]);
      away();
      lockAway();
      await settle(tester);
      expect(c.read(sessionProvider), isNull, reason: 'the wallet is locked');
      expect(c.read(sendWaitProvider.notifier).holding, isTrue);
      expect(session.disposeCalls, 0);
      expect(platform.calls.last, 'setWaiting(true)', reason: 'the system keeps the app running');

      final drains = session.drainPaymentCalls;
      await tester.pump(sendWaitTick);
      await settle(tester);
      expect(session.drainPaymentCalls, drains + 1, reason: 'collects while locked');
      expect(session.disposeCalls, 0);

      session.transactionsValue = [_tx(status: TxStatus.awaitingConfirmation)];
      await tester.pump(sendWaitTick);
      await settle(tester);
      expect(session.disposeCalls, 1, reason: 'finalized and posted: closed');
      expect(c.read(sendWaitProvider.notifier).holding, isFalse);
      expect(platform.calls.last, 'setWaiting(false)');

      final after = session.drainPaymentCalls;
      await tester.pump(sendWaitTick * 3);
      expect(session.drainPaymentCalls, after);
      await close(tester);
    });

    testWidgets('in front, or with nothing waiting, the lock closes the session at once', (tester) async {
      await open(tester, [_tx()]);
      lockAway();
      await settle(tester);
      expect(session.disposeCalls, 1);
      expect(c.read(sendWaitProvider.notifier).holding, isFalse);
      await close(tester);

      await open(tester, const []);
      away();
      lockAway();
      await settle(tester);
      expect(session.disposeCalls, 1);
      await close(tester);
    });

    testWidgets('the return to the front closes the held session', (tester) async {
      await open(tester, [_tx()]);
      away();
      lockAway();
      await settle(tester);
      expect(c.read(sendWaitProvider.notifier).holding, isTrue);
      expect(session.disposeCalls, 0);
      back();
      await settle(tester);
      expect(session.disposeCalls, 1);
      expect(c.read(sendWaitProvider.notifier).holding, isFalse);
      expect(platform.calls.last, 'setWaiting(false)');
      await close(tester);
    });

    testWidgets('an unlock waits until the held session is closed', (tester) async {
      await open(tester, [_tx()]);
      away();
      lockAway();
      await settle(tester);
      expect(c.read(sendWaitProvider.notifier).holding, isTrue);
      expect(session.disposeCalls, 0);
      var released = false;
      c.read(sendWaitProvider.notifier).release('open').then((_) => released = true);
      await settle(tester);
      expect(released, isTrue);
      expect(session.disposeCalls, 1);
      // Nothing more to close.
      await c.read(sendWaitProvider.notifier).release('open');
      expect(session.disposeCalls, 1);
      await close(tester);
    });

    testWidgets('closed at the time limit', (tester) async {
      await open(tester, [_tx()]);
      away();
      lockAway();
      await settle(tester);
      expect(c.read(sendWaitProvider.notifier).holding, isTrue);
      expect(session.disposeCalls, 0);
      // The send stays waiting: the clock of the test does not move.
      await tester.pump(sendWaitWindow);
      await settle(tester);
      expect(session.disposeCalls, 1);
      await close(tester);
    });
  });
}
