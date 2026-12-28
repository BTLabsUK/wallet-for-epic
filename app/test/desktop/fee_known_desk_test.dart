// SPDX-License-Identifier: Apache-2.0
// No payment leaves the desktop before its fee is known: the review of an epic1 link opens with
// the fee, and Pay and Approve of an In Person request, an invoice and a request file wait for it. A fee that could not be asked
// says why and is asked again; Enter in the password field pays nothing meanwhile.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:epic_wallet/src/checkout_request.dart';
import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/data/invoices.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/in_person/checkout_dialog.dart';
import 'package:epic_wallet/src/desktop/screens/in_person/in_person_dialogs.dart';
import 'package:epic_wallet/src/desktop/screens/invoices/invoice_parts.dart' show InvButton;
import 'package:epic_wallet/src/desktop/screens/invoices/review_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/mock_fixtures.dart' show mockTip;
import 'package:epic_wallet/src/models.dart' show WalletError, WalletErrorKind;
import 'package:epic_wallet/src/net/http_types.dart';
import 'package:epic_wallet/src/trust_ids.dart' show TrustIds;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;
const _link = 'epic:epic1qtestlink0000000000000000000000000000?amount=150000000';
const _short = WalletError(kind: WalletErrorKind.notEnoughFunds, message: 'short');
const _retry = ValueKey('desk-pay-fee-retry');

class _Wallet extends MockDeskWallet {
  _Wallet() : super(delay: Duration.zero);

  Completer<void>? feeHold;
  WalletError? feeError;
  int feeAsks = 0;

  @override
  Future<int> estimateFee(int amount) async {
    feeAsks++;
    await feeHold?.future;
    if (feeError case final e?) throw e;
    return super.estimateFee(amount);
  }

  /// The fee LEPIC finds when it builds an answer; null: the one shown.
  BigInt? builtFee;

  /// The most each answer to an invoice or a request file was allowed to cost.
  final List<BigInt?> maxFees = [];

  void _check(BigInt? maxFee) {
    maxFees.add(maxFee);
    if (builtFee case final fee? when maxFee != null && fee > maxFee) {
      throw DeskError('fake', walletError: WalletError(kind: WalletErrorKind.feeAboveMaximum, message: 'fake', neededFee: fee));
    }
  }

  @override
  Future<IncomingInvoice> payInvoice(String slateId, {required int amount, required String? password, BigInt? maxFee}) async {
    _check(maxFee);
    return super.payInvoice(slateId, amount: amount, password: password, maxFee: maxFee);
  }

  @override
  Future<ReceivedFile> payRequestFile(RequestFile file, {required String? password, BigInt? maxFee}) async {
    _check(maxFee);
    return super.payRequestFile(file, password: password, maxFee: maxFee);
  }

  int count(String call) => epic1Fake.calls.where((c) => c == call).length;
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 3; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    for (var j = 0; j < 6; j++) {
      await t.pump(const Duration(milliseconds: 60));
    }
  }
}

Future<void> _end(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 10));
}

