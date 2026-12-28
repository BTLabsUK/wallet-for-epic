// SPDX-License-Identifier: Apache-2.0
// A paying call that ends in an error the wallet cannot place: the payment may be stored, or is,
// so the desktop says to look in Activity and never that nothing was paid.
import 'dart:io';

import 'package:epic_wallet/src/desktop/data/invoices.dart';
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/invoices/invoice_parts.dart' show InvButton;
import 'package:epic_wallet/src/desktop/screens/invoices/pay_dialogs.dart';
import 'package:epic_wallet/src/desktop/screens/invoices/review_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/errors.dart' show leftWaiting;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart' as core;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;
const _password = 'test-pass-1234';
const _request = 'request-1';
final _to = '${'c' * 52}@epicbox.stackwalle';

/// Stores each payment, then ends the call with [after].
class _StoresThenFails extends core.FakeWalletSession {
  _StoresThenFails() : super(transactions: []);

  Object? after;

  /// Whether the payment is there when [after] is thrown.
  bool stores = true;

  Never _fail(String slateId) {
    if (stores) {
      transactionsValue.add(core.fakeTx(id: 7, slateId: slateId, kind: core.TxKind.sent, status: core.TxStatus.awaitingRecipient, amountDebited: BigInt.from(1100), fee: BigInt.from(100)));
    }
    throw after!;
  }

  @override
  Future<core.TxEntry> sendEpicbox({required BigInt amount, required BigInt minimumConfirmations, required String address, String? message, core.SendOptions? options}) async =>
      _fail('s1');

  @override
  Future<core.Slate> createSendSlate({required BigInt amount, required BigInt minimumConfirmations, String? message, core.SendOptions? options}) async => _fail('s1');

  @override
  Future<core.PaidRequestFile> payRequestFile({required String slateJson, required BigInt amount, BigInt? maxFee}) async =>
      after == null ? core.PaidRequestFile(txId: 7, slateId: _request, amount: amount, fee: BigInt.from(100), json: '{}') : _fail(_request);

  @override
  Future<core.PaidInvoice> payInvoice({required String slateId, required BigInt amount, BigInt? maxFee}) async => _fail(slateId);
}

/// Pays a request with [error].
class _PayFails extends MockDeskWallet {
  _PayFails(this.error) : super(delay: Duration.zero);

  final Object error;

  @override
  Future<IncomingInvoice> payInvoice(String slateId, {required int amount, required String? password, BigInt? maxFee}) => Future.error(error);

  @override
  Future<ReceivedFile> payRequestFile(RequestFile file, {required String? password, BigInt? maxFee}) => Future.error(error);
}

