// SPDX-License-Identifier: Apache-2.0
import '../../../checkout_request.dart' show isExpiryCancel;
import '../../../ui/mailbox_resend.dart' show mailboxResendFailedText;
import '../../../ui/via.dart';
import '../../../wallet/approval.dart' show Approval;
import '../../../ui/tx_details_screen.dart' show ttlLineAt;
import '../../../cancel_choice.dart';
import '../../../cancel_final.dart' show CancelResult, cancelAsked, cancelRefusalOf, recoverResult;
import '../../../amount.dart' show epicFor;
import '../../../models.dart' show RecoverOutcome, showsRecover;
import '../../../log.dart' show logInfo;
import '../../../connection_grace.dart' show connectionGraceProvider;
import '../../../network_gate.dart' show NetDial, NetGate;
import '../../../ui/network_mode_text.dart' show browserOffNote;
import '../../data/desk_node.dart' show deskChainProvider;
import '../../data/files.dart' show deskOpenUrlProvider;
import '../transfer/finished_payment.dart' show FinishedPaymentActions;
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../devices/device_ending.dart' show deviceEndingLabel, deviceEndingLine;
import '../../../l10n.dart' show checkoutWaitText, deliveryWord, messageHint, nodeAnswer, notPostedText, postingText, recoveryLine;
import '../../../models.dart' show CancelReason, PairingRecord, PairingState, TxDelivery, incomingCancelAt, nodeUnchecked;
import '../../../settings_file/settings_providers.dart' show hostSettingsProvider;
import '../../../wallet/resending.dart' show resendingTxsProvider;
import '../../../watch_mode.dart' show BlockWait;
import '../../data/clock.dart';
import '../../data/invoice_state.dart' show PayState, deskInvoicesProvider;
import '../../data/invoices.dart' show IncomingInvoice;
import '../../data/desk_errors.dart' show deskErrorText, notPostedErrorTitle;
import '../../../errors.dart' show recoverNotNowText;
import '../../data/pairing_state.dart' show deskPairingByIdProvider, deskPairingNameProvider, deskPairingSlateProvider;
import '../../desk_l10n.dart';
import '../../../trust/contact_trust.dart' show mailboxResendOffer, relationshipOf, trustAddressOf;
import '../../widgets/kit.dart';
import '../../widgets/pay_steps.dart';
import '../../widgets/server_row.dart' show digitsText;
import '../../data/invoices.dart' show cleanInvoiceText;
import '../../../epic1.dart' show Epic1Wallet;
import '../../../ui/in_person/in_person_logic.dart' show answerToCheck, answerToCheckProvider, answerToSend;
import '../in_person/in_person_entry.dart' show openDeskInPersonCheck;
import '../in_person/in_person_dialogs.dart' show DeskInPersonReceivedAgain, deskInPersonPasswordError;
import '../invoices/tx_invoice_block.dart';
import 'cancel_note.dart';
import '../../../help/help_content.dart' show HelpAnchor, HelpId;
import '../settings/help_pairing.dart' show HelpAt;
import 'tx_details_dialog.dart';
import 'tx_display.dart';
import '../../../ui/epic1/epic1_sealed.dart' show Epic1SealedBadge;
import '../settings/settings_advanced.dart' show advancedHas, AdvancedFeature;
import '../settings/settings_frame.dart' show groupDigits;
import 'other_wallet_offer.dart';
import 'tx_label.dart';
import 'contacts_screen.dart' show ContactsArgs;
import '../../../recipient.dart' show parseRecipient, recipientShaped;

/// The screenshot tour presses More on the open transaction.
final txMoreShotProvider = NotifierProvider<TxMoreShot, bool>(TxMoreShot.new);

class TxMoreShot extends Notifier<bool> {
  @override
  bool build() => false;

  void open() => state = true;
}

/// One transaction: amount and counterparty, where it stands, its progress, details, proof,
/// technical details and the actions it allows (cancel, finalize).
/// Cancel and send to their public Epicbox address on the details, and its dialog's confirm, for tests.
const Key deskTxResendKey = ValueKey('tx-resend-epicbox');
const Key deskMailboxResendConfirmKey = ValueKey('mailbox-resend-confirm');
const Key deskTxRecoverKey = ValueKey('tx-recover');
const Key deskTxRecoverConfirmKey = ValueKey('tx-recover-confirm');
const Key deskTxRecoverFeeKey = ValueKey('tx-recover-fee');
const Key deskTxRecoveryKey = ValueKey('tx-recovery');
const Key deskTxDeliveryKey = ValueKey('tx-delivery');
const Key deskTxNodeReplyKey = ValueKey('tx-node-reply');

/// The node's own text about its latest answer, under Technical details.
const Key deskTxNodeTextKey = ValueKey('tx-node-text');

class TxDetail extends ConsumerStatefulWidget {
  /// Its key is the payment's id: what runs for one payment never goes on for the next one shown.
  TxDetail({required this.tx, this.showTitle = false, this.frame}) : super(key: ValueKey(tx.id));

  final Tx tx;

  /// Starts with the title (the label's field), for a layout whose page title is a plain string.
  final bool showTitle;

  /// Puts the details and the bar of the payment's actions (null when it has none) in the
  /// caller's frame: the bar pinned at a pane's foot or a page's bottom, so Cancel, Finalize
  /// and Post again are in view however long the details run. Without it the bar sits
  /// under the status.
  final Widget Function(Widget details, Widget? actions)? frame;

  @override
  ConsumerState<TxDetail> createState() => _TxDetailState();
}

class _TxDetailState extends ConsumerState<TxDetail> {
  bool _cancelling = false;

  bool _checkAsking = false;

  /// The check of the answer stored for this send. Read again at the press: another answer may
  /// have come since, or the payment may be finished.
  Future<void> _checkAnswer(Epic1Wallet wallet, String slateId) async {
    if (_checkAsking) return;
    _checkAsking = true;
    try {
      final answer = await answerToCheck(wallet, slateId);
      if (answer != null && mounted) await openDeskInPersonCheck(context, wallet, answer);
      if (mounted) ref.invalidate(answerToCheckProvider((wallet: wallet, slateId: slateId)));
    } finally {
      _checkAsking = false;
    }
  }

  /// Recover coins is asking (its fee, then the dialog) or running.
  bool _recoverAsking = false;

  /// The confirm of Cancel and send is open. The action itself runs in [resendingTxsProvider].
  bool _resendAsking = false;

  /// The node already had this receive when Cancel was asked: Cancel stays away for this visit.
  int? _onNetworkFor;

  /// Ticks once a minute while an incoming payment waits inside its Cancel hold, so the
  /// "accepted N minutes ago" line and the hold's end move without a refresh.
  Timer? _minute;

  void _tickWhile(bool held) {
    if (held && _minute == null) {
      _minute = Timer.periodic(const Duration(minutes: 1), (_) {
        if (mounted) setState(() {});
      });
    } else if (!held && _minute != null) {
      _minute!.cancel();
      _minute = null;
    }
  }

  @override
  void dispose() {
    _minute?.cancel();
    super.dispose();
  }

  /// The More link is open: the technical rows show for this view only.
  bool _more = false;

