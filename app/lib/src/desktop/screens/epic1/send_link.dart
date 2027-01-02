// SPDX-License-Identifier: Apache-2.0
/// Send for an epic1 link: one field, "epic1 link or contact". A link is read, its
/// amount and message fill the fields, both editable, and the payment is reviewed and paid. The
/// Payment sent modal follows; under it the page waits for the recipient with Done and "Cancel
/// and unlock", and gives way to Send's start, the classic form, once the payment is answered.
/// A contact goes to the paired send, and a classic address or transaction goes back to the
/// classic form or Import.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../amount.dart' as shared show formatEpic;
import '../../../epic1.dart';
import '../../../epic1_paying.dart';
import '../../../cancel_final.dart' show neededFeeOf;
import '../../../errors.dart' show leftWaiting;
import '../../../l10n.dart' show LocalizedFormatException, localDecimal;
import '../../../log.dart';
import '../../../models.dart' show SendOptions, WalletError, WalletErrorKind;
import '../../../providers.dart' show defaultMinimumConfirmations;
import '../../../recipient.dart' show RecipientKind, epic1AsLink, unwrapAddress;
import '../../../scan/scan_router.dart';
import '../../../settings_file/host_settings.dart' show hostSettings;
import '../../../trust_ids.dart';
import '../../../wallet/approval.dart';
import '../../../ui/theme/epic1_mark.dart';
import '../../../ui/method_names.dart' show recipientMethodWord;
import '../../data/desk_errors.dart' show deskErrorText, deskPaymentErrorText;
import '../../data/pairing_state.dart' show deskContactPairingProvider, deskPairsProvider;
import '../../app/desk_fee_retry.dart';
import '../../app/payment_outcome.dart' show DeskPaymentOutcome, deskPaymentOutcomeProvider;
import '../../app/tour.dart' show TourTarget;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import '../scan/desk_scan.dart';
import '../scan/desk_scan_text.dart';
import '../in_person/in_person_entry.dart' show openDeskInPersonText, openDeskPayInPerson;
import '../transfer/contact_picker.dart' show contactEpic1Link, showContactPicker;
import '../transfer/file_panels.dart' show ResultGlyph, ResultPanel;
import '../transfer/import_tx_screen.dart' show ImportArgs;
import '../transfer/payment_sent.dart';
import '../transfer/send_screen.dart' show DeskContactAddressMenu, SendArgs, SendSummaryPanel;
import '../wallet/tx_display.dart' show statusOf;
import 'epic1_files.dart';
import 'no_shared_dialog.dart' show showDeskNoSharedMailbox;

enum _Step { form, waiting }

class Epic1SendPage extends ConsumerStatefulWidget {
  const Epic1SendPage({super.key, this.code, this.amount, this.message, this.contact});

  /// A link or text Send opens with (a desktop link, [SendArgs.code]).
  final String? code;

  /// The amount Send opens with (an amount typed on Home); a link's own amount replaces it.
  final String? amount;

  /// The message Send opens with (typed on Home), for [code] only; a link's own message replaces it.
  final String? message;

  /// The contact whose epic1 link [code] is: its other ways (an address, a pairing) are offered
  /// under To.
  final Contact? contact;

  @override
  ConsumerState<Epic1SendPage> createState() => _Epic1SendPageState();
}

/// One approved payment: the [link] as read, its [info], the [amount], its [fee] and the [message].
class _Approved {
  const _Approved({required this.link, required this.info, required this.amount, required this.fee, required this.message, required this.approval});

  final String link;
  final Epic1LinkInfo info;
  final int amount;
  final int fee;
  final String message;
  final Approval approval;
}

class _Epic1SendPageState extends ConsumerState<Epic1SendPage> with FeeRetry<Epic1SendPage>, DeskFeeRetry<Epic1SendPage> {
  final _to = TextEditingController();
  final _amount = TextEditingController();
  final _message = TextEditingController();
  String _last = '';
  String Function(AppLocalizations l)? _error;
  String? _amountError;
  bool _reading = false;

  /// The last [_read]: a slower one before it changes nothing.
  int _readAsked = 0;
  String? _link;
  Epic1LinkInfo? _info;
  _Step _step = _Step.form;
  bool _busy = false;

  /// Review was pressed and waits for the fee.
  bool _reviewing = false;

  /// The contact paid by its epic1 link: [Epic1SendPage.contact] or one picked here.
  Contact? _contact;

  /// The network fee for the amount, as Send estimates it; null until it comes.
  int? _fee;
  int _feeAsked = 0;

  /// Why the last estimate failed; null while one is on its way or came.
  Object? _feeError;
  Epic1Payment? _pay;

  /// What was approved, from the review to the end of the payment and on the page after it. While
  /// [_paying] nothing else is reviewed or paid.
  _Approved? _approved;
  bool _paying = false;
  final _approvals = Approvals();

  /// The Payment sent modal is on screen.
  bool _sentShown = false;

