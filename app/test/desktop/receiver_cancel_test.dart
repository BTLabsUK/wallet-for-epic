// SPDX-License-Identifier: Apache-2.0
// Cancelling an incoming, unconfirmed payment on the desktop: the button follows the
// core's `cancellable` flag, the dialog speaks of a payment, and a refusal (the node already has
// it) is a toast that leaves the row. The send cancel keeps its words.
import 'dart:io';

import 'package:epic_wallet/src/cancel_final.dart' show CancelResult;
import 'package:epic_wallet/src/desktop/data/clock.dart';
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_detail.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/wallet_service.dart' as core;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

const _password = 'test-pass-1234';

/// Records cancels; refuses them as the core does for a payment the node has.
class _Desk extends MockDeskWallet {
  _Desk({this.refuse = false}) : super(delay: Duration.zero);

  final bool refuse;
  final List<int> cancelled = [];

  @override
  Future<CancelResult> cancelTx(int id, {bool spendBack = true}) async {
    cancelled.add(id);
    if (refuse) throw const DeskError(cancelRefusedText, cancelRefused: true);
    return super.cancelTx(id);
  }
}

final _now = DateTime(2026, 10, 25, 12);

Tx _tx({required bool incoming, TxState state = TxState.posted, bool cancellable = true, bool fromBackup = false, TxMethod method = TxMethod.epicbox, bool notPosted = false, DateTime? created, bool senderPosted = false, bool senderCancelled = false}) => Tx(
  id: 77,
  slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b1',
  direction: incoming ? TxDirection.received : TxDirection.sent,
  state: state,
  method: method,
  amount: 250000000,
  fee: incoming ? 0 : 7000000,
  created: created ?? DateTime(2026, 10, 20),
  counterparty: 'esAlice@epicbox.example',
  senderPosted: senderPosted,
  senderCancelled: senderCancelled,
  cancellable: cancellable,
  fromBackup: fromBackup,
  notPosted: notPosted,
);

Future<void> _pump(WidgetTester tester, Tx tx, _Desk desk) async {
  tester.view.physicalSize = const Size(900, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(desk), deskClockProvider.overrideWithValue(() => _now)]);
  addTearDown(container.dispose);
  await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildDeskTheme(Brightness.dark),
        home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: TxDetail(tx: tx))),
      ),
    ),
  );
  // A confirming row animates for ever, so no pumpAndSettle here.
  await tester.pump(const Duration(milliseconds: 400));
}

Finder get _cancelButton => find.widgetWithText(EButton, 'Cancel payment');

/// Unmounts the detail and lets Riverpod's auto-dispose timer run before the test ends.
Future<void> _end(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 1));
}

