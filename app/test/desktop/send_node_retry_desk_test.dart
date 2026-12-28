// SPDX-License-Identifier: Apache-2.0
// A fee the node did not answer is asked again by itself on the desktop, in Send and on an
// epic1 link's page and in Home's field: when the node answers again, and when node failover moved
// the wallet to another one. Only the estimate repeats, never a payment. A fee shows only with the
// amount it was asked for.
// One approval pays once, and pays and shows what was approved.
import 'dart:async';

import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/app/desk_failover.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/send_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/epic1.dart' show Epic1LinkInfo, Epic1Payment, FakeEpic1;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart' show WalletError, WalletErrorKind;
import 'package:epic_wallet/src/settings_file/host_settings.dart' show hostSettings;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'review_password.dart';

final _l = englishStrings;

const _a = 'https://a.example.invalid';
const _b = 'https://b.example.invalid';
const _height = 2914414;
const _anna = 'esYb3kq9TzWmR8uPfVc2LdN6hJx4gA7sKeQ1oBnC5vD9rHtF3w@epicbox.epiccash.com';
const _link = 'epic:epic1qtestlink0000000000000000000000000000?amount=150000000';

DeskError _silent() => DeskError.l10n(
  (l) => l.deskErrNodeNoAnswer,
  nodeUnreachable: true,
  walletError: const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'down'),
);

/// A second link, read slowly.
const slowLink = 'epic:epic1qslow0000000000?amount=7&message=other';

/// epic1 payments that wait for [gate], when set.
class _Epic1 extends FakeEpic1 {
  Completer<void>? gate;

  /// [readLink] of [slowLink] waits for this, then fails with [slowError] when set.
  final slow = Completer<void>();
  Object? slowError;

  @override
  Future<Epic1LinkInfo> readLink(String link) async {
    if (link == slowLink) {
      await slow.future;
      if (slowError case final e?) throw e;
    }
    return super.readLink(link);
  }

  @override
  Future<Epic1Payment> payLink({required String link, BigInt? amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    await gate?.future;
    return super.payLink(link: link, amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options);
  }
}

/// A wallet on [_a] that gets no answer from the nodes in [dead].
class _Wallet extends MockDeskWallet {
  _Wallet() : super(delay: Duration.zero);

  final dead = <String>{};
  String inUse = _a;
  int asks = 0;
  final sent = <SendRequest>[];

  late final _epic1 = _Epic1()..onPaid = super.epic1Fake.onPaid;

  @override
  _Epic1 get epic1Fake => _epic1;

  /// What Send's estimate says the fee is, when set.
  int? fee;

  /// Left the balance since the start.
  int spent = 0;

  @override
  Future<Balance> balance() async {
    final b = await super.balance();
    return Balance(
      spendable: b.spendable - spent,
      awaitingConfirmation: b.awaitingConfirmation,
      locked: b.locked,
      awaitingFinalization: b.awaitingFinalization,
      immature: b.immature,
      minConfirmations: b.minConfirmations,
    );
  }

  /// The status and the sync answer, whatever the estimates do.
  bool tipAnswers = false;

  /// Estimates, syncs and payments wait for these when set. Until a sync ends, the status does
  /// not know that the node is silent.
  Completer<void>? gate;
  Completer<void>? syncing;
  Completer<void>? paying;

  bool get _down => dead.contains(inUse);

  Future<void> _ask() async {
    asks++;
    final down = _down;
    await gate?.future;
    if (down) throw _silent();
  }

  @override
  Future<ServiceStatus> status() async => ServiceStatus(
    node: NodeServer(url: inUse, label: inUse),
    nodeHealth: _down && !tipAnswers && (syncing?.isCompleted ?? true) ? ServiceHealth.down : ServiceHealth.ok,
    nodeHeight: _height,
    epicbox: const EpicboxServer(domain: 'epicbox.epiccash.com'),
    epicboxHealth: ServiceHealth.ok,
    httpListener: ServiceHealth.off,
    tor: ServiceHealth.ok,
    torCanSend: true,
  );

