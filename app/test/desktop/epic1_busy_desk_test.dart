// SPDX-License-Identifier: Apache-2.0
// Payments by epic1 link and In Person count as under way like a send: a lock, a node move and
// closing the app wait for them, none starts during a move, and one that ends in an error after
// the wallet stored it names the stored payment.

import 'dart:async';
import 'dart:io';

import 'package:epic_wallet/src/builtin_node.dart';
import 'package:epic_wallet/src/advanced.dart' show NetworkMode;
import 'package:epic_wallet/src/desktop/data/guarded_epic1.dart' show asOneCall;
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/models.dart' show DeskError;
import 'package:epic_wallet/src/desktop/data/state.dart' show deskApiProvider, deskSendingProvider;
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/errors.dart' show leftWaiting;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart';
import 'package:epic_wallet/src/network_gate.dart' show NetBlocked;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/server_list_file.dart' show useServerValues;
import 'package:epic_wallet/src/settings_file/host_settings.dart' show hostSettings;
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart' as core;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _password = 'test-pass-1234';
const _remote = 'https://node.example';
const _other = 'https://other.example';
const _link = 'epic:epic1qtestlink0000000000000000000000000000?amount=150000000';
final _amount = BigInt.from(150000000);
final _conf = BigInt.from(10);

/// Every call that makes, answers or finishes a payment waits at [gate], then fails with
/// [error] when one is set.
class _Epic1 extends FakeEpic1 {
  Completer<void>? gate;
  Object? error;
  final List<String> started = [];

  /// What a post got from each route.
  List<InPersonRoutePost> routes = const [];

  /// The payment a finalize returns was not posted.
  bool notPosted = false;

  Future<T> _held<T>(String name, Future<T> Function() call) async {
    started.add(name);
    await gate?.future;
    final e = error;
    if (e != null) throw e;
    return call();
  }

  @override
  Future<Epic1Payment> payLink({required String link, BigInt? amount, required BigInt minimumConfirmations, String? message, core.SendOptions? options}) =>
      _held('payLink', () => super.payLink(link: link, amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options));

  @override
  Future<InPersonCodeMade> inPersonRequest({required BigInt amount, String? message, int? ttlBlocks}) =>
      _held('inPersonRequest', () => super.inPersonRequest(amount: amount, message: message, ttlBlocks: ttlBlocks));

  @override
  Future<InPersonCodeMade> inPersonSend({required BigInt amount, required BigInt minimumConfirmations, String? message, core.SendOptions? options}) =>
      _held('inPersonSend', () => super.inPersonSend(amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options));

  @override
  Future<InPersonAnswerMade> inPersonReceive(List<int> code, {String? message}) => _held('inPersonReceive', () => super.inPersonReceive(code, message: message));

  @override
  Future<InPersonAnswerMade> inPersonPay(List<int> code, {required BigInt amount, required BigInt minimumConfirmations, String? message, core.SendOptions? options}) =>
      _held('inPersonPay', () => super.inPersonPay(code, amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options));

  @override
  Future<InPersonPosted> inPersonPost({required String slateId}) => _held('inPersonPost', () async => InPersonPosted(checkCode: '1234', routes: routes));

  @override
  Future<TxEntry> inPersonFinalize({required String slateId, required int answer}) =>
      _held('inPersonFinalize', () async => core.fakeTx(id: 1, slateId: slateId, kind: TxKind.sent, repostable: notPosted));

  @override
  Future<InPersonStatus> inPersonAnswers(String slateId) =>
      _held('inPersonAnswers', () async => throw const WalletError(kind: WalletErrorKind.codeExpired, message: 'no such code'));
}

/// The first opening gives [first]; a reopen (a node move) gives [next] when set.
class _Opens extends core.FakeWalletService {
  _Opens(core.FakeWalletSession first) : super(password: _password, session: first);

  core.FakeWalletSession? next;
  Completer<void>? openGate;
  final List<String> nodeUrls = [];

  @override
  Future<core.NodeTip> nodeAnswer(core.WalletConfig config) async => core.NodeTip(height: BigInt.from(2500000), nodeVersion: '3.6.0');

  @override
  Future<core.WalletSession> open({required core.WalletConfig config, required String password}) async {
    final again = nodeUrls.isNotEmpty;
    nodeUrls.add(config.nodeUrl);
    if (again) await openGate?.future;
    final opened = await super.open(config: config, password: password);
    return again ? next ?? opened : opened;
  }
}

