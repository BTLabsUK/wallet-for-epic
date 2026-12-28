// SPDX-License-Identifier: Apache-2.0
// A payment that ends while the app locks, for the tests of how its end is told on Unlock.

import 'dart:async';
import 'dart:convert';

import 'package:epic_wallet/src/cancel_final.dart' show CancelResult;
import 'package:epic_wallet/src/checkout_request.dart';
import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/app/shell.dart' show deskLockingProvider;
import 'package:epic_wallet/src/desktop/data/files.dart';
import 'package:epic_wallet/src/desktop/data/invoices.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/mock_fixtures.dart' show mockTip;
import 'package:epic_wallet/src/models.dart' show Approval, TxEntry, WalletError, WalletErrorKind;
import 'package:epic_wallet/src/net/http_types.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const gonePassword = 'correct horse';

/// Its payments and its lock run until the test ends them.
class GoneWallet extends MockDeskWallet {
  GoneWallet() : super(delay: Duration.zero);

  final run = Completer<void>();
  final closing = Completer<void>();
  bool started = false;

  /// What the payment returns, when it does not fail.
  Object? result;

  Future<T> _held<T>() async {
    started = true;
    await run.future;
    return result as T;
  }

  @override
  Future<IncomingInvoice> payInvoice(String slateId, {required int amount, required String? password, BigInt? maxFee}) => _held();

  @override
  Future<ReceivedFile> payRequestFile(RequestFile file, {required String? password, BigInt? maxFee}) => _held();

  @override
  Future<Tx> finalizeText(String text) => _held();

  @override
  Future<SelfSend> splitOutputs(int outputs, {Approval? approval}) => _held();

  @override
  Future<SelfSend> consolidateOutputs({Approval? approval}) => _held();

  @override
  Future<void> repostTx(int id) => _held<void>();

  @override
  Future<void> lock() async {
    await closing.future;
    await super.lock();
  }
}

/// What the In Person payment answers with, at the test's word.
class _Answers extends FakeEpic1 {
  _Answers(this.wallet);

  final GoneWallet wallet;

  /// The next code to pay waits for the test's word too.
  bool holdsCode = false;

  @override
  Future<InPersonCodeMade> inPersonSend({required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    if (holdsCode) {
      wallet.started = true;
      await wallet.run.future;
    }
    return super.inPersonSend(amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options);
  }

  /// Finishing waits for the test's word; [finished] is its payment then.
  bool holdsFinish = false;
  TxEntry? finished;

  @override
  Future<TxEntry> inPersonFinalize({required String slateId, required int answer}) async {
    if (holdsFinish) {
      wallet.started = true;
      await wallet.run.future;
    }
    final tx = await super.inPersonFinalize(slateId: slateId, answer: answer);
    return finished ?? tx;
  }

  @override
  Future<InPersonAnswerMade> inPersonPay(List<int> code, {required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    wallet.started = true;
    await wallet.run.future;
    return super.inPersonPay(code, amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options);
  }
}

class GoneInPersonWallet extends GoneWallet {
  late final answers = _Answers(this)
    ..inPersonClaim = null
    // Ten blocks left before the request's cutoff.
    ..inPersonCutoff = BigInt.from(mockTip + 10);

  @override
  Epic1Wallet? get epic1 => answers;

  int relists = 0;

  @override
  Future<void> relist() {
    relists++;
    return super.relist();
  }

  /// The payments the wallet lists, when set.
  List<Tx>? rows;

  @override
  Future<List<Tx>> transactions() async => rows ?? await super.transactions();

  /// The next cancel waits for the test's word.
  bool holdsCancel = false;

  /// The payments a cancel was asked for, and how it ends.
  final cancelled = <int>[];
  CancelResult cancelResult = CancelResult.cancelled;

  @override
  Future<CancelResult> cancelTx(int id) async {
    cancelled.add(id);
    if (holdsCancel) {
      started = true;
      await run.future;
    }
    return cancelResult;
  }
}

Tx goneTx({bool posted = true, bool notPosted = false}) => Tx(
  id: 77,
  slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b1',
  direction: TxDirection.sent,
  state: posted ? TxState.posted : TxState.waitingRecipient,
  method: TxMethod.file,
  amount: 1000,
  fee: 100,
  created: DateTime(2026, 11, 20),
  notPosted: notPosted,
);

late GoneWallet wallet;
late ProviderContainer c;

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 3; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await t.pump(const Duration(milliseconds: 250));
  }
}

Future<void> open(WidgetTester t, GoneWallet w, {DeskFiles? files}) async {
  t.view.physicalSize = const Size(1280, 1000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  wallet = w;
  c = ProviderContainer(
    overrides: [
      deskApiProvider.overrideWithValue(wallet),
      if (files != null) deskFilesProvider.overrideWithValue(files),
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
  c.read(deskNavProvider.notifier).reset(DeskRoute.contacts);
  await t.pumpWidget(UncontrolledProviderScope(container: c, child: const DeskApp()));
  await settle(t);
}

BuildContext on() => deskNavigatorKey.currentContext!;

/// The payment under way ends, with [error] or not, during a lock.
Future<void> endsLocked(WidgetTester t, {Object? error}) async {
  expect(wallet.started, isTrue, reason: 'the payment is under way');
  await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await t.sendKeyEvent(LogicalKeyboardKey.keyL);
  await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await settle(t);
  expect(c.read(deskLockingProvider), isTrue);
  error == null ? wallet.run.complete() : wallet.run.completeError(error);
  await settle(t);
  wallet.closing.complete();
  await settle(t);
  expect(c.read(deskNavProvider).route, DeskRoute.unlock);
}

Future<void> end(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 30));
  expect(t.takeException(), isNull);
}

// The quiet line and the cards.
void told(String words) => expect(find.text(words), findsOneWidget);
void toldOnce() => expect(c.read(noticeProvider).all, hasLength(1));

// A call cut by the wallet's closing: nothing tells whether it went out.
final unclear = DeskError.l10n((l) => l.deskErrInterruptedLock, walletError: const WalletError(kind: WalletErrorKind.cancelled, message: 'closed', mayBeStored: true));
