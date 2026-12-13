// SPDX-License-Identifier: Apache-2.0
// The phone's sent page leaves by itself once its payment is posted to the network: the page
// waits out the dwell, then Activity opens on the payment. A payment still waiting for its
// recipient, a touch on the page, and a screen reader keep it where it is. In the shell the
// payment's page comes over the Send route on a phone, and shows beside Activity's list in two
// panes.

import 'dart:async';

import 'package:epic_wallet/src/address_notice.dart' show newWalletNoticesSeen;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/payment_prefs.dart';
import 'package:epic_wallet/src/phone_tor.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/relay_directory.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart';
import 'package:epic_wallet/src/send_reach.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/tor_build.dart';
import 'package:epic_wallet/src/tor_location.dart';
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/first_payment/sent_moment.dart';
import 'package:epic_wallet/src/ui/home_screen.dart';
import 'package:epic_wallet/src/ui/kit/kit_hexagon.dart' show SendingLine;
import 'package:epic_wallet/src/ui/list_detail.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart';
import 'package:epic_wallet/src/ui/send_screen.dart';
import 'package:epic_wallet/src/ui/sent_move.dart' show sentMoveDwell;
import 'package:epic_wallet/src/ui/settings_history.dart' show historyFilesProvider;
import 'package:epic_wallet/src/ui/theme/advanced.dart';
import 'package:epic_wallet/src/ui/tour/phone_tour.dart';
import 'package:epic_wallet/src/ui/tx_details_screen.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'support/amounts.dart';
import 'support/fake_history_files.dart';
import 'support/send_finders.dart';
import 'support/send_pin.dart';

final _l = englishStrings;

/// A valid address for [FakeWalletService.validateEpicboxAddress].
final String _bob = '${'b' * 52}@box.epic.invalid';

const String _https = 'https://wallet.example.com:3415';

const PaymentPrefs _directOn = PaymentPrefs(linkHttp: true, linkTor: true);

WalletSummary _summary() => WalletSummary(
  lastConfirmedHeight: BigInt.from(2499990),
  minimumConfirmations: BigInt.from(3),
  total: epic(40),
  spendable: epic(40),
  awaitingConfirmation: BigInt.zero,
  awaitingFinalization: BigInt.zero,
  immature: BigInt.zero,
  locked: BigInt.zero,
  validatedWithNode: true,
);

class _NoPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
}

class _NoRelays implements RelayDirectory {
  @override
  Future<List<RelayStatus>> relays(String chain) async => const [];
}

