// SPDX-License-Identifier: Apache-2.0
// An update in the status bar's line (app/now_slot.dart) and in Settings › About › Updates
// (app/update_notice.dart): nothing without an update; Update available is a line by itself →
// Downloading 42 % → … is ready · Restart now, whose press asks "Epic Cash … is ready" (Restart
// now / Later), never by itself; a failed step says so in a card and in the line and offers the
// next way; a copy that cannot install updates opens the download page at every step and says
// so; About carries the button for the step and the page's address. One card, "Version … is
// available." with Update, passes once per version, also across a restart; no strip.
import 'dart:async';
import 'dart:io';

import 'package:epic_wallet/src/tor_build.dart';
import 'package:epic_wallet/src/btlabs_public.dart' show WalletDesktopFile, walletUpdateDownloads;
import 'package:epic_wallet/src/desktop/app/shell.dart';
import 'package:epic_wallet/src/desktop/data/desk_update.dart';
import 'package:epic_wallet/src/desktop/data/desk_store.dart' show DeskBoot, deskBootProvider;
import 'package:epic_wallet/src/desktop/data/desk_update_apply.dart' show DeskUpdateApplier, DmgApplier, deskUpdateApplierProvider;
import 'package:epic_wallet/src/desktop/data/files.dart' show deskOpenUrlProvider;
import 'package:epic_wallet/src/desktop/screens/settings/settings_about.dart';
import 'package:epic_wallet/src/desktop/screens/settings/prefs.dart' show settingsPrefsProvider;
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show AppLocalizations, appLocalizationsDelegates, englishStrings;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pair_shot_fonts.dart';

final _l = englishStrings;

const _v = '99.1.0';
const _manual = 'This copy cannot install updates itself.';
final _file = WalletDesktopFile(url: Uri.parse('${walletUpdateDownloads}EpicCashDesktop-$_v-x86_64.AppImage'), sha256: 'a' * 64, size: 100);

DeskUpdateState _state(DeskUpdatePhase phase, {bool inApp = true, double? progress, String? problem}) => DeskUpdateState(
  phase,
  version: _v,
  page: deskReleasesUrl,
  file: inApp ? _file : null,
  progress: progress,
  problem: problem,
  download: phase == DeskUpdatePhase.ready ? File('/nowhere/$_v') : null,
);

/// The controller in a given state; records the steps asked of it.
class _Fake extends DeskUpdateController {
  _Fake(this.initial, {this.restartOk = false, this.downloadEnds});

  final DeskUpdateState initial;
  final bool restartOk;

  /// The state a download ends in; null: it stays as it was.
  final DeskUpdateState? downloadEnds;
  int downloads = 0, restarts = 0, retries = 0;

  /// Runs inside restart(), while the button's widget may be on its way out.
  Future<void> Function()? beforeReturn;

  @override
  DeskUpdateState build() => initial;

  /// The controller moves on by itself (the download's progress, its end).
  void set(DeskUpdateState s) => state = s;

  @override
  Future<void> download() async {
    downloads++;
    if (downloadEnds != null) state = downloadEnds!;
  }

  @override
  Future<bool> restart() async {
    restarts++;
    await beforeReturn?.call();
    return restartOk;
  }

  @override
  Future<bool> retry() async {
    retries++;
    return restartOk;
  }

  @override
  Future<void> check({bool byHand = false}) async {}

  @override
  Future<void> detect() async {}
}