  @override
  Future<List<NodeServer>> nodes() async => const [NodeServer(url: _a, label: 'a'), NodeServer(url: _b, label: 'b', health: ServiceHealth.ok)];

  @override
  Future<NodeServer> checkNode(String url) async => NodeServer(url: url, label: url, height: _height, health: dead.contains(url) ? ServiceHealth.down : ServiceHealth.ok);

  @override
  Future<void> useNodeForSession(String url) async {
    await super.useNodeForSession(url);
    inUse = url;
  }

  @override
  Future<void> syncNow() async {
    await syncing?.future;
    if (_down && !tipAnswers) throw _silent();
  }

  @override
  Future<SendEstimate> estimateSend(int amount, {SendOptions? options}) async {
    await _ask();
    final e = await super.estimateSend(amount, options: options);
    final f = fee;
    return f == null ? e : SendEstimate(amount: amount, fee: f, inputCount: e.inputCount, change: e.change, locked: e.locked, changeOutputs: e.changeOutputs);
  }

  @override
  Future<SendEstimate> estimateMax() async {
    await _ask();
    return super.estimateMax();
  }

  @override
  Future<int> estimateFee(int amount) async {
    await _ask();
    return super.estimateFee(amount);
  }

  @override
  Future<SendResult> send(SendRequest r) async {
    sent.add(r);
    await paying?.future;
    return super.send(r);
  }
}

void main() {
  late _Wallet wallet;
  late ProviderContainer container;

  setUp(() {
    final before = hostSettings;
    addTearDown(() => hostSettings = before);
    hostSettings = hostSettings.withValues({
      'node.servers': const [_a, _b],
    });
    wallet = _Wallet();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [deskApiProvider.overrideWithValue(wallet), nodeBlipWindowProvider.overrideWithValue(Duration.zero)],
    );
    addTearDown(container.dispose);
  });

  Future<void> frames(WidgetTester tester, [int seconds = 1]) async {
    for (var i = 0; i < seconds * 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void view(WidgetTester tester) {
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// Send with [amount] typed, its node [_a] silent from the start of the estimate. The wallet
  /// moves to another node only where [failover] runs.
  Future<void> openSend(WidgetTester tester, {String? amount = '25', bool failover = false}) async {
    view(tester);
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    if (failover) {
      container.listen(deskFailoverWatchProvider, (_, _) {}, fireImmediately: true);
      container.listen(deskFailoverProvider, (_, _) {}, fireImmediately: true);
      container.listen(deskNodeHealthProvider, (_, _) {}, fireImmediately: true);
    } else {
      wallet.dead.add(_b);
    }
    wallet.dead.add(_a);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: Scaffold(body: SendScreen(arg: SendArgs(recipient: _anna, amount: amount)))),
      ),
    );
    await frames(tester, 2);
  }