  // A linked device's payment that has not ended there: held here while it goes through, or
  // where it was made. One that ended reads as its ending, below.
  String _now(AppLocalizations l, Tx t, {required bool past}) => t.deviceName != null && t.deviceEnding == null
      ? (t.pending && t.height == null ? l.txDeviceStatusHeld(t.deviceName!) : l.txDeviceStatusMadeOn(t.deviceName!))
      : t.fromBackup
      ? l.deskTxNowBackup
      : t.otherWallet
      ? (t.incoming
            ? (t.receivedOn == null
                  ? l.txDetailsOtherWalletIn
                  : (t.reportedOn ? l.txDetailsDeviceReports(t.receivedOn!) : l.txDetailsDeviceIn(t.receivedOn!)))
            : (t.unverified ? '${l.txDetailsOtherWallet} ${l.txDetailsUnverified}' : l.txDetailsOtherWallet))
      : t.immature
      ? l.deskTxNowImmature(t.maturity!)
      // Past its limit nothing posts or delivers it any more (ttlLineAt says the rest).
      : past
      ? l.txWaitNotInBlock
      : switch (t.state) {
          TxState.waitingRecipient when t.canSendAgain => l.txDetailsNotDeliveredBody,
          // The sender's word: the wallet clears it by itself (sender_cancel.dart).
          TxState.waitingRecipient when t.incoming && t.senderCancelled => l.txDetailsSenderCancelledWaiting,
          TxState.waitingRecipient when t.incoming && !t.isInvoice && t.openDelivery != null => l.txDetailsAnswerNotDelivered,
          TxState.waitingRecipient when t.checkout != null => checkoutWaitText(l, t.checkout!, t.openDelivery),
          // Past its watch window and still in no block: why, in one calm line.
          TxState.waitingRecipient || TxState.posted when t.blockWait == BlockWait.noNewBlock => l.txWaitNoNewBlock,
          TxState.waitingRecipient || TxState.posted when t.blockWait == BlockWait.notInBlock => l.txWaitNotInBlock,
          TxState.waitingRecipient when t.incoming && t.senderPosted => l.deskTxNowSenderPosted,
          TxState.waitingRecipient when !t.incoming && t.unanswered => l.txDetailsUnanswered,
          TxState.waitingRecipient =>
            t.incoming
                ? l.deskTxNowWaitingSender
                : t.waitsForFile
                ? l.deskTxNowWaitingResponseFile
                : l.deskTxNowWaitingRecipient,
          TxState.posted when t.postElsewhere => l.txPostElsewhereKill,
          TxState.posted when t.notPosted => notPostedText(l, t.nodePost, pays: !t.incoming && !t.toSelf),
          // Finalized, and the node has not answered yet: not "Posted" (A-17).
          TxState.posted when t.posting => postingText(l, t.nodePost, l.txDetailsPosting, pays: !t.incoming && !t.toSelf),
          TxState.posted => l.deskTxNowPosted,
          TxState.confirming => l.deskTxNowConfirming(t.confirmations, t.confirmationsNeeded),
          // Both facts, as the phone: the confirmations and the block.
          TxState.confirmed => t.height == null ? l.deskTxNowConfirmed(t.confirmations) : l.deskTxNowConfirmedBlock(t.confirmations, digitsText(l, t.height!)),
          // The wallet keeps looking for a cancelled receive, so a late post still arrives.
          TxState.cancelled when t.deviceEnding != null =>
            deviceEndingLine(l, t.deviceEnding!, t.deviceName ?? '', t.deviceWhy) ?? deviceEndingLabel(l, t.deviceEnding!, t.deviceName ?? ''),
          TxState.cancelled when t.checkout?.refused ?? false => l.deskCoRefusedDetail,
          TxState.cancelled when t.checkout != null && isExpiryCancel(t.cancelReason) => l.deskCoExpiredDetail,
          // Its coins went in a payment from another device with this phrase: both entries say so.
          TxState.cancelled when t.cancelReason == CancelReason.spentElsewhere => l.cancelSpentElsewhere,
          TxState.cancelled when !t.incoming && t.receiverDeclined => l.txDetailsReceiverDeclined,
          TxState.cancelled when t.incoming && !t.isInvoice && t.senderCancelled => l.txDetailsSenderCancelled,
          TxState.cancelled when t.incoming && !t.isInvoice => l.txDetailsCancelledIncoming,
          TxState.cancelled when t.cancelReason == CancelReason.expiry => l.txDetailsCancelledUnanswered,
          TxState.cancelled when t.cancelReason == CancelReason.expiryNotMined => l.txDetailsCancelledNotOnChain,
          TxState.cancelled when t.cancelReason == CancelReason.expiryRefused => l.txDetailsCancelledRefused,
          TxState.cancelled when t.cancelReason == CancelReason.expiryReorged => l.txDetailsCancelledReorged,
          // A send of this wallet: where the coins are is what matters.
          TxState.cancelled when !t.incoming => l.deskTxNowCancelledSend,
          TxState.cancelled => l.deskTxNowCancelled,
        };

  /// The payment's page in the explorer: its kernel's, or its block's when the kernel is not
  /// known, once it is in a block (confirming or confirmed); null before that, or when the
  /// wallet's chain has no explorer in `app-config.toml`.
  String? _explorerUrl(Tx t) {
    if (t.state != TxState.confirming && t.state != TxState.confirmed) return null;
    final height = t.height;
    if (height == null) return null;
    return ref.watch(hostSettingsProvider).explorerPage(ref.watch(deskChainProvider), kernel: t.kernel, height: height);
  }

  /// Opens [url] in the browser; when the mode keeps the browser shut or it did not open, a
  /// toast says why with the link to copy.
  Future<void> _openExplorer(String url) async {
    final l = context.l10n;
    if (!NetGate.allows(NetDial.browser, Uri.tryParse(url)?.host ?? '')) {
      showEToast(context, browserOffNote(l), text: url, tone: ETone.warn);
      return;
    }
    if (!await ref.read(deskOpenUrlProvider)(url) && mounted) showEToast(context, l.deskSetAboutBrowserNotOpened, text: url, tone: ETone.warn);
  }

  /// The phone's technical rows, in its order: block height, slate ID, kernel, the output
  /// commitments, expiry height, the local id and the node's own text.
  Widget _techFacts(Tx t, AppLocalizations l, DeskText ts) {
    Widget mono(String v) => Text(v, style: ts.mono(size: Fs.xs));
    Widget copyable(String v, String copy) => Row(
      children: [Expanded(child: mono(v)), ECopyButton(text: v, label: copy)],
    );
    final single = t.outputCommits.length == 1;
    return EFacts(labelWidth: 132.u, [
      // Another device's payment: the coins it used and what came back. The amount above is
      // what left, fee included.
      if (!t.incoming && t.otherWallet && t.credited > 0) ...[
        (l.deskTxFactCoinsUsed, EMoney(t.amount + t.fee + t.credited, key: const ValueKey('tx-coins-used'), surface: AmountSurface.exact)),
        (l.deskTxFactReturned, EMoney(t.credited, key: const ValueKey('tx-coins-returned'), surface: AmountSurface.exact)),
      ],
      if (t.height case final h?) (l.txDetailsBlockHeight, mono(groupDigits(l, h))),
      if (t.slateId.isNotEmpty) (l.txDetailsSlateId, copyable(t.slateId, l.txDetailsSlateIdCopy)),
      if (t.kernel case final k? when k.trim().isNotEmpty) (l.txDetailsKernel, copyable(k, l.txDetailsKernelCopy)),
      for (final (i, c) in t.outputCommits.indexed)
        (
          single ? l.txDetailsOutputCommitment : l.txDetailsOutputCommitmentNumbered(i + 1),
          copyable(c, single ? l.txDetailsOutputCommitmentCopy : l.txDetailsOutputCommitmentNumberedCopy(i + 1)),
        ),
      if (t.expiryHeight case final e?) (l.txDetailsExpiryHeight, mono(groupDigits(l, e))),
      (l.txDetailsLocalId, mono('${t.id}')),
      if (t.nodePost?.reason case final said? when said.trim().isNotEmpty) (l.txDetailsNodeText, Text(said, key: deskTxNodeTextKey, style: ts.mono(size: Fs.xs))),
    ]);
  }

  /// Shows how an action ended: here, or over the app when these details are closed, or show
  /// another payment, by then. Taken before the action starts.
  void Function(void Function(BuildContext on) show) _teller() {
    final root = Navigator.of(context, rootNavigator: true).context;
    return (show) {
      final on = mounted ? context : root;
      if (on.mounted) show(on);
    };
  }

  void _busy(bool busy) {
    if (mounted) setState(() => _cancelling = busy);
  }

  Future<void> _sendAgain() async {
    final tell = _teller();
    final bool confirmed;
    _busy(true);
    try {
      confirmed = await ref.read(deskProvider.notifier).resendTx(widget.tx.id);
    } on Object catch (e) {
      _busy(false);
      // Delivered, but not posted: only the post is left to do.
      final delivered = e is DeskError && e.notPostedTx != null;
      tell((on) => showEToast(on, delivered ? notPostedErrorTitle(e, on.l10n) : on.l10n.deskTxNotSent, text: deskErrorText(e, on.l10n), tone: delivered ? ETone.warn : ETone.risk));
      return;
    }
    _busy(false);
    tell(
      (on) => confirmed
          ? showEToast(on, on.l10n.deskTxSentAgain, text: on.l10n.deskTxSentAgainText, tone: ETone.ok)
          : showEToast(on, on.l10n.deskTxSendUnconfirmed, text: on.l10n.txDetailsNotDeliveredBody, tone: ETone.warn),
    );
  }

