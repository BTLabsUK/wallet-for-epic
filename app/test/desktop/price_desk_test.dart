// SPDX-License-Identifier: Apache-2.0
// The desktop's EPIC price: the status bar's price, Overview's price line, the price dialog they
// open and the currency select, found by the hooks of section 9 of the currency design.
import 'dart:io';

import 'package:epic_wallet/src/advanced.dart' show NetworkMode;
import 'package:epic_wallet/src/btlabs_public.dart' show parseBundledCurrencies;
import 'package:epic_wallet/src/desktop/app/status_bar.dart' show DeskStatusBar;
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/state.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/overview_screen.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/price_dialog.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/currency_select.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network_gate.dart' show NetGate;
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart' show secretStoreProvider;
import 'package:epic_wallet/src/rates/money_format.dart';
import 'package:epic_wallet/src/rates/price_state.dart' show offeredPrice;
import 'package:epic_wallet/src/rates/rates_models.dart';
import 'package:epic_wallet/src/rates/rates_providers.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/trust_ids.dart';
import 'package:epic_wallet/src/ui/price_chart.dart';
import 'package:epic_wallet/src/ui/price_words.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;
final DateTime _asOf = DateTime.utc(2026, 12, 3, 9, 10);
final DateTime _fresh = _asOf.add(const Duration(minutes: 10));
final DateTime _late = _asOf.add(const Duration(minutes: 50));

final CurrencyCatalog _catalog = parseBundledCurrencies(File('assets/currencies/currencies.json').readAsStringSync())!;

final RatesSnapshot _snapshot = RatesSnapshot(
  asOf: _asOf,
  expiresAt: _asOf.add(const Duration(hours: 48)),
  epicUsd: 0.9782,
  epicAsOf: _asOf,
  change24h: -3.1,
  volumeUsd24h: 15320.5,
  markets: 4,
  status: EpicStatus.ok,
  fxDate: '2026-12-02',
  rates: const {'usd': 0.9782, 'eur': 0.9044, 'jpy': 146.5, 'pln': 3.91, 'btc': 0.00001748},
  fxAgeDays: const {},
  serial: 1,
);

final HistorySeries _day = HistorySeries(
  step: 300,
  start: _asOf.subtract(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000,
  values: const [0.90, 0.91, 0.905, 0.912, 0.9044],
);

class _Rates extends RatesNotifier {
  _Rates(this.snapshot);
  final RatesSnapshot? snapshot;
  @override
  Future<RatesSnapshot?> build() async => snapshot;
}

class _Catalog extends CurrencyCatalogNotifier {
  @override
  Future<CurrencyCatalog> build() async => _catalog;
}

/// The held snapshot's price; no request.
class _Source implements PriceSource {
  const _Source(this.snapshot);
  final RatesSnapshot? snapshot;
  @override
  Future<double?> price(String currency) async => snapshot == null ? null : offeredPrice(snapshot!, currency);
}

Future<(ProviderContainer, MemorySecretStore)> _pump(
  WidgetTester tester,
  Widget child, {
  DateTime? now,
  RatesSnapshot? snapshot,
  bool noSnapshot = false,
  String currency = 'eur',
  String favourites = 'usd,pln',
  bool wallet = false,
  bool showFiat = true,
}) async {
  final store = MemorySecretStore({'app.fiat': currency, 'app.fiat_favourites': favourites, 'app.show_fiat': '$showFiat'});
  final held = noSnapshot ? null : snapshot ?? _snapshot;
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero)),
      secretStoreProvider.overrideWithValue(store),
      priceChainProvider.overrideWithValue(null),
      priceSourceProvider.overrideWithValue(_Source(held)),
      clockProvider.overrideWithValue(() => now ?? _fresh),
      ratesSnapshotProvider.overrideWith(() => _Rates(held)),
      currencyCatalogProvider.overrideWith(_Catalog.new),
      ratesHistoryProvider.overrideWith(
        (ref, code) async => RatesHistory(code: code, asOf: _asOf, expiresAt: _asOf.add(const Duration(days: 7)), serial: 1, series: {'1d': _day}),
      ),
    ],
  );
  addTearDown(container.dispose);
  if (wallet) await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildDeskTheme(Brightness.dark),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!),
        home: Scaffold(body: child),
      ),
    ),
  );
  await _settle(tester);
  return (container, store);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// A section 9 hook: a [TrustId] or a semantics identifier.
Finder _hook(String id) => find.byWidgetPredicate((w) => (w is TrustId && w.id == id) || (w is Semantics && w.properties.identifier == id));

String _price(String code, double value) => localDigits(_l, MoneyFormat.unitPrice(_catalog.of(code)!, value));

