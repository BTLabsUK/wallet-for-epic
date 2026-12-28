// SPDX-License-Identifier: Apache-2.0
/// The desktop's quiet line while an in-person answer goes through an Epicbox server, and its
/// details dialog with "Cancel online reply". The words and steps are the phone's
/// (ui/in_person/in_person_online.dart).
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../cancel_final.dart' show CancelResult;
import '../../../epic1.dart' show InPersonAnswerMade;
import '../../../errors.dart' show cancelFailedText;
import '../../../help/help_content.dart' show HelpAnchor;
import '../../../trust_ids.dart';
import '../../../ui/in_person/checkout_words.dart' show checkoutRouteRefusalWords;
import '../../../ui/in_person/in_person_logic.dart';
import '../../../ui/in_person/in_person_online.dart'
    show cancelInPersonAsked, inPersonEndText, inPersonOnlineCancellable, inPersonOnlineDot, inPersonOnlineLineText, inPersonOnlineStepText;
import '../../../ui/status.dart' show StatusDot;
import '../../app/payment_outcome.dart';
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import '../wallet/tx_detail.dart' show confirmDeskRecover;

/// The status line, for tests.
const Key deskInPersonOnlineKey = ValueKey('desk-ip-online');

/// The dialog's "Cancel online reply", for tests.
const Key deskInPersonOnlineCancelKey = ValueKey('desk-ip-online-cancel');

/// The dialog's step value, for tests.
const Key deskInPersonOnlineStepKey = ValueKey('desk-ip-online-step');

/// Recover coins of a payment whose answer was refused or is posted no more, for tests.
const Key deskCheckoutRecoverKey = ValueKey('desk-checkout-recover');

/// The desktop state of [step]'s dot.
EState deskInPersonOnlineState(InPersonOnlineStep step) => switch (inPersonOnlineDot(step)) {
  StatusDot.busy => EState.active,
  StatusDot.ok => EState.ok,
  StatusDot.warn => EState.warn,
  StatusDot.bad => EState.risk,
  StatusDot.off => EState.off,
};

/// Tells how the payment [made] ended, its dialog gone: [post] is how its answer went, null when
/// there was no way to send one.
void tellInPersonPaid(DeskPaymentOutcome outcome, InPersonAnswerMade made, InPersonAnswerPost? post) {
  if (post != null && post.ended != null) {
    if (post.ended == InPersonEnd.paid) return outcome.sent(txId: made.txId);
    outcome.tell((l) => (title: inPersonEndText(l, post), text: null, tone: ETone.warn), txId: made.txId);
  } else if (post?.refusal case final refusal?) {
    outcome.tell((l) => (title: l.deskCoRefusedTitle, text: checkoutRouteRefusalWords(l, refusal.reason), tone: ETone.risk), txId: made.txId);
  } else if (post?.checkCode != null) {
    outcome.sent(txId: made.txId);
  } else {
    outcome.tell((l) => (title: l.deskInvPayerNotDeliveredToast, text: l.deskPaySentBody, tone: ETone.risk), txId: made.txId);
  }
}

/// Cancel payment and Recover coins ([cancelInPersonAsked]). Activity and the linked devices see
/// the change at once.
Future<CancelResult?> cancelDeskInPerson(BuildContext context, WidgetRef ref, int txId) async {
  final n = ref.read(deskProvider.notifier);
  // Read from the wallet: the rows shown may not hold the payment yet.
  final tx = (await ref.read(deskApiProvider).transactions()).where((t) => t.id == txId).firstOrNull;
  if (!context.mounted) return null;
  return cancelInPersonAsked(
    context.l10n,
    tx == null ? null : (needsSpendBack: tx.needsSpendBack, recoverable: tx.recoverable, recovery: tx.recovery),
    tell: (why) => showEToast(context, why, tone: ETone.info),
    cancel: () => n.cancelTx(txId),
    confirmSpendBack: () async => await confirmDeskRecover(context, ref, txId, anchor: HelpAnchor.requests) && context.mounted,
    spendBack: () => n.recoverTx(txId),
  );
}

/// An answer posted no more: what became of its payment, with Recover coins while that can still
/// end it.
class DeskInPersonEndedDialog extends StatelessWidget {
  const DeskInPersonEndedDialog({super.key, required this.title, required this.post});

