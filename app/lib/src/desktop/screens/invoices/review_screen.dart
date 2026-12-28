// SPDX-License-Identifier: Apache-2.0
/// Review invoice: one invoice to pay or decline. The only way
/// to [DeskInvoices.pay]. Owned by the payer part.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n.dart' show localDayMonth;
import '../../../trust_ids.dart';
import '../../desk_l10n.dart';
import '../../../ui/pairing/pairing_parts.dart' show SealedBadge, TrustBadge;
import '../../app/desk_pay_fee.dart';
import '../../data/invoice_state.dart';
import '../../data/pairing_state.dart';
import '../../widgets/kit.dart';
import 'invoice_parts.dart';
import 'invoices_screen.dart' show InvoicesScreen;
import 'pay_dialogs.dart';
import 'pay_tab.dart' show PayAmount;
import '../settings/settings_advanced.dart' show advancedHas, AdvancedFeature;

class InvoiceReviewScreen extends ConsumerWidget {
  const InvoiceReviewScreen({super.key, this.arg});

  /// The invoice's slate id.
  final Object? arg;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final book = ref.watch(deskInvoicesProvider);
    void back() => ref.read(deskNavProvider.notifier).go(DeskRoute.invoices, InvoicesTab.pay);
    final invoice = arg is String ? book?.invoice(arg! as String) : null;
    if (book == null) {
      return EPage(
        title: l.reqTitle,
        onBack: back,
        child: Padding(padding: EdgeInsets.symmetric(vertical: Sp.x10), child: const Center(child: ESpinner())),
      );
    }
    if (invoice == null) {
      return EPage(
        title: l.reqTitle,
        onBack: back,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ENotice(title: l.invoiceGone),
            SizedBox(height: Sp.x6),
            InvButton(label: l.deskInvPayerBack, width: InvW.md, size: EBtnSize.md, onPressed: back),
          ],
        ),
      );
    }
    // A wide window shows it beside the list it came from (the list's side pane).
    if (MediaQuery.sizeOf(context).width >= Bp.desktop && book.waiting.any((w) => w.slateId == invoice.slateId)) {
      return InvoicesScreen(arg: invoice.slateId);
    }
    return EPage(
      title: l.reqTitle,
      onBack: back,
      child: InvoiceReview(key: ValueKey(invoice.slateId), invoice: invoice, book: book, onBack: back),
    );
  }
}

/// One invoice to pay or decline: in the Invoices list's side pane on a wide window
/// ([PayTab]), on a page of its own on a narrow one. Approve waits for the fee ([DeskPayFee]).
/// Keyed by the invoice's slate id: the fee asked here is that invoice's.
class InvoiceReview extends ConsumerStatefulWidget {
  const InvoiceReview({super.key, required this.invoice, required this.book, required this.onBack, this.pane = false});

  /// In the Invoices list's side pane: the buttons under the amount, as the canvas has them.
  final bool pane;

  final IncomingInvoice invoice;
  final InvoiceBook book;
  final VoidCallback onBack;

  @override
  ConsumerState<InvoiceReview> createState() => _InvoiceReviewState();
}

class _InvoiceReviewState extends ConsumerState<InvoiceReview> with FeeRetry<InvoiceReview>, DeskFeeRetry<InvoiceReview>, PayFee<InvoiceReview>, DeskPayFee<InvoiceReview>, _ReviewPage<InvoiceReview> {
  @override
  ({BigInt amount, BigInt? fee}) get toPay =>
      (amount: BigInt.from(widget.invoice.amount), fee: widget.invoice.feeKnown ? BigInt.from(widget.invoice.fee) : null);

  bool get _open => _stands == null && widget.invoice.state == PayState.waiting && widget.invoice.expiresAt.isAfter(widget.book.now);

  @override
  void initState() {
    super.initState();
    if (_open) unawaited(askPayFee());
  }

  /// "3 h 10 min" or "25 min".
  String _ago(BuildContext context, Duration d) {
    final l = context.l10n;
    if (d.inHours < 1) return l.deskInvPayerAgoMinutes(d.inMinutes);
    return d.inMinutes % 60 == 0 ? l.deskInvPayerAgoHoursOnly(d.inHours) : l.deskInvPayerAgoHours(d.inHours, d.inMinutes % 60);
  }

