// SPDX-License-Identifier: Apache-2.0
// A payment arrives: the desktop shows the phone's notice, with View to the payment. It stays in
// Home's slot until closed; raised on another page it also passes once as a card there. With the
// window behind others the system's notification shows too, and a click on it opens the same
// payment.
import 'dart:async';

import 'package:epic_wallet/src/desktop/app/desk_window.dart';
import 'package:epic_wallet/src/desktop/app/shell.dart';
import 'package:epic_wallet/src/desktop/app/system_notice.dart';
import 'package:epic_wallet/src/desktop/data/invoices.dart' show InvoiceNotice, InvoiceNoticeKind;
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/contacts_transfer.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/wallet_service.dart' show PairingEvent, PairingEventKind;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

final _l = englishStrings;

/// The core's invoice notices, given by the test.
class _Invoices extends MockDeskWallet {
  _Invoices() : super(delay: Duration.zero);

  final said = StreamController<InvoiceNotice>.broadcast();

  @override
  Stream<InvoiceNotice> invoiceNotices() => said.stream;
}

/// A wallet whose only payment is the coins it moved to itself, as a recovery's.
class _Own extends MockDeskWallet {
  _Own() : super(delay: Duration.zero);

  final said = StreamController<IncomingPayment>.broadcast();

  @override
  Stream<IncomingPayment> incomingPayments() => said.stream;

  @override
  Future<List<Tx>> transactions() async => [
    Tx(id: 900, slateId: 'recovery', direction: TxDirection.received, state: TxState.posted, method: TxMethod.epicbox, amount: 5, fee: 0, created: DateTime.now(), toSelf: true),
  ];
}

/// A payment from an address in no contact; the event names only its row, as the core's does.
class _Stranger extends MockDeskWallet {
  _Stranger() : super(delay: Duration.zero);

  static const address = 'esYb3kq9TzWmR8uPfVc2LdN6hJx4gA7sKeQ1oBnC5vD9rHtF3w@box.epic.invalid';
  final said = StreamController<IncomingPayment>.broadcast();

  @override
  Stream<IncomingPayment> incomingPayments() => said.stream;

  @override
  Future<List<Tx>> transactions() async => [
    Tx(id: 901, slateId: 'in', direction: TxDirection.received, state: TxState.waitingRecipient, method: TxMethod.epicbox, amount: 1250000000, fee: 0, created: DateTime.now(), counterparty: address),
  ];
}

class _Notifier extends DeskSystemNotifier {
  final shown = <({String title, String body, String payload})>[];
  void Function(String? payload)? tap;

  @override
  Future<bool> show({required String title, required String body, required String payload, required String openLabel}) async {
    shown.add((title: title, body: body, payload: payload));
    return true;
  }

  @override
  set onTap(void Function(String? payload)? run) => tap = run;
}

class _Behind extends DeskWindow {
  @override
  ValueListenable<DeskWindowState> get state => ValueNotifier(const DeskWindowState(focused: false));
}

