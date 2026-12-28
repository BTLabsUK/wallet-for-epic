// SPDX-License-Identifier: Apache-2.0
// Payment requests by file on the desktop (DESIGN §3.2, §3.3), on the mock wallet: the request
// form's "Anyone, with a file or a QR code" and its created view (Save as file, Show QR code,
// Done), and Import reading a request file into its Review, paying it behind the password and
// saving the answer.
import 'package:epic_wallet/src/desktop/data/files.dart';
import 'package:epic_wallet/src/desktop/data/history_files.dart';
import 'package:epic_wallet/src/desktop/data/invoices.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/invoices/invoice_parts.dart' show InvButton;
import 'package:epic_wallet/src/desktop/screens/invoices/issue_invoice_screen.dart';
import 'package:epic_wallet/src/desktop/screens/invoices/issue_tab.dart' show RequestDetail;
import 'package:epic_wallet/src/desktop/screens/invoices/review_screen.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/file_panels.dart' show FileChip;
import 'package:epic_wallet/src/desktop/screens/transfer/import_tx_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';


final _l = englishStrings;
late ProviderContainer _c;
late MockDeskWallet _mock;
late MockDeskHistoryFiles _saves;

/// The payer's answer arrives while the withdrawal runs: the wallet refuses it.
class _AnsweredWallet extends MockDeskWallet {
  _AnsweredWallet() : super(delay: Duration.zero);

  bool answered = false;

  @override
  Future<void> withdrawRequest(String slateId) async {
    answered = true;
    throw const InvoiceError(InvoiceProblem.alreadyAnswered, 'x');
  }

  @override
  Future<InvoiceBook> invoices() async {
    final book = await super.invoices();
    return answered ? InvoiceBook(now: book.now, toPay: book.toPay, sent: [for (final r in book.sent) r.byFile ? r.copyWith(state: RequestState.confirming) : r]) : book;
  }
}

class _PickRequest implements DeskFiles {
  @override
  Future<String?> pickSlate({required String title}) async => '/home/alex/mail/request-12.5.slate';

  @override
  Future<List<PickedSlate>> pickSlates({required String title}) async => const [];
}

/// Lets real async work run between frames; the mock answers without a delay.
Future<void> _real(WidgetTester tester, [int rounds = 5]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> _open(WidgetTester tester, Widget screen, {bool requestFiles = true, MockDeskWallet? wallet}) async {
  tester.view.physicalSize = const Size(1280, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _mock = (wallet ?? MockDeskWallet(delay: Duration.zero))..supportsRequestFiles = requestFiles;
  _saves = MockDeskHistoryFiles();
  _c = ProviderContainer(
    overrides: [
      deskApiProvider.overrideWithValue(_mock),
      deskHistoryFilesProvider.overrideWithValue(_saves),
      deskFilesProvider.overrideWithValue(_PickRequest()),
    ],
  );
  addTearDown(_c.dispose);
  await tester.runAsync(() => _c.read(deskProvider.notifier).refresh());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: _c,
      child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: Scaffold(body: screen)),
    ),
  );
  await _real(tester);
}