  @override
  Widget build(BuildContext context) {
    listenFeeRetry();
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final (book, pane, onBack) = (widget.book, widget.pane, widget.onBack);
    final fee = payFee;
    final i = fee == null ? widget.invoice : widget.invoice.copyWith(fee: fee.toInt());
    final balance = ref.watch(deskProvider.select((s) => s.balance));
    final nodeDown = ref.watch(deskProvider.select(_nodeNotReady));
    final spendable = balance?.spendable;
    final open = _open;
    // The book may still have it as waiting: what Approve ended with says more.
    final unclear = _stands != null && i.state == PayState.waiting;
    final gate = payGate(spendable);
    final short = open && spendable != null && gate.notEnough;
    final same = open ? book.samePaidBefore(i) : null;
    final pairing = i.pairingId == null ? null : ref.watch(deskPairingByIdProvider(i.pairingId!));
    final message = cleanInvoiceText(i.message);

    // Why the invoice cannot be paid from here, read-only or blocked for now.
    final String? readOnly = open
        ? null
        : switch (i.state) {
            PayState.waiting => _stands ?? l.invoiceExpired,
            _ => deskInvoiceEndedText(context, i, deskMinConfirmations(ref)),
          };

    final money = _money(i.amount, i.feeKnown ? i.fee : null, spendable, open: open, short: short);
    // In the pane the box holds the amount alone; the fee and the rest go with the details.
    final amountPanel = _amountPanel(i.amount, pane ? null : money);

    final messagePanel = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.invoiceOrderIdLabel, style: ts.label),
        SizedBox(height: Sp.x2),
        _MessageBox(message),
        SizedBox(height: Sp.x1),
        Text(l.deskInvPayerMessageCaption(i.nameIn(l)), style: ts.caption),
      ],
    );

    final facts = EPanel(
      child: EFacts([
        if (pane) ...money,
        (
          l.deskInvPayerPaysTo,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // A contact's request names the contact: its mailbox is never shown as an address
              // (RFC C-21).
              if (pairing != null)
                Text(i.nameIn(l), style: ts.body, maxLines: 1, overflow: TextOverflow.ellipsis)
              else
                Row(
                  children: [
                    Flexible(
                      // Plain text, not EShortAddress: its LayoutBuilder has no intrinsic size, and
                      // the panel sits in an IntrinsicHeight row.
                      child: ETip.value(
                        i.senderAddress,
                        mono: true,
                        child: Semantics(
                          label: i.senderAddress,
                          excludeSemantics: true,
                          child: Text(shortAddress(i.senderAddress, compact: true), style: ts.mono(size: Fs.sm), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ),
                    SizedBox(width: Sp.x2),
                    ECopyButton(text: i.senderAddress, label: l.deskInvPayerPaysTo),
                  ],
                ),
              // Sealed: it came through the contact's mailbox, sealed and signed by it.
              Wrap(
                spacing: Sp.x2,
                runSpacing: Sp.x1,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // Sealed and signed only when it came from a pairing.
                  if (pairing != null) ...[
                    const SealedBadge(),
                    TrustBadge(pairing),
                    Text(
                      pairing.verifiedAt == null
                          ? l.reqSealedSigned(i.nameIn(l))
                          : metaLine([
                              l.reqSealedSigned(i.nameIn(l)),
                              if (pairing.verifiedByDomain && pairing.peerDomain != null) ...[l.deskPairVerifiedByDomain(pairing.peerDomain!), localDayMonth(l, pairing.verifiedAt!)] else l.contactWordsChecked(localDayMonth(l, pairing.verifiedAt!)),
                            ]),
                      style: ts.small,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        // What the contact says it is for, as the phone shows it. Untrusted text.
        if (cleanInvoiceText(i.reference) case final reference when reference.isNotEmpty)
          (l.reqReference, Text(reference, style: ts.body, maxLines: 2, overflow: TextOverflow.ellipsis)),
        (l.deskInvPayerExpires, open ? InvCountdown(expiresAt: i.expiresAt, now: book.now, style: ts.body) : Text(invWhen(context, i.expiresAt))),
        if (advancedHas(ref, AdvancedFeature.technicalDetails)) (l.deskInvPayerLockHeight, Text(l.deskInvPayerLockNone)),
      ]),
    );

    final advanced = EDetails(
      title: l.deskInvAdvanced,
      child: EFacts([
        (l.deskInvSlateId, SelectableText(i.slateId, style: ts.mono(size: Fs.sm, color: c.dim))),
        (l.deskInvPayerReceived, Text(invWhen(context, i.receivedAt))),
      ]),
    );

    final blocked = !gate.ready || nodeDown || fee == null;
    final actions = open
          ? [
              InvButton(label: l.invoiceDecline, width: InvW.md, size: EBtnSize.md, onPressed: () => showDeclineInvoice(context, i)),
              InvButton(
                semanticsId: TrustIds.invPayApprove,
                label: l.invoiceApprove,
                width: InvW.md,
                size: EBtnSize.md,
                kind: EBtnKind.primary,
                tooltip: nodeDown ? l.deskInvPayerNodeDownTitle : (gate.notEnough ? l.deskInvPayerShort : null),
                onPressed: blocked ? null : () => showApproveInvoice(context, i, onFailed: _onFailed),
              ),
            ]
          : [
              if (i.txId != null)
                InvButton(label: l.deskInvPayerView, width: InvW.md, size: EBtnSize.md, onPressed: () => ref.read(deskNavProvider.notifier).go(DeskRoute.activity, i.txId))
              else if (unclear)
                _viewActivity(l, ref),
              InvButton(label: l.deskInvPayerBack, width: InvW.md, size: EBtnSize.md, kind: EBtnKind.primary, onPressed: onBack),
            ];
    // In the pane the two share one row as a dialog's footer does (1 : 1.35); the page keeps
    // them at their own widths at its end.
    final buttons = pane
        ? EModalButtons(actions: actions)
        : Wrap(alignment: WrapAlignment.end, spacing: Sp.x3, runSpacing: Sp.x3, children: actions);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            EAvatar(i.label),
            SizedBox(width: Sp.x3),
            Expanded(child: Semantics(header: true, child: Text(l.invoiceReviewAsks(i.nameIn(l)), style: pane ? ts.h3 : ts.h2))),
            if (!open && !unclear) PayStateTag(i),
          ],
        ),
        SizedBox(height: Sp.x5),
        if (readOnly != null) ...[
          unclear ? ENotice(tone: ETone.warn, title: readOnly) : ENotice(tone: ETone.neutral, icon: EIcons.lock, title: readOnly),
          SizedBox(height: Sp.x4),
        ] else ...[
          ENotice(tone: ETone.warn, icon: EIcons.shield, title: l.deskInvPayerSafetyTitle, text: l.deskInvPayerSafetyText),
          SizedBox(height: Sp.x3),
          if (same != null) ...[
            ENotice(
              tone: ETone.risk,
              title: l.deskInvPayerSameBillTitle(i.nameIn(l), _ago(context, book.now.difference(same.answeredAt ?? same.receivedAt))),
              text: l.deskInvPayerSameBillText,
            ),
            SizedBox(height: Sp.x3),
          ],
          ..._whyOff(i.total, spendable, short: short, nodeDown: nodeDown),
          SizedBox(height: Sp.x1),
        ],
        if (pane) ...[
          // The pane: the amount ticked as the page's object, what to do right under it, then
          // what the sender wrote and the details.
          EPageObject(child: amountPanel),
          SizedBox(height: Sp.x4),
          buttons,
          SizedBox(height: Sp.x5),
          messagePanel,
          SizedBox(height: Sp.x4),
          facts,
          if (advancedHas(ref, AdvancedFeature.technicalDetails)) ...[SizedBox(height: Sp.x3), advanced],
        ] else ...[
          LayoutBuilder(
            builder: (context, box) => box.maxWidth < Lay.lg
                ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [amountPanel, SizedBox(height: Sp.x4), facts])
                // Side by side on one grid: both panels share their top and bottom edges.
                : IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: amountPanel),
                        SizedBox(width: Sp.x4),
                        Expanded(child: facts),
                      ],
                    ),
                  ),
          ),
          SizedBox(height: Sp.x5),
          messagePanel,
          SizedBox(height: Sp.x3),
          // Advanced › Technical details: the raw ids.
          if (advancedHas(ref, AdvancedFeature.technicalDetails)) advanced,
          SizedBox(height: Sp.x6),
          buttons,
        ],
      ],
    );
  }
}

