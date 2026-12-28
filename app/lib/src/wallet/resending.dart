// SPDX-License-Identifier: Apache-2.0
/// The payments Cancel and send is working on, for the phone and the desktop.
///
/// The action cancels a payment and makes a new one, and its details can be closed and opened
/// again meanwhile. Kept outside the screens, so details opened again see it running and do not
/// start a second one.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

class ResendingTxs extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  /// Runs [run], the cancel and the send, unless it runs already for the payment
  /// [key]: then nothing happens.
  Future<void> during(String key, Future<void> Function() run) async {
    if (state.contains(key)) return;
    state = {...state, key};
    try {
      await run();
    } finally {
      if (ref.mounted) state = {...state}..remove(key);
    }
  }
}

final resendingTxsProvider = NotifierProvider<ResendingTxs, Set<String>>(ResendingTxs.new);
