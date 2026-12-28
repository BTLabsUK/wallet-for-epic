// SPDX-License-Identifier: Apache-2.0
/// The rules for coins another linked device holds ("Output locks" of linked devices).
/// Pure: the service hands in the chain's view and the clock.
///
/// - A `send` notice holds the inputs this wallet has (unspent or locked); one naming none of
///   them is dropped.
/// - Only the device that held coins can release them by notice. `cancelled`, `expired`,
///   `failed` and `released` free them unless the chain shows them spent; `finalized` and
///   `posted` keep them held (posted remembers its height).
/// - One flow (the owner): held → released (by the user here, a fallback or the device) →
///   confirmed by the chain, reachable from held or released. Once released, notices only add
///   details; only a payment a fallback freed is held again, when its device says it is signed
///   (posted, or its kernel told) and it [mayHold] its coins. Only this device's own chain check
///   confirms ([HoldState.spent]), and nothing moves a payment its kernel confirmed back.
/// - The kernel decides when it is known and this device could look it up ([KernelAnswers]):
///   on chain → confirmed, at its block; not on chain while the coins are spent → the coins
///   went into another payment ([HoldState.released], [replacedReason]).
/// - With no word from the device: a signed payment (posted, or its kernel told) can still be
///   mined past its cutoff, so its coins stay held until the chain, its device or a release by
///   hand ends it. One nobody answered: past its cutoff height + [holdCutoffMargin] blocks,
///   still unspent → expired; held [holdMaxAge] → timed out.
/// - Its device removed → unlinked (after the chain check).
/// - Still held while a newer payment, or one of this device, spent its coins → replaced: its
///   device cancelled it.
/// - Release by hand: always, this device only.
library;

import 'dart:math' show max, min;

import '../models.dart' show Epic1Via, KernelLocation;
import '../scan/scan_router.dart' show cleanUntrustedText;
import 'device_model.dart';

/// Blocks past a payment's cutoff height before its coins are freed here.
const int holdCutoffMargin = 10;

/// How far below the block a payment was made in its kernel is looked for, at least: a day
/// ([kernelFloor]).
const int holdPostedBlocks = 1440;

/// The longest coins stay held without the chain or the device deciding: the servers' 7 days.
const Duration holdMaxAge = Duration(days: 7);

/// How many payments one linked device may hold coins for at once. Past it, only a notice for a
/// coin the device does not hold yet is taken, so this wallet's coins are the bound.
const int maxOpenHoldsPerDevice = 16;

/// Epic's block time, for the heights a clock stands in for.
const Duration blockTime = Duration(minutes: 1);

/// The most change commitments a `send` notice names.
const int maxNoticeChange = 16;

/// This device's kernel lookups of one sweep: kernel excess → where the chain holds it, or
/// null when it does not. A kernel missing from the map was not asked about, or the node
/// could not be asked: nothing follows from it.
typedef KernelAnswers = Map<String, KernelLocation?>;

/// The chain's likely height at [t], [tip] being the height at [now], a block per [blockTime].
int heightAt(DateTime t, {required int tip, required DateTime now}) {
  final blocks = now.difference(t).inSeconds ~/ blockTime.inSeconds;
  return max(0, tip - max(0, blocks));
}

/// The lowest height to look [h]'s kernel up from: below the block it was made in, with room
/// for a clock that runs ahead and for blocks slower than a minute (a quarter of the time since,
/// a day at least). A kernel below the floor would read as absent, so it errs low. With neither
/// when it was made nor the height it was posted at known (a notice read here long after, a
/// hold an older version stored), only the time it reached this device is known, which may be
/// days after the block: the lookup then starts at the first block.
int kernelFloor(HeldPayment h, {required int tip, required DateTime now}) {
  if (h.createdAt == null && h.postedHeight == null) return 1;
  final made = h.createdAt ?? h.lockedAt;
  final from = min(heightAt(made, tip: tip, now: now), h.postedHeight ?? tip);
  final lead = max(holdPostedBlocks, (now.difference(made).inSeconds ~/ blockTime.inSeconds) ~/ 4);
  return max(1, from - lead);
}

/// Whether this device should look [h]'s kernel up: it is known, and either the payment is
/// open or the chain confirmed it by its coins only, without a block.
bool kernelWanted(HeldPayment h) =>
    h.kernel != null && h.minedHeight == null && (h.state.holds || h.state == HoldState.spent);

