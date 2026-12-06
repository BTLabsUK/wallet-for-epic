// SPDX-License-Identifier: Apache-2.0
/// The desktop's currency field ([ECurrencySelect]): closed it looks like an [ESelect]; open it
/// is a popover with a search, the favourites, the popular currencies, then all currencies,
/// cryptocurrencies and metals, each with the price of 1 EPIC and a star. The phone's twin is
/// the picker page (`ui/currency_picker_screen.dart`).
///
/// The popover is a route over a clear barrier, as the help popover: the barrier takes the
/// outside click, Esc closes it, and the focus goes back to the field when it closes.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart' show localDigits;
import '../../price.dart';
import '../../rates/money_format.dart';
import '../../rates/price_state.dart';
import '../../rates/rates_models.dart';
import '../../rates/rates_providers.dart';
import '../../settings.dart';
import '../../trust_ids.dart' show TrustId;
import '../../ui/currency_mark.dart';
import '../../ui/currency_picker_screen.dart' show currencySections;
import '../../ui/kit/kit_star.dart';
import '../../ui/price_words.dart';
import '../desk_l10n.dart';
import '../theme/icons.dart';
import '../theme/tokens.dart';
import 'buttons.dart';
import 'dialogs.dart' show EKeyHint;
import 'fields.dart' show ESearch;
import 'keyboard.dart' show deskOpenMenus;
import 'motion.dart' show ExpandFade;
import 'surfaces.dart' show EEmpty;
import 'tip.dart';

/// The popover's width, its tallest, and the room under the field below which it opens above.
double get _popWidth => 420.u;
double get _popMaxHeight => 520.u;
double get _popMinBelow => 320.u;
double get _rowHeight => 40.u;
double get _headHeight => 28.u;

/// The currency field. It shows and sets the display currency (`app.fiat`) unless [value] and
/// [onChanged] are given, as the price dialog does for its own currency. Disabled, it dims and
/// its tooltip gives [disabledReason].
class ECurrencySelect extends ConsumerStatefulWidget {
  const ECurrencySelect({
    super.key,
    this.size = EBtnSize.sm,
    this.enabled = true,
    this.disabledReason,
    this.value,
    this.onChanged,
    this.semanticsId,
  });

  final EBtnSize size;
  final bool enabled;
  final String? disabledReason;

  /// The code on show; null shows the display currency.
  final String? value;

  /// Called with the chosen code; null sets the display currency.
  final ValueChanged<String>? onChanged;

  final String? semanticsId;

  @override
  ConsumerState<ECurrencySelect> createState() => ECurrencySelectState();
}

