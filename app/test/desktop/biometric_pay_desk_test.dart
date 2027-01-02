// SPDX-License-Identifier: Apache-2.0
// The password Touch ID or Windows Hello hands over pays in each payment dialog, and the dialog's
// field stays empty: nothing there for the eye or Undo to show. The other dialogs: send_password_test,
// epic1_desk_test, contact_trust_desk_test.
import 'dart:async';

import 'package:epic_wallet/src/desktop/data/invoices.dart';
import 'package:epic_wallet/src/desktop/screens/in_person/checkout_dialog.dart';
import 'package:epic_wallet/src/desktop/screens/in_person/in_person_dialogs.dart';
import 'package:epic_wallet/src/desktop/screens/invoices/pay_dialogs.dart';
import 'package:epic_wallet/src/epic1.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'payment_gone.dart';
import 'review_password.dart';

class _Invoices extends GoneWallet {
  final passwords = <String?>[];

  @override
  Future<IncomingInvoice> payInvoice(String slateId, {required int amount, required String? password, BigInt? maxFee}) {
    passwords.add(password);
    return super.payInvoice(slateId, amount: amount, password: password, maxFee: maxFee);
  }
}

void main() {
  testWidgets('an invoice', (t) async {
    final w = _Invoices();
    await open(t, w);
    final invoice = (await t.runAsync(() => w.invoices()))!.waiting.firstWhere((i) => i.feeKnown);
    unawaited(showApproveInvoice(on(), invoice));
    await settle(t);
    payByBiometric(t, gonePassword);
    await settle(t);
    expect(w.passwords, [gonePassword]);
    w.result = invoice.copyWith(state: PayState.delivered, txId: 77);
    await endsLocked(t);
    await end(t);
  });

  for (final kind in ['checkout', 'In Person pay', 'In Person code']) {
    testWidgets(kind, (t) async {
      final w = GoneInPersonWallet();
      await open(t, w);
      if (kind == 'checkout') w.answers.inPersonClaim = const InPersonClaim(domain: 'shop.example', key: 'aa11');
      w.answers.holdsCode = true;
      final code = Uint8List.fromList([InPersonStage.request.index, ...List.filled(32, 7)]);
      final info = await w.answers.inPersonRead(code, minimumConfirmations: BigInt.from(10));
      unawaited(
        showDialog<void>(
          context: on(),
          builder: (_) => switch (kind) {
            'checkout' => DeskCheckoutDialog(code: code, info: info),
            'In Person pay' => DeskInPersonReviewDialog(code: code, info: info),
            _ => const DeskInPersonCodeDialog(stage: InPersonStage.send),
          },
        ),
      );
      await settle(t);
      if (kind == 'In Person code') await t.enterText(find.byKey(deskInPersonAmountKey), '1.5');
      await settle(t);
      payByBiometric(t, 'wrong');
      await settle(t);
      expect(w.started, isFalse, reason: 'the wallet checks it');
      payByBiometric(t, gonePassword);
      await settle(t);
      await endsLocked(t);
      await end(t);
    });
  }
}