  /// The payment was answered while the modal was on screen: Send's start follows the modal.
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _amount.text = widget.amount ?? '';
    _contact = widget.contact;
    final code = widget.code;
    if (code != null && code.trim().isNotEmpty) {
      // In the field as a paste would put it; what it is not clears it.
      _to.text = _last = code.trim();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_open(code));
      });
    }
  }

  @override
  void dispose() {
    _to.dispose();
    _amount.dispose();
    _message.dispose();
    super.dispose();
  }

  Epic1Wallet? get _e1 => ref.read(deskApiProvider).epic1;

  void _fail(String Function(AppLocalizations l) error) => setState(() {
    _error = error;
    _reading = false;
    _link = null;
    _info = null;
  });

  Future<void> _paste() async {
    final d = await Clipboard.getData(Clipboard.kTextPlain);
    final t = d?.text?.trim();
    if (t == null || t.isEmpty || !mounted) return;
    _to.text = t;
    _last = t;
    await _open(t);
  }

  Future<void> _scan() async {
    final r = await deskScanQr(context, title: context.l10n.scanQrTitle, hint: context.l10n.scanQrHint);
    final t = r?.scanText;
    if (t == null || t.isEmpty || !mounted) return;
    _to.text = t;
    _last = t;
    await _open(t);
  }

  /// One change of 8 or more characters is a paste and is read at once; typing only clears
  /// the error.
  void _changed(String text) {
    final pasted = text.length - _last.length >= 8;
    _last = text;
    // Emptied: the classic form is Send's start, and it keeps the amount typed here.
    if (text.trim().isEmpty) return _start(amount: _amount.text.trim());
    if (pasted) {
      unawaited(_open(text));
      return;
    }
    setState(() {
      _error = null;
      if (_reading || (_link != null && text.trim() != _link)) {
        // A read on its way is of the text before.
        _readAsked++;
        _reading = false;
        _link = null;
        _info = null;
      }
    });
  }

  /// A pasted or opened [text]: an epic1 link, an epic1 file's text, an in-person code, or
  /// a classic code, which goes back to its own screen.
  Future<void> _open(String text) async {
    final t = unwrapAddress(text.trim());
    if (t.isEmpty) return;
    setState(() {
      _error = null;
    });
    if (looksLikeEpictx(t)) {
      setState(() => _to.clear());
      _last = '';
      await openDeskEpictx(context, ref, t);
      return;
    }
    // A bare epic1 address is paid as a link without an amount.
    if (looksLikeEpic1Link(t)) return _read(epic1AsLink(t));
    if (await openDeskInPersonText(context, t)) {
      if (mounted) setState(() => _to.clear());
      _last = '';
      return;
    }
    if (!mounted) return;
    final nav = ref.read(deskNavProvider.notifier);
    switch (deskClassify(ref.read(deskApiProvider), t)) {
      // A classic address, request or transaction goes back to its own screen.
      case ScannedAddress() || PaymentRequest() || WrongNetwork() || PairingLink():
        nav.go(DeskRoute.send, SendArgs(code: t));
      case SlateText() || SlateFrames():
        nav.go(DeskRoute.importTx, ImportArgs(text: t));
      default:
        // No code: a name, so the contacts are searched for it, as the field's line says
        // ("epic1 link or contact").
        await _pick(query: t);
    }
  }

  Future<void> _read(String link) async {
    final e1 = _e1;
    if (e1 == null) return;
    final ask = ++_readAsked;
    setState(() {
      _reading = true;
      _info = null;
      _link = null;
    });
    final Epic1LinkInfo info;
    try {
      info = await e1.readLink(link);
    } on Object catch (e) {
      if (mounted && ask == _readAsked) _fail((l) => deskErrorText(e, l));
      return;
    }
    if (!mounted || ask != _readAsked) return;
    if (info.amount case final asked?) _amount.text = localDecimal(context.l10n, shared.formatEpic(asked));
    _message.text = info.message ?? (_to.text.trim() == widget.code?.trim() ? widget.message : null) ?? '';
    setState(() {
      _reading = false;
      _link = link;
      _info = info;
      _amountError = null;
    });
    feeSettled();
    unawaited(_estimate());
  }

  Future<void> _pick({String query = ''}) async {
    final c = await showContactPicker(context, send: true, query: query);
    if (c == null || !mounted) return;
    // No pairing that takes epic1: the contact's epic1 link is paid, as if pasted.
    if (contactEpic1Link(ref, c, watch: false) case final link?) {
      _to.text = link;
      _last = link;
      _contact = c;
      return _open(link);
    }
    // The paired send: it goes native by itself for a contact with epic1.
    ref.read(deskNavProvider.notifier).go(DeskRoute.send, SendArgs(contact: c));
  }

  int? _nano() {
    final l = context.l10n;
    final raw = _amount.text.trim();
    if (raw.isEmpty) {
      setState(() => _amountError = l.deskSendErrAmountEnter);
      return null;
    }
    final int nano;
    try {
      nano = parseEpicIn(l, raw);
    } on LocalizedFormatException catch (e) {
      setState(() => _amountError = e.text(l));
      return null;
    }
    if (nano <= 0) {
      setState(() => _amountError = l.deskSendErrAmountZero);
      return null;
    }
    return nano;
  }

  /// The amount in the field; 0 when it is not a valid one.
  int get _shownNano {
    try {
      final n = parseEpicIn(context.l10n, _amount.text.trim());
      return n > 0 ? n : 0;
    } on Object {
      return 0;
    }
  }

  @override
  bool get canRetryFee => _step == _Step.form && !_busy && !_reading && !_reviewing;

  @override
  void clearFeeError() => _feeError = null;

  /// Estimates the fee for the amount shown, as Send does; the last ask wins.
  Future<void> _estimate() async {
    final n = _shownNano;
    final ask = ++_feeAsked;
    // The fee shown is the amount before's.
    if (_fee != null || _feeError != null) setState(() => _fee = _feeError = null);
    if (n <= 0) return feeSettled();
    try {
      final fee = await ref.read(deskApiProvider).estimateFee(n);
      if (!mounted || ask != _feeAsked) return;
      feeSettled();
      setState(() => _fee = fee);
    } on Object catch (e) {
      if (!mounted || ask != _feeAsked) return;
      setState(() => _feeError = e);
      feeFailed(e, _estimate);
    }
  }

  void _review() {
    if (_info == null) {
      unawaited(_open(_to.text));
      return;
    }
    final nano = _nano();
    if (nano != null) unawaited(_openReview(nano));
  }

  /// The review over the form: to whom, the amount, the message, the fee and the total. Send
  /// asks the wallet's password first, as every send does, unless Ask for password on
  /// payments is off.
  Future<void> _openReview(int nano) async {
    // The one place a payment starts, whatever pressed for it: one at a time,
    // and none from the old form once it is paid.
    if (_paying || _step != _Step.form) return;
    final link = _link!;
    _paying = true;
    try {
      // The review always shows the fee: without one it does not open.
      final fee = _fee ?? await _askFee();
      if (fee == null || !mounted || _step != _Step.form || _link != link || _shownNano != nano) return;
      final approval = _approvals.give('$nano $link', maxFee: BigInt.from(fee));
      await _reviewAndPay(_Approved(link: link, info: _info!, amount: nano, fee: fee, message: _message.text.trim(), approval: approval));
    } finally {
      _paying = false;
    }
  }

  /// The fee asked for Review; null, with the reason told, when it did not come.
  Future<int?> _askFee() async {
    setState(() => _reviewing = true);
    try {
      await _estimate();
    } finally {
      if (mounted) setState(() => _reviewing = false);
    }
    if (!mounted) return null;
    if (_feeError case final why?) showEToast(context, deskErrorText(why, context.l10n), tone: ETone.risk);
    return _fee;
  }

  /// The review dialog of [asked], open until its payment ended, then what came of it. On the
  /// second try after "No shared mailbox" ([retry]) it was approved already and pays at once.
  Future<void> _reviewAndPay(_Approved asked, {bool retry = false}) async {
    final _Approved(:info, amount: nano, :fee, :message) = asked;
    final api = ref.read(deskApiProvider);
    final asks = ref.read(deskAsksPayPasswordProvider);
    // The app may close the page while the payment runs: how it ended is said all the same.
    final outcome = ref.read(deskPaymentOutcomeProvider.notifier).begin();
    final desk = ref.read(deskProvider.notifier);
    Future<Epic1Payment?>? running;
    await showEDialog<void>(
      context,
      builder: (ctx) {
        final l = ctx.l10n;
        return _E1Review(
          checkPassword: asks ? api.checkPassword : null,
          startBusy: retry,
          onSend: () async {
            // The page is gone: nothing is paid.
            if (mounted) await (running = _payLink(asked));
          },
          facts: EFacts([
            (
              l.deskE1To,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(_kind(l, info), style: ctx.ts.strong), Epic1ShortAddress(info.address)],
              ),
            ),
            (l.deskSendAmount, EMoney(nano, surface: AmountSurface.exact)),
            if (message.isNotEmpty) (l.deskSendFactMessage, Text(message)),
            (l.deskSendNetworkFee, EMoney(fee, surface: AmountSurface.exact)),
            (l.deskSendTotal, EMoney(nano + fee, surface: AmountSurface.exact, weight: FontWeight.w600)),
          ], labelWidth: 100.u),
        );
      },
    );
    if (running case final pays?) await _paid(asked, pays, retry: retry, outcome: outcome, desk: desk);
  }

  /// Pays what was [approved], whatever the form says since; null, with nothing done, while the
  /// same link is being paid.
  Future<Epic1Payment?> _payLink(_Approved approved) async {
    final e1 = _e1;
    if (e1 == null) return null;
    setState(() => _busy = true);
    final conf = ref.read(deskProvider).balance?.minConfirmations ?? defaultMinimumConfirmations;
    return ref
        .read(epic1PayingProvider.notifier)
        .once(
          approved.link,
          () => e1.payLink(
            link: approved.link,
            amount: BigInt.from(approved.amount),
            minimumConfirmations: BigInt.from(conf),
            message: approved.message,
            options: SendOptions.approved(null, approved.approval),
          ),
        );
  }

  /// Lists the payment at once: paid through [Epic1Wallet], the wallet's list does not have it yet.
  static Future<void> _list(DeskController desk) async {
    try {
      await desk.api.relist();
    } on Object catch (e) {
      logWarn('epic1', 'payment not listed: ${e.runtimeType}');
    }
    await desk.refresh();
  }

  /// What came of the payment [pays] of what was [approved]; [retry] on the second try after
  /// "No shared mailbox". With the page gone, or behind a lock, [outcome] says it.
  Future<void> _paid(
    _Approved approved,
    Future<Epic1Payment?> pays, {
    required bool retry,
    required DeskPaymentOutcome outcome,
    required DeskController desk,
  }) async {
    try {
      final p = await pays;
      if (p == null) return;
      _approvals.ended();
      if (!mounted || !outcome.pageTells(mounted)) {
        if (outcome.pageTells(true)) unawaited(_list(desk));
        outcome.sent(txId: p.txId, delivered: p.delivered);
        _emptyBehindLock();
        return;
      }
      setState(() {
        _pay = p;
        _approved = approved;
        _step = _Step.waiting;
      });
      unawaited(_list(desk));
      unawaited(_showSent(p, approved));
    } on Object catch (e) {
      final waits = leftWaiting(e);
      if (!mounted || !outcome.pageTells(mounted)) {
        if (waits && outcome.pageTells(true)) unawaited(_list(desk));
        outcome.failed((l) => deskPaymentErrorText(e, l), inActivity: waits);
        if (waits) _emptyBehindLock();
      } else if (e is WalletError && e.kind == WalletErrorKind.noSharedMailbox && !retry) {
        setState(() => _busy = false);
        // Nothing was sent: add the recipient's mailbox, then pay again.
        await _addMailboxAndPay(e, approved);
      } else {
        showEToast(context, deskPaymentErrorText(e, context.l10n), tone: ETone.risk);
        // Not paid: the next review shows what it costs now.
        if (neededFeeOf(e) case final fee?) setState(() => _fee = fee.toInt());
        if (waits) {
          _approvals.ended();
          // The payment is in Activity: this form would make a second one.
          unawaited(_list(desk));
          _start();
        }
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        // Back on the form without a fee: asked again.
        if (_step == _Step.form && _fee == null) unawaited(_estimate());
      }
    }
  }

  /// The payment ended during a lock. Should that lock fail, Send is open again: empty, as the
  /// filled form would make a second payment. Unlock, once open, stays.
  void _emptyBehindLock() {
    if (mounted && ref.read(deskNavProvider).route == DeskRoute.send) _start();
  }

  /// "No shared mailbox": the step that adds the recipient's mailbox; what was reviewed is
  /// paid again once it is in the list. Left, the form stays as it was.
  Future<void> _addMailboxAndPay(WalletError e, _Approved approved) async {
    final e1 = _e1;
    if (e1 == null) return;
    final shipped = e is NoSharedMailbox && e.shipped.isNotEmpty ? e.shipped : hostSettings.config.mailboxesShipped;
    final host = await showDeskNoSharedMailbox(context, wallet: e1, shipped: shipped);
    if (host == null || !mounted) return;
    showEToast(context, context.l10n.slAdded(host), tone: ETone.ok);
    await _reviewAndPay(approved, retry: true);
  }

  /// The Payment sent modal for [p], over the waiting page.
  Future<void> _showSent(Epic1Payment p, _Approved approved) async {
    _sentShown = true;
    await showPaymentSent(context, txId: p.txId, amount: approved.amount, address: p.address, method: _kind(context.l10n, approved.info), epic1Link: true, delivered: p.delivered);
    _sentShown = false;
    // Answered meanwhile: Send's start, unless the modal left for Activity.
    if (mounted && _answered && ref.read(deskNavProvider).route == DeskRoute.send) _start();
  }

  Future<void> _cancel() async {
    final p = _pay;
    if (p == null) return;
    setState(() => _busy = true);
    try {
      await ref.read(deskProvider.notifier).cancelTx(p.txId);
    } on Object catch (e) {
      if (mounted) showEToast(context, context.l10n.deskTxNotCancelled, text: deskErrorText(e, context.l10n), tone: ETone.risk);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// What the link is: a request link when it asks an amount or carries a message.
  static String _kind(AppLocalizations l, Epic1LinkInfo info) =>
      info.amount != null || (info.message?.isNotEmpty ?? false) ? l.deskE1RequestLink : l.deskE1PaymentLink;

  /// Back to Send's start, the classic form: To cleared, or the payment done. It opens empty
  /// (but for [amount]) with To focused, whatever the classic form held before the link.
  /// The contact's other way picked under To: the classic form with that address, or with its
  /// pairing; the amount typed stays.
  void _otherWay(Contact c, {String? address, String? pairingId}) {
    final amount = _amount.text.trim();
    ref.read(deskNavProvider.notifier).go(DeskRoute.send, SendArgs(contact: c, recipient: address, pairingTo: pairingId, amount: amount.isEmpty ? null : amount));
  }

  /// Under the recipient's row, for a contact paid by its epic1 link: "epic1 link" and Change,
  /// a menu of its addresses; or, for a contact with a pairing and no address, the paired
  /// address. Nothing when the contact has no other way.
  Widget? _otherWays() {
    final c = _contact;
    final link = _link;
    final own = c?.epic1;
    if (c == null || link == null || own == null || epic1AsLink(own) != epic1AsLink(link)) return null;
    final l = context.l10n;
    final pairingId = c.methodKinds.isEmpty && ref.watch(deskPairsProvider) ? ref.watch(deskContactPairingProvider(c.id))?.id : null;
    if (c.methodKinds.isEmpty && pairingId == null) return null;
    return Padding(
      key: const ValueKey('e1-other-way'),
      padding: EdgeInsets.only(top: Sp.x2),
      child: Row(
        children: [
          Icon(EIcons.link, size: Ctl.iconSm, color: context.dc.dim),
          SizedBox(width: Sp.x2),
          Expanded(child: Text(recipientMethodWord(l, RecipientKind.epic1), style: context.ts.small)),
          if (c.methodKinds.isNotEmpty)
            DeskContactAddressMenu(contact: c, current: own, onPick: (a) {
              if (a != own) _otherWay(c, address: a);
            })
          else
            EButton.ghost(key: const ValueKey('e1-other-pairing'), label: l.sendRoutePaired, size: EBtnSize.inline, onPressed: () => _otherWay(c, pairingId: pairingId)),
        ],
      ),
    );
  }

  void _start({String amount = ''}) => ref
      .read(deskNavProvider.notifier)
      .reset(DeskRoute.send, SendArgs(amount: amount.isEmpty ? null : amount, focusTo: true));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    listenFeeRetry();
    // The payment's row in the list says when it was answered or cancelled.
    Tx? rowOf(List<Tx>? txs) => _pay == null ? null : txs?.where((t) => t.id == _pay!.txId).firstOrNull;
    final tx = rowOf(ref.watch(deskProvider.select((s) => s.txs)));
    // Answered: back to Send's start, with a toast. While the modal is open it says how far the
    // payment is, and the start waits until it closes: the classic form takes the focus.
    ref.listen(deskProvider.select((s) => s.txs), (_, txs) {
      final row = rowOf(txs);
      if (_answered || row == null || row.state == TxState.waitingRecipient || row.state == TxState.cancelled) return;
      if (_sentShown) return setState(() => _answered = true);
      showEToast(context, context.l10n.deskPaySentTitle, tone: ETone.ok);
      _start();
    });
    final Widget body = switch (_step) {
      _Step.waiting when tx?.state == TxState.cancelled => ResultPanel(
        key: const ValueKey('e1-cancelled'),
        glyph: const ResultGlyph(icon: EIcons.cancel, tone: ETone.neutral),
        title: l.deskE1Cancelled,
        text: epicTextL(l, tx!.amount),
        actions: [EButton.primary(key: const ValueKey('e1-done'), label: l.deskE1Done, onPressed: _start)],
      ),
      // Answered under the open modal: nothing left to wait for here.
      _Step.waiting when _answered => const SizedBox.shrink(),
      _Step.waiting => _waiting(_pay!),
      _Step.form => _form(),
    };
    // The form is a two-column page (docs/desktop-ui.md, Two-column pages), as Send; the
    // waiting and result steps keep the mid width.
    return EPage(
      title: l.deskSendTitle,
      width: EPageWidth.full,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: _step == _Step.form ? Max.columns : Ctl.mid),
        child: body,
      ),
    );
  }

  /// Send's form with an epic1 link in To: the To card (Pay in person under it), the Amount
  /// and Message cards, and Send's summary beside them with Review; under each other when
  /// narrow. Once the link is read the To field gives way to the recipient's row and the seal
  /// line, and its amount and message fill their fields.
  Widget _form() {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final info = _info;
    final error = _error?.call(l);
    final empty = _to.text.trim().isEmpty;
    final st = ref.watch(deskProvider);
    final n = _shownNano;
    Widget card(Key? key, List<Widget> children) => EPanel(
      key: key,
      padding: EdgeInsets.all(Sp.panel),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
    // Whom it goes to is the page's object: the ticked card, as on Send.
    final toCard = TourTarget(
      id: 'e1-send-form',
      child: EPageObject(child: card(const ValueKey('e1-send-form'), [
        if (info != null)
          EField(
            label: l.deskSendTo,
            child: _Recipient(address: info.address, kind: _kind(l, info), onClear: _start),
          )
        else
          EField(
            label: l.deskSendTo,
            error: error,
            help: error == null && empty ? l.deskE1SendField : null,
            child: EInput(
              key: const ValueKey('e1-send-to'),
              semanticsId: TrustIds.e1SendTo,
              controller: _to,
              mono: true,
              fadeEnd: true,
              autofocus: true,
              invalid: error != null,
              hint: l.deskE1SendFieldHint,
              semanticLabel: l.deskE1SendFieldSem,
              onChanged: _changed,
              onSubmitted: (t) => unawaited(_open(t)),
              trailingTabStop: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_reading)
                    Padding(padding: EdgeInsets.symmetric(horizontal: Sp.x2), child: ESpinner(size: 16.u))
                  else if (empty)
                    EIconButton(key: const ValueKey('e1-paste'), icon: EIcons.paste, label: l.commonPaste, size: EBtnSize.inline, tabStop: false, onPressed: _paste)
                  else
                    EIconButton(key: const ValueKey('e1-clear'), icon: EIcons.close, label: l.deskSendClearTo, size: EBtnSize.inline, onPressed: _start),
                  if (empty && !_reading) ...[SizedBox(width: Sp.x1), DeskScanButton(key: const ValueKey('e1-scan'), onScan: _scan, size: EBtnSize.inline)],
                  SizedBox(width: Sp.x1),
                  EButton(key: const ValueKey('e1-contacts'), label: l.deskSendContacts, icon: EIcons.contacts, size: EBtnSize.inline, onPressed: _pick),
                ],
              ),
            ),
          ),
        if (info != null) ?_otherWays(),
        if (empty && !_reading) const DeskNoCameraLine(),
        // LEPIC seals every payment to a link, so the line holds before it is sent.
        if (info != null) ...[
          SizedBox(height: Sp.x3),
          Container(
            key: const ValueKey('e1-seal'),
            padding: EdgeInsets.symmetric(horizontal: Sp.x3, vertical: Sp.x2),
            decoration: BoxDecoration(color: c.okSoft, borderRadius: BorderRadius.circular(Rad.sm)),
            child: Row(
              children: [
                const SealedWithEpic1(),
                SizedBox(width: Sp.x3),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: _SealSweep(words: metaLine([if (n > 0) epicTextL(l, n), _message.text.trim()])),
                  ),
                ),
              ],
            ),
          ),
        ],
        SizedBox(height: Sp.x2),
        // Flush with the field's edge, as Send's Pay with a file.
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Transform.translate(
            offset: Offset(-EButton.labelInset(EBtnSize.inline), 0),
            child: EButton.ghost(
              key: const ValueKey('e1-pay-in-person'),
              semanticsId: TrustIds.e1PayInPerson,
              label: l.deskE1PayInPerson,
              icon: EIcons.phone,
              size: EBtnSize.inline,
              onPressed: () => unawaited(openDeskPayInPerson(context)),
            ),
          ),
        ),
      ])),
    );
    final asked = info?.amount;
    final linkMessage = info?.message ?? '';
    final amountCard = card(null, [
      EField(
        label: l.deskSendAmount,
        error: _amountError,
        help: asked == null ? null : (BigInt.from(n) == asked ? l.deskE1FromLink : l.deskE1SendLinkAsks(epicTextL(l, asked.toInt()))),
        child: EInput(
          key: const ValueKey('e1-amount'),
          semanticsId: TrustIds.e1Amount,
          controller: _amount,
          mono: true,
          hint: '0',
          invalid: _amountError != null,
          semanticLabel: l.deskSendAmountSem,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) {
            setState(() => _amountError = null);
            feeSettled();
            unawaited(_estimate());
          },
          onSubmitted: (_) => _review(),
        ),
      ),
    ]);
    final messageCard = card(null, [
      EField(
        label: l.deskSendMessage,
        optional: true,
        aside: Text(l.deskSendMessageCount(_message.text.characters.length, epic1MessageMax), style: ts.mono(size: Fs.xs, color: c.faint)),
        help: linkMessage.isNotEmpty && _message.text == linkMessage ? l.deskE1FromLink : l.deskSendMessageHelp,
        child: EInput(
          key: const ValueKey('e1-link-message'),
          controller: _message,
          maxLines: 3,
          semanticLabel: l.deskSendMessage,
          inputFormatters: [LengthLimitingTextInputFormatter(epic1MessageMax)],
          onChanged: (_) => setState(() {}),
        ),
      ),
    ]);
    // Also while this link is paid from a page left meanwhile.
    final busy = _busy || ref.watch(epic1PayingProvider.select((links) => links.contains(_link)));
    final summary = SendSummaryPanel(
      titleTrailing: info == null ? null : Epic1Mark(fontSize: Fs.md, color: c.text),
      to: info == null ? null : shortMiddle(info.address, keep: 18),
      amount: n,
      fee: n > 0 ? _fee : null,
      feeLoading: n > 0 && _fee == null && _feeError == null,
      spendable: st.balance?.spendable,
      updating: st.status?.syncProgress != null,
      hint: error != null || _amountError != null ? l.deskSendHintFix : (info == null ? l.deskE1SendFieldHint : (_reviewing ? l.deskSendHintChecking : l.deskSendNothingLeaves)),
      reviewing: _reading || _reviewing || busy,
      onReview: empty || _reading || _reviewing || busy || (info != null && n <= 0) ? null : _review,
      reviewLabel: l.deskE1Review,
      reviewKey: const ValueKey('e1-review'),
      reviewId: TrustIds.e1Review,
      lockRows: false,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final form = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [toCard, SizedBox(height: Sp.x3), amountCard, if (info != null) ...[SizedBox(height: Sp.x3), messageCard]],
        );
        if (box.maxWidth >= Lay.xl) return PageColumns(main: form, side: summary);
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [form, SizedBox(height: Sp.col), summary]);
      },
    );
  }

  /// The payment while the recipient has not answered: the epic1 mark, to whom and how much,
  /// the amount and the message, and what can be done. The same card as the page's results.
  Widget _waiting(Epic1Payment p) {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final _Approved(:info, amount: paid, :message) = _approved!;
    final row = ref.watch(deskProvider.select((s) => s.txs?.where((t) => t.id == p.txId).firstOrNull));
    // Not delivered, or not known to be: only Send again, on its page, sends it.
    final unsent = row?.canSendAgain ?? !p.delivered;
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: EModalCard(
        key: const ValueKey('e1-waiting'),
        width: 560.u,
        tone: unsent ? ETone.warn : ETone.info,
        epic1Mark: true,
        heading: Semantics(
          header: true,
          child: Text(!unsent ? l.deskE1Waiting : (row == null ? l.deskTxSendUnconfirmed : statusOf(l, row).$1), style: ts.h2, textAlign: TextAlign.center),
        ),
        lead: !unsent ? l.deskPaySentBody : l.txDetailsNotDeliveredBody,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.all(Sp.x4),
              decoration: panelBox(c),
              child: Row(
                children: [
                  Epic1Face(size: 36.u),
                  SizedBox(width: Sp.x3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Epic1ShortAddress(p.address),
                        Text(_kind(l, info), style: ts.small, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  SizedBox(width: Sp.x3),
                  EMoney(-paid, sign: true, color: c.txSent, size: Fs.lg),
                ],
              ),
            ),
            SizedBox(height: Sp.x3),
            EFacts([
              (l.deskSendAmount, EMoney(paid, surface: AmountSurface.exact)),
              if (message.isNotEmpty) (l.deskSendFactMessage, Text(message)),
            ], labelWidth: 100.u),
          ],
        ),
        actions: [
          EButton(
            key: const ValueKey('e1-cancel-unlock'),
            semanticsId: TrustIds.e1CancelUnlock,
            label: l.deskE1CancelUnlock,
            icon: EIcons.lock,
            onPressed: _busy ? null : () => unawaited(_cancel()),
          ),
          if (unsent)
            EButton(
              key: const ValueKey('e1-waiting-view'),
              label: l.deskSendViewTx,
              onPressed: _busy ? null : () => ref.read(deskNavProvider.notifier).go(DeskRoute.activity, p.txId),
            ),
          EButton.primary(key: const ValueKey('e1-waiting-done'), label: l.deskE1Done, onPressed: _busy ? null : _start),
        ],
      ),
    );
  }
}

