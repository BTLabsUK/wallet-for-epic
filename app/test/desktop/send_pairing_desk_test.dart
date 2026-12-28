// SPDX-License-Identifier: Apache-2.0
// Send to a contact that has only a pairing, on the desktop (DESIGN 1.3): the picker lists it
// with "Through Zoe's pairing", Send shows the pairing card and the mailbox readout, the review
// names the contact through the pairing and no address, and the send goes through the mailbox.
// A contact that moved relay in the last 30 days gives the date in the readout.
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/pairing_state.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/contact_picker.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/send_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show appLocalizationsDelegates, englishStrings, localDayMonth;
import 'package:epic_wallet/src/models.dart' show PairingState;
import 'package:epic_wallet/src/payment_refusals.dart';
import 'package:epic_wallet/src/ui/epic1/epic1_sealed.dart' show epic1SealedKey;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'review_password.dart';


final _l = englishStrings;

class _Wallet extends MockDeskWallet {
  _Wallet() : super(delay: Duration.zero);

  final List<SendRequest> sent = [];

  /// A send through a pairing fails (the mailbox did not take it).
  bool failPairing = false;

  /// The slates of the payments sent through a pairing.
  final Set<String> _paired = {};

  /// Payments listed before the mock's own.
  List<Tx> open = const [];

  @override
  Future<SendResult> send(SendRequest request) async {
    sent.add(request);
    if (failPairing && request.pairingId != null) return const SendFailed('No answer through the pairing.');
    final result = await super.send(request);
    if (request.pairingId != null && result is SendDone) _paired.add(result.tx.slateId);
    return result;
  }

  /// As the core lists it: a payment sent through a pairing is sealed.
  @override
  Future<List<Tx>> transactions() async => [
    ...open,
    for (final t in await super.transactions())
      if (_paired.contains(t.slateId))
        Tx(id: t.id, slateId: t.slateId, direction: t.direction, state: t.state, method: t.method, amount: t.amount, fee: t.fee, created: t.created, cancellable: t.cancellable, sealed: true)
      else
        t,
  ];
}

/// Anna's pairing takes no payments.
class _RefusesAnna implements PaymentRefusals {
  @override
  bool refusesPayments({String? pairingId, String? address}) => pairingId == mockAnnaPairing;

  @override
  String? refusedName({String? pairingId, String? address}) => refusesPayments(pairingId: pairingId, address: address) ? 'Anna' : null;
}

