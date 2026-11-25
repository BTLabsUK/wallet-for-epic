// SPDX-License-Identifier: Apache-2.0
// Help › Example: savings and spending: the entry follows How linked devices work in all six
// languages; its picture fits a 360 dp phone and a desktop page; the phone's topic page shows it;
// Linked devices ends on two Help rows, on the phone (empty and linked) and on the desktop, and
// the desktop's rows open Settings › Help at each entry.
import 'package:epic_wallet/src/desktop/app/routes.dart';
import 'package:epic_wallet/src/desktop/data/desk_node.dart';
import 'package:epic_wallet/src/desktop/data/desk_store.dart';
import 'package:epic_wallet/src/desktop/data/devices_state.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/settings/help_pairing.dart' show HelpAt;
import 'package:epic_wallet/src/desktop/screens/settings/settings_devices.dart' as desk;
import 'package:epic_wallet/src/desktop/theme/theme.dart' show buildDeskTheme;
import 'package:epic_wallet/src/desktop/widgets/kit.dart' show deskApiProvider, deskProvider;
import 'package:epic_wallet/src/devices/device_model.dart';
import 'package:epic_wallet/src/devices/device_providers.dart';
import 'package:epic_wallet/src/devices/phone_devices.dart' show phoneDevices;
import 'package:epic_wallet/src/help/help_content.dart';
import 'package:epic_wallet/src/help/help_devices.dart';
import 'package:epic_wallet/src/help/help_devices_example.dart';
import 'package:epic_wallet/src/help/help_i18n.dart' show localizedHelpSections;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/providers.dart' show secretStoreProvider;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/ui/devices/link_example.dart';
import 'package:epic_wallet/src/ui/devices/linked_devices_screen.dart';
import 'package:epic_wallet/src/ui/help_screen.dart' show HelpTopicScreen;
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _langs = ['en', 'de', 'pl', 'ru', 'zh', 'th'];

class _Book extends DeviceViewNotifier {
  _Book(this.linked) : super(phoneDevices.service);

  final bool linked;

  @override
  DeviceView? build() => DeviceView(
    book: DeviceBook(
      deviceId: 'd1',
      deviceName: 'This phone',
      devices: [
        if (linked) LinkedDevice(deviceId: 'd2', name: 'Desktop', pairings: const {'relay.example.invalid': 'p1'}, linkedAt: DateTime(2026, 11, 1)),
      ],
    ),
    link: null,
    supported: true,
    loaded: true,
  );
}

Future<void> _drawing(WidgetTester tester, {required double width, required String lang, bool deskTheme = false}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: deskTheme ? buildDeskTheme(Brightness.dark) : buildWalletTheme(protocolDark, Brightness.dark),
      home: const Scaffold(body: SingleChildScrollView(padding: EdgeInsets.all(20), child: LinkExampleDiagram())),
    ),
  );
  await tester.pump();
}