/// The link's recipient in the To field's place, as tall and edged as the input: the epic1
/// mark on a plain tile, the address short with its ends in the accent, what it is, and Clear.
class _Recipient extends StatelessWidget {
  const _Recipient({required this.address, required this.kind, required this.onClear});

  final String address;

  /// "Request link" or "Payment link".
  final String kind;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final l = context.l10n;
    return Container(
      key: const ValueKey('e1-recipient'),
      constraints: BoxConstraints(minHeight: Ctl.md),
      padding: EdgeInsetsDirectional.only(start: Sp.x2, end: Sp.x1),
      decoration: BoxDecoration(color: c.s2, borderRadius: BorderRadius.circular(Rad.sm), border: Border.all(color: c.lineField)),
      child: Row(
        children: [
          Epic1Face(size: 28.u),
          SizedBox(width: Sp.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [Epic1ShortAddress(address), Text(kind, style: context.ts.caption)],
            ),
          ),
          SizedBox(width: Sp.x2),
          EIconButton(key: const ValueKey('e1-clear'), icon: EIcons.close, label: l.deskSendClearTo, size: EBtnSize.inline, onPressed: onClear),
        ],
      ),
    );
  }
}

/// The payment's [words] turning into blocks at the end of the seal line: once, after a short
/// pause, and the blocks at once when animations are off. Decoration, not read out.
class _SealSweep extends StatefulWidget {
  const _SealSweep({required this.words});

