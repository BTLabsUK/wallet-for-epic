// SPDX-License-Identifier: Apache-2.0
/// Settings › Security › Ask for PIN on payments: whether the open wallet asks the PIN (or
/// passphrase) before money moves. On by default. Off, a send, Cancel and send, an in-person
/// send or checkout, an invoice or request payment and a split or consolidate skip the PIN sheet
/// while the wallet is unlocked; their review or confirm step stays. Unlock, the recovery phrase,
/// Change PIN, biometrics, Delete wallet and Restore still ask.
library;

import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n.dart';
import '../providers.dart';
import 'pin.dart' show showPinSheet;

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

/// Asks the PIN of the open wallet (or its biometric copy) before the payment [reason] names,
/// unless the wallet pays without the PIN ([skipsPaymentPin]): the press before was the confirm
/// step. True once it checked out; false when the user closed the sheet. [sending] runs with the
/// sheet still open, where one was shown.
Future<bool> paymentGate(
  BuildContext context,
  WidgetRef ref, {
  required String reason,
  Future<void> Function()? sending,
}) async {
  final session = ref.read(sessionProvider);
  final config = ref.read(walletConfigProvider);
  if (session == null || config == null) return false;
  if (await skipsPaymentPin(ref)) return true;
  if (!context.mounted) return false;
  final vault = ref.read(vaultProvider);
  final approved = await showPinSheet(
    context,
    title: context.l10n.paymentApproveTitle,
    reason: reason,
    action: (pin) async {
      await vault.checkPin(session, config, pin);
      return true;
    },
    sending: sending,
  );
  return approved == true;
}
