// SPDX-License-Identifier: Apache-2.0
// A drag selection that auto-scrolls one scroller while a text changes in another scroller of
// the same selection (a countdown, a refreshed figure) threw "Concurrent modification during
// iteration" from Flutter's handleClearSelection (support report, desktop 26.11.7). The app's
// scroll behaviour holds back a text's leaving until the frame is over (steady_selection.dart).
import 'package:epic_wallet/src/desktop/widgets/selectable.dart';
import 'package:epic_wallet/src/ui/more_below.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a text that changes during an auto-scrolling drag selection breaks nothing', (tester) async {
    String? clip;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clip = (call.arguments as Map)['text'] as String?;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tick = ValueNotifier<int>(0);
    addTearDown(tick.dispose);

    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: const MoreBelowScrollBehavior(),
        home: Scaffold(
          body: DeskSelectable(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ListView(
                    key: const ValueKey('left'),
                    children: [for (var i = 0; i < 60; i++) Text('left line $i')],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        for (var i = 0; i < 12; i++) Text('right line $i'),
                        ValueListenableBuilder<int>(
                          valueListenable: tick,
                          builder: (_, v, _) => Text(v.isEven ? 'expires in $v min' : 'expires in $v min, soon'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final start = tester.getTopLeft(find.text('left line 2')) + const Offset(1, 4);
    final gesture = await tester.startGesture(start, kind: PointerDeviceKind.mouse);
    addTearDown(gesture.removePointer);
    await tester.pump();
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    // Below the window: the left list auto-scrolls, and the region sends the end edge again
    // every frame from a post-frame callback, while the right column's last line changes.
    await gesture.moveTo(const Offset(100, 700));
    await tester.pump(const Duration(milliseconds: 16));
    for (var i = 0; i < 6; i++) {
      tick.value++;
      await tester.pump(const Duration(milliseconds: 16));
    }
    final left = tester.state<ScrollableState>(find.descendant(of: find.byKey(const ValueKey('left')), matching: find.byType(Scrollable)));
    expect(left.position.pixels, greaterThan(0), reason: 'the drag auto-scrolled the list');
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // The selection still works: it runs from the drag's start into the scrolled-in lines.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(clip, startsWith('left line 2'));
    expect(clip, contains('left line 20'));
  });
}