void main() {
  group('the Cancel button', () {
    testWidgets('is offered for an incoming payment the core can cancel', (tester) async {
      await _pump(tester, _tx(incoming: true), _Desk());
      expect(_cancelButton, findsOneWidget);
    });

    testWidgets('is hidden for a confirmed or non-cancellable incoming payment', (tester) async {
      await _pump(tester, _tx(incoming: true, state: TxState.confirmed), _Desk());
      expect(_cancelButton, findsNothing);
      await _pump(tester, _tx(incoming: true, cancellable: false), _Desk());
      expect(_cancelButton, findsNothing);
      await _pump(tester, _tx(incoming: true, fromBackup: true), _Desk());
      expect(_cancelButton, findsNothing);
      await _pump(tester, _tx(incoming: true, state: TxState.cancelled), _Desk());
      expect(_cancelButton, findsNothing);
      await _end(tester);
    });

    testWidgets('a send only while it waits for the recipient', (tester) async {
      await _pump(tester, _tx(incoming: false, state: TxState.waitingRecipient), _Desk());
      expect(_cancelButton, findsOneWidget);
      await _pump(tester, _tx(incoming: false, state: TxState.waitingRecipient, cancellable: false), _Desk());
      expect(_cancelButton, findsNothing, reason: 'the core says no');
      await _pump(tester, _tx(incoming: false, state: TxState.confirming), _Desk());
      expect(_cancelButton, findsNothing);
    });

    // A Link send (HTTP or Tor) is finalized and posted in one step: once out, it is a sent
    // payment like any other, never cancelled in the wallet while the recipient has the coins.
    testWidgets('a send the node refused stays cancellable', (tester) async {
      await _pump(tester, _tx(incoming: false, method: TxMethod.tor, cancellable: false, notPosted: true), _Desk());
      expect(_cancelButton, findsOneWidget, reason: 'its outputs stay locked otherwise');
    });

    for (final method in [TxMethod.http, TxMethod.tor, TxMethod.epicbox]) {
      testWidgets('a posted ${method.name} send has no Cancel', (tester) async {
        await _pump(tester, _tx(incoming: false, method: method), _Desk());
        expect(_cancelButton, findsNothing);
        await _pump(tester, _tx(incoming: false, method: method, cancellable: false), _Desk());
        expect(_cancelButton, findsNothing);
      });
    }
  });

  // 2026-10-25: once this wallet signed and returned its half, the sender can post at
  // any time, so Cancel waits out receiveCancelHold and any sender report (models.dart).
  group('the hold on an incoming payment', () {
    Tx waiting({required Duration ago, bool senderPosted = false}) =>
        _tx(incoming: true, state: TxState.waitingRecipient, created: _now.subtract(ago), senderPosted: senderPosted);

    testWidgets('inside the hold: no Cancel, the status box says when it comes', (tester) async {
      await _pump(tester, waiting(ago: const Duration(minutes: 5)), _Desk());
      expect(_cancelButton, findsNothing);
      expect(find.byKey(const ValueKey('tx-cancel-hold')), findsOneWidget);
      expect(find.text('Cancel becomes possible in 10 minutes if the sender has not posted it.'), findsOneWidget);
      await _end(tester);
    });

    testWidgets('after the hold: a quiet Cancel, no small print', (tester) async {
      await _pump(tester, waiting(ago: const Duration(minutes: 40)), _Desk());
      expect(_cancelButton, findsOneWidget);
      expect(tester.widget<EButton>(_cancelButton).kind, EBtnKind.ghost);
      expect(find.byKey(const ValueKey('tx-cancel-hold')), findsNothing);
      expect(find.textContaining('Accepted'), findsNothing);
      await _end(tester);
    });

    testWidgets('while the sender reports it posted: no Cancel, the line says so', (tester) async {
      await _pump(tester, waiting(ago: const Duration(minutes: 40), senderPosted: true), _Desk());
      expect(_cancelButton, findsNothing);
      expect(find.text(_l.txDetailsCancelWhileReported), findsOneWidget);
      expect(find.byKey(const ValueKey('tx-sender-posted')), findsOneWidget);
      await _end(tester);
    });

    testWidgets('its sender cancelled it: Cancel at once, the ordinary button, no line to weigh', (tester) async {
      await _pump(
        tester,
        _tx(incoming: true, state: TxState.waitingRecipient, created: _now.subtract(const Duration(minutes: 2)), senderPosted: true, senderCancelled: true),
        _Desk(),
      );
      expect(tester.widget<EButton>(_cancelButton).kind, EBtnKind.danger);
      expect(find.byKey(const ValueKey('tx-cancel-hold')), findsNothing);
      expect(find.byKey(const ValueKey('tx-sender-cancelled')), findsOneWidget);
      expect(find.byKey(const ValueKey('tx-sender-posted')), findsNothing);
      expect(find.textContaining('Accepted'), findsNothing);
      await _end(tester);
    });

    testWidgets('a send keeps its red Cancel', (tester) async {
      await _pump(tester, _tx(incoming: false, state: TxState.waitingRecipient, created: _now.subtract(const Duration(minutes: 2))), _Desk());
      expect(tester.widget<EButton>(_cancelButton).kind, EBtnKind.danger);
      expect(find.byKey(const ValueKey('tx-cancel-hold')), findsNothing);
    });
  });

  group('the dialog', () {
    testWidgets('for an incoming payment speaks of the payment and the node check', (tester) async {
      final desk = _Desk();
      await _pump(tester, _tx(incoming: true), desk);
      await tester.tap(_cancelButton);
      await tester.pumpAndSettle();
      expect(find.text('Cancel this payment?'), findsOneWidget);
      // The phone's words: never spendable, so nothing "leaves your balance".
      expect(find.textContaining('leaves your balance'), findsNothing);
      expect(find.textContaining('Nothing has arrived yet'), findsOneWidget);
      expect(find.textContaining('If the sender still sends it'), findsOneWidget);
      expect(find.textContaining('shows as received'), findsOneWidget);
      expect(find.textContaining('week'), findsNothing);
      expect(find.textContaining('locked amount'), findsNothing);
      await tester.tap(find.text(_l.deskTxCancelKeep));
      await tester.pumpAndSettle();
      expect(desk.cancelled, isEmpty);
    });

    testWidgets('for a send is unchanged', (tester) async {
      final desk = _Desk();
      await _pump(tester, _tx(incoming: false, state: TxState.waitingRecipient), desk);
      await tester.tap(_cancelButton);
      // A waiting send's step animates for ever: pump the dialog in, no settle.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(find.text('Cancel this payment?'), findsOneWidget);
      expect(find.textContaining(_l.txDetailsCancelSendBody), findsOneWidget, reason: 'the dialog only: no quiet line under Cancel');
      // In the dialog only: no note beside the Cancel button.
      expect(find.text(_l.cancelMoreInHelp), findsOneWidget);
      // The pane's button and the dialog's confirm say the same.
      expect(find.text('Cancel payment'), findsNWidgets(2));
    });
  });

  group('the result', () {
    testWidgets('a refusal is news, not an error: the info toast, and the row stays', (tester) async {
      final desk = _Desk(refuse: true);
      await _pump(tester, _tx(incoming: true), desk);
      await tester.tap(_cancelButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel payment').last);
      await tester.pumpAndSettle();
      expect(desk.cancelled, [77]);
      expect(find.text(_l.txDetailsCancelRefusedOnNetwork), findsOneWidget);
      expect(find.text(cancelRefusedText), findsNothing, reason: 'not the red error toast');
      expect(find.text(_l.deskTxCancelled), findsNothing);
      expect(_cancelButton, findsNothing, reason: 'the node has it: Cancel stays away for this visit');
    });

    testWidgets('a cancel that goes through says so', (tester) async {
      final desk = _Desk();
      await _pump(tester, _tx(incoming: true), desk);
      await tester.tap(_cancelButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel payment').last);
      await tester.pumpAndSettle();
      expect(desk.cancelled, [77]);
      expect(find.text(_l.deskTxCancelled), findsOneWidget);
    });

    testWidgets('a cancelled receive says a late post still arrives; a cancelled send does not', (tester) async {
      await _pump(tester, _tx(incoming: true, state: TxState.cancelled), _Desk());
      expect(find.text(_l.txDetailsCancelledIncoming), findsOneWidget);
      await _pump(tester, _tx(incoming: false, state: TxState.cancelled), _Desk());
      expect(find.text(_l.deskTxNowCancelledSend), findsOneWidget);
      expect(find.textContaining('still arrives'), findsNothing);
    });
  });

  group('deskTx', () {
    core.TxEntry entry({bool cancellable = true, core.TxFlow flow = core.TxFlow.payment}) =>
        core.fakeTx(id: 7, slateId: 'a1', kind: core.TxKind.received, cancellable: cancellable, flow: flow);

    test('carries the core flag; an issued invoice request is not offered', () {
      expect(deskTx(entry(), tip: 10, minConf: 3, fallbackId: -1).cancellable, isTrue);
      expect(deskTx(entry(cancellable: false), tip: 10, minConf: 3, fallbackId: -1).cancellable, isFalse);
      expect(deskTx(entry(flow: core.TxFlow.invoice), tip: 10, minConf: 3, fallbackId: -1).cancellable, isFalse);
    });
  });

  group('LepicDeskWallet.cancelTx', () {
    late Directory dir;
    late _Session session;
    late LepicDeskWallet wallet;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('desk-cancel-test-');
      session = _Session();
      wallet = LepicDeskWallet(
        service: core.FakeWalletService(password: _password, session: session),
        walletDir: (_) async => (await Directory('${dir.path}/w').create(recursive: true)).path,
        secrets: MemorySecretStore(),
        filesDir: () async => dir,
        nodePoll: const Duration(hours: 1),
      );
      await wallet.createWallet(name: 'Main', password: _password);
      expect(await wallet.unlock(_password), isTrue);
      await wallet.sync();
    });

    tearDown(() async {
      await wallet.dispose();
      await dir.delete(recursive: true);
    });

    test('a payment in the node pool is refused with the toast text and stays', () async {
      session.refuse = true;
      await expectLater(
        wallet.cancelTx(7),
        throwsA(isA<DeskError>().having((e) => e.message, 'message', cancelRefusedText)),
      );
      expect(session.cancelCalls, [7]);
      final rows = await wallet.transactions();
      expect(rows.single.state, isNot(TxState.cancelled));
      expect(rows.single.cancellable, isTrue);
    });

    test('a payment the node has not seen is cancelled and the list reloads', () async {
      await wallet.cancelTx(7);
      expect(session.cancelCalls, [7]);
      expect((await wallet.transactions()).single.state, TxState.cancelled);
    });

    test('Recover coins on an id the wallet does not have says so, as Send again does', () async {
      await expectLater(
        wallet.recoverTx(8),
        throwsA(isA<DeskError>().having((e) => e.message, 'message', _l.deskErrTxNotFound)),
      );
    });
  });
}

/// One incoming payment; the core refuses its cancel when [refuse] is set, as LEPIC does for a
/// payment in the node's pool.
class _Session extends core.FakeWalletSession {
  _Session() {
    transactionsValue = [core.fakeTx(id: 7, slateId: 'a1', kind: core.TxKind.received, cancellable: true)];
  }

  bool refuse = false;
  final List<int> cancelCalls = [];

  @override
  Future<void> cancelTransaction({required int txId}) async {
    cancelCalls.add(txId);
    if (refuse) throw const core.WalletError(kind: core.WalletErrorKind.invalidArgument, message: 'the node has this payment in its pool');
    transactionsValue = [core.fakeTx(id: txId, slateId: 'a1', kind: core.TxKind.receivedCancelled, status: core.TxStatus.cancelled)];
  }
}
