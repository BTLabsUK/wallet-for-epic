// SPDX-License-Identifier: Apache-2.0
// LEPIC's `recoveryChanged`: the recovery of a send moved on. The row and the payment's page
// follow it without a refresh, on phone and desktop, through the session's payment events.
import 'dart:async';
import 'dart:io';

import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/lepic_wallet_service.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart' show FakeRelayProbe, relayProbeProvider;
import 'package:epic_wallet/src/settings.dart' show clockProvider;
import 'package:epic_wallet/src/ui/common.dart' show DangerButton, txStatusLabel;
import 'package:epic_wallet/src/ui/invoices_screen.dart' show InvoicesEntry;
import 'package:epic_wallet/src/ui/kit/kit_button.dart';
import 'package:epic_wallet/src/ui/payment_steps.dart' show paymentStepWord;
import 'package:epic_wallet/src/ui/tx_details_screen.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lepic/lepic.dart' as lepic;

final _l = englishStrings;
final DateTime _now = DateTime(2026, 11, 18, 12);
int _at(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

const _posted = TxRecovery(state: RecoveryState.posted, needed: 10);
const _confirming = TxRecovery(state: RecoveryState.confirming, confirmations: 4, needed: 10);

/// A finalized send the node did not take, whose recovery the node took.
TxEntry _send({TxRecovery recovery = _posted, bool posted = false}) => copyTx(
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
    repostable: !posted,
  ),
  note: null,
  recovery: recovery,
);

/// A wallet whose node answers no refresh until [answer] completes.
class _SlowNode extends FakeWalletSession {
  _SlowNode(TxEntry tx) : super(transactions: [tx]);

  Completer<void>? answer;

  @override
  Stream<RefreshProgress> refresh({required BigInt minimumConfirmations}) async* {
    await answer?.future;
    yield* super.refresh(minimumConfirmations: minimumConfirmations);
  }
}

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

  Future<FakeWalletSession> open(WidgetTester tester, TxEntry tx, {FakeWalletSession? session}) async {
    session ??= FakeWalletSession(transactions: [tx]);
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
          sessionProvider.overrideWith(() => _Open(session!)),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Stack(children: [InvoicesEntry(visible: false), TxDetailsScreen(txKey: 's:pay-1')]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return session;
  }

  testWidgets('phone: the open page and the row show the new state at once', (tester) async {
    final session = await open(tester, _send());
    expect(find.text(_l.txDetailsRecoveryWaiting), findsOneWidget);

    session.recoveryMoved(key: 's:pay-1', recovery: _confirming);
    await tester.pumpAndSettle();
    expect(find.text(_l.txDetailsRecoveryWaiting), findsNothing);
    expect(find.text(_l.txDetailsRecoveryConfirming(4, 10)), findsOneWidget);
    // The payment is not posted any more: no such status, steps or button beside the recovery.
    expect(find.text(_l.txStatusRecovering), findsWidgets);
    expect(find.text(_l.txStatusNotPosted), findsNothing);
    expect(find.text(_l.txDetailsBroadcastAgain), findsNothing);
    final container = ProviderScope.containerOf(tester.element(find.byType(TxDetailsScreen)));
    expect(container.read(homeProvider).value!.transactions.single.recovery, _confirming);
  });

  testWidgets('phone: the page reads as recovering once the press is accepted, before the node answers', (tester) async {
    final session = _SlowNode(copyTx(_send(recovery: const TxRecovery(state: RecoveryState.failed)), note: null, recoverable: true));
    await open(tester, session.transactionsValue.single, session: session);
    expect(find.text(_l.txStatusRecovering), findsNothing);
    final node = session.answer = Completer<void>();
    final press = find.widgetWithText(KitButton, _l.txDetailsRecoverCoins);
    await tester.ensureVisible(press);
    await tester.tap(press);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DangerButton).last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(session.recoveredKeys, ['s:pay-1']);
    expect(find.text(_l.txStatusRecovering), findsWidgets);
    expect(find.text(_l.txDetailsRecoveryWaiting), findsOneWidget);
    expect(find.text(_l.txDetailsBroadcastAgain), findsNothing);
    node.complete();
    await tester.pumpAndSettle();
    expect(find.text(_l.txStatusRecovering), findsWidgets);
  });

  testWidgets('phone: the refusal of a recovery goes once the payment is posted', (tester) async {
    const refused = TxRecovery(state: RecoveryState.failed);
    final session = await open(tester, _send(recovery: refused));
    expect(find.text(_l.txDetailsRecoveryFailed), findsOneWidget);
    session.transactionsValue = [_send(recovery: refused, posted: true)];
    session.recoveryMoved(key: 's:pay-1', recovery: refused);
    await tester.pumpAndSettle();
    expect(find.text(_l.txDetailsRecoveryFailed), findsNothing);
  });

  testWidgets('phone: no Cancel payment while the coins are on their way back', (tester) async {
    final session = await open(tester, _send(recovery: const TxRecovery(state: RecoveryState.failed)));
    expect(find.text(_l.txDetailsCancelPayment), findsOneWidget);
    for (final r in [_posted, _confirming]) {
      session.recoveryMoved(key: 's:pay-1', recovery: r);
      await tester.pumpAndSettle();
      expect(find.text(_l.txDetailsCancelPayment), findsNothing);
    }
  });

  test('a payment whose coins are recovered reads so, and as before once that failed', () {
    TxEntry at(TxRecovery r) => copyTx(_send(), note: null, recovery: r);
    for (final r in [_posted, _confirming]) {
      expect(txStatusLabel(_l, at(r), BigInt.from(100)), _l.txStatusRecovering);
      expect(paymentStepWord(_l, at(r), BigInt.from(100), who: 'Anna'), _l.txStatusRecovering);
      expect(txExplanation(_l, at(r), BigInt.from(100)), recoveryLine(_l, r));
      expect(isStuck(at(r)), isFalse);
    }
    // No node confirmed it: the row asks for the press its page asks for.
    final uncertain = at(const TxRecovery(state: RecoveryState.uncertain));
    expect(txStatusLabel(_l, uncertain, BigInt.from(100)), _l.txStatusRecoverAgain);
    expect(_l.txDetailsRecoveryUncertain, contains(_l.txStatusRecoverAgain));
    final failed = at(const TxRecovery(state: RecoveryState.failed));
    expect(txStatusLabel(_l, failed, BigInt.from(100)), isNot(_l.txStatusRecovering));
    expect(isStuck(failed), isTrue);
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
