// SPDX-License-Identifier: Apache-2.0
/// What the app does again by itself, while the wallet is open, for a payment that has not
/// reached the chain: a finished payment is posted to the node again, and the answer to a paid
/// invoice is sent to the service again. Phone and desktop share the policy and the runner.
/// Nothing here ever cancels a payment.
library;

import 'log.dart';
import 'network_gate.dart' show NetGate;
import 'settings_file/host_settings.dart' show appConfig;
import 'wallet_service.dart';

/// Waits before each automatic repost of a finished payment the chain has not taken: the first
/// from when the app first saw it waiting, each next one from the try before. The last wait
/// repeats for as long as the wallet stays open. A post the node refused
/// ([TxEntry.repostable]) goes once more at once, when the app first sees it, and then waits. Posting it again is safe: the same payment
/// cannot go through twice, and a node that holds it already says so.
/// `payments.repost_waits_min` of `app-config.toml`.
List<Duration> get repostWaits => appConfig.repostWaits;

/// Waits before each automatic resend of a paid invoice's answer that the service has not
/// finished: the first from the payment, each next one from the try before. Then it stops.
/// `payments.answer_resend_waits_min` of `app-config.toml`.
List<Duration> get answerResendWaits => appConfig.answerResendWaits;

/// A paid invoice whose payment is still not on the network this long after it was paid reads
/// "Stalled", with Send again. The automatic resends above have run by then.
const Duration stalledAfter = Duration(minutes: 20);

DateTime _created(TxEntry tx) =>
    DateTime.fromMillisecondsSinceEpoch(tx.createdAtUnix * 1000);

/// A payment this wallet finished that is not in a block yet: refused by the node
/// ([TxEntry.repostable]) or posted and waiting. A paid request it issued counts: it finished
/// that too. Only a finished payment has its kernel; an unpaid request and a plain receive have
/// none.
bool awaitsChain(TxEntry tx) =>
    tx.source == TxSource.wallet &&
    tx.status == TxStatus.awaitingConfirmation &&
    tx.blockHeight == null &&
    (tx.kind == TxKind.sent || tx.isRequest) &&
    (tx.repostable || (tx.kernelExcess != null && !tx.cancellable));

/// A payment of an invoice this wallet made, still waiting for whoever asked to finish and
/// post it.
bool _invoiceAnswered(TxEntry tx) =>
    tx.flow == TxFlow.invoice &&
    tx.kind == TxKind.sent &&
    tx.status == TxStatus.awaitingRecipient &&
    tx.slateId != null;

/// A payment of an invoice this wallet made, waiting for the service to finish and post it.
/// Not a request for anyone ([requestAnswerWaiting]): nothing can deliver that answer again.
bool invoicePaymentWaiting(TxEntry tx) => _invoiceAnswered(tx) && !_forAnyone(tx);

/// A paid request for anyone (a QR code or a file), waiting for whoever asked to scan or open
/// the answer and post the payment. Only they can finish it: it is never stalled and never sent
/// again; the payer can show the answer again until it is posted or runs out.
bool requestAnswerWaiting(TxEntry tx) => _invoiceAnswered(tx) && _forAnyone(tx);

/// Paid to no address and to no paired contact: a request for anyone.
bool _forAnyone(TxEntry tx) => tx.counterparty == null && tx.pairingId == null;

/// [invoicePaymentWaiting] for [stalledAfter] or longer at [now].
bool invoicePaymentStalled(TxEntry tx, DateTime now) =>
    invoicePaymentWaiting(tx) && now.difference(_created(tx)) >= stalledAfter;

/// Runs the automatic reposts and resends for one open wallet. Call [run] with the wallet's
/// list whenever it is read; it does only what is due, one try per payment per call.
class StallRetry {
  final _seen = <String, DateTime>{};
  final _tries = <String, ({int count, DateTime last})>{};
  bool _running = false;
  bool _nodeBack = false;

  /// The node answers again after failing: at the next [run], each payment the chain has not
  /// taken is posted again at once, rather than at its next wait. A post that failed while the
  /// connection was down then goes out as soon as it is back.
  void nodeBack() => _nodeBack = true;

  /// Whether a try for [tx] is due at [now], from [waits]; [repeat] repeats the last wait.
  bool _due(
    String key,
    DateTime from,
    DateTime now,
    List<Duration> waits, {
    required bool repeat,
  }) {
    final tries = _tries[key];
    final count = tries?.count ?? 0;
    if (count >= waits.length && !repeat) return false;
    final wait = waits[count < waits.length ? count : waits.length - 1];
    return !now.isBefore((tries?.last ?? from).add(wait));
  }

  void _tried(String key, DateTime now) =>
      _tries[key] = (count: (_tries[key]?.count ?? 0) + 1, last: now);

  /// Posts again each payment of [txs] the chain has not taken, and sends again each paid
  /// invoice's answer the service has not finished, when its wait has passed. Failures are
  /// logged and tried again at the next wait. True when anything was sent, so the caller can
  /// read the list again.
  Future<bool> run(
    WalletSession session,
    Iterable<TxEntry> txs,
    DateTime now,
  ) async {
    // Kill switch posts nothing (the node included); its finished payments are posted
    // elsewhere. Leaving it posts them here again.
    if (_running || NetGate.killSwitch) return false;
    _running = true;
    try {
      final list = txs.toList();
      final keys = {for (final t in list) t.key};
      _seen.removeWhere((k, _) => !keys.contains(k));
      _tries.removeWhere((k, _) => !keys.contains(k));
      var sent = false;
      final back = _nodeBack;
      _nodeBack = false;
      for (final tx in list) {
        if (awaitsChain(tx)) {
          final from = _seen.putIfAbsent(tx.key, () => now);
          // A post the node refused goes again now when first seen (a node hiccup often
          // passes), and again now when the node is back after an outage. A payment that is
          // posted and waiting gains nothing from it, and keeps its waits.
          final atOnce = tx.repostable && (back || !_tries.containsKey(tx.key));
          if (!atOnce && !_due(tx.key, from, now, repostWaits, repeat: true)) continue;
          _tried(tx.key, now);
          try {
            await session.repostTransaction(key: tx.key);
            sent = true;
            logInfo('stall', 'payment posted again');
          } on WalletError catch (error) {
            logWarn('stall', 'repost failed: ${error.kind.name}');
          }
        } else if (invoicePaymentWaiting(tx) && !NetGate.mailboxesOff) {
          if (!_due(tx.key, _created(tx), now, answerResendWaits, repeat: false)) {
            continue;
          }
          _tried(tx.key, now);
          try {
            await session.resendInvoiceReply(slateId: tx.slateId!);
            sent = true;
            logInfo('stall', 'invoice answer sent again');
          } on WalletError catch (error) {
            logWarn('stall', 'answer resend failed: ${error.kind.name}');
          }
        }
      }
      return sent;
    } finally {
      _running = false;
    }
  }
}
