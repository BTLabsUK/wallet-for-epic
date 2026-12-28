// SPDX-License-Identifier: Apache-2.0
// Scan and rescan on the real LEPIC core with its mock node (test/support/core_chain.dart):
// the twins of the fake-only scan tests (desktop/rescan_test.dart, scan_pause_test.dart,
// restore_scan_test.dart). A full scan, a scan from a height, Delete unconfirmed with and
// without a start height, Stop, and a second scan while one runs; through the phone session,
// the desktop adapter, and once through the desktop's Recheck balance screen, whose start
// height is what the core refuses with Delete unconfirmed.
import 'dart:async';

import 'package:epic_wallet/src/desktop/data/models.dart' as desk;
import 'package:epic_wallet/src/desktop/screens/settings/settings_rescan.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart';
import 'package:epic_wallet/src/ui/scan_start.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../desktop/advanced_on.dart';
import '../support/core_chain.dart';

Matcher _refused(WalletErrorKind kind) => throwsA(isA<WalletError>().having((e) => e.kind, 'kind', kind));

final _ten = epic * BigInt.from(10);

void main() => coreTests(() {
  late CoreChain c;

  setUpAll(loadCore);
  setUp(() => c = CoreChain.start());
  tearDown(() => c.dispose());

  /// An output of 5 EPIC to [phone]'s second key at block 30, the chain then at 50, not scanned.
  void fiveAt30(CorePhone phone, String phrase) {
    c.chain.setHeight(height: BigInt.from(30));
    c.give(phrase, 5, child: 1);
    c.chain.setHeight(height: BigInt.from(50));
  }

  group('phone', () {
    test('a full scan from block 0 finds an output the wallet did not know, and the balance has it', () async {
      final phone = await c.phone();
      fiveAt30(phone, await phone.core.mnemonic(password: corePassword));
      expect((await phone.balance(refresh: false)).total, _ten);
      final steps = await phone.session.scan(startHeight: BigInt.zero).toList();
      final r = steps.last.result!;
      expect(steps.last.finished, isTrue);
      expect(r.found, 2);
      expect(r.restored, 1);
      final b = await phone.balance(refresh: false);
      expect(b.total, epic * BigInt.from(15));
      expect(b.spendable, epic * BigInt.from(15));
    });

    test('a scan from a height looks only above it', () async {
      final phone = await c.phone();
      fiveAt30(phone, await phone.core.mnemonic(password: corePassword));
      var steps = await phone.session.scan(startHeight: BigInt.from(40)).toList();
      expect(steps.last.finished, isTrue);
      expect(steps.last.result!.found, 0);
      expect((await phone.balance(refresh: false)).total, _ten);
      steps = await phone.session.scan(startHeight: BigInt.from(25)).toList();
      expect(steps.last.result!.found, 1);
      expect(steps.last.result!.restored, 1);
      expect((await phone.balance(refresh: false)).total, epic * BigInt.from(15));
    });

    test('Delete unconfirmed takes no start height, block 0 included, and runs with none', () async {
      final phone = await c.phone();
      final peer = await c.peer();
      final slate = await c.send(phone, peer, finalize: false);
      expect((await phone.balance(refresh: false)).locked, _ten);
      for (final from in [BigInt.zero, BigInt.from(5)]) {
        await expectLater(phone.session.scan(startHeight: from, deleteUnconfirmed: true).toList(), _refused(WalletErrorKind.invalidArgument));
      }
      // Refused before it did anything.
      expect((await phone.tx(slate)).status, TxStatus.awaitingRecipient);

      final steps = await phone.session.scan(deleteUnconfirmed: true).toList();
      expect(steps.last.finished, isTrue);
      expect(steps.last.result!.unlocked + steps.last.result!.deleted, greaterThan(0));
      expect((await phone.tx(slate)).status, TxStatus.cancelled);
      final b = await phone.balance(refresh: false);
      expect(b.spendable, _ten);
      expect(b.locked, BigInt.zero);
    });

    test('Stop ends the scan with no finished step, and the next scan runs', () async {
      final phone = await c.phone();
      c.chain.setNodeStalled(stalled: true);
      final steps = <ScanProgress>[];
      final done = Completer<void>();
      phone.session.scan(startHeight: BigInt.zero).listen(steps.add, onError: done.completeError, onDone: done.complete);
      await until(() => c.chain.stalledNodeCalls() > BigInt.zero, what: 'the scan to ask the node');
      phone.session.cancelScan();
      c.chain.setNodeStalled(stalled: false);
      await done.future;
      expect(steps.where((s) => s.finished), isEmpty);
      final again = await phone.session.scan(startHeight: BigInt.zero).toList();
      expect(again.last.finished, isTrue);
      expect((await phone.balance(refresh: false)).total, _ten);
    });

    test('a second scan while one runs is refused walletBusy; the first finishes', () async {
      final phone = await c.phone();
      c.chain.setNodeStalled(stalled: true);
      final first = phone.session.scan(startHeight: BigInt.zero).toList();
      await until(() => c.chain.stalledNodeCalls() > BigInt.zero, what: 'the first scan to ask the node');
      await expectLater(phone.session.scan(startHeight: BigInt.zero).toList(), _refused(WalletErrorKind.walletBusy));
      c.chain.setNodeStalled(stalled: false);
      expect((await first).last.finished, isTrue);
    });
  });

  group('desktop adapter', () {
    test('Recheck balance with Delete unconfirmed and no start height gives the coins of an unanswered send back', () async {
      final d = await c.desk();
      final peer = await c.peer();
      final slate = await c.deskSend(d, peer, finalize: false);
      final steps = await d.wallet.rescan(deleteUnconfirmed: true).toList();
      expect(steps.last.finished, isTrue);
      final counts = steps.last.counts!;
      expect(counts.unlocked + counts.deleted, greaterThan(0));
      expect((await d.tx(slate)).state, desk.TxState.cancelled);
      expect((await d.wallet.balance()).spendable, _ten.toInt());
    });

    test('Delete unconfirmed with a start height is an error the screen shows, and changes nothing', () async {
      final d = await c.desk();
      final peer = await c.peer();
      final slate = await c.deskSend(d, peer, finalize: false);
      await expectLater(d.wallet.rescan(deleteUnconfirmed: true, startHeight: BigInt.zero).toList(), throwsA(isA<desk.DeskError>()));
      expect((await d.tx(slate)).state, desk.TxState.waitingRecipient);
    });

    test('a second rescan while one runs is refused as already running', () async {
      final d = await c.desk();
      c.chain.setNodeStalled(stalled: true);
      final first = d.wallet.rescan(startHeight: BigInt.zero).toList();
      await until(() => c.chain.stalledNodeCalls() > BigInt.zero, what: 'the first rescan to ask the node');
      await expectLater(d.wallet.rescan(startHeight: BigInt.zero).toList(), throwsA(isA<desk.DeskError>()));
      c.chain.setNodeStalled(stalled: false);
      expect((await first).last.finished, isTrue);
    });
  });

  group('desktop screen', () {
    setUpAll(initializeDateFormatting);

    // The one real-core widget test: the screen's start height reaches the core.
    testWidgets('Recheck balance with a typed height and Delete unconfirmed ticked finishes on the core', (tester) async {
      final l = englishStrings;
      final d = (await tester.runAsync(() => c.desk()))!;
      final slate = (await tester.runAsync(() async => c.deskSend(d, await c.peer(), finalize: false)))!;
      tester.view.physicalSize = const Size(1280, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(d.wallet)]);
      addTearDown(container.dispose);
      await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
      await tester.runAsync(() => advancedOn(container));
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: const Scaffold(body: SettingsRescanScreen())),
      ));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ScanStart.changeKey));
      await tester.pumpAndSettle();
      // Floonet has no month list: the change opens the height field at once.
      expect(find.byKey(ScanStart.heightKey), findsOneWidget);
      await tester.enterText(find.byKey(ScanStart.heightKey), '10');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('rescan-delete-unconfirmed')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(EButton, l.deskSetRescanRecheck));
      // The open send makes it ask first.
      for (var i = 0; i < 100 && find.byType(EDialog).evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(EDialog), matching: find.widgetWithText(EButton, l.deskSetRescanRecheck)));
      for (var i = 0; i < 500 && find.text(l.deskSetRescanFinished).evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
      expect(find.text(l.deskSetRescanFinished), findsOneWidget);
      expect((await tester.runAsync(() => d.tx(slate)))!.state, desk.TxState.cancelled);
    });
  });
});
