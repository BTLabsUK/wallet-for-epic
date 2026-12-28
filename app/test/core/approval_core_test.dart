// SPDX-License-Identifier: Apache-2.0
// One approval on the real LEPIC core (test/support/core_chain.dart): it makes one payment and
// none that costs more than the fee it names, whatever the app calls again. The fakes of the
// screen tests refuse the same way.
import 'package:epic_wallet/src/desktop/data/models.dart' as desk;
import 'package:epic_wallet/src/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lepic/lepic.dart' as lepic;

import '../support/core_chain.dart';

Matcher _refused(WalletErrorKind kind, {int? txId, BigInt? neededFee}) => throwsA(
  isA<WalletError>().having((e) => e.kind, 'kind', kind).having((e) => e.txId, 'txId', txId).having((e) => e.neededFee, 'neededFee', neededFee),
);

void main() => coreTests(() {
  late CoreChain c;
  late CorePhone phone;

  setUpAll(loadCore);
  setUp(() async {
    c = CoreChain.start();
    phone = await c.phone();
    // Coins for a second payment: only the approval can stop it.
    await c.fund(phone.core, 10, child: 1);
  });
  tearDown(() => c.dispose());

  Future<Slate> send(Approval approval) =>
      phone.session.createSendSlate(amount: epic, minimumConfirmations: BigInt.one, options: SendOptions.approved(null, approval));

  Future<BigInt> sendFee() async =>
      (await phone.session.estimateFee(amount: epic, minimumConfirmations: BigInt.one)).fee;

  test('a send called twice with one approval is one payment', () async {
    final approval = Approval(await sendFee());
    final sent = await send(approval);
    expect(sent.slateId, approval.slateId);
    final id = await phone.idOf(sent.slateId);
    await expectLater(send(approval), _refused(WalletErrorKind.slateIdTaken, txId: id));
    expect((await phone.session.transactions(refresh: false)).where((t) => t.kind == TxKind.sent), hasLength(1));
    expect(await c.locked(phone.core), hasLength(1));
  });

  test('once its payment is cancelled, the next press pays under a new id', () async {
    final approval = Approval(await sendFee());
    final first = await send(approval);
    await phone.session.cancelTransaction(txId: await phone.idOf(first.slateId));
    final second = await send(approval);
    expect(second.slateId, isNot(first.slateId));
    expect(second.slateId, approval.slateId);
    expect((await phone.tx(first.slateId)).status, TxStatus.cancelled);
  });

  test('a fee above the one approved pays nothing and names the fee; approved again it pays', () async {
    final fee = await sendFee();
    final low = Approval(fee - BigInt.one);
    await expectLater(send(low), _refused(WalletErrorKind.feeAboveMaximum, neededFee: fee));
    expect((await phone.session.transactions(refresh: false)).where((t) => t.kind == TxKind.sent), isEmpty);
    expect(await c.locked(phone.core), isEmpty);
    final sent = await send(Approval(fee, slateId: low.slateId));
    expect((await phone.tx(sent.slateId)).fee, fee);
  });

  test('a consolidation: one per approval, at most the fee approved', () async {
    final fee = (await phone.session.estimateConsolidate(minimumConfirmations: BigInt.one)).fee;
    final low = Approval(fee - BigInt.one);
    await expectLater(
      phone.session.consolidateOutputs(minimumConfirmations: BigInt.one, approval: low),
      _refused(WalletErrorKind.feeAboveMaximum, neededFee: fee),
    );
    final approval = Approval(fee, slateId: low.slateId);
    final made = await phone.session.consolidateOutputs(minimumConfirmations: BigInt.one, approval: approval);
    await expectLater(
      phone.session.consolidateOutputs(minimumConfirmations: BigInt.one, approval: approval),
      _refused(WalletErrorKind.slateIdTaken, txId: made.txId),
    );
  });

  test('a split: one per approval, at most the fee approved', () async {
    final fee = (await phone.session.estimateSplit(outputs: 3, minimumConfirmations: BigInt.one)).fee;
    final low = Approval(fee - BigInt.one);
    await expectLater(
      phone.session.splitOutputs(outputs: 3, minimumConfirmations: BigInt.one, approval: low),
      _refused(WalletErrorKind.feeAboveMaximum, neededFee: fee),
    );
    final approval = Approval(fee, slateId: low.slateId);
    final made = await phone.session.splitOutputs(outputs: 3, minimumConfirmations: BigInt.one, approval: approval);
    await expectLater(
      phone.session.splitOutputs(outputs: 3, minimumConfirmations: BigInt.one, approval: approval),
      _refused(WalletErrorKind.slateIdTaken, txId: made.txId),
    );
  });

  test('a code made in person: one per approval, at most the fee approved', () async {
    final fee = await sendFee();
    final low = Approval(fee - BigInt.one);
    Future<Object?> code(Approval a) => phone.session.epic1Wallet.inPersonSend(amount: epic, minimumConfirmations: BigInt.one, options: SendOptions.approved(null, a));
    await expectLater(code(low), _refused(WalletErrorKind.feeAboveMaximum, neededFee: fee));
    final approval = Approval(fee, slateId: low.slateId);
    await code(approval);
    final id = await phone.idOf(approval.slateId);
    await expectLater(code(approval), _refused(WalletErrorKind.slateIdTaken, txId: id));
  });

  // The asker's slate id stays: only the fee is the approval's.
  Future<void> paidAtMost(Future<Object?> Function(BigInt maxFee) pay, String slateId) async {
    final fee = await sendFee();
    await expectLater(pay(fee - BigInt.one), _refused(WalletErrorKind.feeAboveMaximum, neededFee: fee));
    expect((await phone.session.transactions(refresh: false)).where((t) => t.kind == TxKind.sent), isEmpty);
    expect(await c.locked(phone.core), isEmpty);
    await pay(fee);
    final tx = await phone.tx(slateId);
    expect(tx.fee, fee);
    expect(await c.locked(phone.core), hasLength(1));
  }

  test('a request file is paid at most at the fee approved', () async {
    final asked = await (await c.peer()).issueInvoiceSlate(amount: epic);
    await paidAtMost((maxFee) => phone.session.payRequestFile(slateJson: asked.json, amount: epic, maxFee: maxFee), asked.slateId);
  });

  test('an In Person request is paid at most at the fee approved', () async {
    final code = await (await c.peer()).inPersonInvoice(amount: epic, ttlBlocks: BigInt.from(30), relayMode: lepic.ContactRelayMode.offline);
    await paidAtMost(
      (maxFee) => phone.session.epic1Wallet.inPersonPay(code.bytes, amount: epic, minimumConfirmations: BigInt.one, options: SendOptions.approved(null, Approval(maxFee))),
      code.slateId,
    );
  });

  test('an invoice of a contact is paid at most at the fee approved', () async {
    const online = lepic.ContactRelayMode.online;
    final peer = await c.peer();
    final invite = await peer.pairingInvite(name: 'Shop', kind: lepic.ContactKind.person, expiry: lepic.InviteExpiry.oneDay, relayMode: online, pairingClass: lepic.PairingClass.contact);
    final answer = await phone.core.pairingAccept(link: invite.link, name: 'Payer', byHand: false, relayMode: online, pairingClass: lepic.PairingClass.contact);
    for (final w in [peer, phone.core, peer]) {
      await w.deliveryWake(open: false);
    }
    for (final (w, id) in [(peer, invite.contactId), (phone.core, answer.contactId)]) {
      await w.pairingSas(contactId: id, decision: lepic.SasDecision.match, relayMode: online);
    }
    await phone.core.contactSetAllowInvoices(contactId: answer.contactId, allow: true);
    final asked = await peer.contactIssueInvoice(contactId: invite.contactId, amount: epic, purpose: lepic.SlatePurpose.payment, relayMode: online);
    await phone.core.deliveryWake(open: false);
    await paidAtMost((maxFee) => phone.session.payInvoice(slateId: asked.slateId, amount: epic, maxFee: maxFee), asked.slateId);
  });

  test('the desktop: the second call says the payment was made, and pays nothing', () async {
    // Coins for a second payment: only the approval can stop it.
    final d = await c.desk(coins: 3);
    final amount = epic.toInt();
    final fee = BigInt.from((await d.wallet.estimateSend(amount)).fee);
    final approval = Approval(fee);
    final request = desk.SendRequest(method: desk.TxMethod.file, amount: amount, options: SendOptions.approved(null, approval));
    final sent = await d.wallet.send(request);
    expect(sent, isA<desk.SendFileReady>());
    final again = await d.wallet.send(request);
    expect(again, isA<desk.SendFailed>().having((f) => f.inActivity, 'inActivity', isTrue).having((f) => f.walletError?.kind, 'kind', WalletErrorKind.slateIdTaken));
    final low = await d.wallet.send(
      desk.SendRequest(method: desk.TxMethod.file, amount: amount, options: SendOptions.approved(null, Approval(fee - BigInt.one))),
    );
    expect(low, isA<desk.SendFailed>().having((f) => f.inActivity, 'inActivity', isFalse).having((f) => f.walletError?.neededFee, 'neededFee', isNotNull));
    expect((await d.wallet.transactions()).where((t) => t.slateId.isNotEmpty), hasLength(1));
  });
});
