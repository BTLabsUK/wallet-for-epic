// SPDX-License-Identifier: Apache-2.0
// The trust policy on the desktop: the contact details' compatibility line (a line, never a
// badge), and a mailbox send unanswered for 24 hours and 7 days with Cancel and send to their public Epicbox address
// (one confirm, then the ordinary cancel and an ordinary Epicbox send to the contact's address).

import 'dart:async';

import 'package:epic_wallet/src/cancel_final.dart' show CancelResult;
import 'package:epic_wallet/src/desktop/data/clock.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/contact_trust_line.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/contacts_screen.dart' show ContactsArgs, ContactsScreen;
import 'package:epic_wallet/src/desktop/screens/wallet/tx_detail.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/errors.dart' show describeError;
import 'package:epic_wallet/src/l10n.dart' show englishStrings, localDayMonth;
import 'package:epic_wallet/src/models.dart' show CancelOutcome, WalletError, WalletErrorKind;
import 'package:epic_wallet/src/ui/common.dart' show epicExact;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'review_password.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../pair_shot_fonts.dart';


final _l = englishStrings;
final DateTime _now = DateTime(2026, 11, 1, 12);
DateTime _ago(Duration d) => _now.subtract(d);

/// The mock, recording cancels and sends.
class _Desk extends MockDeskWallet {
  _Desk() : super(delay: Duration.zero);

  final List<int> cancelled = [];
  final List<SendRequest> sent = [];

  /// Holds the cancel, and the send, until it completes.
  Completer<void>? holdCancel, holdSend;

  /// Runs as a send is asked for, before it counts as under way itself.
  void Function()? onSend;

  /// What the next send answers instead of paying.
  SendFailed? refuse;

  @override
  Future<CancelResult> cancelTx(int id) async {
    cancelled.add(id);
    await holdCancel?.future;
    return super.cancelTx(id);
  }

  @override
  Future<SendResult> send(SendRequest r) async {
    onSend?.call();
    sent.add(r);
    await holdSend?.future;
    return refuse ?? await super.send(r);
  }
}

late ProviderContainer _c;
late _Desk _mock;

/// A send through Anna's mailbox, waiting for her answer since [created].
Tx _mailboxSend(DateTime created, {int fee = 7000000}) => Tx(
  id: 77,
  slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b1',
  direction: TxDirection.sent,
  state: TxState.waitingRecipient,
  method: TxMethod.epicbox,
  amount: 250000000,
  fee: fee,
  created: created,
  cancellable: true,
  pairingId: mockAnnaPairing,
);

/// Lets real async work run between frames, so each step of a chain gets its turn. The mock answers
/// without a delay.
Future<void> _real(WidgetTester tester, [int rounds = 5]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<Contact> _open(WidgetTester tester, Widget Function(Contact anna) screen, {DateTime? lastSealedIn}) async {
  tester.view.physicalSize = const Size(1280, 1100);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _mock = _Desk();
  final anna = (await _mock.contacts()).firstWhere((c) => c.id == 'c1');
  if (lastSealedIn != null) {
    final r = (await _mock.pairing.pairings()).firstWhere((r) => r.id == mockAnnaPairing);
    _mock.pairing.seed(r.copyWith(lastSealedIn: lastSealedIn));
  }
  _c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(_mock), deskClockProvider.overrideWithValue(() => _now)]);
  addTearDown(_c.dispose);
  await tester.runAsync(() async {
    await _c.read(deskProvider.notifier).refresh();
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: _c,
      child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: Scaffold(body: screen(anna))),
    ),
  );
  await _real(tester);
  return anna;
}

/// Types [password] into the confirm of Cancel and send, when it asks for one.
Future<void> _password(WidgetTester tester, [String password = 'demo']) async {
  final field = find.descendant(of: find.byType(EPasswordInput), matching: find.byType(EditableText));
  if (field.evaluate().isEmpty) return;
  await tester.enterText(field.last, password);
  await tester.pump();
}

Widget _contacts(Contact anna) => ContactsScreen(arg: ContactsArgs(selectedId: anna.id));

Widget _detail(Tx tx) => SingleChildScrollView(padding: const EdgeInsets.all(16), child: TxDetail(tx: tx));

