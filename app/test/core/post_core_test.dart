// SPDX-License-Identifier: Apache-2.0
// Post and re-post on the real LEPIC core with its mock node (test/support/core_chain.dart): the
// twins of the fake-only post tests (lepic_wallet_service_test.dart's repost cases,
// desktop/lepic_desk_wallet_test.dart's repostTx cases). What the node answers (taken, refused
// for spent inputs, not reached, pool full, refused by the pool, already on chain), what the
// app's row and balance then say, and the re-post after each.
import 'package:epic_wallet/src/desktop/data/models.dart' as desk;
import 'package:epic_wallet/src/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lepic/lepic.dart' as lepic;

import '../support/core_chain.dart';

final _ten = epic * BigInt.from(10);

Matcher _refused(WalletErrorKind kind) => throwsA(isA<WalletError>().having((e) => e.kind, 'kind', kind));

/// A send of 1 EPIC from [phone] to [peer], finalized and posted; the error kind of the post
/// when it threw, null when the node took it.
Future<(String, WalletErrorKind?)> _post(CorePhone phone, lepic.EpicWallet peer, {void Function()? before}) async {
  final s1 = await phone.session.createSendSlate(amount: epic, minimumConfirmations: BigInt.one);
  final s2 = await peer.receiveSlate(slateJson: s1.json);
  before?.call();
  try {
    await phone.session.finalizeAndPost(slateJson: s2.json);
    return (s1.slateId, null);
  } on WalletError catch (e) {
    return (s1.slateId, e.kind);
  }
}

/// The node's latest answer by class, as the app's row carries it.
Future<NodePostAnswer?> _answer(CorePhone phone, String slate) async => (await phone.tx(slate)).nodePost?.answer;

/// [phone]'s balance with the chain at [cutoff]. A tip far above the last one counts only when a
/// second answer confirms it, so two refreshes.
Future<WalletSummary> _pastLimit(CoreChain c, CorePhone phone, BigInt cutoff) async {
  c.chain.setHeight(height: cutoff);
  await phone.balance();
  final b = await phone.balance();
  expect(b.lastConfirmedHeight, greaterThanOrEqualTo(cutoff));
  return b;
}

