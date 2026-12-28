// SPDX-License-Identifier: Apache-2.0
// Cancel on the real LEPIC core with its mock node (test/support/core_chain.dart), through the
// phone session and the desktop adapter: the twins of the fake-only cancel tests
// (cancel_final_test.dart, desktop/receiver_cancel_test.dart, desktop/lepic_desk_wallet_test.dart).
// Each outcome and each refusal the core gives, and the balance after it.
//
// A posted send is in the node's stem pool for its first 300 s and 10 blocks: a cancel then is
// refused inPool; past it, a send the pool dropped needs a spend back. A send whose every push
// was refused stays a plain cancel.
import 'package:epic_wallet/src/cancel_final.dart' show CancelResult;
import 'package:epic_wallet/src/desktop/data/models.dart' as desk;
import 'package:epic_wallet/src/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/core_chain.dart';

Matcher _refused(WalletErrorKind kind) => throwsA(isA<WalletError>().having((e) => e.kind, 'kind', kind));

/// The desktop's Cancel refused, with the core's refusal of [kind] behind it.
Matcher _deskRefused(WalletErrorKind kind) => throwsA(
  isA<desk.DeskError>().having((e) => e.cancelRefused, 'cancelRefused', isTrue).having((e) => e.walletError?.kind, 'kind', kind),
);

