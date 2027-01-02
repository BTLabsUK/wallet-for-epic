// SPDX-License-Identifier: Apache-2.0
/// The desktop's in-person payments: one dialog that makes a code, shows it
/// and asks the check, and one that reviews a pasted code and answers it. The desktop has no
/// camera: answers come through the server or are pasted.
library;

import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../epic1.dart';
import '../../../cancel_final.dart' show cancelRefusalOf, neededFeeOf;
import '../../../errors.dart' show finishFailedText, leftWaiting, notCancelledText, waitsInActivity;
import '../../../l10n.dart' show LocalizedFormatException, finishedWords;
import '../../../models.dart' show SendOptions, WalletError, WalletErrorKind, nodeSilent, slateMessageMaxBytes;
import '../../../network_gate.dart' show NetGate;
import '../../../qr_slate.dart' show QrFrames;
import '../../../trust_ids.dart';
import '../../../wallet/approval.dart';
import '../../../ui/in_person/in_person_logic.dart';
import '../../data/api.dart' show DeskWalletApi;
import '../../data/desk_errors.dart' show deskErrorText, deskPaymentErrorText;
import '../../data/guarded_epic1.dart' show asOneCall, paymentRowsOf;
import '../../data/payments_out.dart' show cancelNotDone;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import '../../../ui/in_person/in_person_online.dart' show inPersonOnlineLineText, inPersonPostFailedText, inPersonReviewTitle;
import '../../../ui/in_person/in_person_scan.dart' show InPersonScanned;
import '../scan/desk_scan.dart';
import '../../app/desk_pay_fee.dart';
import '../../app/payment_outcome.dart';
import 'in_person_online.dart';
import 'in_person_reader.dart';

/// Test keys.
const Key deskInPersonAmountKey = ValueKey('desk-ip-amount');
const Key deskInPersonMessageKey = ValueKey('desk-ip-message');
const Key deskInPersonPasswordKey = ValueKey('desk-ip-password');
const Key deskInPersonQrKey = ValueKey('desk-ip-qr');
const Key deskInPersonCodeTextKey = ValueKey('desk-ip-code-text');
const Key deskInPersonCheckKey = ValueKey('desk-ip-check');
const Key deskInPersonCheckShowKey = ValueKey('desk-ip-check-show');

/// The dialog's title for a code of [stage] this wallet shows.
String deskInPersonTitle(BuildContext context, InPersonStage stage) =>
    stage == InPersonStage.request ? context.l10n.deskIpRequestTitle : context.l10n.deskIpPayTitle;

/// Checks the wallet password before [password] spends; the error to show, or null.
/// With Ask for password on payments off for this wallet, no check and no error.
Future<String?> deskInPersonPasswordError(WidgetRef ref, AppLocalizations l, String password) async {
  if (!ref.read(deskAsksPayPasswordProvider)) return null;
  if (password.isEmpty) return l.deskInvPayerEnterPassword;
  if (!await ref.read(deskApiProvider).checkPassword(password)) return l.deskInvPayerWrongPassword;
  return null;
}

/// Request or pay in person: the form, then the code and its check. With [watch] (an answer
/// pasted outside its code's dialog) it opens at the check.
const Key deskIpScanKey = ValueKey('desk-ip-scan');

class DeskInPersonCodeDialog extends ConsumerStatefulWidget {
  const DeskInPersonCodeDialog({super.key, required this.stage, this.watch});

  final InPersonStage stage;
  final InPersonCodeWatch? watch;

  @override
  ConsumerState<DeskInPersonCodeDialog> createState() => _DeskInPersonCodeDialogState();
}

