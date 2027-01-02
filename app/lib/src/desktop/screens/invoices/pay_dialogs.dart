// SPDX-License-Identifier: Apache-2.0
/// The payer's dialogs: approve with the wallet password,
/// decline, retry. Each reads its own [WidgetRef], so the screenshot tour and other
/// screens can open them with a [BuildContext] alone. Owned by the payer part.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../cancel_final.dart' show neededFeeOf;
import '../../../errors.dart' show leftWaiting;
import '../../../send_amount_gate.dart';
import '../../../trust_ids.dart';
import '../../app/payment_outcome.dart';
import '../../desk_l10n.dart';
import '../../data/desk_errors.dart' show deskErrorText;
import '../../data/invoice_state.dart';
import '../../widgets/kit.dart';
import 'invoice_parts.dart';

/// What an Approve that failed leaves to do.
enum _PayEnd {
  /// The password again.
  password,

  /// Pay again: what refused it may pass.
  retry,

  /// Nothing was paid, and this dialog cannot pay it.
  refused,

  /// Paid already, or the payment stands or may: not to be offered again.
  stands,
}

/// What an Approve that ended with [error] says, of an invoice or of a request [file].
({String text, _PayEnd end}) _payFailed(Object error, AppLocalizations l, {required bool file}) => switch (error) {
  InvoiceError(:final problem) => switch (problem) {
    InvoiceProblem.wrongPassword => (text: l.deskInvPayerWrongPassword, end: _PayEnd.password),
    InvoiceProblem.nodeDown => (text: l.deskInvPayerNodeDownPay, end: _PayEnd.retry),
    InvoiceProblem.expired => (text: file ? l.reqFileEnded : l.invoiceExpired, end: _PayEnd.refused),
    InvoiceProblem.alreadyAnswered => (text: l.deskInvPayerAlreadyAnswered, end: _PayEnd.stands),
    InvoiceProblem.lockedAboveTip => (text: l.deskInvPayerLocked, end: _PayEnd.refused),
    // A reply the relay did not take comes back as a state; a thrown relay failure came before
    // anything was signed or stored.
    InvoiceProblem.relayDown when !file => (text: l.deskInvPayerRelayDownPay, end: _PayEnd.retry),
    InvoiceProblem.notDelivered when !file => (text: l.deskInvPayerNotDeliveredToastText, end: _PayEnd.retry),
    _ => (text: l.deskInvPayerCannotPay, end: _PayEnd.refused),
  },
  // Nothing was paid: the dialog shows the new fee, and Pay approves that one.
  DeskError() when neededFeeOf(error) != null => (text: error.text(l), end: _PayEnd.retry),
  // The text says where to look when the payment stands or may.
  DeskError() => (text: error.text(l), end: leftWaiting(error) ? _PayEnd.stands : _PayEnd.refused),
  // Nothing tells whether it was paid.
  _ => (text: l.deskSendNotConfirmed, end: _PayEnd.stands),
};

/// Tells that an Approve failed with [error], its dialog gone.
void _tellPayFailed(DeskPaymentOutcome outcome, Object error, AppLocalizations l, {required bool file}) => outcome.failed(
  (l) => _payFailed(error, l, file: file).text,
  inActivity: _payFailed(error, l, file: file).end == _PayEnd.stands,
);

/// Told of each failed Pay: its error, and why the invoice is not to be offered again
/// ([_PayEnd.stands]), null when it may be.
typedef PayFailed = void Function(Object error, String? stands);

/// Approve → password → pay. The only path to [DeskInvoices.pay]. On success the
/// app goes back to To pay with a toast. [shotPassword] fills and submits the field at once
/// (the screenshot tour's wrong-password state). Never opens before the fee is known.
Future<void> showApproveInvoice(BuildContext context, IncomingInvoice invoice, {String? shotPassword, PayFailed? onFailed}) async {
  if (!invoice.feeKnown) return;
  final paid = await showEDialog<IncomingInvoice>(context, builder: (_) => _ApproveDialog(invoice: invoice, shotPassword: shotPassword, onFailed: onFailed));
  if (paid == null || !context.mounted) return;
  final ref = ProviderScope.containerOf(context, listen: false);
  _afterPay(context, ref, paid);
}

