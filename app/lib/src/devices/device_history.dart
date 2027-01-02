// SPDX-License-Identifier: Apache-2.0
/// The other devices' payments in this wallet's history: "Sent from `<device>`", one row per
/// payment, as the chain shows it.
///
/// A payment another device is making shows as a pending row from its `send` notice. What the
/// chain shows of it joins that row, whatever this device's chain check made of it:
/// - LEPIC's row of [TxOrigin.otherWallet] whose `spentCommits` include its coins (its spend);
/// - an output the chain check took for a receive by another wallet when it is the payment's
///   change: one its notice named, one with its kernel, or, for a notice that named none, the
///   one worth what the spend leaves after the amount and the fee. A scan that saw the block
///   before the refresh saw the coins go, or a spend outside the scan's window, splits a
///   payment in two that way;
/// - its kernel's block, once this device found it ([HeldPayment.minedHeight]).
/// The row then confirms with the chain: waiting for a block, confirming, confirmed. A payment
/// that ended without spending its coins stays as a cancelled row that says how (released here,
/// cancelled, replaced, failed or expired on the device) until the chain decides: a payment
/// whose cancel came too late comes back as the same row, confirmed. One whose coins another
/// payment spent ([HeldPayment.replaced]) never takes the chain's row of those coins.
///
/// Coins the linked device received reach this wallet as a chain-check row too. That row reads
/// "Received on `<device>`" only when the device said so: an output its `recv` notice named.
/// Anything else that is no payment's change reads "Received on another device".
///
/// A row no notice explains is asked about ([DeviceService]): the linked device answers with
/// its notice, and the row joins its payment, or says the coins are none of its payments. Only
/// then is the row a third install's ([TxEntry.thirdInstall]); until then nothing says so. A payment both devices answered (one
/// address, one relay) shows once: this device's own answer is left out once the chain shows
/// the linked device's ([answersTakenThere]).
///
/// Before the chain shows it, a receive the linked device told about with its amount
/// ([DeviceBook.heard]) shows as a pending "Received on `<device>`" row with the payer's
/// message ([heardRow]). That row is only an update: it never enters a balance or a total and
/// nothing of it is written to the wallet's log. It goes once the chain check shows its outputs
/// (the chain's row takes its place), once this wallet has a row of the same payment, and once
/// the device ends it or it waits past the cap ([HeardReceive.ended]).
library;

import '../models.dart';
import 'device_model.dart';

/// The key of the pending row for [h], before the chain shows it.
String deviceRowKey(HeldPayment h) => 'd:${h.deviceId}:${h.slateId}';

