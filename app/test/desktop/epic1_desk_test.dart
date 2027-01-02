// SPDX-License-Identifier: Apache-2.0
// epic1 as a payment method on the desktop: its row in Settings › Payments (on by default, applied
// at once); Receive's epic1 panel first, the Legacy Epicbox address beside it; Send and Home taking an epic1 link
// and a classic address in one session, a read link's recipient row and the Payment sent modal
// over the waiting page; the off stop; contacts paid by an epic1 link; the Mailboxes group, its
// warnings while none answers, and the step that adds a mailbox when the payee shares none.
import 'package:epic_wallet/src/connection_state.dart' show nodeSettleProvider;
import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/epic1/no_shared_dialog.dart';
import 'package:epic_wallet/src/desktop/screens/epic1/send_link.dart' show Epic1SendPage;
import 'package:epic_wallet/src/desktop/screens/settings/prefs.dart' show settingsPrefsProvider;
import 'package:epic_wallet/src/desktop/screens/settings/settings_mailboxes.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/send_screen.dart' show SendArgs;
import 'package:epic_wallet/src/desktop/screens/wallet/contacts_screen.dart' show ContactsArgs;
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/epic1.dart' show FakeEpic1, MailboxHealth, MailboxProbe, mailboxKey;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart' show Epic1Via, TxDelivery, WalletError, WalletErrorKind;
import 'package:epic_wallet/src/payment_prefs.dart' show PaymentPrefs, ReceiveCode;
import 'package:epic_wallet/src/settings_file/host_settings.dart' show HostSettings, hostSettings;
import 'package:epic_wallet/src/ui/epic1/epic1_sealed.dart' show epic1SealedKey;
import 'package:epic_wallet/src/ui/theme/epic1_mark.dart' show Epic1Text;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'review_password.dart';

final _l = englishStrings;

/// The text [s] on stage: plain, or drawn with the epic1 wordmark in place of the word.
Finder _say(String s) => find.byWidgetPredicate((w) => (w is Text && w.data == s) || (w is Epic1Text && w.text == s));

const _address = 'epic1qtestlink0000000000000000000000000000';
const _link = 'epic:$_address?amount=150000000';
const _openLink = 'epic:$_address?epicbox=relay.example.invalid';

/// The mock wallet with one epic1 payment in the list once [e1State] is set (the fake's first
/// payment is tx 1).
class _Wallet extends MockDeskWallet {
  _Wallet() : super(delay: Duration.zero) {
    // The payment these tests pay is the one [transactions] lists below, under the fake's id.
    epic1Fake.onPaid = null;
  }

  TxState? e1State;

  /// Nothing took that payment ([Tx.undelivered]).
  bool e1Undelivered = false;

  /// How often the list was read again ([relist]).
  int relisted = 0;

  @override
  Future<void> relist() {
    relisted++;
    return super.relist();
  }

  /// That payment was sealed ([Tx.sealed]).
  bool e1Sealed = false;

  @override
  Future<List<Tx>> transactions() async {
    final all = await super.transactions();
    final s = e1State;
    return [
      if (s != null)
        Tx(id: 1, slateId: '00000000-0000-4000-8000-000000000002', direction: TxDirection.sent, state: s, method: TxMethod.epicbox, amount: 150000000, fee: 7000000, cancellable: s == TxState.waitingRecipient, created: DateTime(2026, 11, 9), sealed: e1Sealed, canSendAgain: e1Undelivered, openDelivery: e1Undelivered ? TxDelivery.failed : null),
      ...all,
    ];
  }
}

late ProviderContainer _container;
late _Wallet _wallet;

/// Opens [route]; epic1 is on as it is by default, unless [epic1] is false (switched off in the
/// payment settings). [mailboxes] sets up the fake's mailbox list over the default ones.
Future<void> _open(WidgetTester tester, DeskRoute route, {Object? arg, bool epic1 = true, Contact? select, void Function(FakeEpic1 f)? mailboxes}) async {
  tester.view.physicalSize = const Size(1280, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _wallet = _Wallet();
  // The wallet's mailbox list, set before anything reads it.
  mailboxes?.call(_wallet.epic1Fake..mailboxShipped = _shipped);
  _container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(_wallet), nodeSettleProvider.overrideWithValue(Duration.zero)], retry: (_, _) => null);
  addTearDown(_container.dispose);
  await tester.runAsync(() async {
    final n = _container.read(deskProvider.notifier);
    await n.refresh();
    final st = _container.read(deskProvider).settings;
    await n.saveSettings(st.copyWith(tourSeen: true, payments: st.payments.copyWith(epic1: epic1)));
    // A contact to open on its page.
    if (select != null) {
      await n.saveContact(select);
      await n.refresh();
      arg = ContactsArgs(selectedId: _container.read(deskProvider).contacts!.firstWhere((c) => c.name == select.name).id);
    }
  });
  _container.read(deskNavProvider.notifier).reset(route, arg);
  await tester.pumpWidget(UncontrolledProviderScope(container: _container, child: const DeskApp()));
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> _tap(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await _settle(tester);
}

/// Pastes the epic1 link into the classic Send form's To field (one change of 8 or more
/// characters is a paste).
Future<void> _pasteLink(WidgetTester tester, [String link = _link]) async {
  await tester.enterText(find.byType(EditableText).first, link);
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
  await _settle(tester);
}

/// The address in the recipient's row of the epic1 page, once the link is read.
String _recipient(WidgetTester tester) =>
    tester.widget<Epic1ShortAddress>(find.descendant(of: find.byKey(const ValueKey('e1-recipient')), matching: find.byType(Epic1ShortAddress))).address;

/// The review's Send, after the wallet's password ([password]) is typed: every send asks it.
Future<void> _confirm(WidgetTester tester, [String password = 'secret-pass']) async {
  await tester.enterText(find.descendant(of: find.byKey(const ValueKey('e1-password')), matching: find.byType(EditableText)), password);
  await tester.pump();
  await _tap(tester, 'e1-send');
}