/// Unmounts the screen and lets Riverpod's auto-dispose timer run before the test ends.
Future<void> _end(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 1));
}

void main() {
  setUpAll(initializeDateFormatting);
  setUpAll(loadShotFonts);

  group('the contact line', () {
    testWidgets('not heard for 90 days: the date of the latest sign of life', (tester) async {
      final sealed = _ago(const Duration(days: 95));
      final anna = await _open(tester, _contacts, lastSealedIn: sealed);
      expect(tester.widget<Text>(find.byKey(deskContactTrustLineKey)).data, _l.trustLineNotHeard(anna.name, localDayMonth(_l, sealed)));
      await _end(tester);
    });

    testWidgets('heard from 5 days ago: no line', (tester) async {
      await _open(tester, _contacts, lastSealedIn: _ago(const Duration(days: 5)));
      expect(find.byKey(deskContactTrustLineKey), findsNothing);
      await _end(tester);
    });
  });

  group('an unanswered mailbox send', () {
    testWidgets('under 24 hours: waiting for Anna, no offer', (tester) async {
      final anna = await _open(tester, (_) => _detail(_mailboxSend(_ago(const Duration(hours: 20)))));
      expect(find.text(_l.txStatusWaitingFor(anna.name)), findsOneWidget);
      expect(find.byKey(deskTxResendKey), findsNothing);
      await _end(tester);
    });

    testWidgets('after 24 hours: Not answered yet, Cancel and send to their public Epicbox address first; the confirm, then cancel and send', (tester) async {
      final send = _mailboxSend(_ago(const Duration(hours: 30)));
      final anna = await _open(tester, (_) => _detail(send));
      // The mock stores the send, as the core must for the cancel.
      _mock.addTx(send);
      expect(find.text(_l.mailboxNotAnswered), findsOneWidget);
      expect(find.byKey(const ValueKey('tx-mailbox-gone')), findsNothing);
      final button = tester.widget<EButton>(find.byKey(deskTxResendKey));
      expect(button.kind, EBtnKind.primary, reason: 'the main action');

      await tester.tap(find.byKey(deskTxResendKey));
      await _real(tester);
      expect(find.text(_l.mailboxResendBody(anna.name)), findsOneWidget);
      await tester.tap(find.widgetWithText(EButton, _l.mailboxKeepWaiting));
      await _real(tester);
      expect(find.text(_l.mailboxResendBody(anna.name)), findsNothing);
      expect(_mock.cancelled, isEmpty);
      expect(_mock.sent, isEmpty);

      await tester.tap(find.byKey(deskTxResendKey));
      await _real(tester);
      await _password(tester);
      await tester.tap(find.byKey(deskMailboxResendConfirmKey));
      await _real(tester, 10);
      expect(_mock.cancelled, [77]);
      final r = _mock.sent.single;
      expect(r.method, TxMethod.epicbox);
      expect(r.amount, 250000000);
      expect(r.to, anna.epicbox);
      expect(r.pairingId, isNull, reason: 'an ordinary payment, no mailbox');
      expect(r.options?.approval?.maxFee, BigInt.from(send.fee), reason: 'the fee on this page is the one approved');
      expect(find.text(_l.mailboxResent), findsOneWidget);
      await _end(tester);
    });

    testWidgets('Touch ID or Windows Hello confirms Cancel and send', (tester) async {
      final send = _mailboxSend(_ago(const Duration(hours: 30)));
      await _open(tester, (_) => _detail(send));
      _mock.addTx(send);
      await tester.tap(find.byKey(deskTxResendKey));
      await _real(tester);
      payByBiometric(tester);
      await _real(tester, 10);
      expect(_mock.cancelled, [77]);
      expect(_mock.sent, hasLength(1));
      await _end(tester);
    });

    testWidgets('Cancel and send pressed twice in one frame asks once and sends once', (tester) async {
      final send = _mailboxSend(_ago(const Duration(hours: 30)));
      await _open(tester, (_) => _detail(send));
      _mock.addTx(send);
      tester.widget<EButton>(find.byKey(deskTxResendKey)).onPressed!
        ..call()
        ..call();
      await _real(tester);
      expect(find.byKey(deskMailboxResendConfirmKey), findsOneWidget, reason: 'one press, one question');
      // Every confirm that opened is confirmed: each would send.
      while (find.byKey(deskMailboxResendConfirmKey).evaluate().isNotEmpty) {
        await _password(tester);
        await tester.tap(find.byKey(deskMailboxResendConfirmKey).last);
        await _real(tester, 10);
      }
      expect(_mock.sent, hasLength(1));
      await _end(tester);
    });

    /// Cancel and send pressed and confirmed; nothing when the button does not take the press.
    Future<void> resend(WidgetTester tester) async {
      await tester.tap(find.byKey(deskTxResendKey), warnIfMissed: false);
      await _real(tester);
      final confirm = find.byKey(deskMailboxResendConfirmKey);
      if (confirm.evaluate().isEmpty) return;
      await _password(tester);
      await tester.tap(confirm);
      await _real(tester);
    }

    /// Details of a stored send that can be closed and opened again, as from Activity.
    Future<ValueNotifier<bool>> reopenable(WidgetTester tester) async {
      final send = _mailboxSend(_ago(const Duration(hours: 30)));
      final open = ValueNotifier(true);
      addTearDown(open.dispose);
      await _open(tester, (_) => ValueListenableBuilder(valueListenable: open, builder: (_, on, _) => on ? _detail(send) : const SizedBox()));
      _mock.addTx(send);
      return open;
    }

    Future<void> reopen(WidgetTester tester, ValueNotifier<bool> open) async {
      open.value = false;
      await tester.pump();
      open.value = true;
      await _real(tester);
    }

    for (final (how, typed, error) in [
      ('no password', '', _l.deskInvPayerEnterPassword),
      ('a wrong password', 'wrong', _l.deskInvPayerWrongPassword),
      ('the dialog closed', null, null),
    ]) {
      testWidgets('Ask for password on payments: with $how the old payment is untouched and nothing is sent', (tester) async {
        await reopenable(tester);
        await tester.tap(find.byKey(deskTxResendKey));
        await _real(tester);
        expect(find.byType(EPasswordInput), findsOneWidget);
        if (typed == null) {
          await _password(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        } else {
          await _password(tester, typed);
          await tester.tap(find.byKey(deskMailboxResendConfirmKey));
        }
        await _real(tester);
        if (error != null) expect(find.text(error), findsOneWidget);
        expect(find.byKey(deskMailboxResendConfirmKey), typed == null ? findsNothing : findsOneWidget);
        expect(_mock.cancelled, isEmpty);
        expect(_mock.sent, isEmpty);
        await _end(tester);
      });
    }

    testWidgets('no fee known for the old payment: no Cancel and send, Cancel payment stays', (tester) async {
      await _open(tester, (_) => _detail(_mailboxSend(_ago(const Duration(hours: 30)), fee: 0)));
      expect(find.text(_l.mailboxNotAnswered), findsWidgets);
      expect(find.byKey(deskTxResendKey), findsNothing);
      expect(find.text(_l.deskTxCancelOutgoingAction), findsOneWidget);
      await _end(tester);
    });

    testWidgets('Ask for password on payments off: no field, the confirm alone cancels and sends', (tester) async {
      await reopenable(tester);
      await tester.runAsync(() => _c.read(deskProvider.notifier).saveSettings(_c.read(deskProvider).settings.copyWith(askPayPassword: false)));
      await tester.tap(find.byKey(deskTxResendKey));
      await _real(tester);
      expect(find.byType(EPasswordInput), findsNothing);
      await tester.tap(find.byKey(deskMailboxResendConfirmKey));
      await _real(tester, 10);
      expect(_mock.cancelled, [77]);
      expect(_mock.sent, hasLength(1));
      await _end(tester);
    });

    testWidgets('the new send costs more than the old one did: the old one is cancelled, nothing is sent, and the fee now is said', (tester) async {
      await reopenable(tester);
      final needed = BigInt.from(9000000);
      final refusal = WalletError(kind: WalletErrorKind.feeAboveMaximum, message: 'fee', neededFee: needed);
      _mock.refuse = SendFailed.l10n((l) => describeError(l, refusal), walletError: refusal);
      await resend(tester);
      await _real(tester);
      expect(_mock.cancelled, [77]);
      expect(find.text(_l.mailboxResendFeeNow(epicExact(_l, needed))), findsOneWidget);
      await _end(tester);
    });

    for (final during in ['cancel', 'send']) {
      testWidgets('Details closed and opened again while the $during runs: no second payment', (tester) async {
        final open = await reopenable(tester);
        final hold = Completer<void>();
        during == 'cancel' ? _mock.holdCancel = hold : _mock.holdSend = hold;
        await resend(tester);
        await reopen(tester, open);
        await resend(tester);
        hold.complete();
        await _real(tester, 10);
        expect(_mock.cancelled, [77]);
        expect(_mock.sent, hasLength(1));
        await _end(tester);
      });
    }

    testWidgets('Cancel and send is one payment under way: closing the app asks between the cancel and the send too', (tester) async {
      await reopenable(tester);
      final sending = _c.listen(deskSendingProvider, (_, _) {});
      final seen = <int>[];
      _mock.onSend = () => seen.add(sending.read());
      final cancel = _mock.holdCancel = Completer<void>();
      await resend(tester);
      expect(_mock.sent, isEmpty);
      expect(_c.read(deskSendingProvider.notifier).payments, 1, reason: 'the payment to come counts during the cancel');
      cancel.complete();
      await _real(tester, 10);
      expect(_mock.sent, hasLength(1));
      expect(seen, [greaterThan(0)], reason: 'none under way between the cancel and the send');
      expect(sending.read(), 0);
      expect(_c.read(deskSendingProvider.notifier).failures, 0);
      await _end(tester);
    });

    for (final (outcome, text) in [
      (CancelOutcome.alreadyCancelled, _l.cancelAlreadyCancelled),
      (CancelOutcome.spentElsewhere, _l.cancelSpentElsewhere),
    ]) {
      testWidgets('a cancel that ended ${outcome.name} sends nothing and says so', (tester) async {
        await reopenable(tester);
        _mock.nextCancelOutcome = outcome;
        await resend(tester);
        await _real(tester);
        expect(_mock.sent, isEmpty);
        expect(find.text(text), findsOneWidget);
        expect(find.text(_l.mailboxResent), findsNothing);
        await _end(tester);
      });
    }

    for (final inActivity in [false, true]) {
      testWidgets('the cancel went through and the send failed${inActivity ? ', stored' : ''}: both are said, and no second press', (tester) async {
        final open = await reopenable(tester);
        _mock.refuse = SendFailed('No route to the server.', inActivity: inActivity);
        await resend(tester);
        await _real(tester);
        expect(find.text(_l.mailboxResent), findsNothing);
        // Stored: Activity has the payment, so it is not called unsent.
        expect(find.textContaining(inActivity ? _l.mailboxResendStored : _l.mailboxResendNotSent), findsOneWidget);
        expect(find.textContaining('No route to the server.'), findsOneWidget);
        // Whole on the card: the end of the line says what became of the new payment.
        for (final e in find.descendant(of: find.byType(NoticeCard), matching: find.byType(RichText)).evaluate()) {
          expect((e.renderObject! as RenderParagraph).didExceedMaxLines, isFalse, reason: (e.widget as RichText).text.toPlainText());
        }
        expect(find.text(_l.deskFinViewActivity), inActivity ? findsOneWidget : findsNothing);
        // This page still draws the row as it was read before the cancel.
        await reopen(tester, open);
        await resend(tester);
        expect(_mock.sent, hasLength(1));
        await _end(tester);
      });
    }

    testWidgets('after 7 days: Not picked up, never picked this up, Cancel first and the resend second', (tester) async {
      final anna = await _open(tester, (_) => _detail(_mailboxSend(_ago(const Duration(days: 8)))));
      expect(find.text(_l.mailboxNotPickedUp), findsOneWidget);
      expect(find.text(_l.mailboxNeverPickedUp(anna.name)), findsOneWidget);
      expect(tester.widget<EButton>(find.byKey(deskTxResendKey)).kind, isNot(EBtnKind.primary));
      expect(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction), findsOneWidget);
      await _end(tester);
    });
  });
}
