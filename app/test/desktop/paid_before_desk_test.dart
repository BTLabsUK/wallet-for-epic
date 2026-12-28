// SPDX-License-Identifier: Apache-2.0
// A request this wallet paid before, opened again on the desktop: the app may have ended between
// the payment and the post of its answer, so the answer is sent, not only "already paid" said.
// Another shop's request, or a payment that no longer waits, sends nothing. Runs the dialogs over
// the real desktop wallet.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:epic_wallet/src/builtin_node.dart';
import 'package:epic_wallet/src/checkout_request.dart';
import 'package:epic_wallet/src/desktop/data/invoice_state.dart';
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/app/routes.dart' show DeskRoute, deskNavProvider;
import 'package:epic_wallet/src/desktop/data/models.dart' as desk show TxFlow;
import 'package:epic_wallet/src/desktop/data/models.dart' show Tx, TxDirection, TxMethod, TxState;
import 'package:epic_wallet/src/desktop/data/state.dart';
import 'package:epic_wallet/src/desktop/screens/in_person/checkout_dialog.dart';
import 'package:epic_wallet/src/desktop/screens/in_person/in_person_dialogs.dart';
import 'package:epic_wallet/src/desktop/screens/in_person/in_person_entry.dart' show openDeskInPersonBytes;
import 'package:epic_wallet/src/desktop/screens/in_person/in_person_online.dart' show deskInPersonOnlineKey;
import 'package:epic_wallet/src/desktop/screens/invoices/issue_tab.dart';
import 'package:epic_wallet/src/desktop/screens/invoices/tx_invoice_block.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_detail.dart' show TxDetail;
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/history/domain_check_book.dart' show CheckoutMark;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart';
import 'package:epic_wallet/src/net/http_types.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/server_list_file.dart' show useServerValues;
import 'package:epic_wallet/src/settings_file/host_settings.dart' show hostSettings;
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart' as core;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;
const _password = 'test-pass-1234';
const _slate = '00000000-0000-4000-8000-000000000001';
const _http = InPersonRoute(method: 'http', value: 'https://pay.shop.example/answer');

/// The request of [_slate] was paid before: the core makes no second payment.
class _PaidBefore extends FakeEpic1 {
  final posted = <String>[];

  /// The request names no mailbox, only this route of a shop.
  InPersonRoute? onlyRoute;

  @override
  Future<InPersonCodeInfo> inPersonRead(List<int> code, {required BigInt minimumConfirmations, core.SendOptions? options}) async {
    final info = await super.inPersonRead(code, minimumConfirmations: minimumConfirmations, options: options);
    final route = onlyRoute;
    if (route == null) return info;
    return InPersonCodeInfo(
      slateId: info.slateId,
      stage: info.stage,
      amount: info.amount,
      fee: info.fee,
      ttlCutoff: info.ttlCutoff,
      claim: info.claim,
      direct: [route],
    );
  }

  @override
  Future<InPersonAnswerMade> inPersonPay(List<int> code, {required BigInt amount, required BigInt minimumConfirmations, String? message, core.SendOptions? options}) async {
    calls.add('inPersonPay');
    throw const WalletError(kind: WalletErrorKind.invoiceAlreadyPaid, message: 'already paid');
  }

  @override
  Future<InPersonPosted> inPersonPost({required String slateId}) {
    posted.add(slateId);
    return super.inPersonPost(slateId: slateId);
  }
}

TxEntry _row({String slateId = _slate, int amount = 100000000, TxStatus status = TxStatus.awaitingRecipient, BigInt? blockHeight, bool signed = false}) => core.fakeTx(
  id: 5,
  slateId: slateId,
  kind: TxKind.sent,
  status: status,
  amountDebited: BigInt.from(amount + 700000),
  fee: BigInt.from(700000),
  numInputs: 1,
  cancellable: true,
  blockHeight: blockHeight,
  needsSpendBack: signed,
  recoverable: signed,
);

