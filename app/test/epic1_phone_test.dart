// SPDX-License-Identifier: Apache-2.0
// epic1 payments on the phone, a payment method beside the classic ones: its row in Settings ›
// Payments (applies at once), the epic1 address as Receive's main code with its request link,
// the link flow on Send beside the classic form, Sent, the stop that says epic1 is off for its
// links, codes and files, and contacts paid through either.
import 'dart:async' show Completer;
import 'dart:io' show File;

import 'package:epic_wallet/src/connection_state.dart' show nodeSettle;
import 'package:epic_wallet/src/amount.dart' show epicFor;
import 'package:epic_wallet/src/btlabs_public.dart' show parseBundledCurrencies;
import 'package:epic_wallet/src/connection_state.dart' show WalletStatusNotifier, walletStatusProvider;
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/epicmail_mark.dart' show EpicmailName;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/log.dart' show AppLog, MemoryLogSink;
import 'package:epic_wallet/src/mailboxes.dart' show storeMailboxEdit;
import 'package:epic_wallet/src/payment_prefs.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/rates/rates_models.dart' show CurrencyCatalog;
import 'package:epic_wallet/src/rates/rates_providers.dart' show CurrencyCatalogNotifier, currencyCatalogProvider;
import 'package:epic_wallet/src/settings.dart' show appSettingsProvider;
import 'package:epic_wallet/src/relay_directory.dart';
import 'package:epic_wallet/src/send_preflight.dart' show FakeRelayProbe, relayProbeProvider;
import 'package:epic_wallet/src/settings_file/host_settings.dart' show HostSettings, hostSettings;
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/first_payment/sent_moment.dart' show SentMomentPage;
import 'package:epic_wallet/src/ui/backup_screen.dart' show backedUpProvider;
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/epic1/epic1_common.dart';
import 'package:epic_wallet/src/ui/epic1/epic1_no_shared.dart';
import 'package:epic_wallet/src/ui/epic1/epic1_receive.dart';
import 'package:epic_wallet/src/ui/epic1/epic1_send.dart';
import 'package:epic_wallet/src/ui/epic1/epic1_settings.dart';
import 'package:epic_wallet/src/ui/in_person/in_person_entry.dart' show openScannedInPerson;
import 'package:epic_wallet/src/ui/in_person/in_person_screens.dart' show InPersonFormScreen;
import 'package:epic_wallet/src/ui/kit/kit_button.dart' show KitButton;
import 'package:epic_wallet/src/ui/kit/kit_copy.dart' show KitCopyButton;
import 'package:epic_wallet/src/ui/kit/kit_headers.dart' show KitFlowHeader;
import 'package:epic_wallet/src/ui/kit/kit_row.dart' show KitSwitch;
import 'package:epic_wallet/src/ui/mailboxes_sheet.dart';
import 'package:epic_wallet/src/ui/receive_other.dart' show ReceiveInPersonPage, receiveOtherCodeRowKey;
import 'package:epic_wallet/src/ui/receive_screen.dart';
import 'package:epic_wallet/src/ui/scan_route.dart' show openEpic1Text;
import 'package:epic_wallet/src/ui/scan_screen.dart' show FakeQrScanner, qrScannerProvider;
import 'package:epic_wallet/src/ui/send_screen.dart';
import 'package:epic_wallet/src/ui/slate_file_screen.dart' show SlateFileScreen;
import 'package:epic_wallet/src/ui/settings_screen.dart';
import 'package:epic_wallet/src/ui/status.dart' show EpicboxState, NodeState, WalletStatus;
import 'package:epic_wallet/src/ui/status.dart' as status show NodeStatus;
import 'package:epic_wallet/src/ui/theme/epic1_mark.dart' show Epic1Text, Epic1Tile;
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter/foundation.dart' show Uint8List;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'support/send_pin.dart';

final AppLocalizations _l = lookupAppLocalizations(const Locale('en'));

const _config = WalletConfig(
  dataDir: '/w',
  chain: Chain.mainnet,
  nodeUrl: 'https://node.example.invalid',
  epicboxDomain: 'relay.example.invalid',
  epicboxPort: 443,
);

final String _classic = 'es${'a' * 50}@relay.example.invalid';
const _link = 'epic:epic1qlink0000000000000000000000000000?amount=250000000';

class _Open extends SessionNotifier {
  _Open(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

class _Config extends WalletConfigNotifier {
  @override
  WalletConfig? build() => _config;
}

class _NoPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
}

/// One EPIC at [value] in any currency.
class _Price implements PriceSource {
  const _Price(this.value);

  final double value;

  @override
  Future<double?> price(String currency) async => value;
}

/// The bundled currency list, read from the file: JPY with no decimals, as the app has it.
class _Catalog extends CurrencyCatalogNotifier {
  @override
  Future<CurrencyCatalog> build() async => parseBundledCurrencies(File('assets/currencies/currencies.json').readAsStringSync())!;
}

class _NoRelays implements RelayDirectory {
  @override
  Future<List<RelayStatus>> relays(String chain) async => const [];
}

final _forty = WalletSummary(
  lastConfirmedHeight: BigInt.from(2499990),
  minimumConfirmations: BigInt.from(3),
  total: BigInt.from(4000000000),
  spendable: BigInt.from(4000000000),
  awaitingConfirmation: BigInt.zero,
  awaitingFinalization: BigInt.zero,
  immature: BigInt.zero,
  locked: BigInt.zero,
  validatedWithNode: true,
);

/// A session with 40 EPIC and epic1.
FakeWalletSession _session() => FakeWalletSession(summary: _forty)..epic1Fake = FakeEpic1();

/// Its list does not show the payment to a link yet.
class _Unlisted extends FakeWalletSession {
  _Unlisted() : super(summary: _forty) {
    epic1Fake = FakeEpic1();
  }

  @override
  Future<List<TxEntry>> transactions({bool refresh = true}) async => const [];

  @override
  Future<CancelOutcome> cancelTransaction({required int txId}) async {
    cancelledTxIds.add(txId);
    return CancelOutcome.cancelled;
  }
}

/// Holds each link payment until its test lets it end.
class _SlowEpic1 extends FakeEpic1 {
  final holds = <Completer<void>>[];

  @override
  Future<Epic1Payment> payLink({required String link, BigInt? amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    final hold = Completer<void>();
    holds.add(hold);
    await hold.future;
    return super.payLink(link: link, amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options);
  }
}

/// Reads no fee: the node does not answer.
class _NoFee extends FakeWalletSession {
  _NoFee({super.summary});

  @override
  Future<FeeEstimate> estimateFee({required BigInt amount, required BigInt minimumConfirmations, SendOptions? options}) async =>
      throw const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'no node');
}

/// Makes a payment [stores] puts in the list, then fails with an error that does not name it.
class _Unnamed extends FakeEpic1 {
  void Function() stores = () {};

  @override
  Future<Epic1Payment> payLink({required String link, BigInt? amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    calls.add('payLink');
    stores();
    throw const WalletError(kind: WalletErrorKind.io, message: 'disk full');
  }
}

/// The default mailboxes the app ships.
List<String> get _shipped => hostSettings.config.mailboxesShipped;

/// [_session] whose epic1 list is the default one with [added] and without [removed].
FakeWalletSession _mailboxSession({List<String> added = const [], List<String> removed = const []}) {
  final s = _session();
  s.epic1Fake
    ..mailboxShipped = _shipped
    ..mailboxAdded = added
    ..mailboxRemoved = removed;
  return s;
}

/// The shown status with Epicbox in [epicbox] and the node online.
class _Epicbox extends WalletStatusNotifier {
  _Epicbox(this.epicbox);

  final EpicboxState? epicbox;

