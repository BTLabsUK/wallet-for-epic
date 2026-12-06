// SPDX-License-Identifier: Apache-2.0
// Spend back (recover) on the real LEPIC core with its mock node (test/support/core_chain.dart):
// the twins of the fake-only recover tests (cancel_final_test.dart:306, :319,
// desktop/receiver_cancel_test.dart:309). A recovery pushed and mined, an input another wallet
// spent, a send the node still holds, an unknown id; and the balance after each.
import 'package:epic_wallet/src/desktop/data/models.dart' as desk;
import 'package:epic_wallet/src/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/core_chain.dart';

final _ten = epic * BigInt.from(10);

void main() => coreTests(() {
  late CoreChain c;

  setUpAll(loadCore);
  setUp(() => c = CoreChain.start());
  tearDown(() => c.dispose());

  group('phone', () {
    test('a posted send the pool dropped is spent back: pushed, mined, then cancelled with its coins back', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer);
      await c.passStemWindow(phone.core);
      c.chain.setNodePools(on_: true);
      final pushes = c.chain.pushedCount();
      var tx = await phone.tx(slate);
      expect(tx.recoverable, isTrue);
      expect(await phone.session.recoverTransaction(key: tx.key), RecoverOutcome.recovering);
      expect(c.chain.pushedCount(), pushes + 1);
      tx = await phone.tx(slate);
      expect(tx.recovery!.state, RecoveryState.posted);
      final mid = await phone.balance(refresh: false);
      expect(mid.locked, BigInt.zero, reason: 'the spend back spends the held inputs');
      expect(mid.spendable, BigInt.zero);
      expect(mid.awaitingConfirmation, mid.total, reason: 'its output waits for confirmations');
      expect(mid.total, allOf(lessThan(_ten), greaterThan(epic * BigInt.from(9))));

      c.chain.mine(count: BigInt.one);
      await phone.balance();
      c.chain.mine(count: BigInt.from((await phone.tx(slate)).recovery!.needed));
      final b = await phone.balance();
      tx = await phone.tx(slate);
      expect(tx.recovery!.state, RecoveryState.done);
      expect(tx.status, TxStatus.cancelled);
      expect(tx.cancelReason, CancelReason.recovered);
      expect(b.locked, BigInt.zero);
      expect(b.total, lessThan(_ten));
      expect(b.total, greaterThan(epic * BigInt.from(9)));
    });

    test('a send whose input another wallet spent says spentElsewhere and ends cancelled, nothing back', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer);
      await c.passStemWindow(phone.core);
      for (final o in await c.locked(phone.core)) {
        c.chain.spendOutput(commitment: o.commitment);
      }
      final pushes = c.chain.pushedCount();
      expect(await phone.session.recoverTransaction(key: (await phone.tx(slate)).key), RecoverOutcome.spentElsewhere);
      expect(c.chain.pushedCount(), pushes, reason: 'nothing pushed');
      final tx = await phone.tx(slate);
      expect(tx.status, TxStatus.cancelled);
      expect(tx.cancelReason, CancelReason.spentElsewhere);
      final b = await phone.balance();
      expect(b.total, BigInt.zero);
      expect(b.locked, BigInt.zero);
    });

    test('a send in the stem pool is refused and nothing is pushed', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer);
      final pushes = c.chain.pushedCount();
      await expectLater(phone.session.recoverTransaction(key: (await phone.tx(slate)).key), throwsA(isA<WalletError>()));
      expect(c.chain.pushedCount(), pushes);
      expect((await phone.tx(slate)).status, TxStatus.awaitingConfirmation);
    });

    test('an unknown payment is refused', () async {
      final phone = await c.phone();
      await expectLater(phone.session.recoverTransaction(key: 'l:9999'), throwsA(isA<WalletError>()));
    });
  });

  group('desktop', () {
    test('Recover coins on a posted send the pool dropped pushes the spend back', () async {
      final d = await c.desk();
      final peer = await c.peer();
      final slate = await c.deskSend(d, peer);
      final id = (await d.tx(slate)).id;
      c.chain.mine(count: BigInt.from(11));
      c.chain.refusePushes(refusal: MockPushRefusal.lowFee);
      await d.wallet.syncNow();
      c.chain.refusePushes();
      final pushes = c.chain.pushedCount();
      await d.wallet.recoverTx(id);
      expect(c.chain.pushedCount(), pushes + 1);
    });

    test('Recover coins on an unknown id says not found', () async {
      final d = await c.desk();
      await expectLater(d.wallet.recoverTx(9999), throwsA(isA<desk.DeskError>()));
    });
  });
});