class _DeskInPersonCodeDialogState extends ConsumerState<DeskInPersonCodeDialog>
    with FeeRetry<DeskInPersonCodeDialog>, DeskFeeRetry<DeskInPersonCodeDialog>, PayFee<DeskInPersonCodeDialog>, DeskPayFee<DeskInPersonCodeDialog> {
  final _amount = TextEditingController();
  final _message = TextEditingController();
  final _password = TextEditingController(text: deskNoLock ? 'demo' : '');
  InPersonCodeWatch? _watch;
  bool _submitted = false;
  bool _busy = false;
  String? _failure;
  String? _passwordError;
  String? _pasteError;

  bool get _send => widget.stage == InPersonStage.send;

  /// A code that failed left its payment in Activity: no second one from here.
  bool _stored = false;

  final _approvals = Approvals();

  /// The fee approved for the code; one LEPIC named since is approved by the next press.
  BigInt? _approved;

  /// A request pays nothing, and neither does an amount that is no amount.
  @override
  ({BigInt amount, BigInt? fee}) get toPay =>
      (amount: _send && _amountError() == null ? BigInt.from(parseEpicIn(context.l10n, _amount.text)) : BigInt.zero, fee: null);

  /// A code to pay waits for the fee; an amount that is missing or wrong says so on the press.
  bool get _ready => !_busy && !_stored && (toPay.amount == BigInt.zero || payFee != null);

  /// The message as it was when Make code was pressed; null for none.
  String? _msg;

  @override
  void initState() {
    super.initState();
    _watch = widget.watch?..addListener(_changed);
  }

  @override
  void dispose() {
    _watch?.removeListener(_changed);
    _watch?.dispose();
    _amount.dispose();
    _message.dispose();
    _password.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  String? _amountError() {
    final l = context.l10n;
    if (_amount.text.trim().isEmpty) return l.deskInvIssuerAmountMissing;
    final int p;
    try {
      p = parseEpicIn(l, _amount.text);
    } on AmountFormatException catch (e) {
      return switch (e.problem) {
        AmountProblem.malformed => l.deskInvIssuerAmountMissing,
        AmountProblem.decimals => l.deskInvIssuerAmountDecimals,
        AmountProblem.tooLarge => l.deskInvIssuerAmountCap,
      };
    } on LocalizedFormatException catch (e) {
      return e.text(l);
    }
    if (p <= 0) return l.deskInvIssuerAmountZero;
    return null;
  }

  int get _messageBytes => utf8.encode(_message.text).length;

  /// A new code for the amount and message given: the first, or one after a check-code clash or expiry.
  Future<InPersonCodeMade> _code(Epic1Wallet wallet, BigInt amount) async {
    if (!_send) return wallet.inPersonRequest(amount: amount, message: _msg);
    final api = ref.read(deskApiProvider);
    final minimum = BigInt.from(await api.minimumConfirmations());
    final made = await wallet.inPersonSend(
      amount: amount,
      minimumConfirmations: minimum,
      message: _msg,
      options: SendOptions.approved(null, _approvals.give('$amount', maxFee: _approved!)),
    );
    // A new code is another payment.
    _approvals.ended();
    return made;
  }

  Future<void> _make([String? biometric]) async {
    // One press, one code: a second in the same frame makes none.
    if (!_ready || _watch != null) return;
    final l = context.l10n;
    setState(() {
      _submitted = true;
      _failure = null;
      _passwordError = null;
    });
    if (_amountError() != null || _messageBytes > slateMessageMaxBytes) return;
    final wallet = ref.read(deskApiProvider).epic1;
    if (wallet == null) return;
    final amount = BigInt.from(parseEpicIn(l, _amount.text));
    final message = _message.text.trim();
    _msg = message.isEmpty ? null : message;
    _approved = payFee;
    final outcome = ref.read(deskPaymentOutcomeProvider.notifier).begin();
    final api = ref.read(deskApiProvider);
    setState(() => _busy = true);
    try {
      if (_send) {
        final refused = await deskInPersonPasswordError(ref, l, biometric ?? _password.text);
        if (refused != null) {
          if (!outcome.pageTells(mounted)) outcome.failed((_) => refused, inActivity: false);
          if (mounted) setState(() => _passwordError = refused);
          return;
        }
        // Nobody would see the code: none is made, and nothing is paid.
        if (!mounted) return;
      }
      final made = await _code(wallet, amount);
      _made(outcome, api, made);
      if (!mounted) return;
      setState(() => _watch = InPersonCodeWatch(wallet: wallet, stage: widget.stage, amount: amount, made: made, boosts: ref.read(deskApiProvider).boosts)..addListener(_changed));
    } on Object catch (e) {
      _failed(outcome, api, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// A code to pay was made while this dialog went away: nobody saw it, and its payment waits.
  void _made(DeskPaymentOutcome outcome, DeskWalletApi api, InPersonCodeMade made) {
    if (!_send || outcome.pageTells(mounted)) return;
    unawaited(api.relist());
    outcome.tell((l) => (title: waitsInActivity(l, l.deskIpPayTitle), text: null, tone: ETone.warn), txId: made.txId);
  }

  /// "Matches": finishes the payment. How it ended is told as a notice when this dialog is gone.
  Future<void> _matches(InPersonCodeWatch watch) async {
    if (watch.phase != InPersonPhase.check) return;
    final outcome = ref.read(deskPaymentOutcomeProvider.notifier).begin();
    final api = ref.read(deskApiProvider);
    await watch.matches();
    // Activity shows the payment as it is now, and so does this dialog.
    unawaited(api.relist());
    if (outcome.pageTells(mounted)) return;
    final pays = watch.stage == InPersonStage.send;
    final tx = watch.tx;
    if (tx != null) {
      outcome.tell((l) {
        if (!tx.repostable && !tx.posting) return (title: pays ? l.deskPaySentTitle : l.paymentReceiving, text: null, tone: ETone.ok);
        final words = finishedWords(l, notPosted: tx.repostable, pays: pays, post: tx.nodePost);
        return (title: words.title, text: words.text, tone: tx.repostable ? ETone.warn : ETone.info);
      }, txId: tx.id);
    } else if (watch.phase == InPersonPhase.sameCode) {
      outcome.tell((l) => (title: l.deskE1SameCodeTwice, text: null, tone: ETone.warn), txId: watch.made?.txId);
    } else {
      final error = watch.error!;
      // The core did not say where the payment stands: Activity does.
      outcome.failed((l) => finishFailedText(l, error, deskErrorText(error, l), pays: pays), inActivity: true);
    }
  }

  /// "Different": nothing is posted. The payment of a code to pay is cancelled, so its coins are
  /// free again.
  Future<void> _different(InPersonCodeWatch watch) async {
    if (watch.phase != InPersonPhase.check) return;
    final l = context.l10n;
    final outcome = ref.read(deskPaymentOutcomeProvider.notifier).begin();
    final txId = _txId(watch);
    if (!await watch.different() || watch.stage != InPersonStage.send) return;
    if (mounted) {
      setState(() {
        _busy = true;
        _failure = null;
      });
    }
    final standing = txId == null || !mounted ? waitsInActivity(l, l.deskTxNotCancelled) : await _cancelCode(txId);
    if (!outcome.pageTells(mounted)) {
      outcome.tell(
        (l) => standing == null ? (title: l.deskCoCancelled, text: null, tone: ETone.warn) : (title: standing, text: null, tone: ETone.risk),
        txId: txId,
      );
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failure = standing;
    });
  }

  /// Why no code was made, told as a notice when this dialog is gone; a payment left behind
  /// shows in Activity at once.
  void _failed(DeskPaymentOutcome outcome, DeskWalletApi api, Object error) {
    takeNeededFee(error);
    _approved = neededFeeOf(error) ?? _approved;
    final stored = leftWaiting(error);
    if (stored) unawaited(api.relist());
    if (_send && !outcome.pageTells(mounted)) outcome.failed((l) => deskPaymentErrorText(error, l), inActivity: stored);
    if (!mounted) return;
    setState(() {
      _stored = stored;
      _failure = deskPaymentErrorText(error, context.l10n);
    });
  }

  /// Cancels the payment [txId] of a code nobody will finish. Null once it has ended; else why it
  /// did not and that it waits in Activity.
  Future<String?> _cancelCode(int txId) async {
    final l = context.l10n;
    try {
      final result = await ref.read(deskProvider.notifier).cancelTx(txId);
      return cancelNotDone(result) ? notCancelledText(l, result, l.deskTxNotCancelled) : null;
    } on Object catch (e) {
      return notCancelledText(l, cancelRefusalOf(e), '${l.deskTxNotCancelled}. ${deskErrorText(e, l)}');
    }
  }

  /// "Show a new code" (after a check-code clash or expiry): the same amount and message. A send ends the
  /// payment of the earlier code first.
  Future<void> _renew() async {
    final watch = _watch;
    final earlier = watch?.made;
    final amount = watch?.amount;
    final wallet = ref.read(deskApiProvider).epic1;
    if (_busy || _stored || watch == null || !watch.renewable || amount == null || wallet == null) return;
    final outcome = ref.read(deskPaymentOutcomeProvider.notifier).begin();
    final api = ref.read(deskApiProvider);
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      // The cancel and the new payment are one call: no lock, node move or close between them.
      final made = await asOneCall(wallet, pays: _send, failed: (made) => made == null, (wallet) async {
        if (_send && earlier != null) {
          // Only the new code can be finished then; while this one stands, none is made.
          final standing = await _cancelCode(earlier.txId);
          if (standing != null) {
            if (!outcome.pageTells(mounted)) outcome.tell((_) => (title: standing, text: null, tone: ETone.risk), txId: earlier.txId);
            if (mounted) setState(() => _failure = standing);
            return null;
          }
          if (!outcome.pageTells(mounted)) {
            // No new payment for a code nobody would see: the earlier one has ended, and that is all.
            outcome.tell((l) => (title: l.deskCoCancelled, text: l.deskIpNoNewCode, tone: ETone.warn), txId: earlier.txId);
            return null;
          }
        }
        return _code(wallet, amount);
      });
      if (made == null) return;
      _made(outcome, api, made);
      if (mounted) watch.renew(made);
    } on Object catch (e) {
      _failed(outcome, api, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Paste answer: reads the clipboard on the press only.
  Future<void> _paste() async {
    final watch = _watch;
    if (watch == null) return;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    final ok = text.isNotEmpty && await watch.take(text);
    if (mounted) setState(() => _pasteError = ok ? null : context.l10n.deskIpNotAnswer);
  }

  /// Scan answer: the camera (parts of an animated code included) or the dialog's paste.
  Future<void> _scanAnswer() async {
    final watch = _watch;
    final wallet = ref.read(deskApiProvider).epic1;
    if (watch == null || wallet == null) return;
    final l = context.l10n;
    final got = await deskScanParts<InPersonScanned>(context, title: l.deskIpScanAnswer, hint: l.deskIpScanAim, reader: DeskInPersonReader(wallet));
    if (got == null || !mounted) return;
    final bool ok;
    switch (got) {
      case DeskScanned<InPersonScanned>(:final value):
        final bytes = value.bytes;
        final text = value.text;
        ok = bytes != null ? await watch.takeBytes(bytes) : (text != null && text.isNotEmpty && await watch.take(text));
      case DeskPasted<InPersonScanned>(:final text):
        final t = text.trim();
        ok = t.isNotEmpty && await watch.take(t);
    }
    if (mounted) setState(() => _pasteError = ok ? null : context.l10n.deskIpNotAnswer);
  }

  /// The payment of [watch]'s code among [txs].
  static Tx? _listed(List<Tx>? txs, InPersonCodeWatch watch) =>
      codeRow(txs, watch.stage, watch.slateId, (t) => (slateId: t.slateId, incoming: t.incoming));

  int? _txId(InPersonCodeWatch watch) => _listed(ref.read(deskProvider).txs, watch)?.id ?? watch.made?.txId;

  /// The way to the payment: closes this dialog and opens it in Activity.
  Widget _viewInActivity(BuildContext context, int? txId) => EButton(
    label: context.l10n.deskFinViewActivity,
    onPressed: () {
      final nav = ref.read(deskNavProvider.notifier);
      Navigator.of(context).pop();
      nav.go(DeskRoute.activity, txId);
    },
  );

  /// The payment is finished: sent (or arriving) only once the node took it.
  Widget _done(BuildContext context, InPersonCodeWatch watch) {
    final l = context.l10n;
    final amount = watch.amount?.toInt();
    final sum = amount == null ? null : '${formatEpicL(l, amount)} $epicUnit';
    final done = EButton.primary(semanticsId: TrustIds.txIpDone, label: l.commonDone, onPressed: () => Navigator.of(context).pop());
    final tx = watch.tx;
    // The payment as the wallet lists it now; listed before it was finished, it says neither.
    final live = ref.watch(deskProvider.select((s) => _listed(s.txs, watch)));
    final body = sum == null ? null : Text(sum, style: context.ts.strong, textAlign: TextAlign.center);
    if (live != null && live.state == TxState.cancelled) {
      return EDialog(
        title: l.txStatusCancelled,
        description: watch.stage == InPersonStage.send ? l.deskTxNowCancelledSend : null,
        body: body,
        actions: [_viewInActivity(context, live.id), done],
      );
    }
    if (tx == null || !(tx.repostable || tx.posting) || (live?.onNetwork ?? false)) {
      return EDialog(
        title: watch.stage == InPersonStage.send ? l.deskIpSent : l.paymentReceiving,
        tone: ETone.ok,
        description: sum,
        actions: [done],
      );
    }
    // Refused when it was finished, it may be on its way again.
    final refused = (live?.notPosted ?? false) || (tx.repostable && !(live?.posting ?? false));
    final post = live?.nodePost ?? tx.nodePost;
    final kill = refused && NetGate.killSwitch && !nodeSilent(post) && sum != null;
    final words = finishedWords(l, notPosted: refused, pays: watch.stage == InPersonStage.send, post: kill ? null : post);
    return EDialog(
      title: words.title,
      tone: refused ? ETone.warn : ETone.info,
      // Kill switch keeps this computer from posting it: another device does.
      description: kill ? l.deskFinNotPostedKillBody(sum) : words.text,
      body: body,
      actions: [
        // Post again is there.
        _viewInActivity(context, tx.id),
        done,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_send) listenFeeRetry();
    final watch = _watch;
    if (watch == null) return _form(context);
    final l = context.l10n;
    final title = deskInPersonTitle(context, watch.stage);
    final close = EButton(label: l.commonClose, onPressed: () => Navigator.of(context).pop());
    switch (watch.phase) {
      case InPersonPhase.waiting:
        return _waiting(context, watch, title);
      case InPersonPhase.check:
      case InPersonPhase.finishing:
        return _check(context, watch, title);
      case InPersonPhase.done:
        return _done(context, watch);
      case InPersonPhase.stored:
        return EDialog(
          title: title,
          tone: ETone.warn,
          description: finishFailedText(l, watch.error!, deskErrorText(watch.error!, l), pays: _send),
          actions: [_viewInActivity(context, _txId(watch)), close],
        );
      case InPersonPhase.stopped:
        // Its payment is being cancelled: how that ends is said here.
        if (_busy) {
          return EDialog(title: title, tone: ETone.warn, description: l.deskTxCancelling, dismissible: false, actions: [EButton(label: l.commonClose, busy: true, onPressed: null)]);
        }
        final standing = _failure;
        return EDialog(
          title: title,
          tone: ETone.warn,
          description: standing ?? l.deskE1PaymentStopped,
          actions: [if (standing != null) _viewInActivity(context, _txId(watch)), close],
        );
      case InPersonPhase.sameCode:
      case InPersonPhase.expired:
        final failure = _failure;
        return EDialog(
          title: title,
          dismissible: !_busy,
          tone: ETone.warn,
          description: watch.phase == InPersonPhase.sameCode ? l.deskE1SameCodeTwice : l.deskE1ErrCodeExpired,
          body: failure == null ? null : ENotice(tone: ETone.risk, icon: EIcons.error, title: failure),
          actions: [
            EButton(label: l.commonClose, onPressed: _busy ? null : () => Navigator.of(context).pop()),
            if (watch.amount != null)
              EButton.primary(semanticsId: TrustIds.txIpNewcode, label: l.deskE1ShowNewCode, busy: _busy, onPressed: _busy || _stored ? null : _renew),
          ],
        );
    }
  }

  Widget _form(BuildContext context) {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final amountErr = _submitted ? _amountError() : null;
    final bytes = _messageBytes;
    final failure = _failure;
    final feeNotice = _send ? payFeeNotice() : null;
    return EDialog(
      title: deskInPersonTitle(context, widget.stage),
      icon: _send ? EIcons.send : EIcons.request,
      dismissible: !_busy,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          EField(
            label: l.deskInvIssuerAmount,
            error: amountErr,
            child: EInput(
              key: deskInPersonAmountKey,
              controller: _amount,
              mono: true,
              autofocus: true,
              invalid: amountErr != null,
              hint: '0.00',
              trailing: Padding(padding: EdgeInsets.only(right: Sp.x3), child: Text(epicUnit, style: ts.small.copyWith(color: c.dim))),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              semanticLabel: l.deskInvIssuerAmount,
              onChanged: (_) {
                if (!_stored) _failure = null;
                payAmountChanged();
              },
            ),
          ),
          if (_send) ...[
            SizedBox(height: Sp.x4),
            EFacts([(l.txDetailsFee, payFeeValue((fee) => '${formatEpicL(l, fee.toInt(), decimals: 8, minDecimals: 0)} $epicUnit'))]),
          ],
          if (feeNotice != null) ...[SizedBox(height: Sp.x4), feeNotice],
          SizedBox(height: Sp.x4),
          EField(
            label: l.deskInvIssuerMessage,
            optional: true,
            help: l.deskSendMessageCount(bytes, slateMessageMaxBytes),
            error: bytes > slateMessageMaxBytes ? l.deskInvIssuerMessageLong : null,
            child: EInput(key: deskInPersonMessageKey, controller: _message, maxLines: 3, semanticLabel: l.deskInvIssuerMessage, onChanged: (_) => setState(() {})),
          ),
          if (failure != null) ...[
            SizedBox(height: Sp.x4),
            ENotice(tone: ETone.risk, icon: EIcons.error, title: failure),
          ],
        ],
      ),
      foot: !_send || !ref.watch(deskAsksPayPasswordProvider)
          ? null
          : EField(
              label: l.deskInvPayerPassword,
              error: _passwordError,
              child: EPasswordInput(
                key: deskInPersonPasswordKey,
                controller: _password,
                invalid: _passwordError != null,
                semanticLabel: l.deskInvPayerPassword,
                onChanged: (_) => setState(() => _passwordError = null),
                onSubmitted: (_) => _busy ? null : _make(),
                biometricPay: (password) => _busy ? null : _make(password),
              ),
            ),
      actions: [
        EButton(label: _stored ? l.commonClose : l.commonCancel, onPressed: _busy ? null : () => Navigator.of(context).pop()),
        EButton.primary(semanticsId: TrustIds.txIpMake, label: l.deskIpMakeCode, busy: _busy, onPressed: _ready ? _make : null),
      ],
    );
  }

  Widget _waiting(BuildContext context, InPersonCodeWatch watch, String title) {
    final l = context.l10n;
    final ts = context.ts;
    final made = watch.made!;
    final amount = watch.amount;
    final tip = ref.watch(deskProvider.select((s) => s.status?.nodeHeight));
    final minutes = inPersonMinutesLeft(made.ttlCutoff, tip == null ? null : BigInt.from(tip));
    final paste = _pasteError;
    return EDialog(
      title: title,
      icon: EIcons.qr,
      description: watch.stage == InPersonStage.request ? l.deskIpCodeLeadRequest : l.deskIpCodeLeadPay,
      dismissible: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (amount != null) Text('${formatEpicL(l, amount.toInt())} $epicUnit', style: ts.h2),
          if (_msg != null) ...[SizedBox(height: Sp.x1), Text(_msg!, style: ts.bodyDim)],
          SizedBox(height: Sp.x4),
          Center(child: DeskInPersonQr(key: deskInPersonQrKey, parts: watch.parts, label: l.deskKitQrOf(l.deskIpCodeOf))),
          SizedBox(height: Sp.x4),
          DeskInPersonText(key: deskInPersonCodeTextKey, label: l.deskIpCodeText, text: base64Url.encode(made.bytes)),
          SizedBox(height: Sp.x3),
          if (minutes != null)
            Row(
              children: [
                Icon(EIcons.clock, size: Ctl.iconSm, color: context.dc.dim),
                SizedBox(width: Sp.x2),
                Expanded(child: Text(l.deskIpExpiresIn(minutes), style: ts.bodyDim)),
              ],
            ),
          SizedBox(height: Sp.x2),
          if (watch.online)
            DeskInPersonOnlineLine(online: watch)
          else
            Semantics(liveRegion: true, child: Text(l.deskIpWaiting, style: ts.bodyDim)),
          if (watch.manual) const DeskNoCameraLine(),
          if (paste != null) ...[
            SizedBox(height: Sp.x3),
            ENotice(tone: ETone.risk, icon: EIcons.error, title: paste),
          ],
        ],
      ),
      actions: [
        EButton(label: l.commonClose, onPressed: () => Navigator.of(context).pop()),
        if (watch.manual) ...[
          EButton(semanticsId: TrustIds.txIpPaste, label: l.deskIpPasteAnswer, icon: EIcons.paste, onPressed: _paste),
          DeskScanButton(key: deskIpScanKey, onScan: _scanAnswer),
        ],
      ],
    );
  }

  Widget _check(BuildContext context, InPersonCodeWatch watch, String title) {
    final l = context.l10n;
    final code = watch.checkCode ?? '';
    final finishing = watch.phase == InPersonPhase.finishing;
    final error = watch.error;
    return EDialog(
      title: title,
      icon: EIcons.shield,
      // Closed without a choice, the stored answer waits on the payment's page.
      dismissible: !finishing,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(watch.stage == InPersonStage.request ? l.deskIpCheckPayer(code) : l.deskIpCheckOther(code), style: context.ts.lead),
          SizedBox(height: Sp.x4),
          DeskInPersonCheck(key: deskInPersonCheckKey, code: code),
          if (error != null) ...[
            SizedBox(height: Sp.x4),
            ENotice(tone: ETone.risk, icon: EIcons.error, title: deskErrorText(error, l)),
          ],
        ],
      ),
      actions: [
        EButton(semanticsId: TrustIds.txIpDifferent, label: l.deskIpDifferent, onPressed: finishing ? null : () => _different(watch)),
        EButton.primary(semanticsId: TrustIds.txIpMatches, label: l.deskIpMatches, busy: finishing, onPressed: finishing ? null : () => _matches(watch)),
      ],
    );
  }
}

