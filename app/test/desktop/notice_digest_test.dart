// SPDX-License-Identifier: Apache-2.0
// The notices of a run on the desktop: one toast for several, which outlives a change of screen
// (a route change clears the others) and opens the place that lists them.
import 'package:epic_wallet/src/desktop/app/shell.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show AppLocalizations, appLocalizationsDelegates;
import 'package:epic_wallet/src/message_checks.dart';
import 'package:epic_wallet/src/wallet_service.dart' show PairingEvent, PairingEventKind;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

PairingEvent _invoice(String slate) => PairingEvent(PairingEventKind.invoiceFromContact, name: 'Ola', slateId: slate, amount: BigInt.from(100000000));

Future<(ProviderContainer, MockDeskWallet, MessageChecks)> _shell(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final checks = MessageChecks(showAfter: const Duration(seconds: 5), digestGrace: Duration.zero);
  addTearDown(checks.dispose);
  final api = MockDeskWallet(delay: Duration.zero)..messageChecks = checks;
  final c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(api)]);
  addTearDown(c.dispose);
  await tester.runAsync(() async {
    await c.read(deskProvider.notifier).refresh();
  });
  c.read(deskNavProvider.notifier).reset(DeskRoute.settingsAbout);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildDeskTheme(Brightness.dark),
        home: Consumer(builder: (_, ref, _) => DeskShell(at: ref.watch(deskNavProvider))),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  return (c, api, checks);
}

/// Lets the events reach the shell and the batch flush, and the toast slide.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('several notices of a run are one toast that survives a change of screen', (tester) async {
    final (c, api, checks) = await _shell(tester);
    const digest = '3 new updates';
    checks.notices.begin();
    api.pairing.emit(_invoice('a'));
    api.pairing.emit(_invoice('b'));
    api.pairing.emit(PairingEvent(PairingEventKind.requestWithdrawn, name: 'Ola', slateId: 'c'));
    await _settle(tester);
    expect(find.byType(NoticeCard), findsNothing, reason: 'held until the run ends');

    checks.notices.end();
    await _settle(tester);
    expect(find.text(digest), findsOneWidget);
    expect(find.byType(NoticeCard), findsOneWidget);

    c.read(deskNavProvider.notifier).go(DeskRoute.overview);
    await _settle(tester);
    expect(find.text(digest), findsOneWidget);

    expect(find.byKey(noticeItemsKey), findsNothing, reason: 'folded at first');
    await tester.tap(find.byKey(noticeUnfoldKey));
    await _settle(tester);
    expect(find.text('2 invoices'), findsOneWidget);
    expect(find.text('1 invoice withdrawn'), findsOneWidget);
    await tester.tap(find.text('2 invoices'));
    await _settle(tester);
    expect(c.read(deskNavProvider).route, DeskRoute.invoices);
    expect(find.text(digest), findsNothing);
  });

  testWidgets('one notice of a run is today\'s toast', (tester) async {
    final (c, api, checks) = await _shell(tester);
    checks.notices.begin();
    api.pairing.emit(_invoice('a'));
    await _settle(tester);
    expect(find.byType(NoticeCard), findsNothing);
    checks.notices.end();
    await _settle(tester);
    expect(find.textContaining('Ola requests'), findsOneWidget);
    expect(find.textContaining('updates'), findsNothing);
    c.read(noticeProvider.notifier).clear();
    await _settle(tester);
  });
}
