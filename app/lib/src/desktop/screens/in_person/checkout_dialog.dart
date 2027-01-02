// SPDX-License-Identifier: Apache-2.0
/// The desktop's checkout request (ADR 0068): a shop's request to pay one order, opened from an
/// `epiccash://invoice/1/…` link, a paste or a file. The domain is checked first
/// ([verifyCheckout]); then the review, Approve or Decline, and the shop completes the payment.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../advanced.dart' show NetworkMode;
import '../../../checkout_request.dart';
import '../../../epic1.dart';
import '../../../errors.dart' show cancelFailedText, leftWaiting;
import '../../../models.dart' show Approval, SendOptions;
import '../../../trust_ids.dart';
import '../../../ui/in_person/checkout_words.dart';
import '../../../ui/in_person/in_person_logic.dart';
import '../../../ui/in_person/in_person_online.dart' show inPersonPostFailedText;
import '../../data/desk_errors.dart' show deskPaymentErrorText;
import '../../data/guarded_epic1.dart' show asOneCall, paymentRowsOf;
import '../../data/net_mode_view.dart' show deskNetMode;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import 'in_person_dialogs.dart' show deskInPersonPasswordError;
import '../../app/desk_pay_fee.dart';
import '../../app/payment_outcome.dart';
import 'in_person_online.dart' show DeskInPersonEndedDialog, DeskInPersonOnlineLine, cancelDeskInPerson, deskCheckoutRecoverKey, tellInPersonPaid;

/// Test keys.
const Key deskCheckoutApproveKey = ValueKey('desk-checkout-approve');
const Key deskCheckoutPasswordKey = ValueKey('desk-checkout-password');
const Key deskCheckoutKeyChangedKey = ValueKey('desk-checkout-key-changed');
const Key deskCheckoutKeyChangedConfirmKey = ValueKey('desk-checkout-key-changed-confirm');
const Key deskCheckoutCautionKey = ValueKey('desk-checkout-caution');
const Key deskCheckoutCancelPaymentKey = ValueKey('desk-checkout-cancel-payment');

const Key deskInPersonReadBusyKey = ValueKey('desk-in-person-read-busy');

/// A code or a checkout request is being read: the spinner and "Checking…", until its review or
/// the reason it cannot be used replaces it.
class DeskInPersonReadBusyDialog extends StatelessWidget {
  const DeskInPersonReadBusyDialog({super.key, required this.checkout});

  /// A shop's request from a link; else a pasted or scanned code.
  final bool checkout;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return EDialog(
      key: deskInPersonReadBusyKey,
      title: checkout ? l.deskCoTitle : l.deskIpScanTitle,
      icon: checkout ? EIcons.invoice : EIcons.scan,
      dismissible: false,
      body: Semantics(
        liveRegion: true,
        child: Row(
          children: [
            const ESpinner(),
            SizedBox(width: Sp.x2),
            Expanded(child: Text(l.workChecking, style: context.ts.bodyDim)),
          ],
        ),
      ),
    );
  }
}

/// The expired request: nothing was paid.
class DeskCheckoutExpiredDialog extends StatelessWidget {
  const DeskCheckoutExpiredDialog({super.key});

  @override
  Widget build(BuildContext context) => EDialog(
    title: context.l10n.deskCoTitle,
    tone: ETone.warn,
    icon: EIcons.clock,
    description: context.l10n.deskCoExpired,
    actions: [EButton(label: context.l10n.commonClose, onPressed: () => Navigator.of(context).pop())],
  );
}

/// The request was not opened, [why] in plain words.
class DeskCheckoutNotOpenedDialog extends StatelessWidget {
  const DeskCheckoutNotOpenedDialog({super.key, required this.why});

  final String why;

  @override
  Widget build(BuildContext context) => EDialog(
    title: context.l10n.deskCoNotOpened,
    tone: ETone.warn,
    icon: EIcons.alert,
    description: why,
    actions: [EButton(label: context.l10n.commonClose, onPressed: () => Navigator.of(context).pop())],
  );
}

