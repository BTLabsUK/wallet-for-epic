// SPDX-License-Identifier: Apache-2.0
/// What the user picked in a cancel confirmation. Shared by the phone and desktop dialogs. A
/// payment only a spend back ends (the core's needsSpendBack) asks "Recover coins" instead
/// (cancel_final.dart cancelAsked).
library;

enum CancelChoice {
  /// Don't cancel: the dismiss, also what closing the dialog means.
  keep,

  /// Cancel it.
  cancelForSure,
}

extension CancelChoiceX on CancelChoice {
  bool get cancels => this != CancelChoice.keep;
}