/// The keys of the request file review, for tests.
const Key deskRequestFileWarnKey = ValueKey('desk-request-file-warn');
const Key deskRequestFileApproveKey = ValueKey('desk-request-file-approve');

/// Review request in its file form (DESIGN §3.3): a payment request read from a file, which
/// names nobody. A warn notice says so; the message box is the file's own text, cleaned.
/// Approve asks for the password, pays the amount shown and saves the answer
/// ([onAnswered]); Not now ([onNotNow]) pays, stores and sends nothing. Approve waits for the
/// fee ([DeskPayFee]).
class RequestFileReview extends ConsumerStatefulWidget {
  const RequestFileReview({super.key, required this.file, required this.onAnswered, required this.onNotNow});

  final RequestFile file;
  final ValueChanged<ReceivedFile> onAnswered;
  final VoidCallback onNotNow;

  @override
  ConsumerState<RequestFileReview> createState() => _RequestFileReviewState();
}

class _RequestFileReviewState extends ConsumerState<RequestFileReview>
    with FeeRetry<RequestFileReview>, DeskFeeRetry<RequestFileReview>, PayFee<RequestFileReview>, DeskPayFee<RequestFileReview>, _ReviewPage<RequestFileReview> {
  @override
  ({BigInt amount, BigInt? fee}) get toPay =>
      (amount: BigInt.from(widget.file.amount), fee: widget.file.feeKnown ? BigInt.from(widget.file.fee) : null);

  @override
  void initState() {
    super.initState();
    if (!widget.file.alreadyPaid) unawaited(askPayFee());
  }

  @override
  Widget build(BuildContext context) {
    listenFeeRetry();
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final fee = payFee;
    final f = fee == null ? widget.file : widget.file.withFee(fee.toInt());
    final balance = ref.watch(deskProvider.select((s) => s.balance));
    final nodeDown = ref.watch(deskProvider.select(_nodeNotReady));
    final spendable = balance?.spendable;
    final open = !f.alreadyPaid && _stands == null;
    final gate = payGate(spendable);
    final short = open && spendable != null && gate.notEnough;
    final message = cleanInvoiceText(f.message);

    final messagePanel = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.invoiceOrderIdLabel, style: ts.label),
        SizedBox(height: Sp.x2),
        _MessageBox(message),
      ],
    );

    final blocked = !gate.ready || nodeDown || fee == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const ExcludeSemantics(child: _FileTile()),
            SizedBox(width: Sp.x3),
            Expanded(child: Semantics(header: true, child: Text(l.reqFromFileTitle, style: ts.h2))),
          ],
        ),
        SizedBox(height: Sp.x5),
        if (!open) ...[
          f.alreadyPaid ? ENotice(tone: ETone.neutral, icon: EIcons.lock, title: l.deskInvPayerAlreadyAnswered) : ENotice(tone: ETone.warn, title: _stands!),
          SizedBox(height: Sp.x4),
        ] else ...[
          ENotice(key: deskRequestFileWarnKey, tone: ETone.warn, icon: EIcons.shield, title: l.reqFromFileWarn),
          SizedBox(height: Sp.x3),
          ENotice(tone: ETone.warn, icon: EIcons.shield, title: l.deskInvPayerSafetyTitle, text: l.deskInvPayerSafetyText),
          SizedBox(height: Sp.x3),
          ..._whyOff(f.total, spendable, short: short, nodeDown: nodeDown),
          SizedBox(height: Sp.x1),
        ],
        _amountPanel(f.amount, _money(f.amount, f.feeKnown ? f.fee : null, spendable, open: open, short: short)),
        SizedBox(height: Sp.x5),
        messagePanel,
        if (advancedHas(ref, AdvancedFeature.technicalDetails)) ...[
          SizedBox(height: Sp.x3),
          EDetails(
            title: l.deskInvAdvanced,
            child: EFacts([(l.deskInvSlateId, SelectableText(f.slateId, style: ts.mono(size: Fs.sm, color: c.dim)))]),
          ),
        ],
        SizedBox(height: Sp.x6),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: Sp.x3,
          runSpacing: Sp.x3,
          children: [
            InvButton(label: open ? l.reqNotNow : l.deskInvPayerBack, width: InvW.md, size: EBtnSize.md, onPressed: widget.onNotNow),
            if (_stands != null) _viewActivity(l, ref),
            if (open)
              InvButton(
                key: deskRequestFileApproveKey,
                label: l.reqApproveSaveAnswer,
                width: InvW.lg,
                size: EBtnSize.md,
                kind: EBtnKind.primary,
                tooltip: nodeDown ? l.deskInvPayerNodeDownTitle : (gate.notEnough ? l.deskInvPayerShort : null),
                onPressed: blocked
                    ? null
                    : () async {
                        final saved = await showApproveRequestFile(
                          context,
                          f,
                          onFailed: _onFailed,
                        );
                        if (saved != null) widget.onAnswered(saved);
                      },
              ),
          ],
        ),
      ],
    );
  }
}

