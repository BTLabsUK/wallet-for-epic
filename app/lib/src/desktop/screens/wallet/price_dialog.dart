// SPDX-License-Identifier: Apache-2.0
/// The desktop's EPIC price: a dialog, a look-up from anywhere (the status bar's price cell and
/// the overview's price line). The price of 1 EPIC in a currency, its change over a range, the
/// chart, four figures and the favourite currencies, which switch the dialog's currency only.
/// The phone's twin is the price page (`ui/price_screen.dart`).
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n.dart' show localDigits;
import '../../../price.dart';
import '../../../rates/money_format.dart';
import '../../../rates/price_state.dart';
import '../../../rates/rates_models.dart';
import '../../../rates/rates_providers.dart';
import '../../../settings.dart';
import '../../../trust_ids.dart' show TrustId;
import '../../../ui/currency_mark.dart';
import '../../../ui/kit/kit_icons.dart' show KitIcons;
import '../../../ui/price_chart.dart';
import '../../../ui/price_screen.dart' show priceChangeIcon, priceChangeLabel, priceChangeText, priceRangeChange, priceVolume;
import '../../../ui/price_words.dart';
import '../../desk_l10n.dart';
import '../../widgets/currency_select.dart';
import '../../widgets/kit.dart';

/// Opens the EPIC price dialog in the display currency.
Future<void> showPriceDialog(BuildContext context) => showEDialog<void>(context, builder: (_) => const PriceDialog());

class PriceDialog extends ConsumerStatefulWidget {
  const PriceDialog({super.key});

  @override
  ConsumerState<PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends ConsumerState<PriceDialog> {
  final _select = GlobalKey<ECurrencySelectState>();

  /// The dialog's own currency, from a favourite; the display currency while null.
  String? _code;
  PriceRange _range = PriceRange.d1;

  /// The point of the chart being read.
  int? _read;

  /// The select chose a currency: it becomes the display currency, and the dialog follows it.
  Future<void> _choose(String code) async {
    setState(() {
      _code = null;
      _read = null;
    });
    await ref.read(appSettingsProvider.notifier).setFiatCurrency(code);
  }

  void _edit() => _select.currentState?.open();

  final _chart = PriceChartStepper();

  /// ← and → read the chart from the moment the dialog opens, wherever the focus is in it (the
  /// dialog itself, a range, a favourite), unless a text field has it; the chart, focused, takes
  /// them first.
  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
    final by = switch (e.logicalKey) {
      LogicalKeyboardKey.arrowLeft => -1,
      LogicalKeyboardKey.arrowRight => 1,
      _ => 0,
    };
    if (by == 0) return KeyEventResult.ignored;
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused != null && (focused.widget is EditableText || focused.findAncestorWidgetOfExactType<EditableText>() != null)) {
      return KeyEventResult.ignored;
    }
    return _chart.step(by) ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final catalog = ref.watch(currencyCatalogProvider).value ?? CurrencyCatalog.empty;
    final display = ref.watch(displayCurrencyProvider);
    final currency = (_code == null ? null : catalog.of(_code!)) ?? display;
    final state = ref.watch(priceStateOfProvider(currency.code));
    final name = catalog.name(currency.code, lang);