/// The four check digits, large.
class DeskInPersonCheck extends StatelessWidget {
  const DeskInPersonCheck({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    return Container(
      padding: EdgeInsets.symmetric(vertical: Sp.x4),
      decoration: BoxDecoration(color: c.s2, borderRadius: BorderRadius.circular(Rad.sm), border: Border.all(color: c.line)),
      alignment: Alignment.center,
      child: Text(code, style: context.ts.mono(size: Fs.display, color: c.accentText, weight: FontWeight.w600).copyWith(letterSpacing: Fs.display * 0.2)),
    );
  }
}

/// A code or answer as a QR code, covered until Show QR is pressed; a code too long for one
/// QR code shows its [parts] in turn. A new code covers it again.
class DeskInPersonQr extends StatefulWidget {
  const DeskInPersonQr({super.key, required this.parts, required this.label});

  final List<String> parts;

  /// What the code is, for screen readers.
  final String label;

  @override
  State<DeskInPersonQr> createState() => _DeskInPersonQrState();
}

class _DeskInPersonQrState extends State<DeskInPersonQr> {
  bool _shown = false;
  int _frame = 0;
  Timer? _frames;
  QrFrames? _drawn;

  /// The parts drawn once, in one version and mask.
  QrFrames _framesOf(List<String> parts) {
    final drawn = _drawn;
    if (drawn != null && identical(drawn.texts, parts)) return drawn;
    return _drawn = QrFrames.of(parts);
  }

