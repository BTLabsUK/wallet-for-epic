// SPDX-License-Identifier: Apache-2.0
// An undelivered Epicbox, HTTP or Tor send on the desktop: the row says Not delivered and offers
// Send again beside Cancel; the send being made right now is not offered; unlock sends
// nothing; Send again goes to the stored URL or onion.
import 'dart:io';

import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_detail.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_display.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/ui/kit/kit_icons.dart' show KitIcons;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart' as core;
import 'package:epic_wallet/src/l10n.dart' show AppLocalizations, appLocalizationsDelegates, englishStrings;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

const _password = 'test-pass-1234';

class _Desk extends MockDeskWallet {
  _Desk() : super(delay: Duration.zero);

  final List<int> resent = [];
  final List<int> reposted = [];
  bool fail = false;

  @override
  Future<bool> resendTx(int id) async {
    if (fail) throw StateError('relay down');
    resent.add(id);
    return confirms;
  }

  bool confirms = true;

  @override
  Future<void> repostTx(int id) async => reposted.add(id);
}

Tx _tx({bool undelivered = false, TxMethod method = TxMethod.epicbox, bool notPosted = false}) => Tx(
  id: 77,
  slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b1',
  direction: TxDirection.sent,
  state: notPosted ? TxState.posted : TxState.waitingRecipient,
  notPosted: notPosted,
  nodePost: notPosted
      ? (attempts: 1, last: core.NodePostResult.refused, answer: core.NodePostAnswer.refused, reason: null, lastAtUnix: 1790000000, accepted: false)
      : null,
  method: method,
  amount: 250000000,
  fee: 7000000,
  created: DateTime(2026, 10, 20),
  counterparty: method == TxMethod.http ? 'http://100.64.21.31:3415/v2/foreign' : 'esAlice@epicbox.example',
  cancellable: true,
  canSendAgain: undelivered,
  openDelivery: undelivered ? core.TxDelivery.failed : null,
);

