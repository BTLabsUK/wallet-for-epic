// SPDX-License-Identifier: Apache-2.0
// A contact's epic1 link (lib/src/contact_epic1.dart): read by shape, checked by LEPIC's
// readLink (FakeEpic1 here, which refuses as LEPIC does), stored under its own key, and paid
// through the epic1 flow in epic1 mode. A bare epic1 address is payable and kept as its link.
// Synthetic data.
import 'dart:convert';
import 'dart:io';

import 'package:epic_wallet/src/contact_epic1.dart';
import 'package:epic_wallet/src/contact_store.dart';
import 'package:epic_wallet/src/contacts.dart' show checkRecipient, contactSendAddress;
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/history/meta_store.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/payment_prefs.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/recipient.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/tor_build.dart';
import 'package:epic_wallet/src/ui/contact_page.dart';
import 'package:epic_wallet/src/ui/contacts_screen.dart';
import 'package:epic_wallet/src/ui/address_view.dart' show ShortAddressText;
import 'package:epic_wallet/src/ui/badge.dart';
import 'package:epic_wallet/src/ui/epic1/epic1_send.dart';
import 'package:epic_wallet/src/ui/kit/kit_button.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final AppLocalizations _l = lookupAppLocalizations(const Locale('en'));

const _bare = 'epic1qcontact000000000000000000000000000000';
const _link = 'epic:$_bare?epicbox=mailbox%40relay.example.invalid';
const _box = 'esWNvLomAJ2SHT6CU1F4ok2URGQnmUmCAp9XNwEP4N8JS4Ve8qcx@epicbox.example.com';

String get _invalid => torBuilt ? _l.contactsAddressInvalidAny : _l.contactsAddressInvalidAnyNoTor;

class _OpenSession extends SessionNotifier {
  _OpenSession(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

class _NoPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
}

class _Harness {
  /// A wallet with epic1; [epic1] off is its switch in Settings › Payments.
  _Harness({bool epic1 = true}) {
    if (!epic1) store.values['app.payment_prefs'] = PaymentPrefs.defaults.copyWith(epic1: false).encode();
  }

  final store = MemorySecretStore();
  final session = FakeWalletSession();
  late final service = FakeWalletService(session: session);

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          walletServiceProvider.overrideWithValue(service),
          secretStoreProvider.overrideWithValue(store),
          updatePlatformProvider.overrideWithValue(null),
          priceSourceProvider.overrideWithValue(_NoPrice()),
          qrScannerProvider.overrideWithValue(FakeQrScanner(supported: false)),
          sessionProvider.overrideWith(() => _OpenSession(session)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

/// A page under [screen], so Save can pop it.
class _Under extends StatefulWidget {
  const _Under(this.screen, {super.key});

  final Widget screen;

  @override
  State<_Under> createState() => _UnderState();
}

class _UnderState extends State<_Under> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => widget.screen)));
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}

