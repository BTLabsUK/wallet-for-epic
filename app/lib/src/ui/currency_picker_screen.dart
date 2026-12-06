// SPDX-License-Identifier: Apache-2.0
/// The phone's currency picker: the EPIC price at the top, favourites, the popular currencies,
/// then all currencies, cryptocurrencies and metals, each with the price of 1 EPIC. A search
/// gives one flat list. Choosing a row sets the display currency and goes back.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../desktop/theme/tokens.dart' show Motion;
import '../desktop/widgets/motion.dart';
import '../l10n.dart';
import '../price.dart';
import '../rates/money_format.dart';
import '../rates/price_state.dart';
import '../rates/rates_models.dart';
import '../rates/rates_providers.dart';
import '../settings.dart';
import 'common.dart';
import 'currency_mark.dart';
import 'kit/kit_empty_state.dart';
import 'kit/kit_group.dart' show KitGroup;
import 'kit/kit_headers.dart';
import 'kit/kit_icons.dart';
import 'kit/kit_search_field.dart';
import 'kit/kit_support.dart';
import 'kit/kit_tokens.dart';
import 'kit/kit_star.dart';
import 'price_chart.dart';
import 'price_screen.dart';
import 'phone_frame.dart' show phoneFrameBreakpoint;
import 'price_words.dart';
import 'theme/tokens.dart';

/// The width from a row's right edge to the right edge of its price: the tick slot, the star,
/// the row's end padding and the group's border.
const double _priceEnd = Kit.gutter + 1 + 4 + _tickSlot + Kit.hitTarget;
const double _tickSlot = 22;
const double _rowHeight = 56;

/// The lists of the picker, in their order on the page.
({List<Currency> popular, List<Currency> fiat, List<Currency> crypto, List<Currency> metal}) currencySections(CurrencyCatalog catalog, String lang) {
  String key(Currency c) => foldSearchText(catalog.name(c.code, lang));
  int rank(Currency c) => c.popular ?? 1 << 20;
  final popular = [for (final c in catalog.list) if (c.popular != null) c]..sort((a, b) => rank(a).compareTo(rank(b)));
  final fiat = [for (final c in catalog.list) if (c.kind == CurrencyKind.fiat) c]..sort((a, b) => key(a).compareTo(key(b)));
  final crypto = [for (final c in catalog.list) if (c.kind == CurrencyKind.crypto) c]
    ..sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : key(a).compareTo(key(b));
    });
  final metal = [for (final c in catalog.list) if (c.kind == CurrencyKind.metal) c]..sort((a, b) => key(a).compareTo(key(b)));
  return (popular: popular.take(8).toList(), fiat: fiat, crypto: crypto, metal: metal);
}

/// The currency picker page. [backLabel] names the page it was opened from.
class CurrencyPickerScreen extends ConsumerStatefulWidget {
  const CurrencyPickerScreen({super.key, required this.backLabel});

  final String backLabel;

  @override
  ConsumerState<CurrencyPickerScreen> createState() => _CurrencyPickerScreenState();
}

class _CurrencyPickerScreenState extends ConsumerState<CurrencyPickerScreen> {
  final _query = TextEditingController();
  final _scroll = ScrollController();
  final _center = GlobalKey();

  /// The favourites on show, in the order added, with the ones still closing.
  List<String>? _shown;
  final Set<String> _opening = {};
  final Set<String> _closing = {};
  final List<Timer> _timers = [];

  /// The list is at its top: a favourite opening or closing above keeps the top in view.
  bool _atTop = true;

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _still => MediaQuery.disableAnimationsOf(context);

