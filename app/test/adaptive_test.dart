// SPDX-License-Identifier: Apache-2.0
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:epic_wallet/src/ui/adaptive.dart';
import 'package:epic_wallet/src/ui/list_detail.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('width classes follow the window width only', () {
    expect(WidthClass.forWidth(412), WidthClass.compact);
    expect(WidthClass.forWidth(466), WidthClass.compact); // Duo outer
    expect(WidthClass.forWidth(599.9), WidthClass.compact);
    expect(WidthClass.forWidth(600), WidthClass.medium);
    expect(WidthClass.forWidth(669), WidthClass.medium); // Duo inner, upright
    expect(WidthClass.forWidth(839), WidthClass.medium);
    expect(WidthClass.forWidth(840), WidthClass.expanded);
    expect(
      WidthClass.forWidth(951),
      WidthClass.expanded,
    ); // Duo inner, on its side
  });

  test('a side column is one wide inset on one side only', () {
    expect(
      SideColumn.forPadding(const EdgeInsets.only(right: 84)),
      isA<SideColumn>()
          .having((c) => c.right, 'right', true)
          .having((c) => c.width, 'width', 84),
    );
    expect(
      SideColumn.forPadding(const EdgeInsets.only(left: 48))?.right,
      isFalse,
    ); // Android side bar
    expect(
      SideColumn.forPadding(
        const EdgeInsets.only(left: 59, right: 59, bottom: 21),
      ),
      isNull,
    ); // iPhone on its side
    expect(
      SideColumn.forPadding(const EdgeInsets.only(top: 82)),
      isNull,
    ); // Duo inner, upright
    expect(
      SideColumn.forPadding(const EdgeInsets.only(top: 47, bottom: 34)),
      isNull,
    ); // iPhone upright
    expect(
      SideColumn.forPadding(const EdgeInsets.only(left: 30, right: 70)),
      isNull,
    );
  });

  group('PaneSplit.forBody', () {
    PaneSplit? split(
      Size window, {
      double rail = 80,
      List<DisplayFeature> features = const [],
      TextDirection dir = TextDirection.ltr,
    }) => PaneSplit.forBody(
      body: Rect.fromLTRB(
        dir == TextDirection.ltr ? rail : 0,
        0,
        window.width - (dir == TextDirection.ltr ? 0 : rail),
        window.height,
      ),
      window: window,
      features: features,
      direction: dir,
    );

    test('compact and medium windows keep one pane', () {
      expect(split(const Size(466, 678), rail: 0), isNull);
      expect(split(const Size(669, 951)), isNull);
      expect(split(const Size(800, 1280)), isNull);
    });

    test(
      'an expanded window splits at its middle, so the gutter sits on a fold',
      () {
        final s = split(const Size(951, 669))!;
        expect(s.axis, Axis.horizontal);
        expect(s.first, const Rect.fromLTRB(80, 0, 475.5 - 12, 669));
        expect(s.second, const Rect.fromLTRB(475.5 + 12, 0, 951, 669));
      },
    );

    test('right to left puts the first pane on the right', () {
      final s = split(const Size(1280, 800), dir: TextDirection.rtl)!;
      expect(s.first.left, 640 + 12);
      expect(s.second.right, 640 - 12);
    });

    test('an upright hinge splits there, at medium width too', () {
      final s = split(
        const Size(800, 900),
        features: const [
          DisplayFeature(
            bounds: Rect.fromLTRB(450, 0, 470, 900),
            type: DisplayFeatureType.hinge,
            state: DisplayFeatureState.unknown,
          ),
        ],
      )!;
      expect(s.first.right, 448);
      expect(s.second.left, 472);
    });

    test('a level half-opened fold stacks the panes', () {
      final s = split(
        const Size(669, 951),
        features: const [
          DisplayFeature(
            bounds: Rect.fromLTRB(0, 475, 669, 475),
            type: DisplayFeatureType.fold,
            state: DisplayFeatureState.postureHalfOpened,
          ),
        ],
      )!;
      expect(s.axis, Axis.vertical);
      expect(s.first.bottom, 475 - 12);
      expect(s.second.top, 475 + 12);
    });

    test('a flat fold with no width and a cutout split nothing', () {
      expect(
        split(
          const Size(669, 951),
          features: const [
            DisplayFeature(
              bounds: Rect.fromLTRB(0, 475, 669, 475),
              type: DisplayFeatureType.fold,
              state: DisplayFeatureState.postureFlat,
            ),
            DisplayFeature(
              bounds: Rect.fromLTRB(300, 0, 360, 30),
              type: DisplayFeatureType.cutout,
              state: DisplayFeatureState.unknown,
            ),
          ],
        ),
        isNull,
      );
    });
  });

  testWidgets(
    'each pane is a window of its own; no split shows the first alone',
    (tester) async {
      tester.view.physicalSize = const Size(951, 669);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(right: 84);
      addTearDown(tester.view.reset);
      final seen = <String, (Size, EdgeInsets, WidthClass)>{};
      Widget probe(String name) => Builder(
        builder: (context) {
          seen[name] = (
            MediaQuery.sizeOf(context),
            MediaQuery.paddingOf(context),
            WidthClass.of(context),
          );
          return const SizedBox.expand();
        },
      );
      const body = Rect.fromLTRB(80, 0, 951, 669);
      final split = PaneSplit.forBody(
        body: body,
        window: const Size(951, 669),
        features: const [],
        direction: TextDirection.ltr,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Row(
            children: [
              const SizedBox(width: 80),
              Expanded(
                child: PaneSplitScope(
                  body: body,
                  split: split,
                  child: SplitPanes(first: probe('a'), second: probe('b')),
                ),
              ),
            ],
          ),
        ),
      );
      expect(seen['a']!.$1, const Size(475.5 - 12 - 80, 669));
      expect(seen['a']!.$2.right, 0);
      expect(seen['a']!.$3, WidthClass.compact);
      expect(seen['b']!.$1, const Size(951 - 475.5 - 12, 669));
      expect(seen['b']!.$2.right, 84);
      expect(tester.getTopLeft(find.byType(SizedBox).last).dx, 475.5 + 12);

      seen.clear();
      await tester.pumpWidget(
        MaterialApp(
          home: PaneSplitScope(
            body: body,
            split: null,
            child: SplitPanes(first: probe('a'), second: probe('b')),
          ),
        ),
      );
      expect(seen.keys, ['a']);
    },
  );

  testWidgets('ContentWidth leaves a phone alone and centres 600 on a tablet', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    const key = ValueKey('c');
    Future<double> width(Size window) async {
      tester.view.physicalSize = window;
      await tester.pumpWidget(
        const MaterialApp(
          home: Column(
            children: [
              ContentWidth(
                child: SizedBox(key: key, height: 10, width: double.infinity),
              ),
            ],
          ),
        ),
      );
      return tester.getSize(find.byKey(key)).width;
    }

    expect(await width(const Size(412, 915)), 412);
    expect(await width(const Size(1280, 800)), contentMaxWidth);
    expect(tester.getTopLeft(find.byKey(key)).dx, 340);
  });

  // Each route has a barrier that blocks the semantics of what was painted before it in the same
  // container. The pane's routes must not block the list.
  testWidgets('the page beside a list does not hide the list from a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    tester.view.physicalSize = const Size(1032, 1376);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const body = Rect.fromLTRB(0, 0, 1032, 1376);
    await tester.pumpWidget(
      MaterialApp(
        home: PaneSplitScope(
          body: body,
          split: PaneSplit.forBody(
            body: body,
            window: const Size(1032, 1376),
            features: const [],
            direction: TextDirection.ltr,
          ),
          child: const ListDetail(
            list: Text('the list'),
            placeholder: Text('nothing open'),
          ),
        ),
      ),
    );
    expect(find.semantics.byLabel('the list'), findsOne);
    expect(find.semantics.byLabel('nothing open'), findsOne);
    semantics.dispose();
  });
}