  Future<void> _broadcastAgain() async {
    final tell = _teller();
    _busy(true);
    try {
      await ref.read(deskProvider.notifier).repostTx(widget.tx.id);
    } on Object catch (e) {
      _busy(false);
      tell((on) => showEToast(on, notPostedErrorTitle(e, on.l10n), text: deskErrorText(e, on.l10n), tone: ETone.risk));
      return;
    }
    _busy(false);
    tell((on) => showEToast(on, on.l10n.deskTxBroadcastDone, tone: ETone.ok));
  }

  /// Cancel and send to their public Epicbox address (trust policy, an unanswered mailbox send): the waiting send
  /// is cancelled through the ordinary cancel, then an ordinary Epicbox send of the same amount
  /// and message goes to [address], the contact's Epicbox address. One confirm first, with the
  /// password as every payment.
  Future<void> _resend(String name, String address) async {
    if (_resendAsking) return;
    _resendAsking = true;
    final t = widget.tx;
    try {
      if (await showEDialog<bool>(context, builder: (_) => _ResendDialog(name: name)) != true || !mounted) return;
    } finally {
      _resendAsking = false;
    }
    // The cancel and the send are one payment under way: closing the app asks between them too.
    final sending = ref.read(deskSendingProvider.notifier);
    await ref.read(resendingTxsProvider.notifier).during(t.key, () async {
      await sending.during(() => _resendNow(t, address), failed: (sent) => !sent);
    });
  }


  /// Whether the new payment was sent.
  Future<bool> _resendNow(Tx t, String address) async {
    final l = context.l10n;
    final desk = ref.read(deskProvider.notifier);
    final nav = ref.read(deskNavProvider.notifier);
    final tell = _teller();

    CancelResult? ended;
    Object? failure;
    try {
      ended = await desk.cancelTx(t.id);
    } on Object catch (e) {
      ended = cancelRefusalOf(e);
      failure = e;
    }
    // Only a payment this press cancelled is sent anew: any other may be paid, or sent again, already.
    if (ended != CancelResult.cancelled) {
      tell(
        (on) => ended == null
            ? showEToast(on, l.deskTxNotCancelled, text: deskErrorText(failure!, l), tone: ETone.risk)
            : showCancelAnswerToast(on, ended),
      );
      return false;
    }
    final String why;
    final bool stored;
    try {
      final sent = await desk.send(SendRequest(
        method: TxMethod.epicbox,
        amount: t.amount,
        to: address,
        message: t.messageBySender ? t.message : null,
        // The fee on this page is the one the user saw; with none known this is not offered.
        options: SendOptions.approved(null, Approval(BigInt.from(t.fee))),
      ));
      if (sent is! SendFailed) {
        tell((on) => showEToast(on, l.mailboxResent, tone: ETone.ok));
        return true;
      }
      stored = sent.inActivity;
      why = mailboxResendFailedText(l, sent.walletError, sent.text(l), stored: stored);
    } on Object catch (e) {
      tell((on) => showEToast(on, mailboxResendFailedText(l, e, deskErrorText(e, l), stored: false), tone: ETone.risk));
      return false;
    }
    tell(
      (on) => showEToast(
        on,
        why,
        tone: ETone.risk,
        action: stored ? (label: l.deskFinViewActivity, run: () => nav.go(DeskRoute.activity)) : null,
      ),
    );
    return false;
  }

  /// Recover coins: one confirm with its fee, then the recovery runs and the payment shows its
  /// confirmations. The payment may still complete first; then it shows as paid.
  Future<void> _recover() async {
    // One at a time: a second click while the fee is read or the dialog is open does nothing.
    if (_recoverAsking) return;
    _recoverAsking = true;
    try {
      await _recoverAsked();
    } finally {
      _recoverAsking = false;
    }
  }

  Future<bool> _confirmRecover(int id, {String anchor = HelpAnchor.sending}) async =>
      await confirmDeskRecover(context, ref, id, anchor: anchor) && mounted;

  Future<void> _recoverAsked() async {
    final id = widget.tx.id;
    if (!await _confirmRecover(id)) return;
    final tell = _teller();
    _busy(true);
    final RecoverOutcome outcome;
    try {
      outcome = await ref.read(deskProvider.notifier).recoverTx(id);
    } on Object catch (e) {
      _busy(false);
      tell((on) => showEToast(on, deskErrorText(e, on.l10n), tone: ETone.risk));
      return;
    }
    logInfo('cancel', 'recover asked: ${outcome.name}');
    _busy(false);
    tell((on) => _cancelToast(on, recoverResult(outcome)));
  }

  Future<void> _cancel() async {
    // The core marks a payment only a spend back ends (posted, or an invoice or checkout this
    // wallet paid): Recover coins asks first, with its fee.
    final t0 = widget.tx;
    final needsSpendBack = t0.needsSpendBack;
    final paidRequest = !t0.incoming && (t0.checkout != null || t0.isInvoice);
    final anchor = paidRequest ? HelpAnchor.requests : HelpAnchor.sending;
    // The core would refuse the recovery now: say why, with no fee to confirm.
    final notNow = recoverNotNowText(
      context.l10n,
      needsSpendBack: needsSpendBack,
      recoverable: t0.recoverable,
      recovery: t0.recovery,
      paidRequest: paidRequest,
    );
    if (notNow != null) {
      showEToast(context, notNow, tone: ETone.info);
      return;
    }
    final CancelChoice choice;
    if (needsSpendBack) {
      choice = CancelChoice.cancelForSure;
    } else {
      choice = await showCancelTxDialog(context, t0) ?? CancelChoice.keep;
    }
    if (!choice.cancels || !mounted) return;
    final tell = _teller();
    _busy(true);
    final id = t0.id;
    final n = ref.read(deskProvider.notifier);
    final wallet = ProviderScope.containerOf(context, listen: false);
    var asked = true;
    CancelResult result;
    try {
      result = await cancelAsked(
        cancel: () => n.cancelTx(id),
        confirmSpendBack: () async {
          // Its details are gone: nothing to ask on, so the answer says it is not cancelled.
          if (!mounted) return asked = false;
          // No busy button under the dialog.
          _busy(false);
          final yes = await _confirmRecover(id, anchor: anchor);
          _busy(yes);
          return yes;
        },
        spendBack: () => n.recoverTx(id),
        needsSpendBack: needsSpendBack,
        inBlock: () async {
          await n.syncNow();
          final now = wallet.read(deskProvider).txs?.where((t) => t.id == id).firstOrNull;
          return now != null && (now.state == TxState.confirming || now.state == TxState.confirmed);
        },
      );
      if (!asked) result = CancelResult.needsSpendBack;
    } on Object catch (e) {
      _busy(false);
      tell((on) => showEToast(on, on.l10n.deskTxNotCancelled, text: deskErrorText(e, on.l10n), tone: ETone.risk));
      return;
    }
    _busy(false);
    // The node already has a receive: not a failure, the payment is on its way (as the phone says).
    if (t0.incoming && (result == CancelResult.onChain || result == CancelResult.inPool)) {
      if (mounted) setState(() => _onNetworkFor = id);
      tell((on) => showEToast(on, on.l10n.txDetailsCancelRefusedOnNetwork, tone: ETone.info));
      unawaited(n.refresh());
      return;
    }
    // Sent already: the refresh shows it confirmed.
    if (result == CancelResult.onChain) unawaited(n.refresh());
    final ended = result;
    tell((on) => _cancelToast(on, ended));
  }