void main() {
  late Directory dir;
  late _PaidBefore fake;
  late core.FakeWalletSession session;
  late LepicDeskWallet w;
  late ProviderContainer container;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('desk-paid-before-test-');
    hostSettings = hostSettings.withValues(useServerValues(hostSettings, node: 'https://node.example'));
    fake = _PaidBefore()
      ..inPersonClaim = null
      ..inPersonCutoff = BigInt.from(2500100);
    session = core.FakeWalletSession()..epic1Fake = fake;
    w = LepicDeskWallet(
      service: core.FakeWalletService(password: _password, session: session)..existingWallets.add('${dir.path}/wallets/mainnet'),
      walletDir: (chain) async => WalletRegistry.firstWalletDir(dir.path, chain),
      secrets: MemorySecretStore(),
      filesDir: () async => dir,
      nodePoll: const Duration(hours: 1),
    );
    expect(await w.unlock(_password), isTrue);
    container = ProviderContainer(
      overrides: [
        deskApiProvider.overrideWithValue(w),
        checkoutFetchProvider.overrideWithValue(
          (url, {required timeout, required maxBytes, required followRedirects}) async => HttpBytes(200, Uint8List.fromList(utf8.encode('{}'))),
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await w.dispose();
    await stopAllBuiltInNodes();
    await dir.delete(recursive: true);
  });

  Future<void> frames(WidgetTester tester, [int n = 12]) async {
    for (var i = 0; i < n; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Opens the request, a checkout's when [shop], and pays it with [rows] in the list.
  Future<void> payAgain(WidgetTester tester, List<TxEntry> rows, {bool shop = false}) async {
    session.transactionsValue = rows;
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (shop) fake.inPersonClaim = const InPersonClaim(domain: 'shop.example', key: 'aa11');
    final code = Uint8List.fromList([InPersonStage.request.index, ...List.filled(32, 7)]);
    final info = await fake.inPersonRead(code, minimumConfirmations: BigInt.from(10));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          home: Scaffold(body: shop ? DeskCheckoutDialog(code: code, info: info) : DeskInPersonReviewDialog(code: code, info: info)),
        ),
      ),
    );
    await frames(tester);
    await tester.enterText(find.byKey(shop ? deskCheckoutPasswordKey : deskInPersonPasswordKey), _password);
    await tester.pump();
    await tester.tap(shop ? find.byKey(deskCheckoutApproveKey) : find.text(_l.deskIpPayButton));
    await frames(tester);
    expect(fake.calls.where((c) => c == 'inPersonPay'), hasLength(1));
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final shop in [false, true]) {
    group(shop ? 'checkout, a lost reply' : 'In Person, a lost reply', () {
      /// The payment stands as [now] by the time of Retry; the core refuses to post its answer.
      Future<void> retryAfter(WidgetTester tester, TxEntry? now) async {
        fake.inPersonServerDown = true;
        await payAgain(tester, [_row(signed: true)], shop: shop);
        expect(find.text(_l.deskIpAnswerUnsent), findsOneWidget);
        session.transactionsValue = [?now];
        fake.failNext = const WalletError(kind: WalletErrorKind.cancelled, message: 'ended');
        await tester.tap(find.text(_l.commonRetry));
        await frames(tester);
        expect(fake.failNext, isNull, reason: 'the core was asked');
        expect(find.text(_l.commonRetry), findsNothing);
        expect(find.byKey(deskCheckoutCancelPaymentKey), findsNothing);
      }

      testWidgets('then in a block: Retry shows it as paid', (tester) async {
        await retryAfter(tester, _row(status: TxStatus.confirmed, blockHeight: BigInt.from(2500001)));
        expect(find.text(_l.deskCoCancelled), findsNothing);
        expect(find.text(_l.paymentSent), findsOneWidget);
        expect(find.text(_l.txDetailsRecoverCoins), findsNothing);
        await close(tester);
      });

      testWidgets('then past its time limit: Retry leads to Recover coins', (tester) async {
        await retryAfter(tester, _row(signed: true));
        expect(find.text(_l.deskCoCancelled), findsNothing);
        await tester.tap(find.text(_l.txDetailsRecoverCoins));
        await frames(tester);
        expect(find.text(_l.txDetailsRecoverTitle), findsOneWidget);
        await close(tester);
      });

      testWidgets('then cancelled: Retry says so', (tester) async {
        await retryAfter(tester, _row(status: TxStatus.cancelled));
        expect(find.text(_l.deskCoCancelled), findsOneWidget);
        await close(tester);
      });
    });
  }

  group('In Person', () {
    testWidgets('its answer is sent, and the check code shows', (tester) async {
      await payAgain(tester, [_row()]);
      expect(fake.posted, [_slate]);
      expect(find.byKey(deskInPersonCheckKey), findsOneWidget);
      expect(find.text(_l.deskInvPayerAlreadyAnswered), findsNothing);
      await close(tester);
    });

    testWidgets('while it is sent and when that fails: Retry, and no code the wallet cannot show', (tester) async {
      final hold = fake.inPersonPostHold = Completer<void>();
      await payAgain(tester, [_row()]);
      expect(find.text(_l.deskIpOnlineSending), findsOneWidget);
      // Its dialog would offer to show the answer instead.
      expect(find.byKey(deskInPersonOnlineKey), findsNothing);
      fake.inPersonServerDown = true;
      hold.complete();
      await frames(tester);
      expect(find.text(_l.deskIpAnswerUnsent), findsOneWidget);
      expect(find.byKey(deskInPersonQrKey), findsNothing);
      expect(find.text(_l.deskIpAnswerLead), findsNothing);
      fake.inPersonServerDown = false;
      await tester.tap(find.text(_l.commonRetry));
      await frames(tester);
      expect(fake.posted, [_slate, _slate]);
      expect(find.byKey(deskInPersonCheckKey), findsOneWidget);
      await close(tester);
    });

    testWidgets('paid to a shop, now a request that names none: the refusal stands, nothing is sent', (tester) async {
      const shop = CheckoutMark(domain: 'shop.example');
      await fake.checkoutLog.markCheckout(_slate, shop);
      await payAgain(tester, [_row()]);
      expect(fake.posted, isEmpty);
      expect(find.text(_l.deskInvPayerAlreadyAnswered), findsOneWidget);
      expect(fake.checkoutLog.book.checkouts[_slate], shop);
      await close(tester);
    });

    testWidgets('its only route is one of a shop nobody recorded: already paid, not an empty dialog', (tester) async {
      fake.onlyRoute = _http;
      await payAgain(tester, [_row()]);
      expect(find.text(_l.deskInvPayerAlreadyAnswered), findsOneWidget);
      expect(fake.posted, isEmpty);
      await close(tester);
    });

    for (final (what, row) in [
      ('confirmed', _row(status: TxStatus.confirmed)),
      ('cancelled', _row(status: TxStatus.cancelled)),
      ('of another amount', _row(amount: 200000000)),
      ('not in the list', _row(slateId: 'another')),
    ]) {
      testWidgets('one $what: already paid, and nothing is sent', (tester) async {
        await payAgain(tester, [row]);
        expect(find.text(_l.deskInvPayerAlreadyAnswered), findsOneWidget);
        expect(fake.posted, isEmpty);
        await close(tester);
      });
    }
  });

  group('In Person, its payment in the list', () {
    TxEntry stored({TxDelivery? delivery}) => core.fakeTx(
      id: 5,
      slateId: _slate,
      kind: TxKind.sent,
      status: TxStatus.awaitingRecipient,
      amountDebited: BigInt.from(100700000),
      fee: BigInt.from(700000),
      numInputs: 1,
      cancellable: true,
      createdAtUnix: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      flow: TxFlow.invoice,
      epic1Via: Epic1Via.inPerson,
      delivery: delivery,
    );

    TxEntry got() => core.fakeTx(id: 5, slateId: _slate, status: TxStatus.awaitingConfirmation, epic1Via: Epic1Via.inPerson);

    Future<void> openPage(WidgetTester tester, {TxDelivery? delivery, bool received = false}) async {
      session
        ..transactionsValue = [received ? got() : stored(delivery: delivery)]
        // What the core makes of any payment of a request: LEPIC's row, and no contact.
        ..paidInvoicesValue[_slate] = core.PaidInvoice(slateId: _slate, senderAddress: '', amount: BigInt.from(100000000), status: core.InvoiceStatus.replied, txId: 5);
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await container.read(deskProvider.notifier).refresh();
        await container.read(deskInvoicesProvider.notifier).load();
      });
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: buildDeskTheme(Brightness.dark),
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => ListView(
                  children: [
                    for (final t in ref.watch(deskProvider).txs ?? const <Tx>[]) received ? TxDetail(tx: t) : TxInvoiceBlock(tx: t),
                    TextButton(
                      onPressed: () => unawaited(openDeskInPersonBytes(context, Uint8List.fromList([InPersonStage.request.index, ...List.filled(32, 7)]))),
                      child: const Text('open'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await frames(tester);
    }

    testWidgets('not delivered: Send again sends the stored answer and shows the check code', (tester) async {
      await openPage(tester);
      expect(find.text(_l.deskE1InPerson), findsOneWidget);
      expect(find.text(_l.deskIpAnswerUnsent), findsOneWidget);
      expect(find.text(_l.deskInvActOpen), findsNothing);
      await tester.tap(find.text(_l.deskTxSendAgain));
      await frames(tester);
      expect(fake.posted, [_slate]);
      expect(find.byKey(deskInPersonCheckKey), findsOneWidget);
      await close(tester);
    });

    testWidgets('a failed Send again says why: no server in the code, and no Retry', (tester) async {
      await openPage(tester);
      fake.failNext = const WalletError(kind: WalletErrorKind.inPersonNoMailbox, message: 'the code names no reply mailbox');
      await tester.tap(find.text(_l.deskTxSendAgain));
      await frames(tester);
      expect(find.text(_l.deskIpNoServer), findsOneWidget);
      expect(find.text(_l.commonRetry), findsNothing);
      await close(tester);
    });

    testWidgets('an answer whose code named no server is shown as a QR code again, and nothing is posted', (tester) async {
      fake.inPersonNoMailbox = true;
      await fake.inPersonReceive([InPersonStage.send.index]);
      await openPage(tester);
      await tester.tap(find.text(_l.deskTxSendAgain));
      await frames(tester);
      expect(find.byKey(deskInPersonQrKey), findsOneWidget);
      expect(find.text(_l.deskIpNoServer), findsNothing);
      expect(fake.posted, isEmpty);
      await close(tester);
    });

    for (final server in [true, false]) {
      testWidgets('received: the stored answer is ${server ? 'sent again' : 'shown as a QR code'} from its page', (tester) async {
        fake.inPersonNoMailbox = !server;
        await fake.inPersonReceive([InPersonStage.send.index]);
        await openPage(tester, received: true);
        final again = find.text(server ? _l.deskTxSendAgain : _l.qrShowReplyAsQr);
        await tester.ensureVisible(again);
        await tester.tap(again);
        await frames(tester);
        expect(find.byKey(server ? deskInPersonCheckKey : deskInPersonQrKey), findsOneWidget);
        expect(fake.posted, server ? [_slate] : isEmpty);
        if (!server) {
          final show = find.byKey(deskInPersonCheckShowKey);
          await tester.ensureVisible(show);
          await tester.tap(show);
          await frames(tester);
          expect(tester.widget<DeskInPersonCheck>(find.byKey(deskInPersonCheckKey)).code, fake.inPersonStored[_slate]!.checkCode);
        }
        await close(tester);
      });
    }

    testWidgets('sent: it says so, and no file is waited for', (tester) async {
      await openPage(tester, delivery: TxDelivery.sent);
      expect(find.text(_l.deskIpStepSent), findsOneWidget);
      expect(container.read(deskProvider).pendingFiles, 0);
      await close(tester);
    });

    testWidgets('its code opened again opens the payment, not a review', (tester) async {
      await openPage(tester);
      await tester.tap(find.text('open'));
      await frames(tester);
      expect(find.byType(DeskInPersonReviewDialog), findsNothing);
      final nav = container.read(deskNavProvider);
      expect((nav.route, nav.arg), (DeskRoute.activity, 5));
      await close(tester);
    });
  });

  group('a request made as an In Person code', () {
    Future<String> openPage(WidgetTester tester, {required bool answered, bool issueTab = false}) async {
      final code = await fake.inPersonRequest(amount: BigInt.from(100000000));
      if (answered) fake.answerCode(code.slateId);
      session.transactionsValue = [
        core.fakeTx(
          id: 6,
          slateId: code.slateId,
          status: TxStatus.awaitingConfirmation,
          createdAtUnix: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          amountCredited: BigInt.from(100000000),
          cancellable: true,
          flow: TxFlow.invoice,
          epic1Via: Epic1Via.inPerson,
        ),
      ];
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await container.read(deskProvider.notifier).refresh();
        await container.read(deskInvoicesProvider.notifier).load();
      });
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: buildDeskTheme(Brightness.dark),
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => ListView(
                  children: [
                    if (issueTab)
                      for (final r in ref.watch(deskInvoicesProvider)!.sent) RequestDetail(request: r, now: DateTime.now())
                    else
                      for (final t in ref.watch(deskProvider).txs ?? const <Tx>[]) TxInvoiceBlock(tx: t),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await frames(tester);
      return code.slateId;
    }

    for (final issueTab in [false, true]) {
      testWidgets('its stored answer is offered for the check ${issueTab ? 'on the Issue tab' : 'on its page'}, and only Matches finishes it', (tester) async {
        await openPage(tester, answered: true, issueTab: issueTab);
        expect(find.text(_l.deskIpStepReceived), findsOneWidget);
        await tester.tap(find.byKey(deskTxCheckCodeKey));
        await frames(tester);
        expect(find.byKey(deskInPersonCheckKey), findsOneWidget);
        expect(fake.calls, isNot(contains('inPersonFinalize')));
        await tester.tap(find.text(_l.deskIpMatches));
        await frames(tester);
        expect(fake.calls, contains('inPersonFinalize'));
        await close(tester);
      });
    }

    testWidgets('without an answer it says what it waits for, and offers the check once one comes', (tester) async {
      final slateId = await openPage(tester, answered: false);
      expect(find.text(_l.deskInvIssuerWaitingInPerson), findsOneWidget);
      expect(find.byKey(deskTxCheckCodeKey), findsNothing);
      fake.answerCode(slateId);
      await frames(tester, 40);
      expect(find.byKey(deskTxCheckCodeKey), findsOneWidget);
      expect(fake.calls, isNot(contains('inPersonFinalize')));
      await close(tester);
    });
  });

  testWidgets('a payment sent with an In Person code: its page offers the stored answer for the check, and only Matches pays, once', (tester) async {
    final code = await fake.inPersonSend(amount: BigInt.from(100000000), minimumConfirmations: BigInt.one);
    TxEntry row(TxStatus status) => core.fakeTx(id: code.txId, slateId: code.slateId, kind: TxKind.sent, status: status, amountDebited: BigInt.from(100700000), fee: BigInt.from(700000), cancellable: true, epic1Via: Epic1Via.inPerson);
    session.transactionsValue = [row(TxStatus.awaitingRecipient)];
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          home: Scaffold(
            body: Consumer(builder: (context, ref, _) => ListView(children: [for (final t in ref.watch(deskProvider).txs ?? const <Tx>[]) TxDetail(tx: t)])),
          ),
        ),
      ),
    );
    await frames(tester);
    final check = find.text(_l.deskIpCheckTitle);
    expect(check, findsNothing);
    fake.answerCode(code.slateId);
    await frames(tester, 40);
    expect(find.text(_l.deskIpStepReceived), findsOneWidget);
    expect(find.text(_l.deskTxNowWaitingRecipient), findsNothing);
    await tester.ensureVisible(check);
    await tester.tap(check);
    await frames(tester);
    expect(find.byKey(deskInPersonCheckKey), findsOneWidget);
    // Closed without a choice: nothing is paid or cancelled, and the check is offered again.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await frames(tester);
    expect(find.byKey(deskInPersonCheckKey), findsNothing);
    expect(session.cancelledTxIds, isEmpty);
    await tester.tap(check);
    await frames(tester);
    expect(find.byKey(deskInPersonCheckKey), findsOneWidget);
    expect(fake.calls, isNot(contains('inPersonFinalize')));
    session.transactionsValue = [row(TxStatus.awaitingConfirmation)];
    await tester.tap(find.text(_l.deskIpMatches));
    await frames(tester);
    await tester.tap(find.text(_l.commonDone));
    await frames(tester);
    expect(check, findsNothing);
    expect(fake.calls.where((c) => c == 'inPersonFinalize'), hasLength(1));
    await close(tester);
    // The wallet's own five minutes of quicker reads after a payment.
    await tester.pump(const Duration(minutes: 5));
  });

  test('a request paid by file waits for whoever asked, not for a file', () {
    Tx paid({required bool request}) => Tx(
      id: 1,
      slateId: _slate,
      direction: TxDirection.sent,
      state: TxState.waitingRecipient,
      method: TxMethod.file,
      amount: 100000000,
      fee: 700000,
      cancellable: true,
      created: DateTime(2026, 12, 26),
      flow: request ? desk.TxFlow.invoice : desk.TxFlow.payment,
    );
    expect(paid(request: true).waitsForFile, isFalse);
    expect(paid(request: false).waitsForFile, isTrue);
  });

  group('checkout', () {
    testWidgets('its answer is sent, and the approval shows', (tester) async {
      await payAgain(tester, [_row()], shop: true);
      expect(fake.posted, [_slate]);
      expect(find.text(_l.deskCoApproved('shop.example')), findsOneWidget);
      expect(find.text(_l.deskCoReference('4821')), findsOneWidget);
      expect(fake.checkoutLog.book.checkouts[_slate], const CheckoutMark(domain: 'shop.example'));
      await close(tester);
    });

    testWidgets('opened for another shop: not approved there, and the first shop stays with the payment', (tester) async {
      const first = CheckoutMark(domain: 'other.example');
      await fake.checkoutLog.markCheckout(_slate, first);
      await payAgain(tester, [_row()], shop: true);
      expect(find.text(_l.deskInvPayerAlreadyAnswered), findsOneWidget);
      expect(fake.posted, isEmpty);
      expect(fake.checkoutLog.book.checkouts[_slate], first);
      await close(tester);
    });

    testWidgets('refused by the shop before: the refusal is kept until a route takes the answer', (tester) async {
      fake.inPersonRoutes = const [InPersonRoutePost(route: _http, outcome: InPersonRouteOutcome.failed, reason: 'unreachable')];
      const kept = CheckoutMark(domain: 'shop.example', refused: true, why: 'expired');
      await fake.checkoutLog.markCheckout(_slate, kept);
      await payAgain(tester, [_row()], shop: true);
      expect(find.text(_l.deskIpAnswerUnsent), findsOneWidget);
      expect(fake.checkoutLog.book.checkouts[_slate], kept);
      fake.inPersonRoutes = const [InPersonRoutePost(route: _http, outcome: InPersonRouteOutcome.accepted)];
      await tester.tap(find.text(_l.commonRetry));
      await frames(tester);
      expect(find.text(_l.deskCoApproved('shop.example')), findsOneWidget);
      expect(fake.checkoutLog.book.checkouts[_slate], const CheckoutMark(domain: 'shop.example'));
      await close(tester);
    });
  });
}
