// SPDX-License-Identifier: Apache-2.0
/// The words of a checkout request (ADR 0068) on phone and desktop: why one is not opened, and
/// why a shop refused the answer.
library;

import '../../checkout_request.dart';
import '../../l10n.dart';

/// Why the request was not opened, in plain words.
String checkoutRefusalWords(AppLocalizations l, CheckoutRefused refused) {
  final domain = refused.domain;
  return switch (refused.why) {
    CheckoutRefusal.noClaim => l.deskCoWhyNoClaim,
    CheckoutRefusal.notChecked when domain != null => l.deskCoWhyNotChecked(domain),
    CheckoutRefusal.falseClaim when domain != null => l.deskCoWhyFalseClaim(domain),
    _ => l.deskCoWhyBadLink,
  };
}

/// Why the shop refused the answer, from its [reason] word; the payment was cancelled.
String checkoutRouteRefusalWords(AppLocalizations l, String? reason) => switch (reason) {
  'already_finalized' => l.deskCoRefusedFinalized,
  'expired' => l.deskCoRefusedExpired,
  'inputs_spent' => l.deskCoRefusedSpent,
  'bad_answer' => l.deskCoRefusedBad,
  'cancelled' => l.deskCoRefusedCancelled,
  _ => l.deskCoRefusedOther,
};