  final String words;

  @override
  State<_SealSweep> createState() => _SealSweepState();
}

class _SealSweepState extends State<_SealSweep> with SingleTickerProviderStateMixin {
  static const _pause = Duration(milliseconds: 240);
  late final AnimationController _run = AnimationController(vsync: this, duration: _pause + Dur.slow);
  late final Animation<double> _sweep = CurvedAnimation(
    parent: _run,
    curve: Interval(_pause.inMilliseconds / (_pause + Dur.slow).inMilliseconds, 1, curve: Motion.easeOut),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _run.value = 1;
    } else {
      _run.forward();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _sweep,
        builder: (context, words) => CustomPaint(
          foregroundPainter: _BlocksPainter(c.ok.withValues(alpha: 0.5), _sweep.value, block: 5.u, gap: 2.u),
          child: Opacity(opacity: 1 - _sweep.value, child: words),
        ),
        child: Text(widget.words, style: context.ts.mono(size: Fs.xs, color: c.dim), maxLines: 1, softWrap: false, overflow: TextOverflow.clip),
      ),
    );
  }
}

/// A row of small blocks over the first [shown] share of the width.
class _BlocksPainter extends CustomPainter {
  const _BlocksPainter(this.color, this.shown, {required this.block, required this.gap});

  final Color color;
  final double shown;
  final double block;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final end = size.width * shown;
    for (var x = 0.0; x < end; x += block + gap) {
      final right = x + block;
      canvas.drawRect(Rect.fromLTRB(x, gap, right < end ? right : end, size.height - gap), paint);
    }
  }

  @override
  bool shouldRepaint(_BlocksPainter old) => old.color != color || old.shown != shown || old.block != block || old.gap != gap;
}

