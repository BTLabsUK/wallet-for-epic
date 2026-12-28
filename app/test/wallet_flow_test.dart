// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:epic_wallet/src/errors.dart';
import 'package:epic_wallet/src/settings.dart' show appSettingsProvider, autoLockHoldProvider;
import 'package:epic_wallet/src/ui/history_screen.dart' show HistoryScreen;
import 'package:epic_wallet/src/ui/restore_card.dart';
import 'package:epic_wallet/src/ui/restore_screen.dart' show normalizePhrase, restoreRetryKey, restoreScanKey, restoreStopKey;
import 'package:epic_wallet/src/ui/scan_screen.dart' show FakeQrScanner, qrScannerProvider;
import 'package:epic_wallet/src/ui/scan_start.dart' show ScanStart;
import 'package:epic_wallet/l10n/app_localizations.dart';
import 'package:epic_wallet/src/connection_state.dart';
import 'package:epic_wallet/src/dev_networks.dart';
import 'package:epic_wallet/src/app.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/address_notice.dart' show newWalletNoticesSeen;
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/relay_directory.dart';
import 'package:epic_wallet/src/pin_wrap.dart' show KeyWrapUnavailable;
import 'package:epic_wallet/src/screen_lock.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart' show FakeRelayProbe, relayProbeProvider;
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/settings_screen.dart';
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/first_payment/first_receive_screen.dart' show firstReceiveGoKey;
import 'package:epic_wallet/src/ui/first_payment/payment_moment.dart' show PaymentMomentPage;
import 'package:epic_wallet/src/ui/first_run_screen.dart' show firstRunCreateKey, firstRunMoreKey, firstRunRestoreKey;
import 'package:epic_wallet/src/ui/home_screen.dart' show HomeScreen;
import 'package:epic_wallet/src/ui/home_tab.dart' show homeFigureKey, homePillKey;
import 'package:epic_wallet/src/ui/receive_arriving.dart' show ReceiveArrivalSheet;
import 'package:epic_wallet/src/ui/network_menu.dart' show networkMenuEpicboxKey;
import 'package:epic_wallet/src/ui/server_list_sheet.dart'
    show
        serverListAddKey,
        serverListCancelKey,
        serverListFieldKey,
        serverListRowKey,
        serverListSwitchKey;
import 'package:epic_wallet/src/ui/shell_header.dart';
import 'package:epic_wallet/src/ui/tx_details_screen.dart' show TxDetailsScreen;
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/vault.dart' show WalletVault;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:epic_wallet/src/settings_file/settings_providers.dart' show hostSettingsProvider;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/ui/kit/kit_button.dart' show KitButton;
import 'package:epic_wallet/src/ui/kit/kit_icons.dart' show KitIcons;
import 'package:epic_wallet/src/network_gate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/shell_where.dart';

import 'package:epic_wallet/src/ui/kit/kit_status_pill.dart' show KitStatusPill;
import 'package:epic_wallet/src/ui/pin.dart' show PinPad;

import 'support/pin_pad.dart';
import 'support/tips.dart';

final _l = englishStrings;

const _mainnetDir = '/fake/wallets/mainnet';
const _pin = '123456';

/// A sender who is not a contact, as long as a real address.
const _laterSender = 'esVeVUhWwJT4HcFNwCw8wxqauG3SoQ3aKABLyaXWq6HUZ83es6TA@box.epic.invalid';

BigInt _epic(num value) => BigInt.from((value * 100000000).round());

/// Relay health as status.btlabs.uk would report it.
class _FakeRelays implements RelayDirectory {
  @override
  Future<List<RelayStatus>> relays(String chain) async => chain == 'mainnet'
      ? const [
          RelayStatus(
            relay: EpicboxRelay(host: 'box.net.invalid'),
            healthy: true,
            verified: true,
            operator: 'epicnet.us',
            uptime24h: 1,
          ),
          RelayStatus(
            relay: EpicboxRelay(host: 'epicbox.epiccash.com'),
            healthy: true,
            verified: true,
            operator: 'Epic Cash',
          ),
        ]
      : const [];
}

/// No price, as when CoinGecko cannot be reached.
class _NoPrice implements PriceSource {
  const _NoPrice();

  @override
  Future<double?> price(String currency) async => null;
}

/// Everything the app keeps outside the wallet, in memory.
/// A biometric store whose read fails as no prompt can (a store the system cannot open).
class _BrokenBio extends MemoryBiometricStore {
  _BrokenBio() : super(available: true);

  @override
  Future<String?> read(String key) async => throw StateError('keystore unavailable');
}

class _Device {
  _Device({
    bool biometrics = false,
    this.sealedMainnet = false,
    bool advanced = false,
    MemoryBiometricStore? bio,
  }) : bio = bio ?? MemoryBiometricStore(available: biometrics) {
    if (advanced) store.values['app.advanced'] = 'true';
    if (sealedMainnet) {
      store.values['wallet.mainnet.pinSealed'] = fakeSealedPassword(_pin);
      store.values.addAll(newWalletNoticesSeen('mainnet', null));
    }
  }

  final bool sealedMainnet;
  final store = MemorySecretStore();
  final MemoryBiometricStore bio;
  final files = FakeSlateFiles();
  FakeQrScanner scanner = FakeQrScanner(supported: false);

  /// The phone's screen lock, which answers with a pass.
  final lock = MemoryScreenLock();

  /// Whether the data directory holds wallet files.
  bool walletFiles = false;

  /// Calls of the shared-file clean-up a delete runs.
  int cleanups = 0;
}

/// Pumps a second of frames, for screens with a spinner that never settles.
Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _pumpApp(
  WidgetTester tester,
  FakeWalletService service,
  _Device device, {
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        nodeSettleProvider.overrideWithValue(Duration.zero),
        // The network picker is for development builds; this flow picks Usernet.
        devNetworksProvider.overrideWithValue(true),
        walletServiceProvider.overrideWithValue(service),
        walletDirProvider.overrideWithValue(
          (chain) async => '/fake/wallets/${chain.name}',
        ),
        secretStoreProvider.overrideWithValue(device.store),
        biometricStoreProvider.overrideWithValue(device.bio),
        screenLockProvider.overrideWithValue(device.lock),
        vaultProvider.overrideWith(
          (ref) => WalletVault(
            store: device.store,
            biometrics: device.bio,
            service: service,
            legacyFiles: (_) async => false,
            walletFiles: (_) => device.walletFiles,
          ),
        ),
        updatePlatformProvider.overrideWithValue(null),
        relayDirectoryProvider.overrideWithValue(_FakeRelays()),
        relayProbeProvider.overrideWithValue(FakeRelayProbe()),
        slateFilesProvider.overrideWithValue(device.files),
        sharedFilesCleanupProvider.overrideWithValue(() async => device.cleanups++),
        priceSourceProvider.overrideWithValue(const _NoPrice()),
        qrScannerProvider.overrideWithValue(device.scanner),
      ],
      child: const WalletApp(),
    ),
  );
  settle ? await tester.pumpAndSettle() : await _pumpFrames(tester);
}

/// Scrolls the current screen's list until [finder] is built, then into view.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      // The vertical scrollable on top: Home's list, a pushed screen's, or a sheet's.
      scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axis == Axis.vertical).last,
    );
  }
  await tester.ensureVisible(finder);
}

/// Closes every notice: a docked one moves the content down, so taps by position would miss.
Future<void> _clearNotices(WidgetTester tester) async {
  ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
      .read(noticeProvider.notifier)
      .clear();
  await tester.pumpAndSettle();
}