  @override
  void didUpdateWidget(DeskInPersonQr old) {
    super.didUpdateWidget(old);
    if (old.parts.isEmpty || widget.parts.isEmpty || old.parts.first != widget.parts.first) _hide();
  }

  @override
  void dispose() {
    _frames?.cancel();
    super.dispose();
  }

  void _show() {
    setState(() {
      _shown = true;
      _frame = 0;
    });
    _frames?.cancel();
    if (widget.parts.length > 1) {
      _frames = Timer.periodic(inPersonFrameEvery, (_) {
        if (mounted) setState(() => _frame = (_frame + 1) % widget.parts.length);
      });
    }
  }

  void _hide() {
    _frames?.cancel();
    _frames = null;
    _shown = false;
    _frame = 0;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final size = 296.u;
    if (widget.parts.isEmpty) return const SizedBox.shrink();
    if (_shown) {
      return Semantics(
        image: true,
        label: widget.label,
        child: ExcludeSemantics(child: EQr.frame(_framesOf(widget.parts).images[_frame % widget.parts.length], size: size, epic1: true)),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: c.s2, borderRadius: BorderRadius.circular(Rad.sm), border: Border.all(color: c.line)),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(EIcons.qr, size: 48.u, color: c.faint),
          SizedBox(height: Sp.x3),
          EButton(semanticsId: TrustIds.txIpReveal, label: context.l10n.qrShow, icon: EIcons.eye, size: EBtnSize.sm, onPressed: _show),
        ],
      ),
    );
  }
}