/// A review page: what it pays, why it cannot, and an Approve that failed.
mixin _ReviewPage<W extends ConsumerStatefulWidget> on DeskPayFee<W> {
  /// Why the payment is not offered again: it may be paid.
  String? _stands;

  void _onFailed(Object error, String? stands) {
    takeNeededFee(error);
    if (mounted && stands != null) setState(() => _stands = stands);
  }

  /// The fee, the total and what stays of [spendable]. No estimate (too little to spend): the
  /// [fee] is unknown, never 0.
  List<(String, Widget)> _money(int amount, int? fee, int? spendable, {required bool open, required bool short}) {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    return [
      (l.deskInvPayerFee, fee != null ? EMoney(fee, size: Fs.md) : _NoFee(asking: askingPayFee)),
      (l.deskInvPayerTotal, fee != null ? PayAmount(amount + fee) : Text('—', style: ts.mono(size: Fs.md, color: c.faint))),
      if (spendable != null && open && (fee != null || short))
        (
          l.deskInvPayerBalanceAfter,
          short || fee == null
              ? Text(l.deskInvPayerShort, style: ts.body.copyWith(color: c.risk))
              : EMoney(spendable - amount - fee, size: Fs.md, color: c.dim),
        ),
    ];
  }

  Widget _amountPanel(int amount, List<(String, Widget)>? money) => EPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.l10n.deskInvYouPay, style: context.ts.small),
        SizedBox(height: Sp.x1),
        FittedBox(alignment: Alignment.centerLeft, fit: BoxFit.scaleDown, child: PayAmount(amount, size: Fs.h1)),
        if (money != null) ...[SizedBox(height: Sp.x4), EFacts(money)],
      ],
    ),
  );

  /// Why Approve is off, above the panels so it shows without scrolling.
  List<Widget> _whyOff(int total, int? spendable, {required bool short, required bool nodeDown}) {
    final l = context.l10n;
    // Too little to spend, or a silent node, has said it already.
    final feeNotice = short || nodeDown ? null : payFeeNotice();
    return [
      if (short)
        ENotice(
          tone: ETone.risk,
          title: l.deskInvPayerShort,
          text: l.deskInvPayerShortText(formatEpicL(l, total), formatEpicL(l, spendable!)),
        ),
      if (nodeDown) ENotice(tone: ETone.risk, icon: EIcons.node, title: l.deskInvPayerNodeDownTitle, text: l.deskInvPayerNodeDownText),
      ?feeNotice,
    ].expand((notice) => [notice, SizedBox(height: Sp.x3)]).toList();
  }
}

