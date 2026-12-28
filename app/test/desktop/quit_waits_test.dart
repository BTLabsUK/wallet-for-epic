// SPDX-License-Identifier: Apache-2.0
// Closing the app asks while any call that sends, posts or cancels a payment runs, whoever made
// it, and "Close when it finishes" closes only when the payment did not fail.
import 'dart:async';
import 'dart:io';

import 'package:epic_wallet/src/desktop/app/close_guard.dart';
import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/data/invoices.dart';
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/send_screen.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart' as core;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'review_password.dart';

final _l = englishStrings;
const _password = 'test-pass-1234';

/// Its calls wait at [gate].
class _Slow extends core.FakeWalletSession {
  _Slow()
    : super(
        transactions: [
          core.fakeTx(id: 7, slateId: 's7', kind: core.TxKind.sent, status: core.TxStatus.awaitingRecipient, amountDebited: BigInt.from(1100), fee: BigInt.from(100)),
          core.fakeTx(id: 8, slateId: 's8', status: core.TxStatus.awaitingConfirmation, flow: core.TxFlow.invoice, amountCredited: BigInt.from(500), cancellable: true),
          core.fakeTx(id: 9, slateId: 's9', kind: core.TxKind.sent, status: core.TxStatus.awaitingRecipient, amountDebited: BigInt.from(1100), recoverable: true),
        ],
      );

  Completer<void>? gate;

  @override
  Future<List<core.TxEntry>> transactions({bool refresh = true}) async {
    await gate?.future;
    return super.transactions(refresh: refresh);
  }

  @override
  Future<core.CancelOutcome> cancelTransaction({required int txId}) async {
    await gate?.future;
    return super.cancelTransaction(txId: txId);
  }

  @override
  Future<void> postFinished(String text) async => await gate?.future;

  @override
  Future<core.TxEntry> finalizeAndPost({required String slateJson}) async {
    await gate?.future;
    return super.finalizeAndPost(slateJson: slateJson);
  }

  @override
  Future<core.PaidRequestFile> payRequestFile({required String slateJson, required BigInt amount, BigInt? maxFee}) async {
    await gate?.future;
    return super.payRequestFile(slateJson: slateJson, amount: amount, maxFee: maxFee);
  }

  @override
  Future<core.PaidInvoice> resendInvoiceReply({required String slateId}) async {
    await gate?.future;
    return super.resendInvoiceReply(slateId: slateId);
  }
}

/// Its lock fails with [lockError], when set.
class _Locks extends MockDeskWallet {
  _Locks() : super(delay: const Duration(seconds: 3));

  Object? lockError;

  @override
  Future<void> lock() async {
    if (lockError case final e?) throw e;
    await super.lock();
  }
}