void _afterPay(BuildContext context, ProviderContainer c, IncomingInvoice paid) {
  final l = context.l10n;
  if (c.read(deskNavProvider).route != DeskRoute.invoices) c.read(deskNavProvider.notifier).go(DeskRoute.invoices, InvoicesTab.pay);
  _showPaid(context, _paidWords(l, paid));
}

/// How the payment of [i] stands right after it was signed: its limit may have passed, or the
/// invoice been withdrawn, during the call.
PaymentEndWords _paidWords(AppLocalizations l, IncomingInvoice i) => switch (i.state) {
  PayState.notDelivered => (title: l.deskInvPayerNotDeliveredToast, text: l.deskInvPayerNotDeliveredToastText, tone: ETone.risk),
  PayState.pastTtl => (title: l.deskInvPayNotInBlock, text: null, tone: ETone.warn),
  PayState.withdrawnAfterPay => (title: l.invoiceDetailsWithdrawn(i.nameIn(l)), text: null, tone: ETone.warn),
  _ => (title: l.invoicePaidNotice(i.nameIn(l)), text: null, tone: ETone.ok),
};

void _showPaid(BuildContext context, PaymentEndWords words) => showEToast(context, words.title, text: words.text, tone: words.tone);

/// The dialog of both Approves: the password, then [_send]. What failed stays in the dialog, or is
/// told when it is gone.
abstract class _ApproveState<W extends ConsumerStatefulWidget> extends ConsumerState<W> {
  int get _amount;

  /// As shown; Pay approves this one.
  abstract int _fee;

  /// Whether a request [file] is paid.
  bool get _file;
  PayFailed? get _onFailed;
  String _title(AppLocalizations l);

  /// Why there is nothing to pay any more; null while there is.
  String? _ended(AppLocalizations l) => null;

  /// Pays, tells [outcome] when the dialog is gone, and closes it.
  Future<void> _send(DeskPaymentOutcome outcome, String? password);

  final _password = TextEditingController(text: deskNoLock ? 'demo' : '');
  bool _busy = false;
  String? _fieldError;

  /// A refusal that ends the dialog's use: only Close remains.
  String? _final;

  /// A refusal that may pass (the node): Pay works again.
  String? _problem;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _pay([String? biometric]) async {
    // Disabled on the first tap: a second tap (or Enter) cannot pay twice.
    if (_busy || _final != null) return;
    final l = context.l10n;
    final asks = ref.read(deskAsksPayPasswordProvider);
    if (asks && biometric == null && _password.text.isEmpty) {
      setState(() => _fieldError = l.deskInvPayerEnterPassword);
      return;
    }
    // Asked again on Pay: the balance may have moved since Approve.
    if (SendAmountGate.request(amount: _amount, spendable: ref.read(deskProvider).balance?.spendable, fee: _fee).notEnough) {
      setState(() => _problem = l.deskInvPayerShort);
      return;
    }
    setState(() {
      _busy = true;
      _fieldError = null;
      _problem = null;
    });
    final outcome = ref.read(deskPaymentOutcomeProvider.notifier).begin();
    try {
      await _send(outcome, asks ? biometric ?? _password.text : null);
    } on Object catch (e) {
      if (!outcome.pageTells(mounted)) _tellPayFailed(outcome, e, l, file: _file);
      if (!mounted) return;
      final (:text, :end) = _payFailed(e, l, file: _file);
      final needed = neededFeeOf(e);
      setState(() {
        if (needed != null) _fee = needed.toInt();
        _busy = false;
        switch (end) {
          case _PayEnd.password:
            _fieldError = text;
          case _PayEnd.retry:
            _problem = text;
          case _PayEnd.refused || _PayEnd.stands:
            _final = text;
        }
      });
      _onFailed?.call(e, end == _PayEnd.stands ? text : null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final reason = _final ?? _ended(l);
    final done = reason != null;
    return EDialog(
      title: _title(l),
      description: (ref.watch(deskAsksPayPasswordProvider) ? l.deskInvPayerApproveText : l.deskInvPayerApproveTextNoPassword)(formatEpicL(l, _amount + _fee)),
      icon: EIcons.invoice,
      tone: ETone.gold,
      dismissible: !_busy,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (done)
            ENotice(tone: ETone.warn, title: reason)
          else if (ref.watch(deskAsksPayPasswordProvider))
            EField(
              label: l.deskInvPayerPassword,
              error: _fieldError,
              reserveError: true,
              child: EPasswordInput(
                semanticsId: TrustIds.invPayPassword,
                controller: _password,
                autofocus: true,
                invalid: _fieldError != null,
                semanticLabel: l.deskInvPayerPassword,
                onChanged: (_) {
                  if (_fieldError != null) setState(() => _fieldError = null);
                },
                onSubmitted: (_) => _pay(),
                biometricPay: _pay,
              ),
            ),
          if (_problem != null) ...[
            SizedBox(height: Sp.x3),
            ENotice(tone: ETone.risk, title: _problem!),
          ],
        ],
      ),
      actions: done
          ? [InvButton(label: l.deskInvPayerClose, onPressed: () => Navigator.of(context).pop())]
          : [
              InvButton(label: l.deskInvPayerCancel, onPressed: _busy ? null : () => Navigator.of(context).pop()),
              InvButton(semanticsId: TrustIds.invPayPay, label: l.deskInvPayerPay, kind: EBtnKind.primary, busy: _busy, onPressed: _busy ? null : _pay),
            ],
    );
  }
}

