// SPDX-License-Identifier: Apache-2.0
// Activity's Show cancelled switch: on at first, off leaves cancelled payments out of All only,
// remembered over a restart, and a wallet with nothing else does not read as empty.
import 'package:epic_wallet/src/desktop/data/desk_store.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/activity_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;

class _OnlyCancelled extends MockDeskWallet {
  _OnlyCancelled() : super(delay: Duration.zero);

  @override
  Future<List<Tx>> transactions() async => [
    for (final t in await super.transactions())
      if (t.state == TxState.cancelled) t,
  ];
}

void main() {
  setUpAll(initializeDateFormatting);

  /// A start of the app on [store], its settings read before the first frame as main does.
  Future<ProviderContainer> start(WidgetTester tester, DeskStore store, {MockDeskWallet? api}) async {
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final boot = (await tester.runAsync(() => DeskBoot.load(store)))!;
    // As main hands them to the wallet; the mock starts from its own defaults.
    final wallet = api ?? MockDeskWallet(delay: Duration.zero);
    await tester.runAsync(() => wallet.saveSettings(boot.settings));
    final c = ProviderContainer(
      overrides: [
        deskApiProvider.overrideWithValue(wallet),
        deskStoreProvider.overrideWithValue(store),
        deskBootProvider.overrideWithValue(boot),
      ],
      retry: (_, _) => null,
    );
    addTearDown(c.dispose);
    await tester.runAsync(() => c.read(deskProvider.notifier).refresh());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        key: UniqueKey(),
        container: c,
        child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: const Scaffold(body: ActivityScreen())),
      ),
    );
    await tester.pumpAndSettle();
    return c;
  }

  Future<void> toggle(WidgetTester tester) async {
    await tester.tap(find.byType(ESwitch));
    await tester.pumpAndSettle();
    await tester.runAsync(pumpEventQueue);
  }

  Finder segments() => find.byWidgetPredicate((w) => w is ESegmented);

  /// The number on the segment All, the first one.
  int all(WidgetTester tester) => (tester.widget(segments()) as ESegmented).segments.first.count!;

  testWidgets('on at first; off leaves the cancelled out of All, not out of Cancelled; remembered', (tester) async {
    final store = DeskStore(MemorySecretStore());
    final c = await start(tester, store);
    final cancelled = c.read(deskProvider).txs!.where((t) => t.state == TxState.cancelled).length;
    final total = all(tester);
    expect(cancelled, greaterThan(0));
    expect(tester.widget<ESwitch>(find.byType(ESwitch)).value, isTrue);
    expect(find.byKey(const ValueKey('tx-34')), findsOneWidget);

    await toggle(tester);
    expect(find.byKey(const ValueKey('tx-34')), findsNothing);
    expect(all(tester), total - cancelled);

    // A search that only a hidden payment matches: both ways out.
    final slate = c.read(deskProvider).txs!.firstWhere((t) => t.id == 34).slateId;
    await tester.enterText(find.byType(EditableText), slate);
    await tester.pumpAndSettle();
    expect(find.text(_l.historyCancelledHidden), findsOneWidget);
    expect(find.widgetWithText(EButton, _l.historyShowCancelled), findsOneWidget);
    await tester.tap(find.widgetWithText(EButton, _l.deskActClearSearch));
    await tester.pumpAndSettle();
    expect(find.text(_l.historyCancelledHidden), findsNothing);
    expect(all(tester), total - cancelled);
    await tester.tap(find.descendant(of: segments(), matching: find.textContaining(_l.historyFilterCancelled)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tx-34')), findsOneWidget);

    await start(tester, store);
    expect(tester.widget<ESwitch>(find.byType(ESwitch)).value, isFalse);
    expect(find.byKey(const ValueKey('tx-34')), findsNothing);
    await toggle(tester);
    expect(find.byKey(const ValueKey('tx-34')), findsOneWidget);
  });

  testWidgets('only cancelled payments, hidden: says so, and the button shows them', (tester) async {
    final store = DeskStore(MemorySecretStore());
    await tester.runAsync(() => store.saveSettings(const DeskSettings(showCancelled: false)));
    await start(tester, store, api: _OnlyCancelled());
    expect(find.text(_l.historyCancelledHidden), findsOneWidget);
    expect(find.widgetWithText(EButton, _l.deskActClearSearch), findsNothing);
    await tester.tap(find.widgetWithText(EButton, _l.historyShowCancelled));
    await tester.pumpAndSettle();
    expect(find.text(_l.historyCancelledHidden), findsNothing);
    expect(find.byKey(const ValueKey('tx-34')), findsOneWidget);
  });
}