  /// The toast for a Cancel that ended with [result]. Calm tones only: a retry is information,
  /// not alarm; a node that did not answer is a warning.
  void _cancelToast(BuildContext on, CancelResult result) {
    switch (result) {
      case CancelResult.cancelled:
        showEToast(on, on.l10n.deskTxCancelled, tone: ETone.ok);
      default:
        showCancelAnswerToast(on, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    final l = context.l10n;
    final t = widget.tx;
    ref.listen(txMoreShotProvider, (_, open) {
      if (open && !_more) setState(() => _more = true);
    });
    final total = t.amount + (t.incoming ? 0 : t.fee);
    // One Cancel for every payment not yet in a block, posted included (the core's flag); what
    // the cancel does is the core's answer (cancelAsked), never the state.
    // A request this wallet issued takes its actions from the Invoice block. A paid invoice's
    // payment and a checkout payment have their Cancel here, as a send: the invoice's time, the
    // issuer's withdraw and the service's report change only the words around it.
    // An incoming payment this wallet signed: for receiveCancelHold after, Cancel stays away and
    // the status box says when it comes (incomingCancelAt).
    final waitingIncoming = t.incoming && t.state == TxState.waitingRecipient && !t.fromBackup && !t.isInvoice && t.cancellable;
    final hold = waitingIncoming
        ? incomingCancelAt(
            signedAt: t.startedAt ?? t.created,
            now: ref.watch(deskClockProvider)(),
            senderCancelled: t.senderCancelled,
          )
        : null;
    _tickWhile(hold != null && !hold.offered);
    // What the time limit of a payment still waiting or posted means, if it has one.
    final height = ref.watch(deskProvider.select((s) => s.status?.nodeHeight));
    final tip = height == 0 ? null : height;
    final past = t.signedPastLimit(tip);
    final ttl = t.expiryHeight != null && !t.fromBackup && !t.recovering && (t.state == TxState.waitingRecipient || t.state == TxState.posted)
        ? ttlLineAt(l, BigInt.from(t.expiryHeight!), tip == null ? null : BigInt.from(tip), incoming: t.incoming, signed: t.signedUnmined, recoverable: t.needsSpendBack && t.recoverable)
        : null;
    final unmined = t.state == TxState.waitingRecipient || t.state == TxState.posted;
    final cancelable = !t.fromBackup &&
        (!t.isInvoice || !t.incoming || t.checkout != null) &&
        t.cancellable &&
        // The core refuses a cancel while the coins are on their way back.
        !t.recovering &&
        unmined &&
        (!t.incoming || ((hold?.offered ?? true) && _onNetworkFor != t.id));
    // A send through a paired contact's mailbox (no address; LEPIC keeps it as an export):
    // its answer comes back by itself, so there is no file to finalize.
    final mailboxName = deskTxMailboxName(ref, t, any: true);
    final mailboxPairing = mailboxName == null
        ? null
        : switch (t.pairingId ?? ref.watch(deskPairingSlateProvider(t.slateId)).value?.pairingId) {
            final id? => ref.watch(deskPairingByIdProvider(id)),
            null => null,
          };
    // The paired contact behind the mailbox and its Epicbox address: Cancel and send to their public Epicbox address
    // needs one (trust policy, mailboxResendOffer).
    final mailboxContact = mailboxPairing?.contactId == null
        ? null
        : (ref.watch(deskProvider.select((s) => s.contacts)) ?? const <Contact>[]).where((x) => x.id == mailboxPairing!.contactId).firstOrNull;
    final resendAddress = trustAddressOf(mailboxContact?.epicbox, mailboxPairing);
    final resendOffer = mailboxName != null && !t.incoming && t.state == TxState.waitingRecipient && !t.canSendAgain && mailboxPairing != null
        ? mailboxResendOffer(
            relationshipOf(inContacts: mailboxContact != null, epicboxAddress: mailboxContact?.epicbox, pairing: mailboxPairing),
            t.created,
            ref.watch(deskClockProvider)(),
          )
        : null;
    final finalizable = !t.fromBackup && !t.incoming && !t.isInvoice && t.byFile && t.state == TxState.waitingRecipient && mailboxName == null;
    // The node does not have it: posted again only from here (android-17).
    final repostable = !t.fromBackup && !t.isInvoice && t.notPosted && !past && !t.recovering;
    final sendAgain = t.canSendAgain && !past && !t.recovering;
    // A payment to a paired contact's request: the contact's own steps.
    final paid = !t.incoming ? ref.watch(deskInvoicesProvider)?.invoiceOfTx(t.id) : null;
    final paidTo = paid?.pairingId;
    final contactName = paidTo == null ? '' : ref.watch(deskPairingNameProvider(paidTo));
    final steps = paidTo != null
        ? _paidSteps(l, t, paid!, contactName)
        // The mailbox steps are the payer's; the payee's are the usual receive steps.
        : mailboxName != null && !t.incoming && !t.canSendAgain
        ? _mailboxSteps(l, t, mailboxName, mailboxPairing?.homeRelay ?? '')
        : _steps(l, t);
    // The payment's actions: a destructive Cancel at the start, the way on (Finalize, Post
    // again, Send again) at the end.
    final busy = _cancelling || ref.watch(resendingTxsProvider.select((s) => s.contains(t.key)));
    final cancel = cancelable
        ? EButton(
            label: busy ? l.deskTxCancelling : (t.incoming ? l.deskTxCancelIncomingAction : l.deskTxCancelOutgoingAction),
            icon: EIcons.cancel,
            // A receive's Cancel is a tidy-up for a payment the sender never posted, so
            // it stays quiet; a send's unlocks funds.
            kind: t.incoming && !t.senderCancelled ? EBtnKind.ghost : EBtnKind.danger,
            size: EBtnSize.sm,
            busy: busy,
            onPressed: _cancel,
          )
        : null;
    final epic1 = ref.watch(deskApiProvider).epic1;
    final answer = answerToSend(ref, epic1, t.slateId, t.epic1Via, waits: !t.incoming && !t.isInvoice && t.state == TxState.waitingRecipient && !t.recovering);
    final onward = <Widget>[
      if (answer != null)
        EButton.primary(
          label: l.deskIpCheckTitle,
          size: EBtnSize.sm,
          onPressed: busy ? null : () => _checkAnswer(epic1!, answer.slateId),
        ),
      // An unanswered mailbox send: after a day the main action, at seven days second to
      // Cancel (trust policy). Only with the contact's Epicbox address.
      if (resendOffer != null && resendAddress != null && t.fee != 0)
        resendOffer.resendPrimary
            ? EButton.primary(
                key: deskTxResendKey,
                label: l.mailboxResendTitleShort,
                icon: EIcons.send,
                size: EBtnSize.sm,
                busy: busy,
                onPressed: busy ? null : () => _resend(mailboxName!, resendAddress),
              )
            : EButton(
                key: deskTxResendKey,
                label: l.mailboxResendTitleShort,
                icon: EIcons.send,
                size: EBtnSize.sm,
                busy: busy,
                onPressed: busy ? null : () => _resend(mailboxName!, resendAddress),
              ),
      if (sendAgain)
        EButton.primary(
          label: context.l10n.deskTxSendAgain,
          icon: EIcons.refresh,
          size: EBtnSize.sm,
          busy: busy,
          onPressed: _sendAgain,
        ),
      if (repostable && NetGate.killSwitch) FinishedPaymentActions(tx: t),
      if (repostable && !NetGate.killSwitch)
        EButton.primary(
          label: l.deskTxBroadcastAgain,
          icon: EIcons.refresh,
          size: EBtnSize.sm,
          busy: busy,
          onPressed: _broadcastAgain,
        ),
      if (finalizable)
        EButton.primary(
          label: l.deskTxFinalize,
          icon: EIcons.fileDown,
          size: EBtnSize.sm,
          onPressed: () => ref.read(deskNavProvider.notifier).go(DeskRoute.finalize),
        ),
      // The last resort, last: the payment's coins back to this wallet.
      if (showsRecover(
            recoverable: t.recoverable,
            onNetwork: t.onNetwork,
            issuerPosted: paid?.servicePosted ?? false,
            givenOut: t.epic1Via != null || (t.counterparty == null && t.pairingId == null),
            nodePost: t.nodePost,
            pastLimit: past,
            recovering: t.recovering,
          ) &&
          !t.fromBackup)
        EButton(
          key: deskTxRecoverKey,
          label: l.txDetailsRecoverCoins,
          icon: EIcons.refresh,
          size: EBtnSize.sm,
          busy: busy,
          onPressed: busy ? null : _recover,
        ),
    ];
    final actions = cancel == null && onward.isEmpty ? null : TxActionBar(leading: cancel, trailing: onward);
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showTitle) ...[
          TxPanelTitle(tx: t, fallback: t.isInvoice ? l.deskInvActBlock : (t.incoming ? l.deskActDetailReceived : l.deskActDetailSent)),
          SizedBox(height: Sp.x4),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TxIcon(t, size: 44.u),
            SizedBox(width: Sp.x4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FitMoney(
                    t.incoming ? t.amount : -t.amount,
                    // The details are where an amount is inspected: every decimal.
                    surface: AmountSurface.exact,
                    sign: !txAsked(t),
                    sizes: const [Fs.h2, Fs.h3, Fs.lg, Fs.md],
                    weight: FontWeight.w500,
                    color: t.state == TxState.cancelled ? c.txCancelled : (txAsked(t) ? c.text : (t.incoming ? c.txReceived : c.txSent)),
                  ),
                  // Not money yet: the row's caption, by the big amount too.
                  if (txAsked(t) && t.state == TxState.waitingRecipient) Text(context.l10n.deskInvUnpaid, style: ts.caption),
                  const SizedBox(height: 2),
                  if (t.otherWallet || t.deviceName != null)
                    Text(whoOf(l, t), style: ts.small)
                  else if (t.foundByScan && t.contactName == null)
                    Text(t.foundDuring == FoundDuring.restore ? l.deskTxHeadRestored : l.deskTxHeadFoundOnChain, style: ts.small)
                  else if (t.fromBackup && t.counterparty == null)
                    Text(l.deskTxHeadBackup, style: ts.small)
                  else if (mailboxName == null && viaOf(t) != null)
                    // Only the path is known: "via file", not "to file".
                    Text(viaPhrase(l, viaOf(t)!), style: ts.small)
                  else
                    Text.rich(
                      TextSpan(
                        children: [
                          // The name sits in its own style: split the sentence at a marker.
                          for (final (i, part) in (t.incoming ? l.deskTxHeadFrom('\u0001') : l.deskTxHeadTo('\u0001')).split('\u0001').indexed) ...[
                            if (i > 0)
                              mailboxName != null
                                  ? TextSpan(text: mailboxName, style: TextStyle(color: c.text))
                                  : TextSpan(
                                      text: fileNameOf(t) ?? whoOf(l, t),
                                      style: whoIsAddress(t) ? ts.mono(size: Fs.xs, color: c.text) : TextStyle(color: c.text),
                                    ),
                            TextSpan(text: part),
                          ],
                        ],
                      ),
                      style: ts.small,
                    ),
                  if (whoTip(l, t) != null && !(t.fromBackup && t.counterparty == null)) ...[const SizedBox(height: 2), Text(whoTip(l, t)!, style: ts.small.copyWith(color: c.faint))],
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: Sp.x4),
        if (!t.isInvoice)
          Container(
            padding: EdgeInsets.symmetric(horizontal: Sp.x3, vertical: Sp.x2p5),
            decoration: BoxDecoration(
              color: c.s2,
              borderRadius: BorderRadius.circular(Rad.sm),
              border: Border.all(color: c.line),
            ),
            child: Row(
              children: [
                TxStateMark(t),
                SizedBox(width: Sp.x3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // The words on the badge, the meaning under it.
                      if (t.incoming && t.senderCancelled && t.state == TxState.waitingRecipient) ...[
                        EBadge(l.txStatusSenderCancelled, key: const ValueKey('tx-sender-cancelled'), tone: ETone.neutral),
                        SizedBox(height: Sp.x1),
                      ] else if (t.incoming && t.senderPosted && t.state == TxState.waitingRecipient) ...[
                        EBadge(l.txStatusSenderPosted, key: const ValueKey('tx-sender-posted'), tone: ETone.info),
                        SizedBox(height: Sp.x1),
                      ],
                      if (deskShowsSealed(ref, t)) ...[const Epic1SealedBadge(), SizedBox(height: Sp.x1)],
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              resendOffer != null
                                  ? (resendOffer.gone ? l.mailboxNotPickedUp : l.mailboxNotAnswered)
                                  : mailboxName != null && !t.incoming && t.state == TxState.waitingRecipient && !t.canSendAgain
                                  ? l.txStatusWaitingFor(mailboxName)
                                  : t.recovering
                                  ? recoveryLine(l, t.recovery)!
                                  : answer != null
                                  ? l.deskIpStepReceived
                                  : _now(l, t, past: past),
                              key: const ValueKey('tx-status-line'),
                              style: ts.body,
                            ),
                          ),
                          // The linked device's word, not yet the chain's: where it comes from.
                          if (t.deviceName != null && deskStatusFromDevice(t)) deskDeviceStatusInfo(l, t),
                        ],
                      ),
                      // In a block: its page in the explorer, under the status as on the phone. A
                      // link in the column, not a button beside it: the status keeps its width in a
                      // narrow pane and at a large text size.
                      if (_explorerUrl(t) case final url?) ...[
                        SizedBox(height: Sp.x1),
                        ELink(
                          key: const ValueKey('tx-explorer-open'),
                          label: l.txDetailsExplorerOpen,
                          onPressed: () => unawaited(_openExplorer(url)),
                        ),
                      ],
                      // The recipient's own words with its refusal (ADR 0072): plain text, never a link.
                      if (!t.incoming && t.receiverDeclined && cleanInvoiceText(t.receiverDeclinedNote).isNotEmpty) ...[
                        SizedBox(height: Sp.x1),
                        Text(
                          l.txDetailsReceiverNote(cleanInvoiceText(t.receiverDeclinedNote)),
                          key: const ValueKey('tx-receiver-note'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: ts.small,
                        ),
                      ],
                      // A block the network replaced touched it: the same line as the phone's.
                      if (deskReorgNote(l, t) case final note?) ...[
                        SizedBox(height: Sp.x1),
                        Text(note, key: const ValueKey('tx-reorg-note'), style: ts.small),
                      ],
                      // A payment still open with a cutoff: what the cutoff means for it, as the phone says it.
                      if (ttl != null) ...[
                        SizedBox(height: Sp.x1),
                        Text(ttl, key: const ValueKey('tx-ttl'), style: ts.small),
                      ],
                      // Gone from the relay after seven days: the line says so.
                      if (resendOffer?.gone ?? false) ...[
                        SizedBox(height: Sp.x1),
                        Text(l.mailboxNeverPickedUp(mailboxName!), key: const ValueKey('tx-mailbox-gone'), style: ts.small),
                      ],
                      if (t.otherWallet && !t.fromBackup && t.receivedOn == null) ...[
                        SizedBox(height: Sp.x1),
                        ELink(
                          key: const ValueKey('tx-other-wallet-help'),
                          label: l.txOtherWalletMore,
                          onPressed: () => ref.read(deskNavProvider.notifier).go(DeskRoute.settingsHelp, HelpAt.topic(HelpId.otherWallet)),
                        ),
                      ],
                      // Its sender cancelled it: Cancel is there at once, with no line to weigh.
                      if (hold != null && !hold.senderCancelled && !hold.offered) ...[
                        SizedBox(height: Sp.x1),
                        DeskCancelNote(key: const ValueKey('tx-cancel-hold'), text: l.txDetailsCancelHold(hold.holdMinutesLeft), anchor: HelpAnchor.receiving),
                      ],
                      if (recoveryLine(l, t.recovery, onNetwork: t.onNetwork) case final line? when !t.recovering) ...[
                        SizedBox(height: Sp.x1),
                        Text(line, key: deskTxRecoveryKey, style: ts.small),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        // Waiting for a paired contact's answer: its keys changed meanwhile, or its relay is
        // silent.
        if (mailboxName != null && !t.incoming && t.state == TxState.waitingRecipient && mailboxPairing != null) ..._mailboxNotices(l, mailboxName, mailboxPairing),
        // Inline, the bar comes first: Cancel, Send again and Finalize are seen without scrolling.
        if (actions != null && widget.frame == null) ...[
          SizedBox(height: Sp.x4),
          actions,
          SizedBox(height: Sp.x2),
        ],
        // An invoice-flow transaction: the invoice behind it, in the Invoices page's words. A
        // checkout payment has its own lines above and no contact to answer again.
        if (t.isInvoice && t.checkout == null) TxInvoiceBlock(tx: t),
        DeskInPersonReceivedAgain(tx: t),
        // An invoice has no status card, so its recovery, its limit and its seal go under the invoice.
        if (t.isInvoice && t.recovering) ...[
          SizedBox(height: Sp.x2),
          Text(recoveryLine(l, t.recovery)!, key: deskTxRecoveryKey, style: ts.small),
        ] else if (t.isInvoice && past) ...[
          SizedBox(height: Sp.x2),
          Text(ttl!, key: const ValueKey('tx-ttl'), style: ts.small),
        ],
        if (t.isInvoice && deskShowsSealed(ref, t)) ...[
          SizedBox(height: Sp.x2),
          const Align(alignment: AlignmentDirectional.centerStart, child: Epic1SealedBadge()),
        ],
        if (paidTo != null && t.isInvoice && t.state != TxState.cancelled && !t.recovering) ...[_Sub(l.deskTxSubProgress), for (final (i, st) in steps.indexed) _TimelineStep(step: st, last: i == steps.length - 1)],
        if (t.state != TxState.cancelled && !t.recovering && !t.senderCancelled && !t.fromBackup && !t.isInvoice && !t.otherWallet) ...[
          _Sub(l.deskTxSubProgress),
          // An ordinary payment's five shared steps.
          if (payHasSteps(t) && paidTo == null)
            DeskPaymentSteps(tx: t, vertical: true)
          else
            for (final (i, st) in steps.indexed) _TimelineStep(step: st, last: i == steps.length - 1),
        ],
        _SubBar(
          l.deskTxSubDetails,
          [
            // The payment's facts as text (the phone's Copy details).
            if (t.slateId.isNotEmpty)
              ECopyButton(
                key: const ValueKey('tx-copy-details'),
                text: _detailsText(l, t),
                label: l.payCopyDetails,
                withLabel: true,
              ),
            if (t.restored)
              EButton(
                label: _typed(t) ? l.deskTxDetailsEdit : l.deskTxDetailsAdd,
                icon: _typed(t) ? EIcons.pencil : EIcons.plus,
                kind: EBtnKind.ghost,
                size: EBtnSize.inline,
                onPressed: () => showTxDetailsDialog(context, t),
              ),
            if (t.deviceName == null)
              EButton(
                label: t.labelText == null ? l.deskTxLabelAdd : l.deskTxLabelEdit,
                icon: EIcons.pencil,
                kind: EBtnKind.ghost,
                size: EBtnSize.inline,
                onPressed: () => ref.read(txLabelEditingProvider.notifier).open(t.key, txLabelDetailPlace),
              ),
          ],
        ),
        EFacts(labelWidth: 96.u, [
          (l.deskTxFactDate, Text(dateTimeOf(l, t, at: t.settledAt))),
          // Through the pairing: the contact, never the mailbox as an address (DESIGN 1.3).
          if (mailboxName != null)
            (
              t.incoming ? l.deskTxFactFrom : l.deskTxFactTo,
              Column(
                key: const ValueKey('tx-fact-pairing'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(mailboxName), Text(l.sendRecipientPairing(mailboxName, l.sendRoutePairedInline), style: ts.small)],
              ),
            )
          else if (t.counterparty != null)
            (
              // The phone's words, so the row is found the same way (Add to contacts under it).
              t.method == TxMethod.file || t.toSelf ? (t.incoming ? l.deskTxFactFrom : l.deskTxFactTo) : (t.incoming ? l.txDetailsReceivedFrom : l.txDetailsSentTo),
              _withTag(
                t,
                ManualField.counterparty,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: t.method == TxMethod.file
                              ? EMiddleEllipsis(fileNameOf(t)!, style: ts.mono(size: Fs.xs))
                              : Padding(padding: const EdgeInsets.only(top: 2), child: EFullAddress(t.counterparty!)),
                        ),
                        ECopyButton(text: t.counterparty!, label: l.deskTxCopyAddress),
                      ],
                    ),
                    if (_offerContact(t))
                      EButton(
                        key: const ValueKey('tx-add-contact'),
                        label: l.txDetailsAddToContacts,
                        icon: EIcons.userPlus,
                        kind: EBtnKind.ghost,
                        size: EBtnSize.inline,
                        onPressed: () => ref.read(deskNavProvider.notifier).go(DeskRoute.contacts, ContactsArgs(adding: true, address: t.counterparty, fromTx: t.id)),
                      ),
                  ],
                ),
              ),
            ),
          if (!t.otherWallet)
            (
              l.deskTxFactMethod,
              t.foundByScan
                  ? _withTag(t, ManualField.transport, Text(restoredMethodOf(l, t) ?? '–'))
                  : Text(methodLabelOf(l, t, mailbox: mailboxName != null)),
            ),
          // A move: what went from one side of the wallet to the other, and its fee (no total).
          if (t.move case final m?) ...[(l.txMovedAmount, EMoney(m.amount.toInt(), surface: AmountSurface.exact)), (l.deskTxFactFee, EMoney(t.fee, surface: AmountSurface.exact))]
          else ...[
            (l.deskTxFactAmount, EMoney(t.amount, surface: AmountSurface.exact)),
            // The other device paid the fee; the amount this wallet saw leave includes it.
            if (!t.incoming && t.otherWallet) (l.deskTxFactFee, Text(l.txDetailsFeeInAmount))
              else if (!t.incoming) ...[(l.deskTxFactFee, EMoney(t.fee, surface: AmountSurface.exact)), (l.deskTxFactTotal, EMoney(total, weight: FontWeight.w600, surface: AmountSurface.exact))],
          ],
          if (t.delivery case final d? when t.pending) (l.txDetailsDelivery, Text(deliveryWord(l, d), key: deskTxDeliveryKey)),
          if (t.nodePost case final p? when !nodeUnchecked(p) && ((t.pending && t.height == null) || t.state == TxState.cancelled)) (l.txDetailsNodeReply, Text(nodeAnswer(l, p), key: deskTxNodeReplyKey)),
          // The same word as Send's field and its review; the line under it says which way it went.
          if (t.message != null)
            (
              l.deskTxFactMessage,
              Column(
                key: const ValueKey('tx-message'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.message!),
                  // Never delivered, or cancelled before the recipient signed: not "Sent to the recipient".
                  if (t.incoming || !t.messageBySender || !(t.canSendAgain || (t.state == TxState.cancelled && t.cancelFinal == null)))
                    Text(messageHint(l, incoming: t.incoming, bySender: t.messageBySender), style: ts.small),
                ],
              ),
            ),
          // Never sent: only this device and its exported data hold it.
          if (t.note != null && t.note!.trim().isNotEmpty)
            (
              l.deskTxDetailsNote,
              Column(
                key: const ValueKey('tx-private-note'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_withTag(t, ManualField.note, Text(t.note!)), Text(l.txDetailsNoteHelper, style: ts.small)],
              ),
            ),
        ]),
        if (_typed(t)) ...[SizedBox(height: Sp.x2), ManualTag(t, t.manualFields.firstWhere((f) => f != ManualField.label))],
        // The phone's explorer row: above the fold, once the payment is in a block.
        if (_explorerUrl(t) case final url?) ...[
          SizedBox(height: Sp.x3),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ECopyButton(key: const ValueKey('tx-explorer-link'), text: url, label: l.txDetailsExplorerLink, withLabel: true),
          ),
        ],
        // Advanced › Technical details: the fold, or a small More link that shows the same rows
        // for this view only (the switch stays off). Report a problem carries the slate id either way.
        if (advancedHas(ref, AdvancedFeature.technicalDetails)) ...[
          SizedBox(height: Sp.x5),
          EDetails(title: l.deskTxTechTitle, child: _techFacts(t, l, ts)),
        ] else ...[
          SizedBox(height: Sp.x3),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ELink(
              key: const ValueKey('tx-more'),
              label: _more ? l.deskTxLess : l.deskTxMore,
              onPressed: () => setState(() => _more = !_more),
            ),
          ),
          ExpandFade(
            open: _more,
            child: Padding(
              padding: EdgeInsets.only(top: Sp.x3),
              child: _techFacts(t, l, ts),
            ),
          ),
        ],
        // The end of the details of a row another wallet made: the quiet "link this device" offer
        // goes here (Linked devices).
        if (t.otherWallet && t.receivedOn == null) DeskSentFromOtherWalletOffer(incoming: t.incoming, thirdInstall: t.thirdInstall),
      ],
    );
    return widget.frame?.call(details, actions) ?? details;
  }

  /// What Copy details puts on the clipboard: who, how much, where it stands, when, its id.
  String _detailsText(AppLocalizations l, Tx t) {
    final (word, _) = payStatusWithMailbox(l, t, t.contactName);
    return [
      titleOf(l, t),
      epicTextL(l, t.incoming ? t.amount : -t.amount, surface: AmountSurface.exact, signed: true),
      word,
      '${l.payStarted}: ${dateTimeOf(l, t, at: t.startedAt)}',
      '${l.txDetailsSlateId}: ${t.slateId}',
    ].join('\n');
  }

  /// An address no contact holds yet, of a payment that names one (not a file, a mining
  /// reward or a payment to this wallet): the phone's Add to contacts.
  bool _offerContact(Tx t) {
    final address = t.counterparty;
    if (address == null || t.contactName != null || t.toSelf || t.coinbase || t.method == TxMethod.file) return false;
    final to = parseRecipient(address);
    if (!recipientShaped(to)) return false;
    final contacts = ref.watch(deskProvider.select((s) => s.contacts)) ?? const <Contact>[];
    return !contacts.any((c) => c.addresses.any((a) => parseRecipient(a).address == to.address));
  }

  /// Whether the user has typed a sender, method or note on this scan find.
  bool _typed(Tx t) => t.manualFields.any((f) => f != ManualField.label);

  /// [value] with a pen after it when the user typed [field]; the one "Added by you" line sits
  /// under the details.
  Widget _withTag(Tx t, ManualField field, Widget value) => t.manualFields.contains(field)
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(child: value),
            SizedBox(width: Sp.x1),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: ExcludeSemantics(child: Icon(EIcons.pencil, size: 12.u, color: context.dc.faint)),
            ),
          ],
        )
      : value;

  /// A request a paired contact sent, paid: Paid, Delivered to its relay, Posted
  /// by it, the confirmations. Posted is done once the core has the node's word; the
  /// service's report is its word, shown under the step.
  List<_Step> _paidSteps(AppLocalizations l, Tx t, IncomingInvoice paid, String name) {
    final state = paid.state;
    final posted = state == PayState.posted || state == PayState.confirming || state == PayState.completed || t.state == TxState.confirming || t.state == TxState.confirmed;
    // Past its time or withdrawn says nothing about the delivery: the payment's own record does.
    final delivered = posted || paid.servicePosted || (state != PayState.notDelivered && t.openDelivery == null);
    final inBlock = t.state == TxState.confirming || t.state == TxState.confirmed;
    final done = t.state == TxState.confirmed || state == PayState.completed;
    return [
      _Step(l.reqTlPaid, _S.done, ''),
      _Step(l.reqTlDelivered, delivered ? _S.done : _S.now, '', sub: delivered ? null : deliveryWord(l, t.openDelivery ?? TxDelivery.failed)),
      _Step(l.reqTlPosted(name), posted ? _S.done : (delivered ? _S.now : _S.todo), '', sub: !posted && paid.servicePosted ? l.deskInvPaySaysPosted(name) : null),
      _Step(
        done ? l.reqTlConfirmed : l.reqTlConfirming,
        done ? _S.done : (inBlock ? _S.now : _S.todo),
        '',
        sub: inBlock && !done ? l.reqTlConfirmingHint(t.confirmations, t.confirmationsNeeded) : null,
      ),
    ];
  }

  /// A send through a paired contact's mailbox (DESIGN 1.3): sent through it, the contact's
  /// answer, posted, the confirmations.
  List<_Step> _mailboxSteps(AppLocalizations l, Tx t, String name, String relay) {
    final waiting = t.state == TxState.waitingRecipient;
    final posted = t.onNetwork;
    final inBlock = t.state == TxState.confirming || t.state == TxState.confirmed;
    return [
      _Step(
        l.txStepSentMailbox(name),
        _S.done,
        timeOf(t),
        sub: relay.isEmpty ? null : l.contactDeliveredVia(relay),
      ),
      _Step(l.txStepAnswerFrom(name), waiting ? _S.now : _S.done, '', sub: waiting ? l.txStepCollecting(name) : null),
      // Then the shared steps' words (payStepList).
      _Step(postedStepWord(l, t), posted ? _S.done : (!waiting && !inBlock ? _S.now : _S.todo), ''),
      ...payStepList(l, t, name: name).skip(3),
    ];
  }

  /// The warn notices on a send waiting for [name]'s answer: keys changed, relay silent.
  List<Widget> _mailboxNotices(AppLocalizations l, String name, PairingRecord p) => [
    if (p.state == PairingState.keysChanged) ...[
      SizedBox(height: Sp.x3),
      ENotice(key: const ValueKey('tx-mailbox-keys'), title: l.contactKeysChangedTitle(name), text: l.contactKeysChangedBody, tone: ETone.warn),
    ] else if (p.relayDown && !ref.watch(connectionGraceProvider)) ...[
      SizedBox(height: Sp.x3),
      ENotice(key: const ValueKey('tx-mailbox-relay'), title: l.contactRelayDownTitle(name), text: l.contactRelayDownBody, tone: ETone.warn),
    ],
  ];

  List<_Step> _steps(AppLocalizations l, Tx t) {
    // The steps happened when this wallet took the slate, not when the block came.
    final at = t.startedAt ?? t.created;
    String hm(Duration d) => timeOf(Tx(id: 0, slateId: '', direction: t.direction, state: t.state, method: t.method, amount: 0, fee: 0, created: at.add(d)));
    if (t.coinbase || t.foundByScan) {
      return [
        _Step(t.coinbase ? l.deskTxStepMined : foundTexts(l, t).step, _S.done, hm(Duration.zero), sub: t.coinbase ? null : foundTexts(l, t).note),
        if (t.coinbase)
          _Step(l.deskTxStepSpendable, t.immature ? _S.now : _S.done, '', sub: t.immature ? l.deskTxStepBlocksToGo(t.blocksToMature) : null)
        else
          _Step(l.deskTxStepSpendable, _S.done, ''),
      ];
    }
    // A payment another linked device made: the five shared steps, as every other payment.
    return payStepList(l, t, name: t.contactName, times: true);
  }
}