  Future<void> _toggle(String code, List<String> favourites) async {
    final shown = _shown ??= [...favourites];
    final on = favourites.contains(code);
    final next = on ? [for (final c in favourites) if (c != code) c] : [...favourites, code];
    setState(() {
      if (on) {
        if (_still) {
          shown.remove(code);
        } else {
          _closing.add(code);
          _timers.add(
            Timer(Motion.expand, () {
              if (!mounted) return;
              setState(() {
                _closing.remove(code);
                if (!ref.read(appSettingsProvider).value!.fiatFavourites.contains(code)) shown.remove(code);
              });
            }),
          );
        }
      } else {
        _closing.remove(code);
        if (!shown.contains(code)) {
          shown.add(code);
          if (!_still) {
            // Built closed, opened on the next frame, so it grows into place.
            _opening.add(code);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _opening.remove(code));
            });
          }
        }
      }
    });
    await ref.read(appSettingsProvider.notifier).setFiatFavourites(next);
  }

  Future<void> _choose(String code) async {
    await ref.read(appSettingsProvider.notifier).setFiatCurrency(code);
    if (mounted) await Navigator.of(context).maybePop();
  }

  bool _onScroll(ScrollNotification n) {
    if (n is ScrollUpdateNotification || n is ScrollEndNotification) {
      _atTop = n.metrics.pixels <= n.metrics.minScrollExtent + 0.5;
    }
    return false;
  }

  /// Rows open above the centre of the list grow upwards; at the top of the list it follows
  /// them, so the top stays in view. Also brings the list to its top when it first opens.
  bool _onMetrics(ScrollMetricsNotification n) {
    if (_atTop && _scroll.hasClients && (n.metrics.pixels - n.metrics.minScrollExtent).abs() > 0.5) {
      // The top as it is when the jump runs: the rows above the centre may have grown since.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients && _atTop) _scroll.jumpTo(_scroll.position.minScrollExtent);
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final lang = Localizations.localeOf(context).languageCode;
    final catalog = ref.watch(currencyCatalogProvider).value ?? CurrencyCatalog.empty;
    final settings = ref.watch(appSettingsProvider).value;
    final snapshot = ref.watch(ratesSnapshotProvider).value;
    final state = ref.watch(priceStateProvider);
    final now = ref.watch(clockProvider)();
    final chosen = ref.watch(displayCurrencyProvider).code;
    final favourites = [for (final c in settings?.fiatFavourites ?? const <String>[]) if (catalog.has(c)) c];
    final shown = _shown ??= settings == null ? null : [...favourites];
    // Prices are listed while the held rates are good to show; otherwise names only.
    final priced = snapshot != null && state.freshness != PriceFreshness.expired && state.freshness != PriceFreshness.none;
    final query = _query.text.trim();
    final searching = query.isNotEmpty;
    final hits = searching ? catalog.search(query, lang) : null;

    _CurrencyRow row(Currency c, {required String id, bool first = false, bool last = false}) {
      final price = priced ? offeredPrice(snapshot, c.code) : null;
      return _CurrencyRow(
        currency: c,
        name: catalog.name(c.code, lang),
        price: priced ? (price == null ? null : localDigits(l, MoneyFormat.number(c, price))) : '',
        chosen: c.code == chosen,
        favourite: favourites.contains(c.code),
        first: first,
        last: last,
        rowId: id,
        onChoose: () => _choose(c.code),
        onStar: () => _toggle(c.code, favourites),
      );
    }

    List<Widget> section(String title, List<Currency> list, {Key? key}) => [
      SliverMainAxisGroup(
        key: key,
        slivers: [
          SliverToBoxAdapter(child: _SectionHead(title)),
          _sliverGroup(t, list.length, (i) => row(list[i], id: 'currency-row-${list[i].code}', first: i == 0, last: i == list.length - 1)),
        ],
      ),
    ];

    final slivers = <Widget>[];
    if (hits != null) {
      slivers.add(
        hits.isEmpty
            // KitEmptyState scrolls by itself: it takes the room left, never its intrinsic height.
            ? SliverFillRemaining(
                key: _center,
                child: kitId(
                  'currency-empty',
                  KitEmptyState(icon: KitIcons.search, title: l.currencyNoneFound, message: l.currencyNoneFoundHint),
                ),
              )
            : SliverPadding(
                key: _center,
                padding: const EdgeInsets.only(top: 8),
                sliver: _sliverGroup(t, hits.length, (i) => row(hits[i], id: 'currency-row-${hits[i].code}', first: i == 0, last: i == hits.length - 1)),
              ),
      );
    } else {
      final sections = currencySections(catalog, lang);
      final open = [for (final c in shown ?? const <String>[]) if (!_closing.contains(c) && !_opening.contains(c)) c];
      slivers
        ..add(const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.only(top: 8), child: _PriceRow())))
        ..add(
          SliverToBoxAdapter(
            child: ExpandFade(
              open: open.isNotEmpty,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SectionHead(l.currencyFavourites),
                  _Group(
                    children: [
                      for (final (i, code) in (shown ?? const <String>[]).indexed)
                        if (catalog.of(code) case final c?)
                          ExpandFade(
                            key: ValueKey(code),
                            open: open.contains(code),
                            child: _Hairline(show: i > 0, child: row(c, id: 'currency-fav-row-$code')),
                          ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        )
        ..add(SliverToBoxAdapter(key: _center, child: const SizedBox.shrink()));
      if (sections.popular.isNotEmpty) slivers.addAll(section(l.currencyPopular, sections.popular));
      if (sections.fiat.isNotEmpty) slivers.addAll(section(l.currencyAll, sections.fiat));
      if (sections.crypto.isNotEmpty) slivers.addAll(section(l.currencyCrypto, sections.crypto));
      if (sections.metal.isNotEmpty) slivers.addAll(section(l.currencyMetals, sections.metal));
    }
    slivers.add(const SliverToBoxAdapter(child: SizedBox(height: Kit.gutter * 2)));

    return SlotScaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: phoneFrameBreakpoint),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KitPageHeader(
                  backLabel: widget.backLabel,
                  onBack: () => Navigator.of(context).maybePop(),
                  title: l.settingsCurrency,
                  bottomGap: 12,
                ),
                KitSearchField(
                  controller: _query,
                  hint: l.currencySearchHint,
                  semanticsId: 'currency-search',
                  onChanged: (_) => setState(() {
                    _atTop = true;
                  }),
                  onClear: searching
                      ? () => setState(() {
                          _query.clear();
                          _atTop = true;
                        })
                      : null,
                ),
                // A search that finds nothing lists no prices: no caption over its empty state.
                _CaptionRow(state: state, now: now, priced: priced && hits?.isEmpty != true),
                Expanded(
                  child: NotificationListener<ScrollMetricsNotification>(
                    onNotification: _onMetrics,
                    child: NotificationListener<ScrollNotification>(
                      onNotification: _onScroll,
                      child: CustomScrollView(
                        key: ValueKey(searching),
                        controller: _scroll,
                        center: _center,
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        slivers: slivers,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A long list as one group, built lazily: the group's fill, radius and hairline border around a
/// sliver list, a hairline between rows.
Widget _sliverGroup(WalletTokens t, int count, Widget Function(int i) row) => SliverPadding(
  padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
  sliver: DecoratedSliver(
    decoration: BoxDecoration(
      color: t.group,
      borderRadius: BorderRadius.circular(Kit.rGroup),
      border: Border.all(color: t.hair),
    ),
    sliver: SliverPadding(
      padding: const EdgeInsets.all(1),
      sliver: SliverList.builder(
        itemCount: count,
        itemBuilder: (context, i) => _Hairline(show: i > 0, child: row(i)),
      ),
    ),
  ),
);

/// The group of the favourites: [KitGroup]'s look, with the hairlines inside the rows so a row
/// closing takes its line with it.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
      child: DecoratedBox(
        decoration: BoxDecoration(color: t.group, borderRadius: BorderRadius.circular(Kit.rGroup), border: Border.all(color: t.hair)),
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Kit.rGroup - 1),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ),
      ),
    );
  }
}

/// A hairline over the top edge of [child], inset as the kit's list rows are.
class _Hairline extends StatelessWidget {
  const _Hairline({required this.show, required this.child});

  final bool show;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!show) return child;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        PositionedDirectional(
          top: 0,
          start: Kit.dividerInsetList,
          end: 0,
          height: 1,
          child: IgnorePointer(child: ColoredBox(color: context.tokens.hair)),
        ),
      ],
    );
  }
}

