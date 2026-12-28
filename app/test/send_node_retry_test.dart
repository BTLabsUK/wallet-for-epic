// SPDX-License-Identifier: Apache-2.0
// A fee the node did not answer is asked again by itself, on both phone send pages and the
// Outputs sheets: when the node answers again, and when node failover moved the wallet to
// another one.
import 'dart:async';

import 'package:epic_wallet/src/amount_format.dart' show formatEpic;
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/relay_directory.dart';
import 'package:epic_wallet/src/send_preflight.dart';
import 'package:epic_wallet/src/settings_file/host_settings.dart' show hostSettings;
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/epic1/epic1_no_shared.dart';
import 'package:epic_wallet/src/ui/epic1/epic1_send.dart';
import 'package:epic_wallet/src/ui/outputs_screen.dart';
import 'package:epic_wallet/src/ui/send_screen.dart';
import 'package:epic_wallet/src/ui/theme/advanced.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/amounts.dart';
import 'support/send_finders.dart';
import 'support/send_pin.dart';

final _l = englishStrings;

const _a = 'https://a.example.invalid';
const _b = 'https://b.example.invalid';
const _link = 'epic:epic1qlink0000000000000000000000000000?amount=250000000';
const _openLink = 'epic:epic1qlink0000000000000000000000000000';
final String _bob = '${'b' * 52}@box.epic.invalid';

const _silent = WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'down');
const _notEnough = WalletError(kind: WalletErrorKind.notEnoughFunds, message: 'not enough');

WalletSummary _summary(num spendable) => WalletSummary(
  lastConfirmedHeight: BigInt.from(2499990),
  minimumConfirmations: BigInt.from(3),
  total: epic(40),
  spendable: epic(spendable),
  awaitingConfirmation: BigInt.zero,
  awaitingFinalization: BigInt.zero,
  immature: BigInt.zero,
  locked: BigInt.zero,
  validatedWithNode: true,
);

WalletOutput _output(String c, num value) => WalletOutput(
  commitment: c * 66,
  value: epic(value),
  status: WalletOutputStatus.unspent,
  category: OutputCategory.spendable,
  isCoinbase: false,
  height: BigInt.from(2499000),
  lockHeight: BigInt.zero,
  confirmations: BigInt.from(10),
);

WalletConfig _config(String node) =>
    WalletConfig(dataDir: '/w', chain: Chain.mainnet, nodeUrl: node, epicboxDomain: 'relay.example.invalid', epicboxPort: 443);

/// A wallet on [_a], whose estimates fail while the node in use is in [dead].
class _Session extends FakeWalletSession {
  _Session() : super(summary: _summary(40)) {
    epic1Fake = _Epic1();
  }

  final dead = <String>{_a};
  String nodeInUse = _a;
  int asks = 0;

  /// Estimates wait for this, when set.
  Completer<void>? gate;

  Future<void> _ask() async {
    asks++;
    final down = dead.contains(nodeInUse);
    await gate?.future;
    if (down) throw _silent;
  }

  @override
  Future<FeeEstimate> estimateFee({required BigInt amount, required BigInt minimumConfirmations, SendOptions? options}) async {
    await _ask();
    if (amount > summaryValue.spendable) throw _notEnough;
    return super.estimateFee(amount: amount, minimumConfirmations: minimumConfirmations, options: options);
  }

  @override
  Future<FeeEstimate> estimateMax({required BigInt minimumConfirmations}) async {
    await _ask();
    return super.estimateMax(minimumConfirmations: minimumConfirmations);
  }

  @override
  Future<FeeEstimate> estimateSplit({required int outputs, required BigInt minimumConfirmations}) async {
    await _ask();
    return super.estimateSplit(outputs: outputs, minimumConfirmations: minimumConfirmations);
  }

  @override
  Future<FeeEstimate> estimateConsolidate({required BigInt minimumConfirmations}) async {
    await _ask();
    return super.estimateConsolidate(minimumConfirmations: minimumConfirmations);
  }
}

/// epic1 payments that wait for [gate], when set, then fail with [error], when set.
class _Epic1 extends FakeEpic1 {
  Completer<void>? gate;
  Object? error;

  /// Payments begun, paid or not.
  int started = 0;