/// The hold a `send` notice from [deviceId] makes, or null when this wallet holds none of its
/// [inputs] (then nothing is held). [own] is this wallet's unspent and locked commitments.
HeldPayment? holdFromSend({
  required String deviceId,
  required String deviceName,
  required Map<String, Object?> body,
  required Set<String> own,
  required DateTime now,
}) {
  // Each coin once: a coin named twice must not count twice against the amount.
  final inputs = {
    for (final c in body['inputs'] as List)
      if (own.contains(c)) c as String,
  }.toList();
  if (inputs.isEmpty) return null;
  final created = body['createdAt'] as int?;
  // Its change, when the notice names it: only commitments, and a few.
  final change = [
    for (final c in (body['change'] is List ? body['change'] as List : const []))
      if (c is String && _commitment.hasMatch(c)) c,
  ].take(maxNoticeChange).toList();
  return HeldPayment(
    deviceId: deviceId,
    deviceName: deviceName,
    slateId: body['slateId'] as String,
    commitments: inputs,
    amount: BigInt.parse(body['amount'] as String),
    fee: body['fee'] == null ? null : BigInt.parse(body['fee'] as String),
    lockedAt: now,
    txId: body['txId'] as int?,
    // Shown in history as they are: plain text only, as for any text from outside.
    counterparty: _plain(body['counterparty']),
    method: body['method'] as String?,
    message: _plain(body['message']),
    cutoffHeight: body['cutoffHeight'] as int?,
    createdAt: created == null ? null : DateTime.fromMillisecondsSinceEpoch(created * 1000),
    change: change,
    epic1Via: Epic1Via.values.asNameMap()[body['epic1']],
  );
}

final _commitment = RegExp(r'^0[89][0-9a-f]{64}$');

String? _plain(Object? text) => text == null ? null : cleanUntrustedText(text as String);

/// Whether the chain shows any of [h]'s coins spent.
bool holdSpent(HeldPayment h, Set<String> spent) => h.commitments.any(spent.contains);

/// Whether a device whose payments are [mine] may hold [coins] by notice: never one the user
/// released from it by hand, and past [maxOpenHoldsPerDevice] only with a coin it does not hold.
bool mayHold(List<String> coins, Iterable<HeldPayment> mine) {
  final open = mine.where((h) => h.state.holds);
  return !mine.any((h) => h.state == HoldState.byHand && h.commitments.any(coins.contains)) &&
      (open.length < maxOpenHoldsPerDevice || !coins.every({for (final h in open) ...h.commitments}.contains));
}

/// [spent] without the coins this device's own payments spent ([own]) or a payment newer than
/// [h] holds too: a coin freed when a payment ended is usually taken by the next one, and once
/// spent it is that one's payment, not [h]'s.
Set<String> spentFor(HeldPayment h, List<HeldPayment> holds, Set<String> spent, {Set<String> own = const {}}) {
  final later = {
    ...own,
    for (final o in holds)
      if (!identical(o, h) && o.lockedAt.isAfter(h.lockedAt)) ...o.commitments,
  };
  return later.isEmpty ? spent : spent.difference(later);
}

/// [h] after a `status` notice [state] at [height]. [spent]: commitments the chain shows spent.
/// A `posted` without its height is taken at [tip], this device's height when it came. [again]:
/// whether a payment the clock freed may hold its coins again ([mayHold]).
HeldPayment applyStatus(
  HeldPayment h,
  String state, {
  int? height,
  String? kernel,
  String? why,
  int? tip,
  bool again = true,
  required Set<String> spent,
  required DateTime now,
}) {
  if (h.state == HoldState.spent) return h;
  if (!h.state.holds) {
    if (state != 'finalized' && state != 'posted') return h;
    // Freed by the clock alone, and signed after all: held again. Ended by its device or released
    // by the user: details only, the coins stay free until the chain decides.
    final byClock = h.state == HoldState.expired || h.state == HoldState.timedOut;
    final signed = state == 'posted' || (kernel ?? h.kernel) != null;
    if (!byClock || !signed || !again) return h.copyWith(kernel: kernel, postedHeight: height);
  }
  switch (state) {
    case 'finalized':
      return h.copyWith(state: h.state.holds ? null : HoldState.held, kernel: kernel, changedAt: now);
    case 'posted':
      return h.copyWith(state: HoldState.posted, postedHeight: height ?? h.postedHeight ?? tip, kernel: kernel, changedAt: now);
    default:
      if (holdSpent(h, spent)) return h.copyWith(state: HoldState.spent, changedAt: now);
      return h.copyWith(state: HoldState.released, reason: state, why: state == 'failed' ? why : null, changedAt: now);
  }
}