  @override
  WalletStatus build() => (node: const status.NodeStatus(NodeState.online), epicbox: epicbox);
}

Future<ProviderContainer> _pump(
  WidgetTester tester,
  FakeWalletSession session,
  Widget home, {
  FakeWalletService? service,
  bool epic1 = true,
  PaymentPrefs? payments,
  String? receiveCode,
  double? price,
  String? currency,
  List<Override> extra = const [],
}) async {
  final store = sendPinStore()..values['app.network'] = 'mainnet';
  if (currency != null) store.values['app.fiat'] = currency;
  if (receiveCode != null) store.values['app.receive_code'] = receiveCode;
  if (!epic1) store.values['app.payment_prefs'] = PaymentPrefs.defaults.copyWith(epic1: false).encode();
  if (payments != null) store.values['app.payment_prefs'] = payments.encode();
  allowPinCheck(session, service);
  tester.view.physicalSize = const Size(1080, 3300);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        walletServiceProvider.overrideWithValue(service ?? FakeWalletService(session: session)),
        secretStoreProvider.overrideWithValue(store),
        updatePlatformProvider.overrideWithValue(null),
        relayDirectoryProvider.overrideWithValue(_NoRelays()),
        relayProbeProvider.overrideWithValue(FakeRelayProbe()),
        slateFilesProvider.overrideWithValue(FakeSlateFiles()),
        qrScannerProvider.overrideWithValue(FakeQrScanner(supported: false)),
        priceSourceProvider.overrideWithValue(price == null ? _NoPrice() : _Price(price)),
        backedUpProvider.overrideWith((ref) async => true),
        sessionProvider.overrideWith(() => _Open(session)),
        walletConfigProvider.overrideWith(_Config.new),
        ...extra,
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
  // The app watches its settings from the start; a bare page does not, so load them here.
  await container.read(appSettingsProvider.future);
  return container;
}

/// The secret store [_pump] gave the app: where the payment settings are kept.
String? _storedPayments(ProviderContainer c) => (c.read(secretStoreProvider) as dynamic).values['app.payment_prefs'] as String?;

/// The address Receive was last left on, as that store holds it; null before any choice.
String? _storedCode(ProviderContainer c) => (c.read(secretStoreProvider) as dynamic).values['app.receive_code'] as String?;

const _settings = SettingsSectionScreen(section: SettingsSection.transactions);

Finder _key(Key key) => find.byKey(key);

/// A title that names epic1: drawn with the mark, so found by its whole text.
Finder _e1(String text) => find.byWidgetPredicate((w) => w is Epic1Text && w.text == text);

bool _switchOn(WidgetTester tester) =>
    tester.widget<KitSwitch>(find.descendant(of: _key(epic1SwitchKey), matching: find.byType(KitSwitch))).value;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Fifteen frames a tenth of a second apart: for screens with a spinner that never settles.
Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tapFrames(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _frames(tester);
}

void main() {
  // Settings rows write the settings: each test starts from the same ones.
  late HostSettings saved;
  setUp(() => saved = hostSettings);
  tearDown(() => hostSettings = saved);

  group('Settings › Payments', () {
    testWidgets('the epic1 row follows Epicbox, on by default', (tester) async {
      await _pump(tester, _session(), _settings);
      expect(_key(epic1SwitchKey), findsOneWidget);
      expect(_switchOn(tester), isTrue);
      final epicbox = tester.getTopLeft(_key(const ValueKey('tx-epicbox'))).dy;
      final epic1 = tester.getTopLeft(_key(epic1SwitchKey)).dy;
      expect(epicbox, lessThan(epic1));
      // No mode rows, no pending line.
      expect(_e1(_l.deskE1SetSwitch), findsOneWidget);
      // One line under the name, like the other methods.
      expect(find.text(_l.deskE1PhSetLine), findsOneWidget);
    });

    testWidgets('the Settings row of Payments names epic1 while it is on', (tester) async {
      String line(String epicbox) => '$epicbox, ${_l.deskE1SetSwitch}';
      await _pump(tester, _session(), const SettingsScreen());
      expect(find.textContaining(line('Epicbox')), findsOneWidget);
    });

    testWidgets('the Settings row of Payments leaves epic1 out while it is off', (tester) async {
      await _pump(tester, _session(), const SettingsScreen(), epic1: false);
      expect(find.textContaining(_l.deskE1SetSwitch), findsNothing);
    });

    testWidgets('turning it off applies at once, the setting is kept', (tester) async {
      final container = await _pump(tester, _session(), _settings);
      await _tap(tester, _key(epic1SwitchKey));
      expect(_switchOn(tester), isFalse);
      expect(container.read(epic1OnProvider), isFalse);
      expect(_storedPayments(container), contains('noepic1'));
      expect(_key(const ValueKey('tx-epicbox')), findsOneWidget);

      await _tap(tester, _key(epic1SwitchKey));
      expect(_switchOn(tester), isTrue);
      expect(container.read(epic1OnProvider), isTrue);
    });

    testWidgets('a wallet that kept it off opens with it off', (tester) async {
      final container = await _pump(tester, _session(), _settings, epic1: false);
      expect(_switchOn(tester), isFalse);
      expect(container.read(epic1OnProvider), isFalse);
    });
  });

  group('Receive', () {
    const receive = SlotScaffold(body: ReceiveView());

    ReceiveAddressBlock block(WidgetTester tester) => tester.widget<ReceiveAddressBlock>(find.byType(ReceiveAddressBlock));

    /// The request link Copy link and Share act on; null while they act on the bare address.
    String? shownLink(WidgetTester tester) => block(tester).link;

    /// What the Copy button under the address copies, and its label.
    String copied(WidgetTester tester) => tester.widget<KitCopyButton>(_key(epic1CopyLinkKey)).text!() as String;
    String copyLabel(WidgetTester tester) => tester.widget<KitCopyButton>(_key(epic1CopyLinkKey)).label;
    String qr(WidgetTester tester) => tester.widget<ReceiveQr>(find.byType(ReceiveQr)).address;

    testWidgets('epic1 on: the epic1 address is the main code, the Legacy Epicbox address in one row under it', (tester) async {
      final session = _session();
      await _pump(tester, session, receive);
      expect(_key(receiveEpic1AddressKey), findsOneWidget);
      expect(_key(receiveAddressKey), findsNothing);
      expect(find.bySemanticsLabel(_l.receiveEpic1QrLabel), findsOneWidget);
      // One code on screen: the Legacy Epicbox address is a row with Copy and Show QR code.
      expect(find.byType(ReceiveQr), findsOneWidget);
      expect(find.descendant(of: _key(receiveOtherCodeKey), matching: find.text(_l.deskSlSetupEpicboxOn)), findsOneWidget);
      expect(_key(epic1CopyLinkKey), findsOneWidget);
      expect(_key(epic1AskAmountKey), findsOneWidget);
      expect(_key(epic1RequestStripKey), findsNothing);
      expect(_key(epic1ListeningKey), findsOneWidget);
      // The address block holds the bare address and its buttons act on it: no `epic:` is shown
      // or copied. The code alone holds the link, as the core's upper-case text.
      final shown = block(tester);
      expect(shown.address, startsWith('epic1'));
      expect(shown.link, isNull);
      expect(copied(tester), shown.address);
      expect(copyLabel(tester), _l.commonCopy);
      expect(qr(tester), 'epic:${shown.address}'.toUpperCase());
      expect(shown.qr, qr(tester));
      expect(session.epic1Fake.calls, contains('publicLink'));
      expect(session.epic1Fake.calls, isNot(contains('makeLink')));
      expect(find.text(_l.phoneRecvOtherLine), findsOneWidget);
    });

    testWidgets('Ask for an amount turns the link into a request link in place; reopening fills the sheet; Clear goes back', (tester) async {
      final session = _session();
      await _pump(tester, session, receive);
      final payment = 'epic:${block(tester).address}';
      await _tap(tester, _key(epic1AskAmountKey));
      // Nothing given: Make link waits.
      expect(tester.widget<KitButton>(_key(epic1MakeLinkKey)).onPressed, isNull);
      await tester.enterText(_key(epic1AmountFieldKey), '2');
      await tester.enterText(_key(epic1MessageFieldKey), 'Lunch');
      await tester.pumpAndSettle();
      await _tap(tester, _key(epic1MakeLinkKey));
      expect(session.epic1Fake.calls, contains('makeLink'));
      // A request is a link: only it carries the amount and the message.
      expect(shownLink(tester), '$payment?amount=200000000&message=Lunch');
      expect(copied(tester), shownLink(tester));
      expect(copyLabel(tester), _l.deskE1PhCopyLink);
      expect(qr(tester), shownLink(tester));
      expect(find.bySemanticsLabel(_l.deskRecvRequestQrLabel), findsOneWidget);
      final strip = _key(epic1RequestStripKey);
      expect(find.descendant(of: strip, matching: find.text(_l.deskE1PhLinkAsks(epicFor(_l, BigInt.from(200000000))))), findsOneWidget);
      expect(find.descendant(of: strip, matching: find.text('Lunch')), findsOneWidget);
      // The address stays the bare address.
      expect(tester.widget<ReceiveAddressBlock>(find.byType(ReceiveAddressBlock)).address, isNot(contains('?')));

      await _tap(tester, _key(epic1AskAmountKey));
      expect(tester.widget<TextField>(_key(epic1AmountFieldKey)).controller!.text, '2');
      expect(tester.widget<TextField>(_key(epic1MessageFieldKey)).controller!.text, 'Lunch');
      await _tap(tester, find.text(_l.commonCancel));
      expect(_key(epic1RequestStripKey), findsOneWidget);

      await _tap(tester, _key(epic1ClearRequestKey));
      expect(_key(epic1RequestStripKey), findsNothing);
      expect(shownLink(tester), isNull);
      expect(copied(tester), block(tester).address);
      expect(find.bySemanticsLabel(_l.receiveEpic1QrLabel), findsOneWidget);
    });

    testWidgets('Share sends the bare address; with a request it sends the request link', (tester) async {
      final container = await _pump(tester, _session(), receive);
      // Text only, so no card is rendered here (receive_test.dart draws the card).
      final files = container.read(slateFilesProvider) as FakeSlateFiles..canShare = false;
      final address = block(tester).address;
      await _tap(tester, _key(epic1ShareLinkKey));
      expect(files.sharedTexts, [address]);

      await _tap(tester, _key(epic1AskAmountKey));
      await tester.enterText(_key(epic1AmountFieldKey), '2');
      await tester.pumpAndSettle();
      await _tap(tester, _key(epic1MakeLinkKey));
      await _tap(tester, _key(epic1ShareLinkKey));
      expect(files.sharedTexts, [address, 'epic:$address?amount=200000000']);
    });

    testWidgets('a message alone makes a request link that asks any amount', (tester) async {
      await _pump(tester, _session(), receive);
      await _tap(tester, _key(epic1AskAmountKey));
      await tester.enterText(_key(epic1MessageFieldKey), 'Rent');
      await tester.pumpAndSettle();
      await _tap(tester, _key(epic1MakeLinkKey));
      expect(shownLink(tester), endsWith('?message=Rent'));
      expect(find.descendant(of: _key(epic1RequestStripKey), matching: find.text(_l.deskE1PhAnyAmount)), findsOneWidget);
    });

    testWidgets('a message the core refuses shows under its field and the sheet stays', (tester) async {
      final session = _session();
      await _pump(tester, session, receive);
      await _tap(tester, _key(epic1AskAmountKey));
      await tester.enterText(_key(epic1MessageFieldKey), 'Bad');
      await tester.pumpAndSettle();
      session.epic1Fake.failNext = const WalletError(kind: WalletErrorKind.epic1MessageInvalid, message: 'message');
      await _tap(tester, _key(epic1MakeLinkKey));
      expect(_key(epic1MakeLinkKey), findsOneWidget);
      expect(find.text(_l.deskE1ErrMessageInvalid), findsOneWidget);
      await _tap(tester, find.text(_l.commonCancel));
      expect(_key(epic1RequestStripKey), findsNothing);
    });

    testWidgets('leaving Receive drops the request: a reopened Receive shows the address alone', (tester) async {
      final session = _session();
      await _pump(tester, session, receive);
      expect(shownLink(tester), isNull);
      await _tap(tester, _key(epic1AskAmountKey));
      await tester.enterText(_key(epic1AmountFieldKey), '1');
      await tester.pumpAndSettle();
      await _tap(tester, _key(epic1MakeLinkKey));
      expect(shownLink(tester), isNotNull);
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, session, receive);
      expect(shownLink(tester), isNull);
      expect(_key(epic1RequestStripKey), findsNothing);
    });

    testWidgets('Show QR code swaps the two addresses in place, both ways; a reopened Receive keeps the choice', (tester) async {
      final session = _session();
      var c = await _pump(tester, session, receive);
      expect(_storedCode(c), isNull);
      final code = tester.getTopLeft(find.byType(ReceiveQr));
      final row = tester.getTopLeft(_key(receiveOtherCodeKey));
      await _tap(tester, _key(receiveShowCodeKey));
      expect(_key(receiveAddressKey), findsOneWidget);
      expect(_key(receiveEpic1AddressKey), findsNothing);
      expect(find.byType(ReceiveQr), findsOneWidget);
      expect(find.bySemanticsLabel(_l.receiveEpic1QrLabel), findsNothing);
      expect(find.descendant(of: _key(receiveOtherCodeKey), matching: find.text(_l.receiveEpic1Label)), findsOneWidget);
      // The same layout: the code where it was, the other address's row still under the address.
      expect(tester.getTopLeft(find.byType(ReceiveQr)), code);
      expect(tester.getTopLeft(_key(receiveOtherCodeKey)).dx, row.dx);
      expect(tester.getTopLeft(_key(receiveOtherCodeKey)).dy, greaterThan(tester.getBottomLeft(_key(receiveAddressKey)).dy));
      expect(_storedCode(c), 'epicbox');

      // A reopened Receive, as after a restart: the store's value decides.
      await tester.pumpWidget(const SizedBox());
      c = await _pump(tester, session, receive, receiveCode: 'epicbox');
      expect(_key(receiveAddressKey), findsOneWidget);
      expect(_key(receiveEpic1AddressKey), findsNothing);

      await _tap(tester, _key(receiveShowCodeKey));
      expect(_key(receiveEpic1AddressKey), findsOneWidget);
      expect(_key(receiveAddressKey), findsNothing);
      expect(_storedCode(c), 'epic1');
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, session, receive, receiveCode: 'epic1');
      expect(_key(receiveEpic1AddressKey), findsOneWidget);
    });

    testWidgets('Other ways to receive leads with the address not shown; a tap swaps the code and keeps the choice', (tester) async {
      final session = _session();
      final c = await _pump(tester, session, receive);
      await _tap(tester, find.text(_l.phoneRecvOther));
      expect(find.descendant(of: _key(receiveOtherCodeRowKey), matching: find.text(_l.deskSlSetupEpicboxOn)), findsOneWidget);
      expect(find.descendant(of: _key(receiveOtherCodeRowKey), matching: find.text(_l.phoneRecvOtherCodeLine)), findsOneWidget);
      await _tap(tester, _key(receiveOtherCodeRowKey));
      expect(_key(receiveOtherCodeRowKey), findsNothing);
      expect(_key(receiveAddressKey), findsOneWidget);
      expect(_key(receiveEpic1AddressKey), findsNothing);
      expect(_storedCode(c), 'epicbox');

      await _tap(tester, find.text(_l.phoneRecvOther));
      expect(find.descendant(of: _key(receiveOtherCodeRowKey), matching: find.text(_l.receiveEpic1Label)), findsOneWidget);
      await _tap(tester, _key(receiveOtherCodeRowKey));
      expect(_key(receiveEpic1AddressKey), findsOneWidget);
      expect(_key(receiveAddressKey), findsNothing);
      expect(_storedCode(c), 'epic1');
    });

    testWidgets('a kept Epicbox choice with the Legacy Epicbox address off: the epic1 address, and the choice waits', (tester) async {
      final c = await _pump(tester, _session(), receive, payments: PaymentPrefs.defaults.copyWith(epicbox: false), receiveCode: 'epicbox');
      expect(_key(receiveEpic1AddressKey), findsOneWidget);
      expect(_key(receiveOtherCodeKey), findsNothing);
      expect(_storedCode(c), 'epicbox');
      await _tap(tester, find.text(_l.phoneRecvOther));
      expect(_key(receiveOtherCodeRowKey), findsNothing);
    });

    testWidgets('an asked amount shows the epic1 code; choosing the Epicbox address clears it', (tester) async {
      final session = _session();
      final c = await _pump(tester, session, receive, receiveCode: 'epicbox');
      expect(_key(receiveAddressKey), findsOneWidget);
      // Asked from the Epicbox view: the request is an epic1 link, so its code takes the place.
      await _tap(tester, _key(epic1AskAmountKey));
      await tester.enterText(_key(epic1AmountFieldKey), '1');
      await tester.pumpAndSettle();
      await _tap(tester, _key(epic1MakeLinkKey));
      expect(_key(epic1RequestStripKey), findsOneWidget);
      expect(_key(receiveEpic1AddressKey), findsOneWidget);
      expect(_key(receiveAddressKey), findsNothing);
      await _tap(tester, _key(receiveShowCodeKey));
      expect(_key(receiveAddressKey), findsOneWidget);
      expect(_key(epic1RequestStripKey), findsNothing);
      expect(_storedCode(c), 'epicbox');
    });

    testWidgets('Legacy Epicbox address off: the epic1 address alone, no row under it', (tester) async {
      final session = _session();
      await _pump(tester, session, receive, payments: PaymentPrefs.defaults.copyWith(epicbox: false));
      expect(_key(receiveEpic1AddressKey), findsOneWidget);
      expect(_key(receiveOtherCodeKey), findsNothing);
      expect(_key(epic1AskAmountKey), findsOneWidget);
    });

    testWidgets('epic1 off: the Epicbox address, no epic1 parts', (tester) async {
      final session = _session();
      await _pump(tester, session, receive, epic1: false);
      expect(_key(receiveAddressKey), findsOneWidget);
      expect(_key(receiveOtherCodeKey), findsNothing);
      expect(_key(epic1AskAmountKey), findsNothing);
      expect(find.text(_l.phoneRecvOtherLine), findsOneWidget);
      expect(session.epic1Fake.calls, isNot(contains('makeLink')));
    });

    testWidgets('turned off in Settings, Receive shows the Epicbox address at once', (tester) async {
      final session = _session();
      await _pump(tester, session, _settings);
      await _tap(tester, _key(epic1SwitchKey));
      Navigator.of(tester.element(find.byType(SettingsSectionScreen))).push(MaterialPageRoute<void>(builder: (_) => receive));
      await tester.pumpAndSettle();
      expect(_key(receiveAddressKey), findsOneWidget);
      expect(_key(receiveEpic1AddressKey), findsNothing);
    });

    testWidgets('In person offers Request in person while epic1 is on', (tester) async {
      await _pump(tester, _session(), const ReceiveInPersonPage());
      expect(_key(epic1RequestInPersonKey), findsOneWidget);
    });

    testWidgets('the listening line follows the mailboxes, whatever the Epicbox server does', (tester) async {
      const host = 'one.example';
      final answered = DateTime.now();
      for (final (health, word) in [
        (MailboxHealth(push: true, lastSuccess: answered), null),
        (MailboxHealth(push: false, lastSuccess: answered), null),
        (const MailboxHealth(), _l.deskMbStateConnecting),
        (const MailboxHealth(failures: 3), _l.deskRecvNoMailbox),
      ]) {
        final session = _session();
        session.epic1Fake
          ..mailboxShipped = [host]
          ..mailboxHealth[mailboxKey(host)] = health;
        await _pump(tester, session, receive, extra: [walletStatusProvider.overrideWith(() => _Epicbox(EpicboxState.offline))]);
        if (word == _l.deskRecvNoMailbox) await tester.pump(nodeSettle);
        Finder inLine(Finder f) => find.descendant(of: _key(epic1ListeningKey), matching: f);
        // Null: "Connected · Epicmail".
        expect(inLine(find.byType(EpicmailName)), word == null ? findsOneWidget : findsNothing);
        if (word != null) expect(inLine(find.text(word)), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('Send', () {
    Widget send() => SlotScaffold(appBar: AppBar(), body: SendView(onDone: () {}));

    test('an epic1 link is recognised on both networks', () {
      expect(looksLikeEpic1Link('epic:epic1qlink0000000000000000000000000000'), isTrue);
      expect(looksLikeEpic1Link('epic:tepic1qlink0000000000000000000000000000?epicbox=a%40b'), isTrue);
      expect(looksLikeEpic1Link('tepic1qlink0000000000000000000000000000'), isTrue);
      expect(looksLikeEpic1Link('zzQGPvjAfqxm9VhHSdsTPFQznkQmdKMTiAMEka5d5eQBUXkWivgC'), isFalse);
    });

    testWidgets('epic1 on: the classic form is the start, and a classic address is taken as it always was', (tester) async {
      await _pump(tester, _session(), send());
      expect(_key(sendRecipientFieldKey), findsOneWidget);
      await tester.enterText(_key(sendRecipientFieldKey), _classic);
      await tester.pumpAndSettle();
      expect(find.byType(Epic1LinkSendScreen), findsNothing);
      expect(find.text(_l.netBlockMethodOff(_l.deskE1SetSwitch)), findsNothing);
      expect(_key(epic1FieldSettingsKey), findsNothing);
    });

    testWidgets('no server took the payment: not confirmed, never Sent', (tester) async {
      final session = _session();
      session.epic1Fake
        ..payDelivered = false
        ..onPaid = null;
      await _pump(tester, session, send());
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await _frames(tester);
      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);
      expect(_key(epic1UndeliveredKey), findsOneWidget);
      expect(find.text(_l.deskTxSendUnconfirmed), findsWidgets);
      expect(find.byType(SentMomentPage), findsNothing);
      expect(find.text(_l.paymentSent), findsNothing);
      expect(find.text(_l.deskE1PhWaiting), findsNothing);
      expect(_key(epic1CancelUnlockKey), findsOneWidget);
    });

    testWidgets('epic1 on: a link reviews, waits, then Sent; a classic address works after', (tester) async {
      final session = _session();
      final container = await _pump(tester, session, send());
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await _frames(tester);

      expect(_key(epic1ReviewAmountKey), findsOneWidget);

      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);
      expect(_key(epic1WaitingKey), findsOneWidget);
      expect(_key(epic1CancelUnlockKey), findsOneWidget);

      // The recipient answered: the payment moved on.
      session.transactionsValue = [
        fakeTx(id: 1, slateId: '00000000-0000-4000-8000-000000000002', kind: TxKind.sent, status: TxStatus.awaitingConfirmation),
      ];
      container.invalidate(homeProvider);
      await _frames(tester);
      expect(_key(epic1SentKey), findsOneWidget);
      await _tapFrames(tester, _key(epic1DoneKey));

      // Back on the classic form, empty; a classic address goes on in the same session.
      expect(_key(sendRecipientFieldKey), findsOneWidget);
      expect(tester.widget<TextField>(_key(sendRecipientFieldKey)).controller!.text, isEmpty);
      await tester.enterText(_key(sendRecipientFieldKey), _classic);
      await tester.pumpAndSettle();
      expect(find.byType(Epic1LinkSendScreen), findsNothing);
    });

    testWidgets('Cancel of a waiting payment to a link cancels it here and tells the relay', (tester) async {
      final session = _session();
      final container = await _pump(tester, session, send());
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await _frames(tester);
      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);
      session.transactionsValue = [
        fakeTx(
          id: 1,
          slateId: '00000000-0000-4000-8000-000000000002',
          kind: TxKind.sent,
          status: TxStatus.awaitingRecipient,
          cancellable: true,
          relayCancellable: true,
        ),
      ];
      container.invalidate(homeProvider);
      await _frames(tester);
      await _tapFrames(tester, _key(epic1CancelUnlockKey));
      await _frames(tester);
      expect(session.cancelledTxIds, [1]);
      expect(session.relayCancelledTxIds, [1]);
    });

    testWidgets('Cancel of a payment not listed yet cancels it here and leaves a line in the log', (tester) async {
      final log = MemoryLogSink();
      final before = AppLog.sink;
      AppLog.use(log);
      // It took over what earlier tests logged.
      log.entries.clear();
      addTearDown(() => AppLog.use(before));
      final session = _Unlisted();
      await _pump(tester, session, send());
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await _frames(tester);
      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);
      // The moment of the payment made covers the page first.
      await _frames(tester);
      await _tapFrames(tester, _key(epic1CancelUnlockKey));
      await _frames(tester);
      expect(session.cancelledTxIds, [1]);
      expect(session.relayCancelledTxIds, isEmpty);
      // How it ended, and nothing of the payment.
      expect([for (final e in log.entries) if (e.target == 'dart.cancel') e.message], ['payment not listed yet, cancelled here only: cancelled']);
    });

    testWidgets('epic1 on: the review shows the payee and the link\'s amount in its field, and pays', (tester) async {
      final session = _session();
      await _pump(tester, session, send());
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await _frames(tester);
      expect(tester.widget<TextField>(_key(epic1ReviewAmountKey)).controller!.text, '2.5');
      expect(find.byType(Epic1Tile), findsOneWidget);
      expect(find.text(_l.deskE1FromLink), findsOneWidget);

      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);
      expect(session.epic1Fake.calls, contains('payLink'));
      expect(_key(epic1WaitingKey), findsOneWidget);
    });

    testWidgets('a fee that rose since the review pays nothing: the new one shows, and the next press pays it once', (tester) async {
      final session = _session();
      await _pump(tester, session, send());
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await _frames(tester);
      final risen = session.epic1Fake.builtFee = session.fee + BigInt.from(300000);
      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);
      expect(session.epic1Fake.approvedTx, isEmpty);
      expect(find.text(_l.errorFeeAboveMaximum(epicExact(_l, risen))), findsOneWidget);
      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);
      expect(session.epic1Fake.approvedTx, hasLength(1));
      expect(session.epic1Fake.approvals.map((a) => a!.maxFee), [session.fee, risen]);
      expect(session.epic1Fake.approvals.map((a) => a!.slateId).toSet(), hasLength(1));
    });