/// [rows] (this wallet's history, newest first) with the linked devices' payments of [book]
/// merged in, newest first.
List<TxEntry> mergeDeviceHistory(List<TxEntry> rows, DeviceBook book) {
  if (book.holds.isEmpty && book.devices.isEmpty && book.theirReceives.isEmpty) return foldMoves(rows);
  final taken = answersTakenThere(rows, book).toSet();
  final disowned = book.disowned.toSet();
  final linked = book.linked;
  // Each output the linked device received → the slate it answered.
  final theirOutputs = {
    for (final e in book.theirReceives.entries)
      for (final o in e.value) o: e.key,
  };
  // Held, ended without spending (by the device, by the fallbacks or by hand) and confirmed all
  // keep their row.
  final shown = [for (final h in book.holds) if (h.state.holds || h.state.freed || h.state == HoldState.spent) h];

  // The chain's spends: of the payments that held these coins (a coin freed by one is often
  // taken by the next), the one the chain confirmed, else the newest. The chain's word is
  // final, whatever this device did with the coins, unless another payment spent them.
  final spendOf = Map<HeldPayment, TxEntry>.identity();
  final folded = Set<TxEntry>.identity();
  for (final r in rows) {
    if (r.origin != TxOrigin.otherWallet || r.spentCommits.isEmpty) continue;
    final h =
        (book.holds.where((h) => !spendOf.containsKey(h) && !h.replaced && h.commitments.any(r.spentCommits.contains)).toList()
              ..sort((a, b) => (a.state == HoldState.spent) != (b.state == HoldState.spent) ? (a.state == HoldState.spent ? -1 : 1) : b.lockedAt.compareTo(a.lockedAt)))
            .firstOrNull;
    if (h == null) continue;
    spendOf[h] = r;
    folded.add(r);
  }

  // The payments' change the chain check listed as received: part of the payment's row.
  final changeOf = Map<HeldPayment, List<TxEntry>>.identity();
  for (final r in rows) {
    if (r.origin != TxOrigin.otherWallet || r.spentCommits.isNotEmpty || r.amountCredited <= BigInt.zero) continue;
    if (r.outputCommits.any(theirOutputs.containsKey)) continue;
    final h = book.holds.where((h) => !h.replaced && _isChange(r, h, spendOf[h])).firstOrNull;
    if (h == null) continue;
    (changeOf[h] ??= []).add(r);
    folded.add(r);
  }

  final out = <TxEntry>[];
  for (final r in rows) {
    if (folded.contains(r) || taken.contains(r)) continue;
    if (linked != null && r.origin == TxOrigin.otherWallet && r.spentCommits.isEmpty && r.amountCredited > BigInt.zero) {
      // Coins of this wallet the linked device received: the answers it told about. Nothing
      // else is its for sure.
      if (r.outputCommits.map((o) => theirOutputs[o]).nonNulls.firstOrNull case final slateId?) {
        out.add(r.withDeviceName(linked.name, message: book.theirMessages[slateId]));
        continue;
      }
    }
    if (linked != null && r.origin == TxOrigin.otherWallet && _disowned(r, disowned)) {
      out.add(r.withThirdInstall());
      continue;
    }
    out.add(r);
  }
  for (final h in shown) {
    out.add(deviceRow(h, _nameOf(book, h), chain: spendOf[h], change: changeOf[h] ?? const []));
  }
  if (linked != null && book.heard.isNotEmpty) {
    // One row per payment: none while this wallet's own rows have it, by its slate or its
    // outputs.
    // This wallet's own send of the same slate is no answer: its own epic1 link, paid here and
    // collected there ([foldMoves]).
    final slates = {for (final r in rows) if (!_outgoingKind(r)) ?r.slateId};
    final outputs = {for (final r in rows) ...r.outputCommits};
    for (final e in book.heard.entries) {
      final heard = e.value;
      final theirs = book.theirReceives[e.key] ?? const <String>[];
      if (heard.ended || heard.deviceId != linked.deviceId || theirs.isEmpty) continue;
      if (slates.contains(e.key) || theirs.any(outputs.contains)) continue;
      out.add(heardRow(heard, theirs, linked.name, message: book.theirMessages[e.key]));
    }
  }
  final moved = foldMoves(out, slateOfOutput: theirOutputs);
  moved.sort((a, b) => b.timeUnix.compareTo(a.timeUnix));
  return moved;
}

bool _outgoingKind(TxEntry r) => r.kind == TxKind.sent || r.kind == TxKind.sentCancelled;

