// SPDX-License-Identifier: Apache-2.0
// A payment's page follows LEPIC's delivery and node posts: whether its message is waiting,
// sent, uncertain or failed, the node's
// reply and the block of the next post while the node does not take it, and which of the three
// ways a send expired. Phone and desktop.

import 'package:epic_wallet/src/desktop/data/clock.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_detail.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart' show FakeRelayProbe, relayProbeProvider;
import 'package:epic_wallet/src/settings.dart' show clockProvider;
import 'package:epic_wallet/src/ui/kit/kit_kv.dart' show KitKvRow;
import 'package:epic_wallet/src/ui/tx_details_screen.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

final _l = englishStrings;
final DateTime _now = DateTime(2026, 11, 18, 12);
int _at(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

const _link = 'epic:epic1qtestlink0000000000000000000000000000?amount=150000000';

/// A payment-link send waiting for its recipient, whose message may not have arrived.
TxEntry _linkSend(String slateId, {TxDelivery delivery = TxDelivery.uncertain}) => fakeTx(
  id: 5,
  slateId: slateId,
  kind: TxKind.sent,
  status: TxStatus.awaitingRecipient,
  createdAtUnix: _at(_now.subtract(const Duration(hours: 1))),
  amountDebited: BigInt.from(150000000),
  fee: BigInt.from(600000),
  transport: 'file',
  epic1Via: Epic1Via.link,
  delivery: delivery,
);

/// The node refused the latest of two posts of a finished send.
const TxNodePost _refusedPost = (attempts: 2, last: NodePostResult.refused, answer: NodePostAnswer.refused, reason: 'Transaction pool full', lastAtUnix: 1790000600, nextHeight: 2500120, accepted: false);

/// The node took the only post of a finished send; LEPIC posts it again after some blocks.
const TxNodePost _acceptedPost = (attempts: 1, last: NodePostResult.accepted, answer: NodePostAnswer.accepted, reason: null, lastAtUnix: 1790000600, nextHeight: 2500130, accepted: true);

/// A finished send the node refused: its reply and the block of the next post.
TxEntry _refused() => fakeTx(
  id: 6,
  slateId: 'refused-1',
  kind: TxKind.sent,
  status: TxStatus.awaitingConfirmation,
  createdAtUnix: _at(_now.subtract(const Duration(hours: 3))),
  amountDebited: BigInt.from(150000000),
  fee: BigInt.from(600000),
  counterparty: 'esService@epicbox.epiccash.com',
  transport: 'epicbox',
  finalizedAtUnix: _at(_now.subtract(const Duration(hours: 2))),
  repostable: true,
  nodePost: _refusedPost,
);

/// A finished send the node accepted, not yet in a block.
TxEntry _posted() => fakeTx(
  id: 8,
  slateId: 'posted-1',
  kind: TxKind.sent,
  status: TxStatus.awaitingConfirmation,
  createdAtUnix: _at(_now.subtract(const Duration(hours: 3))),
  amountDebited: BigInt.from(150000000),
  fee: BigInt.from(600000),
  counterparty: 'esService@epicbox.epiccash.com',
  transport: 'epicbox',
  finalizedAtUnix: _at(_now.subtract(const Duration(hours: 2))),
  kernelExcess: '08ab',
  nodePost: _acceptedPost,
);

/// A send to a link (ADR 0072) its recipient declined, with a note when [note] is set.
TxEntry _declined({String? note, bool declined = true}) => fakeTx(
  id: 7,
  slateId: 'declined-1',
  kind: declined ? TxKind.sentCancelled : TxKind.sent,
  status: declined ? TxStatus.cancelled : TxStatus.awaitingConfirmation,
  createdAtUnix: _at(_now.subtract(const Duration(hours: 1))),
  amountDebited: BigInt.from(150000000),
  fee: BigInt.from(600000),
  transport: 'file',
  epic1Via: Epic1Via.link,
  receiverDeclinedAtUnix: declined ? _at(_now.subtract(const Duration(minutes: 30))) : null,
  receiverDeclinedNote: note,
);

class _Open extends SessionNotifier {
  _Open(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

Future<ProviderContainer> _phone(WidgetTester tester, FakeWalletSession session, String txKey) async {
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
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TxDetailsScreen(txKey: txKey),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(TxDetailsScreen)));
}

Future<void> _real(WidgetTester tester, [int ms = 400]) async {
  await tester.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<MockDeskWallet> _desk(WidgetTester tester, Future<Tx> Function(MockDeskWallet mock) tx) async {
  tester.view.physicalSize = const Size(1280, 1100);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final mock = MockDeskWallet(delay: Duration.zero);
  final c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(mock), deskClockProvider.overrideWithValue(() => _now)]);
  addTearDown(c.dispose);
  final shown = (await tester.runAsync(() async {
    await c.read(deskProvider.notifier).refresh();
    return tx(mock);
  }))!;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildDeskTheme(Brightness.dark),
        home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: TxDetail(tx: shown))),
      ),
    ),
  );
  await _real(tester);
  return mock;
}