    testWidgets('a failed payment that is still stored says it waits in Activity, and Send pays no second time', (tester) async {
      final session = _session();
      await _pump(tester, session, send());
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await _frames(tester);
      await _tapFrames(tester, _key(epic1SendButtonKey));
      // LEPIC could not cancel the payment it made: the error names it.
      session.epic1Fake.failNext = const WalletError(kind: WalletErrorKind.io, message: 'disk full', txId: 7);
      await answerPin(tester, settle: false);
      await _frames(tester);
      expect(session.epic1Fake.calls.where((c) => c == 'payLink'), hasLength(1));
      expect(find.textContaining('The payment waits in Activity'), findsOneWidget);
      expect(tester.widget<BusyButton>(_key(epic1SendButtonKey)).onPressed, isNull);
      // Nor after a change of the amount.
      await tester.enterText(_key(epic1ReviewAmountKey), '3');
      await _frames(tester);
      expect(tester.widget<BusyButton>(_key(epic1SendButtonKey)).onPressed, isNull);
      expect(find.textContaining('The payment waits in Activity'), findsOneWidget);
    });

    testWidgets('a failed payment the error does not name is found in the list: it waits in Activity, and Send pays no second time', (tester) async {
      final session = _session();
      final unnamed = session.epic1Fake = _Unnamed()
        ..stores = () => session.transactionsValue = [
          fakeTx(
            id: 9,
            kind: TxKind.sent,
            status: TxStatus.awaitingRecipient,
            amountDebited: BigInt.from(250700000),
            fee: BigInt.from(700000),
            numInputs: 1,
            numOutputs: 0,
          ),
        ];
      await _pump(tester, session, send());
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await _frames(tester);
      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);
      expect(unnamed.calls.where((c) => c == 'payLink'), hasLength(1));
      expect(find.textContaining('The payment waits in Activity'), findsOneWidget);
      expect(tester.widget<BusyButton>(_key(epic1SendButtonKey)).onPressed, isNull);
    });

