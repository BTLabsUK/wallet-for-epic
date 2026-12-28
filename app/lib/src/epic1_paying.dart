// SPDX-License-Identifier: Apache-2.0
/// The epic1 links being paid right now, on the phone and the desktop.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The links whose payment is under way. It outlives the page that pays, so a link opened again
/// meanwhile is not paid a second time.
final epic1PayingProvider = NotifierProvider<Epic1Paying, Set<String>>(Epic1Paying.new);

class Epic1Paying extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  /// Runs [pay], the payment of [link]; null, with nothing done, while that link is being paid.
  /// However the payment ends, the link can be paid again.
  Future<T?> once<T>(String link, Future<T> Function() pay) async {
    if (state.contains(link)) return null;
    state = {...state, link};
    try {
      return await pay();
    } finally {
      if (ref.mounted) state = {...state}..remove(link);
    }
  }
}
