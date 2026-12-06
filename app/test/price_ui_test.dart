// SPDX-License-Identifier: Apache-2.0
// The phone's currency picker, EPIC price page and old-price mark on the amount entry, found by
// the hooks of section 9 of the currency design.
import 'dart:io';

import 'package:epic_wallet/src/btlabs_public.dart' show parseBundledCurrencies;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/rates/money_format.dart';
import 'package:epic_wallet/src/rates/rates_models.dart';
import 'package:epic_wallet/src/rates/rates_providers.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/trust_ids.dart';
import 'package:epic_wallet/src/ui/currency_picker_screen.dart';
import 'package:epic_wallet/src/ui/fiat_amount_field.dart' show AmountPriceBadge;
import 'package:epic_wallet/src/ui/price_chart.dart';
import 'package:epic_wallet/src/ui/price_screen.dart';
import 'package:epic_wallet/src/ui/price_words.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;
final DateTime _asOf = DateTime.utc(2026, 12, 3, 9, 10);

/// Ten minutes after the rates: current. Fifty: "Not updated".
final DateTime _fresh = _asOf.add(const Duration(minutes: 10));
final DateTime _late = _asOf.add(const Duration(minutes: 50));

final CurrencyCatalog _catalog = parseBundledCurrencies(File('assets/currencies/currencies.json').readAsStringSync())!;