void main() => coreTests(() {
  late CoreChain c;

  setUpAll(loadCore);
  setUp(() => c = CoreChain.start());
  tearDown(() => c.dispose());

  group('phone', () {
    test('an unanswered send is cancelled, its coins back; a second cancel says alreadyCancelled', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer, finalize: false);
      final open = await phone.tx(slate);
      expect(open.status, TxStatus.awaitingRecipient);
      expect(open.cancellable, isTrue);
      expect(open.needsSpendBack, isFalse);
      expect((await phone.balance()).locked, epic * BigInt.from(10));

      expect(await phone.session.cancelTransaction(txId: open.id!), CancelOutcome.cancelled);
      final cancelled = await phone.tx(slate);
      expect(cancelled.kind, TxKind.sentCancelled);
      expect(cancelled.status, TxStatus.cancelled);
      final b = await phone.balance();
      expect(b.spendable, epic * BigInt.from(10));
      expect(b.locked, BigInt.zero);
      expect(b.total, epic * BigInt.from(10));

      expect(await phone.session.cancelTransaction(txId: open.id!), CancelOutcome.alreadyCancelled);
    });

    test('an unanswered send whose input another wallet spent says spentElsewhere and ends cancelled', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer, finalize: false);
      for (final o in await c.locked(phone.core)) {
        c.chain.spendOutput(commitment: o.commitment);
      }
      expect(await phone.session.cancelTransaction(txId: await phone.idOf(slate)), CancelOutcome.spentElsewhere);
      final tx = await phone.tx(slate);
      expect(tx.status, TxStatus.cancelled);
      expect(tx.cancelReason, CancelReason.spentElsewhere);
      // That input stays spent: nothing comes back.
      final b = await phone.balance();
      expect(b.spendable, BigInt.zero);
      expect(b.total, BigInt.zero);
    });

    test('a send in the stem pool is refused inPool and stays posted', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer);
      final id = await phone.idOf(slate);
      expect((await phone.tx(slate)).status, TxStatus.awaitingConfirmation);
      expect((await phone.tx(slate)).needsSpendBack, isTrue, reason: 'a posted send the node took');
      await expectLater(phone.session.cancelTransaction(txId: id), _refused(WalletErrorKind.inPool));
      expect((await phone.tx(slate)).status, TxStatus.awaitingConfirmation);
      expect((await phone.balance(refresh: false)).locked, epic * BigInt.from(10));
    });

    test('a send the chain holds is refused onChain, and the check confirms it', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer);
      c.chain.minePushed();
      await expectLater(phone.session.cancelTransaction(txId: await phone.idOf(slate)), _refused(WalletErrorKind.onChain));
      final tx = await phone.tx(slate);
      expect(tx.status, TxStatus.confirmed);
      expect(tx.confirmed, isTrue);
      final b = await phone.balance();
      expect(b.locked, BigInt.zero);
      expect(b.total, b.spendable + b.awaitingConfirmation);
      expect(b.total, lessThan(epic * BigInt.from(9)), reason: 'one EPIC and the fee are gone');
    });

    test('a posted send the pool dropped is refused needsSpendBack, and poolUnread while the node is down', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer);
      final id = await phone.idOf(slate);
      await c.passStemWindow(phone.core);
      expect((await phone.tx(slate)).needsSpendBack, isTrue, reason: 'read before the tap');
      c.chain.setNodeUnreachable(unreachable: true);
      await expectLater(phone.session.cancelTransaction(txId: id), _refused(WalletErrorKind.poolUnread));
      c.chain.setNodeUnreachable(unreachable: false);
      await expectLater(phone.session.cancelTransaction(txId: id), _refused(WalletErrorKind.needsSpendBack));
      final tx = await phone.tx(slate);
      expect(tx.status, TxStatus.awaitingConfirmation);
      expect(tx.recoverable, isTrue);
      expect((await phone.balance(refresh: false)).locked, epic * BigInt.from(10));
    });

    test('a finished send the node refused at every push is a plain cancel', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final s1 = await phone.session.createSendSlate(amount: epic, minimumConfirmations: BigInt.one);
      final s2 = await peer.receiveSlate(slateJson: s1.json);
      c.chain.refusePushes(refusal: MockPushRefusal.lowFee);
      // Finished and stored: the row says what the node did with it, no error does.
      expect((await phone.session.finalizeAndPost(slateJson: s2.json)).repostable, isTrue);
      c.chain.refusePushes();
      final tx = await phone.tx(s1.slateId);
      expect(tx.repostable, isTrue);
      expect(tx.nodePost?.accepted, isFalse);
      expect(tx.needsSpendBack, isFalse, reason: 'the node refused every push');
      expect(await phone.session.cancelTransaction(txId: tx.id!), CancelOutcome.cancelled);
      expect((await phone.tx(s1.slateId)).status, TxStatus.cancelled);
      expect((await phone.balance()).spendable, epic * BigInt.from(10));
    });

    test('an unknown id is refused', () async {
      final phone = await c.phone();
      await expectLater(phone.session.cancelTransaction(txId: 9999), throwsA(isA<WalletError>()));
    });
  });

  group('desktop', () {
    test('an unanswered file send is cancelled with no spend back, its coins back', () async {
      final d = await c.desk();
      final peer = await c.peer();
      final slate = await c.deskSend(d, peer, finalize: false);
      final tx = await d.tx(slate);
      expect(tx.state, desk.TxState.waitingRecipient);
      expect(tx.needsSpendBack, isFalse);
      expect(await d.wallet.cancelTx(tx.id), CancelResult.cancelled);
      expect((await d.tx(slate)).state, desk.TxState.cancelled);
      await d.wallet.syncNow();
      expect((await d.wallet.balance()).spendable, (epic * BigInt.from(10)).toInt());
    });

    test('a send in the stem pool or on chain is refused as Cancel refused', () async {
      final d = await c.desk();
      final peer = await c.peer();
      final slate = await c.deskSend(d, peer);
      final id = (await d.tx(slate)).id;
      expect((await d.tx(slate)).needsSpendBack, isTrue, reason: 'a posted send the node took');
      await expectLater(d.wallet.cancelTx(id), _deskRefused(WalletErrorKind.inPool));
      c.chain.minePushed();
      await expectLater(d.wallet.cancelTx(id), _deskRefused(WalletErrorKind.onChain));
    });

    test('a posted send the pool dropped is not cancelled: the core asks for a spend back', () async {
      final d = await c.desk();
      final peer = await c.peer();
      final slate = await c.deskSend(d, peer);
      final id = (await d.tx(slate)).id;
      c.chain.mine(count: BigInt.from(11));
      c.chain.refusePushes(refusal: MockPushRefusal.lowFee);
      await d.wallet.syncNow();
      c.chain.refusePushes();
      expect((await d.tx(slate)).needsSpendBack, isTrue, reason: 'read before the tap');
      await expectLater(
        d.wallet.cancelTx(id),
        throwsA(isA<desk.DeskError>().having((e) => e.walletError?.kind, 'kind', WalletErrorKind.needsSpendBack)),
      );
      expect((await d.tx(slate)).state, desk.TxState.posted);
    });
  });
});
