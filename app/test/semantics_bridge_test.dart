// SPDX-License-Identifier: Apache-2.0
// The semantics updates a sheet or a dialog sends keep every node under the root. iOS keeps
// only the nodes it can reach from the root through each node's children in traversal order;
// a node sent under no parent is dropped, and the next update that names it makes the bridge
// insert an empty node that can wipe the root: the whole accessibility tree stays empty (to
// VoiceOver too) until the app restarts. A sheet's or dialog's floating notices were an
// OverlayPortal child, whose traversal parent is clipped away while the sheet slides in, so it
// was sent under no parent. The updates are recorded here and replayed with the bridge's rule.
import 'dart:async';
import 'dart:ui' as ui;

import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart' show FakeRelayProbe, relayProbeProvider;
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/app_dialog.dart' show showAppDialog;
import 'package:epic_wallet/src/ui/backup_screen.dart';
import 'package:epic_wallet/src/ui/kit/kit_check_row.dart';
import 'package:epic_wallet/src/ui/notices.dart';
import 'package:epic_wallet/src/ui/phone_sheet.dart' show showPhoneSheet;
import 'package:epic_wallet/src/ui/scan_screen.dart' show FakeQrScanner, qrScannerProvider;
import 'package:epic_wallet/src/ui/settings_history.dart' show historyFilesProvider;
import 'package:epic_wallet/src/ui/tour/phone_tour.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_history_files.dart';
import 'support/pin_pad.dart';

/// One node of an update: its id and its children in traversal and hit-test order.
typedef _Node = ({int id, List<int> traversal, List<int> hitTest});

final List<List<_Node>> _updates = [];
List<_Node>? _building;

/// Passes everything on to the engine's builder, and keeps each update's nodes.
class _Recorder implements ui.SemanticsUpdateBuilder {
  _Recorder(this._inner);

  final ui.SemanticsUpdateBuilder _inner;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final named = invocation.namedArguments;
    switch (invocation.memberName) {
      case #updateNode:
        (_building ??= []).add((
          id: named[#id] as int,
          traversal: List<int>.of(named[#childrenInTraversalOrder] as List<int>),
          hitTest: List<int>.of(named[#childrenInHitTestOrder] as List<int>),
        ));
        return Function.apply(_inner.updateNode, const [], named);
      case #updateCustomAction:
        return Function.apply(_inner.updateCustomAction, const [], named);
      case #build:
        _updates.add(_building ?? []);
        _building = null;
        return _inner.build();
    }
    return super.noSuchMethod(invocation);
  }
}

class _RecordingBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  ui.SemanticsUpdateBuilder createSemanticsUpdateBuilder() => _Recorder(super.createSemanticsUpdateBuilder());
}

/// Replays [updates] as the iOS bridge reads them; one line per update that breaks its rule.
List<String> _broken(List<List<_Node>> updates) {
  final children = <int, List<int>>{};
  var reachable = <int>{};
  final problems = <String>[];
  for (var u = 0; u < updates.length; u++) {
    final sent = {for (final n in updates[u]) n.id};
    for (final n in updates[u]) {
      for (final c in [...n.traversal, ...n.hitTest]) {
        if (!sent.contains(c) && !reachable.contains(c)) problems.add('update $u: node ${n.id} names $c, which iOS no longer has');
      }
      children[n.id] = n.traversal;
    }
    final next = <int>{};
    void visit(int id) {
      if (!next.add(id)) return;
      for (final c in children[id] ?? const <int>[]) {
        visit(c);
      }
    }

    if (children.containsKey(0)) visit(0);
    final orphans = sent.difference(next);
    if (orphans.isNotEmpty) problems.add('update $u: ${orphans.toList()..sort()} sent under no parent');
    children.removeWhere((id, _) => !next.contains(id));
    reachable = next;
  }
  return problems;
}

/// Records the updates from [run]; none breaks the bridge's rule.
Future<void> _expectWhole(WidgetTester tester, Future<void> Function() run) async {
  final semantics = tester.ensureSemantics();
  _updates.clear();
  await run();
  expect(_updates, isNotEmpty);
  expect(_broken(_updates), isEmpty);
  semantics.dispose();
}

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Home')));
}

Future<ProviderContainer> _pumpHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(412, 915) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const _Home(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(_Home)));
}

/// A body for a sheet or a dialog, with a button that closes it.
Widget _body(BuildContext context) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    const Text('Body'),
    TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close it')),
  ],
);

class _Open extends SessionNotifier {
  _Open(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

class _Config extends WalletConfigNotifier {
  @override
  WalletConfig? build() => mainnetPreset.config(dataDir: '/fake/wallets', nodeUrl: 'https://node');
}

class _NoPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
}

void main() {
  _RecordingBinding();

  for (final (name, open) in [
    ('a phone sheet', (BuildContext c) => showPhoneSheet<void>(context: c, builder: _body)),
    ('an app dialog', (BuildContext c) => showAppDialog<void>(c, builder: _body)),
  ]) {
    testWidgets('$name opened, with a notice, and closed keeps every node under the root', (tester) async {
      await _expectWhole(tester, () async {
        final c = await _pumpHome(tester);
        unawaited(open(tester.element(find.byType(_Home))));
        await tester.pumpAndSettle();
        // The notice shows over the sheet or the dialog, a card at the top of the screen.
        c.read(noticeProvider.notifier).show('Wrong PIN', level: NoticeLevel.error);
        await tester.pumpAndSettle();
        expect(find.text('Wrong PIN'), findsOneWidget);
        expect(tester.getRect(find.byType(NoticeCard)).top, lessThan(200));
        expect(find.bySemanticsLabel(RegExp('Wrong PIN')), findsOneWidget);
        await tester.tap(find.text('Close it'));
        await tester.pumpAndSettle();
        c.read(noticeProvider.notifier).clear();
        await tester.pumpAndSettle();
      });
    });
  }

  testWidgets('the recovery phrase shown after the PIN sheet keeps every node under the root', (tester) async {
    tester.view.physicalSize = const Size(412, 915) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final service = FakeWalletService();
    final session = FakeWalletSession()..owner = service;
    final store = MemorySecretStore()
      ..values['wallet.mainnet.backedUp'] = '1'
      ..values['wallet.mainnet.pinSealed'] = fakeSealedPassword('123456');
    await _expectWhole(tester, () async {
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            phoneTourAutoProvider.overrideWithValue(false),
            relayProbeProvider.overrideWithValue(FakeRelayProbe()),
            walletServiceProvider.overrideWithValue(service),
            secretStoreProvider.overrideWithValue(store),
            biometricStoreProvider.overrideWithValue(MemoryBiometricStore()),
            updatePlatformProvider.overrideWithValue(null),
            priceSourceProvider.overrideWithValue(_NoPrice()),
            qrScannerProvider.overrideWithValue(FakeQrScanner()),
            slateFilesProvider.overrideWithValue(FakeSlateFiles()),
            historyFilesProvider.overrideWithValue(FakeHistoryFiles()),
            sessionProvider.overrideWith(() => _Open(session)),
            walletConfigProvider.overrideWith(_Config.new),
          ],
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const BackupScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(KitCheckRow));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show recovery phrase'));
      await tester.pumpAndSettle();
      await typePin(tester, '123456');
      await tester.pumpAndSettle();
      expect(pinPad, findsNothing);
    });
  });
}