/// The epic1 review: [facts], then the wallet's password; Send runs [onSend] once the password
/// is right and closes it when that ended, Back closes it. With [checkPassword] null (Ask for
/// password on payments off) there is no password field. [startBusy] sends at once.
class _E1Review extends StatefulWidget {
  const _E1Review({required this.facts, required this.checkPassword, required this.onSend, this.startBusy = false});

  final Widget facts;
  final Future<void> Function() onSend;
  final bool startBusy;
  final Future<bool> Function(String password)? checkPassword;

  @override
  State<_E1Review> createState() => _E1ReviewState();
}

class _E1ReviewState extends State<_E1Review> {
  final _password = TextEditingController(text: deskNoLock ? 'demo' : '');
  late bool _busy = widget.startBusy;
  String? _wrong;

  bool get _asks => widget.checkPassword != null && !widget.startBusy;
  bool get _ready => !_busy && (!_asks || _password.text.isNotEmpty);

  @override
  void initState() {
    super.initState();
    // Not while the dialog is built: paying changes the page and the providers.
    if (widget.startBusy) scheduleMicrotask(_send);
  }

  @override
  void dispose() {
    _password.clear();
    _password.dispose();
    super.dispose();
  }

  Future<void> _go([String? biometric]) async {
    if (_busy || (!_ready && biometric == null)) return;
    setState(() => _busy = true);
    if (!_asks) return _send();
    bool ok;
    try {
      ok = await widget.checkPassword!(biometric ?? _password.text);
    } on Object catch (e) {
      logWarn('desk', 'epic1 send password check ended with ${e.runtimeType}');
      ok = false;
    }
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _busy = false;
        _wrong = context.l10n.deskSendWrongPassword;
      });
      _password.selection = TextSelection(baseOffset: 0, extentOffset: _password.text.length);
      return;
    }
    _password.clear();
    await _send();
  }

  /// Sends, then closes this dialog, also when another one opened over it meanwhile (Close asked
  /// "A send is in progress"): only this route goes.
  Future<void> _send() async {
    try {
      await widget.onSend();
    } on Object {
      // The page tells it, once this dialog is closed.
    }
    if (!mounted) return;
    final route = ModalRoute.of(context);
    final nav = Navigator.of(context);
    if (route == null || route.isCurrent) {
      nav.pop();
    } else {
      nav.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dialog = EDialog(
      key: const ValueKey('e1-review-panel'),
      dismissible: !_busy,
      title: l.deskE1ReviewTitle,
      epic1Mark: true,
      body: widget.facts,
      // Enter in the password sends once it is filled.
      foot: !_asks ? null : EForm(
        onSubmit: _ready ? _go : null,
        child: EField(
          label: l.deskSendPassword,
          error: _wrong,
          child: EPasswordInput(
            key: const ValueKey('e1-password'),
            controller: _password,
            autofocus: true,
            invalid: _wrong != null,
            biometricPay: _go,
            onChanged: (_) => setState(() => _wrong = null),
          ),
        ),
      ),
      actions: [
        EButton(key: const ValueKey('e1-back'), label: l.deskE1Back, onPressed: _busy ? null : () => Navigator.of(context).pop()),
        EButton.primary(
          key: const ValueKey('e1-send'),
          semanticsId: TrustIds.e1Send,
          label: l.deskE1Send,
          icon: EIcons.send,
          busy: _busy,
          onPressed: _ready ? _go : null,
        ),
      ],
    );
    // Nor by a click beside it.
    return PopScope(canPop: !_busy, child: dialog);
  }
}
