// SPDX-License-Identifier: Apache-2.0
// Cancel made honest and final: a payment the other side can no longer finish without this
// wallet is a plain cancel, no fee. One that left the wallet (posted, or an invoice this wallet
// paid) is refused by the core with needsSpendBack; only Recover coins ends it, a send of its own
// coins back to this wallet, and its dialog names the network fee.
import 'dart:async';

import 'package:epic_wallet/src/advanced.dart' show NetworkMode;
import 'package:epic_wallet/src/cancel_final.dart';
import 'package:epic_wallet/src/desktop/data/clock.dart';
import 'package:epic_wallet/src/errors.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_detail.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_display.dart' show payStatusWithMailbox, statusOf;
import 'package:epic_wallet/src/desktop/widgets/pay_steps.dart' show payHasSteps;
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart' hide TxFlow;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/log.dart' show AppLog, MemoryLogSink;
import 'package:epic_wallet/src/network_gate.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart';
import 'package:epic_wallet/src/sender_cancel.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/cancel_dialog.dart' show cancelForSureKey, cancelKeepKey;
import 'package:epic_wallet/src/ui/finished_not_posted.dart' show finishedQrKey, finishedSaveKey;
import 'package:epic_wallet/src/ui/kit/kit_button.dart' show KitButton;
import 'package:epic_wallet/src/ui/common.dart' show DangerButton, txStatusLabel;
import 'package:epic_wallet/src/ui/app_dialog.dart' show DialogButton;
import 'package:epic_wallet/src/ui/notices.dart';
import 'package:epic_wallet/src/ui/qr_show_screen.dart' show QrShowScreen;
import 'package:epic_wallet/src/ui/tx_details_screen.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/amounts.dart';
import 'support/settings_modes.dart' show useNetworkModeFile;

