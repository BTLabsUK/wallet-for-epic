// SPDX-License-Identifier: Apache-2.0
// A tile's ring breathes while a mailbox is not tried yet (server_tile.dart `pulse`): it fades
// and comes back a few times, then holds at full strength with no frame scheduled; reduced
// motion keeps it still.
import 'package:epic_wallet/src/ui/motion_switches.dart';
import 'package:epic_wallet/src/ui/server_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _colors = ServerTileColors(
  surface: Colors.black,
  line: Colors.grey,
  initials: Colors.white,
  tints: [],
  ok: Colors.green,
  warn: Colors.amber,
  risk: Colors.red,
  unknown: Colors.grey,
  info: Colors.blue,
  ring: Colors.black,
);

Widget _tile({required bool reduced}) => ProviderScope(
  child: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: ServerTileView(operator: null, host: 'mine.example', icon: null, state: null, colors: _colors, pulse: true),
      ),
    ),
  ),
);

double _opacity(WidgetTester tester) =>
    tester.widget<FadeTransition>(find.descendant(of: find.byType(ServerTileView), matching: find.byType(FadeTransition))).opacity.value;

void main() {
  setUp(() => mailboxRingPulses = true);
  tearDown(() => mailboxRingPulses = false);

  testWidgets('the ring fades and comes back, then holds with no frame scheduled', (tester) async {
    await tester.pumpWidget(_tile(reduced: false));
    await tester.pump(const Duration(milliseconds: 700));
    expect(_opacity(tester), lessThan(0.5), reason: 'half a breath in, the ring is faint');
    await tester.pump(const Duration(milliseconds: 700));
    expect(_opacity(tester), closeTo(1, 0.01), reason: 'one breath: back to full');
    await tester.pumpAndSettle();
    expect(_opacity(tester), closeTo(1, 0.001));
    expect(tester.binding.hasScheduledFrame, isFalse, reason: 'bounded: no loop keeps the window drawing');
  });

  testWidgets('with reduced motion the ring stays still', (tester) async {
    await tester.pumpWidget(_tile(reduced: true));
    await tester.pump(const Duration(milliseconds: 700));
    expect(_opacity(tester), 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
