// SPDX-License-Identifier: Apache-2.0
// The phone's copy parts: the pressed control says Copied with a tick for 1.5 s, then goes back;
// no notice; a screen reader hears it from a live region; the button keeps its width.
import 'package:epic_wallet/l10n/app_localizations.dart';
import 'package:epic_wallet/src/l10n.dart' show appLocalizationsDelegates, englishStrings;
import 'package:epic_wallet/src/ui/kit/kit_copy.dart';
import 'package:epic_wallet/src/ui/kit/kit_icons.dart';
import 'package:epic_wallet/src/ui/notices.dart' show noticeProvider;
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/tips.dart';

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

Future<ProviderContainer> _pump(WidgetTester tester, Widget child, {double textScale = 1}) async {
  tester.view.physicalSize = const Size(360, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildWalletTheme(protocolDark, Brightness.dark),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)), child: child!),
        home: Scaffold(body: Center(child: child)),
      ),
    ),
  );
  return container;
}

void main() {
  group('KitCopyButton', () {
    testWidgets('says Copied with a tick for 1.5 s, then goes back; no notice', (tester) async {
      _fakeClipboard(tester);
      const key = ValueKey('copy');
      final container = await _pump(tester, KitCopyButton(key: key, text: () => 'epic1abc', label: _l.commonCopy));
      expect(find.text(_l.commonCopy), findsOneWidget);
      expect(find.byIcon(KitIcons.copy), findsOneWidget);
      await tester.tap(find.byKey(key));
      await tester.pump();
      expect(_clip, ['epic1abc']);
      expect(find.text(_l.scanCopied), findsOneWidget);
      expect(find.byIcon(KitIcons.check), findsOneWidget);
      expect(find.text(_l.commonCopy), findsNothing);
      expect(container.read(noticeProvider).isEmpty, isTrue, reason: 'the control confirms, no notice');
      await tester.pump(const Duration(milliseconds: 1400));
      expect(find.text(_l.scanCopied), findsOneWidget, reason: 'still Copied before 1.5 s');
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(_l.scanCopied), findsNothing);
      expect(find.text(_l.commonCopy), findsOneWidget);
      expect(find.byIcon(KitIcons.copy), findsOneWidget);
    });

    testWidgets('a button that does not fill its row keeps its width while it says Copied', (tester) async {
      _fakeClipboard(tester);
      // A short label beside a longer Copied, and the other way round.
      for (final label in ['Go', 'Copy the reply message']) {
        for (final small in [false, true]) {
          final key = ValueKey('copy $label $small');
          await _pump(tester, KitCopyButton(key: key, text: () => 'x', label: label, small: small, expand: false));
          final before = tester.getSize(find.byKey(key));
          await tester.tap(find.byKey(key));
          await tester.pump();
          expect(find.text(_l.scanCopied), findsOneWidget);
          expect(tester.getSize(find.byKey(key)), before, reason: '"$label", small: $small');
          await tester.pump(kitCopiedFor);
          expect(tester.getSize(find.byKey(key)), before);
        }
      }
    });

    testWidgets('fits a 360 px phone at a large text size', (tester) async {
      _fakeClipboard(tester);
      const key = ValueKey('copy');
      await _pump(
        tester,
        Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: KitCopyButton(key: key, text: () => 'x', label: _l.deskE1PhCopyLink, expand: false)),
        textScale: 2,
      );
      await tester.tap(find.byKey(key));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump(kitCopiedFor);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sits in a live region and speaks Copied', (tester) async {
      final handle = tester.ensureSemantics();
      _fakeClipboard(tester);
      const key = ValueKey('copy');
      await _pump(tester, KitCopyButton(key: key, text: () => 'x', label: _l.commonCopy));
      await tester.tap(find.byKey(key));
      await tester.pump();
      final live = find.byWidgetPredicate((w) => w is Semantics && w.properties.liveRegion == true);
      expect(live, findsOneWidget);
      expect(find.descendant(of: find.byKey(key), matching: live), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(_l.scanCopied)), findsOneWidget);
      await tester.pump(kitCopiedFor);
      handle.dispose();
    });

    testWidgets('without text it is off and copies nothing', (tester) async {
      _fakeClipboard(tester);
      const key = ValueKey('copy');
      await _pump(tester, KitCopyButton(key: key, text: null, label: _l.commonCopy));
      await tester.tap(find.byKey(key), warnIfMissed: false);
      await tester.pump();
      expect(_clip, isEmpty);
      expect(find.text(_l.scanCopied), findsNothing);
    });
  });

  group('KitCopyIconButton', () {
    testWidgets('the glyph turns to a tick and its tooltip and spoken name to Copied, then back', (tester) async {
      final handle = tester.ensureSemantics();
      _fakeClipboard(tester);
      const key = ValueKey('icon');
      final container = await _pump(tester, KitCopyIconButton(key: key, text: () => 'epic1abc', label: _l.commonCopy));
      expect(find.byIcon(KitIcons.copy), findsOneWidget);
      await tester.tap(find.byIcon(KitIcons.copy));
      await tester.pump();
      expect(_clip, ['epic1abc']);
      expect(find.byIcon(KitIcons.check), findsOneWidget);
      expect(find.bySemanticsLabel(_l.scanCopied), findsOneWidget);
      expect(byTip(_l.scanCopied), findsOneWidget);
      expect(container.read(noticeProvider).isEmpty, isTrue);
      await tester.pump(kitCopiedFor);
      expect(find.byIcon(KitIcons.copy), findsOneWidget);
      expect(find.bySemanticsLabel(_l.commonCopy), findsOneWidget);
      expect(byTip(_l.commonCopy), findsOneWidget);
      handle.dispose();
    });
  });
}
