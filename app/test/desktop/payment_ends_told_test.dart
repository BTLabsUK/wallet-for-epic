// SPDX-License-Identifier: Apache-2.0
// How a payment ended is told once its page is gone: every end of one lock, also when the lock
// itself fails, and only the payment's own wallet gets a button to it.
import 'dart:async';

import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/app/payment_outcome.dart';
import 'package:epic_wallet/src/desktop/app/shell.dart' show deskLockingProvider, lockWallet;
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/ui/notices.dart' show NoticeLevel;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;

/// Its lock runs until the test ends it, with an error or not.
class _Wallet extends MockDeskWallet {
  _Wallet() : super(delay: Duration.zero);
  Completer<void>? closing;

  /// Another wallet is the open one.
  bool other = false;

  @override
  Future<WalletAccount> account() async =>
      other ? WalletAccount(id: 'another', name: 'Another', network: 'mainnet', folder: '/x', created: DateTime(2026)) : await super.account();

  @override
  Future<void> lock() async {
    await closing?.future;
    await super.lock();
  }
}

void main() {
  late _Wallet wallet;
  late ProviderContainer c;

  Future<void> settle(WidgetTester t) async {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> open(WidgetTester t) async {
    t.view.physicalSize = const Size(1280, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    wallet = _Wallet();
    c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(wallet)], retry: (_, _) => null);
    addTearDown(c.dispose);
    await t.runAsync(() async {
      final n = c.read(deskProvider.notifier);
      await n.refresh();
      await n.saveSettings(c.read(deskProvider).settings.copyWith(tourSeen: true));
    });
    c.read(deskNavProvider.notifier).reset(DeskRoute.contacts);
    await t.pumpWidget(UncontrolledProviderScope(container: c, child: const DeskApp()));
    await settle(t);
  }

  /// Ctrl+L: the wallet closes until the test says so.
  Future<void> locking(WidgetTester t) async {
    wallet.closing = Completer<void>();
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyL);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(t);
    expect(c.read(deskLockingProvider), isTrue);
  }

  DeskPaymentOutcome begin() => c.read(deskPaymentOutcomeProvider.notifier).begin();

  Finder told(String words) => find.descendant(of: find.byType(NoticeCard), matching: find.text(words));

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
    expect(t.takeException(), isNull);
  }

  testWidgets('two payments end during one lock: both are told', (t) async {
    await open(t);
    final outcome = begin();
    await locking(t);
    outcome.failed((l) => 'No answer from the recipient.', inActivity: false);
    outcome.sent();
    wallet.closing!.complete();
    await settle(t);
    expect(c.read(deskNavProvider).route, DeskRoute.unlock);
    expect(told('No answer from the recipient.'), findsOneWidget);
    expect(told(_l.deskPaySentTitle), findsOneWidget);
    await end(t);
  });

  testWidgets('two payments sent during one lock: each is told', (t) async {
    await open(t);
    final outcome = begin();
    await locking(t);
    outcome.sent();
    outcome.sent();
    wallet.closing!.complete();
    await settle(t);
    expect(find.text(_l.deskPaySentTitle), findsNWidgets(2));
    await end(t);
  });

  testWidgets('the lock fails: the end that waited for it is told at once', (t) async {
    await open(t);
    final outcome = begin();
    wallet.closing = Completer<void>();
    final lock = expectLater(lockWallet(t.element(find.byWidgetPredicate((w) => w is ConsumerWidget).first) as WidgetRef), throwsStateError);
    await settle(t);
    outcome.sent();
    wallet.closing!.completeError(StateError('x'));
    await lock;
    await settle(t);
    expect(c.read(deskLockingProvider), isFalse);
    expect(c.read(deskNavProvider).route, DeskRoute.contacts);
    expect(told(_l.deskPaySentTitle), findsOneWidget);
    expect(told(_l.deskFinViewActivity), findsOneWidget);
    await end(t);
  });

  // The end asserts that no error is left uncaught.
  testWidgets('Ctrl+L: a lock that fails is told, and the wallet stays open', (t) async {
    await open(t);
    await locking(t);
    wallet.closing!.completeError(StateError('x'));
    await settle(t);
    expect(c.read(deskLockingProvider), isFalse);
    expect(c.read(deskNavProvider).route, DeskRoute.contacts);
    expect(find.text(_l.deskErrSomethingWrong), findsOneWidget);
    // Not "Lock wallet" alone, which reads as done.
    expect(told('Lock wallet: Not done'), findsOneWidget);
    await end(t);
  });

  testWidgets('the lock button: a lock that fails is told the same way', (t) async {
    await open(t);
    wallet.closing = Completer<void>();
    await t.tap(find.byKey(const ValueKey('bar-lock')));
    await settle(t);
    expect(c.read(deskLockingProvider), isTrue);
    wallet.closing!.completeError(StateError('x'));
    await settle(t);
    expect(c.read(deskLockingProvider), isFalse);
    expect(find.text(_l.deskErrSomethingWrong), findsOneWidget);
    // Not "Lock wallet" alone, which reads as done.
    expect(told('Lock wallet: Not done'), findsOneWidget);
    await end(t);
  });

  testWidgets('a notice still waiting behind a dialog is told after the lock', (t) async {
    await open(t);
    final outcome = begin();
    unawaited(showDialog<void>(context: deskNavigatorKey.currentContext!, builder: (_) => const Text('over')));
    await settle(t);
    outcome.failed((l) => 'No answer from the recipient.', inActivity: false);
    await settle(t);
    expect(told('No answer from the recipient.'), findsNothing);
    deskNavigatorKey.currentState!.pop();
    await locking(t);
    wallet.closing!.complete();
    await settle(t);
    expect(c.read(deskNavProvider).route, DeskRoute.unlock);
    expect(told('No answer from the recipient.'), findsOneWidget);
    await end(t);
  });

  testWidgets('another wallet opens: the notice stays, without the way to a payment that is not in it', (t) async {
    await open(t);
    final outcome = begin();
    outcome.failed((l) => l.deskSendNotConfirmed, inActivity: true);
    await settle(t);
    expect(told(_l.deskSendNotConfirmed), findsOneWidget);
    expect(told(_l.deskFinViewActivity), findsOneWidget);
    wallet.other = true;
    await t.runAsync(() => c.read(deskProvider.notifier).refresh());
    await settle(t);
    expect(c.read(deskProvider).account!.id, 'another');
    expect(told(_l.deskSendNotConfirmed), findsOneWidget);
    expect(told(_l.deskFinViewActivity), findsNothing);
    await end(t);
  });

  testWidgets('a payment the node did not take is a warning', (t) async {
    await open(t);
    begin().sent(
      tx: Tx(
        id: 7,
        slateId: 'f0e1d2c3-b4a5-4697-8879-9f3a7c21a0b1',
        direction: TxDirection.sent,
        state: TxState.posted,
        method: TxMethod.epicbox,
        amount: 100000000,
        fee: 600000,
        created: DateTime(2026, 11, 20),
        counterparty: 'esAlice@epicbox.example',
        notPosted: true,
      ),
    );
    await settle(t);
    expect(c.read(noticeProvider).all.single.level, NoticeLevel.warning);
    expect(told(_l.deskSlotNotPosted), findsOneWidget);
    await end(t);
  });

  testWidgets('a payment no server took, not listed yet, is a warning, never Payment sent', (t) async {
    await open(t);
    begin().sent(txId: 7, delivered: false);
    await settle(t);
    expect(c.read(noticeProvider).all.single.level, NoticeLevel.warning);
    expect(told(_l.deskTxSendUnconfirmed), findsOneWidget);
    expect(told(_l.deskPaySentTitle), findsNothing);
    await end(t);
  });
}