/// A code or answer as text, three lines at most, with Copy.
class DeskInPersonText extends StatelessWidget {
  const DeskInPersonText({super.key, required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    return EField(
      label: label,
      child: Container(
        padding: EdgeInsets.fromLTRB(Sp.x3, Sp.x2, Sp.x2, Sp.x2),
        decoration: BoxDecoration(color: c.s2, borderRadius: BorderRadius.circular(Rad.sm), border: Border.all(color: c.line)),
        child: Row(
          children: [
            Expanded(child: Text(text, maxLines: 3, overflow: TextOverflow.ellipsis, style: ts.mono(color: c.dim))),
            SizedBox(width: Sp.x2),
            ECopyButton(semanticsId: TrustIds.txIpCopy, text: text),
          ],
        ),
      ),
    );
  }
}

/// A pasted code: its review, the answer and its check code.
class DeskInPersonReviewDialog extends ConsumerStatefulWidget {
  const DeskInPersonReviewDialog({super.key, required this.code, required this.info});

  final Uint8List code;
  final InPersonCodeInfo info;

  @override
  ConsumerState<DeskInPersonReviewDialog> createState() => _DeskInPersonReviewDialogState();
}

class _DeskInPersonReviewDialogState extends ConsumerState<DeskInPersonReviewDialog>
    with FeeRetry<DeskInPersonReviewDialog>, DeskFeeRetry<DeskInPersonReviewDialog>, PayFee<DeskInPersonReviewDialog>, DeskPayFee<DeskInPersonReviewDialog> {
  final _password = TextEditingController(text: deskNoLock ? 'demo' : '');
  bool _busy = false;
  String? _failure;
  String? _passwordError;

  /// The payment that failed is in Activity: no second one from here.
  bool _stored = false;
  InPersonAnswerMade? _answer;

  /// The answer going to its code's server; null without a server.
  InPersonAnswerPost? _online;

  /// The answer is shown, not posted: the code names no server.
  bool _noPost = false;
  List<String> _parts = const [];

  bool get _pay => widget.info.stage == InPersonStage.request;

  @override
  ({BigInt amount, BigInt? fee}) get toPay => (amount: widget.info.amount, fee: widget.info.fee);

  /// Pay waits for the fee; a receipt has none.
  bool get _ready => !_busy && !_stored && (!_pay || payFee != null);

  @override
  void initState() {
    super.initState();
    if (_pay) unawaited(askPayFee());
  }

  @override
  void dispose() {
    _password.dispose();
    _online?.removeListener(_changed);
    _online?.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _answerCode([String? biometric]) async {
    // One press, one answer: a second in the same frame pays nothing.
    if (!_ready || _answer != null) return;
    final l = context.l10n;
    final api = ref.read(deskApiProvider);
    final wallet = api.epic1;
    if (wallet == null) return;
    final fee = payFee;
    final outcome = ref.read(deskPaymentOutcomeProvider.notifier).begin();
    setState(() {
      _busy = true;
      _failure = null;
      _passwordError = null;
    });
    try {
      var minimum = BigInt.zero;
      if (_pay) {
        final refused = await deskInPersonPasswordError(ref, l, biometric ?? _password.text);
        if (refused != null) {
          if (!outcome.pageTells(mounted)) outcome.failed((_) => refused, inActivity: false);
          if (mounted) setState(() => _passwordError = refused);
          return;
        }
        minimum = BigInt.from(await api.minimumConfirmations());
      }
      // The payment or the receipt and the first post of its answer are one call: a lock, closing
      // the app or this dialog gone meanwhile must not leave the other side without the answer.
      await asOneCall(wallet, pays: _pay, failed: (delivered) => !delivered, (wallet) async {
        final made = _pay
            ? await payInPersonOnce(
                widget.info,
                pay: () => wallet.inPersonPay(widget.code, amount: widget.info.amount, minimumConfirmations: minimum, options: fee == null ? null : SendOptions.approved(null, Approval(fee))),
                rows: () => paymentRowsOf(wallet),
                paidTo: wallet.checkoutLog.book.checkouts[widget.info.slateId],
                domain: null,
              )
            : await wallet.inPersonReceive(widget.code);
        // The payment was made past the wallet API: Activity shows it at once, not at the next sync.
        unawaited(api.relist());
        final mailbox = made.mailbox ?? widget.info.mailbox;
        final post = mailbox == null ? null : InPersonAnswerPost(
          wallet: wallet,
          slateId: made.slateId,
          txId: made.txId,
          rows: () => paymentRowsOf(wallet),
          mailbox: mailbox,
          cutoff: widget.info.ttlCutoff,
          onCancelPayment: _pay ? () => cancelDeskInPerson(context, ref, made.txId) : null,
        );
        final sent = post?.post();
        if (mounted) {
          post?.addListener(_changed);
          setState(() {
            _answer = made;
            _parts = made.again ? const [] : wallet.qrParts(made.envelope);
            _noPost = post == null;
            _online = post;
            _busy = false;
          });
        }
        await sent;
        if (_pay && !outcome.pageTells(mounted)) tellInPersonPaid(outcome, made, post);
        return post?.step == InPersonOnlineStep.sent;
      });
    } on Object catch (e) {
      takeNeededFee(e);
      final stored = _pay && leftWaiting(e);
      if (stored) unawaited(api.relist());
      if (_pay && !outcome.pageTells(mounted)) outcome.failed((l) => deskPaymentErrorText(e, l), inActivity: stored);
      if (mounted) {
        setState(() {
          _stored = stored;
          _failure = _pay ? deskPaymentErrorText(e, l) : deskErrorText(e, l);
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_pay) listenFeeRetry();
    final title = inPersonReviewTitle(context.l10n, widget.info.stage);
    final answer = _answer;
    if (answer != null && (_noPost || _online != null)) return DeskInPersonAnsweredDialog(title: title, answer: answer, online: _online, parts: _parts);
    return _review(context, title);
  }

  Widget _review(BuildContext context, String title) {
    final l = context.l10n;
    final ts = context.ts;
    final info = widget.info;
    final message = info.message;
    final failure = _failure;
    final feeNotice = _pay ? payFeeNotice() : null;
    return EDialog(
      title: title,
      icon: _pay ? EIcons.send : EIcons.receive,
      dismissible: !_busy,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${formatEpicL(l, info.amount.toInt(), decimals: 8, minDecimals: 0)} $epicUnit', style: ts.h2),
          SizedBox(height: Sp.x3),
          EFacts([
            if (_pay) (l.txDetailsFee, payFeeValue((fee) => '${formatEpicL(l, fee.toInt(), decimals: 8, minDecimals: 0)} $epicUnit')),
            if (message != null && message.isNotEmpty) (l.deskInvIssuerMessage, Text(message, style: ts.body)),
          ]),
          if (feeNotice != null) ...[SizedBox(height: Sp.x4), feeNotice],
          if (failure != null) ...[
            SizedBox(height: Sp.x4),
            ENotice(tone: ETone.risk, icon: EIcons.error, title: failure),
          ],
        ],
      ),
      foot: !_pay || !ref.watch(deskAsksPayPasswordProvider)
          ? null
          : EField(
              label: l.deskInvPayerPassword,
              error: _passwordError,
              child: EPasswordInput(
                key: deskInPersonPasswordKey,
                controller: _password,
                autofocus: true,
                invalid: _passwordError != null,
                semanticLabel: l.deskInvPayerPassword,
                onChanged: (_) => setState(() => _passwordError = null),
                onSubmitted: (_) => _busy ? null : _answerCode(),
                biometricPay: (password) => _busy ? null : _answerCode(password),
              ),
            ),
      actions: [
        EButton(label: _stored ? l.commonClose : l.commonCancel, onPressed: _busy ? null : () => Navigator.of(context).pop()),
        EButton.primary(
          semanticsId: _pay ? TrustIds.txIpPay : TrustIds.txIpReceive,
          label: _pay ? l.deskIpPayButton : l.deskIpReceiveButton,
          busy: _busy,
          onPressed: _ready ? _answerCode : null,
        ),
      ],
    );
  }
}

/// The check code once the answer is posted; until then [title], the review's. While
/// [online] sends there is no answer code; it shows once the post failed or was cancelled, with
/// its check code on a press.
class DeskInPersonAnsweredDialog extends ConsumerWidget {
  const DeskInPersonAnsweredDialog({super.key, required this.title, required this.answer, this.online, this.parts = const []});

  final String title;
  final InPersonAnswerMade answer;

  /// The answer going to its code's server; null without a server.
  final InPersonAnswerPost? online;
  final List<String> parts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = this.online;
    if (online != null) ref.listen(deskProvider.select((s) => s.txs), (_, _) => unawaited(online.reread()));
    final l = context.l10n;
    if (online != null && online.ended != null) return DeskInPersonEndedDialog(title: title, post: online);
    final checkCode = online?.checkCode;
    final step = online?.step;
    return EDialog(
      title: checkCode != null ? l.deskIpCheckTitle : title,
      icon: EIcons.shield,
      description: checkCode != null ? l.deskIpCheckLead : null,
      dismissible: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (checkCode != null) DeskInPersonCheck(key: deskInPersonCheckKey, code: checkCode),
          // The dialog of the line offers to show the answer; one made before has none to show.
          if (step == InPersonOnlineStep.posting)
            answer.again ? Text(inPersonOnlineLineText(l, online!), style: context.ts.bodyDim) : DeskInPersonOnlineLine(online: online!),
          if (step == InPersonOnlineStep.failed) ...[
            SizedBox(height: Sp.x4),
            ENotice(
              tone: ETone.warn,
              icon: EIcons.alert,
              title: inPersonPostFailedText(l, online!),
              actions: [if (online.canRetry) EButton(label: l.commonRetry, size: EBtnSize.inline, onPressed: online.post)],
            ),
          ],
          if (!answer.again && (online == null || online.showAnswer)) ...[
            SizedBox(height: Sp.x5),
            Text(l.deskIpAnswerLead, style: context.ts.bodyDim),
            SizedBox(height: Sp.x3),
            Center(child: DeskInPersonQr(key: deskInPersonQrKey, parts: parts, label: l.deskKitQrOf(l.deskIpAnswerOf))),
            SizedBox(height: Sp.x4),
            DeskInPersonText(key: deskInPersonCodeTextKey, label: l.deskIpAnswerLabel, text: answer.armored),
            if (checkCode == null) ...[SizedBox(height: Sp.x5), _CheckOnPress(code: answer.checkCode)],
          ],
        ],
      ),
      actions: [EButton.primary(semanticsId: TrustIds.txIpDone, label: l.commonDone, onPressed: () => Navigator.of(context).pop())],
    );
  }
}