    testWidgets('Send waits for the fee of exactly this amount', (tester) async {
      final session = _NoFee(summary: _forty)..epic1Fake = FakeEpic1();
      await _pump(tester, session, send());
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await _frames(tester);
      expect(tester.widget<BusyButton>(_key(epic1SendButtonKey)).onPressed, isNull);
    });

    // Payments that ask no PIN: no sheet stands over the review while it pays.
    Future<(_SlowEpic1, ProviderContainer)> paying(WidgetTester tester) async {
      final slow = _SlowEpic1();
      final session = _session()..epic1Fake = slow;
      final container = await _pump(tester, session, send());
      await container.read(vaultProvider).setPaymentsAskPin(Chain.mainnet, false);
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await _frames(tester);
      await _tapFrames(tester, _key(epic1SendButtonKey));
      expect(slow.holds, hasLength(1));
      return (slow, container);
    }

    testWidgets('while a link is paid Back leaves nothing: the payment ends on its own page', (tester) async {
      final (slow, _) = await paying(tester);
      await tester.binding.handlePopRoute();
      await _frames(tester);
      expect(find.byType(Epic1LinkSendScreen), findsOneWidget);
      expect(tester.widget<KitFlowHeader>(find.descendant(of: find.byType(Epic1LinkSendScreen), matching: find.byType(KitFlowHeader))).showLeading, isFalse);

      slow.holds.single.complete();
      await _frames(tester);
      expect(_key(epic1WaitingKey), findsOneWidget);
    });

