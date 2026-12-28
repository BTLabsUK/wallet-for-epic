// The change of the wallet's open sends, for Home's chip and the balance sheet.
//
// A send spends whole coins: what is left over comes back as change, and LEPIC counts it as
// spendable only after the confirmations the balance counts with. Until then Home counts it in
// the balance and one chip says when it is back, "Available in about 7 min".
// Payments coming in ([openReceived]) count in the figure from the moment they are signed.

import '../l10n.dart';
import '../models.dart';
import 'common.dart' show TxPhase, txConfirmations, txPhase;

/// What an open send's change waits for.
enum ChangeWait {
  /// The other side has not accepted the send yet: no time can be given.
  reply,

  /// Finalized and posted, not in a block yet: no time can be given until it is in one.
  block,

  /// In a block, confirming.
  confirming,
}

/// One open send with change: the send, the name of its other side ([who], null with none),
/// its change, what it waits for, the minutes until the change can be spent (null until it is
/// in a block) and its confirmations so far.
typedef OpenChange = ({
  TxEntry tx,
  String? who,
  BigInt change,
  ChangeWait wait,
  int? minutes,
  int confirmations,
});

/// The sends among [txs] whose change cannot be spent yet: sends that are not cancelled and
/// not completed, with change ([TxEntry.amountCredited]), and the coins this wallet moves to
/// itself ([TxEntry.toSelf]). One block is about one minute: in a
/// block the change needs the confirmations left of [target], at least one. Not in a block, no
/// time is known: a post can wait for a block for any length of time. Sorted by the soonest,
/// then the ones waiting for a block, the ones waiting for a reply last.
List<OpenChange> openChange(
  Iterable<TxEntry> txs,
  BigInt? tip, {
  required int target,
  String? Function(TxEntry tx)? nameOf,
}) {
  final out = <OpenChange>[];
  for (final tx in txs) {
    // A payment under recovery makes no change: the recovery's own entry brings the coins back.
    if (!(tx.kind == TxKind.sent || tx.kind == TxKind.received && tx.toSelf) || tx.amountCredited <= BigInt.zero || tx.recovering) continue;
    final phase = txPhase(tx, tip, target: target);
    if (phase != TxPhase.waitingRecipient && phase != TxPhase.confirming) continue;
    final got = txConfirmations(tx, tip) ?? 0;
    final (wait, minutes) = switch (phase) {
      TxPhase.waitingRecipient => (ChangeWait.reply, null),
      _ when tx.blockHeight == null => (ChangeWait.block, null),
      _ => (ChangeWait.confirming, target - got < 1 ? 1 : target - got),
    };
    out.add((
      tx: tx,
      who: nameOf?.call(tx),
      change: tx.amountCredited,
      wait: wait,
      minutes: minutes,
      confirmations: got,
    ));
  }
  int order(OpenChange c) => c.minutes ?? (c.wait == ChangeWait.block ? 1 << 29 : 1 << 30);
  // A stable sort: the list's own order breaks ties.
  final indexed = out.indexed.toList()
    ..sort((a, b) {
      final by = order(a.$2).compareTo(order(b.$2));
      return by != 0 ? by : a.$1.compareTo(b.$1);
    });
  return [for (final (_, c) in indexed) c];
}

/// How long a signed payment that no block holds counts in Home's figure. One its sender never
/// finishes leaves the figure after it; the balance sheet still lists it.
const Duration signedCounts = Duration(hours: 1);

/// The payments this wallet receives among [txs]: the sum of the signed ones no block holds yet,
/// the sum of those only [offered], and the least confirmations of all on the way, null with none.
({BigInt signed, BigInt offered, int? confirmations}) openReceived(
  Iterable<TxEntry> txs,
  BigInt? tip, {
  required int target,
  required DateTime now,
}) {
  var signed = BigInt.zero;
  var offered = BigInt.zero;
  int? least;
  for (final tx in txs) {
    if (tx.kind != TxKind.received || tx.source != TxSource.wallet || tx.toSelf || isReportedReceive(tx)) continue;
    final phase = txPhase(tx, tip, target: target);
    if (phase != TxPhase.waitingSender && phase != TxPhase.confirming) continue;
    var got = 0;
    if (tx.blockHeight == null) {
      final age = now.difference(DateTime.fromMillisecondsSinceEpoch(tx.timeUnix * 1000));
      if (senderCancelled(tx) || phase == TxPhase.waitingSender && age > signedCounts && !senderReportsPosted(tx, now: now)) {
        offered += tx.amountCredited;
        continue;
      }
      signed += tx.amountCredited;
    } else {
      got = txConfirmations(tx, tip) ?? 0;
    }
    if (least == null || got < least) least = got;
  }
  return (signed: signed, offered: offered, confirmations: least);
}

