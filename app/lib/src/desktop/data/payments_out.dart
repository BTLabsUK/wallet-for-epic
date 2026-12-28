// SPDX-License-Identifier: Apache-2.0
/// The calls of one wallet that send, post or cancel a payment, counted while they run
/// (`DeskWalletApi.payingOut`). Closing the app asks while one runs, and closes by itself
/// afterwards only when none of them failed.
library;

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../cancel_final.dart' show CancelResult;

class PaymentsOut extends ChangeNotifier {
  int _sending = 0;
  int _cancelling = 0;
  int _failures = 0;

  int get running => _sending + _cancelling;

  /// Those of [running] that send or post; the rest cancel a payment or take its coins back.
  int get sending => _sending;

  /// How many have failed so far.
  int get failures => _failures;

  /// Runs [call], counted while it runs. [failed] says which results are failures too; an error
  /// always is one.
  Future<T> during<T>(Future<T> Function() call, {bool cancels = false, bool Function(T result)? failed}) async {
    cancels ? _cancelling++ : _sending++;
    notifyListeners();
    try {
      final result = await call();
      if (failed != null && failed(result)) _failures++;
      return result;
    } on Object {
      _failures++;
      rethrow;
    } finally {
      cancels ? _cancelling-- : _sending--;
      notifyListeners();
    }
  }
}

/// A cancel the node refused, or one that still needs an answer: the payment did not end.
bool cancelNotDone(CancelResult r) => switch (r) {
  CancelResult.onChain || CancelResult.inPool || CancelResult.needsSpendBack || CancelResult.nodeSilent || CancelResult.spendBackRefused => true,
  CancelResult.cancelled || CancelResult.alreadyCancelled || CancelResult.spentElsewhere || CancelResult.spendingBack || CancelResult.spendBackUncertain || CancelResult.keptOpen => false,
};
