// SPDX-License-Identifier: Apache-2.0
// The automatic retries phone and desktop share (stall_retry.dart): a paid invoice's answer is
// sent again a few times, and reads Stalled after that. A finished payment the chain has not
// taken is the core's to post again, on refresh. Nothing cancels.
import 'package:epic_wallet/src/stall_retry.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

final _t0 = DateTime(2026, 10, 24, 3);
int _unix(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

TxEntry _finished({
  required String key,
  bool repostable = false,
  bool request = false,
}) => fakeTx(
  key: key,
  id: key.hashCode & 0xffff,
  slateId: key,
  kind: request ? TxKind.received : TxKind.sent,
  status: TxStatus.awaitingConfirmation,
  createdAtUnix: _unix(_t0),
  kernelExcess: '08abc',
  repostable: repostable,
  flow: request ? TxFlow.invoice : TxFlow.payment,
);

// A service's invoice, paid over Epicbox: the answer goes back to its address.
TxEntry _invoicePayment(String slateId, {bool forAnyone = false}) => fakeTx(
  key: 's:$slateId',
  id: 19,
  slateId: slateId,
  kind: TxKind.sent,
  status: TxStatus.awaitingRecipient,
  createdAtUnix: _unix(_t0),
  flow: TxFlow.invoice,
  counterparty: forAnyone ? null : 'esIssuer@epicbox.epiccash.com',
);

void main() {
  test('a finished payment off the chain is never posted again by the app: the core does it', () async {
    final session = FakeWalletSession(
      transactions: [
        _finished(key: 'refused', repostable: true),
        _finished(key: 'posted'),
        _finished(key: 'paid-request', request: true),
      ],
    );
    final retry = StallRetry();
    for (final m in [0, 1, 4, 14, 44, 600]) {
      expect(await retry.run(session, session.transactionsValue, _t0.add(Duration(minutes: m))), isFalse);
    }
    expect(session.repostedKeys, isEmpty);
  });

  test('a paid invoice\'s answer goes again a few times, then it reads Stalled', () async {
    final tx = _invoicePayment('0a9b35d2');
    final session = FakeWalletSession(transactions: [tx]);
    session.paidInvoicesValue['0a9b35d2'] = PaidInvoice(
      slateId: '0a9b35d2',
      senderAddress: 'esIssuer@epicbox.epiccash.com',
      amount: BigInt.from(5000000),
      status: InvoiceStatus.replied,
      txId: 19,
    );
    final retry = StallRetry();
    Future<bool> at(Duration d) =>
        retry.run(session, session.transactionsValue, _t0.add(d));

    expect(await at(const Duration(minutes: 1)), isFalse);
    expect(await at(const Duration(minutes: 2)), isTrue);
    expect(await at(const Duration(minutes: 6)), isFalse);
    expect(await at(const Duration(minutes: 7)), isTrue);
    expect(await at(const Duration(minutes: 17)), isTrue);
    expect(await at(const Duration(hours: 3)), isFalse, reason: 'three tries, then it stops');
    expect(session.deliveredReplies, ['0a9b35d2', '0a9b35d2', '0a9b35d2']);

    expect(invoicePaymentStalled(tx, _t0.add(const Duration(minutes: 19))), isFalse);
    expect(invoicePaymentStalled(tx, _t0.add(stalledAfter)), isTrue);
    final posted = answerResendWaits.fold(Duration.zero, (a, b) => a + b);
    expect(posted < stalledAfter, isTrue, reason: 'the resends run before it reads Stalled');
  });

  test('a paid request for anyone (QR or file) waits for whoever asked: never resent, never Stalled', () async {
    final tx = _invoicePayment('7c41e0aa', forAnyone: true);
    final session = FakeWalletSession(transactions: [tx]);
    final retry = StallRetry();
    for (final m in [1, 2, 7, 17, 60]) {
      expect(await retry.run(session, session.transactionsValue, _t0.add(Duration(minutes: m))), isFalse);
    }
    expect(session.deliveredReplies, isEmpty);
    expect(invoicePaymentWaiting(tx), isFalse);
    expect(requestAnswerWaiting(tx), isTrue);
    expect(invoicePaymentStalled(tx, _t0.add(const Duration(hours: 5))), isFalse);
    expect(requestAnswerWaiting(_invoicePayment('0a9b35d2')), isFalse, reason: 'a service invoice');
  });
}
