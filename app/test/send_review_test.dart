// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:epic_wallet/src/connection_state.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/relay_directory.dart';
import 'package:epic_wallet/src/send_preflight.dart';
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/tx_details_screen.dart';
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/file_exchange_help.dart';
import 'package:epic_wallet/src/ui/kit/kit_hexagon.dart';
import 'package:epic_wallet/src/ui/kit/kit_icons.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart';
import 'package:epic_wallet/src/ui/send_screen.dart';
import 'package:epic_wallet/src/ui/status.dart' as shown;
import 'package:epic_wallet/src/ui/theme/advanced.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/sample_services.dart';
import 'support/send_finders.dart';
import 'support/tips.dart';

import 'support/send_pin.dart';
import 'support/amounts.dart';

final _l = englishStrings;

final String _bob = '${'b' * 52}@box.epic.invalid';
final String _carol = '${'c' * 52}@relay.example.org';

const EpicboxRelay _bobRelay = EpicboxRelay(host: 'box.epic.invalid');

RelayStatus _status(EpicboxRelay relay, {required bool healthy}) =>
    RelayStatus(relay: relay, healthy: healthy, verified: true);

final _tip = NodeTip(height: BigInt.from(2500000), nodeVersion: '3.6.0');

/// The fake, with a node whose answer each test chooses, and its calls counted.
class _NodeService extends FakeWalletService {
  _NodeService({super.session});

  /// The next tip requests wait for this, when set.
  Completer<NodeTip>? pending;
  Object? error;
  int tipCalls = 0;

  @override
  Future<NodeTip> nodeAnswer(WalletConfig config) async {
    tipCalls++;
    final p = pending;
    if (p != null) return p.future;
    if (error case final e?) throw e;
    return _tip;
  }
}

class _Relays implements RelayDirectory {
  List<RelayStatus> list = const [];
  Object? error;

  @override
  Future<List<RelayStatus>> relays(String chain) async {
    if (error case final e?) throw e;
    return list;
  }
}

/// A relay handshake that answers when the test says.
class _PendingProbe implements RelayProbe {
  final answer = Completer<bool>();

  @override
  Future<bool> reachable(EpicboxRelay relay) => answer.future;
}

class _Price implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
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

/// A relay that refuses the send without the wallet storing it, so there is nothing to find.
class _LostSession extends FakeWalletSession {
  _LostSession({required WalletSummary super.summary, this.leaves});

  /// Something the failed send changed that is not its payment, so nothing can be told.
  final TxEntry? leaves;

  @override
  Future<TxEntry> sendEpicbox({
    required BigInt amount,
    required BigInt minimumConfirmations,
    required String address,
    String? message,
    SendOptions? options,
  }) async {
    epicboxSends.add((amount: amount, to: address));
    if (leaves case final tx?) transactionsValue.add(tx);
    throw const WalletError(
      kind: WalletErrorKind.transportFailed,
      message: 'relay sent nothing in time',
    );
  }
}

/// A cancel that fails. With [finalizes], the reply came first: the payment is finished and
/// on its way to the network.
class _RaceSession extends FakeWalletSession {
  _RaceSession({required WalletSummary super.summary, required this.finalizes});

  final bool finalizes;

  @override
  Future<CancelOutcome> cancelTransaction({required int txId}) async {
    if (finalizes) {
      final i = transactionsValue.indexWhere((t) => t.id == txId);
      final tx = transactionsValue[i];
      transactionsValue[i] = fakeTx(
        id: tx.id,
        slateId: tx.slateId,
        kind: TxKind.sent,
        status: TxStatus.awaitingConfirmation,
        amountDebited: tx.amountDebited,
        fee: tx.fee,
        counterparty: tx.counterparty,
      );
    }
    throw const WalletError(
      kind: WalletErrorKind.invalidArgument,
      message: 'only a payment waiting for the recipient can be cancelled',
    );
  }
}

final WalletSummary _forty = WalletSummary(
  lastConfirmedHeight: BigInt.from(2499990),
  minimumConfirmations: BigInt.from(3),
  total: epic(50),
  spendable: epic(40),
  awaitingConfirmation: BigInt.zero,
  awaitingFinalization: BigInt.zero,
  immature: BigInt.zero,
  locked: BigInt.zero,
  validatedWithNode: true,
);

/// Sends that wait for [gate].
class _SlowSession extends FakeWalletSession {
  _SlowSession({required WalletSummary super.summary});

  final gate = Completer<void>();

  @override
  Future<TxEntry> sendEpicbox({
    required BigInt amount,
    required BigInt minimumConfirmations,
    required String address,
    String? message,
    SendOptions? options,
  }) async {
    await gate.future;
    return super.sendEpicbox(
      amount: amount,
      minimumConfirmations: minimumConfirmations,
      address: address,
      message: message,
      options: options,
    );
  }
}

class _Harness {
  _Harness({FakeWalletSession? session})
    : session = session ?? FakeWalletSession(summary: _forty) {
    allowPinCheck(this.session);
    service = _NodeService(session: this.session)
      ..slateInfos[this.session.responseSlate.json] = SlateInfo(
        slateId: this.session.sendSlate.slateId,
        amount: epic(1.5),
        fee: this.session.fee,
        stage: SlateStage.response,
      );
  }

  final FakeWalletSession session;

  late final _NodeService service;
  final relays = _Relays();
  RelayProbe probe = FakeRelayProbe();
  final files = FakeSlateFiles();

  /// The app's settings and the PIN; Outputs' strategy and Split change live here.
  final store = sendPinStore();