void main() {
  group('the wallet', () {
    late Directory dir;
    late _Slow session;
    late LepicDeskWallet w;
    late ProviderContainer container;

    setUp(() async {
      dir = Directory.systemTemp.createTempSync('quit-waits-');
      session = _Slow();
      w = LepicDeskWallet(
        service: core.FakeWalletService(password: _password, session: session)..existingWallets.add('${dir.path}/wallets/mainnet'),
        walletDir: (chain) async => WalletRegistry.firstWalletDir(dir.path, chain),
        secrets: MemorySecretStore(),
        filesDir: () async => dir,
        nodePoll: const Duration(hours: 1),
      );
      expect(await w.unlock(_password), isTrue);
      await w.transactions();
      container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(w)]);
    });

    tearDown(() async {
      container.dispose();
      await w.dispose();
      dir.deleteSync(recursive: true);
    });

    final calls = <String, Future<Object?> Function()>{
      'a split': () => w.splitOutputs(2),
      'a consolidate': () => w.consolidateOutputs(),
      'Post again': () => w.repostTx(7),
      'Send again': () => w.resendTx(7),
      'a finished payment posted': () => w.postFinished('text'),
      'a response finalized': () => w.finalizeText('{"id":"s7","sta":"S2"}'),
      'a request file paid': () =>
          w.payRequestFile(const RequestFile(slateId: 'r1', amount: 1000, fee: 100, feeKnown: true, json: '{}', source: 'pasted'), password: _password),
      'an answer sent again': () => w.retryInvoiceReply('r1'),
      'a cancel': () => w.cancelTx(7),
      'Recover coins': () => w.recoverTx(7),
      'a request payment cancelled': () => w.cancelRequestPayment('s8'),
      'a payment of a linked device cancelled': () => w.deviceHost(online: () => true)!.cancelTransaction(7),
    };
    for (final name in calls.keys) {
      test('$name counts while it runs', () async {
        expect(container.read(deskSendingProvider), 0);
        final gate = session.gate = Completer<void>();
        // A failed check must not leave the wallet waiting in tearDown.
        addTearDown(() {
          session.gate = null;
          if (!gate.isCompleted) gate.complete();
        });
        final done = calls[name]!().then<void>((_) {}, onError: (_) {});
        await Future<void>.delayed(const Duration(milliseconds: 60));
        expect(container.read(deskSendingProvider), 1);
        session.gate = null;
        gate.complete();
        await done;
        expect(container.read(deskSendingProvider), 0);
      });
    }

    test('Recover coins the node refused is a failure, so the app stays open to show it', () async {
      session.recoverOutcome = core.RecoverOutcome.refused;
      expect(await w.recoverTx(9), core.RecoverOutcome.refused);
      expect(w.payingOut.failures, 1);
    });
  });

  group('the app', () {
    late _Locks w;
    late int quits;

    /// What the quit fails with, when set.
    Object? quitError;

    /// A payment that can be cancelled.
    late int waiting;

    Future<ProviderContainer> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      quits = 0;
      quitError = null;
      w = _Locks();
      final container = ProviderContainer(
        overrides: [deskApiProvider.overrideWithValue(w), deskQuitProvider.overrideWithValue(() async {
            quits++;
            if (quitError case final e?) throw e;
          }), deskStartProvider.overrideWithValue(DeskRoute.overview)],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const DeskApp()));
      await tester.pumpAndSettle();
      waiting = container.read(deskProvider).txs!.firstWhere((t) => t.cancellable && !t.needsSpendBack).id;
      return container;
    }

    Future<void> frames(WidgetTester tester, [int n = 5]) async {
      for (var i = 0; i < n; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> quit(WidgetTester tester) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyQ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await frames(tester);
    }

    testWidgets('Quit: a lock that fails is told, the app stays open, and Quit works again', (tester) async {
      final c = await pump(tester);
      w.lockError = StateError('x');
      await quit(tester);
      expect(tester.takeException(), isNull);
      expect(quits, 0, reason: 'the wallet is still open');
      expect(c.read(deskNavProvider).route, DeskRoute.overview);
      expect(c.read(deskClosingProvider), isFalse);
      expect(find.text(_l.deskBarClosing), findsNothing);
      expect(find.text(_l.deskErrSomethingWrong), findsOneWidget);
      expect(find.text('Lock wallet: Not done'), findsOneWidget);
      w.lockError = null;
      await quit(tester);
      await frames(tester, 60);
      expect(quits, 1);
    });

    testWidgets('Quit that fails after the lock is told, and Quit works again', (tester) async {
      final c = await pump(tester);
      quitError = StateError('x');
      await quit(tester);
      await frames(tester, 60);
      expect(tester.takeException(), isNull);
      expect(quits, 1);
      expect(c.read(deskNavProvider).route, DeskRoute.unlock);
      expect(c.read(deskClosingProvider), isFalse);
      expect(find.text(_l.deskErrSomethingWrong), findsOneWidget);
      expect(find.text('Quit: Not done'), findsOneWidget);
      quitError = null;
      // Unlock has no Ctrl+Q: the window's close.
      unawaited(deskCloseWindow(tester.element(find.byType(DeskCloseGuard)) as WidgetRef));
      await frames(tester);
      expect(quits, 2);
    });

    testWidgets('Quit asks while a payment is cancelled, and says so', (tester) async {
      await pump(tester);
      unawaited(w.cancelTx(waiting).then<void>((_) {}, onError: (_) {}));
      await frames(tester);
      expect(find.text(_l.deskSlotSending), findsNothing, reason: 'nothing is being sent');
      await quit(tester);
      expect(quits, 0);
      expect(find.text('A payment is being cancelled'), findsOneWidget);
      expect(find.text(_l.deskBarSendRunningTitle), findsNothing);
      await tester.tap(find.text('Close when it finishes'));
      await frames(tester, 3);
      // The toast and the close button's own words.
      expect(find.text('Closes when it finishes'), findsWidgets);
      await frames(tester, 60);
      expect(quits, 1, reason: 'the cancel went through');
    });

    testWidgets('Quit asks while a payment is posted again', (tester) async {
      await pump(tester);
      unawaited(w.repostTx(waiting).then<void>((_) {}, onError: (_) {}));
      await frames(tester);
      await quit(tester);
      expect(quits, 0);
      expect(find.text(_l.deskBarSendRunningTitle), findsOneWidget);
      await tester.tap(find.text(_l.deskBarKeepOpen));
      await frames(tester, 60);
      expect(quits, 0);
    });

    // After "Close when it finishes", a payment that failed keeps the app open: its result has to
    // be read, and may need a step of the user.
    final failing = <String, Future<Object?> Function(ProviderContainer c)>{
      'an error': (c) => c.read(deskSendingProvider.notifier).during(() => Future<void>.delayed(const Duration(seconds: 3), () => throw StateError('no'))),
      'a refused send': (c) => c.read(deskProvider.notifier).send(const SendRequest(method: TxMethod.epicbox, amount: 1000, to: 'offline')),
      'a refused cancel': (c) {
        w.nextCancelRefusal = core.WalletErrorKind.inPool;
        return w.cancelTx(waiting);
      },
    };
    for (final name in failing.keys) {
      testWidgets('$name: the app stays open', (tester) async {
        final container = await pump(tester);
        unawaited(failing[name]!(container).then<void>((_) {}, onError: (_) {}));
        await frames(tester, 2);
        expect(container.read(deskSendingProvider), greaterThan(0));
        container.read(deskCloseAfterSendProvider.notifier).set(true);
        await frames(tester, 200);
        expect(container.read(deskSendingProvider), 0);
        expect(quits, 0);
        expect(container.read(deskCloseAfterSendProvider), isFalse, reason: 'the next payment does not close it either');
      });
    }

    testWidgets('one of two payments failed: the app stays open after the other', (tester) async {
      final container = await pump(tester);
      final sending = container.read(deskSendingProvider.notifier);
      final first = Completer<void>(), second = Completer<void>();
      unawaited(sending.during(() => first.future).then<void>((_) {}, onError: (_) {}));
      unawaited(sending.during(() => second.future));
      container.read(deskCloseAfterSendProvider.notifier).set(true);
      first.completeError(StateError('no'));
      await frames(tester);
      expect(find.text(_l.deskBarStaysOpen), findsOneWidget);
      second.complete();
      await frames(tester, 40);
      expect(quits, 0);
    });

    testWidgets('a payment that failed before the choice does not keep the app open', (tester) async {
      final container = await pump(tester);
      final sending = container.read(deskSendingProvider.notifier);
      final first = Completer<void>(), second = Completer<void>();
      // The second starts as the first ends: the number of those running stays the same.
      unawaited(sending.during(() => first.future).then<void>((_) {}, onError: (_) => sending.during(() => second.future)));
      first.completeError(StateError('no'));
      await frames(tester);
      expect(container.read(deskSendingProvider), 1);
      container.read(deskCloseAfterSendProvider.notifier).set(true);
      await frames(tester);
      second.complete();
      await frames(tester, 40);
      expect(quits, 1);
    });

    for (final failed in [false, true]) {
      testWidgets('the payment ${failed ? 'failed' : 'ended'} as Close when it finishes was pressed: the app ${failed ? 'stays open' : 'closes'}', (tester) async {
        final container = await pump(tester);
        final call = Completer<void>();
        unawaited(container.read(deskSendingProvider.notifier).during(() => call.future).then<void>((_) {}, onError: (_) {}));
        await frames(tester);
        await quit(tester);
        final choice = tester.widget<EButton>(find.widgetWithText(EButton, 'Close when it finishes'));
        // Both before the next frame.
        choice.onPressed!();
        failed ? call.completeError(StateError('no')) : call.complete();
        await frames(tester, 40);
        expect(quits, failed ? 0 : 1);
        expect(container.read(deskCloseAfterSendProvider), isFalse);
        expect(find.text(_l.deskBarStaysOpen), failed ? findsOneWidget : findsNothing);
      });
    }

    for (final failed in [false, true]) {
      testWidgets('one of two payments ${failed ? 'failed' : 'ended'} while the question was open: the app ${failed ? 'stays open' : 'closes'} after the other', (tester) async {
        final container = await pump(tester);
        final sending = container.read(deskSendingProvider.notifier);
        final first = Completer<void>(), second = Completer<void>();
        unawaited(sending.during(() => first.future).then<void>((_) {}, onError: (_) {}));
        unawaited(sending.during(() => second.future));
        await frames(tester);
        await quit(tester);
        failed ? first.completeError(StateError('no')) : first.complete();
        await frames(tester);
        await tester.tap(find.text('Close when it finishes'));
        await frames(tester);
        expect(find.text(_l.deskBarStaysOpen), failed ? findsOneWidget : findsNothing);
        expect(container.read(deskCloseAfterSendProvider), !failed);
        second.complete();
        await frames(tester, 40);
        expect(quits, failed ? 0 : 1);
      });
    }

    // Nothing was sent: the review asks for the password again.
    testWidgets('a wrong password in the review: the app stays open', (tester) async {
      final container = await pump(tester);
      container.read(deskNavProvider.notifier).reset(DeskRoute.send, const SendArgs(step: SendStep.review, recipient: 'esXyz1234567890abcdefghijk@box.epic.invalid', amount: '1', epicboxHealth: ServiceHealth.ok));
      await frames(tester, 100);
      await enterReviewPassword(tester, 'wrong');
      await tester.tap(find.text('Send 1.0\u00a0EPIC'));
      await frames(tester, 2);
      expect(container.read(deskSendingProvider), 1);
      container.read(deskCloseAfterSendProvider.notifier).set(true);
      await frames(tester, 200);
      expect(container.read(deskSendingProvider), 0);
      expect(find.text(_l.deskSendWrongPassword), findsOneWidget);
      expect(quits, 0);
      expect(container.read(deskCloseAfterSendProvider), isFalse);
    });
  });
}
