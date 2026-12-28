// SPDX-License-Identifier: Apache-2.0
/// The Invoice block of a transaction's details: the request or the
/// invoice behind an invoice-flow transaction, where it stands, and its actions.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models.dart' show Epic1Via;
import '../../desk_l10n.dart';
import '../../data/invoice_state.dart';
import '../../widgets/kit.dart';
import '../../../ui/in_person/in_person_online.dart' show inPersonAnswerText;
import 'invoice_actions.dart';
import 'invoice_parts.dart';
import 'issue_tab.dart' show requestView;
import 'issuer_actions.dart';

class TxInvoiceBlock extends ConsumerWidget {
  const TxInvoiceBlock({super.key, required this.tx});

  final Tx tx;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final book = ref.watch(deskInvoicesProvider);
    if (!tx.isInvoice || book == null) return const SizedBox.shrink();
    final r = tx.incoming ? book.requestOfTx(tx.id) : null;
    final i = tx.incoming ? null : book.invoiceOfTx(tx.id);
    if (r == null && i == null) return const SizedBox.shrink();
    final slate = r?.slateId ?? i!.slateId;
    final String? text;
    final List<Widget> actions;
    // Paid In Person and not posted by the other side: this page alone sends the answer again.
    final inPerson = tx.epic1Via == Epic1Via.inPerson && const {PayState.sending, PayState.notDelivered, PayState.delivered, PayState.stalled}.contains(i?.state);
    if (r != null) {
      final view = requestView(context, ref, r, onScan: () => scanRequestReply(context, ref));
      text = view.text;
      actions = view.actions;
    } else {
      final inv = i!;
      text = switch (inv.state) {
        _ when inPerson => inPersonAnswerText(l, tx.delivery),
        // The page's own line under this block says it.
        PayState.recovering || PayState.recoverAgain => null,
        _ => paidInvoiceText(context, inv, deskMinConfirmations(ref)),
      };
      actions = [
        if (inv.state == PayState.notDelivered && !inPerson)
          InvButton(label: l.invoiceRetry, kind: EBtnKind.primary, width: InvW.md, onPressed: () => retryInvoicePayment(context, ref, inv)),
        // Delivered but never posted: the stored reply goes again.
        if (inPerson || (inv.state == PayState.delivered && !inv.servicePosted) || inv.state == PayState.stalled)
          InvButton(label: l.deskTxSendAgain, kind: EBtnKind.primary, width: InvW.md, onPressed: () => retryInvoicePayment(context, ref, inv)),
        // Cancel is the page's (tx_detail.dart), one per page.
      ];
    }
    return Container(
      margin: EdgeInsets.only(top: Sp.x4),
      padding: EdgeInsets.all(Sp.x4),
      decoration: c.well,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(r != null ? EIcons.request : EIcons.invoice, size: Ctl.iconSm, color: c.dim),
              SizedBox(width: Sp.x2),
              Expanded(child: Text(inPerson ? l.deskE1InPerson : l.deskInvActBlock, style: ts.label)),
              if (r != null) RequestStateTag(r) else if (!inPerson) PayStateTag(i!),
            ],
          ),
          if (text != null) ...[SizedBox(height: Sp.x3), Text(text, style: ts.body)],
          if (i?.state == PayState.delivered && !i!.servicePosted && !inPerson) ...[
            SizedBox(height: Sp.x2),
            Text(l.invoiceDetailsResendHelp(i.nameIn(l)), style: ts.small),
          ],
          // Billed by only with a name: an invoice by file or QR code names no one.
          if (i != null && (i.named || (i.message ?? '').isNotEmpty)) ...[
            SizedBox(height: Sp.x3),
            EFacts(labelWidth: 96.u, [
              if (i.named) (l.deskInvActBilledBy, Text(i.label)),
              if ((i.message ?? '').isNotEmpty) (l.invoiceOrderIdLabel, Text(cleanInvoiceText(i.message))),
            ]),
          ],
          SizedBox(height: Sp.x3),
          Wrap(
            spacing: Sp.x2,
            runSpacing: Sp.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...actions,
              // Opens the right tab with it selected: Issue for a request, Pay for an invoice
              // (under Paid when To pay no longer lists it).
              if (!inPerson) ELink(label: l.deskInvActOpen, onPressed: () => ref.read(deskNavProvider.notifier).go(DeskRoute.invoices, slate)),
            ],
          ),
        ],
      ),
    );
  }
}
