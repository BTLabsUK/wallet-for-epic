// SPDX-License-Identifier: Apache-2.0
// The first step (Welcome) in its room: the greeting and both ways in as one block at the foot,
// the brand in the field above it at the field's size, and at the largest text sizes the words
// step down until both cards (and the Tor row) are on the first screen with the title's word
// whole.
import 'package:epic_wallet/src/first_start.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/ui/first_run_screen.dart';
import 'package:epic_wallet/src/ui/kit/kit_brand_tile.dart';
import 'package:epic_wallet/src/ui/theme/brand.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:flutter/material.dart';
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

/// Welcome at [size] dp with the system's text at [textScale]; [tor] shows the Tor only row.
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
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const FirstRunScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder get _title => find.text(_l.firstRunTitle);

double _scroll(WidgetTester tester) => tester.state<ScrollableState>(find.byType(Scrollable).first).position.maxScrollExtent;

/// The title's lines as laid out.
int _titleLines(WidgetTester tester) {
  final p = tester.renderObject<RenderParagraph>(_title);
  return p.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: _l.firstRunTitle.length)).map((b) => b.top).toSet().length;
}

/// The text size the title is shown at, over the plain size.
double _shown(WidgetTester tester) => MediaQuery.textScalerOf(tester.element(_title)).scale(100) / 100;

/// The gap under the block, above the system's inset.
const double _foot = 14;

void main() {
  testWidgets('a large phone: the block at the foot, the tile over the name in the field, nothing stepped', (tester) async {
    await _pump(tester, size: const Size(430, 932), tor: true, bars: (47, 34));
    expect(_shown(tester), 1);
    expect(_scroll(tester), 0);
    expect(tester.getRect(find.byKey(firstRunTorOnlyKey)).bottom, 932 - 34 - _foot);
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

  testWidgets('a small phone keeps the stacked brand, smaller, and the same block', (tester) async {
    // The third card takes 82 dp: this is the 640 dp phone of before.
    await _pump(tester, size: const Size(360, 722), bars: (24, 0));
    expect(_shown(tester), 1);
    expect(_scroll(tester), 0);
    final mark = tester.getRect(find.byType(KitBrandTile));
    expect(mark.height, inInclusiveRange(72 + 18, 96 + 18));
    expect(tester.getRect(find.byType(BrandWordmark)).bottom, lessThan(tester.getRect(_title).top));
    expect(tester.getRect(find.byKey(firstRunLinkKey)).bottom, 722 - _foot);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the ways in are cards with a second line, the same height, and tall enough to press', (tester) async {
    await _pump(tester, size: const Size(390, 844));
    final create = tester.getRect(find.byKey(firstRunCreateKey));
    final restore = tester.getRect(find.byKey(firstRunRestoreKey));
    expect(create.height, greaterThanOrEqualTo(72));
    final link = tester.getRect(find.byKey(firstRunLinkKey));
    expect(restore.height, create.height);
    expect(link.height, greaterThanOrEqualTo(72));
    expect(create.width, 390 - 32);
    expect(find.descendant(of: find.byKey(firstRunCreateKey), matching: find.text(_l.deskOnbWelcomeCreateSub)), findsOneWidget);
    expect(find.descendant(of: find.byKey(firstRunRestoreKey), matching: find.text(_l.deskOnbWelcomeRestoreSub)), findsOneWidget);
    expect(find.descendant(of: find.byKey(firstRunLinkKey), matching: find.text(_l.linkSetupSub)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a short field takes the name alone, a shorter one none; the block then scrolls', (tester) async {
    // The height at which the field has room for the name alone (the third card moved it up).
    var alone = false;
    for (var h = 640.0; h <= 780 && !alone; h += 10) {
      await _pump(tester, size: Size(360, h), tor: true);
      alone = find.byType(BrandWordmark).evaluate().isNotEmpty && find.byType(KitBrandTile).evaluate().isEmpty;
    }
    expect(alone, isTrue);
    expect(find.byType(BrandWordmark), findsOneWidget);
    expect(_scroll(tester), 0);
    expect(tester.takeException(), isNull);
    await _pump(tester, size: const Size(360, 400), tor: true);
    expect(find.byType(EpicMark), findsNothing);
    expect(_shown(tester), 1);
    expect(tester.takeException(), isNull);
  });

  for (final (name, size, bars, tor) in [
    ('an iPhone at the largest accessibility size', const Size(390, 844), (47.0, 34.0), false),
    ('a 360 x 722 dp phone with the Tor row', const Size(360, 722), (24.0, 0.0), true),
  ]) {
    testWidgets('$name: the words step down, all three cards are on the first screen and the title is one line', (tester) async {
      await _pump(tester, size: size, textScale: 3.12, tor: tor, bars: bars);
      expect(_scroll(tester), 0, reason: 'nothing below the fold');
      expect(_titleLines(tester), 1);
      expect(_shown(tester), inInclusiveRange(1, 3.12));
      expect(_shown(tester), lessThan(3.12));
      final foot = size.height - bars.$2;
      final create = tester.getRect(find.byKey(firstRunCreateKey));
      final restore = tester.getRect(find.byKey(firstRunRestoreKey));
      final link = tester.getRect(find.byKey(firstRunLinkKey));
      expect(create.top, greaterThan(tester.getRect(find.text(_l.phoneWelcomeBody)).bottom));
      expect(restore.top, greaterThanOrEqualTo(create.bottom));
      expect(link.top, greaterThanOrEqualTo(restore.bottom));
      expect(link.bottom, lessThanOrEqualTo(foot));
      expect(create.height, greaterThanOrEqualTo(72));
      if (tor) expect(tester.getRect(find.byKey(firstRunTorOnlyKey)).bottom, lessThanOrEqualTo(foot));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a 360 x 640 dp phone: all three cards are on the first screen', (tester) async {
    await _pump(tester, size: const Size(360, 640), bars: (24, 0));
    expect(_scroll(tester), 0);
    for (final k in [firstRunCreateKey, firstRunRestoreKey, firstRunLinkKey]) {
      final r = tester.getRect(find.byKey(k));
      expect(r.top, greaterThanOrEqualTo(24));
      expect(r.bottom, lessThanOrEqualTo(640));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a 360 x 640 dp phone with the Tor row at the largest text: Create and Restore on the first screen, the link card by scrolling', (tester) async {
    await _pump(tester, size: const Size(360, 640), textScale: 3.12, tor: true, bars: (24, 0));
    expect(_titleLines(tester), 1);
    expect(tester.getRect(find.byKey(firstRunCreateKey)).bottom, lessThanOrEqualTo(640));
    expect(tester.getRect(find.byKey(firstRunRestoreKey)).bottom, lessThanOrEqualTo(640));
    await tester.ensureVisible(find.byKey(firstRunLinkKey));
    await tester.pump();
    expect(tester.getRect(find.byKey(firstRunLinkKey)).bottom, lessThanOrEqualTo(640));
    expect(tester.takeException(), isNull);
  });

  testWidgets('text a little larger than plain keeps its size where the screen has the room', (tester) async {
    await _pump(tester, size: const Size(430, 932), textScale: 1.3);
    expect(_shown(tester), 1.3);
    expect(find.byType(EpicMark), findsOneWidget);
    expect(_scroll(tester), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Night draws the same frame', (tester) async {
    await _pump(tester, size: const Size(430, 932), tor: true, dark: true);
    expect(_scroll(tester), 0);
    expect(find.byType(EpicMark), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