/// The field's state; [open] opens the popover from outside (the price dialog's "Edit").
class ECurrencySelectState extends ConsumerState<ECurrencySelect> {
  final _focus = FocusNode(debugLabel: 'currency-select');
  bool _open = false;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  /// Opens the popover under (or over) the field. Returns when it closes.
  Future<void> open() async {
    if (_open || !widget.enabled || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    final navigator = Navigator.of(context, rootNavigator: true);
    final overlay = navigator.context.findRenderObject() as RenderBox?;
    if (box == null || overlay == null || !box.hasSize) return;
    final anchor = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
    _focus.requestFocus();
    setState(() => _open = true);
    deskOpenMenus.value++;
    final chosen = widget.value ?? ref.read(displayCurrencyProvider).code;
    final code = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.l10n.commonClose,
      barrierColor: Colors.transparent,
      transitionDuration: Dur.fast,
      pageBuilder: (context, _, _) => CustomSingleChildLayout(
        delegate: CurrencyPopoverLayout(anchor: anchor, margin: Sp.x2, gap: Sp.x1),
        child: CurrencyPopover(chosen: chosen),
      ),
      transitionBuilder: (context, anim, _, child) =>
          MediaQuery.disableAnimationsOf(context) ? child : FadeTransition(opacity: anim, child: child),
    );
    deskOpenMenus.value = math.max(0, deskOpenMenus.value - 1);
    if (!mounted) return;
    setState(() => _open = false);
    if (code == null || code == chosen) return;
    final onChanged = widget.onChanged;
    if (onChanged != null) {
      onChanged(code);
    } else {
      await ref.read(appSettingsProvider.notifier).setFiatCurrency(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    final lang = Localizations.localeOf(context).languageCode;
    final catalog = ref.watch(currencyCatalogProvider).value ?? CurrencyCatalog.empty;
    final display = ref.watch(displayCurrencyProvider);
    final code = widget.value ?? display.code;
    final currency = catalog.of(code) ?? (code == display.code ? display : null);
    final name = catalog.has(code) ? catalog.name(code, lang) : code.toUpperCase();
    final enabled = widget.enabled;
    final field = Container(
      height: widget.size == EBtnSize.sm ? Ctl.sm : Ctl.md,
      padding: EdgeInsets.only(left: Sp.x3, right: Sp.x2),
      decoration: BoxDecoration(
        color: c.s2,
        borderRadius: BorderRadius.circular(Rad.sm),
        border: Border.all(color: _open ? c.accent : c.lineField),
      ),
      child: Row(
        children: [
          if (currency != null) ...[CurrencyMark(currency: currency, width: 20.u), SizedBox(width: Sp.x2)],
          Expanded(child: _CutText(name, style: ts.body)),
          SizedBox(width: Sp.x1),
          Icon(EIcons.chevronDown, size: Ctl.icon, color: c.dim),
        ],
      ),
    );
    final control = TrustId(
      widget.semanticsId,
      child: Semantics(
        button: true,
        enabled: enabled,
        expanded: _open,
        label: context.l10n.settingsCurrency,
        value: name,
        excludeSemantics: true,
        onTap: enabled ? open : null,
        child: EInkWell(
          focusNode: _focus,
          canRequestFocus: enabled,
          onTap: enabled ? open : null,
          borderRadius: BorderRadius.circular(Rad.sm),
          child: Opacity(opacity: enabled ? 1 : 0.5, child: field),
        ),
      ),
    );
    if (enabled) return control;
    return ETip(widget.disabledReason, child: control);
  }
}

/// A one-line text cut with an ellipsis; a cut text gets a tooltip with the whole of it.
class _CutText extends StatelessWidget {
  const _CutText(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        maxLines: 1,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: box.maxWidth);
      final cut = painter.didExceedMaxLines;
      painter.dispose();
      final label = Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
      return cut ? ETip(text, child: label) : label;
    },
  );
}

/// Where the popover goes: its right edge on the field's, under the field; over it when less
/// than 320 u is under it and more is over it. Never outside the window less [margin], never
/// wider than 420 u or taller than 520 u or the room on its side.
class CurrencyPopoverLayout extends SingleChildLayoutDelegate {
  const CurrencyPopoverLayout({required this.anchor, required this.margin, required this.gap});

  final Rect anchor;
  final double margin, gap;

  ({bool above, double room}) _side(Size size) {
    final below = size.height - anchor.bottom - gap - margin;
    final above = anchor.top - gap - margin;
    final up = below < _popMinBelow && above > below;
    return (above: up, room: up ? above : below);
  }

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final side = _side(constraints.biggest);
    return BoxConstraints(
      maxWidth: math.max(0, math.min(_popWidth, constraints.maxWidth - 2 * margin)),
      minWidth: math.max(0, math.min(_popWidth, constraints.maxWidth - 2 * margin)),
      maxHeight: math.max(0, math.min(_popMaxHeight, side.room)),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final x = (anchor.right - childSize.width).clamp(margin, math.max(margin, size.width - margin - childSize.width));
    final y = _side(size).above ? anchor.top - gap - childSize.height : anchor.bottom + gap;
    return Offset(x.roundToDouble(), y.clamp(margin, math.max(margin, size.height - margin - childSize.height)).roundToDouble());
  }

  @override
  bool shouldRelayout(CurrencyPopoverLayout old) => anchor != old.anchor || margin != old.margin || gap != old.gap;
}

/// One line of the popover's list: a section head or a currency.
sealed class _Entry {
  const _Entry();
}

class _Head extends _Entry {
  const _Head(this.text);
  final String text;
}

class _Item extends _Entry {
  const _Item(this.currency, {required this.id, this.favourite = false});
  final Currency currency;
  final String id;