void main() => coreTests(() {
  late CoreChain c;

  setUpAll(loadCore);
  setUp(() => c = CoreChain.start());
  tearDown(() => c.dispose());

  group('phone', () {
    test('the node takes the send: posted, its coins held; mined, it confirms and the change counts', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final (slate, error) = await _post(phone, peer);
      expect(error, isNull);
      expect(c.chain.pushedCount(), 1);
      var tx = await phone.tx(slate);
      expect(tx.status, TxStatus.awaitingConfirmation);
      expect(tx.repostable, isFalse);
      expect(tx.nodePost!.last, NodePostResult.accepted);
      expect(tx.nodePost!.accepted, isTrue);
      expect(tx.nodePost!.attempts, 1);
      expect(await _answer(phone, slate), NodePostAnswer.accepted);
      var b = await phone.balance(refresh: false);
      expect(b.total, _ten);
      expect(b.locked, _ten);
      expect(b.spendable, BigInt.zero);

      c.chain.minePushed();
      b = await phone.balance();
      tx = await phone.tx(slate);
      expect(tx.status, TxStatus.confirmed);
      expect(b.locked, BigInt.zero);
      expect(b.total, _ten - epic - tx.fee!);
    });

    test('refused because another wallet spent its inputs: the send ends cancelled with nothing back', () async {
      c.chain.expectInvalidPushes();
      final phone = await c.phone();
      final peer = await c.peer();
      final s1 = await phone.session.createSendSlate(amount: epic, minimumConfirmations: BigInt.one);
      for (final o in await c.locked(phone.core)) {
        c.chain.spendOutput(commitment: o.commitment);
      }
      final s2 = await peer.receiveSlate(slateJson: s1.json);
      await expectLater(phone.session.finalizeAndPost(slateJson: s2.json), throwsA(isA<WalletError>()));
      expect(c.chain.pushedCount(), 0);
      expect(await _answer(phone, s1.slateId), NodePostAnswer.spentInputs);
      final tx = await phone.tx(s1.slateId);
      expect(tx.status, TxStatus.cancelled);
      expect(tx.repostable, isFalse);
      final b = await phone.balance();
      expect(b.total, BigInt.zero);
      expect(b.locked, BigInt.zero);
    });

    test('the node is not reached: Not on the network, coins held; the re-post is taken', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final (slate, error) = await _post(phone, peer, before: () => c.chain.refuseNextPush(refusal: MockPushRefusal.unreachable));
      expect(error, isNull, reason: 'finished and stored: the row says what the node did');
      var tx = await phone.tx(slate);
      expect(tx.repostable, isTrue);
      expect(tx.nodePost!.last, NodePostResult.unreachable);
      expect(tx.nodePost!.accepted, isFalse);
      expect(await _answer(phone, slate), NodePostAnswer.unreachable);
      final b = await phone.balance(refresh: false);
      expect(b.locked, _ten);
      expect(b.total, _ten);

      await phone.session.repostTransaction(key: tx.key);
      expect(c.chain.pushedCount(), 1);
      tx = await phone.tx(slate);
      expect(tx.repostable, isFalse);
      expect(tx.status, TxStatus.awaitingConfirmation);
      expect(tx.nodePost!.last, NodePostResult.accepted);
      expect(tx.nodePost!.attempts, 2);
    });

    test('no refresh and no new block posts a send the node did not take; one press posts it once', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final (slate, _) = await _post(phone, peer, before: () => c.chain.refuseNextPush(refusal: MockPushRefusal.unreachable));
      for (var i = 0; i < 3; i++) {
        c.chain.mine(count: BigInt.from(10));
        await phone.balance();
      }
      expect(c.chain.pushedCount(), 0);
      final tx = await phone.tx(slate);
      expect(tx.repostable, isTrue);
      await phone.session.repostTransaction(key: tx.key);
      await phone.balance();
      expect(c.chain.pushedCount(), 1);
      expect((await phone.tx(slate)).repostable, isFalse);
    });

    test('the pool is full: not on the network, the answer says why; the re-post is taken', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final (slate, error) = await _post(phone, peer, before: () => c.chain.refuseNextPush(refusal: MockPushRefusal.overCapacity));
      expect(error, isNull, reason: 'finished and stored: the row says what the node did');
      final tx = await phone.tx(slate);
      expect(tx.repostable, isTrue);
      expect(await _answer(phone, slate), NodePostAnswer.overCapacity);
      expect(tx.nodePost!.last, NodePostResult.refused);
      await phone.session.repostTransaction(key: tx.key);
      expect((await phone.tx(slate)).nodePost!.last, NodePostResult.accepted);
    });

    test('the pool refuses it: a re-post it refuses again is an error and the send stays not posted', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      c.chain.refusePushes(refusal: MockPushRefusal.lowFee);
      final (slate, error) = await _post(phone, peer);
      expect(error, isNull, reason: 'finished and stored: the row says what the node did');
      expect(await _answer(phone, slate), NodePostAnswer.refused);
      await expectLater(phone.session.repostTransaction(key: (await phone.tx(slate)).key), _refused(WalletErrorKind.notPosted));
      c.chain.refusePushes();
      final tx = await phone.tx(slate);
      expect(tx.repostable, isTrue);
      expect(tx.nodePost!.last, NodePostResult.refused);
      expect(tx.nodePost!.attempts, 2);
      expect((await phone.balance(refresh: false)).locked, _ten);
    });

    test('a re-post of a send the chain holds confirms it', () async {
      c.chain.expectInvalidPushes();
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer);
      c.chain.minePushed();
      await phone.session.repostTransaction(key: (await phone.tx(slate)).key);
      expect(await _answer(phone, slate), NodePostAnswer.alreadyOnChain);
      final tx = await phone.tx(slate);
      expect(tx.status, TxStatus.confirmed);
      final b = await phone.balance();
      expect(b.locked, BigInt.zero);
      expect(b.total, _ten - epic - tx.fee!);
    });

    // Found by this suite against LEPIC 866e5c4c7 (the change counted only from the next
    // refresh); the core settles the payment's own outputs in the same write since 45b1ce956.
    test('the balance holds the change right after a re-post finds the send on chain', () async {
      c.chain.expectInvalidPushes();
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer);
      c.chain.minePushed();
      await phone.session.repostTransaction(key: (await phone.tx(slate)).key);
      final tx = await phone.tx(slate);
      final want = _ten - epic - tx.fee!;
      // The core's own stored summary, then the app's.
      expect((await phone.core.summary(refresh: false)).total, want, reason: 'LEPIC summary');
      expect((await phone.balance(refresh: false)).total, want, reason: 'app summary');
    });

    // In Person codes run out after 30 blocks, near enough for the mock chain's tip.
    test('a paid In Person request past its limit keeps its coins, and Recover coins is offered', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final code = await peer.inPersonInvoice(amount: epic, ttlBlocks: BigInt.from(30), relayMode: lepic.ContactRelayMode.offline);
      final epic1 = phone.session.epic1Wallet;
      final read = await epic1.inPersonRead(code.bytes, minimumConfirmations: BigInt.one);
      final paid = await epic1.inPersonPay(
        code.bytes,
        amount: epic,
        minimumConfirmations: BigInt.one,
        options: SendOptions.approved(null, Approval(read.fee!)),
      );
      final b = await _pastLimit(c, phone, (await phone.tx(paid.slateId)).ttlCutoffHeight!);
      final tx = await phone.tx(paid.slateId);
      expect(tx.signedPastLimit(b.lastConfirmedHeight), isTrue);
      expect(tx.status, isNot(TxStatus.cancelled));
      expect(tx.needsSpendBack && tx.recoverable, isTrue);
      expect(b.locked, _ten);
      expect(b.spendable, BigInt.zero);
    });

    // The app may end right after the core stored the payment, before it writes anything itself.
    test('a payment whose app ended as it was made still shows as In Person', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final code = await peer.inPersonInvoice(amount: epic, ttlBlocks: BigInt.from(30), relayMode: lepic.ContactRelayMode.offline);
      await phone.session.epic1Wallet.inPersonRead(code.bytes, minimumConfirmations: BigInt.one);
      final paid = await phone.core.inPersonPay(code: code.bytes, amount: epic, minimumConfirmations: BigInt.one, relayMode: lepic.ContactRelayMode.offline);
      expect((await phone.tx(paid.slateId)).epic1Via, Epic1Via.inPerson);
    });

    test('a request paid to this wallet, not on the network at its limit: a post says the limit passed', () async {
      final phone = await c.phone();
      final peer = await c.raw(funded: 10, name: 'payer');
      final epic1 = phone.session.epic1Wallet;
      final made = await epic1.inPersonRequest(amount: epic, ttlBlocks: 30);
      final reply = await peer.inPersonPay(code: made.bytes, amount: epic, minimumConfirmations: BigInt.one, relayMode: lepic.ContactRelayMode.offline);
      final taken = await epic1.inPersonTake(reply.envelope);
      c.chain.refusePushes(refusal: MockPushRefusal.unreachable);
      expect((await epic1.inPersonFinalize(slateId: made.slateId, answer: taken.answer)).repostable, isTrue);
      final tx = await phone.tx(made.slateId);
      c.chain.refusePushes();
      // Not refreshed: the post itself reads the new tip. A refresh ends the request.
      c.chain.setHeight(height: tx.ttlCutoffHeight!);
      await expectLater(phone.session.repostTransaction(key: tx.key), _refused(WalletErrorKind.requestPastLimit));
      expect(c.chain.pushedCount(), 0);
    });
  });

  group('desktop', () {
    test('Post again on a send the node did not take pushes it, and it shows posted', () async {
      final d = await c.desk();
      final peer = await c.peer();
      c.chain.refusePushes(refusal: MockPushRefusal.unreachable);
      String? slate;
      try {
        slate = await c.deskSend(d, peer);
      } on desk.DeskError {
        // the finish says the node did not take it
      }
      c.chain.refusePushes();
      final row = (await d.wallet.transactions()).firstWhere((t) => t.direction == desk.TxDirection.sent);
      slate ??= row.slateId;
      await d.wallet.repostTx(row.id);
      expect(c.chain.pushedCount(), 1);
      expect((await d.tx(slate)).state, desk.TxState.posted);
    });

    test('Post again that the pool refuses is an error and pushes nothing', () async {
      final d = await c.desk();
      final peer = await c.peer();
      c.chain.refusePushes(refusal: MockPushRefusal.lowFee);
      try {
        await c.deskSend(d, peer);
      } on desk.DeskError {
        // the finish says the node did not take it
      }
      final row = (await d.wallet.transactions()).firstWhere((t) => t.direction == desk.TxDirection.sent);
      await expectLater(d.wallet.repostTx(row.id), throwsA(isA<desk.DeskError>()));
      c.chain.refusePushes();
      expect(c.chain.pushedCount(), 0);
    });
  });
});
