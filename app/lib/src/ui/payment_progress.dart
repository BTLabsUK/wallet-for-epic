// SPDX-License-Identifier: Apache-2.0
/// The one model of where a payment stands, for every phone screen that shows steps: the payment
/// page, and the Send and Receive screens after a payment is made or arrives. A pure function of
/// the transaction, the chain's tip and the clock, so a screen and its test see the same steps.
///
/// Sending: Sent → Waiting for Tom → In the network, waiting for a block → Confirmed.
/// An invoice this wallet paid: Sent → Waiting for the requester to post the payment → network →
/// Confirmed.
/// Receiving, as the frame draws it: Arriving → (In the network, waiting for a block) →
/// Confirming 2 of 6 → Ready to spend. Arriving reads "Arrived" once past, Confirming reads
/// "Confirmed" once its block is found; the network step joins once the payment is on the network.
/// A request this wallet sent: Requested → Paid → network → Confirmed.
///
/// The current step carries one line saying why the payment is there ([PaymentProgress.reason]).
/// The network step is the one where the payment is on the network and no block has it yet:
/// [PaymentProgress.network] is true while it is current, and the screen draws the animated
/// network mark for it ([KitStep.network]). Steps go back when the payment drops back: a send
/// that was not delivered shows its first step as the current one, a finished send that is not
/// posted (reposting, Kill switch) shows the network step as current without the animation.
///
/// There are no steps ([paymentProgress] is null) for a payment another wallet made, a
/// restored one, a mining reward, a cancelled one and one from a history backup: those have a
/// status line, not a journey.
library;

import '../l10n.dart';
import '../models.dart';
import '../stall_retry.dart' show invoicePaymentStalled;
import '../watch_mode.dart' show BlockWait;
import 'common.dart';
import 'kit/kit_steps.dart' show KitStep, KitStepState;

/// The steps of one payment and where it is.
class PaymentProgress {
  const PaymentProgress({required this.steps, required this.current, required this.reason, required this.network, this.beforeNetwork = false});

  /// Four steps, each done, the current one, or later; a done step carries its time when the
  /// wallet knows it, the current one its [reason].
  final List<KitStep> steps;

  /// The index of the current step; [steps] length when every step is done.
  final int current;

  /// One line on why the payment is at the current step; null when it is completed.
  final String? reason;

  /// The current step is the network step and the payment is on the network (not posted
  /// elsewhere or reposting): the animated network mark.
  final bool network;

  /// The payment is not on the network yet (the current step is before the network step).
  final bool beforeNetwork;

  /// Every step is done.
  bool get completed => current >= steps.length;
}

