// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/ui/kit/kit_button.dart';
import 'package:epic_wallet/src/ui/kit/kit_corner_marks.dart';
import 'package:epic_wallet/src/ui/kit/kit_group.dart';
import 'package:epic_wallet/src/ui/kit/kit_headers.dart';
import 'package:epic_wallet/src/ui/kit/kit_icons.dart';
import 'package:epic_wallet/src/ui/kit/kit_slot_card.dart';
import 'package:epic_wallet/src/ui/kit/kit_row.dart';
import 'package:epic_wallet/src/ui/kit/kit_sheet.dart';
import 'package:epic_wallet/src/ui/kit/kit_tab_bar.dart';
import 'package:epic_wallet/src/ui/kit/kit_tokens.dart';
import 'package:epic_wallet/src/ui/theme/fonts.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget home, {double textScale = 1, bool light = false}) => MaterialApp(
  theme: light ? buildWalletTheme(protocolLight, Brightness.light) : buildWalletTheme(protocolDark, Brightness.dark),
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)), child: child!),
  home: Scaffold(body: home),
);

void main() {
  group('KitButton', () {
    testWidgets('a small button keeps its 36 look and takes taps in a 44 area', (tester) async {
      var taps = 0;
      const key = ValueKey('small');
      await tester.pumpWidget(
        _app(Center(child: SizedBox(height: 120, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [KitButton(key: key, label: 'Copy', small: true, expand: false, onPressed: () => taps++)])))),
      );
      final box = tester.getRect(find.byKey(key));
      expect(box.height, Kit.buttonSmall, reason: 'the look and the layout stay 36');
      // The band counts where the parent reaches past the button (a card, a row with a taller
      // sibling); a parent that wraps the button at 36 cuts it, as for any child.
      // 4 px above and below the visible box is inside the 44 area; 6 px is outside it.
      await tester.tapAt(Offset(box.center.dx, box.top - 3.5));
      await tester.tapAt(Offset(box.center.dx, box.bottom + 3.5));
      expect(taps, 2);
      await tester.tapAt(Offset(box.center.dx, box.top - 6));
      await tester.tapAt(Offset(box.center.dx, box.bottom + 6));
      expect(taps, 2);
    });

    testWidgets('a long label takes a second line at a large text size and nothing overflows', (tester) async {
      const key = ValueKey('long');
      await tester.pumpWidget(
        _app(
          const SizedBox(width: 300, child: Column(mainAxisSize: MainAxisSize.min, children: [KitButton(key: key, label: 'Send the whole payment through the other address', onPressed: _noop)])),
          textScale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byKey(key)).height, greaterThan(Kit.button), reason: 'the button grows to fit');
      final text = tester.renderObject<RenderParagraph>(find.text('Send the whole payment through the other address'));
      final lines = text.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: text.text.toPlainText().length)).map((b) => b.top.round()).toSet();
      expect(lines.length, 2, reason: 'two lines, centred');
    });

    testWidgets('a long word shrinks to a narrow button or tab, it is not cut', (tester) async {
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              const SizedBox(width: 96, child: KitButton(label: 'Получить', icon: KitIcons.receive, onPressed: _noop)),
              SizedBox(width: 60, child: KitTab(item: const KitTabItem(icon: KitIcons.settings, iconOn: KitIcons.settings, label: 'Einstellungen'), selected: false, onTap: _noop)),
            ],
          ),
        ),
      );
      for (final label in ['Получить', 'Einstellungen']) {
        expect(tester.renderObject<RenderParagraph>(find.text(label)).didExceedMaxLines, isFalse, reason: label);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('a short label at text scale 1 stays on one line at the frame height', (tester) async {
      const key = ValueKey('short');
      await tester.pumpWidget(_app(const Column(mainAxisSize: MainAxisSize.min, children: [KitButton(key: key, label: 'Continue', onPressed: _noop)])));
      expect(tester.getSize(find.byKey(key)).height, Kit.button);
      await tester.pumpWidget(_app(const Column(mainAxisSize: MainAxisSize.min, children: [KitButton(key: key, label: 'Cancel', kind: KitButtonKind.ghost, onPressed: _noop)])));
      expect(tester.getSize(find.byKey(key)).height, Kit.hitMin);
    });

    // Home's Send and Receive. Light: a card's white panel and warm hairline, so no grey slab
    // sits on the paper. Dark: the quiet fill over a card's, with no edge.
    testWidgets('a quiet button on the ground is a card in light and a step above the ground in dark', (tester) async {
      const key = ValueKey('ground');
      Material drawn() => tester.widget<Material>(find.descendant(of: find.byKey(key), matching: find.byType(Material)));
      Widget home({KitButtonKind kind = KitButtonKind.quiet, bool onGround = true}) =>
          Column(mainAxisSize: MainAxisSize.min, children: [KitButton(key: key, label: 'Send', kind: kind, onGround: onGround, onPressed: _noop)]);

      await tester.pumpWidget(_app(home(), light: true));
      expect(drawn().color, protocolLight.group);
      expect(drawn().shape, RoundedRectangleBorder(borderRadius: BorderRadius.circular(Kit.rButton), side: BorderSide(color: protocolLight.hair)));
      expect(tester.getSize(find.byKey(key)).height, Kit.button, reason: 'the edge takes no room');
      // Gold keeps its own look on the ground, and a quiet button on a card its fill.
      await tester.pumpWidget(_app(home(kind: KitButtonKind.gold), light: true));
      expect(drawn().color, protocolLight.accent);
      expect(drawn().shape, isNull);
      await tester.pumpWidget(_app(home(onGround: false), light: true));
      expect(drawn().color, protocolLight.fill);
      expect(drawn().shape, isNull);

      // A new app, so the theme does not fade from light.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(home()));
      expect(drawn().color, Color.alphaBlend(protocolDark.fill, protocolDark.group));
      expect(drawn().shape, isNull);
      expect(drawn().borderRadius, BorderRadius.circular(Kit.rButton));
    });
  });

  group('the slot cards', () {
    testWidgets('the quiet needs-you card has no gold fill and no corner marks, its Review is quiet', (tester) async {
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              KitNeedsYouCard(key: const ValueKey('gold'), title: 'Invoice', reviewLabel: 'Review', laterLabel: 'Later', onReview: _noop),
              KitNeedsYouCard(key: const ValueKey('info'), title: 'Invoice', reviewLabel: 'Review', laterLabel: 'Later', onReview: _noop, info: true),
            ],
          ),
        ),
      );
      final gold = find.byKey(const ValueKey('gold'));
      final info = find.byKey(const ValueKey('info'));
      expect(find.descendant(of: gold, matching: find.byType(KitCornerMarks)), findsOneWidget);
      expect(find.descendant(of: info, matching: find.byType(KitCornerMarks)), findsNothing);
      KitButtonKind review(Finder card) => tester.widget<KitButton>(find.descendant(of: card, matching: find.widgetWithText(KitButton, 'Review'))).kind;
      expect(review(gold), KitButtonKind.gold);
      expect(review(info), KitButtonKind.quiet);
      final t = tester.element(info).tokens;
      final box = tester.widget<Container>(find.descendant(of: info, matching: find.byType(Container)).first);
      final decoration = box.decoration! as BoxDecoration;
      expect(decoration.color, t.group);
      expect((decoration.border! as Border).top.color, t.info.withValues(alpha: 0.4));
      final icon = tester.widget<Icon>(find.descendant(of: info, matching: find.byIcon(KitIcons.invoice)));
      expect(icon.color, t.info);
    });
  });

  group('KitRow value', () {
    Widget row(String value) => SizedBox(
      width: 360,
      child: Column(mainAxisSize: MainAxisSize.min, children: [KitRow(title: 'Made', value: value, chevron: true, onTap: () {})]),
    );
    bool cut(WidgetTester tester, String value) => tester.renderObject<RenderParagraph>(find.text(value)).didExceedMaxLines;

    testWidgets('at a large text size a value too wide for the end moves under the title, whole', (tester) async {
      await tester.pumpWidget(_app(row('January 2025'), textScale: 2));
      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(find.text('January 2025')).dy, greaterThanOrEqualTo(tester.getBottomLeft(find.text('Made')).dy));
      expect(tester.getTopLeft(find.text('January 2025')).dx, tester.getTopLeft(find.text('Made')).dx);
      expect(cut(tester, 'January 2025'), isFalse);
    });

    testWidgets('a value that fits stays at the end, at any text size', (tester) async {
      for (final scale in [1.0, 2.0]) {
        await tester.pumpWidget(_app(row('On'), textScale: scale));
        expect(tester.getCenter(find.text('On')).dy, moreOrLessEquals(tester.getCenter(find.text('Made')).dy, epsilon: 1), reason: 'x$scale');
        expect(tester.getTopLeft(find.text('On')).dx, greaterThan(tester.getTopRight(find.text('Made')).dx), reason: 'x$scale');
      }
    });

    testWidgets('at the plain text size a long value keeps the end and is cut', (tester) async {
      await tester.pumpWidget(_app(row('node.example.invalid')));
      expect(tester.getCenter(find.text('node.example.invalid')).dy, moreOrLessEquals(tester.getCenter(find.text('Made')).dy, epsilon: 1));
      expect(cut(tester, 'node.example.invalid'), isTrue);
    });
  });

  group('tabularFigures', () {
    test('only the digits take the tabular set', () {
      final span = tabularFigures('PIN-u: 12 s, 3 min');
      expect(span.toPlainText(), 'PIN-u: 12 s, 3 min');
      final parts = span.children!.cast<TextSpan>();
      expect([for (final p in parts) if (p.style?.fontFeatures?.contains(const FontFeature.tabularFigures()) ?? false) p.text], ['12', '3']);
      expect(interFeatures, isNot(contains(const FontFeature.tabularFigures())), reason: 'the body: its hyphen and spaces keep their width');
    });

    test('a text with no digit is one plain span', () {
      final span = tabularFigures('Checking');
      expect(span.toPlainText(), 'Checking');
      expect(span.style, isNull);
    });
  });

  group('KitRow disabled state', () {
    double opacityOf(WidgetTester tester, Key key) {
      final op = find.descendant(of: find.byKey(key), matching: find.byType(Opacity));
      return op.evaluate().isEmpty ? 1 : tester.widget<Opacity>(op.first).opacity;
    }

    testWidgets('a row with a chevron and no tap is dimmed and reads as disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const KitRow(key: ValueKey('chev'), title: 'Export', chevron: true)));
      expect(opacityOf(tester, const ValueKey('chev')), Kit.disabledOpacity);
      final data = tester.getSemantics(find.text('Export')).getSemanticsData();
      expect(data.flagsCollection.isEnabled.name, 'isFalse');
      handle.dispose();
    });

    testWidgets('an explicit enabled: false dims a row with no chevron', (tester) async {
      await tester.pumpWidget(_app(const KitRow(key: ValueKey('off'), title: 'Delete', enabled: false)));
      expect(opacityOf(tester, const ValueKey('off')), Kit.disabledOpacity);
    });

    testWidgets('a switch row with no handler is dimmed once', (tester) async {
      await tester.pumpWidget(_app(KitRow.toggle(key: const ValueKey('sw'), title: 'Tor', value: true, onChanged: null)));
      expect(opacityOf(tester, const ValueKey('sw')), Kit.disabledOpacity);
      // The switch inside does not dim itself a second time.
      final inner = find.descendant(of: find.byKey(const ValueKey('sw')), matching: find.byType(Opacity)).evaluate().skip(1);
      expect(inner.map((e) => (e.widget as Opacity).opacity), everyElement(1));
    });

    testWidgets('an info row and a tappable row are not dimmed', (tester) async {
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              const KitRow(key: ValueKey('info'), title: 'Version', value: '1.0'),
              KitRow(key: const ValueKey('tap'), title: 'Open', chevron: true, onTap: () {}),
              const KitRow(key: ValueKey('on'), title: 'Open', chevron: true, enabled: true),
            ],
          ),
        ),
      );
      expect(opacityOf(tester, const ValueKey('info')), 1);
      expect(opacityOf(tester, const ValueKey('tap')), 1);
      expect(opacityOf(tester, const ValueKey('on')), 1);
    });
  });

  group('KitPickerSheet', () {
    Future<void> open(WidgetTester tester, FutureOr<void> Function(int) save, {String? subtitle}) async {
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => KitPickerSheet.show<int>(
                  context: context,
                  title: 'Lock after',
                  subtitle: subtitle,
                  selected: 1,
                  choices: const [KitChoice(value: 1, title: 'One'), KitChoice(value: 2, title: 'Two')],
                  onSelected: save,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('a failed save keeps the sheet open and says so', (tester) async {
      await open(tester, (v) async => throw StateError('disk full'));
      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();
      expect(find.text('Lock after'), findsOneWidget, reason: 'the sheet stays');
      expect(find.text('Not saved. Try again.'), findsOneWidget);
    });

    testWidgets('a save that works waits for the setter, then closes', (tester) async {
      final saved = <int>[];
      await open(tester, (v) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        saved.add(v);
      });
      await tester.tap(find.text('Two'));
      await tester.pump();
      expect(find.text('Lock after'), findsOneWidget, reason: 'still open while it saves');
      await tester.pumpAndSettle();
      expect(saved, [2]);
      expect(find.text('Lock after'), findsNothing);
    });

    testWidgets('the subtitle is the 13 px hint, dim, with 1.45 line height', (tester) async {
      await open(tester, (v) {}, subtitle: 'Lock the wallet');
      final style = tester.widget<Text>(find.text('Lock the wallet')).style!;
      expect(style.fontSize, 13);
      expect(style.height, 1.45);
      expect(style.color, protocolDark.dim);
    });
  });
}