/// The step list's types are the shared ones ([PayStep]): the payment steps on Overview and
/// Send read the same record the same way.
typedef _S = PayStepState;
typedef _Step = PayStep;

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({required this.step, required this.last});

  final _Step step;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    // The phone tracker's stepper: round nodes, a green check done, a blue ring now,
    // a grey ring to come.
    final mark = Container(
      width: 20.u,
      height: 20.u,
      decoration: BoxDecoration(
        color: step.state == _S.done ? c.ok : c.s1,
        shape: BoxShape.circle,
        border: step.state == _S.done ? null : Border.all(color: step.state == _S.now ? c.info : c.lineStrong, width: 2),
      ),
      child: step.state == _S.done ? Icon(EIcons.check, size: 13.u, color: c.bg) : null,
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20.u,
            child: Column(
              children: [
                mark,
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      color: step.state == _S.done ? c.ok : c.lineStrong,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: Sp.x3),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : Sp.x4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: step.state == _S.todo ? ts.body.copyWith(color: c.faint, fontWeight: FontWeight.w500) : ts.strong,
                  ),
                  if (step.sub != null) Text(step.sub!, style: ts.small.copyWith(color: c.faint)),
                ],
              ),
            ),
          ),
          Text(
            step.time,
            style: ts.mono(size: Fs.xs, color: c.faint),
          ),
        ],
      ),
    );
  }
}