    testWidgets('a payment that failed gives Back again', (tester) async {
      final (slow, _) = await paying(tester);
      slow.failNext = const WalletError(kind: WalletErrorKind.io, message: 'no answer');
      slow.holds.single.complete();
      await _frames(tester);
      expect(find.byType(Epic1LinkSendScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await _frames(tester);
      expect(find.byType(Epic1LinkSendScreen), findsNothing);
    });

    testWidgets('the same link opened again while it is paid pays no second time; once paid it can be', (tester) async {
      final (slow, _) = await paying(tester);
      // The link comes in again, from another app say, over the page that pays it.
      tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<Object?>(builder: (_) => const Epic1LinkSendScreen(link: _link)));
      await _frames(tester);
      final again = find.byKey(epic1SendButtonKey);
      expect(again, findsOneWidget);
      await _tapFrames(tester, again);
      expect(slow.holds, hasLength(1));

      slow.holds.single.complete();
      await _frames(tester);
      expect(slow.paid, hasLength(1));
      await _tapFrames(tester, again);
      expect(slow.holds, hasLength(2));
      slow.holds.last.complete();
      await _frames(tester);
      expect(slow.paid, hasLength(2));
    });

    testWidgets('epic1 on: a request link paid with a changed amount and message pays what was changed', (tester) async {
      final session = _session();
      await _pump(tester, session, send());
      await tester.enterText(_key(sendRecipientFieldKey), '$_link&message=Quest');
      await _frames(tester);
      expect(tester.widget<TextField>(_key(epic1ReviewMessageKey)).controller!.text, 'Quest');
      expect(find.text(_l.deskE1FromLink), findsNWidgets(2));
      await tester.enterText(_key(epic1ReviewAmountKey), '3');
      await tester.enterText(_key(epic1ReviewMessageKey), 'Quest two');
      await _frames(tester);
      expect(find.text(_l.deskE1SendLinkAsks(epicText(_l, BigInt.from(250000000)))), findsOneWidget);
      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);
      expect(session.epic1Fake.paid.single, (amount: BigInt.from(300000000), message: 'Quest two'));
      expect(_key(epic1WaitingKey), findsOneWidget);
    });

