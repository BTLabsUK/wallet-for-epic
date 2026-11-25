// SPDX-License-Identifier: Apache-2.0
// The chain check on the phone: coins another wallet on this recovery phrase spent or received.
// The history row names it, the details say what it is and what is not known, the row after
// that is a spot for the Linked devices offer; a failed post says why.
import 'package:epic_wallet/src/devices/device_model.dart' show LinkedDevice;
import 'package:epic_wallet/src/devices/phone_devices.dart' show linkedDevicesOnProvider, phoneDevices;
import 'package:epic_wallet/src/errors.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart';
import 'package:epic_wallet/src/ui/common.dart' show txSpokenLabel, txTitle;
import 'package:epic_wallet/src/ui/history_screen.dart';
import 'package:epic_wallet/src/ui/sent_from_other_wallet.dart';
import 'package:epic_wallet/src/ui/tx_details_screen.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/amounts.dart';

final _l = englishStrings;

final BigInt _tip = BigInt.from(2500000);

class _OpenSession extends SessionNotifier {
  _OpenSession(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

/// A send and a receive by another wallet. Far apart they are two payments; [near], the
/// receive is the send's leftover and the history folds it into the send.
List<TxEntry> _rows({bool near = false}) => [
  fakeTx(
    id: 1,
    kind: TxKind.sent,
    status: TxStatus.confirmed,
    origin: TxOrigin.otherWallet,
    createdAtUnix: 1790000000,
    amountDebited: epic(35.4),
    blockHeight: _tip - BigInt.from(20),
    blockTimeUnix: 1790000000,
  ),
  fakeTx(
    id: 2,
    kind: TxKind.received,
    status: TxStatus.confirmed,
    origin: TxOrigin.otherWallet,
    createdAtUnix: 1789990000,
    amountCredited: epic(6.2),
    blockHeight: _tip - BigInt.from(near ? 30 : 2000),
    blockTimeUnix: 1789990000,
  ),
];

Future<void> _pump(WidgetTester tester, Widget home, {bool near = false}) async {
  tester.view.physicalSize = const Size(1080, 3000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final session = FakeWalletSession(
    summary: WalletSummary(
      lastConfirmedHeight: _tip,
      minimumConfirmations: BigInt.from(3),
      total: epic(10),
      spendable: epic(10),
      awaitingConfirmation: BigInt.zero,
      awaitingFinalization: BigInt.zero,
      immature: BigInt.zero,
      locked: BigInt.zero,
      validatedWithNode: true,
    ),
    transactions: _rows(near: near),
  );
  final store = MemorySecretStore()..values['wallet.mainnet.backedUp'] = '1';
  final service = FakeWalletService(session: session);
  session.owner = service;
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        relayProbeProvider.overrideWithValue(FakeRelayProbe()),
        walletServiceProvider.overrideWithValue(service),
        secretStoreProvider.overrideWithValue(store),
        biometricStoreProvider.overrideWithValue(MemoryBiometricStore()),
        updatePlatformProvider.overrideWithValue(null),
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

void main() {
  testWidgets('the history rows name the other wallet, with no address and the direction\'s amount', (tester) async {
    await _pump(tester, const HistoryScreen());
    expect(find.text(_l.txSentFromOtherWallet), findsOneWidget);
    expect(find.text(_l.txReceivedByOtherWallet), findsOneWidget);
    expect(find.textContaining('35.4'), findsWidgets);
    expect(find.textContaining('6.2'), findsWidgets);
  });

  testWidgets('a sent row\'s details: what it is, no recipient, the fee in the amount, the offer spot at the end', (tester) async {
    await _pump(tester, const TxDetailsScreen(txKey: 'l:1'));
    expect(find.text(_l.txSentFromOtherWallet), findsWidgets);
    expect(find.text(_l.txDetailsOtherWallet), findsOneWidget);
    expect(find.text(_l.txDetailsSentTo), findsNothing);
    expect(find.text(_l.phonePayFee), findsOneWidget);
    expect(find.text(_l.txDetailsFeeInAmount), findsOneWidget);
    expect(find.byType(SentFromOtherWalletOffer), findsOneWidget);
  });

  testWidgets('a received row\'s details: what it is, no sender, no fee row', (tester) async {
    await _pump(tester, const TxDetailsScreen(txKey: 'l:2'));
    expect(find.text(_l.txReceivedByOtherWallet), findsWidgets);
    expect(find.text(_l.txDetailsOtherWalletIn), findsOneWidget);
    expect(find.text(_l.txDetailsReceivedFrom), findsNothing);
    expect(find.text(_l.phonePayFee), findsNothing);
    expect(find.byType(SentFromOtherWalletOffer), findsOneWidget);
  });

  testWidgets('a leftover folded into its send: one row, and its old details say it is gone', (tester) async {
    await _pump(tester, const HistoryScreen(), near: true);
    expect(find.text(_l.txSentFromOtherWallet), findsOneWidget);
    expect(find.text(_l.txReceivedByOtherWallet), findsNothing);
    await _pump(tester, const TxDetailsScreen(txKey: 'l:2'), near: true);
    expect(find.text(_l.txDetailsGone), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a device linked: a payment it disowned names it and a third device, with the Experiment tag', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          linkedDevicesOnProvider.overrideWithValue(true),
          phoneDevices.devices.overrideWithValue([LinkedDevice(deviceId: 'b' * 32, name: 'Desktop P7', pairings: const {'s': 'p'}, linkedAt: DateTime.utc(2026))]),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SentFromOtherWalletOffer(thirdInstall: true)),
        ),
      ),
    );
    await tester.pump();
    final line = _l.offerLinkThird('Desktop P7');
    expect(line, contains('Desktop P7'));
    expect(find.text(line), findsOneWidget);
    expect(find.text(_l.settingsExperimentTag), findsOneWidget);
  });

  test('the spoken rows and the error text', () {
    final l = lookupAppLocalizations(const Locale('en'));
    final sent = _rows()[0], received = _rows()[1];
    expect(txTitle(l, sent), _l.txSentFromOtherWallet);
    expect(txTitle(l, received), _l.txReceivedByOtherWallet);
    String say(TxEntry tx) => txSpokenLabel(l, tx, who: null, date: 'Today', status: 'Completed', hidden: false);
    expect(say(sent), startsWith('Paid from another device'));
    expect(say(received), startsWith('Received on another device'));
    expect(
      describeError(l, const WalletError(kind: WalletErrorKind.inputsSpentElsewhere, message: 'spent')),
      _l.errorInputsSpentElsewhere,
    );
    expect(
      describeError(l, const WalletError(kind: WalletErrorKind.inputsReorged, message: 'reorged')),
      _l.errorInputsReorged,
    );
  });

  test('a send only the node shows so far reads unverified, row and details; a received one does not', () {
    final l = lookupAppLocalizations(const Locale('en'));
    TxEntry row({required bool sent, bool unverified = true}) => fakeTx(
      id: 3,
      kind: sent ? TxKind.sent : TxKind.received,
      status: TxStatus.confirmed,
      origin: TxOrigin.otherWallet,
      createdAtUnix: 1790000000,
      amountDebited: sent ? epic(1) : BigInt.zero,
      amountCredited: sent ? BigInt.zero : epic(1),
      blockHeight: _tip - BigInt.from(5),
      unverified: unverified,
    );
    expect(txTitle(l, row(sent: true)), _l.txSentFromOtherWalletUnverified);
    expect(txExplanation(l, row(sent: true), _tip), endsWith('Recheck balance to confirm it.'));
    expect(txTitle(l, row(sent: true, unverified: false)), 'Paid from another device');
    expect(txExplanation(l, row(sent: true, unverified: false), _tip), isNot(contains('Unverified')));
    expect(txTitle(l, row(sent: false)), isNot(contains('unverified')));
  });
}
