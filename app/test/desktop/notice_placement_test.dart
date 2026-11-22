// SPDX-License-Identifier: Apache-2.0
// Where the desktop draws notices: cards at the window's top right under the page's top bar,
// on Home in the page under the slot, the plain confirmation in the status bar, cards stepping aside for a menu, Esc closing the newest.
import 'package:epic_wallet/src/desktop/app/shell.dart';
import 'package:epic_wallet/src/desktop/app/tour.dart' show TourTarget;
import 'package:epic_wallet/src/desktop/app/window_placement.dart' show deskWindowMinSize;
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/contacts_transfer.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/ui/notices.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<ProviderContainer> _open(WidgetTester tester, {Size size = const Size(1440, 900), DeskRoute route = DeskRoute.settingsAbout}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero))]);
  addTearDown(c.dispose);
  await tester.runAsync(() => c.read(deskProvider.notifier).refresh());
  c.read(deskNavProvider.notifier).reset(route);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildDeskTheme(Brightness.dark),
        home: Consumer(builder: (_, ref, _) => DeskShell(at: ref.watch(deskNavProvider))),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  return c;
}

extension on ProviderContainer {
  NoticeNotifier get notices => read(noticeProvider.notifier);
  NoticeBoard get board => read(noticeProvider);
}

Finder get _cards => find.byType(NoticeCard);

/// Frames enough for a card to come in or leave (240 ms) and the stack to lay out.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// The cards on screen, top first.
List<Rect> _rects(WidgetTester tester) => [for (final e in _cards.evaluate()) tester.getRect(find.byWidget(e.widget))]..sort((a, b) => a.top.compareTo(b.top));

Future<void> _end(WidgetTester tester, ProviderContainer c) async {
  c.notices.clear();
  await _settle(tester);
}

