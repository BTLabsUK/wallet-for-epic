// SPDX-License-Identifier: Apache-2.0
// The one count of open payments: phone entries and desktop rows give the same answer.
import 'dart:async';

import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart' show deskTx;
import 'package:epic_wallet/src/desktop/data/models.dart' show TxMethod;
import 'package:epic_wallet/src/desktop/data/open_payments_desk.dart';
import 'package:epic_wallet/src/ui/open_payments.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show BuildContext, SizedBox;

void main() {
  test('a desktop row is open exactly when its entry is', () {
    var open = 0, closed = 0;
    for (final id in [null, 4]) {
      for (final status in TxStatus.values) {
        for (final kind in TxKind.values) {
          for (final source in TxSource.values) {
            for (final height in [null, BigInt.from(90)]) {
              for (final flow in TxFlow.values) {
                for (final cancellable in [false, true]) {
                  final e = fakeTx(key: 'k', id: id, status: status, kind: kind, source: source, blockHeight: height, flow: flow, cancellable: cancellable);
                  final row = deskTx(e, tip: 100, minConf: 10, fallbackId: -1);
                  expect(deskPaymentOpen(row), e.open, reason: '$id $status $kind $source $height $flow $cancellable');
                  e.open ? open++ : closed++;
                }
              }
            }
          }
        }
      }
    }
    expect(open, greaterThan(0));
    expect(closed, greaterThan(0));
  });

  test('the received row of a move of own coins offers no Cancel', () {
    TxEntry row(TxKind kind) => fakeTx(id: 4, kind: kind, status: TxStatus.awaitingConfirmation, transport: 'self', cancellable: true);
    expect(row(TxKind.sent).cancelOffered, isTrue);
    expect(row(TxKind.received).cancelOffered, isFalse);
  });

  test('a sealed file made for a contact is a file payment', () {
    TxMethod method(TxDelivery? delivery) =>
        deskTx(fakeTx(id: 4, kind: TxKind.sent, status: TxStatus.awaitingRecipient, transport: 'file', pairingId: 'p', delivery: delivery), tip: 100, minConf: 10, fallbackId: -1).method;
    expect(method(null), TxMethod.file);
    expect(method(TxDelivery.sent), TxMethod.epicbox);
  });

  test('counts a payment to this wallet itself once, and by pairing', () {
    final entries = [
      fakeTx(id: 1, slateId: 'self', kind: TxKind.sent, status: TxStatus.awaitingConfirmation),
      fakeTx(id: 2, slateId: 'self', key: 's:self:in', status: TxStatus.awaitingConfirmation),
      fakeTx(id: 3, slateId: 'a', kind: TxKind.sent, status: TxStatus.awaitingRecipient, pairingId: 'p'),
      fakeTx(id: 4, status: TxStatus.awaitingConfirmation, pairingId: 'q'),
      fakeTx(id: 5, status: TxStatus.awaitingConfirmation),
      // Found by a scan: cannot be cancelled here, but still open.
      fakeTx(id: 7, slateId: 'found', status: TxStatus.awaitingConfirmation, source: TxSource.restored),
      fakeTx(id: 6, slateId: 'done', status: TxStatus.confirmed, pairingId: 'p'),
    ];
    final rows = [for (final e in entries) deskTx(e, tip: 100, minConf: 10, fallbackId: -1)];
    expect(countOpenPayments(entries), 5);
    expect(countDeskOpenPayments(rows), 5);
    expect(countOpenPayments(entries, pairings: {'p'}), 1);
    expect(countDeskOpenPayments(rows, pairings: {'p', 'q'}), 2);
    expect(countOpenPayments(entries, pairings: {'other'}), 0);
  });

  testWidgets('a second press while the first one counts asks nothing', (tester) async {
    await tester.pumpWidget(const SizedBox());
    final BuildContext context = tester.element(find.byType(SizedBox));
    final counted = Completer<int?>();
    final asked = <int?>[];
    Future<bool?> press() => askWithCount(context, () => counted.future, (open) async {
      asked.add(open);
      return true;
    });
    // Both are awaited only once the count is in, so a second one that also counts fails here.
    final presses = [press(), press()];
    counted.complete(2);
    expect(await Future.wait(presses), [true, null]);
    expect(asked, [2]);
    expect(await press(), isTrue, reason: 'a press after the first one is done asks again');
  });
}
