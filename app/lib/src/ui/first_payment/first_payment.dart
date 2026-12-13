// SPDX-License-Identifier: Apache-2.0
/// The first payment of a wallet made with one tap: whether the wallet still waits for it, and
/// which payment it is. Home watches for it and opens its page (home_screen.dart).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers.dart';
import '../../wallet_service.dart';

/// Whether the open wallet, made with one tap, has not shown its first payment yet. False for a
/// wallet made with a PIN or from a phrase.
final firstPaymentWaitProvider = FutureProvider<bool>((ref) async {
  ref.watch(sessionProvider);
  final chain = ref.watch(walletConfigProvider.select((c) => c?.chain));
  if (chain == null) return false;
  return ref.watch(vaultProvider).waitsForFirstPayment(chain);
});

/// The key of the payment whose page was shown since the wallet was opened, or null.
final firstMomentProvider = NotifierProvider<FirstMomentNotifier, String?>(FirstMomentNotifier.new);

class FirstMomentNotifier extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(sessionProvider);
    return null;
  }

  void shown(String txKey) => state = txKey;
}

/// Whether the first payment's page says [txKey] arrived, or will: no notice or sheet says it too.
bool isFirstPayment(WidgetRef ref, String? txKey) {
  final shown = ref.read(firstMomentProvider);
  if (shown != null) return txKey == shown;
  if (ref.read(firstPaymentWaitProvider).value != true) return false;
  final first = firstPaymentOf(ref.read(homeProvider).value?.transactions ?? const []);
  return first == null || txKey == null || txKey == first.key;
}

/// The oldest payment that came in, on its way or confirmed; null while there is none.
TxEntry? firstPaymentOf(Iterable<TxEntry> txs) {
  TxEntry? first;
  for (final tx in txs) {
    if (txAmount(tx).outgoing || tx.status == TxStatus.cancelled || tx.kind == TxKind.coinbase) continue;
    // A request this wallet sent that nobody has paid yet.
    if (tx.awaitingPayer || tx.source != TxSource.wallet) continue;
    if (first == null || tx.timeUnix < first.timeUnix) first = tx;
  }
  return first;
}

/// First-receive pages on show: the payment's page gives them a moment to say it is coming in.
int firstReceiveScreensOpen = 0;