  Future<void> pump(
    WidgetTester tester, {
    double textScale = 1,
    bool reducedMotion = false,
    Brightness? brightness,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          walletServiceProvider.overrideWithValue(service),
          secretStoreProvider.overrideWithValue(store),
          slateFilesProvider.overrideWithValue(files),
          qrScannerProvider.overrideWithValue(FakeQrScanner(supported: true)),
          priceSourceProvider.overrideWithValue(_Price()),
          sessionProvider.overrideWith(() => _Open(session)),
          walletConfigProvider.overrideWith(_Mainnet.new),
          relayDirectoryProvider.overrideWithValue(relays),
          relayProbeProvider.overrideWithValue(probe),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: reducedMotion,
            ),
            child: AdvancedOptions(prefs: AdvancedPrefs.none, child: child!),
          ),
          home: SlotScaffold(
            appBar: AppBar(),
            body: SendView(onDone: () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> connect(WidgetTester tester) async {
    session.listenerEvents.add(
      const ListenerEvent(kind: ListenerEventKind.connected, message: 'a'),
    );
    await tester.pumpAndSettle();
  }
}

/// Screens are lazy lists: scrolls until [finder] is built.
Future<void> _reach(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
  }
  await tester.ensureVisible(finder);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _reach(tester, finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
  await answerPin(tester);
}

Future<void> _enter(WidgetTester tester, String label, String text) async {
  final field = sendField(label);
  await _reach(tester, field);
  await tester.enterText(field, text);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
}

/// The recipient step: [to] in the address field, then Continue to the amount.
Future<void> _recipient(WidgetTester tester, String to) async {
  await _enter(tester, 'To', to);
  await _tap(tester, continueButton());
}

/// Goes through the recipient and amount steps for [to] and opens the review.
/// [noteShown]: the address is one whose note field is already open (a service that needs one).
Future<void> _review(WidgetTester tester, String to, {String? note, bool noteShown = false}) async {
  await _recipient(tester, to);
  await _enter(tester, 'Amount (EPIC)', '1.5');
  if (note != null) {
    if (!noteShown) await _tap(tester, find.text(_l.sendAddNote));
    await _enter(tester, _l.sendNoteLabel, note);
  }
  await _tap(tester, continueButton());
}

Finder get _sendButton => find.widgetWithText(FilledButton, 'Send 1.5\u00a0EPIC');

Finder get _fileButton =>
    find.widgetWithText(FilledButton, _l.sendPayWithFile);

bool _enabled(WidgetTester tester, Finder button) =>
    tester.widget<ButtonStyleButton>(button).onPressed != null;


/// Scrolls Send's list until [finder] is built and in sight: the balance header above the
/// page leaves the rows under the review past a short phone's first page, and the list is
/// lazy, so a row out of sight is not in the tree at all.
Future<void> _reveal(WidgetTester tester, Finder finder, {double delta = 200}) =>
    tester.scrollUntilVisible(
  finder,
  delta,
  scrollable: find
      .descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable))
      .first,
);

class _Epicbox extends Notifier<shown.EpicboxState?> {
  @override
  shown.EpicboxState? build() => shown.EpicboxState.connecting;

  void set(shown.EpicboxState? to) => state = to;
}

class _Status extends WalletStatusNotifier {
  _Status(this.epicbox);
  final NotifierProvider<_Epicbox, shown.EpicboxState?> epicbox;

  @override
  shown.WalletStatus build() => (node: const shown.NodeStatus(shown.NodeState.online), epicbox: ref.watch(epicbox));
}

class _Listener extends ListenerNotifier {
  @override
  ListenerState build() => const ListenerState();
}

