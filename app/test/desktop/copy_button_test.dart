// SPDX-License-Identifier: Apache-2.0
// The desktop's copy button: the pressed button says Copied with a tick for 1.5 s, then goes
// back; no toast; a screen reader hears it from a live region; the button keeps its width.
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

/// What the clipboard was given, in order.
final List<String?> _clip = [];

void _fakeClipboard(WidgetTester tester) {
  _clip.clear();
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') _clip.add((call.arguments as Map)['text'] as String?);
    return null;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
}

Future<ProviderContainer> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: Scaffold(body: Center(child: child))),
    ),
  );
  return container;
}

void main() {
  testWidgets('a labelled button says Copied with a tick for 1.5 s, then goes back; no toast', (tester) async {
    _fakeClipboard(tester);
    const key = ValueKey('copy');
    final container = await _pump(tester, const ECopyButton(key: key, text: 'epic1abc', label: 'Copy link', withLabel: true));
    expect(find.text('Copy link'), findsOneWidget);
    await tester.tap(find.byKey(key));
    await tester.pump();
    expect(_clip, ['epic1abc']);
    expect(find.text(_l.deskKitCopied), findsOneWidget);
    expect(find.byIcon(EIcons.check), findsOneWidget);
    expect(find.text('Copy link'), findsNothing);
    expect(container.read(noticeProvider).isEmpty, isTrue, reason: 'the button confirms, no toast');
    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.text(_l.deskKitCopied), findsOneWidget, reason: 'still Copied before 1.5 s');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(_l.deskKitCopied), findsNothing);
    expect(find.text('Copy link'), findsOneWidget);
    expect(find.byIcon(EIcons.copy), findsOneWidget);
  });

  testWidgets('a labelled button keeps its width while it says Copied', (tester) async {
    _fakeClipboard(tester);
    // A label shorter than Copied, and one longer.
    for (final label in ['Go', 'Copy the reply message']) {
      for (final size in [EBtnSize.sm, EBtnSize.md]) {
        // A fresh button each time: a reused one would animate its height from the last size.
        final key = ValueKey('copy $label $size');
        await _pump(tester, ECopyButton(key: key, text: 'x', label: label, withLabel: true, size: size, kind: EBtnKind.secondary));
        final before = tester.getSize(find.byKey(key));
        await tester.tap(find.byKey(key));
        await tester.pump();
        expect(find.text(_l.deskKitCopied), findsOneWidget);
        expect(tester.getSize(find.byKey(key)), before, reason: '"$label", $size');
        await tester.pump(eCopiedFor);
        expect(tester.getSize(find.byKey(key)), before);
      }
    }
  });

  testWidgets('it sits in a live region and speaks Copied', (tester) async {
    final handle = tester.ensureSemantics();
    _fakeClipboard(tester);
    const key = ValueKey('copy');
    await _pump(tester, const ECopyButton(key: key, text: 'x', label: 'Copy link', withLabel: true));
    await tester.tap(find.byKey(key));
    await tester.pump();
    final live = find.byWidgetPredicate((w) => w is Semantics && w.properties.liveRegion == true);
    expect(live, findsOneWidget);
    expect(find.descendant(of: live, matching: find.byKey(key)), findsNothing, reason: 'the live region is inside the button');
    expect(find.descendant(of: find.byKey(key), matching: live), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(_l.deskKitCopied)), findsOneWidget);
    await tester.pump(eCopiedFor);
    handle.dispose();
  });

  testWidgets('an icon-only button: the glyph turns to a tick and its tip and spoken name to Copied, then back', (tester) async {
    final handle = tester.ensureSemantics();
    _fakeClipboard(tester);
    final container = await _pump(tester, const ECopyButton(text: 'epic1abc', label: 'Copy address'));
    await tester.tap(find.byIcon(EIcons.copy));
    await tester.pump();
    expect(_clip, ['epic1abc']);
    expect(find.byIcon(EIcons.check), findsOneWidget);
    expect(find.bySemanticsLabel(_l.deskKitCopied), findsOneWidget);
    expect(tester.widget<ETip>(find.byType(ETip)).message, _l.deskKitCopied);
    expect(container.read(noticeProvider).isEmpty, isTrue);
    await tester.pump(eCopiedFor);
    expect(find.byIcon(EIcons.copy), findsOneWidget);
    expect(find.bySemanticsLabel('Copy address'), findsOneWidget);
    expect(tester.widget<ETip>(find.byType(ETip)).message, 'Copy address');
    handle.dispose();
  });

  testWidgets('read is called at the press; null copies nothing', (tester) async {
    _fakeClipboard(tester);
    var reads = 0;
    String? value;
    await _pump(tester, ECopyButton(read: () { reads++; return value; }, label: 'Copy', withLabel: true));
    await tester.tap(find.text('Copy'));
    await tester.pump();
    expect(reads, 1);
    expect(_clip, isEmpty);
    expect(find.text(_l.deskKitCopied), findsNothing);
    value = 'later';
    await tester.tap(find.text('Copy'));
    await tester.pump();
    expect(_clip, ['later']);
    await tester.pump(eCopiedFor);
  });
}
