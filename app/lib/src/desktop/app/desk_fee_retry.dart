// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ui/fee_retry.dart';
import '../data/models.dart' show ServiceHealth;
import '../data/state.dart' show deskProvider;
import 'desk_failover.dart' show deskFailoverWatchProvider;

export '../../ui/fee_retry.dart' show FeeRetry;

/// [FeeRetry] on the desktop, whose node answers through the wallet's status and sync.
mixin DeskFeeRetry<W extends ConsumerStatefulWidget> on FeeRetry<W> {
  bool _asking = false;

  /// A sync is the desktop's ask: it sets the node's health, which failover follows.
  @override
  void askNode() => unawaited(_sync());

  Future<void> _sync() async {
    if (_asking) return;
    _asking = true;
    try {
      if (ref.exists(deskFailoverWatchProvider)) ref.read(deskFailoverWatchProvider.notifier).kick('send'); // l10n-ok
      await ref.read(deskProvider.notifier).syncNow();
    } on Object {
      // Still silent: the status says when it answers.
      return;
    } finally {
      _asking = false;
    }
    await nodeAnswered();
  }

  /// A new height counts too: the health may have read fine all along.
  @override
  void listenFeeRetry() => ref.listen(deskProvider.select((s) => (s.status?.nodeHealth, s.status?.node.url, s.status?.nodeHeight)), (_, now) {
    if (now.$1 == ServiceHealth.ok || now.$1 == ServiceHealth.slow) unawaited(nodeAnswered());
  });
}