/// Send with [_link] pasted, read, reviewed and paid: the payment waits for its answer.
Future<void> _pay(WidgetTester tester) async {
  await _open(tester, DeskRoute.send);
  await _pasteLink(tester);
  await _tap(tester, 'e1-review');
  _wallet.e1State = TxState.waitingRecipient;
  await _confirm(tester);
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  await _settle(tester);
}

/// The payment's row becomes [state] and the wallet's list is read again.
Future<void> _become(WidgetTester tester, TxState state) async {
  _wallet.e1State = state;
  await tester.runAsync(() => _container.read(deskProvider.notifier).refresh());
  await _settle(tester);
}

/// The default mailboxes of the test settings.
List<String> get _shipped => hostSettings.config.mailboxesShipped;

final _sent = find.byKey(const ValueKey('payment-sent'));

/// [text] on the modal's status line.
Finder _now(String text) => find.descendant(of: find.byKey(const ValueKey('payment-sent-now')), matching: find.text(text));

/// Send's start is on stage: the classic form, its To empty and focused.
void _expectStart(WidgetTester tester) {
  expect(find.byType(Epic1SendPage), findsNothing);
  final to = tester.widget<EditableText>(find.byType(EditableText).first);
  expect(to.controller.text, isEmpty);
  expect(to.focusNode.hasFocus, isTrue);
}

Finder _field(String key) => find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(EditableText));

/// The text in the field under [key].
String _text(WidgetTester tester, String key) => tester.widget<EditableText>(_field(key)).controller.text;

bool _switchOn(WidgetTester tester) => tester.widget<ESwitch>(find.byKey(const ValueKey('st-offer-epic1'))).value;

bool _saved(bool Function(PaymentPrefs p) read) => read(_container.read(deskProvider).settings.payments);

