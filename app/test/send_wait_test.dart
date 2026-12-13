// SPDX-License-Identifier: Apache-2.0
// Sends waiting for their answer (send_wait.dart): which sends wait, the `send` hold wanted while
// one waits and dropped by the answer or the 30 minute window, no collect of its own while away
// (the listener takes the answer), the collect run once for callers that come together
// (Cancel), and the session kept past an auto-lock while the hold is wanted.
import 'dart:async';

import 'package:epic_wallet/src/presence/background_hold.dart';
import 'package:epic_wallet/src/presence/presence.dart';
import 'package:epic_wallet/src/presence/presence_platform.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_wait.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/presence_fake.dart';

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

    test('counts only the waiting ones; the wait ends 30 minutes after the latest', () {
      final txs = [
        _tx(age: const Duration(minutes: 10)),
        _tx(key: 's:2', age: const Duration(minutes: 2)),
        _tx(key: 's:3', status: TxStatus.confirmed),
        _tx(key: 's:4', undelivered: true),
      ];
      expect(waitingSends(txs, _now), 2);
      expect(sendWaitEnds(txs, _now), _now.subtract(const Duration(minutes: 2)).add(sendWaitWindow));
      expect(sendWaitEnds(const [], _now), isNull);
    });
  });

  group('the notifier', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    /// Lets the first drain (the wallet open) and the first Home read finish.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
    }

    late FakeWalletSession session;
    late FakePresencePlatform platform;
    late ProviderContainer c;
    late DateTime now;

    Future<void> open(WidgetTester tester, List<TxEntry> txs) async {
      now = _now;
      session = FakeWalletSession(transactions: txs);
      platform = FakePresencePlatform();
      c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          sessionProvider.overrideWith(() => _OpenSession(session)),
          homeProvider.overrideWith(_Home.new),
          presencePlatformProvider.overrideWithValue(platform),
          clockProvider.overrideWithValue(() => now),
          secretStoreProvider.overrideWithValue(MemorySecretStore()),
        ],
      );
      c.listen(presenceProvider, (_, _) {});
      c.listen(sendWaitProvider, (_, _) {});
      c.listen(homeProvider, (_, _) {});
      c.listen(paymentsDrainProvider, (_, _) {});
      await settle(tester);
    }

    Future<void> life(WidgetTester tester, AppLifecycleState s) async {
      unawaited(c.read(presenceProvider.notifier).lifecycle(s));
      await settle(tester);
    }

    Future<void> close(WidgetTester tester) async {
      await settle(tester);
      c.dispose();
      await settle(tester);
    }

    Map<HoldReason, HoldWant> wants() => c.read(backgroundHoldProvider);

    testWidgets('a send just out wants the send hold at once, with the notification title', (tester) async {
      await open(tester, const []);
      expect(c.read(sendWaitProvider).waiting, 0);
      expect(wants(), isEmpty);
      expect(platform.hold, isNull);

      c.read(sendWaitProvider.notifier).sent(_tx());
      await settle(tester);
      expect(c.read(sendWaitProvider).waiting, 1);
      expect(wants().keys, [HoldReason.send]);
      expect(platform.hold?.reason, HoldReason.send);
      expect(platform.hold?.title, 'Finishing a payment');
      expect(platform.hold?.text, 'Waiting for the recipient\'s wallet to answer.');
      expect(platform.hold?.until, _now.subtract(const Duration(seconds: 5)).add(sendWaitWindow));

      // A file send does not wait.
      final asked = platform.calls.length;
      c.read(sendWaitProvider.notifier).sent(_tx(key: 's:2', transport: 'file'));
      await settle(tester);
      expect(platform.calls.length, asked);
      await close(tester);
    });

    testWidgets('the answer drops the hold', (tester) async {
      await open(tester, [_tx()]);
      expect(c.read(sendWaitProvider).waiting, 1, reason: 'counted from Home');
      expect(wants().keys, [HoldReason.send]);

      // The answer came and the payment is finalized and posted.
      session.transactionsValue = [_tx(status: TxStatus.awaitingConfirmation)];
      await c.read(sendWaitProvider.notifier).collect('cancel');
      await settle(tester);
      expect(c.read(sendWaitProvider).waiting, 0);
      expect(wants(), isEmpty);
      expect(platform.hold, isNull);
      expect(platform.calls.last, 'setHold(none)');
      await close(tester);
    });

    testWidgets('the read before a cancel says when the mailbox was not read', (tester) async {
      await open(tester, [_tx()]);
      final n = c.read(sendWaitProvider.notifier);
      expect(await n.collect('cancel'), isTrue);
      session.drainPaymentsError = const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'down');
      expect(await n.collect('cancel'), isFalse);
      await close(tester);
    });

    testWidgets('the 30 minute window drops the hold', (tester) async {
      await open(tester, [_tx()]);
      expect(platform.hold?.reason, HoldReason.send);
      now = _now.add(sendWaitWindow);
      await tester.pump(sendWaitWindow);
      await settle(tester);
      expect(wants(), isEmpty);
      expect(platform.hold, isNull);
      await close(tester);
    });

    testWidgets('away with a send waiting: no collect of its own, the listener takes the answer', (
      tester,
    ) async {
      await open(tester, [_tx()]);
      await life(tester, AppLifecycleState.hidden);
      await life(tester, AppLifecycleState.paused);
      expect(c.read(presenceProvider).presence, isNot(Presence.front));
      final drains = session.drainPaymentCalls;
      await tester.pump(const Duration(minutes: 10));
      await settle(tester);
      expect(session.drainPaymentCalls, drains, reason: 'no drain tick');
      expect(wants().keys, [HoldReason.send]);
      await life(tester, AppLifecycleState.resumed);
      expect(session.drainPaymentCalls, drains, reason: 'no drain on the return either');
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

    testWidgets('the wallet locked in front: the hold goes', (tester) async {
      await open(tester, [_tx()]);
      expect(wants().keys, [HoldReason.send]);
      c.read(sessionProvider.notifier).lock();
      await settle(tester);
      expect(c.read(sendWaitProvider).waiting, 0);
      expect(wants(), isEmpty);
      expect(session.disposeCalls, 1);
      await close(tester);
    });

    /// The platform's hold runs, then the auto-lock in the background hands the session over.
    Future<void> autoLock(WidgetTester tester) async {
      platform.emit(const HoldEvent(HoldState.started, reason: HoldReason.send));
      c.read(sessionProvider.notifier).lock(handOff: c.read(backgroundHoldProvider.notifier).keep);
      await settle(tester);
    }

    /// The return to the front closes the kept session; then the wallet is unlocked again.
    Future<FakeWalletSession> returnAndUnlock(WidgetTester tester, List<TxEntry> txs) async {
      await c.read(backgroundHoldProvider.notifier).closeHeld('return');
      await settle(tester);
      final again = FakeWalletSession(transactions: txs);
      c.read(sessionProvider.notifier).unlocked(again);
      await settle(tester);
      return again;
    }

    testWidgets('a return after the auto-lock drops the send want; the unlock with nothing waiting keeps it off', (tester) async {
      await open(tester, [_tx()]);
      await autoLock(tester);
      expect(wants().keys, [HoldReason.send]);
      await c.read(backgroundHoldProvider.notifier).closeHeld('return');
      await settle(tester);
      expect(wants(), isEmpty, reason: 'the want went with the kept session');
      expect(session.disposeCalls, 1);
      c.read(sessionProvider.notifier).unlocked(FakeWalletSession(transactions: [_tx(status: TxStatus.confirmed)]));
      await settle(tester);
      expect(wants(), isEmpty);
      await close(tester);
    });

    testWidgets('a return after the auto-lock, then the unlock with a send still waiting wants it again', (tester) async {
      await open(tester, [_tx()]);
      await autoLock(tester);
      await returnAndUnlock(tester, [_tx()]);
      expect(wants().keys, [HoldReason.send]);
      expect(c.read(sendWaitProvider).waiting, 1);
      await close(tester);
    });

    testWidgets('another wallet opened with nothing waiting drops the send want of the first', (tester) async {
      await open(tester, [_tx()]);
      expect(wants().keys, [HoldReason.send]);
      c.read(sessionProvider.notifier).unlocked(FakeWalletSession());
      await settle(tester);
      expect(c.read(sendWaitProvider).waiting, 0);
      expect(wants(), isEmpty, reason: 'the first count after the build applies even when it is zero');
      await close(tester);
    });

    testWidgets('a refused hold: the auto-lock keeps nothing', (tester) async {
      await open(tester, [_tx()]);
      platform.emit(const HoldEvent(HoldState.refused, reason: HoldReason.send, why: 'not allowed'));
      c.read(sessionProvider.notifier).lock(handOff: c.read(backgroundHoldProvider.notifier).keep);
      await settle(tester);
      expect(c.read(backgroundHoldProvider.notifier).holding, isFalse);
      expect(session.disposeCalls, 1);
      expect(wants(), isEmpty);
      await close(tester);
    });

    testWidgets('the auto-lock while a send waits keeps the session until the hold ends', (tester) async {
      await open(tester, [_tx()]);
      final hold = c.read(backgroundHoldProvider.notifier);
      await autoLock(tester);
      await settle(tester);
      expect(c.read(sessionProvider), isNull, reason: 'the wallet is locked');
      expect(hold.holding, isTrue);
      expect(session.disposeCalls, 0);
      expect(wants().keys, [HoldReason.send], reason: 'the hold stays to its deadline');

      now = _now.add(sendWaitWindow);
      await tester.pump(sendWaitWindow);
      await settle(tester);
      expect(wants(), isEmpty);
      expect(hold.holding, isFalse);
      expect(session.disposeCalls, 1);
      await close(tester);
    });
  });
}
