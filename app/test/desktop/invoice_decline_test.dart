// SPDX-License-Identifier: Apache-2.0
// Decline an invoice: one that did not work says so and stays open, so nobody takes the invoice
// for declined. Post again on a paid invoice says why it was refused.
import 'package:epic_wallet/src/desktop/data/desk_errors.dart' show deskErrorText;
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/invoices/invoice_parts.dart' show InvButton;
import 'package:epic_wallet/src/desktop/screens/invoices/issuer_actions.dart' show repostRequestPayment;
import 'package:epic_wallet/src/desktop/screens/invoices/pay_dialogs.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart' show WalletError, WalletErrorKind;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;

/// Refuses each decline with [error] while one is set.
class _Wallet extends MockDeskWallet {
  _Wallet(this.error) : super(delay: Duration.zero);

  Object? error;
  int declines = 0;

  @override
  Future<void> declineInvoice(String slateId) async {
    declines++;
    if (error case final e?) throw e;
    await super.declineInvoice(slateId);
  }

  @override
  Future<void> repostRequest(String slateId) async => throw error!;
}

Future<void> _real(WidgetTester t) async {
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  for (var i = 0; i < 5; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('Post again refused for another reason than the node says that reason', (t) async {
    const error = DeskError('x', walletError: WalletError(kind: WalletErrorKind.paymentExpired, message: 'x'));
    final wallet = _Wallet(error);
    final c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(wallet)]);
    addTearDown(c.dispose);
    await t.runAsync(() => c.read(deskProvider.notifier).refresh());
    final request = (await t.runAsync(wallet.invoices))!.sent.first;
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(onPressed: () => repostRequestPayment(context, ref, request), child: const Text('post')),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('post'));
    await _real(t);
    expect(find.text(_l.deskErrNotPosted), findsOneWidget);
    expect(find.text(deskErrorText(error, _l)), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
  });

  for (final (error, says) in [
    (const InvoiceError(InvoiceProblem.invalid, 'x'), _l.deskInvFailed),
    (const InvoiceError(InvoiceProblem.nodeDown, 'x'), _l.deskInvIssuerNodeDown),
    (const InvoiceError(InvoiceProblem.alreadyAnswered, 'x'), _l.deskInvPayerAlreadyAnswered),
  ]) {
    testWidgets('a decline that failed (${error.problem.name}) says so; pressed again it declines', (t) async {
      t.view.physicalSize = const Size(1280, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final wallet = _Wallet(error);
      final c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(wallet)]);
      addTearDown(c.dispose);
      await t.runAsync(() => c.read(deskProvider.notifier).refresh());
      final invoice = (await t.runAsync(wallet.invoices))!.waiting.first;
      await t.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            theme: buildDeskTheme(Brightness.dark),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(onPressed: () => showDeclineInvoice(context, invoice), child: const Text('open')),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await _real(t);
      final decline = find.widgetWithText(InvButton, _l.invoiceDecline);
      await t.tap(decline);
      await _real(t);
      expect(wallet.declines, 1);
      expect(find.text(says), findsOneWidget);
      expect(find.text(_l.deskInvPayerDeclined), findsNothing);

      wallet.error = null;
      await t.tap(decline);
      await _real(t);
      expect(wallet.declines, 2);
      expect(decline, findsNothing);
      expect(find.text(_l.deskInvPayerDeclined), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 30));
    });
  }
}
