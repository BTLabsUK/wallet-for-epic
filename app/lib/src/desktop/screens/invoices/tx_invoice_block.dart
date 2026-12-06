// SPDX-License-Identifier: Apache-2.0
/// The Invoice block of a transaction's details: the request or the
/// invoice behind an invoice-flow transaction, where it stands, and its actions.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../desk_l10n.dart';
import '../../data/invoice_state.dart';
import '../../widgets/kit.dart';
import 'invoice_actions.dart';
import 'invoice_parts.dart';
import 'issue_tab.dart' show requestStateText;
import 'issuer_actions.dart';

/// Scan answer on a waiting request for anyone.
const Key deskTxScanReplyKey = ValueKey('desk-tx-scan-reply');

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
    final String text;
    final List<Widget> actions;
    if (r != null) {
      text = requestStateText(l, r).$1;
      actions = [
        // A request for anyone is finished by the payer's answer: read it again here until
        // the request is paid, withdrawn or expired.
        if (r.state == RequestState.waiting && r.byFile)
          InvButton(
            key: deskTxScanReplyKey,
            label: l.qrScanReply,
            kind: EBtnKind.primary,
            width: InvW.md,
            onPressed: () => scanRequestReply(context, ref),
          ),
        if (r.state == RequestState.waiting)
          InvButton(label: l.deskInvIssuerWithdraw, kind: EBtnKind.danger, width: InvW.md, onPressed: () => showWithdrawRequest(context, ref, r)),
        if (r.state == RequestState.notPosted)
          InvButton(label: l.deskInvIssuerRepost, kind: EBtnKind.primary, width: InvW.md, onPressed: () => repostRequestPayment(context, ref, r)),
      ];
    } else {
      final inv = i!;
      final who = inv.nameIn(l);
      text = switch (inv.state) {
        PayState.notDelivered => l.invoiceDetailsReplyFailed(who),
        // The service's report that it posted is its word; the network's comes from the core.
        PayState.delivered => inv.servicePosted ? l.invoiceDetailsPosted(who) : l.invoiceDetailsReplied(who),
        PayState.stalled => inv.servicePosted ? l.invoiceDetailsPostedStalled(who) : l.deskInvPayerStalledText,
        // Taken by the node, no block yet; in a block, the confirming words below.
        PayState.posted => l.invoiceDetailsOnNetwork(who),
        PayState.completed => l.invoiceDetailsConfirmed(who),
        PayState.withdrawnAfterPay => l.invoiceDetailsWithdrawn(who),
        // Cancelled with its coins unspent: the requester can still post it (the phone's words).
        PayState.cancelled when inv.cancelNotFinal => l.cancelStoppedWaitingText,
        _ => payStateWord(context, inv, deskMinConfirmations(ref)).$1,
      };
      actions = [
        if (inv.state == PayState.notDelivered)
          InvButton(label: l.invoiceRetry, kind: EBtnKind.primary, width: InvW.md, onPressed: () => retryInvoicePayment(context, ref, inv)),
        // Delivered but never posted: the stored reply goes again.
        if (inv.state == PayState.delivered || inv.state == PayState.stalled)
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
              Expanded(child: Text(l.deskInvActBlock, style: ts.label)),
              if (r != null) RequestStateTag(r) else PayStateTag(i!),
            ],
          ),
          SizedBox(height: Sp.x3),
          Text(text, style: ts.body),
          if (i?.state == PayState.delivered && !i!.servicePosted) ...[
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
              ELink(label: l.deskInvActOpen, onPressed: () => ref.read(deskNavProvider.notifier).go(DeskRoute.invoices, slate)),
            ],
          ),
        ],
      ),
    );
  }
}
