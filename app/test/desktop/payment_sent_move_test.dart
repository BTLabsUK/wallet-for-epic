// SPDX-License-Identifier: Apache-2.0
// The Payment sent modal leaves by itself once the payment is posted to the network: after
// sentMoveDwell it fades and Activity opens on the payment. Not before (waiting for the
// recipient), not for a payment that ended or was not posted, and not while the user has a hand
// on the modal: a key or a press keeps it, the pointer moving over it makes it wait.
// The Finalize page (a file or QR payment posts there) moves on the same way.
import 'dart:ui' show PointerDeviceKind;

import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/finalize_screen.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/payment_sent.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart' show TxDelivery;
import 'package:epic_wallet/src/ui/sent_move.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _id = 900;

Tx _tx(TxState state, {bool notPosted = false, bool posting = false, TxDelivery? delivery}) => Tx(
  id: _id,
  slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b1',
  direction: TxDirection.sent,
  state: state,
  method: TxMethod.epicbox,
  amount: 100000000,
  fee: 600000,
  created: DateTime(2026, 11, 20),
  counterparty: 'esAlice@epicbox.example',
  notPosted: notPosted,
  posting: posting,
  canSendAgain: delivery != null,
  openDelivery: delivery,
);

/// Lists the sent payment as [row] says.
class _Wallet extends MockDeskWallet {
  _Wallet(this.row) : super(delay: Duration.zero);

  Tx row;

  @override
  Future<List<Tx>> transactions() async => [row, ...await super.transactions()];
}

late ProviderContainer _container;
late _Wallet _wallet;

final _modal = find.byKey(const ValueKey('payment-sent'));

/// The page with the modal open over it, the payment listed as [row].
Future<void> _open(WidgetTester tester, Tx row) async {
  tester.view.physicalSize = const Size(1280, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _wallet = _Wallet(row);
  final container = _container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(_wallet)]);
  addTearDown(container.dispose);
  await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildDeskTheme(Brightness.dark),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showPaymentSent(context, txId: _id, amount: row.amount, method: 'Epicbox', sent: row, address: row.counterparty),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  // Open and faded in; the spinner never settles.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
  expect(_modal, findsOneWidget);
}

/// The wallet lists the payment as [row] from now on.
Future<void> _become(WidgetTester tester, Tx row) async {
  _wallet.row = row;
  await tester.runAsync(() => _container.read(deskProvider.notifier).refresh());
  await tester.pump();
}

/// Past the dwell and the fade.
Future<void> _wait(WidgetTester tester) async {
  await tester.pump(sentMoveDwell + const Duration(milliseconds: 50));
  await tester.pump();
  await tester.pump(Dur.slow);
  await tester.pump(const Duration(milliseconds: 50));
}

void _expectMoved() {
  expect(_modal, findsNothing);
  final at = _container.read(deskNavProvider);
  expect(at.route, DeskRoute.activity);
  expect(at.arg, _id);
}

void _expectStayed() {
  expect(_modal, findsOneWidget);
  expect(_container.read(deskNavProvider).route, isNot(DeskRoute.activity));
}

