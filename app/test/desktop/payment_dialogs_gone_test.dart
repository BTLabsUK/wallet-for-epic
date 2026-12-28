// SPDX-License-Identifier: Apache-2.0
// A lock closes every dialog and page once the call under way has ended. How that payment ended
// is then told on Unlock, whichever dialog it was made in.

import 'dart:async';

import 'package:epic_wallet/src/desktop/data/invoices.dart';
import 'package:epic_wallet/src/desktop/screens/in_person/checkout_dialog.dart';
import 'package:epic_wallet/src/desktop/screens/in_person/in_person_dialogs.dart';
import 'package:epic_wallet/src/desktop/screens/invoices/invoice_parts.dart' show IssuerName, InvButton;
import 'package:epic_wallet/src/desktop/screens/invoices/pay_dialogs.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart' show WalletError, WalletErrorKind;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'payment_gone.dart';

final _l = englishStrings;

void main() {
  group('Approve invoice', () {
    late IncomingInvoice invoice;

    Future<void> pay(WidgetTester t) async {
      await open(t, GoneWallet());
      invoice = (await t.runAsync(() => wallet.invoices()))!.waiting.firstWhere((i) => i.feeKnown);
      unawaited(showApproveInvoice(on(), invoice));
      await settle(t);
      await t.enterText(find.byType(EditableText).last, gonePassword);
      await t.tap(find.widgetWithText(InvButton, _l.deskInvPayerPay));
      await settle(t);
    }

    testWidgets('paid', (t) async {
      await pay(t);
      wallet.result = invoice.copyWith(state: PayState.delivered, txId: 77);
      await endsLocked(t);
      told(_l.invoicePaidNotice(invoice.nameIn(_l)));
      toldOnce();
      await end(t);
    });

    // Audit report 8: the block limit passed during the call, and "Paid" still showed.
    testWidgets('signed, the block limit passed meanwhile', (t) async {
      await pay(t);
      wallet.result = invoice.copyWith(state: PayState.pastTtl, txId: 77);
      await endsLocked(t);
      told(_l.deskInvPayNotInBlock);
      toldOnce();
      await end(t);
    });

    testWidgets('signed, not delivered', (t) async {
      await pay(t);
      wallet.result = invoice.copyWith(state: PayState.notDelivered, txId: 77);
      await endsLocked(t);
      told(_l.deskInvPayerNotDeliveredToast);
      toldOnce();
      await end(t);
    });

    testWidgets('failed', (t) async {
      await pay(t);
      await endsLocked(t, error: const InvoiceError(InvoiceProblem.nodeDown, 'x'));
      told(_l.deskSendFailedTitle);
      told(_l.deskInvPayerNodeDownPay);
      await end(t);
    });

    testWidgets('ended unclear', (t) async {
      await pay(t);
      await endsLocked(t, error: unclear);
      told(_l.deskErrInterruptedLock);
      expect(find.text(_l.deskSendFailedTitle), findsNothing);
      await end(t);
    });
  });

  group('Approve request file', () {
    Future<void> pay(WidgetTester t) async {
      await open(t, GoneWallet());
      const file = RequestFile(slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b1', amount: 1000, fee: 100, feeKnown: true, json: '{}', source: '/x/request.tx');
      unawaited(showApproveRequestFile(on(), file));
      await settle(t);
      await t.enterText(find.byType(EditableText).last, gonePassword);
      await t.tap(find.widgetWithText(InvButton, _l.deskInvPayerPay));
      await settle(t);
    }

    testWidgets('paid', (t) async {
      await pay(t);
      wallet.result = ReceivedFile(goneTx(posted: false), 'answer.tx.response');
      await endsLocked(t);
      told(_l.deskPaySentTitle);
      toldOnce();
      await end(t);
    });

    testWidgets('failed', (t) async {
      await pay(t);
      await endsLocked(t, error: const InvoiceError(InvoiceProblem.expired, 'x'));
      told(_l.deskSendFailedTitle);
      told(_l.reqFileEnded);
      await end(t);
    });

    testWidgets('ended unclear', (t) async {
      await pay(t);
      await endsLocked(t, error: unclear);
      told(_l.deskErrInterruptedLock);
      await end(t);
    });
  });

  for (final checkout in [false, true]) {
    group(checkout ? 'Checkout' : 'In Person pay', () {
      late FakeEpic1 fake;

      Future<void> pay(WidgetTester t) async {
        final w = GoneInPersonWallet();
        await open(t, w);
        fake = w.answers;
        if (checkout) fake.inPersonClaim = const InPersonClaim(domain: 'shop.example', key: 'aa11');
        final code = Uint8List.fromList([InPersonStage.request.index, ...List.filled(32, 7)]);
        final info = await fake.inPersonRead(code, minimumConfirmations: BigInt.from(10));
        unawaited(
          showDialog<void>(
            context: on(),
            builder: (_) => checkout ? DeskCheckoutDialog(code: code, info: info) : DeskInPersonReviewDialog(code: code, info: info),
          ),
        );
        await settle(t);
        await t.enterText(find.byKey(checkout ? deskCheckoutPasswordKey : deskInPersonPasswordKey), gonePassword);
        await t.pump();
        await t.tap(checkout ? find.byKey(deskCheckoutApproveKey) : find.text(_l.deskIpPayButton));
        await settle(t);
      }

      testWidgets('paid', (t) async {
        await pay(t);
        await endsLocked(t);
        told(_l.deskPaySentTitle);
        toldOnce();
        await end(t);
      });

      testWidgets('signed, the answer reached nobody', (t) async {
        await pay(t);
        fake.inPersonServerDown = true;
        await endsLocked(t);
        told(_l.deskInvPayerNotDeliveredToast);
        expect(find.text(_l.deskPaySentTitle), findsNothing);
        toldOnce();
        await end(t);
      });

      if (checkout) {
        testWidgets('the shop refused the answer', (t) async {
          await pay(t);
          fake.inPersonRoutes = const [
            InPersonRoutePost(route: InPersonRoute(method: 'http', value: 'https://pay.shop.example/answer'), outcome: InPersonRouteOutcome.refused, reason: 'expired'),
          ];
          await endsLocked(t);
          told(_l.deskCoRefusedTitle);
          told(_l.deskCoRefusedExpired);
          expect(find.text(_l.deskPaySentTitle), findsNothing);
          toldOnce();
          await end(t);
        });
      }

      testWidgets('failed', (t) async {
        await pay(t);
        await endsLocked(t, error: const WalletError(kind: WalletErrorKind.notEnoughFunds, message: 'x'));
        told(_l.deskSendFailedTitle);
        toldOnce();
        await end(t);
      });

      testWidgets('ended unclear', (t) async {
        await pay(t);
        await endsLocked(t, error: unclear);
        told(_l.deskErrInterruptedLock);
        expect(find.text(_l.deskSendFailedTitle), findsNothing);
        await end(t);
      });
    });
  }
}
