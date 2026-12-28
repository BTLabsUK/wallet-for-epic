// SPDX-License-Identifier: Apache-2.0
// A lock closes the In Person code dialog while its payment is being made. How the payment ended
// is then told on Unlock. A dialog that is still open says the same itself.

import 'dart:async';

import 'package:epic_wallet/src/desktop/screens/in_person/in_person_dialogs.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart' show WalletError, WalletErrorKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'payment_gone.dart';

final _l = englishStrings;

void main() {
  group('In Person code to pay', () {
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

    /// The code is shown and two phones answered it with the same check code.
    Future<void> sameCode(WidgetTester t) async {
      await form(t);
      await make(t);
      w.answers.answerCode(slate);
      w.answers.answerCode(slate);
      for (var i = 0; i < 2; i++) {
        await t.pump(const Duration(milliseconds: 3100));
      }
      await settle(t);
      expect(find.text(_l.deskE1SameCodeTwice), findsOneWidget);
    }

    Future<void> renew(WidgetTester t) async {
      await t.tap(find.text(_l.deskE1ShowNewCode));
      await settle(t);
    }

    for (final again in [false, true]) {
      group(again ? 'a new one' : 'the first', () {
        Future<void> press(WidgetTester t) async {
          if (again) {
            await sameCode(t);
          } else {
            await form(t);
          }
          w.answers.holdsCode = true;
          again ? await renew(t) : await make(t);
        }

        testWidgets('failed', (t) async {
          await press(t);
          await endsLocked(t, error: nodeDown);
          told(_l.deskSendFailedTitle);
          toldOnce();
          await end(t);
        });

        testWidgets('ended unclear', (t) async {
          await press(t);
          final before = w.relists;
          await endsLocked(t, error: unclear);
          told(_l.deskErrInterruptedLock);
          expect(find.text(_l.deskSendFailedTitle), findsNothing);
          toldOnce();
          // Its payment may be there: the list is read again.
          expect(w.relists, greaterThan(before));
          await end(t);
        });

        testWidgets('was made: its payment waits, and that is told', (t) async {
          await press(t);
          final before = w.relists;
          await endsLocked(t);
          told('Pay in person. The payment waits in Activity; cancel it there to free the coins.');
          toldOnce();
          expect(w.relists, greaterThan(before));
          await end(t);
        });
      });
    }

    testWidgets('the earlier payment that could not be cancelled for a new code', (t) async {
      await sameCode(t);
      w.holdsCancel = true;
      await renew(t);
      await endsLocked(
        t,
        error: DeskError.l10n((l) => l.deskErrCancelRefused, cancelRefused: true, walletError: const WalletError(kind: WalletErrorKind.onChain, message: 'x')),
      );
      told(_l.errorOnChain);
      toldOnce();
      expect(w.answers.calls.where((c) => c == 'inPersonSend'), hasLength(1));
      await end(t);
    });

    testWidgets('the earlier payment was cancelled for a new code: that is told, and none is made', (t) async {
      await sameCode(t);
      w.holdsCancel = true;
      await renew(t);
      await endsLocked(t);
      told(_l.deskCoCancelled);
      told('No new code was made.');
      toldOnce();
      expect(w.answers.calls.where((c) => c == 'inPersonSend'), hasLength(1));
      await end(t);
    });
  });
}