/// A payment's actions on one line: [leading] (Cancel, destructive) at the start, [trailing]
/// (the way on, its primary last) at the end; in a narrow pane the end group goes under it.
class TxActionBar extends StatelessWidget {
  const TxActionBar({super.key, this.leading, this.trailing = const []});

  final Widget? leading;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final end = Wrap(alignment: WrapAlignment.end, spacing: Sp.x2, runSpacing: Sp.x2, crossAxisAlignment: WrapCrossAlignment.center, children: trailing);
    final lead = leading;
    if (lead == null) return Align(alignment: AlignmentDirectional.centerEnd, child: end);
    if (trailing.isEmpty) return Align(alignment: AlignmentDirectional.centerStart, child: lead);
    return OverflowBar(
      alignment: MainAxisAlignment.spaceBetween,
      spacing: Sp.x3,
      overflowSpacing: Sp.x2,
      overflowAlignment: OverflowBarAlignment.end,
      children: [lead, end],
    );
  }
}

/// A payment's [TxActionBar] pinned at a page's bottom (the narrow Activity's detail page):
/// the pane's foot in the page's gutter, a hairline over it.
class TxPageActions extends StatelessWidget {
  const TxPageActions({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    return Container(
      key: const ValueKey('tx-page-actions'),
      padding: EdgeInsets.symmetric(horizontal: MediaQuery.sizeOf(context).width < Bp.phone ? Sp.x4 : Sp.x6, vertical: Sp.x3),
      decoration: BoxDecoration(color: c.s1, border: Border(top: BorderSide(color: c.line))),
      child: child,
    );
  }
}

/// A sub-header with ghost buttons at its end.
class _SubBar extends StatelessWidget {
  const _SubBar(this.title, this.actions);

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: Sp.x6, bottom: Sp.x2),
    // The buttons drop under the title when the panel is too narrow for both.
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: Sp.x1,
      children: [
        Semantics(header: true, child: Text(title, style: context.ts.label)),
        Wrap(spacing: Sp.x1, children: actions),
      ],
    ),
  );
}

