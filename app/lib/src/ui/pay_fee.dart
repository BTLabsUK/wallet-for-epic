// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../cancel_final.dart' show neededFeeOf;
import '../errors.dart' show describeError;
import '../l10n.dart';
import '../providers.dart';
import '../send_amount_gate.dart';
import 'common.dart' show epicExact;
import 'fee_retry.dart';
import 'notices.dart';

export 'fee_retry.dart';

/// The fee of what a page or dialog pays, phone and desktop: an In Person code, an invoice, a
/// request file. The one it was read with; without it (no answer from the node, not enough to
/// spend) the fee is asked here, and again on Retry and when the node answers. Nothing is paid
/// until [payFee] is known, and it goes along as the most the payment may cost. A page whose
/// amount is typed calls [payAmountChanged].
mixin PayFee<W extends ConsumerStatefulWidget> on FeeRetry<W> {
  /// What is paid (zero while no amount is typed), and the fee it was read with, if any; both in
  /// nano EPIC.
  ({BigInt amount, BigInt? fee}) get toPay;

  /// In nano EPIC; null while it is not known.
  BigInt? get payFee {
    final (:amount, :fee) = toPay;
    return _known?.amount == amount ? _known!.fee : fee;
  }

  /// The fee found here, of its amount.
  ({BigInt amount, BigInt fee})? _known;

  /// It is being asked now, or once typing stops.
  bool get askingPayFee => _asking != null || (_typing?.isActive ?? false);
  BigInt? _asking;
  Timer? _typing;

  /// Why it could not be asked.
  Object? get payFeeError => payFee != null || askingPayFee ? null : _error;
  Object? _error;

  @override
  bool get canRetryFee => payFee == null && _asking == null && toPay.amount > BigInt.zero;

  @override
  void clearFeeError() => _error = null;

  /// Asks the wallet the fee of a payment of [amount].
  @protected
  Future<BigInt> readPayFee(BigInt amount) async {
    final session = ref.read(sessionProvider)!;
    return (await session.estimateFee(amount: amount, minimumConfirmations: ref.read(countedConfirmationsProvider))).fee;
  }

  /// The typed amount changed: its fee is asked once typing stops.
  void payAmountChanged() {
    _typing?.cancel();
    feeSettled();
    setState(() {
      _asking = null;
      _error = null;
    });
    if (canRetryFee) _typing = Timer(const Duration(milliseconds: 400), askPayFee);
  }

  @override
  void dispose() {
    _typing?.cancel();
    super.dispose();
  }

  /// Asks the fee the payment came without.
  Future<void> askPayFee() async {
    if (!canRetryFee) return;
    final amount = toPay.amount;
    setState(() {
      _asking = amount;
      _error = null;
    });
    try {
      final fee = await readPayFee(amount);
      // Another amount was typed since: that one has its own ask.
      if (!mounted || _asking != amount) return;
      feeSettled();
      setState(() {
        _asking = null;
        _known = (amount: amount, fee: fee);
      });
    } on Object catch (e) {
      if (!mounted || _asking != amount) return;
      setState(() {
        _asking = null;
        _error = e;
      });
      feeFailed(e, askPayFee);
    }
  }

  /// Shows the fee a payment needs that failed with [error] because the one shown was too low:
  /// the next press approves that one. Any other error changes nothing.
  void takeNeededFee(Object error) {
    final needed = neededFeeOf(error);
    if (needed != null && mounted) setState(() => _known = (amount: toPay.amount, fee: needed));
  }

  /// Whether the payment may go on to its approval, from the [spendable] balance.
  SendAmountGate payGate(int? spendable) => SendAmountGate.request(amount: toPay.amount.toInt(), spendable: spendable, fee: payFee?.toInt());
}

/// The phone's words for [PayFee].
extension PhonePayFee on PayFee {
  String payFeeText(AppLocalizations l) {
    final fee = payFee;
    if (fee != null) return epicExact(l, fee);
    return askingPayFee ? '…' : '—'; // l10n-ok
  }

  /// Why the fee is not known, with Retry; null while it is known or asked.
  Widget? payFeeNotice(AppLocalizations l) {
    final error = payFeeError;
    if (error == null) return null;
    return InlineNotice(
      key: const ValueKey('pay-fee-unknown'),
      level: NoticeLevel.warning,
      text: describeError(l, error),
      actions: [TextButton(key: const ValueKey('pay-fee-retry'), onPressed: askPayFee, child: Text(l.commonRetry))],
    );
  }
}
