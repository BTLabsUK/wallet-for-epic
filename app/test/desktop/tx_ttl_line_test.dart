// SPDX-License-Identifier: Apache-2.0
// The desktop payment detail names when an open payment cancels by itself (LEPIC 0.6.0: a send
// expires 10,080 blocks on, about 7 days), in the phone's sentence under the status. A payment
// in a block has no such line.
import 'package:epic_wallet/src/desktop/data/clock.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/models.dart';
import 'package:epic_wallet/src/desktop/data/state.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_detail.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/mock_fixtures.dart' show mockTip;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;
const _ttl = ValueKey('tx-ttl');

Tx _send(TxState state, {int? expiryHeight}) => Tx(
  id: 78,
  slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b2',
  direction: TxDirection.sent,
  state: state,
  method: TxMethod.epicbox,
  amount: 250000000,
  fee: 7000000,
  created: DateTime(2026, 11, 20),
  counterparty: 'esAlice@epicbox.example',
  cancellable: state == TxState.waitingRecipient,
  confirmations: state == TxState.confirming ? 2 : 0,
  height: state == TxState.confirming ? mockTip - 1 : null,
  expiryHeight: expiryHeight,
);

Future<void> _pump(WidgetTester tester, Tx tx) async {
  tester.view.physicalSize = const Size(900, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero)), deskClockProvider.overrideWithValue(() => DateTime(2026, 11, 20, 12))],
  );
  addTearDown(container.dispose);
  await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildDeskTheme(Brightness.dark),
        home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: TxDetail(tx: tx))),
      ),
    ),
  );
  // A waiting send's step animates for ever: bounded frames, never pumpAndSettle.
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// Unmounts the widget and lets Riverpod's auto-dispose timer run before the test ends.
Future<void> _end(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 1));
}

void main() {
  testWidgets('a waiting send names the block it cancels at and the time left', (tester) async {
    await _pump(tester, _send(TxState.waitingRecipient, expiryHeight: mockTip + 10080));
    expect(tester.widget<Text>(find.byKey(_ttl)).data, _l.txDetailsCancelsAtBlockInDays('3,775,055', 7));
    await _end(tester);
  });

  testWidgets('a send without an expiry, or in a block, has no such line', (tester) async {
    await _pump(tester, _send(TxState.waitingRecipient));
    expect(find.byKey(_ttl), findsNothing);
    await _end(tester);
    await _pump(tester, _send(TxState.confirming, expiryHeight: mockTip + 10080));
    expect(find.byKey(_ttl), findsNothing);
    await _end(tester);
  });
}
