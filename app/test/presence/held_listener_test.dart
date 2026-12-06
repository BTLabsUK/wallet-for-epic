// SPDX-License-Identifier: Apache-2.0
// The listener's events reach the holds through the app's own wiring: the open wallet's
// listener ends the receive watch, and after the auto-lock in the background the session kept
// for a hold goes on listening, so a payment ends the receive watch and the last waiting send
// answered ends the send want.
import 'dart:async';

import 'package:epic_wallet/src/presence/background_hold.dart';
import 'package:epic_wallet/src/presence/presence_platform.dart';
import 'package:epic_wallet/src/presence/receive_watch.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store_api.dart' show MemorySecretStore;
import 'package:epic_wallet/src/send_wait.dart';
import 'package:epic_wallet/src/settings.dart' show clockProvider;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/presence_fake.dart';

const _words = HoldWords(title: 't', text: 'x', stop: 's', channel: 'c');
final _now = DateTime.utc(2026, 12, 4, 12);

TxEntry _send({TxStatus status = TxStatus.awaitingRecipient}) => TxEntry(
  key: 's:1',
  kind: TxKind.sent,
  status: status,
  source: TxSource.wallet,
  createdAtUnix: _now.subtract(const Duration(minutes: 1)).millisecondsSinceEpoch ~/ 1000,
  timeUnix: _now.subtract(const Duration(minutes: 1)).millisecondsSinceEpoch ~/ 1000,
  confirmed: false,
  amountCredited: BigInt.zero,
  amountDebited: BigInt.from(250),
  numInputs: 1,
  numOutputs: 1,
  outputCommits: const [],
  transport: 'epicbox',
  cancellable: status == TxStatus.awaitingRecipient,
  repostable: false,
  recoverable: false,
);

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

class _Run {
  _Run(this.async, {List<TxEntry> txs = const []}) {
    session = FakeWalletSession(transactions: [...txs]);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        presencePlatformProvider.overrideWithValue(platform),
        homeProvider.overrideWith(_Home.new),
        clockProvider.overrideWithValue(() => _now),
        // Opening a wallet reads the stored Post payments choice.
        secretStoreProvider.overrideWithValue(MemorySecretStore()),
      ],
    );
    unawaited(container.read(sessionProvider.notifier).open(session));
    settle();
    container
      ..listen(listenerProvider, (_, _) {})
      ..listen(sendWaitProvider, (_, _) {})
      ..listen(homeProvider, (_, _) {})
      ..listen(receiveWatchProvider, (_, _) {})
      ..listen(backgroundHoldProvider, (_, _) {});
    settle();
  }

  final FakeAsync async;
  final platform = FakePresencePlatform();
  late final FakeWalletSession session;
  late final ProviderContainer container;

  BackgroundHoldNotifier get hold => container.read(backgroundHoldProvider.notifier);
  Map<HoldReason, HoldWant> get wants => container.read(backgroundHoldProvider);

  /// Riverpod rebuilds on a zero timer; the fake session's stream is asynchronous.
  void settle() {
    for (var i = 0; i < 5; i++) {
      async.elapse(const Duration(milliseconds: 10));
    }
  }

  void heard(ListenerEventKind kind) {
    session.listenerEvents.add(ListenerEvent(kind: kind, message: 'x'));
    settle();
  }

  /// The platform's hold runs, then the auto-lock in the background hands the session over.
  void autoLock() {
    platform.emit(const HoldEvent(HoldState.started, reason: HoldReason.send));
    container.read(sessionProvider.notifier).lock(handOff: hold.keep);
    settle();
  }
}

void _run(void Function(_Run r) body, {List<TxEntry> txs = const []}) {
  fakeAsync((async) {
    final r = _Run(async, txs: txs);
    body(r);
    r.container.dispose();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test("a payment heard by the open wallet's listener ends the receive watch", () {
    _run((r) {
      r.container.read(receiveWatchProvider.notifier).start(_words);
      r.settle();
      expect(r.wants.keys, [HoldReason.receive]);
      r.heard(ListenerEventKind.received);
      expect(r.container.read(receiveWatchProvider), isNull);
      expect(r.wants, isEmpty);
    });
  });

  test('after the auto-lock, a payment heard by the kept session ends the receive watch', () {
    _run((r) {
      r.container.read(receiveWatchProvider.notifier).start(_words);
      r.settle();
      r.autoLock();
      expect(r.container.read(sessionProvider), isNull);
      expect(r.hold.holding, isTrue);
      expect(r.session.disposeCalls, 0);
      r.heard(ListenerEventKind.received);
      expect(r.container.read(receiveWatchProvider), isNull);
      expect(r.wants, isEmpty);
      expect(r.hold.holding, isFalse, reason: 'no hold left, so the kept session closes');
      expect(r.session.disposeCalls, 1);
    });
  });

  test('after the auto-lock, the last waiting send answered ends the send want', () {
    _run(txs: [_send()], (r) {
      expect(r.wants.keys, [HoldReason.send]);
      r.autoLock();
      expect(r.hold.holding, isTrue);
      r.heard(ListenerEventKind.connected);
      expect(r.wants.keys, [HoldReason.send], reason: 'not an answer');
      r.session.transactionsValue = [_send(status: TxStatus.awaitingConfirmation)];
      r.heard(ListenerEventKind.finalized);
      expect(r.wants, isEmpty);
      expect(r.session.disposeCalls, 1);
    });
  });

  test('after the auto-lock, an answer while another send still waits keeps the send want', () {
    _run(txs: [_send()], (r) {
      r.autoLock();
      r.heard(ListenerEventKind.finalized);
      expect(r.wants.keys, [HoldReason.send]);
      expect(r.hold.holding, isTrue);
      expect(r.session.disposeCalls, 0);
    });
  });
}
