// SPDX-License-Identifier: Apache-2.0
// A lock closes the In Person code dialog while its payment is being finished. How it ended is told
// on Unlock; a dialog that is still open says the same itself. Making the code: in_person_code_gone_test.dart.

import 'dart:async';

import 'package:epic_wallet/src/desktop/screens/in_person/in_person_dialogs.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart' show NodePostAnswer, NodePostResult, TxKind, TxNodePost, WalletError, WalletErrorKind;
import 'package:epic_wallet/src/wallet_service.dart' show fakeTx;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'payment_gone.dart';

final _l = englishStrings;

TxNodePost _post(NodePostResult last, NodePostAnswer answer) =>
    (attempts: 1, last: last, answer: answer, reason: null, lastAtUnix: 1, accepted: false);

void main() {
  group('In Person code being finished', () {
    late GoneInPersonWallet w;
    const slate = '00000000-0000-4000-8000-000000000001';
    const nodeDown = WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'x');

    Future<void> form(WidgetTester t, {InPersonStage stage = InPersonStage.send}) async {
      w = GoneInPersonWallet();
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
    }

    Future<void> make(WidgetTester t) async {
      await t.tap(find.text(_l.deskIpMakeCode));
      await settle(t);
    }

    /// The answer is there, its check code matches, and the payment is being finished.
    Future<void> matches(WidgetTester t, {InPersonStage stage = InPersonStage.send}) async {
      await form(t, stage: stage);
      await make(t);
      w.answers.answerCode(slate);
      await t.pump(const Duration(milliseconds: 3100));
      await settle(t);
      w.answers.holdsFinish = true;
      await t.tap(find.text(_l.deskIpMatches));
      await settle(t);
    }

    testWidgets('finished: sent', (t) async {
      await matches(t);
      await endsLocked(t);
      told(_l.deskPaySentTitle);
      toldOnce();
      await end(t);
    });

    testWidgets('finished, not taken by the node: not posted', (t) async {
      await matches(t);
      w.answers.finished = fakeTx(id: 1, slateId: slate, kind: TxKind.sent, repostable: true);
      await endsLocked(t);
      told(_l.deskSlotNotPosted);
      expect(find.text(_l.deskPaySentTitle), findsNothing);
      toldOnce();
      await end(t);
    });

    testWidgets('finished, the node still asked: posting', (t) async {
      await matches(t);
      w.answers.finished = fakeTx(id: 1, slateId: slate, kind: TxKind.sent, posting: true);
      await endsLocked(t);
      told(_l.deskFinPosting);
      expect(find.text(_l.deskPaySentTitle), findsNothing);
      toldOnce();
      await end(t);
    });

    testWidgets('a second answer with the same check code: said, nothing finished', (t) async {
      await form(t);
      await make(t);
      w.answers.answerCode(slate);
      await t.pump(const Duration(milliseconds: 3100));
      await settle(t);
      w.answers
        ..holdsFinish = true
        ..answerCode(slate);
      await t.tap(find.text(_l.deskIpMatches));
      await settle(t);
      await endsLocked(t);
      told(_l.deskE1SameCodeTwice);
      toldOnce();
      expect((await w.answers.inPersonAnswers(slate)).finalized, isNull);
      await end(t);
    });

    /// The payment is finished while the dialog is open.
    Future<void> finishes(WidgetTester t, {required InPersonStage stage, bool repostable = false, bool posting = false, TxNodePost? post}) async {
      await matches(t, stage: stage);
      w.answers.finished = fakeTx(
        id: 1,
        slateId: slate,
        kind: TxKind.sent,
        repostable: repostable,
        posting: posting,
        nodePost: post,
      );
      w.run.complete();
      await settle(t);
      expect(c.read(noticeProvider).all, isEmpty, reason: 'the dialog says it');
    }

    for (final stage in InPersonStage.values) {
      final taken = stage == InPersonStage.send ? _l.deskIpSent : _l.paymentReceiving;
      group('the open dialog, ${stage.name}', () {
        Future<void> viewsInActivity(WidgetTester t) async {
          await t.tap(find.text(_l.deskFinViewActivity));
          await settle(t);
          expect(find.byType(DeskInPersonCodeDialog), findsNothing);
          expect(c.read(deskNavProvider).route, DeskRoute.activity);
          expect(c.read(deskNavProvider).arg, 1);
        }

        testWidgets('posted', (t) async {
          await finishes(t, stage: stage);
          expect(find.text(taken), findsOneWidget);
          expect(find.text(_l.deskFinViewActivity), findsNothing);
          await end(t);
        });

        for (final (name, post, title, text) in [
          ('refused by the node', _post(NodePostResult.refused, NodePostAnswer.refused), _l.deskSlotNotPosted, _l.txDetailsNodeMissing),
          ('no answer from the node', _post(NodePostResult.unreachable, NodePostAnswer.unreachable), _l.txStatusNodeSilent, stage == InPersonStage.send ? _l.txDetailsNodeSilent : _l.txDetailsNodeSilentIncoming),
          ('the node never asked', null, _l.deskSlotNotPosted, _l.phoneProgNotPosted),
        ]) {
          testWidgets('$name: said, and the way to the payment', (t) async {
            await finishes(t, stage: stage, repostable: true, post: post);
            expect(find.text(taken), findsNothing);
            expect(find.text(title), findsOneWidget);
            expect(find.text(text), findsOneWidget);
            await viewsInActivity(t);
            await end(t);
          });
        }

        testWidgets('the node still asked: posting', (t) async {
          await finishes(t, stage: stage, posting: true);
          expect(find.text(taken), findsNothing);
          expect(find.text(_l.deskFinPosting), findsOneWidget);
          await viewsInActivity(t);
          await end(t);
        });
      });
    }

    testWidgets('the open dialog follows a payment being posted', (t) async {
      Finder says(String words) => find.descendant(of: find.byType(DeskInPersonCodeDialog), matching: find.text(words));
      await finishes(t, stage: InPersonStage.send, posting: true);
      Tx row({bool notPosted = false}) => Tx(
        id: 1,
        slateId: slate,
        direction: TxDirection.sent,
        state: TxState.posted,
        method: TxMethod.file,
        amount: 150000000,
        fee: 100,
        created: DateTime(2026, 11, 20),
        notPosted: notPosted,
      );
      w.rows = [row(notPosted: true)];
      await t.runAsync(c.read(deskProvider.notifier).refresh);
      await settle(t);
      expect(says(_l.deskSlotNotPosted), findsOneWidget);
      expect(says(_l.deskFinPosting), findsNothing);
      w.rows = [row()];
      await t.runAsync(c.read(deskProvider.notifier).refresh);
      await settle(t);
      expect(says(_l.deskIpSent), findsOneWidget);
      expect(says(_l.deskFinViewActivity), findsNothing);
      await end(t);
    });

    testWidgets('finishing failed: why, and to check Activity', (t) async {
      await matches(t);
      await endsLocked(t, error: nodeDown);
      told('Node not answering. ${_l.deskSendNotConfirmed}');
      toldOnce();
      await end(t);
    });

    testWidgets('finishing ended unclear', (t) async {
      await matches(t);
      await endsLocked(t, error: unclear);
      told(_l.deskErrInterruptedLock);
      toldOnce();
      await end(t);
    });

    testWidgets('the code expired while it was finished', (t) async {
      await matches(t);
      await endsLocked(t, error: const WalletError(kind: WalletErrorKind.codeExpired, message: 'x'));
      told('This code has expired. Not confirmed. Check Activity before sending again.');
      toldOnce();
      await end(t);
    });

    testWidgets('a request finished: the payment is arriving, nothing was sent', (t) async {
      await matches(t, stage: InPersonStage.request);
      await endsLocked(t);
      told(_l.paymentReceiving);
      expect(find.text(_l.deskPaySentTitle), findsNothing);
      toldOnce();
      await end(t);
    });

    testWidgets('a code to request that failed pays nothing: no notice', (t) async {
      await form(t, stage: InPersonStage.request);
      w.answers.failNext = nodeDown;
      await make(t);
      expect(c.read(noticeProvider).all, isEmpty);
      await end(t);
    });
  });
}