void main() {
  group('reading', () {
    test('a link and a bare address are epic1; a bare address reads as its epic: link', () {
      expect(parseRecipient(_link).kind, RecipientKind.epic1);
      expect(parseRecipient(_bare).kind, RecipientKind.epic1);
      expect(parseRecipient('t$_bare').kind, RecipientKind.epic1);
      expect(parseRecipient(' $_link\n').address, _link);
      expect(epic1AsLink(_bare), 'epic:$_bare');
      expect(epic1AsLink(' ${_bare.toUpperCase()}\n'), 'epic:${_bare.toUpperCase()}');
      expect(epic1AsLink(_link), _link);
      expect(epic1Shaped(_box), isFalse);
      expect(parseRecipient(_box).kind, RecipientKind.epicbox);
    });

    test("LEPIC's verdict: link, other network, cannot pay, invalid", () async {
      final e1 = FakeEpic1();
      expect(await checkEpic1(e1, _link), Epic1Check.link);
      expect(await checkEpic1(e1, _bare), Epic1Check.link);
      expect(e1.calls.last, 'readLink', reason: 'a bare address is read as epic:<address>');
      expect(await checkEpic1(e1, 'epic1-not-an-address'), Epic1Check.invalid);
      e1.failNext = const WalletError(kind: WalletErrorKind.epic1WrongNetwork, message: 'floonet');
      expect(await checkEpic1(e1, 't$_bare'), Epic1Check.otherNetwork);
      e1.failNext = const WalletError(kind: WalletErrorKind.epic1CannotPay, message: 'no relay');
      expect(await checkEpic1(e1, _link), Epic1Check.cannotPay);
      e1.failNext = const WalletError(kind: WalletErrorKind.epic1OlderVersion, message: 'older version');
      expect(await checkEpic1(e1, _bare), Epic1Check.olderVersion);
      e1.failNext = const WalletError(kind: WalletErrorKind.notAnEpic1Link, message: 'bad checksum');
      expect(await checkEpic1(e1, _bare), Epic1Check.invalid);
      // Locked: the shape alone.
      expect(await checkEpic1(null, _link), Epic1Check.link);
      expect(await checkEpic1(null, _bare), Epic1Check.link);
    });

    test('each verdict has its line; a payable link none', () {
      expect(epic1CheckText(_l, Epic1Check.link, invalid: 'x'), isNull);
      expect(epic1CheckText(_l, Epic1Check.otherNetwork, invalid: 'x'), _l.deskE1ErrWrongNetwork);
      expect(epic1CheckText(_l, Epic1Check.cannotPay, invalid: 'x'), _l.deskE1ErrCannotPay);
      expect(epic1CheckText(_l, Epic1Check.olderVersion, invalid: 'x'), _l.deskE1ErrOlderVersion);
      expect(epic1CheckText(_l, Epic1Check.invalid, invalid: 'x'), 'x');
    });

    test('the invalid-address line names epic1 links; checkRecipient takes a bare address', () {
      expect(_l.contactsAddressInvalidAny, contains('epic1 link'));
      expect(_l.contactsAddressInvalidAnyNoTor, contains('epic1 link'));
      expect(_l.deskConErrAddressInvalid, contains('epic1 link'));
      final service = FakeWalletService(session: FakeWalletSession());
      expect(checkRecipient(_l, service, _bare), isNull);
      expect(checkRecipient(_l, service, _link), isNull);
    });
  });

  group('storing', () {
    late Directory tmp;
    setUp(() async {
      ContactStore.forgetAll();
      tmp = await Directory.systemTemp.createTemp('contact_epic1_');
    });
    tearDown(() async {
      ContactStore.forgetAll();
      await tmp.delete(recursive: true);
    });

    test('the address book keeps the link under its own key and reads it back', () async {
      final s = await ContactStore.open(tmp.path);
      await s.save(const ContactFields(name: 'Eve', epicbox: _box, epic1: _link));
      final json = jsonDecode(await File('${tmp.path}/$contactsFileName').readAsString()) as Map<String, dynamic>;
      expect(json['version'], 1, reason: 'additive: no new file version');
      expect((json['contacts'] as List).single, containsPair('epic1', _link));
      ContactStore.forgetAll();
      final again = (await ContactStore.open(tmp.path)).list().single;
      expect([again.epicbox, again.epic1], [_box, _link]);
    });

    test('a file written before epic1 reads as it did', () async {
      await File('${tmp.path}/$contactsFileName').writeAsString(
        jsonEncode({
          'version': 1,
          'contacts': [
            {'id': '0123456789abcdef0123456789abcdef', 'name': 'Old', 'epicbox': _box},
          ],
        }),
      );
      final old = (await ContactStore.open(tmp.path)).list().single;
      expect([old.name, old.epicbox, old.epic1], ['Old', _box, null]);
    });

    test('a history record and a backup carry the link; an old record has none', () {
      final meta = Meta(contacts: [ContactRec(id: '1', name: 'Eve', epicbox: _box, epic1: _link)]);
      final back = Meta.fromJson(jsonDecode(encodeJson(meta.toJson()))).contacts.single;
      expect([back.epicbox, back.epic1], [_box, _link]);
      expect((meta.toJson()['contacts'] as List).single['address'], _box, reason: 'never the epic1 link');
      final old = Meta.fromJson(jsonDecode(encodeJson(Meta(contacts: [ContactRec(id: '1', name: 'B', address: _box)]).toJson())));
      expect(old.contacts.single.epic1, isNull);
    });
  });

  group('Send', () {
    test('classic Send of a contact with only a link gets the link (its line says to turn epic1 on)', () {
      final only = Contact(id: '1', name: 'E', epic1: _link);
      expect(only.address, isEmpty);
      expect(only.methodKinds, isEmpty);
      expect(contactSendAddress(only, (_) => true), _link);
      final both = Contact(id: '2', name: 'F', epicbox: _box, epic1: _link);
      expect(contactSendAddress(both, (_) => true), _box);
      expect(both.kinds, [RecipientKind.epicbox, RecipientKind.epic1]);
    });

    testWidgets('epic1 on: a contact with only a link is paid through the epic1 link flow', (tester) async {
      final h = _Harness();
      final eve = await h.session.saveContact(contact: Contact(id: '', name: 'Eve', epic1: _link));
      await h.pump(tester, ContactPage(contactId: eve.id));
      expect(tester.widget<KitButton>(find.byKey(contactPageSendKey)).onPressed, isNotNull);
      await tester.tap(find.byKey(contactPageSendKey));
      await tester.pumpAndSettle();
      expect(find.byType(Epic1LinkSendScreen).evaluate().single.widget, isA<Epic1LinkSendScreen>().having((s) => s.link, 'link', _link));
    });

    testWidgets('epic1 off: a contact with only a link has no way to pay; Send is off and says why', (tester) async {
      final h = _Harness(epic1: false);
      final eve = await h.session.saveContact(contact: Contact(id: '', name: 'Eve', epic1: _link));
      await h.pump(tester, ContactPage(contactId: eve.id));
      expect(tester.widget<KitButton>(find.byKey(contactPageSendKey)).onPressed, isNull);
      // The picker for a payment says why, beside the contact.
      await tester.pumpWidget(const SizedBox());
      await h.pump(tester, const ContactsScreen(pick: true, forPayment: true));
      expect(find.text(_l.netBlockMethodOff(_l.deskE1SetSwitch)), findsOneWidget);
    });

    test('epic1 first: the link while epic1 is on, the other ways beside it', () {
      final both = Contact(id: '2', name: 'F', epicbox: _box, epic1: _link);
      final box = Contact(id: '3', name: 'B', epicbox: _box);
      expect(contactEpic1First(both, epic1On: true), _link);
      expect(contactEpic1First(both, epic1On: false), isNull);
      expect(contactEpic1First(box, epic1On: true), isNull);
      expect([for (final w in epic1OtherWays(both, null)) (w.kind, w.address)], [(RecipientKind.epicbox, _box)]);
      expect(epic1OtherWays(Contact(id: '1', name: 'E', epic1: _link), null), isEmpty);
    });

    testWidgets('epic1 on: a contact with a link and an Epicbox address is paid by the link; Epicbox stays the other way', (tester) async {
      final h = _Harness();
      final fay = await h.session.saveContact(contact: Contact(id: '', name: 'Fay', epicbox: _box, epic1: _link));
      await h.pump(tester, ContactPage(contactId: fay.id));
      await tester.tap(find.byKey(contactPageSendKey));
      await tester.pumpAndSettle();
      expect(find.byType(Epic1LinkSendScreen).evaluate().single.widget, isA<Epic1LinkSendScreen>().having((s) => s.link, 'link', _link));
      // The review's way row: Change lists the link and Epicbox; Epicbox picked goes to Send with it.
      await tester.tap(find.byKey(epic1OtherWayKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('epic1-other-way-0')));
      await tester.pumpAndSettle();
      expect(find.byType(Epic1LinkSendScreen), findsNothing);
      final container = h.container(tester);
      expect(container.read(shellFlowProvider), ShellFlow.send);
      expect(container.read(sendRecipientProvider)?.text, _box);
    });

    testWidgets('epic1 off: a contact with a link and an Epicbox address is paid at the Epicbox address', (tester) async {
      final h = _Harness(epic1: false);
      final fay = await h.session.saveContact(contact: Contact(id: '', name: 'Fay', epicbox: _box, epic1: _link));
      await h.pump(tester, ContactPage(contactId: fay.id));
      await tester.tap(find.byKey(contactPageSendKey));
      await tester.pumpAndSettle();
      expect(find.byType(Epic1LinkSendScreen), findsNothing);
      final container = h.container(tester);
      expect(container.read(shellFlowProvider), ShellFlow.send);
      expect(container.read(sendRecipientProvider)?.text, _box);
    });

    testWidgets('a contact with an Epicbox address is paid as in classic, epic1 on or off', (tester) async {
      for (final on in [true, false]) {
        final h = _Harness(epic1: on);
        final bob = await h.session.saveContact(contact: Contact(id: '', name: 'Bob', epicbox: _box));
        await h.pump(tester, ContactPage(contactId: bob.id));
        expect(tester.widget<KitButton>(find.byKey(contactPageSendKey)).onPressed, isNotNull, reason: 'epic1 on: $on');
        await tester.tap(find.byKey(contactPageSendKey));
        await tester.pumpAndSettle();
        expect(find.byType(Epic1LinkSendScreen), findsNothing, reason: 'epic1 on: $on');
        expect(h.container(tester).read(sendRecipientProvider)?.text, _box, reason: 'epic1 on: $on');
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('the phone editor', () {
    Future<void> fill(WidgetTester tester, String address) async {
      await tester.enterText(find.widgetWithText(TextField, _l.contactsNameLabel), 'Eve');
      await tester.enterText(find.widgetWithText(TextField, _l.addrField), address);
      await tester.pumpAndSettle();
    }

    testWidgets('the field is labelled Address; an epic1 link is saved, shown and kept on edit', (tester) async {
      final h = _Harness();
      await h.pump(tester, _Under(key: UniqueKey(), const ContactEditScreen()));
      expect(find.text('Epicbox address'), findsNothing);
      await fill(tester, _link);
      await tester.tap(find.text(_l.contactsSave));
      await tester.pumpAndSettle();
      final saved = (await h.session.contacts()).singleWhere((c) => c.name == 'Eve');
      expect([saved.epic1, saved.epicbox], [_link, null]);

      await h.pump(tester, _Under(key: UniqueKey(), ContactEditScreen(contact: saved)));
      expect(find.text(_link), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is EBadge && w.icon == MethodIcons.ofRecipient(RecipientKind.epic1)), findsOneWidget, reason: 'the saved link shows its kind on opening');
      await tester.tap(find.text(_l.contactsSave));
      await tester.pumpAndSettle();
      expect((await h.session.contacts()).singleWhere((c) => c.name == 'Eve').epic1, _link);
    });

    testWidgets('the list row of a contact with only a link shows the epic1 badge and the link', (tester) async {
      final h = _Harness();
      await h.session.saveContact(contact: Contact(id: '', name: 'Eve', epic1: _link));
      await h.pump(tester, const ContactsScreen());
      // Recent says "No payments yet"; A to Z shows how each is reached.
      await tester.tap(find.text(_l.phoneContactsAtoZ));
      await tester.pumpAndSettle();
      expect(find.byWidgetPredicate((w) => w is EBadge && w.icon == MethodIcons.ofRecipient(RecipientKind.epic1)), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is ShortAddressText && w.address == _link), findsOneWidget);
    });

    testWidgets('a bare epic1 address is saved as its epic: link', (tester) async {
      final h = _Harness();
      await h.pump(tester, _Under(key: UniqueKey(), const ContactEditScreen()));
      await fill(tester, _bare);
      await tester.tap(find.text(_l.contactsSave));
      await tester.pumpAndSettle();
      expect((await h.session.contacts()).singleWhere((c) => c.name == 'Eve').epic1, 'epic:$_bare');
    });

    testWidgets('what LEPIC refuses, and garbage, get the invalid-address line', (tester) async {
      final h = _Harness();
      await h.pump(tester, _Under(key: UniqueKey(), const ContactEditScreen()));
      h.session.epic1Fake.failNext = const WalletError(kind: WalletErrorKind.notAnEpic1Link, message: 'bad checksum');
      await fill(tester, _link);
      await tester.tap(find.text(_l.contactsSave));
      await tester.pumpAndSettle();
      expect(find.text(_invalid), findsOneWidget);
      expect((await h.session.contacts()).where((c) => c.name == 'Eve'), isEmpty);

      await tester.enterText(find.widgetWithText(TextField, _l.addrField), 'hello there');
      await tester.tap(find.text(_l.contactsSave));
      await tester.pumpAndSettle();
      expect(find.text(_invalid), findsOneWidget);
    });
  });
}