class _ApproveDialog extends ConsumerStatefulWidget {
  const _ApproveDialog({required this.invoice, this.shotPassword, this.onFailed});

  final IncomingInvoice invoice;
  final String? shotPassword;
  final PayFailed? onFailed;

  @override
  ConsumerState<_ApproveDialog> createState() => _ApproveDialogState();
}

class _ApproveDialogState extends _ApproveState<_ApproveDialog> {
  @override
  int get _amount => widget.invoice.amount;
  @override
  late int _fee = widget.invoice.fee;
  @override
  bool get _file => false;
  @override
  PayFailed? get _onFailed => widget.onFailed;

  @override
  void initState() {
    super.initState();
    final shot = widget.shotPassword;
    if (shot != null) {
      _password.text = shot;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pay();
      });
    }
  }

  @override
  String _title(AppLocalizations l) => l.deskInvPayerApproveTitle(formatEpicL(l, _amount), formatEpicL(l, _fee), widget.invoice.nameIn(l));

  /// Withdrawn, expired or answered elsewhere while the dialog was open.
  @override
  String? _ended(AppLocalizations l) {
    final live = ref.watch(deskInvoicesProvider)?.toPay.where((x) => x.slateId == widget.invoice.slateId).firstOrNull;
    return !_busy && live != null && live.state != PayState.waiting ? deskInvoiceEndedText(context, live, deskMinConfirmations(ref)) : null;
  }

  @override
  Future<void> _send(DeskPaymentOutcome outcome, String? password) async {
    final paid = await ref.read(deskInvoicesProvider.notifier).pay(widget.invoice.slateId, amount: _amount, password: password, maxFee: BigInt.from(_fee));
    final here = outcome.pageTells(mounted);
    if (!here) outcome.tell((l) => _paidWords(l, paid), txId: paid.txId);
    if (mounted) Navigator.of(context).pop(here ? paid : null);
  }
}

/// Decline → confirm → decline → back to To pay with a toast.
Future<void> showDeclineInvoice(BuildContext context, IncomingInvoice invoice) async {
  final ok = await showEDialog<bool>(context, builder: (_) => _DeclineDialog(invoice: invoice));
  if (ok != true || !context.mounted) return;
  final c = ProviderScope.containerOf(context, listen: false);
  if (c.read(deskNavProvider).route != DeskRoute.invoices) c.read(deskNavProvider.notifier).go(DeskRoute.invoices, InvoicesTab.pay);
  showEToast(context, context.l10n.deskInvPayerDeclined, tone: ETone.neutral);
}

