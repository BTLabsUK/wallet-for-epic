// SPDX-License-Identifier: Apache-2.0
// Invoices on the real LEPIC core with its mock node (test/support/core_chain.dart), through the
// phone session and the desktop adapter: the twins of the fake-only invoice cancel tests
// (lepic_issuer_test.dart, desktop/lepic_desk_invoices_test.dart, whose stand-in wallet cancels
// anything). The issuer withdraws a waiting request. The payer's cancel of an invoice it paid
// is refused (needsSpendBack): only Recover coins ends it, and then the issuer can no longer
// finish the payment. After the service says it posted, Cancel is still offered.
import 'dart:io';

import 'package:epic_wallet/src/cancel_final.dart';
import 'package:epic_wallet/src/desktop/data/models.dart' as desk;
import 'package:epic_wallet/src/history/wallet_history.dart' show WalletHistory;
import 'package:epic_wallet/src/lepic_wallet_service.dart' show LepicWalletSession;
import 'package:epic_wallet/src/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/core_chain.dart';

final _ten = epic * BigInt.from(10);

Matcher _refused(WalletErrorKind kind) => throwsA(isA<WalletError>().having((e) => e.kind, 'kind', kind));

void main() => coreTests(() {
  late CoreChain c;

  setUpAll(loadCore);
  setUp(() => c = CoreChain.start());
  tearDown(() => c.dispose());

  group('phone', () {
    test('the issuer withdraws a waiting request: it ends cancelled, and a second withdraw is refused', () async {
      final phone = await c.phone();
      final slate = await phone.session.pairing.requestFile(amount: epic);
      var issued = (await phone.session.issuedInvoice(slateId: slate.slateId))!;
      expect(issued.state, IssuedInvoiceState.waiting);
      issued = await phone.session.withdrawInvoice(slateId: slate.slateId);
      expect(issued.state, IssuedInvoiceState.withdrawn);
      expect((await phone.tx(slate.slateId)).status, TxStatus.cancelled);
      await expectLater(phone.session.withdrawInvoice(slateId: slate.slateId), _refused(WalletErrorKind.invalidArgument));
      expect((await phone.balance()).total, _ten);
    });

    // The payment page's Cancel (tx_details_screen.dart _cancel): the core marks the paid
    // invoice needsSpendBack, so cancelAsked asks Recover coins at once and never cancels.
    Future<CancelResult> pageCancel(CorePhone phone, TxEntry tx, {required void Function() asked}) => cancelAsked(
      cancel: () => fail('a paid invoice is never cancelled'),
      confirmSpendBack: () async {
        asked();
        return true;
      },
      spendBack: () => CancelFinal().recover(phone.session, tx),
      needsSpendBack: tx.needsSpendBack,
    );

    test('the payer cancels an invoice it paid: the core refuses, Recover coins spends it back, and the issuer can no longer finish it', () async {
      final phone = await c.phone();
      final issuer = await c.peer();
      final i1 = await issuer.issueInvoiceSlate(amount: epic);
      final paid = await phone.session.payRequestFile(slateJson: i1.json, amount: epic);
      var tx = await phone.tx(i1.slateId);
      expect(tx.kind, TxKind.sent);
      expect(tx.flow, TxFlow.invoice);
      expect(tx.status, TxStatus.awaitingRecipient);
      expect(tx.needsSpendBack, isTrue, reason: 'signed_invoice_payment');
      expect(tx.recoverable, isTrue);
      expect((await phone.balance(refresh: false)).locked, _ten);
      await expectLater(phone.session.cancelTransaction(txId: tx.id!), _refused(WalletErrorKind.needsSpendBack));
      await expectLater(CancelFinal().cancel(phone.session, tx), _refused(WalletErrorKind.needsSpendBack));
      // The Recover coins dialog names its fee: the locked input carries the payment's id.
      expect(await recoveryFeeOf(phone.session, tx), spendBackFee(1, 1));

      var asked = 0;
      expect(await pageCancel(phone, tx, asked: () => asked++), CancelResult.spendingBack);
      expect(asked, 1);
      var b = await phone.balance(refresh: false);
      expect(b.locked, BigInt.zero, reason: 'the spend back spends the held inputs');
      expect(b.total, allOf(lessThan(_ten), greaterThan(epic * BigInt.from(9))), reason: 'the spend back paid a fee');

      c.chain.minePushed();
      c.chain.expectInvalidPushes();
      await expectLater(issuer.finalizeAndPost(slateJson: paid.json), throwsA(anything));
      await phone.balance();
      c.chain.mine(count: BigInt.from((await phone.tx(i1.slateId)).recovery!.needed));
      b = await phone.balance();
      expect(b.total, allOf(lessThan(_ten), greaterThan(epic * BigInt.from(9))));
      tx = await phone.tx(i1.slateId);
      expect(tx.status, TxStatus.cancelled);
      expect(tx.cancelReason, CancelReason.recovered);
    });

    // The service's posted notice is its word only: with the notice kept as the session keeps
    // it (_onWalletEvent), the page still offers the core's answer, Recover coins. A file
    // invoice gets no receipt from the core's issuer, so the test records the notice.
    test('the payer cancels a paid invoice the service says it posted: Recover coins spends it back', () async {
      final history = WalletHistory.memory();
      final phone = await c.phone(history: history);
      final issuer = await c.peer();
      final i1 = await issuer.issueInvoiceSlate(amount: epic);
      await phone.session.payRequestFile(slateJson: i1.json, amount: epic);
      // As _onWalletEvent records a posted notice for a payment with no reply record.
      await history.putPaidInvoice(i1.slateId, InvoiceStatus.posted, kernelExcess: '09abc');
      expect((await phone.session.paidInvoice(slateId: i1.slateId))!.status, InvoiceStatus.posted);
      final tx = await phone.tx(i1.slateId);
      expect(tx.status, TxStatus.awaitingRecipient, reason: 'the node has not seen it');
      expect(tx.cancelOffered, isTrue);
      expect(tx.needsSpendBack, isTrue);
      var asked = 0;
      expect(await pageCancel(phone, tx, asked: () => asked++), CancelResult.spendingBack);
      expect(asked, 1);
      expect((await phone.balance(refresh: false)).locked, BigInt.zero);
    });
  });

  group('desktop', () {
    test('the issuer withdraws a request saved as a file: its payment row ends cancelled', () async {
      final d = await c.desk();
      final made = await d.wallet.requestFile(amount: epic.toInt());
      await d.wallet.withdrawRequest(made.slateId);
      // Read right as Withdraw returns, the row can still say waiting: the reload the issuer
      // event started is newer and wins (lepic_desk_wallet.dart _reload). A refresh settles it.
      await d.wallet.syncNow();
      expect((await d.tx(made.slateId)).state, desk.TxState.cancelled);
    });

    // The payment page's Cancel: cancelTx through cancelAsked (tx_detail.dart), a spend back
    // confirmed when the core asks for one. With the row's needsSpendBack it asks at once.
    Future<CancelResult> pageCancel(CoreDesk d, desk.Tx row) => cancelAsked(
      cancel: () => d.wallet.cancelTx(row.id),
      confirmSpendBack: () async => true,
      spendBack: () => d.wallet.recoverTx(row.id),
      needsSpendBack: row.needsSpendBack,
    );

    Matcher refusedNeedsSpendBack() =>
        throwsA(isA<desk.DeskError>().having((e) => e.walletError?.kind, 'kind', WalletErrorKind.needsSpendBack));

    test('the payer cancels an invoice it paid by file, from its page: the core refuses, Recover coins spends it back', () async {
      final d = await c.desk();
      final issuer = await c.peer();
      final i1 = await issuer.issueInvoiceSlate(amount: epic);
      final path = '${d.files}/request-${i1.slateId}.slatepack.json';
      await File(path).writeAsString(i1.json);
      final file = (await d.wallet.readRequestFile(path))!;
      expect(file.amount, epic.toInt());
      await d.wallet.payRequestFile(file, password: corePassword);
      final row = await d.tx(i1.slateId);
      expect(row.state, desk.TxState.waitingRecipient);
      // Inside its first day, before any receipt: the page's Cancel is offered.
      final paid = (await d.wallet.invoices()).toPay.singleWhere((i) => i.slateId == i1.slateId);
      expect(paid.servicePosted, isFalse);
      expect(paid.state.cancellable, isTrue, reason: '${paid.state}');
      expect(row.needsSpendBack, isTrue, reason: 'signed_invoice_payment');
      expect(row.recoverable, isTrue);
      await expectLater(d.wallet.cancelTx(row.id), refusedNeedsSpendBack());
      expect(await pageCancel(d, row), CancelResult.spendingBack);
      expect((await d.tx(i1.slateId)).recovery, isNotNull);
      // A recovery stored: Cancel is refused as before, nothing cancels it plainly.
      await expectLater(d.wallet.cancelTx(row.id), throwsA(isA<desk.DeskError>()));
    });

    // As the phone twin: the service's posted notice is its word only. Recorded as the session
    // records it (_onWalletEvent), the row says so and Cancel still goes to the core.
    test('the payer cancels a paid invoice the service says it posted: Recover coins spends it back', () async {
      final d = await c.desk();
      final issuer = await c.peer();
      final i1 = await issuer.issueInvoiceSlate(amount: epic);
      final path = '${d.files}/request-${i1.slateId}.slatepack.json';
      await File(path).writeAsString(i1.json);
      await d.wallet.payRequestFile((await d.wallet.readRequestFile(path))!, password: corePassword);
      final session = d.wallet.openSession as LepicWalletSession;
      await session.history.putPaidInvoice(i1.slateId, InvoiceStatus.posted, kernelExcess: '09abc');
      final paid = (await d.wallet.invoices()).toPay.singleWhere((i) => i.slateId == i1.slateId);
      expect(paid.servicePosted, isTrue);
      expect(paid.state.cancellable, isTrue, reason: 'the node has not seen it: ${paid.state}');
      final row = await d.tx(i1.slateId);
      expect(row.state, desk.TxState.waitingRecipient);
      expect(row.needsSpendBack, isTrue);
      expect(await pageCancel(d, row), CancelResult.spendingBack);
      expect((await d.tx(i1.slateId)).recovery, isNotNull);
    });
  });
});
