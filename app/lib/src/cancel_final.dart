// SPDX-License-Identifier: Apache-2.0
/// What Cancel does to an outgoing payment, shared by phone and desktop.
///
/// The core decides. A cancel is certain while nothing this wallet signed has left it: a send
/// still waiting for the recipient's answer cannot be posted without this wallet's final
/// signature. A payment the other side or the node may still complete (posted, finalized with a
/// post that went out, or an invoice this wallet paid: the issuer holds its signed half) is
/// marked [TxEntry.needsSpendBack], and the core refuses its cancel with
/// [WalletErrorKind.needsSpendBack]. Only "Recover coins" ends it
/// ([WalletSession.recoverTransaction]): it spends the payment's own coins back to this wallet,
/// for a network fee, so the old payment can never complete. [cancelAsked] asks for it.
///
/// An outgoing payment cancelled by an earlier version of the app may still complete:
/// [cancelledMayComplete] and [cancelFinal] say so until its coins are spent again.
library;

import 'dart:math' as math;

import 'log.dart';
import 'wallet_service.dart';

/// LEPIC's base fee per unit of fee weight (0.001 EPIC). Display only: the fee paid is the one
/// LEPIC computes.
final BigInt _baseFee = BigInt.from(100000);

/// The fee LEPIC takes for a spend back of [inputs] coins into [outputs]: fee weight
/// `max(4 × outputs + 1 − inputs, 1)` times the base fee. Each output past the first adds
/// 0.004 EPIC.
BigInt spendBackFee(int inputs, int outputs) => BigInt.from(math.max(4 * outputs + 1 - inputs, 1)) * _baseFee;

/// What recovering the send [tx] costs ([WalletSession.recoverTransaction]): its inputs, still
/// held for it, into one output. [TxRecovery.fee] once known; otherwise counted from the coins
/// linked to it, null when none are or the outputs cannot be read.
Future<BigInt?> recoveryFeeOf(WalletSession session, TxEntry tx) async {
  final known = tx.recovery?.fee;
  if (known != null) return known;
  final id = tx.id;
  if (id == null) return null;
  try {
    final n = (await session.outputs())
        .where((o) => o.txId == id && (o.status == WalletOutputStatus.locked || o.status == WalletOutputStatus.unspent))
        .length;
    return n == 0 ? null : spendBackFee(n, 1);
  } on WalletError catch (e) {
    logWarn('cancel', 'fee not estimated: ${e.kind.name}');
    return null;
  }
}

/// Cancels [tx] here, then tells the relay when [TxEntry.relayCancellable] says it can: the relay
/// refuses its further slates and tells the other party, whose wallet does not cancel by itself.
/// Only after the core cancelled it: the core refuses a payment the chain or the node's pool has, and one the node is
/// not asked about, and the other side must not hear that such a payment is cancelled. A relay
/// that cannot be reached is logged and passed over: the payment is cancelled.
Future<CancelOutcome> cancelTellingRelay(WalletSession session, TxEntry tx) async {
  final id = tx.id;
  // The core stores every payment of its own with an id; a row without one cannot be named to it.
  if (id == null) throw const WalletError(kind: WalletErrorKind.invalidArgument, message: 'no local id');
  final outcome = await session.cancelTransaction(txId: id);
  if (outcome == CancelOutcome.alreadyCancelled || !tx.relayCancellable || tx.needsSpendBack) return outcome;
  try {
    final told = await session.relayCancelTransaction(txId: id);
    logInfo('cancel', 'relay told of the cancel: ${told.name}');
  } on Object catch (e) {
    logWarn('cancel', 'relay not told of the cancel: ${e is WalletError ? e.kind.name : e.runtimeType}');
  }
  return outcome;
}

/// A cancelled payment the other side may still complete: an invoice this wallet paid, or a
/// send it finalized, cancelled before the core refused such a cancel. Whether its cancel is
/// final is [cancelFinal].
bool cancelledMayComplete(TxEntry tx) =>
    tx.kind == TxKind.sentCancelled && (tx.flow == TxFlow.invoice || tx.finalizedAtUnix != null);

