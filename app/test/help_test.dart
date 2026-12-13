// SPDX-License-Identifier: Apache-2.0
import 'package:epic_wallet/src/help/help_content.dart';
import 'package:epic_wallet/src/help/help_i18n.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/phone_tor.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/ui/help_language_switch.dart';
import 'package:epic_wallet/src/ui/help_screen.dart';
import 'package:epic_wallet/src/ui/kit/kit_row.dart';
import 'package:epic_wallet/src/ui/theme/advanced.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/tips.dart';

final _l = englishStrings;

class _Tor extends PhoneTor {
  @override
  PhoneTorState build() => const PhoneTorState(phase: PhoneTorPhase.off, onion: 'abc.onion');
}

/// Help with no wallet open: three confirmations, Tor available, no invoices.
class AppHarness {
  AppHarness({this.advanced = AdvancedPrefs.none});

  /// The Advanced choices the tree runs under (none, as a new wallet).
  final AdvancedPrefs advanced;

  Future<void> pump(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          countedConfirmationsProvider.overrideWithValue(BigInt.from(3)),
          phoneTorProvider.overrideWith(_Tor.new),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
          builder: (context, child) => AdvancedOptions(prefs: advanced, child: child!),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

final _list = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable));

/// Scrolls the page's list until [finder] is built and expects one.
Future<void> _see(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 300, scrollable: _list.last);
  expect(finder, findsOneWidget);
}

/// The phone index names the six sections as the design does; any other keeps its title.
String _phoneTitle(String id, String fallback) =>
    const {
      'start': 'Getting started',
      'how': 'How payments work',
      'network': 'Networks and privacy',
      'safety': 'Keeping it safe',
      'maintenance': 'Upkeep',
      'trouble': 'When something is wrong',
    }[id] ??
    fallback;

