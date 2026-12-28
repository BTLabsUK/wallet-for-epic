// SPDX-License-Identifier: Apache-2.0
// A send in flight on Overview: 0.1 in one output, 0.01 sent with a 0.008 fee, not in a block
// yet. The core locks the 0.1 and counts the 0.082 change as awaiting finalization, outside
// Total: the change is the wallet's own, never money awaiting someone. Overview names it by
// when it can be spent; Set aside keeps only what the send takes.
// Send and Receive look alike.
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/overview_screen.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_display.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart' as core show RecoveryState, TxRecovery;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

const _change = 8200000;

Tx _send({int? height, TxState state = TxState.posted, int confirmations = 0, core.TxRecovery? recovery}) => Tx(
  id: 1,
  slateId: 'a1',
  direction: TxDirection.sent,
  state: state,
  method: TxMethod.epicbox,
  amount: 1000000,
  fee: 800000,
  created: DateTime(2026, 10, 27),
  height: height,
  confirmations: confirmations,
  credited: _change,
  recovery: recovery,
);

class _Wallet extends MockDeskWallet {
  _Wallet() : super(delay: Duration.zero);

  @override
  Future<Balance> balance() async => const Balance(spendable: 0, awaitingConfirmation: 0, locked: 10000000, awaitingFinalization: _change);

  @override
  Future<List<Tx>> transactions() async => [_send()];
}

void main() {
  test('the change of a send not in a block is the wallet\'s own; a payment received is not', () {
    expect(ownChangeOffChain([_send()]), _change);
    expect(ownChangeOffChain([_send(height: 10, state: TxState.confirming)]), 0);
    expect(ownChangeOffChain([_send(state: TxState.cancelled)]), 0);
    final received = Tx(id: 2, slateId: 'b', direction: TxDirection.received, state: TxState.waitingRecipient, method: TxMethod.epicbox, amount: 5, fee: 0, created: DateTime(2026), credited: 5);
    expect(ownChangeOffChain([received]), 0);
    // Back in the balance: waiting for the answer, posted (no time until a block holds it),
    // or in a block (what is left of the 6); the longest timed wait counts.
    final waiting = ownChangeBack([_send(state: TxState.waitingRecipient)]);
    expect((waiting.waiting, waiting.offChain, waiting.inBlock, waiting.minutes), (_change, 0, 0, null));
    final posted = ownChangeBack([_send()]);
    expect((posted.waiting, posted.offChain, posted.inBlock, posted.minutes), (0, _change, 0, null));
    final both = ownChangeBack([_send(height: 10, state: TxState.confirming, confirmations: 2), _send()]);
    expect((both.offChain, both.inBlock, both.minutes), (_change, _change, 4));
    final late = ownChangeBack([_send(height: 10, state: TxState.confirming, confirmations: 9)]);
    expect(late.minutes, 1);
    expect(ownChangeBack([_send(state: TxState.cancelled), received]).minutes, isNull);
    final recovering = _send(recovery: core.TxRecovery(state: core.RecoveryState.posted, fee: BigInt.one));
    expect((ownChangeOffChain([recovering]), ownChangeBack([recovering]).offChain), (0, 0), reason: 'the core counts it nowhere');
    const b = Balance(spendable: 0, awaitingConfirmation: 0, locked: 10000000, awaitingFinalization: _change);
    expect(b.total, b.spendable + b.awaitingConfirmation + b.locked, reason: 'no double count, nothing missing');
  });

  testWidgets('Home: the change waits for a block, Set aside keeps what the send takes, Total the 0.1; Send is the main action', (tester) async {
    final container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(_Wallet())]);
    addTearDown(container.dispose);
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: const Scaffold(body: OverviewScreen())),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // The parts of the balance under the figure: one per part that is not zero.
    Finder part(String label) => find.byKey(ValueKey('overview-part-$label'));
    int cell(String label) => tester.widget<FitMoney>(find.descendant(of: part(label), matching: find.byType(FitMoney))).nano;

    expect(part(_l.deskPayTileAwaiting), findsNothing, reason: 'the change is the wallet\'s own: nothing waits for a sender');
    expect(cell(_l.deskPayTileLocked), 1800000, reason: 'the amount and its fee; the change is named apart');
    expect(tester.widget<Text>(find.byKey(const ValueKey('overview-back-block'))).data, _l.deskOvWaitingBlock(epicTextL(_l, _change)));
    expect(find.byKey(const ValueKey('overview-back-timed')), findsNothing, reason: 'no time before a block holds it');
    expect(part(_l.deskPayTileConfirming), findsNothing, reason: 'only coins paid to this wallet confirm');
    expect(cell(_l.deskOvBreakTotal), 10000000);
    final send = tester.widget<EButton>(find.widgetWithText(EButton, 'Send'));
    final receive = tester.widget<EButton>(find.widgetWithText(EButton, 'Receive'));
    expect(send.kind, EBtnKind.secondary, reason: 'Send and Receive are equal');
    expect(receive.kind, EBtnKind.secondary);
    expect(send.size, receive.size);
  });
}