void main() {
  group('the wallet', () {
    late Directory dir;
    late _StoresThenFails session;
    late LepicDeskWallet wallet;
    late bool noFolder;

    setUp(() async {
      noFolder = false;
      dir = Directory.systemTemp.createTempSync('pay-unclear-');
      session = _StoresThenFails();
      wallet = LepicDeskWallet(
        service: core.FakeWalletService(password: _password, session: session)..existingWallets.add('${dir.path}/wallets/mainnet'),
        walletDir: (chain) async => WalletRegistry.firstWalletDir(dir.path, chain),
        secrets: MemorySecretStore(),
        filesDir: () async => noFolder ? throw StateError('no folder') : dir,
        nodePoll: const Duration(hours: 1),
      );
      expect(await wallet.unlock(_password), isTrue);
    });

    tearDown(() async {
      await wallet.dispose();
      dir.deleteSync(recursive: true);
    });

    RequestFile request() => RequestFile(slateId: _request, amount: 1000, fee: 100, feeKnown: true, json: '{}', source: '${dir.path}/request.tx');
    Future<Object> refusedFile() async => await wallet.payRequestFile(request(), password: _password).then<Object>((r) => r, onError: (Object e) => e);
    Future<Object> refusedInvoice() async => await wallet.payInvoice(_request, amount: 1000, password: _password).then<Object>((r) => r, onError: (Object e) => e);

    test('a send that ends in an unknown error is not confirmed', () async {
      session.after = StateError('gone');
      final r = await wallet.send(SendRequest(method: TxMethod.epicbox, amount: 1000, to: _to)) as SendFailed;
      expect(r.message, _l.deskSendNotConfirmed);
      expect(r.inActivity, isTrue);
    });

    test('a send the core cannot tell about is not confirmed', () async {
      session
        ..stores = false
        ..after = const core.WalletError(kind: core.WalletErrorKind.io, message: 'disk full', mayBeStored: true);
      final r = await wallet.send(SendRequest(method: TxMethod.epicbox, amount: 1000, to: _to)) as SendFailed;
      expect(r.message, contains(_l.deskSendNotConfirmed));
      expect(r.inActivity, isTrue);
    });

    test('a file send that failed after its payment was stored waits in Activity', () async {
      session.after = const core.WalletError(kind: core.WalletErrorKind.io, message: 'disk full');
      final r = await wallet.send(const SendRequest(method: TxMethod.file, amount: 1000)) as SendFailed;
      expect(r.message, contains('The payment waits in Activity'));
      expect(r.inActivity, isTrue);
    });

    test('a file send refused before anything was stored stays a plain refusal', () async {
      session
        ..stores = false
        ..after = const core.WalletError(kind: core.WalletErrorKind.notEnoughFunds, message: 'short');
      final r = await wallet.send(const SendRequest(method: TxMethod.file, amount: 1000)) as SendFailed;
      expect(r.message, _l.deskErrNotEnoughFunds);
      expect(r.inActivity, isFalse);
    });

    for (final (name, call) in [('a request file', () => refusedFile()), ('an invoice', () => refusedInvoice())]) {
      test('$name paid before the error: the payment waits in Activity', () async {
        session.after = const core.WalletError(kind: core.WalletErrorKind.nodeUnreachable, message: 'no answer');
        final e = await call();
        expect(e, isA<DeskError>().having((e) => e.message, 'text', contains('The payment waits in Activity')));
        expect(e, isNot(isA<InvoiceError>()));
        expect(leftWaiting(e), isTrue);
      });

      test('$name and an unknown error: not confirmed', () async {
        session.after = StateError('gone');
        expect(await call(), isA<DeskError>().having((e) => e.message, 'text', _l.deskSendNotConfirmed).having(leftWaiting, 'may stand', isTrue));
      });

      test('$name the lock interrupted: it may have gone out', () async {
        session.after = const core.WalletError(kind: core.WalletErrorKind.cancelled, message: 'cancelled');
        expect(await call(), isA<DeskError>().having((e) => e.message, 'text', _l.deskErrInterruptedLock).having(leftWaiting, 'may stand', isTrue));
      });

      test('$name refused before anything was paid can be paid again', () async {
        session
          ..stores = false
          ..after = const core.WalletError(kind: core.WalletErrorKind.nodeUnreachable, message: 'no answer');
        expect(await call(), isA<InvoiceError>().having((e) => e.problem, 'problem', InvoiceProblem.nodeDown).having(leftWaiting, 'may stand', isFalse));
      });
    }

    test('an answer that cannot be written: the payment is made all the same', () async {
      noFolder = true;
      final file = RequestFile(slateId: _request, amount: 1000, fee: 100, feeKnown: true, json: '{}', source: '${dir.path}/gone/request.tx');
      final e = await wallet.payRequestFile(file, password: _password).then<Object>((r) => r, onError: (Object e) => e);
      expect(e, isA<DeskError>().having((e) => e.message, 'text', _l.deskErrStoredWaits(_l.deskErrResponseNotSaved)).having(leftWaiting, 'stands', isTrue));
    });
  });

  for (final kind in ['invoice', 'file']) {
    for (final (name, error, text) in [
      ('a payment left behind', const DeskError('It waits in Activity.'), 'It waits in Activity.'),
      ('an unknown error', StateError('gone'), _l.deskSendNotConfirmed),
    ]) {
      testWidgets('the Approve of $kind after $name says so and does not pay again', (t) async {
        t.view.physicalSize = const Size(1280, 1400);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final wallet = _PayFails(error);
        final c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(wallet)]);
        addTearDown(c.dispose);
        await t.runAsync(() => c.read(deskProvider.notifier).refresh());
        final book = (await t.runAsync(wallet.invoices))!;
        final invoice = book.toPay.firstWhere((i) => i.state == PayState.waiting);
        await t.pumpWidget(
          UncontrolledProviderScope(
            container: c,
            child: MaterialApp(
              theme: buildDeskTheme(Brightness.dark),
              home: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => kind == 'invoice'
                        ? showApproveInvoice(context, invoice)
                        : showApproveRequestFile(context, const RequestFile(slateId: _request, amount: 1000, fee: 100, feeKnown: true, json: '{}', source: '/x/request.tx')),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        );
        await t.tap(find.text('open'));
        await t.pumpAndSettle();
        await t.enterText(find.descendant(of: find.byType(EDialog), matching: find.byType(EditableText)), 'correct horse');
        await t.tap(find.widgetWithText(InvButton, _l.deskInvPayerPay));
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await t.pump(const Duration(milliseconds: 500));
        await t.pump(const Duration(milliseconds: 500));
        expect(find.text(text), findsOneWidget);
        expect(find.widgetWithText(InvButton, _l.deskInvPayerPay), findsNothing);
        expect(find.widgetWithText(InvButton, _l.deskInvPayerClose), findsOneWidget);
      });
    }
  }

  const stored = core.WalletError(kind: core.WalletErrorKind.io, message: 'disk full', mayBeStored: true);
  for (final kind in ['invoice', 'file']) {
    for (final (name, error, text) in [
      ('a payment that stands', const DeskError('It waits in Activity.', walletError: stored), 'It waits in Activity.'),
      ('an unknown error', StateError('gone'), _l.deskSendNotConfirmed),
      ('one already paid', const InvoiceError(InvoiceProblem.alreadyAnswered, 'answered'), _l.deskInvPayerAlreadyAnswered),
      ('a refusal', const InvoiceError(InvoiceProblem.lockedAboveTip, 'locked'), null),
    ]) {
      testWidgets('the review of $kind after $name ${text == null ? 'can still be approved' : 'is not offered again'}', (t) async {
        t.view.physicalSize = const Size(1280, 1800);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        Future<void> settle() async {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
          for (var i = 0; i < 12; i++) {
            await t.pump(const Duration(milliseconds: 60));
          }
        }

        final wallet = _PayFails(error);
        final c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(wallet)], retry: (_, _) => null);
        addTearDown(c.dispose);
        await t.runAsync(() => c.read(deskProvider.notifier).refresh());
        final book = (await t.runAsync(wallet.invoices))!;
        final invoice = book.waiting.first;
        await t.pumpWidget(
          UncontrolledProviderScope(
            container: c,
            child: MaterialApp(
              theme: buildDeskTheme(Brightness.dark),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: kind == 'invoice'
                      ? InvoiceReview(invoice: invoice, book: book, onBack: () {})
                      : RequestFileReview(
                          file: const RequestFile(slateId: _request, amount: 1000, fee: 100, feeKnown: true, json: '{}', source: '/x/request.tx'),
                          onAnswered: (_) {},
                          onNotNow: () {},
                        ),
                ),
              ),
            ),
          ),
        );
        await settle();
        final approve = find.widgetWithText(InvButton, kind == 'invoice' ? _l.invoiceApprove : _l.reqApproveSaveAnswer);
        await t.tap(approve);
        await settle();
        await t.enterText(find.descendant(of: find.byType(EDialog), matching: find.byType(EditableText)), 'correct horse');
        await t.tap(find.widgetWithText(InvButton, _l.deskInvPayerPay));
        await settle();
        await t.tap(find.widgetWithText(InvButton, _l.deskInvPayerClose));
        await settle();
        expect(find.byType(EDialog), findsNothing);
        if (text == null) {
          expect(approve, findsOneWidget);
        } else {
          expect(approve, findsNothing);
          expect(find.widgetWithText(InvButton, _l.invoiceDecline), findsNothing);
          expect(find.text(text), findsOneWidget);
          await t.tap(find.widgetWithText(InvButton, _l.deskFinViewActivity));
          expect(c.read(deskNavProvider).route, DeskRoute.activity);
        }
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 30));
      });
    }
  }
}
