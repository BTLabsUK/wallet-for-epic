// SPDX-License-Identifier: Apache-2.0
// Refresh and balance on the real LEPIC core with its mock node (test/support/core_chain.dart):
// the twins of the fake-only refresh tests (FakeWalletSession.refresh's scripted figures,
// desktop/lepic_desk_wallet_test.dart's Refresh and Total cases). What a refresh does when
// another wallet spent this wallet's coins, when the node is behind or down, and the balance
// after each.
import 'package:epic_wallet/src/desktop/data/models.dart' as desk;
import 'package:epic_wallet/src/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lepic/lepic.dart' as lepic;

import '../support/core_chain.dart';

final _ten = epic * BigInt.from(10);

void main() => coreTests(() {
  late CoreChain c;

  setUpAll(loadCore);
  setUp(() => c = CoreChain.start());
  tearDown(() => c.dispose());

  group('phone', () {
    test('a mined send whose change another wallet spent confirms, and the change leaves the balance', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer);
      c.chain.minePushed();
      final change = (await phone.core.outputs()).where((o) => o.status == lepic.OutputStatus.unconfirmed).toList();
      expect(change, hasLength(1));
      c.chain.spendOutput(commitment: change.single.commitment);
      final b = await phone.balance();
      expect(b.validatedWithNode, isTrue);
      expect((await phone.tx(slate)).status, TxStatus.confirmed);
      expect(b.total, BigInt.zero);
      expect(b.spendable, BigInt.zero);
      expect(b.locked, BigInt.zero);
      expect(b.awaitingConfirmation, BigInt.zero);
      final rows = await phone.session.transactions(refresh: false);
      expect(rows.where((t) => t.origin == TxOrigin.otherWallet && t.status == TxStatus.confirmed), hasLength(1),
          reason: 'the other wallet\'s spend is listed');
    });

    test('a sent send whose input another wallet spent ends cancelled, nothing back', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer, finalize: false);
      for (final o in await c.locked(phone.core)) {
        c.chain.spendOutput(commitment: o.commitment);
      }
      final b = await phone.balance();
      final tx = await phone.tx(slate);
      expect(tx.status, TxStatus.cancelled);
      expect(tx.cancelReason, CancelReason.spentElsewhere);
      expect(b.total, BigInt.zero);
      expect(b.locked, BigInt.zero);
      expect(b.spendable, BigInt.zero);
    });

    test('a node behind the wallet: the refresh is not validated and nothing changes', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer);
      c.chain.mine(count: BigInt.from(3));
      final before = await phone.balance();
      expect(before.validatedWithNode, isTrue);
      c.chain.setNodeBehind(blocks: BigInt.from(2));
      final b = await phone.balance();
      expect(b.validatedWithNode, isFalse);
      expect(b.lastConfirmedHeight, before.lastConfirmedHeight);
      expect(b.total, _ten);
      expect(b.locked, _ten);
      expect(b.spendable, BigInt.zero);
      expect((await phone.tx(slate)).status, TxStatus.awaitingConfirmation);
      expect(b.skippedPayments, 0);
      expect(b.partial, isFalse);

      // The node's height was rewound by 2: 3 new blocks put it one above the wallet.
      c.chain.mine(count: BigInt.from(3));
      expect((await phone.balance()).validatedWithNode, isTrue);
    });

    test('a node that is down: the refresh says not reached and the stored balance stays', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      await c.send(phone, peer);
      final before = await phone.balance();
      c.chain.setNodeUnreachable(unreachable: true);
      await expectLater(phone.balance(), throwsA(isA<WalletError>().having((e) => e.kind, 'kind', WalletErrorKind.nodeUnreachable)));
      final b = await phone.balance(refresh: false);
      expect(b.total, before.total);
      expect(b.locked, before.locked);
      expect(b.lastConfirmedHeight, before.lastConfirmedHeight);
      c.chain.setNodeUnreachable(unreachable: false);
      expect((await phone.balance()).validatedWithNode, isTrue);
    });

    test('a node that cannot look up kernels: the refresh is partial, the payment waits, and the next one decides', () async {
      // Mined, with its change spent by another wallet: only the kernel can decide the send.
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer);
      c.chain.minePushed();
      final change = (await phone.core.outputs()).where((o) => o.status == lepic.OutputStatus.unconfirmed).toList();
      c.chain.spendOutput(commitment: change.single.commitment);
      c.chain.setKernelLookupsFailing(failing: true);
      final steps = await phone.session.refresh(minimumConfirmations: BigInt.one).toList();
      final s = steps.last.summary!;
      expect(s.skippedPayments, 1);
      expect(s.partial, isTrue);
      expect((await phone.tx(slate)).status, TxStatus.awaitingConfirmation, reason: 'left for the next refresh');
      expect(s.total, BigInt.zero, reason: 'the outputs are read from the node; only the payment waits for its kernel');

      c.chain.setKernelLookupsFailing(failing: false);
      final b = await phone.balance();
      expect(b.skippedPayments, 0);
      expect(b.partial, isFalse);
      expect((await phone.tx(slate)).status, TxStatus.confirmed);
      expect(b.total, BigInt.zero);
      expect(b.locked, BigInt.zero);
    });

    test('the balance splits by the wallet\'s minimum confirmations against mined blocks', () async {
      // The core splits by the count stored per wallet; summary's minimumConfirmations is not read.
      final phone = await c.phone();
      c.give(await phone.core.mnemonic(password: corePassword), 5, child: 1);
      await phone.session.scan(startHeight: BigInt.zero).drain<void>();
      c.chain.mine(count: BigInt.from(2));
      final fifteen = epic * BigInt.from(15);
      final def = await phone.session.minimumConfirmations();
      expect(def, greaterThan(3), reason: 'the default asks for more than the 3 confirmations the new output has');

      var b = await phone.balance();
      expect(b.total, fifteen);
      expect(b.spendable, _ten);
      expect(b.awaitingConfirmation, epic * BigInt.from(5));

      await phone.session.setMinimumConfirmations(1);
      b = await phone.balance(refresh: false);
      expect(b.total, fifteen);
      expect(b.spendable, fifteen);
      expect(b.awaitingConfirmation, BigInt.zero);

      await phone.session.setMinimumConfirmations(def);
      expect((await phone.balance(refresh: false)).spendable, _ten);
      c.chain.mine(count: BigInt.from(def - 3));
      b = await phone.balance();
      expect(b.spendable, fifteen);
      expect(b.awaitingConfirmation, BigInt.zero);
    });

    test('a refresh whose wallet is locked while the node does not answer ends with no error', () async {
      final phone = await c.phone();
      c.chain.setNodeStalled(stalled: true);
      final progress = phone.session.refresh(minimumConfirmations: BigInt.one).toList();
      await until(() => c.chain.stalledNodeCalls() > BigInt.zero, what: 'the refresh to ask the node');
      phone.core.dispose();
      c.chain.setNodeUnreachable(unreachable: true);
      c.chain.setNodeStalled(stalled: false);
      final steps = await progress;
      expect([for (final p in steps) if (p.summary != null) 'summary at ${p.percent}%: ${p.message}'], isEmpty,
          reason: 'nothing is read from a locked wallet');
    });

    test('a full refresh skips no payment', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      await c.send(phone, peer);
      c.chain.minePushed();
      final s = await phone.balance();
      expect(s.validatedWithNode, isTrue);
      expect(s.skippedPayments, 0);
      expect(s.partial, isFalse);
    });
  });

  group('desktop', () {
    test('Refresh asks the node, says when it did not answer, and the total is the core\'s', () async {
      final d = await c.desk();
      final peer = await c.peer();
      final slate = await c.deskSend(d, peer);
      c.chain.minePushed();
      await d.wallet.syncNow();
      final fee = (await d.tx(slate)).fee;
      var b = await d.wallet.balance();
      expect(b.total, (_ten - epic).toInt() - fee);
      expect(b.locked, 0);

      c.chain.setNodeUnreachable(unreachable: true);
      await expectLater(d.wallet.syncNow(), throwsA(isA<desk.DeskError>()));
      expect((await d.wallet.status()).nodeHealth, desk.ServiceHealth.down);
      b = await d.wallet.balance();
      expect(b.total, (_ten - epic).toInt() - fee, reason: 'the stored balance stays');

      c.chain.setNodeUnreachable(unreachable: false);
      await d.wallet.syncNow();
      expect((await d.wallet.status()).nodeHealth, isNot(desk.ServiceHealth.down));
    });
  });
});