class _Sub extends StatelessWidget {
  const _Sub(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: Sp.x6, bottom: Sp.x3),
    child: Semantics(header: true, child: Text(title, style: context.ts.label)),
  );
}

/// Asks before cancelling an unfinished send, or an incoming payment the node has not seen.
/// Null and [CancelChoice.keep] both mean don't cancel. One cancel; the core's answer says what
/// happens next (cancelAsked). A paid invoice or checkout payment asks [confirmDeskRecover]
/// instead.
Future<CancelChoice?> showCancelTxDialog(BuildContext context, Tx t) => showEDialog<CancelChoice>(
  context,
  builder: (context) {
    final l = context.l10n;
    // Nothing this wallet signed has left it while the send waits for the recipient.
    final mayGoThrough = t.state != TxState.waitingRecipient;
    // A checkout payment is to the shop's domain; whoOf names the row ("Payment to ...").
    final who = switch (t.checkout) {
      final c? => c.domain ?? l.deskCoUnknownRequester,
      null => whoOf(l, t),
    };
    final anchor = t.incoming ? HelpAnchor.receiving : HelpAnchor.sending;
    // One calm sentence, the buttons say the rest; a received payment
    // is checked against the network first.
    return EDialog(
      title: t.incoming ? l.deskTxCancelIncomingTitle : l.deskTxCancelOutgoingTitle,
      icon: EIcons.cancel,
      tone: ETone.neutral,
      // The amount as the details show it, exact, kept on one line with its unit.
      description: t.incoming
          ? l.txDetailsCancelReceiveBody
          : keepNumbersWithUnits(
              mayGoThrough
                  ? (viaOf(t) != null
                        ? l.deskTxCancelNotPostedViaBody(EMoney.figure(l, t.amount, surface: AmountSurface.exact), viaPhrase(l, viaOf(t)!))
                        : l.deskTxCancelNotPostedBody(EMoney.figure(l, t.amount, surface: AmountSurface.exact), who))
                  : (viaOf(t) != null
                        ? l.deskTxCancelOutgoingViaBody(EMoney.figure(l, t.amount, surface: AmountSurface.exact), viaPhrase(l, viaOf(t)!))
                        : l.deskTxCancelOutgoingBody(EMoney.figure(l, t.amount, surface: AmountSurface.exact), who)),
            ),
      body: DeskCancelNote(anchor: anchor, inDialog: true),
      // Named by outcome (B-04): Keep outlined, the cancel in its risk outline.
      actions: [
        EButton(label: l.deskTxCancelKeep, onPressed: () => Navigator.pop(context, CancelChoice.keep)),
        EButton(
          label: t.incoming ? l.deskTxCancelIncomingAction : l.deskTxCancelOutgoingAction,
          kind: EBtnKind.danger,
          onPressed: () => Navigator.pop(context, CancelChoice.cancelForSure),
        ),
      ],
    );
  },
);