/// The check code of the answer above it, once a press says the other device has that answer.
class _CheckOnPress extends StatefulWidget {
  const _CheckOnPress({required this.code});

  final String code;

  @override
  State<_CheckOnPress> createState() => _CheckOnPressState();
}

class _CheckOnPressState extends State<_CheckOnPress> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_shown ? l.deskIpCheckLead : l.deskIpCheckAfter, style: context.ts.bodyDim),
        SizedBox(height: Sp.x3),
        if (_shown)
          DeskInPersonCheck(key: deskInPersonCheckKey, code: widget.code)
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: EButton(key: deskInPersonCheckShowKey, label: l.deskIpCheckTitle, onPressed: () => setState(() => _shown = true)),
          ),
      ],
    );
  }
}

/// The stored answer of [tx] again, on the page of a payment received In Person that waits for
/// whoever pays.
class DeskInPersonReceivedAgain extends ConsumerWidget {
  const DeskInPersonReceivedAgain({super.key, required this.tx});

  final Tx tx;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answer = answerOffered(
      ref,
      ref.watch(deskApiProvider).epic1,
      tx.slateId,
      tx.epic1Via,
      waits: tx.incoming && !tx.isInvoice && tx.state == TxState.waitingRecipient,
    );
    if (answer == null) return const SizedBox.shrink();
    return Container(
      margin: EdgeInsets.only(top: Sp.x4),
      alignment: AlignmentDirectional.centerStart,
      child: EButton(
        label: answer.byQr ? context.l10n.qrShowReplyAsQr : context.l10n.deskTxSendAgain,
        onPressed: () => sendDeskInPersonAgain(context, ref, tx),
      ),
    );
  }
}

