// SPDX-License-Identifier: Apache-2.0
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/relay_directory.dart';
import 'package:epic_wallet/src/send_preflight.dart';
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/motion_switches.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart';
import 'package:epic_wallet/src/ui/send_screen.dart';
import 'package:epic_wallet/src/ui/send_tracker.dart';
import 'package:epic_wallet/src/ui/theme/advanced.dart';
import 'package:epic_wallet/src/ui/kit/kit_icons.dart';
import 'package:epic_wallet/src/ui/kit/kit_sheet.dart' show KitSheet;
import 'package:epic_wallet/src/ui/kit/kit_steps.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/send_finders.dart';

import 'support/send_pin.dart';
import 'support/amounts.dart';
import 'support/tips.dart';

final _l = englishStrings;

final String _bob = '${'b' * 52}@epicbox.epiccash.com';

WalletSummary _summary({BigInt? spendable, BigInt? onHold}) => WalletSummary(
  lastConfirmedHeight: BigInt.from(2499990),
  minimumConfirmations: BigInt.from(3),
  total: (spendable ?? BigInt.zero) + (onHold ?? BigInt.zero),
  spendable: spendable ?? BigInt.zero,
  awaitingConfirmation: onHold ?? BigInt.zero,
  awaitingFinalization: BigInt.zero,
  immature: BigInt.zero,
  locked: BigInt.zero,
  validatedWithNode: true,
);

class _NoPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
}

class _NoRelays implements RelayDirectory {
  @override
  Future<List<RelayStatus>> relays(String chain) async => const [];
}