    final Widget body;
    if (state.freshness == PriceFreshness.none) {
      body = TrustId('price-empty', child: EEmpty(icon: KitIcons.chart, title: l.priceNoneTitle, text: l.priceNoneText));
    } else if (state.freshness == PriceFreshness.noRate) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(alignment: AlignmentDirectional.centerEnd, child: _currencySelect(currency.code)),
          TrustId(
            'price-empty',
            child: EEmpty(
              icon: KitIcons.coins,
              title: l.priceNoRateTitle(name),
              text: l.priceNoRateText,
              actions: [EButton(label: l.currencyChoose, size: EBtnSize.sm, onPressed: _edit, semanticsId: 'price-choose')],
            ),
          ),
        ],
      );
    } else {
      body = _content(context, currency: currency, state: state, catalog: catalog, lang: lang);
    }

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _key,
      child: EDialog(
        title: l.priceTitle,
        icon: KitIcons.chart,
        size: DialogWidth.wide,
        keys: [
          if (state.usable || state.freshness == PriceFreshness.expired) EKeyHint(keys: '← →', does: l.deskPriceKeyRead), // l10n-ok: key glyphs
        ],
        body: body,
      ),
    );
  }

  Widget _currencySelect(String code) => SizedBox(
    width: 200.u,
    child: ECurrencySelect(key: _select, value: code, onChanged: _choose, semanticsId: 'price-currency'),
  );

  Widget _content(BuildContext context, {required Currency currency, required PriceState state, required CurrencyCatalog catalog, required String lang}) {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final still = MediaQuery.disableAnimationsOf(context);
    final snapshot = ref.watch(ratesSnapshotProvider).value;
    final now = ref.watch(clockProvider)();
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
    final dimStyle = ts.small.copyWith(color: c.dim);

    // The price, or the point being read, and the currency.
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: TrustId(
            'price-header',
            child: Semantics(
              liveRegion: read != null,
              child: Opacity(
                opacity: expired ? 0.5 : 1,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    shown == null ? '—' : money(shown),
                    maxLines: 1,
                    style: ts.h1.copyWith(fontSize: 34.u, height: 1.15, fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: Sp.x3),
        _currencySelect(currency.code),
      ],
    );

    // The change over the range, or the date of the point being read.
    final Widget changeLine;
    if (read != null && series != null) {
      changeLine = Text(_range.pointTime(l, seriesTime(series, read)), style: dimStyle);
    } else if (change != null) {
      final icon = priceChangeIcon(change);
      changeLine = Semantics(
        label: priceChangeLabel(l, change, _range),
        excludeSemantics: true,
        child: Row(
          children: [
            if (icon != null) ...[Icon(icon, size: Ctl.iconSm, color: c.dim), SizedBox(width: Sp.x1)],
            Text(priceChangeText(l, change), style: dimStyle),
            SizedBox(width: Sp.x1p5),
            Flexible(child: Text(_range.words(l), maxLines: 1, overflow: TextOverflow.ellipsis, style: ts.small.copyWith(color: c.faint))),
          ],
        ),
      );
    } else {
      changeLine = const SizedBox.shrink();
    }

    // The time of the price and the markets, or the old-price badge; the ⓘ; the ranges.
    final words = priceStateWords(l, state, now);
    final markets = snapshot == null || expired ? null : l.deskPriceMarkets(snapshot.markets);
    final status = Row(
      children: [
        Flexible(
          child: TrustId(
            'price-status',
            child: state.old
                ? OldPriceBadge(state: state, now: now)
                : Text(
                    [?words, if (state.limited) l.priceLimitedData, ?markets].join(' · '),
                    style: ts.caption,
                  ),
          ),
        ),
        SizedBox(width: Sp.x1),
        TrustId('price-info', child: EInfoHint(l.pricesInfoBody, title: l.pricesInfoTitle, icon: EIcons.info)),
        const Spacer(),
        ESegmented<PriceRange>(
          segments: [for (final r in PriceRange.values) ESegment(r, r.segment(l), semanticsId: 'price-range-${r.key}')],
          value: _range,
          onChanged: (r) => setState(() {
            _range = r;
            _read = null;
          }),
        ),
      ],
    );

    final colors = PriceChartColors(line: c.text.withValues(alpha: c.text.a * 0.8), grid: c.line, cross: c.lineStrong, surface: c.modal, tipFill: c.s4, tipText: c.text);
    final Widget? message;
    if (history.isLoading && !history.hasValue) {
      message = Text(l.priceChartLoading, style: ts.small.copyWith(color: c.faint));
    } else if (history.hasError || history.value == null) {
      message = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.priceChartNone, style: ts.small.copyWith(color: c.faint)),
          SizedBox(height: Sp.x2),
          EButton(label: l.priceTryAgain, kind: EBtnKind.ghost, size: EBtnSize.sm, semanticsId: 'price-chart-retry', onPressed: () => ref.invalidate(ratesHistoryProvider(currency.code))),
        ],
      );
    } else if (lowHigh == null) {
      message = Text(l.priceChartFew, style: ts.small.copyWith(color: c.faint));
    } else {
      message = null;
    }
    final span = lowHigh == null || series == null ? null : seriesSpan(series);
    final chart = AnimatedSwitcher(
      duration: still ? Duration.zero : const Duration(milliseconds: 160),
      child: KeyedSubtree(
        key: ValueKey('${currency.code}/${_range.key}'),
        child: TrustId(
          'price-chart',
          child: PriceChart(
            series: series,
            colors: colors,
            height: 220.u,
            desktop: true,
            message: message,
            tipOf: series == null ? null : (i) => _range.pointTime(l, seriesTime(series, i)),
            semanticsLabel: lowHigh == null || price == null
                ? _range.words(l)
                : l.priceChartLabel(_range.words(l), money(lowHigh.low), money(lowHigh.high), money(price)),
            onRead: (i) => setState(() => _read = i),
            stepper: _chart,
          ),
        ),
      ),
    );
    final axis = SizedBox(
      height: 18.u,
      child: span == null
          ? null
          : ExcludeSemantics(
              child: Row(
                children: [
                  Text(_range.axisTime(l, span.start), style: ts.caption),
                  const Spacer(),
                  Text(_range.axisTime(l, span.end), style: ts.caption),
                ],
              ),
            ),
    );

    // The figures: balance value, high, low and the day's volume.
    final balance = _balanceValue(currency, price, expired);
    final volume = priceVolume(snapshot, currency, price);
    final figures = <(String, String)>[
      if (balance != null) (l.priceBalanceValue, balance),
      if (lowHigh != null) (l.priceHigh, money(lowHigh.high)),
      if (lowHigh != null) (l.priceLow, money(lowHigh.low)),
      if (volume != null) (l.priceVolume24h, localDigits(l, volume)),
    ];
    final stats = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, value) in figures)
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts.caption),
                  SizedBox(height: 2.u),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(value, maxLines: 1, style: ts.mono(size: Fs.md)),
                  ),
                ],
              ),
            ),
          ),
        // Fewer than four keep the width of four.
        for (var i = figures.length; i < 4; i++) const Expanded(child: SizedBox.shrink()),
      ],
    );

    // The favourites: a click shows the dialog in that currency; the display one stays.
    final settings = ref.watch(appSettingsProvider).value ?? const AppSettings();
    final favourites = [for (final code in settings.fiatFavourites) ?catalog.of(code)];
    final favHead = Row(
      children: [
        Expanded(child: Semantics(header: true, child: Text(l.currencyFavourites, style: ts.label.copyWith(fontSize: Fs.sm)))),
        if (favourites.isNotEmpty) EButton(label: l.currencyFavEdit, kind: EBtnKind.ghost, size: EBtnSize.sm, onPressed: _edit, semanticsId: 'price-fav-edit'),
      ],
    );
    final Widget favGrid;
    if (favourites.isEmpty) {
      favGrid = Align(
        alignment: AlignmentDirectional.centerStart,
        child: EButton(label: l.currencyFavAddRow, kind: EBtnKind.ghost, size: EBtnSize.sm, onPressed: _edit, semanticsId: 'price-fav-add'),
      );
    } else {
      favGrid = LayoutBuilder(
        builder: (context, box) {
          final cell = (box.maxWidth - Sp.x2) / 2;
          return Wrap(
            spacing: Sp.x2,
            children: [
              for (final f in favourites)
                SizedBox(
                  width: cell,
                  child: _FavRow(
                    currency: f,
                    name: catalog.name(f.code, lang),
                    price: expired ? null : _usablePrice(f.code),
                    chosen: f.code == currency.code,
                    onTap: () => setState(() {
                      _code = f.code;
                      _read = null;
                    }),
                  ),
                ),
            ],
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        header,
        SizedBox(height: Sp.x1),
        TrustId('price-change', child: SizedBox(height: 20.u, child: changeLine)),
        SizedBox(height: Sp.x2),
        status,
        SizedBox(height: Sp.x4),
        chart,
        SizedBox(height: Sp.x1),
        axis,
        SizedBox(height: Sp.x4),
        if (figures.isNotEmpty) ...[stats, SizedBox(height: Sp.x5)],
        favHead,
        SizedBox(height: Sp.x1),
        favGrid,
      ],
    );
  }

  /// The price of [code] when it may be shown, for a favourite row.
  double? _usablePrice(String code) {
    final s = ref.watch(priceStateOfProvider(code));
    return s.usable ? s.price : null;
  }

  /// The wallet's balance in [currency] at [price], as the overview shows it; null while hidden,
  /// unknown or without a usable price.
  String? _balanceValue(Currency currency, double? price, bool expired) {
    final hidden = ref.watch(deskProvider.select((s) => s.settings.hideAmounts));
    final b = ref.watch(deskProvider.select((s) => s.balance));
    if (hidden || b == null || price == null || expired) return null;
    final txs = ref.watch(deskProvider.select((s) => s.txs)) ?? const <Tx>[];
    final own = ownChangeOffChain(txs).clamp(0, b.awaitingFinalization);
    return localDigits(context.l10n, fiatText(BigInt.from(b.figure(own)), price, currency));
  }
}

