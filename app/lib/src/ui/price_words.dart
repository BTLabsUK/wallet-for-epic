// SPDX-License-Identifier: Apache-2.0
/// The words of a price's state ("As of 14:32", "Not updated since 13:05", "EUR rate from
/// 24 Nov") and the one old-price mark, a clock glyph in `warn` before them. Phone and desktop.
library;

import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../rates/price_state.dart';
import 'badge.dart';
import 'kit/kit_icons.dart';

/// [at] as the price words write it: the clock time when it is on [now]'s day, else the day and
/// month (`14:32`, `1 Dec`), both in local time.
String priceTime(AppLocalizations l, DateTime at, DateTime now) {
  final a = at.toLocal();
  final n = now.toLocal();
  final today = a.year == n.year && a.month == n.month && a.day == n.day;
  return today ? localClock(l, a) : localDayMonth(l, a);
}

/// The words for [state] at [now], or null when there are none (no price held, no rate).
/// `current` gives "As of 14:32", which only the price page shows.
String? priceStateWords(AppLocalizations l, PriceState state, DateTime now) {
  final at = state.asOf;
  if (at == null) return null;
  return switch (state.freshness) {
    PriceFreshness.current => l.priceAsOf(priceTime(l, at, now)),
    PriceFreshness.notUpdated => l.priceNotUpdatedSince(priceTime(l, at, now)),
    PriceFreshness.marketStopped => l.priceNoMarketSince(priceTime(l, at, now)),
    // The day of the exchange rate is a calendar day (midnight UTC), not a moment.
    PriceFreshness.rateOld => l.priceRateFrom(state.currency.toUpperCase(), localDayMonth(l, DateTime(at.year, at.month, at.day))),
    PriceFreshness.expired => l.priceLastFrom(priceTime(l, at, now)),
    PriceFreshness.noRate || PriceFreshness.none => null,
  };
}

/// The old-price mark with its words, for a state shown with the clock ([PriceState.old]);
/// nothing otherwise. A change of words crossfades over 160 ms.
class OldPriceBadge extends StatelessWidget {
  const OldPriceBadge({super.key, required this.state, required this.now, this.semanticsId});

  final PriceState state;
  final DateTime now;
  final String? semanticsId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final words = state.old ? priceStateWords(l, state, now) : null;
    final still = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: still ? Duration.zero : const Duration(milliseconds: 160),
      layoutBuilder: (current, previous) => Stack(alignment: AlignmentDirectional.centerStart, children: [...previous, ?current]),
      child: words == null
          ? const SizedBox.shrink(key: ValueKey('none'))
          : KeyedSubtree(
              key: ValueKey(words),
              child: _withId(EBadge(words, icon: KitIcons.clock, tone: BadgeTone.warn, wrap: true)),
            ),
    );
  }

  Widget _withId(Widget child) => semanticsId == null ? child : Semantics(identifier: semanticsId, container: true, child: child);
}