/// The progress of [tx] at chain height [tip] and time [now], or null where steps say nothing.
///
/// [who] is the other side's name (null: "the recipient" or "the sender"), [target] the
/// confirmations the wallet counts a payment complete at, [wait] why a payment past its watch window is
/// still in no block, [killSwitch] that every connection is held,
/// [answered] that the answer to a send is stored and waits for its check,
/// [clockAt] that a step done today carries "at 18:12" instead of "Today 18:12".
PaymentProgress? paymentProgress(
  AppLocalizations l,
  TxEntry tx,
  BigInt? tip, {
  required DateTime now,
  String? who,
  int? target,
  BlockWait wait = BlockWait.none,
  bool killSwitch = false,
  bool answered = false,
  bool clockAt = false,
}) {
  if (tx.source != TxSource.wallet || tx.kind == TxKind.coinbase || tx.origin != TxOrigin.thisWallet || tx.recovering) return null;
  final phase = txPhase(tx, tip, target: target);
  final goal = target ?? confirmationsTarget;
  final confirmations = txConfirmations(tx, tip) ?? 0;
  final outgoing = tx.kind == TxKind.sent || tx.kind == TxKind.sentCancelled;
  final request = tx.isRequest;
  final name = who;
  final incoming = !request && !outgoing;
  // Nothing arrives from anyone: the status says what is waited for.
  if (incoming && tx.toSelf) return null;

  final List<String> labels;
  if (request) {
    // Paid only once the payment is on the network: until then this wallet has the payer's answer.
    labels = [l.txStepRequested, tx.notOnNetwork ? l.deskIpStepReceived : l.txStepPaid, l.phoneProgNetwork, l.txStepConfirmed];
  } else if (outgoing) {
    labels = [
      l.phoneProgSent,
      // The frame's words for the second step: it is the other wallet that answers. An invoice
      // this wallet paid waits for the requester to post it: the answer is already sent.
      if (answered)
        l.deskIpStepReceived
      else if (tx.flow == TxFlow.invoice && tx.issuerPosted)
        l.txStatusRequesterPosted
      else if (tx.flow == TxFlow.invoice)
        name == null ? l.phoneProgWaitingPost : l.phoneProgWaitingPostNamed(name)
      else
        name == null ? l.phoneProgWaitingAnswer : l.phoneProgWaitingAnswerNamed(name),
      l.phoneProgNetwork,
      l.txStepConfirmed,
    ];
  } else {
    labels = [l.payArriving, '', l.phoneProgNetwork, l.txStepConfirmed];
  }

  // The current step and its reason.
  final int at;
  String? reason;
  var network = false;
  switch (phase) {
    case TxPhase.cancelled || TxPhase.fromBackup || TxPhase.maturing:
      return null;
    case TxPhase.completed:
      at = 4;
    case TxPhase.waitingPayer when tx.openDelivery != null:
      at = 0;
      reason = txStatusLabel(l, tx, tip, target: target, now: now);
    case TxPhase.waitingPayer:
      at = 1;
      reason = name == null ? l.phoneProgPayerPending : l.phoneProgPayerPendingNamed(name);
    // Past its limit: signed, and nothing posts or delivers it any more.
    case TxPhase.waitingRecipient || TxPhase.confirming when tx.signedPastLimit(tip):
      at = 2;
      reason = l.txWaitNotInBlock;
    case TxPhase.waitingRecipient:
      if (!outgoing) {
        at = 0;
        reason = name == null ? l.phoneProgSenderPending : l.phoneProgSenderPendingNamed(name);
      } else if (tx.openDelivery != null || invoicePaymentStalled(tx, now)) {
        // Not sent yet, or nothing shows that it was: the first step, with the status the wallet already words.
        at = 0;
        reason = txStatusLabel(l, tx, tip, target: target, now: now);
      } else if (answered) {
        at = 1;
      } else if (sendUnanswered(tx) || tx.checkout != null) {
        // It went out and a day passed without an answer, or a checkout's shop has it (posted is
        // this wallet's finding in the pool): the step stays, the word changes.
        at = 1;
        reason = txStatusLabel(l, tx, tip, target: target, now: now);
      } else if (tx.flow == TxFlow.invoice) {
        // An invoice this wallet paid: no answer comes back, the requester posts it.
        at = 1;
        reason = _setAside(l, tx);
      } else {
        at = 1;
        reason = _waitingReason(l, tx, name);
      }
    case TxPhase.waitingSender:
      if (senderCancelled(tx)) return null;
      // The sender's report that it posted is a claim: the step stays until the chain has it.
      at = 0;
      reason = tx.openDelivery != null
          ? l.txDetailsAnswerNotDelivered
          : senderReportsPosted(tx, now: now)
          ? (name == null ? l.phoneProgReported : l.phoneProgReportedNamed(name))
          : (name == null ? l.phoneProgSenderPending : l.phoneProgSenderPendingNamed(name));
    case TxPhase.confirming:
      // Whoever finishes a payment posts it: the sender, or the wallet that asked for it.
      final posts = outgoing || request;
      if (posts && toPostElsewhere(tx, killSwitch: killSwitch)) {
        at = 2;
        reason = l.phoneProgPostElsewhere;
      } else if (posts && tx.posting) {
        at = 2;
        reason = postingText(l, tx.nodePost, l.phoneProgPosting, pays: outgoing && !tx.toSelf);
      } else if (posts && tx.repostable) {
        at = 2;
        reason = notPostedText(l, tx.nodePost, pays: outgoing && !tx.toSelf, refused: l.phoneProgNotPosted);
      } else if (tx.blockHeight == null || confirmations < 1) {
        at = 2;
        network = true;
        reason = switch (wait) {
          BlockWait.noNewBlock => l.phoneProgNoNewBlock,
          BlockWait.notInBlock => l.phoneProgNotInBlock,
          BlockWait.none => l.phoneProgInNetwork,
        };
      } else {
        at = 3;
        reason = incoming ? l.phoneProgFinishesByItself : l.payConfirmingOf(confirmations, goal);
      }
  }

  // The times the wallet knows: the first step when the record began, the network step when
  // this wallet finalized the send, the last when its block was found.
  String? time(int? unix) {
    if (unix == null || unix <= 0) return null;
    final at = localTime(unix);
    // "Today 18:12", as the frames print it; the contact page's bubble: "at 18:12".
    if (clockAt && daysAgo(at, now) == 0) return l.phoneProgAtTime(localClock(l, at));
    return daysAgo(at, now) == 0 ? '${l.dateToday} ${localClock(l, at)}' : shortDate(l, at, now);
  }
  final times = <String?>[
    time(tx.createdAtUnix),
    null,
    outgoing ? time(tx.finalizedAtUnix) : null,
    tx.status == TxStatus.confirmed ? time(tx.blockTimeUnix) : null,
  ];

  if (incoming) {
    // Stages 0, 2, 3 and 4 (ready to spend); the sender's step never is the current one.
    final stage = at == 1 ? 0 : at;
    final stages = [0, if (stage >= 2) 2, 3, 4];
    final steps = [
      for (final s in stages)
        KitStep(
          title: switch (s) {
            0 when stage > 0 => l.phoneProgArrived,
            0 => tx.openDelivery == null ? l.payArriving : deliveryWord(l, tx.openDelivery!),
            2 => l.phoneProgNetwork,
            3 => stage >= 4 ? l.txStepConfirmed : l.payConfirmingOf(confirmations, goal),
            _ => l.phoneProgReadyToSpend,
          },
          state: s < stage || stage >= 4 ? KitStepState.done : (s == stage ? KitStepState.now : KitStepState.later),
          detail: s < stage || stage >= 4 ? (s == 0 || s == 3 ? times[s] : null) : (s == stage ? reason : null),
          network: s == 2 && network,
        ),
    ];
    return PaymentProgress(
      steps: steps,
      current: stage >= 4 ? steps.length : stages.indexOf(stage),
      reason: reason,
      network: network,
      beforeNetwork: stage < 2,
    );
  }

  return PaymentProgress(
    steps: [
      // The frames draw three steps until the payment is on the network; the network step
      // joins when it is the current one or past.
      for (var i = 0; i < 4; i++)
        if (i != 2 || at >= 2)
        KitStep(
          // A send the node has not taken is not in the network: the step says so.
          title: i == 2 && at == 2 && !network
              ? (tx.posting ? postingWord(l, tx.nodePost, l.deskFinPosting) : notPostedTitle(l, tx.nodePost))
              // "Sent" only once it is: until then the step is the status.
              : i == 0 && at == 0
              ? reason!
              : labels[i],
          state: i < at ? KitStepState.done : (i == at ? KitStepState.now : KitStepState.later),
          detail: i < at ? times[i] : (i == at && i > 0 ? reason : null),
          network: i == 2 && network,
        ),
    ],
    current: at,
    reason: reason,
    network: network,
    beforeNetwork: at < 2,
  );
}

/// Why a send waits for the other side's answer, by how it travels. A paid epic1 link waits on
/// a server like an Epicbox payment, whatever the wallet names its transport; so does one through
/// a paired contact's mailbox, which LEPIC keeps with no address.
String _waitingReason(AppLocalizations l, TxEntry tx, String? who) {
  final byServer = tx.epic1Via == Epic1Via.link || (tx.pairingId != null && tx.counterparty == null && !tx.sealedFile);
  final answer = switch (byServer ? 'epicbox' : tx.transport) {
    'epicbox' => who == null ? l.phoneProgAnswersEpicbox : l.phoneProgAnswersEpicboxNamed(who),
    'file' => who == null ? l.phoneProgAnswersFile : l.phoneProgAnswersFileNamed(who),
    _ => who == null ? l.phoneProgAnswersLive : l.phoneProgAnswersLiveNamed(who),
  };
  return [answer, ?_setAside(l, tx)].join(' ');
}

/// What a waiting send of this wallet's keeps set aside: the coins it spends, change included.
String? _setAside(AppLocalizations l, TxEntry tx) =>
    tx.kind == TxKind.sent && tx.amountDebited > BigInt.zero ? l.phoneProgSetAside(epicText(l, tx.amountDebited)) : null;