class _Open extends SessionNotifier {
  _Open(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

class _Mainnet extends WalletConfigNotifier {
  @override
  WalletConfig? build() => mainnetPreset.config(dataDir: '/fake/wallets/mainnet', nodeUrl: mainnetPreset.nodeUrl);
}

/// The fake, but a direct send their wallet answered is finalized and posted, as LEPIC's:
/// confirming, no longer waiting for the recipient.
class _DirectSession extends FakeWalletSession {
  _DirectSession() : super(summary: _summary());

  /// Holds an HTTP send back until it completes.
  Completer<void>? httpHold;

  @override
  Future<HttpSent> sendHttp({
    required BigInt amount,
    required BigInt minimumConfirmations,
    required String url,
    required bool allowPlainHttp,
    String? message,
    SendOptions? options,
  }) async {
    final sent = await super.sendHttp(
      amount: amount,
      minimumConfirmations: minimumConfirmations,
      url: url,
      allowPlainHttp: allowPlainHttp,
      message: message,
      options: options,
    );
    await httpHold?.future;
    final i = transactionsValue.indexWhere((t) => t.id == sent.txId);
    final tx = transactionsValue[i];
    transactionsValue[i] = fakeTx(
      id: tx.id,
      slateId: tx.slateId,
      kind: TxKind.sent,
      status: TxStatus.awaitingConfirmation,
      // Right after the node refused it LEPIC's row can still read as posting.
      posting: !sent.posted,
      createdAtUnix: tx.createdAtUnix,
      amountDebited: tx.amountDebited,
      fee: tx.fee,
      counterparty: tx.counterparty,
    );
    return sent;
  }

  /// The key of the one payment sent.
  String get sentKey => transactionsValue.firstWhere((t) => t.kind == TxKind.sent).key;
}

/// The overrides both harnesses share.
List<Override> _overrides(_DirectSession session, SecretStore store) => [
  relayProbeProvider.overrideWithValue(FakeRelayProbe()),
  walletServiceProvider.overrideWithValue(FakeWalletService(session: session)),
  secretStoreProvider.overrideWithValue(store),
  slateFilesProvider.overrideWithValue(FakeSlateFiles()),
  qrScannerProvider.overrideWithValue(FakeQrScanner(supported: true)),
  priceSourceProvider.overrideWithValue(_NoPrice()),
  sessionProvider.overrideWith(() => _Open(session)),
  walletConfigProvider.overrideWith(_Mainnet.new),
  offlineNodePeersProvider.overrideWith((ref) async => null),
  relayDirectoryProvider.overrideWithValue(_NoRelays()),
  torBundleFinderProvider.overrideWithValue(() async => const TorBundle(binary: '/data/app/lib/arm64/libtor.so')),
  phoneTorTimingProvider.overrideWithValue(PhoneTorTiming(backoff: [Duration(hours: 1)], sendWait: Duration(hours: 1))),
];

SecretStore _store() => sendPinStore()
  ..values['app.payment_prefs'] = _directOn.encode()
  ..values['app.advanced_prefs'] = AdvancedPrefs.none.encode()
  ..values.addAll(newWalletNoticesSeen('mainnet', null))
  ..values['wallet.mainnet.backedUp'] = '1'
  ..values[AppSettingsNotifier.phoneTourSeenKey] = 'true';

/// Frames and a slice of real time: the Tor controller's work completes on microtasks the test
/// clock does not flush.
Future<void> _settle(WidgetTester tester) async {
  for (var round = 0; round < 2; round++) {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
  }
}

Future<void> _reach(WidgetTester tester, Finder finder) async {
  await buildInPage(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _reach(tester, finder);
  await tester.tap(finder);
  await _settle(tester);
}

Future<void> _enter(WidgetTester tester, String label, String text) async {
  final field = sendField(label);
  await _reach(tester, field);
  await tester.enterText(field, text);
  await tester.pump(const Duration(milliseconds: 500));
  await _settle(tester);
}

final Finder _sendButton = find.text('Send 1.0 EPIC');

/// To, amount and the review, then Send and the PIN, and on until "Payment sent" has played and
/// left, or [rounds] went by. Whether it played.
Future<bool> _sendReviewed(WidgetTester tester, String address, {int rounds = 100}) async {
  await _enter(tester, 'To', address);
  await _tap(tester, continueButton());
  await _enter(tester, 'Amount (EPIC)', '1');
  await _tap(tester, continueButton());
  expect(_sendButton, findsOneWidget);
  await _reach(tester, _sendButton);
  await tester.tap(_sendButton);
  return _untilMoment(tester, rounds: rounds);
}

/// On until "Payment sent" has played and left, or [rounds] went by. Whether it played.
Future<bool> _untilMoment(WidgetTester tester, {int rounds = 100}) async {
  final moment = find.byType(SentMomentPage);
  var played = false;
  for (var i = 0; i < rounds && !(played && moment.evaluate().isEmpty); i++) {
    played = played || moment.evaluate().isNotEmpty;
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    if (pinAsked.evaluate().isNotEmpty) await answerPin(tester, settle: false);
  }
  return played;
}

/// Sends to [address], on until "Payment sent" has left the sent page: its count starts as this
/// returns.
Future<void> _sendTo(WidgetTester tester, String address) async {
  expect(await _sendReviewed(tester, address), isTrue);
  // The page is told the moment is over, then the count takes its first frame.
  await tester.pump();
  await tester.pump();
  expect(find.text(_l.phoneSendViewPayment), findsOneWidget);
}

/// The sent page's dwell, less [margin]: the page is still there.
Future<void> _beforeDwell(WidgetTester tester) => tester.pump(sentMoveDwell - const Duration(milliseconds: 500));

/// Past the dwell: the count has completed, whatever frame it began on.
Future<void> _pastDwell(WidgetTester tester) => tester.pump(const Duration(milliseconds: 1500));

/// Send alone, as the shell hosts it, with [onPayment] told where the page goes.
Future<_DirectSession> _pumpSend(
  WidgetTester tester, {
  required void Function(String) onPayment,
  bool accessible = false,
  bool touring = false,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final session = _DirectSession();
  allowPinCheck(session);
  reachCheckForTest = (_) async => ReachResult.answers;
  addTearDown(() => reachCheckForTest = null);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: _overrides(session, _store()),
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          // Spinners never settle; a still icon stands in for them.
          data: MediaQuery.of(context).copyWith(disableAnimations: true, accessibleNavigation: accessible),
          child: AdvancedOptions(prefs: AdvancedPrefs.none, child: child!),
        ),
        home: SlotScaffold(
          appBar: AppBar(),
          body: SendView(onDone: () {}, onPayment: onPayment),
        ),
      ),
    ),
  );
  await _settle(tester);
  if (touring) {
    ProviderScope.containerOf(tester.element(find.byType(SendView))).read(phoneTourProvider.notifier).open();
    await tester.pump();
  }
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
  return session;
}

