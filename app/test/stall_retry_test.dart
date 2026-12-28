// SPDX-License-Identifier: Apache-2.0
// When a paid invoice reads Stalled (stall_retry.dart), the same on phone and desktop.
import 'package:epic_wallet/src/stall_retry.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

final _t0 = DateTime(2026, 10, 24, 3);

// A service's invoice, paid over Epicbox: the answer goes back to its address.
TxEntry _invoicePayment(String slateId, {bool forAnyone = false}) => fakeTx(
  key: 's:$slateId',
  id: 19,
  slateId: slateId,
  kind: TxKind.sent,
  status: TxStatus.awaitingRecipient,
  createdAtUnix: _t0.millisecondsSinceEpoch ~/ 1000,
  flow: TxFlow.invoice,
  counterparty: forAnyone ? null : 'esIssuer@epicbox.epiccash.com',
);

void main() {
  test('a paid invoice nobody posted reads Stalled after 20 minutes', () {
    final tx = _invoicePayment('0a9b35d2');
    expect(invoicePaymentStalled(tx, _t0.add(const Duration(minutes: 19))), isFalse);
    expect(invoicePaymentStalled(tx, _t0.add(stalledAfter)), isTrue);
  });

  test('never Stalled once its delivery is known to have failed or its issuer posted it', () {
    TxEntry paid({TxDelivery? delivery, bool issuerPosted = false}) => fakeTx(
      slateId: '0a9b35d2',
      kind: TxKind.sent,
      status: TxStatus.awaitingRecipient,
      createdAtUnix: _t0.millisecondsSinceEpoch ~/ 1000,
      flow: TxFlow.invoice,
      counterparty: 'esIssuer@epicbox.epiccash.com',
      delivery: delivery,
      issuerPosted: issuerPosted,
    );
    final later = _t0.add(const Duration(hours: 1));
    expect(invoicePaymentStalled(paid(delivery: TxDelivery.sent), later), isTrue);
    expect(invoicePaymentStalled(paid(delivery: TxDelivery.failed), later), isFalse);
    expect(invoicePaymentStalled(paid(delivery: TxDelivery.sent, issuerPosted: true), later), isFalse);
  });

  test('a paid request for anyone (QR or file) waits for whoever asked: never Stalled', () {
    final tx = _invoicePayment('7c41e0aa', forAnyone: true);
    expect(invoicePaymentWaiting(tx), isFalse);
    expect(requestAnswerWaiting(tx), isTrue);
    expect(invoicePaymentStalled(tx, _t0.add(const Duration(hours: 5))), isFalse);
    expect(requestAnswerWaiting(_invoicePayment('0a9b35d2')), isFalse, reason: 'a service invoice');
  });
}