  final String title;
  final InPersonAnswerPost post;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final close = post.cancelling ? null : () => Navigator.of(context).pop();
    return EDialog(
      title: title,
      tone: post.ended == InPersonEnd.paid ? ETone.ok : ETone.neutral,
      icon: switch (post.ended!) {
        InPersonEnd.paid => EIcons.check,
        InPersonEnd.cancelled => EIcons.cancel,
        InPersonEnd.open || InPersonEnd.unknown => EIcons.info,
      },
      description: inPersonEndText(l, post),
      dismissible: false,
      body: post.cancelFailed
          ? ENotice(tone: ETone.risk, icon: EIcons.error, title: cancelFailedText(l, post.cancelRefusal, l.deskCoCancelFailed))
          : null,
      actions: [
        if (post.canRecover)
          EButton(
            key: deskCheckoutRecoverKey,
            semanticsId: TrustIds.payCancel,
            label: l.txDetailsRecoverCoins,
            busy: post.cancelling,
            onPressed: post.cancelling ? null : post.cancelPayment,
          ),
        EButton.primary(semanticsId: TrustIds.txIpDone, label: l.commonDone, onPressed: close),
      ],
    );
  }
}

/// One quiet line: the Epicbox glyph with its state dot and the step. A click opens
/// [showDeskInPersonOnlineDialog].
class DeskInPersonOnlineLine extends StatelessWidget {
  const DeskInPersonOnlineLine({super.key, required this.online});

  final InPersonOnline online;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ts = context.ts;
    final c = context.dc;
    return ListenableBuilder(
      listenable: online,
      builder: (context, _) {
        final text = inPersonOnlineLineText(l, online);
        void open() => showDeskInPersonOnlineDialog(context, online);
        return Semantics(
          key: deskInPersonOnlineKey,
          container: true,
          button: true,
          liveRegion: true,
          label: text,
          hint: l.deskIpOnlineDetails,
          excludeSemantics: true,
          onTap: open,
          child: Material(
            type: MaterialType.transparency,
            child: EInkWell(
              onTap: open,
              borderRadius: BorderRadius.circular(Rad.sm),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: Sp.x1, vertical: Sp.x1),
                child: Row(
                  children: [
                    EStatusGlyph(icon: EIcons.epicbox, state: deskInPersonOnlineState(online.step), label: text),
                    SizedBox(width: Sp.x2),
                    Expanded(child: Text(text, style: ts.bodyDim)),
                    SizedBox(width: Sp.x2),
                    Icon(EIcons.info, size: Ctl.iconSm, color: c.dim),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The details of [online]: the server, the step as it goes, the time left, and "Cancel online
/// reply" while it can still be cancelled.
Future<void> showDeskInPersonOnlineDialog(BuildContext context, InPersonOnline online) =>
    showEDialog<void>(context, builder: (_) => _OnlineDialog(online: online));

class _OnlineDialog extends ConsumerWidget {
  const _OnlineDialog({required this.online});

  final InPersonOnline online;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ts = context.ts;
    final tip = ref.watch(deskProvider.select((s) => s.status?.nodeHeight));
    return ListenableBuilder(
      listenable: online,
      builder: (context, _) {
        final step = online.step;
        final left = inPersonMinutesLeft(online.cutoff, tip == null ? null : BigInt.from(tip));
        final cancellable = inPersonOnlineCancellable(online);
        final answering = online is InPersonAnswerPost;
        return EDialog(
          title: l.deskIpOnlineTitle,
          icon: EIcons.epicbox,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              EFacts([
                (l.deskIpOnlineServer, Text(online.host, style: ts.body)),
                (
                  l.deskIpOnlineStatus,
                  Semantics(
                    liveRegion: true,
                    child: Row(
                      children: [
                        EStateDot(deskInPersonOnlineState(step)),
                        SizedBox(width: Sp.x2),
                        Expanded(child: Text(inPersonOnlineStepText(l, online), key: deskInPersonOnlineStepKey, style: ts.body)),
                      ],
                    ),
                  ),
                ),
                (l.deskIpOnlineTimeLeft, Text(left == null ? l.commonUnknown : l.deskIpOnlineMinutes(left), style: ts.body)),
              ]),
              if (cancellable) ...[
                SizedBox(height: Sp.x3),
                Text(answering ? l.deskIpOnlineCancelAnswer : l.deskIpOnlineCancelCode, style: ts.bodyDim),
              ],
            ],
          ),
          actions: [
            EButton(label: l.commonClose, onPressed: () => Navigator.of(context).pop()),
            if (cancellable)
              EButton(
                key: deskInPersonOnlineCancelKey,
                label: l.deskIpOnlineCancel,
                onPressed: () {
                  online.cancelOnline();
                  Navigator.of(context).pop();
                },
              ),
          ],
        );
      },
    );
  }
}