  @override
  Future<Epic1Payment> payLink({
    required String link,
    BigInt? amount,
    required BigInt minimumConfirmations,
    String? message,
    SendOptions? options,
  }) async {
    started++;
    await gate?.future;
    if (error case final e?) throw e;
    return super.payLink(link: link, amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options);
  }
}

class _Service extends FakeWalletService {
  _Service(this.wallet) : super(session: wallet);

  final _Session wallet;

  /// The node answers its tip, whatever its estimates do.
  bool tipAnswers = false;

  @override
  Future<NodeTip> nodeAnswer(WalletConfig config) async {
    if (!tipAnswers && wallet.dead.contains(config.nodeUrl)) throw _silent;
    return NodeTip(height: BigInt.from(2500000), nodeVersion: '3.6.0');
  }
}

class _Open extends SessionNotifier {
  _Open(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

class _Config extends WalletConfigNotifier {
  @override
  WalletConfig? build() => _config(_a);
}

class _Price implements PriceSource {
  double? value;

  @override
  Future<double?> price(String currency) async => value;
}

class _NoRelays implements RelayDirectory {
  @override
  Future<List<RelayStatus>> relays(String chain) async => const [];
}

class _Harness {
  _Harness(this.tester);

  final WidgetTester tester;
  final session = _Session();
  final price = _Price();
  late final service = _Service(session);
  late final ProviderContainer container;

  _Epic1 get epic1 => session.epic1Fake as _Epic1;

  Future<void> pump(Widget home) async {
    allowPinCheck(session, service);
    tester.view.physicalSize = const Size(1080, 3300);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          walletServiceProvider.overrideWithValue(service),
          secretStoreProvider.overrideWithValue(sendPinStore()..values['app.network'] = 'mainnet'),
          priceSourceProvider.overrideWithValue(price),
          sessionProvider.overrideWith(() => _Open(session)),
          walletConfigProvider.overrideWith(_Config.new),
          relayDirectoryProvider.overrideWithValue(_NoRelays()),
          relayProbeProvider.overrideWithValue(FakeRelayProbe()),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => AdvancedOptions(prefs: AdvancedPrefs.none, child: child!),
          home: home,
        ),
      ),
    );
    container = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    await frames();
  }

  /// Past the amount's debounce and the recheck's three tries.
  Future<void> frames([int seconds = 1]) async {
    for (var i = 0; i < seconds * 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await frames();
  }

  /// The node in use answers again; the minute refresh asks its tip.
  Future<void> nodeBack() async {
    session.dead.clear();
    container.invalidate(nodeTipProvider);
    await frames();
  }

  /// What node failover does when it moves the open wallet (`server_switch.dart`).
  Future<void> failoverTo(String node) async {
    session.nodeInUse = node;
    container.read(walletConfigProvider.notifier).select(_config(node));
    container.invalidate(nodeTipProvider);
    container.invalidate(homeProvider);
    await frames();
  }

  /// The main Send, at the amount page.
  Future<void> openSend() async {
    await pump(SlotScaffold(appBar: AppBar(), body: SendView(onDone: () {})));
    await tester.enterText(sendTo(), _bob);
    await frames();
    await tap(continueButton());
  }
}

Finder get _nodeError => find.text(_l.errorNodeUnreachable);
Finder get _total => find.text(_l.sendReviewTotal);
Finder get _pay => find.byKey(epic1SendButtonKey);

