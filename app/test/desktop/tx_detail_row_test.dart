// SPDX-License-Identifier: Apache-2.0
// An action of a payment's details stays with that payment: another row chosen while it runs is
// never the one recovered or cancelled, and how it ended is still told.
import 'dart:async';

import 'package:epic_wallet/src/cancel_final.dart' show CancelResult;
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_detail.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show AppLocalizations, appLocalizationsDelegates, englishStrings;
import 'package:epic_wallet/src/wallet_service.dart' as core;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;

class _Desk extends MockDeskWallet {
  _Desk() : super(delay: Duration.zero);

  final fee = Completer<int?>();
  final cancel = Completer<void>();
  final List<int> recovered = [];
  final List<int> cancelled = [];
  Object? refuse;

  @override
  Future<int?> recoveryFee(int id) => fee.future;

  @override
  Future<core.RecoverOutcome> recoverTx(int id) async {
    recovered.add(id);
    return core.RecoverOutcome.recovering;
  }

  @override
  Future<CancelResult> cancelTx(int id) async {
    cancelled.add(id);
    await cancel.future;
    if (refuse case final error?) throw error;
    return CancelResult.cancelled;
  }
}

Tx _tx(int id, {bool recoverable = false}) => Tx(
  id: id,
  slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b$id',
  direction: TxDirection.sent,
  state: TxState.waitingRecipient,
  method: TxMethod.epicbox,
  amount: 250000000,
  fee: 7000000,
  created: DateTime(2026, 10, 20),
  counterparty: 'esAlice@epicbox.example',
  cancellable: !recoverable,
  recoverable: recoverable,
);

/// The details of [first], with the setter of the payment shown.
Future<void Function(Tx tx)> _pump(WidgetTester tester, Tx first, _Desk desk) async {
  tester.view.physicalSize = const Size(900, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(desk)]);
  addTearDown(container.dispose);
  await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
  final shown = ValueNotifier(first);
  addTearDown(shown.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildDeskTheme(Brightness.dark),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ValueListenableBuilder(
              valueListenable: shown,
              builder: (context, tx, _) => TxDetail(tx: tx),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
  return (tx) => shown.value = tx;
}

Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('Recover never goes on for another payment', (tester) async {
    final desk = _Desk();
    final show = await _pump(tester, _tx(1, recoverable: true), desk);
    await tester.tap(find.byKey(deskTxRecoverKey));
    await _frames(tester);
    show(_tx(2, recoverable: true));
    await _frames(tester);
    desk.fee.complete(400000);
    await _frames(tester);
    final confirm = find.byKey(deskTxRecoverConfirmKey);
    if (confirm.evaluate().isNotEmpty) {
      await tester.tap(confirm);
      await _frames(tester);
    }
    expect(desk.recovered, isEmpty, reason: 'the payment asked about is no longer shown');
    expect(confirm, findsNothing);
  });

  for (final refused in [false, true]) {
    testWidgets('a cancel ${refused ? 'refused' : 'done'} after another payment is shown is told', (tester) async {
      final desk = _Desk();
      if (refused) desk.refuse = const core.WalletError(kind: core.WalletErrorKind.io, message: 'disk full');
      final show = await _pump(tester, _tx(1), desk);
      await tester.tap(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction));
      await _frames(tester);
      await tester.tap(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction).last);
      await _frames(tester);
      expect(desk.cancelled, [1]);
      show(_tx(2));
      await _frames(tester);
      expect(tester.widget<EButton>(find.widgetWithText(EButton, _l.deskTxCancelOutgoingAction)).onPressed, isNotNull, reason: 'the other payment is not busy');
      desk.cancel.complete();
      await _frames(tester);
      expect(find.text(refused ? _l.deskTxNotCancelled : _l.deskTxCancelled), findsOneWidget);
      expect(desk.cancelled, [1]);
      await tester.pump(const Duration(seconds: 20));
    });
  }
}
