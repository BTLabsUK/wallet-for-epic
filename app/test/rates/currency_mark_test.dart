// SPDX-License-Identifier: Apache-2.0
// A currency's picture: a flag, a coin or the code on a tile, one widget on the phone and the
// desktop. Every bundled flag and coin parses through flutter_svg's own parser without a warning.
import 'dart:io';

import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/rates/rates_models.dart';
import 'package:epic_wallet/src/ui/currency_mark.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_graphics_compiler/vector_graphics_compiler.dart' as vg;

Currency _c(String code, {String? flag, CurrencyKind kind = CurrencyKind.fiat}) => Currency(
  code: code,
  kind: kind,
  digits: 2,
  symbol: code.toUpperCase(),
  narrow: code.toUpperCase(),
  flag: flag,
  names: {'en': code},
);

Widget _phone(Widget child) => MaterialApp(
  theme: buildWalletTheme(protocolDark, Brightness.dark),
  home: Scaffold(body: Center(child: child)),
);

Widget _desk(Widget child) => MaterialApp(
  theme: buildDeskTheme(Brightness.dark),
  home: Scaffold(body: Center(child: child)),
);

String? _svgAsset(WidgetTester tester) {
  final svgs = find.byType(SvgPicture);
  if (svgs.evaluate().isEmpty) return null;
  return (tester.widget<SvgPicture>(svgs).bytesLoader as SvgAssetLoader).assetName;
}

/// The stateful picture under the SvgPicture: flutter_svg's VectorGraphic.
final Finder _picture = find.descendant(
  of: find.byType(SvgPicture),
  matching: find.byWidgetPredicate((w) => w is StatefulWidget),
).first;

void main() {
  group('which picture', () {
    test('a fiat currency takes its flag, a coin its coin, the rest the code tile', () {
      expect(currencyMarkAsset(_c('usd', flag: 'us')), 'assets/flags/us.svg');
      expect(currencyMarkAsset(_c('eur', flag: 'eu')), 'assets/flags/eu.svg');
      expect(currencyMarkAsset(_c('btc', flag: 'crypto-btc', kind: CurrencyKind.crypto)), 'assets/coins/btc.svg');
      expect(currencyMarkAsset(_c('eth', kind: CurrencyKind.crypto)), 'assets/coins/eth.svg');
      expect(currencyMarkAsset(_c('xau', flag: 'xau', kind: CurrencyKind.metal)), isNull);
      expect(currencyMarkAsset(_c('xof')), isNull, reason: 'a union currency has no flag');
      expect(currencyMarkAsset(_c('xdr', flag: 'xx')), isNull);
    });
  });

  testWidgets('a flag is drawn 4:3 from its file, with no semantics of its own', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_phone(CurrencyMark(currency: _c('pln', flag: 'pl'))));
    expect(_svgAsset(tester), 'assets/flags/pl.svg');
    expect(tester.getSize(find.byType(CurrencyMark)), const Size(28, 21));
    expect(find.byType(ExcludeSemantics), findsWidgets);
    expect(find.bySemanticsLabel('PLN'), findsNothing);
    handle.dispose();
  });

  testWidgets('a mark given another currency draws a fresh picture of the new flag', (tester) async {
    await tester.pumpWidget(_phone(CurrencyMark(currency: _c('gmd', flag: 'gm'))));
    final before = tester.state(_picture);
    await tester.pumpWidget(_phone(CurrencyMark(currency: _c('zwg', flag: 'zw'))));
    expect(_svgAsset(tester), 'assets/flags/zw.svg');
    expect(tester.state(_picture), isNot(same(before)));
  });

  testWidgets('a coin is a circle the height of the box', (tester) async {
    await tester.pumpWidget(_phone(CurrencyMark(currency: _c('btc', flag: 'crypto-btc', kind: CurrencyKind.crypto), width: 40)));
    expect(_svgAsset(tester), 'assets/coins/btc.svg');
    expect(find.byType(ClipOval), findsOneWidget);
    expect(tester.getSize(find.byType(ClipOval)), const Size(30, 30));
  });

  testWidgets('no flag gives the code on a tile, on the phone and the desktop', (tester) async {
    await tester.pumpWidget(_phone(CurrencyMark(currency: _c('xof'))));
    expect(_svgAsset(tester), isNull);
    expect(find.text('XOF'), findsOneWidget);

    await tester.pumpWidget(_desk(CurrencyMark(currency: _c('xau', kind: CurrencyKind.metal), width: 24)));
    await tester.pumpAndSettle();
    expect(_svgAsset(tester), isNull);
    expect(find.text('XAU'), findsOneWidget);
    expect(tester.getSize(find.byType(CurrencyMark)), const Size(24, 18));
  });

  testWidgets('every bundled flag and coin parses without a warning', (tester) async {
    final files = [
      for (final dir in ['assets/flags', 'assets/coins'])
        for (final f in Directory(dir).listSync().whereType<File>())
          if (f.path.endsWith('.svg')) '$dir/${f.uri.pathSegments.last}',
    ]..sort();
    expect(files.where((f) => f.startsWith('assets/flags/')).length, greaterThan(150));
    expect(files.where((f) => f.startsWith('assets/coins/')).length, 7);
    await tester.runAsync(() async {
      for (final asset in files) {
        final xml = await rootBundle.loadString(asset);
        // flutter_svg does not draw <use> reliably (the EU stars were lost): tool/flag_icons.py
        // inlines every one.
        expect(xml, isNot(contains('<use')), reason: '$asset: run tool/flag_icons.py');
        expect(
          () => vg.encodeSvg(
            xml: xml,
            debugName: asset,
            warningsAsErrors: true,
            enableClippingOptimizer: false,
            enableMaskingOptimizer: false,
            enableOverdrawOptimizer: false,
          ),
          returnsNormally,
          reason: asset,
        );
      }
    });
  });
}
