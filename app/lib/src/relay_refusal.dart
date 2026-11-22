// SPDX-License-Identifier: Apache-2.0
/// The wait a refusing mailbox asks for, as the screens word it. What the refusals say is
/// read in `core_refusals.dart`.
library;

import 'l10n.dart';
import 'models.dart';

export 'core_refusals.dart';

/// The wait a refusal asked for, as its own sentence: seconds under two minutes, whole minutes
/// (rounded up) from there.
String refusalWaitText(AppLocalizations l, int secs) =>
    secs < 120 ? l.sendRefusedWaitSeconds(secs) : l.sendRefusedWaitMinutes((secs / 60).ceil());

/// [text] with the wait [error] names after it, when it names one.
String withRefusalWait(AppLocalizations l, WalletError error, String text) {
  final secs = error.retryAfterSecs;
  return secs == null || secs <= 0 ? text : '$text ${refusalWaitText(l, secs)}';
}