/// Sends the stored answer of [tx] again and shows how it went. One whose code names no server is
/// shown to scan.
Future<void> sendDeskInPersonAgain(BuildContext context, WidgetRef ref, Tx tx) async {
  final api = ref.read(deskApiProvider);
  final wallet = api.epic1;
  if (wallet == null) return;
  final title = inPersonReviewTitle(context.l10n, tx.incoming ? InPersonStage.send : InPersonStage.request);
  final answer = await storedAnswer(wallet, tx.slateId) ?? InPersonAnswerMade.again(txId: tx.id, slateId: tx.slateId);
  if (!context.mounted) return;
  final parts = answer.again ? const <String>[] : wallet.qrParts(answer.envelope);
  if (answer.byQr) {
    return showEDialog<void>(context, dismissible: false, builder: (_) => DeskInPersonAnsweredDialog(title: title, answer: answer, parts: parts));
  }
  late final InPersonAnswerPost post;
  late final Future<void> shown;
  try {
    await asOneCall(wallet, pays: !tx.incoming, failed: (delivered) => !delivered, (wallet) async {
      post = InPersonAnswerPost(
        wallet: wallet,
        slateId: tx.slateId,
        txId: tx.id,
        rows: () => paymentRowsOf(wallet),
        mailbox: answer.mailbox,
        cutoff: BigInt.from(tx.expiryHeight ?? 0),
      );
      final sent = post.post();
      shown = showEDialog<void>(
        context,
        dismissible: false,
        builder: (_) => Consumer(
          builder: (context, ref, _) {
            if (!tx.incoming) post.onCancelPayment = () => cancelDeskInPerson(context, ref, tx.id);
            return ListenableBuilder(
              listenable: post,
              builder: (_, _) => DeskInPersonAnsweredDialog(title: title, answer: answer, online: post, parts: parts),
            );
          },
        ),
      );
      await sent;
      return post.step == InPersonOnlineStep.sent;
    });
  } on DeskError catch (e) {
    // Locked, or locking: nothing was sent and no dialog opened.
    if (context.mounted) showEToast(context, deskErrorText(e, context.l10n), tone: ETone.risk);
    return;
  }
  await shown;
  post.dispose();
  unawaited(api.relist());
}

/// An expired pasted code.
class DeskInPersonExpiredDialog extends StatelessWidget {
  const DeskInPersonExpiredDialog({super.key});

  @override
  Widget build(BuildContext context) => DeskInPersonRefusedDialog(title: context.l10n.deskE1ErrCodeExpired);
}

/// A scanned code the wallet will not use, [title] saying why: expired, for another network,
/// or altered.
class DeskInPersonRefusedDialog extends StatelessWidget {
  const DeskInPersonRefusedDialog({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => EDialog(
    title: title,
    tone: ETone.warn,
    actions: [EButton(label: context.l10n.commonClose, onPressed: () => Navigator.of(context).pop())],
  );
}

/// Whether [e] says the code expired.
bool deskInPersonExpired(Object e) => e is WalletError && e.kind == WalletErrorKind.codeExpired;
