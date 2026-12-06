// SPDX-License-Identifier: Apache-2.0
// Recheck balance with Delete unconfirmed on the real LEPIC core with its mock node
// (test/support/core_chain.dart): the twins of the fake-only tests of the scan's cancels
// (desktop/rescan_test.dart:148, :252). What the scan does to each open payment: an unanswered
// send is cancelled, a posted send the pool dropped is spent back, a posted send in the pool is
// kept, and without the option every open payment is listed with the on-chain balance.
import 'dart:async';

import 'package:epic_wallet/src/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/core_chain.dart';

final _ten = epic * BigInt.from(10);

/// The scan's last step through the app's session; its report is there.
Future<ScanReport> _report(CorePhone phone, {bool deleteUnconfirmed = true}) async {
  final steps = await phone.session.scan(startHeight: deleteUnconfirmed ? null : BigInt.zero, deleteUnconfirmed: deleteUnconfirmed).toList();
  expect(steps.last.finished, isTrue);
  return steps.last.result!.report!;
}

void main() => coreTests(() {
  late CoreChain c;

  setUpAll(loadCore);
  setUp(() => c = CoreChain.start());
  tearDown(() => c.dispose());

  test('an unanswered send is cancelled and its coins come back', () async {
    final phone = await c.phone();
    final peer = await c.peer();
    final slate = await c.send(phone, peer, finalize: false);
    final id = await phone.idOf(slate);
    final report = await _report(phone);
    final row = report.conflicts.singleWhere((r) => r.txId == id);
    expect(row.action, ScanAction.cancelled);
    expect(row.cancelled, CancelOutcome.cancelled);
    expect((await phone.tx(slate)).status, TxStatus.cancelled);
    final b = await phone.balance(refresh: false);
    expect(b.spendable, _ten);
    expect(b.locked, BigInt.zero);
    expect(b.total, _ten);
  });

  test('a posted send the pool dropped is spent back; mined, the send ends cancelled and the coins are back', () async {
    final phone = await c.phone();
    final peer = await c.peer();
    final slate = await c.send(phone, peer);
    final id = await phone.idOf(slate);
    await c.passStemWindow(phone.core);
    c.chain.setNodePools(on_: true);
    final report = await _report(phone);
    final row = report.conflicts.singleWhere((r) => r.txId == id);
    expect(row.action, ScanAction.spendingBack);
    var tx = await phone.tx(slate);
    expect(tx.recovery?.open, isTrue);
    final mid = await phone.balance(refresh: false);
    expect(mid.locked, BigInt.zero, reason: 'the spend back spends the held inputs');
    expect(mid.spendable, BigInt.zero);
    expect(mid.awaitingConfirmation, mid.total, reason: 'its output waits for confirmations');
    expect(mid.total, allOf(lessThan(_ten), greaterThan(epic * BigInt.from(9))));

    c.chain.mine(count: BigInt.from(1));
    await phone.balance();
    tx = await phone.tx(slate);
    final needed = tx.recovery!.needed;
    c.chain.mine(count: BigInt.from(needed));
    final b = await phone.balance();
    tx = await phone.tx(slate);
    expect(tx.recovery!.state, RecoveryState.done);
    expect(tx.status, TxStatus.cancelled);
    expect(tx.cancelReason, CancelReason.recovered);
    expect(b.locked, BigInt.zero);
    expect(b.total, lessThan(_ten), reason: 'the spend back paid a fee');
    expect(b.total, greaterThan(epic * BigInt.from(9)));
    expect(b.spendable + b.awaitingConfirmation, b.total);
  });

  test('a posted send in the pool is kept and listed, its coins still held', () async {
    final phone = await c.phone();
    final peer = await c.peer();
    final slate = await c.send(phone, peer);
    final id = await phone.idOf(slate);
    final report = await _report(phone);
    final row = report.conflicts.singleWhere((r) => r.txId == id);
    expect(row.action, ScanAction.kept);
    expect(row.kept, ScanKept.inPool);
    expect((await phone.tx(slate)).status, TxStatus.awaitingConfirmation);
    expect((await phone.balance(refresh: false)).locked, _ten);
  });

  test('Stop during Delete unconfirmed: what it ended stays ended, and the next scan lists the rest', () async {
    final phone = await c.phone();
    c.give(await phone.core.mnemonic(password: corePassword), 5, child: 1);
    final peer = await c.peer();
    await phone.session.scan(startHeight: BigInt.zero).drain<void>();
    final a = await c.send(phone, peer, finalize: false);
    final b = await c.send(phone, peer, finalize: false);
    c.chain.setNodeStalled(stalled: true);
    final steps = <ScanProgress>[];
    final done = Completer<void>();
    phone.session.scan(startHeight: null, deleteUnconfirmed: true).listen(steps.add, onError: done.completeError, onDone: done.complete);
    await until(() => c.chain.stalledNodeCalls() > BigInt.zero, what: 'the scan to ask the node');
    phone.session.cancelScan();
    c.chain.setNodeStalled(stalled: false);
    await done.future;
    expect(steps.where((s) => s.finished), isEmpty);

    final ended = {
      for (final s in [a, b])
        if ((await phone.tx(s)).status == TxStatus.cancelled) await phone.idOf(s),
    };
    final open = {for (final s in [a, b]) await phone.idOf(s)}.difference(ended);
    final report = await _report(phone, deleteUnconfirmed: false);
    expect({for (final r in report.conflicts) r.txId}, open);
    expect(report.conflicts.map((r) => r.action).toSet(), open.isEmpty ? isEmpty : {ScanAction.listed});
    for (final s in [a, b]) {
      final id = await phone.idOf(s);
      expect((await phone.tx(s)).status, ended.contains(id) ? TxStatus.cancelled : TxStatus.awaitingRecipient);
    }
  });

  test('without Delete unconfirmed nothing is cancelled; the report lists the open payments and the on-chain balance', () async {
    final phone = await c.phone();
    c.give(await phone.core.mnemonic(password: corePassword), 5, child: 1);
    final peer = await c.peer();
    await phone.session.scan(startHeight: BigInt.zero).drain<void>();
    final open = await c.send(phone, peer, finalize: false);
    final posted = await c.send(phone, peer);
    final ids = {await phone.idOf(open), await phone.idOf(posted)};
    final before = await phone.balance(refresh: false);
    final report = await _report(phone, deleteUnconfirmed: false);
    expect(report.decided, isTrue);
    expect(report.onChain, epic * BigInt.from(15), reason: 'unspent and locked outputs, no change of open payments');
    expect({for (final r in report.conflicts) r.txId}, ids);
    expect(report.conflicts.map((r) => r.action).toSet(), {ScanAction.listed});
    expect((await phone.tx(open)).status, TxStatus.awaitingRecipient);
    expect((await phone.tx(posted)).status, TxStatus.awaitingConfirmation);
    final after = await phone.balance(refresh: false);
    expect(after.total, before.total);
    expect(after.locked, before.locked);
  });
});
