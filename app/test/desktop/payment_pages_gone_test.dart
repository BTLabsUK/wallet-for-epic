// SPDX-License-Identifier: Apache-2.0
// A lock closes every dialog and page once the call under way has ended. How that payment ended
// is then told on Unlock, also for a finalize, a split and a consolidation.

import 'dart:async';
import 'dart:convert';

import 'package:epic_wallet/src/desktop/data/files.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/finalize_screen.dart' show FinalizeArgs;
import 'package:epic_wallet/src/desktop/screens/wallet/outputs_dialogs.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ValueKey;

import 'payment_gone.dart';

final _l = englishStrings;

/// Signs each file at the test's word.
class _SigningWallet extends GoneWallet {
  final signed = <String>[];

  @override
  Future<ReceivedFile> receiveFile(String fileName) async {
    started = true;
    await run.future;
    signed.add(fileName);
    return ReceivedFile(goneTx(), '$fileName.response');
  }
}

class _Pick implements DeskFiles {
  @override
  Future<String?> pickSlate({required String title}) async => null;

  @override
  Future<List<PickedSlate>> pickSlates({required String title}) async => [
    for (final name in ['a.tx', 'b.tx']) (name: name, path: name, bytes: utf8.encode('{"ver":"4:3","id":"0436430c-2b02-624c-2032-570501212b00","sta":"S1"}')),
  ];
}

void main() {
  group('Finalize', () {
    Future<void> finalize(WidgetTester t) async {
      await open(t, GoneWallet());
      c.read(deskNavProvider.notifier).go(DeskRoute.finalize, const FinalizeArgs(text: '{}'));
      await settle(t);
    }

    testWidgets('posted', (t) async {
      await finalize(t);
      wallet.result = goneTx();
      await endsLocked(t);
      told(_l.deskFinPosted);
      toldOnce();
      await end(t);
    });

    testWidgets('the node has not taken it yet', (t) async {
      await finalize(t);
      wallet.result = goneTx(posted: false);
      await endsLocked(t);
      told(_l.deskFinPosting);
      expect(find.text(_l.deskFinPosted), findsNothing);
      toldOnce();
      await end(t);
    });

    testWidgets('failed', (t) async {
      await finalize(t);
      await endsLocked(t, error: const DeskError('x', nodeUnreachable: true));
      told(_l.deskFinFailed);
      told('x');
      toldOnce();
      await end(t);
    });

    testWidgets('another page opened: posted is told there, with the way to it', (t) async {
      await finalize(t);
      expect(wallet.started, isTrue);
      c.read(deskNavProvider.notifier).go(DeskRoute.contacts);
      await settle(t);
      wallet.result = goneTx();
      wallet.run.complete();
      await settle(t);
      told(_l.deskFinPosted);
      await t.tap(find.text(_l.deskFinViewActivity));
      await settle(t);
      expect(c.read(deskNavProvider).route, DeskRoute.activity);
      expect(c.read(deskNavProvider).arg, 77);
      await end(t);
    });
  });

  testWidgets('payment files: leaving the page signs the rest too, and says so once', (t) async {
    final w = _SigningWallet();
    await open(t, w, files: _Pick());
    c.read(deskNavProvider.notifier).go(DeskRoute.receive);
    await settle(t);
    final button = find.byKey(const ValueKey('rx-files-open'));
    await t.ensureVisible(button);
    await t.tap(button);
    await settle(t);
    expect(w.started, isTrue);
    c.read(deskNavProvider.notifier).go(DeskRoute.contacts);
    await settle(t);
    w.run.complete();
    await settle(t);
    expect(w.signed, ['a.tx', 'b.tx']);
    told(_l.deskTfResults);
    expect(find.textContaining('b.tx.response'), findsOneWidget);
    toldOnce();
    await end(t);
  });

  for (final split in [true, false]) {
    group(split ? 'Split' : 'Consolidate', () {
      Future<void> go(WidgetTester t) async {
        await open(t, GoneWallet());
        unawaited(split ? showSplitDialog(on()) : showConsolidateDialog(on()));
        await settle(t);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await settle(t);
      }

      testWidgets('posted', (t) async {
        await go(t);
        wallet.result = const SelfSend(txId: 77, receivedTxId: 78, amount: 1000, fee: 100, inputCount: 1, outputCount: 4);
        await endsLocked(t);
        told(split ? _l.deskOutSplitPosted : _l.deskOutConsPosted);
        toldOnce();
        await end(t);
      });

      testWidgets('stored, the node did not take it', (t) async {
        await go(t);
        await endsLocked(t, error: const DeskError('x', notPostedTx: 77));
        told(_l.deskOutNotPostedTitle);
        told(split ? _l.deskOutNotPostedSplit : _l.deskOutNotPostedCons);
        await end(t);
      });

      testWidgets('failed', (t) async {
        await go(t);
        await endsLocked(t, error: const DeskError('No answer'));
        told(_l.deskOutNotDoneTitle);
        toldOnce();
        await end(t);
      });

      testWidgets('ended unclear: the outputs are not called unchanged', (t) async {
        await go(t);
        await endsLocked(t, error: unclear);
        told(_l.deskErrInterruptedLock);
        toldOnce();
        await end(t);
      });

      testWidgets('ended with an error nobody knows: told as not confirmed', (t) async {
        await go(t);
        await endsLocked(t, error: StateError('x'));
        told(_l.deskSendNotConfirmed);
        expect(find.text(_l.deskOutNotDoneTitle), findsNothing);
        toldOnce();
        await end(t);
      });

      Future<void> again(WidgetTester t) async {
        await open(t, GoneWallet());
        const shot = SelfSendShot(SelfSendPhase.notPosted, txId: 77);
        unawaited(split ? showSplitDialog(on(), shot: shot) : showConsolidateDialog(on(), shot: shot));
        await settle(t);
        await t.tap(find.text(_l.deskOutPostAgain));
        await settle(t);
      }

      testWidgets('posted again', (t) async {
        await again(t);
        await endsLocked(t);
        told(split ? _l.deskOutSplitPosted : _l.deskOutConsPosted);
        toldOnce();
        await end(t);
      });

      testWidgets('not posted again', (t) async {
        await again(t);
        await endsLocked(t, error: const DeskError('No answer'));
        told(_l.deskOutToastNotPosted);
        told('No answer');
        toldOnce();
        await end(t);
      });
    });
  }
}
