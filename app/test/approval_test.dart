// SPDX-License-Identifier: Apache-2.0
// Which presses are one approval: the id LEPIC takes for one payment only.
import 'package:epic_wallet/src/wallet/approval.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fee = BigInt.from(700000);

  test('one payment keeps its id through every press, also at a new fee', () {
    final approvals = Approvals();
    final first = approvals.give('1.5 to anna', maxFee: fee);
    final again = approvals.give('1.5 to anna', maxFee: fee * BigInt.two);
    expect(again.slateId, first.slateId);
    expect((first.maxFee, again.maxFee), (fee, fee * BigInt.two));
  });

  test('another amount or recipient, and a press after a payment that was made, get a new id', () {
    final approvals = Approvals();
    final ids = {approvals.give('1.5 to anna', maxFee: fee).slateId, approvals.give('2 to anna', maxFee: fee).slateId};
    approvals.ended();
    ids.add(approvals.give('2 to anna', maxFee: fee).slateId);
    expect(ids, hasLength(3));
    for (final id in ids) {
      expect(id, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    }
  });
}