/// [rows] with each payment from this wallet to itself as one row: its own epic1 link, paid by
/// one device and collected by the same or the linked one. Both sides carry the payment's slate:
/// - the paying side: this device's send, or the linked device's ([deviceRow]);
/// - the collecting side: this device's receive, or a row of the outputs the linked device's
///   `recv` named ([slateOfOutput]: output → slate), on chain or heard of.
/// The paying side's row stays, with the collected coins folded in, so the row moves only the
/// fee ([TxMove]). A send that ended, a receive that ended and a split or consolidation (one
/// row of LEPIC's own, transport `self`) stay as they are.
List<TxEntry> foldMoves(List<TxEntry> rows, {Map<String, String> slateOfOutput = const {}}) {
  String? slateOf(TxEntry r) => r.slateId ?? r.outputCommits.map((o) => slateOfOutput[o]).nonNulls.firstOrNull;
  final paying = <String, TxEntry>{};
  final collecting = <String, List<TxEntry>>{};
  for (final r in rows) {
    if (r.transport == 'self' || r.flow != TxFlow.payment || r.move != null) continue;
    if (r.kind == TxKind.sent && (r.origin == TxOrigin.thisWallet || r.origin == TxOrigin.linkedDevice)) {
      final slate = r.slateId;
      if (slate != null) paying[slate] = r;
    } else if (r.kind == TxKind.received &&
        (r.origin == TxOrigin.thisWallet || (r.origin == TxOrigin.otherWallet && r.deviceName != null && r.spentCommits.isEmpty))) {
      if (slateOf(r) case final slate?) (collecting[slate] ??= []).add(r);
    }
  }
  final folded = Set<TxEntry>.identity();
  final into = Map<TxEntry, TxEntry>.identity();
  for (final MapEntry(key: slate, value: pay) in paying.entries) {
    final sides = collecting[slate];
    if (sides == null) continue;
    final amount = sides.fold(BigInt.zero, (sum, r) => sum + r.amountCredited);
    final outputs = [...pay.outputCommits];
    for (final r in sides) {
      for (final o in r.outputCommits) {
        if (!outputs.contains(o)) outputs.add(o);
      }
    }
    // The side that collected it: this device, else the linked device that said so.
    final to = sides.where((r) => r.origin == TxOrigin.thisWallet).isNotEmpty ? null : sides.first.deviceName;
    final from = pay.origin == TxOrigin.linkedDevice ? pay.deviceName : null;
    into[pay] = pay.withMove(TxMove(amount: amount, from: from, to: to), credited: pay.amountCredited + amount, outputs: outputs);
    folded.addAll(sides);
  }
  if (into.isEmpty) return foldOtherWalletChange(rows);
  return foldOtherWalletChange([
    for (final r in rows)
      if (!folded.contains(r)) into[r] ?? r,
  ]);
}

/// Blocks between the leftover of another wallet's spend and the block the refresh that took
/// the spend saw: a leftover found that far below a spend is taken for its change.
const otherWalletChangeBlocks = 60;

/// Seconds between the two rows' records that also make a leftover the spend's change.
const otherWalletChangeSeconds = 900;

/// [rows] with each spend by another wallet with this recovery phrase as one row with its
/// change: a "received by another wallet" row the chain check recorded before the refresh that
/// took the spend saw the coins go, which LEPIC then left out of the spend's change. A receive
/// row is the change of the nearest spend at or above its block when it is no linked device's,
/// spends nothing, lies at most [otherWalletChangeBlocks] below the spend or was recorded within
/// [otherWalletChangeSeconds] of it, and the spend with it still sent more than it got back. The
/// spend's row keeps its key and shows what left the wallet; the receive's row goes.
List<TxEntry> foldOtherWalletChange(List<TxEntry> rows) {
  bool other(TxEntry r) => r.origin == TxOrigin.otherWallet && r.move == null && r.flow == TxFlow.payment;
  final spends = [
    for (final r in rows)
      if (other(r) && r.kind == TxKind.sent && r.deviceName == null && r.blockHeight != null) r,
  ];
  if (spends.isEmpty) return rows;
  final leftovers = [
    for (final r in rows)
      if (other(r) && r.kind == TxKind.received && r.deviceName == null && r.spentCommits.isEmpty && r.blockHeight != null) r,
  ];
  if (leftovers.isEmpty) return rows;
  // Lowest spend first: a leftover goes to the nearest spend at or above its block.
  spends.sort((a, b) => a.blockHeight!.compareTo(b.blockHeight!));
  final change = Map<TxEntry, List<TxEntry>>.identity();
  for (final r in leftovers) {
    final at = r.blockHeight!;
    for (final s in spends) {
      final spentAt = s.blockHeight!;
      if (spentAt < at || s.spentCommits.any(r.outputCommits.contains)) continue;
      final near = spentAt - at <= BigInt.from(otherWalletChangeBlocks) ||
          (s.createdAtUnix - r.createdAtUnix).abs() <= otherWalletChangeSeconds;
      if (near) (change[s] ??= []).add(r);
      break;
    }
  }
  final folded = Set<TxEntry>.identity();
  final into = Map<TxEntry, TxEntry>.identity();
  for (final MapEntry(key: s, value: sides) in change.entries) {
    final back = sides.fold(s.amountCredited, (sum, r) => sum + r.amountCredited);
    if (back >= s.amountDebited) continue;
    final outputs = [...s.outputCommits];
    for (final r in sides) {
      for (final o in r.outputCommits) {
        if (!outputs.contains(o)) outputs.add(o);
      }
    }
    into[s] = s.withReturned(credited: back, outputs: outputs);
    folded.addAll(sides);
  }
  if (into.isEmpty) return rows;
  return [
    for (final r in rows)
      if (!folded.contains(r)) into[r] ?? r,
  ];
}