/// A favourite in the dialog: mark, name and the price of 1 EPIC; the one on show is raised.
class _FavRow extends StatefulWidget {
  const _FavRow({required this.currency, required this.name, required this.price, required this.chosen, required this.onTap});

  final Currency currency;
  final String name;
  final double? price;
  final bool chosen;
  final VoidCallback onTap;

  @override
  State<_FavRow> createState() => _FavRowState();
}

class _FavRowState extends State<_FavRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    final l = context.l10n;
    final price = widget.price;
    return TrustId(
      'price-fav-${widget.currency.code}',
      child: Semantics(
        button: true,
        selected: widget.chosen,
        label: widget.name,
        value: price == null ? null : localDigits(l, MoneyFormat.unitPrice(widget.currency, price)),
        excludeSemantics: true,
        onTap: widget.onTap,
        child: EPressable(
          onTap: widget.onTap,
          onHover: (v) => setState(() => _hover = v),
          builder: (context, focused) => FocusRing(
            focused: focused,
            child: AnimatedContainer(
              duration: Dur.fast,
              height: 36.u,
              padding: EdgeInsets.symmetric(horizontal: Sp.x2),
              decoration: BoxDecoration(
                color: widget.chosen ? c.s3 : (_hover ? c.hover : Colors.transparent),
                borderRadius: BorderRadius.circular(Rad.sm),
              ),
              child: Row(
                children: [
                  CurrencyMark(currency: widget.currency, width: 20.u),
                  SizedBox(width: Sp.x2),
                  Expanded(child: Text(widget.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts.body)),
                  SizedBox(width: Sp.x2),
                  Text(
                    price == null ? '—' : localDigits(l, MoneyFormat.unitPrice(widget.currency, price)),
                    style: ts.mono(size: Fs.sm, color: c.dim),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