/// For a cancelled outgoing payment: false while any coin it had locked is unspent with its
/// link to it ([WalletOutput.txId]) still in place, so the other side could still complete it.
/// True once every such coin was spent again, by the spend back or by a later payment, and for
/// a payment that locked none.
bool cancelFinal(TxEntry tx, Iterable<WalletOutput> outputs) {
  final id = tx.id;
  if (id == null) return true;
  return !outputs.any((o) => o.txId == id && o.status == WalletOutputStatus.unspent);
}

/// [cancelFinal], and confirmed on the chain: no coin of this wallet is locked by a send still
/// unconfirmed, so every coin the payment had is spent by a mined transaction (the spend back
/// or a later payment). It does not go back, so the outputs need not be read for it again.
bool cancelSettled(TxEntry tx, Iterable<WalletOutput> outputs) =>
    cancelFinal(tx, outputs) && !outputs.any((o) => o.status == WalletOutputStatus.locked);

/// How a cancel ended.
enum CancelResult {
  /// Cancelled; nothing this wallet signed had left it, so nothing else was needed.
  cancelled,

  /// The core had already cancelled it.
  alreadyCancelled,

  /// Cancelled: its coins were already spent from another device with this phrase.
  spentElsewhere,

  /// Refused: the node's chain has it, so it was sent. A refresh shows it confirmed.
  onChain,

  /// Refused: the node's pool still holds it, so it may confirm. Nothing changed.
  inPool,

  /// Refused: it left the wallet (posted, or an invoice this wallet paid) and the pool does not
  /// hold it. Only a spend back ([WalletSession.recoverTransaction]) ends it. [cancelAsked] asks
  /// for that next.
  needsSpendBack,

  /// Refused: the node did not answer, so nothing was changed.
  nodeSilent,

  /// The spend back after [needsSpendBack] is posted: the payment ends once it confirms.
  spendingBack,

  /// The spend back is stored, but the node did not confirm that it has it: Recover coins sends
  /// the same one again.
  spendBackUncertain,

  /// The node refused the spend back: the payment is as it was.
  spendBackRefused,

  /// The user kept the payment when asked for the spend back.
  keptOpen,
}

/// An error that carries the wallet error behind it: the desktop's DeskError. [cancelRefusalOf]
/// reads the core's refusal through it.
abstract interface class CarriesWalletError {
  WalletError? get walletError;
}

/// The wallet's error in [error]: itself, or the one it carries ([CarriesWalletError]).
WalletError? walletErrorOf(Object error) => switch (error) {
  final WalletError e => e,
  final CarriesWalletError c => c.walletError,
  _ => null,
};

/// The fee a payment needs that was refused for costing more than the one shown; null for any
/// other [error].
BigInt? neededFeeOf(Object error) {
  final e = walletErrorOf(error);
  return e?.kind == WalletErrorKind.feeAboveMaximum ? e?.neededFee : null;
}

/// The [CancelResult] a cancel or spend back refused by the node ended with, from [error]'s
/// kind; null for any other error, which the caller shows as an error.
CancelResult? cancelRefusalOf(Object error) {
  return switch (walletErrorOf(error)?.kind) {
    WalletErrorKind.onChain => CancelResult.onChain,
    WalletErrorKind.inPool => CancelResult.inPool,
    WalletErrorKind.needsSpendBack => CancelResult.needsSpendBack,
    WalletErrorKind.poolUnread || WalletErrorKind.nodeUnreachable => CancelResult.nodeSilent,
    _ => null,
  };
}

/// The payment page's Cancel, phone and desktop: one flow for every payment still open. It acts
/// on what the core answers, never on the payment's state.
///
/// Runs [cancel]. A refusal the node gave ends as its [CancelResult] ([cancelRefusalOf]); any
/// other error is passed on. On [CancelResult.needsSpendBack] it asks [confirmSpendBack] (the
/// Recover dialog, with its fee) and then runs [spendBack]: [CancelResult.spendingBack],
/// [CancelResult.spendBackUncertain] when the node did not confirm it,
/// [CancelResult.spendBackRefused] when it refused it, or
/// [CancelResult.spentElsewhere] when the coins were spent from another device. The user
/// keeping the payment ends as [CancelResult.keptOpen].
///
/// With [needsSpendBack] (the payment's [TxEntry.needsSpendBack]) it asks [confirmSpendBack]
/// at once, without [cancel]: the core would refuse it. The refusal stays the path for a
/// payment whose state changed after it was read.
///
/// When [cancel] or [spendBack] fails with any other error, [inBlock] reads the payment again:
/// one now in a block (mined while the dialog was open) ends as [CancelResult.onChain].
Future<CancelResult> cancelAsked({
  required Future<CancelResult> Function() cancel,
  required Future<bool> Function() confirmSpendBack,
  required Future<RecoverOutcome> Function() spendBack,
  bool needsSpendBack = false,
  Future<bool> Function()? inBlock,
}) async {
  final result =
      needsSpendBack ? CancelResult.needsSpendBack : await _refusalOr(cancel, 'cancel asked', inBlock);
  if (result != CancelResult.needsSpendBack) return result;
  if (!await confirmSpendBack()) {
    logInfo('cancel', 'spend back asked: ${CancelResult.keptOpen.name}');
    return CancelResult.keptOpen;
  }
  return _refusalOr(
    () async => recoverResult(await spendBack()),
    'spend back asked',
    inBlock,
  );
}