void main() {
  group('price dialog', () {
    testWidgets('the price, its state, the change, the chart with its axis and the favourites', (tester) async {
      await _pump(tester, const PriceDialog());
      expect(find.descendant(of: _hook('price-header'), matching: find.text(_price('eur', 0.9044))), findsOneWidget);
      expect(find.descendant(of: _hook('price-status'), matching: find.text('${_l.priceAsOf(priceTime(_l, _asOf, _fresh))} · ${_l.deskPriceMarkets(4)}')), findsOneWidget);
      expect(_hook('price-change'), findsOneWidget);
      expect(_hook('price-chart'), findsOneWidget);
      expect(_hook('price-info'), findsOneWidget);
      expect(_hook('price-currency'), findsOneWidget);
      final span = seriesSpan(_day)!;
      expect(find.text(PriceRange.d1.axisTime(_l, span.start)), findsOneWidget);
      expect(find.text(PriceRange.d1.axisTime(_l, span.end)), findsOneWidget);
      for (final r in PriceRange.values) {
        expect(_hook('price-range-${r.key}'), findsOneWidget, reason: r.key);
      }
      expect(_hook('price-fav-usd'), findsOneWidget);
      expect(_hook('price-fav-pln'), findsOneWidget);
    });

    testWidgets('← and → read the chart as soon as the dialog opens', (tester) async {
      await _pump(tester, const PriceDialog());
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await _settle(tester);
      expect(find.descendant(of: _hook('price-header'), matching: find.text(_price('eur', 0.912))), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await _settle(tester);
      expect(find.descendant(of: _hook('price-header'), matching: find.text(_price('eur', 0.9044))), findsOneWidget);
    });

    testWidgets('a favourite switches the dialog, not the display currency', (tester) async {
      final (_, store) = await _pump(tester, const PriceDialog());
      await tester.tap(_hook('price-fav-pln'));
      await _settle(tester);
      expect(find.descendant(of: _hook('price-header'), matching: find.text(_price('pln', 3.91))), findsOneWidget);
      expect(store.values['app.fiat'], 'eur');
    });

    testWidgets('no favourites: one button to add them', (tester) async {
      await _pump(tester, const PriceDialog(), favourites: '');
      expect(_hook('price-fav-add'), findsOneWidget);
      expect(_hook('price-fav-edit'), findsNothing);
    });

    testWidgets('an old price shows the clock mark in the status line', (tester) async {
      await _pump(tester, const PriceDialog(), now: _late);
      expect(find.descendant(of: _hook('price-status'), matching: find.byType(OldPriceBadge)), findsOneWidget);
      expect(find.text(_l.priceNotUpdatedSince(priceTime(_l, _asOf, _late))), findsOneWidget);
    });

    testWidgets('no rates held: the empty state', (tester) async {
      await _pump(tester, const PriceDialog(), noSnapshot: true);
      expect(_hook('price-empty'), findsOneWidget);
      expect(_hook('price-header'), findsNothing);
    });

    testWidgets('no rate for the currency: a button to choose another', (tester) async {
      await _pump(tester, const PriceDialog(), currency: 'gbp');
      expect(find.text(_l.priceNoRateTitle(_catalog.name('gbp', 'en'))), findsOneWidget);
      expect(_hook('price-choose'), findsOneWidget);
    });
  });

  group('currency select', () {
    testWidgets('opens a list with search; a row sets the display currency', (tester) async {
      final (_, store) = await _pump(tester, const Center(child: SizedBox(width: 320, child: ECurrencySelect(semanticsId: 'set-currency'))));
      expect(find.descendant(of: _hook('set-currency'), matching: find.text(_catalog.name('eur', 'en'))), findsOneWidget);
      await tester.tap(_hook('set-currency'));
      await _settle(tester);
      expect(_hook('currency-search'), findsOneWidget);
      expect(_hook('currency-row-jpy'), findsOneWidget);

      await tester.enterText(find.descendant(of: _hook('currency-search'), matching: find.byType(EditableText)), 'qqqq');
      await _settle(tester);
      expect(_hook('currency-empty'), findsOneWidget);

      await tester.enterText(find.descendant(of: _hook('currency-search'), matching: find.byType(EditableText)), 'yen');
      await _settle(tester);
      expect(_hook('currency-row-jpy'), findsOneWidget);
      await tester.tap(_hook('currency-row-jpy'));
      await _settle(tester);
      expect(_hook('currency-search'), findsNothing);
      expect(store.values['app.fiat'], 'jpy');
    });

    testWidgets('no match in a short window: the message scrolls', (tester) async {
      await _pump(tester, const Center(child: SizedBox(width: 320, child: ECurrencySelect(semanticsId: 'set-currency'))));
      tester.view.physicalSize = const Size(900, 560);
      await _settle(tester);
      await tester.tap(_hook('set-currency'));
      await _settle(tester);
      await tester.enterText(find.descendant(of: _hook('currency-search'), matching: find.byType(EditableText)), 'qqqq');
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(_hook('currency-empty'), findsOneWidget);
      expect(tester.state<ScrollableState>(find.ancestor(of: _hook('currency-empty'), matching: find.byType(Scrollable)).first).position.maxScrollExtent, greaterThan(0));
    });

    testWidgets('the star stores a favourite', (tester) async {
      final (_, store) = await _pump(tester, const Center(child: SizedBox(width: 320, child: ECurrencySelect(semanticsId: 'set-currency'))));
      await tester.tap(_hook('set-currency'));
      await _settle(tester);
      await tester.tap(_hook('currency-star-jpy').first);
      await _settle(tester);
      expect(store.values['app.fiat_favourites'], 'usd,pln,jpy');
    });

    testWidgets('an old price puts the clock mark over the list', (tester) async {
      await _pump(tester, const Center(child: SizedBox(width: 320, child: ECurrencySelect(semanticsId: 'set-currency'))), now: _late);
      await tester.tap(_hook('set-currency'));
      await _settle(tester);
      expect(_hook('currency-caption-badge'), findsOneWidget);
    });

    testWidgets('disabled: no list opens', (tester) async {
      await _pump(tester, const Center(child: SizedBox(width: 320, child: ECurrencySelect(semanticsId: 'set-currency', enabled: false, disabledReason: 'Off'))));
      await tester.tap(_hook('set-currency'), warnIfMissed: false);
      await _settle(tester);
      expect(_hook('currency-search'), findsNothing);
    });
  });

  group('status bar', () {
    testWidgets('shows what one EPIC costs and opens the price dialog', (tester) async {
      await _pump(tester, const Align(alignment: Alignment.bottomCenter, child: DeskStatusBar()), wallet: true);
      final cell = find.byKey(const ValueKey('bar-price'));
      expect(cell, findsOneWidget);
      expect(find.descendant(of: cell, matching: find.text(_price('eur', 0.9044))), findsOneWidget);
      await tester.tap(cell);
      await _settle(tester);
      expect(find.byType(PriceDialog), findsOneWidget);
    });

    testWidgets('an old price wears the clock, its words in the label', (tester) async {
      await _pump(tester, const Align(alignment: Alignment.bottomCenter, child: DeskStatusBar()), wallet: true, now: _late);
      final cell = find.byKey(const ValueKey('bar-price'));
      final words = _l.priceNotUpdatedSince(priceTime(_l, _asOf, _late));
      expect(find.bySemanticsLabel(RegExp(RegExp.escape(words))), findsOneWidget);
      expect(find.descendant(of: cell, matching: find.byType(Icon)), findsOneWidget);
    });

    testWidgets('back from Node only the price shows again at once', (tester) async {
      addTearDown(() => NetGate.set(NetworkMode.standard));
      final (container, _) = await _pump(tester, const Align(alignment: Alignment.bottomCenter, child: DeskStatusBar()), wallet: true);
      final desk = container.read(deskProvider.notifier);
      Future<void> mode(NetworkMode m) async {
        final s = container.read(deskProvider).settings;
        await tester.runAsync(() => desk.saveSettings(s.copyWith(advanced: s.advanced.withMode(m))));
        await _settle(tester);
      }

      await mode(NetworkMode.nodeOnly);
      expect(find.byKey(const ValueKey('bar-price')), findsNothing);
      await mode(NetworkMode.standard);
      final cell = find.byKey(const ValueKey('bar-price'));
      expect(cell, findsOneWidget);
      expect(find.descendant(of: cell, matching: find.text(_price('eur', 0.9044))), findsOneWidget);
    });

    testWidgets('Show prices off: no price cell', (tester) async {
      await _pump(tester, const Align(alignment: Alignment.bottomCenter, child: DeskStatusBar()), wallet: true, showFiat: false);
      expect(find.byKey(const ValueKey('bar-price')), findsNothing);
    });
  });

  group('overview', () {
    testWidgets('the price line opens the price dialog', (tester) async {
      await _pump(tester, const OverviewScreen(), wallet: true);
      final line = _hook('overview-price');
      expect(line, findsOneWidget);
      expect(_hook('overview-price-badge'), findsNothing);
      await tester.ensureVisible(line);
      await tester.tap(line);
      await _settle(tester);
      expect(find.byType(PriceDialog), findsOneWidget);
    });

    testWidgets('an old price puts the clock mark under the value', (tester) async {
      await _pump(tester, const OverviewScreen(), wallet: true, now: _late);
      expect(_hook('overview-price-badge'), findsOneWidget);
    });
  });
}
