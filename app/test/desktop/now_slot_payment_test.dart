// SPDX-License-Identifier: Apache-2.0
// The status bar's payment line waits for a block only once a post was accepted: before that it
// says what the payment's row says.
import 'package:epic_wallet/src/desktop/app/status_bar.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_display.dart' show statusOf;
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/models.dart' show RecoveryState, TxRecovery;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;

class _Wallet extends MockDeskWallet {
  _Wallet(this.rows) : super(delay: Duration.zero);
  final List<Tx> rows;

  @override
  Future<List<Tx>> transactions() async => rows;
}

Tx _tx({TxDirection direction = TxDirection.received, TxFlow flow = TxFlow.invoice, bool posting = false, int id = 1, bool notPosted = false, TxRecovery? recovery}) => Tx(
  id: id,
  slateId: 'one',
  direction: direction,
  state: TxState.posted,
  method: TxMethod.epicbox,
  amount: 2780000,
  fee: 0,
  created: DateTime.now(),
  flow: flow,
  posting: posting,
  notPosted: notPosted,
  recovery: recovery,
);

void main() {
  Future<void> show(WidgetTester t, Tx tx, [List<Tx> more = const []]) async {
    t.view.physicalSize = const Size(1400, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(_Wallet([tx, ...more]))], retry: (_, _) => null);
    addTearDown(c.dispose);
    await t.runAsync(() => c.read(deskProvider.notifier).refresh());
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: Align(alignment: Alignment.bottomCenter, child: DeskStatusBar())),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
  }

  testWidgets('a paid invoice whose post is not accepted yet says not posted, as its row does', (t) async {
    await show(t, _tx(posting: true));
    expect(find.textContaining(_l.deskSlotNotPosted), findsWidgets);
    expect(find.textContaining(_l.deskSlotWaitingBlock), findsNothing);
    await end(t);
  });

  testWidgets('a payment out whose post is not accepted yet says Posting', (t) async {
    await show(t, _tx(direction: TxDirection.sent, flow: TxFlow.payment, posting: true));
    expect(find.textContaining(_l.postFinishedPosting), findsWidgets);
    expect(find.textContaining(_l.deskSlotWaitingBlock), findsNothing);
    await end(t);
  });

  testWidgets('a posted payment waits for a block', (t) async {
    await show(t, _tx());
    expect(find.textContaining(_l.deskSlotWaitingBlock), findsWidgets);
    await end(t);
  });

  for (final (state, waits) in [(RecoveryState.posting, false), (RecoveryState.posted, true)]) {
    testWidgets('a recovery ${state.name}: ${waits ? 'waits' : 'no word of waiting'} for a block', (t) async {
      await show(t, _tx(direction: TxDirection.sent, flow: TxFlow.payment, notPosted: true, recovery: TxRecovery(state: state, needed: 5)));
      expect(find.textContaining(_l.txStatusRecovering), findsWidgets);
      expect(find.textContaining(_l.deskSlotWaitingBlock), waits ? findsWidgets : findsNothing);
      await end(t);
    });
  }

  testWidgets('a payment whose coins are recovered says that, once, and offers no post', (t) async {
    await show(
      t,
      _tx(
        direction: TxDirection.sent,
        flow: TxFlow.payment,
        notPosted: true,
        recovery: const TxRecovery(state: RecoveryState.confirming, confirmations: 1, needed: 5, sentTxId: 2, receivedTxId: 3),
      ),
      [_tx(id: 2, direction: TxDirection.sent, flow: TxFlow.payment), _tx(id: 3, flow: TxFlow.payment)],
    );
    expect(find.textContaining(_l.txStatusRecovering), findsWidgets);
    expect(find.textContaining(_l.deskSlotOf('1', '5')), findsWidgets);
    expect(find.textContaining(_l.deskSlotNotPosted), findsNothing);
    expect(find.textContaining(_l.deskTxBroadcastAgain), findsNothing);
    expect(find.text(_l.deskSlotPaymentsMoving(3)), findsNothing);
    await end(t);
  });

  testWidgets('a recovery no node confirmed asks to recover again, here and in its row', (t) async {
    final tx = _tx(direction: TxDirection.sent, flow: TxFlow.payment, notPosted: true, recovery: const TxRecovery(state: RecoveryState.uncertain, needed: 5));
    await show(t, tx);
    expect(find.textContaining(_l.txStatusRecoverAgain), findsWidgets);
    expect(find.textContaining(_l.txStatusRecovering), findsNothing);
    expect(statusOf(_l, tx), (_l.txStatusRecoverAgain, ETone.warn));
    await end(t);
  });
}
