// SPDX-License-Identifier: Apache-2.0
/// When the wallet notes the price of one EPIC against a payment ([PaymentRate], the History CSV's
/// fiat columns). Rules only, so tests read them without Flutter or a price.
library;

import '../models.dart';

/// Gives the price the app shows right now, or null when it shows none (fiat display off, no
/// price source, offline, no price fetched yet). Set by `paymentRateFeedProvider` (`price.dart`),
/// because the wallet session holds no Riverpod reference; tests set it directly.
PaymentRate? Function() paymentRateNow = noPaymentRate;

/// The default of [paymentRateNow]: no price.
PaymentRate? noPaymentRate() => null;

/// How old a payment, and the price noted against it, may be. A payment first seen later (a
/// restored wallet, an app closed for a day) gets no price rather than a wrong one.
const paymentRateWindow = Duration(hours: 1);

/// The slate ids in [live] to note [rate] against at [now]: payments with a slate id, not noted
/// yet ([noted]), not cancelled, made within [paymentRateWindow] of [now]; none when [rate] is
/// null, not above zero, or older than the window.
Set<String> paymentsToRate(Iterable<TxEntry> live, Set<String> noted, PaymentRate? rate, DateTime now) {
  if (rate == null || !(rate.price > 0) || !rate.price.isFinite) return const {};
  final nowUnix = now.toUtc().millisecondsSinceEpoch ~/ 1000;
  final window = paymentRateWindow.inSeconds;
  if (nowUnix - rate.atUnix > window) return const {};
  return {
    for (final t in live)
      if (t.slateId != null &&
          t.status != TxStatus.cancelled &&
          !noted.contains(t.slateId) &&
          nowUnix - t.createdAtUnix <= window)
        t.slateId!,
  };
}