void main() {
  group('the topic', () {
    for (final lang in _langs) {
      test('$lang: follows How linked devices work, with its lead and four lines', () {
        final topics = deviceHelpTopics(lang);
        final at = topics.indexWhere((t) => t.id == HelpId.linkedDevices);
        expect(at, greaterThanOrEqualTo(0));
        final ex = topics[at + 1];
        expect(ex.id, HelpId.linkExample);
        expect(ex.section, topics[at].section);
        expect(ex.title, isNotEmpty);
        expect(ex.short, isNotEmpty);
        expect(ex.body, hasLength(4));
        expect(ex.body.every((b) => b.kind == HelpBlockKind.p && b.text.isNotEmpty), isTrue);
        if (lang != 'en') expect(ex.title, isNot(linkExampleTopic('en').title));
        final place = helpInline(linkExamplePlace(lang)).single;
        expect(place.place, isTrue);
        expect(place.target, 'Settings › Linked devices');
      });
    }

    test('names the same wallets and devices as the picture', () {
      for (final lang in _langs) {
        final l = lookupAppLocalizations(Locale(lang));
        final text = linkExampleTopic(lang).body.map((b) => b.text).join(' ');
        for (final word in [l.devicesExampleSavings, l.devicesExampleSpending]) {
          expect(text, contains(word.replaceAll(RegExp('[«»]'), '')), reason: '$lang $word');
        }
      }
    });
  });

  group('the picture', () {
    for (final lang in _langs) {
      testWidgets('$lang fits a 360 dp phone', (tester) async {
        await _drawing(tester, width: 360, lang: lang);
        expect(tester.takeException(), isNull);
        expect(find.byKey(linkExampleDrawingKey), findsOneWidget);
      });
    }

    testWidgets('fits the desktop page and reads as one image', (tester) async {
      final handle = tester.ensureSemantics();
      await _drawing(tester, width: 1280, lang: 'en', deskTheme: true);
      expect(tester.takeException(), isNull);
      final l = lookupAppLocalizations(const Locale('en'));
      expect(find.bySemanticsLabel(l.devicesExampleDrawing), findsOneWidget);
      // 520 desktop units at most: it stays a picture at the start of the page, not a banner.
      expect(tester.getSize(find.byKey(linkExampleDrawingKey)).width, lessThan(600));
      handle.dispose();
    });

    testWidgets('shows on the phone topic page', (tester) async {
      tester.view.physicalSize = const Size(360, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final topic = linkExampleTopic('en');
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildWalletTheme(protocolDark, Brightness.dark),
            home: HelpTopicScreen(topic: topic, section: localizedHelpSections('en').firstWhere((s) => s.id == topic.section)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(LinkExampleDiagram), findsOneWidget);
      expect(find.text(topic.short), findsOneWidget);
    });
  });

  group('Linked devices ends on Help', () {
    for (final linked in [false, true]) {
      testWidgets('phone, ${linked ? 'linked' : 'empty'}', (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            retry: (_, _) => null,
            overrides: [phoneDevices.view.overrideWith(() => _Book(linked))],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const LinkedDevicesScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final how = find.byKey(devicesHelpHowKey);
        await tester.scrollUntilVisible(how, 200, scrollable: find.byType(Scrollable).first);
        expect(how, findsOneWidget);
        expect(find.byKey(devicesHelpExampleKey), findsOneWidget);
        expect(find.descendant(of: how, matching: find.text('How linked devices work')), findsOneWidget);
        expect(find.descendant(of: find.byKey(devicesHelpExampleKey), matching: find.text('Example: savings and spending')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('desktop: the rows open Settings › Help at each entry', (tester) async {
      final wallet = MockDeskWallet(delay: Duration.zero);
      final container = ProviderContainer(
        overrides: [
          deskApiProvider.overrideWithValue(wallet),
          deskNodeProvider.overrideWithValue(MockDeskNode()),
          deskStoreProvider.overrideWithValue(DeskStore(MemorySecretStore())),
          secretStoreProvider.overrideWithValue(MemorySecretStore()),
          deskDeviceClockProvider.overrideWithValue(() => wallet.pairing.clock()),
        ],
      );
      tester.view.physicalSize = const Size(1280, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
      await tester.runAsync(container.read(deskDeviceServiceProvider)!.load);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: buildDeskTheme(Brightness.dark),
            home: const Scaffold(body: SingleChildScrollView(child: desk.DevicesSettingsBlock())),
          ),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      }
      expect(find.text('Help'), findsOneWidget);
      for (final (key, id) in [(desk.devicesHelpHowKey, HelpId.linkedDevices), (desk.devicesHelpExampleKey, HelpId.linkExample)]) {
        await tester.ensureVisible(find.byKey(key));
        await tester.tap(find.byKey(key));
        await tester.pump();
        final at = container.read(deskNavProvider);
        expect(at.route, DeskRoute.settingsHelp);
        expect((at.arg! as HelpAt).id, id);
      }
      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await tester.pump(const Duration(seconds: 1));
    });
  });
}