void main() {
  // The app's fonts: the 1024 px case measures whether the line fits as the user sees it. The
  // test font draws every glyph a full em wide, about twice Montserrat.
  setUpAll(loadShotFonts);
  late _Fake fake;
  late List<String> opened;
  late int quits;
  const shell = DeskShell(at: DeskLocation(DeskRoute.overview));
  const about = Scaffold(body: SettingsAboutScreen());

  /// Bounded: a busy button's spinner, or the locked wallet after a quit, never settles.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  Future<ProviderContainer> pump(
    WidgetTester tester,
    DeskUpdateState s, {
    Widget home = shell,
    Size size = const Size(1280, 800),
    bool restartOk = false,
    DeskUpdateState? downloadEnds,
    DeskUpdateApplier? applier,
    Map<String, dynamic>? prefs,
    bool seen = true,
  }) async {
    // Most tests are about the line: the version's card has passed already.
    prefs ??= seen ? {'updateSeen': _v} : null;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    fake = _Fake(s, restartOk: restartOk, downloadEnds: downloadEnds);
    opened = [];
    quits = 0;
    final container = ProviderContainer(overrides: [
      deskUpdateProvider.overrideWith(() => fake),
      deskOpenUrlProvider.overrideWithValue((url) async {
        opened.add(url);
        return true;
      }),
      deskQuitProvider.overrideWithValue(() async => quits++),
      if (applier != null) deskUpdateApplierProvider.overrideWithValue(applier),
      if (prefs != null) deskBootProvider.overrideWithValue(DeskBoot(prefs: prefs)),
    ]);
    addTearDown(container.dispose);
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildDeskTheme(Brightness.dark),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ));
    await settle(tester);
    return container;
  }

  Finder line() => find.byKey(const ValueKey('now-update'));
  Finder act() => find.byKey(const ValueKey('about-update-act'));
  Finder ready() => find.byKey(const ValueKey('update-ready'));
  Finder card() => find.text(_l.updateAvailable(_v));

  /// The board emptied: a passing card's timer must not outlive the test.
  void clear(ProviderContainer c) => c.read(noticeProvider.notifier).clear();
  String tip(WidgetTester tester) => tester.widget<Tooltip>(find.descendant(of: line(), matching: find.byType(Tooltip)).first).message!;

  /// Taps [target] and lets the restart's real awaits (the quit) run.
  Future<void> tapAndRun(WidgetTester tester, Finder target) async {
    // About is taller than the test window since the Contact row came in: scroll to it first.
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(target);
      await tester.pump();
      // Real time, bounded: under a loaded full run 300 ms was not always enough.
      for (var i = 0; i < 20 && quits == 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await settle(tester);
  }

  testWidgets('in a 1024 px window the lights drop their names so the line shows whole; at 1600 they keep them', (tester) async {
    Finder named() => find.descendant(of: find.byKey(const ValueKey('status-bar')), matching: find.text('Epicbox'));
    await pump(tester, _state(DeskUpdatePhase.available), size: const Size(1024, 700));
    expect(line(), findsOneWidget);
    expect(named(), findsNothing);
    expect(tester.getRect(line()).right, lessThanOrEqualTo(tester.getRect(find.byKey(const ValueKey('bar-net-mode'))).left));
    await tester.pumpWidget(const SizedBox());
    await pump(tester, _state(DeskUpdatePhase.available), size: const Size(1600, 900));
    expect(named(), findsOneWidget);
  });

  testWidgets('no update: no line in the slot', (tester) async {
    for (final phase in [DeskUpdatePhase.idle, DeskUpdatePhase.checking, DeskUpdatePhase.latest, DeskUpdatePhase.failed]) {
      await pump(tester, DeskUpdateState(phase));
      expect(line(), findsNothing, reason: '$phase');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Update available is a line by itself (no dot to find first); a click downloads, the line says Restart now and no dialog comes; its press asks; Later keeps Restart now', (tester) async {
    await pump(tester, _state(DeskUpdatePhase.available), downloadEnds: _state(DeskUpdatePhase.ready));
    expect(line(), findsOneWidget);
    expect(find.byKey(const ValueKey('now-update-dot')), findsNothing);
    expect(find.descendant(of: line(), matching: find.text(_l.deskUpdAvailable)), findsOneWidget);
    expect(find.descendant(of: line(), matching: find.text(_v)), findsOneWidget);
    expect(tip(tester), contains('Download $_v'));
    // Information, no gold: the info dot, and the version in the line's dim words.
    expect(tester.widget<EStatusDot>(find.descendant(of: line(), matching: find.byType(EStatusDot))).tone, ETone.info);
    expect(tester.widget<Text>(find.descendant(of: line(), matching: find.text(_v))).style?.fontWeight, isNull);
    await tester.tap(line());
    await tester.pumpAndSettle();
    expect(fake.downloads, 1);
    expect(opened, isEmpty);
    expect(ready(), findsNothing, reason: 'the checked download only changes the line');
    expect(find.descendant(of: line(), matching: find.text(_l.deskUpdRestartNow)), findsOneWidget);
    expect(tester.widget<Text>(find.descendant(of: line(), matching: find.text(_l.deskUpdRestartNow))).style?.fontWeight, FontWeight.w600);
    await tester.tap(line());
    await tester.pumpAndSettle();
    expect(ready(), findsOneWidget);
    expect(find.text(_l.deskUpdReadyTitle), findsOneWidget);
    expect(find.text(_l.deskUpdReadyBody), findsOneWidget);
    await tester.tap(find.widgetWithText(EButton, _l.deskUpdLater));
    await tester.pumpAndSettle();
    expect(ready(), findsNothing);
    expect(fake.restarts, 0);
    expect(find.descendant(of: line(), matching: find.text(_l.deskUpdRestartNow)), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  }, skip: !inAppUpdates);

  testWidgets('macOS: the checked disk image opens and the app closes; the user replaces the app', (tester) async {
    const hint = 'The app closes and the disk image opens: drag BT Wallet into Applications and replace the old one. Move Epic Cash Desktop, if it is there, to the Bin.';
    await pump(tester, _state(DeskUpdatePhase.available), downloadEnds: _state(DeskUpdatePhase.ready), restartOk: true, applier: const DmgApplier());
    await tester.tap(line());
    await tester.pumpAndSettle();
    expect(ready(), findsNothing);
    await tester.tap(line());
    await tester.pumpAndSettle();
    expect(ready(), findsOneWidget);
    expect(find.descendant(of: ready(), matching: find.text('$_v is ready')), findsOneWidget);
    expect(find.descendant(of: ready(), matching: find.text(hint)), findsOneWidget);
    expect(find.text('Restart now'), findsNothing);
    await tester.tap(find.widgetWithText(EButton, _l.deskUpdLater));
    await tester.pumpAndSettle();
    expect(find.descendant(of: line(), matching: find.text(_l.deskUpdOpenDmg)), findsOneWidget);
    expect(tip(tester), contains(hint));
    await tester.tap(line());
    await tester.pumpAndSettle();
    await tapAndRun(tester, find.widgetWithText(EButton, _l.deskUpdOpenDmg));
    expect((fake.restarts, quits), (1, 1));
    await tester.pumpWidget(const SizedBox());
  }, skip: !inAppUpdates);

  testWidgets('the ready dialog: Restart now restarts and quits', (tester) async {
    await pump(tester, _state(DeskUpdatePhase.available), downloadEnds: _state(DeskUpdatePhase.ready), restartOk: true);
    await tester.tap(line());
    await tester.pumpAndSettle();
    await tester.tap(line());
    await tester.pumpAndSettle();
    await tapAndRun(tester, find.widgetWithText(EButton, _l.deskUpdRestartNow));
    expect(fake.restarts, 1);
    expect(quits, 1);
    await tester.pumpWidget(const SizedBox());
  }, skip: !inAppUpdates);

  testWidgets('Restart now during a send: no dialog, the app says it cannot quit yet; a download that failed: a card and the line say so', (tester) async {
    final container = await pump(tester, _state(DeskUpdatePhase.available), downloadEnds: _state(DeskUpdatePhase.ready));
    final done = Completer<void>();
    final send = container.read(deskSendingProvider.notifier).during(() => done.future);
    await tester.pump();
    Future<void> run() async {
      // The send's line moves without end: no settling while it shows.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.tap(line());
    await run();
    expect(fake.downloads, 1);
    expect(find.descendant(of: line(), matching: find.text(_l.deskUpdRestartNow)), findsOneWidget);
    await tester.tap(line());
    await run();
    expect(ready(), findsNothing, reason: 'a send is under way');
    expect(find.text(_l.deskShellNotQuitTitle), findsOneWidget);
    expect(fake.restarts, 0);
    clear(container);
    done.complete();
    await send;
    await tester.pumpWidget(const SizedBox());

    final c = await pump(tester, _state(DeskUpdatePhase.available), downloadEnds: _state(DeskUpdatePhase.available, problem: 'The download stopped.'));
    await tester.tap(line());
    await tester.pumpAndSettle();
    expect(ready(), findsNothing);
    expect(find.descendant(of: line(), matching: find.text(_l.deskUpdFailed)), findsOneWidget);
    final failed = find.ancestor(of: find.text('The download stopped.'), matching: find.byType(NoticeCard));
    expect(failed, findsOneWidget);
    expect(find.descendant(of: failed, matching: find.text(_l.deskUpdTryAgain)), findsOneWidget);
    clear(c);
    await tester.pumpWidget(const SizedBox());
  }, skip: !inAppUpdates);

  testWidgets('a copy that cannot install updates: the line opens the download page and says so', (tester) async {
    await pump(tester, _state(DeskUpdatePhase.available, inApp: false));
    expect(find.descendant(of: line(), matching: find.text(_l.deskUpdAvailable)), findsOneWidget);
    expect(tip(tester), allOf(contains('Opens the download page'), contains(_manual)));
    await tester.tap(line());
    await tester.pumpAndSettle();
    expect(fake.downloads, 0);
    expect(opened, [deskReleasesUrl]);
    expect(ready(), findsNothing);
    await tester.pumpWidget(const SizedBox());
  }, skip: !inAppUpdates);

  testWidgets('a narrow window keeps the line and its words in the status bar', (tester) async {
    await pump(tester, _state(DeskUpdatePhase.available), size: const Size(900, 800));
    expect(line(), findsOneWidget);
    expect(find.descendant(of: line(), matching: find.textContaining(_v)), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  }, skip: !inAppUpdates);

  testWidgets('Update ready: the line asks, then restarts; one that fails does not quit', (tester) async {
    Future<void> restartNow() async {
      await tester.tap(line());
      await tester.pumpAndSettle();
      expect(ready(), findsOneWidget);
      await tapAndRun(tester, find.widgetWithText(EButton, _l.deskUpdRestartNow));
    }

    await pump(tester, _state(DeskUpdatePhase.ready), restartOk: true);
    expect(find.descendant(of: line(), matching: find.text(_l.deskUpdRestartNow)), findsOneWidget);
    expect(ready(), findsNothing);
    await restartNow();
    expect(fake.restarts, 1);
    expect(quits, 1);
    await tester.pumpWidget(const SizedBox());

    await pump(tester, _state(DeskUpdatePhase.ready));
    await restartNow();
    expect(fake.restarts, 1);
    expect(quits, 0);
    await tester.pumpWidget(const SizedBox());
  }, skip: !inAppUpdates);

  testWidgets('Settings › About: the download page is a link at the end of the status line', (tester) async {
    await pump(tester, const DeskUpdateState(DeskUpdatePhase.latest), home: about);
    // One row: the status, the link, the small Check button; no address, no copy button, no Open.
    expect(find.widgetWithText(ELink, _l.deskSetAboutDownloadPage), findsOneWidget);
    expect(find.text('releases.lab.invalid/releases'), findsNothing);
    final card = find.widgetWithText(ESetGroup, _l.deskSetFrameAbout);
    expect(find.descendant(of: card, matching: find.byType(ECopyButton)), findsNothing);
    expect(find.descendant(of: card, matching: find.widgetWithText(EButton, 'Open')), findsNothing);
    expect(find.widgetWithText(EButton, _l.deskSetAboutCheckNow), findsOneWidget);
    expect(act(), findsNothing);
    await tester.ensureVisible(find.widgetWithText(ELink, _l.deskSetAboutDownloadPage));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ELink, _l.deskSetAboutDownloadPage));
    await tester.pumpAndSettle();
    expect(opened, [deskReleasesUrl]);
  }, skip: !inAppUpdates);

  testWidgets('Settings › About: each step has its button, and it does the step', (tester) async {
    for (final (s, title, label, inApp, checks) in [
      (_state(DeskUpdatePhase.available), 'Update available: $_v', 'Download and install', true, true),
      (_state(DeskUpdatePhase.available, problem: 'The download stopped.'), 'Could not download the update', 'Try again', true, true),
      (_state(DeskUpdatePhase.ready), '$_v is ready', 'Restart to update', true, false),
      (_state(DeskUpdatePhase.ready, problem: 'The new version could not be put in place.'), 'Could not install the update', 'Open the download page', true, true),
      (_state(DeskUpdatePhase.unfinished, inApp: false), 'Update did not finish. Try again.', 'Try again', false, false),
      (_state(DeskUpdatePhase.available, inApp: false), 'Update available: $_v', 'Open the download page', false, true),
    ]) {
      final why = '${s.phase} ${s.problem} ${s.file != null}';
      await pump(tester, s, home: about, downloadEnds: _state(DeskUpdatePhase.ready));
      expect(find.text(title), findsOneWidget, reason: why);
      expect(tester.widget<EButton>(act()).label, label, reason: why);
      expect(find.widgetWithText(EButton, _l.deskSetAboutCheckNow), checks ? findsOneWidget : findsNothing, reason: why);
      expect(find.textContaining(_manual), inApp ? findsNothing : findsOneWidget, reason: why);
      await tapAndRun(tester, act());
      switch (label) {
        case 'Download and install' || 'Try again' when s.phase == DeskUpdatePhase.available:
          expect(fake.downloads, 1, reason: why);
          expect(ready(), findsNothing, reason: '$why: the checked download does not ask by itself');
        case 'Restart to update':
          expect(ready(), findsOneWidget, reason: '$why: the press asks first');
          await tapAndRun(tester, find.widgetWithText(EButton, _l.deskUpdRestartNow));
          expect(fake.restarts, 1, reason: why);
        case 'Try again':
          expect(fake.retries, 1, reason: why);
        default:
          expect(opened, [deskReleasesUrl], reason: why);
      }
      await tester.pumpWidget(const SizedBox());
    }
  }, skip: !inAppUpdates);

  testWidgets('Settings › About while it downloads: the percent, and the button waits', (tester) async {
    await pump(tester, _state(DeskUpdatePhase.downloading, progress: 0.42), home: about);
    expect(find.text('Downloading 42%'), findsOneWidget);
    final b = tester.widget<EButton>(act());
    expect(b.busy, isTrue);
    expect(b.onPressed, isNull);
  }, skip: !inAppUpdates);

  testWidgets('Restart to update from About: the app still quits when About is gone by then', (tester) async {
    final show = ValueNotifier(true);
    await pump(
      tester,
      _state(DeskUpdatePhase.ready),
      restartOk: true,
      home: Scaffold(body: ValueListenableBuilder<bool>(valueListenable: show, builder: (_, on, _) => on ? const SettingsAboutScreen() : const SizedBox())),
    );
    fake.beforeReturn = () async {
      show.value = false;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    };
    await tester.ensureVisible(act());
    await tester.tap(act());
    await tester.pumpAndSettle();
    await tapAndRun(tester, find.widgetWithText(EButton, _l.deskUpdRestartNow));
    expect(act(), findsNothing);
    expect(fake.restarts, 1);
    expect(quits, 1);
  }, skip: !inAppUpdates);

  test('checks 20 s after the wallet opens, then every hour', () {
    expect(deskUpdateFirst, const Duration(seconds: 20));
    expect(deskUpdateEvery, const Duration(hours: 1));
  });

  group('the update card', () {
    testWidgets('Update available: one card names the version, Update downloads; no strip; the line stays; seen on the next start', (tester) async {
      final c = await pump(tester, _state(DeskUpdatePhase.available), seen: false);
      expect(card(), findsOneWidget);
      expect(find.ancestor(of: card(), matching: find.byType(NoticeCard)), findsOneWidget);
      expect(find.byKey(const ValueKey('update-strip')), findsNothing);
      expect(line(), findsOneWidget);
      expect(c.read(settingsPrefsProvider).updateSeen, _v);
      expect(c.read(settingsPrefsProvider).toJson()['updateSeen'], _v);
      await tester.tap(find.descendant(of: find.byType(NoticeCard), matching: find.text(_l.deskUpdStripAct)));
      await tester.pumpAndSettle();
      expect(fake.downloads, 1);
      expect(opened, isEmpty);
      expect(card(), findsNothing);
      clear(c);
      await tester.pumpWidget(const SizedBox());

      final again = await pump(tester, _state(DeskUpdatePhase.available), prefs: {'updateSeen': _v});
      expect(card(), findsNothing);
      expect(line(), findsOneWidget);
      clear(again);
    });

    testWidgets('only for an update offered: not downloading, ready, failed or without one', (tester) async {
      for (final s in [
        DeskUpdateState(DeskUpdatePhase.idle),
        DeskUpdateState(DeskUpdatePhase.latest),
        _state(DeskUpdatePhase.downloading, progress: 0.42),
        _state(DeskUpdatePhase.ready),
        _state(DeskUpdatePhase.available, problem: 'nope'),
      ]) {
        final c = await pump(tester, s, seen: false);
        expect(card(), findsNothing, reason: '${s.phase} ${s.problem}');
        clear(c);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a newer version than the seen one brings the card back', (tester) async {
      final c = await pump(tester, _state(DeskUpdatePhase.available), prefs: {'updateSeen': '99.0.9'});
      expect(card(), findsOneWidget);
      clear(c);
    });

    testWidgets('after the card the line changes in place: Downloading 42 %, then Restart now; no second card, no dialog', (tester) async {
      final c = await pump(tester, _state(DeskUpdatePhase.available), seen: false);
      expect(card(), findsOneWidget);
      clear(c);
      await tester.pump();
      fake.set(_state(DeskUpdatePhase.downloading, progress: 0.42));
      await settle(tester);
      expect(find.descendant(of: line(), matching: find.text(_l.deskUpdDownloading('42'))), findsOneWidget);
      expect(find.byType(NoticeCard), findsNothing);
      fake.set(_state(DeskUpdatePhase.ready));
      await settle(tester);
      expect(line(), findsOneWidget);
      expect(find.descendant(of: line(), matching: find.text(_l.deskUpdRestartNow)), findsOneWidget);
      expect(find.byType(NoticeCard), findsNothing);
      expect(ready(), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