void main() {
  setUpAll(initializeDateFormatting);

  Future<(ProviderContainer, MockDeskWallet, _Notifier)> open(WidgetTester tester, {required bool inFront, Size size = const Size(1280, 900), MockDeskWallet? wallet}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = wallet ?? MockDeskWallet(delay: Duration.zero);
    final notifier = _Notifier();
    final c = ProviderContainer(overrides: [
      deskApiProvider.overrideWithValue(api),
      deskSystemNotifierProvider.overrideWithValue(notifier),
      if (!inFront) deskWindowProvider.overrideWithValue(_Behind()),
    ]);
    addTearDown(c.dispose);
    await tester.runAsync(() => c.read(deskProvider.notifier).refresh());
    c.read(deskNavProvider.notifier).reset(DeskRoute.settingsAbout);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildDeskTheme(Brightness.dark),
          home: Consumer(builder: (_, ref, _) => DeskShell(at: ref.watch(deskNavProvider))),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    return (c, api, notifier);
  }

  // The close button of the card that carries [text].
  Finder closeOf(String text) => find.descendant(of: find.ancestor(of: find.text(text), matching: find.byType(NoticeCard)), matching: find.byKey(noticeCloseKey));

  // Activity loads from the mock: let its waits finish.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  // The stack slides after a card goes: a few frames.
  Future<void> slide(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<String> arrive(WidgetTester tester, MockDeskWallet api, {bool confirmed = false}) async {
    await tester.runAsync(() async {
      final arrived = api.simulateIncoming();
      if (confirmed) expect(api.confirmIncoming(), isTrue);
      await arrived;
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    final tx = (await tester.runAsync(api.transactions))!.first;
    await tester.pump(const Duration(milliseconds: 500));
    final amount = formatEpicL(_l, tx.amount);
    return confirmed ? _l.homeNoticeArrivedAmountFrom(amount, tx.contactName!) : _l.homeNoticeReceivedAmountFrom(amount, tx.contactName!);
  }

  Future<void> invoiceFrom(WidgetTester tester, MockDeskWallet api, String slateId) async {
    api.pairing.emit(PairingEvent(PairingEventKind.invoiceFromContact, name: 'Ola', slateId: slateId, amount: BigInt.from(1250000000)));
    await settle(tester);
  }

  testWidgets('a payment from no contact names its address, short; hidden amounts stay out', (tester) async {
    for (final hide in [false, true]) {
      final wallet = _Stranger();
      addTearDown(wallet.said.close);
      final (c, _, notifier) = await open(tester, inFront: false, wallet: wallet);
      await tester.runAsync(() => c.read(deskProvider.notifier).saveSettings(c.read(deskProvider).settings.copyWith(hideAmounts: hide)));
      wallet.said.add(const IncomingPayment(txId: 901));
      await settle(tester);
      final body = notifier.shown.single.body;
      expect(body, contains(shortAddress(_Stranger.address, compact: true)));
      expect(body, hide ? isNot(contains('12.5')) : contains('12.5'));
      c.read(noticeProvider.notifier).clear();
      await settle(tester);
    }
  });

  testWidgets('an invoice arrives behind other windows: the app and the system say who and how much', (tester) async {
    final (c, api, notifier) = await open(tester, inFront: false);
    await invoiceFrom(tester, api, 'inv-1');
    const text = 'Ola requests 12.5 EPIC.';
    expect(find.text(text), findsOneWidget);
    expect(notifier.shown, [(title: _l.invoiceNoticeReceived, body: text, payload: 'invoice:inv-1')]);
    notifier.tap!('invoice:inv-1');
    await settle(tester);
    expect((c.read(deskNavProvider).route, c.read(deskNavProvider).arg), (DeskRoute.invoiceReview, 'inv-1'));
    c.read(noticeProvider.notifier).clear();
    await settle(tester);
  });

  testWidgets('an invoice with the window in front: View opens it, the system says nothing', (tester) async {
    final (c, api, notifier) = await open(tester, inFront: true);
    await invoiceFrom(tester, api, 'inv-1');
    expect(notifier.shown, isEmpty);
    await tester.tap(find.text(_l.homeNoticeView));
    await settle(tester);
    expect((c.read(deskNavProvider).route, c.read(deskNavProvider).arg), (DeskRoute.invoiceReview, 'inv-1'));
  });

  testWidgets('an invoice with amounts hidden names the sender only', (tester) async {
    final (c, api, notifier) = await open(tester, inFront: false);
    await tester.runAsync(() => c.read(deskProvider.notifier).saveSettings(c.read(deskProvider).settings.copyWith(hideAmounts: true)));
    await invoiceFrom(tester, api, 'inv-1');
    expect(notifier.shown.single, (title: _l.invoiceNoticeReceived, body: 'Ola', payload: 'invoice:inv-1'));
    expect(find.textContaining('12.5'), findsNothing);
    c.read(noticeProvider.notifier).clear();
    await settle(tester);
  });

  testWidgets('two invoices signed and not posted: a notice each, though the words are the same', (tester) async {
    final wallet = _Invoices();
    addTearDown(wallet.said.close);
    final (c, _, _) = await open(tester, inFront: true, wallet: wallet);
    for (final id in ['req-1', 'req-2', 'req-1']) {
      wallet.said.add(InvoiceNotice(InvoiceNoticeKind.notPosted, slateId: id));
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(c.read(noticeProvider).all.where((n) => !n.passing && n.text == _l.issuerNoticeNotPosted), hasLength(2));
    // Posted since: its own notice says so in place of the first.
    wallet.said.add(const InvoiceNotice(InvoiceNoticeKind.paid, slateId: 'req-1', who: 'Anna', amount: 100000000));
    await tester.pump(const Duration(milliseconds: 200));
    expect(c.read(noticeProvider).all.where((n) => !n.passing && n.text == _l.issuerNoticeNotPosted), hasLength(1));
    c.read(noticeProvider.notifier).clear();
    await slide(tester);
  });

  testWidgets("a recovery's own coins: no notice, and Receive shows nothing arriving", (tester) async {
    final wallet = _Own();
    addTearDown(wallet.said.close);
    final (c, _, notifier) = await open(tester, inFront: false, wallet: wallet);
    await tester.runAsync(() async {
      wallet.said.add(const IncomingPayment(txId: 900, slateId: 'recovery', amount: 5));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump(const Duration(milliseconds: 500));
    expect(c.read(noticeProvider).all, isEmpty);
    expect(notifier.shown, isEmpty);
    c.read(deskNavProvider.notifier).go(DeskRoute.receive);
    await settle(tester);
    expect(find.byKey(const ValueKey('rx-arrival')), findsNothing);
  });

  // The core says only that the sender's coins went elsewhere: a recovery there, or this wallet
  // on another device.
  testWidgets('a receive ended by the sender: the notice claims no other device and no payment received', (tester) async {
    final wallet = _Invoices();
    addTearDown(wallet.said.close);
    final (c, _, _) = await open(tester, inFront: true, wallet: wallet);
    wallet.said.add(const InvoiceNotice(InvoiceNoticeKind.receiveSuperseded, slateId: 'pay-1'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(c.read(noticeProvider).all.map((n) => n.text), contains('A payment did not arrive here. Its sender used the coins in another transaction.'));
    c.read(noticeProvider.notifier).clear();
    await slide(tester);
  });

  testWidgets('a payment arrives with the window in front, off Home: the card passes once, the notice waits on Home, and View opens the payment', (tester) async {
    final (c, api, notifier) = await open(tester, inFront: true);
    final text = await arrive(tester, api);
    expect(find.text(text), findsOneWidget);
    expect(notifier.shown, isEmpty);
    // The card has a clock, its level's time and 4 s more for View: after that it is gone from
    // this page, and the notice waits in Home's slot.
    await tester.pump(const Duration(seconds: 9));
    await slide(tester);
    expect(find.text(text), findsNothing);
    expect(c.read(noticeProvider).staying.single.text, text);
    c.read(deskNavProvider.notifier).go(DeskRoute.overview);
    await settle(tester);
    expect(find.text(text), findsOneWidget);
    // It has no clock there: closed by hand.
    await tester.pump(const Duration(seconds: 20));
    await slide(tester);
    expect(find.text(text), findsOneWidget);
    await tester.tap(closeOf(text));
    await slide(tester);
    expect(find.text(text), findsNothing);
    expect(c.read(noticeProvider).staying, isEmpty);

    c.read(deskNavProvider.notifier).go(DeskRoute.settingsAbout);
    await settle(tester);
    final again = await arrive(tester, api);
    await slide(tester);
    await tester.tap(find.text(_l.homeNoticeView));
    await settle(tester);
    expect(c.read(deskNavProvider).route, DeskRoute.activity);
    expect(find.text(again), findsNothing);
    // View answered it: it does not wait on Home.
    expect(c.read(noticeProvider).staying, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the notice of a payment on its way goes once the payment is confirmed', (tester) async {
    final (c, api, _) = await open(tester, inFront: true);
    c.read(deskNavProvider.notifier).go(DeskRoute.overview);
    await settle(tester);
    final text = await arrive(tester, api);
    await slide(tester);
    expect(find.text(text), findsOneWidget);
    expect(api.confirmIncoming(), isTrue);
    await tester.runAsync(() => c.read(deskProvider.notifier).refresh());
    await settle(tester);
    expect(find.text(text), findsNothing);
    expect(c.read(noticeProvider).staying, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a declined send shows beside a payment that arrived, survives a change of screen, and is read', (tester) async {
    final semantics = tester.ensureSemantics();
    final (c, api, _) = await open(tester, inFront: true);
    final arrived = await arrive(tester, api);
    final declined = _l.deskInvNoticeSendDeclined;
    expect(api.declineSend(), isTrue);
    await settle(tester);
    // The desktop shows up to three cards: both are up.
    expect(find.text(arrived), findsOneWidget);
    expect(find.text(declined), findsOneWidget);
    // A change of screen does not take them away.
    c.read(deskNavProvider.notifier).go(DeskRoute.contacts);
    await settle(tester);
    expect(find.text(arrived), findsOneWidget);
    expect(find.text(declined), findsOneWidget);
    await tester.tap(closeOf(arrived));
    await slide(tester);
    expect(find.text(arrived), findsNothing);
    expect(find.text(declined), findsOneWidget);
    // Its own node with its words, never merged into the window's.
    expect(find.bySemanticsLabel(RegExp(RegExp.escape(declined))), findsOneWidget);
    // It passes by itself too: the wallet erased the send, and the card was the notice.
    await tester.pump(const Duration(seconds: 12));
    await slide(tester);
    expect(find.text(declined), findsNothing);
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a declined send with the note of the recipient shows it under a title', (tester) async {
    final (_, api, _) = await open(tester, inFront: true);
    expect(api.declineSend(note: 'Order 1042 is 1.0 EPIC'), isTrue);
    await settle(tester);
    expect(find.text(_l.deskInvNoticeSendDeclinedTitle), findsOneWidget);
    expect(find.text(_l.deskInvNoticeSendDeclinedNote('Order 1042 is 1.0 EPIC')), findsOneWidget);
    expect(find.text(_l.deskInvNoticeSendDeclined), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a declined send with a note of blanks shows the plain words, without a title', (tester) async {
    final (_, api, _) = await open(tester, inFront: true);
    expect(api.declineSend(note: '  '), isTrue);
    await settle(tester);
    expect(find.text(_l.deskInvNoticeSendDeclined), findsOneWidget);
    expect(find.text(_l.deskInvNoticeSendDeclinedTitle), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a refused payment notice outlives a change of screen beside a payment that arrived', (tester) async {
    final (c, api, _) = await open(tester, inFront: true);
    final arrived = await arrive(tester, api);
    api.refuseIncoming(perSender: true);
    await settle(tester);
    c.read(deskNavProvider.notifier).go(DeskRoute.contacts);
    await settle(tester);
    await tester.tap(closeOf(arrived));
    await slide(tester);
    expect(find.text(arrived), findsNothing);
    expect(find.text(_l.deskInvNoticePaymentRefusedSenderFrom('Anna Kowalska')), findsOneWidget);
    await tester.pump(const Duration(seconds: 12));
    expect(tester.takeException(), isNull);
  });

  // The card stays on every screen until its time is up: it sits under the page's top bar, so the
  // bar's buttons and their menus stay free. The smallest window too (deskWindowMinSize).
  for (final size in const [Size(1280, 900), Size(800, 700)]) {
    testWidgets('a card leaves the page top bar free at ${size.width.round()} wide: its buttons take their taps', (tester) async {
      final (c, api, _) = await open(tester, inFront: true, size: size);
      final arrived = await arrive(tester, api);
      c.read(deskNavProvider.notifier).go(DeskRoute.contacts);
      await settle(tester);
      expect(find.text(arrived), findsOneWidget);
      final toast = tester.getRect(find.byType(NoticeCard));
      final more = find.byType(ContactsMoreButton);
      expect(toast.top, greaterThanOrEqualTo(Ctl.titleBar + Ctl.topbar));
      expect(toast.overlaps(tester.getRect(more)), isFalse);
      expect(toast.left, greaterThanOrEqualTo(0));
      expect(toast.right, lessThanOrEqualTo(size.width));
      // The button under where the notice used to sit opens its menu. The menu drops into the
      // notice's place: the notice steps aside while it is open and is back when it closes.
      await tester.tap(more);
      await slide(tester);
      expect(find.byType(MenuItemButton).hitTestable(), findsNWidgets(2));
      expect(find.text(arrived), findsNothing);
      await tester.tap(more);
      await slide(tester);
      expect(find.byType(MenuItemButton), findsNothing);
      expect(find.text(arrived), findsOneWidget);
      c.read(noticeProvider.notifier).clear();
      await slide(tester);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a payment arrives with the window behind others: the system notification shows and its click opens the payment', (tester) async {
    final (c, api, notifier) = await open(tester, inFront: false);
    final text = await arrive(tester, api);
    expect(notifier.shown, hasLength(1));
    // Not confirmed yet: it can still be cancelled.
    expect(notifier.shown.single.title, _l.paymentReceiving);
    expect(notifier.shown.single.body, text);

    notifier.tap!(notifier.shown.single.payload);
    await settle(tester);
    expect(c.read(deskNavProvider).route, DeskRoute.activity);

    // Off in Settings: no system notification.
    final s = c.read(deskProvider).settings;
    await tester.runAsync(() => c.read(deskProvider.notifier).saveSettings(s.copyWith(systemNotices: false)));
    await arrive(tester, api);
    expect(notifier.shown, hasLength(1));
    await settle(tester);
    c.read(noticeProvider.notifier).clear();
    await slide(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the system notification of a payment already confirmed says Payment received', (tester) async {
    final (c, api, notifier) = await open(tester, inFront: false);
    final text = await arrive(tester, api, confirmed: true);
    expect(notifier.shown.single.title, _l.deskSysNoticeTitle);
    expect(notifier.shown.single.body, text);
    // The list's own load of it, confirmed, leaves this notice up.
    await tester.runAsync(() => c.read(deskProvider.notifier).refresh());
    await settle(tester);
    expect(c.read(noticeProvider).staying.single.text, text);
    c.read(noticeProvider.notifier).clear();
    await slide(tester);
    expect(tester.takeException(), isNull);
  });
}
