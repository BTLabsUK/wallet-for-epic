// SPDX-License-Identifier: Apache-2.0
// The notice standard (app/README.md "Notifications"): the one engine's tiers (quiet line, card,
// Home's slot), levels and their timing, the queue, closing, dialogs, placement, semantics and
// large text.

import 'dart:async';

import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/home_slot.dart';
import 'package:epic_wallet/src/ui/kit/kit_tokens.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

const _second = Key('second');
const _slot = Key('home-slot');
const _bar = Key('bottom-bar');

/// Home's slot as the phone draws it: the first notice that stays, through NoticeSlotItem.
class _Slot extends ConsumerWidget {
  const _Slot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = slotNotices(ref.watch(noticeProvider));
    if (notices.isEmpty) return const SizedBox.shrink();
    return NoticeSlotItem(notices.first).build(context, ref, HomeSlotPage(pages: notices.length, page: 0, onLater: () {}));
  }
}

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) => SlotScaffold(
    appBar: AppBar(title: const Text('Home')),
    bottomNavigationBar: const SizedBox(key: _bar, height: 56),
    body: Column(
      children: [
        const KeyedSubtree(key: _slot, child: _Slot()),
        TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => SlotScaffold(
                key: _second,
                appBar: AppBar(title: const Text('Second')),
                body: const SizedBox.expand(),
              ),
            ),
          ),
          child: const Text('Open'),
        ),
      ],
    ),
  );
}

/// A phone screen with its docks. [size] is in logical pixels; [inset] is the status bar's height.
Future<ProviderContainer> _pump(
  WidgetTester tester, {
  Size size = const Size(1080 / 2.625, 2340 / 2.625),
  double inset = 0,
  double textScale = 1,
  bool accessible = false,
  bool reduceMotion = false,
  ThemeMode theme = ThemeMode.light,
}) async {
  tester.view.physicalSize = size * 2.625;
  tester.view.devicePixelRatio = 2.625;
  tester.view.padding = FakeViewPadding(top: inset * 2.625);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        themeMode: theme,
        theme: buildWalletTheme(protocolLight, Brightness.light),
        darkTheme: buildWalletTheme(protocolDark, Brightness.dark),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            accessibleNavigation: accessible,
            disableAnimations: reduceMotion,
          ),
          child: child!,
        ),
        home: const _Home(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(_Home)));
}

extension on ProviderContainer {
  NoticeNotifier get notices => read(noticeProvider.notifier);
  NoticeBoard get board => read(noticeProvider);
}

/// The texts of the cards in the board's order, shown and waiting.
List<String> _texts(ProviderContainer c) => [for (final n in c.board.cards) n.text];

/// A card on a screen (the dock's or Home's slot).
Finder get _card => find.byType(NoticeCard);

/// Where a passing card starts on the screen in front: the token under its bar.
double _underBar(WidgetTester tester) => tester.getRect(find.byType(AppBar).last).bottom + Kit.toastTop;
Finder get _quiet => find.byKey(noticeQuietKey);
Finder get _close => find.descendant(of: _card, matching: find.byKey(noticeCloseKey));

/// Ends a test that leaves a clock running.
Future<void> _end(WidgetTester tester, ProviderContainer c) async {
  c.notices.clear();
  await tester.pumpAndSettle();
}

