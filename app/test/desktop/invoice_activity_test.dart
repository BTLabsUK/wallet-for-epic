// SPDX-License-Identifier: Apache-2.0
// Invoices in Activity on the mock: a row reads "Unpaid" only while the
// invoice waits for its payer; the details of a waiting one say Unpaid by the big amount; a
// Open in Invoices opens every invoice transaction on its tab, selected.
import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/data/invoice_state.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/invoices/invoice_parts.dart';
import 'package:epic_wallet/src/desktop/screens/invoices/issue_tab.dart';
import 'package:epic_wallet/src/desktop/screens/invoices/pay_tab.dart';
import 'package:epic_wallet/src/desktop/screens/invoices/tx_invoice_block.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show deliveryWord, englishStrings;
import 'package:epic_wallet/src/models.dart' show TxDelivery;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

/// Activity on [api], with [arg] (a transaction id selects it).
Future<void> _open(WidgetTester tester, MockDeskWallet api, {Object? arg, Size size = const Size(1280, 800)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(api)], retry: (_, _) => null);
  addTearDown(container.dispose);
  await tester.runAsync(() async {
    await container.read(deskProvider.notifier).refresh();
  });
  container.read(deskNavProvider.notifier).reset(DeskRoute.activity, arg);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const DeskApp()));
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> _tapOpen(WidgetTester tester) async {
  final open = find.text('Open in Invoices');
  await tester.ensureVisible(open);
  await tester.tap(open);
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// The row opened from Activity.
final _selected = find.byWidgetPredicate((w) => w is InvReveal && w.selected);

Iterable<String> _labels(WidgetTester tester) =>
    tester.widgetList<Semantics>(find.byType(Semantics)).map((s) => s.properties.label ?? '').where((l) => l.isNotEmpty);

void main() {
  testWidgets('a row reads Unpaid only while the issued invoice waits', (tester) async {
    final api = MockDeskWallet(delay: Duration.zero);
    final book = (await tester.runAsync(api.invoices))!;
    final waiting = book.sent.firstWhere((r) => r.state == RequestState.waiting);
    final paid = book.sent.firstWhere((r) => r.state == RequestState.confirming);
    await _open(tester, api);
    final labels = _labels(tester).toList();
    expect(labels.where((l) => l.startsWith('Unpaid ${formatEpic(waiting.amount)}\u00a0EPIC')), hasLength(1));
    expect(labels.where((l) => l.startsWith('Unpaid ${formatEpic(paid.amount)}\u00a0EPIC')), isEmpty, reason: labels.join('\n'));
    expect(labels.where((l) => l.startsWith('Invoice ${formatEpic(paid.amount)}\u00a0EPIC')), hasLength(1));
  });

  testWidgets('the details of a waiting issued invoice say Unpaid by the amount', (tester) async {
    final api = MockDeskWallet(delay: Duration.zero);
    final book = (await tester.runAsync(api.invoices))!;
    final waiting = book.sent.firstWhere((r) => r.state == RequestState.waiting);
    await _open(tester, api, arg: waiting.txId);
    expect(find.byType(TxInvoiceBlock), findsOneWidget);
    // The row's caption and the details' caption.
    expect(find.text(_l.deskInvUnpaid), findsNWidgets(2));
  });

  testWidgets('Open in Invoices on a paid invoice waiting to post: Pay tab, under Paid, selected', (tester) async {
    final api = MockDeskWallet(delay: Duration.zero);
    for (final w in (await tester.runAsync(api.invoices))!.waiting) {
      await tester.runAsync(() => api.payInvoice(w.slateId, amount: w.amount, password: 'pass'));
    }
    final book = (await tester.runAsync(api.invoices))!;
    final delivered = book.toPay.lastWhere((i) => i.state == PayState.delivered && !i.servicePosted);
    expect(book.needsAction.where((i) => i.slateId == delivered.slateId), isEmpty, reason: 'To pay does not list it');
    await _open(tester, api, arg: delivered.txId, size: const Size(1920, 1000));
    await _tapOpen(tester);
    expect(find.byType(TxInvoiceBlock), findsNothing);
    expect(find.byType(PayTab), findsOneWidget);
    expect(find.text('Paid'), findsOneWidget);
    expect(_selected, findsOneWidget);
    expect(find.descendant(of: _selected, matching: find.text(delivered.label)), findsOneWidget);
    expect(find.text('No invoices are waiting'), findsNothing, reason: 'never an empty tab');
  });

  // a reply that reached a relay the service never reads leaves the payment waiting
  // to post with its coins locked. Its details offer Send again; Cancel is the page's, at once.
  testWidgets('a paid invoice waiting to post offers Send again, which sends the reply again', (tester) async {
    final api = _Resends();
    for (final w in (await tester.runAsync(api.invoices))!.waiting) {
      await tester.runAsync(() => api.payInvoice(w.slateId, amount: w.amount, password: 'pass'));
    }
    final book = (await tester.runAsync(api.invoices))!;
    final delivered = book.toPay.lastWhere((i) => i.state == PayState.delivered && !i.servicePosted);
    await _open(tester, api, arg: delivered.txId, size: const Size(1920, 1000));
    expect(find.byType(TxInvoiceBlock), findsOneWidget);
    expect(find.text(_l.invoiceDetailsResendHelp(delivered.label)), findsOneWidget);
    expect(find.text(_l.deskTxCancelOutgoingAction), findsOneWidget, reason: 'one Cancel, the page\'s');
    final again = find.descendant(of: find.byType(TxInvoiceBlock), matching: find.text('Send again'));
    await tester.ensureVisible(again);
    await tester.tap(again);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(api.resent, [delivered.slateId]);
  });

  testWidgets('Recover coins on a paid invoice: its page says so at once, with no Retry or Cancel payment', (tester) async {
    final api = MockDeskWallet(delay: Duration.zero);
    final waiting = (await tester.runAsync(api.invoices))!.waiting.first;
    api.proto.net = ProtoNet.relayDown;
    await tester.runAsync(() => api.payInvoice(waiting.slateId, amount: waiting.amount, password: 'pass'));
    final paid = (await tester.runAsync(api.invoices))!.toPay.firstWhere((i) => i.slateId == waiting.slateId);
    expect(paid.state, PayState.notDelivered);
    await _open(tester, api, arg: paid.txId, size: const Size(1920, 1000));
    final block = find.byType(TxInvoiceBlock);
    expect(find.descendant(of: block, matching: find.text(_l.invoiceRetry)), findsOneWidget);
    final desk = ProviderScope.containerOf(tester.element(block)).read(deskProvider.notifier);
    await tester.runAsync(() => desk.recoverTx(paid.txId!));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(find.descendant(of: block, matching: find.text(_l.txStatusRecovering)), findsOneWidget);
    expect(find.descendant(of: block, matching: find.text(_l.invoiceRetry)), findsNothing);
    expect(find.text(_l.deskTxCancelOutgoingAction), findsNothing);
    expect(find.text(_l.txDetailsRecoveryWaiting), findsOneWidget);
  });

  // The review of an invoice paid already says where the payment stands, as its page does.
  testWidgets('a paid invoice not delivered: one sentence, on the review too', (tester) async {
    late String text;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
      final i = MockDeskWallet(delay: Duration.zero).proto.toPay.first.copyWith(state: PayState.notDelivered);
      text = deskInvoiceEndedText(context, i, 10);
      expect(text, _l.invoiceDetailsReplyFailed(i.nameIn(_l)));
      return const SizedBox();
    })));
    expect(text, isNotEmpty);
  });

  testWidgets('Open in Invoices on an issued invoice: Issue tab, selected', (tester) async {
    final api = MockDeskWallet(delay: Duration.zero);
    final book = (await tester.runAsync(api.invoices))!;
    // The last row, not the one Issue selects by itself.
    final issued = book.sent.lastWhere((r) => r.state == RequestState.expired);
    await _open(tester, api, arg: issued.txId, size: const Size(1920, 1000));
    expect(find.byType(TxInvoiceBlock), findsOneWidget);
    await _tapOpen(tester);
    expect(find.byType(TxInvoiceBlock), findsNothing);
    expect(find.byType(IssueTab), findsOneWidget);
    expect(_selected, findsOneWidget);
    expect(find.descendant(of: _selected, matching: find.text(payerOf(issued))), findsOneWidget);
  });

  testWidgets('Open in Invoices on a withdrawn payment opens it among the payments to settle', (tester) async {
    final api = MockDeskWallet(delay: Duration.zero);
    for (final w in (await tester.runAsync(api.invoices))!.waiting) {
      await tester.runAsync(() => api.payInvoice(w.slateId, amount: w.amount, password: 'pass'));
    }
    var book = (await tester.runAsync(api.invoices))!;
    final delivered = book.toPay.lastWhere((i) => i.state == PayState.delivered && !i.servicePosted);
    // Wide enough for the test font's "Withdrawn after paying" tag.
    await _open(tester, api, arg: delivered.txId, size: const Size(1920, 1000));
    expect(find.byType(TxInvoiceBlock), findsOneWidget);

    api.proto.serviceWithdraws();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    book = (await tester.runAsync(api.invoices))!;
    final withdrawn = book.toPay.singleWhere((i) => i.state == PayState.withdrawnAfterPay);
    expect(withdrawn.slateId, delivered.slateId);
    await _tapOpen(tester);
    expect(find.byType(TxInvoiceBlock), findsNothing);
    expect(_selected, findsOneWidget);
    expect(find.text('${withdrawn.label} withdrew an invoice you paid'), findsOneWidget);
    // The notice opens the payment's page, which has the one Cancel.
    expect(find.descendant(of: _selected, matching: find.text(_l.deskInvPayerView)), findsOneWidget);
    expect(find.text('Cancel payment'), findsNothing);
  });

  // The service's posted notice is its word: a label, never Posted, and Cancel stays.
  testWidgets('a paid invoice the service says it posted: its report as a label, with Cancel', (tester) async {
    final api = MockDeskWallet(delay: Duration.zero);
    final book = (await tester.runAsync(api.invoices))!;
    final said = book.toPay.singleWhere((i) => i.servicePosted);
    expect(said.state, PayState.delivered, reason: 'the notice never moves the payment');
    await _open(tester, api, arg: said.txId, size: const Size(1920, 1000));
    expect(find.byType(TxInvoiceBlock), findsOneWidget);
    expect(find.text(_l.invoiceDetailsPosted(said.label)), findsOneWidget);
    expect(find.text(_l.deskTxCancelOutgoingAction), findsOneWidget);
    expect(find.text(_l.deskTxSendAgain), findsNothing);
  });

  testWidgets('past its time or withdrawn: Delivered is a done step only for a payment the mailbox took', (tester) async {
    for (final state in [PayState.pastTtl, PayState.withdrawnAfterPay]) {
      for (final delivery in [TxDelivery.waiting, TxDelivery.uncertain, TxDelivery.sent]) {
        final api = _Mailed(state, delivery);
        final paid = (await tester.runAsync(api.invoices))!.toPay.singleWhere((i) => i.pairingId == 'mailed');
        await _open(tester, api, arg: paid.txId, size: const Size(1920, 1000));
        expect(find.text(_l.reqTlDelivered), findsOneWidget);
        // The step says it in the words of the Delivery row.
        for (final open in [TxDelivery.waiting, TxDelivery.uncertain]) {
          expect(find.text(deliveryWord(_l, open)), delivery == open ? findsNWidgets(2) : findsNothing, reason: '$state, $delivery');
        }
        await tester.pumpWidget(const SizedBox());
      }
    }
  });

  // An invoice paid by file or QR code names no one: the unknown requester in every sentence,
  // the requester's word as the label, and no empty Billed by row.
  testWidgets('a paid invoice with no name: the unknown requester, never an empty name', (tester) async {
    final api = _Unnamed();
    final book = (await tester.runAsync(api.invoices))!;
    final said = book.toPay.singleWhere((i) => i.servicePosted);
    expect(said.label, isEmpty);
    await _open(tester, api, arg: said.txId, size: const Size(1920, 1000));
    expect(find.byType(TxInvoiceBlock), findsOneWidget);
    final who = _l.invoiceUnknownRequester;
    expect(find.text(_l.invoiceDetailsPosted(who)), findsOneWidget);
    expect(find.text(_l.txStatusRequesterPosted), findsWidgets);
    expect(find.text(_l.deskInvPaySaysPosted('')), findsNothing);
    expect(find.text(_l.deskInvActBilledBy), findsNothing);
    // The row and the page title.
    expect(find.text(_l.deskInvActFrom(who)), findsWidgets);
    expect(find.text(_l.deskInvActFrom(_l.deskTxUnknownRecipient)), findsNothing);
  });
}

