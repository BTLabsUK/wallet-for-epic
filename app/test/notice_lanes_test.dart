// SPDX-License-Identifier: Apache-2.0
// Where a passing card shows on the phone (app/README.md "Notifications"): in the screen's own
// layout, under its header, where it takes its room and covers nothing; the row under a finger
// stays where it is; the move is one eased push and release.

import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/kit/kit_headers.dart';
import 'package:epic_wallet/src/ui/kit/kit_icons.dart';
import 'package:epic_wallet/src/ui/kit/kit_tokens.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _small = Size(360, 640);
const _large = Size(412, 915);
const _inset = 24.0;
const _rowHeight = 56.0;
const _text = 'Could not send';
const _footKey = Key('foot');

Widget _rows(int count, {bool slack = false}) => ListView(
  padding: EdgeInsets.zero,
  children: [
    for (var i = 0; i < count; i++) SizedBox(height: _rowHeight, child: Align(alignment: Alignment.centerLeft, child: Text('Row $i'))),
    if (slack) const NoticeSlack(),
  ],
);

/// A flow's screen (Send, Receive): the flow header, then a list.
Widget _flow({int rows = 40}) => SlotScaffold(
  body: SafeArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KitFlowHeader(title: 'Receive', onLeading: () {}, onHelp: () {}),
        Expanded(child: _rows(rows)),
      ],
    ),
  ),
);

/// A tab (Contacts, Settings): the tab's title with a button, then a list.
Widget _tab({int rows = 40, String title = 'Contacts', bool slack = false}) => SlotScaffold(
  body: SafeArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KitTabTitle(title, trailing: KitIconButton(icon: KitIcons.add, label: 'Add', onPressed: () {})),
        Expanded(child: _rows(rows, slack: slack)),
      ],
    ),
  ),
);

/// A page pushed from a tab: the back link and the title, then a list.
Widget _page({int rows = 40}) => Builder(
  builder: (context) => SlotScaffold(
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KitPageHeader(backLabel: 'Back', onBack: () => Navigator.of(context).maybePop(), title: 'Details', onHelp: () {}),
          Expanded(child: _rows(rows)),
        ],
      ),
    ),
  ),
);

/// A screen with no header of the kit.
Widget _bare({int rows = 40}) => SlotScaffold(body: SafeArea(child: _rows(rows)));

/// Payments: the title scrolls with the list, and the lane is in the list under it.
Widget _titleInList() => SlotScaffold(
  body: SafeArea(
    child: CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: KitTabTitle('Payments', lane: false, trailing: KitIconButton(icon: KitIcons.add, label: 'More', onPressed: () {}))),
        const SliverToBoxAdapter(child: NoticeLane.header(lead: KitTabTitle.laneLead, gap: 0)),
        SliverList.list(children: [for (var i = 0; i < 40; i++) SizedBox(height: _rowHeight, child: Text('Row $i'))]),
      ],
    ),
  ),
);

/// Send's amount step: the header, the amount in a list, and a keypad pinned at the foot.
Widget _keypad() => SlotScaffold(
  body: SafeArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KitFlowHeader(title: 'Send', onLeading: () {}, onHelp: () {}),
        Expanded(child: _rows(3)),
        const NoticeLane(gap: 0, hold: false),
        const SizedBox(key: _footKey, height: 260, child: Placeholder()),
      ],
    ),
  ),
);

Future<ProviderContainer> _pump(WidgetTester tester, Widget home, {Size size = _small, bool reduceMotion = false}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: _inset * 3);
  addTearDown(tester.view.reset);
  addTearDown(() => NoticeLanes.clock = DateTime.now);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildWalletTheme(protocolLight, Brightness.light),
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion), child: child!),
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(SlotScaffold).first));
}

extension on ProviderContainer {
  NoticeNotifier get notices => read(noticeProvider.notifier);
}

Finder get _card => find.byType(NoticeCard);

