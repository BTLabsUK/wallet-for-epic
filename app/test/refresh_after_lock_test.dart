// SPDX-License-Identifier: Apache-2.0
// A refresh that finds the node out of reach reads the local balances, unless the wallet was
// locked while it waited: then the handle is gone and the refresh just ends, with no error
// outside the sync's catch. Against a stand-in `EpicWallet`; no native library is loaded.
import 'dart:async';

import 'package:epic_wallet/src/lepic_wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lepic/lepic.dart' as lepic;

/// A refresh that fails "node unreachable" once [answer] completes, and a handle that can be
/// disposed meanwhile; its stored summary is [stored]. Any other call fails the test.
class _Wallet implements lepic.EpicWallet {
  _Wallet({this.stored});

  final answer = Completer<void>();
  final lepic.WalletSummary? stored;
  bool disposed = false;
  int summaries = 0;

  @override
  bool get isDisposed => disposed;

  @override
  Stream<lepic.RefreshProgress> refresh() async* {
    await answer.future;
    throw const lepic.WalletError(kind: lepic.WalletErrorKind.nodeUnreachable, code: 0, message: 'no node');
  }

  /// The session subscribes to LEPIC's events at its open; this wallet has none.
  @override
  Stream<lepic.WalletEvent> events() => const Stream.empty();

  @override
  Future<lepic.WalletSummary> summary({required bool refresh}) async {
    summaries++;
    if (disposed) throw StateError('Try to use `RustArc<dynamic>` after it has been disposed');
    if (refresh || stored == null) throw StateError('not wanted in this test');
    return stored!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError('reached LEPIC: ${invocation.memberName}');
}

void main() {
  test('a refresh whose wallet was locked while the node did not answer ends quietly', () async {
    final wallet = _Wallet();
    final progress = LepicWalletSession(wallet).refresh(minimumConfirmations: BigInt.one).toList();
    wallet.disposed = true;
    wallet.answer.complete();
    expect(await progress, isEmpty);
    expect(wallet.summaries, 0, reason: 'nothing is read from a disposed handle');
  });

  test('a refresh with the node down ends with the stored balance, not checked with the node', () async {
    final wallet = _Wallet(
      stored: lepic.WalletSummary(
        lastConfirmedHeight: BigInt.from(2500000),
        minimumConfirmations: BigInt.from(3),
        total: BigInt.from(900),
        spendable: BigInt.from(700),
        awaitingConfirmation: BigInt.from(200),
        awaitingFinalization: BigInt.zero,
        immature: BigInt.zero,
        locked: BigInt.zero,
        validatedWithNode: true,
        skippedPayments: BigInt.zero,
      ),
    )..answer.complete();
    // No error leaves the stream: Home keeps the figures and the header reads the node offline
    // (status_test: balances the node did not check).
    final steps = await LepicWalletSession(wallet).refresh(minimumConfirmations: BigInt.one).toList();
    final s = steps.single.summary!;
    expect(s.validatedWithNode, isFalse);
    expect(s.total, BigInt.from(900));
    expect(s.spendable, BigInt.from(700));
    expect(s.awaitingConfirmation, BigInt.from(200));
    expect(s.lastConfirmedHeight, BigInt.from(2500000));
  });
}