void _noop() {
  group('large text', () {
    Widget phone(Widget child) => Align(alignment: Alignment.topLeft, child: SizedBox(width: 360, child: child));
    int lineCount(RenderParagraph p) => p.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: p.text.toPlainText().length)).map((b) => b.top.round()).toSet().length;

    testWidgets('a flow header title steps down to its room and is not cut', (tester) async {
      await tester.pumpWidget(_app(phone(KitFlowHeader(title: 'Restore a wallet', back: true, onLeading: _noop, onHelp: _noop)), textScale: 2));
      expect(tester.takeException(), isNull);
      final text = tester.renderObject<RenderParagraph>(find.text('Restore a wallet'));
      expect(text.didExceedMaxLines, isFalse, reason: 'the whole title shows');
      expect(text.text.style!.fontSize, greaterThanOrEqualTo(17), reason: 'never under the drawn size');
      expect(text.text.style!.fontSize, lessThan(34), reason: 'the doubled size does not fit 240 px');
      expect(tester.getSize(find.byType(KitFlowHeader)).height, Kit.flowHeader, reason: 'the bar keeps its height');
    });

    testWidgets('a flow header title is as drawn at the plain text size', (tester) async {
      await tester.pumpWidget(_app(phone(KitFlowHeader(title: 'Send', onLeading: _noop))));
      final text = tester.renderObject<RenderParagraph>(find.text('Send'));
      expect(text.text.style!.fontSize, 17);
      expect(lineCount(text), 1);
    });

    testWidgets('a long single word in a group label steps down instead of breaking', (tester) async {
      await tester.pumpWidget(_app(phone(const KitGroupLabel('Wiederherstellungsphrase')), textScale: 2));
      expect(tester.takeException(), isNull);
      final text = tester.renderObject<RenderParagraph>(find.text('Wiederherstellungsphrase'));
      expect(lineCount(text), 1, reason: 'the word stays whole');
      expect(text.text.style!.fontSize, greaterThanOrEqualTo(13));
      expect(text.text.style!.fontSize, lessThan(26));
    });

    testWidgets('a group label of short words keeps the large size and wraps between words', (tester) async {
      await tester.pumpWidget(_app(phone(const KitGroupLabel('Where to start looking for the coins')), textScale: 2));
      final text = tester.renderObject<RenderParagraph>(find.text('Where to start looking for the coins'));
      expect(text.text.style!.fontSize, 26);
      expect(lineCount(text), greaterThan(1));
    });
  });
}
