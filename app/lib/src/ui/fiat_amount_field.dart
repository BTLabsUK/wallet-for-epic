// SPDX-License-Identifier: Apache-2.0
/// An amount typed in a text field, in EPIC or the display currency, as Send's keypad takes it.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../amount.dart';
import '../l10n.dart';
import '../price.dart';
import '../settings.dart';
import '../text_join.dart' show approxText;
import 'common.dart' show epicText, phoneFiat;
import 'kit/kit_fiat_swap.dart';

/// A screen's amount [TextField] that takes EPIC or the display currency: the field's unit, the
/// fiat amount turned into EPIC, the switch that keeps the amount, and the line under the field
/// ("≈ $12.40 [⇅ USD]") whenever a price is known. The screen keeps its own EPIC parsing.
mixin FiatAmountField<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// The field types the display currency instead of EPIC.
  bool fiatEntry = false;

  /// The exact amount the field held before a switch: only the text changes, so a link's
  /// amount is not rounded through the fiat figure. The screen clears it when the field is
  /// edited and returns it from [typedAmount] while set.
  BigInt? keptAmount;

  /// The field this switches.
  TextEditingController get amountController;

  /// The field's amount in atomic EPIC, or null while it is empty, zero or not a number.
  BigInt? get typedAmount;

  /// Called after the switch put the amount in the other unit (or cleared it).
  void fiatEntryChanged();

  double? get _price => ref.read(priceProvider).value;

  /// The field's unit for its suffix: EPIC, or the display currency in capitals. Watches.
  String watchAmountUnit() => fiatEntry ? (ref.watch(appSettingsProvider).value?.fiatCurrency ?? 'usd').toUpperCase() : epicUnit;

  /// A display-currency [text] in atomic EPIC at the current price. Throws a
  /// [FormatException] for a malformed amount or no price.
  BigInt fiatTextToAtomic(String text) {
    final price = _price;
    if (price == null || price <= 0) throw LocalizedFormatException((l) => l.sendAmountNoPrice, text);
    final clean = text.replaceAll(RegExp(r"[\s   ']"), '').replaceAll(',', '.');
    return fiatToAtomic(clean, price, text);
  }

  /// Switches the field between EPIC and the display currency, keeping the amount. With the
  /// price gone while in fiat it starts over in EPIC.
  void toggleAmountUnit() {
    final price = _price;
    final amount = typedAmount;
    if (price == null) {
      amountController.clear();
      setState(() {
        fiatEntry = false;
        keptAmount = null;
      });
    } else {
      final text = amount == null
          ? ''
          : localDecimal(context.l10n, !fiatEntry ? (amount / atomicPerEpic * price).toStringAsFixed(2) : formatEpic(amount));
      setState(() {
        fiatEntry = !fiatEntry;
        keptAmount = amount;
      });
      amountController.text = text;
    }
    fiatEntryChanged();
  }

  /// The other unit under the field, with the pill naming the unit a tap gives; nothing while
  /// no price is known (and EPIC is typed). Watches the price and the currency.
  Widget? watchFiatLine(BuildContext context, {String? semanticsId}) {
    final l = context.l10n;
    final price = ref.watch(priceProvider).value;
    final currency = ref.watch(appSettingsProvider).value?.fiatCurrency ?? 'usd';
    if (price == null && !fiatEntry) return null;
    final shown = typedAmount ?? BigInt.zero;
    final text = fiatEntry ? approxText(epicText(l, shown)) : phoneFiat(l, shown, (hidden: false, price: price, currency: currency), approx: true) ?? '';
    return KitFiatSwap(
      text: text,
      onSwap: toggleAmountUnit,
      swapTo: fiatEntry ? epicUnit : currency.toUpperCase(),
      semanticsId: semanticsId,
      start: true,
    );
  }
}
