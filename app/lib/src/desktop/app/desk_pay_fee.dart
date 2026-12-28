// SPDX-License-Identifier: Apache-2.0
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/pay_fee.dart' show PayFee;
import '../data/desk_errors.dart' show deskErrorText;
import '../desk_l10n.dart';
import '../widgets/kit.dart';
import 'desk_fee_retry.dart';

export '../../ui/pay_fee.dart' show PayFee;
export 'desk_fee_retry.dart';

/// [PayFee] on the desktop: its wallet, words and widgets.
mixin DeskPayFee<W extends ConsumerStatefulWidget> on DeskFeeRetry<W>, PayFee<W> {
  @override
  Future<BigInt> readPayFee(BigInt amount) async => BigInt.from(await ref.read(deskApiProvider).estimateFee(amount.toInt()));

  /// The fee's value: a spinner while it is asked, "—" when it could not be.
  Widget payFeeValue(String Function(BigInt fee) text) {
    final fee = payFee;
    if (fee != null) return Text(text(fee), style: context.ts.body);
    if (askingPayFee) return Align(alignment: AlignmentDirectional.centerStart, child: ESpinner(size: 16.u));
    return Text('—', style: context.ts.bodyDim); // l10n-ok
  }

  /// Why the fee is not known, with Retry; null while it is known or asked.
  Widget? payFeeNotice() {
    final l = context.l10n;
    final error = payFeeError;
    if (error == null) return null;
    return ENotice(
      key: const ValueKey('desk-pay-fee-unknown'),
      tone: ETone.warn,
      icon: EIcons.alert,
      title: deskErrorText(error, l),
      actions: [EButton(key: const ValueKey('desk-pay-fee-retry'), label: l.commonRetry, size: EBtnSize.inline, onPressed: askPayFee)],
    );
  }
}