/// Whether the linked device said the coins of [r], a row the chain check found, are none of its
/// payments ([DeviceBook.disowned]): the coins it spent, or for a receive, the ones it made.
bool _disowned(TxEntry r, Set<String> disowned) =>
    disowned.isNotEmpty && (r.spentCommits.isNotEmpty ? r.spentCommits : r.outputCommits).any(disowned.contains);

/// Whether [r], an output of this wallet the chain check found, is the change of [h], whose
/// spend the chain check listed as [spend] (or not yet): its notice named it, it has [h]'s
/// kernel, or, for a notice that named no change, it is worth exactly what the spend leaves
/// after the amount and the fee and is no newer than the spend.
bool _isChange(TxEntry r, HeldPayment h, TxEntry? spend) {
  final kernel = r.kernelExcess;
  if (kernel != null && kernel == h.kernel) return true;
  if (h.change.isNotEmpty) return r.outputCommits.any(h.change.contains);
  final fee = h.fee;
  if (spend == null || fee == null || spend.amountCredited > BigInt.zero) return false;
  final at = r.blockHeight;
  final spentAt = spend.blockHeight;
  if (at != null && spentAt != null && at > spentAt) return false;
  return r.amountCredited == spend.amountDebited - h.amount - fee;
}

/// This device's own answers to payments the linked device answered too, once the chain shows
/// the linked device's outputs for the same payment: the sender used that answer, so these never
/// confirm. They are left out of history and cancelled quietly ([DeviceService]).
List<TxEntry> answersTakenThere(List<TxEntry> rows, DeviceBook book) {
  if (book.theirReceives.isEmpty) return const [];
  final onChain = {
    for (final r in rows)
      if (r.origin == TxOrigin.otherWallet) ...r.outputCommits,
  };
  if (onChain.isEmpty) return const [];
  return [
    for (final r in rows)
      if (r.origin == TxOrigin.thisWallet && !r.confirmed && (r.kind == TxKind.received || r.kind == TxKind.receivedCancelled))
        if (book.theirReceives[r.slateId] case final theirs? when theirs.any(onChain.contains)) r,
  ];
}

/// The pending row of a receive the linked device [name] told about ([HeardReceive]), whose
/// outputs are [outputs]: received, waiting for its block, with the payer's [message]. Keyed by
/// its first output, a key the chain's row of it carries too, so a note written on it stays
/// with the payment.
TxEntry heardRow(HeardReceive heard, List<String> outputs, String name, {String? message}) {
  final at = heard.heardAt.millisecondsSinceEpoch ~/ 1000;
  return TxEntry(
    key: 'c:${outputs.first}',
    kind: TxKind.received,
    status: TxStatus.awaitingConfirmation,
    source: TxSource.wallet,
    createdAtUnix: at,
    timeUnix: at,
    confirmed: false,
    amountCredited: heard.amount,
    amountDebited: BigInt.zero,
    numInputs: 0,
    numOutputs: outputs.length,
    outputCommits: outputs,
    deviceName: name,
    messages: [if (message != null && message.isNotEmpty) SlateMessage(role: SlateRole.sender, text: message)],
    cancellable: false,
    repostable: false,
    recoverable: false,
    origin: TxOrigin.otherWallet,
  );
}