void main() {
  group('an epic1 link\'s Review', () {
    testWidgets('the node answers again: the fee comes by itself', (tester) async {
      final h = _Harness(tester);
      await h.pump(const Epic1LinkSendScreen(link: _link));
      expect(_nodeError, findsOneWidget);
      expect(_total, findsNothing);
      // The three rechecks end; with no answer the fee is not asked again.
      await h.frames(20);
      expect(h.session.asks, 1);

      final gate = h.session.gate = Completer<void>();
      await h.nodeBack();
      expect(_nodeError, findsNothing);
      expect(find.text(_l.sendChecking), findsOneWidget);
      gate.complete();
      await h.frames();
      expect(find.text(_l.sendChecking), findsNothing);
      expect(_total, findsOneWidget);
      expect(h.epic1.calls, isNot(contains('payLink')));
    });

    testWidgets('failover moves to another node: the fee comes by itself', (tester) async {
      final h = _Harness(tester);
      await h.pump(const Epic1LinkSendScreen(link: _link));
      await h.frames(20);
      expect(_nodeError, findsOneWidget);
      await h.failoverTo(_b);
      expect(_nodeError, findsNothing);
      expect(_total, findsOneWidget);
    });

    testWidgets('no node error stays while the payment goes out', (tester) async {
      final h = _Harness(tester);
      await h.pump(const Epic1LinkSendScreen(link: _link));
      expect(_nodeError, findsOneWidget);
      // Send waits for the fee, which comes once the node answers again.
      await h.frames(20);
      await h.nodeBack();
      expect(_total, findsOneWidget);
      final gate = h.epic1.gate = Completer<void>();
      await h.tap(_pay);
      await answerPin(tester, settle: false);
      await h.frames();
      expect(h.epic1.started, 1);
      expect(find.byKey(epic1WaitingKey), findsNothing);
      expect(_nodeError, findsNothing);
      gate.complete();
      await h.frames(15);
      expect(find.byKey(epic1WaitingKey), findsOneWidget);
    });

    testWidgets('a payment the node did not answer is not sent again; its fee is', (tester) async {
      final h = _Harness(tester);
      await h.pump(const Epic1LinkSendScreen(link: _link));
      await h.frames(20);
      await h.nodeBack();
      h.epic1.error = _silent;
      await h.tap(_pay);
      await answerPin(tester, settle: false);
      await h.frames(20);
      expect(h.epic1.started, 1);
      expect(_nodeError, findsOneWidget);
      await h.nodeBack();
      expect(h.epic1.started, 1);
      expect(_total, findsOneWidget);
      expect(h.epic1.paid, isEmpty);
      expect(find.byKey(epic1WaitingKey), findsNothing);
    });

    testWidgets('a node that answers its tip but no estimate is asked once per answer', (tester) async {
      final h = _Harness(tester)..service.tipAnswers = true;
      await h.pump(const Epic1LinkSendScreen(link: _link));
      await h.frames(30);
      expect(h.session.asks, 2);
      expect(_nodeError, findsOneWidget);
    });

    testWidgets('a price that moved a typed USD amount meanwhile: the fee still comes', (tester) async {
      final h = _Harness(tester)..price.value = 0.5;
      await h.pump(const Epic1LinkSendScreen(link: _openLink));
      await h.tap(find.text('USD'));
      await tester.enterText(find.byKey(epic1ReviewAmountKey), '3');
      await h.frames(20);
      expect(_nodeError, findsOneWidget);
      h.price.value = 0.6;
      h.container.invalidate(priceProvider);
      await h.frames();
      await h.nodeBack();
      expect(_nodeError, findsNothing);
      expect(_total, findsOneWidget);
    });

    testWidgets('a price that moves a typed USD amount while its fee is asked: the fee still comes', (tester) async {
      final h = _Harness(tester)..price.value = 0.5;
      h.session.dead.clear();
      await h.pump(const Epic1LinkSendScreen(link: _openLink));
      await h.tap(find.text('USD'));
      final gate = h.session.gate = Completer<void>();
      await tester.enterText(find.byKey(epic1ReviewAmountKey), '3');
      await h.frames();
      h.price.value = 0.6;
      h.container.invalidate(priceProvider);
      await h.frames();
      gate.complete();
      await h.frames();
      expect(_total, findsOneWidget);
    });

    testWidgets('a price that moves a typed USD amount: the fee is asked for the new amount', (tester) async {
      final h = _Harness(tester)..price.value = 0.5;
      h.session.dead.clear();
      await h.pump(const Epic1LinkSendScreen(link: _openLink));
      await h.tap(find.text('USD'));
      await tester.enterText(find.byKey(epic1ReviewAmountKey), '3');
      await h.frames(20);
      expect(_total, findsOneWidget);
      final asks = h.session.asks;
      final gate = h.session.gate = Completer<void>();
      h.price.value = 0.6;
      h.container.invalidate(priceProvider);
      await h.frames(20);
      expect(_total, findsNothing, reason: 'the fee shown was the old amount\'s');
      expect(h.session.asks, asks + 1);
      gate.complete();
      await h.frames();
      expect(_total, findsOneWidget);
    });
  });

  group('a price that moves after the approval of a typed USD amount', () {
    Future<_Harness> typed(WidgetTester tester) async {
      final h = _Harness(tester)..price.value = 0.5;
      h.session.dead.clear();
      await h.pump(const Epic1LinkSendScreen(link: _openLink));
      await h.tap(find.text('USD'));
      await tester.enterText(find.byKey(epic1ReviewAmountKey), '3');
      await h.frames();
      return h;
    }

    Future<void> newPrice(_Harness h) async {
      h.price.value = 0.6;
      h.container.invalidate(priceProvider);
      await h.frames();
    }

    testWidgets('while the payment goes out and after it: the pages show the amount paid', (tester) async {
      final h = await typed(tester);
      final gate = h.epic1.gate = Completer<void>();
      await h.tap(_pay);
      expect(find.textContaining(epicText(_l, epic(6))), findsWidgets);
      await answerPin(tester, settle: false);
      await newPrice(h);
      gate.complete();
      await h.frames(15);
      expect(h.epic1.paid.single.amount, epic(6));
      expect(find.byKey(epic1WaitingKey), findsOneWidget);
      // Under the headline and in the facts.
      expect(find.text(epicExact(_l, epic(6))), findsNWidgets(2));
      expect(find.textContaining(epicText(_l, epic(5))), findsNothing);
      h.price.value = 0.75;
      h.container.invalidate(priceProvider);
      await h.frames();
      expect(find.text(epicExact(_l, epic(6))), findsNWidgets(2));
      expect(find.textContaining(epicText(_l, epic(4))), findsNothing);
    });

    testWidgets('before the second try after No shared mailbox: the approved amount is paid', (tester) async {
      final before = hostSettings;
      addTearDown(() => hostSettings = before);
      final h = await typed(tester);
      h.epic1
        ..mailboxShipped = ['shipped.example']
        ..mailboxRemoved = ['shipped.example'];
      await h.tap(_pay);
      await answerPin(tester, settle: false);
      await h.frames();
      expect(find.byKey(epic1NoSharedSheetKey), findsOneWidget);
      expect(h.epic1.paid, isEmpty);
      await newPrice(h);
      await tester.enterText(find.byKey(epic1NoSharedFieldKey), 'mine.example');
      await h.frames();
      await h.tap(find.byKey(epic1NoSharedAddPayKey));
      await h.frames(15);
      expect(h.epic1.paid.single.amount, epic(6));
    });
  });

  testWidgets('an epic1 link\'s Send tapped twice in one frame asks the PIN once and pays once', (tester) async {
    final h = _Harness(tester);
    h.session.dead.clear();
    await h.pump(const Epic1LinkSendScreen(link: _link));
    tester.widget<BusyButton>(_pay).onPressed!
      ..call()
      ..call();
    await h.frames();
    expect(pinAsked, findsOneWidget);
    await answerPin(tester, settle: false);
    await h.frames(15);
    expect(pinAsked, findsNothing);
    expect(h.epic1.paid, hasLength(1));
    expect(find.byKey(epic1WaitingKey), findsOneWidget);
  });

  group('a message edited after the approval, no PIN asked', () {
    for (final mailbox in [false, true]) {
      testWidgets('${mailbox ? 'the second try after No shared mailbox' : 'the payment'}: the approved message is sent and shown', (tester) async {
        final before = hostSettings;
        addTearDown(() => hostSettings = before);
        final h = _Harness(tester);
        h.session.dead.clear();
        await h.pump(const Epic1LinkSendScreen(link: _link));
        await h.container.read(vaultProvider).setPaymentsAskPin(Chain.mainnet, false);
        if (mailbox) {
          h.epic1
            ..mailboxShipped = ['shipped.example']
            ..mailboxRemoved = ['shipped.example'];
        }
        await tester.enterText(find.byKey(epic1ReviewMessageKey), 'approved words');
        await h.frames();
        final gate = h.epic1.gate = Completer<void>();
        await h.tap(_pay);
        await tester.enterText(find.byKey(epic1ReviewMessageKey), 'other words');
        await h.frames();
        gate.complete();
        await h.frames();
        if (mailbox) {
          await tester.enterText(find.byKey(epic1NoSharedFieldKey), 'mine.example');
          await h.frames();
          await h.tap(find.byKey(epic1NoSharedAddPayKey));
        }
        await h.frames(15);
        expect(h.epic1.paid.single.message, 'approved words');
        expect(find.byKey(epic1WaitingKey), findsOneWidget);
        expect(find.text('approved words'), findsOneWidget);
        expect(find.text('other words'), findsNothing);
      });
    }
  });

  group('Send\'s amount', () {
    testWidgets('the node answers again: Review opens without touching the amount', (tester) async {
      final h = _Harness(tester);
      await h.openSend();
      await tester.enterText(sendAmount(), '1.5');
      await h.frames(20);
      expect(_nodeError, findsOneWidget);
      expect(continueOnPressed(tester), isNull);
      expect(h.session.asks, 1);

      final gate = h.session.gate = Completer<void>();
      await h.nodeBack();
      expect(_nodeError, findsNothing);
      expect(find.text(_l.sendChecking), findsOneWidget);
      gate.complete();
      await h.frames();
      expect(find.text(_l.sendChecking), findsNothing);
      await h.tap(continueButton());
      expect(find.widgetWithText(FilledButton, 'Send 1.5\u00a0EPIC'), findsOneWidget);
    });

    testWidgets('failover moves to another node: Review opens without touching the amount', (tester) async {
      final h = _Harness(tester);
      await h.openSend();
      await tester.enterText(sendAmount(), '1.5');
      await h.frames(20);
      expect(continueOnPressed(tester), isNull);
      await h.failoverTo(_b);
      expect(_nodeError, findsNothing);
      await h.tap(continueButton());
      expect(find.widgetWithText(FilledButton, 'Send 1.5\u00a0EPIC'), findsOneWidget);
    });

    testWidgets('Max is asked again too', (tester) async {
      final h = _Harness(tester);
      await h.openSend();
      await h.tap(sendMaxButton());
      expect(_nodeError, findsOneWidget);
      await h.frames(20);
      await h.nodeBack();
      expect(_nodeError, findsNothing);
      expect(tester.widget<TextField>(sendAmount()).controller!.text, formatEpic(epic(40) - h.session.fee));
      expect(continueOnPressed(tester), isNotNull);
    });

    testWidgets('an amount typed while Max is asked again stays', (tester) async {
      final h = _Harness(tester);
      await h.openSend();
      await h.tap(sendMaxButton());
      await h.frames(20);
      final gate = h.session.gate = Completer<void>();
      await h.nodeBack();
      await tester.enterText(sendAmount(), '2');
      await h.frames();
      gate.complete();
      await h.frames();
      expect(tester.widget<TextField>(sendAmount()).controller!.text, '2');
      expect(continueOnPressed(tester), isNotNull);
    });

    testWidgets('a balance that fell below the amount meanwhile: the not-enough line shows', (tester) async {
      final h = _Harness(tester);
      await h.openSend();
      await tester.enterText(sendAmount(), '1.5');
      await h.frames(20);
      expect(_nodeError, findsOneWidget);
      h.session.summaryValue = _summary(1);
      h.container.invalidate(homeProvider);
      await h.frames();
      expect(find.byKey(sendNotEnoughKey), findsOneWidget);
      await h.nodeBack();
      expect(find.byKey(sendNotEnoughKey), findsOneWidget);
      expect(find.text(_l.errorNotEnoughFunds), findsNothing);
      expect(continueOnPressed(tester), isNull);
    });
  });

  group('Outputs', () {
    for (final (button, action, name) in [
      (_l.outputsSplitButton, _l.outputsSplitInto(4), 'Split'),
      (_l.outputsConsolidateButton, _l.outputsConsolidateAction, 'Consolidate'),
    ]) {
      VoidCallback? press(WidgetTester tester) => tester.widget<ButtonStyleButton>(find.ancestor(of: find.text(action), matching: find.bySubtype<ButtonStyleButton>())).onPressed;

      for (final failover in [false, true]) {
        testWidgets('$name goes on ${failover ? 'after failover' : 'once the node answers again'}', (tester) async {
          final h = _Harness(tester);
          h.session.outputsValue = [_output('a', 10), _output('b', 5)];
          await h.pump(const OutputsScreen());
          await h.tap(find.text(button));
          await h.frames(20);
          expect(_nodeError, findsOneWidget);
          expect(press(tester), isNull);
          expect(h.session.asks, 1);
          failover ? await h.failoverTo(_b) : await h.nodeBack();
          expect(_nodeError, findsNothing);
          expect(find.text(_l.outputsFactFee), findsOneWidget);
          expect(press(tester), isNotNull);
          expect(h.session.splits, isEmpty);
          expect(h.session.consolidations, 0);
        });
      }
    }
  });
}
