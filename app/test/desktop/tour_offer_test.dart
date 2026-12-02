// SPDX-License-Identifier: Apache-2.0
// The desktop's tour offer (app/tour.dart offerDeskTour): after the unlock, while the tour is
// unseen, a notice that stays at the top of Overview asks, with Start tour and Not now. Start
// tour opens the tour; Not now or the close mark saves it as seen; left alone it never goes; a
// lock takes it and, unanswered, it is asked again; seen, it is not asked.
import 'package:epic_wallet/src/desktop/app/shell.dart';
import 'package:epic_wallet/src/desktop/app/tour.dart';
import 'package:epic_wallet/src/desktop/data/desk_store.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show AppLocalizations, appLocalizationsDelegates, englishStrings;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/ui/notices.dart' show NoticeTier, noticeCloseKey, noticeProvider;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

void main() {
  late DeskStore store;

  /// Overview in the shell, the wallet open; the store says [seen].
  Future<ProviderContainer> pump(WidgetTester tester, {bool seen = false}) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    store = DeskStore(MemorySecretStore());
    if (seen) await tester.runAsync(store.saveTourSeen);
    final boot = (await tester.runAsync(() => DeskBoot.load(store)))!;
    final container = ProviderContainer(
      overrides: [
        deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero)),
        deskStoreProvider.overrideWithValue(store),
        deskBootProvider.overrideWithValue(boot),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DeskShell(at: DeskLocation(DeskRoute.overview)),
        ),
      ),
    );
    await settle(tester);
    return container;
  }

  /// What the shell does after the unlock (deskTourAuto is off under `flutter test`).
  Future<bool> offer(WidgetTester tester) async {
    final up = (await tester.runAsync(() => offerDeskTour(tester.element(find.byType(DeskShell)))))!;
    await settle(tester);
    return up;
  }

  Finder notice() => find.byKey(const ValueKey('overview-notice-$deskTourOfferTag'));
  Finder inNotice(Finder f) => find.descendant(of: notice(), matching: f);

  Future<void> saved(WidgetTester tester, bool seen) async {
    await tester.runAsync(() async {
      await pumpEventQueue();
      expect((await store.settings()).tourSeen, seen);
    });
  }

  Future<void> end(WidgetTester tester, ProviderContainer c) async {
    c.read(deskTourProvider.notifier).close();
    c.read(noticeProvider.notifier).clear();
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('unseen: the offer stays at the top of Overview, marks nothing, and Start tour opens the tour', (tester) async {
    final c = await pump(tester);
    expect(await offer(tester), isTrue);
    expect(notice(), findsOneWidget);
    expect(inNotice(find.text(_l.phoneTourOffer)), findsOneWidget);
    expect(c.read(noticeProvider).tagged(deskTourOfferTag)!.tier, NoticeTier.slot);
    expect(c.read(deskTourProvider).open, isFalse);
    // It never goes by itself.
    await tester.pump(const Duration(seconds: 30));
    await settle(tester);
    expect(notice(), findsOneWidget);
    await saved(tester, false);
    await tester.tap(inNotice(find.text(_l.deskSetHelpTourStart)));
    await settle(tester);
    expect(c.read(deskTourProvider).open, isTrue);
    expect(notice(), findsNothing);
    await saved(tester, true);
    await end(tester, c);
  });

  testWidgets('Not now puts it away and saves the tour as seen; the tour stays closed', (tester) async {
    final c = await pump(tester);
    await offer(tester);
    await tester.tap(inNotice(find.text(_l.deskAppNotNow)));
    await settle(tester);
    expect(notice(), findsNothing);
    expect(c.read(deskTourProvider).open, isFalse);
    expect(c.read(deskTourProvider).seen, isTrue);
    await saved(tester, true);
    expect(await offer(tester), isFalse);
    await end(tester, c);
  });

  testWidgets('the close mark puts it away and saves the tour as seen', (tester) async {
    final c = await pump(tester);
    await offer(tester);
    await tester.tap(inNotice(find.byKey(noticeCloseKey)));
    await settle(tester);
    expect(notice(), findsNothing);
    expect(c.read(deskTourProvider).open, isFalse);
    await saved(tester, true);
    await end(tester, c);
  });

  testWidgets('unanswered, a lock takes it and the next unlock asks again', (tester) async {
    final c = await pump(tester);
    await offer(tester);
    // The board is emptied on lock.
    c.read(noticeProvider.notifier).clear();
    await settle(tester);
    expect(notice(), findsNothing);
    await saved(tester, false);
    expect(await offer(tester), isTrue);
    expect(notice(), findsOneWidget);
    await end(tester, c);
  });

  testWidgets('seen before: no offer', (tester) async {
    final c = await pump(tester, seen: true);
    expect(await offer(tester), isFalse);
    expect(notice(), findsNothing);
    await end(tester, c);
  });
}

/// Bounded: the shell's lights and the tour's motion never settle.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}
