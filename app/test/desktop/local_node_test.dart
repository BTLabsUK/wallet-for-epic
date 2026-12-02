// SPDX-License-Identifier: Apache-2.0
// The local node panel: a fake state stream through starting → headers →
// chain state download → kernels → blocks → synced, asserting the word, the stage line, the
// overall %, the step strip and the rail line; then stalled, each failure, stopped; the Ask
// dialog once and never again; Change… under While syncing; Delete's typed confirm; Reuse's
// candidates; nothing starts the node without Start.
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/desktop/data/desk_node.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/app/service_rows.dart' show nodeRailItem;
import 'package:epic_wallet/src/desktop/app/status_popover.dart' show graceRailItems;
import 'package:epic_wallet/src/desktop/data/node_view.dart';
import 'package:epic_wallet/src/desktop/screens/settings/local_node.dart';
import 'package:epic_wallet/src/desktop/screens/settings/local_node_dialogs.dart';
import 'package:epic_wallet/src/desktop/screens/settings/prefs.dart';
import 'package:epic_wallet/src/desktop/screens/settings/settings_frame.dart' show SettingsColumn;
import 'package:epic_wallet/src/desktop/screens/settings/settings_node.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

void main() {
  late MockDeskNode node;
  late ProviderContainer container;

  setUp(() {
    node = MockDeskNode();
    fallbackAskedThisSession = false;
    container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero)), deskNodeProvider.overrideWithValue(node)]);
  });

  tearDown(() => container.dispose());

  /// Settings › Node with the local node in use.
  Future<void> show(WidgetTester tester, {FallbackChoice choice = const FallbackChoice.unasked(), LocalNodeState? state}) async {
    tester.view.physicalSize = const Size(1280, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (state != null) node.show(state);
    await node.setFallbackChoice(choice);
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    container.read(settingsPrefsProvider.notifier).set(container.read(settingsPrefsProvider).copyWith(builtin: true));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        // As the app lays it out: the Settings column, then the page.
        child: MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          home: const Scaffold(
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [SettingsColumn(route: DeskRoute.settingsNode), Expanded(child: SettingsNodeScreen())],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> end(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  /// A syncing node's status dot pulses for as long as it syncs, so pumpAndSettle never ends:
  /// dialogs get a fixed time to open and close instead.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> step(WidgetTester tester, LocalNodeState s) async {
    node.show(s);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  String headText(WidgetTester tester) => tester.widget<EStatusGlyph>(find.byType(EStatusGlyph).last).state.name;

  testWidgets('a notice that goes away eases out with its own words, not an empty box', (tester) async {
    await show(tester, choice: const FallbackChoice(FallbackConsent.accepted), state: mockLocalNode(LocalNodePhase.error, failure: NodeFailure.diskLow));
    expect(find.text(_l.deskSetLnodeDiskLow), findsOneWidget);
    node.show(mockLocalNode(LocalNodePhase.synced));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(_l.deskSetLnodeDiskLow), findsOneWidget, reason: 'still the child while it closes');
    await end(tester);
  });

  testWidgets('an unknown amount shows the still, empty track; a panel under 150 u lays out', (tester) async {
    node.show(mockLocalNode(LocalNodePhase.starting));
    await node.setFallbackChoice(const FallbackChoice(FallbackConsent.accepted));
    for (final width in [900.0, 140.0]) {
      // Rows overflow at 140 (the page is never that narrow); what matters is no thrown clamp.
      final errors = <Object>[];
      final was = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(d.exception);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: buildDeskTheme(Brightness.dark),
            home: MediaQuery(
              data: const MediaQueryData(disableAnimations: true, size: Size(1280, 900)),
              child: Scaffold(
                body: SingleChildScrollView(child: Align(alignment: Alignment.topLeft, child: SizedBox(width: width, child: const LocalNodePanel()))),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      FlutterError.onError = was;
      expect(errors.whereType<ArgumentError>(), isEmpty);
      if (width > 200) expect(errors, isEmpty);
      if (width > 200) expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 0, reason: 'no sweep');
    }
    await end(tester);
  });

  testWidgets('starting → headers → download → kernels → blocks → synced: word, stage line, %, strip, rail line', (tester) async {
    await show(tester, choice: const FallbackChoice(FallbackConsent.accepted), state: mockLocalNode(LocalNodePhase.starting));
    expect(find.textContaining(_l.deskSetNodeRowStarting, findRichText: true), findsWidgets);
    expect(find.textContaining(_l.deskSetLnodeWaitingPeers, findRichText: true), findsOneWidget);
    expect(find.text(_l.deskNodeLineWaiting), findsOneWidget);
    expect(tester.widget<StageStrip>(find.byType(StageStrip)).step, isNull);

    final steps = <(LocalNodeState, String, int, String, String)>[
      (mockLocalNode(LocalNodePhase.syncing, overall: 0.12, done: 1480200, total: 3764975, eta: const Duration(hours: 3)), 'Headers · 1,480,200 of 3,764,975', 0, '12%', 'epic.invalid\u00A0· 12%'),
      (mockLocalNode(LocalNodePhase.syncing, stage: SyncStage.chainStateDownload, overall: 0.46, done: 1900000000, total: 4100000000, eta: const Duration(minutes: 40)), 'Chain state · 1.9 of 4.1 GB', 1, '46%', 'epic.invalid\u00A0· 46%'),
      (mockLocalNode(LocalNodePhase.syncing, stage: SyncStage.chainStateKernels, overall: 0.7, done: 2100000, total: 3400000), 'Checking the chain · 2.1 of 3.4 million', 1, '70%', 'epic.invalid\u00A0· 70%'),
      (mockLocalNode(LocalNodePhase.syncing, stage: SyncStage.blocks, overall: 0.96, done: 3702100, total: 3764975, eta: const Duration(minutes: 12)), 'Blocks · 3,702,100 of 3,764,975', 2, '96%', 'epic.invalid\u00A0· 96%'),
    ];
    for (final (s, line, strip, right, rail) in steps) {
      await step(tester, s);
      expect(find.textContaining('Syncing', findRichText: true), findsWidgets, reason: line);
      expect(find.text(line), findsOneWidget, reason: line);
      expect(find.text(right), findsWidgets, reason: line);
      expect(tester.widget<StageStrip>(find.byType(StageStrip)).step, strip, reason: line);
      expect(find.textContaining('using node.epic.invalid meanwhile', findRichText: true), findsOneWidget, reason: line);
      expect(localNodeView(englishStrings, s, fallbackUrl: defaultFallbackNodeUrl).second, rail, reason: line);
      expect(tester.takeException(), isNull, reason: line);
    }

    await step(tester, mockLocalNode(LocalNodePhase.synced));
    expect(find.textContaining(_l.deskSetFrameNodeSynced, findRichText: true), findsWidgets);
    expect(find.textContaining('3,764,975\u00A0· at tip', findRichText: true), findsOneWidget);
    expect(find.byType(StageStrip), findsNothing);
    expect(find.text('Peers'), findsWidgets, reason: 'the tiles');
    expect(localNodeView(englishStrings, mockLocalNode(LocalNodePhase.synced)).second, 'Local node');
    expect(find.text(_l.deskSetLnodeStop), findsOneWidget);
    expect(find.text(_l.deskSetLnodeRestart), findsOneWidget);
    await end(tester);
  });

  testWidgets('syncing without the fallback: the info notice offers the public node; stalled, each failure, stopped', (tester) async {
    await show(tester, choice: const FallbackChoice(FallbackConsent.declined), state: mockLocalNode(LocalNodePhase.syncing, overall: 0.12));
    expect(find.text(_l.deskSetLnodeNothingUntilSynced), findsOneWidget);
    expect(find.text('Use node.epic.invalid meanwhile'), findsOneWidget);

    await step(tester, mockLocalNode(LocalNodePhase.error, stalled: true));
    expect(find.textContaining(_l.deskSetNodeRowStalled, findRichText: true), findsWidgets);
    expect(find.text(_l.deskSetLnodeNoProgress), findsOneWidget);
    expect(headText(tester), 'risk');

    final failures = <NodeFailure, String>{
      NodeFailure.portInUse: 'Port 3413 is in use by another program.',
      NodeFailure.diskLow: 'Less than 2 GB free on this volume.',
      NodeFailure.binaryMissing: 'The node program is missing from this installation.',
      NodeFailure.exited: 'The node stopped by itself.',
    };
    for (final e in failures.entries) {
      await step(tester, mockLocalNode(LocalNodePhase.error, failure: e.key, reason: e.key == NodeFailure.exited ? 'exit code 101' : null));
      expect(find.textContaining(_l.deskSetNodeRowFailed, findRichText: true), findsWidgets, reason: e.key.name);
      expect(find.text(e.value), findsOneWidget, reason: e.key.name);
      expect(find.text(_l.deskSetLnodeStart), e.key == NodeFailure.binaryMissing ? findsNothing : findsOneWidget, reason: e.key.name);
      expect(find.byType(StageStrip), findsNothing, reason: e.key.name);
    }
    expect(find.textContaining('(exit code 101)', findRichText: true), findsOneWidget);

    await step(tester, mockLocalNode(LocalNodePhase.stopped));
    expect(find.textContaining(_l.deskSetNodeRowStopped, findRichText: true), findsWidgets);
    expect(find.textContaining(_l.deskSetLnodeNothingUntilRuns, findRichText: true), findsOneWidget);
    expect(find.text(_l.deskSetLnodeStart), findsOneWidget);
    expect(find.textContaining('stopped 14:02'), findsOneWidget);
    expect(node.calls.where((c) => c == 'start'), isEmpty, reason: 'nothing starts the node by itself');
    await end(tester);
  });

  testWidgets('the Ask dialog shows once when syncing starts unasked; its title names the fallback; never again after an answer', (tester) async {
    await show(tester, state: mockLocalNode(LocalNodePhase.stopped));
    expect(find.text('Use node.epic.invalid until the local node is synced?'), findsNothing);
    await step(tester, mockLocalNode(LocalNodePhase.syncing, overall: 0.1));
    await settle(tester);
    expect(find.text('Use node.epic.invalid until the local node is synced?'), findsOneWidget);
    await tester.tap(find.text('Use node.epic.invalid'));
    await settle(tester);
    expect(find.byType(EDialog), findsNothing);
    expect(node.calls, contains('fallback accepted $defaultFallbackNodeUrl'));
    await step(tester, mockLocalNode(LocalNodePhase.stopped));
    await step(tester, mockLocalNode(LocalNodePhase.syncing, overall: 0.2));
    await settle(tester);
    expect(find.byType(EDialog), findsNothing, reason: 'asked once');
    await end(tester);
  });

  testWidgets('flipping the While syncing switch answers an unasked state, so the dialog never shows', (tester) async {
    await show(tester, state: mockLocalNode(LocalNodePhase.stopped));
    await tester.tap(find.bySemanticsLabel('Use node.epic.invalid while syncing'));
    await tester.pump();
    expect(node.calls.last, startsWith('fallback accepted'));
    await step(tester, mockLocalNode(LocalNodePhase.syncing, overall: 0.1));
    await settle(tester);
    expect(find.byType(EDialog), findsNothing);
    await end(tester);
  });

  testWidgets('Change… under While syncing changes the row text, the detail and the rail line', (tester) async {
    await show(tester, choice: const FallbackChoice(FallbackConsent.accepted), state: mockLocalNode(LocalNodePhase.syncing, overall: 0.12));
    expect(find.text('Use node.epic.invalid until the local node is synced'), findsOneWidget);
    // Three Change… buttons: Ports, While syncing, Data folder.
    await tester.tap(find.text(_l.deskSetLnodeChange).at(1));
    await settle(tester);
    expect(find.text(_l.deskSetLndPickTitle), findsOneWidget);
    expect(find.descendant(of: find.byType(EDialog), matching: find.text('Local node')), findsNothing, reason: 'no This computer group in the fallback list');
    await tester.tap(find.text('node.lab.invalid'));
    await settle(tester);
    expect(find.text('Use node.lab.invalid until the local node is synced'), findsOneWidget);
    expect(find.textContaining('using node.lab.invalid meanwhile', findRichText: true), findsOneWidget);
    expect(localNodeView(englishStrings, node.state, fallbackUrl: 'https://node.lab.invalid').second, 'lab.invalid\u00A0· 12%');
    await end(tester);
  });

  testWidgets('Delete chain data enables only on exactly "delete"; then stops and deletes', (tester) async {
    await show(tester, choice: const FallbackChoice(FallbackConsent.accepted), state: mockLocalNode(LocalNodePhase.synced));
    await tester.tap(find.text(_l.deskSetLnodeDelete));
    await tester.pumpAndSettle();
    expect(find.text(_l.deskSetLndDeleteQuestion), findsOneWidget);
    expect(find.textContaining('Removes 5.2 GB from'), findsOneWidget);
    final button = find.widgetWithText(EButton, _l.deskSetLndDeleteTitle);
    expect(tester.widget<EButton>(button).onPressed, isNull);
    await tester.enterText(find.descendant(of: find.byType(EDialog), matching: find.byType(EditableText)), 'Delete');
    await tester.pump();
    expect(tester.widget<EButton>(button).onPressed, isNull, reason: 'case-sensitive');
    await tester.enterText(find.descendant(of: find.byType(EDialog), matching: find.byType(EditableText)), ' delete ');
    await tester.pump();
    expect(tester.widget<EButton>(button).onPressed, isNotNull, reason: 'trimmed');
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(node.calls, containsAllInOrder(['stop', 'delete']));
    expect(find.text(_l.deskSetLndDeleted), findsOneWidget);
    await end(tester);
  });

  testWidgets('a pointed folder: Delete is off with the sub-text', (tester) async {
    await show(tester, choice: const FallbackChoice(FallbackConsent.accepted), state: mockLocalNode(LocalNodePhase.synced, origin: ChainDataOrigin.pointed));
    expect(tester.widget<EButton>(find.widgetWithText(EButton, _l.deskSetLnodeDelete)).onPressed, isNull);
    expect(find.text(_l.deskSetLnodeChainPointed), findsOneWidget);
    await end(tester);
  });

  testWidgets('Reuse lists the candidates, disables the one in use, and points the node at the pick', (tester) async {
    await show(tester, choice: const FallbackChoice(FallbackConsent.accepted), state: mockLocalNode(LocalNodePhase.stopped));
    await tester.tap(find.text(_l.deskSetLnodeReuse));
    await tester.pumpAndSettle();
    expect(find.text(_l.deskSetLndReuseTitle), findsOneWidget);
    expect(find.text('~/.epic/main/chain_data'), findsOneWidget);
    expect(find.text('~/.epic-gui/node/main/chain_data'), findsOneWidget);
    expect(find.textContaining(_l.deskSetLndLocked), findsOneWidget);
    expect(find.text(_l.deskSetLndFresh), findsOneWidget);
    await tester.tap(find.text(_l.commonContinue));
    await tester.pumpAndSettle();
    expect(node.calls, contains('reuse point ~/.epic/main/chain_data'));
    await end(tester);
  });

  testWidgets('the node log: 200 lines, newest at the bottom, Copy', (tester) async {
    await show(tester, choice: const FallbackChoice(FallbackConsent.accepted), state: mockLocalNode(LocalNodePhase.synced));
    await tester.tap(find.text(_l.deskSetLnodeViewLog));
    await tester.pumpAndSettle();
    expect(find.text(_l.deskSetLndLogTitle), findsOneWidget);
    expect(find.textContaining('bad block from 203.0.113.9:3414', findRichText: true), findsOneWidget);
    expect(find.text(_l.deskSetLndLogNote), findsOneWidget);
    await end(tester);
  });

  testWidgets('controls: Start when stopped; Stop and Restart while running; Start with the app switch', (tester) async {
    await show(tester, choice: const FallbackChoice(FallbackConsent.accepted), state: mockLocalNode(LocalNodePhase.stopped));
    await tester.tap(find.text(_l.deskSetLnodeStart));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(node.calls, contains('start'));
    expect(find.text(_l.deskSetLnodeStop), findsOneWidget);
    await tester.tap(find.text(_l.deskSetLnodeRestart));
    await tester.pump();
    expect(node.calls.last, 'restart');
    // The row's words and its switch; the row's search anchor adds no label of its own.
    expect(find.bySemanticsLabel('Start with the app').evaluate().map((e) => e.widget is RichText), unorderedEquals([true, false]));
    expect(tester.getSemantics(find.byWidgetPredicate((w) => w is ESwitch && w.semanticLabel == 'Start with the app')).label, 'Start with the app');
    await end(tester);
  });

  test('statusWords: the table of §19', () {
    expect(statusWords(englishStrings, mockLocalNode(LocalNodePhase.syncing, stage: SyncStage.blocks), fallback: 'node.epic.invalid', accepted: true).detail, 'blocks · using node.epic.invalid meanwhile');
    final stuck = statusWords(englishStrings, mockLocalNode(LocalNodePhase.syncing, stage: SyncStage.blocks), fallback: 'node.epic.invalid', accepted: true, notSyncing: true);
    expect(stuck.detail, 'blocks\u00A0· not syncing');
    expect(stuck.notice?.title, 'The local node is not syncing');
    expect(stuck.notice?.action, isNull, reason: 'Restart is the header\'s');
    expect(statusWords(englishStrings, mockLocalNode(LocalNodePhase.stopped), fallback: 'node.epic.invalid', accepted: true).detail, 'the wallet uses node.epic.invalid meanwhile');
    expect(statusWords(englishStrings, mockLocalNode(LocalNodePhase.error, failure: NodeFailure.diskLow), fallback: 'x', accepted: true).notice?.action, isNull, reason: 'the folder row has Change');
    expect(statusWords(englishStrings, mockLocalNode(LocalNodePhase.error, failure: NodeFailure.binaryMissing), fallback: 'x', accepted: true).notice?.action, isNull);
  });

  test('the stand-in copy: catching up with its percent, then not syncing with Restart node', () {
    final s = mockLocalNode(LocalNodePhase.syncing, stage: SyncStage.blocks, overall: 0.3);
    final up = localNodeView(englishStrings, s, fallbackUrl: 'https://node.lab.invalid');
    expect(up.standIn?.tip(englishStrings), 'Using node.lab.invalid · the local node is catching up');
    expect(up.standIn?.detail(englishStrings), 'the local node is catching up 30%');
    expect(up.standIn?.note(englishStrings), contains('30%'));

    final stuck = localNodeView(englishStrings, s, fallbackUrl: 'https://node.lab.invalid', notSyncing: true);
    expect(stuck.marker, 'not syncing');
    expect(stuck.state, EState.warn, reason: 'the public node serves meanwhile');
    expect(stuck.standIn?.tip(englishStrings), 'Using node.lab.invalid · the local node is not syncing');
    expect(stuck.standIn?.note(englishStrings), 'The local node is not syncing: no progress for 15 min. A restart often gets it going again.');
    expect(stuck.lines, contains('The local node is not syncing: no progress for 15 min. A restart often gets it going again.'));

    expect(localNodeView(englishStrings, s).standIn, isNull, reason: 'no fallback, no stand-in');

    // Right after the start the node reads Connecting; the popover still says what stands in.
    final grace = graceRailItems(englishStrings, [nodeRailItem(englishStrings, stuck)], grace: true).single;
    expect(grace.standIn?.notSyncing, isTrue);
  });
}
