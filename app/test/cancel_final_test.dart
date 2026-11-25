// SPDX-License-Identifier: Apache-2.0
// Cancel made honest and final (2026-10-30): a payment the other side can no longer
// finish without this wallet is a plain cancel, no fee. One the other side may finish anyway (an
// invoice this wallet paid, a send both wallets signed) is cancelled AND its coins are spent back
// to this wallet in the same action, so the old payment can never complete: no extra step, one
// line in the dialog names the network fee. A spend back that fails is tried again while the
// wallet is open, and the cancelled payment reads "may still finish" until its coins are spent.
import 'dart:async';

import 'package:epic_wallet/src/cancel_final.dart';
import 'package:epic_wallet/src/desktop/data/clock.dart';
import 'package:epic_wallet/src/errors.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_detail.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart' hide TxFlow;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart';
import 'package:epic_wallet/src/sender_cancel.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/ui/cancel_dialog.dart' show cancelForSureKey;
import 'package:epic_wallet/src/ui/kit/kit_button.dart' show KitButton;
import 'package:epic_wallet/src/ui/common.dart' show DangerButton;
import 'package:epic_wallet/src/ui/notices.dart';
import 'package:epic_wallet/src/ui/tx_details_screen.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/amounts.dart';

final _l = englishStrings;
final DateTime _now = DateTime(2026, 10, 30, 12);
int _at(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;
final BigInt _tip = BigInt.from(2500000);

const _coinA = 'aa00000000000000000000000000000000000000000000000000000000000000aa';
const _coinB = 'bb00000000000000000000000000000000000000000000000000000000000000bb';
const _other = 'cc00000000000000000000000000000000000000000000000000000000000000cc';

/// An outgoing payment: an invoice this wallet paid ([TxFlow.invoice]), a send still waiting
/// for its answer, or with [finalized] one both wallets signed that the node did not take.
TxEntry _send({
  TxFlow flow = TxFlow.payment,
  bool finalized = false,
  bool cancelled = false,
  bool recoverable = false,
  bool relay = false,
  bool posted = false,
  CancelReason? reason,
}) => fakeTx(
  id: 9,
  slateId: 'pay-1',
  kind: cancelled ? TxKind.sentCancelled : TxKind.sent,
  status: cancelled
      ? TxStatus.cancelled
      : finalized
      ? TxStatus.awaitingConfirmation
      : TxStatus.awaitingRecipient,
  createdAtUnix: _at(_now.subtract(const Duration(days: 2))),
  amountDebited: epic(3),
  fee: epic(0.007),
  numInputs: 2,
  counterparty: 'esService@epicbox.epiccash.com',
  transport: 'epicbox',
  cancellable: !cancelled,
  repostable: finalized && !cancelled && !posted,
  recoverable: recoverable,
  relayCancellable: relay,
  finalizedAtUnix: finalized ? _at(_now.subtract(const Duration(days: 1))) : null,
  cancelReason: reason,
  flow: flow,
);

WalletOutput _out(String commitment, WalletOutputStatus status, {int? txId}) => WalletOutput(
  commitment: commitment,
  value: epic(2),
  status: status,
  category: status == WalletOutputStatus.unspent ? OutputCategory.spendable : null,
  isCoinbase: false,
  height: BigInt.from(2400000),
  lockHeight: BigInt.zero,
  confirmations: BigInt.from(100),
  txId: txId,
);

WalletSummary get _summary => WalletSummary(
  lastConfirmedHeight: _tip,
  minimumConfirmations: BigInt.from(3),
  total: epic(10),
  spendable: epic(7),
  awaitingConfirmation: BigInt.zero,
  awaitingFinalization: BigInt.zero,
  immature: BigInt.zero,
  locked: epic(3),
  validatedWithNode: true,
);

/// Coins A and B locked by payment 9, another coin free.
FakeWalletSession _session(TxEntry tx) => FakeWalletSession(summary: _summary, transactions: [tx])
  ..outputsValue = [
    _out(_coinA, WalletOutputStatus.locked, txId: 9),
    _out(_coinB, WalletOutputStatus.locked, txId: 9),
    _out(_other, WalletOutputStatus.unspent, txId: 3),
  ];

void main() {
  group('the relay is told of a cancel (Epicbox 3.1.0)', () {
    TxEntry received({bool relay = true}) => fakeTx(
      id: 4,
      slateId: 'in-1',
      kind: TxKind.received,
      status: TxStatus.awaitingConfirmation,
      amountCredited: epic(1),
      cancellable: true,
      relayCancellable: relay,
    );

    test('a send not yet finalized: relay first, then the local cancel, no spend back', () async {
      final tx = _send(relay: true);
      final s = _session(tx);
      expect(await CancelFinal().cancel(s, tx), CancelResult.cancelled);
      expect(s.cancelOrder, ['relay 9', 'local 9']);
      expect(s.spentToSelf, isEmpty);
    });

    test('the receiver of a send: relay first, then the local cancel, no spend back', () async {
      final tx = received();
      final s = _session(tx);
      expect(cancelSpendsBack(tx), isFalse);
      expect(await CancelFinal().cancel(s, tx), CancelResult.cancelled);
      expect(s.cancelOrder, ['relay 4', 'local 4']);
      expect(s.spentToSelf, isEmpty);
    });

    test('an invoice paid, Cancel for sure: relay, local, then the spend back', () async {
      final tx = _send(flow: TxFlow.invoice, relay: true);
      final s = _session(tx);
      expect(await CancelFinal().cancel(s, tx), CancelResult.spentBack);
      expect(s.cancelOrder, ['relay 9', 'local 9']);
      expect(s.spentToSelf.single, [_coinA, _coinB]);
    });

    test('an invoice paid, Stop waiting: relay and local, nothing spent', () async {
      final tx = _send(flow: TxFlow.invoice, relay: true);
      final s = _session(tx);
      expect(await CancelFinal().cancel(s, tx, spendBack: false), CancelResult.stoppedWaiting);
      expect(s.cancelOrder, ['relay 9', 'local 9']);
      expect(s.spentToSelf, isEmpty);
    });

    test('a cancel the relay does not hold goes to no relay', () async {
      for (final tx in [_send(), _send(flow: TxFlow.invoice), received(relay: false)]) {
        final s = _session(tx);
        await CancelFinal().cancel(s, tx);
        expect(s.relayCancelledTxIds, isEmpty, reason: tx.kind.name);
        expect(s.cancelOrder, ['local ${tx.id}']);
      }
    });

    test('an error from the relay is passed over: the local cancel and the spend back still run', () async {
      for (final error in [
        const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'down'),
        const WalletError(kind: WalletErrorKind.unsupported, message: 'no relay'),
      ]) {
        final tx = _send(flow: TxFlow.invoice, relay: true);
        final s = _session(tx)..relayCancelError = error;
        expect(await CancelFinal().cancel(s, tx), CancelResult.spentBack);
        expect(s.cancelOrder, ['relay 9', 'local 9']);
        expect(s.spentToSelf.single, [_coinA, _coinB]);
      }
    });

    test('a refused local cancel after the relay was told still fails the cancel', () async {
      final tx = _send(relay: true);
      final s = _session(tx)..cancelError = const WalletError(kind: WalletErrorKind.invalidArgument, message: 'in pool');
      await expectLater(CancelFinal().cancel(s, tx), throwsA(isA<WalletError>()));
      expect(s.cancelOrder, ['relay 9', 'local 9']);
    });

    test('a send in the pool or on chain has no cancel and no spend back', () {
      final posted = _send(finalized: true, posted: true);
      expect(posted.repostable, isFalse);
      expect(cancelSpendsBack(posted), isFalse, reason: 'it lands without this wallet');
    });

    test('a cancel from the other side is already cancelled here: the sweep does nothing', () async {
      // LEPIC cancelled it as it applied the sender's cancel: kind receivedCancelled, with the report.
      final tx = fakeTx(
        id: 4,
        slateId: 'in-1',
        kind: TxKind.receivedCancelled,
        status: TxStatus.cancelled,
        amountCredited: epic(1),
        senderReportedCancelledAtUnix: _at(_now),
      );
      expect(senderCancelled(tx), isTrue);
      expect(senderCancelPending(tx), isFalse);
      final s = _session(tx);
      await SenderCancelRelease().run(s, [tx]);
      expect(s.cancelOrder, isEmpty);
    });
  });

  group('which cancel spends back', () {
    test('an invoice paid and a send both signed: the other side may finish them', () {
      expect(cancelSpendsBack(_send(flow: TxFlow.invoice)), isTrue);
      expect(cancelSpendsBack(_send(finalized: true)), isTrue);
    });

    test('a send waiting for its answer, a receive, a cancelled one: no', () {
      expect(cancelSpendsBack(_send()), isFalse, reason: 'it cannot finish without this wallet');
      expect(cancelSpendsBack(fakeTx(id: 4, kind: TxKind.received, status: TxStatus.awaitingConfirmation, amountCredited: epic(1))), isFalse);
      expect(cancelSpendsBack(_send(flow: TxFlow.invoice, cancelled: true)), isFalse);
    });

    test('final once no coin it locked is free with its link to it', () {
      final tx = _send(flow: TxFlow.invoice, cancelled: true);
      expect(cancelledMayComplete(tx), isTrue);
      expect(cancelFinal(tx, [_out(_coinA, WalletOutputStatus.unspent, txId: 9)]), isFalse);
      expect(cancelFinal(tx, [_out(_coinA, WalletOutputStatus.locked, txId: 12), _out(_other, WalletOutputStatus.unspent, txId: 3)]), isTrue);
      expect(cancelledMayComplete(_send(cancelled: true)), isFalse, reason: 'a plain cancel is certain');
    });

    test('settled only once the coins that took over are spent on the chain', () {
      final tx = _send(flow: TxFlow.invoice, cancelled: true);
      expect(cancelSettled(tx, [_out(_coinA, WalletOutputStatus.unspent, txId: 9)]), isFalse);
      expect(cancelSettled(tx, [_out(_coinA, WalletOutputStatus.locked, txId: 12)]), isFalse, reason: 'the spend back is not mined yet');
      expect(cancelSettled(tx, [_out(_coinA, WalletOutputStatus.spent, txId: 12), _out(_other, WalletOutputStatus.unspent, txId: 3)]), isTrue);
    });
  });

  group('CancelFinal', () {
    test('a plain cancel: cancelled, nothing spent, no fee', () async {
      final s = _session(_send());
      expect(await CancelFinal().cancel(s, _send()), CancelResult.cancelled);
      expect(s.cancelledTxIds, [9]);
      expect(s.spentToSelf, isEmpty);
    });

    test('an invoice paid: cancelled, then exactly its coins spent back, in one call', () async {
      final tx = _send(flow: TxFlow.invoice);
      final s = _session(tx);
      expect(await CancelFinal().cancel(s, tx), CancelResult.spentBack);
      expect(s.cancelledTxIds, [9]);
      expect(s.spentToSelf, [
        [_coinA, _coinB],
      ]);
    });

    test('a send both signed: the same', () async {
      final tx = _send(finalized: true);
      final s = _session(tx);
      expect(await CancelFinal().cancel(s, tx), CancelResult.spentBack);
      expect(s.spentToSelf.single, [_coinA, _coinB]);
    });

    test('a refused cancel (the network has it) spends nothing', () async {
      final tx = _send(flow: TxFlow.invoice);
      final s = _session(tx)..cancelError = const WalletError(kind: WalletErrorKind.invalidArgument, message: 'in pool');
      await expectLater(CancelFinal().cancel(s, tx), throwsA(isA<WalletError>()));
      expect(s.spentToSelf, isEmpty);
    });

    test('a failed spend back is owed and goes with the next retry; spent coins are dropped', () async {
      final tx = _send(flow: TxFlow.invoice);
      final s = _session(tx)..spendToSelfError = const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'down');
      final cancels = CancelFinal();
      expect(await cancels.cancel(s, tx), CancelResult.spendBackPending);
      expect(cancels.owed, isTrue);
      // Unlocked by the cancel, as LEPIC does: still linked to the payment.
      s
        ..outputsValue = [_out(_coinA, WalletOutputStatus.unspent, txId: 9), _out(_coinB, WalletOutputStatus.unspent, txId: 9)]
        ..spendToSelfError = null;
      expect(await cancels.retry(s), isTrue);
      expect(s.spentToSelf.last, [_coinA, _coinB]);
      expect(cancels.owed, isFalse);
      expect(await cancels.retry(s), isFalse, reason: 'nothing owed');
    });

    test('a retry finds the coins spent elsewhere: nothing left to do', () async {
      final tx = _send(flow: TxFlow.invoice);
      final s = _session(tx)..spendToSelfError = const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'down');
      final cancels = CancelFinal();
      await cancels.cancel(s, tx);
      s.outputsValue = [_out(_coinA, WalletOutputStatus.locked, txId: 20)];
      expect(await cancels.retry(s), isFalse);
      expect(cancels.owed, isFalse);
      expect(s.spentToSelf, hasLength(1), reason: 'only the first, failed try');
    });

    test('the payment won the race: the spend back is refused for good, nothing owed', () async {
      final tx = _send(flow: TxFlow.invoice);
      final s = _session(tx)
        ..spendToSelfError = const WalletError(kind: WalletErrorKind.inputsSpentByOwnPayment, message: 'spent by tx 9');
      final cancels = CancelFinal();
      expect(await cancels.cancel(s, tx), CancelResult.alreadyPaid);
      expect(cancels.owed, isFalse);
      expect(await cancels.retry(s), isFalse);
      expect(s.spentToSelf, hasLength(1));
    });

    test('Recover coins asks the core once: no relay, no cancel, no spend back', () async {
      final tx = _send(finalized: true, recoverable: true);
      final s = _session(tx);
      await CancelFinal().recover(s, tx);
      expect(s.recoveredKeys, [tx.key]);
      expect(s.cancelOrder, ['recover ${tx.key}']);
      expect(s.cancelledTxIds, isEmpty);
      expect(s.spentToSelf, isEmpty);
      final after = (await s.transactions(refresh: false)).single;
      expect(after.recoverable, isFalse);
      expect(after.recovery?.state, RecoveryState.posted);
    });

    test('Recover coins costs one fee for the payment\'s coins into one', () async {
      final tx = _send(finalized: true, recoverable: true);
      expect(await recoveryFeeOf(_session(tx), tx), spendBackFee(2, 1));
      // Known once the recovery is built: the core's own figure.
      final known = copyTx(tx, note: tx.note, pairingId: tx.pairingId, recovery: TxRecovery(state: RecoveryState.posted, fee: BigInt.from(7)));
      expect(await recoveryFeeOf(_session(known), known), BigInt.from(7));
    });

    test('the spend back gives back as many coins as it spends', () async {
      final tx = _send(flow: TxFlow.invoice);
      final s = _session(tx);
      expect(await CancelFinal().cancel(s, tx), CancelResult.spentBack);
      // Two coins of 2 EPIC each: two back, about 1.996 each.
      expect(s.spentToSelfOutputs, [2]);
    });

    test('Stop waiting: only cancelled, nothing spent, nothing owed', () async {
      for (final tx in [_send(flow: TxFlow.invoice), _send(finalized: true)]) {
        final s = _session(tx);
        final cancels = CancelFinal();
        expect(await cancels.cancel(s, tx, spendBack: false), CancelResult.stoppedWaiting);
        expect(s.cancelledTxIds, [9]);
        expect(s.spentToSelf, isEmpty);
        expect(cancels.owed, isFalse);
        // Unlocked by the cancel, as LEPIC does: a later retry still spends nothing.
        s.outputsValue = [_out(_coinA, WalletOutputStatus.unspent, txId: 9)];
        expect(await cancels.retry(s), isFalse);
        expect(s.spentToSelf, isEmpty);
      }
    });

    test('Stop waiting on a plain send is the plain cancel', () async {
      final tx = _send();
      final s = _session(tx);
      expect(await CancelFinal().cancel(s, tx, spendBack: false), CancelResult.cancelled);
      expect(s.spentToSelf, isEmpty);
    });

    test('the desktop shot wallet: Stop waiting leaves the cancel not final', () async {
      final m = MockDeskWallet(delay: Duration.zero);
      m.addSignedCancelShot(id: MockDeskWallet.signedCancelShotId);
      expect(await m.cancelTx(MockDeskWallet.signedCancelShotId, spendBack: false), CancelResult.stoppedWaiting);
      final t = (await m.transactions()).singleWhere((t) => t.id == MockDeskWallet.signedCancelShotId);
      expect(t.cancelFinal, isFalse);
    });

    test('a refused late post says why, on either side', () {
      for (final kind in [WalletErrorKind.inputsSpentByOwnPayment, WalletErrorKind.peerInputsSpent]) {
        expect(describeError(_l, WalletError(kind: kind, message: 'internal error')), _l.errorPaymentCancelledCoinsMoved);
      }
    });
  });

  group('how many coins a spend back gives back', () {
    BigInt e(num v) => BigInt.from((v * 100000000).round());

    test('the fee: 0.004 EPIC per output, less 0.001 per coin spent', () {
      expect(spendBackFee(1, 1), e(0.004));
      expect(spendBackFee(3, 3), e(0.010));
      expect(spendBackFee(3, 1), e(0.002));
      expect(spendBackFee(8, 8), e(0.025));
      expect(spendBackFee(9, 1), e(0.001), reason: 'never below one unit of weight');
    });

    test('the fee on the Move coins back button: the coins locked, into the outputs made', () {
      expect(spendBackFeeFor(const []), isNull, reason: 'no figure rather than a wrong one');
      expect(spendBackFeeFor([e(3)]), e(0.004));
      expect(spendBackFeeFor([e(2), e(1.5), e(5)]), spendBackFee(3, 3));
    });

    test('one coin: one back', () => expect(spendBackOutputs([e(3)]), 1));

    test('three coins: three back', () => expect(spendBackOutputs([e(2), e(1.5), e(5)]), 3));

    test('many coins: one each, up to ten', () {
      expect(spendBackOutputs(List.filled(8, e(2))), 8);
      expect(spendBackOutputs(List.filled(14, e(2))), 10);
    });

    test('small coins: fewer outputs, so none is under 1 EPIC', () {
      // 3 × 0.9 = 2.7 EPIC: three of 0.9 or less are too small, two of about 1.345 are not.
      expect(spendBackOutputs([e(0.9), e(0.9), e(0.9)]), 2);
      // 3 × 0.5: even two would be 0.75 each, so one.
      expect(spendBackOutputs([e(0.5), e(0.5), e(0.5)]), 1);
      // Exactly 1 EPIC each after the fee stays split.
      expect(spendBackOutputs([e(1.005), e(1.005)]), 2);
      expect(spendBackOutputs([e(1.003), e(1.003)]), 1);
    });
  });

  // No new status sentences on the details (the owner, 2026-10-30): a cancelled payment keeps the
  // words it had, whether its coins were spent back or not.
  group('the cancelled payment keeps its words', () {
    String say(TxEntry tx, bool? isFinal) => txExplanation(_l, tx, _tip, cancelFinal: isFinal);

    test('an invoice paid: the same words, final or not', () {
      final tx = _send(flow: TxFlow.invoice, cancelled: true, reason: CancelReason.user);
      expect(say(tx, true), _l.phoneTxCancelledByUser);
      expect(say(tx, false), _l.phoneTxCancelledByUser);
    });

    test('a plain send keeps its certain words', () {
      expect(say(_send(cancelled: true, reason: CancelReason.user), null), _l.phoneTxCancelledByUser);
    });

    test('a released send keeps its released words', () {
      final tx = _send(finalized: true, cancelled: true, reason: CancelReason.release);
      expect(say(tx, false), _l.txDetailsCancelledReleased);
      expect(say(tx, true), _l.txDetailsCancelledReleased);
      expect(say(tx, null), _l.txDetailsCancelledReleased);
    });
  });

  group('phone', () {
    Future<FakeWalletSession> pump(WidgetTester tester, TxEntry tx, {bool under = false}) async {
      final session = _session(tx);
      final store = MemorySecretStore();
      store.values['wallet.mainnet.backedUp'] = '1';
      final service = FakeWalletService(session: session);
      session.owner = service;
      tester.view.physicalSize = const Size(1080, 3000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            relayProbeProvider.overrideWithValue(FakeRelayProbe()),
            walletServiceProvider.overrideWithValue(service),
            secretStoreProvider.overrideWithValue(store),
            biometricStoreProvider.overrideWithValue(MemoryBiometricStore()),
            updatePlatformProvider.overrideWithValue(null),
            clockProvider.overrideWithValue(() => _now),
            sessionProvider.overrideWith(() => _Open(session)),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: under
                ? Builder(
                    builder: (context) => Scaffold(
                      body: TextButton(
                        onPressed: () => Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(builder: (_) => const TxDetailsScreen(txKey: 's:pay-1')),
                        ),
                        child: const Text('under'),
                      ),
                    ),
                  )
                : const TxDetailsScreen(txKey: 's:pay-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (under) {
        await tester.tap(find.text('under'));
        await tester.pumpAndSettle();
      }
      return session;
    }

    String? notice(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(Navigator).first)).read(noticeProvider).latest?.text;

    Future<void> cancel(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(KitButton, _l.txDetailsCancelPayment).first);
      await tester.pumpAndSettle();
    }

    testWidgets('pushed over another page: the back link goes back to it', (tester) async {
      await pump(tester, _send(), under: true);
      expect(find.byType(TxDetailsScreen), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(_l.historyTitle).first);
      await tester.pumpAndSettle();
      expect(find.byType(TxDetailsScreen), findsNothing);
      expect(find.text('under'), findsOneWidget);
    });

    testWidgets('an invoice paid: the note and the dialog say so, the fee in one line; one Cancel does both', (tester) async {
      final s = await pump(tester, _send(flow: TxFlow.invoice));
      await cancel(tester);
      expect(find.text(_l.txDetailsCancelRequestBody), findsOneWidget, reason: 'the dialog only: no quiet line under Cancel');
      expect(find.text(_l.cancelCompareMoveBack), findsOneWidget);
      await tester.tap(find.byKey(cancelForSureKey));
      await tester.pumpAndSettle();
      expect(s.cancelledTxIds, [9]);
      expect(s.spentToSelf.single, [_coinA, _coinB]);
      expect(notice(tester), _l.txDetailsPaymentCancelled);
    });

    testWidgets('a send waiting for its answer: certain, no fee, nothing spent', (tester) async {
      final s = await pump(tester, _send());
      await cancel(tester);
      expect(find.text(_l.txDetailsCancelSendBody), findsOneWidget, reason: 'the dialog only: no quiet line under Cancel');
      expect(find.text(_l.cancelCompareMoveBack), findsNothing);
      await tester.tap(find.widgetWithText(DangerButton, _l.txDetailsCancelPayment).last);
      await tester.pumpAndSettle();
      expect(s.spentToSelf, isEmpty);
      expect(notice(tester), _l.txDetailsPaymentCancelled);
    });

    testWidgets('a spend back that fails: cancelled, a warning that it is not final yet', (tester) async {
      final tx = _send(flow: TxFlow.invoice);
      final s = await pump(tester, tx);
      // The fake's cancel unlocks nothing: show the coins as LEPIC leaves them after a cancel,
      // unspent and still linked to the payment, so the retry after the reload finds them.
      s
        ..spendToSelfError = const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'down')
        ..outputsValue = [_out(_coinA, WalletOutputStatus.unspent, txId: 9), _out(_coinB, WalletOutputStatus.unspent, txId: 9)];
      await cancel(tester);
      await tester.tap(find.byKey(cancelForSureKey));
      await tester.pumpAndSettle();
      expect(s.cancelledTxIds, [9]);
      expect(notice(tester), _l.txDetailsPaymentCancelled);
      final container = ProviderScope.containerOf(tester.element(find.byType(Navigator).first));
      // Calm (the owner, 2026-10-30): a retry is information, not a warning.
      expect(container.read(noticeProvider).latest?.level, NoticeLevel.info);
      expect(container.read(cancelFinalProvider).owed, isTrue);
    });

    testWidgets('a cancelled invoice payment keeps its cancelled words', (tester) async {
      final tx = _send(flow: TxFlow.invoice, cancelled: true, reason: CancelReason.user);
      final s = _session(tx);
      expect(s.outputsValue.where((o) => o.txId == 9 && o.status == WalletOutputStatus.unspent), isEmpty);
      await pump(tester, tx);
      expect(find.text(_l.phoneTxCancelledByUser), findsOneWidget);
    });
  });

  group('desktop', () {
    Tx tx({bool cancelled = false, bool? isFinal, bool recoverable = false, TxRecovery? recovery}) => Tx(
      id: 77,
      slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b1',
      direction: TxDirection.sent,
      state: cancelled ? TxState.cancelled : TxState.posted,
      method: TxMethod.epicbox,
      amount: 250000000,
      fee: 7000000,
      created: DateTime(2026, 10, 20),
      counterparty: 'esAlice@epicbox.example',
      cancellable: !cancelled,
      notPosted: !cancelled,
      cancelFinal: isFinal,
      recoverable: recoverable,
      recovery: recovery,
    );

    Future<void> pump(WidgetTester tester, Tx t, {MockDeskWallet? api}) async {
      tester.view.physicalSize = const Size(900, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final desk = api ?? MockDeskWallet(delay: Duration.zero);
      final container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(desk), deskClockProvider.overrideWithValue(() => _now)]);
      addTearDown(container.dispose);
      await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: buildDeskTheme(Brightness.dark),
            home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: TxDetail(tx: t))),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('a send both signed: the note and the dialog name the spend back and its fee', (tester) async {
      await pump(tester, tx());
      await tester.tap(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction).first);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_l.cancelCompareMoveBack), findsOneWidget);
      expect(find.byType(ECheckbox), findsNothing, reason: 'no extra step');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 1));
    });

    testWidgets('Recover coins: the last action, one confirm with its fee', (tester) async {
      await pump(tester, tx(recoverable: true));
      final bar = find.byType(TxActionBar);
      final buttons = find.descendant(of: bar, matching: find.byType(EButton));
      expect(tester.widget<EButton>(buttons.last).key, deskTxRecoverKey);
      await tester.tap(find.byKey(deskTxRecoverKey));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_l.txDetailsRecoverTitle), findsOneWidget);
      expect(find.text(_l.txDetailsRecoverBody), findsOneWidget);
      expect(find.descendant(of: find.byKey(deskTxRecoverConfirmKey), matching: find.textContaining('0.004')), findsOneWidget);
      await tester.tap(find.byKey(deskTxRecoverConfirmKey));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_l.txDetailsRecoverStarted), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('Recover coins clicked twice opens one dialog; after Keep waiting it opens again', (tester) async {
      final api = _GatedFee();
      await pump(tester, tx(recoverable: true), api: api);
      // The fee is still being read when the second click lands.
      final gate = api.gate = Completer<void>();
      await tester.tap(find.byKey(deskTxRecoverKey));
      await tester.pump();
      await tester.tap(find.byKey(deskTxRecoverKey), warnIfMissed: false);
      await tester.pump();
      expect(find.text(_l.txDetailsRecoverTitle), findsNothing);
      gate.complete();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_l.txDetailsRecoverTitle), findsOneWidget);
      api.gate = null;
      await tester.tap(find.widgetWithText(EButton, _l.mailboxKeepWaiting));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_l.txDetailsRecoverTitle), findsNothing);
      await tester.tap(find.byKey(deskTxRecoverKey));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_l.txDetailsRecoverTitle), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('a recovery under way shows its confirmations', (tester) async {
      await pump(tester, tx(recovery: const TxRecovery(state: RecoveryState.confirming, confirmations: 3, needed: 10)));
      expect(find.text(_l.txDetailsRecoveryConfirming(3, 10)), findsOneWidget);
      expect(find.byKey(deskTxRecoverKey), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 1));
    });

    testWidgets('a cancelled one says the coins are back, final or not', (tester) async {
      await pump(tester, tx(cancelled: true, isFinal: true));
      expect(find.text(_l.deskTxNowCancelledSend), findsOneWidget);
      await pump(tester, tx(cancelled: true, isFinal: false));
      expect(find.text(_l.deskTxNowCancelledSend), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 1));
    });
  });
}

/// Holds the recovery fee's read until [gate] completes.
class _GatedFee extends MockDeskWallet {
  _GatedFee() : super(delay: Duration.zero);

  Completer<void>? gate;

  @override
  Future<int?> recoveryFee(int id) async {
    await gate?.future;
    return super.recoveryFee(id);
  }
}

class _Open extends SessionNotifier {
  _Open(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}