/// Unmounts the screen and lets Riverpod's auto-dispose timer run before the test ends.
Future<void> _end(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 1));
}

String _deskText(WidgetTester tester, Key key) => tester.widget<Text>(find.byKey(key)).data!;

/// A desktop payment-link send of [mock]'s, as the history lists it, with [delivery].
Tx _deskLinkSend(String slateId, TxDelivery delivery) => Tx(
  id: 41,
  slateId: slateId,
  direction: TxDirection.sent,
  state: TxState.waitingRecipient,
  method: TxMethod.file,
  amount: 150000000,
  fee: 600000,
  created: _now.subtract(const Duration(hours: 1)),
  epic1Via: Epic1Via.link,
  delivery: delivery,
);

void main() {
  setUpAll(initializeDateFormatting);

  group('phone', () {
    testWidgets('an uncertain message: its Delivery row', (tester) async {
      final session = FakeWalletSession();
      final paid = await session.epic1Fake.payLink(link: _link, minimumConfirmations: BigInt.from(10));
      session.transactionsValue.add(_linkSend(paid.slateId));
      await _phone(tester, session, 's:${paid.slateId}');
      expect(find.text(_l.txDetailsDelivery), findsOneWidget);
      expect(find.text(_l.txDeliveryUncertain), findsOneWidget);
    });

    for (final (delivery, word) in [(TxDelivery.sent, _l.txStatusSent), (TxDelivery.waiting, _l.txDeliveryWaiting)]) {
      testWidgets('a message ${delivery.name}: its Delivery row', (tester) async {
        await _phone(tester, FakeWalletSession(transactions: [_linkSend('link-1', delivery: delivery)]), 's:link-1');
        expect(tester.widget<KitKvRow>(find.byKey(txDeliveryKey)).value, word);
      });
    }

    testWidgets('the node refused it: its reply and the block of the next post', (tester) async {
      await _phone(tester, FakeWalletSession(transactions: [_refused()]), 's:refused-1');
      expect(tester.widget<KitKvRow>(find.byKey(txNodeReplyKey)).value, '${_l.txNodeRefused} · 2 posts');
      expect(tester.widget<KitKvRow>(find.byKey(txNextTryKey)).value, '2,500,120');
    });

    testWidgets('the node\'s own text: only under Technical details', (tester) async {
      await _phone(tester, FakeWalletSession(transactions: [_refused()]), 's:refused-1');
      expect(find.byKey(txNodeTextKey), findsNothing);
      expect(find.text('Transaction pool full', findRichText: true), findsNothing);
      // More, then Technical details: it lists no coins, so the row is the page's.
      await tester.ensureVisible(find.byKey(txDetailsMoreKey));
      await tester.tap(find.byKey(txDetailsMoreKey));
      await tester.pumpAndSettle();
      expect(find.byKey(txNodeTextKey), findsNothing);
      await tester.ensureVisible(find.byKey(txDetailsTechnicalKey));
      await tester.tap(find.byKey(txDetailsTechnicalKey));
      await tester.pumpAndSettle();
      expect(tester.widget<KitKvRow>(find.byKey(txNodeTextKey)).value, 'Transaction pool full');
    });

    testWidgets('cancelled: the node\'s answer stays on the page', (tester) async {
      final tx = _refused();
      await _phone(tester, FakeWalletSession(transactions: [fakeTx(id: tx.id, slateId: tx.slateId, kind: tx.kind, status: TxStatus.cancelled, createdAtUnix: tx.createdAtUnix, amountDebited: tx.amountDebited, fee: tx.fee, finalizedAtUnix: tx.finalizedAtUnix, nodePost: _refusedPost)]), 's:refused-1');
      expect(tester.widget<KitKvRow>(find.byKey(txNodeReplyKey)).value, '${_l.txNodeRefused} · 2 posts');
    });

    testWidgets('posted: the node\'s answer and the posts, no next post', (tester) async {
      await _phone(tester, FakeWalletSession(transactions: [_posted()]), 's:posted-1');
      expect(tester.widget<KitKvRow>(find.byKey(txNodeReplyKey)).value, 'Accepted · 1 post');
      expect(find.byKey(txNextTryKey), findsNothing);
    });

    for (final (answer, word) in [
      (NodePostAnswer.alreadyOnChain, _l.txNodeOnChain),
      (NodePostAnswer.spentInputs, _l.txNodeSpentInputs),
      (NodePostAnswer.overCapacity, _l.txStatusNodeBusy),
      (NodePostAnswer.chainUnread, _l.txNodeChainUnread),
    ]) {
      testWidgets('the node answered ${answer.name}: its class in words, never its raw text', (tester) async {
        final tx = _refused();
        final post = (attempts: 2, last: NodePostResult.refused, answer: answer, reason: 'raw node text', lastAtUnix: 1790000600, nextHeight: 2500120, accepted: false);
        await _phone(tester, FakeWalletSession(transactions: [fakeTx(id: tx.id, slateId: tx.slateId, kind: tx.kind, status: tx.status, createdAtUnix: tx.createdAtUnix, amountDebited: tx.amountDebited, fee: tx.fee, finalizedAtUnix: tx.finalizedAtUnix, repostable: true, nodePost: post)]), 's:refused-1');
        expect(tester.widget<KitKvRow>(find.byKey(txNodeReplyKey)).value, '$word · 2 posts');
      });
    }

    testWidgets('finalized and still posting: Posting, never Posted to the network (A-17)', (tester) async {
      final tx = _posted();
      await _phone(tester, FakeWalletSession(transactions: [fakeTx(id: tx.id, slateId: tx.slateId, kind: tx.kind, status: tx.status, createdAtUnix: tx.createdAtUnix, amountDebited: tx.amountDebited, fee: tx.fee, counterparty: tx.counterparty, transport: tx.transport, finalizedAtUnix: tx.finalizedAtUnix, kernelExcess: '08ab', posting: true)]), 's:posted-1');
      // The phone's steps carry it: the network step reads Posting, never In the network.
      expect(find.text(_l.phoneProgPosting), findsOneWidget);
      expect(find.text(_l.phoneProgInNetwork), findsNothing);
      expect(find.text(_l.txDetailsPublished), findsNothing);
    });
  });

  group('phone, a send to a link', () {
    testWidgets('a declined send: the recipient\'s note under the status, no Reference row', (tester) async {
      await _phone(tester, FakeWalletSession(transactions: [_declined(note: 'Order expired')]), 's:declined-1');
      expect(find.byKey(const ValueKey('tx-reference')), findsNothing);
      final note = tester.widget<Text>(find.byKey(txReceiverNoteKey));
      expect(note.data, _l.txDetailsReceiverNote('Order expired'));
      expect(note.maxLines, 2);
      expect(note.overflow, TextOverflow.ellipsis);
    });

    testWidgets('no note, or not declined: no note line', (tester) async {
      await _phone(tester, FakeWalletSession(transactions: [_declined()]), 's:declined-1');
      expect(find.byKey(txReceiverNoteKey), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await _phone(tester, FakeWalletSession(transactions: [_declined(note: 'Order expired', declined: false)]), 's:declined-1');
      expect(find.byKey(txReceiverNoteKey), findsNothing);
    });
  });

  group('desktop, a send to a link', () {
    Tx declined({String? note}) => Tx(
      id: 43,
      slateId: 'declined-1',
      direction: TxDirection.sent,
      state: TxState.cancelled,
      method: TxMethod.file,
      amount: 150000000,
      fee: 600000,
      created: _now.subtract(const Duration(hours: 1)),
      epic1Via: Epic1Via.link,
      receiverDeclined: true,
      receiverDeclinedNote: note,
    );

    testWidgets('a declined send: the recipient\'s note under the status, no Reference fact', (tester) async {
      await _desk(tester, (_) async => declined(note: 'Order expired'));
      expect(find.byKey(const ValueKey('tx-reference')), findsNothing);
      expect(_deskText(tester, const ValueKey('tx-receiver-note')), _l.txDetailsReceiverNote('Order expired'));
      await _end(tester);
    });

    testWidgets('no note: no note line', (tester) async {
      await _desk(tester, (_) async => declined());
      expect(find.byKey(const ValueKey('tx-receiver-note')), findsNothing);
      await _end(tester);
    });
  });

  group('desktop', () {
    testWidgets('a failed message: its Delivery fact', (tester) async {
      await _desk(tester, (m) async {
        final paid = await m.epic1Fake.payLink(link: _link, minimumConfirmations: BigInt.from(10));
        return _deskLinkSend(paid.slateId, TxDelivery.failed);
      });
      expect(_deskText(tester, deskTxDeliveryKey), _l.txStatusNotDelivered);
      await _end(tester);
    });

    testWidgets('the node refused it: its reply and the block of the next post', (tester) async {
      await _desk(
        tester,
        (_) async => Tx(
          id: 42,
          slateId: 'refused-1',
          direction: TxDirection.sent,
          state: TxState.posted,
          method: TxMethod.epicbox,
          amount: 150000000,
          fee: 600000,
          created: _now.subtract(const Duration(hours: 3)),
          notPosted: true,
          nodePost: _refusedPost,
        ),
      );
      expect(_deskText(tester, deskTxNodeReplyKey), '${_l.txNodeRefused} · 2 posts');
      expect(_deskText(tester, deskTxNextTryKey), '2,500,120');
      expect(find.byKey(deskTxDeliveryKey), findsNothing);
      // The node's own text: only with the technical rows (More).
      await tester.tap(find.byKey(const ValueKey('tx-more')));
      await tester.pumpAndSettle();
      expect(_deskText(tester, deskTxNodeTextKey), 'Transaction pool full');
      await _end(tester);
    });

    testWidgets('cancelled: the node\'s answer stays on the page', (tester) async {
      await _desk(
        tester,
        (_) async => Tx(
          id: 43,
          slateId: 'refused-1',
          direction: TxDirection.sent,
          state: TxState.cancelled,
          method: TxMethod.epicbox,
          amount: 150000000,
          fee: 600000,
          created: _now.subtract(const Duration(hours: 3)),
          nodePost: _refusedPost,
        ),
      );
      expect(_deskText(tester, deskTxNodeReplyKey), '${_l.txNodeRefused} · 2 posts');
      await _end(tester);
    });

    testWidgets('posted: the node\'s answer and the posts, no next post', (tester) async {
      await _desk(
        tester,
        (_) async => Tx(
          id: 44,
          slateId: 'posted-1',
          direction: TxDirection.sent,
          state: TxState.posted,
          method: TxMethod.epicbox,
          amount: 150000000,
          fee: 600000,
          created: _now.subtract(const Duration(hours: 3)),
          nodePost: _acceptedPost,
        ),
      );
      expect(_deskText(tester, deskTxNodeReplyKey), 'Accepted · 1 post');
      expect(find.byKey(deskTxNextTryKey), findsNothing);
      await _end(tester);
    });

    for (final (name, posting, line) in [('still posting', true, _l.txDetailsPosting), ('accepted by the node', false, _l.deskTxNowPosted)]) {
      testWidgets('finalized, $name: ${posting ? 'Posting, never Posted (A-17)' : 'Posted to the network'}', (tester) async {
        await _desk(
          tester,
          (_) async => Tx(
            id: 45,
            slateId: 'posting-1',
            direction: TxDirection.sent,
            state: TxState.posted,
            method: TxMethod.epicbox,
            amount: 150000000,
            fee: 600000,
            created: _now.subtract(const Duration(minutes: 1)),
            posting: posting,
          ),
        );
        expect(find.text(line), findsOneWidget);
        if (posting) expect(find.text(_l.deskTxNowPosted), findsNothing);
        await _end(tester);
      });
    }

    for (final (reason, text) in [
      (CancelReason.expiry, _l.txDetailsCancelledUnanswered),
      (CancelReason.expiryNotMined, _l.txDetailsCancelledNotOnChain),
      (CancelReason.expiryRefused, _l.txDetailsCancelledRefused),
      (CancelReason.expiryReorged, _l.txDetailsCancelledReorged),
    ]) {
      testWidgets('an expired send says why: ${reason.name}', (tester) async {
        await _desk(
          tester,
          (_) async => Tx(
            id: 43,
            slateId: 'expired-1',
            direction: TxDirection.sent,
            state: TxState.cancelled,
            method: TxMethod.epicbox,
            amount: 150000000,
            fee: 600000,
            created: _now.subtract(const Duration(days: 2)),
            cancelReason: reason,
          ),
        );
        expect(find.text(text), findsOneWidget);
        expect(find.text(_l.deskTxNowCancelled), findsNothing);
        await _end(tester);
      });
    }
  });
}
