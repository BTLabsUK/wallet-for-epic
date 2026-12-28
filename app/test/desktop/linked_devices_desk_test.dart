// SPDX-License-Identifier: Apache-2.0
// Linked devices on the desktop (Settings › Linked devices, the link dialog, the other device's
// payments): the code, the four pictures on both sides and the link; a payment of the phone holds
// its coins here (Locked in the balance, held in the outputs, a row Sent from the phone, the Send
// message) until Release by hand; the switch in Settings › Advanced hides it all.
import 'dart:async';

import 'package:epic_wallet/src/advanced.dart';
import 'package:epic_wallet/src/desktop/data/desk_node.dart';
import 'package:epic_wallet/src/desktop/data/desk_store.dart';
import 'package:epic_wallet/src/desktop/data/devices_state.dart';
import 'package:epic_wallet/src/desktop/data/mock_devices.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/app/desk_app.dart' show DeskTextScaler;
import 'package:epic_wallet/src/desktop/screens/devices/link_flow.dart';
import 'package:epic_wallet/src/desktop/screens/settings/dialogs.dart' show showDeleteWalletDialog;
import 'package:epic_wallet/src/desktop/screens/settings/settings_devices.dart';
import 'package:epic_wallet/src/desktop/screens/settings/settings_frame.dart' show SettingsColumn;
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/devices/device_model.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_display.dart' show statusOf;
import 'package:epic_wallet/src/devices/device_ending.dart';
import 'package:epic_wallet/src/devices/device_service.dart';
import 'package:epic_wallet/src/devices/device_store.dart';
import 'package:epic_wallet/src/devices/device_wire.dart';
import 'package:epic_wallet/src/devices/invite_links_api.dart' show InviteKind, inviteHandler;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart' show CancelReason, Chain, DeviceEnding;
import 'package:epic_wallet/src/network_gate.dart' show NetGate;
import 'package:epic_wallet/src/ui/more_below.dart' show MoreBelowScrollBehavior;
import 'package:epic_wallet/src/ui/pairing/pairing_parts.dart' show WordTiles;
import 'package:epic_wallet/src/providers.dart' show secretStoreProvider;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/settings_file/settings_providers.dart' show hostSettingsProvider;
import 'package:epic_wallet/src/desktop/data/mock_hosts.dart' show mockBox;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pair_shot_fonts.dart';

