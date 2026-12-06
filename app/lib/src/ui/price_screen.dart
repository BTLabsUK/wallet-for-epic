// SPDX-License-Identifier: Apache-2.0
/// The phone's EPIC price page: the price of 1 EPIC in a currency, its change, the chart over a
/// range, a few figures and the favourite currencies, which switch the page's currency only.
/// Opened from the currency picker's top row; the currency chip and Edit go back to it.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../price.dart';
import '../providers.dart' show homeProvider;
import '../rates/money_format.dart';
import '../rates/price_state.dart';
import '../rates/rates_models.dart';
import '../rates/rates_providers.dart';
import '../settings.dart';
import 'common.dart';
import 'currency_mark.dart';
import 'info_hint.dart';
import 'kit/kit_button.dart';
import 'kit/kit_empty_state.dart';
import 'kit/kit_group.dart';
import 'kit/kit_headers.dart';
import 'kit/kit_icons.dart';
import 'kit/kit_kv.dart';
import 'kit/kit_segmented.dart';
import 'kit/kit_support.dart';
import 'kit/kit_tokens.dart';
import 'phone_frame.dart' show phoneFrameBreakpoint;
import 'price_chart.dart';
import 'price_words.dart';
import 'theme/tokens.dart';

/// The change over [range]: the day's from the rates file, else from the first to the last
/// point of [series]. Null when there is none.
double? priceRangeChange(PriceRange range, RatesSnapshot? snapshot, HistorySeries? series) {
  if (range == PriceRange.d1) return snapshot?.change24h;
  return series == null ? null : seriesChange(series);
}

/// "3.1%", the size of [change] with one decimal; the arrow says the way.
String priceChangeText(AppLocalizations l, double change) => percentText(l, change.abs(), decimals: 1);

/// What a screen reader says for [change] over [range].
String priceChangeLabel(AppLocalizations l, double change, PriceRange range) {
  final pct = priceChangeText(l, change);
  return change < 0 ? l.priceChangeDown(pct, range.words(l)) : l.priceChangeUp(pct, range.words(l));
}

/// The arrow of [change]: none at zero. Never coloured.
IconData? priceChangeIcon(double? change) => change == null || change == 0 ? null : (change > 0 ? KitIcons.rise : KitIcons.fall);

/// The volume of the last 24 hours in [c], from the dollar volume at [price] per EPIC.
String? priceVolume(RatesSnapshot? snapshot, Currency c, double? price) {
  final usd = snapshot?.volumeUsd24h;
  if (snapshot == null || usd == null || price == null || snapshot.epicUsd <= 0) return null;
  return MoneyFormat.amount(c, usd / snapshot.epicUsd * price, short: true);
}

/// The phone's EPIC price page. [backLabel] names the page it was opened from.
class PriceScreen extends ConsumerStatefulWidget {
  const PriceScreen({super.key, required this.backLabel});

  final String backLabel;

  @override
  ConsumerState<PriceScreen> createState() => _PriceScreenState();
}

class _PriceScreenState extends ConsumerState<PriceScreen> {
  /// The page's own currency, from a favourite; the display currency while null.
  String? _code;
  PriceRange _range = PriceRange.d1;

  /// The point of the chart being read.
  int? _read;

  void _back() => Navigator.of(context).maybePop();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final catalog = ref.watch(currencyCatalogProvider).value ?? CurrencyCatalog.empty;
    final display = ref.watch(displayCurrencyProvider);
    final currency = (_code == null ? null : catalog.of(_code!)) ?? display;
    final code = currency.code;
    final state = ref.watch(priceStateOfProvider(code));
    final snapshot = ref.watch(ratesSnapshotProvider).value;
    final now = ref.watch(clockProvider)();
    final settings = ref.watch(appSettingsProvider).value ?? const AppSettings();
    final name = catalog.name(code, lang);

