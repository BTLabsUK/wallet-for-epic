// SPDX-License-Identifier: Apache-2.0
/// The open wallet's own upkeep, one copy for the phone and the desktop: what each stack
/// runs by itself after each node answer. It never sends a payment: that takes a press. The policy
/// is its own file (sender_cancel.dart); this is the glue both called.
library;

import '../log.dart';
import '../models.dart';
import '../sender_cancel.dart' show SenderCancelRelease;
import '../wallet_service.dart' show WalletSession;

/// Releases the incoming payments their senders cancelled that still wait
/// (sender_cancel.dart). True when one was; a failure is logged under [tag], answers false and
/// goes again at the next call.
Future<bool> releaseSenderCancelled(SenderCancelRelease release, WalletSession session, Iterable<TxEntry> transactions, {required String tag}) async {
  try {
    return await release.run(session, transactions);
  } catch (error) {
    logWarn(tag, 'release of a cancelled payment failed: ${error.runtimeType}');
    return false;
  }
}