Rect _cardRect(WidgetTester tester) => tester.getRect(_card);
double _top(WidgetTester tester, String text) => tester.getTopLeft(find.text(text)).dy;
double _pixels(WidgetTester tester) => tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;

void _show(ProviderContainer c) => c.notices.show(_text, level: NoticeLevel.error);

Future<void> _end(WidgetTester tester, ProviderContainer c) async {
  c.notices.clear();
  await tester.pumpAndSettle();
}

/// What [read] gives frame by frame over [ms].
Future<List<double>> _frames(WidgetTester tester, double Function() read, {int ms = 400}) async {
  await tester.pump();
  final out = <double>[read()];
  for (var at = 0; at < ms; at += 16) {
    await tester.pump(const Duration(milliseconds: 16));
    out.add(read());
  }
  return out;
}

/// No control of the header is under the card.
void _coversNoButton(WidgetTester tester) {
  final card = _cardRect(tester);
  for (final button in tester.widgetList(find.byType(KitIconButton))) {
    final rect = tester.getRect(find.byWidget(button));
    expect(card.overlaps(rect), isFalse, reason: 'the card $card is over a header button $rect');
  }
  for (final link in find.byType(InkWell).evaluate()) {
    final box = link.renderObject! as RenderBox;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    expect(card.overlaps(rect), isFalse, reason: 'the card $card is over a control $rect');
  }
}