String _nameOf(DeviceBook book, HeldPayment h) => book.device(h.deviceId)?.name ?? h.deviceName ?? '';

/// The history row of [h] made on device [name]: what the chain shows of it ([chain], its
/// spend; [change], its change listed apart; its kernel's block) with the notice's details, or
/// a pending row from the notice alone.
TxEntry deviceRow(HeldPayment h, String name, {TxEntry? chain, List<TxEntry> change = const []}) {
  final made = (h.createdAt ?? h.lockedAt).millisecondsSinceEpoch ~/ 1000;
  final spent = h.amount + (h.fee ?? BigInt.zero);
  final message = h.message;
  // The change not in the spend's own row already.
  final apart = [
    for (final c in change)
      if (chain == null || !c.outputCommits.any(chain.outputCommits.contains)) c,
  ];
  final credit = apart.fold(BigInt.zero, (sum, c) => sum + c.amountCredited);
  // On chain: its spend, its change or its kernel shows, or its coins are spent.
  final onChain = chain != null || apart.isNotEmpty || h.minedHeight != null || h.state == HoldState.spent;
  final ending = onChain ? null : h.ending;
  final released = ending != null;
  // The block: its kernel's, else its change's (the spend's row is dated at the check that
  // found it).
  final heights = [for (final c in apart) ?c.blockHeight];
  final block = h.minedHeight != null
      ? BigInt.from(h.minedHeight!)
      : heights.isNotEmpty
      ? heights.reduce((a, b) => a < b ? a : b)
      : chain?.blockHeight;
  final status =
      chain?.status ??
      (onChain
          ? TxStatus.confirmed
          : released
          ? TxStatus.cancelled
          : h.state == HoldState.posted || h.kernel != null
          ? TxStatus.awaitingConfirmation
          : TxStatus.awaitingRecipient);
  return TxEntry(
    // One key from the first notice on, so the row stays the same row once the chain confirms it.
    key: deviceRowKey(h),
    slateId: h.slateId,
    kind: released ? TxKind.sentCancelled : TxKind.sent,
    status: status,
    source: TxSource.wallet,
    createdAtUnix: made,
    // As the other device orders it, when its notice said when the payment was made.
    timeUnix: h.createdAt != null ? made : chain?.timeUnix ?? apart.firstOrNull?.timeUnix ?? made,
    confirmed: status == TxStatus.confirmed,
    blockHeight: block,
    blockTimeUnix: chain?.blockTimeUnix ?? apart.firstOrNull?.blockTimeUnix,
    amountCredited: (chain?.amountCredited ?? BigInt.zero) + credit,
    amountDebited: chain?.amountDebited ?? spent + credit,
    fee: h.fee ?? chain?.fee,
    numInputs: chain?.numInputs ?? h.commitments.length,
    numOutputs: (chain?.numOutputs ?? 0) + apart.length,
    kernelExcess: chain?.kernelExcess ?? h.kernel,
    outputCommits: [...?chain?.outputCommits, for (final c in apart) ...c.outputCommits],
    counterparty: h.counterparty,
    deviceName: name,
    deviceEnding: ending,
    deviceWhy: ending == DeviceEnding.failed ? h.why : null,
    transport: h.method,
    epic1Via: h.epic1Via,
    note: chain?.note,
    label: chain?.label,
    manualFields: chain?.manualFields ?? const {},
    manualEditedAtUnix: chain?.manualEditedAtUnix,
    messages: [if (message != null && message.isNotEmpty) SlateMessage(role: SlateRole.sender, text: message)],
    cancellable: false,
    repostable: false,
    recoverable: false,
    origin: TxOrigin.linkedDevice,
    spentCommits: chain?.spentCommits ?? h.commitments,
  );
}