/// The mock with its service-posted invoice paid by file: no name, no address.
class _Unnamed extends MockDeskWallet {
  _Unnamed() : super(delay: Duration.zero);

  IncomingInvoice _blank(IncomingInvoice i) => !i.servicePosted
      ? i
      : IncomingInvoice(
          slateId: i.slateId,
          senderAddress: '',
          label: '',
          reference: i.reference,
          amount: i.amount,
          fee: i.fee,
          feeKnown: i.feeKnown,
          receivedAt: i.receivedAt,
          expiresAt: i.expiresAt,
          state: i.state,
          message: i.message,
          confirmations: i.confirmations,
          txId: i.txId,
          answeredAt: i.answeredAt,
          kernel: i.kernel,
          servicePosted: true,
          cancelNotFinal: i.cancelNotFinal,
        );

  InvoiceBook _strip(InvoiceBook b) => InvoiceBook(
    now: b.now,
    toPay: [for (final i in b.toPay) _blank(i)],
    sent: b.sent,
    expiry: b.expiry,
    lastCheck: b.lastCheck,
    check: b.check,
    checkProblem: b.checkProblem,
  );

  @override
  Future<InvoiceBook> invoices() async => _strip(await super.invoices());

  @override
  Future<InvoiceBook> checkInvoices() async => _strip(await super.checkInvoices());

