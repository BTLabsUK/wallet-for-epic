// SPDX-License-Identifier: Apache-2.0
/// An amount typed in a text field, in EPIC or the display currency, as Send's keypad takes it.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../amount.dart';
import '../l10n.dart';
import '../price.dart';
import '../settings.dart';
import '../text_join.dart' show approxText;
import 'common.dart' show epicText, phoneFiat;
import 'kit/kit_fiat_swap.dart';
import 'price_words.dart' show OldPriceBadge;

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

  /// The field's keyboard: digits, with the decimal mark unless the display currency has no
  /// decimals (JPY). Watches.
  TextInputType watchAmountKeyboard() =>
      TextInputType.numberWithOptions(decimal: !fiatEntry || ref.watch(displayCurrencyProvider).digits > 0);

  /// The field's input rules: digits and decimal marks, and in the display currency no more
  /// decimals than it has ([FiatDigitsFormatter]), as on Send's keypad. Watches.
  List<TextInputFormatter> watchAmountFormatters() => [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
    if (fiatEntry) FiatDigitsFormatter(ref.watch(displayCurrencyProvider).digits),
  ];

  /// A display-currency [text] in atomic EPIC at the current price. Throws a
  /// [FormatException] for a malformed amount, more decimals than the currency has, or no price.
  BigInt fiatTextToAtomic(String text) {
    final price = _price;
    if (price == null || price <= 0) throw LocalizedFormatException((l) => l.sendAmountNoPrice, text);
    final clean = text.replaceAll(RegExp(r"[\s   ']"), '').replaceAll(',', '.');
    return fiatToAtomic(clean, price, text, digits: ref.read(displayCurrencyProvider).digits);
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
          : localDecimal(context.l10n, !fiatEntry ? (amount / atomicPerEpic * price).toStringAsFixed(ref.read(displayCurrencyProvider).digits) : formatEpic(amount));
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
    final currency = ref.watch(displayCurrencyProvider);
    if (price == null && !fiatEntry) return null;
    final shown = typedAmount ?? BigInt.zero;
    final text = fiatEntry ? approxText(epicText(l, shown)) : phoneFiat(l, shown, (hidden: false, price: price, currency: currency), approx: true) ?? '';
    final swap = KitFiatSwap(
      text: text,
      onSwap: toggleAmountUnit,
      swapTo: fiatEntry ? epicUnit : currency.code.toUpperCase(),
      semanticsId: semanticsId,
      start: true,
    );
    if (price == null) return swap;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [swap, const AmountPriceBadge(start: true)],
    );
  }
}

/// Keeps a typed fiat amount within its currency's [digits]: no decimal mark at all when it has
/// none (JPY), otherwise at most [digits] after the last mark. An edit that breaks the rule is
/// refused whole, so a pasted "5.5" never turns into 55; deleting is always allowed.
class FiatDigitsFormatter extends TextInputFormatter {
  const FiatDigitsFormatter(this.digits);

  final int digits;

  bool _fits(String text) {
    final mark = text.lastIndexOf(RegExp('[.,]'));
    return mark < 0 || (digits > 0 && text.length - mark - 1 <= digits);
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) =>
      _fits(newValue.text) || newValue.text.length < oldValue.text.length ? newValue : oldValue;
}

/// The amount entry's reserved line under the converted figure: the old-price badge while the
/// price shown is old ([OldPriceBadge]), nothing otherwise. An expired or missing price shows no
/// figure at all (the price is null), so the line is only for states 4 to 6.
class AmountPriceBadge extends ConsumerWidget {
  const AmountPriceBadge({super.key, this.start = false});

  /// At the line's start, as the field's own line is; centred under the keypad's figure.
  final bool start;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(priceStateProvider);
    if (!state.old) return const SizedBox.shrink();
    final badge = OldPriceBadge(state: state, now: ref.watch(clockProvider)(), semanticsId: 'amount-price-badge');
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: start ? Align(alignment: AlignmentDirectional.centerStart, child: badge) : Center(child: badge),
    );
  }
}