RatesSnapshot _snapshot() => RatesSnapshot(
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

/// A day of five-minute points, enough for a line.
final HistorySeries _day = HistorySeries(
  step: 300,
  start: _asOf.subtract(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000,
  values: const [0.90, 0.91, 0.905, 0.912, 0.9044],
);

RatesHistory _history(String code) => RatesHistory(
  code: code,
  asOf: _asOf,
  expiresAt: _asOf.add(const Duration(days: 7)),
  serial: 1,
  series: {'1d': _day, '7d': const HistorySeries(step: 3600, start: 0, values: [])},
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

class _Home extends HomeNotifier {
  @override
  Future<HomeData> build() => Future<HomeData>.error(StateError('no wallet'));
}

Future<MemorySecretStore> _pump(
  WidgetTester tester,
  Widget child, {
  DateTime? now,
  RatesSnapshot? snapshot,
  bool noSnapshot = false,
  String currency = 'eur',
  String favourites = 'usd,pln',
  RatesHistory? Function(String code)? history,
}) async {
  final store = MemorySecretStore({'app.fiat': currency, 'app.fiat_favourites': favourites});
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        secretStoreProvider.overrideWithValue(store),
        priceChainProvider.overrideWithValue(null),
        clockProvider.overrideWithValue(() => now ?? _fresh),
        ratesSnapshotProvider.overrideWith(() => _Rates(noSnapshot ? null : snapshot ?? _snapshot())),
        currencyCatalogProvider.overrideWith(_Catalog.new),
        ratesHistoryProvider.overrideWith((ref, code) async => (history ?? _history)(code)),
        homeProvider.overrideWith(_Home.new),
      ],
      child: MaterialApp(
        theme: buildWalletTheme(protocolDark, Brightness.dark),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // No motion: rows open and close at once.
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!),
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

/// A section 9 hook: a [TrustId] or a semantics identifier.
Finder _hook(String id) => find.byWidgetPredicate((w) => (w is TrustId && w.id == id) || (w is Semantics && w.properties.identifier == id));

String _price(String code, double value) => localDigits(_l, MoneyFormat.unitPrice(_catalog.of(code)!, value));

void main() {
  group('currency picker', () {
    testWidgets('lists the catalogue with prices; the chosen one has the tick', (tester) async {
      await _pump(tester, const CurrencyPickerScreen(backLabel: 'Settings'));
      expect(_hook('currency-search'), findsOneWidget);
      expect(_hook('currency-row-eur'), findsOneWidget);
      expect(_hook('currency-fav-row-usd'), findsOneWidget);
      expect(_hook('currency-fav-row-pln'), findsOneWidget);
      final eur = tester.widget<Semantics>(find.descendant(of: _hook('currency-row-eur'), matching: find.byType(Semantics)).first);
      expect(eur.properties.selected, isTrue);
      // A current price shows no mark over the list.
      expect(_hook('currency-caption-badge'), findsNothing);
      expect(find.text(_l.currencyPerEpic), findsOneWidget);
      // It opens at its top, Favourites in view, after the rows above the centre have grown.
      final list = tester.state<ScrollableState>(find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable))).position;
      expect(list.pixels, list.minScrollExtent);
      expect(find.text(_l.currencyFavourites).hitTestable(), findsOneWidget);
    });

    testWidgets('search narrows the list; no match shows the empty state', (tester) async {
      await _pump(tester, const CurrencyPickerScreen(backLabel: 'Settings'));
      await tester.enterText(find.descendant(of: _hook('currency-search'), matching: find.byType(EditableText)), 'polish');
      await tester.pumpAndSettle();
      expect(_hook('currency-row-pln'), findsOneWidget);
      expect(_hook('currency-row-eur'), findsNothing);
      expect(_hook('currency-empty'), findsNothing);
      expect(find.text(_l.currencyPerEpic), findsOneWidget);

      await tester.enterText(find.descendant(of: _hook('currency-search'), matching: find.byType(EditableText)), 'qqqq');
      await tester.pumpAndSettle();
      expect(_hook('currency-empty'), findsOneWidget);
      expect(find.text(_l.currencyNoneFound), findsOneWidget);
      // No prices listed: the "1 EPIC" caption goes with them.
      expect(find.text(_l.currencyPerEpic), findsNothing);
    });

    testWidgets('the star adds a favourite and stores it; again removes it', (tester) async {
      final store = await _pump(tester, const CurrencyPickerScreen(backLabel: 'Settings'));
      expect(_hook('currency-fav-row-jpy'), findsNothing);
      await tester.tap(_hook('currency-star-jpy').first);
      await tester.pumpAndSettle();
      expect(store.values['app.fiat_favourites'], 'usd,pln,jpy');
      expect(_hook('currency-fav-row-jpy'), findsOneWidget);

      await tester.tap(_hook('currency-star-jpy').first);
      await tester.pumpAndSettle();
      expect(store.values['app.fiat_favourites'], 'usd,pln');
      expect(_hook('currency-fav-row-jpy'), findsNothing);
    });

    testWidgets('a row chooses the display currency', (tester) async {
      final store = await _pump(tester, const CurrencyPickerScreen(backLabel: 'Settings'));
      await tester.tap(_hook('currency-row-jpy'));
      await tester.pumpAndSettle();
      expect(store.values['app.fiat'], 'jpy');
    });

    testWidgets('an old price puts the clock mark over the list', (tester) async {
      await _pump(tester, const CurrencyPickerScreen(backLabel: 'Settings'), now: _late);
      expect(_hook('currency-caption-badge'), findsOneWidget);
      expect(find.text(_l.priceNotUpdatedSince(priceTime(_l, _asOf, _late))), findsOneWidget);
    });
  });

  group('EPIC price page', () {
    testWidgets('the price, its state, the change and the chart with its axis', (tester) async {
      await _pump(tester, const PriceScreen(backLabel: 'Currency'));
      expect(find.descendant(of: _hook('price-header'), matching: find.text(_price('eur', 0.9044))), findsOneWidget);
      expect(find.descendant(of: _hook('price-status'), matching: find.text(_l.priceAsOf(priceTime(_l, _asOf, _fresh)))), findsOneWidget);
      expect(_hook('price-change'), findsOneWidget);
      expect(find.text(PriceRange.d1.words(_l)), findsOneWidget);
      expect(_hook('price-chart'), findsOneWidget);
      expect(_hook('price-info'), findsOneWidget);
      final span = seriesSpan(_day)!;
      expect(find.text(PriceRange.d1.axisTime(_l, span.start)), findsOneWidget);
      expect(find.text(PriceRange.d1.axisTime(_l, span.end)), findsOneWidget);
      for (final r in PriceRange.values) {
        expect(_hook('price-range-${r.key}'), findsOneWidget, reason: r.key);
      }
    });

    testWidgets('a range with too few points says so; a missing history offers a retry', (tester) async {
      var asked = 0;
      await _pump(
        tester,
        const PriceScreen(backLabel: 'Currency'),
        history: (code) {
          asked++;
          return asked == 1 ? null : _history(code);
        },
      );
      expect(find.text(_l.priceChartNone), findsOneWidget);
      await tester.tap(_hook('price-chart-retry'));
      await tester.pumpAndSettle();
      expect(find.text(_l.priceChartNone), findsNothing);
      expect(asked, 2);

      await tester.tap(_hook('price-range-7d'));
      await tester.pumpAndSettle();
      expect(find.text(_l.priceChartFew), findsOneWidget);
    });

    testWidgets('a favourite switches the page, not the display currency', (tester) async {
      final store = await _pump(tester, const PriceScreen(backLabel: 'Currency'));
      expect(_hook('price-fav-usd'), findsOneWidget);
      expect(_hook('price-fav-pln'), findsOneWidget);
      await tester.ensureVisible(_hook('price-fav-pln'));
      await tester.tap(_hook('price-fav-pln'));
      await tester.pumpAndSettle();
      expect(find.descendant(of: _hook('price-header'), matching: find.text(_price('pln', 3.91))), findsOneWidget);
      expect(store.values['app.fiat'], 'eur');
      final chip = tester.widget<Semantics>(find.descendant(of: _hook('price-currency'), matching: find.byType(Semantics)).first);
      expect(chip.properties.label, '${_l.currencyChange}, PLN');
    });

    testWidgets('an old price shows the clock mark in the status line', (tester) async {
      await _pump(tester, const PriceScreen(backLabel: 'Currency'), now: _late);
      expect(find.descendant(of: _hook('price-status'), matching: find.byType(OldPriceBadge)), findsOneWidget);
      expect(find.text(_l.priceNotUpdatedSince(priceTime(_l, _asOf, _late))), findsOneWidget);
    });

    testWidgets('no rates held: the empty state', (tester) async {
      await _pump(tester, const PriceScreen(backLabel: 'Currency'), noSnapshot: true);
      expect(find.text(_l.priceNoneTitle), findsOneWidget);
      expect(_hook('price-header'), findsNothing);
    });

    testWidgets('no rate for the currency: the empty state names it', (tester) async {
      await _pump(tester, const PriceScreen(backLabel: 'Currency'), currency: 'gbp');
      expect(find.text(_l.priceNoRateTitle(_catalog.name('gbp', 'en'))), findsOneWidget);
      expect(find.text(_l.currencyChoose), findsOneWidget);
    });
  });

  group('amount entry', () {
    testWidgets('a current price puts no mark under the fiat line', (tester) async {
      await _pump(tester, const Scaffold(body: Center(child: AmountPriceBadge())));
      expect(_hook('amount-price-badge'), findsNothing);
    });

    testWidgets('an old price puts the clock mark under the fiat line', (tester) async {
      await _pump(tester, const Scaffold(body: Center(child: AmountPriceBadge())), now: _late);
      expect(_hook('amount-price-badge'), findsOneWidget);
      expect(find.text(_l.priceNotUpdatedSince(priceTime(_l, _asOf, _late))), findsOneWidget);
    });
  });
}
