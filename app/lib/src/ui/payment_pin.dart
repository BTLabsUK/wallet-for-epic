// SPDX-License-Identifier: Apache-2.0
/// Settings › Security › Ask for PIN on payments: whether the open wallet asks the PIN (or
/// passphrase) before money moves. On by default. Off, a send, an in-person send or checkout,
/// an invoice or request payment and a split or consolidate skip the PIN sheet while the wallet
/// is unlocked; their review or confirm step stays. Unlock, the recovery phrase, Change PIN,
/// biometrics, Delete wallet and Restore still ask.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';

/// Whether the open wallet asks the PIN on payments; true with no wallet open.
final paymentsAskPinProvider = FutureProvider.autoDispose<bool>((ref) async {
  final config = ref.watch(walletConfigProvider);
  if (config == null) return true;
  return ref.watch(vaultProvider).paymentsAskPin(config.chain);
});

/// True when a payment may go ahead without the PIN sheet: a wallet is unlocked and its
/// Ask for PIN on payments is off. False whenever the sheet should ask, as before the option.
Future<bool> skipsPaymentPin(WidgetRef ref) async {
  final session = ref.read(sessionProvider);
  final config = ref.read(walletConfigProvider);
  if (session == null || config == null) return false;
  final vault = ref.read(vaultProvider);
  // Without a PIN the first payment sets one (set_pin.dart).
  return !await vault.paymentsAskPin(config.chain) && await vault.hiddenSecret(config.chain) == null;
}