void main() {
  testWidgets('posted: the modal leaves after the dwell and Activity opens on the payment, not before', (tester) async {
    await _open(tester, _tx(TxState.waitingRecipient));
    // Waiting for the recipient: it stays, however long.
    await _wait(tester);
    await _wait(tester);
    _expectStayed();

    await _become(tester, _tx(TxState.posted));
    // Posted: still there just short of the dwell.
    await tester.pump(sentMoveDwell - const Duration(milliseconds: 100));
    _expectStayed();
    // The dwell is over: Activity is open on the payment under the modal, which fades.
    await tester.pump(const Duration(milliseconds: 150));
    expect(_container.read(deskNavProvider).route, DeskRoute.activity);
    await tester.pump();
    await tester.pump(Dur.slow - const Duration(milliseconds: 50));
    expect(_modal, findsOneWidget, reason: 'it fades over Dur.slow');
    await tester.pump(const Duration(milliseconds: 100));
    _expectMoved();
  });

  for (final key in ['payment-sent-done', 'payment-sent-activity']) {
    testWidgets('$key pressed again while the modal closes leaves the page under it', (tester) async {
      await _open(tester, _tx(TxState.waitingRecipient));
      final button = tester.widget<EButton>(find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(EButton), matchRoot: true));
      button.onPressed!();
      await tester.pump();
      button.onPressed!();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(_modal, findsNothing);
      expect(find.text('open'), findsOneWidget);
    });
  }

  testWidgets('a payment posted when the modal opens (HTTP) is read first, then leaves', (tester) async {
    await _open(tester, _tx(TxState.posted));
    await tester.pump(sentMoveDwell - const Duration(milliseconds: 400));
    _expectStayed();
    await _wait(tester);
    _expectMoved();
  });

  testWidgets('confirming counts as posted', (tester) async {
    await _open(tester, _tx(TxState.waitingRecipient));
    await _become(tester, _tx(TxState.confirming));
    await _wait(tester);
    _expectMoved();
  });

  for (final (what, row) in [
    ('cancelled', _tx(TxState.cancelled)),
    ('finished but not posted', _tx(TxState.posted, notPosted: true)),
    ('still posting', _tx(TxState.posted, posting: true)),
  ]) {
    testWidgets('a payment $what keeps the modal', (tester) async {
      await _open(tester, _tx(TxState.waitingRecipient));
      await _become(tester, row);
      await _wait(tester);
      _expectStayed();
    });
  }

  // The row reads Not on the network: the modal says the same, never Payment sent.
  testWidgets('a post the node refused turns the modal to Payment not posted', (tester) async {
    final l = englishStrings;
    await _open(tester, _tx(TxState.waitingRecipient));
    expect(find.text(l.deskPaySentTitle), findsOneWidget);
    await _become(tester, _tx(TxState.posted, notPosted: true));
    expect(find.text(l.deskSlotNotPosted), findsOneWidget);
    expect(find.text(l.phoneProgNotPosted), findsOneWidget, reason: 'the row has no answer of a node');
    expect(find.text(l.deskPaySentTitle), findsNothing);
    expect(find.text(l.deskPaySentBody), findsNothing);
  });

  testWidgets('a payment no server confirmed, or none delivered, is not Payment sent', (tester) async {
    final l = englishStrings;
    await _open(tester, _tx(TxState.waitingRecipient));
    await _become(tester, _tx(TxState.waitingRecipient, delivery: TxDelivery.uncertain));
    expect(find.text(l.deskTxSendUnconfirmed), findsWidgets);
    expect(find.text(l.txDetailsNotDeliveredBody), findsOneWidget);
    expect(find.text(l.deskPaySentTitle), findsNothing);
    await _become(tester, _tx(TxState.waitingRecipient, delivery: TxDelivery.failed));
    expect(find.text(l.txDetailsNotDeliveredBody), findsOneWidget);
    expect(find.text(l.deskPaySentTitle), findsNothing);
  });

  testWidgets('a key pressed in the modal keeps it for good', (tester) async {
    await _open(tester, _tx(TxState.waitingRecipient));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await _become(tester, _tx(TxState.posted));
    await _wait(tester);
    _expectStayed();
  });

  testWidgets('a press on the modal keeps it for good', (tester) async {
    await _open(tester, _tx(TxState.posted));
    await tester.tapAt(tester.getCenter(find.text(englishStrings.deskPaySentTitle)));
    await tester.pump();
    await _wait(tester);
    _expectStayed();
  });

  testWidgets('the pointer moving over the modal makes it wait; the count starts again when it left', (tester) async {
    await _open(tester, _tx(TxState.posted));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(5, 5));
    addTearDown(mouse.removePointer);
    await tester.pump(const Duration(seconds: 1));
    await mouse.moveTo(tester.getCenter(find.byKey(const ValueKey('payment-sent-done'))));
    await tester.pump();
    await _wait(tester);
    _expectStayed();

    // Off the modal: the whole dwell again.
    await mouse.moveTo(const Offset(5, 5));
    await tester.pump();
    await tester.pump(sentMoveDwell - const Duration(milliseconds: 100));
    _expectStayed();
    await _wait(tester);
    _expectMoved();
  });

  testWidgets('a pointer resting where the modal appeared holds nothing', (tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(640, 500));
    addTearDown(mouse.removePointer);
    await _open(tester, _tx(TxState.posted));
    await _wait(tester);
    _expectMoved();
  });

  testWidgets('with a screen reader the modal stays', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _open(tester, _tx(TxState.posted));
    await _wait(tester);
    _expectStayed();
  });

  testWidgets('with animations off the modal leaves without a fade', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _open(tester, _tx(TxState.posted));
    await tester.pump(sentMoveDwell + const Duration(milliseconds: 50));
    await tester.pump();
    await tester.pump();
    _expectMoved();
  });

  testWidgets('View in Activity and Done still work while it counts', (tester) async {
    await _open(tester, _tx(TxState.posted));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('payment-sent-done')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_modal, findsNothing);
    // Closed by hand: nothing moves afterwards.
    await _wait(tester);
    expect(_container.read(deskNavProvider).route, isNot(DeskRoute.activity));
  });

  group('Finalize page', () {
    // The mock finalizes any answer as its payment 38.
    Future<void> finalize(WidgetTester tester, FinalizeArgs args) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = _container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero))]);
      addTearDown(container.dispose);
      container.read(deskNavProvider.notifier).go(DeskRoute.finalize, args);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: Scaffold(body: FinalizeScreen(arg: args))),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(find.text(englishStrings.deskFinViewActivity), findsOneWidget);
    }

    const answer = FinalizeArgs(text: '{"ver":"4:3","sta":"S2"}');

    testWidgets('a finalize that posted moves on to the payment after the dwell, not before', (tester) async {
      await finalize(tester, answer);
      await tester.pump(sentMoveDwell - const Duration(milliseconds: 200));
      expect(_container.read(deskNavProvider).route, DeskRoute.finalize);
      await tester.pump(const Duration(milliseconds: 300));
      final at = _container.read(deskNavProvider);
      expect(at.route, DeskRoute.activity);
      expect(at.arg, 38);
    });

    testWidgets('a result the page was opened on stays', (tester) async {
      await finalize(tester, const FinalizeArgs(done: true));
      await _wait(tester);
      expect(_container.read(deskNavProvider).route, DeskRoute.finalize);
    });

    testWidgets('Finalize another keeps the page', (tester) async {
      await finalize(tester, answer);
      await tester.tap(find.text(englishStrings.deskFinAnother));
      await tester.pump();
      await _wait(tester);
      expect(_container.read(deskNavProvider).route, DeskRoute.finalize);
    });
  });
}