/// Asks before a spend back of the send's coins, with its fee on a line of its own and "How
/// cancelling works" under it, opening Help at [anchor]: Recover, Cancel when the core says only
/// a spend back ends the payment, and Cancel on a paid invoice ([HelpAnchor.requests]). The
/// payment page and the self-send dialog use it.
Future<bool> confirmDeskRecover(BuildContext context, WidgetRef ref, int txId, {String anchor = HelpAnchor.sending}) async {
  final n = ref.read(deskProvider.notifier);
  final fee = await n.recoveryFee(txId).catchError((Object _) => null);
  if (!context.mounted) return false;
  return showDeskRecoverDialog(context, fee: fee, anchor: anchor);
}

/// The dialog of [confirmDeskRecover], its [fee] already known (null: no fee line). True when
/// Recover coins is pressed.
Future<bool> showDeskRecoverDialog(BuildContext context, {int? fee, String anchor = HelpAnchor.sending}) async {
  final l = context.l10n;
  final ok = await showEDialog<bool>(
    context,
    builder: (ctx) => EDialog(
      title: l.txDetailsRecoverTitle,
      description: l.txDetailsRecoverBody,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (fee != null) ...[
            Text(
              keepNumbersWithUnits(l.txDetailsRecoverFee(epicFor(l, BigInt.from(fee), surface: AmountSurface.exact))),
              key: deskTxRecoverFeeKey,
              style: ctx.ts.bodyDim,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Sp.x2),
          ],
          DeskCancelHelpLink(anchor: anchor, inDialog: true),
        ],
      ),
      icon: EIcons.refresh,
      tone: ETone.neutral,
      actions: [
        EButton(label: l.mailboxKeepWaiting, onPressed: () => Navigator.of(ctx).pop(false)),
        EButton.primary(
          key: deskTxRecoverConfirmKey,
          label: l.txDetailsRecoverCoins,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    ),
  );
  return ok == true;
}

/// The confirm of Cancel and send, with the password every payment asks
/// ([deskInPersonPasswordError]). True once the user confirmed it: only then is anything cancelled.
class _ResendDialog extends ConsumerStatefulWidget {
  const _ResendDialog({required this.name});

  final String name;

  @override
  ConsumerState<_ResendDialog> createState() => _ResendDialogState();
}

class _ResendDialogState extends ConsumerState<_ResendDialog> {
  final _password = TextEditingController(text: deskNoLock ? 'demo' : '');
  String? _wrong;
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _go([String? biometric]) async {
    if (_busy) return;
    setState(() => _busy = true);
    String? refused;
    try {
      refused = await deskInPersonPasswordError(ref, context.l10n, biometric ?? _password.text);
    } on Object catch (e) {
      if (mounted) refused = deskErrorText(e, context.l10n);
    }
    if (!mounted) return;
    if (refused == null) return Navigator.of(context).pop(true);
    setState(() {
      _busy = false;
      _wrong = refused;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return EDialog(
      title: l.mailboxResendTitle,
      description: l.mailboxResendBody(widget.name),
      icon: EIcons.send,
      foot: ref.watch(deskAsksPayPasswordProvider)
          ? EForm(
              onSubmit: _go,
              child: EField(
                label: l.deskSendPassword,
                error: _wrong,
                child: EPasswordInput(controller: _password, autofocus: true, invalid: _wrong != null, biometricPay: _go, onChanged: (_) => setState(() => _wrong = null)),
              ),
            )
          : null,
      actions: [
        EButton(label: l.mailboxKeepWaiting, onPressed: () => Navigator.of(context).pop(false)),
        EButton.primary(key: deskMailboxResendConfirmKey, label: l.mailboxResendAction, busy: _busy, onPressed: _go),
      ],
    );
  }
}