void main() {
  late _Wallet wallet;
  late ProviderContainer container;

  setUp(() {
    wallet = _Wallet();
    // On Send: over Unlock, where the app starts, a sent payment is told by a notice, without the modal.
    container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(wallet), deskStartProvider.overrideWithValue(DeskRoute.send)]);
  });

  tearDown(() => container.dispose());

  /// Zoe: a contact with no address, paired and verified.
  Future<void> pump(WidgetTester tester, Widget body) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await wallet.saveContact(Contact(id: 'cz', name: 'Zoe'));
      wallet.pairing.seedPaired(id: 'pz', name: 'Zoe', contactId: 'cz', relay: 'epicbox.epiccash.com');
      await container.read(deskProvider.notifier).refresh();
      await container.read(deskPairingsProvider.future);
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        // With the app's strings: the seal badge of the Payment sent modal reads them.
        child: MaterialApp(theme: buildDeskTheme(Brightness.dark), localizationsDelegates: appLocalizationsDelegates, home: Scaffold(body: body)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the picker lists a contact with only a pairing, through its pairing', (tester) async {
    await pump(tester, const ContactPickerDialog(query: 'zo'));
    expect(find.text('Zoe'), findsOneWidget);
    expect(find.text(_l.sendRecipientPairing('Zoe', _l.sendRoutePairedInline)), findsOneWidget);
  });

  testWidgets('Send: the pairing card and readout; Link off; the review names Zoe, no address', (tester) async {
    await pump(tester, const SendScreen(arg: SendArgs(pairingTo: 'pz', amount: '1', epicboxHealth: ServiceHealth.ok)));
    expect(find.byKey(const ValueKey('send-picked-pairing')), findsOneWidget);
    expect(find.text(_l.sendRoutePaired), findsOneWidget);
    expect(find.text(_l.sendRoutePairedLine('epicbox.epiccash.com')), findsOneWidget);
    expect(find.text(_l.deskSendToHint), findsNothing);
    await tester.tap(find.widgetWithText(EButton, _l.deskSendReview));
    await tester.pumpAndSettle();
    expect(find.text(_l.deskSendReviewTitle), findsOneWidget);
    expect(find.byKey(const ValueKey('send-review-pairing')), findsOneWidget);
    expect(find.text(_l.deskSendCheckChars), findsNothing);
    expect(find.textContaining('@'), findsNothing);
    await tester.enterText(find.descendant(of: find.widgetWithText(EField, _l.deskSendPassword), matching: find.byType(TextField)), 'secret-pass');
    await tester.pump();
    await tester.tap(find.widgetWithText(EButton, 'Send 1.0\u00a0EPIC'));
    await pumpSent(tester);
    expect(wallet.sent.single.pairingId, 'pz');
    expect(wallet.sent.single.to, isNull);
    // The Payment sent modal names Zoe, and the seal: a pairing's payment is a sealed one.
    final modal = find.byKey(const ValueKey('payment-sent'));
    expect(find.descendant(of: modal, matching: find.text('Zoe')), findsOneWidget);
    expect(find.descendant(of: modal, matching: find.byKey(epic1SealedKey)), findsOneWidget);
  });

  testWidgets('keys changed: the reason and Check the words instead of the readout', (tester) async {
    await pump(tester, const SendScreen(arg: SendArgs(pairingTo: 'pz', amount: '1', epicboxHealth: ServiceHealth.ok)));
    final r = (await tester.runAsync(() => wallet.pairing.pairing('pz')))!;
    wallet.pairing.seed(r.copyWith(state: PairingState.keysChanged));
    container.invalidate(deskPairingsProvider);
    await tester.pumpAndSettle();
    expect(find.text(_l.contactSendKeysChanged), findsOneWidget);
    expect(find.byKey(const ValueKey('send-pairing-check')), findsOneWidget);
    expect(find.text(_l.sendRoutePaired), findsNothing);
  });

  testWidgets('a contact that moved: the readout gives the relay and the date', (tester) async {
    await pump(tester, const SendScreen(arg: SendArgs(pairingTo: 'pz', amount: '1', epicboxHealth: ServiceHealth.ok)));
    final p = (await tester.runAsync(() async {
      await wallet.pairing.askRelayMove('pz', 'box.example.org');
      return (await wallet.pairing.pairings()).firstWhere((p) => p.id == 'pz');
    }))!;
    container.invalidate(deskPairingsProvider);
    await tester.pumpAndSettle();
    expect(find.text(_l.sendRoutePairedMovedLine('box.example.org', localDayMonth(_l, p.movedAt!))), findsOneWidget);
    expect(find.text(_l.sendRoutePairedLine('epicbox.epiccash.com')), findsNothing);
  });

  // A paired contact with an Epicbox address in To: the switch under To starts as the rule says
  // and the send goes through the pairing while it is on.
  group('mailbox first', () {
    final selector = find.byKey(const ValueKey('send-pairing-route'));
    final password = find.descendant(of: find.widgetWithText(EField, _l.deskSendPassword), matching: find.byType(TextField));

    /// The mock's contact [id], as the state lists it (Anna 'c1' is paired and verified).
    Future<Contact> contact(WidgetTester tester, String id) async {
      await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
      return container.read(deskProvider).contacts!.firstWhere((c) => c.id == id);
    }

    Future<void> sendOne(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(EButton, _l.deskSendReview));
      await tester.pumpAndSettle();
      expect(find.text(_l.deskSendReviewTitle), findsOneWidget);
      await tester.enterText(password, 'secret-pass');
      await tester.pump();
      await tester.tap(find.widgetWithText(EButton, 'Send 1.0\u00a0EPIC'));
      await pumpSent(tester);
    }

    /// Whether the address selector has Paired address selected.
    bool pairedOn(WidgetTester tester) => tester.widget<ESegmented<bool>>(find.descendant(of: selector, matching: find.byType(ESegmented<bool>))).value;

    /// Picks Public address on the selector.
    Future<void> pickPublic(WidgetTester tester) async {
      await tester.tap(find.text(_l.sendRoutePublic));
      await tester.pumpAndSettle();
    }

    testWidgets('desktop defaults to the pairing for a paired contact with an address', (tester) async {
      final anna = await contact(tester, 'c1');
      await pump(tester, SendScreen(arg: SendArgs(contact: anna, amount: '1', epicboxHealth: ServiceHealth.ok)));
      expect(find.byKey(const ValueKey('send-route-epicbox')), findsOneWidget);
      expect(pairedOn(tester), isTrue);
      expect(find.text(_l.sendRoutePaired), findsOneWidget);
      await sendOne(tester);
      expect(wallet.sent.single.pairingId, mockAnnaPairing);
      expect(wallet.sent.single.to, isNull);
    });

    testWidgets('Public address sends by Epicbox', (tester) async {
      final anna = await contact(tester, 'c1');
      await pump(tester, SendScreen(arg: SendArgs(contact: anna, amount: '1', epicboxHealth: ServiceHealth.ok)));
      await pickPublic(tester);
      expect(pairedOn(tester), isFalse);
      expect(find.text(_l.sendRoutePublicLine(anna.name)), findsOneWidget);
      await sendOne(tester);
      expect(wallet.sent.single.pairingId, isNull);
      expect(wallet.sent.single.to, anna.address);
    });

    for (final (pairing, whose, line) in [
      (mockAnnaPairing, 'the pairing of the same contact', _l.sendRepeatOpen),
      (mockNorthwindPairing, 'the pairing of another contact', null),
      ('gone', 'a pairing removed since then', _l.sendRepeatOpenRemoved),
    ]) {
      testWidgets('an open payment through $whose: the review of the public address ${line == null ? 'says nothing' : 'names it'}', (tester) async {
        wallet.open = [
          Tx(id: 41, slateId: 'open', direction: TxDirection.sent, state: TxState.waitingRecipient, method: TxMethod.epicbox, amount: nanoPerEpic, fee: 0, created: DateTime(2026, 12), pairingId: pairing),
        ];
        final anna = await contact(tester, 'c1');
        await pump(tester, SendScreen(arg: SendArgs(contact: anna, amount: '1', epicboxHealth: ServiceHealth.ok)));
        await pickPublic(tester);
        await tester.tap(find.widgetWithText(EButton, _l.deskSendReview));
        await tester.pumpAndSettle();
        for (final text in [_l.sendRepeatOpen, _l.sendRepeatOpenRemoved]) {
          expect(find.text(text), text == line ? findsOneWidget : findsNothing);
        }
      });
    }

    testWidgets('typed address of a paired contact defaults to the pairing too', (tester) async {
      final anna = await contact(tester, 'c1');
      await pump(tester, const SendScreen(arg: SendArgs(amount: '1', epicboxHealth: ServiceHealth.ok)));
      expect(selector, findsNothing);
      await tester.enterText(find.byType(EditableText).first, anna.address);
      await tester.pumpAndSettle();
      expect(pairedOn(tester), isTrue);
      await sendOne(tester);
      expect(wallet.sent.single.pairingId, mockAnnaPairing);
    });

    testWidgets('a reason the rule knows starts on the public address, with its line', (tester) async {
      final sealedAt = DateTime.now().subtract(const Duration(days: 95));
      final r = (await wallet.pairing.pairings()).firstWhere((r) => r.id == mockAnnaPairing);
      wallet.pairing.seed(r.copyWith(lastSealedIn: sealedAt));
      final anna = await contact(tester, 'c1');
      await pump(tester, SendScreen(arg: SendArgs(contact: anna, amount: '1', epicboxHealth: ServiceHealth.ok)));
      expect(pairedOn(tester), isFalse);
      expect(find.text(_l.sendRouteReasonNotHeard(anna.name, localDayMonth(_l, sealedAt))), findsOneWidget);
      await sendOne(tester);
      expect(wallet.sent.single.pairingId, isNull);
      expect(wallet.sent.single.to, anna.address);
    });

    testWidgets('no-payments contact is refused on the pairing route', (tester) async {
      container.dispose();
      container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(wallet), paymentRefusalsProvider.overrideWithValue(_RefusesAnna())]);
      final anna = await contact(tester, 'c1');
      await pump(tester, SendScreen(arg: SendArgs(contact: anna, amount: '1', epicboxHealth: ServiceHealth.ok)));
      expect(pairedOn(tester), isTrue);
      await tester.tap(find.widgetWithText(EButton, _l.deskSendReview));
      await tester.pumpAndSettle();
      expect(find.text(_l.contactNoPaymentsNamed('Anna')), findsOneWidget);
      expect(find.text(_l.deskSendReviewTitle), findsNothing);
      expect(wallet.sent, isEmpty);
      // The public address is not refused: picked, the send goes by Epicbox.
      await pickPublic(tester);
      expect(find.text(_l.contactNoPaymentsNamed('Anna')), findsNothing);
      await sendOne(tester);
      expect(wallet.sent.single.to, anna.address);
    });

    testWidgets('failed pairing send offers the public Epicbox address', (tester) async {
      wallet.failPairing = true;
      final anna = await contact(tester, 'c1');
      await pump(tester, SendScreen(arg: SendArgs(contact: anna, amount: '1', epicboxHealth: ServiceHealth.ok)));
      await sendOne(tester);
      expect(wallet.sent.single.pairingId, mockAnnaPairing);
      expect(find.text(_l.deskSendFailedTitle), findsOneWidget);
      final fallback = find.byKey(const ValueKey('send-public-fallback'));
      expect(fallback, findsOneWidget);
      expect(find.text(_l.sendPublicFallback), findsOneWidget);
      await tester.tap(fallback);
      await tester.pumpAndSettle();
      expect(find.text(_l.deskSendReviewTitle), findsOneWidget);
      await tester.enterText(password, 'secret-pass');
      await tester.pump();
      await tester.tap(find.widgetWithText(EButton, 'Send 1.0\u00a0EPIC'));
      await pumpSent(tester);
      expect(wallet.sent, hasLength(2));
      expect(wallet.sent.last.pairingId, isNull);
      expect(wallet.sent.last.to, anna.address);
      expect(find.text(_l.deskSendFailedTitle), findsNothing);
      expect(fallback, findsNothing);
    });

    testWidgets('unpaired contact shows no selector', (tester) async {
      final pool = await contact(tester, 'c2');
      await pump(tester, SendScreen(arg: SendArgs(contact: pool, amount: '1', epicboxHealth: ServiceHealth.ok)));
      expect(find.byKey(const ValueKey('send-route-epicbox')), findsOneWidget);
      expect(selector, findsNothing);
      expect(find.text(_l.sendRoutePaired), findsNothing);
      await sendOne(tester);
      expect(wallet.sent.single.pairingId, isNull);
      expect(wallet.sent.single.to, pool.address);
    });
  });
}