/// Where a payment that stands or may is found.
InvButton _viewActivity(AppLocalizations l, WidgetRef ref) => InvButton(
  label: l.deskFinViewActivity,
  width: InvW.md,
  size: EBtnSize.md,
  onPressed: () => ref.read(deskNavProvider.notifier).go(DeskRoute.activity),
);

/// The fee's place while it is not known: a spinner while it is asked, "—" when it could not be.
class _NoFee extends StatelessWidget {
  const _NoFee({required this.asking});

  final bool asking;

  @override
  Widget build(BuildContext context) => asking
      ? Align(alignment: AlignmentDirectional.centerStart, child: ESpinner(size: 16.u))
      : Text('—', style: context.ts.mono(size: Fs.md, color: context.dc.faint)); // l10n-ok
}

/// The file tile of a request read from a file, in place of the sender's avatar.
class _FileTile extends StatelessWidget {
  const _FileTile();

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    return Container(
      width: 40.u,
      height: 40.u,
      decoration: c.well,
      child: Icon(EIcons.file, size: Ctl.icon, color: c.dim),
    );
  }
}

/// Not ready as Send counts it: the node does not answer, or the local node at height 0 is
/// still downloading the chain.
bool _nodeNotReady(DeskState st) {
  final s = st.status;
  if (s == null || (s.nodeHealth == ServiceHealth.slow && s.nodeHeight == 0)) return true;
  return s.nodeHealth != ServiceHealth.ok && s.nodeHealth != ServiceHealth.slow;
}

/// A request's message as its sender wrote it, or that there is none. Plain text only: never a
/// link, never rich text.
class _MessageBox extends StatelessWidget {
  const _MessageBox(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    return Container(
      padding: EdgeInsets.all(Sp.x4),
      decoration: panelBox(c, edge: c.lineStrong),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(EIcons.note, size: Ctl.iconSm, color: c.faint),
          SizedBox(width: Sp.x3),
          Expanded(
            child: Text(message.isEmpty ? context.l10n.deskInvPayerNoMessage : message, style: context.ts.mono(size: Fs.sm, color: message.isEmpty ? c.faint : c.text)),
          ),
        ],
      ),
    );
  }
}