/// [holds] after the chain and the clock: spent ones become history, the fallbacks free the
/// rest. [tip] is the chain height (null: unknown, height rules wait); [kernels] this sweep's
/// kernel lookups. Coins spent by this device's own payments ([own]) or that a newer payment
/// holds too are that payment's ([spentFor]).
List<HeldPayment> sweepHolds(
  List<HeldPayment> holds, {
  required Set<String> spent,
  Set<String> own = const {},
  required int? tip,
  required DateTime now,
  KernelAnswers kernels = const {},
}) => [
  for (final h in holds)
    // Still held while a newer payment spent its coins, its own kernel not found: its device
    // cancelled it and used them again.
    if (h.state.holds && holdSpent(h, spent) && !holdSpent(h, spentFor(h, holds, spent, own: own)) && kernels[h.kernel] == null)
      h.copyWith(state: HoldState.released, reason: replacedReason, changedAt: now)
    else
      sweepHold(h, spent: spentFor(h, holds, spent, own: own), tip: tip, now: now, kernels: kernels),
];

HeldPayment sweepHold(
  HeldPayment h, {
  required Set<String> spent,
  required int? tip,
  required DateTime now,
  KernelAnswers kernels = const {},
}) {
  final kernel = h.kernel;
  final asked = kernel != null && kernels.containsKey(kernel);
  final mined = asked ? kernels[kernel] : null;
  // Its kernel is on chain: the payment is, at that block, whatever was said or done here.
  if (mined != null) {
    if (h.state == HoldState.spent && h.minedHeight == mined.height) return h;
    return h.copyWith(state: HoldState.spent, minedHeight: mined.height, changedAt: h.state == HoldState.spent ? null : now);
  }
  // Its coins are spent and its kernel is not on chain: another payment spent them.
  if (asked && h.minedHeight == null && (h.state == HoldState.spent || holdSpent(h, spent))) {
    return h.copyWith(state: HoldState.released, reason: replacedReason, changedAt: now);
  }
  if (h.state == HoldState.spent || h.replaced) return h;
  // The chain confirms from held or released alike: coins freed here and then spent are still
  // that device's payment.
  if (holdSpent(h, spent)) return h.copyWith(state: HoldState.spent, changedAt: now);
  // Signed: it can be mined past its cutoff, so only the chain, its device or a release by hand
  // ends it.
  if (!h.state.holds || h.state == HoldState.posted || kernel != null) return h;
  final cutoff = h.cutoffHeight;
  if (tip != null && cutoff != null && tip > cutoff + holdCutoffMargin) {
    return h.copyWith(state: HoldState.expired, changedAt: now);
  }
  if (now.difference(h.lockedAt) >= holdMaxAge) return h.copyWith(state: HoldState.timedOut, changedAt: now);
  return h;
}

/// [holds] once [deviceId] is removed: its held coins are spent (the chain says so, [spentFor])
/// or freed.
List<HeldPayment> unlinkHolds(
  List<HeldPayment> holds,
  String deviceId, {
  required Set<String> spent,
  Set<String> own = const {},
  required DateTime now,
}) => [
  for (final h in holds)
    if (h.deviceId != deviceId || !h.state.holds)
      h
    else
      h.copyWith(state: holdSpent(h, spentFor(h, holds, spent, own: own)) ? HoldState.spent : HoldState.unlinked, changedAt: now),
];

/// [h] released by hand on this device. Only held coins change.
HeldPayment releaseByHand(HeldPayment h, DateTime now) => h.state.holds ? h.copyWith(state: HoldState.byHand, changedAt: now) : h;

/// How long a freed or spent hold is kept before it is forgotten (spent ones stay as history).
const Duration holdForgetAfter = Duration(days: 30);

/// [holds] without freed ones older than [holdForgetAfter].
List<HeldPayment> pruneHolds(List<HeldPayment> holds, DateTime now) => [
  for (final h in holds)
    if (!h.state.freed || now.difference(h.changedAt ?? h.lockedAt) < holdForgetAfter) h,
];