void main() {
  group('shared help content', () {
    test('the phone and the desktop share the structure and most of the words', () {
      final phone = helpTopics(3, platform: HelpPlatform.phone);
      final desk = helpTopics(3, platform: HelpPlatform.desktop);
      expect(desk, hasLength(35));
      // The phone adds "What an address looks like" (and its own QR and passphrase topics)
      // and keeps every desktop id but the desktop-only Home, status bar, folder cleanup, local node
      // and its fit check.
      const deskOnly = {HelpId.home, HelpId.statusBar, HelpId.cleanup, HelpId.localNode, HelpId.nodeFit};
      expect(phone.map((t) => t.id), containsAll(desk.map((t) => t.id).where((id) => !deskOnly.contains(id))));
      for (final id in deskOnly) {
        expect(phone.map((t) => t.id), isNot(contains(id)));
      }
      expect(phone.where((t) => t.id == HelpId.addresses), hasLength(1));
      for (final t in phone) {
        expect(helpSections.map((s) => s.id), contains(t.section), reason: t.title);
        expect(t.id, isNotEmpty, reason: t.title);
        expect(t.body, isNotEmpty, reason: t.title);
        expect(t.bodyText, isNot(contains('**')), reason: t.title);
        expect(t.bodyText, isNot(contains('[[')), reason: t.title);
      }
      expect(phone.map((t) => t.id).toSet(), hasLength(phone.length));
    });

    test('the phone says PIN, this device and its own places, never a port or a wallet folder', () {
      final all = helpTopics(3, platform: HelpPlatform.phone)
          .map((t) => '${t.title} ${t.short} ${t.bodyText}')
          .join('\n');
      expect(all, contains('the PIN'));
      expect(all, contains('this device'));
      expect(all, isNot(contains('this phone')));
      expect(all, isNot(contains('wallet password')));
      expect(all, isNot(contains('this computer')));
      expect(all, isNot(contains('Port 3415')));
      expect(all, isNot(contains('Wallet folder')));
      expect(all, isNot(contains('Epic address')));
      expect(all, isNot(contains('listener')));
      expect(all.toLowerCase(), isNot(contains(' we ')));
      // the Tor rule: one switch, nothing the user chose changes.
      final tor = helpTopics(3, platform: HelpPlatform.phone).firstWhere((t) => t.id == HelpId.tor);
      expect(tor.bodyText, contains('Settings › Network & privacy › Tor only'));
      // the owner: the switch names only what goes over Tor, never what does not.
      expect(tor.bodyText, isNot(contains('Not over Tor')));
      expect(tor.bodyText, contains('same address'));
      expect(helpTopics(3, platform: HelpPlatform.phone, tor: false).where((t) => t.id == HelpId.tor), isEmpty);
    });

    test('Connection modes names the four modes, the own-node reason and the cold payment steps, in every language', () {
      for (final platform in HelpPlatform.values) {
        final modes = helpTopics(3, platform: platform).firstWhere((t) => t.id == HelpId.modes);
        expect(modes.title, 'Connection modes');
        for (final mode in ['All connections', 'Tor only', 'Node only', 'Kill switch']) {
          expect(modes.bodyText, contains(mode), reason: '$mode ${platform.name}');
        }
        expect(modes.body.where((b) => b.kind == HelpBlockKind.h).map((b) => b.anchor), [HelpAnchor.ownNode, HelpAnchor.coldStorage]);
        expect(modes.body.where((b) => b.kind == HelpBlockKind.ol).single.items, hasLength(5));
        expect(modes.bodyText, contains('Finished, not posted'));
        expect(modes.bodyText, contains('To be posted elsewhere'));
        expect(modes.bodyText, isNot(contains('Offline')));
        for (final lang in ['de', 'pl', 'ru', 'zh', 'th']) {
          final local = localizedHelpTopics(lang, 3, platform: platform).firstWhere((t) => t.id == HelpId.modes);
          expect(local.body.where((b) => b.kind == HelpBlockKind.ol).single.items, hasLength(5), reason: '$lang ${platform.name}');
          expect(local.body.where((b) => b.kind == HelpBlockKind.h).map((b) => b.anchor), [HelpAnchor.ownNode, HelpAnchor.coldStorage]);
        }
      }
      // No Tor: no Tor only line, no Tor sentence.
      final noTor = helpTopics(3, platform: HelpPlatform.phone, tor: false).firstWhere((t) => t.id == HelpId.modes);
      expect(noTor.bodyText, isNot(contains('Tor only')));
      expect(noTor.body.first.kind, HelpBlockKind.p);
      expect(noTor.body.firstWhere((b) => b.kind == HelpBlockKind.ul).items, hasLength(3));
    });

    test('the other device topics give the plain answer first and the details under For advanced users', () {
      for (final platform in HelpPlatform.values) {
        final topics = helpTopics(3, platform: platform);
        final other = topics.firstWhere((t) => t.id == HelpId.otherWallet);
        expect(other.title, 'Payments from another device');
        expect([for (final b in other.body) if (b.kind == HelpBlockKind.h) b.text], ['For advanced users']);
        expect(other.bodyText, contains('Received on another device'));
        expect(other.bodyText, isNot(contains('Received by another device')));
        final linked = topics.firstWhere((t) => t.id == HelpId.linkedDevices);
        expect([for (final b in linked.body) if (b.kind == HelpBlockKind.h) b.text], ['What changes', 'For advanced users', 'Security', 'Limits']);
        expect(linked.body[1].kind, HelpBlockKind.ol, reason: 'the steps come right after the first paragraph');
        expect(linked.bodyText, isNot(contains('under the device')));
      }
    });

    test('search matches every word, in any field', () {
      final topics = helpTopics(3, platform: HelpPlatform.phone);
      expect(helpQueryWords('  Locked  CHANGE '), ['locked', 'change']);
      final hits = topics.where((t) => helpMatches(t, helpQueryWords('split change'))).map((t) => t.id);
      expect(hits, contains(HelpId.split));
      expect(topics.where((t) => helpMatches(t, helpQueryWords('zzzz'))), isEmpty);
      // Word starts only: "tor" finds Tor, not restore.
      final tor = topics.where((t) => helpMatches(t, helpQueryWords('tor'))).map((t) => t.id);
      expect(tor, contains(HelpId.tor));
      expect(tor, isNot(contains(HelpId.backup)));
      expect(topics.where((t) => helpMatches(t, const [])), hasLength(topics.length));
    });

    test('places the phone can go to', () {
      expect(helpPlaceGoes('Receive'), isTrue);
      expect(helpPlaceGoes('Settings › Security › Back up recovery phrase'), isTrue);
      expect(helpPlaceGoes('Settings › Network & privacy › Node'), isTrue);
      expect(helpPlaceGoes('Settings › Network & privacy › Legacy Epicbox'), isTrue);
      expect(helpPlaceGoes('Settings › Recovery phrase'), isFalse);
      expect(helpPlaceGoes('Restore from a recovery phrase'), isFalse);
    });
  });

  group('help screen', () {
    testWidgets('the index shows no contact address', (tester) async {
      final h = AppHarness();
      await h.pump(tester, const HelpScreen());
      expect(find.text('Contact'), findsNothing);
    });

    testWidgets('the index lists every section with a phone topic; a section lists its topics', (tester) async {
      final h = AppHarness();
      await h.pump(tester, const HelpScreen());
      // The phone's index skips a section none of its topics uses.
      final used = helpTopics(3, platform: HelpPlatform.phone).map((t) => t.section).toSet();
      for (final s in helpSections.where((s) => used.contains(s.id))) {
        final title = _phoneTitle(s.id, s.title);
        await tester.scrollUntilVisible(find.text(title), 300, scrollable: _list.last);
        expect(find.text(title), findsOneWidget);
      }
      final trouble = _phoneTitle('trouble', '');
      await tester.scrollUntilVisible(find.text(trouble), -300, scrollable: _list.last);
      await tester.ensureVisible(find.text(trouble));
      await tester.pumpAndSettle();
      await tester.tap(find.text(trouble));
      await tester.pumpAndSettle();
      await _see(tester, find.text(trouble));
      await tester.scrollUntilVisible(find.text('Payments from another device'), 300, scrollable: _list.last);
    });

    testWidgets('search narrows the list and marks the words; no match says so', (tester) async {
      final h = AppHarness(advanced: AdvancedPrefs.all);
      await h.pump(tester, const HelpScreen());
      await tester.enterText(find.byKey(helpSearchKey), 'consolidate');
      await tester.pumpAndSettle();
      expect(find.text('Split and consolidate'), findsOneWidget);
      expect(find.text('Fees'), findsNothing);
      expect(find.textContaining('topic'), findsWidgets);
      await tester.enterText(find.byKey(helpSearchKey), 'qwertyu');
      await tester.pumpAndSettle();
      expect(find.text('No help matches “qwertyu”'), findsOneWidget);
    });

    testWidgets('the Outputs topics are not listed or found while Advanced hides Outputs', (tester) async {
      final h = AppHarness();
      await h.pump(tester, const HelpScreen());
      expect(find.text('Split and consolidate'), findsNothing);
      expect(find.text('Smallest or All: which outputs a send spends'), findsNothing);
      await tester.enterText(find.byKey(helpSearchKey), 'consolidate');
      await tester.pumpAndSettle();
      expect(find.text('No help matches “consolidate”'), findsOneWidget);
    });

    testWidgets('a topic opens as a page with its section, body and the related rows', (tester) async {
      final h = AppHarness();
      await h.pump(tester, const HelpScreen());
      await tester.scrollUntilVisible(find.text('How payments work'), 300, scrollable: _list.last);
      await tester.ensureVisible(find.text('How payments work'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('How payments work'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Fees'), 300, scrollable: _list.last);
      await tester.ensureVisible(find.text('Fees'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fees'));
      await tester.pumpAndSettle();
      expect(find.byType(HelpTopicScreen), findsOneWidget);
      await _see(tester, find.textContaining('Network fee'));
      await _see(tester, find.text(_l.helpMoreInSection));
      await _see(tester, find.text('Confirmations'));
    });

    testWidgets('opening Help on a topic lands on that page, Back on the index', (tester) async {
      final h = AppHarness();
      await h.pump(tester, const HelpScreen(topic: HelpId.phrase));
      expect(find.byType(HelpTopicScreen), findsOneWidget);
      expect(find.text('The recovery phrase'), findsOneWidget);
      await _see(tester, find.textContaining('the PIN'));
      await tester.tap(find.bySemanticsLabel(_l.helpTitle).first);
      await tester.pumpAndSettle();
      expect(find.byType(HelpTopicScreen), findsNothing);
      expect(find.byKey(helpSearchKey), findsOneWidget);
    });

    for (final size in const [Size(360, 640), Size(390, 844)]) {
      testWidgets('at ${size.width.round()}x${size.height.round()}: the language switch is first; at the end the feedback entry and About are in view and tappable', (tester) async {
        final h = AppHarness();
        await h.pump(tester, const HelpScreen());
        tester.view.physicalSize = size * 3;
        await tester.pumpAndSettle();
        final lang = find.byType(HelpLanguageSwitch);
        expect(lang, findsOneWidget);
        // First: above every row of the list.
        final firstRow = find.byType(KitRow).first;
        expect(tester.getTopLeft(lang).dy, lessThan(tester.getTopLeft(firstRow).dy));
        // To the end of the list.
        await tester.drag(_list.last, const Offset(0, -3000));
        await tester.pumpAndSettle();
        final view0 = Offset.zero & size;
        expect(view0.contains(tester.getTopLeft(lang)), isTrue, reason: 'the switch stays in view');
        final view = Offset.zero & size;
        for (final k in [find.byKey(helpFeedbackKey), find.text(_l.phoneSettingsAboutRow)]) {
          expect(k, findsOneWidget);
          final rect = tester.getRect(k);
          expect(view.contains(rect.topLeft) && view.contains(rect.bottomRight), isTrue, reason: '$rect inside $size');
        }
        // Hittable: the feedback entry is not under the list or its fade.
        final feedback = tester.getCenter(find.byKey(helpFeedbackKey));
        final hit = tester.hitTestOnBinding(feedback);
        expect(hit.path.map((e) => e.target), contains(tester.renderObject(find.byKey(helpFeedbackKey))));
        await tester.tap(find.byKey(helpFeedbackKey));
        await tester.pumpAndSettle();
        expect(find.byKey(helpSearchKey), findsNothing, reason: 'the tap opened the feedback sheet');
      });
    }

    testWidgets('the handshake topic offers the animated sheet', (tester) async {
      final h = AppHarness();
      await h.pump(tester, const HelpScreen(topic: HelpId.handshake));
      await _see(tester, find.text(_l.helpShowHandshake));
    });

    testWidgets('a HelpButton opens its topic and is 44 dp', (tester) async {
      final h = AppHarness();
      await h.pump(tester, const Scaffold(body: Center(child: HelpButton(HelpId.locked))));
      final size = tester.getSize(find.byType(HelpButton));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
      await tester.tap(byTip(_l.helpButton));
      await tester.pumpAndSettle();
      expect(find.text('Locked amounts and change'), findsOneWidget);
    });
  });
}