void main() {
  group('sendPreflight', () {
    const connected = CheckOutcome.passed;
    final healthy = AsyncData([_status(_bobRelay, healthy: true)]);

    test(
      'a node answer allows the send; no answer yet or a failure does not',
      () {
        for (final (node, outcome, canSend) in [
          (AsyncData(_tip), CheckOutcome.passed, true),
          (const AsyncLoading<NodeTip>(), CheckOutcome.running, false),
          (
            AsyncError<NodeTip>(TimeoutException('8 s'), StackTrace.empty),
            CheckOutcome.failed,
            false,
          ),
        ]) {
          final checks = sendPreflight(
            node: node,
            listener: connected,
            relays: healthy,
            relay: _bobRelay,
          );
          expect(checks.node, outcome);
          expect(checks.canSend, canSend);
          expect(checks.warns, isFalse);
        }
      },
    );

    test('a listener that is not connected warns without blocking; one that connects does not warn', () {
      for (final (listener, warns) in [(CheckOutcome.running, false), (CheckOutcome.failed, true)]) {
        final checks = sendPreflight(
          node: AsyncData(_tip),
          listener: listener,
          relays: healthy,
          relay: _bobRelay,
        );
        expect(checks.warns, warns);
        expect(checks.canSend, isTrue);
      }
    });

    test('the Epicbox check runs while it connects and fails only once the loss is known', () {
      final status = NotifierProvider<_Epicbox, shown.EpicboxState?>(_Epicbox.new);
      final container = ProviderContainer(
        overrides: [
          walletStatusProvider.overrideWith(() => _Status(status)),
          listenerProvider.overrideWith(_Listener.new),
        ],
      );
      addTearDown(container.dispose);
      container.listen(epicboxCheckProvider, (_, _) {});
      final seen = [
        for (final s in [shown.EpicboxState.connecting, shown.EpicboxState.online, shown.EpicboxState.connecting, shown.EpicboxState.offline, shown.EpicboxState.blocked, null])
          () {
            container.read(status.notifier).set(s);
            return container.read(epicboxCheckProvider);
          }(),
      ];
      const running = CheckOutcome.running, failed = CheckOutcome.failed;
      expect(seen, [running, connected, running, failed, failed, failed]);
    });

    test('the recipient relay: healthy passes, unhealthy warns', () {
      final up = sendPreflight(
        node: AsyncData(_tip),
        listener: connected,
        relays: healthy,
        relay: _bobRelay,
      );
      expect(up.relay, _bobRelay);
      expect(up.relayOutcome, CheckOutcome.passed);
      final down = sendPreflight(
        node: AsyncData(_tip),
        listener: connected,
        relays: AsyncData([_status(_bobRelay, healthy: false)]),
        relay: _bobRelay,
      );
      expect(down.relayOutcome, CheckOutcome.failed);
      expect(down.warns, isTrue);
      expect(down.canSend, isTrue);
      final loading = sendPreflight(
        node: AsyncData(_tip),
        listener: connected,
        relays: const AsyncLoading(),
        relay: _bobRelay,
      );
      expect(loading.relayOutcome, CheckOutcome.running);
      expect(loading.canSend, isTrue);
    });

    test('a relay the monitor does not list, or no monitor, is skipped without a probe', () {
      for (final (relays, relay) in [
        (
          AsyncData([
            _status(
              const EpicboxRelay(host: 'box.net.invalid'),
              healthy: false,
            ),
          ]),
          _bobRelay,
        ),
        (
          AsyncError<List<RelayStatus>>(StateError('down'), StackTrace.empty),
          _bobRelay,
        ),
        (healthy, null),
        // The same host on another port is another relay.
        (healthy, const EpicboxRelay(host: 'box.epic.invalid', port: 444)),
      ]) {
        final checks = sendPreflight(
          node: AsyncData(_tip),
          listener: connected,
          relays: relays,
          relay: relay,
        );
        expect(checks.relay, isNull);
        expect(checks.relayOutcome, isNull);
        expect(checks.warns, isFalse);
      }
    });

    test(
      'a relay the monitor does not list, or no monitor: the probe decides',
      () {
        for (final relays in [
          healthy,
          AsyncError<List<RelayStatus>>(StateError('down'), StackTrace.empty),
        ]) {
          const other = EpicboxRelay(host: 'relay.example.org');
          for (final (probe, outcome) in [
            (const AsyncLoading<bool>(), CheckOutcome.running),
            (const AsyncData(true), CheckOutcome.passed),
            (const AsyncData(false), CheckOutcome.failed),
            (
              AsyncError<bool>(StateError('x'), StackTrace.empty),
              CheckOutcome.failed,
            ),
          ]) {
            final checks = sendPreflight(
              node: AsyncData(_tip),
              listener: connected,
              relays: relays,
              relay: relays is AsyncError ? _bobRelay : other,
              probe: probe,
            );
            expect(checks.relayOutcome, outcome);
            expect(checks.canSend, isTrue);
          }
        }
        // The monitor's word stands where it lists the relay.
        final listed = sendPreflight(
          node: AsyncData(_tip),
          listener: connected,
          relays: AsyncData([_status(_bobRelay, healthy: false)]),
          relay: _bobRelay,
          probe: const AsyncData(true),
        );
        expect(listed.relayOutcome, CheckOutcome.failed);
      },
    );

    test(
      'the probe speaks ws to a loopback relay, as LEPIC does, else wss',
      () {
        for (final host in ['localhost', '127.0.0.1', '127.8.9.10', '::1']) {
          expect(
            relayProbeUri(EpicboxRelay(host: host, port: 3420)).scheme,
            'ws',
            reason: host,
          );
        }
        for (final host in ['box.epic.invalid', '128.0.0.1', '10.0.0.1']) {
          expect(
            relayProbeUri(EpicboxRelay(host: host)).scheme,
            'wss',
            reason: host,
          );
        }
        expect(
          relayProbeUri(
            const EpicboxRelay(host: 'relay.example.org', port: 8443),
          ).toString(),
          'wss://relay.example.org:8443',
        );
      },
    );

    test('recipientRelay reads the relay after the @', () {
      expect(recipientRelay(_bob), _bobRelay);
      expect(
        recipientRelay('${'d' * 52}@box.lab.invalid:443'),
        const EpicboxRelay(host: 'box.lab.invalid'),
      );
      expect(
        recipientRelay('${'d' * 52}@relay.example.org:8443'),
        const EpicboxRelay(host: 'relay.example.org', port: 8443),
      );
      expect(recipientRelay('d' * 52), isNull);
    });
  });

  group('file route', () {
    testWidgets('Pay with a file, with the file help', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      // One address field, and the way to a file under it.
      expect(sendTo(), findsOneWidget);

      await chooseWay(tester);
      expect(find.text(_l.sendFileTitle), findsOneWidget);
      expect(sendTo(), findsNothing);
      expect(find.text(_l.sendMakeFile), findsOneWidget);
      // A file carries the note as an address payment does.
      await _tap(tester, find.text(_l.sendAddNote));
      expect(find.widgetWithText(TextField, _l.sendNoteLabel), findsOneWidget);

      // The help loops its animation, so it never settles while open. Reaching the note scrolled
      // the step's header under the app bar: scroll back to the top first.
      await tester.drag(find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first, const Offset(0, 800));
      await tester.pumpAndSettle();
      await tester.tap(byTip(_l.sendHelp));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final help = tester.widget<FileExchangeHelp>(
        find.byType(FileExchangeHelp),
      );
      expect(help.role, FileExchangeRole.sender);
      Navigator.of(tester.element(find.byType(FileExchangeHelp))).pop();
      await tester.pumpAndSettle();

      await _tap(tester, byTip(_l.scanQrBack));
      expect(sendTo(), findsOneWidget);
    });

    testWidgets('round trip: make the file, finish with the reply', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await chooseWay(tester);
      await _enter(tester, 'Amount (EPIC)', '1.5');
      final tipsBefore = h.service.tipCalls;
      await _tap(tester, find.text(_l.sendMakeFile));
      expect(h.session.sentAmounts, [epic(1.5)]);
      // No review checks: nothing goes over a relay.
      expect(h.service.tipCalls, tipsBefore);
      // The tracker: made, waiting for the reply, then the network.
      expect(find.text(_l.sendPayByFile), findsOneWidget);
      expect(find.text(_l.phoneFilePayCard), findsOneWidget);
      expect(find.textContaining(_l.phoneStepPayFileSend), findsOneWidget);
      // The strip's step 2 and the row that opens the reply.
      expect(find.textContaining(_l.phoneStepPayFileReply), findsNWidgets(2));
      expect(find.textContaining('slate'), findsNothing);

      await _tap(tester, find.text(_l.sendCopyPasteInstead));
      await tester.enterText(
        find.descendant(
          of: find.byType(SlateInput),
          matching: find.byType(TextField),
        ),
        h.session.responseSlate.json,
      );
      await _tap(tester, find.text(_l.slateFinishPayment));
      expect(h.session.finalizedSlates, [h.session.responseSlate.json]);
      expect(find.text(_l.sendFileWaitingReply), findsNothing);
      expect(find.text(_l.txStepAccepted), findsOneWidget);
      expect(find.text(_l.txStepPosted), findsOneWidget);
      expect(find.byIcon(Icons.check), findsNWidgets(3));
      expect(find.widgetWithText(TextButton, _l.commonClose), findsOneWidget);
    });

    testWidgets('a fee that rose makes no file: the new one shows, and the next press makes it', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await chooseWay(tester);
      await _enter(tester, 'Amount (EPIC)', '1.5');
      final risen = h.session.builtFee = h.session.fee + BigInt.from(300000);
      await _tap(tester, find.text(_l.sendMakeFile));
      expect(h.session.sentAmounts, isEmpty);
      expect(h.files.shared, isEmpty);
      await _reveal(tester, find.textContaining('Not sent: the network fee'));
      expect(find.text(_l.errorFeeAboveMaximum(epicExact(_l, risen))), findsOneWidget);
      await _tap(tester, find.text(_l.sendMakeFile));
      expect(h.session.sentAmounts, [epic(1.5)]);
      expect(h.session.approvals.map((a) => a!.maxFee), [h.session.fee, risen]);
      expect(h.session.approvals.map((a) => a!.slateId).toSet(), hasLength(1));
    });

    testWidgets('a file send signs the note in and keeps it', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await chooseWay(tester);
      await _enter(tester, 'Amount (EPIC)', '1.5');
      await _tap(tester, find.text(_l.sendAddNote));
      await _enter(tester, _l.sendNoteLabel, ' For rent ');
      await _tap(tester, find.text(_l.sendMakeFile));
      expect(h.session.sentMessages, ['For rent']);
      expect(h.session.notes, {'s:${h.session.sendSlate.slateId}': 'For rent'});
    });

    testWidgets('a file send without a note signs none in', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      await chooseWay(tester);
      await _enter(tester, 'Amount (EPIC)', '1.5');
      await _tap(tester, find.text(_l.sendMakeFile));
      expect(h.session.sentMessages, [null]);
      expect(h.session.notes, isEmpty);
    });

    for (final step in ['recipient', 'amount', 'file', 'review']) {
      testWidgets('$step step: 48 dp targets and text scale 2', (tester) async {
        final handle = tester.ensureSemantics();
        final h = _Harness();
        h.relays.list = [_status(_bobRelay, healthy: false)];
        await h.pump(tester, textScale: 2);
        switch (step) {
          case 'amount':
            await _recipient(tester, _bob);
          case 'file':
            await chooseWay(tester);
          case 'review':
            await _review(tester, _bob);
        }
        expect(tester.takeException(), isNull);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }
  });

  group('review checks', () {
    testWidgets('all pass: no check line, and the send goes', (
      tester,
    ) async {
      final h = _Harness();
      h.relays.list = [_status(_bobRelay, healthy: true)];
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      // The phone's review has no "Ready to send" line (the frame shows none): Send itself says it.
      expect(find.text(_l.sendReady), findsNothing);
      expect(find.text(_l.commonRetry), findsNothing);
      expect(_fileButton, findsNothing);
      expect(_enabled(tester, _sendButton), isTrue);
      await _tap(tester, _sendButton);
      expect(h.session.epicboxSends.single.to, _bob);
    });

    // Audit DESK-41: a send whose result was unclear, typed again, made a second payment unsaid.
    for (final (name, to, amount, status, named) in [
      ('to the same recipient', _bob, 1.5, TxStatus.awaitingRecipient, true),
      ('to the same recipient, finished', _bob, 1.5, TxStatus.awaitingConfirmation, true),
      ('of another amount', _bob, 2, TxStatus.awaitingRecipient, false),
      ('to someone else', _carol, 1.5, TxStatus.awaitingRecipient, false),
      ('already confirmed', _bob, 1.5, TxStatus.confirmed, false),
    ]) {
      testWidgets('a payment of this amount $name: the review ${named ? 'names it' : 'says nothing'}, and Send still sends', (tester) async {
        final h = _Harness();
        h.relays.list = [_status(_bobRelay, healthy: true)];
        h.session.transactionsValue = [
          fakeTx(id: 41, slateId: 'open', kind: TxKind.sent, status: status, amountDebited: epic(amount) + epic(0.008), fee: epic(0.008), counterparty: to),
        ];
        await h.pump(tester);
        await h.connect(tester);
        await _review(tester, _bob);
        expect(find.text(_l.sendRepeatOpen), named ? findsOneWidget : findsNothing);
        if (named) {
          await _tap(tester, find.descendant(of: find.byKey(sendReviewRepeatKey), matching: find.text(_l.deskSendViewTx)));
          expect(tester.widget<TxDetailsScreen>(find.byType(TxDetailsScreen)).txKey, h.session.transactionsValue.single.key);
          tester.state<NavigatorState>(find.byType(Navigator).first).pop();
          await tester.pumpAndSettle();
        }
        await _tap(tester, _sendButton);
        expect(h.session.epicboxSends.single.to, _bob);
        expect(find.text(_l.sendRepeatOpen), findsNothing, reason: 'the payment just made is not its own repeat');
      });
    }

    testWidgets('the hint names no one for an address with no name', (tester) async {
      final h = _Harness();
      h.relays.list = [_status(_bobRelay, healthy: true)];
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      await _reach(tester, find.text(_l.phoneSendReviewHintOfflineNoName));
      // One offline hint, the one without a name ("The recipient’s wallet ...").
      expect(find.text(_l.phoneSendReviewHintOfflineNoName), findsOneWidget);
      expect(find.textContaining('wallet can be offline'), findsOneWidget);
    });

    testWidgets('the hint uses the name of a saved contact', (tester) async {
      final h = _Harness();
      h.relays.list = [_status(_bobRelay, healthy: true)];
      await h.session.saveContact(contact: Contact(id: '', name: 'Bob', address: _bob, note: null));
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      await _reach(tester, find.text(_l.phoneSendReviewHintOffline('Bob')));
      expect(find.text(_l.phoneSendReviewHintOffline('Bob')), findsOneWidget);
    });

    testWidgets(
      'the review shows the fee and the total, and the message as entered',
      (tester) async {
        final h = _Harness();
        h.relays.list = [_status(_bobRelay, healthy: true)];
        await h.pump(tester);
        await h.connect(tester);
        await _review(tester, _bob, note: 'For rent');
        expect(find.text(_l.sendStepReview), findsOneWidget);
        expect(find.text('1.5\u00a0EPIC'), findsOneWidget);
        expect(find.text(_l.sendNetworkFee), findsOneWidget);
        expect(find.text('0.008\u00a0EPIC'), findsOneWidget);
        expect(find.text(_l.sendReviewTotal), findsOneWidget);
        expect(find.text('1.508\u00a0EPIC'), findsOneWidget);
        // What stays: 40 spendable minus the total. The fake locks nothing beyond the total,
        // so no "until change confirms" line. It is under "More details".
        await _tap(tester, find.text(_l.phoneSendMoreDetails));
        expect(find.text(_l.sendBalanceAfter), findsOneWidget);
        expect(find.text('38.492\u00a0EPIC'), findsOneWidget);
        expect(find.text(_l.sendAvailableWhileConfirms), findsNothing);
        // The message is there as typed, with where it goes.
        final block = find.byKey(sendReviewMessageKey);
        expect(
          find.descendant(of: block, matching: find.text(_l.phoneSendNoteLabel)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: block, matching: find.text('For rent')),
          findsOneWidget,
        );
        expect(
          find.text(
            _l.sendReviewMessageKept,
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Goes through'), findsNothing);
      },
    );

    testWidgets('a long message wraps whole on the review', (tester) async {
      final h = _Harness();
      h.relays.list = [_status(_bobRelay, healthy: true)];
      await h.pump(tester);
      await h.connect(tester);
      final long = List.filled(8, 'Rent for the flat in March').join(' ');
      await _review(tester, _bob, note: long);
      expect(
        find.descendant(
          of: find.byKey(sendReviewMessageKey),
          matching: find.text(long),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('without a message the review has no Message row', (
      tester,
    ) async {
      final h = _Harness();
      h.relays.list = [_status(_bobRelay, healthy: true)];
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      expect(find.byKey(sendReviewMessageKey), findsNothing);
      expect(find.text('Message'), findsNothing);
      expect(find.textContaining('A copy is also kept'), findsNothing);
    });

    test(
      'Send, its review and the details name the message alike in every language',
      () {
        for (final locale in AppLocalizations.supportedLocales) {
          final l = lookupAppLocalizations(locale);
          final word = l.sendNoteLabel;
          expect(l.txDetailsYourMessage, word, reason: '$locale');
          expect(l.txDetailsMessageFromSender, word, reason: '$locale');
          // The copy Send keeps is the private note, never the message's name.
          expect(l.txDetailsPrivateNoteLabel, isNot(word), reason: '$locale');
          expect(l.txDetailsNoteLabel, l.txDetailsPrivateNoteLabel, reason: '$locale');
          expect(l.txDetailsNoteDialogTitle, l.txDetailsPrivateNoteLabel, reason: '$locale');
        }
      },
    );

    testWidgets(
      'an Epicbox send signs the message in and keeps it as the note',
      (tester) async {
        final h = _Harness();
        h.relays.list = [_status(_bobRelay, healthy: true)];
        await h.pump(tester);
        await h.connect(tester);
        await _review(tester, _bob, note: ' For rent ');
        await _tap(tester, _sendButton);
        expect(h.session.sentMessages, ['For rent']);
        expect(h.session.notes.values, ['For rent']);
      },
    );

    testWidgets('the checks run beside the fee, and each review asks again', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      final tips = h.service.tipCalls;
      expect(tips, greaterThanOrEqualTo(1));
      await _tap(tester, find.text(_l.sendReviewEdit));
      expect(sendAmount(), findsOneWidget);
      await _tap(tester, continueButton());
      expect(h.service.tipCalls, greaterThan(tips));
    });

    testWidgets('a node that does not answer blocks Send until it does', (
      tester,
    ) async {
      final h = _Harness();
      h.service.error = const WalletError(
        kind: WalletErrorKind.nodeUnreachable,
        message: 'refused',
      );
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      expect(find.text(_l.sendNodeDown), findsOneWidget);
      expect(find.byIcon(KitIcons.error), findsOneWidget);
      expect(_enabled(tester, _sendButton), isFalse);
      await tester.tap(_sendButton, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(h.session.epicboxSends, isEmpty);

      h.service.error = null;
      await _tap(tester, find.text(_l.commonRetry));
      // The phone's review has no "Ready to send" line (the frame shows none): Send itself says it.
      expect(find.text(_l.sendReady), findsNothing);
      expect(_enabled(tester, _sendButton), isTrue);
      await _tap(tester, _sendButton);
      expect(h.session.epicboxSends, hasLength(1));
    });

    testWidgets('a node silent for 8 s fails; Send waits meanwhile', (
      tester,
    ) async {
      final h = _Harness();
      h.service.pending = Completer<NodeTip>();
      await h.pump(tester);
      await h.connect(tester);
      await _recipient(tester, _bob);
      await _enter(tester, 'Amount (EPIC)', '1.5');
      await tester.tap(continueButton());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(_l.sendChecking), findsOneWidget);
      expect(_enabled(tester, _sendButton), isFalse);
      await tester.pump(const Duration(seconds: 7));
      expect(find.text(_l.sendChecking), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text(_l.sendNodeDown), findsOneWidget);
      expect(_enabled(tester, _sendButton), isFalse);
    });

    testWidgets('reduced motion shows a still icon while a check runs', (
      tester,
    ) async {
      final h = _Harness();
      h.service.pending = Completer<NodeTip>();
      await h.pump(tester, reducedMotion: true);
      await _recipient(tester, _bob);
      await _enter(tester, 'Amount (EPIC)', '1.5');
      await tester.tap(continueButton());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(_l.sendChecking), findsOneWidget);
      expect(find.byIcon(Icons.hourglass_empty), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      h.service.pending!.complete(_tip);
      await tester.pumpAndSettle();
      expect(find.textContaining('is not answering. The wallet keeps trying.'), findsNothing);
    });

    testWidgets('our listener not connected: a quiet line, and it sends', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester);
      await _review(tester, _bob);
      // Still connecting: nothing to say yet.
      expect(find.textContaining('is not answering. The wallet keeps trying.'), findsNothing);
      h.session.listenerEvents.add(const ListenerEvent(kind: ListenerEventKind.disconnected, message: ''));
      await tester.pump();
      await tester.pump(nodeSettle);
      await tester.pumpAndSettle();
      expect(find.textContaining('is not answering. The wallet keeps trying.'), findsOne);
      expect(_fileButton, findsNothing);
      expect(_enabled(tester, _sendButton), isTrue);
      await _tap(tester, _sendButton);
      expect(h.session.epicboxSends, hasLength(1));
    });

    testWidgets(
      'their relay down at the monitor offers the file, keeping amount and note',
      (tester) async {
        final h = _Harness();
        h.relays.list = [_status(_bobRelay, healthy: false)];
        await h.pump(tester);
        await h.connect(tester);
        await _review(tester, _bob, note: 'For rent');
        await _reveal(tester, find.text("The recipient’s Epicbox server (box.epic.invalid) is not answering."));
        expect(find.text("The recipient’s Epicbox server (box.epic.invalid) is not answering."), findsOneWidget);
        // Send keeps its place; the file is the link below it.
        expect(_enabled(tester, find.widgetWithText(FilledButton, _l.sendAnyway)), isTrue);
        expect(_fileButton, findsNothing);

        await _tap(tester, find.widgetWithText(TextButton, _l.sendPayWithFile));
        // The list kept its scroll from the review: the file step's title is back at the top.
        await _reveal(tester, find.text(_l.sendFileTitle), delta: -200);
        expect(find.text(_l.sendFileTitle), findsOneWidget);
        expect(
          tester
              .widget<TextField>(
                sendAmount(),
              )
              .controller!
              .text,
          '1.5',
        );
        expect(
          tester
              .widget<TextField>(find.widgetWithText(TextField, 'Message'))
              .controller!
              .text,
          'For rent',
        );
        await _tap(tester, find.text(_l.sendMakeFile));
        expect(h.session.sentAmounts, [epic(1.5)]);
        expect(h.session.sentMessages, ['For rent']);
        expect(h.session.epicboxSends, isEmpty);
      },
    );

    testWidgets('Send anyway goes over the relay all the same', (tester) async {
      final h = _Harness();
      h.relays.list = [_status(_bobRelay, healthy: false)];
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      await _tap(tester, find.text(_l.sendAnyway));
      expect(h.session.epicboxSends, hasLength(1));
    });

    testWidgets(
      'a send the relay refuses: cancel the stored payment, then pay by file',
      (tester) async {
        final h = _Harness();
        h.relays.list = [_status(_bobRelay, healthy: true)];
        h.session.sendError = const WalletError(
          kind: WalletErrorKind.transportFailed,
          message: 'relay sent nothing in time',
        );
        await h.pump(tester);
        await h.connect(tester);
        await _review(tester, _bob, note: 'For rent');
        await _tap(tester, _sendButton);
        // LEPIC stored it with its coins on hold; the review says so, in plain words.
        expect(h.session.transactionsValue, hasLength(1));
        expect(find.textContaining('relay sent nothing'), findsNothing);
        expect(byTip(_l.scanQrBack), findsNothing);
        // The message block above pushes the line down: scroll to it.
        final unreached = find.text(
          'The recipient’s Epicbox server (box.epic.invalid) could not be reached. Cancel the payment in Activity to free the coins.',
        );
        await tester.scrollUntilVisible(unreached, 100, scrollable: find.byType(Scrollable).last);
        expect(unreached, findsOneWidget);
        // No second payment: neither Send anyway nor a plain file offer.
        expect(find.text(_l.sendAnyway), findsNothing);
        expect(_fileButton, findsNothing);
        expect(_sendButton, findsNothing);

        await _tap(tester, find.text(_l.sendCancelAndFile));
        expect(h.session.cancelledTxIds, [
          h.session.transactionsValue.single.id,
        ]);
        // The file page opens at the top, not where the review was scrolled to.
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
        await tester.pumpAndSettle();
        expect(find.text(_l.sendFileTitle), findsOneWidget);
        expect(
          tester
              .widget<TextField>(
                sendAmount(),
              )
              .controller!
              .text,
          '1.5',
        );
        expect(
          tester
              .widget<TextField>(find.widgetWithText(TextField, _l.sendNoteLabel))
              .controller!
              .text,
          'For rent',
        );
        await _tap(tester, find.text(_l.sendMakeFile));
        expect(h.session.sentAmounts, [epic(1.5)]);
        expect(h.session.epicboxSends, hasLength(1));
      },
    );

    testWidgets(
      'after Max, the cancel frees the coins and the file takes all again',
      (tester) async {
        final h = _Harness();
        h.relays.list = [_status(_bobRelay, healthy: true)];
        h.session.sendError = const WalletError(
          kind: WalletErrorKind.transportFailed,
          message: 'relay sent nothing in time',
        );
        await h.pump(tester);
        await h.connect(tester);
        await _recipient(tester, _bob);
        await _tap(tester, find.text(_l.sendMax));
        await _tap(tester, continueButton());
        await _tap(
          tester,
          find.widgetWithText(FilledButton, 'Send 39.992\u00a0EPIC'),
        );
        await _tap(tester, find.text(_l.sendCancelAndFile));
        expect(
          tester
              .widget<TextField>(
                sendAmount(),
              )
              .controller!
              .text,
          '39.992',
        );
        await _tap(tester, find.text(_l.sendMakeFile));
        expect(find.byType(ErrorText), findsNothing);
        expect(h.session.sentAmounts, [epic(39.992)]);
      },
    );

    testWidgets('a refused send that stored nothing offers the file', (
      tester,
    ) async {
      final h = _Harness(session: _LostSession(summary: _forty));
      h.relays.list = [_status(_bobRelay, healthy: true)];
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      await _tap(tester, _sendButton);
      // Balance and payments as before: nothing is held, so a file cannot pay twice.
      expect(find.text("The recipient’s Epicbox server (box.epic.invalid) is not answering."), findsOneWidget);
      expect(find.text(_l.sendCancelAndFile), findsNothing);
      expect(find.text(_l.sendAnyway), findsNothing);
      expect(_sendButton, findsNothing);
      await _tap(tester, _fileButton);
      await _tap(tester, find.text(_l.sendMakeFile));
      expect(h.session.epicboxSends, hasLength(1));
      expect(h.session.sentAmounts, [epic(1.5)]);
    });

    testWidgets("a send this wallet's own mailbox refuses names that mailbox and the wait it asked for", (tester) async {
      final h = _Harness();
      h.relays.list = [_status(_bobRelay, healthy: true)];
      h.session.sendError = const WalletError(
        kind: WalletErrorKind.transportFailed,
        message: 'send failed: mailbox my.box.invalid:443 refused the post: Rate limit exceeded; retry in 20 s',
        retryAfterSecs: 20,
        refusal: PostRefusal(mailbox: 'my.box.invalid'),
      );
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      await _tap(tester, _sendButton);
      final refused = find.text(
        'The mailbox my.box.invalid refused it. Cancel it in Activity to free the coins.\n'
        'The server asked to wait 20 seconds before the next try.',
      );
      await tester.scrollUntilVisible(refused, 100, scrollable: find.byType(Scrollable).last);
      expect(refused, findsOneWidget);
      expect(find.textContaining('box.epic.invalid) refused'), findsNothing);
      expect(find.textContaining('Rate limit'), findsNothing);
      expect(find.text(_l.sendCancelAndFile), findsOneWidget);
    });

    testWidgets('a failed send to a known service offers no file: cancel it or leave it', (tester) async {
      useSampleServices();
      final exchange = '${'d' * 52}@$sampleRelay';
      final h = _Harness();
      h.relays.list = [_status(const EpicboxRelay(host: sampleRelay), healthy: true)];
      h.session.sendError = const WalletError(kind: WalletErrorKind.transportFailed, message: 'relay sent nothing in time');
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, exchange, note: 'memo 123', noteShown: true);
      await _tap(tester, _sendButton);
      expect(h.session.transactionsValue, hasLength(1));
      expect(find.text(_l.sendCancelAndFile), findsNothing);
      expect(_fileButton, findsNothing);
      expect(find.text(_l.sendAnyway), findsNothing);
      expect(_sendButton, findsNothing);
      expect(find.text(_l.sendLeaveIt), findsOneWidget);
      await _tap(tester, find.byKey(sendCancelPaymentKey));
      expect(h.session.cancelledTxIds, [h.session.transactionsValue.single.id]);
      expect(find.text(_l.sendFileTitle), findsNothing);
    });

    testWidgets('a send to a known service that stored nothing offers no file', (tester) async {
      useSampleServices();
      final exchange = '${'d' * 52}@$sampleRelay';
      final h = _Harness(session: _LostSession(summary: _forty));
      h.relays.list = [_status(const EpicboxRelay(host: sampleRelay), healthy: true)];
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, exchange, note: 'memo 123', noteShown: true);
      await _tap(tester, _sendButton);
      expect(find.text('The recipient’s Epicbox server ($sampleRelay) is not answering.'), findsOneWidget);
      expect(_fileButton, findsNothing);
      expect(find.text(_l.sendCancelAndFile), findsNothing);
      expect(find.widgetWithText(FilledButton, _l.commonDone), findsOneWidget);
    });

    testWidgets(
      'a refused send that changed something else says so, sends no more',
      (tester) async {
        final h = _Harness(
          session: _LostSession(
            summary: _forty,
            leaves: fakeTx(
              id: 9,
              slateId: 'other',
              kind: TxKind.sent,
              status: TxStatus.awaitingRecipient,
              amountDebited: epic(3),
              counterparty: _carol,
            ),
          ),
        );
        h.relays.list = [_status(_bobRelay, healthy: true)];
        await h.pump(tester);
        await h.connect(tester);
        await _review(tester, _bob);
        await _tap(tester, _sendButton);
        expect(
          find.text(
            "The recipient’s Epicbox server (box.epic.invalid) could not be reached. Check Activity before sending again.",
          ),
          findsOneWidget,
        );
        expect(_fileButton, findsNothing);
        expect(find.text(_l.sendCancelAndFile), findsNothing);
        expect(_sendButton, findsNothing);
        await _tap(tester, find.widgetWithText(FilledButton, _l.commonDone));
        expect(h.session.epicboxSends, hasLength(1));
        expect(h.session.sentAmounts, isEmpty);
      },
    );

    testWidgets('a cancel that loses to their reply shows the tracker', (
      tester,
    ) async {
      final race = _RaceSession(summary: _forty, finalizes: true);
      race.sendError = const WalletError(
        kind: WalletErrorKind.transportFailed,
        message: 'relay sent nothing in time',
      );
      final h = _Harness(session: race);
      h.relays.list = [_status(_bobRelay, healthy: true)];
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      await _tap(tester, _sendButton);
      await _tap(tester, find.text(_l.sendCancelAndFile));
      // Their wallet answered first: the payment is going ahead.
      expect(find.text(_l.sendFileTitle), findsNothing);
      expect(find.text(_l.phoneProgNetwork), findsOneWidget);
      expect(h.session.sentAmounts, isEmpty);
    });

    testWidgets('a cancel that fails otherwise shows the error, then Done', (
      tester,
    ) async {
      final race = _RaceSession(summary: _forty, finalizes: false);
      race.sendError = const WalletError(
        kind: WalletErrorKind.transportFailed,
        message: 'relay sent nothing in time',
      );
      final h = _Harness(session: race);
      h.relays.list = [_status(_bobRelay, healthy: true)];
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      await _tap(tester, _sendButton);
      await _tap(tester, find.text(_l.sendCancelAndFile));
      // The error ends the list, below the fold when the bottom area is tall.
      await _reach(tester, find.byType(ErrorText));
      expect(find.byType(ErrorText), findsOneWidget);
      expect(find.text(_l.sendCancelAndFile), findsNothing);
      expect(find.text(_l.sendLeaveIt), findsNothing);
      expect(find.text(_l.sendFileTitle), findsNothing);
      await _tap(tester, find.widgetWithText(FilledButton, _l.commonDone));
      expect(h.session.sentAmounts, isEmpty);
    });

    testWidgets('a recipient handed over while a refused send is held waits', (
      tester,
    ) async {
      final h = _Harness();
      h.relays.list = [_status(_bobRelay, healthy: true)];
      h.session.sendError = const WalletError(
        kind: WalletErrorKind.transportFailed,
        message: 'relay sent nothing in time',
      );
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      await _tap(tester, _sendButton);
      ProviderScope.containerOf(tester.element(find.byType(SendView)))
          .read(sendRecipientProvider.notifier)
          .hand(_carol);
      await tester.pumpAndSettle();
      // Still the held payment, with no way to a second send.
      expect(find.text(_l.sendCancelAndFile), findsOneWidget);
      expect(h.session.epicboxSends, hasLength(1));
    });

    testWidgets('a fee that rose since the review sends nothing: the new one shows, and the next press sends it once', (tester) async {
      final h = _Harness();
      h.relays.list = [_status(_bobRelay, healthy: true)];
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      final risen = h.session.builtFee = h.session.fee + BigInt.from(300000);
      await _tap(tester, _sendButton);
      expect(h.session.epicboxSends, isEmpty);
      await _reveal(tester, find.textContaining('Not sent: the network fee'));
      expect(find.text(_l.errorFeeAboveMaximum(epicExact(_l, risen))), findsOneWidget);
      await _tap(tester, _sendButton);
      expect(h.session.epicboxSends, hasLength(1));
      final [refused, sent] = h.session.approvals;
      expect(refused!.maxFee, h.session.fee);
      expect(sent!.maxFee, risen);
      expect(sent.slateId, refused.slateId, reason: 'one payment, approved again');
    });

    testWidgets('a payment an earlier press made: no second Send and no cancel, the way to Activity', (tester) async {
      final h = _Harness();
      h.relays.list = [_status(_bobRelay, healthy: true)];
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      h.session.sendError = const WalletError(kind: WalletErrorKind.slateIdTaken, message: 'taken', txId: 7);
      await _tap(tester, _sendButton);
      await _reveal(tester, find.byKey(sendMadeAlreadyKey));
      expect(find.text(_l.errorPaymentMadeAlready), findsOneWidget);
      expect(_sendButton, findsNothing);
      expect(_fileButton, findsNothing);
      expect(find.byKey(sendTryAgainKey), findsNothing);
      expect(find.byKey(sendCancelPaymentKey), findsNothing);
      expect(h.session.cancelledTxIds, isEmpty);
    });

    testWidgets('Review shows that it is sending, and Back waits', (
      tester,
    ) async {
      final slow = _SlowSession(summary: _forty);
      final h = _Harness(session: slow);
      h.relays.list = [_status(_bobRelay, healthy: true)];
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      await tester.tap(_sendButton);
      await tester.pumpAndSettle();
      await answerPin(tester, settle: false);
      await tester.pump(const Duration(milliseconds: 300));
      // The PIN sheet stays open and says it, with the hexagon and no round spinner.
      final line = find.descendant(of: find.byType(SendingLine), matching: find.text(_l.sendSending));
      expect(line, findsOneWidget);
      // The dim does not close the sheet while it sends.
      await tester.tapAt(const Offset(10, 90));
      await tester.pump();
      expect(line, findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      slow.gate.complete();
      await tester.pumpAndSettle();
      expect(find.text(_l.phoneProgWaitingAnswer), findsOneWidget);
    });

    testWidgets('other send errors stay in words, without the file offer', (
      tester,
    ) async {
      final h = _Harness();
      h.session.sendError = const WalletError(
        kind: WalletErrorKind.notEnoughFunds,
        message: 'not enough funds',
      );
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      await _tap(tester, _sendButton);
      await _reveal(tester, find.textContaining(_l.deskInvPayerShort));
      expect(find.textContaining(_l.deskInvPayerShort), findsOneWidget);
      expect(_fileButton, findsNothing);
    });

    testWidgets('a relay the monitor lists is not probed', (tester) async {
      final h = _Harness();
      final probe = FakeRelayProbe(answer: false);
      h.probe = probe;
      h.relays.list = [_status(_bobRelay, healthy: true)];
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      // The phone's review has no "Ready to send" line (the frame shows none): Send itself says it.
      expect(find.text(_l.sendReady), findsNothing);
      expect(probe.probed, isEmpty);
    });

    testWidgets('an unlisted relay is probed: it answers', (tester) async {
      final h = _Harness();
      final probe = FakeRelayProbe();
      h.probe = probe;
      h.relays.list = [_status(_bobRelay, healthy: false)];
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _carol);
      expect(probe.probed, [const EpicboxRelay(host: 'relay.example.org')]);
      // The phone's review has no "Ready to send" line (the frame shows none): Send itself says it.
      expect(find.text(_l.sendReady), findsNothing);
      expect(_fileButton, findsNothing);
      expect(_enabled(tester, _sendButton), isTrue);
      // Any server may be paid: one the app does not list raises no notice.
      expect(find.byType(InlineNotice), findsNothing);
    });

    testWidgets(
      'an unlisted relay that does not answer offers the file below Send',
      (tester) async {
        final h = _Harness();
        h.probe = FakeRelayProbe(answer: false);
        await h.pump(tester);
        await h.connect(tester);
        await _review(tester, _carol);
        expect(find.text("The recipient’s Epicbox server (relay.example.org) is not answering."), findsOneWidget);
        expect(_enabled(tester, find.widgetWithText(FilledButton, _l.sendAnyway)), isTrue);
        expect(_fileButton, findsNothing);
        await _tap(tester, find.widgetWithText(TextButton, _l.sendPayWithFile));
        // The list kept its scroll from the review: the file step's title is back at the top.
        await _reveal(tester, find.text(_l.sendFileTitle), delta: -200);
        expect(find.text(_l.sendFileTitle), findsOneWidget);
        expect(h.session.epicboxSends, isEmpty);
      },
    );

    testWidgets('a running relay check does not hold Send', (
      tester,
    ) async {
      final h = _Harness();
      final probe = _PendingProbe();
      h.probe = probe;
      await h.pump(tester);
      await h.connect(tester);
      await _recipient(tester, _carol);
      await _enter(tester, 'Amount (EPIC)', '1.5');
      await tester.tap(continueButton());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(_l.sendChecking), findsNothing);
      expect(_enabled(tester, _sendButton), isTrue);
      await _tap(tester, _sendButton);
      expect(h.session.epicboxSends, hasLength(1));
      probe.answer.complete(true);
      await tester.pumpAndSettle();
    });

    testWidgets('a relay check that fails late leaves Send where it was', (
      tester,
    ) async {
      final h = _Harness();
      final probe = _PendingProbe();
      h.probe = probe;
      await h.pump(tester);
      await h.connect(tester);
      await _recipient(tester, _carol);
      await _enter(tester, 'Amount (EPIC)', '1.5');
      await tester.tap(continueButton());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final at = tester.getCenter(_sendButton);
      probe.answer.complete(false);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.widgetWithText(FilledButton, _l.sendAnyway)).contains(at), isTrue);
      await tester.tapAt(at);
      await tester.pumpAndSettle();
      await answerPin(tester);
      expect(h.session.epicboxSends, hasLength(1));
    });

    testWidgets('no monitor answer: the relay itself is probed', (
      tester,
    ) async {
      final h = _Harness();
      final probe = FakeRelayProbe(answer: false);
      h.probe = probe;
      h.relays.error = StateError('monitor down');
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      expect(probe.probed, [_bobRelay]);
      expect(find.text("The recipient’s Epicbox server (box.epic.invalid) is not answering."), findsOneWidget);
    });
  });

  // The Outputs settings reach the phone's send; strategy All always has one change output.
  group('Outputs settings', () {
    WalletOutput out(String c, num value) => WalletOutput(
      commitment: c * 66,
      value: epic(value),
      status: WalletOutputStatus.unspent,
      category: OutputCategory.spendable,
      isCoinbase: false,
      height: BigInt.from(2499000),
      lockHeight: BigInt.zero,
      confirmations: BigInt.from(10),
    );

    /// Sends 1.5\u00a0EPIC to Bob from a wallet of two outputs (30 and 10.0\u00a0EPIC) with the strategy
    /// and Split change set on Outputs; returns the harness after the send.
    Future<_Harness> send(
      WidgetTester tester, {
      required String strategy,
      required bool splitChange,
      void Function(_Harness h)? atReview,
    }) async {
      final h = _Harness();
      h.session.outputsValue = [out('a', 30), out('b', 10)];
      h.store.values['app.send_strategy'] = strategy;
      h.store.values['app.split_change'] = '$splitChange';
      h.relays.list = [_status(_bobRelay, healthy: true)];
      await h.pump(tester);
      await h.connect(tester);
      await _review(tester, _bob);
      atReview?.call(h);
      await _tap(tester, _sendButton);
      expect(h.session.epicboxSends.single.to, _bob);
      return h;
    }

    testWidgets('All with Split change on: one change output, and the review says so', (
      tester,
    ) async {
      final l = lookupAppLocalizations(const Locale('en'));
      final h = await send(
        tester,
        strategy: 'all',
        splitChange: true,
        atReview: (_) {
          expect(find.byKey(sendUsesAllOutputsKey), findsOneWidget);
          expect(find.text(l.sendUsesAllOutputs(2)), findsOneWidget);
          expect(find.text('Uses all 2 outputs · change 1 output'), findsOneWidget);
        },
      );
      const one = SendOptions(strategy: SelectionStrategy.all);
      expect(h.session.estimateOptions.toSet(), {one});
      expect(h.session.sentOptions.single, one);
    });

    testWidgets('Smallest with Split change on splits the change when few outputs stay', (
      tester,
    ) async {
      final h = await send(
        tester,
        strategy: 'smallest',
        splitChange: true,
        atReview: (_) => expect(find.byKey(sendUsesAllOutputsKey), findsNothing),
      );
      // The 10.0\u00a0EPIC output pays; one output stays, so 8.49\u00a0EPIC of change comes back in 3.
      expect(
        h.session.sentOptions.single,
        const SendOptions(strategy: SelectionStrategy.smallest, changeOutputs: 3),
      );
    });

    testWidgets('Split change off keeps one change output', (tester) async {
      final h = await send(tester, strategy: 'smallest', splitChange: false);
      expect(h.session.sentOptions.single, const SendOptions());
    });
  });
}
