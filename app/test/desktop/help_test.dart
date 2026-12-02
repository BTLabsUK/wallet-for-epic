// SPDX-License-Identifier: Apache-2.0
// Help as the settings design draws it: the support bar first, six sections with their
// art, lede and count, the topic set with bodies, search over the bodies, and the copy rules.
import 'package:epic_wallet/src/tor_build.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/settings/help_topics.dart';
import 'package:epic_wallet/src/desktop/screens/settings/settings_help.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/help_art.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

Future<ProviderContainer> _pump(WidgetTester tester, {Object? arg}) async {
  tester.view.physicalSize = const Size(1280, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero))]);
  addTearDown(container.dispose);
  await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
  // A fresh tree: the tour's targets are global keys, which would carry the previous
  // screen's search field over to this one.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: Scaffold(body: SettingsHelpScreen(key: ValueKey(arg), arg: arg))),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  final topics = helpTopicsFor(3);

  test('the topic set: six sections, every topic in one, bodies with text', () {
    expect(helpSections.map((s) => s.title), [
      'Getting started',
      'How Epic Cash works',
      'Keeping the wallet safe',
      'Nodes and Epicbox',
      'When something goes wrong',
      'Maintenance',
    ]);
    expect(topics, hasLength(DeskFeatures.tor ? 34 : 33));
    expect(topics.map((t) => t.title), contains('What an address looks like'));
    for (final t in topics) {
      expect(helpSections.map((s) => s.id), contains(t.section));
      expect(t.body, isNotEmpty, reason: t.title);
      expect(t.bodyText, isNot(contains('**')), reason: t.title);
      expect(t.bodyText, isNot(contains('[[')), reason: t.title);
    }
    expect(topics.where((t) => t.handshake).single.title, 'Why does a payment need both wallets?');
  });

  test('search matches words at their start: tor finds Tor, not restore', () {
    final noTor = topics.where((t) => !'${t.title} ${t.short} ${t.bodyText}'.toLowerCase().contains(RegExp(r'(^|[^a-z])tor')));
    final withRestore = noTor.where((t) => '${t.title} ${t.short} ${t.bodyText}'.toLowerCase().contains('restor'));
    expect(withRestore, isNotEmpty);
    final hits = searchTopics(topics, queryWords('tor')).map((h) => h.topic);
    for (final t in withRestore) {
      expect(hits, isNot(contains(t)), reason: t.title);
    }
    expect(searchTopics(topics, queryWords('restor')), isNotEmpty);
  });

  test('the copy rules', () {
    for (final t in topics) {
      final all = '${t.title} ${t.short} ${t.bodyText}';
      expect(all, isNot(contains('Epic address')), reason: t.title);
      expect(all, isNot(contains('Rescan')), reason: t.title);
      // "Built-in node" is the Advanced switch's name; only the old wording is out.
      expect(all.replaceAll(RegExp(r"[Bb]uilt-in node"), ''), isNot(contains('built-in')), reason: t.title);
      expect(all, isNot(contains('listener')), reason: t.title);
      expect(all.toLowerCase(), isNot(contains(' we ')), reason: t.title);
      final low = all.toLowerCase();
      for (final m in RegExp('tor').allMatches(low)) {
        final near = low.substring((m.start - 80).clamp(0, low.length), (m.end + 80).clamp(0, low.length));
        if (RegExp(r'\btor\b').hasMatch(near)) expect(near, isNot(contains('minute')), reason: t.title);
      }
    }
    // The confirmations count follows the wallet's.
    expect(helpTopicsFor(3).firstWhere((t) => t.title == 'Confirmations').short, contains('3 confirmations'));
  });

  test('inline marks: terms and places lose their markers', () {
    final parts = helpInline('Open [[Settings › Node]] and press **Save**.');
    expect(parts.map((p) => p.text).join(), 'Open Settings › Node and press Save.');
    expect(parts.where((p) => p.place).single.text, 'Settings › Node');
    expect(parts.where((p) => p.term).single.text, 'Save');
  });

  testWidgets('search and the six sections with their art, with Support above and Start again below', (tester) async {
    await _pump(tester);
    final report = tester.getTopLeft(find.text(_l.deskSetReportTitle).first);
    expect(report.dy, lessThan(tester.getTopLeft(find.text(_l.deskSetHelpSearch)).dy));
    expect(find.widgetWithText(EButton, _l.deskSetHelpReportButton), findsOneWidget);
    expect(find.widgetWithText(EButton, _l.deskSetHelpTourStart), findsOneWidget);
    expect(find.text('Help and FAQ'), findsNothing);
    for (final s in helpSections) {
      expect(find.text(s.lede), findsOneWidget);
      expect(find.text(s.title), findsOneWidget, reason: 'head');
    }
    expect(find.text('6 topics'), findsWidgets, reason: 'Getting started');
    expect(find.text('2 topics'), findsWidgets, reason: 'Maintenance');
    expect(find.text('4 topics'), findsWidgets, reason: 'Troubleshooting, Payments from another device, Cancelling a payment and Money set aside for the other device');
    expect(find.byType(HelpArt), findsNWidgets(6));
  }, skip: !torBuilt);

  testWidgets('no Support development card in Help', (tester) async {
    await _pump(tester);
    expect(find.text('Support development'), findsNothing);
    expect(find.text(_l.deskTxCopyAddress), findsNothing);
  });

  testWidgets('Read more opens the body with the stepper; Show less folds it', (tester) async {
    await _pump(tester);
    final title = find.text('Why does a payment need both wallets?');
    await tester.ensureVisible(title);
    final more = find.descendant(of: find.ancestor(of: title, matching: find.byType(Row)).first, matching: find.text(_l.deskSetHelpReadMore));
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(find.text(_l.deskSetHelpShowLess), findsOneWidget);
    expect(find.byType(HelpHandshake), findsOneWidget);
    expect(find.textContaining('Epic Cash uses Mimblewimble', findRichText: true), findsOneWidget);
    await tester.tap(find.text(_l.deskSetHelpShowLess));
    await tester.pumpAndSettle();
    expect(find.byType(HelpHandshake), findsNothing);
  });

  testWidgets('a search that matches a body opens the topic; no match says so', (tester) async {
    await _pump(tester, arg: 'mimblewimble');
    expect(find.text('1 topic found'), findsOneWidget);
    expect(find.text(_l.deskSetHelpShowLess), findsOneWidget);
    expect(find.text('Getting started'), findsNothing, reason: 'no section heads while searching');
    await _pump(tester, arg: 'zebra');
    expect(find.text('No topic matches “zebra”. Try another word.'), findsOneWidget);
  });

  testWidgets('a place in a topic is a link to its page', (tester) async {
    final container = await _pump(tester, arg: 'words again');
    final link = find.text('Settings › Security › Recovery phrase', findRichText: true);
    expect(link, findsOneWidget);
    // "Check the words again" in the Pairing topics matches too, above it.
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(container.read(deskNavProvider).route, DeskRoute.settingsPhrase);
  });

  testWidgets('the shot states open their topic', (tester) async {
    await _pump(tester, arg: HelpShot.open);
    expect(find.byType(HelpHandshake), findsOneWidget);
    await _pump(tester, arg: HelpShot.bottom);
    expect(find.textContaining('blocked or not allowed in some countries', findRichText: true), findsWidgets);
  }, skip: !torBuilt);
}