class _DeclineDialog extends ConsumerStatefulWidget {
  const _DeclineDialog({required this.invoice});

  final IncomingInvoice invoice;

  @override
  ConsumerState<_DeclineDialog> createState() => _DeclineDialogState();
}

class _DeclineDialogState extends ConsumerState<_DeclineDialog> {
  bool _busy = false;

  /// Why the last Decline did not work; it can be pressed again.
  String? _problem;

  Future<void> _decline() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await ref.read(deskInvoicesProvider.notifier).decline(widget.invoice.slateId);
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (e) {
      if (!mounted) return;
      final l = context.l10n;
      setState(() {
        _busy = false;
        _problem = switch (e) {
          InvoiceError(problem: InvoiceProblem.alreadyAnswered) => l.deskInvPayerAlreadyAnswered,
          InvoiceError(problem: InvoiceProblem.nodeDown) => l.deskInvIssuerNodeDown,
          _ => l.deskInvFailed,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return EDialog(
      title: l.invoiceDeclineTitle,
      description: l.invoiceDeclineBody(widget.invoice.nameIn(l)),
      icon: EIcons.closeCircle,
      dismissible: !_busy,
      actions: [
        InvButton(label: l.invoiceDeclineKeep, onPressed: _busy ? null : () => Navigator.of(context).pop(false)),
        InvButton(label: l.invoiceDecline, kind: EBtnKind.danger, busy: _busy, onPressed: _busy ? null : _decline),
      ],
      body: _problem == null ? null : ENotice(tone: ETone.risk, title: _problem!),
    );
  }
}

/// Retry a [PayState.notDelivered] payment: sends the stored reply again, signs nothing.
Future<void> retryPayment(BuildContext context, IncomingInvoice invoice) async {
  final c = ProviderScope.containerOf(context, listen: false);
  final l = context.l10n;
  try {
    final i = await c.read(deskInvoicesProvider.notifier).retry(invoice.slateId);
    if (!context.mounted) return;
    if (i.state == PayState.notDelivered) {
      showEToast(context, l.deskInvPayerRetryFailed, text: l.deskInvPayerRetryFailedText, tone: ETone.risk);
    } else {
      _showPaid(context, _paidWords(l, i));
    }
  } on Object catch (e) {
    final text = e is InvoiceError && e.problem == InvoiceProblem.relayDown ? l.deskInvPayerRetryFailedText : deskErrorText(e, l);
    if (context.mounted) showEToast(context, l.deskInvPayerRetryFailed, text: text, tone: ETone.risk);
  }
}

/// Approve on a payment request read from a file → password → pay and save the answer (DESIGN
/// §3.3). The only path to [DeskInvoices.payFile]. Returns the saved answer, or null when the
/// dialog closed without one. Never opens before the fee is known.
Future<ReceivedFile?> showApproveRequestFile(BuildContext context, RequestFile file, {PayFailed? onFailed}) async =>
    file.feeKnown ? await showEDialog<ReceivedFile>(context, builder: (_) => _ApproveFileDialog(file: file, onFailed: onFailed)) : null;

class _ApproveFileDialog extends ConsumerStatefulWidget {
  const _ApproveFileDialog({required this.file, this.onFailed});

  final RequestFile file;
  final PayFailed? onFailed;

  @override
  ConsumerState<_ApproveFileDialog> createState() => _ApproveFileDialogState();
}

class _ApproveFileDialogState extends _ApproveState<_ApproveFileDialog> {
  @override
  int get _amount => widget.file.amount;
  @override
  late int _fee = widget.file.fee;
  @override
  bool get _file => true;
  @override
  PayFailed? get _onFailed => widget.onFailed;

  @override
  String _title(AppLocalizations l) => l.reqApproveSaveAnswer;

  @override
  Future<void> _send(DeskPaymentOutcome outcome, String? password) async {
    final saved = await ref.read(deskInvoicesProvider.notifier).payFile(widget.file.withFee(_fee), password, maxFee: BigInt.from(_fee));
    if (!outcome.pageTells(mounted)) outcome.sent(tx: saved.tx);
    if (mounted) Navigator.of(context).pop(saved);
  }
}