    final Widget body;
    if (state.freshness == PriceFreshness.none) {
      body = KitEmptyState(icon: KitIcons.chart, title: l.priceNoneTitle, message: l.priceNoneText);
    } else if (state.freshness == PriceFreshness.noRate) {
      body = KitEmptyState(icon: KitIcons.coins, title: l.priceNoRateTitle(name), message: l.priceNoRateText, actionLabel: l.currencyChoose, onAction: _back);
    } else {
      body = _content(context, currency: currency, name: name, state: state, snapshot: snapshot, now: now, settings: settings, catalog: catalog, lang: lang);
    }

    return SlotScaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: phoneFrameBreakpoint),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KitPageHeader(backLabel: widget.backLabel, onBack: _back, title: l.priceTitle, bottomGap: 8),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context, {
    required Currency currency,
    required String name,
    required PriceState state,
    required RatesSnapshot? snapshot,
    required DateTime now,
    required AppSettings settings,
    required CurrencyCatalog catalog,
    required String lang,
  }) {
    final l = context.l10n;
    final t = context.tokens;
    final still = MediaQuery.disableAnimationsOf(context);
    final history = ref.watch(ratesHistoryProvider(currency.code));
    final series = history.value?.series[_range.key];
    final expired = state.freshness == PriceFreshness.expired;
    final price = state.price;
    final read = _read;
    final readValue = read == null || series == null || read >= series.values.length ? null : series.values[read];
    final shown = readValue ?? price;
    final change = expired ? null : priceRangeChange(_range, snapshot, series);
    final lowHigh = series == null ? null : seriesLowHigh(series);
    String money(double v) => localDigits(l, MoneyFormat.unitPrice(currency, v));

    // The price, or the point being read.
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: kitId(
            'price-header',
            Semantics(
              liveRegion: read != null,
              child: Opacity(
                opacity: expired ? 0.5 : 1,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    shown == null ? '—' : money(shown),
                    maxLines: 1,
                    style: TextStyle(fontFamily: montserrat, fontSize: 40, fontWeight: FontWeight.w600, color: t.text, height: 1.15, fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        _CurrencyChip(currency: currency, onTap: _back),
      ],
    );

    // The change over the range, or the date of the point being read.
    final Widget changeLine;
    if (read != null && series != null) {
      changeLine = Text(_range.pointTime(l, seriesTime(series, read)), style: KitType.rowSub.copyWith(color: t.dim));
    } else if (change != null) {
      final icon = priceChangeIcon(change);
      changeLine = Semantics(
        label: priceChangeLabel(l, change, _range),
        excludeSemantics: true,
        child: Row(
          children: [
            if (icon != null) ...[Icon(icon, size: 14, color: t.dim), const SizedBox(width: 4)],
            Text(priceChangeText(l, change), style: KitType.rowSub.copyWith(color: t.dim)),
            const SizedBox(width: 6),
            Flexible(child: Text(_range.words(l), maxLines: 1, overflow: TextOverflow.ellipsis, style: KitType.rowSub.copyWith(color: t.faint))),
          ],
        ),
      );
    } else {
      changeLine = const SizedBox.shrink();
    }

    final words = priceStateWords(l, state, now);
    final status = Row(
      children: [
        Expanded(
          child: kitId(
            'price-status',
            state.old
                ? Align(alignment: AlignmentDirectional.centerStart, child: OldPriceBadge(state: state, now: now))
                : Text(
                    [?words, if (state.limited) l.priceLimitedData].join(' · '),
                    style: KitType.rowSub.copyWith(color: t.faint),
                  ),
          ),
        ),
        kitId('price-info', InfoHint(l.pricesInfoBody, title: l.pricesInfoTitle, icon: KitIcons.info, size: 40)),
      ],
    );

    final colors = PriceChartColors(
      line: t.text.withValues(alpha: t.text.a * 0.8),
      grid: t.hair,
      cross: t.lineStrong,
      surface: t.bg,
      tipFill: t.raised,
      tipText: t.text,
    );
    final Widget? message;
    if (history.isLoading && !history.hasValue) {
      message = Text(l.priceChartLoading, style: KitType.rowSub.copyWith(color: t.faint));
    } else if (history.hasError || history.value == null) {
      message = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.priceChartNone, style: KitType.rowSub.copyWith(color: t.faint)),
          const SizedBox(height: 8),
          KitButton(
            label: l.priceTryAgain,
            kind: KitButtonKind.quiet,
            small: true,
            expand: false,
            semanticsId: 'price-chart-retry',
            onPressed: () => ref.invalidate(ratesHistoryProvider(currency.code)),
          ),
        ],
      );
    } else if (lowHigh == null) {
      message = Text(l.priceChartFew, style: KitType.rowSub.copyWith(color: t.faint));
    } else {
      message = null;
    }
    final chart = AnimatedSwitcher(
      duration: still ? Duration.zero : const Duration(milliseconds: 160),
      child: KeyedSubtree(
        key: ValueKey('${currency.code}/${_range.key}'),
        child: kitId(
          'price-chart',
          PriceChart(
            series: series,
            colors: colors,
            height: 210,
            message: message,
            semanticsLabel: lowHigh == null || price == null
                ? _range.words(l)
                : l.priceChartLabel(_range.words(l), money(lowHigh.low), money(lowHigh.high), money(price)),
            onRead: (i) => setState(() => _read = i),
          ),
        ),
      ),
    );

    // The start and end of the range under the chart.
    final span = lowHigh == null || series == null ? null : seriesSpan(series);
    final axisStyle = KitType.rowSub.copyWith(fontSize: 11, color: t.faint);
    final axis = SizedBox(
      height: 16,
      child: span == null
          ? null
          : ExcludeSemantics(
              child: Row(
                children: [
                  Text(_range.axisTime(l, span.start), style: axisStyle),
                  const Spacer(),
                  Text(_range.axisTime(l, span.end), style: axisStyle),
                ],
              ),
            ),
    );

    final summary = ref.watch(homeProvider).value?.summary;
    final balance = settings.hideBalances || summary == null || price == null || expired ? null : localDigits(l, fiatText(summary.total, price, currency));
    final volume = priceVolume(snapshot, currency, price);
    final figures = KitGroup(
      dividerInset: Kit.gutter,
      children: [
        if (balance != null) KitKvRow(label: l.priceBalanceValue, value: balance, mono: true),
        if (lowHigh != null) KitKvRow(label: l.priceHigh, value: money(lowHigh.high), mono: true),
        if (lowHigh != null) KitKvRow(label: l.priceLow, value: money(lowHigh.low), mono: true),
        if (volume != null) KitKvRow(label: l.priceVolume24h, value: localDigits(l, volume), mono: true),
        if (snapshot != null) KitKvRow(label: l.priceMarkets, value: localInt(l, snapshot.markets), mono: true),
      ],
    );

    final favourites = [for (final c in settings.fiatFavourites) ?catalog.of(c)];
    final favList = favourites.isEmpty
        ? KitGroup(
            children: [
              _PressRow(
                height: 52,
                onTap: _back,
                child: Row(
                  children: [
                    Expanded(child: Text(l.currencyFavAddRow, style: KitType.rowValue.copyWith(color: t.text))),
                    Icon(KitIcons.chevron, size: 18, color: t.faint),
                  ],
                ),
              ),
            ],
          )
        : KitGroup(
            dividerInset: Kit.dividerInsetList,
            children: [
              for (final c in favourites)
                _FavRow(
                  currency: c,
                  name: catalog.name(c.code, lang),
                  price: ref.watch(priceStateOfProvider(c.code)).usable ? ref.watch(priceStateOfProvider(c.code)).price : null,
                  chosen: c.code == currency.code,
                  onTap: () => setState(() {
                    _code = c.code;
                    _read = null;
                  }),
                ),
            ],
          );

    return ListView(
      padding: const EdgeInsets.only(bottom: Kit.gutter * 2),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: 4),
              kitId('price-change', SizedBox(height: 20, child: changeLine)),
              const SizedBox(height: 2),
              status,
            ],
          ),
        ),
        const SizedBox(height: 12),
        KitSegmented<PriceRange>(
          segments: [for (final r in PriceRange.values) KitSegment(value: r, label: r.segment(l), semanticsId: 'price-range-${r.key}')],
          value: _range,
          onChanged: (r) => setState(() {
            _range = r;
            _read = null;
          }),
        ),
        const SizedBox(height: 16),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: chart),
        const SizedBox(height: 4),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: axis),
        const SizedBox(height: 16),
        figures,
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(Kit.gutter + 4, 18, 8, 2),
          child: Row(
            children: [
              Expanded(
                child: Semantics(header: true, child: Text(l.currencyFavourites, style: KitType.groupLabel.copyWith(color: t.dim))),
              ),
              if (favourites.isNotEmpty)
                TextButton(
                  onPressed: _back,
                  style: TextButton.styleFrom(foregroundColor: t.text, minimumSize: const Size(Kit.hitMin, Kit.hitMin)),
                  child: Text(l.currencyFavEdit),
                ),
            ],
          ),
        ),
        favList,
      ],
    );
  }
}