void main() {
  // Settings rows write the settings: each test starts from the same ones.
  late HostSettings saved;
  setUp(() => saved = hostSettings);
  tearDown(() => hostSettings = saved);

  group('Settings › Payments', () {
    testWidgets('the epic1 row follows Epicbox and is on by default', (tester) async {
      await _open(tester, DeskRoute.settingsReceiving);
      expect(find.byKey(const ValueKey('st-method-epic1')), findsOneWidget);
      expect(_say(_l.deskE1SetSwitch), findsWidgets);
      expect(_switchOn(tester), isTrue);
      // The old exclusive mode is gone.
      expect(find.byKey(const ValueKey('e1-experimental')), findsNothing);
      expect(find.byKey(const ValueKey('e1-applies')), findsNothing);
      expect(find.byKey(const ValueKey('e1-lock-now')), findsNothing);
    });

    testWidgets('turning it off needs no confirm and no relock', (tester) async {
      await _open(tester, DeskRoute.settingsReceiving);
      await _tap(tester, 'st-offer-epic1');
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await _settle(tester);
      expect(find.byKey(const ValueKey('e1-turn-on-dialog')), findsNothing);
      expect(_saved((p) => p.epic1), isFalse);
      expect(_container.read(deskEpic1OnProvider), isFalse);
      expect(_switchOn(tester), isFalse);

      await _tap(tester, 'st-offer-epic1');
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await _settle(tester);
      expect(_saved((p) => p.epic1), isTrue);
      expect(_container.read(deskEpic1OnProvider), isTrue);
    });

    testWidgets('off: the row shows the switch off', (tester) async {
      await _open(tester, DeskRoute.settingsReceiving, epic1: false);
      expect(_switchOn(tester), isFalse);
    });
  });

  group('Receive', () {
    /// Receive with the public link read.
    Future<void> openReceive(WidgetTester tester) async {
      await _open(tester, DeskRoute.receive);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await _settle(tester);
    }

    /// The code the epic1 panel draws.
    EQr e1Code(WidgetTester tester) => tester.widget<EQr>(find.descendant(of: find.byKey(const ValueKey('rx-qr-image-epic1')), matching: find.byType(EQr)));

    testWidgets('the epic1 panel comes first; the Legacy Epicbox address sits beside it in one row and In person among the other ways', (tester) async {
      await openReceive(tester);
      expect(find.byKey(const ValueKey('e1-receive-panel')), findsOneWidget);
      expect(find.byKey(const ValueKey('rx-qr-image-epic1')), findsOneWidget);
      expect(find.byKey(const ValueKey('rx-qr-image-epicbox')), findsNothing);
      expect(find.byKey(const ValueKey('rx-other-code')), findsOneWidget);
      expect(find.byKey(const ValueKey('rx-ask-open')), findsNothing);
      expect(find.byKey(const ValueKey('e1-request-in-person')), findsOneWidget);
      // No link is shown or named before one is asked for: the address is what is handed out.
      expect(find.byKey(const ValueKey('e1-link-text')), findsNothing);
      expect(_say(_l.deskE1PaymentLink), findsNothing);
      expect(_wallet.epic1Fake.calls, isNot(contains('makeLink')), reason: 'no link before Ask for an amount');
    });

    testWidgets('the epic1 address: shown and copied bare; only the code holds the link, as the core\'s upper-case text', (tester) async {
      await openReceive(tester);
      final address = tester.widget<EAddress>(find.byKey(const ValueKey('rx-epic1-address'))).address;
      expect(address, startsWith('epic1'));
      final code = e1Code(tester);
      expect(code.copyText, address);
      expect(code.data, 'epic:$address'.toUpperCase());
      final copy = tester.widget<ECopyButton>(find.byKey(const ValueKey('e1-copy-link')));
      expect(copy.text, address);
      expect(copy.label, _l.deskTxCopyAddress);
    });

    testWidgets('Ask for an amount makes a request link in place; Clear goes back to the payment link', (tester) async {
      await openReceive(tester);
      final address = tester.widget<EAddress>(find.byKey(const ValueKey('rx-epic1-address'))).address;
      await _tap(tester, 'e1-ask-amount');
      expect(find.byKey(const ValueKey('e1-ask-dialog')), findsOneWidget);
      await tester.enterText(_field('e1-ask-amount-input'), '1.5');
      await tester.enterText(_field('e1-ask-message-input'), 'Lunch');
      await _settle(tester);
      await _tap(tester, 'e1-make-link');
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await _settle(tester);
      expect(find.byKey(const ValueKey('e1-ask-dialog')), findsNothing);
      final want = 'epic:$address?amount=150000000&message=Lunch';
      expect(e1Code(tester).copyText, want);
      expect(tester.widget<ECopyButton>(find.byKey(const ValueKey('e1-copy-link'))).text, want);
      expect(tester.widget<ECopyButton>(find.byKey(const ValueKey('e1-copy-link'))).label, _l.deskE1CopyLink);
      expect(find.byKey(const ValueKey('e1-link-text')), findsOneWidget);
      expect(find.byKey(const ValueKey('e1-link-asks')), findsOneWidget);
      expect(find.text('Lunch'), findsOneWidget);
      expect(_say(_l.deskE1RequestLink), findsWidgets);
      // The address stays the bare one.
      expect(tester.widget<EAddress>(find.byKey(const ValueKey('rx-epic1-address'))).address, address);

      await _tap(tester, 'e1-any-amount');
      expect(find.byKey(const ValueKey('e1-link-asks')), findsNothing);
      expect(e1Code(tester).copyText, address);
    });

    testWidgets('Ask for an amount: a message the core refuses shows under the message field', (tester) async {
      await openReceive(tester);
      await _tap(tester, 'e1-ask-amount');
      await tester.enterText(_field('e1-ask-message-input'), 'Lunch');
      await _settle(tester);
      _wallet.epic1Fake.failNext = const WalletError(kind: WalletErrorKind.epic1MessageInvalid, message: 'bad message');
      await _tap(tester, 'e1-make-link');
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await _settle(tester);
      expect(find.byKey(const ValueKey('e1-ask-dialog')), findsOneWidget);
      expect(find.text(_l.deskE1ErrMessageInvalid), findsOneWidget);
      expect(find.byKey(const ValueKey('e1-link-asks')), findsNothing);
    });

    // The swap itself, both controls and the layout: test/desktop/receive_code_test.dart.
    testWidgets('Show QR code puts the Epicbox address in the card; a reopened Receive keeps it, and the way back', (tester) async {
      await openReceive(tester);
      expect(find.descendant(of: find.byKey(const ValueKey('rx-panel-epicbox')), matching: find.byKey(const ValueKey('rx-show-code'))), findsOneWidget);
      await _tap(tester, 'rx-show-code');
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await _settle(tester);
      expect(find.byKey(const ValueKey('rx-qr-image-epicbox')), findsOneWidget);
      expect(find.byKey(const ValueKey('e1-receive-panel')), findsNothing);
      expect(find.byKey(const ValueKey('rx-ask-open')), findsOneWidget);
      // The other ways stay: the epic1 address leads them, In person after it.
      expect(find.descendant(of: find.byKey(const ValueKey('rx-panel-epic1')), matching: find.text(_l.receiveEpic1Label)), findsOneWidget);
      expect(find.byKey(const ValueKey('e1-other-ways')), findsOneWidget);
      expect(_container.read(deskProvider).settings.receiveCode, ReceiveCode.epicbox);

      // Another tab and back: a new page, the same address.
      _container.read(deskNavProvider.notifier).reset(DeskRoute.send);
      await _settle(tester);
      _container.read(deskNavProvider.notifier).reset(DeskRoute.receive);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await _settle(tester);
      expect(find.byKey(const ValueKey('rx-qr-image-epicbox')), findsOneWidget);
      expect(find.byKey(const ValueKey('e1-receive-panel')), findsNothing);

      await _tap(tester, 'rx-show-code');
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await _settle(tester);
      expect(find.byKey(const ValueKey('e1-receive-panel')), findsOneWidget);
      expect(find.byKey(const ValueKey('rx-qr-image-epicbox')), findsNothing);
      expect(_container.read(deskProvider).settings.receiveCode, ReceiveCode.epic1);
    });

    testWidgets('off: no epic1 panel, the classic page as it was', (tester) async {
      await _open(tester, DeskRoute.receive, epic1: false);
      expect(find.byKey(const ValueKey('e1-receive-panel')), findsNothing);
      expect(find.byKey(const ValueKey('e1-other-ways')), findsNothing);
      expect(find.byKey(const ValueKey('rx-ask-open')), findsOneWidget);
    });

    testWidgets('switched off in Settings: the panel is gone at once', (tester) async {
      await _open(tester, DeskRoute.settingsReceiving);
      await _tap(tester, 'st-offer-epic1');
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await _settle(tester);
      _container.read(deskNavProvider.notifier).reset(DeskRoute.receive);
      await _settle(tester);
      expect(find.byKey(const ValueKey('e1-receive-panel')), findsNothing);
      expect(find.byKey(const ValueKey('rx-ask-open')), findsOneWidget);
    });
  });

  group('Send', () {
    testWidgets('Touch ID or Windows Hello confirms the payment', (tester) async {
      await _open(tester, DeskRoute.send);
      await _pasteLink(tester);
      await _tap(tester, 'e1-review');
      payByBiometric(tester, 'wrong');
      await _settle(tester);
      expect(_wallet.epic1Fake.calls, isNot(contains('payLink')));
      _wallet.e1State = TxState.waitingRecipient;
      payByBiometric(tester);
      await _settle(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await _settle(tester);
      expect(_wallet.epic1Fake.calls, contains('payLink'));
    });

    testWidgets('an epic1 link pasted into the classic form fills the amount, reviews, then the modal over the waiting page', (tester) async {
      await _open(tester, DeskRoute.send);
      // The classic form is the start.
      expect(find.byKey(const ValueKey('e1-send-form')), findsNothing);
      await _pasteLink(tester);
      expect(find.byKey(const ValueKey('e1-send-form')), findsOneWidget);
      expect(_text(tester, 'e1-amount'), '1.5');

      // The review: to whom, as a request link, and the amount.
      await _tap(tester, 'e1-review');
      expect(find.byKey(const ValueKey('e1-review-panel')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const ValueKey('e1-review-panel')), matching: _say(_l.deskE1RequestLink)), findsOneWidget);

      // The wallet's password, as on every send: Send waits for it, and a wrong one pays nothing.
      expect(find.descendant(of: find.byKey(const ValueKey('e1-review-panel')), matching: find.text(_l.deskSendPassword)), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('e1-send')));
      await _settle(tester);
      await _confirm(tester, 'wrong');
      expect(find.text(_l.deskSendWrongPassword), findsOneWidget);
      expect(find.byKey(const ValueKey('e1-review-panel')), findsOneWidget);
      expect(_wallet.epic1Fake.calls, isNot(contains('payLink')));

      _wallet.e1State = TxState.waitingRecipient;
      await _confirm(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await _settle(tester);
      expect(_wallet.epic1Fake.calls, contains('payLink'));
      expect(_sent, findsOneWidget);
      expect(find.text(_l.deskPaySentTitle), findsOneWidget);
      expect(find.descendant(of: _sent, matching: find.text(_l.deskE1RequestLink)), findsOneWidget);
      expect(_now(_l.deskPaySentWaiting), findsOneWidget);
      // Under the modal the page waits, with its ways out.
      expect(find.byKey(const ValueKey('e1-waiting')), findsOneWidget);
      expect(find.text(_l.deskE1Waiting), findsWidgets);
      expect(find.byKey(const ValueKey('e1-waiting-done')), findsOneWidget);
      expect(find.byKey(const ValueKey('e1-cancel-unlock')), findsOneWidget);

      // Answered: the modal's line moves on and the page has nothing left to wait for.
      await _become(tester, TxState.posted);
      expect(_now(_l.deskPaySentPosted), findsOneWidget);
      expect(find.byKey(const ValueKey('e1-waiting')), findsNothing);

      // Done closes the modal and Send is at its start, the classic form.
      await _tap(tester, 'payment-sent-done');
      expect(_sent, findsNothing);
      _expectStart(tester);
    });

    testWidgets('a link with a web address reviews with no server row and pays', (tester) async {
      await _open(tester, DeskRoute.send);
      _wallet.epic1Fake.linkHttpHost = 'pay.example.invalid';
      await _pasteLink(tester);
      await _tap(tester, 'e1-review');
      expect(find.text('pay.example.invalid'), findsNothing);

      _wallet.e1State = TxState.waitingRecipient;
      await _confirm(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await _settle(tester);
      expect(_wallet.epic1Fake.calls, contains('payLink'));
      expect(_sent, findsOneWidget);
      expect(find.byKey(const ValueKey('e1-waiting')), findsOneWidget);
    });

    for (final bare in [_address, 'EPIC:${_address.toUpperCase()}']) {
      testWidgets('a bare epic1 address ($bare) is paid as a link without an amount', (tester) async {
        await _open(tester, DeskRoute.send);
        BigInt? paid;
        _wallet.epic1Fake.onPaid = (_, amount) {
          paid = amount;
          return 1;
        };
        await _pasteLink(tester, bare);
        expect(_recipient(tester), _address);
        await tester.enterText(_field('e1-amount'), '2');
        await _settle(tester);
        await _tap(tester, 'e1-review');
        _wallet.e1State = TxState.waitingRecipient;
        await _confirm(tester);
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await _settle(tester);
        expect(_wallet.epic1Fake.calls, contains('payLink'));
        expect(paid, BigInt.from(200000000));
        expect(find.byKey(const ValueKey('e1-waiting')), findsOneWidget);
      });
    }

    testWidgets('no server took the payment: not delivered, never Sent, before and after it is listed', (tester) async {
      await _open(tester, DeskRoute.send);
      await _pasteLink(tester);
      await _tap(tester, 'e1-review');
      _wallet
        ..epic1Fake.payDelivered = false
        ..e1Undelivered = true;
      await _confirm(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await _settle(tester);
      expect(_wallet.relisted, 1, reason: 'the payment is listed at once');
      final card = find.byKey(const ValueKey('e1-waiting'));
      void undelivered(String word) {
        expect(find.descendant(of: _sent, matching: find.text(word)), findsWidgets);
        expect(find.descendant(of: card, matching: find.text(word)), findsWidgets);
        expect(find.descendant(of: card, matching: find.text(_l.txDetailsNotDeliveredBody)), findsOneWidget);
        expect(find.text(_l.deskPaySentTitle), findsNothing);
        expect(find.text(_l.deskE1Waiting), findsNothing);
      }

      // No row yet: only no answer from a server is known.
      undelivered(_l.deskTxSendUnconfirmed);
      await _become(tester, TxState.waitingRecipient);
      undelivered(_l.txStatusNotDelivered);
      await _become(tester, TxState.cancelled);
      expect(find.descendant(of: _sent, matching: find.text(_l.deskE1Cancelled)), findsOneWidget);
      expect(find.text(_l.deskPaySentTitle), findsNothing);
      await _become(tester, TxState.waitingRecipient);
      await _tap(tester, 'payment-sent-done');
      await _tap(tester, 'e1-waiting-view');
      expect(_container.read(deskNavProvider).route, DeskRoute.activity);
      expect(_container.read(deskNavProvider).arg, 1);
    });

    testWidgets('the modal\'s line follows the payment to Completed', (tester) async {
      await _pay(tester);
      expect(_now(_l.deskPaySentWaiting), findsOneWidget);
      expect(find.descendant(of: _sent, matching: find.byType(ESpinner)), findsOneWidget);

      await _become(tester, TxState.confirming);
      expect(_now(_l.deskPaySentPosted), findsOneWidget, reason: 'no block has it yet');

      await _become(tester, TxState.confirmed);
      expect(_now(_l.deskTxStepSpendable), findsOneWidget);
      expect(find.descendant(of: _sent, matching: find.byType(ESpinner)), findsNothing);
      expect(find.descendant(of: _sent, matching: find.byIcon(EIcons.check)), findsOneWidget);
    });

    testWidgets('the modal shows the seal only for a sealed payment', (tester) async {
      await _pay(tester);
      expect(find.descendant(of: _sent, matching: find.byKey(epic1SealedKey)), findsNothing);
      _wallet.e1Sealed = true;
      await _become(tester, TxState.waitingRecipient);
      expect(find.descendant(of: _sent, matching: find.byKey(epic1SealedKey)), findsOneWidget);
    });

    testWidgets('View in Activity opens the payment there', (tester) async {
      await _pay(tester);
      await _tap(tester, 'payment-sent-activity');
      expect(_sent, findsNothing);
      final at = _container.read(deskNavProvider);
      expect(at.route, DeskRoute.activity);
      expect(at.arg, 1);
    });

    testWidgets('answered under the open modal, View in Activity still goes to Activity', (tester) async {
      await _pay(tester);
      await _become(tester, TxState.posted);
      await _tap(tester, 'payment-sent-activity');
      expect(_container.read(deskNavProvider).route, DeskRoute.activity);
    });

    testWidgets('with the modal closed the page waits, then a toast says Payment sent at Send\'s start', (tester) async {
      await _pay(tester);
      await _tap(tester, 'payment-sent-done');
      expect(_sent, findsNothing);
      expect(find.byKey(const ValueKey('e1-waiting')), findsOneWidget);
      expect(find.byKey(const ValueKey('e1-waiting-done')), findsOneWidget);
      expect(find.byKey(const ValueKey('e1-cancel-unlock')), findsOneWidget);

      await _become(tester, TxState.posted);
      expect(find.text(_l.deskPaySentTitle), findsOneWidget);
      _expectStart(tester);
    });

    testWidgets('a cancelled payment keeps its card, and the modal says so', (tester) async {
      await _pay(tester);
      await _become(tester, TxState.cancelled);
      expect(_now(_l.deskTxStatusCancelledReturned), findsOneWidget);
      await _tap(tester, 'payment-sent-done');
      expect(find.byKey(const ValueKey('e1-cancelled')), findsOneWidget);
      await _tap(tester, 'e1-done');
      _expectStart(tester);
    });

    testWidgets('a request link fills amount and message, both editable, and pays what was changed', (tester) async {
      await _open(tester, DeskRoute.send);
      await _pasteLink(tester, '$_link&message=Quest');
      // The recipient's row stands in the field's place.
      expect(find.byKey(const ValueKey('e1-send-to')), findsNothing);
      expect(_recipient(tester), _address);
      expect(find.descendant(of: find.byKey(const ValueKey('e1-recipient')), matching: find.text(_l.deskE1RequestLink)), findsOneWidget);
      expect(find.byKey(const ValueKey('e1-seal')), findsOneWidget);
      expect(_text(tester, 'e1-amount'), '1.5');
      expect(_text(tester, 'e1-link-message'), 'Quest');
      expect(find.text(_l.deskE1FromLink), findsNWidgets(2));
      // An epic1 payment names no route in the summary.
      expect(find.byKey(const ValueKey('send-summary-via')), findsNothing);

      await tester.enterText(_field('e1-amount'), '2');
      await tester.enterText(_field('e1-link-message'), 'Quest two');
      await _settle(tester);
      expect(find.text(_l.deskE1SendLinkAsks(epicTextL(_l, 150000000))), findsOneWidget);
      expect(find.text(_l.deskE1FromLink), findsNothing);
      await _tap(tester, 'e1-review');
      _wallet.e1State = TxState.waitingRecipient;
      await _confirm(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await _settle(tester);
      expect(_wallet.epic1Fake.paid.single, (amount: BigInt.from(200000000), message: 'Quest two'));
      expect(find.byKey(const ValueKey('e1-waiting')), findsOneWidget);
    });

    /// Send with [_link] and [message] read, reviewed and paid, while the wallet's list holds
    /// no default mailbox: the pay fails at once and the step opens.
    Future<void> payWithoutShared(WidgetTester tester, {String message = ''}) async {
      await _pasteLink(tester, message.isEmpty ? _link : '$_link&message=$message');
      await _tap(tester, 'e1-review');
      _wallet.e1State = TxState.waitingRecipient;
      await _confirm(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await _settle(tester);
    }

    Future<void> addPay(WidgetTester tester) async {
      await _tap(tester, 'e1-no-shared-add-pay');
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await _settle(tester);
    }

    testWidgets('no shared mailbox: the step adds a default mailbox and pays again, saying Added', (tester) async {
      await _open(tester, DeskRoute.send, mailboxes: (f) => f
        ..mailboxRemoved = _shipped
        ..mailboxAdded = ['mine.example']);
      final f = _wallet.epic1Fake;
      await payWithoutShared(tester);
      expect(find.byKey(deskNoSharedKey), findsOneWidget);
      expect(f.paid, isEmpty);
      expect(tester.widget<EButton>(find.byKey(deskNoSharedAddPayKey)).onPressed, isNull, reason: 'nothing typed yet');
      for (final h in _shipped) {
        expect(find.byKey(deskNoSharedDefaultKey(h)), findsOneWidget);
      }

      await tester.tap(find.byKey(deskNoSharedDefaultKey(_shipped.first)));
      await _settle(tester);
      expect(_text(tester, 'e1-no-shared-input'), _shipped.first);
      await addPay(tester);
      expect(f.mailboxAdds, [(host: _shipped.first, anyway: false)]);
      expect(hostSettings.mailboxesRemoved, isNot(contains(_shipped.first)), reason: 'the edit is stored');
      expect(find.byKey(deskNoSharedKey), findsNothing);
      expect(f.paid.single.amount, BigInt.from(150000000));
      expect(find.byKey(const ValueKey('e1-waiting')), findsOneWidget);
      expect(find.text(_l.slAdded(_shipped.first)), findsOneWidget);
      _container.read(noticeProvider.notifier).clear();
    });

    testWidgets('no shared mailbox: a refused host and a failed test; Cancel keeps the form; Add anyway and pay', (tester) async {
      await _open(tester, DeskRoute.send, mailboxes: (f) => f
        ..mailboxRemoved = _shipped
        ..mailboxAdded = ['mine.example']
        ..mailboxProbes['theirs.example'] = const MailboxProbe(tls: true, greeting: false, push: false));
      final f = _wallet.epic1Fake;
      await payWithoutShared(tester, message: 'Quest');

      await tester.enterText(_field('e1-no-shared-input'), '192.168.1.20');
      await _settle(tester);
      await addPay(tester);
      expect(find.text(_l.deskMbRefusedLocal), findsOneWidget);
      expect(f.mailboxAdds, isEmpty);

      await tester.enterText(_field('e1-no-shared-input'), 'theirs.example');
      await _settle(tester);
      await addPay(tester);
      expect(find.text(_l.deskMbProbeFailedTitle('theirs.example')), findsOneWidget);
      expect(tester.widget<EButton>(find.byKey(deskNoSharedAddPayKey)).label, _l.deskNsmAddAnywayAndPay);
      expect(f.paid, isEmpty);

      // Cancel: the form with the amount and the message kept; nothing was added.
      await _tap(tester, 'e1-no-shared-cancel');
      expect(find.byKey(deskNoSharedKey), findsNothing);
      expect(_text(tester, 'e1-amount'), '1.5');
      expect(_text(tester, 'e1-link-message'), 'Quest');
      expect(hostSettings.mailboxesAdded, isNot(contains('theirs.example')));

      // Paid again: the step comes back; the failed test taken anyway.
      await _tap(tester, 'e1-review');
      await _confirm(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await _settle(tester);
      expect(find.byKey(deskNoSharedKey), findsOneWidget);
      await tester.enterText(_field('e1-no-shared-input'), 'theirs.example');
      await _settle(tester);
      await addPay(tester);
      await addPay(tester);
      expect(f.mailboxAdds.last, (host: 'theirs.example', anyway: true));
      expect(hostSettings.mailboxesAdded, contains('theirs.example'));
      expect(f.paid.single, (amount: BigInt.from(150000000), message: 'Quest'));
      expect(find.byKey(const ValueKey('e1-waiting')), findsOneWidget);
      _container.read(noticeProvider.notifier).clear();
    });

    testWidgets('a link with no amount and no message is a payment link with empty fields', (tester) async {
      await _open(tester, DeskRoute.send);
      await _pasteLink(tester, _openLink);
      expect(find.descendant(of: find.byKey(const ValueKey('e1-recipient')), matching: find.text(_l.deskE1PaymentLink)), findsOneWidget);
      expect(find.byKey(const ValueKey('e1-seal')), findsOneWidget);
      expect(_text(tester, 'e1-amount'), '');
      expect(_text(tester, 'e1-link-message'), '');
      expect(find.text(_l.deskE1FromLink), findsNothing);
    });

    testWidgets('Send opened with a link shows its recipient, ready to review', (tester) async {
      await _open(tester, DeskRoute.send, arg: const SendArgs(code: _link));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await _settle(tester);
      expect(_recipient(tester), _address);
      expect(_text(tester, 'e1-amount'), '1.5');
      await _tap(tester, 'e1-review');
      expect(find.byKey(const ValueKey('e1-review-panel')), findsOneWidget);
    });

    testWidgets('a link behind https:// is the link', (tester) async {
      await _open(tester, DeskRoute.send, arg: const SendArgs(code: 'https://$_link'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await _settle(tester);
      expect(_recipient(tester), _address);
    });

    testWidgets('To cleared goes back to the classic form; typed empty, the amount stays', (tester) async {
      await _open(tester, DeskRoute.send, arg: const SendArgs(code: _link));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await _settle(tester);
      await _tap(tester, 'e1-clear');
      expect(find.byKey(const ValueKey('e1-send-form')), findsNothing);
      expect(find.byKey(const ValueKey('e1-review')), findsNothing);

      // A link the wallet cannot read stays in To, with the amount field beside it.
      const open = 'epic:epic1qtestlink0000000000000000000000000000';
      _wallet.epic1Fake.failNext = const WalletError(kind: WalletErrorKind.notAnEpic1Link, message: 'not an epic1 link');
      _container.read(deskNavProvider.notifier).reset(DeskRoute.send, const SendArgs(code: open));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await _settle(tester);
      await tester.enterText(_field('e1-amount'), '2,5');
      await tester.enterText(_field('e1-send-to'), '');
      await _settle(tester);
      expect(find.byKey(const ValueKey('e1-send-form')), findsNothing);
      expect(find.byWidgetPredicate((w) => w is EditableText && w.controller.text == '2,5'), findsOneWidget);
    });

    testWidgets('an amount from Home opens the classic Send with it', (tester) async {
      await _open(tester, DeskRoute.send, arg: const SendArgs(amount: '12,5'));
      expect(find.byKey(const ValueKey('e1-send-form')), findsNothing);
      expect(find.byWidgetPredicate((w) => w is EditableText && w.controller.text == '12,5'), findsOneWidget);
    });

    testWidgets('a classic address and an epic1 link in one session: each opens its own flow', (tester) async {
      await _open(tester, DeskRoute.send);
      final anna = _container.read(deskProvider).contacts!.firstWhere((c) => c.id == 'c1');
      await tester.enterText(find.byType(EditableText).first, anna.address);
      await _settle(tester);
      // The classic address stays in the classic form, with no mode line.
      expect(find.byKey(const ValueKey('e1-send-form')), findsNothing);
      expect(find.byKey(const ValueKey('e1-mode-dialog')), findsNothing);

      _container.read(deskNavProvider.notifier).reset(DeskRoute.send, const SendArgs(code: _link));
      await _settle(tester);
      expect(find.byKey(const ValueKey('e1-send-form')), findsOneWidget);
    });

    testWidgets('epic1 off: a link stops with the off line and its Settings action', (tester) async {
      await _open(tester, DeskRoute.send, epic1: false);
      await _pasteLink(tester);
      expect(find.byKey(const ValueKey('e1-send-form')), findsNothing);
      expect(find.byKey(const ValueKey('e1-mode-dialog')), findsOneWidget);
      expect(_say(_l.netBlockMethodOff(_l.deskE1SetSwitch)), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('e1-mode-settings')));
      await _settle(tester);
      expect(_container.read(deskNavProvider).route, DeskRoute.settingsReceiving);
      expect(_container.read(settingsPrefsProvider).jump, isNotNull);
    });

    /// Types the link into the classic form's To a few characters at a time, then leaves the field.
    Future<void> typeAndLeave(WidgetTester tester) async {
      final to = find.byType(EditableText).first;
      for (var n = 7; n < _link.length + 7; n += 7) {
        await tester.enterText(to, _link.substring(0, n > _link.length ? _link.length : n));
        await tester.pump();
      }
      expect(find.byKey(const ValueKey('e1-send-form')), findsNothing);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await _settle(tester);
    }

    testWidgets('a link typed into the classic form is read once To is left', (tester) async {
      await _open(tester, DeskRoute.send);
      await typeAndLeave(tester);
      expect(find.byKey(const ValueKey('e1-send-form')), findsOneWidget);
    });

    testWidgets('the typed link cleared on the epic1 form: the classic form is empty, To focused', (tester) async {
      await _open(tester, DeskRoute.send);
      await typeAndLeave(tester);
      await _tap(tester, 'e1-clear');
      expect(find.byKey(const ValueKey('e1-send-form')), findsNothing);
      final to = tester.widget<EditableText>(find.byType(EditableText).first);
      expect(to.controller.text, isEmpty);
      expect(to.focusNode.hasFocus, isTrue);
    });

    testWidgets('epic1 off: a typed link gets the off line under To', (tester) async {
      await _open(tester, DeskRoute.send, epic1: false);
      await typeAndLeave(tester);
      expect(find.byKey(const ValueKey('e1-send-form')), findsNothing);
      expect(find.byKey(const ValueKey('e1-mode-dialog')), findsNothing);
      expect(_say(_l.netBlockMethodOff(_l.deskE1SetSwitch)), findsOneWidget);
    });

    testWidgets('epic1 off: a classic address is not stopped by it', (tester) async {
      await _open(tester, DeskRoute.send, epic1: false);
      final anna = _container.read(deskProvider).contacts!.firstWhere((c) => c.id == 'c1');
      await tester.enterText(find.byType(EditableText).first, anna.address);
      await _settle(tester);
      expect(find.byKey(const ValueKey('e1-mode-dialog')), findsNothing);
    });
  });

  group('Mailboxes', () {
    /// Settings › Network & privacy at its Mailboxes group.
    Future<void> openMailboxes(WidgetTester tester, void Function(FakeEpic1 f) mailboxes) async {
      await _open(tester, DeskRoute.settingsPrivacy, mailboxes: mailboxes);
      await tester.ensureVisible(find.byKey(deskMailboxesKey));
      await _settle(tester);
    }

    Finder row(String host, String text) => find.descendant(of: find.byKey(deskMailboxesRowKey(host)), matching: find.text(text));

    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(_field('mailboxes-field'), text);
      await _settle(tester);
    }

    Future<void> tapRun(WidgetTester tester, String key) async {
      await _tap(tester, key);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await _settle(tester);
    }

    testWidgets('each mailbox shows where it comes from and how it answers; a failing one stays listed', (tester) async {
      await openMailboxes(tester, (f) => f
        ..mailboxAdded = ['mine.example']
        ..mailboxHealth[mailboxKey(_shipped[0])] = MailboxHealth(push: true, lastSuccess: DateTime.now())
        ..mailboxHealth[mailboxKey(_shipped[1])] = const MailboxHealth(failures: 3, lastError: 'timed out'));
      expect(row(_shipped[0], _l.deskSlDefault), findsOneWidget);
      expect(row(_shipped[0], _l.deskMbStateOk), findsOneWidget);
      expect(row('epicmail.net.invalid', _l.deskMbStateDown(3)), findsOneWidget);
      expect(find.text('timed out'), findsNothing);
      expect(row(_shipped[2], _l.deskMbStateConnecting), findsOneWidget);
      expect(row('mine.example', _l.slAddedByYou), findsOneWidget);
      expect(find.text(_l.deskMbCount(_shipped.length + 1)), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is EInfoHint && w.label == _l.deskMbHelpSem), findsOneWidget);
    });

    testWidgets('add: a typed host is tested, added and stored; a failed test asks before Add anyway; local is refused', (tester) async {
      await openMailboxes(tester, (f) => f.mailboxProbes['bad.example'] = const MailboxProbe(tls: false, greeting: false, push: false));
      final f = _wallet.epic1Fake;

      await type(tester, 'good.example');
      await tapRun(tester, 'mailboxes-add');
      expect(f.mailboxAdds.single, (host: 'good.example', anyway: false));
      expect(hostSettings.mailboxesAdded, ['good.example']);
      expect(find.byKey(deskMailboxesRowKey('good.example')), findsOneWidget);
      expect(find.text(_l.slAdded('good.example')), findsOneWidget);

      await type(tester, 'bad.example');
      await tapRun(tester, 'mailboxes-add');
      expect(find.text(_l.deskMbProbeFailedTitle('bad.example')), findsOneWidget);
      expect(find.byKey(deskMailboxesRowKey('bad.example')), findsNothing);
      expect(hostSettings.mailboxesAdded, ['good.example']);
      await tapRun(tester, 'mailboxes-add-anyway');
      expect(f.mailboxAdds.last, (host: 'bad.example', anyway: true));
      expect(hostSettings.mailboxesAdded, ['good.example', 'bad.example']);

      await type(tester, '127.0.0.1');
      await tapRun(tester, 'mailboxes-add');
      expect(find.byKey(deskMailboxesRefusalKey), findsOneWidget);
      expect(find.text(_l.deskMbRefusedLocal), findsOneWidget);
      // Refused before the call: no third add.
      expect(f.mailboxAdds, hasLength(3));
    });

    testWidgets('remove stores the edit; Reset to defaults clears the edits', (tester) async {
      await openMailboxes(tester, (f) => f.mailboxAdded = ['mine.example']);
      await tapRun(tester, 'mailboxes-remove-${mailboxKey(_shipped[0])}');
      expect(find.byKey(deskMailboxesRowKey(_shipped[0])), findsNothing);
      expect(hostSettings.mailboxesRemoved, [_shipped[0]]);
      expect(find.text(_l.slRemoved(_shipped[0])), findsOneWidget);

      await tapRun(tester, 'mailboxes-reset');
      expect(hostSettings.mailboxesAdded, isEmpty);
      expect(hostSettings.mailboxesRemoved, isEmpty);
      expect(find.byKey(deskMailboxesRowKey(_shipped[0])), findsOneWidget);
      expect(find.byKey(deskMailboxesRowKey('mine.example')), findsNothing);
      _container.read(noticeProvider.notifier).clear();
    });

    void allDown(FakeEpic1 f) {
      for (final h in _shipped) {
        f.mailboxHealth[mailboxKey(h)] = const MailboxHealth(failures: 2);
      }
    }

    testWidgets('none reachable: Overview warns, and its Mailboxes opens the list', (tester) async {
      await _open(tester, DeskRoute.overview, mailboxes: allDown);
      expect(find.byKey(const ValueKey('overview-notice-no-mailbox')), findsOneWidget);
      await tester.tap(find.descendant(of: find.byKey(const ValueKey('overview-notice-no-mailbox')), matching: find.text(_l.deskMbTitle)));
      await _settle(tester);
      expect(_container.read(deskNavProvider).route, DeskRoute.settingsPrivacy);
      expect(find.byKey(deskMailboxesKey), findsOneWidget);
    });

    testWidgets('none reachable: Receive says so, and Mailboxes opens the list', (tester) async {
      await _open(tester, DeskRoute.receive, mailboxes: allDown);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await _settle(tester);
      expect(find.text(_l.deskRecvNoMailbox), findsWidgets);
      await _tap(tester, 'e1-mailboxes');
      expect(_container.read(deskNavProvider).route, DeskRoute.settingsPrivacy);
    });

    testWidgets('one mailbox answering: no warning on Overview', (tester) async {
      await _open(tester, DeskRoute.overview, mailboxes: (f) {
        allDown(f);
        f.mailboxHealth[mailboxKey(_shipped[0])] = MailboxHealth(push: true, lastSuccess: DateTime.now());
      });
      expect(find.byKey(const ValueKey('overview-notice-no-mailbox')), findsNothing);
      // All connections, Tor off: nothing waits for Tor.
      expect(find.byKey(const ValueKey('overview-notice-waiting-for-tor')), findsNothing);
    });
  });

  group('Contacts', () {
    testWidgets('the picker and the contact page carry no Classic only mark; Send works', (tester) async {
      await _open(tester, DeskRoute.contacts, arg: const ContactsArgs(selectedId: 'c1'));
      expect(find.byKey(const ValueKey('e1-contact-classic-only')), findsNothing);
      expect(tester.widget<EButton>(find.byKey(const ValueKey('contact-send'))).onPressed, isNotNull);
    });

    testWidgets('a contact with only an epic1 link is paid through it; off, it has no way to pay', (tester) async {
      await _open(tester, DeskRoute.contacts, select: Contact(id: '', name: 'Link Only', epic1: _link));
      final id = (_container.read(deskNavProvider).arg as ContactsArgs).selectedId;
      expect(find.byKey(const ValueKey('contact-no-address')), findsNothing);
      expect(tester.widget<EButton>(find.byKey(const ValueKey('contact-send'))).onPressed, isNotNull);
      await _tap(tester, 'contact-send');
      expect(find.byKey(const ValueKey('e1-send-form')), findsOneWidget);
      expect(_recipient(tester), _address);

      await tester.runAsync(() async {
        final n = _container.read(deskProvider.notifier);
        final st = _container.read(deskProvider).settings;
        await n.saveSettings(st.copyWith(payments: st.payments.copyWith(epic1: false)));
      });
      _container.read(deskNavProvider.notifier).reset(DeskRoute.contacts, ContactsArgs(selectedId: id));
      await _settle(tester);
      expect(find.byKey(const ValueKey('contact-no-address')), findsOneWidget);
      expect(tester.widget<EButton>(find.byKey(const ValueKey('contact-send'))).onPressed, isNull);
    });
  });

  group('The mock wallet', () {
    test('lists a paid link as a payment waiting for the recipient', () async {
      final w = MockDeskWallet(delay: Duration.zero);
      final before = (await w.transactions()).length;
      final p = await w.epic1Fake.payLink(link: _link, minimumConfirmations: BigInt.from(10));
      final txs = await w.transactions();
      expect(txs.length, before + 1);
      final tx = txs.firstWhere((t) => t.id == p.txId);
      expect(tx.slateId, p.slateId);
      expect(tx.epic1Via, Epic1Via.link);
      expect(tx.state, TxState.waitingRecipient);
      expect(tx.amount, 150000000);
    });
  });
}