/// A section's head: the kit's group label, 18 above and 6 below.
class _SectionHead extends StatelessWidget {
  const _SectionHead(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Kit.gutter, 18, Kit.gutter, 6),
    child: Semantics(
      header: true,
      child: Text(text, style: KitType.groupLabel.copyWith(color: context.tokens.dim)),
    ),
  );
}

/// The line between the search and the list: the old-price mark on the left, "1 EPIC" over the
/// price column on the right. Not shown while no prices are listed.
class _CaptionRow extends StatelessWidget {
  const _CaptionRow({required this.state, required this.now, required this.priced});

  final PriceState state;
  final DateTime now;
  final bool priced;

  @override
  Widget build(BuildContext context) {
    if (!priced) return const SizedBox(height: 8);
    final t = context.tokens;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 28),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(Kit.gutter, 6, _priceEnd, 0),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: OldPriceBadge(state: state, now: now, semanticsId: 'currency-caption-badge'),
              ),
            ),
            const SizedBox(width: 8),
            Text(context.l10n.currencyPerEpic, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: t.faint)),
          ],
        ),
      ),
    );
  }
}

/// One currency: its mark, name, code and sign, the price of 1 EPIC, the favourite star and the
/// tick of the chosen one. The whole row but the star chooses it. [price] is null when the
/// currency has no rate (the row cannot be chosen), empty when no prices are listed.
class _CurrencyRow extends StatelessWidget {
  const _CurrencyRow({
    required this.currency,
    required this.name,
    required this.price,
    required this.chosen,
    required this.favourite,
    required this.rowId,
    required this.onChoose,
    required this.onStar,
    this.first = false,
    this.last = false,
  });