    testWidgets('epic1 on: the review shows the amount in USD; its pill switches the field, keeping the amount', (tester) async {
      final session = _session();
      await _pump(tester, session, send(), price: 0.5);
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await _frames(tester);
      expect(find.textContaining(r'$1.25'), findsOneWidget);
      // The pill names the unit a tap gives; the link's amount stays, now in USD.
      await _tapFrames(tester, find.text('USD'));
      expect(tester.widget<TextField>(_key(epic1ReviewAmountKey)).controller!.text, '1.25');
      expect(find.text(_l.deskE1FromLink), findsOneWidget);
      expect(find.text('EPIC'), findsOneWidget);
      // Back to EPIC: the exact amount, not one rounded through the fiat figure.
      await _tapFrames(tester, find.text('EPIC'));
      expect(tester.widget<TextField>(_key(epic1ReviewAmountKey)).controller!.text, '2.5');
      // A typed USD amount is paid in EPIC at the price.
      await _tapFrames(tester, find.text('USD'));
      await tester.enterText(_key(epic1ReviewAmountKey), '3');
      await _frames(tester);
      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);
      expect(session.epic1Fake.paid.single.amount, BigInt.from(600000000));
    });

    testWidgets('epic1 on: in JPY the review field takes no decimal mark, as the keypad does, and pays the whole yen', (tester) async {
      final session = _session();
      await _pump(tester, session, send(), price: 100, currency: 'jpy', extra: [currencyCatalogProvider.overrideWith(_Catalog.new)]);
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await _frames(tester);
      await _tapFrames(tester, find.text('JPY'));
      TextField field() => tester.widget<TextField>(_key(epic1ReviewAmountKey));
      // 2.5 EPIC at 100 yen: 250, no decimals; the keyboard has no decimal key.
      expect(field().controller!.text, '250');
      expect(field().keyboardType, const TextInputType.numberWithOptions());
      await tester.enterText(_key(epic1ReviewAmountKey), '5');
      for (final typed in ['5.', '5,', '5.5', '5,5']) {
        await tester.enterText(_key(epic1ReviewAmountKey), typed);
        await tester.pump();
        expect(field().controller!.text, '5', reason: '$typed is refused');
      }
      await _frames(tester);
      expect(find.textContaining('0.05'), findsWidgets, reason: 'the line under the field shows 5 yen in EPIC');
      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);
      expect(session.epic1Fake.paid.single.amount, BigInt.from(5000000));
    });

    testWidgets('epic1 on: in USD the review field takes two decimals, no more', (tester) async {
      final session = _session();
      await _pump(tester, session, send(), price: 0.5, currency: 'usd', extra: [currencyCatalogProvider.overrideWith(_Catalog.new)]);
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await _frames(tester);
      await _tapFrames(tester, find.text('USD'));
      final field = tester.widget<TextField>(_key(epic1ReviewAmountKey));
      expect(field.keyboardType, const TextInputType.numberWithOptions(decimal: true));
      await tester.enterText(_key(epic1ReviewAmountKey), '3.25');
      await tester.enterText(_key(epic1ReviewAmountKey), '3.255');
      await tester.pump();
      expect(field.controller!.text, '3.25');
    });

    for (final bare in ['epic1qlink0000000000000000000000000000', 'EPIC:EPIC1QLINK0000000000000000000000000000']) {
      testWidgets('epic1 on: a bare epic1 address ($bare) is paid as a link without an amount', (tester) async {
        final session = _session();
        BigInt? paid;
        session.epic1Fake.onPaid = (_, amount) {
          paid = amount;
          return 1;
        };
        await _pump(tester, session, send());
        await tester.enterText(_key(sendRecipientFieldKey), bare);
        await _frames(tester);
        expect(find.byType(Epic1LinkSendScreen), findsOneWidget);
        expect(find.byWidgetPredicate((w) => w is TextField && w.key == epic1ReviewAmountKey), findsOneWidget, reason: 'the address asks no amount');
        await tester.enterText(_key(epic1ReviewAmountKey), '2');
        await _frames(tester); // the fee of this amount
        await _tapFrames(tester, _key(epic1SendButtonKey));
        await answerPin(tester, settle: false);
        await _frames(tester);
        expect(session.epic1Fake.calls, contains('payLink'));
        expect(paid, BigInt.from(200000000));
        expect(_key(epic1WaitingKey), findsOneWidget);
      });
    }

    testWidgets('epic1 on: a link with a message paid with the field cleared sends no message', (tester) async {
      final session = _session();
      await _pump(tester, session, send());
      await tester.enterText(_key(sendRecipientFieldKey), '$_link&message=Quest');
      await _frames(tester);
      expect(tester.widget<TextField>(_key(epic1ReviewMessageKey)).controller!.text, 'Quest');
      await tester.enterText(_key(epic1ReviewMessageKey), '');
      await _frames(tester);
      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);
      // The field's text as it is: '' says "no message", where null would take the link's.
      expect(session.epic1Fake.paid.single.message, '');
      expect(session.epic1Fake.sentMessages, [null]);
      expect(_key(epic1WaitingKey), findsOneWidget);
    });

    testWidgets('no shared mailbox: the step adds a default mailbox, pays again without a second PIN, says Added', (tester) async {
      final session = _mailboxSession(removed: _shipped);
      final f = session.epic1Fake;
      f.mailboxAdded = ['mine.example'];
      final container = await _pump(tester, session, send());
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await _frames(tester);
      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);

      // Nothing was sent; the step lists the defaults and waits for a host.
      expect(_key(epic1NoSharedSheetKey), findsOneWidget);
      expect(f.paid, isEmpty);
      expect(tester.widget<BusyButton>(_key(epic1NoSharedAddPayKey)).onPressed, isNull);
      for (final h in _shipped) {
        expect(_key(epic1NoSharedDefaultKey(h)), findsOneWidget);
      }
      await _tapFrames(tester, _key(epic1NoSharedDefaultKey(_shipped.first)));
      expect(tester.widget<TextField>(find.descendant(of: _key(epic1NoSharedFieldKey), matching: find.byType(TextField))).controller!.text, _shipped.first);

      await _tapFrames(tester, _key(epic1NoSharedAddPayKey));
      expect(f.mailboxAdds, [(host: _shipped.first, anyway: false)]);
      expect(hostSettings.mailboxesRemoved, isNot(contains(_shipped.first)), reason: 'the edit is stored');
      expect(_key(epic1NoSharedSheetKey), findsNothing);
      expect(f.paid.single, (amount: BigInt.from(250000000), message: ''));
      expect(_key(epic1WaitingKey), findsOneWidget);
      expect(container.read(noticeProvider).latest?.text, _l.slAdded(_shipped.first));
    });

    testWidgets('no shared mailbox: a failed test offers Add anyway and pay; Cancel goes back to Review', (tester) async {
      final session = _mailboxSession(removed: _shipped);
      final f = session.epic1Fake
        ..mailboxAdded = ['mine.example']
        ..mailboxProbes['theirs.example'] = const MailboxProbe(tls: true, greeting: false, push: false);
      await _pump(tester, session, send());
      await tester.enterText(_key(sendRecipientFieldKey), '$_link&message=Quest');
      await _frames(tester);
      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);

      // Refused at once: a local address.
      await tester.enterText(find.descendant(of: _key(epic1NoSharedFieldKey), matching: find.byType(TextField)), '192.168.1.20');
      await _tapFrames(tester, _key(epic1NoSharedAddPayKey));
      expect(find.text(_l.deskMbRefusedLocal), findsOneWidget);
      expect(f.mailboxAdds, isEmpty);

      await tester.enterText(find.descendant(of: _key(epic1NoSharedFieldKey), matching: find.byType(TextField)), 'theirs.example');
      await _frames(tester);
      await _tapFrames(tester, _key(epic1NoSharedAddPayKey));
      expect(find.text(_l.deskMbProbeFailedTitle('theirs.example')), findsOneWidget);
      expect(find.descendant(of: _key(epic1NoSharedAddPayKey), matching: find.text(_l.deskNsmAddAnywayAndPay)), findsOneWidget);
      expect(f.paid, isEmpty);

      // Cancel: back on Review with the amount and the message kept.
      await _tapFrames(tester, _key(epic1NoSharedCancelKey));
      expect(_key(epic1NoSharedSheetKey), findsNothing);
      expect(tester.widget<TextField>(_key(epic1ReviewMessageKey)).controller!.text, 'Quest');
      expect(tester.widget<TextField>(_key(epic1ReviewAmountKey)).controller!.text, '2.5');

      // Again, with the failed test taken anyway.
      await _tapFrames(tester, _key(epic1SendButtonKey));
      await answerPin(tester, settle: false);
      await _frames(tester);
      await tester.enterText(find.descendant(of: _key(epic1NoSharedFieldKey), matching: find.byType(TextField)), 'theirs.example');
      await _frames(tester);
      await _tapFrames(tester, _key(epic1NoSharedAddPayKey));
      await _tapFrames(tester, _key(epic1NoSharedAddPayKey));
      expect(f.mailboxAdds.last, (host: 'theirs.example', anyway: true));
      expect(hostSettings.mailboxesAdded, contains('theirs.example'));
      expect(f.paid.single, (amount: BigInt.from(250000000), message: 'Quest'));
      expect(_key(epic1WaitingKey), findsOneWidget);
    });

    testWidgets('epic1 off: a link stops with the off line and Settings, which opens the Payments row', (tester) async {
      await _pump(tester, _session(), send(), epic1: false);
      await tester.enterText(_key(sendRecipientFieldKey), _link);
      await tester.pumpAndSettle();
      expect(find.byType(Epic1LinkSendScreen), findsNothing);
      expect(find.text(_l.netBlockMethodOff(_l.deskE1SetSwitch)), findsOneWidget);
      expect(_key(epic1FieldSettingsKey), findsOneWidget);
      await _tap(tester, _key(epic1FieldSettingsKey));
      expect(_key(epic1SwitchKey), findsOneWidget);
      // Turning it on there applies at once.
      await _tap(tester, _key(epic1SwitchKey));
      expect(_switchOn(tester), isTrue);
    });

    testWidgets('epic1 off: a classic address is paid as ever', (tester) async {
      await _pump(tester, _session(), send(), epic1: false);
      await tester.enterText(_key(sendRecipientFieldKey), _classic);
      await tester.pumpAndSettle();
      expect(find.text(_l.netBlockMethodOff(_l.deskE1SetSwitch)), findsNothing);
      expect(_key(epic1FieldSettingsKey), findsNothing);
    });

    testWidgets('epic1 on: No address? offers Pay in person for epic1; off: it does not', (tester) async {
      await _pump(tester, _session(), send());
      await _tap(tester, find.text(_l.sendNoAddress));
      expect(_key(epic1PayInPersonKey), findsOneWidget);
      await _tap(tester, _key(epic1PayInPersonKey));
      expect(find.byType(InPersonFormScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, _session(), send(), epic1: false);
      final noAddress = find.text(_l.sendNoAddress);
      if (noAddress.evaluate().isNotEmpty) {
        await _tap(tester, noAddress);
        expect(_key(epic1PayInPersonKey), findsNothing);
      }
    });
  });

  group('Mailboxes', () {
    final open = SlotScaffold(
      body: Builder(builder: (context) => TextButton(onPressed: () => showMailboxesSheet(context), child: const Text('open'))),
    );
    Finder row(String host, String text) => find.descendant(of: _key(mailboxesRowKey(host)), matching: find.text(text));
    Finder field() => find.descendant(of: _key(mailboxesFieldKey), matching: find.byType(TextField));

    testWidgets('each mailbox shows where it comes from and how it answers; a failing one stays listed', (tester) async {
      final session = _mailboxSession(added: ['mine.example']);
      session.epic1Fake.mailboxHealth
        ..[mailboxKey(_shipped[0])] = MailboxHealth(push: true, lastSuccess: DateTime.now())
        ..[mailboxKey(_shipped[1])] = const MailboxHealth(failures: 3, lastError: 'timed out');
      await _pump(tester, session, open);
      await _tap(tester, find.text('open'));
      expect(row(_shipped[0], _l.serverDefault), findsOneWidget);
      expect(row(_shipped[0], _l.deskMbStateOk), findsOneWidget);
      expect(row('epicmail.net.invalid', _l.deskMbStateDown(3)), findsOneWidget);
      expect(find.text('timed out'), findsNothing);
      expect(row(_shipped[2], _l.deskMbStateConnecting), findsOneWidget);
      expect(row('mine.example', _l.slAddedByYou), findsOneWidget);
      expect(find.text(_l.deskMbCount(_shipped.length + 1)), findsOneWidget);
    });

    testWidgets('add: a typed host is tested, added and stored; a failed test asks before Add anyway', (tester) async {
      final session = _mailboxSession();
      final f = session.epic1Fake..mailboxProbes['bad.example'] = const MailboxProbe(tls: false, greeting: false, push: false);
      final container = await _pump(tester, session, open);
      await _tap(tester, find.text('open'));

      await tester.enterText(field(), 'good.example');
      await tester.pumpAndSettle();
      await _tap(tester, _key(mailboxesAddKey));
      expect(f.mailboxAdds.single, (host: 'good.example', anyway: false));
      expect(hostSettings.mailboxesAdded, ['good.example']);
      expect(_key(mailboxesRowKey('good.example')), findsOneWidget);
      expect(container.read(noticeProvider).latest?.text, _l.slAdded('good.example'));

      await tester.enterText(field(), 'bad.example');
      await tester.pumpAndSettle();
      await _tap(tester, _key(mailboxesAddKey));
      expect(find.text(_l.deskMbProbeFailedTitle('bad.example')), findsOneWidget);
      expect(_key(mailboxesRowKey('bad.example')), findsNothing);
      expect(hostSettings.mailboxesAdded, ['good.example']);
      await _tap(tester, _key(mailboxesAddAnywayKey));
      expect(f.mailboxAdds.last, (host: 'bad.example', anyway: true));
      expect(hostSettings.mailboxesAdded, ['good.example', 'bad.example']);
      expect(_key(mailboxesRowKey('bad.example')), findsOneWidget);
    });

    testWidgets('add: a local address and a non-address are refused with their own line', (tester) async {
      final session = _mailboxSession();
      await _pump(tester, session, open);
      await _tap(tester, find.text('open'));
      await tester.enterText(field(), '127.0.0.1');
      await tester.pumpAndSettle();
      await _tap(tester, _key(mailboxesAddKey));
      expect(find.text(_l.deskMbRefusedLocal), findsOneWidget);
      await tester.enterText(field(), 'not a host');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text(_l.deskMbNotAnAddress), findsOneWidget);
      expect(session.epic1Fake.mailboxAdds, isEmpty);
    });

    testWidgets('remove stores the edit and Undo puts it back; Reset to defaults clears the edits', (tester) async {
      final session = _mailboxSession(added: ['mine.example']);
      final container = await _pump(tester, session, open);
      // The app's stored edit, as the wallet was opened with it: Undo puts this one back.
      await tester.runAsync(() => storeMailboxEdit(const MailboxEdit(added: ['mine.example'])));
      await _tap(tester, find.text('open'));
      await _tap(tester, _key(mailboxesRemoveKey(_shipped[0])));
      expect(_key(mailboxesRowKey(_shipped[0])), findsNothing);
      expect(hostSettings.mailboxesRemoved, [_shipped[0]]);
      final notice = container.read(noticeProvider).latest!;
      expect(notice.text, _l.slRemoved(_shipped[0]));
      notice.action!.onPressed();
      await tester.pumpAndSettle();
      expect(_key(mailboxesRowKey(_shipped[0])), findsOneWidget);
      expect(hostSettings.mailboxesRemoved, isEmpty);

      await _tap(tester, _key(mailboxesResetKey));
      expect(hostSettings.mailboxesAdded, isEmpty);
      expect(_key(mailboxesRowKey('mine.example')), findsNothing);
      expect(_key(mailboxesResetKey), findsNothing);
    });

    testWidgets('the help names what a mailbox is', (tester) async {
      await _pump(tester, _mailboxSession(), open);
      await _tap(tester, find.text('open'));
      await _tap(tester, find.bySemanticsLabel(_l.deskMbHelpSem));
      expect(find.text(_l.deskMbHelp1), findsOneWidget);
    });

    testWidgets('none reachable: Receive says so and its Mailboxes opens the list', (tester) async {
      final session = _mailboxSession();
      for (final h in _shipped) {
        session.epic1Fake.mailboxHealth[mailboxKey(h)] = const MailboxHealth(failures: 2);
      }
      await _pump(tester, session, const SlotScaffold(body: ReceiveView()));
      final none = find.descendant(of: _key(epic1ListeningKey), matching: find.text(_l.deskRecvNoMailbox));
      expect(none, findsNothing, reason: 'still connecting');
      await tester.pump(nodeSettle);
      await tester.pumpAndSettle();
      expect(none, findsOneWidget);
      await _tap(tester, _key(epic1MailboxesLinkKey));
      expect(_key(mailboxesSheetKey), findsOneWidget);
      expect(_key(mailboxesRowKey(_shipped[0])), findsOneWidget);
    });

    testWidgets('the wallet says none answers: Receive says so until one comes back', (tester) async {
      final session = _mailboxSession();
      await _pump(tester, session, const SlotScaffold(body: ReceiveView()));
      final none = find.descendant(of: _key(epic1ListeningKey), matching: find.text(_l.deskRecvNoMailbox));
      expect(none, findsNothing);
      // LEPIC's noneReachable comes before any mailbox shows a failure.
      session.epic1Fake
        ..mailboxesNoneReachable = true
        ..mailboxChanges.add(null);
      await tester.pumpAndSettle();
      expect(none, findsNothing, reason: 'a short loss is not told');
      await tester.pump(nodeSettle);
      await tester.pumpAndSettle();
      expect(none, findsOneWidget);
      session.epic1Fake
        ..failNext = const WalletError(kind: WalletErrorKind.io, message: 'not read')
        ..mailboxChanges.add(null);
      await tester.pumpAndSettle();
      expect(none, findsOneWidget, reason: 'a list that could not be read ends no outage');
      // mailboxBack.
      session.epic1Fake
        ..mailboxesNoneReachable = false
        ..mailboxChanges.add(null);
      await tester.pumpAndSettle();
      expect(none, findsNothing);
    });

    testWidgets('the wallet said none answers but one is connected: Receive does not say none', (tester) async {
      final session = _mailboxSession();
      // One mailbox failed before the others reported; they then connected without a mailboxBack.
      session.epic1Fake
        ..mailboxHealth[mailboxKey(_shipped[0])] = MailboxHealth(push: true, lastSuccess: DateTime.now())
        ..mailboxHealth[mailboxKey(_shipped[1])] = const MailboxHealth(failures: 9, lastError: 'timed out')
        ..mailboxesNoneReachable = true;
      await _pump(tester, session, const SlotScaffold(body: ReceiveView()));
      expect(find.descendant(of: _key(epic1ListeningKey), matching: find.text(_l.deskRecvNoMailbox)), findsNothing);
    });
  });

  group('Scan', () {
    /// A button that hands [text] to the scan's epic1 check, keeping what it answered.
    Widget scanOf(String text, List<bool> taken) => Scaffold(
      body: Consumer(
        builder: (context, ref, _) => TextButton(
          onPressed: () async => taken.add(await openEpic1Text(context, ref, text)),
          child: const Text('scan'),
        ),
      ),
    );

    testWidgets('epic1 off: an epic1 link stops with the off line and Settings', (tester) async {
      final taken = <bool>[];
      await _pump(tester, _session(), scanOf(_link, taken), epic1: false);
      await _tap(tester, find.text('scan'));
      // The answer comes when the stop is closed; Settings closes it and opens the row.
      expect(taken, isEmpty);
      expect(find.text(_l.netBlockMethodOff(_l.deskE1SetSwitch)), findsOneWidget);
      await _tap(tester, _key(epic1ModeSettingsKey));
      expect(_key(epic1SwitchKey), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(taken, [true]);
    });

    testWidgets('epic1 off: an epic1 file stops the same way', (tester) async {
      final taken = <bool>[];
      await _pump(tester, _session(), scanOf('BEGINEPICTX.abc', taken), epic1: false);
      await _tap(tester, find.text('scan'));
      expect(find.text(_l.netBlockMethodOff(_l.deskE1SetSwitch)), findsOneWidget);
      await _tap(tester, find.text(_l.commonClose));
      expect(taken, [true]);
    });

    // The content decides, whatever the name: a sealed envelope saved as `.epictx` (a later
    // app may name it so) is not taken for epic1; epic1 text under any name is.
    Widget fileOf(SlateFile file) => Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SlateFileScreen(file: file))),
          child: const Text('open'),
        ),
      ),
    );

    testWidgets('epic1 off: a sealed envelope named .epictx is read; epic1 text named .tx stops', (tester) async {
      await _pump(tester, _session(), fileOf(const SlateFile(name: '26-12-01-ab12cd34.epictx', json: 'BEGINEPICSEALED. abc. ENDEPICSEALED.')), epic1: false);
      await _tap(tester, find.text('open'));
      expect(find.byType(SlateFileScreen), findsOneWidget);
      expect(find.text(_l.netBlockMethodOff(_l.deskE1SetSwitch)), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, _session(), fileOf(const SlateFile(name: '26-12-01-ab12cd34.tx', json: 'BEGINEPICTX.abc')), epic1: false);
      await _tap(tester, find.text('open'));
      expect(find.text(_l.netBlockMethodOff(_l.deskE1SetSwitch)), findsOneWidget);
    });

    testWidgets('epic1 off: a classic address is left to the classic route', (tester) async {
      final taken = <bool>[];
      await _pump(tester, _session(), scanOf(_classic, taken), epic1: false);
      await _tap(tester, find.text('scan'));
      expect(taken, [false]);
      expect(find.text(_l.netBlockMethodOff(_l.deskE1SetSwitch)), findsNothing);
    });

    testWidgets('epic1 on: an epic1 link opens its pay flow; a classic address is left to the classic route', (tester) async {
      final taken = <bool>[];
      await _pump(tester, _session(), scanOf(_classic, taken));
      await _tap(tester, find.text('scan'));
      expect(taken, [false]);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, _session(), scanOf(_link, taken));
      await _tapFrames(tester, find.text('scan'));
      expect(find.byType(Epic1LinkSendScreen), findsOneWidget);
      // The answer comes when the pay flow is left.
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await _frames(tester);
      expect(taken, [false, true]);
    });

    testWidgets('an animated payment QR is left to the QR Payment reader, epic1 on or off', (tester) async {
      for (final on in [true, false]) {
        final taken = <bool>[];
        await _pump(tester, _session(), scanOf('ur:epic-slate/1-3/lpadaxcfaxhl', taken), epic1: on);
        await _tap(tester, find.text('scan'));
        expect(taken, [false], reason: 'epic1 on: $on');
        expect(find.text(_l.netBlockMethodOff(_l.deskE1SetSwitch)), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    // The QR Payment reader reads a whole animated in-person code too (an in-person code and a
    // payment share the animated type), and hands its bytes here.
    Widget wholeOf(List<int> bytes) => Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => openScannedInPerson(context, Uint8List.fromList(bytes)),
          child: const Text('scan'),
        ),
      ),
    );

    final request = [InPersonStage.request.index, ...List.filled(32, 7)];

    testWidgets('epic1 off: a whole animated in-person code stops with the off line', (tester) async {
      final session = _session();
      await _pump(tester, session, wholeOf(request), epic1: false);
      await _tap(tester, find.text('scan'));
      expect(find.text(_l.netBlockMethodOff(_l.deskE1SetSwitch)), findsOneWidget);
      expect(session.epic1Fake.calls, isNot(contains('inPersonRead')));
    });

    testWidgets('epic1: a whole animated in-person request opens its review', (tester) async {
      final session = _session();
      await _pump(tester, session, wholeOf(request));
      await _tapFrames(tester, find.text('scan'));
      expect(session.epic1Fake.calls, contains('inPersonRead'));
      expect(find.text(_l.deskIpPayRequestTitle), findsWidgets);
    });

    testWidgets('epic1: a code for another network says so', (tester) async {
      final session = _session();
      session.epic1Fake.failNext = const WalletError(kind: WalletErrorKind.epic1WrongNetwork, message: 'floonet');
      await _pump(tester, session, wholeOf(request));
      await _tapFrames(tester, find.text('scan'));
      expect(find.text(_l.deskE1ErrCodeWrongNetwork), findsOneWidget);
    });

    testWidgets('epic1: an altered code that is no answer either is refused', (tester) async {
      final session = _session();
      await _pump(tester, session, wholeOf([9, ...List.filled(32, 7)]));
      await _tapFrames(tester, find.text('scan'));
      expect(session.epic1Fake.calls, containsAllInOrder(['inPersonRead', 'inPersonTake']));
      expect(find.text(_l.deskE1ErrNotInPerson), findsOneWidget);
    });
  });
}