/// Picks "Anyone, with a file or a QR code" under To (the mock has a contact that pays requests).
Future<void> _toFile(WidgetTester tester) async {
  await tester.tap(find.byType(ESelect<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(_l.reqToFile).last);
  await tester.pumpAndSettle();
}

/// Fills the form for anyone with [amount] and presses Create invoice.
Future<void> _create(WidgetTester tester, String amount) async {
  await _toFile(tester);
  await tester.enterText(find.descendant(of: find.widgetWithText(EField, _l.deskInvIssuerAmount), matching: find.byType(EditableText)), amount);
  await tester.pump();
  await tester.tap(find.byKey(deskRequestCreateKey));
  await _real(tester, 10);
}

void main() {
  setUpAll(initializeDateFormatting);

  group('request form', () {
    testWidgets('Create invoice for anyone: the created view says so, saves nothing by itself, and the request waits By file', (tester) async {
      await _open(tester, const IssueInvoiceScreen());
      expect(find.byKey(deskRequestCreateKey), findsNothing);
      await _toFile(tester);
      expect(find.text(_l.reqToFile), findsWidgets);
      expect(find.widgetWithText(InvButton, _l.reqCreate), findsOneWidget);
      await tester.enterText(find.descendant(of: find.widgetWithText(EField, _l.deskInvIssuerAmount), matching: find.byType(EditableText)), '42.5');
      await tester.pump();
      await tester.tap(find.byKey(deskRequestCreateKey));
      await _real(tester, 10);
      expect(find.byKey(deskRequestFileDoneKey), findsOneWidget);
      expect(find.text(_l.reqCreatedTitle), findsOneWidget);
      expect(find.text(_l.reqCreatedLead), findsOneWidget);
      expect(find.text(_l.deskInvUnpaid), findsOneWidget);
      // The two ways to hand it over, each with its own button; nothing is saved until one is pressed.
      expect(find.text(_l.reqHandFile), findsOneWidget);
      expect(find.text(_l.reqHandQr), findsOneWidget);
      expect(find.widgetWithText(InvButton, _l.reqSaveFile), findsOneWidget);
      expect(find.widgetWithText(InvButton, _l.qrShow), findsOneWidget);
      expect(_saves.saved, isEmpty);
      expect(find.text(_l.deskInvIssuerAnother), findsOneWidget);
      final sent = (await tester.runAsync(_mock.invoices))!.sent.where((r) => r.byFile).toList();
      expect(sent, hasLength(1));
      expect(sent.single.amount, 4250000000);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Save as file saves the .tx and shows it under the File row', (tester) async {
      await _open(tester, const IssueInvoiceScreen());
      await _create(tester, '42.5');
      expect(find.byType(FileChip), findsNothing);
      await tester.tap(find.byKey(deskRequestSaveFileKey));
      await _real(tester);
      expect(_saves.saved.single, endsWith('.tx'));
      expect(find.byType(FileChip), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a save dialog closed leaves the File row as it was', (tester) async {
      await _open(tester, const IssueInvoiceScreen());
      await _create(tester, '1');
      _saves.saves.add(null);
      await tester.tap(find.byKey(deskRequestSaveFileKey));
      await _real(tester);
      expect(_saves.saved, isEmpty);
      expect(find.byType(FileChip), findsNothing);
      await tester.tap(find.byKey(deskRequestSaveFileKey));
      await _real(tester);
      expect(_saves.saved, hasLength(1));
      expect(find.byType(FileChip), findsOneWidget);
    });

    testWidgets('Show QR code opens the invoice as a QR code with Scan the answer', (tester) async {
      await _open(tester, const IssueInvoiceScreen());
      await _create(tester, '1');
      await tester.tap(find.byKey(deskRequestQrKey));
      await _real(tester);
      expect(find.byKey(const ValueKey('desk-qr-dialog')), findsOneWidget);
      // Opened by Show QR code: the code shows at once, with no second Show QR and no 3, 2, 1.
      expect(find.byKey(const ValueKey('desk-qr-image')), findsOneWidget);
      expect(find.byKey(const ValueKey('desk-qr-show')), findsNothing);
      expect(find.byKey(const ValueKey('desk-qr-countdown')), findsNothing);
      expect(find.byKey(const ValueKey('desk-qr-scan-reply')), findsOneWidget);
      expect(find.text(_l.qrScanReply), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('desk-qr-close')));
      await _real(tester);
      expect(find.byKey(const ValueKey('desk-qr-dialog')), findsNothing);
      expect(find.byKey(deskRequestFileDoneKey), findsOneWidget, reason: 'the created view stays for the file or another look at the code');
      expect(tester.takeException(), isNull);
    });

    testWidgets('Done opens Invoices on the new invoice', (tester) async {
      await _open(tester, const IssueInvoiceScreen());
      await _create(tester, '1');
      await tester.tap(find.byKey(deskRequestDoneKey));
      await tester.pump();
      final nav = _c.read(deskNavProvider);
      expect(nav.route, DeskRoute.invoices);
      final sent = (await tester.runAsync(_mock.invoices))!.sent.where((r) => r.byFile).toList();
      expect(nav.arg, sent.single.slateId);
    });

    testWidgets("a waiting request's details save its file or show its code again; another request's do not", (tester) async {
      await _open(tester, const IssueInvoiceScreen());
      await _create(tester, '2');
      final book = (await tester.runAsync(_mock.invoices))!;
      final made = book.sent.singleWhere((r) => r.byFile);
      final other = book.sent.firstWhere((r) => !r.byFile && r.state == RequestState.waiting);
      Future<void> detail(IssuedRequest r) async {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: _c,
            child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: Scaffold(body: SingleChildScrollView(child: RequestDetail(key: ValueKey(r.slateId), request: r, now: DateTime.now())))),
          ),
        );
        await _real(tester);
      }

      await detail(other);
      expect(find.byKey(const ValueKey('request-again-save')), findsNothing);
      expect(find.byKey(const ValueKey('request-again-qr')), findsNothing);
      await detail(made);
      expect(find.widgetWithText(InvButton, _l.deskInvIssuerWithdraw), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('request-again-save')));
      await _real(tester);
      expect(_saves.saved.single, endsWith('.tx'));
      expect(find.byType(FileChip), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('request-again-qr')));
      await _real(tester);
      expect(find.byKey(const ValueKey('desk-qr-image')), findsOneWidget);
      expect(find.byKey(const ValueKey('desk-qr-scan-reply')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('desk-qr-close')));
      await _real(tester);
      // Withdrawn, it has no file to hand out.
      await tester.runAsync(() => _mock.withdrawRequest(made.slateId));
      await detail((await tester.runAsync(_mock.invoices))!.sent.singleWhere((r) => r.slateId == made.slateId));
      expect(find.byKey(const ValueKey('request-again-save')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Withdraw on a request for anyone names who can no longer pay it, as the phone does', (tester) async {
      await _open(tester, const IssueInvoiceScreen());
      await _create(tester, '3');
      final made = (await tester.runAsync(_mock.invoices))!.sent.singleWhere((r) => r.byFile);
      expect(made.payerName, isNull);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: _c,
          child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: Scaffold(body: SingleChildScrollView(child: RequestDetail(key: ValueKey(made.slateId), request: made, now: DateTime.now())))),
        ),
      );
      await _real(tester);
      await tester.tap(find.widgetWithText(InvButton, _l.deskInvIssuerWithdraw));
      await _real(tester);
      expect(find.text(_l.deskInvIssuerWithdrawTitle), findsOneWidget);
      expect(find.text(_l.deskInvIssuerWithdrawBody(_l.reqToAnyone)), findsOneWidget);
      expect(_l.deskInvIssuerWithdrawBody(_l.reqToAnyone), startsWith(_l.reqToAnyone));
      expect(tester.takeException(), isNull);
    });

    // Audit DESK-32: withdrawing said that nothing was paid, though the payer had answered.
    testWidgets('Withdraw as the answer arrives says how the invoice stands', (tester) async {
      await _open(tester, const IssueInvoiceScreen(), wallet: _AnsweredWallet());
      await _create(tester, '3');
      final made = (await tester.runAsync(_mock.invoices))!.sent.singleWhere((r) => r.byFile);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: _c,
          child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: Scaffold(body: SingleChildScrollView(child: RequestDetail(key: ValueKey(made.slateId), request: made, now: DateTime.now())))),
        ),
      );
      await _real(tester);
      await tester.tap(find.widgetWithText(InvButton, _l.deskInvIssuerWithdraw));
      await _real(tester);
      await tester.tap(find.descendant(of: find.byType(EDialog), matching: find.text(_l.deskInvIssuerWithdraw)));
      await _real(tester);
      expect(find.text(_l.deskFinPostedText), findsOneWidget);
      expect(find.text(_l.deskInvFailed), findsNothing);
      expect(find.text(_l.deskInvIssuerWithdrawn), findsNothing);
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('without request files on the core: no item for anyone, no Create invoice', (tester) async {
      await _open(tester, const IssueInvoiceScreen(), requestFiles: false);
      await tester.tap(find.byType(ESelect<String>));
      await tester.pumpAndSettle();
      expect(find.text(_l.reqToFile), findsNothing);
      expect(find.byKey(deskRequestCreateKey), findsNothing);
    });
  });

  group('Import a request file', () {
    testWidgets('opens the Review in its file form; Approve asks the password and saves the answer', (tester) async {
      await _open(tester, const ImportTxScreen());
      await tester.tap(find.text(_l.deskFinChooseFile));
      await _real(tester);
      expect(find.text(_l.reqFromFileTitle), findsOneWidget);
      expect(find.byKey(deskRequestFileWarnKey), findsOneWidget);
      expect(find.text(_l.invoiceOrderIdLabel), findsOneWidget);
      expect(find.text('Invoice 2026-118, two bags of beans'), findsOneWidget);
      await tester.ensureVisible(find.byKey(deskRequestFileApproveKey));
      await tester.tap(find.byKey(deskRequestFileApproveKey));
      await _real(tester);
      final field = find.descendant(of: find.byType(EDialog), matching: find.byType(EditableText));
      await tester.enterText(field, 'correct horse');
      await tester.tap(find.widgetWithText(InvButton, _l.deskInvPayerPay));
      await _real(tester, 10);
      expect(find.text(_l.reqAnswerTitle), findsOneWidget);
      expect(find.text(_l.reqAnswerLead), findsOneWidget);
      // Money left: the page no longer says signing spends nothing, nor offers to sign.
      expect(find.text(_l.deskImpNoticeTitle), findsNothing);
      expect(find.text(_l.deskImpTitle), findsNothing);
      expect(find.text(_l.reqTitle), findsOneWidget);
      expect(find.text(_l.deskImpAnother), findsNothing);
      expect(find.text(_l.deskImpOpenAnother), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Not now goes back and pays nothing', (tester) async {
      await _open(tester, const ImportTxScreen());
      await tester.tap(find.text(_l.deskFinChooseFile));
      await _real(tester);
      await tester.ensureVisible(find.text(_l.reqNotNow));
      await tester.tap(find.text(_l.reqNotNow));
      await _real(tester);
      expect(find.text(_l.reqFromFileTitle), findsNothing);
      expect(find.text(_l.deskImpChoose), findsOneWidget);
      final txs = (await tester.runAsync(_mock.transactions))!;
      expect(txs.where((t) => t.slateId == MockDeskWallet.mockRequestSlate), isEmpty);
    });

    testWidgets('one paid before opens read-only: already paid', (tester) async {
      await _open(tester, const ImportTxScreen());
      final file = (await tester.runAsync(() => _mock.readRequestFile('request.slate')))!;
      await tester.runAsync(() => _mock.payRequestFile(file, password: 'x'));
      await tester.tap(find.text(_l.deskFinChooseFile));
      await _real(tester);
      expect(find.text(_l.deskInvPayerAlreadyAnswered), findsOneWidget);
      expect(find.byKey(deskRequestFileApproveKey), findsNothing);
    });
  });
}