/// What the page says after Recover coins ended with [outcome].
CancelResult recoverResult(RecoverOutcome outcome) => switch (outcome) {
  RecoverOutcome.recovering => CancelResult.spendingBack,
  RecoverOutcome.uncertain => CancelResult.spendBackUncertain,
  RecoverOutcome.refused => CancelResult.spendBackRefused,
  RecoverOutcome.spentElsewhere => CancelResult.spentElsewhere,
};

/// [run]'s result, or the refusal its error carries, or [CancelResult.onChain] when it failed
/// and [inBlock] finds the payment in a block; logs [what] with the result class.
Future<CancelResult> _refusalOr(
  Future<CancelResult> Function() run,
  String what, [
  Future<bool> Function()? inBlock,
]) async {
  CancelResult result;
  try {
    result = await run();
  } catch (e) {
    final refusal = cancelRefusalOf(e);
    if (refusal != null) {
      result = refusal;
    } else {
      logWarn('cancel', '$what: failed, ${_errorClass(e)}');
      if (inBlock == null || !await _readsInBlock(inBlock)) rethrow;
      result = CancelResult.onChain;
    }
  }
  logInfo('cancel', '$what: ${result.name}');
  return result;
}

/// Whether [inBlock] finds the payment in a block; false when it cannot be read.
Future<bool> _readsInBlock(Future<bool> Function() inBlock) async {
  try {
    return await inBlock();
  } catch (e) {
    logWarn('cancel', 'payment not read again: ${_errorClass(e)}');
    return false;
  }
}

/// The class of [error] for a log line: the wallet error kind it is or carries, else its type.
String _errorClass(Object error) => switch (error) {
  final WalletError e => e.kind.name,
  final CarriesWalletError c when c.walletError != null => c.walletError!.kind.name,
  _ => '${error.runtimeType}',
};

/// Whether [result] ended the payment here: it no longer waits.
bool cancelEnded(CancelResult result) => switch (result) {
  CancelResult.cancelled ||
  CancelResult.alreadyCancelled ||
  CancelResult.spentElsewhere => true,
  _ => false,
};

/// The cancels of one open wallet. One per open wallet.
class CancelFinal {
  /// Cancels [tx] and tells the relay ([cancelTellingRelay], whose errors it passes on: nothing
  /// changed then). A payment that left the wallet is refused by the core with
  /// [WalletErrorKind.needsSpendBack]; [cancelAsked] then asks for [recover].
  Future<CancelResult> cancel(WalletSession session, TxEntry tx) async =>
      endedBy(await cancelTellingRelay(session, tx)) ?? CancelResult.cancelled;

  /// The result for a cancel the core ended without this wallet's cancel: already cancelled,
  /// or its coins spent from another device. Null for a plain cancel; nothing is spent back
  /// then.
  static CancelResult? endedBy(CancelOutcome outcome) => switch (outcome) {
    CancelOutcome.cancelled => null,
    CancelOutcome.alreadyCancelled => CancelResult.alreadyCancelled,
    CancelOutcome.spentElsewhere => CancelResult.spentElsewhere,
  };

  /// Recovers the coins of the finished send [tx] ([WalletSession.recoverTransaction], whose
  /// errors it passes on: nothing changed then): a send to this wallet of the send's own inputs.
  /// The send may still be mined first; it ends cancelled once the recovery is confirmed.
  Future<RecoverOutcome> recover(WalletSession session, TxEntry tx) => session.recoverTransaction(key: tx.key);
}