final _l = englishStrings;
final DateTime _now = DateTime(2026, 10, 30, 12);
int _at(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;
final BigInt _tip = BigInt.from(2500000);

const _coinA = 'aa00000000000000000000000000000000000000000000000000000000000000aa';
const _coinB = 'bb00000000000000000000000000000000000000000000000000000000000000bb';
const _other = 'cc00000000000000000000000000000000000000000000000000000000000000cc';

/// The network mode as the settings file holds it and the runtime follows it.
void _mode(NetworkMode mode) {
  useNetworkModeFile(mode);
  NetGate.set(mode);
}

/// An outgoing payment: an invoice this wallet paid ([TxFlow.invoice]), a send still waiting
/// for its answer, or with [finalized] one both wallets signed that the node did not take.
TxEntry _send({
  TxFlow flow = TxFlow.payment,
  bool finalized = false,
  bool cancelled = false,
  bool recoverable = false,
  bool relay = false,
  bool posted = false,
  bool needsSpendBack = false,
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
  needsSpendBack: needsSpendBack,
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

    test('a send not yet finalized: cancelled here first, then the relay is told, no spend back', () async {
      final tx = _send(relay: true);
      final s = _session(tx);
      expect(await CancelFinal().cancel(s, tx), CancelResult.cancelled);
      expect(s.cancelOrder, ['local 9', 'relay 9']);
    });

    test('the receiver of a send: cancelled here first, then the relay is told, no spend back', () async {
      final tx = received();
      final s = _session(tx);
      expect(await CancelFinal().cancel(s, tx), CancelResult.cancelled);
      expect(s.cancelOrder, ['local 4', 'relay 4']);
    });

    test('an invoice paid: the relay is not told, the core refuses the local cancel', () async {
      final tx = _send(flow: TxFlow.invoice, relay: true, needsSpendBack: true);
      final s = _session(tx);
      await expectLater(
        CancelFinal().cancel(s, tx),
        throwsA(isA<WalletError>().having((e) => e.kind, 'kind', WalletErrorKind.needsSpendBack)),
      );
      expect(s.relayCancelledTxIds, isEmpty);
      expect(s.cancelOrder, ['local 9']);
    });

    test('a cancel the relay does not hold goes to no relay', () async {
      for (final tx in [_send(), _send(flow: TxFlow.invoice), received(relay: false)]) {
        final s = _session(tx);
        await CancelFinal().cancel(s, tx);
        expect(s.relayCancelledTxIds, isEmpty, reason: tx.kind.name);
        expect(s.cancelOrder, ['local ${tx.id}']);
      }
    });

    test('an error from the relay is passed over: the local cancel still runs', () async {
      for (final error in [
        const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'down'),
        const WalletError(kind: WalletErrorKind.unsupported, message: 'no relay'),
      ]) {
        final tx = _send(relay: true);
        final s = _session(tx)..relayCancelError = error;
        expect(await CancelFinal().cancel(s, tx), CancelResult.cancelled);
        expect(s.cancelOrder, ['local 9', 'relay 9']);
        }
    });

    // The relay tells the other party, whose wallet then refuses the payment: told of a cancel
    // the core refuses, it would end on one side a payment still open on the other.
    test('a cancel the core refuses: the relay is not told, the payment stays open', () async {
      for (final kind in [
        WalletErrorKind.inPool,
        WalletErrorKind.onChain,
        WalletErrorKind.nodeUnreachable,
        WalletErrorKind.invalidArgument,
      ]) {
        final tx = _send(relay: true);
        final s = _session(tx)..cancelError = WalletError(kind: kind, message: 'refused');
        await expectLater(CancelFinal().cancel(s, tx), throwsA(isA<WalletError>().having((e) => e.kind, 'kind', kind)));
        expect(s.cancelOrder, ['local 9'], reason: kind.name);
      }
    });

    test('a payment already cancelled here: the relay is not told again', () async {
      final tx = _send(relay: true);
      final s = _session(tx)..cancelOutcome = CancelOutcome.alreadyCancelled;
      expect(await CancelFinal().cancel(s, tx), CancelResult.alreadyCancelled);
      expect(s.cancelOrder, ['local 9']);
    });

    test('a posted send is refused by the core: only Recover coins ends it', () async {
      final posted = _send(finalized: true, posted: true);
      expect(posted.repostable, isFalse);
      await expectLater(
        CancelFinal().cancel(_session(posted), posted),
        throwsA(isA<WalletError>().having((e) => e.kind, 'kind', WalletErrorKind.needsSpendBack)),
      );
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

  // Payments cancelled before the core refused such a cancel keep reading "may still finish"
  // until the coins they locked are spent again.
  group('a cancel from before the refusal', () {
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
    });

    test('an invoice paid: refused with needsSpendBack, nothing spent', () async {
      final tx = _send(flow: TxFlow.invoice, needsSpendBack: true);
      final s = _session(tx);
      await expectLater(
        CancelFinal().cancel(s, tx),
        throwsA(isA<WalletError>().having((e) => e.kind, 'kind', WalletErrorKind.needsSpendBack)),
      );
      expect(cancelRefusalOf(const WalletError(kind: WalletErrorKind.needsSpendBack, message: '')), CancelResult.needsSpendBack);
    });

    test('a send both signed the node did not take: a plain cancel, nothing spent', () async {
      final tx = _send(finalized: true);
      final s = _session(tx);
      expect(await CancelFinal().cancel(s, tx), CancelResult.cancelled);
    });

    test('a refused cancel (the network has it) spends nothing', () async {
      final tx = _send();
      final s = _session(tx)..cancelError = const WalletError(kind: WalletErrorKind.invalidArgument, message: 'in pool');
      await expectLater(CancelFinal().cancel(s, tx), throwsA(isA<WalletError>()));
    });

    test('Recover coins asks the core once: no relay, no cancel, no spend back', () async {
      final tx = _send(finalized: true, recoverable: true);
      final s = _session(tx);
      await CancelFinal().recover(s, tx);
      expect(s.recoveredKeys, [tx.key]);
      expect(s.cancelOrder, ['recover ${tx.key}']);
      expect(s.cancelledTxIds, isEmpty);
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

    test('the desktop shot wallet: a send both signed cancels plainly, as the core', () async {
      final m = MockDeskWallet(delay: Duration.zero);
      m.addSignedCancelShot(id: MockDeskWallet.signedCancelShotId);
      expect(await m.cancelTx(MockDeskWallet.signedCancelShotId), CancelResult.cancelled);
      final t = (await m.transactions()).singleWhere((t) => t.id == MockDeskWallet.signedCancelShotId);
      expect(t.state, TxState.cancelled);
    });

    test('a refused late post says why, on either side', () {
      for (final kind in [WalletErrorKind.inputsSpentByOwnPayment, WalletErrorKind.peerInputsSpent]) {
        expect(describeError(_l, WalletError(kind: kind, message: 'internal error')), _l.errorPaymentCancelledCoinsMoved);
      }
    });
  });

  group('the network fee of a spend back', () {
    BigInt e(num v) => BigInt.from((v * 100000000).round());

    test('the fee: 0.004 EPIC per output, less 0.001 per coin spent', () {
      expect(spendBackFee(1, 1), e(0.004));
      expect(spendBackFee(3, 3), e(0.010));
      expect(spendBackFee(3, 1), e(0.002));
      expect(spendBackFee(8, 8), e(0.025));
      expect(spendBackFee(9, 1), e(0.001), reason: 'never below one unit of weight');
    });
  });

  // No new status sentences on the details (the owner, 2026-10-30): a cancelled payment keeps the
  // words it had, whether its coins were spent back or not.
  group('cancelAsked', () {
    test('a payment only a spend back ends: Recover asked at once, no cancel first', () async {
      var cancels = 0;
      var asked = 0;
      final result = await cancelAsked(
        cancel: () async {
          cancels++;
          return CancelResult.needsSpendBack;
        },
        confirmSpendBack: () async {
          asked++;
          return true;
        },
        spendBack: () async => RecoverOutcome.recovering,
        needsSpendBack: true,
      );
      expect(result, CancelResult.spendingBack);
      expect((cancels, asked), (0, 1));
    });

    test('Keep waiting on that confirm: kept open, nothing cancelled', () async {
      var cancels = 0;
      final result = await cancelAsked(
        cancel: () async {
          cancels++;
          return CancelResult.cancelled;
        },
        confirmSpendBack: () async => false,
        spendBack: () async => throw StateError('no spend back'),
        needsSpendBack: true,
      );
      expect(result, CancelResult.keptOpen);
      expect(cancels, 0);
    });

    test("without the flag the core's refusal still leads to Recover", () async {
      var asked = 0;
      final result = await cancelAsked(
        cancel: () async => CancelResult.needsSpendBack,
        confirmSpendBack: () async {
          asked++;
          return true;
        },
        spendBack: () async => RecoverOutcome.spentElsewhere,
      );
      expect(result, CancelResult.spentElsewhere);
      expect(asked, 1);
    });

    // A payment mined between the Recover dialog and the tap: the core answers notRecoverable.
    test('a spend back that fails on a payment now in a block: sent, the log names the kind', () async {
      final log = MemoryLogSink();
      AppLog.use(log);
      addTearDown(() => AppLog.use(MemoryLogSink()));
      var reads = 0;
      final result = await cancelAsked(
        cancel: () async => CancelResult.needsSpendBack,
        confirmSpendBack: () async => true,
        spendBack: () async => throw DeskError(
          'not recoverable',
          walletError: const WalletError(kind: WalletErrorKind.notRecoverable, message: 'mined'),
        ),
        inBlock: () async {
          reads++;
          return true;
        },
      );
      expect(result, CancelResult.onChain);
      expect(reads, 1);
      expect(log.lines.any((l) => l.contains('spend back asked: failed, notRecoverable')), isTrue, reason: '${log.lines}');
      expect(log.lines.any((l) => l.contains('DeskError')), isFalse);
      expect(log.lines.any((l) => l.contains('spend back asked: onChain')), isTrue);
    });

    test('a cancel that fails on a payment still out of a block: the error stands', () async {
      final failure = DeskError('down', walletError: const WalletError(kind: WalletErrorKind.walletBusy, message: 'busy'));
      for (final inBlock in <Future<bool> Function()?>[null, () async => false, () async => throw StateError('unread')]) {
        await expectLater(
          cancelAsked(
            cancel: () async => throw failure,
            confirmSpendBack: () async => true,
            spendBack: () async => RecoverOutcome.recovering,
            inBlock: inBlock,
          ),
          throwsA(same(failure)),
        );
      }
    });
  });

  group('the cancelled payment keeps its words', () {
    test('coins spent from another device: the page and the row say so, either direction', () {
      final send = _send(cancelled: true, reason: CancelReason.spentElsewhere);
      final receive = fakeTx(
        id: 10,
        slateId: 'pay-1',
        kind: TxKind.receivedCancelled,
        status: TxStatus.cancelled,
        createdAtUnix: _at(_now),
        amountCredited: epic(3),
        cancelReason: CancelReason.spentElsewhere,
      );
      for (final tx in [send, receive]) {
        expect(txExplanation(_l, tx, _tip), _l.cancelSpentElsewhere);
        expect(txStatusLabel(_l, tx, _tip), _l.txNodeSpentInputs);
      }
    });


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
    Future<FakeWalletSession> pump(WidgetTester tester, TxEntry tx, {bool under = false, FakeSlateFiles? files}) async {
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
            if (files != null) slateFilesProvider.overrideWithValue(files),
          ],
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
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

    // A paid invoice is cancelled only by Recover coins: the core marks it needsSpendBack, so
    // Cancel asks Recover at once and never tries the plain cancel.
    testWidgets('an invoice paid: Cancel asks Recover coins only, the fee in one line', (tester) async {
      final s = await pump(tester, _send(flow: TxFlow.invoice, needsSpendBack: true, recoverable: true));
      await cancel(tester);
      expect(find.text(_l.txDetailsRecoverTitle), findsOneWidget);
      expect(find.text(_l.txDetailsRecoverBody), findsOneWidget, reason: 'the dialog only: no quiet line under Cancel');
      expect(find.textContaining(_l.txDetailsRecoverFee('|').split('|').first.trim()), findsOneWidget);
      expect(find.byType(DialogButton), findsNWidgets(2), reason: 'Keep waiting and Recover coins, nothing else');
      expect(find.widgetWithText(DialogButton, _l.mailboxKeepWaiting), findsOneWidget);
      expect(find.descendant(of: find.byKey(cancelForSureKey), matching: find.text(_l.txDetailsRecoverCoins)), findsOneWidget);
      await tester.tap(find.byKey(cancelForSureKey));
      await tester.pumpAndSettle();
      expect(s.cancelledTxIds, isEmpty, reason: 'no cancel before the recovery');
      expect(s.recoveredKeys, ['s:pay-1']);
      expect(notice(tester), cancelAnswerText(_l, CancelResult.spendingBack));
    });

    group('finished under Kill switch', () {
      setUp(() => _mode(NetworkMode.killSwitch));
      tearDown(() => _mode(NetworkMode.standard));

      testWidgets('not given out: a plain Cancel, no Recover coins', (tester) async {
        await pump(tester, _send(finalized: true));
        expect(find.byKey(finishedQrKey), findsOneWidget);
        expect(find.text(_l.txDetailsRecoverCoins), findsNothing);
        await cancel(tester);
        expect(find.text(_l.txDetailsRecoverTitle), findsNothing);
        expect(find.byKey(cancelForSureKey), findsOneWidget);
      });

      for (final (name, key) in [('the QR code', finishedQrKey), ('the file', finishedSaveKey)]) {
        testWidgets('given out as $name: Cancel asks Recover coins with its fee', (tester) async {
          final s = await pump(tester, _send(finalized: true), files: FakeSlateFiles());
          await tester.ensureVisible(find.byKey(key));
          await tester.tap(find.byKey(key));
          await tester.pumpAndSettle();
          if (key == finishedQrKey) {
            Navigator.of(tester.element(find.byType(QrShowScreen))).pop();
            await tester.pumpAndSettle();
          }
          expect(find.widgetWithText(KitButton, _l.txDetailsRecoverCoins), findsOneWidget);
          await cancel(tester);
          expect(find.text(_l.txDetailsRecoverTitle), findsOneWidget);
          expect(find.textContaining(_l.txDetailsRecoverFee('|').split('|').first.trim()), findsOneWidget);
          expect(s.cancelledTxIds, isEmpty);
        });
      }
    });

    testWidgets('a send waiting for its answer: certain, no fee, nothing spent', (tester) async {
      await pump(tester, _send());
      await cancel(tester);
      expect(find.text(_l.txDetailsCancelSendBody), findsOneWidget, reason: 'the dialog only: no quiet line under Cancel');
      expect(find.text(_l.txDetailsRecoverTitle), findsNothing);
      await tester.tap(find.widgetWithText(DangerButton, _l.txDetailsCancelPayment).last);
      await tester.pumpAndSettle();
      expect(notice(tester), _l.txDetailsPaymentCancelled);
    });

    testWidgets('a mailbox read that fails before Cancel: a warning, and the cancel still goes', (tester) async {
      final s = await pump(tester, _send());
      s.drainPaymentsError = const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'down');
      await cancel(tester);
      expect(find.text(_l.txDetailsCancelSendBody), findsOneWidget);
      await tester.tap(find.widgetWithText(DangerButton, _l.txDetailsCancelPayment).last);
      await tester.pumpAndSettle();
      final cards = ProviderScope.containerOf(tester.element(find.byType(Navigator).first)).read(noticeProvider).cards;
      expect(cards.where((n) => n.text == _l.txDetailsMailboxNotRead).single.level, NoticeLevel.warning);
      expect(s.cancelledTxIds, [9]);
      expect(notice(tester), _l.txDetailsPaymentCancelled);
    });

    testWidgets('a cancelled invoice payment keeps its cancelled words', (tester) async {
      final tx = _send(flow: TxFlow.invoice, cancelled: true, reason: CancelReason.user);
      final s = _session(tx);
      expect(s.outputsValue.where((o) => o.txId == 9 && o.status == WalletOutputStatus.unspent), isEmpty);
      await pump(tester, tx);
      expect(find.text(_l.phoneTxCancelledByUser), findsOneWidget);
    });

    // One Cancel (A-xx, phase 2): every answer of the core on a send the node took, Posted.
    group('one Cancel on a posted send', () {
      TxEntry posted() => _send(finalized: true, posted: true, recoverable: true);

      Future<FakeWalletSession> cancelPosted(WidgetTester tester, [void Function(FakeWalletSession s)? arrange]) async {
        final s = await pump(tester, posted());
        arrange?.call(s);
        await cancel(tester);
        expect(find.text(_l.txDetailsCancelNotPostedBody), findsOneWidget);
        await tester.tap(find.widgetWithText(DangerButton, _l.txDetailsCancelPayment).last);
        await tester.pumpAndSettle();
        return s;
      }

      NoticeLevel? level(WidgetTester tester) =>
          ProviderScope.containerOf(tester.element(find.byType(Navigator).first)).read(noticeProvider).latest?.level;

      testWidgets('waiting for its block: Cancel, no Recover coins', (tester) async {
        await pump(tester, posted());
        expect(find.widgetWithText(KitButton, _l.txDetailsCancelPayment), findsOneWidget);
        expect(find.widgetWithText(KitButton, _l.txDetailsRecoverCoins), findsNothing);
      });

      // The core never ends a posted send with a plain cancel: it left the wallet
      // (left_the_wallet, cancel.rs:286), so it answers needsSpendBack and the page offers
      // the recovery. This test used to expect "Payment cancelled" from a fake that allowed it.
      testWidgets('a plain cancel is refused: the Recover confirm, nothing spent yet', (tester) async {
        final s = await cancelPosted(tester);
        expect(s.cancelledTxIds, [9]);
        expect(find.text(_l.txDetailsRecoverBody), findsOneWidget);
        expect(s.recoveredKeys, isEmpty);
      });

      testWidgets('already cancelled: says so', (tester) async {
        await cancelPosted(tester, (s) => s.cancelOutcome = CancelOutcome.alreadyCancelled);
        expect(notice(tester), _l.cancelAlreadyCancelled);
      });

      testWidgets('spent elsewhere: ends, names the other device', (tester) async {
        await cancelPosted(tester, (s) => s.cancelOutcome = CancelOutcome.spentElsewhere);
        expect(notice(tester), _l.cancelSpentElsewhere);
      });

      testWidgets('on chain: already sent, nothing spent back', (tester) async {
        final s = await cancelPosted(tester, (s) => s.cancelError = const WalletError(kind: WalletErrorKind.onChain, message: 'x'));
        expect(notice(tester), _l.errorOnChain);
        expect(s.recoveredKeys, isEmpty);
      });

      testWidgets('in pool: try again later, nothing changes', (tester) async {
        final s = await cancelPosted(tester, (s) => s.cancelError = const WalletError(kind: WalletErrorKind.inPool, message: 'x'));
        expect(notice(tester), _l.errorInPool);
        expect(s.recoveredKeys, isEmpty);
      });

      for (final kind in [WalletErrorKind.poolUnread, WalletErrorKind.nodeUnreachable]) {
        testWidgets('${kind.name}: the node did not answer, a warning', (tester) async {
          await cancelPosted(tester, (s) => s.cancelError = WalletError(kind: kind, message: 'x'));
          expect(notice(tester), _l.errorPoolUnread);
          expect(level(tester), NoticeLevel.warning);
        });
      }

      testWidgets('needs a spend back: the Recover confirm, then the recovery', (tester) async {
        final s = await cancelPosted(tester, (s) => s.cancelError = const WalletError(kind: WalletErrorKind.needsSpendBack, message: 'x'));
        expect(find.text(_l.txDetailsRecoverBody), findsOneWidget);
        await tester.tap(find.byType(DangerButton).last);
        await tester.pumpAndSettle();
        expect(s.recoveredKeys, ['s:pay-1']);
        expect(notice(tester), _l.txDetailsRecoverStarted);
      });

      testWidgets('a spend back the node did not confirm: the notice and the page say so', (tester) async {
        final s = await cancelPosted(tester, (s) {
          s
            ..cancelError = const WalletError(kind: WalletErrorKind.needsSpendBack, message: 'x')
            ..recoverOutcome = RecoverOutcome.uncertain;
        });
        await tester.tap(find.byType(DangerButton).last);
        await tester.pumpAndSettle();
        expect(s.recoveredKeys, ['s:pay-1'], reason: 'one press, one recovery');
        expect(notice(tester), _l.txDetailsRecoveryUncertain);
        expect(find.text(_l.txDetailsRecoverStarted), findsNothing);
        expect(find.text(_l.txDetailsRecoveryWaiting), findsNothing);
        expect(find.text(_l.txDetailsRecoveryUncertain), findsNWidgets(2), reason: 'the notice and the line on the page');
        // Recover coins stays: a second press sends the same recovery again.
        final again = find.widgetWithText(KitButton, _l.txDetailsRecoverCoins);
        await tester.ensureVisible(again);
        await tester.tap(again);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(DangerButton).last);
        await tester.pumpAndSettle();
        expect(s.recoveredKeys, ['s:pay-1', 's:pay-1']);
      });

      testWidgets('a spend back the node refused: the notice says the payment is as it was', (tester) async {
        final s = await cancelPosted(tester, (s) {
          s
            ..cancelError = const WalletError(kind: WalletErrorKind.needsSpendBack, message: 'x')
            ..recoverOutcome = RecoverOutcome.refused;
        });
        await tester.tap(find.byType(DangerButton).last);
        await tester.pumpAndSettle();
        expect(s.recoveredKeys, ['s:pay-1']);
        expect(notice(tester), _l.txDetailsRecoveryFailed);
        expect(find.text(_l.txDetailsRecoverStarted), findsNothing);
      });

      testWidgets('needs a spend back, spent elsewhere: ends as the plain cancel', (tester) async {
        final s = await cancelPosted(tester, (s) {
          s
            ..cancelError = const WalletError(kind: WalletErrorKind.needsSpendBack, message: 'x')
            ..recoverOutcome = RecoverOutcome.spentElsewhere;
        });
        await tester.tap(find.byType(DangerButton).last);
        await tester.pumpAndSettle();
        expect(s.recoveredKeys, ['s:pay-1']);
        expect(notice(tester), _l.cancelSpentElsewhere);
      });

      testWidgets('needs a spend back, Keep waiting: nothing spent, no message', (tester) async {
        final s = await cancelPosted(tester, (s) => s.cancelError = const WalletError(kind: WalletErrorKind.needsSpendBack, message: 'x'));
        await tester.tap(find.byKey(cancelKeepKey));
        await tester.pumpAndSettle();
        expect(s.recoveredKeys, isEmpty);
        expect(notice(tester), isNull);
      });

      testWidgets('known to need a spend back: Cancel opens the Recover confirm with its fee at once', (tester) async {
        final s = await pump(tester, _send(finalized: true, posted: true, recoverable: true, needsSpendBack: true));
        await cancel(tester);
        expect(find.text(_l.txDetailsCancelNotPostedBody), findsNothing);
        expect(find.text(_l.txDetailsRecoverBody), findsOneWidget);
        expect(find.textContaining(_l.txDetailsRecoverFee('').trim()), findsOneWidget);
        await tester.tap(find.byType(DangerButton).last);
        await tester.pumpAndSettle();
        expect(s.cancelledTxIds, isEmpty);
        expect(s.recoveredKeys, ['s:pay-1']);
        expect(notice(tester), _l.txDetailsRecoverStarted);
      });
    });

    testWidgets('coins spent from another device: the page says so', (tester) async {
      await pump(tester, _send(cancelled: true, reason: CancelReason.spentElsewhere));
      expect(find.text(_l.cancelSpentElsewhere), findsOneWidget);
    });
  });

  group('desktop', () {
    Tx tx({
      bool cancelled = false,
      bool? isFinal,
      bool recoverable = false,
      TxRecovery? recovery,
      CancelReason? reason,
      TxDirection direction = TxDirection.sent,
      bool notPosted = true,
    }) => Tx(
      id: 77,
      slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b1',
      direction: direction,
      cancelReason: reason,
      state: cancelled ? TxState.cancelled : TxState.posted,
      method: TxMethod.epicbox,
      amount: 250000000,
      fee: 7000000,
      created: DateTime(2026, 10, 20),
      counterparty: 'esAlice@epicbox.example',
      cancellable: !cancelled,
      notPosted: !cancelled && notPosted,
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

    group('finished under Kill switch', () {
      setUp(() => _mode(NetworkMode.killSwitch));
      tearDown(() => _mode(NetworkMode.standard));

      // The page as Activity shows it: the row the wallet lists now.
      Future<MockDeskWallet> pumpLive(WidgetTester tester) async {
        final m = MockDeskWallet(delay: Duration.zero)..addTx(tx());
        tester.view.physicalSize = const Size(900, 1400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(m), deskClockProvider.overrideWithValue(() => _now)]);
        addTearDown(container.dispose);
        await tester.runAsync(() async {
          await container.read(deskProvider.notifier).refresh();
          await container.read(deskProvider.notifier).startLive();
        });
        // Going live applies the mock's own settings, Standard.
        NetGate.set(NetworkMode.killSwitch);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: buildDeskTheme(Brightness.dark),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Consumer(builder: (_, ref, _) => TxDetail(tx: ref.watch(deskProvider).txs!.singleWhere((t) => t.id == 77))),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
        return m;
      }

      Future<void> tapCancel(WidgetTester tester) async {
        await tester.tap(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction).first);
        await tester.pump(const Duration(milliseconds: 400));
      }

      Future<void> done(WidgetTester tester) async {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 10));
      }

      testWidgets('not given out: a plain Cancel, no Recover coins', (tester) async {
        await pumpLive(tester);
        expect(find.byKey(const ValueKey('tx-finished-qr')), findsOneWidget);
        expect(find.byKey(deskTxRecoverKey), findsNothing);
        await tapCancel(tester);
        expect(find.text(_l.txDetailsRecoverTitle), findsNothing);
        expect(find.textContaining(_l.deskTxCancelNotPostedBody('1', 'A').split('. ').last), findsOneWidget);
        await done(tester);
      });

      testWidgets('given out as a QR code: Cancel asks Recover coins with its fee', (tester) async {
        final m = await pumpLive(tester);
        await tester.tap(find.byKey(const ValueKey('tx-finished-qr')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.byKey(const ValueKey('desk-qr-close')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        // The wallet tells the change; the lists follow after their real 400 ms.
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byKey(deskTxRecoverKey), findsOneWidget);
        await tapCancel(tester);
        expect(find.text(_l.txDetailsRecoverTitle), findsOneWidget);
        expect(tester.widget<Text>(find.byKey(deskTxRecoverFeeKey)).data, contains('0.004'));
        expect(m.cancelledTxIds, isEmpty);
        await done(tester);
      });
    });

    testWidgets('a send both signed: one cancel, it may still go through', (tester) async {
      await pump(tester, tx());
      await tester.tap(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction).first);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_l.txDetailsRecoverTitle), findsNothing);
      expect(find.textContaining(_l.deskTxCancelNotPostedBody('1', 'A').split('. ').last), findsOneWidget);
      expect(find.byType(ECheckbox), findsNothing, reason: 'no extra step');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 1));
    });

    testWidgets('Recover coins: the last action, one confirm with its fee', (tester) async {
      // The mock stores the payment, as the core must for a recover.
      final t = tx(recoverable: true);
      await pump(tester, t, api: MockDeskWallet(delay: Duration.zero)..addTx(t));
      final bar = find.byType(TxActionBar);
      final buttons = find.descendant(of: bar, matching: find.byType(EButton));
      expect(tester.widget<EButton>(buttons.last).key, deskTxRecoverKey);
      await tester.tap(find.byKey(deskTxRecoverKey));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_l.txDetailsRecoverTitle), findsOneWidget);
      expect(find.text(_l.txDetailsRecoverBody), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(deskTxRecoverFeeKey)).data, contains('0.004'));
      expect(find.descendant(of: find.byKey(deskTxRecoverConfirmKey), matching: find.text(_l.txDetailsRecoverCoins)), findsOneWidget);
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
      expect(find.text(_l.deskTxCancelOutgoingAction), findsNothing, reason: 'the core refuses a cancel now');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 1));
    });

    testWidgets('while it runs the payment reads as recovered, with no Post again; failed, as before', (tester) async {
      final t = tx(recovery: const TxRecovery(state: RecoveryState.posted, needed: 10));
      await pump(tester, t);
      expect(statusOf(_l, t), (_l.txStatusRecovering, ETone.info));
      expect(payStatusWithMailbox(_l, t, null).$1, _l.txStatusRecovering);
      expect(find.text(_l.txDetailsRecoveryWaiting), findsOneWidget);
      expect(find.text(_l.deskTxBroadcastAgain), findsNothing);
      expect(payHasSteps(t), isFalse);
      final failed = tx(recovery: const TxRecovery(state: RecoveryState.failed));
      await pump(tester, failed);
      expect(statusOf(_l, failed).$1, isNot(_l.txStatusRecovering));
      expect(find.text(_l.deskTxBroadcastAgain), findsWidgets);
      expect(find.text(_l.txDetailsRecoveryFailed), findsOneWidget);
      // Posted since: the refusal is over.
      await pump(tester, tx(recovery: const TxRecovery(state: RecoveryState.failed), notPosted: false));
      expect(find.text(_l.txDetailsRecoveryFailed), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 1));
    });

    testWidgets('coins spent from another device: the page and the row say so', (tester) async {
      final t = tx(cancelled: true, reason: CancelReason.spentElsewhere);
      await pump(tester, t);
      expect(find.text(_l.cancelSpentElsewhere), findsOneWidget);
      expect(statusOf(_l, t), (_l.txNodeSpentInputs, ETone.neutral));
      expect(statusOf(_l, tx(cancelled: true, reason: CancelReason.spentElsewhere, direction: TxDirection.received)).$1, _l.txNodeSpentInputs);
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

    group('one Cancel on a posted send', () {
      Tx posted({bool needsSpendBack = false}) => Tx(
        id: 78,
        needsSpendBack: needsSpendBack,
        slateId: 'a1e1d2c3-b4a5-4697-8879-9f3a7c21a0b2',
        direction: TxDirection.sent,
        state: TxState.posted,
        method: TxMethod.epicbox,
        amount: 250000000,
        fee: 7000000,
        created: DateTime(2026, 10, 20),
        counterparty: 'esAlice@epicbox.example',
        cancellable: true,
        recoverable: true,
      );

      Future<MockDeskWallet> cancelPosted(WidgetTester tester, [void Function(MockDeskWallet m)? arrange]) async {
        final t = posted();
        final m = MockDeskWallet(delay: Duration.zero)..addTx(t);
        arrange?.call(m);
        await pump(tester, t, api: m);
        await tester.tap(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction).first);
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.textContaining(_l.deskTxCancelNotPostedBody('1', 'A').split('. ').last), findsOneWidget);
        await tester.tap(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction).last);
        await tester.pump(const Duration(milliseconds: 400));
        return m;
      }

      Future<void> done(WidgetTester tester) async {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 10));
      }

      // The mock's reads wait on a timer: outside the fake clock.
      Future<TxState> stateOf(WidgetTester tester, MockDeskWallet m) async =>
          (await tester.runAsync(m.transactions))!.singleWhere((t) => t.id == 78).state;

      // The toast's words, as the notices hold them (no shell hosts them here).
      String? toast(WidgetTester tester) =>
          ProviderScope.containerOf(tester.element(find.byType(TxDetail))).read(noticeProvider).latest?.text;

      testWidgets('waiting for its block: Cancel, no Recover coins', (tester) async {
        final t = posted();
        await pump(tester, t, api: MockDeskWallet(delay: Duration.zero)..addTx(t));
        expect(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction), findsOneWidget);
        expect(find.byKey(deskTxRecoverKey), findsNothing);
        await done(tester);
      });

      testWidgets('cancelled: the payment ends', (tester) async {
        final m = await cancelPosted(tester, (m) {
          m
            ..poolHolds = false
            ..nextCancelOutcome = CancelOutcome.cancelled;
        });
        expect(m.cancelledTxIds, [78]);
        expect(await stateOf(tester, m), TxState.cancelled);
        await done(tester);
      });

      testWidgets('already cancelled: says so', (tester) async {
        final m = await cancelPosted(tester, (m) {
          m
            ..poolHolds = false
            ..nextCancelOutcome = CancelOutcome.alreadyCancelled;
        });
        expect(toast(tester), _l.cancelAlreadyCancelled);
        expect(await stateOf(tester, m), TxState.cancelled);
        await done(tester);
      });

      testWidgets('spent elsewhere: ends, names the other device', (tester) async {
        final m = await cancelPosted(tester, (m) {
          m
            ..poolHolds = false
            ..nextCancelOutcome = CancelOutcome.spentElsewhere;
        });
        expect(toast(tester), _l.cancelSpentElsewhere);
        expect(await stateOf(tester, m), TxState.cancelled);
        await done(tester);
      });

      testWidgets('on chain: already sent, nothing changes here', (tester) async {
        final m = await cancelPosted(tester, (m) => m.nextCancelRefusal = WalletErrorKind.onChain);
        expect(toast(tester), _l.errorOnChain);
        expect(await stateOf(tester, m), TxState.posted);
        await done(tester);
      });

      testWidgets('in pool: the mock answers so by itself while the node holds it', (tester) async {
        final m = await cancelPosted(tester);
        expect(toast(tester), _l.errorInPool);
        expect(await stateOf(tester, m), TxState.posted);
        await done(tester);
      });

      for (final kind in [WalletErrorKind.poolUnread, WalletErrorKind.nodeUnreachable]) {
        testWidgets('${kind.name}: the node did not answer', (tester) async {
          final m = await cancelPosted(tester, (m) => m.nextCancelRefusal = kind);
          expect(toast(tester), _l.errorPoolUnread);
          expect(await stateOf(tester, m), TxState.posted);
          await done(tester);
        });
      }

      testWidgets('needs a spend back: the Recover confirm, then the recovery', (tester) async {
        await cancelPosted(tester, (m) => m.nextCancelRefusal = WalletErrorKind.needsSpendBack);
        expect(find.text(_l.txDetailsRecoverBody), findsOneWidget);
        await tester.tap(find.byKey(deskTxRecoverConfirmKey));
        await tester.pump(const Duration(milliseconds: 400));
        expect(toast(tester), _l.txDetailsRecoverStarted);
        await done(tester);
      });

      testWidgets('a spend back the node did not confirm: the toast says so', (tester) async {
        final m = await cancelPosted(tester, (m) {
          m
            ..nextCancelRefusal = WalletErrorKind.needsSpendBack
            ..nextRecoverOutcome = RecoverOutcome.uncertain;
        });
        await tester.tap(find.byKey(deskTxRecoverConfirmKey));
        await tester.pump(const Duration(milliseconds: 400));
        expect(toast(tester), _l.txDetailsRecoveryUncertain);
        final open = (await tester.runAsync(m.transactions))!.firstWhere((t) => t.recovery != null);
        expect(open.recovery!.state, RecoveryState.uncertain);
        expect(open.recoverable, isTrue, reason: 'a second press can send the same recovery again');
        await done(tester);
      });

      testWidgets('needs a spend back, spent elsewhere: ends as the plain cancel', (tester) async {
        final m = await cancelPosted(tester, (m) {
          m
            ..nextCancelRefusal = WalletErrorKind.needsSpendBack
            ..nextRecoverOutcome = RecoverOutcome.spentElsewhere;
        });
        await tester.tap(find.byKey(deskTxRecoverConfirmKey));
        await tester.pump(const Duration(milliseconds: 400));
        expect(toast(tester), _l.cancelSpentElsewhere);
        expect(await stateOf(tester, m), TxState.cancelled);
        await done(tester);
      });

      testWidgets('needs a spend back, Keep waiting: nothing spent', (tester) async {
        final m = await cancelPosted(tester, (m) => m.nextCancelRefusal = WalletErrorKind.needsSpendBack);
        await tester.tap(find.widgetWithText(EButton, _l.mailboxKeepWaiting));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text(_l.txDetailsRecoverTitle), findsNothing);
        expect(toast(tester), isNull);
        expect(await stateOf(tester, m), TxState.posted);
        await done(tester);
      });

      testWidgets('known to need a spend back: Cancel opens the Recover confirm with its fee at once', (tester) async {
        final t = posted(needsSpendBack: true);
        final m = MockDeskWallet(delay: Duration.zero)..addTx(t);
        await pump(tester, t, api: m);
        await tester.tap(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction).first);
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.textContaining(_l.deskTxCancelNotPostedBody('1', 'A').split('. ').last), findsNothing);
        expect(find.text(_l.txDetailsRecoverTitle), findsOneWidget);
        expect(tester.widget<Text>(find.byKey(deskTxRecoverFeeKey)).data, contains('0.004'));
        await tester.tap(find.byKey(deskTxRecoverConfirmKey));
        await tester.pump(const Duration(milliseconds: 400));
        expect(m.cancelledTxIds, isEmpty);
        expect(toast(tester), _l.txDetailsRecoverStarted);
        await done(tester);
      });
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