  final Currency currency;
  final String name;
  final String? price;
  final bool chosen;
  final bool favourite;
  final String rowId;
  final VoidCallback onChoose;
  final VoidCallback onStar;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final code = currency.code.toUpperCase();
    final enabled = price != null;
    final codeLine = currency.mark == code ? code : '$code · ${currency.mark}';
    final label = switch (price) {
      null => '$name, $code, ${l.currencyNoRateNow}',
      '' => '$name, $code',
      final p => l.currencyRowLabel(name, code, MoneyFormat.withMark(currency, p)),
    };
    final main = Row(
      children: [
        CurrencyMark(currency: currency),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: (chosen ? KitType.rowTitle : KitType.rowValue).copyWith(color: t.text),
              ),
              const SizedBox(height: 1),
              Text(codeLine, maxLines: 1, overflow: TextOverflow.ellipsis, style: KitType.rowAmount.copyWith(fontSize: 12, color: t.dim, letterSpacing: 0)),
            ],
          ),
        ),
        if (price != '') ...[
          const SizedBox(width: 8),
          if (price case final p?)
            Text(
              p,
              maxLines: 1,
              style: KitType.rowAmount.copyWith(fontSize: 13, color: t.dim, fontFeatures: const [FontFeature.tabularFigures()]),
            )
          else
            Text(l.currencyNoRateNow, maxLines: 1, style: TextStyle(fontSize: 12, color: t.faint)),
        ],
      ],
    );
    final radius = BorderRadius.vertical(
      top: first ? const Radius.circular(Kit.rGroup - 1) : Radius.zero,
      bottom: last ? const Radius.circular(Kit.rGroup - 1) : Radius.zero,
    );
    return ClipRRect(
      borderRadius: radius,
      child: Material(
        color: chosen ? t.selected : Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _rowHeight),
          child: Row(
            children: [
              Expanded(
                child: kitId(
                  rowId,
                  Semantics(
                    button: true,
                    selected: chosen,
                    enabled: enabled,
                    label: label,
                    excludeSemantics: true,
                    onTap: enabled ? onChoose : null,
                    child: InkWell(
                      onTap: enabled ? onChoose : null,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 0, 8),
                        child: Opacity(opacity: enabled ? 1 : 0.5, child: main),
                      ),
                    ),
                  ),
                ),
              ),
              KitIconButton(
                icon: KitIcons.star,
                glyph: KitStar(filled: favourite, color: favourite ? t.text : t.faint),
                label: favourite ? l.currencyFavRemove(name) : l.currencyFavAdd(name),
                onPressed: onStar,
                bare: true,
                semanticsId: 'currency-star-${currency.code}',
              ),
              SizedBox(
                width: _tickSlot,
                child: chosen ? Icon(KitIcons.check, size: 18, color: t.text) : null,
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}

/// The picker's top row: the price of 1 EPIC in the display currency, its change over 24 hours
/// and a sparkline of the day. Opens the EPIC price page.
class _PriceRow extends ConsumerWidget {
  const _PriceRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final currency = ref.watch(displayCurrencyProvider);
    final state = ref.watch(priceStateProvider);
    final snapshot = ref.watch(ratesSnapshotProvider).value;
    final usable = state.usable;
    final price = state.price;
    final change = usable ? snapshot?.change24h : null;
    final series = usable ? ref.watch(ratesHistoryProvider(currency.code)).value?.series[PriceRange.d1.key] : null;
    final title = usable && price != null ? '1 EPIC = ${localDigits(l, MoneyFormat.unitPrice(currency, price))}' : l.priceTitle;
    final sub = !usable
        ? l.priceNoneNow
        : change == null
        ? null
        : '${percentText(l, change.abs(), decimals: 1)} · ${l.priceRange24h}';
    final arrow = change == null || change == 0 ? null : (change > 0 ? KitIcons.rise : KitIcons.fall);
    return _Group(
      children: [
        kitId(
          'currency-price',
          Semantics(
            button: true,
            label: [title, ?sub, l.priceOpen].join(', '),
            excludeSemantics: true,
            child: InkWell(
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PriceScreen(backLabel: l.settingsCurrency))),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 10, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: KitType.rowTitle.copyWith(color: t.text)),
                            if (sub != null) ...[
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  if (arrow != null) ...[Icon(arrow, size: 14, color: t.dim), const SizedBox(width: 4)],
                                  Flexible(child: Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: KitType.rowSub.copyWith(color: t.dim))),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (series != null && seriesLowHigh(series) != null) ...[
                        const SizedBox(width: 12),
                        PriceSparkline(series: series, color: t.text.withValues(alpha: t.text.a * 0.8)),
                      ],
                      const SizedBox(width: 8),
                      Icon(KitIcons.chevron, size: 18, color: t.faint),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
