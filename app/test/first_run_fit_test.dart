// SPDX-License-Identifier: Apache-2.0
// The first step (Welcome) in its room: the greeting and its two buttons as one block at the foot,
// the brand in the field above it at the field's size, and at the largest text sizes the words
// step down until both buttons are on the first screen with the title's words whole.
import 'package:epic_wallet/src/first_start.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/ui/first_run_screen.dart';
import 'package:epic_wallet/src/ui/kit/kit_brand_tile.dart';
import 'package:epic_wallet/src/ui/theme/brand.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

class _Held extends FirstStartNotifier {
  _Held(this.held);

  final bool held;

  @override
  bool build() => held;
}

/// Welcome at [size] dp with the system's text at [textScale]; [tor] is a first start of a build with Tor.
/// [bars] are the system's insets, top and bottom.
Future<void> _pump(WidgetTester tester, {required Size size, double textScale = 1, bool tor = false, bool dark = false, (double, double) bars = (0, 0)}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.view.padding = FakeViewPadding(top: bars.$1 * 3, bottom: bars.$2 * 3);
  tester.view.viewPadding = FakeViewPadding(top: bars.$1 * 3, bottom: bars.$2 * 3);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        secretStoreProvider.overrideWithValue(MemorySecretStore()),
        biometricStoreProvider.overrideWithValue(MemoryBiometricStore()),
        updatePlatformProvider.overrideWithValue(null),
        firstStartProvider.overrideWith(() => _Held(tor)),
      ],
      child: MaterialApp(
        theme: dark ? buildWalletTheme(protocolDark, Brightness.dark) : buildWalletTheme(protocolLight, Brightness.light),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const FirstRunScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder get _title => find.text(_l.welcomeName);

double _scroll(WidgetTester tester) => tester.state<ScrollableState>(find.byType(Scrollable).first).position.maxScrollExtent;

/// The title's lines as laid out, at most one per word.
int _titleLines(WidgetTester tester) {
  final p = tester.renderObject<RenderParagraph>(_title);
  return p.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: _l.welcomeName.length)).map((b) => b.top).toSet().length;
}

/// The text size the title is shown at, over the plain size.
double _shown(WidgetTester tester) => MediaQuery.textScalerOf(tester.element(_title)).scale(100) / 100;

/// The gap under the block, above the system's inset.
const double _foot = 14;

Future<void> _openMore(WidgetTester tester) async {
  await tester.tap(find.byKey(firstRunMoreKey));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a large phone: the block at the foot, the tile over the name in the field, nothing stepped', (tester) async {
    await _pump(tester, size: const Size(430, 932), bars: (47, 34));
    expect(_shown(tester), 1);
    expect(_scroll(tester), 0);
    expect(tester.getRect(find.byKey(firstRunMoreKey)).bottom, 932 - 34 - _foot);
    // The brand is stacked and centred: the tile with its corner marks over the name alone.
    final mark = tester.getRect(find.byType(KitBrandTile));
    final word = tester.getRect(find.byType(BrandWordmark));
    final title = tester.getRect(_title);
    expect(mark.height, greaterThanOrEqualTo(96));
    expect(mark.center.dx, closeTo(215, 0.01));
    expect(word.center.dx, closeTo(215, 0.01));
    expect(word.top, greaterThan(mark.bottom));
    final above = mark.top - 47, below = title.top - (word.top + word.height * 70 / 148.46);
    expect((above - below).abs(), lessThan(48), reason: 'no empty band on one side of the brand');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a small phone: the stacked brand, and both buttons tall enough to press', (tester) async {
    await _pump(tester, size: const Size(360, 640), bars: (24, 0));
    expect(_shown(tester), 1);
    expect(_scroll(tester), 0);
    expect(tester.getRect(find.byType(BrandWordmark)).bottom, lessThan(tester.getRect(_title).top));
    final create = tester.getRect(find.byKey(firstRunCreateKey));
    final more = tester.getRect(find.byKey(firstRunMoreKey));
    expect(create.height, greaterThanOrEqualTo(48));
    expect(create.width, 360 - 32);
    expect(more.height, greaterThanOrEqualTo(48));
    expect(more.top, greaterThanOrEqualTo(create.bottom));
    expect(more.bottom, 640 - _foot);
    expect(tester.takeException(), isNull);
  });

  for (final tor in [false, true]) {
    testWidgets('More options: Restore and Link with a second line${tor ? ', and the Tor row' : ', no Tor row'}', (tester) async {
      await _pump(tester, size: const Size(390, 844), tor: tor);
      for (final k in [firstRunRestoreKey, firstRunLinkKey, firstRunTorOnlyKey]) {
        expect(find.byKey(k), findsNothing);
      }
      await _openMore(tester);
      for (final (k, line) in [(firstRunRestoreKey, _l.deskOnbWelcomeRestoreSub), (firstRunLinkKey, _l.linkSetupSub)]) {
        expect(find.descendant(of: find.byKey(k), matching: find.text(line)), findsOneWidget);
        expect(tester.getRect(find.byKey(k)).height, greaterThanOrEqualTo(48));
      }
      expect(find.byKey(firstRunTorOnlyKey), tor ? findsOneWidget : findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a short field takes the name alone, a shorter one none; the block then scrolls', (tester) async {
    var alone = false;
    for (var h = 320.0; h <= 780 && !alone; h += 10) {
      await _pump(tester, size: Size(360, h));
      alone = find.byType(BrandWordmark).evaluate().isNotEmpty && find.byType(KitBrandTile).evaluate().isEmpty;
    }
    expect(alone, isTrue);
    expect(_scroll(tester), 0);
    expect(tester.takeException(), isNull);
    await _pump(tester, size: const Size(360, 260));
    expect(find.byType(EpicMark), findsNothing);
    expect(_shown(tester), 1);
    expect(tester.takeException(), isNull);
  });

  for (final (name, size, bars) in [
    ('an iPhone at the largest accessibility size', const Size(390, 844), (47.0, 34.0)),
    ('a 360 x 640 dp phone at the largest text', const Size(360, 640), (24.0, 0.0)),
  ]) {
    testWidgets('$name: both buttons are on the first screen and the title breaks between words only', (tester) async {
      await _pump(tester, size: size, textScale: 3.12, bars: bars);
      expect(_scroll(tester), 0, reason: 'nothing below the fold');
      expect(_titleLines(tester), lessThanOrEqualTo(2));
      expect(_shown(tester), inInclusiveRange(1, 3.12));
      final create = tester.getRect(find.byKey(firstRunCreateKey));
      final more = tester.getRect(find.byKey(firstRunMoreKey));
      expect(create.top, greaterThan(tester.getRect(find.text(_l.welcomeLine)).bottom));
      expect(more.top, greaterThanOrEqualTo(create.bottom));
      expect(more.bottom, lessThanOrEqualTo(size.height - bars.$2));
      expect(tester.takeException(), isNull);
      await _openMore(tester);
      expect(find.byKey(firstRunRestoreKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('text a little larger than plain keeps its size where the screen has the room', (tester) async {
    await _pump(tester, size: const Size(430, 932), textScale: 1.3);
    expect(_shown(tester), 1.3);
    expect(find.byType(EpicMark), findsOneWidget);
    expect(_scroll(tester), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Night draws the same frame', (tester) async {
    await _pump(tester, size: const Size(430, 932), dark: true);
    expect(_scroll(tester), 0);
    expect(find.byType(EpicMark), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
