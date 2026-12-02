// SPDX-License-Identifier: Apache-2.0
// The desktop payment detail has View in explorer under its status once the payment is in a
// block, confirming or confirmed: it opens the kernel's page, or the block's without a kernel.
// Before a block there is no link.
import 'package:epic_wallet/src/desktop/data/clock.dart';
import 'package:epic_wallet/src/desktop/data/files.dart' show deskOpenUrlProvider;
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/models.dart';
import 'package:epic_wallet/src/desktop/data/state.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_detail.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/mock_fixtures.dart' show mockTip;
import 'package:epic_wallet/src/models.dart' show Chain;
import 'package:epic_wallet/src/settings_file/settings_providers.dart' show hostSettingsProvider;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;
const _open = ValueKey('tx-explorer-open');
const _copy = ValueKey('tx-explorer-link');
const _kernel = '093af0208b979776f9c7d66c6489821615b88fdd088dcbb40421b1141b32e96a12';

Tx _send(TxState state, {String? kernel = _kernel}) => Tx(
  id: 78,
  slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b2',
  direction: TxDirection.sent,
  state: state,
  method: TxMethod.epicbox,
  amount: 10000000,
  fee: 800000,
  created: DateTime(2026, 11, 20),
  counterparty: 'esAlice@epicbox.example',
  confirmations: switch (state) {
    TxState.confirming => 1,
    TxState.confirmed => 10,
    _ => 0,
  },
  height: state == TxState.confirming || state == TxState.confirmed ? mockTip - 1 : null,
  kernel: state == TxState.waitingRecipient ? null : kernel,
);

Future<List<String>> _pump(WidgetTester tester, Tx tx) async {
  tester.view.physicalSize = const Size(900, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final opened = <String>[];
  final container = ProviderContainer(
    overrides: [
      deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero)),
      deskClockProvider.overrideWithValue(() => DateTime(2026, 11, 20, 12)),
      deskOpenUrlProvider.overrideWithValue((url) async {
        opened.add(url);
        return true;
      }),
    ],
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
  return opened;
}

/// Unmounts the widget and lets Riverpod's auto-dispose timer run before the test ends.
Future<void> _end(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 1));
}

String _page(WidgetTester tester, {String? kernel, int? height}) {
  final container = ProviderScope.containerOf(tester.element(find.byType(TxDetail)));
  return container.read(hostSettingsProvider).explorerPage(Chain.mainnet, kernel: kernel, height: height)!;
}

void main() {
  testWidgets('in a block with 1 of its confirmations: View in explorer opens the kernel', (tester) async {
    final opened = await _pump(tester, _send(TxState.confirming));
    expect(find.byKey(_open), findsOneWidget);
    expect(find.text(_l.txDetailsExplorerOpen), findsOneWidget);
    // The copy row stays.
    expect(find.byKey(_copy), findsOneWidget);
    await tester.tap(find.byKey(_open));
    await tester.pump();
    expect(opened, [_page(tester, kernel: _kernel, height: mockTip - 1)]);
    expect(opened.single, endsWith(_kernel));
    await _end(tester);
  });

  testWidgets('confirmed without a kernel: the block', (tester) async {
    final opened = await _pump(tester, _send(TxState.confirmed, kernel: null));
    await tester.tap(find.byKey(_open));
    await tester.pump();
    expect(opened, [_page(tester, height: mockTip - 1)]);
    await _end(tester);
  });

  testWidgets('before a block: no link', (tester) async {
    await _pump(tester, _send(TxState.waitingRecipient));
    expect(find.byKey(_open), findsNothing);
    expect(find.byKey(_copy), findsNothing);
    await _end(tester);
  });
}
