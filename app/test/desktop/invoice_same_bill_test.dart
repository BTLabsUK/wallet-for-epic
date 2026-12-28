// SPDX-License-Identifier: Apache-2.0
// The "same invoice paid before" warning of an invoice's review: which earlier invoices count.
import 'package:epic_wallet/src/desktop/data/invoices.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 20, 12);

IncomingInvoice _invoice(String slateId, PayState state, {bool cancelNotFinal = false}) => IncomingInvoice(
  slateId: slateId,
  senderAddress: 'esShop@epicbox.example',
  label: 'Shop',
  amount: 250000000,
  fee: 700000,
  receivedAt: _now.subtract(const Duration(hours: 2)),
  expiresAt: _now.add(const Duration(hours: 20)),
  state: state,
  answeredAt: state == PayState.waiting ? null : _now.subtract(const Duration(hours: 1)),
  cancelNotFinal: cancelNotFinal,
);

void main() {
  String? paidBefore(IncomingInvoice earlier) {
    final open = _invoice('new', PayState.waiting);
    return InvoiceBook(now: _now, toPay: [open, earlier], sent: const []).samePaidBefore(open)?.slateId;
  }

  test('a cancelled payment the sender may still finish counts as paid', () {
    expect(paidBefore(_invoice('old', PayState.cancelled, cancelNotFinal: true)), 'old');
  });

  test('a payment cancelled for good does not', () {
    expect(paidBefore(_invoice('old', PayState.cancelled)), isNull);
  });

  test('a paid one does', () {
    expect(paidBefore(_invoice('old', PayState.delivered)), 'old');
  });
}