/// Reduced motion for the rest of the test: a wallet with three kinds pending has a pending
/// line wider than the screen, which would scroll on and never let the screen settle.
void _holdStill(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

Future<void> _openSettings(WidgetTester tester) async {
  await _clearNotices(tester);
  await shellGo(tester, 'Settings');
}

/// Opens the connections sheet from Home's pill, runs [check] and closes it.
Future<void> _connectionsSheet(WidgetTester tester, void Function() check) async {
  await _clearNotices(tester);
  await tester.tap(find.byKey(homePillKey));
  await tester.pumpAndSettle();
  check();
  await tester.tapAt(const Offset(5, 5));
  await tester.pumpAndSettle();
}

/// Settings tab › Security › Lock wallet.
Future<void> _lock(WidgetTester tester) async {
  await _openSettings(tester);
  await _tap(tester, find.byKey(settingsGroupKey(SettingsSection.security)));
  await tester.scrollUntilVisible(find.text(_l.phoneSettingsLockNow), 200, scrollable: find.byType(Scrollable).last);
  await _tap(tester, find.text(_l.phoneSettingsLockNow));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _reveal(tester, finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) =>
    _tap(tester, find.text(text));

/// The restore screen's phrase box has no label of its own (its hint sits inside it).
Finder _fieldOf(String label) =>
    label == _l.restorePhraseLabel ? find.byType(TextField) : find.widgetWithText(TextField, label);

/// The PIN steps (unlock, choose, repeat) take their digits on the wallet's keypad.
bool _onPad(String label) =>
    pinPad.evaluate().isNotEmpty &&
    (label == 'PIN' || label == 'Repeat PIN' || label == _l.pinRepeatLabel || label == _l.pinLabel);

Future<void> _enter(WidgetTester tester, String label, String text) async {
  if (_onPad(label)) {
    await typePin(tester, text);
    // The step after the sixth digit: a beat on the full dots, then the next step.
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    return;
  }
  final field = _fieldOf(label);
  await _reveal(tester, field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

/// [_enter] without waiting for animations to end.
Future<void> _enterNow(WidgetTester tester, String label, String text) async {
  if (_onPad(label)) {
    await typePin(tester, text);
    await tester.pump(const Duration(milliseconds: 200));
    await _pumpFrames(tester);
    return;
  }
  await tester.enterText(_fieldOf(label), text);
  await _pumpFrames(tester);
}

/// Starts on a mainnet wallet with a PIN and unlocks it.
Future<void> _unlockToHome(WidgetTester tester, {bool keepNotices = false}) async {
  expect(find.text(_l.unlockTitle), findsOneWidget);
  await _enter(tester, 'PIN', _pin);
  // The backup reminder shows at the top and would sit over taps by position; a test of its
  // Back up button keeps it.
  if (!keepNotices) await _clearNotices(tester);
}

/// More options on the first screen, then Restore.
Future<void> _openRestore(WidgetTester tester) async {
  await _tap(tester, find.byKey(firstRunMoreKey));
  await _tap(tester, find.byKey(firstRunRestoreKey));
}

/// The setup card's Continue, then its phrase row.
Future<void> _openBackup(WidgetTester tester) async {
  await _tapText(tester, _l.commonContinue);
  await tester.tap(find.text(_l.setupPhrase));
  await _pumpFrames(tester);
}

/// A wallet with 5 EPIC to spend and no history.
FakeWalletSession _coins() => FakeWalletSession(
  summary: WalletSummary(
    lastConfirmedHeight: BigInt.from(2499990),
    minimumConfirmations: BigInt.from(3),
    total: _epic(5),
    spendable: _epic(5),
    awaitingConfirmation: BigInt.zero,
    awaitingFinalization: BigInt.zero,
    immature: BigInt.zero,
    locked: BigInt.zero,
    validatedWithNode: true,
  ),
);

FakeWalletService _existing({FakeWalletSession? session}) =>
    FakeWalletService(existingWallets: {_mainnetDir}, session: session);

FakeWalletSession _fundedSession() => FakeWalletSession(
  summary: WalletSummary(
    lastConfirmedHeight: BigInt.from(2499990),
    minimumConfirmations: BigInt.from(3),
    total: _epic(16),
    spendable: _epic(12.5),
    awaitingConfirmation: _epic(1),
    awaitingFinalization: _epic(3.992),
    immature: _epic(0.5),
    locked: _epic(2),
    validatedWithNode: false,
  ),
  transactions: [
    fakeTx(
      id: 2,
      slateId: 'b',
      kind: TxKind.sent,
      status: TxStatus.awaitingRecipient,
      cancellable: true,
      createdAtUnix: 1790000100,
      confirmed: false,
      amountCredited: _epic(3.992),
      amountDebited: _epic(5),
      fee: _epic(0.008),
      numInputs: 1,
      numOutputs: 1,
    ),
    fakeTx(
      id: 1,
      slateId: 'a',
      kind: TxKind.received,
      createdAtUnix: 1790000000,
      confirmed: true,
      amountCredited: _epic(5),
      amountDebited: BigInt.zero,
      numInputs: 0,
      numOutputs: 1,
    ),
  ],
);

void main() {
  group('first run', () {
    testWidgets('one button makes the wallet with no PIN and no prompt, and opens the code for the first payment', (tester) async {
      final service = FakeWalletService()..createGate = Completer<void>();
      final device = _Device(biometrics: true);
      await _pumpApp(tester, service, device, settle: false);

      expect(find.text(_l.welcomeName), findsOneWidget);
      expect(service.existingWallets, isEmpty);
      await tester.tap(find.byKey(firstRunCreateKey));
      await tester.pump();
      await _pumpFrames(tester);
      expect(find.text(_l.welcomeCreating), findsOneWidget);
      // In the theme's body text, not Flutter's no-Material fallback (red monospace, double
      // yellow underline), which 26.11.2 showed here.
      final drawn = tester
          .widget<RichText>(find.descendant(of: find.text(_l.welcomeCreating), matching: find.byType(RichText)))
          .text
          .style!;
      expect(drawn.decoration, isNot(TextDecoration.underline));
      expect(drawn.fontFamily, Theme.of(tester.element(find.text(_l.welcomeCreating))).textTheme.bodyMedium!.fontFamily);
      expect(find.byKey(firstReceiveGoKey), findsNothing);

      service.createGate!.complete();
      await _pumpFrames(tester);
      expect(find.text(_l.firstReceiveTitle), findsOneWidget);
      expect(find.text(_l.firstReceiveHint), findsOneWidget);
      expect(pinPad, findsNothing);

      expect(service.createdConfig?.chain, Chain.mainnet);
      expect(service.createdConfig?.dataDir, _mainnetDir);
      expect(service.createdMnemonic, isNull);
      final secret = device.store.values['wallet.mainnet.hiddenPin']!;
      expect(service.createdPin, secret);
      expect(device.store.values['wallet.mainnet.pinSealed'], fakeSealedPassword(secret));
      expect(device.store.values['wallet.mainnet.firstReceive'], 'wait');
      expect(device.bio.values, isEmpty);
      expect(device.bio.prompts, 0);
      expect(device.lock.reasons, isEmpty);

      // Home, empty: no notices.
      await tester.tap(find.byKey(firstReceiveGoKey));
      await tester.pumpAndSettle();
      expect(find.byKey(homeFigureKey), findsOneWidget);
      expect(find.byKey(noticeKey), findsNothing);
      // Receive opens the same page while the wallet is empty.
      await tester.tap(find.text(_l.homeReceiveButton).last);
      await _pumpFrames(tester);
      expect(find.text(_l.firstReceiveTitle), findsOneWidget);
    });

    testWidgets('the first payment: coming in, its page with the message, then Home with the figure confirming', (tester) async {
      final session = FakeWalletSession();
      final service = FakeWalletService(session: session);
      final device = _Device();
      await _pumpApp(tester, service, device, settle: false);
      await tester.tap(find.byKey(firstRunCreateKey));
      await _pumpFrames(tester);
      expect(find.text(_l.firstReceiveTitle), findsOneWidget);
      expect(find.text(_l.firstReceiveComing), findsNothing);

      // Signed: not in a block yet.
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      session.transactionsValue = [
        fakeTx(
          id: 1,
          status: TxStatus.awaitingConfirmation,
          confirmed: false,
          createdAtUnix: now,
          amountCredited: _epic(5),
          messages: const [SlateMessage(role: SlateRole.sender, text: 'from Max')],
        ),
      ];
      session.summaryValue = WalletSummary(
        lastConfirmedHeight: BigInt.from(2500000),
        minimumConfirmations: BigInt.from(10),
        total: BigInt.zero,
        spendable: BigInt.zero,
        awaitingConfirmation: BigInt.zero,
        awaitingFinalization: _epic(5),
        immature: BigInt.zero,
        locked: BigInt.zero,
        validatedWithNode: true,
      );
      ProviderScope.containerOf(tester.element(find.text(_l.firstReceiveTitle))).invalidate(homeProvider);
      await _pumpFrames(tester);
      expect(find.text(_l.firstReceiveComing), findsOneWidget);
      expect(find.byType(PaymentMomentPage), findsNothing);

      await _pumpFrames(tester);
      await _pumpFrames(tester);
      await _pumpFrames(tester);
      expect(find.byType(PaymentMomentPage), findsOneWidget);
      expect(find.text(_l.paymentReceiving), findsOneWidget);
      expect(find.text('+5.0'), findsOneWidget);
      expect(find.textContaining('from Max'), findsOneWidget);
      // Not with the amounts hidden: it may name one.
      final display = ProviderScope.containerOf(tester.element(find.byType(PaymentMomentPage))).read(appSettingsProvider.notifier);
      await display.setHideBalances(true);
      await _pumpFrames(tester);
      expect(find.text('+5.0'), findsNothing);
      expect(find.textContaining('from Max'), findsNothing);
      await display.setHideBalances(false);
      await _pumpFrames(tester);
      expect(find.textContaining('from Max'), findsOneWidget);
      expect(device.store.values['wallet.mainnet.firstReceive'], isNull);

      // Cancelled while the page is open: no longer Receiving payment.
      final signed = session.transactionsValue;
      final onPage = ProviderScope.containerOf(tester.element(find.byType(PaymentMomentPage)));
      session.transactionsValue = [
        fakeTx(id: 1, status: TxStatus.cancelled, confirmed: false, createdAtUnix: now, amountCredited: _epic(5)),
      ];
      onPage.invalidate(homeProvider);
      await _pumpFrames(tester);
      expect(find.text(_l.txDetailsPaymentCancelled), findsOneWidget);
      expect(find.text(_l.paymentReceiving), findsNothing);
      session.transactionsValue = signed;
      onPage.invalidate(homeProvider);
      await _pumpFrames(tester);

      // View payment opens it over Home.
      await tester.tap(find.text(_l.phoneRecvViewPayment));
      await _pumpFrames(tester);
      expect(find.byType(PaymentMomentPage), findsNothing);
      expect(tester.widget<TxDetailsScreen>(find.byType(TxDetailsScreen)).txKey, session.transactionsValue.single.key);
      Navigator.of(tester.element(find.byType(TxDetailsScreen))).pop();
      await _pumpFrames(tester);
      expect(find.byType(TxDetailsScreen), findsNothing);
      expect(find.text(_l.firstReceiveTitle), findsNothing);
      expect(find.descendant(of: find.byKey(homeFigureKey), matching: find.textContaining('5', findRichText: true)), findsWidgets);
      expect(find.text(_l.deskTxStatusWaitingBlock), findsWidgets);
      expect(find.byKey(noticeKey), findsNothing);
      expect(find.text(_l.setupTitle), findsNothing);
      expect(device.lock.reasons, isEmpty);

      // Every later one: its sheet once, over any screen, with its own sound.
      final sounds = <String>[];
      const channel = MethodChannel('epic_wallet/moment_sound');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        sounds.add(call.method);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
      final app = ProviderScope.containerOf(tester.element(find.byKey(homeFigureKey)));
      TxEntry later(int id, {bool confirmed = false, bool cancelled = false}) => fakeTx(
        id: id,
        status: cancelled
            ? TxStatus.cancelled
            : confirmed
            ? TxStatus.confirmed
            : TxStatus.awaitingConfirmation,
        confirmed: confirmed,
        createdAtUnix: now + id,
        amountCredited: _epic(id),
        counterparty: _laterSender,
      );
      Future<void> list(List<TxEntry> txs) async {
        session.transactionsValue = [...txs, session.transactionsValue.last];
        app.invalidate(homeProvider);
        await _pumpFrames(tester);
      }

      await list([later(2)]);
      expect(find.byType(ReceiveArrivalSheet), findsOneWidget);
      Finder title(String text) => find.descendant(of: find.byType(ReceiveArrivalSheet), matching: find.text(text));
      expect(title(_l.paymentReceiving), findsOneWidget);
      expect(title(_l.firstPaymentReceived), findsNothing);
      expect(find.descendant(of: find.byType(ReceiveArrivalSheet), matching: find.text('+2.0')), findsOneWidget);
      // Not a contact: its address, short as in the list, without the wallet's own server.
      expect(find.descendant(of: find.byType(ReceiveArrivalSheet), matching: find.text('EPIC from esVeVU…3es6TA')), findsOneWidget);
      expect(sounds, ['playLater']);
      // Confirmed while the sheet is open: its title changes, without a second sound.
      await list([later(2, confirmed: true)]);
      expect(title(_l.firstPaymentReceived), findsOneWidget);
      expect(title(_l.paymentReceiving), findsNothing);
      expect(sounds, ['playLater']);
      await tester.tap(find.text(_l.commonClose));
      await _pumpFrames(tester);
      expect(find.byType(ReceiveArrivalSheet), findsNothing);
      await list([later(2, confirmed: true)]);
      expect(find.byType(ReceiveArrivalSheet), findsNothing);

      // Cancelled while its sheet is open: no longer Receiving payment.
      await list([later(8), later(2, confirmed: true)]);
      expect(title(_l.paymentReceiving), findsOneWidget);
      await list([later(8, cancelled: true), later(2, confirmed: true)]);
      expect(title(_l.txDetailsPaymentCancelled), findsOneWidget);
      expect(title(_l.paymentReceiving), findsNothing);
      await tester.tap(find.text(_l.commonClose));
      await _pumpFrames(tester);
      expect(find.byType(ReceiveArrivalSheet), findsNothing);
      sounds.clear();

      // Two at once on another tab, behind a dialog: one after the other when it closes.
      app.read(shellTabProvider.notifier).go(ShellTab.activity);
      await _pumpFrames(tester);
      final navigator = Navigator.of(tester.element(find.byType(HomeScreen)));
      unawaited(showDialog<void>(context: navigator.context, builder: (_) => const Text('asking')));
      await list([later(4), later(3), later(2, confirmed: true)]);
      expect(find.text('asking'), findsOneWidget);
      expect(find.byType(ReceiveArrivalSheet), findsNothing);
      navigator.pop();
      await _pumpFrames(tester);
      expect(find.text('+3.0'), findsWidgets);
      expect(tester.widget<ReceiveArrivalSheet>(find.byType(ReceiveArrivalSheet)).txKey, later(3).key);
      await tester.tap(find.text(_l.commonClose));
      await _pumpFrames(tester);
      expect(tester.widget<ReceiveArrivalSheet>(find.byType(ReceiveArrivalSheet)).txKey, later(4).key);
      await tester.tap(find.text(_l.phoneRecvViewPayment));
      await _pumpFrames(tester);
      expect(find.byType(ReceiveArrivalSheet), findsNothing);
      expect(tester.widget<TxDetailsScreen>(find.byType(TxDetailsScreen)).txKey, later(4).key);
      expect(sounds, ['playLater', 'playLater']);
      navigator.pop();
      await _pumpFrames(tester);

      // Two at once, the first one viewed: the second waits until its details are closed.
      await list([later(6), later(5), later(4), later(3), later(2, confirmed: true)]);
      expect(tester.widget<ReceiveArrivalSheet>(find.byType(ReceiveArrivalSheet)).txKey, later(5).key);
      await tester.tap(find.text(_l.phoneRecvViewPayment));
      await _pumpFrames(tester);
      await _pumpFrames(tester);
      expect(find.byType(ReceiveArrivalSheet), findsNothing);
      expect(tester.widget<TxDetailsScreen>(find.byType(TxDetailsScreen)).txKey, later(5).key);
      navigator.pop();
      await _pumpFrames(tester);
      await _pumpFrames(tester);
      expect(tester.widget<ReceiveArrivalSheet>(find.byType(ReceiveArrivalSheet)).txKey, later(6).key);
      await tester.tap(find.text(_l.commonClose));
      await _pumpFrames(tester);
      expect(find.byType(ReceiveArrivalSheet), findsNothing);

      // The search field had focus, its keyboard put away: a sheet or a payment opened over it
      // does not bring the keyboard back when it closes. The search stays.
      final field = find.descendant(of: find.byType(HistoryScreen), matching: find.byType(EditableText));
      Future<void> search() async {
        await tester.enterText(field, 'es');
        expect(tester.testTextInput.isVisible, isTrue);
        tester.testTextInput.hide();
        await tester.pump();
      }

      await search();
      await list([later(7), later(6), later(5), later(4), later(3), later(2, confirmed: true)]);
      await tester.tap(find.text(_l.commonClose));
      await _pumpFrames(tester);
      expect(find.byType(ReceiveArrivalSheet), findsNothing);
      expect(tester.testTextInput.isVisible, isFalse);
      await search();
      unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => TxDetailsScreen(txKey: later(7).key))));
      await _pumpFrames(tester);
      navigator.pop();
      await _pumpFrames(tester);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(tester.widget<EditableText>(field).controller.text, 'es');
    });

    // A fresh install opens Welcome before the launch has chosen a wallet config (nothing
    // connects until the first step is answered).
    testWidgets('a fresh install: Create makes the wallet with no config chosen yet', (tester) async {
      NetGate.holdFirstStart();
      addTearDown(NetGate.releaseFirstStart);
      final service = FakeWalletService();
      await _pumpApp(tester, service, _Device());
      await tester.tap(find.byKey(firstRunCreateKey));
      await _pumpFrames(tester);
      expect(find.text(_l.firstReceiveTitle), findsOneWidget);
      expect(service.createdConfig?.dataDir, _mainnetDir);
    });

    testWidgets('a wallet with no PIN opens by itself at the next start', (tester) async {
      final device = _Device();
      device.store.values['wallet.mainnet.hiddenPin'] = 'secret';
      device.store.values['wallet.mainnet.pinSealed'] = fakeSealedPassword('secret');
      device.store.values.addAll(newWalletNoticesSeen('mainnet', null));
      await _pumpApp(tester, _existing(session: _coins()), device);
      expect(pinPad, findsNothing);
      expect(find.byKey(homeFigureKey), findsOneWidget);
      expect(device.lock.reasons, isEmpty);
      expect(find.text(_l.setupProgress('0', '2')), findsOneWidget);
    });

    testWidgets('wallet files without their key: the recovery phrase opens them, and no Create', (tester) async {
      final service = _existing();
      final device = _Device()..walletFiles = true;
      await _pumpApp(tester, service, device);

      expect(find.text(_l.unlockRestoreTitle), findsOneWidget);
      expect(find.byKey(firstRunCreateKey), findsNothing);
      expect(service.deletedWallets, isEmpty);

      // Removing it is the user's step.
      await _tapText(tester, _l.pinResetDelete);
      await _tapText(tester, _l.pinResetConfirm);
      device.walletFiles = false;
      await _tap(tester, find.widgetWithText(KitButton, _l.pinResetDelete).last);
      expect(service.deletedWallets, [_mainnetDir]);
      expect(find.byKey(firstRunCreateKey), findsOneWidget);
    });

    testWidgets('sealed text without its wallet: the first screen, and nothing is deleted', (tester) async {
      // The wallet's entries are not where the app looks (a moved data directory).
      final service = FakeWalletService();
      final device = _Device(sealedMainnet: true);
      final before = Map.of(device.store.values);
      await _pumpApp(tester, service, device);

      expect(find.byKey(firstRunCreateKey), findsOneWidget);
      expect({...device.store.values}..remove('app.level'), before);
      expect(service.deletedWallets, isEmpty);
    });

    testWidgets('an install of 1.2.x stays, and first run starts beside it', (
      tester,
    ) async {
      final service = FakeWalletService(session: _coins());
      final device = _Device(biometrics: true);
      final old = {
        'wallet.mainnet.sealed': 'sealed by the old core',
        'wallet.mainnet.biometrics': '1',
      };
      device.store.values.addAll({...old, 'wallet.mainnet.backedUp': '1'});
      device.bio.values['wallet.mainnet.password'] = 'old password';
      await _pumpApp(tester, service, device);

      expect(find.text(_l.biometricPromptTitle), findsNothing);
      await tester.tap(find.byKey(firstRunCreateKey));
      await _pumpFrames(tester);
      await tester.tap(find.byKey(firstReceiveGoKey));
      await tester.pumpAndSettle();
      expect(find.byKey(homeFigureKey), findsOneWidget);
      // The old wallet's backed-up flag does not carry over to the new one.
      expect(find.text(_l.setupProgress('0', '2')), findsOneWidget);
      for (final e in old.entries) {
        expect(device.store.values[e.key], e.value);
      }
      expect(device.bio.values, {'wallet.mainnet.password': 'old password'});
      expect(device.bio.prompts, 0);
    });

    testWidgets('Scan QR fills the phrase from its QR code; a code of something else is refused unseen', (tester) async {
      final service = FakeWalletService();
      final device = _Device()
        ..scanner = (FakeQrScanner()..codes.addAll(['esNotAPhrase123@box.epic.invalid', service.phrase.toUpperCase()]));
      await _pumpApp(tester, service, device);
      await _openRestore(tester);
      await tester.tap(find.byKey(restoreScanKey));
      await tester.pumpAndSettle();
      expect(find.text(_l.restoreScanNoPhrase), findsOneWidget);
      expect(find.textContaining('esNotAPhrase'), findsNothing);
      await tester.tap(find.byKey(restoreScanKey));
      await tester.pumpAndSettle();
      expect(find.text(_l.restoreScanNoPhrase), findsNothing);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, service.phrase);
      await _tapText(tester, _l.commonContinue);
      expect(pinPad, findsOneWidget);
    });

    testWidgets('Scan QR takes a Stack Wallet JSON code and a comma list; broken JSON is refused', (tester) async {
      final service = FakeWalletService();
      final words = service.phrase.split(' ');
      final device = _Device()
        ..scanner = (FakeQrScanner()
          ..codes.addAll([
            '{"mnemonic":["${words.first}","${words[1]}"',
            '{"mnemonic":[\n${words.map((w) => '"$w"').join(', ')}\n]}',
            words.join(','),
          ]));
      await _pumpApp(tester, service, device);
      await _openRestore(tester);
      await tester.tap(find.byKey(restoreScanKey));
      await tester.pumpAndSettle();
      expect(find.text(_l.restoreScanNoPhrase), findsOneWidget);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byKey(restoreScanKey));
        await tester.pumpAndSettle();
        expect(find.text(_l.restoreScanNoPhrase), findsNothing);
        expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, service.phrase);
      }
      await _tapText(tester, _l.commonContinue);
      expect(pinPad, findsOneWidget);
    });

    // The tester's report was of the desktop grid; the phone has one box, which takes a pasted
    // phrase whatever separates its words.
    testWidgets('a phrase pasted with spaces, newlines or a trailing space goes on to the PIN', (tester) async {
      final service = FakeWalletService();
      final words = service.phrase.split(' ');
      for (final n in [24, 12]) {
        final phrase = words.take(n).join(' ');
        for (final (i, pasted) in [
          words.take(n).join('   '),
          words.take(n).join('\n'),
          words.take(n).join('\r\n'),
          '$phrase ',
          '\t$phrase\n',
        ].indexed) {
          expect(normalizePhrase(pasted), phrase, reason: '$n words, case ${i + 1}');
        }
      }
      await _pumpApp(tester, service, _Device());
      await _openRestore(tester);
      await _enter(tester, _l.restorePhraseLabel, '${words.join('\n')} ');
      await _tapText(tester, _l.commonContinue);
      expect(pinPad, findsOneWidget);
    });

    testWidgets('restore creates the wallet from the phrase under the PIN', (
      tester,
    ) async {
      final service = FakeWalletService(session: _coins());
      final device = _Device(advanced: true);
      await _pumpApp(tester, service, device);
      await _openRestore(tester);

      // The error and the chips give the place of every word that is not a phrase word,
      // never the word.
      await _enter(tester, _l.restorePhraseLabel, 'qzxw vrolp');
      await _tapText(tester, _l.commonContinue);
      expect(find.text('Words 1, 2 are not in the word list.'), findsOneWidget);
      expect(find.text('Word 1'), findsOneWidget);
      expect(find.text('Word 2'), findsOneWidget);
      for (final word in ['qzxw', 'vrolp']) {
        expect(
          find.byWidgetPredicate((w) => w is Text && (w.data ?? w.textSpan?.toPlainText() ?? '').contains(word)),
          findsNothing,
          reason: '"$word" is shown only in the phrase box',
        );
      }

      await _enter(
        tester,
        'Recovery phrase',
        '  ${service.phrase.toUpperCase()} ',
      );
      // The error was about the words as they were: an edit takes it away (the field scrolled
      // into view may push it out of sight, so look past the viewport).
      expect(find.text('Words 1, 2 are not in the word list.', skipOffstage: false), findsNothing);
      // The start choice is offered to everyone behind the calendar button.
      // The phrase step's own list scrolls to the start row (the phrase box has a scrollable too).
      await tester.scrollUntilVisible(
        find.byKey(ScanStart.changeKey),
        200,
        scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
      );
      // The row opens the month sheet; its link goes to the block height.
      await _tap(tester, find.byKey(ScanStart.changeKey));
      await _tapText(tester, _l.phoneRestoreUseHeight);
      await _enter(tester, 'Start height (optional)', '1000');
      await _tapText(tester, 'Continue');
      await _enter(tester, 'PIN', _pin);
      await _enter(tester, 'Repeat PIN', _pin);
      await _tapText(tester, _l.restoreOpenWallet);

      expect(service.deletedWallets, isEmpty);
      expect(service.createdMnemonic == service.phrase, isTrue);
      expect(service.createdPin, _pin);
      expect(service.session.scanCalls, 1);
      expect(find.byKey(homeFigureKey), findsOneWidget);
      expect(find.text(_l.setupProgress('1', '2')), findsNothing);
      expect(
        device.store.values['wallet.mainnet.pinSealed'],
        fakeSealedPassword(_pin),
      );
    });
  });

  testWidgets('network settings pick another relay of the list (the monitor gives its health)', (
    tester,
  ) async {
    final service = _existing();
    final device = _Device(sealedMainnet: true);
    await _pumpApp(tester, service, device);
    await _tap(tester, find.byType(KitStatusPill));
    await _tap(tester, find.byKey(networkMenuEpicboxKey));

    final row = find.byKey(serverListRowKey('box.net.invalid'));
    await _reveal(tester, row);
    expect(row, findsOneWidget);
    expect(
      find.textContaining('net.invalid', findRichText: true),
      findsWidgets,
    );
    // The sheet warns; the confirm says the address will change.
    expect(find.text(_l.slRelayWarning), findsOneWidget);
    await _tap(tester, row);
    expect(find.text('Switching changes the Legacy Epicbox address.'), findsWidgets);
    await _tap(tester, find.byKey(serverListCancelKey));
    expect(find.byKey(serverListSwitchKey), findsNothing);

    // Text that is no address: the Add row says so under the field, and adds nothing.
    await tester.enterText(find.byKey(serverListFieldKey), 'not a host!');
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(serverListAddKey));
    expect(find.text(_l.slNotAnAddress), findsOneWidget);
    await tester.enterText(find.byKey(serverListFieldKey), 'relay.example.org:8443');
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(serverListAddKey));
    await _reveal(tester, find.byKey(serverListRowKey('relay.example.org:8443')));
    expect(find.byKey(serverListRowKey('relay.example.org:8443')), findsOneWidget);

    await _tap(tester, row);
    await _tap(tester, find.byKey(serverListSwitchKey));
    expect(ProviderScope.containerOf(tester.element(find.byType(MaterialApp).first)).read(hostSettingsProvider).epicboxUse, 'box.net.invalid');
    // The Welcome has no network button; the status pill on the unlock screen keeps this sheet.
    await _enter(tester, 'PIN', _pin);
    // The relay comes from the config the wallet opens with, which is what the address and
    // the listener use.
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(homeFigureKey)),
    );
    final config = container.read(walletConfigProvider)!;
    expect(config.epicboxDomain, 'box.net.invalid');
    expect(config.epicboxPort, 443);
  });

  group('unlock', () {
    testWidgets("a wrong PIN shows LEPIC's count, then its wait", (
      tester,
    ) async {
      final service = _existing();
      final device = _Device(sealedMainnet: true);
      await _pumpApp(tester, service, device);

      await _enter(tester, 'PIN', '000000');
      expect(
        find.text('Wrong PIN. 2 tries left before a pause.'),
        findsOneWidget,
      );
      expect(find.byKey(homeFigureKey), findsNothing);
      await _enter(tester, 'PIN', '000000');
      await _enter(tester, 'PIN', '000000');
      expect(service.pinFailureCount, 3);
      expect(
        find.text('Wrong PIN. The next try is checked after 30 seconds.'),
        findsOneWidget,
      );
      // LEPIC does the waiting, inside the next try, so the field stays usable.
      expect(tester.widget<PinPad>(find.byType(PinPad)).enabled, isTrue);
      await _enter(tester, 'PIN', '000000');
      expect(
        find.text('Wrong PIN. The next try is checked after 60 seconds.'),
        findsOneWidget,
      );
    });

    testWidgets('the count survives a restart', (tester) async {
      final service = _existing()..pinFailureCount = 9;
      await _pumpApp(tester, service, _Device(sealedMainnet: true));
      expect(
        find.text('Wrong PIN. The next try is checked after 32 minutes.'),
        findsOneWidget,
      );
      await _unlockToHome(tester);
      expect(find.byKey(homeFigureKey), findsOneWidget);
      expect(service.pinFailureCount, 0);
    });

    testWidgets('the right PIN opens the wallet', (tester) async {
      final service = _existing();
      await _pumpApp(tester, service, _Device(sealedMainnet: true));
      await _unlockToHome(tester);
      expect(find.byKey(homeFigureKey), findsOneWidget);
    });

    testWidgets('biometrics unlock on start when enabled', (tester) async {
      final service = _existing();
      final device = _Device(biometrics: true, sealedMainnet: true);
      device.store.values['wallet.mainnet.pinBiometrics'] = '1';
      device.bio.values['wallet.mainnet.pin'] = _pin;
      await _pumpApp(tester, service, device);
      expect(device.bio.prompts, 1);
      expect(find.byKey(homeFigureKey), findsOneWidget);
    });

    testWidgets('a PIN count the Keystore cannot read now still starts biometrics', (tester) async {
      final service = _existing()..pinFailuresError = const KeyWrapUnavailable('no answer');
      final device = _Device(biometrics: true, sealedMainnet: true);
      device.store.values['wallet.mainnet.pinBiometrics'] = '1';
      device.bio.values['wallet.mainnet.pin'] = _pin;
      await _pumpApp(tester, service, device);
      expect(tester.takeException(), isNull);
      expect(device.bio.prompts, 1);
      expect(find.byKey(homeFigureKey), findsOneWidget);
    });

    testWidgets('a PIN key the Keystore holds back says so, with Try again in place of Forgot PIN', (
      tester,
    ) async {
      final service = _existing()..nextOpenError = const KeyWrapUnavailable('refused');
      await _pumpApp(tester, service, _Device(sealedMainnet: true));
      await _unlockToHome(tester);
      expect(find.text(_l.errorKeystoreRefused), findsOneWidget);
      expect(find.text(_l.pinForgot), findsNothing);
      expect(service.pinFailureCount, 0);
      await tester.tap(find.text(_l.unlockTryAgain));
      await tester.pumpAndSettle();
      expect(find.byKey(homeFigureKey), findsOneWidget);
    });

    testWidgets('a dismissed biometric prompt leaves the PIN', (tester) async {
      final service = _existing();
      final device = _Device(biometrics: true, sealedMainnet: true);
      device.store.values['wallet.mainnet.pinBiometrics'] = '1';
      device.bio.values['wallet.mainnet.pin'] = _pin;
      device.bio.succeed = false;
      await _pumpApp(tester, service, device);
      expect(find.byKey(homeFigureKey), findsNothing);
      expect(pinBiometricsKey, findsOneWidget);
      await _unlockToHome(tester);
      expect(find.byKey(homeFigureKey), findsOneWidget);
    });

    testWidgets('a biometric read that fails says so under the field and leaves the PIN usable', (
      tester,
    ) async {
      final service = _existing();
      final device = _Device(sealedMainnet: true, bio: _BrokenBio());
      device.store.values['wallet.mainnet.pinBiometrics'] = '1';
      await _pumpApp(tester, service, device);
      expect(tester.takeException(), isNull);
      await _unlockToHome(tester);
      expect(find.byKey(homeFigureKey), findsOneWidget);
    });

    testWidgets('a biometric prompt that never answers leaves the PIN usable', (
      tester,
    ) async {
      final service = _existing();
      final device = _Device(biometrics: true, sealedMainnet: true);
      device.store.values['wallet.mainnet.pinBiometrics'] = '1';
      device.bio.values['wallet.mainnet.pin'] = _pin;
      final hold = device.bio.hold = Completer<void>();
      await _pumpApp(tester, service, device);
      expect(device.bio.prompts, 1);
      expect(find.byKey(homeFigureKey), findsNothing);
      await _unlockToHome(tester);
      expect(find.byKey(homeFigureKey), findsOneWidget);
      // The prompt answering late changes nothing.
      hold.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(homeFigureKey), findsOneWidget);
    });

    testWidgets('a new fingerprint or face turns biometrics off, says so once, and Settings turns them on again', (
      tester,
    ) async {
      final service = _existing();
      final device = _Device(biometrics: true, sealedMainnet: true);
      device.store.values['wallet.mainnet.pinBiometrics'] = '1';
      device.bio
        ..values['wallet.mainnet.pin'] = _pin
        ..enrollmentChanged = true;
      await _pumpApp(tester, service, device);
      expect(tester.takeException(), isNull);
      expect(find.byKey(homeFigureKey), findsNothing);
      expect(find.text(_l.errorBiometricsChanged), findsOneWidget);
      expect(pinBiometricsKey, findsNothing);
      expect(device.store.values['wallet.mainnet.pinBiometrics'], isNull);
      await _unlockToHome(tester);
      expect(find.byKey(homeFigureKey), findsOneWidget);

      // Said once: the next unlock neither prompts nor repeats it.
      await _lock(tester);
      expect(find.text(_l.unlockTitle), findsOneWidget);
      expect(find.text(_l.errorBiometricsChanged), findsNothing);
      expect(pinBiometricsKey, findsNothing);
      await _unlockToHome(tester);
      expect(device.bio.prompts, 0);

      await _openSettings(tester);
      await _tap(tester, find.byKey(settingsGroupKey(SettingsSection.security)));
      await _tapText(tester, _l.phoneSettingsBiometrics);
      await enterPin(tester, _pin);
      await tester.pumpAndSettle();
      expect(device.bio.values['wallet.mainnet.pin'], _pin);
      expect(device.store.values['wallet.mainnet.pinBiometrics'], '1');
    });

    testWidgets('a biometric copy that no longer opens turns biometrics off', (
      tester,
    ) async {
      final service = _existing();
      final device = _Device(biometrics: true, sealedMainnet: true);
      device.store.values['wallet.mainnet.pinBiometrics'] = '1';
      device.bio.values['wallet.mainnet.pin'] = '999999';
      await _pumpApp(tester, service, device);
      expect(find.byKey(homeFigureKey), findsNothing);
      expect(
        find.text('Wrong PIN. 2 tries left before a pause.'),
        findsOneWidget,
      );
      expect(pinBiometricsKey, findsNothing);
      expect(device.bio.values, isEmpty);
      await _unlockToHome(tester);
      expect(find.byKey(homeFigureKey), findsOneWidget);
    });

    testWidgets('forgot PIN deletes the wallet only after confirmation', (
      tester,
    ) async {
      final service = _existing();
      final device = _Device(sealedMainnet: true);
      await _pumpApp(tester, service, device);
      await _tapText(tester, _l.pinForgot);
      final delete = find.widgetWithText(KitButton, 'Delete wallet');
      expect(tester.widget<KitButton>(delete).onPressed, isNull);
      await _tapText(tester, _l.pinResetKeep);
      expect(service.deletedWallets, isEmpty);

      await _tapText(tester, 'Forgot PIN?');
      await _tapText(tester, _l.pinResetConfirm);
      await _tap(tester, delete);
      expect(service.deletedWallets, [_mainnetDir]);
      expect(device.store.values['wallet.mainnet.pinSealed'], isNull);
      // The same clean-up as Settings › Delete.
      expect(device.cleanups, 1);
      expect(find.byKey(firstRunCreateKey), findsOneWidget);
    });
  });

  group('home', () {
    testWidgets('renders balances, sync state and transactions', (
      tester,
    ) async {
      _holdStill(tester);
      final session = _fundedSession();
      final service = _existing(session: session);
      await _pumpApp(tester, service, _Device(sealedMainnet: true));
      await _unlockToHome(tester);

      // The figure is the balance: 12.5 to spend now, the send's 3.992 change and 1 coming in.
      expect(tester.widget<Text>(find.byKey(homeFigureKey)).textSpan!.toPlainText(), '17.492');
      final handle = tester.ensureSemantics();
      await tester.pump();
      // Offline shows once it lasts (walletStatusProvider); the connections sheet names it.
      await tester.pump(statusSettle);
      await tester.pump(statusSettle);
      await tester.tap(find.byKey(homePillKey));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp('^Node, Not answering')), findsOneWidget);
      handle.dispose();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      // The chips under the figure name what is arriving and the change of the open send,
      // and the balance sheet lists every part.
      expect(find.text('+1.5 arriving'), findsOneWidget);
      expect(find.text(_l.phoneChangeAmountWaitingAnswer('3.992')), findsOneWidget);
      expect(find.textContaining('in sends'), findsNothing);
      await _clearNotices(tester);
      await tester.tap(find.byKey(homeFigureKey));
      await tester.pumpAndSettle();
      for (final (label, value) in [
        (_l.phoneBalanceAvailableNow, '12.5'),
        (_l.phoneChangeWaitingAnswer, '3.992'),
        (_l.phoneBalanceArriving, '1.0'),
        (_l.homeBalanceImmature, '0.5'),
        (_l.balanceTotal, '17.992'),
      ]) {
        expect(find.descendant(of: find.byKey(balanceSheetKey), matching: find.text(label)), findsOneWidget, reason: label);
        expect(find.descendant(of: find.byKey(balanceSheetKey), matching: find.textContaining(value)), findsWidgets, reason: label);
      }
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      await _reveal(tester, find.text('+5.0'));
      expect(find.text(_l.txIncomingPayment), findsOneWidget);
      expect(find.text('\u22121.0'), findsOneWidget);
      expect(find.textContaining(_l.txStatusWaitingRecipient), findsOneWidget);
      // A received row shows its date and the word: "21 Sep · Received".
      expect(find.textContaining('\u00b7 ${_l.txStatusReceived}'), findsOneWidget);
      // No actions on rows: cancel lives in the details.
      expect(byTip('Cancel payment'), findsNothing);
    });

    testWidgets('an unconfirmed send is cancelled from its details', (
      tester,
    ) async {
      _holdStill(tester);
      final session = _fundedSession();
      final service = _existing(session: session);
      await _pumpApp(tester, service, _Device(sealedMainnet: true));
      await _unlockToHome(tester);

      await _clearNotices(tester);
      await _tap(tester, find.byKey(const ValueKey('tx-s:b')));
      // No address was recorded: the steps wait for the recipient's answer.
      expect(find.textContaining(_l.phoneProgAnswersLive), findsOneWidget);
      // The fee sits below a short screen's first page.
      await _reveal(tester, find.text(_l.phonePayFee));
      expect(find.text(_l.phonePayFee), findsOneWidget);
      expect(find.text('0.008\u00a0EPIC'), findsOneWidget);
      final cancel = find.widgetWithText(KitButton, 'Cancel payment');
      await _tap(tester, cancel.first);
      await _tapText(tester, 'Keep');
      expect(session.cancelledTxIds, isEmpty);
      await _tap(tester, cancel);
      await _tap(tester, find.widgetWithText(DangerButton, 'Cancel payment').last);
      expect(session.cancelledTxIds, [2]);
      expect(find.text(_l.txDetailsPaymentCancelled), findsOneWidget);

      // A confirmed receive has no cancel.
      await _clearNotices(tester);
      await tester.tap(find.byIcon(KitIcons.backLink).first);
      await tester.pumpAndSettle();
      await _tap(tester, find.byKey(const ValueKey('tx-s:a')));
      expect(find.textContaining(_l.phonePayCompleted), findsWidgets);
      expect(cancel, findsNothing);
    });

    testWidgets(
      'backup asks for agreement, then the PIN, shows the phrase, Done marks it',
      (tester) async {
        final service = _existing(session: _coins());
        final device = _Device(sealedMainnet: true);
        await _pumpApp(tester, service, device);
        await _unlockToHome(tester, keepNotices: true);

        await _openBackup(tester);
        // No PIN, and no phrase, until the user agrees to keep any copy private.
        expect(find.text(_l.pinPromptTitle), findsNothing);
        final show = find.widgetWithText(KitButton, _l.backupShowPhrase);
        expect(tester.widget<KitButton>(show).onPressed, isNull);
        await tester.tap(
          find.text(_l.backupCopyAgree),
        );
        await tester.pump();
        await tester.tap(show);
        await _pumpFrames(tester);
        expect(find.text(_l.pinPromptTitle), findsOneWidget);
        await typePin(tester, _pin);
        await tester.pumpAndSettle();

        final words = service.phrase.split(' ');
        expect(find.text('1. ${words.first}'), findsOneWidget);
        await _tapText(tester, _l.commonDone);

        expect(find.text(_l.homeBackedUpNotice), findsOneWidget);
        expect(find.text(_l.setupProgress('1', '2')), findsNothing);
        expect(device.store.values['wallet.mainnet.backedUp'], '1');
      },
    );

    group('recovery phrase screen', () {
      /// Opens Back up, agrees, enters the PIN. Returns the phrase.
      Future<String> openPhrase(WidgetTester tester) async {
        final service = _existing(session: _coins());
        await _pumpApp(tester, service, _Device(sealedMainnet: true));
        await _unlockToHome(tester, keepNotices: true);
        await _openBackup(tester);
        await tester.tap(
          find.text(_l.backupCopyAgree),
        );
        await tester.pump();
        await tester.tap(find.widgetWithText(KitButton, _l.backupShowPhrase));
        await _pumpFrames(tester);
        await typePin(tester, _pin);
        await tester.pumpAndSettle();
        return service.phrase;
      }

      testWidgets('does not block screenshots', (tester) async {
        final calls = <MethodCall>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('epic_wallet/secure_screen'),
          (call) async {
            calls.add(call);
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            const MethodChannel('epic_wallet/secure_screen'),
            null,
          ),
        );
        // setSecureScreen only calls the platform on Android and iOS.
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        try {
          final phrase = await openPhrase(tester);
          expect(find.text('1. ${phrase.split(' ').first}'), findsOneWidget);
          // Only the app switcher's preview is hidden; screenshots stay allowed.
          expect(calls.where((c) => c.method == 'setSecure'), isEmpty);
          expect(calls.where((c) => c.method == 'hidePreview').map((c) => c.arguments), [true]);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });

      testWidgets('at 360 px: Copy above the words, Done pinned under them, only the words scroll', (tester) async {
        final phrase = await openPhrase(tester);
        // A small phone, 360 × 640 (openPhrase pumps at 3×).
        tester.view.physicalSize = const Size(1080, 1920);
        await tester.pumpAndSettle();
        final first = find.text('1. ${phrase.split(' ').first}');
        final copy = find.widgetWithText(KitButton, 'Copy');
        final done = find.text('Done');
        expect(tester.getRect(copy).bottom, lessThan(tester.getRect(first).top));
        expect(tester.getRect(done).bottom, lessThanOrEqualTo(640));
        final word = tester.getTopLeft(first);
        final at = (tester.getTopLeft(copy), tester.getTopLeft(done));
        await tester.drag(first, const Offset(0, -200));
        await tester.pump();
        expect(tester.getTopLeft(first).dy, lessThan(word.dy), reason: 'the words scrolled');
        expect((tester.getTopLeft(copy), tester.getTopLeft(done)), at, reason: 'Copy and Done stay');
        expect(tester.takeException(), isNull);
      });

      testWidgets('Copy warns first; Cancel copies nothing', (tester) async {
        final phrase = await openPhrase(tester);
        var set = 0;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') set++;
            return null;
          },
        );
        await _tapText(tester, _l.commonCopy);
        expect(find.text(_l.backupCopyTitle), findsOneWidget);
        expect(
          find.text(
            _l.backupCopyBody,
          ),
          findsOneWidget,
        );
        expect(set, 0);
        await _tapText(tester, _l.commonCancel);
        expect(find.text(_l.backupCopyTitle), findsNothing);
        expect(set, 0);
        expect(find.text('1. ${phrase.split(' ').first}'), findsOneWidget);
        expect(find.textContaining('Copied.'), findsNothing);
      });

      testWidgets('Copy puts the words on the clipboard, then clears it after 60 s', (
        tester,
      ) async {
        final phrase = await openPhrase(tester);
        String? clip;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              clip = (call.arguments as Map)['text'] as String?;
            } else if (call.method == 'Clipboard.getData') {
              return clip == null ? null : <String, dynamic>{'text': clip};
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        await _tapText(tester, _l.commonCopy);
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(_l.commonCopy),
          ),
        );
        await _pumpFrames(tester);
        expect(clip, phrase);
        expect(
          find.text(_l.backupCopied),
          findsOneWidget,
        );
        await tester.pump(const Duration(seconds: 31));
        await tester.pump();
        expect(clip, phrase, reason: 'still there after 31 s');
        await tester.pump(const Duration(seconds: 30));
        await tester.pump();
        expect(clip, '');
      });

      testWidgets('in the background (the clipboard reads as empty) it is cleared too', (
        tester,
      ) async {
        await openPhrase(tester);
        String? clip;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              clip = (call.arguments as Map)['text'] as String?;
            }
            // Android 10+ gives a background app nothing on a read.
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        await _tapText(tester, _l.commonCopy);
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(_l.commonCopy),
          ),
        );
        await _pumpFrames(tester);
        expect(clip, isNotEmpty);
        await tester.pump(const Duration(seconds: 61));
        await tester.pump();
        expect(clip, '');
      });
    });

    testWidgets('biometric unlock can be turned on from settings', (
      tester,
    ) async {
      final service = _existing();
      final device = _Device(biometrics: true, sealedMainnet: true);
      await _pumpApp(tester, service, device);
      await _unlockToHome(tester);

      await _openSettings(tester);
      await _tap(tester, find.byKey(settingsGroupKey(SettingsSection.security)));
      await _tapText(tester, _l.phoneSettingsBiometrics);
      await enterPin(tester, _pin);
      await tester.pumpAndSettle();
      expect(device.bio.values['wallet.mainnet.pin'], _pin);
      expect(device.store.values['wallet.mainnet.pinBiometrics'], '1');
      expect(find.textContaining('next app start'), findsNothing, reason: 'no notice: it works now');
    });

    testWidgets('a full rescan from settings streams progress', (tester) async {
      final service = _existing();
      await _pumpApp(
        tester,
        service,
        _Device(advanced: true, sealedMainnet: true),
      );
      await _unlockToHome(tester);

      await _openSettings(tester);
      await _tap(tester, find.byKey(settingsGroupKey(SettingsSection.wallet)));
      await _tapText(tester, 'Recheck balance');
      // From the start, the default.
      await _tapText(tester, 'Recheck');
      expect(service.session.scanCalls, 1);
      await _clearNotices(tester);
      await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
      await tester.pumpAndSettle();
      await shellGo(tester, 'Home');
      expect(find.byKey(homeFigureKey), findsOneWidget);
    });

    testWidgets('a failed scan shows the core message on home too', (
      tester,
    ) async {
      final service = _existing();
      service.session.scanEvents = const [
        ScanProgress(percent: 10, message: 'Scanning', finished: false),
        ScanProgress(message: 'Scan failed: node unreachable', finished: true),
      ];
      await _pumpApp(
        tester,
        service,
        _Device(advanced: true, sealedMainnet: true),
      );
      await _unlockToHome(tester);

      await _openSettings(tester);
      await _tap(tester, find.byKey(settingsGroupKey(SettingsSection.wallet)));
      await _tapText(tester, 'Recheck balance');
      // From the start, the default.
      await _tapText(tester, 'Recheck');
      await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
      await tester.pumpAndSettle();
      await shellGo(tester, 'Home');
      expect(find.text('The scan failed. node unreachable'), findsOneWidget);
      expect(find.byType(ErrorText), findsWidgets);
    });

    testWidgets('lock disposes the open wallet and asks for the PIN', (
      tester,
    ) async {
      final service = _existing();
      await _pumpApp(tester, service, _Device(sealedMainnet: true));
      await _unlockToHome(tester);

      await _lock(tester);
      expect(service.session.disposeCalls, 1);
      expect(find.text(_l.unlockTitle), findsOneWidget);
    });

    testWidgets('a payment arriving over epicbox refreshes home and says so', (
      tester,
    ) async {
      _holdStill(tester);
      final session = _fundedSession();
      final service = _existing(session: session);
      await _pumpApp(tester, service, _Device(sealedMainnet: true));
      await _unlockToHome(tester);
      final handle = tester.ensureSemantics();
      await _connectionsSheet(tester, () {
        expect(find.bySemanticsLabel(RegExp('^Epicbox, Connecting')), findsOneWidget);
      });

      session.listenerEvents.add(
        const ListenerEvent(kind: ListenerEventKind.connected, message: 'a'),
      );
      await tester.pumpAndSettle();
      await tester.pump(statusSettle);
      await tester.pump(statusSettle);
      // Balances the node did not check count as the node being offline.
      await _connectionsSheet(tester, () {
        expect(find.bySemanticsLabel(RegExp('^Epicbox, Connected')), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('^Node, Not answering')), findsOneWidget);
      });
      handle.dispose();

      session.summaryValue = WalletSummary(
        lastConfirmedHeight: BigInt.from(2499990),
        minimumConfirmations: BigInt.from(3),
        total: BigInt.zero,
        spendable: BigInt.zero,
        awaitingConfirmation: BigInt.zero,
        awaitingFinalization: _epic(3),
        immature: BigInt.zero,
        locked: BigInt.zero,
        validatedWithNode: false,
      );
      session.listenerEvents.add(
        ListenerEvent(
          kind: ListenerEventKind.received,
          slateId: 's',
          message: 'Received 3.0\u00a0EPIC from zz…',
          amount: _epic(3),
        ),
      );
      await tester.pumpAndSettle();
      // A notice in words, not the listener's raw message.
      expect(
        find.text('3.0\u00a0EPIC on the way.'),
        findsOneWidget,
      );
      expect(find.text('Received 3.0\u00a0EPIC from zz…'), findsNothing);
      // Nothing spendable; the open send's change on its way back still counts.
      expect(tester.widget<Text>(find.byKey(homeFigureKey)).textSpan!.toPlainText(), '3.992');

      await _clearNotices(tester);
      await _lock(tester);
      expect(session.disposeCalls, 1);
    });

    testWidgets('a file shared from another app opens after unlock', (
      tester,
    ) async {
      final session = _fundedSession();
      final service = _existing(session: session);
      await _pumpApp(tester, service, _Device(sealedMainnet: true));
      const incoming = '{"id":"shared"}';
      service.slateInfos[incoming] = SlateInfo(
        slateId: 'shared',
        amount: _epic(2),
        fee: BigInt.zero,
        stage: SlateStage.send,
      );
      final container = ProviderScope.containerOf(
        tester.element(find.text(_l.unlockTitle)),
      );
      container
          .read(incomingSlateProvider.notifier)
          .deliver(const SlateFile(name: 'shared.tx', json: incoming));
      await _unlockToHome(tester);
      await tester.pumpAndSettle();
      expect(find.text(_l.phoneAcceptTitle), findsOneWidget);
    });

    for (final (error, text) in [('tooLarge', _l.slateFileTooLarge), ('unreadable', _l.deskFinUnreadableText)]) {
      testWidgets('a file shared from another app that is $error is said after unlock', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        const channel = MethodChannel('epic_wallet/incoming_slate');
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(channel, (call) async => {'error': error});
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
        await _pumpApp(tester, _existing(session: _fundedSession()), _Device(sealedMainnet: true));
        final container = ProviderScope.containerOf(tester.element(find.text(_l.unlockTitle)));
        await _unlockToHome(tester, keepNotices: true);
        expect(container.read(noticeProvider).latest?.text, text);
        debugDefaultTargetPlatformOverride = null;
      });
    }
  });

  // One "restore not finished" state driven by the core's flag.
  group('restore not finished', () {
    ProviderContainer containerOf(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

    testWidgets('Home shows the scan from block 0 the app starts itself, until the flag clears', (tester) async {
      final scan = StreamController<ScanProgress>();
      final session = _fundedSession()
        ..restoreScanPending = true
        ..scanStream = scan.stream;
      final service = _existing(session: session);
      await _pumpApp(tester, service, _Device(sealedMainnet: true));
      await _enterNow(tester, 'PIN', _pin);

      expect(session.scanStarts, [null], reason: 'no start height: the core starts at block 0');
      expect(find.text(_l.restoreUnfinishedTitle), findsOneWidget);
      expect(find.text(_l.restoreUnfinishedRunning), findsOneWidget);
      scan.add(const ScanProgress(percent: 40, message: 'Scanning', finished: false));
      await _pumpFrames(tester);
      expect(find.text('Scanning the chain (40%)'), findsOneWidget);

      // The core clears the flag when the scan from block 0 ends: the card goes.
      session.restoreScanPending = false;
      scan.add(const ScanProgress(percent: 100, message: 'Done', finished: true));
      await scan.close();
      await _pumpFrames(tester);
      expect(find.text(_l.restoreUnfinishedTitle), findsNothing);
      expect(session.scanCalls, 1);
    });

    testWidgets('a failed restore scan says so and offers Try again', (tester) async {
      final session = _fundedSession()
        ..restoreScanPending = true
        ..scanEvents = const [ScanProgress(message: 'Scan failed: node gone', finished: true)];
      await _pumpApp(tester, _existing(session: session), _Device(sealedMainnet: true));
      await _unlockToHome(tester);

      expect(find.text(_l.restoreUnfinishedTitle), findsOneWidget);
      expect(find.textContaining('The scan stopped and will retry.'), findsOneWidget);
      session.scanEvents = const [ScanProgress(percent: 100, message: 'Done', finished: true)];
      await _clearNotices(tester);
      await _tap(tester, find.byKey(RestoreCard.retryKey));
      expect(session.scanCalls, 2);
      expect(find.text(_l.restoreUnfinishedTitle), findsNothing);
    });

    testWidgets('Receive and Send refused before the restore ends say why in the app\'s words', (tester) async {
      final l = lookupAppLocalizations(const Locale('en'));
      expect(
        describeError(l, const WalletError(kind: WalletErrorKind.restoreScanRequired, message: 'a restore scan must complete')),
        _l.restoreUnfinishedRunning,
      );
    });

    testWidgets('a damaged database at unlock is kept: asked, declined stays locked, asked again', (tester) async {
      final session = _fundedSession();
      final service = _existing(session: session)..damageOnNextOpen = true;
      await _pumpApp(tester, service, _Device(sealedMainnet: true));
      expect(find.text(_l.unlockTitle), findsOneWidget);
      await _enter(tester, 'PIN', _pin);

      // The open failed: the sheet says what happened and names the kept file, not its folder.
      expect(find.text(_l.deskErrDbDamaged), findsOneWidget);
      expect(find.text(_l.dbDamagedWhat), findsOneWidget);
      expect(find.text('wallet.db.damaged-1790000000'), findsOneWidget);
      expect(find.text(_l.dbDamagedStartOverText), findsOneWidget);
      expect(find.text(_l.dbDamagedNotInNew), findsOneWidget);
      await _tapText(tester, _l.commonCancel);

      // Declined: still locked, nothing started over, and the line says why.
      expect(find.byKey(homeFigureKey), findsNothing);
      expect(find.text(_l.unlockTitle), findsOneWidget);
      expect(find.text(_l.errorDatabaseDamaged), findsOneWidget);
      expect(service.startedOver, isEmpty);
      expect(session.scanStarts, isEmpty);

      // The next unlock finds the kept file and asks again.
      await _enter(tester, 'PIN', _pin);
      expect(find.text(_l.dbDamagedWhat), findsOneWidget);
      expect(find.text('wallet.db.damaged-1790000000'), findsOneWidget);
      await _tapText(tester, _l.commonCancel);
      expect(find.byKey(homeFigureKey), findsNothing);
      expect(service.startedOver, isEmpty);
    });

    testWidgets('start over on a damaged database opens a new one, says so and scans', (tester) async {
      final session = _fundedSession();
      final service = _existing(session: session)..damageOnNextOpen = true;
      await _pumpApp(tester, service, _Device(sealedMainnet: true));
      expect(find.text(_l.unlockTitle), findsOneWidget);
      await _enter(tester, 'PIN', _pin);
      await _tapText(tester, _l.dbDamagedStartOver);

      expect(service.startedOver, [_mainnetDir]);
      expect(find.byKey(homeFigureKey), findsOneWidget);
      expect(find.text(_l.unlockDatabaseRebuilt), findsOneWidget);
      // The new database carries the flag: the scan from block 0 ran by itself.
      expect(session.scanStarts, [null]);
      expect(session.restoreScanPending, isFalse);
      // The history is not in the new database: Home offers the backup until it is closed.
      // The notice shows its whole text and pushes the card down.
      expect(find.textContaining('A wallet data file brings back payment history', skipOffstage: false), findsOneWidget);
      await _clearNotices(tester);
      await _tapText(tester, _l.restoreImportNotNow);
      expect(find.textContaining('A wallet data file brings back payment history'), findsNothing);
    });

    testWidgets('the first unlock after the update shows the copy of the records, then Home', (tester) async {
      final gate = Completer<void>();
      final service = _existing(session: _fundedSession())
        ..migrationSteps = const [StoreMigrationProgress(done: 4200, total: 10000), StoreMigrationProgress(done: 10000, total: 10000, finished: true)]
        ..migrationGate = gate
        ..storeOutcome = StoreOpenOutcome.migratedNow;
      // LEPIC counts pages: a bar, no number.
      await _pumpApp(tester, service, _Device(sealedMainnet: true));
      expect(find.text(_l.unlockTitle), findsOneWidget);
      await _enterNow(tester, 'PIN', _pin);
      expect(find.text(_l.storeEncrypting), findsOneWidget);
      expect(tester.widget<LinearProgressIndicator>(find.descendant(of: find.byKey(const ValueKey('store-copy')), matching: find.byType(LinearProgressIndicator))).value, 0.42);
      gate.complete();
      await _pumpFrames(tester);
      expect(find.byKey(homeFigureKey), findsOneWidget);
      // Migrated: no notice at all.
      expect(find.textContaining('unencrypted'), findsNothing);
    });

    testWidgets('a copy that fell back to the plain records shows no notice after unlock', (tester) async {
      final service = _existing(session: _fundedSession())..storeOutcome = StoreOpenOutcome.plainFallback;
      await _pumpApp(tester, service, _Device(sealedMainnet: true));
      await _unlockToHome(tester, keepNotices: true);
      expect(find.byKey(homeFigureKey), findsOneWidget);
      expect(find.text(_l.storeRecordsPlain), findsNothing);
    });

    testWidgets('records that do not open with the key say so on the unlock screen, which stays', (tester) async {
      final service = _existing(session: _fundedSession())..wrongKey = true;
      await _pumpApp(tester, service, _Device(sealedMainnet: true));
      await _unlockToHome(tester);
      expect(find.text(_l.errorStoreWrongKey), findsOneWidget);
      expect(find.byKey(homeFigureKey), findsNothing);
      expect(find.text(_l.unlockTitle), findsOneWidget);
    });

    testWidgets('the restore scan keeps the screen on and the auto-lock away, and Stop and Try again go on', (tester) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('epic_wallet/secure_screen'),
        (call) async {
          calls.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('epic_wallet/secure_screen'),
          null,
        ),
      );
      final scan = StreamController<ScanProgress>();
      final session = FakeWalletSession()..scanStream = scan.stream;
      final service = FakeWalletService(session: session);
      await _pumpApp(tester, service, _Device());
      await _openRestore(tester);
      expect(containerOf(tester).read(autoLockHoldProvider), 1);
      await _enter(tester, _l.restorePhraseLabel, service.phrase);
      await _tapText(tester, _l.commonContinue);
      await _enter(tester, 'PIN', _pin);
      await _enterNow(tester, 'Repeat PIN', _pin);

      expect(find.text(_l.phoneRestoreScanBody), findsOneWidget);
      expect(calls.where((c) => c.method == 'keepScreenOn').map((c) => c.arguments), [true]);
      await tester.tap(find.byKey(restoreStopKey));
      await _pumpFrames(tester);
      expect(session.scanCancels, 1);
      // The core ends a stopped scan's stream.
      await scan.close();
      await _pumpFrames(tester);
      expect(find.textContaining('Stopped. The scan goes on from Home'), findsOneWidget);
      expect(calls.where((c) => c.method == 'keepScreenOn').map((c) => c.arguments), [true, false]);
      // The Home scan waits while this screen is up.
      expect(session.scanCalls, 1);

      session.scanStream = null;
      await _tap(tester, find.byKey(restoreRetryKey));
      expect(session.scanCalls, 2);
      expect(find.text(_l.restoreImportButton), findsOneWidget);
      await _tapText(tester, _l.restoreOpenWallet);
      expect(find.byKey(homeFigureKey), findsOneWidget);
      expect(containerOf(tester).read(autoLockHoldProvider), 0);
    });

    testWidgets('Back to the phrase after a failed restore puts the phrase back', (tester) async {
      final service = FakeWalletService();
      final device = _Device();
      await _pumpApp(tester, service, device);
      await _openRestore(tester);
      await _enter(tester, _l.restorePhraseLabel, service.phrase);
      await _tapText(tester, _l.commonContinue);
      expect(find.text(service.phrase), findsNothing);
      // A wallet appears on this network meanwhile: the vault refuses to replace it.
      service.existingWallets.add(_mainnetDir);
      device.store.values['wallet.mainnet.pinSealed'] = fakeSealedPassword(_pin);
      await _enter(tester, 'PIN', _pin);
      await _enter(tester, 'Repeat PIN', _pin);
      await _tapText(tester, 'Back to the phrase');
      expect(find.text(service.phrase), findsOneWidget);
    });
  });
}