  /// A row of the Favourites section (it opens and closes with its star).
  final bool favourite;
}

/// The open popover: the search, the caption row, the list and the key strip. Pops with the
/// chosen code; [chosen] is the code ticked.
class CurrencyPopover extends ConsumerStatefulWidget {
  const CurrencyPopover({super.key, required this.chosen});

  final String chosen;

  @override
  ConsumerState<CurrencyPopover> createState() => _CurrencyPopoverState();
}

class _CurrencyPopoverState extends ConsumerState<CurrencyPopover> {
  final _query = TextEditingController();
  final _search = FocusNode(debugLabel: 'currency-search');
  final _scroll = ScrollController();
  final Map<String, FocusNode> _stars = {};

  /// The highlighted entry (an [_Item]); null until the list is first built.
  int? _hi;
  bool _done = false;

  /// The favourites on show, in the order added, with the ones still opening or closing.
  List<String>? _shown;
  final Set<String> _opening = {};
  final Set<String> _closing = {};
  final List<Timer> _timers = [];

  List<_Entry> _entries = const [];

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    for (final n in _stars.values) {
      n.dispose();
    }
    _query.dispose();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _still => MediaQuery.disableAnimationsOf(context);

  FocusNode _star(String id) => _stars.putIfAbsent(id, () => FocusNode(debugLabel: 'star-$id'));

  void _choose(Currency c, bool enabled) {
    if (_done || !enabled) return;
    _done = true;
    Navigator.of(context).pop(c.code);
  }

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
                if (!(ref.read(appSettingsProvider).value?.fiatFavourites.contains(code) ?? false)) shown.remove(code);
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

  double _offsetOf(int index) {
    var y = 0.0;
    for (var i = 0; i < index && i < _entries.length; i++) {
      y += _entries[i] is _Head ? _headHeight : _rowHeight;
    }
    return y;
  }

  /// Moves the highlight [by] rows, skipping the heads, and keeps it in view.
  void _move(int by) {
    final items = [for (final (i, e) in _entries.indexed) if (e is _Item) i];
    if (items.isEmpty) return;
    final at = _hi == null ? -1 : items.indexOf(_hi!);
    final next = items[(at + by).clamp(0, items.length - 1)];
    setState(() => _hi = next);
    _reveal(next);
  }