  @override
  Future<List<Tx>> transactions() async {
    final ids = {for (final i in proto.book().toPay) if (i.servicePosted) i.txId};
    return [for (final t in await super.transactions()) ids.contains(t.id) ? t.withManual(counterparty: '', contactName: null) : t];
  }
}

/// The mock with its service-posted invoice paid through a contact's mailbox instead, in [state]
/// with the post of its answer at [delivery].
class _Mailed extends MockDeskWallet {
  _Mailed(this.state, this.delivery) : super(delay: Duration.zero);

  final PayState state;
  final TxDelivery delivery;

  @override
  Future<InvoiceBook> invoices() async {
    final b = await super.invoices();
    return InvoiceBook(
      now: b.now,
      toPay: [
        for (final i in b.toPay)
          if (!i.servicePosted)
            i
          else
            IncomingInvoice(
              slateId: i.slateId,
              senderAddress: '',
              label: i.label,
              pairingId: 'mailed',
              amount: i.amount,
              fee: i.fee,
              receivedAt: i.receivedAt,
              expiresAt: i.expiresAt,
              state: state,
              txId: i.txId,
              answeredAt: i.answeredAt,
            ),
      ],
      sent: b.sent,
    );
  }

  @override
  Future<List<Tx>> transactions() async {
    final id = proto.book().toPay.singleWhere((i) => i.servicePosted).txId;
    return [
      for (final t in await super.transactions())
        if (t.id != id)
          t
        else
          Tx(
            id: t.id,
            slateId: t.slateId,
            direction: t.direction,
            state: TxState.waitingRecipient,
            method: t.method,
            amount: t.amount,
            fee: t.fee,
            created: t.created,
            cancellable: t.cancellable,
            flow: TxFlow.invoice,
            delivery: delivery,
            openDelivery: delivery == TxDelivery.sent ? null : delivery,
          ),
    ];
  }
}

/// The mock, recording each reply sent again.
class _Resends extends MockDeskWallet {
  _Resends() : super(delay: Duration.zero);

  final resent = <String>[];

  @override
  Future<IncomingInvoice> retryInvoiceReply(String slateId) {
    resent.add(slateId);
    return super.retryInvoiceReply(slateId);
  }
}
