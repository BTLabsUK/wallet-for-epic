// SPDX-License-Identifier: Apache-2.0
// The In Person code dialog after Matches or Different, when the payment did not simply go out: an
// error that left it stored, or may have, is not a stopped payment.

import 'dart:async';

import 'package:epic_wallet/src/cancel_final.dart' show CancelResult;
import 'package:epic_wallet/src/desktop/screens/in_person/in_person_dialogs.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/errors.dart' show waitsInActivity;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart' show TxKind, WalletError, WalletErrorKind;
import 'package:epic_wallet/src/wallet_service.dart' show fakeTx;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'payment_gone.dart';

final _l = englishStrings;

void main() {
  late GoneInPersonWallet w;
  const slate = '00000000-0000-4000-8000-000000000001';

  Tx row({int id = 1, TxDirection direction = TxDirection.sent, TxState state = TxState.posted, bool notPosted = false, bool posting = false}) => Tx(
    id: id,
    slateId: slate,
    direction: direction,
    state: state,
    method: TxMethod.file,
    amount: 150000000,
    fee: 100,
    created: DateTime(2026, 11, 20),
    notPosted: notPosted,
    posting: posting,
  );

  Finder says(String words) => find.descendant(of: find.byType(DeskInPersonCodeDialog), matching: find.text(words));

  /// A code is shown, its answer is there, and the check question is asked.
  Future<void> asked(WidgetTester t, InPersonStage stage) async {
    w = GoneInPersonWallet()
      ..rows = [
        row(direction: stage == InPersonStage.send ? TxDirection.sent : TxDirection.received, state: TxState.waitingRecipient),
      ];
    await open(t, w);
    unawaited(
      showDialog<void>(
        context: on(),
        builder: (_) => DeskInPersonCodeDialog(stage: stage),
      ),
    );
    await settle(t);
    await t.enterText(find.byKey(deskInPersonAmountKey), '1.5');
    if (stage == InPersonStage.send) await t.enterText(find.byKey(deskInPersonPasswordKey), gonePassword);
    // Make code waits for the fee, asked once the typing stops.
    await settle(t);
    await t.tap(find.text(_l.deskIpMakeCode));
    await settle(t);
    w.answers.answerCode(slate);
    await t.pump(const Duration(milliseconds: 3100));
    await settle(t);
  }

  /// Matches, and the wallet's answer to it is [error].
  Future<void> fails(WidgetTester t, InPersonStage stage, Object error) async {
    await asked(t, stage);
    w.answers.holdsFinish = true;
    await t.tap(find.text(_l.deskIpMatches));
    await settle(t);
    w.run.completeError(error);
    await settle(t);
  }

  Future<void> viewsInActivity(WidgetTester t) async {
    await t.tap(find.text(_l.deskFinViewActivity));
    await settle(t);
    expect(find.byType(DeskInPersonCodeDialog), findsNothing);
    expect(c.read(deskNavProvider).route, DeskRoute.activity);
    expect(c.read(deskNavProvider).arg, 1);
  }

  /// No question and no second code: only the way to the payment, and Close.
  void endsThere() {
    expect(says(_l.deskIpDifferent), findsNothing);
    expect(says(_l.deskIpMatches), findsNothing);
    expect(says(_l.deskE1ShowNewCode), findsNothing);
    expect(says(_l.deskE1PaymentStopped), findsNothing);
    expect(says(_l.commonClose), findsOneWidget);
  }

  for (final stage in InPersonStage.values) {
    final pays = stage == InPersonStage.send;
    group('Matches, ${stage.name}:', () {
      for (final (kind, text) in [(WalletErrorKind.notPosted, _l.errorNotPosted), (WalletErrorKind.inputsReorged, _l.errorInputsReorged)]) {
        testWidgets('${kind.name} is stored: its text, and the way to it', (t) async {
          await fails(t, stage, WalletError(kind: kind, message: 'x'));
          endsThere();
          expect(says(text), findsOneWidget);
          await viewsInActivity(t);
          await end(t);
        });
      }

      // The node went offline before the post, or the code was removed meanwhile. Every kind is in
      // the test of finishMayStand (epic1_in_person_test.dart).
      for (final kind in [WalletErrorKind.networkOff, WalletErrorKind.codeExpired]) {
        testWidgets('${kind.name} may come after it is stored: ends there', (t) async {
          await fails(t, stage, WalletError(kind: kind, message: 'x'));
          endsThere();
          expect(find.textContaining(_l.deskSendNotConfirmed), pays ? findsOneWidget : findsNothing);
          await viewsInActivity(t);
          await end(t);
        });
      }

      testWidgets('an error that does not tell whether it is stored ends there too', (t) async {
        await fails(t, stage, const WalletError(kind: WalletErrorKind.io, message: 'x'));
        endsThere();
        expect(find.textContaining(pays ? _l.deskSendNotConfirmed : _l.deskIpActivityShows), findsOneWidget);
        await viewsInActivity(t);
        await end(t);
      });

      testWidgets('an error raised before anything is stored asks again', (t) async {
        await fails(t, stage, const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'x'));
        expect(says(_l.deskIpDifferent), findsOneWidget);
        expect(says(_l.deskIpMatches), findsOneWidget);
        expect(says(_l.deskFinViewActivity), findsNothing);
        await end(t);
      });
    });
  }

  testWidgets('Matches: a payment the core ended says why, and not that it is unconfirmed', (t) async {
    await fails(t, InPersonStage.send, const WalletError(kind: WalletErrorKind.inputsSpentElsewhere, message: 'x'));
    endsThere();
    expect(find.textContaining(_l.deskSendNotConfirmed), findsNothing);
    await end(t);
  });

  testWidgets('Matches while the wallet is locking: the payment waits in Activity', (t) async {
    await fails(t, InPersonStage.send, DeskError.l10n((l) => l.deskErrWalletLocked));
    endsThere();
    expect(says(waitsInActivity(_l, _l.deskErrWalletLocked)), findsOneWidget);
    await end(t);
  });

  group('Different', () {
    testWidgets('on a payment to this wallet itself cancels the side that pays', (t) async {
      await asked(t, InPersonStage.send);
      w.rows = [row(id: 2, direction: TxDirection.received), row(state: TxState.waitingRecipient)];
      await t.runAsync(c.read(deskProvider.notifier).refresh);
      await t.tap(find.text(_l.deskIpDifferent));
      await settle(t);
      expect(w.cancelled, [1]);
      await end(t);
    });

    testWidgets('on a code to pay cancels its payment', (t) async {
      await asked(t, InPersonStage.send);
      await t.tap(find.text(_l.deskIpDifferent));
      await settle(t);
      expect(w.cancelled, hasLength(1));
      expect(says(_l.deskE1PaymentStopped), findsOneWidget);
      expect(w.answers.calls, isNot(contains('inPersonFinalize')));
      await end(t);
    });

    testWidgets('on a request cancels nothing', (t) async {
      await asked(t, InPersonStage.request);
      await t.tap(find.text(_l.deskIpDifferent));
      await settle(t);
      expect(w.cancelled, isEmpty);
      expect(says(_l.deskE1PaymentStopped), findsOneWidget);
      await end(t);
    });

    testWidgets('says so when the payment is not cancelled, and shows the way to it', (t) async {
      await asked(t, InPersonStage.send);
      w.cancelResult = CancelResult.inPool;
      await t.tap(find.text(_l.deskIpDifferent));
      await settle(t);
      expect(says(waitsInActivity(_l, _l.errorInPool)), findsOneWidget);
      expect(says(_l.deskE1PaymentStopped), findsNothing);
      await viewsInActivity(t);
      await end(t);
    });

    testWidgets('while the wallet is locked: how the cancel ended is told on Unlock', (t) async {
      await asked(t, InPersonStage.send);
      w.holdsCancel = true;
      await t.tap(find.text(_l.deskIpDifferent));
      await settle(t);
      expect(says(_l.deskE1PaymentStopped), findsNothing, reason: 'not cancelled yet');
      expect(says(_l.deskTxCancelling), findsOneWidget);
      await endsLocked(t);
      told(_l.deskCoCancelled);
      toldOnce();
      await end(t);
    });
  });

  group('a payment the node did not take, open:', () {
    Future<void> refused(WidgetTester t) async {
      await asked(t, InPersonStage.send);
      w.answers.finished = fakeTx(id: 1, slateId: slate, kind: TxKind.sent, repostable: true);
      await t.tap(find.text(_l.deskIpMatches));
      await settle(t);
      expect(says(_l.deskSlotNotPosted), findsOneWidget);
    }

    Future<void> lists(WidgetTester t, Tx tx) async {
      w.rows = [tx];
      await t.runAsync(c.read(deskProvider.notifier).refresh);
      await settle(t);
      expect(says(_l.deskSlotNotPosted), findsNothing);
      expect(says(_l.deskIpSent), findsNothing);
    }

    testWidgets('cancelled since', (t) async {
      await refused(t);
      await lists(t, row(state: TxState.cancelled));
      expect(says(_l.txStatusCancelled), findsOneWidget);
      await end(t);
    });

    testWidgets('being posted again', (t) async {
      await refused(t);
      await lists(t, row(posting: true));
      expect(says(_l.deskFinPosting), findsOneWidget);
      await end(t);
    });
  });
}