void main() {
  late _Wallet wallet;
  late ProviderContainer c;

  Future<void> pump(WidgetTester t, Widget app) async {
    t.view.physicalSize = const Size(1280, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    c = ProviderContainer(
      overrides: [
        deskApiProvider.overrideWithValue(wallet),
        checkoutFetchProvider.overrideWithValue(
          (url, {required timeout, required maxBytes, required followRedirects}) async => HttpBytes(200, Uint8List.fromList(utf8.encode('{}'))),
        ),
      ],
      retry: (_, _) => null,
    );
    addTearDown(c.dispose);
    await t.runAsync(() async {
      final n = c.read(deskProvider.notifier);
      await n.refresh();
      await n.saveSettings(c.read(deskProvider).settings.copyWith(tourSeen: true));
    });
    c.read(deskNavProvider.notifier).reset(DeskRoute.send);
    await t.pumpWidget(UncontrolledProviderScope(container: c, child: app));
    await _settle(t);
  }

  setUp(() => wallet = _Wallet());

  group('an epic1 link', () {
    final password = find.byKey(const ValueKey('e1-password'));

    Future<void> paste(WidgetTester t) async {
      await pump(t, const DeskApp());
      await t.enterText(find.byType(EditableText).first, _link);
      await _settle(t);
    }

    Future<void> review(WidgetTester t) async {
      await t.ensureVisible(find.byKey(const ValueKey('e1-review')));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('e1-review')));
      await _settle(t);
    }

    Future<void> pay(WidgetTester t) async {
      await t.enterText(find.descendant(of: password, matching: find.byType(EditableText)), 'secret-pass');
      await t.pump();
      await t.tap(find.byKey(const ValueKey('e1-send')));
      await _settle(t);
    }

    testWidgets('the review opens once the fee is there, and shows it', (t) async {
      final hold = wallet.feeHold = Completer<void>();
      await paste(t);
      await review(t);
      expect(password, findsNothing);
      expect(find.text(_l.deskSendHintChecking), findsOneWidget);
      hold.complete();
      await _settle(t);
      expect(password, findsOneWidget);
      final panel = find.byKey(const ValueKey('e1-review-panel'));
      expect(find.descendant(of: panel, matching: find.text(_l.deskSendNetworkFee)), findsOneWidget);
      expect(find.descendant(of: panel, matching: find.text(_l.deskSendTotal)), findsOneWidget);
      await pay(t);
      expect(wallet.count('payLink'), 1);
      await _end(t);
    });

    testWidgets('a fee that does not come is told, and Review asks it again', (t) async {
      wallet.feeError = _short;
      await paste(t);
      await review(t);
      expect(password, findsNothing);
      expect(find.byType(ESpinner), findsNothing);
      expect(wallet.count('payLink'), 0);
      wallet.feeError = null;
      await review(t);
      expect(password, findsOneWidget);
      await pay(t);
      expect(wallet.count('payLink'), 1);
      await _end(t);
    });

    testWidgets('a fee that rose since the review pays nothing: the new one shows, and the next press pays it once', (t) async {
      final risen = wallet.epic1Fake.builtFee = BigInt.from(900000);
      await paste(t);
      await review(t);
      await pay(t);
      expect(wallet.epic1Fake.approvedTx, isEmpty);
      expect(find.textContaining('0.009'), findsWidgets);
      if (password.evaluate().isEmpty) await review(t);
      await pay(t);
      final [first!, second!] = wallet.epic1Fake.approvals;
      expect([first.maxFee, second.maxFee], [BigInt.from(600000), risen]);
      expect(second.slateId, first.slateId);
      expect(wallet.epic1Fake.approvedTx, hasLength(1));
      await _end(t);
    });

    testWidgets('a payment that failed and is sent again keeps its slate id', (t) async {
      await paste(t);
      await review(t);
      wallet.epic1Fake.failNext = const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'fake');
      await pay(t);
      if (password.evaluate().isEmpty) await review(t);
      await pay(t);
      expect(wallet.count('payLink'), 2);
      expect(wallet.epic1Fake.approvedTx, hasLength(1));
      await _end(t);
    });
  });

  for (final kind in ['pay', 'checkout']) {
    Future<void> openRequest(WidgetTester t) async {
      final fake = wallet.epic1Fake..inPersonCutoff = BigInt.from(mockTip + 10);
      if (kind == 'checkout') fake.inPersonClaim = const InPersonClaim(domain: 'shop.example', key: 'aa11');
      final code = Uint8List.fromList([InPersonStage.request.index, ...List.filled(32, 7)]);
      final read = await fake.inPersonRead(code, minimumConfirmations: BigInt.from(10));
      final info = InPersonCodeInfo(slateId: read.slateId, stage: read.stage, amount: read.amount, ttlCutoff: read.ttlCutoff, mailbox: read.mailbox, claim: read.claim);
      await pump(
        t,
        MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => kind == 'checkout' ? DeskCheckoutDialog(code: code, info: info) : DeskInPersonReviewDialog(code: code, info: info),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await _settle(t);
    }

    final button = kind == 'checkout' ? find.byKey(deskCheckoutApproveKey) : find.text(_l.deskIpPayButton);
    final field = find.byKey(kind == 'checkout' ? deskCheckoutPasswordKey : deskInPersonPasswordKey);

    testWidgets('In Person, $kind: a fee that rose pays nothing: the new one shows, and the next press pays it', (t) async {
      await openRequest(t);
      final risen = wallet.epic1Fake.builtFee = BigInt.from(900000);
      await t.enterText(field, 'secret-pass');
      await t.pump();
      await t.tap(button);
      await _settle(t);
      expect(find.textContaining('0.009'), findsWidgets);
      expect(button, findsOneWidget);
      await t.enterText(field, 'secret-pass');
      await t.pump();
      await t.tap(button);
      await _settle(t);
      expect([for (final a in wallet.epic1Fake.approvals) a?.maxFee], [BigInt.from(600000), risen]);
      await _end(t);
    });

    testWidgets('In Person, $kind: nothing is paid until the fee is there; Retry asks it', (t) async {
      wallet.feeError = _short;
      await openRequest(t);
      await t.enterText(field, 'secret-pass');
      await t.pump();
      await t.tap(button, warnIfMissed: false);
      await _settle(t);
      expect(wallet.count('inPersonPay'), 0);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await _settle(t);
      expect(wallet.count('inPersonPay'), 0);
      expect(find.byKey(_retry), findsOneWidget);
      final asked = wallet.feeAsks;
      wallet.feeError = null;
      await t.tap(find.byKey(_retry));
      await _settle(t);
      expect(wallet.feeAsks, asked + 1);
      expect(find.byKey(_retry), findsNothing);
      expect(find.textContaining('0.006'), findsOneWidget);
      await t.tap(button);
      await _settle(t);
      expect(wallet.count('inPersonPay'), 1);
      await _end(t);
    });
  }

  for (final kind in ['invoice', 'request file']) {
    final approve = find.text(kind == 'invoice' ? _l.invoiceApprove : _l.reqApproveSaveAnswer);

    Future<void> openWaiting(WidgetTester t) async {
      final book = (await t.runAsync(wallet.invoices))!;
      final w = book.waiting.first;
      final invoice = IncomingInvoice(
        slateId: w.slateId,
        senderAddress: w.senderAddress,
        label: w.label,
        amount: 150000000,
        fee: 0,
        feeKnown: false,
        receivedAt: w.receivedAt,
        expiresAt: w.expiresAt,
        state: w.state,
      );
      const file = RequestFile(slateId: 's1', amount: 150000000, fee: 0, feeKnown: false, json: '{}', source: 'request.tx');
      await pump(
        t,
        MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          home: Scaffold(
            body: SingleChildScrollView(
              child: kind == 'invoice'
                  ? InvoiceReview(invoice: invoice, book: book, onBack: () {})
                  : RequestFileReview(file: file, onAnswered: (_) {}, onNotNow: () {}),
            ),
          ),
        ),
      );
    }

    testWidgets('a waiting $kind: a fee that rose pays nothing: the new one shows, and the next press pays it', (t) async {
      await openWaiting(t);
      final shown = BigInt.from((await t.runAsync(() => wallet.estimateFee(150000000)))!);
      final risen = wallet.builtFee = BigInt.from(900000);
      await t.tap(approve.first);
      await _settle(t);
      final dialog = find.byType(EDialog);
      Future<void> pay() async {
        await t.enterText(find.descendant(of: dialog, matching: find.byType(EditableText)), 'secret-pass');
        await t.pump();
        await t.tap(find.descendant(of: dialog, matching: find.byWidgetPredicate((w) => w is InvButton && w.semanticsId == TrustIds.invPayPay)));
        await _settle(t);
      }

      await pay();
      expect(wallet.maxFees, [shown]);
      // The file's dialog names what it pays in all, the invoice's the fee.
      expect(find.descendant(of: dialog, matching: find.textContaining(kind == 'invoice' ? '0.009' : '1.509')), findsWidgets);
      // The page behind the dialog names the same fee.
      expect(find.descendant(of: find.byType(kind == 'invoice' ? InvoiceReview : RequestFileReview), matching: find.textContaining('0.009')), findsWidgets);
      await pay();
      expect(wallet.maxFees, [shown, risen]);
      await _end(t);
    });

    testWidgets('a waiting $kind: Approve waits for the fee and asks for that amount; Retry asks it', (t) async {
      wallet.feeError = _short;
      await openWaiting(t);
      await t.tap(approve.first, warnIfMissed: false);
      await _settle(t);
      expect(find.byType(EDialog), findsNothing);
      expect(find.byKey(_retry), findsOneWidget);
      wallet.feeError = null;
      await t.tap(find.byKey(_retry));
      await _settle(t);
      expect(find.byKey(_retry), findsNothing);
      final fee = (await t.runAsync(() => wallet.estimateFee(150000000)))!;
      await t.tap(approve.first);
      await _settle(t);
      expect(find.byType(EDialog), findsOneWidget);
      expect(find.descendant(of: find.byType(EDialog), matching: find.textContaining(formatEpicL(_l, 150000000 + fee))), findsWidgets);
      await _end(t);
    });
  }
}
