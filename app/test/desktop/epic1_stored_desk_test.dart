// SPDX-License-Identifier: Apache-2.0
// Paying an epic1 link on the desktop once and no second time: a payment that fails but stays stored
// says where it waits and offers no other; while one runs its review stays, and the same link opened
// again does not pay it.
import 'dart:async' show Completer, unawaited;

import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/app/shell.dart' show lockWallet;
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/epic1.dart' show Epic1Payment, Epic1Wallet, FakeEpic1;
import 'package:epic_wallet/src/models.dart' show SendOptions, WalletError, WalletErrorKind;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;
const _link = 'epic:epic1qtestlink0000000000000000000000000000?amount=150000000';

late ProviderContainer _container;
late _Wallet _wallet;

class _Wallet extends MockDeskWallet {
  _Wallet() : super(delay: Duration.zero);

  /// Stands in for [epic1Fake] once a test sets it.
  _SlowEpic1? slow;

  @override
  Epic1Wallet? get epic1 => slow ?? super.epic1;

  /// The lock waits for the payments, as in the real wallet.
  bool lockFails = false;

  @override
  Future<void> lock() async {
    for (final hold in slow?.holds ?? const <Completer<void>>[]) {
      await hold.future.catchError((Object _) {});
    }
    if (lockFails) {
      // The payment's page hears of its end first, as while the real wallet closes.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      throw const WalletError(kind: WalletErrorKind.io, message: 'not closed');
    }
    await super.lock();
  }
}

/// Holds each link payment until its test lets it end.
class _SlowEpic1 extends FakeEpic1 {
  final holds = <Completer<void>>[];

  @override
  Future<Epic1Payment> payLink({required String link, BigInt? amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    final hold = Completer<void>();
    holds.add(hold);
    await hold.future;
    return super.payLink(link: link, amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options);
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> _tap(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await _settle(tester);
}

/// Send with [_link] pasted, read and reviewed, the password typed: the next press pays.
Future<void> _review(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1280, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _wallet = _Wallet();
  _container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(_wallet)], retry: (_, _) => null);
  addTearDown(_container.dispose);
  await tester.runAsync(() async {
    final n = _container.read(deskProvider.notifier);
    await n.refresh();
    await n.saveSettings(_container.read(deskProvider).settings.copyWith(tourSeen: true));
  });
  _container.read(deskNavProvider.notifier).reset(DeskRoute.send);
  await tester.pumpWidget(UncontrolledProviderScope(container: _container, child: const DeskApp()));
  await _settle(tester);
  await _reviewLink(tester);
}

/// [_link] pasted into the open Send, read and reviewed, the password typed.
Future<void> _reviewLink(WidgetTester tester) async {
  await tester.enterText(find.byType(EditableText).first, _link);
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
  await _settle(tester);
  await _openReview(tester);
}

Future<void> _openReview(WidgetTester tester) async {
  await _tap(tester, 'e1-review');
  await tester.enterText(find.descendant(of: find.byKey(const ValueKey('e1-password')), matching: find.byType(EditableText)), 'secret-pass');
  await tester.pump();
}

Future<void> _end(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 10));
}