void main() {
  group('placement', () {
    for (final size in [_small, _large]) {
      final at = '${size.width.round()}x${size.height.round()}';

      testWidgets('$at flow header: the card has its room under the bar and the content moves down', (tester) async {
        final c = await _pump(tester, _flow(), size: size);
        final before = _top(tester, 'Row 0');
        final title = tester.getRect(find.text('Receive'));
        _show(c);
        await tester.pumpAndSettle();
        final card = _cardRect(tester);
        expect(find.descendant(of: find.byType(KitFlowHeader), matching: _card), findsOneWidget);
        expect(card.top, _inset + Kit.flowHeader + KitFlowHeader.laneLead);
        expect(card.left, Kit.gutter);
        expect(card.right, size.width - Kit.gutter);
        expect(tester.getRect(find.text('Receive')), title, reason: 'the header stays');
        _coversNoButton(tester);
        expect(_top(tester, 'Row 0'), before + card.height + KitFlowHeader.laneLead + KitFlowHeader.laneGap);
        await _end(tester, c);
        expect(_top(tester, 'Row 0'), before);
      });

      testWidgets('$at tab title: the card has its room under the title and the list moves down', (tester) async {
        final c = await _pump(tester, _tab(), size: size);
        final before = _top(tester, 'Row 0');
        _show(c);
        await tester.pumpAndSettle();
        final card = _cardRect(tester);
        expect(find.descendant(of: find.byType(KitTabTitle), matching: _card), findsOneWidget);
        expect(card.top, greaterThanOrEqualTo(tester.getRect(find.text('Contacts')).bottom));
        expect(card.left, Kit.gutter);
        expect(card.right, size.width - Kit.gutter);
        _coversNoButton(tester);
        expect(_top(tester, 'Row 0'), before + card.height + KitTabTitle.laneLead + KitTabTitle.laneGap);
        await _end(tester, c);
        expect(_top(tester, 'Row 0'), before);
      });

      testWidgets('$at pushed page: the card has its room under the title and the list moves down', (tester) async {
        final c = await _pump(tester, _page(), size: size);
        final before = _top(tester, 'Row 0');
        _show(c);
        await tester.pumpAndSettle();
        final card = _cardRect(tester);
        expect(find.descendant(of: find.byType(KitPageHeader), matching: _card), findsOneWidget);
        expect(card.top, greaterThanOrEqualTo(tester.getRect(find.text('Details')).bottom));
        expect(card.left, Kit.gutter);
        _coversNoButton(tester);
        expect(_top(tester, 'Row 0'), before + card.height + 12);
        await _end(tester, c);
        expect(_top(tester, 'Row 0'), before);
      });

      testWidgets('$at no header: the card has its room at the top, under the status bar, and the body moves down', (tester) async {
        final c = await _pump(tester, _bare(), size: size);
        final before = _top(tester, 'Row 0');
        _show(c);
        await tester.pumpAndSettle();
        final card = _cardRect(tester);
        expect(find.descendant(of: find.byType(NoticeDock), matching: _card), findsOneWidget);
        expect(card.top, _inset + Kit.toastTop);
        expect(card.left, Kit.gutter);
        expect(_top(tester, 'Row 0'), before + Kit.toastTop + card.height + 8);
        expect(tester.getRect(find.byType(ListView)).top, card.bottom + 8);
        expect(_top(tester, 'Row 0'), greaterThan(before));
        await _end(tester, c);
        expect(_top(tester, 'Row 0'), before);
      });
    }

    testWidgets('one card, in one place', (tester) async {
      final c = await _pump(tester, _tab());
      _show(c);
      await tester.pumpAndSettle();
      expect(_card, findsOneWidget);
      expect(find.descendant(of: find.byType(NoticeDock), matching: _card), findsNothing);
      await _end(tester, c);
    });

    testWidgets('a lane in a list shows the card while in view; scrolled away, the top of the screen takes it', (tester) async {
      final c = await _pump(tester, _titleInList());
      _show(c);
      await tester.pumpAndSettle();
      var card = _cardRect(tester);
      expect(find.descendant(of: find.byType(NoticeDock), matching: _card), findsNothing);
      expect(card.top, greaterThanOrEqualTo(tester.getRect(find.text('Payments')).bottom));
      _coversNoButton(tester);
      await _end(tester, c);

      tester.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(400);
      await tester.pumpAndSettle();
      final view = tester.getRect(find.byType(CustomScrollView));
      _show(c);
      await tester.pumpAndSettle();
      card = _cardRect(tester);
      expect(find.descendant(of: find.byType(NoticeDock), matching: _card), findsOneWidget);
      expect(card.top, _inset + Kit.toastTop);
      expect(tester.getRect(find.byType(CustomScrollView)).top, greaterThan(view.top), reason: 'the list starts under the card');
      await _end(tester, c);
    });

    testWidgets('over a keypad the card shows above it: the keypad and the header never move', (tester) async {
      final c = await _pump(tester, _keypad());
      final foot = tester.getRect(find.byKey(_footKey));
      final title = tester.getRect(find.text('Send'));
      final amount = _top(tester, 'Row 0');
      // A finger on the keys just before.
      await tester.tapAt(foot.center);
      _show(c);
      final tops = await _frames(tester, () => tester.getRect(find.byKey(_footKey)).top);
      expect(tops.toSet(), {foot.top}, reason: 'the keypad stays in every frame');
      final card = _cardRect(tester);
      expect(card.bottom, lessThanOrEqualTo(foot.top));
      expect(card.top, greaterThan(title.bottom));
      expect(tester.getRect(find.text('Send')), title);
      expect(_top(tester, 'Row 0'), amount, reason: 'the amount stays too');
      _coversNoButton(tester);
      await _end(tester, c);
      expect(tester.getRect(find.byKey(_footKey)), foot);
    });

    testWidgets('a tab off show keeps no card; the tab on show has it', (tester) async {
      final tab = ValueNotifier(0);
      addTearDown(tab.dispose);
      final c = await _pump(
        tester,
        ValueListenableBuilder<int>(
          valueListenable: tab,
          builder: (context, on, _) => IndexedStack(
            index: on,
            children: [
              NoticeLanes(active: on == 0, child: _tab(title: 'Contacts')),
              NoticeLanes(active: on == 1, child: _tab(title: 'Settings')),
            ],
          ),
        ),
      );
      _show(c);
      await tester.pumpAndSettle();
      expect(find.byType(NoticeCard, skipOffstage: false), findsOneWidget);
      expect(_cardRect(tester).top, greaterThanOrEqualTo(tester.getRect(find.text('Contacts')).bottom));
      tab.value = 1;
      await tester.pumpAndSettle();
      expect(find.byType(NoticeCard, skipOffstage: false), findsOneWidget);
      expect(_card, findsOneWidget);
      expect(_cardRect(tester).top, greaterThanOrEqualTo(tester.getRect(find.text('Settings')).bottom));
      await _end(tester, c);
    });

    testWidgets('a pushed screen takes the card at once, and gives it back', (tester) async {
      final c = await _pump(tester, _tab());
      _show(c);
      await tester.pumpAndSettle();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(MaterialPageRoute<void>(builder: (_) => _page()));
      await tester.pumpAndSettle();
      expect(_card, findsOneWidget);
      expect(find.descendant(of: find.byType(KitPageHeader), matching: _card), findsOneWidget);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(_card, findsOneWidget);
      expect(find.descendant(of: find.byType(KitTabTitle), matching: _card), findsOneWidget);
      await _end(tester, c);
    });
  });

  group('the row under the finger', () {
    for (final (name, screen) in [('flow header', _flow), ('tab title', _tab), ('pushed page', _page), ('no header', _bare)]) {
      testWidgets('$name: a card that comes after a press leaves the rows where they are', (tester) async {
        final c = await _pump(tester, screen());
        final before = _top(tester, 'Row 5');
        await tester.tapAt(tester.getCenter(find.text('Row 5')));
        await tester.pump();
        _show(c);
        final tops = await _frames(tester, () => _top(tester, 'Row 5'));
        for (final top in tops) {
          expect(top, moreOrLessEquals(before, epsilon: 0.01), reason: 'the row moved while the card came: $tops');
        }
        expect(_card, findsOneWidget);
        // The card took its room from the list's offset.
        expect(_pixels(tester), greaterThan(_cardRect(tester).height));
        // A tap now lands on the row aimed at.
        expect(tester.getRect(find.text('Row 5')).top, before);
        c.notices.clear();
        final back = await _frames(tester, () => _top(tester, 'Row 5'));
        for (final top in back) {
          expect(top, moreOrLessEquals(before, epsilon: 0.01), reason: 'the row moved while the card left: $back');
        }
        expect(_pixels(tester), moreOrLessEquals(0, epsilon: 0.01));
        await _end(tester, c);
      });
    }

    testWidgets('the title in the list: the card goes to the top and the rows stay', (tester) async {
      final c = await _pump(tester, _titleInList());
      final before = _top(tester, 'Row 5');
      await tester.tapAt(tester.getCenter(find.text('Row 5')));
      await tester.pump();
      _show(c);
      final tops = await _frames(tester, () => _top(tester, 'Row 5'));
      for (final top in tops) {
        expect(top, moreOrLessEquals(before, epsilon: 0.01), reason: 'the row moved while the card came: $tops');
      }
      expect(find.descendant(of: find.byType(NoticeDock), matching: _card), findsOneWidget);
      await _end(tester, c);
      expect(_top(tester, 'Row 5'), moreOrLessEquals(before, epsilon: 0.01));
    });

    testWidgets('a press long ago holds nothing: the content is pushed', (tester) async {
      final c = await _pump(tester, _tab());
      final before = _top(tester, 'Row 5');
      await tester.tapAt(tester.getCenter(find.text('Row 5')));
      await tester.pump();
      final then = DateTime.now();
      NoticeLanes.clock = () => then.add(const Duration(seconds: 4));
      _show(c);
      await tester.pumpAndSettle();
      expect(_top(tester, 'Row 5'), greaterThan(before));
      expect(_pixels(tester), 0);
      await _end(tester, c);
      expect(_top(tester, 'Row 5'), before);
    });

    testWidgets('scrolled down, a card after a press leaves the rows where they are, and so does its leaving', (tester) async {
      final c = await _pump(tester, _tab());
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      final row = find.text('Row 9');
      final before = tester.getTopLeft(row).dy;
      final pixels = _pixels(tester);
      _show(c);
      final tops = await _frames(tester, () => tester.getTopLeft(row).dy);
      for (final top in tops) {
        expect(top, moreOrLessEquals(before, epsilon: 0.01));
      }
      expect(_pixels(tester), greaterThan(pixels));
      // Long after the press the card leaves: the rows still stay.
      final then = DateTime.now();
      NoticeLanes.clock = () => then.add(const Duration(seconds: 10));
      c.notices.clear();
      final back = await _frames(tester, () => tester.getTopLeft(row).dy);
      for (final top in back) {
        expect(top, moreOrLessEquals(before, epsilon: 0.01));
      }
      expect(_pixels(tester), moreOrLessEquals(pixels, epsilon: 0.01));
      await _end(tester, c);
    });

    testWidgets('a list too short to scroll that takes the slack keeps its rows too, and nothing is left after', (tester) async {
      final c = await _pump(tester, _tab(rows: 3, slack: true));
      final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      expect(position.maxScrollExtent, 0);
      final before = _top(tester, 'Row 2');
      await tester.tapAt(tester.getCenter(find.text('Row 2')));
      await tester.pump();
      _show(c);
      final tops = await _frames(tester, () => _top(tester, 'Row 2'));
      for (final top in tops) {
        expect(top, moreOrLessEquals(before, epsilon: 0.01), reason: 'the row moved while the card came: $tops');
      }
      expect(_card, findsOneWidget);
      // The list can go no further than the card needs it to: no screen of nothing under it.
      expect(position.maxScrollExtent, lessThan(240));
      c.notices.clear();
      final back = await _frames(tester, () => _top(tester, 'Row 2'));
      for (final top in back) {
        expect(top, moreOrLessEquals(before, epsilon: 0.01), reason: 'the row moved while the card left: $back');
      }
      await _end(tester, c);
      expect(_pixels(tester), 0);
      expect(position.maxScrollExtent, 0);
    });

    testWidgets('at the end of a list that takes the slack the rows stay as well', (tester) async {
      final c = await _pump(tester, _tab(slack: true));
      final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      final end = position.maxScrollExtent;
      final before = _top(tester, 'Row 39');
      await tester.tapAt(tester.getCenter(find.text('Row 39')));
      await tester.pump();
      _show(c);
      final tops = await _frames(tester, () => _top(tester, 'Row 39'));
      for (final top in tops) {
        expect(top, moreOrLessEquals(before, epsilon: 0.01), reason: 'the row moved while the card came: $tops');
      }
      c.notices.clear();
      final back = await _frames(tester, () => _top(tester, 'Row 39'));
      for (final top in back) {
        expect(top, moreOrLessEquals(before, epsilon: 0.01), reason: 'the row moved while the card left: $back');
      }
      await _end(tester, c);
      expect(position.maxScrollExtent, end);
      expect(position.pixels, moreOrLessEquals(end, epsilon: 0.01));
    });

    testWidgets('a list scrolled into the slack comes back in one eased move when the card has gone', (tester) async {
      final c = await _pump(tester, _tab(rows: 3, slack: true));
      final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      await tester.tapAt(tester.getCenter(find.text('Row 2')));
      await tester.pump();
      _show(c);
      await tester.pumpAndSettle();
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      c.notices.clear();
      final offsets = await _frames(tester, () => position.pixels, ms: 800);
      for (var i = 1; i < offsets.length; i++) {
        final step = offsets[i - 1] - offsets[i];
        expect(step, greaterThanOrEqualTo(-0.01), reason: 'never back: $offsets');
        expect(step, lessThan(40), reason: 'no jump: $offsets');
      }
      await _end(tester, c);
      expect(position.pixels, 0);
      expect(position.maxScrollExtent, 0);
    });

    testWidgets('a list too short to scroll that takes no slack is pushed in one eased move, with no jump', (tester) async {
      final c = await _pump(tester, _tab(rows: 3));
      final before = _top(tester, 'Row 1');
      await tester.tapAt(tester.getCenter(find.text('Row 1')));
      await tester.pump();
      _show(c);
      final tops = await _frames(tester, () => _top(tester, 'Row 1'));
      final room = tops.last - before;
      expect(room, greaterThan(40));
      for (var i = 1; i < tops.length; i++) {
        final step = tops[i] - tops[i - 1];
        expect(step, greaterThanOrEqualTo(0), reason: 'never back: $tops');
        expect(step, lessThan(room * 0.15), reason: 'no jump: $tops');
      }
      expect(_pixels(tester), 0);
      await _end(tester, c);
      expect(_top(tester, 'Row 1'), before);
    });
  });

  group('motion', () {
    testWidgets('one eased push: a soft start and stop, never back, no overshoot, the card rides with the content', (tester) async {
      final c = await _pump(tester, _tab());
      final before = _top(tester, 'Row 0');
      _show(c);
      await tester.pump();
      final tops = <double>[_top(tester, 'Row 0')];
      final gaps = <double>[];
      final fades = <double>[];
      for (var at = 0; at < 400; at += 16) {
        await tester.pump(const Duration(milliseconds: 16));
        tops.add(_top(tester, 'Row 0'));
        if (_card.evaluate().isNotEmpty) {
          gaps.add(_top(tester, 'Row 0') - _cardRect(tester).bottom);
          fades.add(tester.widget<Opacity>(find.ancestor(of: _card, matching: find.byType(Opacity)).first).opacity);
        }
      }
      final room = tops.last - before;
      final steps = [for (var i = 1; i < tops.length; i++) tops[i] - tops[i - 1]];
      expect(tops.first, before, reason: 'starts from rest');
      expect(steps.every((s) => s >= 0), isTrue, reason: 'never back: $tops');
      expect(tops.every((t) => t <= before + room + 0.01), isTrue, reason: 'no overshoot: $tops');
      // Soft at both ends, and no frame takes more than a seventh of the way.
      expect(steps.first, lessThan(room * 0.03));
      expect(steps.where((s) => s > 0).last, lessThan(room * 0.03));
      expect(steps.reduce((a, b) => a > b ? a : b), lessThan(room * 0.15));
      // Done within the lane's time.
      final moving = steps.lastIndexWhere((s) => s > 0) + 1;
      expect(moving * 16, lessThanOrEqualTo(noticeLaneMotion.inMilliseconds + 16));
      // The card keeps its distance to the content it pushes, and fades in step.
      expect(gaps.every((g) => (g - gaps.first).abs() < 0.01), isTrue, reason: 'gaps: $gaps');
      for (var i = 1; i < fades.length; i++) {
        expect(fades[i], greaterThanOrEqualTo(fades[i - 1]));
      }
      expect(fades.last, 1);

      // The release is the same move back.
      c.notices.clear();
      final back = await _frames(tester, () => _top(tester, 'Row 0'));
      final backSteps = [for (var i = 1; i < back.length; i++) back[i] - back[i - 1]];
      expect(backSteps.every((s) => s <= 0), isTrue, reason: 'never forward: $back');
      expect(backSteps.reduce((a, b) => a < b ? a : b), greaterThan(-room * 0.15));
      expect(back.last, before);
      await _end(tester, c);
    });

    testWidgets('the next card takes the place of the one that leaves: the content stays', (tester) async {
      final c = await _pump(tester, _tab());
      c.notices.show('No node', level: NoticeLevel.error);
      c.notices.show('No relay', level: NoticeLevel.error);
      await tester.pumpAndSettle();
      final at = _top(tester, 'Row 0');
      final first = tester.widget<NoticeCard>(_card).notice.text;
      await tester.tap(find.descendant(of: _card, matching: find.byKey(noticeCloseKey)));
      final tops = await _frames(tester, () => _top(tester, 'Row 0'));
      for (final top in tops) {
        expect(top, moreOrLessEquals(at, epsilon: 0.01), reason: 'the content moved while the cards changed: $tops');
      }
      expect(tester.widget<NoticeCard>(_card).notice.text, isNot(first));
      await _end(tester, c);
    });

    testWidgets('a card that grows (its count wraps the words) moves the content the same eased way', (tester) async {
      final c = await _pump(tester, _tab());
      _show(c);
      await tester.pumpAndSettle();
      final one = _top(tester, 'Row 0');
      c.notices.show('Could not open', level: NoticeLevel.error);
      final tops = await _frames(tester, () => _top(tester, 'Row 0'));
      final room = tops.last - one;
      // The test font is wide: the count takes the words to a second line here.
      expect(room, greaterThan(0));
      for (var i = 1; i < tops.length; i++) {
        final step = tops[i] - tops[i - 1];
        expect(step, greaterThanOrEqualTo(0), reason: 'never back: $tops');
        expect(step, lessThan(room * 0.2), reason: 'no jump: $tops');
      }
      expect(tops.first, one, reason: 'starts from rest');
      await _end(tester, c);
    });

    testWidgets('reduced motion: the card and its room come and go at once', (tester) async {
      final c = await _pump(tester, _tab(), reduceMotion: true);
      final before = _top(tester, 'Row 0');
      _show(c);
      await tester.pump();
      final card = _cardRect(tester);
      expect(_top(tester, 'Row 0'), before + card.height + KitTabTitle.laneLead + KitTabTitle.laneGap);
      expect(tester.widget<Opacity>(find.ancestor(of: _card, matching: find.byType(Opacity)).first).opacity, 1);
      await tester.pump(const Duration(milliseconds: 100));
      expect(_top(tester, 'Row 0'), before + card.height + KitTabTitle.laneLead + KitTabTitle.laneGap);
      c.notices.clear();
      await tester.pump();
      await tester.pump();
      expect(_card, findsNothing);
      expect(_top(tester, 'Row 0'), before);
      await _end(tester, c);
    });

    testWidgets('reduced motion: a card that grows takes its size at once', (tester) async {
      final c = await _pump(tester, _tab(), reduceMotion: true);
      _show(c);
      await tester.pump();
      await tester.pump();
      final one = _top(tester, 'Row 0');
      final short = _cardRect(tester).height;
      c.notices.show('Could not open', level: NoticeLevel.error);
      await tester.pump();
      final tall = _cardRect(tester).height;
      // The test font is wide: the count takes the words to a second line here.
      expect(tall, greaterThan(short));
      expect(_top(tester, 'Row 0'), one + tall - short);
      await tester.pump(const Duration(milliseconds: 100));
      expect(_top(tester, 'Row 0'), one + tall - short);
      await _end(tester, c);
    });
  });

  group('where no card shows', () {
    testWidgets('a header on its own, with no board, shows and holds nothing', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildWalletTheme(protocolLight, Brightness.light),
          home: Scaffold(body: Column(children: [KitFlowHeader(title: 'Help', onLeading: () {}), const KitTabTitle('Title')])),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(KitFlowHeader)).height, Kit.flowHeader);
      expect(tester.getSize(find.byType(KitTabTitle)).height, Kit.flowHeader + 7);
    });

    testWidgets('a header in a sheet over the screen shows no card: the cards wait under it', (tester) async {
      final c = await _pump(tester, _tab());
      showModalBottomSheet<void>(
        context: tester.element(find.byType(SlotScaffold)),
        builder: (_) => SizedBox(height: 300, child: Column(children: [KitFlowHeader(title: 'Sheet', onLeading: () {})])),
      );
      await tester.pumpAndSettle();
      _show(c);
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
      Navigator.of(tester.element(find.text('Sheet'))).pop();
      await tester.pumpAndSettle();
      expect(_card, findsOneWidget);
      expect(find.descendant(of: find.byType(KitTabTitle), matching: _card), findsOneWidget);
      await _end(tester, c);
    });
  });
}