/// A checkout request [code] read as [info]: checked, reviewed, approved, then the shop's answer.
class DeskCheckoutDialog extends ConsumerStatefulWidget {
  const DeskCheckoutDialog({super.key, required this.code, required this.info, this.source = CheckoutSource.scan});

  final Uint8List code;
  final InPersonCodeInfo info;

  /// Where the code came from: a link opens only with a checked domain.
  final CheckoutSource source;

  @override
  ConsumerState<DeskCheckoutDialog> createState() => _DeskCheckoutDialogState();
}

class _DeskCheckoutDialogState extends ConsumerState<DeskCheckoutDialog>
    with FeeRetry<DeskCheckoutDialog>, DeskFeeRetry<DeskCheckoutDialog>, PayFee<DeskCheckoutDialog>, DeskPayFee<DeskCheckoutDialog> {
  final _password = TextEditingController(text: deskNoLock ? 'demo' : '');
  bool _busy = false;

  /// From Approve to the end of the payment, the new-key question included.
  bool _approving = false;
  /// The payment that failed is in Activity: no second one for the request.
  bool _stored = false;
  String? _failure;
  String? _passwordError;

  /// The verdict; null while the domain is checked.
  CheckoutVerdict? _verdict;

  /// The key changed and the user confirmed it once.
  bool _keyConfirmed = false;

  InPersonAnswerMade? _answer;
  InPersonAnswerPost? _post;

  @override
  ({BigInt amount, BigInt? fee}) get toPay => (amount: widget.info.amount, fee: widget.info.fee);

  @override
  void initState() {
    super.initState();
    unawaited(_verify());
    unawaited(askPayFee());
  }

  @override
  void dispose() {
    _password.dispose();
    _post?.removeListener(_changed);
    _post?.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _verify() async {
    final wallet = ref.read(deskApiProvider).epic1;
    if (wallet == null) return;
    final verdict = await verifyCheckout(wallet, widget.code, widget.info, widget.source, fetch: ref.read(checkoutFetchProvider));
    if (mounted) setState(() => _verdict = verdict);
  }

  String? _host() =>
      checkoutAnswerHost(widget.info, torOnly: deskNetMode(ref.read(deskProvider)) == NetworkMode.torOnly);

  Future<void> _approve(CheckoutOpen open, [String? biometric]) async {
    // One payment for the request, also when the button is pressed twice in one frame.
    if (_approving || _stored || _answer != null || payFee == null) return;
    _approving = true;
    try {
      await _pay(open, biometric);
    } finally {
      _approving = false;
    }
  }

  Future<void> _pay(CheckoutOpen open, String? biometric) async {
    final l = context.l10n;
    final domain = open.domain;
    if (open.keyChanged && domain != null && !_keyConfirmed) {
      final sure = await _confirmNewKey(domain);
      if (!sure || !mounted) return;
      setState(() => _keyConfirmed = true);
    }
    final api = ref.read(deskApiProvider);
    final wallet = api.epic1;
    if (wallet == null) return;
    final host = _host();
    final fee = payFee;
    final outcome = ref.read(deskPaymentOutcomeProvider.notifier).begin();
    setState(() {
      _busy = true;
      _failure = null;
      _passwordError = null;
    });
    try {
      final refused = await deskInPersonPasswordError(ref, l, biometric ?? _password.text);
      if (refused != null) {
        if (!outcome.pageTells(mounted)) outcome.failed((_) => refused, inActivity: false);
        if (mounted) setState(() => _passwordError = refused);
        return;
      }
      final minimum = BigInt.from(await api.minimumConfirmations());
      // The payment and the first post of its answer are one call: a lock, closing the app or this
      // dialog gone meanwhile must not leave the shop without the answer to a stored payment.
      await asOneCall(wallet, pays: true, failed: (delivered) => !delivered, (wallet) async {
        final made = await payInPersonOnce(
          widget.info,
          pay: () => wallet.inPersonPay(widget.code, amount: widget.info.amount, minimumConfirmations: minimum, options: fee == null ? null : SendOptions.approved(null, Approval(fee))),
          rows: () => paymentRowsOf(wallet),
          paidTo: wallet.checkoutLog.book.checkouts[widget.info.slateId],
          domain: domain,
        );
        // The shop's refusal of a payment made before stays until it takes the answer.
        final refusedBefore = made.again && (wallet.checkoutLog.book.checkouts[made.slateId]?.refused ?? false);
        if (!refusedBefore) await markCheckoutPaid(wallet, made.slateId, open);
        // The payment was made past the wallet API: Activity shows it at once, not at the next sync.
        unawaited(api.relist());
        late final InPersonAnswerPost post;
        post = InPersonAnswerPost(
          wallet: wallet,
          slateId: made.slateId,
          txId: made.txId,
          rows: () => paymentRowsOf(wallet),
          mailbox: made.mailbox ?? widget.info.mailbox,
          cutoff: widget.info.ttlCutoff,
          host: host,
          onRefused: () => markCheckoutRefused(wallet, made.slateId, post.refusal?.reason),
          onSent: refusedBefore ? () => markCheckoutPaid(wallet, made.slateId, open) : null,
          onCancelPayment: () => cancelDeskInPerson(context, ref, made.txId),
        );
        final sent = post.post();
        if (mounted) {
          post.addListener(_changed);
          setState(() {
            _answer = made;
            _post = post;
            _busy = false;
          });
        }
        await sent;
        if (!outcome.pageTells(mounted)) tellInPersonPaid(outcome, made, post);
        return post.step == InPersonOnlineStep.sent;
      });
    } on Object catch (e) {
      takeNeededFee(e);
      if (leftWaiting(e)) unawaited(api.relist());
      if (!outcome.pageTells(mounted)) outcome.failed((l) => deskPaymentErrorText(e, l), inActivity: leftWaiting(e));
      if (mounted) {
        setState(() {
          _stored = leftWaiting(e);
          _failure = deskPaymentErrorText(e, l);
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The one more confirm of a request signed with a new key.
  Future<bool> _confirmNewKey(String domain) async {
    final l = context.l10n;
    final sure = await showEDialog<bool>(
      context,
      builder: (context) => EDialog(
        title: l.deskCoKeyChangedConfirm,
        tone: ETone.warn,
        icon: EIcons.keysChanged,
        description: l.deskCoKeyChangedConfirmBody(domain),
        actions: [
          EButton(label: l.deskCoDecline, onPressed: () => Navigator.of(context).pop(false)),
          EButton.primary(
            key: deskCheckoutKeyChangedConfirmKey,
            semanticsId: TrustIds.txIpPay,
            label: l.deskCoApprove,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    return sure ?? false;
  }

  @override
  Widget build(BuildContext context) {
    listenFeeRetry();
    final l = context.l10n;
    final post = _post;
    if (post != null && _answer != null) {
      // The shop's word stays until the payment ended; how that goes on comes from the list.
      ref.listen(deskProvider.select((s) => s.txs), (_, _) {
        if (post.ended != null) unawaited(post.reread());
      });
      return _answered(context, post);
    }
    // Expiry first: a request past its cutoff is closed, whatever its domain check says.
    final tip = ref.watch(deskProvider.select((s) => s.status?.nodeHeight));
    if (tip != null && tip > 0 && BigInt.from(tip) >= widget.info.ttlCutoff) return const DeskCheckoutExpiredDialog();
    return switch (_verdict) {
      CheckoutRefused() && final refused => DeskCheckoutNotOpenedDialog(why: checkoutRefusalWords(l, refused)),
      CheckoutOpen() && final open => _review(context, open),
      null => _review(context, null),
    };
  }

  /// The review; [open] null while the domain is checked.
  Widget _review(BuildContext context, CheckoutOpen? open) {
    final l = context.l10n;
    final ts = context.ts;
    final c = context.dc;
    final info = widget.info;
    final message = info.message;
    final failure = _failure;
    final feeNotice = payFeeNotice();
    final claimed = info.claim?.domain;
    final domain = open?.domain;
    final tipInt = ref.watch(deskProvider.select((s) => s.status?.nodeHeight));
    final tip = tipInt == null ? null : BigInt.from(tipInt);
    final minutes = inPersonMinutesLeft(info.ttlCutoff, tip);
    final torOnly = ref.watch(deskProvider.select((s) => deskNetMode(s) == NetworkMode.torOnly));
    final host = checkoutAnswerHost(info, torOnly: torOnly);
    String amount(BigInt v) => '${formatEpicL(l, v.toInt(), decimals: 8, minDecimals: 0)} $epicUnit';
    return EDialog(
      title: l.deskCoTitle,
      icon: EIcons.invoice,
      dismissible: !_busy,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(amount(info.amount), style: ts.h2),
          SizedBox(height: Sp.x3),
          if (open == null && claimed != null)
            Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  const ESpinner(),
                  SizedBox(width: Sp.x2),
                  Expanded(child: Text(l.deskCoChecking(claimed), style: ts.bodyDim)),
                ],
              ),
            )
          else if (domain != null) ...[
            Semantics(header: true, child: Text(l.deskCoRequestedBy(domain), style: ts.body.copyWith(fontWeight: FontWeight.w600))),
            SizedBox(height: Sp.x1),
            Row(
              children: [
                ExcludeSemantics(child: Icon(EIcons.trusted, size: 16, color: c.ok)),
                SizedBox(width: Sp.x2),
                Flexible(child: Text(l.deskCoDomainChecked, style: ts.body.copyWith(color: c.ok))),
              ],
            ),
          ] else if (open != null)
            Semantics(header: true, child: Text(l.deskCoUnknownRequester, style: ts.body.copyWith(fontWeight: FontWeight.w600))),
          if (open != null && open.keyChanged && domain != null) ...[
            SizedBox(height: Sp.x3),
            ENotice(key: deskCheckoutKeyChangedKey, tone: ETone.warn, icon: EIcons.keysChanged, title: l.deskCoKeyChanged(domain)),
          ],
          if (open != null && open.caution) ...[
            SizedBox(height: Sp.x3),
            ENotice(key: deskCheckoutCautionKey, tone: ETone.warn, icon: EIcons.alert, title: l.deskCoCaution),
          ] else if (domain != null) ...[
            SizedBox(height: Sp.x3),
            Text(l.deskCoKeyChangedConfirmBody(domain), style: ts.body),
          ],
          SizedBox(height: Sp.x4),
          EFacts([
            (l.deskCoAmount, Text(amount(info.amount), style: ts.body)),
            (l.deskCoNetworkFee, payFeeValue(amount)),
            if (message != null && message.isNotEmpty) (l.invoiceOrderIdLabel, Text(message, style: ts.body)),
          ]),
          if (feeNotice != null) ...[SizedBox(height: Sp.x4), feeNotice],
          if (minutes != null) ...[SizedBox(height: Sp.x3), Text(l.deskCoExpiresIn(minutes), style: ts.bodyDim)],
          if (host != null) ...[SizedBox(height: Sp.x1), Text(l.deskCoAnswerGoesTo(host), style: ts.bodyDim)],
          if (failure != null) ...[
            SizedBox(height: Sp.x4),
            ENotice(tone: ETone.risk, icon: EIcons.error, title: failure),
          ],
        ],
      ),
      foot: open == null || !ref.watch(deskAsksPayPasswordProvider)
          ? null
          : EField(
              label: l.deskInvPayerPassword,
              error: _passwordError,
              child: EPasswordInput(
                key: deskCheckoutPasswordKey,
                controller: _password,
                autofocus: true,
                invalid: _passwordError != null,
                semanticLabel: l.deskInvPayerPassword,
                onChanged: (_) => setState(() => _passwordError = null),
                onSubmitted: (_) => _busy ? null : _approve(open),
                biometricPay: (password) => _busy ? null : _approve(open, password),
              ),
            ),
      actions: [
        EButton(label: _stored ? l.commonClose : l.deskCoDecline, onPressed: _busy ? null : () => Navigator.of(context).pop()),
        EButton.primary(
          key: deskCheckoutApproveKey,
          semanticsId: TrustIds.txIpPay,
          label: l.deskCoApprove,
          busy: _busy,
          onPressed: _busy || _stored || open == null || payFee == null ? null : () => _approve(open),
        ),
      ],
    );
  }

  /// After Approve: the answer on its way, the shop's acceptance and reference, its refusal, or an
  /// answer that reached nobody, with Retry (none in Tor-only mode with a shop that cannot be
  /// reached) and Cancel payment.
  Widget _answered(BuildContext context, InPersonAnswerPost post) {
    final l = context.l10n;
    final ts = context.ts;
    final open = _verdict is CheckoutOpen ? _verdict! as CheckoutOpen : null;
    final domain = open?.domain;
    final done = EButton.primary(semanticsId: TrustIds.txIpDone, label: l.commonDone, onPressed: () => Navigator.of(context).pop());
    if (post.ended != null) return DeskInPersonEndedDialog(title: l.deskCoTitle, post: post);
    final refusal = post.refusal;
    // Refused: the coins of the signed answer stay locked until the user recovers them.
    if (refusal != null) {
      return EDialog(
        title: l.deskCoRefusedTitle,
        tone: ETone.risk,
        icon: EIcons.cancel,
        description: checkoutRouteRefusalWords(l, refusal.reason),
        dismissible: false,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.signedPastLimitRecover, style: ts.bodyDim, textAlign: TextAlign.center),
            if (post.cancelFailed) ...[
              SizedBox(height: Sp.x3),
              ENotice(tone: ETone.risk, icon: EIcons.error, title: cancelFailedText(l, post.cancelRefusal, l.deskCoCancelFailed)),
            ],
          ],
        ),
        actions: [
          EButton(
            key: deskCheckoutRecoverKey,
            semanticsId: TrustIds.payCancel,
            label: l.txDetailsRecoverCoins,
            busy: post.cancelling,
            onPressed: post.cancelling ? null : post.cancelPayment,
          ),
          EButton.primary(semanticsId: TrustIds.txIpDone, label: l.commonDone, onPressed: post.cancelling ? null : () => Navigator.of(context).pop()),
        ],
      );
    }
    final checkCode = post.checkCode;
    if (checkCode != null) {
      return EDialog(
        title: l.deskCoTitle,
        tone: ETone.ok,
        icon: EIcons.check,
        description: domain != null ? l.deskCoApproved(domain) : l.deskCoApprovedUnknown,
        dismissible: false,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${formatEpicL(l, widget.info.amount.toInt(), decimals: 8, minDecimals: 0)} $epicUnit', style: ts.h2),
            SizedBox(height: Sp.x3),
            SelectableText(l.deskCoReference(checkCode), style: ts.body),
            SizedBox(height: Sp.x3),
            Text(l.deskCoShopCompletes, style: ts.bodyDim),
          ],
        ),
        actions: [done],
      );
    }
    final failed = post.step == InPersonOnlineStep.failed;
    final torOnly = failed && post.torOnlyUnreachable;
    return EDialog(
      title: l.deskCoTitle,
      icon: EIcons.invoice,
      dismissible: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${formatEpicL(l, widget.info.amount.toInt(), decimals: 8, minDecimals: 0)} $epicUnit', style: ts.h2),
          SizedBox(height: Sp.x3),
          if (!failed) DeskInPersonOnlineLine(online: post),
          if (failed)
            ENotice(
              tone: ETone.warn,
              icon: EIcons.alert,
              title: torOnly ? l.deskCoTorOnly : inPersonPostFailedText(l, post),
              actions: torOnly || post.cancelling
                  ? const []
                  : [EButton(label: l.commonRetry, size: EBtnSize.inline, onPressed: post.post)],
            ),
          if (post.cancelFailed) ...[
            SizedBox(height: Sp.x3),
            ENotice(tone: ETone.risk, icon: EIcons.error, title: cancelFailedText(l, post.cancelRefusal, l.deskCoCancelFailed)),
          ],
        ],
      ),
      actions: [
        if (failed) ...[
          EButton(
            key: deskCheckoutCancelPaymentKey,
            kind: EBtnKind.danger,
            semanticsId: TrustIds.payCancel,
            label: l.deskCoCancelPayment,
            busy: post.cancelling,
            onPressed: post.cancelling ? null : post.cancelPayment,
          ),
          EButton(label: l.commonClose, onPressed: post.cancelling ? null : () => Navigator.of(context).pop()),
        ] else
          done,
      ],
    );
  }
}