void main() {
  testWidgets('a failed payment that is still stored says it waits in Activity, and the filled form is gone', (tester) async {
    await _review(tester);
    // LEPIC could not cancel the payment it made: the error names it.
    _wallet.epic1Fake.failNext = const WalletError(kind: WalletErrorKind.io, message: 'disk full', txId: 7);
    await _tap(tester, 'e1-send');
    expect(_wallet.epic1Fake.calls.where((c) => c == 'payLink'), hasLength(1));
    expect(find.textContaining('The payment waits in Activity'), findsOneWidget);
    // Send is back at its empty start.
    expect(find.byKey(const ValueKey('e1-review')), findsNothing);
    expect(find.byKey(const ValueKey('e1-send')), findsNothing);
    await _end(tester);
  });

  /// [_link] reviewed and Send pressed; the payment is under way.
  Future<_SlowEpic1> paying(WidgetTester tester) async {
    await _review(tester);
    final slow = _wallet.slow = _SlowEpic1();
    await _tap(tester, 'e1-send');
    expect(slow.holds, hasLength(1));
    return slow;
  }

  /// The payment under way ends.
  Future<void> paid(WidgetTester tester, _SlowEpic1 slow) async {
    slow.holds.last.complete();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await _settle(tester);
  }

  testWidgets('the review stays, busy, until its payment ended: Esc and a click beside it leave it', (tester) async {
    final slow = await paying(tester);
    final panel = find.byKey(const ValueKey('e1-review-panel'));
    expect(panel, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _settle(tester);
    await tester.tapAt(const Offset(5, 5));
    await _settle(tester);
    expect(panel, findsOneWidget);
    expect(tester.widget<EButton>(find.byKey(const ValueKey('e1-send'))).busy, isTrue);

    await paid(tester, slow);
    expect(panel, findsNothing);
    expect(find.byKey(const ValueKey('payment-sent')), findsOneWidget);
    expect(slow.paid, hasLength(1));
    await _end(tester);
  });

  testWidgets('the same link opened again while it is paid pays no second time; once paid it can be', (tester) async {
    final slow = await paying(tester);
    // The page is left and Send opened with the link again, as an opened link does.
    _container.read(deskNavProvider.notifier).go(DeskRoute.activity);
    await _settle(tester);
    _container.read(deskNavProvider.notifier).go(DeskRoute.send);
    await _settle(tester);
    await _reviewLink(tester);
    await _tap(tester, 'e1-send');
    expect(slow.holds, hasLength(1));

    await paid(tester, slow);
    expect(slow.paid, hasLength(1));
    await _openReview(tester);
    await _tap(tester, 'e1-send');
    expect(slow.holds, hasLength(2));
    await paid(tester, slow);
    expect(slow.paid, hasLength(2));
    await _end(tester);
  });

  /// The payment under way ends with [error].
  Future<void> fails(WidgetTester tester, _SlowEpic1 slow, Object error) async {
    slow.holds.last.completeError(error);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await _settle(tester);
  }

  Finder told(String text) => find.descendant(of: find.byType(NoticeCard), matching: find.textContaining(text));

  Future<void> leave(WidgetTester tester) async {
    _container.read(deskNavProvider.notifier).go(DeskRoute.activity);
    await _settle(tester);
  }

  testWidgets('the page went while the link was paid: Payment sent is told and opens that payment', (tester) async {
    final slow = await paying(tester);
    slow.onPaid = (_, _) => 4711;
    await leave(tester);
    await paid(tester, slow);
    expect(told(_l.deskPaySentTitle), findsOneWidget);
    expect(_container.read(deskNavProvider).route, DeskRoute.activity);
    await tester.tap(find.text(_l.deskFinViewActivity));
    await _settle(tester);
    expect(_container.read(deskNavProvider).arg, 4711);
    await _end(tester);
  });

  testWidgets('the page went while a payment failed: the reason is told', (tester) async {
    final slow = await paying(tester);
    await leave(tester);
    await fails(tester, slow, const WalletError(kind: WalletErrorKind.io, message: 'disk full'));
    expect(told(_l.deskSendFailedTitle), findsOneWidget);
    await _end(tester);
  });

  testWidgets('the page went while a payment failed that is stored: Activity is named', (tester) async {
    final slow = await paying(tester);
    await leave(tester);
    await fails(tester, slow, const WalletError(kind: WalletErrorKind.io, message: 'disk full', txId: 7));
    expect(told('The payment waits in Activity'), findsOneWidget);
    expect(told(_l.deskSendFailedTitle), findsNothing);
    await _end(tester);
  });

  // What the wallet throws for an end it cannot tell: a call cut by its closing.
  final unclear = DeskError.l10n((l) => l.deskErrInterruptedLock, walletError: const WalletError(kind: WalletErrorKind.cancelled, message: 'closed', mayBeStored: true));

  testWidgets('a payment that ended unclear empties the form: Activity is named', (tester) async {
    final slow = await paying(tester);
    await fails(tester, slow, unclear);
    expect(find.text(_l.deskErrInterruptedLock), findsOneWidget);
    expect(find.byKey(const ValueKey('e1-review')), findsNothing);
    await _end(tester);
  });

  testWidgets('the page went while a payment ended unclear: it is not called failed', (tester) async {
    final slow = await paying(tester);
    await leave(tester);
    await fails(tester, slow, unclear);
    expect(told(_l.deskErrInterruptedLock), findsOneWidget);
    expect(told(_l.deskSendFailedTitle), findsNothing);
    await _end(tester);
  });

  testWidgets('a lock while a link is paid that stays stored: Unlock opens and says it, not Send', (tester) async {
    final slow = await paying(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester);
    await fails(tester, slow, const WalletError(kind: WalletErrorKind.io, message: 'disk full', txId: 7));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await _settle(tester);
    expect(_container.read(deskNavProvider).route, DeskRoute.unlock);
    expect(told('The payment waits in Activity'), findsOneWidget);
    await _end(tester);
  });

  /// Locks, which waits for the payment and then fails.
  Future<void> lock(WidgetTester tester) async {
    _wallet.lockFails = true;
    unawaited(lockWallet(tester.element(find.byType(DeskApp)) as WidgetRef).then((_) => fail('locked'), onError: (Object _) {}));
    await _settle(tester);
  }

  /// The lock failed: Send is still open and [words] are told; [filled] or empty.
  Future<void> stillOpen(WidgetTester tester, String words, {required bool filled}) async {
    expect(_container.read(deskNavProvider).route, DeskRoute.send);
    expect(told(words), findsOneWidget);
    expect(find.byKey(const ValueKey('e1-review')), filled ? findsOneWidget : findsNothing);
    await _end(tester);
  }

  testWidgets('a lock that fails after the link is paid leaves Send empty', (tester) async {
    final slow = await paying(tester);
    await lock(tester);
    await paid(tester, slow);
    await stillOpen(tester, _l.deskPaySentTitle, filled: false);
  });

  testWidgets('a lock that fails after a payment that may stand leaves Send empty', (tester) async {
    final slow = await paying(tester);
    await lock(tester);
    await fails(tester, slow, unclear);
    await stillOpen(tester, _l.deskErrInterruptedLock, filled: false);
  });

  testWidgets('a lock that fails after a payment that did not go out leaves the form as it was', (tester) async {
    final slow = await paying(tester);
    await lock(tester);
    await fails(tester, slow, const WalletError(kind: WalletErrorKind.io, message: 'disk full'));
    await stillOpen(tester, _l.deskSendFailedTitle, filled: true);
  });
}