class _Open extends SessionNotifier {
  _Open(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

class _Mainnet extends WalletConfigNotifier {
  @override
  WalletConfig? build() => mainnetPreset.config(
    dataDir: '/fake/wallets/mainnet',
    nodeUrl: mainnetPreset.nodeUrl,
  );
}

class _Harness {
  _Harness({WalletSummary? summary})
    : session = FakeWalletSession(
        summary: summary ?? _summary(spendable: epic(40)),
      );

  final FakeWalletSession session;
  late ProviderContainer container;
  int done = 0;

  Future<void> pump(
    WidgetTester tester, {
    bool reducedMotion = false,
    double textScale = 1,
    Size size = const Size(1080, 2340),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    allowPinCheck(session);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          relayProbeProvider.overrideWithValue(FakeRelayProbe()),
          walletServiceProvider.overrideWithValue(FakeWalletService()),
          secretStoreProvider.overrideWithValue(sendPinStore()),
          slateFilesProvider.overrideWithValue(FakeSlateFiles()),
          qrScannerProvider.overrideWithValue(FakeQrScanner(supported: true)),
          priceSourceProvider.overrideWithValue(_NoPrice()),
          sessionProvider.overrideWith(() => _Open(session)),
          walletConfigProvider.overrideWith(_Mainnet.new),
          relayDirectoryProvider.overrideWithValue(_NoRelays()),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: reducedMotion,
              textScaler: TextScaler.linear(textScale),
            ),
            child: AdvancedOptions(prefs: AdvancedPrefs.none, child: child!),
          ),
          // SendView draws its own header: no app bar over it.
          home: SlotScaffold(
            body: SendView(onDone: () => done++),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    container = ProviderScope.containerOf(
      tester.element(find.byType(SendView)),
    );
  }

  /// The wallet now lists the payment as [status], as after a refresh.
  Future<void> payment(
    WidgetTester tester,
    TxStatus status, {
    BigInt? height,
    bool settle = true,
  }) async {
    session.transactionsValue = [
      fakeTx(
        slateId: 'send-1',
        kind: TxKind.sent,
        status: status,
        amountDebited: epic(1) + session.fee,
        fee: session.fee,
        counterparty: _bob,
        blockHeight: height,
      ),
    ];
    await container.read(homeProvider.notifier).reload();
    // The moving network mark never settles: the caller pumps frames.
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }
}

Finder get _continue => continueButton();

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
  await answerPin(tester);
}

Future<void> _enter(WidgetTester tester, String label, String text) async {
  final field = sendField(label);
  // Screens are lazy lists: scroll until the field is built.
  if (field.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      field,
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
  }
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
}

Future<void> _send(WidgetTester tester) async {
  await _enter(tester, 'To', _bob);
  await _tap(tester, _continue);
  await _enter(tester, 'Amount (EPIC)', '1');
  await _tap(tester, _continue);
  await _tap(tester, find.text('Send 1.0\u00a0EPIC'));
}

/// The titles of the Sent page's payment steps in [state].
List<String> _steps(WidgetTester tester, KitStepState state) => [
  for (final steps in tester.widgetList<KitSteps>(find.byType(KitSteps)))
    for (final step in steps.steps)
      if (step.state == state) step.title,
];

void main() {
  group('sendTrackerAt', () {
    final tip = BigInt.from(2500000);
    TxEntry tx(TxStatus status, {BigInt? height, bool repostable = false}) =>
        fakeTx(
          slateId: 'x',
          kind: TxKind.sent,
          status: status,
          blockHeight: height,
          repostable: repostable,
        );

    test('a payment whose coins are being recovered is not one to post again', () {
      final paid = tx(TxStatus.awaitingConfirmation, repostable: true);
      final recovering = copyTx(paid, note: null, recovery: const TxRecovery(state: RecoveryState.posted, needed: 10));
      expect(sendTrackerAt(paid, tip, target: 3), SendTrack.notPosted);
      expect(sendTrackerAt(recovering, tip, target: 3), isNot(SendTrack.notPosted));
    });

    test('follows the payment from their wallet to confirmed', () {
      expect(
        sendTrackerAt(tx(TxStatus.awaitingRecipient), tip, target: 3),
        SendTrack.waitingRecipient,
      );
      expect(
        sendTrackerAt(tx(TxStatus.awaitingConfirmation), tip, target: 3),
        SendTrack.confirming,
      );
      expect(
        sendTrackerAt(
          tx(TxStatus.confirmed, height: tip - BigInt.one),
          tip,
          target: 3,
        ),
        SendTrack.confirming,
      );
      expect(
        sendTrackerAt(
          tx(TxStatus.confirmed, height: tip - BigInt.two),
          tip,
          target: 3,
        ),
        SendTrack.completed,
      );
      expect(
        sendTrackerAt(tx(TxStatus.cancelled), tip, target: 3),
        SendTrack.cancelled,
      );
      expect(
        sendTrackerAt(
          tx(TxStatus.awaitingConfirmation, repostable: true),
          tip,
          target: 3,
        ),
        SendTrack.notPosted,
      );
    });
  });

  group('steps', () {
    testWidgets('recipient, amount, review, send, tracker, and back again', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      expect(find.text(_l.homeSendButton), findsOneWidget);
      expect(byTip(_l.scanQrBack), findsNothing);

      await _enter(tester, 'To', _bob);
      await _tap(tester, _continue);
      expect(sendAmount(), findsOneWidget);
      await _tap(tester, byTip(_l.scanQrBack));
      expect(sendAmount(), findsNothing);
      // The address stays.
      expect(find.text(_bob), findsOneWidget);

      await _tap(tester, _continue);
      await _enter(tester, 'Amount (EPIC)', '1');
      await _tap(tester, _continue);
      expect(find.byType(KitSheet), findsOneWidget);
      await leaveReview(tester);
      expect(find.byType(KitSheet), findsNothing);
      expect(sendAmount(), findsOneWidget);
      await _tap(tester, _continue);
      await _tap(tester, find.text('Send 1.0\u00a0EPIC'));

      // The tracker: no step count, no way back to a form that could send twice.
      expect(byTip(_l.scanQrBack), findsNothing);
      expect(_steps(tester, KitStepState.done), [_l.phoneProgSent]);
      expect(_steps(tester, KitStepState.now), [_l.phoneProgWaitingAnswer]);
      // The network step shows once the payment is on the network.
      expect(_steps(tester, KitStepState.later), [_l.txStepConfirmed]);
      await _tap(tester, find.text(_l.commonClose));
      expect(h.done, 1);
    });

    testWidgets('How it works opens the help sheet from every step', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      final info = byTip(_l.sendHelp);
      expect(info, findsOneWidget);
      // It loops, so it never settles while open.
      await tester.tap(info);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(_l.phoneSendHelpTitle), findsOneWidget);
      await tester.tap(find.text(_l.commonDone));
      await tester.pumpAndSettle();

      await _enter(tester, 'To', _bob);
      await _tap(tester, _continue);
      expect(info, findsOneWidget);
      await _enter(tester, 'Amount (EPIC)', '1');
      await _tap(tester, _continue);
      expect(info, findsOneWidget);
      await _tap(tester, find.text('Send 1.0\u00a0EPIC'));
      expect(info, findsOneWidget);
    });
  });

  group('tracker', () {
    testWidgets('advances as the payment does, to confirmed', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await _send(tester);
      await h.payment(tester, TxStatus.awaitingRecipient);
      expect(_steps(tester, KitStepState.now), [_l.phoneProgWaitingAnswer]);

      // Their wallet signed; ours finished it and handed it to the network.
      await h.payment(tester, TxStatus.awaitingConfirmation);
      expect(_steps(tester, KitStepState.done), [
        _l.phoneProgSent,
        _l.phoneProgWaitingAnswer,
      ]);
      expect(_steps(tester, KitStepState.now), [_l.phoneProgNetwork]);
      expect(find.text(_l.sendTrackIfNot), findsNothing);

      await h.payment(tester, TxStatus.confirmed, height: BigInt.one);
      expect(_steps(tester, KitStepState.done), [
        _l.phoneProgSent,
        _l.phoneProgWaitingAnswer,
        _l.phoneProgNetwork,
        _l.txStepConfirmed,
      ]);
      expect(_steps(tester, KitStepState.now), isEmpty);
    });

    testWidgets('their wallet offline: it stays at step 2, quietly', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await _send(tester);
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(minutes: 1));
        await h.payment(tester, TxStatus.awaitingRecipient);
        expect(_steps(tester, KitStepState.now), [_l.phoneProgWaitingAnswer]);
      }
      // The cancel rule waits behind the expandable.
      expect(find.textContaining('after 7 days'), findsNothing);
    });

    testWidgets('a cancelled payment says so in one line', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await _send(tester);
      await h.payment(tester, TxStatus.cancelled);
      expect(find.text(_l.sendTrackCancelled), findsOneWidget);
      expect(find.byType(KitSteps), findsNothing);
    });

    testWidgets('each step tells screen readers done, now or later', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final h = _Harness();
      await h.pump(tester);
      await _send(tester);
      expect(find.bySemanticsLabel(RegExp('^${_l.phoneProgSent}, ${_l.phoneKitStepDone}')), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('^${_l.phoneProgWaitingAnswer}, ${_l.phoneKitStepNow}')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('^${_l.phoneProgNetwork}')), findsNothing);
      expect(find.bySemanticsLabel(RegExp('^${_l.txStepConfirmed}, ${_l.phoneKitStepLater}')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('fits a 360 dp phone at text scale 2', (tester) async {
      final h = _Harness();
      await h.pump(tester, textScale: 2, size: const Size(1080, 2400));
      await _send(tester);
      expect(tester.takeException(), isNull);
      await h.payment(tester, TxStatus.awaitingConfirmation);
      expect(tester.takeException(), isNull);
      final handle = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('the network mark moves, and is still under reduced motion', (
      tester,
    ) async {
      paymentNetworkMoves = true;
      addTearDown(() => paymentNetworkMoves = false);
      final h = _Harness();
      await h.pump(tester, reducedMotion: true);
      await _send(tester);
      await h.payment(tester, TxStatus.awaitingConfirmation);
      // Settles: nothing loops.
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);

      await tester.pumpWidget(const SizedBox());
      final moving = _Harness();
      await moving.pump(tester);
      await _send(tester);
      await moving.payment(tester, TxStatus.awaitingConfirmation, settle: false);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('fields', () {
    EditableTextState editable(WidgetTester tester, Key key) =>
        tester.state<EditableTextState>(
          find.descendant(
            of: find.byKey(key),
            matching: find.byType(EditableText),
          ),
        );

    testWidgets('each step builds its own text field, never another\'s', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      final recipient = editable(tester, sendRecipientFieldKey);
      await chooseWay(tester);
      expect(find.byKey(sendRecipientFieldKey), findsNothing);
      final fileAmount = editable(tester, sendFileAmountFieldKey);
      expect(identical(fileAmount, recipient), isFalse);
      expect(
        fileAmount.widget.keyboardType,
        const TextInputType.numberWithOptions(decimal: true),
      );
      // Typing lands.
      await _enter(tester, 'Amount (EPIC)', '1');
      expect(fileAmount.widget.controller.text, '1');

      await _tap(tester, byTip(_l.scanQrBack));
      final again = editable(tester, sendRecipientFieldKey);
      expect(identical(again, fileAmount), isFalse);
      await _enter(tester, 'To', _bob);
      await _tap(tester, _continue);
      final amount = editable(tester, sendAmountFieldKey);
      expect(identical(amount, again), isFalse);
      await _tap(tester, find.text(_l.sendAddNote));
      expect(find.byKey(sendNoteFieldKey), findsOneWidget);
      expect(
        {
          sendRecipientFieldKey,
          sendAmountFieldKey,
          sendFileAmountFieldKey,
          sendNoteFieldKey,
          sendFileNoteFieldKey,
          sendReplyFieldKey,
        }.length,
        6,
      );
    });
  });

  group('typing an address by hand', () {
    // The keys of the phone's keyboard, one character at a time, through the open input
    // connection: a rebuilt field loses the connection and the keyboard goes down.
    Future<void> typeByKey(WidgetTester tester, String address) async {
      await tester.showKeyboard(sendTo());
      final field = find.descendant(
        of: sendTo(),
        matching: find.byType(EditableText),
      );
      for (var i = 1; i <= address.length; i++) {
        tester.testTextInput.enterText(address.substring(0, i));
        await tester.pump();
        final reason = 'after "${address.substring(0, i)}"';
        expect(tester.testTextInput.hasAnyClients, isTrue, reason: reason);
        expect(
          tester.widget<EditableText>(field).focusNode.hasFocus,
          isTrue,
          reason: reason,
        );
      }
      await tester.pumpAndSettle();
    }

    for (final (name, address) in [
      ('Epicbox', _bob),
      ('Tor onion', 'wfe7q3k2mz5xr4tbv6ld5yhnpjc7sgo2a3ue6iwq4fk7tr3mxzabcdid.onion'),
      ('http', 'http://192.168.1.20:3415'),
      ('https', 'https://wallet.example.com'),
    ]) {
      testWidgets('keeps the keyboard and the caret: $name', (tester) async {
        final h = _Harness();
        await h.pump(tester);
        await typeByKey(tester, address);
        final field = tester.widget<EditableText>(
          find.descendant(of: sendTo(), matching: find.byType(EditableText)),
        );
        expect(field.controller.text, address);
        expect(field.controller.selection.baseOffset, address.length);
        expect(field.focusNode.hasFocus, isTrue);
        expect(tester.testTextInput.hasAnyClients, isTrue);
        // The address is taken: the way on shows, and typing goes on in the same field.
        expect(continueButton(), findsOneWidget);
        tester.testTextInput.enterText('$address/');
        await tester.pump();
        expect(tester.testTextInput.hasAnyClients, isTrue);
        expect(field.focusNode.hasFocus, isTrue);
      });
    }
  });

  group('the amount page takes the hardware keyboard', () {
    String shown(WidgetTester tester) => tester.widget<TextField>(sendAmount()).controller!.text;

    Future<_Harness> toAmount(WidgetTester tester) async {
      final h = _Harness();
      await h.pump(tester);
      await _enter(tester, 'To', _bob);
      await _tap(tester, _continue);
      expect(sendAmount(), findsOneWidget);
      return h;
    }

    testWidgets('digits, a point or comma, and Backspace', (tester) async {
      await toAmount(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
      await tester.sendKeyEvent(LogicalKeyboardKey.period);
      await tester.sendKeyEvent(LogicalKeyboardKey.numpad5);
      await tester.pump();
      expect(shown(tester), '12.5');
      // A second point is ignored; Backspace removes one character.
      await tester.sendKeyEvent(LogicalKeyboardKey.comma);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();
      expect(shown(tester), '12.');
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();
      expect(shown(tester), '');
      // A point first reads as 0.
      await tester.sendKeyEvent(LogicalKeyboardKey.comma);
      await tester.pump();
      expect(shown(tester), anyOf('0.', '0,'));
    });

    testWidgets('Ctrl+V pastes a number, and leaves other text alone', (tester) async {
      String? clip = '7,25';
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.getData') return <String, dynamic>{'text': clip};
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await toAmount(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      await tester.pumpAndSettle();
      expect(shown(tester), matches(RegExp(r'^7[.,]25$')));
      clip = 'send me 5 coins';
      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      await tester.pumpAndSettle();
      expect(shown(tester), matches(RegExp(r'^7[.,]25$')));
    });
  });

  group('no coins', () {
    testWidgets('an empty wallet gets one line, not a form', (tester) async {
      final h = _Harness(summary: FakeWalletSession.emptySummary);
      await h.pump(tester);
      expect(find.text(_l.sendNoCoins), findsOneWidget);
      expect(sendTo(), findsNothing);
    });

    testWidgets('the empty state has the flow header: a close that leaves Send', (tester) async {
      final h = _Harness(summary: FakeWalletSession.emptySummary);
      await h.pump(tester);
      final close = find.byIcon(KitIcons.close);
      expect(close, findsOneWidget);
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(h.done, 1);
    });

    testWidgets('coins only on hold: the form, and a line about them', (
      tester,
    ) async {
      final h = _Harness(summary: _summary(onHold: epic(10)));
      await h.pump(tester);
      expect(find.text(_l.sendNoCoins), findsNothing);
      await _enter(tester, 'To', _bob);
      await _tap(tester, _continue);
      expect(find.text('+10.0\u00a0EPIC coming in'), findsOneWidget);
    });
  });
}