  void _reveal(int index) {
    if (!_scroll.hasClients) return;
    final top = _offsetOf(index);
    final bottom = top + _rowHeight;
    final p = _scroll.position;
    // The head over the first row of a section comes into view with it.
    final from = index > 0 && _entries[index - 1] is _Head ? top - _headHeight : top;
    if (from < p.pixels) {
      _scroll.jumpTo(from.clamp(p.minScrollExtent, p.maxScrollExtent));
    } else if (bottom > p.pixels + p.viewportDimension) {
      _scroll.jumpTo((bottom - p.viewportDimension).clamp(p.minScrollExtent, p.maxScrollExtent));
    }
  }

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
    final key = e.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _move(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _move(-1);
      return KeyEventResult.handled;
    }
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance;
    if ((key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) && _search.hasFocus) {
      _chooseHighlighted();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.tab && !keys.isShiftPressed && _search.hasFocus) {
      // Tab from the search goes to the highlighted row's star.
      final hi = _hi;
      final entry = hi == null || hi >= _entries.length ? null : _entries[hi];
      final node = entry is _Item ? _stars[entry.id] : null;
      if (node != null && node.context != null) {
        node.requestFocus();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    // Typing always goes to the search.
    final ch = e.character;
    if (!_search.hasFocus && ch != null && ch.isNotEmpty && ch.codeUnitAt(0) >= 0x20 && ch.codeUnitAt(0) != 0x7f && !keys.isControlPressed && !keys.isMetaPressed && !keys.isAltPressed) {
      final text = _query.text + ch;
      _query.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
      _search.requestFocus();
      _searched();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _chooseHighlighted() {
    final hi = _hi;
    if (hi == null || hi >= _entries.length) return;
    final entry = _entries[hi];
    if (entry is _Item) _choose(entry.currency, _enabled(entry.currency));
  }

  bool Function(Currency) _enabled = (_) => true;

  void _searched() => setState(() {
    _hi = null;
    if (_scroll.hasClients) _scroll.jumpTo(0);
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final catalog = ref.watch(currencyCatalogProvider).value ?? CurrencyCatalog.empty;
    final settings = ref.watch(appSettingsProvider).value;
    final snapshot = ref.watch(ratesSnapshotProvider).value;
    final state = ref.watch(priceStateProvider);
    final now = ref.watch(clockProvider)();
    final favourites = [for (final f in settings?.fiatFavourites ?? const <String>[]) if (catalog.has(f)) f];
    final shown = _shown ??= settings == null ? null : [...favourites];
    // Prices are listed while the held rates are good to show; otherwise names only.
    final priced = snapshot != null && state.freshness != PriceFreshness.expired && state.freshness != PriceFreshness.none;
    double? priceOf(Currency cur) => priced ? offeredPrice(snapshot, cur.code) : null;
    _enabled = (cur) => !priced || priceOf(cur) != null;
    final query = _query.text.trim();
    final searching = query.isNotEmpty;

    final entries = <_Entry>[];
    final seen = <String>{};
    void add(Currency cur, {bool favourite = false}) {
      final first = seen.add(cur.code);
      entries.add(_Item(cur, favourite: favourite, id: favourite ? 'fav-${cur.code}' : (first ? cur.code : '${cur.code}-${entries.length}')));
    }

    if (searching) {
      for (final cur in catalog.search(query, lang)) {
        add(cur);
      }
    } else {
      final list = shown ?? const <String>[];
      if (list.isNotEmpty) {
        entries.add(_Head(l.currencyFavourites));
        for (final f in list) {
          if (catalog.of(f) case final cur?) entries.add(_Item(cur, favourite: true, id: 'fav-$f'));
        }
      }
      final s = currencySections(catalog, lang);
      for (final (title, part) in [(l.currencyPopular, s.popular), (l.currencyAll, s.fiat), (l.currencyCrypto, s.crypto), (l.currencyMetals, s.metal)]) {
        if (part.isEmpty) continue;
        entries.add(_Head(title));
        for (final cur in part) {
          add(cur);
        }
      }
    }
    _entries = entries;
    if (_hi == null || _hi! >= entries.length || entries[_hi!] is! _Item) {
      // The chosen row first, else the first row.
      final at = entries.indexWhere((e) => e is _Item && !e.favourite && e.currency.code == widget.chosen);
      final first = entries.indexWhere((e) => e is _Item);
      _hi = searching ? (first < 0 ? null : first) : (at >= 0 ? at : (first < 0 ? null : first));
      if (_hi != null && !searching) {
        final hi = _hi!;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _reveal(hi);
        });
      }
    }
    final openFavs = [for (final f in shown ?? const <String>[]) if (!_closing.contains(f) && !_opening.contains(f)) f];

    Widget row(int index) {
      final entry = entries[index];
      if (entry is _Head) {
        // The Favourites head opens and closes with its rows.
        final head = SizedBox(
          height: _headHeight,
          child: Padding(
            padding: EdgeInsets.fromLTRB(Sp.x3, Sp.x2, Sp.x3, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Semantics(header: true, child: Text(entry.text, style: ts.caption.copyWith(color: c.dim, fontWeight: FontWeight.w600))),
            ),
          ),
        );
        return !searching && index == 0 && (shown?.isNotEmpty ?? false) ? ExpandFade(open: openFavs.isNotEmpty, child: head) : head;
      }
      final item = entry as _Item;
      final cur = item.currency;
      final price = priceOf(cur);
      final enabled = !priced || price != null;
      final r = _Row(
        currency: cur,
        name: catalog.name(cur.code, lang),
        price: !priced ? '' : (price == null ? null : localDigits(l, MoneyFormat.number(cur, price))),
        chosen: cur.code == widget.chosen,
        highlighted: index == _hi,
        favourite: favourites.contains(cur.code),
        enabled: enabled,
        rowId: item.favourite ? 'currency-fav-row-${cur.code}' : (item.id == cur.code ? 'currency-row-${cur.code}' : null),
        starNode: _star(item.id),
        onHover: () {
          if (_hi != index) setState(() => _hi = index);
        },
        onChoose: () => _choose(cur, enabled),
        onStar: () => _toggle(cur.code, favourites),
      );
      if (!item.favourite) return r;
      return ExpandFade(key: ValueKey('fav-${cur.code}'), open: openFavs.contains(cur.code), child: r);
    }

    final Widget list = entries.isEmpty
        // Scrolls where the popover has little room (a short window).
        ? SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: Sp.x4),
            child: TrustId('currency-empty', child: EEmpty(icon: EIcons.search, title: l.currencyNoneFound, text: l.currencyNoneFoundHint)),
          )
        : Scrollbar(
            controller: _scroll,
            child: ListView.builder(
              controller: _scroll,
              // A search lists a few rows: the popover takes their height only.
              shrinkWrap: searching,
              padding: EdgeInsets.only(bottom: Sp.x2),
              itemCount: entries.length,
              itemBuilder: (context, i) => row(i),
            ),
          );

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _key,
      child: FocusTraversalGroup(
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: l.settingsCurrency,
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              decoration: BoxDecoration(
                color: c.s4,
                borderRadius: BorderRadius.circular(Rad.sm),
                border: Border.all(color: c.lineStrong),
                boxShadow: [BoxShadow(color: c.shadowInk, blurRadius: 16, offset: const Offset(0, 6))],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(Sp.x2, Sp.x2, Sp.x2, 0),
                    child: ESearch(
                      controller: _query,
                      focusNode: _search,
                      autofocus: true,
                      hint: l.currencySearchHint,
                      label: l.deskCurSearchLabel,
                      clearLabel: l.historyClearSearch,
                      semanticsId: 'currency-search',
                      onChanged: (_) => _searched(),
                      onClear: () {
                        _query.clear();
                        _searched();
                        _search.requestFocus();
                      },
                      onSubmitted: (_) => _chooseHighlighted(),
                    ),
                  ),
                  if (priced)
                    SizedBox(
                      height: 24.u,
                      child: Padding(
                        // "1 EPIC" over the price column: the row's end padding, tick and star.
                        padding: EdgeInsets.only(left: Sp.x3, right: Sp.x2 + 20.u + 32.u + Sp.x1),
                        child: Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: OldPriceBadge(state: state, now: now, semanticsId: 'currency-caption-badge'),
                              ),
                            ),
                            SizedBox(width: Sp.x2),
                            Text(l.currencyPerEpic, style: ts.caption.copyWith(color: c.faint)),
                          ],
                        ),
                      ),
                    )
                  else
                    SizedBox(height: Sp.x2),
                  Flexible(child: list),
                  Container(
                    decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
                    padding: EdgeInsets.symmetric(horizontal: Sp.x3, vertical: Sp.x2),
                    child: ExcludeSemantics(
                      child: Wrap(
                        spacing: Sp.x4,
                        runSpacing: Sp.x1,
                        children: [
                          EKeyHint(keys: '↑↓', does: l.deskCurKeyMove),
                          EKeyHint(keys: 'Enter', does: l.deskCurKeyChoose), // l10n-ok: key name
                          EKeyHint(keys: 'Esc', does: l.deskCurKeyClose), // l10n-ok: key name
                        ],
                      ),
                    ),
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

/// One currency in the popover: `[mark] name  CODE · mark … price [star] [tick]`, 40 u, one
/// line. [price] is null when the currency has no rate (the row cannot be chosen), empty when
/// no prices are listed.
class _Row extends StatelessWidget {
  const _Row({
    required this.currency,
    required this.name,
    required this.price,
    required this.chosen,
    required this.highlighted,
    required this.favourite,
    required this.enabled,
    required this.rowId,
    required this.starNode,
    required this.onHover,
    required this.onChoose,
    required this.onStar,
  });

  final Currency currency;
  final String name;
  final String? price;
  final bool chosen;
  final bool highlighted;
  final bool favourite;
  final bool enabled;
  final String? rowId;
  final FocusNode starNode;
  final VoidCallback onHover;
  final VoidCallback onChoose;
  final VoidCallback onStar;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    final l = context.l10n;
    final code = currency.code.toUpperCase();
    final codeLine = currency.mark == code ? code : '$code · ${currency.mark}';
    final label = switch (price) {
      null => '$name, $code, ${l.currencyNoRateNow}',
      '' => '$name, $code',
      final p => l.currencyRowLabel(name, code, MoneyFormat.withMark(currency, p)),
    };
    final main = Row(
      children: [
        CurrencyMark(currency: currency, width: 24.u),
        SizedBox(width: 10.u),
        // Name and code take all the room left, so every price ends at the same edge whatever
        // the name's length (a Flexible beside a Spacer gets half of it).
        Expanded(
          child: Row(
            children: [
              Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts.body.copyWith(fontSize: Fs.md, color: c.text))),
              SizedBox(width: Sp.x2),
              Text(codeLine, maxLines: 1, softWrap: false, style: ts.mono(size: Fs.xs, color: c.dim)),
            ],
          ),
        ),
        if (price != '') ...[
          SizedBox(width: Sp.x2),
          if (price case final p?)
            Text(p, maxLines: 1, style: ts.mono(size: Fs.sm, color: c.dim))
          else
            Text(l.currencyNoRateNow, maxLines: 1, style: ts.caption.copyWith(color: c.faint)),
        ],
      ],
    );
    return MouseRegion(
      onEnter: (_) => onHover(),
      child: Container(
        height: _rowHeight,
        margin: EdgeInsets.symmetric(horizontal: Sp.x1),
        decoration: BoxDecoration(
          color: chosen ? c.s3 : (highlighted ? c.hover : Colors.transparent),
          borderRadius: BorderRadius.circular(Rad.sm),
        ),
        child: Row(
          children: [
            Expanded(
              child: TrustId(
                rowId,
                child: Semantics(
                  button: true,
                  selected: chosen,
                  enabled: enabled,
                  label: label,
                  excludeSemantics: true,
                  onTap: enabled ? onChoose : null,
                  child: EInkWell(
                    canRequestFocus: false,
                    onTap: enabled ? onChoose : null,
                    borderRadius: BorderRadius.circular(Rad.sm),
                    child: Padding(
                      padding: EdgeInsets.only(left: Sp.x2),
                      child: Opacity(opacity: enabled ? 1 : 0.5, child: main),
                    ),
                  ),
                ),
              ),
            ),
            _Star(
              node: starNode,
              on: favourite,
              label: favourite ? l.currencyFavRemove(name) : l.currencyFavAdd(name),
              semanticsId: 'currency-star-${currency.code}',
              onPressed: onStar,
            ),
            SizedBox(
              width: 20.u,
              child: chosen ? Icon(EIcons.check, size: Ctl.iconSm, color: c.text) : null,
            ),
            SizedBox(width: Sp.x1),
          ],
        ),
      ),
    );
  }
}

/// The favourite star: a 32 u Tab stop with a focus ring, filled when on.
class _Star extends StatefulWidget {
  const _Star({required this.node, required this.on, required this.label, required this.onPressed, this.semanticsId});

  final FocusNode node;
  final bool on;
  final String label;
  final VoidCallback onPressed;
  final String? semanticsId;

  @override
  State<_Star> createState() => _StarState();
}

class _StarState extends State<_Star> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    return ETip(
      widget.label,
      child: TrustId(
        widget.semanticsId,
        child: Semantics(
          button: true,
          toggled: widget.on,
          label: widget.label,
          excludeSemantics: true,
          onTap: widget.onPressed,
          child: EPressable(
            focusNode: widget.node,
            onHover: (v) => setState(() => _hover = v),
            onTap: widget.onPressed,
            builder: (context, focused) => FocusRing(
              focused: focused,
              child: Container(
                width: 32.u,
                height: 32.u,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _hover ? c.hover : Colors.transparent,
                  borderRadius: BorderRadius.circular(Rad.sm),
                ),
                child: KitStar(filled: widget.on, color: widget.on ? c.text : (_hover ? c.dim : c.faint), size: Ctl.iconSm),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
