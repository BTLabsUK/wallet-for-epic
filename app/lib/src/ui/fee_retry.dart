// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:flutter/foundation.dart' show protected;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../cancel_final.dart' show walletErrorOf;
import '../connection_state.dart' show nodeRecheckProvider;
import '../models.dart' show WalletErrorKind;
import '../providers.dart' show nodeTipProvider;

/// A page that asks a payment's fee. A fee the node did not answer is asked again when the node
/// answers the tip ask: it came back, or failover moved the wallet to another one. Only the
/// estimate repeats, never a payment.
mixin FeeRetry<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  Future<void> Function()? _askAgain;

  /// The last ask was a repeat: its failure starts no new recheck, so a node that answers the
  /// tip but not the estimate is asked once per tip answer.
  bool _repeat = false;

  /// A repeat runs: the page shows that it is checking.
  bool get feeRetrying => _retrying;
  bool _retrying = false;

  /// A failed estimate waits for the node.
  bool get feeWaits => _askAgain != null;

  /// The fee may be asked now; else it waits for the next answer.
  bool get canRetryFee;

  /// Takes the failed estimate's error off the page. Called inside setState.
  void clearFeeError();

  /// The estimate failed with [error]; [again] asks the same one.
  void feeFailed(Object error, Future<void> Function() again) {
    if (!_nodeSilent(error)) return feeSettled();
    _askAgain = again;
    if (!_repeat) nodeFailed(error);
  }

  /// The estimate came, or its amount is gone: nothing is asked again.
  void feeSettled() {
    _askAgain = null;
    _repeat = false;
    _retrying = false;
  }

  /// Has the node asked now when it left [error]: the node status hears of a dead node at once,
  /// and so does node failover.
  void nodeFailed(Object error) {
    if (_nodeSilent(error)) askNode();
  }

  /// Asks the node now; its answer reaches [nodeAnswered].
  @protected
  void askNode() => unawaited(ref.read(nodeRecheckProvider.notifier).recheck('send', evenOnline: true));

  /// Call in build.
  void listenFeeRetry() => ref.listen(nodeTipProvider, (_, tip) {
    if (!tip.isLoading && !tip.hasError && tip.hasValue) unawaited(nodeAnswered());
  });

  /// The node in use answered: a fee that waits for it is asked again.
  @protected
  Future<void> nodeAnswered() async {
    final again = _askAgain;
    if (again == null || !mounted || !canRetryFee) return;
    _askAgain = null;
    _repeat = true;
    setState(() {
      _retrying = true;
      clearFeeError();
    });
    await again();
    if (mounted) setState(() => _retrying = false);
  }

  static bool _nodeSilent(Object error) => walletErrorOf(error)?.kind == WalletErrorKind.nodeUnreachable;
}