/// The page's currency: its mark, code and a chevron, back to the picker.
class _CurrencyChip extends StatelessWidget {
  const _CurrencyChip({required this.currency, required this.onTap});

  final Currency currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return kitId(
      'price-currency',
      Semantics(
        button: true,
        label: '${l.currencyChange}, ${currency.code.toUpperCase()}',
        excludeSemantics: true,
        child: SizedBox(
          height: Kit.hitMin,
          child: Center(
            child: Material(
              color: t.fill,
              shape: StadiumBorder(side: BorderSide(color: t.line)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: SizedBox(
                  height: 36,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(8, 0, 10, 0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CurrencyMark(currency: currency, width: 20),
                        const SizedBox(width: 6),
                        Text(currency.code.toUpperCase(), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.text)),
                        const SizedBox(width: 4),
                        Icon(KitIcons.chevronDown, size: 14, color: t.dim),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A favourite on the price page: shows the page in that currency.
class _FavRow extends StatelessWidget {
  const _FavRow({required this.currency, required this.name, required this.price, required this.chosen, required this.onTap});

  final Currency currency;
  final String name;
  final double? price;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final code = currency.code.toUpperCase();
    final p = price;
    final priceText = p == null ? null : localDigits(l, MoneyFormat.unitPrice(currency, p));
    return kitId(
      'price-fav-${currency.code}',
      Semantics(
        button: true,
        selected: chosen,
        label: [name, code, ?priceText].join(', '),
        excludeSemantics: true,
        child: _PressRow(
          height: 52,
          color: chosen ? t.selected : null,
          onTap: onTap,
          child: Row(
            children: [
              CurrencyMark(currency: currency),
              const SizedBox(width: 12),
              // The name takes all the room the price leaves; a Spacer beside a Flexible would
              // halve it and cut short names at 360 dp.
              Expanded(
                child: Row(
                  children: [
                    Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: KitType.rowValue.copyWith(color: t.text))),
                    const SizedBox(width: 6),
                    Text(code, style: KitType.rowAmount.copyWith(fontSize: 12, color: t.dim, letterSpacing: 0)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (priceText != null) Text(priceText, style: KitType.rowAmount.copyWith(fontSize: 14, color: t.text, fontFeatures: const [FontFeature.tabularFigures()])),
              SizedBox(width: 26, child: chosen ? Align(alignment: AlignmentDirectional.centerEnd, child: Icon(KitIcons.check, size: 18, color: t.text)) : null),
            ],
          ),
        ),
      ),
    );
  }
}

/// A plain pressable row of [height] with the list's side padding.
class _PressRow extends StatelessWidget {
  const _PressRow({required this.height, required this.onTap, required this.child, this.color});

  final double height;
  final VoidCallback onTap;
  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) => Material(
    color: color ?? Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: Padding(padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 14, 8), child: child),
      ),
    ),
  );
}
