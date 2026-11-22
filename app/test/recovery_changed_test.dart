// SPDX-License-Identifier: Apache-2.0
// LEPIC's `recoveryChanged`: the recovery of a send moved on. The row and the payment's page
// follow it without a refresh, on phone and desktop, through the session's payment events.
import 'dart:io';

import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/lepic_wallet_service.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart' show FakeRelayProbe, relayProbeProvider;
import 'package:epic_wallet/src/settings.dart' show clockProvider;
import 'package:epic_wallet/src/ui/invoices_screen.dart' show InvoicesEntry;
import 'package:epic_wallet/src/ui/tx_details_screen.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lepic/lepic.dart' as lepic;

final _l = englishStrings;
final DateTime _now = DateTime(2026, 11, 18, 12);
int _at(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

const _posted = TxRecovery(state: RecoveryState.posted, needed: 10);
const _confirming = TxRecovery(state: RecoveryState.confirming, confirmations: 4, needed: 10);

/// A finalized send the node did not take, whose recovery the node took.
TxEntry _send() => copyTx(
  fakeTx(
    id: 9,
    slateId: 'pay-1',
    kind: TxKind.sent,
    status: TxStatus.awaitingConfirmation,
    createdAtUnix: _at(_now.subtract(const Duration(days: 2))),
    amountDebited: BigInt.from(300000000),
    fee: BigInt.from(700000),
    counterparty: 'esService@epicbox.epiccash.com',
    transport: 'epicbox',
    finalizedAtUnix: _at(_now.subtract(const Duration(days: 1))),
  ),
  note: null,
  recovery: _posted,
);

class _Open extends SessionNotifier {
  _Open(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

void main() {
  test('LEPIC: recoveryChanged is the session notice of the same name', () {
    expect(
      lepicInvoiceEvent(
        const lepic.WalletEvent(kind: lepic.WalletEventKind.recoveryChanged, txId: 9, recoveryState: lepic.RecoveryState.confirming),
      ),
      const InvoiceEvent(kind: InvoiceEventKind.recoveryChanged, slateId: ''),
    );
  });

  testWidgets('phone: the open page and the row show the new state at once', (tester) async {
    final session = FakeWalletSession(transactions: [_send()]);
    final store = MemorySecretStore();
    store.values['wallet.mainnet.backedUp'] = '1';
    final service = FakeWalletService(session: session);
    session.owner = service;
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          relayProbeProvider.overrideWithValue(FakeRelayProbe()),
          walletServiceProvider.overrideWithValue(service),
          secretStoreProvider.overrideWithValue(store),
          biometricStoreProvider.overrideWithValue(MemoryBiometricStore()),
          updatePlatformProvider.overrideWithValue(null),
          clockProvider.overrideWithValue(() => _now),
          sessionProvider.overrideWith(() => _Open(session)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Stack(children: [InvoicesEntry(visible: false), TxDetailsScreen(txKey: 's:pay-1')]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(_l.txDetailsRecoveryWaiting), findsOneWidget);

    session.recoveryMoved(key: 's:pay-1', recovery: _confirming);
    await tester.pumpAndSettle();
    expect(find.text(_l.txDetailsRecoveryWaiting), findsNothing);
    expect(find.text(_l.txDetailsRecoveryConfirming(4, 10)), findsOneWidget);
    final container = ProviderScope.containerOf(tester.element(find.byType(TxDetailsScreen)));
    expect(container.read(homeProvider).value!.transactions.single.recovery, _confirming);
  });

  test('desktop: the row reads the new state without a refresh', () async {
    final support = await Directory.systemTemp.createTemp('desk-recovery-');
    addTearDown(() => support.delete(recursive: true));
    const password = 'test-pass-1234';
    final service = FakeWalletService(password: password);
    final w = LepicDeskWallet(
      service: service,
      walletDir: (chain) async {
        final d = Directory(WalletRegistry.firstWalletDir(support.path, chain));
        await d.create(recursive: true);
        return d.path;
      },
      secrets: MemorySecretStore(),
      filesDir: () async => support,
      nodePoll: const Duration(hours: 1),
      rememberDir: () async => Directory('${support.path}/remember'),
    );
    addTearDown(w.dispose);
    await w.createWallet(password: password);
    expect(await w.unlock(password), isTrue);
    service.session.transactionsValue.add(_send());
    expect((await w.transactions()).map((t) => t.recovery), isNot(contains(_confirming)));

    service.session.recoveryMoved(key: 's:pay-1', recovery: _confirming);
    await pumpEventQueue();
    expect((await w.transactions()).single.recovery, _confirming);
  });
}
