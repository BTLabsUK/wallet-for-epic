// SPDX-License-Identifier: Apache-2.0
/// The quiet line beside every Cancel (and Withdraw) button on the desktop: what cancelling does
/// in this one case, and "How cancelling works", which opens Settings › Help › "Cancelling a
/// payment" at the matching heading. The phone's twin is `ui/cancel_note.dart` and
/// `ui/cancel_dialog.dart`.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../cancel_final.dart' show CancelResult;
import '../../../errors.dart' show cancelAnswerText, cancelToneOf;
import '../../../help/help_content.dart';
import '../../../wallet/wallet_notice.dart' show NoticeTone;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import '../settings/help_pairing.dart' show HelpAt;

/// The info icon the cancel confirmations had beside the fee line; kept for
/// callers, nothing draws it any more.
const Key deskCancelFeeHintKey = ValueKey('desk-cancel-fee-hint');

/// [text] (none for a link alone) then the Help link for [anchor] ([HelpAnchor]). [inDialog]
/// closes the dialog first, as the Help page opens under it otherwise.
class DeskCancelNote extends ConsumerWidget {
  const DeskCancelNote({super.key, this.text, required this.anchor, this.style, this.inDialog = false, this.alignment = WrapAlignment.start});

  final String? text;
  final String anchor;
  final TextStyle? style;
  final bool inDialog;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final base = style ?? context.ts.small.copyWith(color: context.dc.faint);
    return Wrap(
      alignment: alignment,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: Sp.x2,
      children: [
        if (text case final text?) Text(text, style: base),
        DeskCancelHelpLink(anchor: anchor, inDialog: inDialog),
      ],
    );
  }
}

/// "How cancelling works": opens Help › Cancelling a payment at [anchor].
class DeskCancelHelpLink extends ConsumerWidget {
  const DeskCancelHelpLink({super.key, required this.anchor, this.inDialog = false});

  final String anchor;
  final bool inDialog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ELink(
      label: context.l10n.cancelMoreInHelp,
      onPressed: () {
        if (inDialog) Navigator.of(context).pop();
        ref.read(deskNavProvider.notifier).go(DeskRoute.settingsHelp, HelpAt.topic(HelpId.cancel, anchor: anchor));
      },
    );
  }
}

/// The toast for a Cancel answer each desktop page shows the same way ([cancelAnswerText]):
/// already cancelled, spent elsewhere, the node's refusals, a spend back started. Nothing for
/// [CancelResult.keptOpen]. Calm tones; a node that did not answer is a warning.
void showCancelAnswerToast(BuildContext context, CancelResult result) {
  final text = cancelAnswerText(context.l10n, result);
  if (text == null) return;
  showEToast(context, text, tone: switch (cancelToneOf(result)) {
    NoticeTone.success => ETone.ok,
    NoticeTone.warning => ETone.warn,
    NoticeTone.neutral => ETone.info,
  });
}
