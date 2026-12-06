// SPDX-License-Identifier: Apache-2.0
/// The phone's cancel confirmations. The
/// rule: cancelling is mostly a beginner's move, so the view is one calm sentence and clear
/// buttons named by what they do; the rest sits behind the "How cancelling works" link.
///
/// One shape, [showPlainCancel]: Keep and the one cancel. A payment the other side could still
/// finish (an invoice this wallet paid, a send whose copy may be out) asks with it too, titled
/// Recover coins and with the network fee on a line of its own.
library;

import 'package:material_ui/material_ui.dart';

import '../amount.dart' show epicFor;
import '../cancel_final.dart' show recoveryFeeOf;
import '../l10n.dart';
import '../models.dart' show TxEntry;
import '../text_join.dart' show keepNumbersWithUnits;
import '../wallet_service.dart' show WalletSession;
import 'app_dialog.dart';
import 'cancel_note.dart';

export '../cancel_choice.dart';

/// The tile of every cancel confirmation (the desktop's EIcons.cancel).
const IconData cancelDialogIcon = Icons.block;

/// The two buttons (tests, the tour): the cancel, the dismiss.
const Key cancelForSureKey = ValueKey('cancel-for-sure');
const Key cancelKeepKey = ValueKey('cancel-keep');

/// Keep / the one cancel. True when
/// the user cancels. [note] is one short line under [body] (Recover coins: its network fee).
Future<bool> showPlainCancel(
  BuildContext context, {
  required String title,
  required String body,
  required String anchor,
  required String keepLabel,
  required String cancelLabel,
  String? note,
}) async {
  final confirmed = await showAppDialog<bool>(
    context,
    builder: (context) {
      final theme = Theme.of(context);
      final style = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
      final text = CancelNote(text: body, anchor: anchor, style: style);
      return AppDialog(
        title: title,
        icon: cancelDialogIcon,
        body: note == null
            ? text
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [text, const SizedBox(height: 12), Text(note, style: style)],
              ),
        // One destructive look: the cancelling choice in the outlined risk style, Keep the
        // shared outlined secondary.
        actions: [
          DialogButton.secondary(key: cancelKeepKey, label: keepLabel, onPressed: () => Navigator.pop(context, false)),
          DialogButton.risk(key: cancelForSureKey, label: cancelLabel, onPressed: () => Navigator.pop(context, true)),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// Recover coins? for [tx], with the core's fee ([recoveryFeeOf]) on a line of its own: the one
/// confirmation before a spend back, on the details and in the checkout. Without [tx] (a
/// checkout payment the list does not hold yet) it asks with no fee line. True when the user
/// recovers.
Future<bool> confirmRecoverCoins(BuildContext context, WalletSession? session, TxEntry? tx, {required String anchor}) async {
  final fee = session == null || tx == null ? null : await recoveryFeeOf(session, tx);
  if (!context.mounted) return false;
  final l = context.l10n;
  final yes = await showPlainCancel(
    context,
    title: l.txDetailsRecoverTitle,
    body: l.txDetailsRecoverBody,
    anchor: anchor,
    keepLabel: l.mailboxKeepWaiting,
    cancelLabel: l.txDetailsRecoverCoins,
    note: fee == null ? null : keepNumbersWithUnits(l.txDetailsRecoverFee(epicFor(l, fee))),
  );
  return yes && context.mounted;
}