  /// The epic1 page with [_link] read, its node silent from the start of the estimate.
  Future<void> openLink(WidgetTester tester, {bool failover = false, String? before, String link = _link}) async {
    view(tester);
    await tester.runAsync(() async {
      final n = container.read(deskProvider.notifier);
      await n.refresh();
      await n.saveSettings(container.read(deskProvider).settings.copyWith(tourSeen: true));
    });
    container.read(deskNavProvider.notifier).reset(DeskRoute.send);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const DeskApp()));
    await frames(tester);
    if (!failover) wallet.dead.add(_b);
    wallet.dead.add(_a);
    if (before != null) {
      await tester.enterText(find.byType(EditableText).first, before);
      await tester.pump();
    }
    await tester.enterText(find.byType(EditableText).first, link);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await frames(tester, 2);
  }

  /// The status poll.
  Future<void> poll(WidgetTester tester) async {
    unawaited(container.read(deskProvider.notifier).refresh());
    await frames(tester);
  }

  Future<void> nodeBack(WidgetTester tester) async {
    wallet.dead.clear();
    await poll(tester);
  }

  SendSummaryPanel summary(WidgetTester tester) => tester.widget<SendSummaryPanel>(find.byType(SendSummaryPanel));
  Finder button(String label) => find.byWidgetPredicate((w) => w is EButton && w.label == label);
  Finder amount() => find.byWidgetPredicate((w) => w is EditableText && w.controller.text == '25');
  final nodeError = find.text(_l.deskErrNodeNoAnswer);
  final allError = find.text(_l.deskSendAllFailed);
  final reviewTitle = find.text(_l.deskSendReviewTitle);

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await frames(tester);
  }

  group('Send', () {
    testWidgets('the node answers again: the fee comes by itself and the review opens', (tester) async {
      await openSend(tester);
      expect(summary(tester).fee, isNull);
      final asks = wallet.asks;
      await poll(tester);
      expect(wallet.asks, asks, reason: 'a silent node is not asked again');
      await nodeBack(tester);
      expect(summary(tester).fee, isNotNull);
      expect(amount(), findsOneWidget);
      await tap(tester, button(_l.deskSendReview));
      expect(reviewTitle, findsOneWidget);
      expect(wallet.sent, isEmpty);
    });

    testWidgets('failover moves to another node: the fee comes by itself', (tester) async {
      await openSend(tester, failover: true);
      await frames(tester, 3);
      expect(wallet.inUse, _b);
      expect(summary(tester).fee, isNotNull);
      expect(amount(), findsOneWidget);
    });

    testWidgets('a review the node did not answer: its error goes once the node is back', (tester) async {
      final sync = wallet.syncing = Completer<void>();
      await openSend(tester);
      await tap(tester, button(_l.deskSendReview));
      expect(nodeError, findsOneWidget);
      expect(reviewTitle, findsNothing);
      sync.complete();
      await frames(tester);
      await nodeBack(tester);
      expect(nodeError, findsNothing);
      expect(summary(tester).fee, isNotNull);
      expect(reviewTitle, findsNothing, reason: 'the review opens on a press only');
    });

    testWidgets('no old node error while the payment goes out', (tester) async {
      wallet.syncing = Completer<void>();
      await openSend(tester);
      await tap(tester, button(_l.deskSendReview));
      expect(nodeError, findsOneWidget);
      // The node is back before any status says so.
      wallet.dead.clear();
      wallet.paying = Completer<void>();
      await tap(tester, button(_l.deskSendReview));
      expect(reviewTitle, findsOneWidget);
      await enterReviewPassword(tester);
      await tester.tap(find.byWidgetPredicate((w) => w is EButton && w.label.startsWith('Send 25')));
      await frames(tester);
      expect(wallet.sent, hasLength(1));
      expect(nodeError, findsNothing);
      wallet.paying!.complete();
      await pumpSent(tester);
      expect(wallet.sent, hasLength(1));
    });

    testWidgets('a node that answers its status but no estimate is not asked on every status', (tester) async {
      wallet.tipAnswers = true;
      await openSend(tester);
      final asks = wallet.asks;
      await poll(tester);
      await poll(tester);
      expect(wallet.asks, asks);
    });

    testWidgets('Max is asked again too', (tester) async {
      await openSend(tester, amount: null);
      await tap(tester, button(_l.deskSendAllButton));
      expect(allError, findsOneWidget);
      await nodeBack(tester);
      expect(allError, findsNothing);
      expect(summary(tester).fee, isNotNull);
      expect(summary(tester).amount, greaterThan(0));
    });

    testWidgets('an amount typed while Max is asked again stays', (tester) async {
      await openSend(tester);
      await tap(tester, button(_l.deskSendAllButton));
      expect(allError, findsOneWidget);
      final gate = wallet.gate = Completer<void>();
      await nodeBack(tester);
      await tester.enterText(amount(), '2');
      await frames(tester);
      gate.complete();
      await frames(tester);
      expect(summary(tester).amount, 200000000);
      expect(summary(tester).fee, isNotNull);
      expect(allError, findsNothing);
    });

    testWidgets('a new amount: the old fee is not shown while the new one is asked', (tester) async {
      await openSend(tester);
      await nodeBack(tester);
      expect(summary(tester).fee, isNotNull);
      final gate = wallet.gate = Completer<void>();
      await tester.enterText(amount(), '2');
      await frames(tester);
      expect(summary(tester).amount, 200000000);
      expect(summary(tester).fee, isNull);
      gate.complete();
      await frames(tester);
      expect(summary(tester).fee, isNotNull);
    });
  });

  group('an epic1 link', () {
    final review = find.byKey(const ValueKey('e1-review'));

    Future<void> opensWithFee(WidgetTester tester) async {
      expect(summary(tester).fee, isNotNull);
      await tap(tester, review);
      expect(find.descendant(of: find.byKey(const ValueKey('e1-review-panel')), matching: find.text(_l.deskSendNetworkFee)), findsOneWidget);
      expect(wallet.epic1Fake.paid, isEmpty);
    }

    testWidgets('the node answers again: the fee comes by itself', (tester) async {
      await openLink(tester);
      expect(summary(tester).amount, 150000000);
      expect(summary(tester).fee, isNull);
      final asks = wallet.asks;
      await poll(tester);
      expect(wallet.asks, asks, reason: 'a silent node is not asked again');
      await nodeBack(tester);
      await opensWithFee(tester);
    });

    testWidgets('failover moves to another node: the fee comes by itself', (tester) async {
      await openLink(tester, failover: true);
      await frames(tester, 3);
      expect(wallet.inUse, _b);
      await opensWithFee(tester);
    });

    testWidgets('a new amount: Review shows no fee of the old one', (tester) async {
      await openLink(tester);
      await nodeBack(tester);
      final old = summary(tester).fee;
      expect(old, isNotNull);
      expect(old, isNot(1200000));
      final gate = wallet.gate = Completer<void>();
      await tester.enterText(find.byKey(const ValueKey('e1-amount')), '600');
      await frames(tester);
      expect(summary(tester).amount, 60000000000);
      expect(summary(tester).fee, isNull);
      await tap(tester, review);
      final panel = find.byKey(const ValueKey('e1-review-panel'));
      expect(panel, findsNothing, reason: 'the review waits for the fee of the new amount');
      gate.complete();
      await frames(tester);
      expect(summary(tester).fee, 1200000);
      expect(panel, findsOneWidget);
      expect(find.descendant(of: panel, matching: find.text(_l.deskSendNetworkFee)), findsOneWidget);
      expect(find.descendant(of: panel, matching: find.text(_l.deskSendTotal)), findsOneWidget);
      // The new amount, its fee and their total.
      final shown = tester.widgetList<EMoney>(find.descendant(of: panel, matching: find.byType(EMoney))).map((m) => m.nano);
      expect(shown, containsAll([60000000000, 1200000, 60001200000]));
      expect(shown, isNot(contains(old)));
      expect(wallet.epic1Fake.paid, isEmpty);
    });

    testWidgets('fields edited while the payment goes out: the second try pays what was reviewed', (tester) async {
      await openLink(tester);
      await nodeBack(tester);
      wallet.epic1Fake
        ..mailboxShipped = ['shipped.example']
        ..mailboxRemoved = ['shipped.example'];
      final gate = wallet.epic1Fake.gate = Completer<void>();
      await tap(tester, review);
      await tester.enterText(find.descendant(of: find.byKey(const ValueKey('e1-password')), matching: find.byType(EditableText)), 'secret-pass');
      await tester.pump();
      await tap(tester, find.byKey(const ValueKey('e1-send')));
      await tester.enterText(find.byKey(const ValueKey('e1-amount')), '9');
      await frames(tester);
      gate.complete();
      await frames(tester);
      expect(wallet.epic1Fake.paid, isEmpty);
      await tester.enterText(find.descendant(of: find.byKey(const ValueKey('e1-no-shared-input')), matching: find.byType(EditableText), matchRoot: true), 'mine.example');
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('e1-no-shared-add-pay')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await frames(tester, 2);
      expect(wallet.epic1Fake.paid.single.amount, BigInt.from(150000000));
      await frames(tester, 10);
    });
  });

  group('One approval, one payment', () {
    final amountField = find.byKey(const ValueKey('e1-amount'));
    final messageField = find.byKey(const ValueKey('e1-link-message'));
    final panel = find.byKey(const ValueKey('e1-review-panel'));
    final send = find.byKey(const ValueKey('e1-send'));
    final password = find.descendant(of: find.byKey(const ValueKey('e1-password')), matching: find.byType(EditableText));

    /// The review's password and Send.
    Future<void> approve(WidgetTester tester) async {
      await tester.enterText(password, 'secret-pass');
      await tester.pump();
      await tap(tester, send);
    }

    Future<void> enter(WidgetTester tester, Finder field) async {
      await tester.showKeyboard(field);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
    }

    /// Adds a mailbox at "No shared mailbox", which pays again.
    Future<void> addMailbox(WidgetTester tester) async {
      await tester.enterText(find.descendant(of: find.byKey(const ValueKey('e1-no-shared-input')), matching: find.byType(EditableText), matchRoot: true), 'mine.example');
      await frames(tester);
      await tester.tap(find.byKey(const ValueKey('e1-no-shared-add-pay')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await frames(tester, 2);
    }

    int payments() => wallet.epic1Fake.calls.where((c) => c == 'payLink').length;

    testWidgets('epic1: Enter while the payment goes out opens no second review', (tester) async {
      await openLink(tester);
      await nodeBack(tester);
      final gate = wallet.epic1Fake.gate = Completer<void>();
      await enter(tester, amountField);
      await frames(tester);
      await approve(tester);
      for (var i = 0; i < 2; i++) {
        await enter(tester, amountField);
        await frames(tester);
        if (panel.evaluate().isNotEmpty) await approve(tester);
      }
      gate.complete();
      await frames(tester, 2);
      expect(payments(), 1);
      expect(wallet.epic1Fake.paid, hasLength(1));
      await frames(tester, 10);
    });

    testWidgets('epic1: Enter twice in one frame opens one review', (tester) async {
      await openLink(tester);
      await nodeBack(tester);
      await tester.showKeyboard(amountField);
      final submit = tester.widget<EditableText>(find.descendant(of: amountField, matching: find.byType(EditableText), matchRoot: true)).onSubmitted!;
      submit('');
      submit('');
      await frames(tester);
      expect(panel, findsOneWidget);
    });

    testWidgets('epic1: Send pressed twice in one frame, no password asked, pays once and stays on the page', (tester) async {
      await openLink(tester);
      await nodeBack(tester);
      await tester.runAsync(() => container.read(deskProvider.notifier).saveSettings(container.read(deskProvider).settings.copyWith(askPayPassword: false)));
      await frames(tester);
      final gate = wallet.epic1Fake.gate = Completer<void>();
      await tap(tester, find.byKey(const ValueKey('e1-review')));
      expect(password, findsNothing);
      final press = tester.widget<EButton>(send).onPressed!;
      press();
      press();
      await frames(tester);
      expect(amountField, findsOneWidget);
      gate.complete();
      await frames(tester, 2);
      expect(payments(), 1);
      await frames(tester, 10);
    });

    testWidgets('epic1: Enter that lands on the old form after the payment opens no review', (tester) async {
      await openLink(tester);
      await nodeBack(tester);
      await enter(tester, amountField);
      await frames(tester);
      final submit = tester.widget<EditableText>(find.descendant(of: amountField, matching: find.byType(EditableText), matchRoot: true)).onSubmitted!;
      await approve(tester);
      await frames(tester, 2);
      expect(payments(), 1);
      expect(amountField, findsNothing);
      submit('');
      await frames(tester);
      expect(panel, findsNothing);
      await frames(tester, 10);
    });

    testWidgets('epic1: after a payment that failed, a new review pays', (tester) async {
      await openLink(tester);
      await nodeBack(tester);
      wallet.epic1Fake.gate = Completer<void>()..future.ignore();
      await enter(tester, amountField);
      await frames(tester);
      await approve(tester);
      wallet.epic1Fake.gate!.completeError(const WalletError(kind: WalletErrorKind.transportFailed, message: 'down'));
      await frames(tester);
      expect(wallet.epic1Fake.paid, isEmpty);
      wallet.epic1Fake.gate = null;
      await enter(tester, amountField);
      await frames(tester);
      await approve(tester);
      await frames(tester);
      expect(wallet.epic1Fake.paid, hasLength(1));
      await frames(tester, 10);
    });

    testWidgets('epic1: a message edited while the payment goes out is neither sent nor shown', (tester) async {
      await openLink(tester);
      await nodeBack(tester);
      await tester.enterText(messageField, 'approved words');
      wallet.epic1Fake
        ..mailboxShipped = ['shipped.example']
        ..mailboxRemoved = ['shipped.example'];
      final gate = wallet.epic1Fake.gate = Completer<void>();
      await tap(tester, find.byKey(const ValueKey('e1-review')));
      await approve(tester);
      await tester.enterText(messageField, 'other words');
      await frames(tester);
      gate.complete();
      await frames(tester);
      await addMailbox(tester);
      expect(wallet.epic1Fake.paid.single.message, 'approved words');
      final waiting = find.byKey(const ValueKey('e1-waiting'));
      expect(find.descendant(of: waiting, matching: find.text('approved words')), findsOneWidget);
      expect(find.descendant(of: waiting, matching: find.text('other words')), findsNothing);
      await frames(tester, 10);
    });

    testWidgets('epic1: a slower link pasted before does not replace the one pasted last', (tester) async {
      await openLink(tester, before: slowLink);
      await nodeBack(tester);
      wallet.epic1Fake.slow.complete();
      await frames(tester);
      expect(summary(tester).amount, 150000000);
      expect(tester.widget<EditableText>(find.descendant(of: messageField, matching: find.byType(EditableText), matchRoot: true)).controller.text, isNot('other'));
    });

    testWidgets('epic1: a text typed over a link being read is not replaced by it', (tester) async {
      await openLink(tester, before: slowLink, link: '${slowLink}s');
      wallet.epic1Fake.slow.complete();
      await frames(tester);
      expect(find.text('${slowLink}s'), findsOneWidget);
    });

    for (final fails in [false, true]) {
      testWidgets('epic1: another link ${fails ? 'refused' : 'read'} while the payment goes out: the second try pays what was approved', (tester) async {
        final e1 = wallet.epic1Fake
          ..slowError = fails ? const WalletError(kind: WalletErrorKind.invalidArgument, message: 'no') : null
          ..mailboxShipped = ['shipped.example']
          ..mailboxRemoved = ['shipped.example'];
        // Pasted before the link that is paid, answered after that one was approved.
        await openLink(tester, before: slowLink);
        await nodeBack(tester);
        final gate = e1.gate = Completer<void>();
        await tap(tester, find.byKey(const ValueKey('e1-review')));
        await approve(tester);
        e1.slow.complete();
        await frames(tester);
        gate.complete();
        await frames(tester);
        await addMailbox(tester);
        expect(tester.takeException(), isNull);
        expect(e1.paid.single.amount, BigInt.from(150000000));
        expect(e1.paid.single.message, isNot('other'));
        expect(find.byKey(const ValueKey('e1-waiting')), findsOneWidget);
        await frames(tester, 10);
      });
    }

    testWidgets('Send: Enter while the fee of the review is asked again opens one review', (tester) async {
      wallet.tipAnswers = true;
      await openSend(tester);
      expect(summary(tester).fee, isNull);
      final submit = tester.widget<EditableText>(amount()).onSubmitted!;
      final first = wallet.gate = Completer<void>();
      submit('');
      await frames(tester);
      // That estimate fails too; the review's own waits for a node that answers.
      final again = wallet.gate = Completer<void>();
      wallet.dead.clear();
      first.complete();
      await frames(tester);
      expect(reviewTitle, findsNothing);
      tester.widget<EditableText>(amount()).onSubmitted?.call('');
      await frames(tester);
      again.complete();
      await frames(tester, 2);
      expect(reviewTitle, findsOneWidget);
    });
  });

  group('Home\'s field', () {
    final field = find.descendant(of: find.byKey(const ValueKey('home-field')), matching: find.byType(EditableText));
    final fee = find.descendant(of: find.byKey(const ValueKey('home-field-note')), matching: find.textContaining(RegExp(r'Fee 0\.\d')), matchRoot: true);

    Future<void> openHome(WidgetTester tester, String typed, {bool failover = false}) async {
      view(tester);
      await tester.runAsync(() async {
        final n = container.read(deskProvider.notifier);
        await n.refresh();
        await n.saveSettings(container.read(deskProvider).settings.copyWith(tourSeen: true));
      });
      container.read(deskNavProvider.notifier).reset(DeskRoute.overview);
      await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const DeskApp()));
      await frames(tester);
      if (!failover) wallet.dead.add(_b);
      wallet.dead.add(_a);
      await tester.enterText(field, typed);
      await frames(tester, 2);
    }

    testWidgets('the node answers again: the fee comes by itself', (tester) async {
      await openHome(tester, 'send 5');
      expect(wallet.asks, greaterThan(0));
      expect(fee, findsNothing);
      final asks = wallet.asks;
      await poll(tester);
      expect(wallet.asks, asks, reason: 'a silent node is not asked again');
      await nodeBack(tester);
      expect(fee, findsOneWidget);
    });

    testWidgets('failover moves to another node: the fee comes by itself', (tester) async {
      await openHome(tester, 'send 5', failover: true);
      await frames(tester, 3);
      expect(wallet.inUse, _b);
      expect(fee, findsOneWidget);
    });

    testWidgets('Max is asked again too', (tester) async {
      await openHome(tester, 'send max');
      expect(fee, findsNothing);
      await nodeBack(tester);
      expect(fee, findsOneWidget);
    });

    testWidgets('a cleared field asks nothing when the node answers', (tester) async {
      await openHome(tester, 'send 5');
      await tester.enterText(field, '');
      await frames(tester);
      final asks = wallet.asks;
      await nodeBack(tester);
      expect(wallet.asks, asks);
    });

    /// A payment that went out elsewhere (a linked device), and the fee of the coins it left.
    Future<void> pay(WidgetTester tester) async {
      wallet
        ..spent = 500600000
        ..fee = 3400000;
      await poll(tester);
    }

    testWidgets('a payment made while Home is open: the same amount shows its new fee', (tester) async {
      await openHome(tester, 'send 5');
      await nodeBack(tester);
      expect(find.textContaining('Fee 0.034'), findsNothing);
      expect(fee, findsOneWidget);
      await tester.enterText(field, '');
      await frames(tester);
      await pay(tester);
      await tester.enterText(field, 'send 5');
      await frames(tester);
      expect(find.textContaining('Fee 0.034'), findsOneWidget);
    });

    testWidgets('a payment made with the amount typed: its new fee comes by itself', (tester) async {
      await openHome(tester, 'send 5');
      await nodeBack(tester);
      await pay(tester);
      await frames(tester);
      expect(find.textContaining('Fee 0.034'), findsOneWidget);
    });
  });
}