final _l = englishStrings;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Real fonts: the link dialog's fit at 1280x800 is measured with the app's text widths.
  setUpAll(loadShotFonts);
  late MockDeskWallet wallet;
  late ProviderContainer container;

  setUp(() {
    wallet = MockDeskWallet(delay: Duration.zero);
    container = ProviderContainer(
      overrides: [
        deskApiProvider.overrideWithValue(wallet),
        deskNodeProvider.overrideWithValue(MockDeskNode()),
        deskStoreProvider.overrideWithValue(DeskStore(MemorySecretStore())),
        secretStoreProvider.overrideWithValue(MemorySecretStore()),
        deskDeviceClockProvider.overrideWithValue(() => wallet.pairing.clock()),
      ],
    );
  });

  Future<void> settle(WidgetTester tester, [int n = 6]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    }
  }

  Future<DeviceService> show(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1280, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    final service = container.read(deskDeviceServiceProvider)!;
    await tester.runAsync(service.load);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        // As the app: its text scale and the fade at a scrolled edge, so a fit here is a fit there.
        child: MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          scrollBehavior: const MoreBelowScrollBehavior(),
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(data: mq.copyWith(textScaler: DeskTextScaler(mq.textScaler, deskScale)), child: child!);
          },
          home: Scaffold(body: screen),
        ),
      ),
    );
    await settle(tester);
    return service;
  }

  Future<void> end(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
  }

  /// A phone linked to the computer's service, paying with the mock's coin 6 (7.5 EPIC).
  Future<MockPhone> linkedPhone(WidgetTester tester, DeviceService desk) => tester.runAsync(() async {
    final phone = await MockPhone.create(wallet);
    await phone.link(desk);
    return phone;
  }).then((p) => p!);

  testWidgets('the section lists this computer, says none linked, and offers Link a device', (tester) async {
    await show(tester, const DevicesSettingsBlock());
    expect(find.byKey(const ValueKey('dev-this')), findsOneWidget);
    // This computer's default name carries its short code, so two computers are told apart.
    expect(find.textContaining(RegExp(r'^Desktop [0-9A-F]{4}$')), findsOneWidget);
    expect(find.text(_l.devicesEmptyLine), findsOneWidget);
    expect(find.byKey(devicesHeldKey), findsNothing, reason: 'no empty Set aside group');
    expect(tester.widget<EButton>(find.byKey(devicesLinkKey)).onPressed, isNotNull);
    expect(find.byKey(devicesPauseKey), findsNothing, reason: 'nothing linked, nothing to pause');
    await end(tester);
  });

  testWidgets('Linked devices has its own entry under the wallet, raised on its page, with the Experiment tag', (tester) async {
    await show(
      tester,
      const Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [SettingsColumn(route: DeskRoute.settingsDevices), Expanded(child: SettingsDevicesScreen())],
      ),
    );
    final raised = tester.widgetList<ENavItem>(find.descendant(of: find.byType(ESubnav), matching: find.byType(ENavItem))).where((e) => e.selected).map((e) => e.label);
    expect(raised, ['Linked devices']);
    expect(find.byKey(const ValueKey('settings-experiment-tag')), findsOneWidget);
    expect(find.byKey(devicesLinkKey), findsOneWidget);
    await end(tester);
  });

  testWidgets('Link a device: the code, the pictures as Linking… on both devices, then Linked closes itself', (tester) async {
    final desk = await show(tester, const DevicesSettingsBlock());
    final phone = (await tester.runAsync(() => MockPhone.create(wallet)))!;

    // A 1280x800 window: the lead, the QR, Copy and the waiting line fit without scrolling.
    tester.view.physicalSize = const Size(1280, 800);
    await tester.tap(find.byKey(devicesLinkKey));
    await settle(tester);
    expect(desk.link?.phase, LinkPhase.waiting);
    expect(find.text(_l.linkShowLead), findsOneWidget);
    expect(find.byKey(deskLinkCodeKey), findsOneWidget);
    expect(find.text(_l.linkWaiting), findsOneWidget);
    expect(find.byKey(deskLinkCancelKey), findsOneWidget);
    final scroller = find.ancestor(of: find.text(_l.linkWaiting), matching: find.byType(Scrollable)).first;
    // Nothing below: the body does not scroll, so no fade covers the waiting line or the expiry.
    final extent = tester.state<ScrollableState>(scroller).position.maxScrollExtent;
    expect(extent, 0, reason: 'the show step scrolls by $extent px at 1280x800');
    final body = tester.getRect(scroller);
    final expires = find.textContaining('Invite works');
    for (final f in [find.text(_l.linkShowLead), find.byKey(deskLinkCopyKey), find.text(_l.linkWaiting), if (expires.evaluate().isNotEmpty) expires]) {
      final r = tester.getRect(f);
      expect(r.top >= body.top && r.bottom <= body.bottom, isTrue, reason: '$f is in view: $r within $body');
    }

    // The phone answers; this computer reads its channel: paired, its hello out, the pictures.
    await tester.runAsync(() => phone.scan(desk, rounds: 0));
    await tester.runAsync(() => desk.sync(DeviceSyncTrigger.tick));
    await settle(tester);
    expect(desk.link?.phase, LinkPhase.linking);
    expect(find.byType(WordTiles), findsOneWidget);
    expect(find.text('Linking with Phone…'), findsOneWidget);
    expect(find.text('Phone shows the same four pictures. Nothing to tap.'), findsOneWidget);
    expect(find.byKey(deskLinkCancelKey), findsOneWidget, reason: 'Cancel is the only button');
    expect(desk.book.devices, isEmpty, reason: "nothing is linked until the phone's hello came");

    await tester.runAsync(() => phone.rounds(desk));
    await settle(tester);
    expect(desk.link?.phase, LinkPhase.done);
    expect(find.text('Linked to Phone.'), findsOneWidget);
    // No button: the dialog closes by itself.
    await tester.pump(linkDoneShown + const Duration(milliseconds: 100));
    await settle(tester);
    expect(find.text('Linked to Phone.'), findsNothing);
    expect(find.text('Phone'), findsWidgets);
    expect(desk.book.devices.single.name, 'Phone');
    expect(desk.book.devices.single.kind, DeviceKind.phone);
    await end(tester);
  });

  // A tester, 2026-10-28: the computer showed the code, the phone listed it, the computer never
  // listed the phone. A reopen of the wallet (node failover, a node or server change) while
  // the link was under way made a new devices service: the dialog finished the link on the old
  // one, the list showed the new one, and the new one saved its empty book over the link.
  testWidgets('the wallet reopens in the middle of a link: the computer still lists the phone', (tester) async {
    final desk = await show(tester, const DevicesSettingsBlock());
    final phone = (await tester.runAsync(() => MockPhone.create(wallet)))!;
    await tester.tap(find.byKey(devicesLinkKey));
    await settle(tester);
    await tester.runAsync(() => phone.scan(desk, rounds: 0));
    await tester.runAsync(() => desk.sync(DeviceSyncTrigger.tick));
    await settle(tester);
    expect(desk.link?.phase, LinkPhase.linking);

    // Another node: the wallet reopens on it, then the lists reload.
    await tester.runAsync(() => container.read(deskProvider.notifier).useNode('https://node.example'));
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    await settle(tester);
    expect(container.read(deskProvider).session, greaterThan(0));
    final shown = container.read(deskDeviceServiceProvider)!;
    expect(shown, same(desk), reason: 'one service for the open wallet, through the reopen');

    await tester.runAsync(() => phone.rounds(shown));
    await settle(tester);
    expect(shown.link?.phase, LinkPhase.done);
    await tester.pump(linkDoneShown + const Duration(milliseconds: 100));
    await settle(tester);
    expect(shown.book.devices.single.name, 'Phone');
    expect(phone.service.book.devices.single.name, matches(r'^Desktop [0-9A-F]{4}$'));
    expect(find.byKey(ValueKey('dev-${phone.service.book.deviceId}')), findsOneWidget);
    // The book is kept: the next start lists the phone too.
    final again = DeviceStore(container.read(secretStoreProvider), chain: Chain.mainnet, walletId: container.read(deskProvider).account!.id);
    final stored = (await tester.runAsync(() => again.load(defaultName: 'x')))!;
    expect(stored.devices.single.deviceId, phone.service.book.deviceId);
    await end(tester);
  });

  testWidgets('one device linked: no Link a device, the device with no servers caption, Remove, and the linked line once', (tester) async {
    final desk = await show(tester, const DevicesSettingsBlock());
    final phone = await linkedPhone(tester, desk);
    await settle(tester);
    expect(find.byKey(devicesLinkKey), findsNothing);
    expect(find.byKey(ValueKey('dev-remove-${phone.service.book.deviceId}')), findsOneWidget);
    expect(find.text(mockBox), findsNothing, reason: 'the servers sit behind the info hint');
    expect(find.text('One device can be linked. Remove it to link another.'), findsNothing, reason: 'behind the info hint');
    expect(find.text(_l.devicesMoneyNote), findsNothing, reason: 'behind the info hint');
    expect(find.byKey(const ValueKey('dev-linked-line')), findsOneWidget);
    expect(find.text(_l.devicesLinkedLine), findsOneWidget);
    expect(find.byKey(const ValueKey('dev-none')), findsNothing);
    expect(find.byKey(devicesUpdateOtherKey), findsNothing);
    expect(find.byKey(devicesPauseKey), findsOneWidget);
    await end(tester);
  });

  testWidgets('a new link starts on the first mailbox whatever servers an earlier link left in the book', (tester) async {
    final desk = await show(tester, const DevicesSettingsBlock());
    const old = ['epicbox.epiccash.com', 'epicbox.stackwallet.com'];
    final first = container.read(hostSettingsProvider).deviceLinkServers;
    expect(first, hasLength(1));
    await tester.runAsync(() async {
      final phone = await MockPhone.create(wallet);
      await phone.link(desk, servers: old);
      desk.closeLink(); // as the dialog does when it closes on Linked
      await desk.unlinkAll();
    });
    await settle(tester);
    expect(desk.book.devices, isEmpty);
    expect(desk.book.servers, old, reason: 'the old set stays in the book');
    await tester.tap(find.byKey(devicesLinkKey));
    await settle(tester);
    expect(desk.link?.phase, LinkPhase.waiting);
    expect(desk.link?.servers, first);
    await end(tester);
  });

  testWidgets('an empty mailbox list: Show QR code is disabled and the dialog opens on Paste', (tester) async {
    final desk = await show(tester, const DevicesSettingsBlock());
    final settings = container.read(hostSettingsProvider);
    await container.read(hostSettingsProvider.notifier).setAll({
      'mailboxes.removed': [...settings.config.mailboxesShipped],
      'mailboxes.added': const <String>[],
    });
    await tester.tap(find.byKey(devicesLinkKey));
    await settle(tester);
    expect(find.byType(ESpinner), findsNothing);
    expect(find.byKey(deskLinkPasteFieldKey), findsOneWidget);
    await tester.tap(find.text(_l.linkShow), warnIfMissed: false);
    await settle(tester);
    expect(find.byKey(deskLinkPasteFieldKey), findsOneWidget, reason: 'Show QR code does nothing');
    expect(desk.link, isNull);
    await end(tester);
  });

  testWidgets('a pasted code from another computer answers the link', (tester) async {
    final desk = await show(tester, const DevicesSettingsBlock());
    final phone = (await tester.runAsync(() => MockPhone.create(wallet, name: 'Laptop')))!;
    await tester.runAsync(() => phone.service.startShowing(const ['epicbox.epiccash.com']));
    final code = phone.service.link!.code!;

    await tester.tap(find.byKey(devicesLinkKey));
    await settle(tester);
    await tester.tap(find.text(_l.linkPaste));
    await settle(tester);
    await tester.enterText(find.byKey(deskLinkPasteFieldKey), code);
    await tester.tap(find.byKey(deskLinkGoKey));
    await settle(tester);
    await tester.runAsync(() => phone.rounds(desk));
    await settle(tester);
    expect(desk.link?.phase, LinkPhase.done);
    expect(desk.book.devices.single.name, 'Laptop');
    expect(phone.service.book.devices.single.name, matches(r'^Desktop [0-9A-F]{4}$'));
    await end(tester);
  });

  testWidgets('a pasted code that was used already: Paste another code goes back to the field', (tester) async {
    final desk = await show(tester, const DevicesSettingsBlock());
    final phone = (await tester.runAsync(() => MockPhone.create(wallet, name: 'Laptop')))!;
    final other = (await tester.runAsync(() => MockPhone.create(wallet, name: 'Tablet')))!;
    await tester.runAsync(() => phone.service.startShowing(const ['epicbox.epiccash.com']));
    final code = phone.service.link!.code!;
    // Another device took the code first.
    await tester.runAsync(() => other.service.startScanned(code));

    await tester.tap(find.byKey(devicesLinkKey));
    await settle(tester);
    await tester.tap(find.text(_l.linkPaste));
    await settle(tester);
    await tester.enterText(find.byKey(deskLinkPasteFieldKey), code);
    await tester.tap(find.byKey(deskLinkGoKey));
    await settle(tester);
    expect(desk.link?.failure, LinkFailure.notFound);
    expect(find.text(_l.linkFailNotFound), findsOneWidget);
    await tester.tap(find.byKey(deskLinkPasteAnotherKey));
    await settle(tester);
    expect(desk.link, isNull);
    expect(find.byKey(deskLinkPasteFieldKey), findsOneWidget);
    expect(tester.widget<EInput>(find.byKey(deskLinkPasteFieldKey)).controller!.text, isEmpty);
    await end(tester);
  });

  testWidgets('a third device\'s code while one is linked: Replace asks, then removes the linked device', (tester) async {
    final desk = await show(tester, const DevicesSettingsBlock());
    final phone = await linkedPhone(tester, desk);
    final third = (await tester.runAsync(() => MockPhone.create(wallet, name: 'Laptop')))!;
    await tester.runAsync(() => third.service.startShowing(const ['epicbox.epiccash.com']));
    final code = third.service.link!.code!;
    await settle(tester);

    // Linked already: the button is gone; the dialog opens from the paste of an invite elsewhere.
    expect(find.byKey(devicesLinkKey), findsNothing);
    unawaited(showDeskLinkDevice(tester.element(find.byType(DevicesSettingsBlock)), pasted: code));
    await settle(tester);
    await tester.runAsync(() => third.rounds(desk));
    await settle(tester);
    expect(desk.link?.failure, LinkFailure.tooMany);
    expect(third.service.link?.failure, LinkFailure.full);
    expect(find.byKey(deskLinkReplaceKey), findsOneWidget);
    expect(find.text('Replace Phone?'), findsOneWidget);
    await tester.tap(find.byKey(deskLinkReplaceKey));
    await settle(tester);
    expect(find.text('A new device asked to link. Only one can be linked, so Phone would be removed.'), findsOneWidget);
    await tester.tap(find.byKey(deskLinkReplaceConfirmKey));
    await settle(tester);
    await tester.runAsync(() => phone.rounds(desk));
    await settle(tester);
    expect(desk.book.devices, isEmpty);
    expect(phone.service.book.removedBy, matches(r'^Desktop [0-9A-F]{4}$'));
    await end(tester);
  });

  testWidgets('a pasted code of another wallet is refused at once, before it is answered', (tester) async {
    final desk = await show(tester, const DevicesSettingsBlock());
    final phone = (await tester.runAsync(() => MockPhone.create(wallet, name: 'Laptop', walletKey: 'esAnotherWalletKey')))!;
    await tester.runAsync(() => phone.service.startShowing(const ['epicbox.epiccash.com']));
    final code = phone.service.link!.code!;

    await tester.tap(find.byKey(devicesLinkKey));
    await settle(tester);
    await tester.tap(find.text(_l.linkPaste));
    await settle(tester);
    await tester.enterText(find.byKey(deskLinkPasteFieldKey), code);
    await tester.tap(find.byKey(deskLinkGoKey));
    await settle(tester);
    expect(desk.link?.phase, LinkPhase.failed);
    expect(desk.link?.failure, LinkFailure.otherWalletCode);
    expect(find.text('This invite is from a different wallet. Both devices need the same wallet, with the same recovery phrase.'), findsOneWidget);
    await tester.runAsync(() => phone.rounds(desk));
    expect(phone.service.link?.phase, LinkPhase.waiting);
    expect(desk.book.devices, isEmpty);
    await end(tester);
  });

  testWidgets('a text that is no device code is refused in the paste tab', (tester) async {
    await show(tester, const DevicesSettingsBlock());
    await tester.tap(find.byKey(devicesLinkKey));
    await settle(tester);
    await tester.tap(find.text(_l.linkPaste));
    await settle(tester);
    await tester.enterText(find.byKey(deskLinkPasteFieldKey), 'epiccash://pair/abc');
    await tester.tap(find.byKey(deskLinkGoKey));
    await settle(tester);
    expect(find.text(_l.linkFailInvalid), findsOneWidget);
    await end(tester);
  });

  testWidgets('Epicbox off: Link a device stays enabled, and the linked device has no Epicbox line', (tester) async {
    final desk = await show(tester, const DevicesSettingsBlock());
    // The switch is also the app-wide gate ([NetGate]): put it back for the tests after.
    Future<void> epicbox(bool on) => tester.runAsync(
      () => container.read(deskProvider.notifier).saveSettings(container.read(deskProvider).settings.copyWith(payments: container.read(deskProvider).settings.payments.copyWith(epicbox: on))),
    );
    addTearDown(() => NetGate.setEpicbox(true));
    await epicbox(false);
    await settle(tester);
    expect(tester.widget<EButton>(find.byKey(devicesLinkKey)).onPressed, isNotNull);
    await epicbox(true);
    await settle(tester);
    final phone = await linkedPhone(tester, desk);
    await settle(tester);
    await epicbox(false);
    await settle(tester);
    expect(find.text('Epicbox is off: Phone does not see this device’s payments.'), findsNothing);
    expect(find.byKey(ValueKey('dev-remove-${phone.service.book.deviceId}')), findsOneWidget);
    await epicbox(true);
    await end(tester);
  });

  testWidgets('the phone writes another wire version: the update line under it', (tester) async {
    final desk = await show(tester, const DevicesSettingsBlock());
    final phone = await linkedPhone(tester, desk);
    final d = desk.book.devices.single;
    final bytes = Notice(v: 3, type: NoticeType.rename, id: 'f' * 32, seq: 1, dev: phone.service.book.deviceId, ts: 1, body: const {'name': 'x'}).encode();
    wallet.pairing.receivePayload(d.pairings.values.first, bytes);
    await tester.runAsync(() => desk.sync(DeviceSyncTrigger.tick));
    await settle(tester);
    expect(desk.book.devices.single.otherVersion, 3);
    expect(find.byKey(devicesUpdateOtherKey), findsOneWidget);
    expect(find.text('Update the app on Phone so both devices keep showing every payment.'), findsOneWidget);
    await end(tester);
  });

  testWidgets("the phone's payment holds its coin here until Release by hand", (tester) async {
    final desk = await show(tester, const DevicesSettingsBlock());
    final phone = await linkedPhone(tester, desk);
    final coin = mockCommitment(6);
    final before = (await tester.runAsync(wallet.balance))!;
    await tester.runAsync(() => phone.makePayment(desk, commitment: coin, message: 'Rent'));
    await settle(tester);

    final hold = desk.book.holds.single;
    expect(hold.state, HoldState.held);
    expect(hold.deviceName, 'Phone');

    // The balance moves the coin from spendable to locked; the outputs name the payment.
    final after = (await tester.runAsync(wallet.balance))!;
    final value = 750000000;
    expect(after.spendable, before.spendable - value);
    expect(after.locked, before.locked + value);
    expect(after.total, before.total);
    final held = (await tester.runAsync(wallet.outputs))!.singleWhere((o) => o.commitment == coin);
    expect(held.word, OutputWord.locked);
    expect(held.heldBy, 'Phone');

    // The history has the row, pending, from the phone.
    final rows = (await tester.runAsync(wallet.transactions))!.where((t) => t.deviceName != null).toList();
    expect(rows.single.deviceName, 'Phone');
    expect(rows.single.state, TxState.waitingRecipient);
    expect(rows.single.message, 'Rent');

    // Settings lists it, with Release; the confirm says it may still be finishing.
    expect(find.byKey(devicesHeldKey), findsOneWidget);
    expect(find.text("For a payment on Phone"), findsOneWidget);
    await tester.tap(find.text('Release'));
    await settle(tester);
    expect(find.text('Release this amount?'), findsOneWidget);
    expect(find.textContaining('may still finish this payment'), findsOneWidget);
    await tester.tap(find.byKey(devicesReleaseConfirmKey));
    await settle(tester);
    expect(desk.book.holds.single.state, HoldState.byHand);
    expect(find.byKey(devicesHeldKey), findsNothing, reason: 'the empty Set aside group is hidden');

    // Released here: the coin is spendable again, and the row reads that the phone may still send it.
    final freed = (await tester.runAsync(wallet.balance))!;
    expect(freed.spendable, before.spendable);
    final row = (await tester.runAsync(wallet.transactions))!.singleWhere((t) => t.deviceName != null);
    expect(row.deviceEnding, DeviceEnding.releasedHere);
    expect(statusOf(englishStrings, row).$2, ETone.neutral, reason: 'released here is neutral, no warning');
    await end(tester);
  });

  testWidgets("the phone's payment ends there: the coin is free here and the row says how", (tester) async {
    final desk = await show(tester, const DevicesSettingsBlock());
    final phone = await linkedPhone(tester, desk);
    final coin = mockCommitment(6);
    final before = (await tester.runAsync(wallet.balance))!;
    await tester.runAsync(() => phone.makePayment(desk, commitment: coin));
    await tester.runAsync(() => phone.end(desk, commitment: coin, reason: CancelReason.failed));
    await settle(tester);
    expect(desk.book.holds.single.state, HoldState.released);
    final after = (await tester.runAsync(wallet.balance))!;
    expect(after.spendable, before.spendable);
    final row = (await tester.runAsync(wallet.transactions))!.singleWhere((t) => t.deviceName != null);
    expect(row.deviceEnding, DeviceEnding.failed);
    expect(row.deviceWhy, 'notDelivered');
    final l = englishStrings;
    expect(statusOf(l, row), ('Failed on Phone', ETone.warn), reason: 'a failure is the one ending in warn');
    expect(deviceEndingLine(l, row.deviceEnding!, 'Phone', row.deviceWhy), contains('could not deliver'));
    await end(tester);
  });

  testWidgets('removing a device asks first and says the device can still spend', (tester) async {
    final desk = await show(tester, const DevicesSettingsBlock());
    final phone = await linkedPhone(tester, desk);
    await settle(tester);
    expect(phone.service.book.devices, isNotEmpty);
    await tester.tap(find.byKey(ValueKey('dev-remove-${desk.book.devices.single.deviceId}')));
    await settle(tester);
    expect(find.text('Remove Phone?'), findsOneWidget);
    expect(find.textContaining('Phone still has the wallet and can pay from it'), findsOneWidget);
    await tester.tap(find.byKey(devicesRemoveConfirmKey));
    await settle(tester);
    expect(desk.book.devices, isEmpty);
    await end(tester);
  });

  testWidgets('Delete wallet unlinks the devices only once the password is right', (tester) async {
    final desk = await show(tester, Builder(builder: (context) => TextButton(onPressed: () => showDeleteWalletDialog(context), child: const Text('open'))));
    final phone = await linkedPhone(tester, desk);
    await settle(tester);
    final id = container.read(deskProvider).account!.id;
    await tester.tap(find.text('open'));
    await settle(tester, 10);
    Future<void> delete(String password) async {
      await tester.enterText(find.descendant(of: find.byType(Dialog), matching: find.byType(EditableText)), password);
      await tester.pump();
      await tester.tap(find.widgetWithText(EButton, 'Delete wallet'));
      await settle(tester, 20);
    }

    await tester.tap(find.byType(ECheckbox));
    await tester.pump();
    await delete('wrong');
    expect(find.text(_l.deskErrWrongPassword), findsOneWidget);
    expect(container.read(deskProvider).account?.id, id, reason: 'the wallet stays');
    expect(desk.book.devices, hasLength(1), reason: 'and so does its linked device');
    expect(phone.service.book.devices, hasLength(1));

    await delete('secret-pass');
    expect(find.byType(Dialog), findsNothing);
    expect((await tester.runAsync(wallet.wallets))!.map((w) => w.id), isNot(contains(id)));
    expect(desk.book.devices, isEmpty);
    await end(tester);
  });

  testWidgets('Linked devices cannot be turned off: a stored off is ignored (item 10)', (tester) async {
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    container.read(deskDeviceServiceProvider);
    expect(inviteHandler(InviteKind.deviceLink), isNotNull, reason: 'on: a device link opens the link dialog');
    final s = container.read(deskProvider).settings;
    await tester.runAsync(() => container.read(deskProvider.notifier).saveSettings(s.copyWith(advanced: s.advanced.withFeature(AdvancedFeature.linkedDevices, false))));
    expect(container.read(deskLinkedDevicesOnProvider), isTrue);
    expect(container.read(deskDeviceServiceProvider), isNotNull);
    expect(inviteHandler(InviteKind.deviceLink), isNotNull);
    container.dispose();
  });
}