/// The whole shell on a window of [size], over the same wallet.
Future<(_DirectSession, ProviderContainer)> _pumpShell(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final session = _DirectSession();
  allowPinCheck(session);
  reachCheckForTest = (_) async => ReachResult.answers;
  addTearDown(() => reachCheckForTest = null);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        ..._overrides(session, _store()),
        biometricStoreProvider.overrideWithValue(MemoryBiometricStore()),
        updatePlatformProvider.overrideWithValue(null),
        historyFilesProvider.overrideWithValue(FakeHistoryFiles()),
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: AdvancedOptions(prefs: AdvancedPrefs.none, child: child!),
        ),
        home: const HomeScreen(),
      ),
    ),
  );
  await _settle(tester);
  final container = ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
  return (session, container);
}

void main() {
  group('the sent page', () {
    testWidgets('waiting for the recipient: it stays, and goes nowhere', (tester) async {
      final moves = <String>[];
      await _pumpSend(tester, onPayment: moves.add);
      await _sendTo(tester, _bob);
      await tester.pump(sentMoveDwell + const Duration(seconds: 5));
      expect(find.text(_l.phoneSendViewPayment), findsOneWidget);
      expect(moves, isEmpty);
    });

    testWidgets('posted: it goes to the payment after the dwell, not before', (tester) async {
      final moves = <String>[];
      final session = await _pumpSend(tester, onPayment: moves.add);
      await _sendTo(tester, _https);
      await _beforeDwell(tester);
      expect(moves, isEmpty);
      await _pastDwell(tester);
      expect(moves, [session.sentKey]);
    });

    testWidgets('answered but not posted: no "Payment sent" moment', (tester) async {
      final session = await _pumpSend(tester, onPayment: (_) {});
      session.httpPosted = false;
      expect(await _sendReviewed(tester, _https), isFalse);
      expect(session.httpSends, hasLength(1));
      expect(_sendButton, findsNothing);
    });

    testWidgets('the PIN sheet closed from outside during the send: one send, seen through to its page', (tester) async {
      final session = await _pumpSend(tester, onPayment: (_) {});
      final hold = session.httpHold = Completer<void>();
      expect(await _sendReviewed(tester, _https, rounds: 20), isFalse);
      expect(find.byType(SendingLine), findsOneWidget);
      Navigator.of(tester.element(find.byType(SendView))).popUntil((route) => route.isFirst);
      await _settle(tester);
      expect((pinAsked.evaluate().length, session.httpSends.length), (0, 1));
      hold.complete();
      expect(await _untilMoment(tester), isTrue);
      expect(find.text(_l.phoneSendViewPayment), findsOneWidget);
      expect(session.httpSends, hasLength(1));
    });

    testWidgets('a touch on the page keeps it', (tester) async {
      final moves = <String>[];
      await _pumpSend(tester, onPayment: moves.add);
      await _sendTo(tester, _https);
      await tester.pump(const Duration(seconds: 1));
      await tester.tapAt(const Offset(195, 300));
      await tester.pump(sentMoveDwell + const Duration(seconds: 5));
      expect(find.text(_l.phoneSendViewPayment), findsOneWidget);
      expect(moves, isEmpty);
    });

    testWidgets('with a screen reader it stays', (tester) async {
      final moves = <String>[];
      await _pumpSend(tester, onPayment: moves.add, accessible: true);
      await _sendTo(tester, _https);
      await tester.pump(sentMoveDwell + const Duration(seconds: 5));
      expect(find.text(_l.phoneSendViewPayment), findsOneWidget);
      expect(moves, isEmpty);
    });

    testWidgets('while the tour runs it stays', (tester) async {
      final moves = <String>[];
      await _pumpSend(tester, onPayment: moves.add);
      await _sendTo(tester, _https);
      ProviderScope.containerOf(tester.element(find.byType(SendView))).read(phoneTourProvider.notifier).open();
      // A frame to take the tour in, then the rest of the dwell and more.
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(sentMoveDwell + const Duration(seconds: 5));
      expect(moves, isEmpty);
    });
  }, skip: !torBuilt);

  group('in the shell', () {
    /// Opens Send over the shell and sends to [_https]; the sent page shows when this returns.
    Future<void> sent(WidgetTester tester, ProviderContainer container) async {
      container.read(shellFlowProvider.notifier).open(ShellFlow.send);
      await _settle(tester);
      expect(find.byType(SendView), findsOneWidget);
      await _sendTo(tester, _https);
    }

    testWidgets('one pane: Activity is selected and the payment comes over the Send page', (tester) async {
      final (session, container) = await _pumpShell(tester, const Size(390, 844));
      await sent(tester, container);
      await _beforeDwell(tester);
      expect(find.byType(SendView), findsOneWidget);
      await _pastDwell(tester);
      await _settle(tester);
      expect(container.read(shellTabProvider), ShellTab.activity);
      expect(find.byType(SendView), findsNothing);
      final page = tester.widget<TxDetailsScreen>(find.byType(TxDetailsScreen));
      expect(page.txKey, session.sentKey);
      // Back lands on the shell, Activity showing.
      expect(ModalRoute.of(tester.element(find.byType(TxDetailsScreen)))!.isCurrent, isTrue);
      Navigator.of(tester.element(find.byType(TxDetailsScreen))).pop();
      await _settle(tester);
      expect(find.byType(TxDetailsScreen), findsNothing);
      expect(container.read(shellTabProvider), ShellTab.activity);
    });

    testWidgets('two panes: the payment shows beside Activity\'s list and Send is gone', (tester) async {
      final (session, container) = await _pumpShell(tester, const Size(1280, 800));
      await sent(tester, container);
      await _pastDwell(tester);
      await _pastDwell(tester);
      await _settle(tester);
      expect(container.read(shellTabProvider), ShellTab.activity);
      expect(find.byType(SendView), findsNothing);
      final page = find.descendant(of: find.byType(ListDetail), matching: find.byType(TxDetailsScreen));
      expect(page, findsOneWidget);
      expect(tester.widget<TxDetailsScreen>(page).txKey, session.sentKey);
    });
  }, skip: !torBuilt);
}