TxEntry _sent({required int id, BigInt? amount}) =>
    core.fakeTx(id: id, key: 'k$id', kind: TxKind.sent, status: TxStatus.awaitingRecipient, amountDebited: amount ?? _amount);

void main() {
  late Directory dir;
  late core.FakeWalletSession session;
  late _Epic1 e1;
  late _Opens service;
  late LepicDeskWallet w;

  LepicDeskWallet wallet({Duration closeWait = const Duration(seconds: 30)}) => LepicDeskWallet(
    service: service,
    walletDir: (chain) async => WalletRegistry.firstWalletDir(dir.path, chain),
    secrets: MemorySecretStore(),
    filesDir: () async => dir,
    nodePoll: const Duration(hours: 1),
    closeWait: closeWait,
  );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('desk-epic1-busy-test-');
    hostSettings = hostSettings.withValues(useServerValues(hostSettings, node: _remote));
    e1 = _Epic1();
    session = core.FakeWalletSession()..epic1Fake = e1;
    service = _Opens(session)..existingWallets.add('${dir.path}/wallets/mainnet');
    w = wallet();
    expect(await w.unlock(_password), isTrue);
  });

  tearDown(() async {
    await w.dispose();
    await stopAllBuiltInNodes();
    await dir.delete(recursive: true);
  });

  Future<Epic1Payment> payLink([Epic1Wallet? wallet]) => (wallet ?? w.epic1!).payLink(link: _link, amount: _amount, minimumConfirmations: _conf);
  Future<InPersonAnswerMade> payCode() => w.epic1!.inPersonPay(const [0, 1], amount: _amount, minimumConfirmations: _conf);

  /// Every call that stores a payment.
  final payments = <Future<Object?> Function()>[payLink, payCode, () => w.epic1!.inPersonSend(amount: _amount, minimumConfirmations: _conf)];

  test('locking waits for a payment to a link', () async {
    final gate = e1.gate = Completer<void>();
    final disposed = session.disposeCalls;
    final pay = payLink();
    await pumpEventQueue();
    expect(e1.started, ['payLink']);
    expect(w.busy, isTrue);
    final lock = w.lock();
    await pumpEventQueue();
    expect(session.disposeCalls, disposed, reason: 'the wallet closed under the payment');
    gate.complete();
    expect((await pay).txId, isNotNull);
    await lock;
    expect(session.disposeCalls, disposed + 1);
    expect(w.busy, isFalse);
  });

  test('a node move waits for a payment to a link', () async {
    final gate = e1.gate = Completer<void>();
    final disposed = session.disposeCalls;
    final pay = payLink();
    await pumpEventQueue();
    final move = w.useNodeForSession(_other);
    await pumpEventQueue();
    expect(session.disposeCalls, disposed, reason: 'the wallet reopened under the payment');
    expect(service.nodeUrls, [_remote]);
    gate.complete();
    await pay;
    await move;
  });

  test('locking and a node move wait for an In Person payment', () async {
    final gate = e1.gate = Completer<void>();
    final disposed = session.disposeCalls;
    final pay = payCode();
    await pumpEventQueue();
    expect(e1.started, ['inPersonPay']);
    expect(w.busy, isTrue);
    final move = w.useNodeForSession(_other);
    final lock = w.lock();
    await pumpEventQueue();
    expect(session.disposeCalls, disposed, reason: 'the wallet closed under the payment');
    gate.complete();
    expect((await pay).slateId, isNotEmpty);
    await Future.wait([move, lock]);
  });

  final calls = <String, Future<Object?> Function(Epic1Wallet)>{
    'inPersonRequest': (e) => e.inPersonRequest(amount: _amount),
    'inPersonSend': (e) => e.inPersonSend(amount: _amount, minimumConfirmations: _conf),
    'inPersonReceive': (e) => e.inPersonReceive(const [1, 1]),
    'inPersonPost': (e) => e.inPersonPost(slateId: 's'),
    'inPersonFinalize': (e) => e.inPersonFinalize(slateId: 's', answer: 1),
  };
  for (final MapEntry(key: name, value: call) in calls.entries) {
    test('$name counts as under way', () async {
      final gate = e1.gate = Completer<void>();
      final run = call(w.epic1!);
      await pumpEventQueue();
      expect(e1.started, [name]);
      expect(w.busy, isTrue);
      gate.complete();
      await run;
      expect(w.busy, isFalse);
    });
  }

  test('looking for an answer holds nothing up', () async {
    final gate = e1.gate = Completer<void>();
    final look = expectLater(w.epic1!.inPersonAnswers('s'), throwsA(isA<WalletError>()));
    await pumpEventQueue();
    expect(e1.started, ['inPersonAnswers']);
    expect(w.busy, isFalse);
    gate.complete();
    await look;
  });

  test('a payment pressed during a node move starts after it, on the reopened wallet', () async {
    final after = _Epic1();
    service.next = core.FakeWalletSession()..epic1Fake = after;
    final open = service.openGate = Completer<void>();
    final wallet = w.epic1!;
    final move = w.useNodeForSession(_other);
    await pumpEventQueue();
    final pay = payLink(wallet);
    await pumpEventQueue();
    expect(e1.started, isEmpty, reason: 'it ran on the wallet being closed');
    expect(after.started, isEmpty);
    open.complete();
    await move;
    await pay;
    expect(e1.started, isEmpty);
    expect(after.started, ['payLink']);
  });

  test('a screen left open pays nothing once the wallet is locked', () async {
    final wallet = w.epic1!;
    await w.lock();
    await expectLater(payLink(wallet), throwsA(isA<DeskError>()));
    expect(e1.started, isEmpty);
  });

  test('an error after the payment was stored names that payment', () async {
    for (final pay in payments) {
      session.transactionsValue = [_sent(id: 5)];
      e1.error = const WalletError(kind: WalletErrorKind.cancelled, message: 'epic1_pay was cancelled');
      final gate = e1.gate = Completer<void>();
      final failed = expectLater(
        pay(),
        throwsA(isA<WalletError>().having((e) => e.waitingTxId, 'waitingTxId', 77).having((e) => e.kind, 'kind', WalletErrorKind.cancelled)),
      );
      await pumpEventQueue();
      session.transactionsValue = [_sent(id: 5), _sent(id: 77)];
      gate.complete();
      await failed;
    }
  });

  for (final (rows, what) in [([77], "only one of them stored: it may be the other's"), ([77, 78], 'both stored')]) {
    test('two payments of one amount at once that fail, $what: neither names a payment', () async {
      session.transactionsValue = [_sent(id: 5)];
      e1.error = const WalletError(kind: WalletErrorKind.io, message: 'disk full');
      final gate = e1.gate = Completer<void>();
      final failed = [
        for (final pay in <Future<Object?> Function()>[payLink, payCode])
          expectLater(pay(), throwsA(isA<WalletError>().having((e) => e.txId, 'txId', isNull).having(leftWaiting, 'leftWaiting', isTrue))),
      ];
      await pumpEventQueue();
      session.transactionsValue = [_sent(id: 5), for (final id in rows) _sent(id: id)];
      gate.complete();
      await Future.wait(failed);
    });
  }

  test('an error after which the payments cannot be read says the payment may be stored', () async {
    session = _Unreadable()..epic1Fake = e1;
    service.next = session;
    await w.useNodeForSession(_other);
    for (final pay in payments) {
      (session as _Unreadable).broken = false;
      e1.error = const WalletError(kind: WalletErrorKind.io, message: 'disk full');
      final gate = e1.gate = Completer<void>();
      final failed = expectLater(
        pay(),
        throwsA(isA<WalletError>().having(leftWaiting, 'leftWaiting', isTrue).having((e) => e.message, 'message', 'disk full')),
      );
      await pumpEventQueue();
      (session as _Unreadable).broken = true;
      gate.complete();
      await failed;
    }
  });

  test('a payment the relay holds as cancelled is still open here: it counts as left behind', () async {
    session.transactionsValue = [_sent(id: 5)];
    e1.error = const WalletError(kind: WalletErrorKind.cancelledOnRelay, message: 'cancelled');
    for (final (rows, id) in [([5, 77], 77), ([5, 78, 79], null)]) {
      final gate = e1.gate = Completer<void>();
      session.transactionsValue = [_sent(id: 5)];
      final failed = expectLater(payLink(), throwsA(isA<WalletError>().having(leftWaiting, 'leftWaiting', isTrue).having((e) => e.txId, 'txId', id)));
      await pumpEventQueue();
      session.transactionsValue = [for (final id in rows) _sent(id: id)];
      gate.complete();
      await failed;
    }
    e1.error = const WalletError(kind: WalletErrorKind.cancelledOnRelay, message: 'cancelled', txId: 80);
    e1.gate = null;
    await expectLater(payLink(), throwsA(isA<WalletError>().having(leftWaiting, 'leftWaiting', isTrue).having((e) => e.txId, 'txId', 80)));
  });

  test('a payment that ends in an error of an unknown kind may be stored', () async {
    e1.error = StateError('the bridge is gone');
    for (final pay in payments) {
      await expectLater(
        pay(),
        throwsA(isA<Object>().having(leftWaiting, 'leftWaiting', isTrue).having((e) => deskPaymentErrorText(e, englishStrings), 'text', englishStrings.deskSendNotConfirmed)),
      );
    }
  });

  test('a payment the network mode refused went nowhere', () async {
    e1.error = const NetBlocked(NetworkMode.torOnly, 'payLink');
    await expectLater(payLink(), throwsA(isA<NetBlocked>().having(leftWaiting, 'leftWaiting', isFalse)));
  });

  for (final kind in [WalletErrorKind.cancelled, WalletErrorKind.io]) {
    for (final call in ['payLink', 'inPersonPay', 'inPersonSend']) {
      test('$call whose wallet closed under it (${kind.name}) may be stored', () async {
        await w.dispose();
        w = wallet(closeWait: const Duration(milliseconds: 10));
        expect(await w.unlock(_password), isTrue);
        e1.error = WalletError(kind: kind, message: 'closed');
        final gate = e1.gate = Completer<void>();
        final failed = expectLater(
          call == 'payLink' ? payLink() : (call == 'inPersonPay' ? payCode() : calls[call]!(w.epic1!)),
          throwsA(
            isA<Object>()
                .having(leftWaiting, 'leftWaiting', isTrue)
                .having(
                  (e) => deskPaymentErrorText(e, englishStrings),
                  'text',
                  kind == WalletErrorKind.cancelled ? englishStrings.deskErrInterruptedLock : endsWith(englishStrings.deskSendNotConfirmed),
                ),
          ),
        );
        await pumpEventQueue();
        // Closing the app waits only so long, then closes the wallet.
        await w.dispose();
        gate.complete();
        await failed;
      });
    }
  }

  test('a call that pays nothing keeps its error', () async {
    e1.error = StateError('the bridge is gone');
    await expectLater(calls['inPersonReceive']!(w.epic1!), throwsStateError);
    e1.error = null;
    final closed = w.epic1!;
    await w.lock();
    await expectLater(calls['inPersonSend']!(closed), throwsA(isA<Object>().having(leftWaiting, 'leftWaiting', isFalse)));
  });

  test('an error with nothing stored for it stays as it was', () async {
    session.transactionsValue = [_sent(id: 5)];
    final error = e1.error = const NoSharedMailbox(['mailbox.example.invalid']);
    final gate = e1.gate = Completer<void>();
    final failed = expectLater(payLink(), throwsA(same(error)));
    await pumpEventQueue();
    // Another payment, of another amount, that came in between.
    session.transactionsValue = [_sent(id: 5), _sent(id: 78, amount: BigInt.one)];
    gate.complete();
    await failed;
  });

  test('closing the app counts every call that moves money', () async {
    final container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(w)]);
    addTearDown(container.dispose);
    for (final pay in <Future<Object?> Function()>[
      payLink,
      payCode,
      for (final name in ['inPersonSend', 'inPersonPost', 'inPersonFinalize']) () => calls[name]!(w.epic1!),
    ]) {
      final gate = e1.gate = Completer<void>();
      expect(container.read(deskSendingProvider), 0);
      final run = pay();
      await pumpEventQueue();
      expect(container.read(deskSendingProvider), 1);
      gate.complete();
      await run;
      expect(container.read(deskSendingProvider), 0);
    }
  });

  test('an answer that reached nobody and a payment not posted count as failed', () async {
    Future<int> failuresOf(Future<Object?> Function(Epic1Wallet) call) async {
      final before = w.payingOut.failures;
      await call(w.epic1!);
      return w.payingOut.failures - before;
    }

    InPersonRoutePost route(InPersonRouteOutcome outcome, {bool direct = false}) =>
        InPersonRoutePost(route: InPersonRoute(method: direct ? 'http' : 'epicbox', value: 'host.example.invalid'), outcome: outcome);
    expect(await failuresOf(calls['inPersonPost']!), 0);
    e1.routes = [route(InPersonRouteOutcome.failed)];
    expect(await failuresOf(calls['inPersonPost']!), 1);
    e1.routes = [route(InPersonRouteOutcome.accepted), route(InPersonRouteOutcome.refused, direct: true)];
    expect(await failuresOf(calls['inPersonPost']!), 1, reason: 'the shop refused it');
    expect(await failuresOf(calls['inPersonFinalize']!), 0);
    e1.notPosted = true;
    expect(await failuresOf(calls['inPersonFinalize']!), 1);
  });

  test('a payment and the post of its answer count once; the post tried again counts too', () async {
    late Epic1Wallet inner;
    final gate = e1.gate = Completer<void>();
    final paid = asOneCall(w.epic1!, pays: true, (wallet) async {
      inner = wallet;
      await wallet.inPersonPay(const [0, 1], amount: _amount, minimumConfirmations: _conf);
      await wallet.inPersonPost(slateId: 's');
    });
    await pumpEventQueue();
    expect(w.payingOut.running, 1);
    gate.complete();
    await paid;
    expect(w.payingOut.running, 0);

    final again = e1.gate = Completer<void>();
    final retry = inner.inPersonPost(slateId: 's');
    await pumpEventQueue();
    expect(w.payingOut.running, 1);
    expect(w.busy, isTrue);
    again.complete();
    await retry;
    expect(w.payingOut.running, 0);
  });

  for (final lock in [false, true]) {
    test('a payment cancelled and sent anew in one call: ${lock ? 'a lock' : 'a node move'} asked meanwhile waits for both', () async {
      session.transactionsValue = [_sent(id: 5)];
      final counted = <int>[];
      w.payingOut.addListener(() => counted.add(w.payingOut.running));
      late Future<Object?> asked;
      final made = await asOneCall(w.epic1!, pays: true, (wallet) async {
        asked = lock ? w.lock() : w.useNodeForSession(_other);
        await pumpEventQueue();
        await w.cancelTx(5);
        await pumpEventQueue();
        expect(service.nodeUrls, hasLength(1));
        return wallet.inPersonSend(amount: _amount, minimumConfirmations: _conf);
      }).timeout(const Duration(seconds: 5));
      expect(made.slateId, isNotEmpty);
      expect(session.cancelledTxIds, [5]);
      expect(counted.sublist(0, counted.length - 1), everyElement(greaterThan(0)));
      await asked;
      expect(service.nodeUrls, hasLength(lock ? 1 : 2));
      // Later calls ask again: the call is over.
      if (lock) await expectLater(w.cancelTx(5), throwsA(isA<DeskError>()));
    });
  }

  test('a receipt counts while its answer is posted', () async {
    e1.gate = Completer<void>();
    final done = asOneCall(w.epic1!, pays: false, (wallet) async {
      await wallet.inPersonReceive(const [1, 1]);
      e1.gate = Completer<void>();
      await wallet.inPersonPost(slateId: 's');
    });
    await pumpEventQueue();
    expect(e1.started, ['inPersonReceive']);
    expect(w.payingOut.running, 0, reason: 'a receipt pays nothing');
    e1.gate!.complete();
    await pumpEventQueue();
    expect(e1.started, ['inPersonReceive', 'inPersonPost']);
    expect(w.payingOut.running, 1);
    e1.gate!.complete();
    await done;
    expect(w.payingOut.running, 0);
  });

  test('a cancel by a linked device counts as under way', () async {
    final gate = Completer<void>();
    session = _HeldCancel(gate)..epic1Fake = e1;
    service.next = session;
    await w.useNodeForSession(_other);
    session.transactionsValue = [_sent(id: 5)];
    final cancel = w.deviceHost(online: () => true)!.cancelTransaction(5);
    await pumpEventQueue();
    expect(w.busy, isTrue);
    gate.complete();
    await cancel;
    expect(w.busy, isFalse);
  });
}

/// While [broken], the payments cannot be read.
class _Unreadable extends core.FakeWalletSession {
  bool broken = false;

  @override
  Future<List<TxEntry>> transactions({required bool refresh}) async {
    if (broken) throw const WalletError(kind: WalletErrorKind.io, message: 'read failed');
    return super.transactions(refresh: refresh);
  }
}

class _HeldCancel extends core.FakeWalletSession {
  _HeldCancel(this.gate);

  final Completer<void> gate;

  @override
  Future<core.CancelOutcome> cancelTransaction({required int txId}) async {
    await gate.future;
    return super.cancelTransaction(txId: txId);
  }
}