/// A dialog, with its own notice line when [scoped].
Future<void> _openDialog(WidgetTester tester, {bool scoped = true}) async {
  final context = tester.element(find.byType(_Home));
  const body = Text('Dialog body');
  unawaited(
    showDialog<void>(
      context: context,
      builder: (_) => scoped
          ? NoticeScope(child: Dialog(child: Column(mainAxisSize: MainAxisSize.min, children: const [NoticeScopeLine(), body])))
          : const Dialog(child: body),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _closeDialog(WidgetTester tester) async {
  Navigator.of(tester.element(find.text('Dialog body'))).pop();
  await tester.pumpAndSettle();
}

String _textOf(Text t) => t.data ?? t.textSpan!.toPlainText();

void main() {
  group('the tier of a notice follows its content', () {
    final press = NoticeAction('Go', () {});
    Notice make({
      NoticeLevel level = NoticeLevel.success,
      String? title,
      NoticeAction? action,
      NoticeAction? secondary,
      List<NoticeAction> items = const [],
      double? progress,
      bool persistent = false,
    }) => Notice(0, 'Text', level: level, title: title, action: action, secondary: secondary, items: items, progress: progress, persistent: persistent);

    test('a success with nothing else is the quiet line, and has no close button', () {
      final n = make();
      expect(n.tier, NoticeTier.quiet);
      expect(n.closable, isFalse);
    });

    for (final (name, notice) in [
      ('a title', make(title: 'Title')),
      ('an action', make(action: press)),
      ('a secondary action', make(secondary: press)),
      ('items', make(items: [press])),
      ('progress', make(progress: 0.2)),
    ]) {
      test('a success with $name is a card', () {
        expect(notice.tier, NoticeTier.card);
        expect(notice.closable, isTrue);
      });
    }

    for (final level in [NoticeLevel.info, NoticeLevel.warning, NoticeLevel.error]) {
      test('a plain ${level.name} is a card, not the quiet line', () {
        expect(make(level: level).tier, NoticeTier.card);
      });
    }

    test('a persistent notice is the slot tier, whatever its level', () {
      for (final level in NoticeLevel.values) {
        final n = make(level: level, persistent: true);
        expect(n.tier, NoticeTier.slot, reason: level.name);
        expect(n.closable, isTrue);
      }
    });

    testWidgets('a plain success is drawn as the quiet chip and no card', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Saved', level: NoticeLevel.success);
      await tester.pumpAndSettle();
      expect(c.board.quiet?.text, 'Saved');
      expect(c.board.cards, isEmpty);
      expect(_quiet, findsOneWidget);
      expect(_card, findsNothing);
      await _end(tester, c);
    });

    testWidgets('an event is drawn as a card at the top and no quiet line', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      await tester.pumpAndSettle();
      expect(c.board.cards, hasLength(1));
      expect(c.board.quiet, isNull);
      expect(_card, findsOneWidget);
      expect(_quiet, findsNothing);
      await _end(tester, c);
    });

    testWidgets('a persistent notice is drawn in Home slot and never over the page', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Update ready', level: NoticeLevel.info, persistent: true);
      await tester.pumpAndSettle();
      expect(c.board.staying, hasLength(1));
      expect(c.board.cards, isEmpty);
      expect(c.board.visible, isEmpty);
      expect(find.descendant(of: find.byKey(_slot), matching: _card), findsOneWidget);
      expect(_card, findsOneWidget, reason: 'only in the slot: the dock shows nothing');
    });

    testWidgets('the quiet line shows the latest plain confirmation only', (tester) async {
      final c = await _pump(tester);
      c.notices.show('First', level: NoticeLevel.success);
      c.notices.show('Second', level: NoticeLevel.success);
      await tester.pumpAndSettle();
      expect(c.board.quiet?.text, 'Second');
      expect(find.text('Second'), findsOneWidget);
      expect(find.text('First'), findsNothing);
      await _end(tester, c);
    });

    testWidgets('the quiet line and a card are up together without touching each other', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Saved', level: NoticeLevel.success);
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      await tester.pumpAndSettle();
      expect(_quiet, findsOneWidget);
      expect(_card, findsOneWidget);
      expect(tester.getRect(_card).overlaps(tester.getRect(_quiet)), isFalse);
      await _end(tester, c);
    });
  });

  group('times', () {
    test('each level has its time, longer with an action or a screen reader', () {
      expect(noticeDuration(NoticeLevel.success), const Duration(seconds: 3));
      expect(noticeDuration(NoticeLevel.info), const Duration(seconds: 4));
      expect(noticeDuration(NoticeLevel.warning), const Duration(seconds: 6));
      expect(noticeDuration(NoticeLevel.error), const Duration(seconds: 8));
      expect(noticeDuration(NoticeLevel.success, action: true), const Duration(seconds: 5));
      expect(noticeDuration(NoticeLevel.info, action: true), const Duration(seconds: 5));
      expect(noticeDuration(NoticeLevel.warning, action: true), const Duration(seconds: 6));
      expect(noticeDuration(NoticeLevel.error, action: true, accessible: true), const Duration(seconds: 16));
    });

    for (final level in NoticeLevel.values) {
      testWidgets('a ${level.name} card leaves after its time', (tester) async {
        final c = await _pump(tester);
        final time = noticeDuration(level);
        // A success needs a title to be a card.
        c.notices.show('Hello', level: level, title: level == NoticeLevel.success ? 'Done' : null);
        await tester.pump(time - const Duration(milliseconds: 100));
        expect(c.board.cards, hasLength(1));
        expect(_card, findsOneWidget);
        await tester.pump(const Duration(milliseconds: 100));
        expect(c.board.cards, isEmpty);
        await tester.pumpAndSettle();
        expect(_card, findsNothing);
      });
    }

    testWidgets('the quiet line leaves after 3 seconds', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Saved', level: NoticeLevel.success);
      await tester.pump(const Duration(milliseconds: 2900));
      expect(c.board.quiet, isNotNull);
      await tester.pump(const Duration(milliseconds: 100));
      expect(c.board.quiet, isNull);
      await tester.pumpAndSettle();
      expect(_quiet, findsNothing);
    });

    testWidgets('with an action it shows 5 seconds', (tester) async {
      final c = await _pump(tester);
      c.notices.show('With action', level: NoticeLevel.info, action: NoticeAction('View', () {}));
      await tester.pump(const Duration(milliseconds: 4900));
      expect(c.board.cards, hasLength(1));
      await tester.pump(const Duration(milliseconds: 100));
      expect(c.board.cards, isEmpty);
    });

    testWidgets('a notice that leaves a closed sheet keeps the time it had left', (tester) async {
      final c = await _pump(tester);
      final sheet = Object();
      c.notices.enterScope(sheet);
      c.notices.show('Removed host.', level: NoticeLevel.info, action: NoticeAction('Undo', () {}));
      await tester.pump(const Duration(seconds: 2));
      c.notices.leaveScope(sheet);
      await tester.pump(const Duration(milliseconds: 2900));
      expect(c.board.cards, hasLength(1));
      await tester.pump(const Duration(milliseconds: 100));
      expect(c.board.cards, isEmpty);
    });

    testWidgets('a screen reader doubles the time', (tester) async {
      final c = await _pump(tester, accessible: true);
      c.notices.show('Slow', level: NoticeLevel.info);
      await tester.pump(const Duration(milliseconds: 7900));
      expect(c.board.cards, hasLength(1));
      await tester.pump(const Duration(milliseconds: 100));
      expect(c.board.cards, isEmpty);
    });

    testWidgets('a notice in Home slot has no clock', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Stays', level: NoticeLevel.info, persistent: true);
      await tester.pump(const Duration(minutes: 5));
      expect(c.board.staying, hasLength(1));
      expect(_card, findsOneWidget);
    });

    testWidgets('a card stays up across screens', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      await tester.pump(const Duration(seconds: 1));
      // The page is pushed from code: the card moved the button.
      unawaited(
        Navigator.of(tester.element(find.byType(_Home))).push(
          MaterialPageRoute<void>(builder: (_) => SlotScaffold(key: _second, appBar: AppBar(title: const Text('Second')), body: const SizedBox.expand())),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(_second), findsOneWidget);
      expect(find.text('Payment arrived'), findsOneWidget);
      Navigator.of(tester.element(find.byKey(_second))).pop();
      await tester.pumpAndSettle();
      expect(find.text('Payment arrived'), findsOneWidget);
      await _end(tester, c);
    });
  });

  group('holding the clock', () {
    testWidgets('pointing at a card holds the clock; moving off continues it, not restarts it', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Held', level: NoticeLevel.success, title: 'Done');
      // The card rides in first: it is in its place to point at.
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(_card));
      await tester.pump(const Duration(seconds: 20));
      expect(c.board.cards, hasLength(1));
      await mouse.moveTo(const Offset(5, 700));
      // About a second of the 3 was left: a restarted clock would still be up.
      await tester.pump(const Duration(milliseconds: 1200));
      expect(c.board.cards, isEmpty);
    });

    testWidgets("pointing at a notice in Home's slot holds no passing card", (tester) async {
      final c = await _pump(tester);
      c.notices.show('Stays', level: NoticeLevel.warning, persistent: true);
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.descendant(of: find.byKey(_slot), matching: _card)));
      await tester.pump();
      c.notices.show('Passes', level: NoticeLevel.success, title: 'Done');
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text('Passes'), findsNothing);
      expect(find.text('Stays'), findsOneWidget);
      await _end(tester, c);
    });

    testWidgets('pressing a card holds the clock until the finger is up', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Pressed', level: NoticeLevel.success, title: 'Done');
      await tester.pumpAndSettle();
      final finger = await tester.startGesture(tester.getCenter(_card));
      await tester.pump(const Duration(seconds: 20));
      expect(c.board.cards, hasLength(1));
      await finger.up();
      await tester.pump(const Duration(seconds: 3));
      expect(c.board.cards, isEmpty);
    });

    testWidgets('a click inside the card keeps it held while the mouse stays on it', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Held', level: NoticeLevel.info);
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(_card));
      await mouse.down(tester.getCenter(_card));
      await mouse.up();
      await tester.pump(const Duration(seconds: 20));
      expect(c.board.cards, hasLength(1));
      await _end(tester, c);
    });
  });

  group('the queue', () {
    testWidgets('a higher level goes in front of a lower one', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Note', level: NoticeLevel.info);
      c.notices.show('Broken', level: NoticeLevel.error);
      c.notices.show('Careful', level: NoticeLevel.warning);
      expect(_texts(c), ['Broken', 'Careful', 'Note']);
      await tester.pumpAndSettle();
      expect(find.text('Broken'), findsOneWidget);
      expect(find.text('Careful'), findsNothing);
      expect(find.text('Note'), findsNothing);
      await _end(tester, c);
    });

    testWidgets('within a level the older goes first', (tester) async {
      final c = await _pump(tester);
      c.notices.show('One', level: NoticeLevel.info);
      c.notices.show('Two', level: NoticeLevel.info);
      expect(_texts(c), ['One', 'Two']);
      await _end(tester, c);
    });

    testWidgets('three wait behind the one on show; over that the oldest of the lowest level is dropped', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Broken', level: NoticeLevel.error);
      c.notices.show('One', level: NoticeLevel.info);
      c.notices.show('Two', level: NoticeLevel.warning);
      c.notices.show('Three', level: NoticeLevel.info);
      expect(c.board.waiting, 3);
      c.notices.show('Four', level: NoticeLevel.info);
      expect(c.board.waiting, maxQueuedNotices);
      expect(_texts(c), ['Broken', 'Two', 'Three', 'Four'], reason: 'One was the oldest of the lowest level');
      await _end(tester, c);
    });

    testWidgets('the next one shows when the one on show leaves, on its own or closed', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Broken', level: NoticeLevel.error);
      c.notices.show('Two', level: NoticeLevel.warning);
      c.notices.show('Three', level: NoticeLevel.info);
      await tester.pump(noticeDuration(NoticeLevel.error));
      expect(c.board.visible.single.text, 'Two');
      c.notices.close(c.board.visible.single.id);
      expect(c.board.visible.single.text, 'Three');
      await tester.pumpAndSettle();
      expect(find.text('Three'), findsOneWidget);
      await _end(tester, c);
    });

    testWidgets('the same text again restarts the clock and does not queue twice', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Copied', level: NoticeLevel.info);
      final id = c.board.cards.single.id;
      await tester.pump(const Duration(seconds: 2));
      c.notices.show('Copied', level: NoticeLevel.info);
      expect(c.board.cards.single.id, id);
      await tester.pump(const Duration(milliseconds: 3900));
      expect(c.board.cards, hasLength(1));
      await tester.pump(const Duration(milliseconds: 200));
      expect(c.board.cards, isEmpty);
    });

    testWidgets('the same text again while it waits behind a higher level is one waiting notice', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Broken', level: NoticeLevel.error);
      c.notices.show('Copied', level: NoticeLevel.info);
      c.notices.show('Copied', level: NoticeLevel.info);
      expect(_texts(c), ['Broken', 'Copied']);
      await _end(tester, c);
    });

    testWidgets('a tagged notice updates in place, wherever it is', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Broken', level: NoticeLevel.error);
      c.notices.show('Checking 10%', level: NoticeLevel.info, tag: 'check');
      final id = c.board.tagged('check')!.id;
      c.notices.show('Checking 50%', level: NoticeLevel.info, tag: 'check');
      expect(c.board.tagged('check')!.id, id);
      expect(_texts(c), ['Broken', 'Checking 50%']);
      await _end(tester, c);
    });

    testWidgets('dismissTag takes the notice of that tag away', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Downloading', level: NoticeLevel.info, persistent: true, progress: 0.1, tag: 'update');
      c.notices.show('Other', level: NoticeLevel.info);
      c.notices.dismissTag('update');
      expect(c.board.tagged('update'), isNull);
      expect(c.board.staying, isEmpty);
      expect(_texts(c), ['Other']);
      await _end(tester, c);
    });
  });

  group('closing', () {
    testWidgets('a card has a close button; it closes the notice and runs onClose', (tester) async {
      final c = await _pump(tester);
      var closed = 0;
      c.notices.show('Payment arrived', level: NoticeLevel.info, onClose: () => closed++);
      await tester.pumpAndSettle();
      expect(_close, findsOneWidget);
      await tester.tap(_close);
      await tester.pumpAndSettle();
      expect(closed, 1);
      expect(c.board.isEmpty, isTrue);
      expect(_card, findsNothing);
    });

    testWidgets('a card in Home slot has a close button too, and it runs onClose', (tester) async {
      final c = await _pump(tester);
      var closed = 0;
      c.notices.show('Update ready', level: NoticeLevel.info, persistent: true, onClose: () => closed++);
      await tester.pumpAndSettle();
      expect(_close, findsOneWidget);
      await tester.tap(_close);
      await tester.pumpAndSettle();
      expect(closed, 1);
      expect(c.board.staying, isEmpty);
      expect(_card, findsNothing);
    });

    testWidgets('the quiet line has no close button', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Saved', level: NoticeLevel.success);
      await tester.pumpAndSettle();
      expect(find.byKey(noticeCloseKey), findsNothing);
      expect(find.descendant(of: _quiet, matching: find.byType(IconButton)), findsNothing);
      await _end(tester, c);
    });

    testWidgets('every level of card has a close button', (tester) async {
      final c = await _pump(tester);
      for (final level in NoticeLevel.values) {
        c.notices.clear();
        c.notices.show('Text', title: 'Title', level: level);
        await tester.pumpAndSettle();
        expect(_close, findsOneWidget, reason: level.name);
      }
      await _end(tester, c);
    });

    testWidgets('timing out does not run onClose', (tester) async {
      final c = await _pump(tester);
      var closed = 0;
      c.notices.show('Gone soon', level: NoticeLevel.info, onClose: () => closed++);
      await tester.pump(noticeDuration(NoticeLevel.info));
      await tester.pumpAndSettle();
      expect(c.board.isEmpty, isTrue);
      expect(closed, 0);
    });

    testWidgets('the action runs and closes the notice, without onClose', (tester) async {
      final c = await _pump(tester);
      var pressed = 0, closed = 0;
      c.notices.show('Paid', level: NoticeLevel.success, action: NoticeAction('View', () => pressed++), onClose: () => closed++);
      await tester.pumpAndSettle();
      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
      expect(pressed, 1);
      expect(closed, 0);
      expect(c.board.isEmpty, isTrue);
    });

    testWidgets('a secondary action sits before the action, runs and closes', (tester) async {
      final c = await _pump(tester);
      var later = 0, go = 0;
      c.notices.show(
        'Switch server?',
        level: NoticeLevel.warning,
        action: NoticeAction('Switch', () => go++),
        secondary: NoticeAction('Not now', () => later++),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('Not now')).right, lessThan(tester.getRect(find.text('Switch')).left));
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(later, 1);
      expect(go, 0);
      expect(c.board.isEmpty, isTrue);
    });

    testWidgets('a swipe sideways closes a card on the phone and runs onClose; a nudge does not', (tester) async {
      final c = await _pump(tester);
      var closed = 0;
      c.notices.show('Swipe me', level: NoticeLevel.info, onClose: () => closed++);
      await tester.pumpAndSettle();
      await tester.drag(_card, const Offset(8, 0));
      await tester.pumpAndSettle();
      expect(c.board.cards, hasLength(1));
      for (final dx in [250.0, -250.0]) {
        await tester.drag(_card, Offset(dx, 0));
        await tester.pumpAndSettle();
        expect(c.board.cards, isEmpty, reason: 'dx §dx');
        c.notices.show('Swipe me again', level: NoticeLevel.info, onClose: () => closed++);
        await tester.pumpAndSettle();
      }
      expect(closed, 2);
      await _end(tester, c);
    });

    testWidgets('closeNewest closes the newest card on show and leaves the quiet line', (tester) async {
      final c = await _pump(tester);
      c.notices.slots = 3;
      c.notices.show('Saved', level: NoticeLevel.success);
      c.notices.show('Older', level: NoticeLevel.info);
      c.notices.show('Newer', level: NoticeLevel.info);
      expect(c.notices.closeNewest(), isTrue);
      expect(_texts(c), ['Older']);
      expect(c.board.quiet?.text, 'Saved');
      expect(c.notices.closeNewest(), isTrue);
      expect(c.board.cards, isEmpty);
      expect(c.board.quiet?.text, 'Saved', reason: 'the quiet line has no close');
      expect(c.notices.closeNewest(), isFalse);
      await _end(tester, c);
    });

    testWidgets('closeNewest runs onClose', (tester) async {
      final c = await _pump(tester);
      var closed = 0;
      c.notices.show('Closable', level: NoticeLevel.info, onClose: () => closed++);
      c.notices.closeNewest();
      expect(closed, 1);
    });

    // Esc closes what floats. A notice in Home's slot is part of the page and may be off screen
    // (it shows on Home only), so only its own close button takes it away.
    testWidgets('closeNewest leaves a notice in Home slot', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Update ready', level: NoticeLevel.info, persistent: true);
      expect(c.notices.hasClosable, isFalse);
      expect(c.notices.closeNewest(), isFalse);
      expect(c.board.staying, hasLength(1));
    });
  });

  group('Home slot', () {
    testWidgets('a notice that stays appears in Home slot, not in the dock', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Update ready', level: NoticeLevel.info, persistent: true);
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byType(NoticeDock), matching: find.text('Update ready')), findsNothing);
      expect(find.descendant(of: find.byKey(_slot), matching: find.text('Update ready')), findsOneWidget);
    });

    testWidgets('it is not shown on a page pushed over Home, and is back on Home', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Update ready', level: NoticeLevel.info, persistent: true);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Update ready'), findsNothing);
      expect(c.board.staying, hasLength(1));
      Navigator.of(tester.element(find.byKey(_second))).pop();
      await tester.pumpAndSettle();
      expect(find.text('Update ready'), findsOneWidget);
    });

    testWidgets('one that arrives while a page is open is not shown on the page', (tester) async {
      final c = await _pump(tester);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      c.notices.show('Update ready', level: NoticeLevel.info, persistent: true);
      await tester.pumpAndSettle();
      expect(find.text('Update ready'), findsNothing);
      expect(c.board.visible, isEmpty);
    });

    testWidgets('the higher level comes first when more than one stays', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Info stays', level: NoticeLevel.info, persistent: true);
      c.notices.show('Warning stays', level: NoticeLevel.warning, persistent: true);
      expect([for (final n in slotNotices(c.board)) n.text], ['Warning stays', 'Info stays']);
      await tester.pumpAndSettle();
      expect(find.text('Warning stays'), findsOneWidget);
    });

    testWidgets('a card over the page does not replace a notice in the slot', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Update ready', level: NoticeLevel.info, persistent: true);
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      await tester.pumpAndSettle();
      expect(find.text('Update ready'), findsOneWidget);
      expect(find.text('Payment arrived'), findsOneWidget);
      await _end(tester, c);
    });

    testWidgets('news that stays also passes once as a card while Home is not on show', (tester) async {
      final c = await _pump(tester);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final id = c.notices.show('Payment arrived', level: NoticeLevel.success, persistent: true, announce: true);
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byType(NoticeDock), matching: find.text('Payment arrived')), findsOneWidget);
      expect(c.board.staying.single.id, id);
      expect(c.board.cards.single.passing, isTrue);
      expect(c.board.cards.single.tier, NoticeTier.card);
      // Its level's time, then it waits in Home's slot.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text('Payment arrived'), findsNothing);
      expect(c.board.cards, isEmpty);
      expect(c.board.staying.single.id, id);
      Navigator.of(tester.element(find.byKey(_second))).pop();
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byKey(_slot), matching: find.text('Payment arrived')), findsOneWidget);
      // Said again, it passes again and stays once.
      expect(c.notices.show('Payment arrived', level: NoticeLevel.success, persistent: true, announce: true), id);
      expect(c.board.cards.single.passing, isTrue);
      expect(c.board.staying, hasLength(1));
      await _end(tester, c);
    });

    testWidgets('closed as a passing card it is closed for good; with Home on show it is in the slot only', (tester) async {
      final c = await _pump(tester);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      c.notices.show('Payment arrived', level: NoticeLevel.success, persistent: true, announce: true);
      await tester.pumpAndSettle();
      await tester.tap(_close);
      await tester.pumpAndSettle();
      expect(c.board.cards, isEmpty);
      expect(c.board.staying, isEmpty);

      // Home comes on show: the card passing for a notice goes, the notice stays.
      c.notices.show('Payment arrived', level: NoticeLevel.success, persistent: true, announce: true);
      expect(c.board.cards, hasLength(1));
      c.notices.home = true;
      expect(c.board.cards, isEmpty);
      expect(c.board.staying, hasLength(1));
      c.notices.show('Another arrived', level: NoticeLevel.success, persistent: true, announce: true);
      expect(c.board.cards, isEmpty);
      expect(c.board.staying, hasLength(2));
      // Without `announce` one that stays never passes.
      c.notices.home = false;
      c.notices.show('Update ready', level: NoticeLevel.info, persistent: true);
      expect(c.board.cards, isEmpty);
      await _end(tester, c);
    });

    testWidgets('each payment is its own notice by its tag, and three stay at most', (tester) async {
      final c = await _pump(tester);
      c.notices.home = true;
      final opened = <String>[];
      int arrive(String payment) => c.notices.show(
        '5 EPIC arrived',
        level: NoticeLevel.success,
        persistent: true,
        announce: true,
        tag: 'payment-$payment',
        action: NoticeAction('View', () => opened.add(payment)),
      );
      final a = arrive('a');
      final b = arrive('b');
      expect(b, isNot(a));
      // The same payment said again is the same notice.
      expect(arrive('a'), a);
      expect([for (final n in c.board.staying) n.id], [a, b]);
      // Each View opens its own payment.
      c.board.staying.first.action!.onPressed();
      c.board.staying.last.action!.onPressed();
      expect(opened, ['a', 'b']);

      final d = arrive('d');
      final e = arrive('e');
      expect([for (final n in c.board.staying) n.id], [b, d, e], reason: 'the oldest left');
      // Off Home the one that leaves takes the card passing for it along.
      c.notices.home = false;
      final f = arrive('f');
      final g = arrive('g');
      expect([for (final n in c.board.staying) n.id], [e, f, g]);
      expect({for (final n in c.board.cards) n.id}, {f, g});
      // Other notices that stay are not counted.
      c.notices.show('Update ready', level: NoticeLevel.info, persistent: true);
      expect(c.board.staying, hasLength(4));
      await _end(tester, c);
    });
  });

  group('dialogs and covering routes', () {
    testWidgets('a notice raised in a dialog shows inside it, not in the dock', (tester) async {
      final c = await _pump(tester);
      await _openDialog(tester);
      c.notices.show('Wrong PIN', level: NoticeLevel.error);
      await tester.pumpAndSettle();
      expect(c.board.scoped, hasLength(1));
      expect(c.board.cards, isEmpty);
      expect(find.descendant(of: find.byType(Dialog), matching: find.text('Wrong PIN')), findsOneWidget);
      expect(find.text('Wrong PIN'), findsOneWidget);
      await _closeDialog(tester);
      await _end(tester, c);
    });

    testWidgets('a plain confirmation raised in a dialog shows inside it as the quiet line', (tester) async {
      final c = await _pump(tester);
      await _openDialog(tester);
      c.notices.show('Copied', level: NoticeLevel.success);
      await tester.pumpAndSettle();
      expect(c.board.scoped.single.tier, NoticeTier.quiet);
      expect(find.descendant(of: find.byType(Dialog), matching: find.text('Copied')), findsOneWidget);
      await _closeDialog(tester);
      await _end(tester, c);
    });

    testWidgets('what the dialog still showed passes on as a notice of its own when it closes', (tester) async {
      final c = await _pump(tester);
      await _openDialog(tester);
      c.notices.show('Wallet created', level: NoticeLevel.info);
      await tester.pumpAndSettle();
      await _closeDialog(tester);
      expect(c.board.scoped, isEmpty);
      expect(_texts(c), ['Wallet created']);
      expect(find.text('Wallet created'), findsOneWidget);
      await _end(tester, c);
    });

    testWidgets('an event never shows inside a dialog: it waits behind it, then shows', (tester) async {
      final c = await _pump(tester);
      await _openDialog(tester);
      c.notices.show('Payment arrived', level: NoticeLevel.info, event: true);
      await tester.pumpAndSettle();
      expect(c.board.scoped, isEmpty);
      expect(_texts(c), ['Payment arrived']);
      expect(find.text('Payment arrived'), findsNothing);
      await tester.pump(const Duration(seconds: 30));
      expect(_texts(c), ['Payment arrived'], reason: 'the clock stands still behind the dialog');
      await _closeDialog(tester);
      expect(find.text('Payment arrived'), findsOneWidget);
      await _end(tester, c);
    });

    testWidgets('the dock is blocked while its route is covered, and its clocks stand still', (tester) async {
      final c = await _pump(tester);
      await _openDialog(tester, scoped: false);
      expect(c.board.blocked, isTrue);
      c.notices.show('Held back', level: NoticeLevel.info);
      await tester.pump(const Duration(seconds: 30));
      expect(_texts(c), ['Held back']);
      expect(find.text('Held back'), findsNothing);
      await _closeDialog(tester);
      expect(c.board.blocked, isFalse);
      expect(find.text('Held back'), findsOneWidget);
      await _end(tester, c);
    });

    testWidgets('closeNewest does nothing while the dock is blocked', (tester) async {
      final c = await _pump(tester);
      await _openDialog(tester, scoped: false);
      c.notices.show('Held back', level: NoticeLevel.info);
      expect(c.notices.closeNewest(), isFalse);
      expect(_texts(c), ['Held back']);
      await _closeDialog(tester);
      await _end(tester, c);
    });

    testWidgets('a page pushed over the screen does not block the dock', (tester) async {
      final c = await _pump(tester);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(c.board.blocked, isFalse);
      c.notices.show('Over the page', level: NoticeLevel.info);
      await tester.pumpAndSettle();
      expect(find.text('Over the page'), findsOneWidget);
      await _end(tester, c);
    });
  });

  group('placement on the phone', () {
    for (final (name, size) in [('small', const Size(360, 640)), ('large', const Size(412, 915))]) {
      testWidgets('on a $name phone the card is under the bar at the content margins, takes its room and covers nothing', (tester) async {
        final c = await _pump(tester, size: size);
        final open = tester.getTopLeft(find.text('Open'));
        c.notices.show('Payment arrived', level: NoticeLevel.info);
        await tester.pumpAndSettle();
        final card = tester.getRect(_card);
        expect(card.top, _underBar(tester));
        expect(card.left, Kit.gutter);
        expect(size.width - card.right, Kit.gutter);
        expect(card.bottom, lessThan(size.height));
        final moved = tester.getTopLeft(find.text('Open'));
        expect(moved.dx, open.dx);
        expect(moved.dy, greaterThan(open.dy + card.height), reason: 'the content moved down by the card and its gaps');
        expect(card.bottom, lessThan(tester.getRect(find.widgetWithText(TextButton, 'Open')).top), reason: 'the card is over no control');
        expect(tester.takeException(), isNull);
        await _end(tester, c);
        expect(tester.getTopLeft(find.text('Open')), open, reason: 'the content is back where it was');
      });

      testWidgets('on a $name phone the card starts under the bar, which is below the status bar', (tester) async {
        final c = await _pump(tester, size: size, inset: 80);
        c.notices.show('Payment arrived', level: NoticeLevel.info);
        await tester.pumpAndSettle();
        expect(_underBar(tester), greaterThan(80 + Kit.toastTop));
        expect(tester.getRect(_card).top, _underBar(tester));
        await _end(tester, c);
      });

      testWidgets('on a $name phone the quiet chip is centred above the bottom bar', (tester) async {
        final c = await _pump(tester, size: size);
        c.notices.show('Saved', level: NoticeLevel.success);
        await tester.pumpAndSettle();
        final chip = tester.getRect(_quiet);
        expect(chip.center.dx, moreOrLessEquals(size.width / 2, epsilon: 1));
        expect(chip.bottom, lessThanOrEqualTo(tester.getRect(find.byKey(_bar)).top));
        expect(chip.left, greaterThanOrEqualTo(Kit.toastSide));
        expect(chip.right, lessThanOrEqualTo(size.width - Kit.toastSide));
        expect(tester.takeException(), isNull);
        await _end(tester, c);
      });

      testWidgets('on a $name phone a long notice with an action does not overflow', (tester) async {
        final c = await _pump(tester, size: size);
        c.notices.show(
          'Epicbox server epicbox.example.org is not answering. Switch to another one, or wait and the app tries again.',
          title: 'Server not answering',
          level: NoticeLevel.warning,
          action: NoticeAction('Switch', () {}),
          secondary: NoticeAction('Not now', () {}),
        );
        c.notices.show('A very long plain confirmation that has to wrap inside the chip and not run off the screen', level: NoticeLevel.success);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(tester.getRect(_card).right, lessThanOrEqualTo(size.width));
        expect(tester.getRect(_quiet).right, lessThanOrEqualTo(size.width));
        await _end(tester, c);
      });
    }

    testWidgets('under a short status bar the card sits the token below the bar', (tester) async {
      final c = await _pump(tester, inset: 24);
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      await tester.pumpAndSettle();
      expect(tester.getRect(_card).top, _underBar(tester));
      await _end(tester, c);
    });

    testWidgets("on a wide screen the card is as wide as the content's 600 column, inside its margins", (tester) async {
      final c = await _pump(tester, size: const Size(1000, 700));
      c.notices.show('Wide screen', level: NoticeLevel.info);
      await tester.pumpAndSettle();
      expect(tester.getSize(_card).width, 600 - 2 * Kit.gutter);
      expect(tester.getRect(_card).center.dx, 500);
      await _end(tester, c);
    });

    testWidgets('on a phone the card is the content width', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Phone', level: NoticeLevel.info);
      await tester.pumpAndSettle();
      expect(tester.getSize(_card).width, moreOrLessEquals(1080 / 2.625 - 2 * Kit.gutter, epsilon: 0.01));
      await _end(tester, c);
    });

    testWidgets('one card shows at a time, with 1 of N when more wait', (tester) async {
      final c = await _pump(tester);
      c.notices.show('One', level: NoticeLevel.info);
      await tester.pumpAndSettle();
      expect(find.text(_l.tourPhoneCounter(1, 1)), findsNothing);
      c.notices.show('Two', level: NoticeLevel.info);
      c.notices.show('Three', level: NoticeLevel.info);
      await tester.pumpAndSettle();
      expect(find.text(_l.tourPhoneCounter(1, 3)), findsOneWidget);
      expect(_card, findsOneWidget);
      c.notices.close(c.board.visible.single.id);
      await tester.pumpAndSettle();
      expect(find.text(_l.tourPhoneCounter(1, 2)), findsOneWidget);
      expect(find.text('Two'), findsOneWidget);
      await _end(tester, c);
    });
  });

  group('motion', () {
    testWidgets('with reduced motion a card is in place on the first frame, with no animation needed', (tester) async {
      final c = await _pump(tester, reduceMotion: true);
      c.notices.show('Now', level: NoticeLevel.info);
      await tester.pump();
      expect(_card, findsOneWidget);
      final fade = tester.widget<Opacity>(find.ancestor(of: _card, matching: find.byType(Opacity)).first);
      expect(fade.opacity, 1);
      expect(tester.getRect(_card).top, _underBar(tester));
      await _end(tester, c);
    });

    testWidgets('with reduced motion the quiet chip is in place on the first frame', (tester) async {
      final c = await _pump(tester, reduceMotion: true);
      c.notices.show('Saved', level: NoticeLevel.success);
      await tester.pump();
      final fade = tester.widget<Opacity>(find.ancestor(of: _quiet, matching: find.byType(Opacity)).first);
      expect(fade.opacity, 1);
      await _end(tester, c);
    });

    testWidgets('with reduced motion a card that leaves is gone on the next frame', (tester) async {
      final c = await _pump(tester, reduceMotion: true);
      c.notices.show('Now', level: NoticeLevel.info);
      await tester.pump();
      c.notices.clear();
      await tester.pump();
      expect(_card, findsNothing);
    });

    testWidgets('without reduced motion a card takes 240 ms to come in', (tester) async {
      final c = await _pump(tester);
      expect(noticeMotion, const Duration(milliseconds: 240));
      c.notices.show('Now', level: NoticeLevel.info);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final fade = tester.widget<Opacity>(find.ancestor(of: _card, matching: find.byType(Opacity)).first);
      expect(fade.opacity, inExclusiveRange(0, 1));
      await tester.pump(const Duration(milliseconds: 240));
      final done = tester.widget<Opacity>(find.ancestor(of: _card, matching: find.byType(Opacity)).first);
      expect(done.opacity, 1);
      await _end(tester, c);
    });
  });

  group('large text', () {
    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('every level fits at text scale 2 (${theme.name})', (tester) async {
        final c = await _pump(tester, textScale: 2, theme: theme);
        for (final level in NoticeLevel.values) {
          c.notices.clear();
          c.notices.show(
            'Version 1.4.0 could not be installed. Please try again later.',
            level: level,
            action: NoticeAction('Try again', () {}),
            progress: level == NoticeLevel.info ? 0.4 : null,
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: level.name);
          final card = tester.getRect(_card);
          expect(card.left, greaterThanOrEqualTo(0));
          expect(card.right, lessThanOrEqualTo(1080 / 2.625));
          expect(card.top, _underBar(tester));
          expect(find.text('Try again'), findsOneWidget);
        }
        await _end(tester, c);
      });
    }

    testWidgets('a long title is cut to two lines, its detail to six', (tester) async {
      final c = await _pump(tester, textScale: 2);
      const title = 'Your payment to the contact could not be sent because the contact cannot be reached right now at all';
      const detail = 'The wallet tried every address it knows for the contact and none of them answered. Nothing was spent, and you can try again later.';
      c.notices.show(detail, title: title, level: NoticeLevel.error);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final texts = tester.widgetList<Text>(find.descendant(of: _card, matching: find.byType(Text))).where((t) {
        final s = _textOf(t);
        return s == title || s == detail;
      });
      expect(texts, hasLength(2));
      for (final t in texts) {
        expect(t.maxLines, _textOf(t) == title ? 2 : 6);
      }
      await _end(tester, c);
    });

    testWidgets('words alone are the whole report and get six lines', (tester) async {
      final c = await _pump(tester);
      const words = 'The recipient declined a payment. Nothing was paid, and the coins are spendable again.';
      c.notices.show(words, level: NoticeLevel.warning);
      await tester.pumpAndSettle();
      final text = tester.widgetList<Text>(find.descendant(of: _card, matching: find.byType(Text))).singleWhere((t) => _textOf(t) == words);
      expect(text.maxLines, 6);
      await _end(tester, c);
    });

    testWidgets('the quiet chip fits at text scale 2', (tester) async {
      final c = await _pump(tester, textScale: 2);
      c.notices.show('A long plain confirmation that wraps at a large text size', level: NoticeLevel.success);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getRect(_quiet).right, lessThanOrEqualTo(1080 / 2.625));
      await _end(tester, c);
    });

    testWidgets('a notice in Home slot fits at text scale 2', (tester) async {
      final c = await _pump(tester, textScale: 2);
      c.notices.show(
        'A newer version is ready to install. It takes a minute.',
        title: 'Update ready',
        level: NoticeLevel.info,
        persistent: true,
        action: NoticeAction('Install', () {}),
        secondary: NoticeAction('Not now', () {}),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getRect(_card).right, lessThanOrEqualTo(1080 / 2.625));
    });
  });

  group('semantics', () {
    testWidgets('a card is a live region with the level and the whole text, once', (tester) async {
      final handle = tester.ensureSemantics();
      final c = await _pump(tester);
      const long =
          'Could not reach the node. The payment is unchanged and stays in Activity, where you can send it again. Nothing is lost while it waits, '
          'and you can keep using the wallet.';
      c.notices.show(long, level: NoticeLevel.error);
      await tester.pumpAndSettle();
      final label = '${_l.noticeLevelError}: $long';
      expect(find.bySemanticsLabel(label), findsOneWidget);
      expect(tester.getSemantics(find.bySemanticsLabel(label)), isSemantics(isLiveRegion: true));
      // The same words again are the same notice: no second node to announce.
      c.notices.show(long, level: NoticeLevel.error);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(label), findsOneWidget);
      await _end(tester, c);
      handle.dispose();
    });

    testWidgets('a title and its detail are read as one', (tester) async {
      final handle = tester.ensureSemantics();
      final c = await _pump(tester);
      c.notices.show('Free some space, then try again.', title: 'Wallet not saved', level: NoticeLevel.error);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('${_l.noticeLevelError}: Wallet not saved. Free some space, then try again.'), findsOneWidget);
      await _end(tester, c);
      handle.dispose();
    });

    testWidgets('the quiet line is a live region too', (tester) async {
      final handle = tester.ensureSemantics();
      final c = await _pump(tester);
      c.notices.show('Saved', level: NoticeLevel.success);
      await tester.pumpAndSettle();
      final label = '${_l.noticeLevelSuccess}: Saved';
      expect(find.bySemanticsLabel(label), findsOneWidget);
      expect(tester.getSemantics(find.bySemanticsLabel(label)), isSemantics(isLiveRegion: true));
      await _end(tester, c);
      handle.dispose();
    });

    testWidgets('the close button has a label and is a button', (tester) async {
      final handle = tester.ensureSemantics();
      final c = await _pump(tester);
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      await tester.pumpAndSettle();
      final close = find.descendant(of: _card, matching: find.bySemanticsLabel(_l.commonClose));
      expect(close, findsOneWidget);
      expect(tester.getSemantics(close), isSemantics(isButton: true));
      await _end(tester, c);
      handle.dispose();
    });
  });

  group('items and progress', () {
    testWidgets('a digest folds its items and the chevron unfolds them; an item runs and closes', (tester) async {
      final c = await _pump(tester);
      var opened = '';
      c.notices.show(
        '3 new updates',
        level: NoticeLevel.info,
        items: [NoticeAction('2 invoices', () => opened = 'invoices'), NoticeAction('1 withdrawal', () => opened = 'withdrawals')],
      );
      await tester.pumpAndSettle();
      expect(find.byKey(noticeItemsKey), findsNothing, reason: 'folded at first');
      await tester.tap(find.byKey(noticeUnfoldKey));
      await tester.pumpAndSettle();
      expect(find.byKey(noticeItemsKey), findsOneWidget);
      expect(find.text('2 invoices'), findsOneWidget);
      expect(find.text('1 withdrawal'), findsOneWidget);
      await tester.tap(find.text('1 withdrawal'));
      await tester.pumpAndSettle();
      expect(opened, 'withdrawals');
      expect(c.board.isEmpty, isTrue);
    });

    testWidgets('an unfolded digest holds the clock, a folded one lets it run', (tester) async {
      final c = await _pump(tester);
      c.notices.show('3 new updates', level: NoticeLevel.info, items: [NoticeAction('2 invoices', () {})]);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(noticeUnfoldKey));
      await tester.pump(const Duration(seconds: 30));
      expect(c.board.cards, hasLength(1));
      await tester.tap(find.byKey(noticeUnfoldKey));
      await tester.pump(noticeDuration(NoticeLevel.info, action: true));
      expect(c.board.cards, isEmpty);
    });

    testWidgets('progress draws a line, updates in place and keeps the card up', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Downloading 10%', level: NoticeLevel.info, progress: 0.1, progressLabel: 'Download', tag: 'update');
      await tester.pumpAndSettle();
      final id = c.board.tagged('update')!.id;
      expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 0.1);
      c.notices.show('Downloading 50%', level: NoticeLevel.info, progress: 0.5, progressLabel: 'Download', tag: 'update');
      await tester.pumpAndSettle();
      expect(c.board.tagged('update')!.id, id);
      expect(find.text('Downloading 50%'), findsOneWidget);
      expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 0.5);
      await tester.pump(const Duration(minutes: 2));
      expect(c.board.tagged('update'), isNotNull, reason: 'work in progress has no clock');
      c.notices.dismissTag('update');
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('a progress notice in Home slot updates in place and moves nothing', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Downloading 10%', level: NoticeLevel.info, persistent: true, progress: 0.1, tag: 'update');
      await tester.pumpAndSettle();
      final open = tester.getTopLeft(find.text('Open'));
      c.notices.show('Downloading 60%', level: NoticeLevel.info, persistent: true, progress: 0.6, tag: 'update');
      await tester.pumpAndSettle();
      expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 0.6);
      expect(tester.getTopLeft(find.text('Open')), open);
    });
  });

  group('the card draws', () {
    testWidgets('a one-line notice keeps its action beside it', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Copied', level: NoticeLevel.info, action: NoticeAction('View', () {}));
      await tester.pumpAndSettle();
      final text = tester.getRect(find.text('Copied'));
      final button = tester.getRect(find.text('View'));
      expect(button.left, greaterThan(text.right));
      expect(text.center.dy, moreOrLessEquals(button.center.dy, epsilon: 4));
      await _end(tester, c);
    });

    testWidgets('words alone are in the regular weight; a title is 600 over regular words', (tester) async {
      final c = await _pump(tester);
      FontWeight? weight(String text) => tester.widget<Text>(find.descendant(of: _card, matching: find.text(text))).style?.fontWeight;
      c.notices.show('The node did not answer.', level: NoticeLevel.warning);
      await tester.pumpAndSettle();
      expect(weight('The node did not answer.'), FontWeight.w400);
      c.notices.clear();
      await tester.pumpAndSettle();
      c.notices.show('Nothing was spent.', title: 'Not sent', level: NoticeLevel.error);
      await tester.pumpAndSettle();
      expect(weight('Not sent'), FontWeight.w600);
      expect(weight('Nothing was spent.'), isNot(FontWeight.w600));
      await _end(tester, c);
    });
  });

  group('clear', () {
    testWidgets('clear empties every place at once', (tester) async {
      final c = await _pump(tester);
      c.notices.show('Saved', level: NoticeLevel.success);
      c.notices.show('Payment arrived', level: NoticeLevel.info);
      c.notices.show('Waiting', level: NoticeLevel.info);
      c.notices.show('Update ready', level: NoticeLevel.info, persistent: true);
      await tester.pumpAndSettle();
      expect(c.board.isEmpty, isFalse);
      c.notices.clear();
      expect(c.board.isEmpty, isTrue);
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
      expect(_quiet, findsNothing);
    });

    testWidgets('clear empties a notice shown inside a dialog', (tester) async {
      final c = await _pump(tester);
      await _openDialog(tester);
      c.notices.show('Wrong PIN', level: NoticeLevel.error);
      c.notices.clear();
      await tester.pumpAndSettle();
      expect(c.board.scoped, isEmpty);
      expect(find.text('Wrong PIN'), findsNothing);
      await _closeDialog(tester);
    });
  });

  testWidgets('a notice built from words follows a language switch', (tester) async {
    Widget app(Locale locale) => ProviderScope(
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildWalletTheme(protocolLight, Brightness.light),
        home: const _Home(),
      ),
    );
    await tester.pumpWidget(app(const Locale('en')));
    final c = ProviderScope.containerOf(tester.element(find.byType(_Home)));
    c.notices.show(
      _l.phoneTourOffer,
      level: NoticeLevel.info,
      persistent: true,
      words: (l) => (text: l.phoneTourOffer, title: null, action: l.deskSetHelpTourStart, secondary: l.pairNotNow),
    );
    await tester.pumpAndSettle();
    expect(find.text(_l.phoneTourOffer), findsOneWidget);
    final pl = lookupAppLocalizations(const Locale('pl'));
    expect(pl.phoneTourOffer, isNot(_l.phoneTourOffer));
    await tester.pumpWidget(app(const Locale('pl')));
    await tester.pumpAndSettle();
    expect(find.text(pl.phoneTourOffer), findsOneWidget);
    expect(find.text(_l.phoneTourOffer), findsNothing);
    c.notices.clear();
    await tester.pumpAndSettle();
  });
}