Future<void> _pump(WidgetTester tester, Tx tx, _Desk desk) async {
  tester.view.physicalSize = const Size(900, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [deskApiProvider.overrideWithValue(desk)],
  );
  addTearDown(container.dispose);
  await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildDeskTheme(Brightness.dark),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: TxDetail(tx: tx),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets(
    'an undelivered send says so and offers Send again beside Cancel',
    (tester) async {
      final desk = _Desk();
      await _pump(tester, _tx(undelivered: true), desk);
      expect(statusOf(englishStrings, _tx(undelivered: true)).$1, _l.txStatusNotDelivered);
      expect(find.text(_l.txDetailsNotDeliveredBody), findsOneWidget);
      expect(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction), findsOneWidget);
      await tester.tap(find.widgetWithText(EButton, 'Send again'));
      await tester.pump();
      expect(desk.resent, [77]);
      // The toast's timer ends with the tree.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
    },
  );

  testWidgets('Send again that fails shows the error icon, not the success tick (qa-next)', (tester) async {
    final desk = _Desk()..fail = true;
    await _pump(tester, _tx(undelivered: true), desk);
    await tester.tap(find.widgetWithText(EButton, 'Send again'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final toast = find.byType(NoticeCard);
    expect(find.descendant(of: toast, matching: find.text('Not sent')), findsOneWidget);
    expect(find.descendant(of: toast, matching: find.byIcon(KitIcons.error)), findsOneWidget);
    expect(find.descendant(of: toast, matching: find.byIcon(KitIcons.success)), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets(
    'a Link HTTP send that was not delivered says so and offers Send again',
    (tester) async {
      final desk = _Desk();
      final tx = _tx(undelivered: true, method: TxMethod.http);
      await _pump(tester, tx, desk);
      expect(statusOf(englishStrings, tx).$1, _l.txStatusNotDelivered);
      expect(find.text(_l.txDetailsNotDeliveredBody), findsOneWidget);
      expect(find.textContaining('did not reach the epicbox'), findsNothing);
      await tester.tap(find.widgetWithText(EButton, 'Send again'));
      await tester.pump();
      expect(desk.resent, [77]);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
    },
  );

  testWidgets(
    'a send the node refused says it is not on the network and offers Broadcast again at once',
    (tester) async {
      final desk = _Desk();
      final tx = _tx(notPosted: true);
      await _pump(tester, tx, desk);
      expect(statusOf(englishStrings, tx).$1, _l.txStatusNotPosted);
      expect(find.text(_l.txDetailsNodeMissing), findsOneWidget);
      expect(find.textContaining('waiting for a block'), findsNothing);
      await tester.tap(find.widgetWithText(EButton, 'Post again'));
      await tester.pump();
      expect(desk.reposted, [77]);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
    },
  );

  testWidgets(
    'a send that is not undelivered (the one being sent now) has no Send again',
    (tester) async {
      await _pump(tester, _tx(), _Desk());
      expect(statusOf(englishStrings, _tx()).$1, _l.txStatusWaitingRecipient);
      expect(find.widgetWithText(EButton, 'Send again'), findsNothing);
      expect(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction), findsOneWidget);
    },
  );

  testWidgets('a contact payment not known to be delivered is not said on its way, and is sent again by a press', (tester) async {
    for (final delivery in [core.TxDelivery.waiting, core.TxDelivery.failed, core.TxDelivery.uncertain]) {
      final desk = _Desk()..confirms = delivery != core.TxDelivery.uncertain;
      final undelivered = delivery != core.TxDelivery.uncertain;
      // As the wallet lists it, through the desktop's own mapping.
      final tx = deskTx(
        core.fakeTx(
          id: 77,
          slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b1',
          kind: core.TxKind.sent,
          status: core.TxStatus.awaitingRecipient,
          amountDebited: BigInt.from(250000000),
          transport: 'epicbox',
          cancellable: true,
          pairingId: 'bob',
          delivery: delivery,
          undelivered: undelivered,
        ),
        tip: 1000,
        minConf: 10,
        fallbackId: -1,
      );
      final word = undelivered ? _l.txStatusNotDelivered : _l.deskTxSendUnconfirmed;
      expect(statusOf(_l, tx), (word, ETone.warn));
      expect(payStatusWithMailbox(_l, tx, 'Bob').$1, word);
      await _pump(tester, tx, desk);
      expect(find.textContaining('on its way'), findsNothing, reason: '$delivery');
      expect(find.text(_l.txDetailsNotDeliveredBody), findsOneWidget, reason: '$delivery');
      expect(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction), findsOneWidget);
      expect(desk.resent, isEmpty);
      await tester.tap(find.widgetWithText(EButton, _l.deskTxSendAgain));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(desk.resent, [77]);
      // Not confirmed: the payment's own state says it, and the answer to the press.
      expect(find.text(desk.confirms ? _l.deskTxSentAgain : _l.deskTxSendUnconfirmed), desk.confirms ? findsOneWidget : findsNWidgets(3));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
    }
  });

  test('unlock sends no undelivered send again', () async {
    final dir = Directory.systemTemp.createTempSync('resend');
    addTearDown(() => dir.deleteSync(recursive: true));
    final secrets = MemorySecretStore();
    final session = core.FakeWalletSession(
      transactions: [
        core.fakeTx(
          id: 4,
          slateId: 'a',
          kind: core.TxKind.sent,
          status: core.TxStatus.awaitingRecipient,
          transport: 'epicbox',
          undelivered: true,
        ),
        core.fakeTx(
          id: 5,
          slateId: 'b',
          kind: core.TxKind.sent,
          status: core.TxStatus.awaitingRecipient,
          transport: 'epicbox',
        ),
        // Its recipient may be offline: it waits for the user's Send again.
        core.fakeTx(
          id: 6,
          slateId: 'c',
          kind: core.TxKind.sent,
          status: core.TxStatus.awaitingRecipient,
          transport: 'http',
          counterparty: 'http://100.64.21.31:3415/v2/foreign',
          undelivered: true,
        ),
      ],
    );
    final service = core.FakeWalletService(
      password: _password,
      session: session,
    )..existingWallets.add('${dir.path}/wallets/mainnet');
    final wallet = LepicDeskWallet(
      service: service,
      walletDir: (chain) async => WalletRegistry.firstWalletDir(dir.path, chain),
      secrets: secrets,
      filesDir: () async => dir,
    );
    expect(await wallet.unlock(_password), isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(session.resentEpicboxKeys, isEmpty);
    expect(session.httpSends, isEmpty);
    await wallet.dispose();
  });

  test('Send again on a Link send goes to its stored URL or onion', () async {
    final dir = Directory.systemTemp.createTempSync('resend');
    addTearDown(() => dir.deleteSync(recursive: true));
    const onion = 'fiax36yk6a2bksffszfskxao4pt726tbagetojui5ohv2fc36wfc5sad.onion';
    final session = core.FakeWalletSession(
      transactions: [
        core.fakeTx(
          id: 6,
          slateId: 'c',
          kind: core.TxKind.sent,
          status: core.TxStatus.awaitingRecipient,
          transport: 'http',
          counterparty: 'http://100.64.21.31:3415/v2/foreign',
          undelivered: true,
        ),
        core.fakeTx(
          id: 7,
          slateId: 'd',
          kind: core.TxKind.sent,
          status: core.TxStatus.awaitingRecipient,
          transport: 'tor',
          counterparty: onion,
          undelivered: true,
        ),
      ],
    );
    final service = core.FakeWalletService(
      password: _password,
      session: session,
    )..existingWallets.add('${dir.path}/wallets/mainnet');
    final wallet = LepicDeskWallet(
      service: service,
      walletDir: (chain) async => WalletRegistry.firstWalletDir(dir.path, chain),
      secrets: MemorySecretStore(),
      filesDir: () async => dir,
    );
    expect(await wallet.unlock(_password), isTrue);
    await wallet.resendTx(6);
    expect(session.httpSends.single, (
      amount: null,
      txId: 6,
      url: 'http://100.64.21.31:3415/v2/foreign',
      allowPlainHttp: true,
    ));
    // Tor is off until it starts: the onion send says so and goes nowhere else.
    await expectLater(wallet.resendTx(7), throwsA(isA<DeskError>()));
    expect(session.torSends, isEmpty);
    expect(session.resentEpicboxKeys, isEmpty);
    expect((await wallet.transactions()).where((t) => t.canSendAgain).map((t) => t.id), [7]);
    await wallet.dispose();
  });

  group('a relay that does not answer is named', () {
    late Directory dir;
    late core.FakeWalletSession session;
    late LepicDeskWallet wallet;
    const relayError = core.WalletError(kind: core.WalletErrorKind.transportFailed, message: 'epicbox post failed: relay sent nothing in time');

    setUp(() async {
      dir = Directory.systemTemp.createTempSync('resend');
      session = core.FakeWalletSession(
        transactions: [
          core.fakeTx(
            id: 4,
            slateId: 'a',
            kind: core.TxKind.sent,
            status: core.TxStatus.awaitingRecipient,
            transport: 'epicbox',
            counterparty: '${'b' * 52}@epicbox.stackwalle',
            undelivered: true,
          ),
        ],
      );
      final service = core.FakeWalletService(password: _password, session: session)..existingWallets.add('${dir.path}/wallets/mainnet');
      wallet = LepicDeskWallet(
        service: service,
        walletDir: (chain) async => WalletRegistry.firstWalletDir(dir.path, chain),
        secrets: MemorySecretStore(),
        filesDir: () async => dir,
      );
      expect(await wallet.unlock(_password), isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      session.resentEpicboxKeys.clear();
      await wallet.sync();
      session.summaryValue = core.WalletSummary(
        lastConfirmedHeight: BigInt.from(2500000),
        minimumConfirmations: BigInt.from(3),
        total: BigInt.from(100000000),
        spendable: BigInt.from(100000000),
        awaitingConfirmation: BigInt.zero,
        awaitingFinalization: BigInt.zero,
        immature: BigInt.zero,
        locked: BigInt.zero,
        validatedWithNode: true,
      );
    });

    tearDown(() async {
      await wallet.dispose();
      dir.deleteSync(recursive: true);
    });

    test('Send again that fails says which server did not answer', () async {
      session.resendEpicboxError = relayError;
      Object? caught;
      try {
        await wallet.resendTx(4);
      } on Object catch (e) {
        caught = e;
      }
      expect(caught, isA<DeskError>());
      expect(deskErrorText(caught!, englishStrings), 'epicbox.stackwalle did not answer.');
    });

    test('a send that is not delivered says which server did not answer', () async {
      session.sendError = relayError;
      final r = await wallet.send(SendRequest(method: TxMethod.epicbox, amount: 1000, to: '${'c' * 52}@epicbox.stackwalle'));
      expect(r, isA<SendFailed>());
      expect((r as SendFailed).message, startsWith('Not delivered: epicbox.stackwalle did not answer.'));
      expect(r.inActivity, isTrue);
    });
  });
}