/// The change of [sends] together.
BigInt changeSum(Iterable<OpenChange> sends) =>
    sends.fold(BigInt.zero, (sum, c) => sum + c.change);

/// What of [sends]' change is in a block (counted in [WalletSummary.awaitingConfirmation]).
BigInt changeInBlock(Iterable<OpenChange> sends) => changeSum(
  sends.where((c) => c.wait == ChangeWait.confirming),
);

/// What of [summary] others pay in, without [sends]' change: [confirming] and, not on the network
/// yet, [offered]. Change in no block waits in [WalletSummary.awaitingFinalization]; coins moved
/// to this wallet itself count as confirming once the node took them.
({BigInt confirming, BigInt offered}) comingFromOthers(WalletSummary summary, List<OpenChange> sends) {
  BigInt least0(BigInt v) => v < BigInt.zero ? BigInt.zero : v;
  final offered = summary.awaitingFinalization - (changeSum(sends) - changeInBlock(sends));
  final taken = least0(-offered);
  return (confirming: least0(summary.awaitingConfirmation - changeInBlock(sends) - taken), offered: least0(offered));
}

/// A name for the chip: up to [max] characters, cut at a word with "…" when longer, or at
/// [max] characters when its first word is longer.
String chipName(String name, {int max = 12}) {
  final s = name.trim();
  if (s.length <= max) return s;
  var cut = '';
  for (final word in s.split(RegExp(r'\s+'))) {
    final next = cut.isEmpty ? word : '$cut $word';
    if (next.length > max) break;
    cut = next;
  }
  if (cut.isEmpty) cut = s.substring(0, max);
  return '$cut…';
}

/// The send of [sends] (not empty) whose change comes back last: one waiting for an answer
/// while any does, else one waiting for a block, else the one with the most minutes left.
/// [openChange] sorts it last.
OpenChange latestChange(List<OpenChange> sends) => sends.last;

/// What the change of [sends] (not empty) waits for, for Home's chip and the balance sheet's
/// row: the answers still awaited, else a block, else about the minutes of the latest send.
/// Only what is known: no time for an answer or a block. With [amount] the words start with
/// it, for a chip beside a figure that holds more than the change.
String changeWhen(AppLocalizations l, List<OpenChange> sends, {String? amount}) {
  final waiting = sends.where((c) => c.wait == ChangeWait.reply).toList();
  if (waiting.length > 1) {
    return amount == null
        ? l.phoneChangeWaitingAnswers(waiting.length)
        : l.phoneChangeAmountWaitingAnswers(amount, waiting.length);
  }
  if (waiting.length == 1) {
    final who = waiting.single.who?.trim();
    if (who == null || who.isEmpty) {
      return amount == null ? l.phoneChangeWaitingAnswer : l.phoneChangeAmountWaitingAnswer(amount);
    }
    final name = chipName(who);
    return amount == null ? l.phoneChangeWaitingFor(name) : l.phoneChangeAmountWaitingFor(amount, name);
  }
  final last = latestChange(sends);
  if (last.wait == ChangeWait.block) return amount == null ? l.phoneChangeWaitingBlock : l.phoneChangeAmountWaitingBlock(amount);
  final minutes = last.minutes!;
  return amount == null ? l.phoneChangeInMinutes(minutes) : l.phoneChangeAmountInMinutes(amount, minutes);
}

/// How far the latest of [sends] is ([latestChange]), for the ring: null (an hourglass) while
/// a send waits for an answer, a short arc while the latest waits for a block.
double? changeFraction(List<OpenChange> sends, int target) {
  final last = latestChange(sends);
  return switch (last.wait) {
    ChangeWait.reply => null,
    ChangeWait.block => 0.1,
    ChangeWait.confirming => target <= 0 ? 1 : (last.confirmations / target).clamp(0.1, 1.0),
  };
}