void main() {
  setUpAll(initializeDateFormatting);

  group('a card on the desktop', () {
    testWidgets('sits under the page top bar, never over its buttons', (tester) async {
      final c = await _open(tester, route: DeskRoute.contacts);
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      await _settle(tester);
      final card = tester.getRect(_cards);
      expect(card.top, greaterThanOrEqualTo(Ctl.titleBar + Ctl.topbar));
      expect(card.overlaps(tester.getRect(find.byType(ContactsMoreButton))), isFalse);
      await _end(tester, c);
    });

    testWidgets('its clock stops when the window is gone', (tester) async {
      final c = await _open(tester, route: DeskRoute.contacts);
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      await _settle(tester);
      await tester.pumpWidget(const SizedBox());
      // Nothing closed the card; a clock still running would fail the test as a pending timer.
      expect(c.board.cards, hasLength(1));
    });

    testWidgets('is 360 wide and 16 from the right at 1440 by 900', (tester) async {
      final c = await _open(tester);
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      await _settle(tester);
      final card = tester.getRect(_cards);
      expect(card.width, closeTo(360.u, 0.5));
      expect(1440 - card.right, closeTo(Sp.x4, 0.5));
      await _end(tester, c);
    });

    testWidgets('is inside the window at the smallest width, 16 from the right', (tester) async {
      final c = await _open(tester, size: deskWindowMinSize);
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      await _settle(tester);
      final card = tester.getRect(_cards);
      expect(card.left, greaterThanOrEqualTo(0));
      expect(card.right, lessThanOrEqualTo(deskWindowMinSize.width));
      expect(deskWindowMinSize.width - card.right, closeTo(Sp.x4, 0.5));
      expect(card.top, greaterThanOrEqualTo(Ctl.titleBar + Ctl.topbar));
      expect(tester.takeException(), isNull);
      await _end(tester, c);
    });

    testWidgets('up to three stack with 8 px between; the fourth waits', (tester) async {
      final c = await _open(tester);
      for (final n in ['One', 'Two', 'Three', 'Four']) {
        c.notices.show(n, level: NoticeLevel.info);
      }
      await _settle(tester);
      final rects = _rects(tester);
      expect(rects, hasLength(3));
      expect(rects[1].top - rects[0].bottom, 8);
      expect(rects[2].top - rects[1].bottom, 8);
      expect(c.board.waiting, 1);
      expect(find.text('Four'), findsNothing);
      await _end(tester, c);
    });

    testWidgets('has a close button that closes it', (tester) async {
      final c = await _open(tester);
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      await _settle(tester);
      await tester.tap(find.descendant(of: _cards, matching: find.byKey(noticeCloseKey)));
      await _settle(tester);
      expect(c.board.isEmpty, isTrue);
      expect(_cards, findsNothing);
    });
  });

  group('on Home, in the page', () {
    const stays = ['stays-1', 'stays-2', 'stays-3'];
    Finder lane() => find.descendant(of: find.byType(DeskNoticeLane), matching: _cards);
    // The notices that stay: the cards not in the lane, top first.
    List<Rect> slot(WidgetTester tester) {
      final passing = lane().evaluate().map((e) => e.widget).toSet();
      return [
        for (final e in find.byWidgetPredicate((w) => w is NoticeCard && w.notice.persistent).evaluate())
          if (!passing.contains(e.widget)) tester.getRect(find.byWidget(e.widget)),
      ]..sort((a, b) => a.top.compareTo(b.top));
    }

    // The passing card where the host draws it: the one that does not stay.
    Rect floating(WidgetTester tester) => tester.getRect(find.byWidgetPredicate((w) => w is NoticeCard && !w.notice.persistent));
    Rect balance(WidgetTester tester) => tester.getRect(find.byWidgetPredicate((w) => w is TourTarget && w.id == 'balance'));

    Future<ProviderContainer> open(WidgetTester tester, {Size size = const Size(1440, 900)}) async {
      final c = await _open(tester, size: size, route: DeskRoute.overview);
      for (final tag in stays) {
        c.notices.show('Payments wait until one answers.', title: 'No mailbox can be reached', level: NoticeLevel.warning, persistent: true, tag: tag);
      }
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      await _settle(tester);
      return c;
    }

    for (final size in [const Size(1440, 900), deskWindowMinSize]) {
      testWidgets('a card has the edge and the width of the notices that stay and covers nothing (${size.width.round()} wide)', (tester) async {
        final c = await open(tester, size: size);
        final held = slot(tester);
        expect(held, hasLength(3));
        final card = tester.getRect(lane());
        expect(card.left, closeTo(held.last.left, 0.5));
        expect(card.width, closeTo(held.last.width, 0.5));
        expect(card.top, closeTo(held.last.bottom + Sp.x4, 0.5));
        // The balance, with Send and Receive, starts under the card.
        final panel = balance(tester);
        expect(panel.top, closeTo(card.bottom + Sp.x4, 0.5));
        expect(card.left, closeTo(panel.left, 0.5));
        expect(card.width, closeTo(panel.width, 0.5));
        expect(tester.takeException(), isNull);
        await _end(tester, c);
      });
    }

    testWidgets('the balance is back under the slot when the card is gone', (tester) async {
      final c = await open(tester);
      c.notices.dismiss();
      await _settle(tester);
      expect(lane(), findsNothing);
      expect(balance(tester).top, closeTo(slot(tester).last.bottom + Sp.x4, 0.5));
      await _end(tester, c);
    });

    testWidgets('without a notice that stays the card is above the balance, at its edge', (tester) async {
      final c = await open(tester);
      for (final tag in stays) {
        c.notices.dismissTag(tag);
      }
      await _settle(tester);
      final card = tester.getRect(lane());
      final panel = balance(tester);
      expect(card.left, closeTo(panel.left, 0.5));
      expect(panel.top, closeTo(card.bottom + Sp.x4, 0.5));
      await _end(tester, c);
    });

    testWidgets('with the lane scrolled away the card is at the top right, under the top bar', (tester) async {
      final c = await open(tester, size: deskWindowMinSize);
      final position = Scrollable.of(tester.element(find.byType(DeskNoticeLane))).position;
      expect(position.maxScrollExtent, greaterThan(0));
      position.jumpTo(position.maxScrollExtent);
      await _settle(tester);
      expect(lane(), findsNothing);
      final card = floating(tester);
      expect(card.top, closeTo(deskToastTop, 0.5));
      expect(card.width, closeTo(deskNoticeWidth, 0.5));
      expect(deskWindowMinSize.width - card.right, closeTo(Sp.x4, 0.5));
      position.jumpTo(0);
      await _settle(tester);
      expect(lane(), findsOneWidget);
      await _end(tester, c);
    });

    testWidgets('pushed under the window\'s bottom by the notices that stay, the card is at the top right', (tester) async {
      final c = await _open(tester, size: deskWindowMinSize, route: DeskRoute.overview);
      for (var i = 0; i < 12; i++) {
        c.notices.show('Payments wait until one answers.', title: 'No mailbox can be reached', level: NoticeLevel.warning, persistent: true, tag: 'stays-$i');
      }
      await _settle(tester);
      expect(tester.getRect(find.byType(DeskNoticeLane)).top, greaterThan(deskWindowMinSize.height), reason: 'the lane is out of view');
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      await _settle(tester);
      expect(lane(), findsNothing);
      final card = floating(tester);
      expect(card.top, closeTo(deskToastTop, 0.5));
      expect(deskWindowMinSize.width - card.right, closeTo(Sp.x4, 0.5));
      // With room again the card is back in the page.
      for (var i = 0; i < 12; i++) {
        c.notices.dismissTag('stays-$i');
      }
      await _settle(tester);
      expect(lane(), findsOneWidget);
      await _end(tester, c);
    });

    testWidgets('on another page the card is at the top right, under the top bar', (tester) async {
      final c = await open(tester);
      c.read(deskNavProvider.notifier).go(DeskRoute.contacts);
      await _settle(tester);
      expect(find.byType(DeskNoticeLane), findsNothing);
      expect(floating(tester).top, closeTo(deskToastTop, 0.5));
      await _end(tester, c);
    });

    testWidgets('an arriving payment stays in the slot; off Home it also passes once as a card', (tester) async {
      final c = await _open(tester, route: DeskRoute.overview);
      c.notices.show('12.5 EPIC arrived', level: NoticeLevel.success, persistent: true, announce: true, event: true);
      await _settle(tester);
      // On Home: the slot only.
      expect(_cards, findsOneWidget);
      expect(lane(), findsNothing);
      c.notices.dismiss();
      c.read(deskNavProvider.notifier).go(DeskRoute.contacts);
      await _settle(tester);
      c.notices.show('3 EPIC arrived', level: NoticeLevel.success, persistent: true, announce: true, event: true);
      await _settle(tester);
      // On another page: the usual card, under the top bar.
      expect(tester.getRect(_cards).top, closeTo(deskToastTop, 0.5));
      // It passes; the notice waits in Home's slot.
      await tester.pump(const Duration(seconds: 8));
      await _settle(tester);
      expect(_cards, findsNothing);
      expect(c.board.staying, hasLength(1));
      c.read(deskNavProvider.notifier).go(DeskRoute.overview);
      await _settle(tester);
      expect(_cards, findsOneWidget);
      expect(lane(), findsNothing);
      await _end(tester, c);
    });
  });

  group('a plain confirmation', () {
    testWidgets('shows in the status bar and not as a card', (tester) async {
      final c = await _open(tester);
      c.notices.show('Saved', level: NoticeLevel.success);
      await _settle(tester);
      expect(_cards, findsNothing);
      expect(find.descendant(of: find.byType(DeskQuietLine), matching: find.text('Saved')), findsOneWidget);
      await _end(tester, c);
    });

    testWidgets('has no close button', (tester) async {
      final c = await _open(tester);
      c.notices.show('Saved', level: NoticeLevel.success);
      await _settle(tester);
      expect(find.byKey(noticeCloseKey), findsNothing);
      await _end(tester, c);
    });
  });

  group('menus and Esc', () {
    testWidgets('cards step aside while a menu is open and come back when it closes', (tester) async {
      final c = await _open(tester, route: DeskRoute.contacts);
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      await _settle(tester);
      expect(find.text('Payment arrived'), findsOneWidget);
      final more = find.byType(ContactsMoreButton);
      await tester.tap(more);
      await _settle(tester);
      expect(find.byType(MenuItemButton).hitTestable(), findsWidgets);
      expect(find.text('Payment arrived'), findsNothing);
      expect(c.board.cards, hasLength(1), reason: 'stepping aside keeps it');
      await tester.tap(more);
      await _settle(tester);
      expect(find.text('Payment arrived'), findsOneWidget);
      await _end(tester, c);
    });

    testWidgets('Esc closes the newest card, one at a time', (tester) async {
      final c = await _open(tester);
      c.notices.show('Older', level: NoticeLevel.info);
      c.notices.show('Newer', level: NoticeLevel.info);
      await _settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _settle(tester);
      expect([for (final n in c.board.cards) n.text], ['Older']);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _settle(tester);
      expect(c.board.cards, isEmpty);
    });

    testWidgets('Esc leaves the status bar line alone', (tester) async {
      final c = await _open(tester);
      c.notices.show('Saved', level: NoticeLevel.success);
      await _settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _settle(tester);
      expect(c.board.quiet?.text, 'Saved');
      await _end(tester, c);
    });
  });
}
