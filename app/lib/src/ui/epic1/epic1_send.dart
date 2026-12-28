// SPDX-License-Identifier: Apache-2.0
/// Paying an epic1 link: read, Review, Waiting for the recipient, Sent.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../amount.dart';
import '../../cancel_final.dart' show cancelTellingRelay;
import '../../devices/phone_devices.dart' show deviceServiceProvider;
import '../../epic1.dart';
import '../../epic1_paying.dart';
import '../../errors.dart';
import '../../l10n.dart';
import '../../log.dart' show logInfo;
import '../../mailboxes.dart' show mailboxListProvider;
import '../../models.dart';
import '../../price.dart' show priceProvider;
import '../../providers.dart';
import '../../recipient.dart' show RecipientKind, epic1AsLink;
import '../../settings.dart' show autoLockHoldProvider, clockProvider;
import '../../settings_file/host_settings.dart' show hostSettings;
import '../../wallet/approval.dart';
import '../../wallet/stored_send.dart' show namingStored;
import '../common.dart';
import '../fee_retry.dart';
import '../fiat_amount_field.dart';
import '../first_payment/send_mark.dart';
import '../first_payment/sent_moment.dart';
import '../pin.dart' show showPinSheet;
import '../kit/kit_chip.dart';
import '../kit/kit_ground.dart' show KitGround;
import '../kit/kit_group.dart';
import '../kit/kit_headers.dart';
import '../kit/kit_kv.dart';
import '../kit/kit_result_mark.dart';
import '../kit/kit_row.dart';
import '../kit/kit_sheet.dart';
import '../kit/kit_steps.dart';
import '../kit/kit_tokens.dart';
import '../method_names.dart';
import '../payment_progress.dart';
import '../status_icons.dart' show EpicGlyphs;
import '../theme/epic1_mark.dart';
import '../theme/tokens.dart';
import '../tip.dart';
import '../tx_details_screen.dart' show TxDetailsScreen;
import 'epic1_no_shared.dart' show showNoSharedMailboxSheet;
import '../payment_pin.dart';
import '../pay_arrival.dart' show HoldsArrivals;

/// Keys for tests and the screenshot tour.
const Key epic1FieldSettingsKey = ValueKey('epic1-field-settings');
/// The "No address?" sheet's Pay in person row (an epic1 in-person code).
const Key epic1PayInPersonKey = ValueKey('epic1-pay-in-person');
const Key epic1ReviewAmountKey = ValueKey('epic1-review-amount');
const Key epic1ReviewMessageKey = ValueKey('epic1-review-message');
const Key epic1SendButtonKey = ValueKey('epic1-send-button');
const Key epic1WaitingKey = ValueKey('epic1-waiting');
const Key epic1UndeliveredKey = ValueKey('epic1-undelivered');
const Key epic1CancelUnlockKey = ValueKey('epic1-cancel-unlock');
const Key epic1SentKey = ValueKey('epic1-sent');
const Key epic1DoneKey = ValueKey('epic1-done');
/// The review's way row (epic1 link, Change) of a contact with another way.
const Key epic1OtherWayKey = ValueKey('epic1-other-way');

/// Another way to pay the contact of an epic1 link: one of its addresses of a method, or its
/// pairing's mailbox.
class Epic1OtherWay {
  const Epic1OtherWay.address(RecipientKind this.kind, String this.address) : pairingId = null;
  const Epic1OtherWay.pairing(String this.pairingId) : kind = null, address = null;

  final RecipientKind? kind;
  final String? address;
  final String? pairingId;
}

/// The ways of [contact] beside its epic1 link: its addresses of a method, else its pairing
/// when that pays through its mailbox. Empty for a contact with only a link.
List<Epic1OtherWay> epic1OtherWays(Contact contact, PairingRecord? pairing) => [
  for (final k in contact.methodKinds) Epic1OtherWay.address(k, contact.addressOf(k)!),
  if (contact.methodKinds.isEmpty && (pairing?.paysByMailbox ?? false)) Epic1OtherWay.pairing(pairing!.id),
];

/// Pays the epic1 [link], or a bare epic1 address as a link without an amount: true when it
/// was sent and Done pressed. A contact's [others] (its other ways, for [name]) are offered on
/// the review; the one picked closes the screen and goes to [onOther].
Future<bool> openEpic1LinkSend(
  BuildContext context,
  String link, {
  String name = '',
  List<Epic1OtherWay> others = const [],
  ValueChanged<Epic1OtherWay>? onOther,
}) async {
  final done = await Navigator.of(context).push<Object?>(
    MaterialPageRoute<Object?>(builder: (_) => Epic1LinkSendScreen(link: epic1AsLink(link), name: name, others: onOther == null ? const [] : others)),
  );
  if (done is Epic1OtherWay) {
    onOther?.call(done);
    return false;
  }
  return done == true;
}

enum _Stage { reading, review, waiting, sent, cancelled }

class Epic1LinkSendScreen extends ConsumerStatefulWidget {
  const Epic1LinkSendScreen({super.key, required this.link, this.name = '', this.others = const []});

  final String link;

  /// The contact paid, and its other ways ([epic1OtherWays]): the review's Change offers them.
  final String name;
  final List<Epic1OtherWay> others;

  @override
  ConsumerState<Epic1LinkSendScreen> createState() => _Epic1LinkSendScreenState();
}

class _Epic1LinkSendScreenState extends ConsumerState<Epic1LinkSendScreen> with HoldsArrivals<Epic1LinkSendScreen>, FiatAmountField<Epic1LinkSendScreen>, FeeRetry<Epic1LinkSendScreen> {
  _Stage _stage = _Stage.reading;
  Epic1LinkInfo? _info;
  Epic1Payment? _payment;

  /// The amount of [_payment], as sent: a typed fiat amount moves with the price.
  BigInt? _paid;

  /// The message sent with it.
  String _sent = '';
  Object? _error;

  /// The payment that failed is in Activity: no second one from here.
  bool _stored = false;
  bool _busy = false;
  final _amount = TextEditingController();
  final _message = TextEditingController();
  String? _amountError;
  FeeEstimate? _estimate;
  final _approvals = Approvals();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _read());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _amount.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _read() async {
    final epic1 = ref.read(epic1Provider);
    if (epic1 == null) return;
    try {
      final info = await epic1.readLink(widget.link);
      if (!mounted) return;
      _amount.text = info.amount == null ? '' : formatEpic(info.amount!);
      _message.text = info.message ?? '';
      setState(() {
        _info = info;
        _stage = _Stage.review;
      });
      _amountChanged();
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// The amount in the field, in EPIC or the display currency, or null while it is empty, zero
  /// or not a number. After a unit switch, the exact amount from before it.
  BigInt? get _parsed {
    if (keptAmount != null) return keptAmount;
    try {
      final a = fiatEntry ? fiatTextToAtomic(_amount.text) : parseEpic(_amount.text);
      return a == BigInt.zero ? null : a;
    } catch (_) {
      return null;
    }
  }

  @override
  TextEditingController get amountController => _amount;

  @override
  BigInt? get typedAmount => _parsed;

  @override
  void fiatEntryChanged() => _amountChanged();

  /// A new amount: its error goes, and the fee is estimated again once typing stops.
  void _amountChanged() {
    _debounce?.cancel();
    feeSettled();
    setState(() {
      _amountError = null;
      _estimate = null;
    });
    if (_parsed != null) _debounce = Timer(const Duration(milliseconds: 400), _estimateFee);
  }

  Future<void> _estimateFee() async {
    final session = ref.read(sessionProvider);
    final amount = _parsed;
    if (session == null || amount == null) return;
    final text = _amount.text;
    try {
      final estimate = await session.estimateFee(amount: amount, minimumConfirmations: ref.read(countedConfirmationsProvider));
      // Typed since: that amount has its own ask.
      if (!mounted || _amount.text != text) return;
      // A new price moved the amount under the same text.
      if (_parsed != amount) return await _estimateFee();
      feeSettled();
      setState(() {
        _estimate = estimate;
        _amountError = null;
      });
    } catch (e) {
      // While the payment goes out no fee error shows; [_pay] asks again if it comes back.
      if (!mounted || _amount.text != text || !canRetryFee) return;
      feeFailed(e, _estimateFee);
      setState(() => _amountError = describeError(context.l10n, e));
    }
  }

  @override
  bool get canRetryFee => _stage == _Stage.review && !_busy;

  @override
  void clearFeeError() => _amountError = null;

  /// Every send asks the PIN right before money moves, as the classic Send does, unless the
  /// wallet pays without the PIN ([skipsPaymentPin]). [sending] runs with the sheet still open,
  /// where one was shown.
  Future<bool> _pinGate(BigInt amount, Future<void> Function() sending) async {
    final l = context.l10n;
    final session = ref.read(sessionProvider);
    final config = ref.read(walletConfigProvider);
    if (session == null || config == null) return false;
    // Ask for PIN on payments off: Review was the confirm step.
    if (await skipsPaymentPin(ref)) return mounted;
    if (!mounted) return false;
    final vault = ref.read(vaultProvider);
    final ok = await showPinSheet<bool>(
      context,
      title: l.paymentApproveTitle,
      reason: l.paymentAmountTo(epicText(l, amount), _who),
      action: (pin) async {
        await vault.checkPin(session, config, pin);
        return true;
      },
      sending: sending,
    );
    return ok == true && mounted;
  }

  /// The contact paid, else the link's address, short.
  String get _who {
    final name = widget.name.trim();
    return name.isNotEmpty ? name : shortAddress(_info!.address);
  }

  /// The mark of the waiting and the sent page; its waves wait for the sent moment to leave.
  final _mark = GlobalKey();
  bool _moment = false;

  /// From Send to the end of that payment, the second try included: a second tap asks for no
  /// second PIN.
  bool _sending = false;

  /// Pays the link [amount] with [message], both as approved, whatever the fields say since.
  Future<void> _send(BigInt amount, String message) async {
    final fee = _estimate?.amount == amount ? _estimate!.fee : null;
    if (_sending || _busy || _stored || fee == null) return;
    _sending = true;
    try {
      await _sendApproved(amount, message, _approvals.give('$amount', maxFee: fee));
    } finally {
      _sending = false;
    }
  }

  /// [gated] false on the second try after "No shared mailbox", whose PIN was just given.
  Future<void> _sendApproved(BigInt amount, String message, Approval approval, {bool gated = true}) async {
    Future<WalletError?>? running;
    final passed = !gated || await _pinGate(amount, () => running = _pay(amount, message, approval));
    // A payment that began is seen through, also when something else closed the sheet over it.
    final begun = running;
    if (begun == null && !passed) return;
    final missing = await (begun ?? _pay(amount, message, approval));
    if (!mounted) return;
    // Nothing was sent: add the recipient's mailbox, then pay again.
    if (missing != null) {
      if (gated) await _addMailboxAndPay(missing, amount, message, approval);
      return;
    }
    if (!_moment) return;
    await showPaymentSent(context, amount: amount, name: _who);
    if (mounted) setState(() => _moment = false);
  }

  /// Pays the link, approved a moment ago. Gives back "No shared mailbox", for which nothing was
  /// sent; another error shows on Review.
  Future<WalletError?> _pay(BigInt amount, String message, Approval approval) async {
    if (!mounted || _busy || _stage != _Stage.review) return null;
    final epic1 = ref.read(epic1Provider);
    final session = ref.read(sessionProvider);
    if (epic1 == null || session == null) return null;
    // Kept for after the payment, when the page may be gone and home must still refresh.
    final container = ProviderScope.containerOf(context, listen: false);
    final minimum = ref.read(countedConfirmationsProvider);
    setState(() {
      _busy = true;
      _error = null;
      _amountError = null;
    });
    try {
      // A slow payment must not lock the wallet under the user and lose its result.
      final payment = await ref
          .read(autoLockHoldProvider.notifier)
          .payment(
            () => ref
                .read(epic1PayingProvider.notifier)
                .once(
                  widget.link,
                  () => namingStored(
                    session,
                    amount,
                    () => epic1.payLink(
                      link: widget.link,
                      amount: amount,
                      minimumConfirmations: minimum,
                      message: message,
                      options: SendOptions.approved(null, approval),
                    ),
                  ),
                ),
          );
      // This link is being paid from another page: nothing was done here.
      if (payment == null) return null;
      container.invalidate(homeProvider);
      if (!mounted) return null;
      setState(() {
        _payment = payment;
        _paid = amount;
        _sent = message;
        _stage = _Stage.waiting;
        // Not delivered: the page says so, with no moment before it.
        _moment = payment.delivered;
      });
    } on WalletError catch (e) {
      if (e.kind == WalletErrorKind.noSharedMailbox) return e;
      if (leftWaiting(e)) container.invalidate(homeProvider);
      if (mounted) {
        setState(() {
          _error = e;
          _stored = leftWaiting(e);
          // The next press approves the fee it needs.
          if (e.neededFee case final needed?) _estimate = _estimate?.atFee(needed);
        });
        nodeFailed(e);
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        // Back on Review without a fee: asked again.
        if (_stage == _Stage.review && _estimate == null) unawaited(_estimateFee());
      }
    }
    return null;
  }

  /// "No shared mailbox": the step that adds the recipient's mailbox; the approved [amount] is
  /// paid again once it is in the list. Left, Review stays as it was.
  Future<void> _addMailboxAndPay(WalletError e, BigInt amount, String message, Approval approval) async {
    final shipped = e is NoSharedMailbox && e.shipped.isNotEmpty ? e.shipped : hostSettings.config.mailboxesShipped;
    final host = await showNoSharedMailboxSheet(context, shipped: shipped);
    if (host == null || !mounted) return;
    ref.read(mailboxListProvider.notifier).refresh();
    ref.read(noticeProvider.notifier).show(context.l10n.slAdded(host), level: NoticeLevel.success);
    await _sendApproved(amount, message, approval, gated: false);
  }

  Future<void> _cancel() async {
    final session = ref.read(sessionProvider);
    final payment = _payment;
    if (session == null || payment == null || _busy) return;
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final row = container.read(homeProvider).value?.transactions.where((t) => t.id == payment.txId).firstOrNull;
      // Only its row says whether the relay can be told; one not listed yet is cancelled here alone.
      if (row == null) {
        final outcome = await session.cancelTransaction(txId: payment.txId);
        logInfo('cancel', 'payment not listed yet, cancelled here only: ${outcome.name}');
      } else {
        await cancelTellingRelay(session, row);
      }
      // The linked devices free its coins at once, not at the next tick.
      unawaited(container.read(deviceServiceProvider)?.announceNow());
      container.invalidate(homeProvider);
      if (mounted) setState(() => _stage = _Stage.cancelled);
    } catch (e) {
      container.invalidate(homeProvider);
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    listenFeeRetry();
    // A new price moves a typed fiat amount under the same text: the fee shown was the old one's.
    ref.listen(priceProvider, (_, _) {
      final amount = _parsed;
      if (_stage == _Stage.review && _estimate != null && amount != null && amount != _estimate!.amount) _amountChanged();
    });
    final l = context.l10n;
    // The payment as the wallet lists it: its steps, and Waiting turning into Sent when the
    // recipient's answer moved it on.
    final tx = _payment == null
        ? null
        : ref.watch(homeProvider.select((h) => h.value?.transactions.where((t) => t.id == _payment!.txId).firstOrNull));
    if (_stage == _Stage.waiting && tx != null && tx.status != TxStatus.awaitingRecipient) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _stage == _Stage.waiting) {
          setState(() => _stage = tx.status == TxStatus.cancelled ? _Stage.cancelled : _Stage.sent);
        }
      });
    }
    final open = _stage == _Stage.reading || _stage == _Stage.review;
    // Left while it pays, the page could not say how the payment ended.
    final leaves = open && !_busy;
    final (children, bottom) = switch (_stage) {
      _Stage.reading => (_reading(context), null),
      _Stage.review => (_review(context), _reviewAction(context)),
      _Stage.waiting => (_waiting(context, tx), _waitingAction(context, tx)),
      _Stage.sent => (_end(context, tx, sent: true), _doneAction(context, tx)),
      _Stage.cancelled => (_end(context, tx, sent: false), _doneAction(context, null)),
    };
    final page = Column(
      children: [
        SafeArea(
          bottom: false,
          child: KitFlowHeader(
            title: open ? l.deskE1PhReview : '',
            back: true,
            showLeading: leaves,
            onLeading: () => Navigator.pop(context, false),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: _body(context, [
              ...children,
              if (_error case final e?) ...[const SizedBox(height: 12), ErrorText(_stored ? paymentErrorText(l, e) : describeError(l, e))],
            ], bottom),
          ),
        ),
      ],
    );
    return PopScope(
      // A payment on its way is left with Close or Cancel and unlock, never by Back.
      canPop: leaves,
      child: KitGround(
        child: Scaffold(
          body: switch (_stage) {
            _Stage.waiting when !_undelivered(tx) => SendWaves(wave: SendWave.waiting, mark: _mark, active: !_moment, child: page),
            _Stage.sent => SendWaves(wave: SendWave.answered, mark: _mark, active: !_moment, child: page),
            _ => page,
          },
        ),
      ),
    );
  }

  /// The body of Send's steps: the list at 16, at most 600 wide, the actions under it.
  Widget _body(BuildContext context, List<Widget> children, Widget? bottom) => SafeArea(
    top: false,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 16), children: children),
            ),
            if (bottom != null) Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: bottom),
          ],
        ),
      ),
    ),
  );

  List<Widget> _reading(BuildContext context) => [
    if (_error == null)
      Padding(
        padding: const EdgeInsets.only(top: 56),
        child: Center(
          child: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2, color: context.tokens.accent),
          ),
        ),
      ),
  ];

  /// Who is paid: the epic1 mark, "To" and the link's address, its two ends in gold as Send's
  /// review shows an address. [sealed] adds the chip of a payment that goes sealed.
  Widget _recipient(BuildContext context, String address, {bool sealed = false}) {
    final l = context.l10n;
    final t = context.tokens;
    final short = shortAddress(address);
    final mono = KitType.address.copyWith(color: t.text, fontSize: 12.5);
    final cut = short.indexOf('…');
    final gold = TextStyle(color: t.accentText);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          Epic1Tile(size: 44, fill: t.raised, ink: t.text, radius: 14),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.deskE1PhTo, maxLines: 1, style: KitType.rowTitle.copyWith(color: t.text)),
                const SizedBox(height: 3),
                Tip.value(
                  address,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: cut < 0
                        ? Text(short, style: mono, maxLines: 1)
                        : Text.rich(
                            TextSpan(
                              style: mono,
                              children: [
                                TextSpan(text: short.substring(0, cut), style: gold),
                                const TextSpan(text: ' … '),
                                TextSpan(text: short.substring(cut + 1), style: gold),
                              ],
                            ),
                            maxLines: 1,
                            softWrap: false,
                          ),
                  ),
                ),
              ],
            ),
          ),
          if (sealed) ...[
            const SizedBox(width: 12),
            KitChip(l.trustSealed, bright: true, leading: Icon(EpicGlyphs.sealed, size: 12, color: t.accentText)),
          ],
        ],
      ),
    );
  }

  /// The payment's facts under the recipient: one group, the recipient first.
  Widget _facts(BuildContext context, String address, {bool sealed = false, List<Widget> rows = const []}) => KitGroup(
    margin: EdgeInsets.zero,
    dividerInset: Kit.dividerInsetPlain,
    children: [_recipient(context, address, sealed: sealed), ...rows],
  );

  /// The amount and the message, filled from the link and both editable; then the fee and the
  /// total of the amount in the field.
  List<Widget> _review(BuildContext context) {
    final l = context.l10n;
    final info = _info!;
    final asked = info.amount;
    final amount = _parsed;
    final linkMessage = info.message ?? '';
    final estimate = _estimate;
    final fiat = watchFiatLine(context);
    return [
      const SizedBox(height: 6),
      _facts(
        context,
        info.address,
        sealed: true,
        rows: [
          if (widget.others.isNotEmpty) _wayRow(context),
        ],
      ),
      const SizedBox(height: 18),
      TextField(
        key: epic1ReviewAmountKey,
        controller: _amount,
        keyboardType: watchAmountKeyboard(),
        inputFormatters: watchAmountFormatters(),
        autocorrect: false,
        enableSuggestions: false,
        decoration: InputDecoration(
          labelText: l.deskE1PhAmount,
          suffixText: watchAmountUnit(),
          helperText: feeRetrying ? l.sendChecking : asked == null ? null : (amount == asked ? l.deskE1FromLink : l.deskE1SendLinkAsks(epicText(l, asked))),
          errorText: _amountError,
        ),
        onChanged: (_) {
          keptAmount = null;
          _amountChanged();
        },
      ),
      // "≈ $12.40 [⇅ USD]": the amount in the other unit, and the switch, as on Send's keypad.
      if (fiat != null) fiat else const SizedBox(height: 14),
      TextField(
        key: epic1ReviewMessageKey,
        controller: _message,
        maxLength: epic1MessageMax,
        textInputAction: TextInputAction.done,
        buildCounter: (context, {required currentLength, required isFocused, maxLength}) => Text(
          l.sendMessageCounter(currentLength, epic1MessageMax),
          style: KitType.rowSub.copyWith(color: context.tokens.dim),
        ),
        decoration: InputDecoration(
          labelText: l.deskE1PhMessage,
          helperText: linkMessage.isNotEmpty && _message.text == linkMessage ? l.deskE1FromLink : l.sendNoteHelper,
          helperMaxLines: 2,
        ),
        onChanged: (_) => setState(() {}),
      ),
      if (amount != null && estimate != null) ...[
        const SizedBox(height: 14),
        KitGroup(
          margin: EdgeInsets.zero,
          dividerInset: Kit.dividerInsetPlain,
          children: [
            KitKv(label: l.sendNetworkFee, value: epicExact(l, estimate.fee)),
            KitKv(label: l.sendReviewTotal, labelStrong: true, value: epicExact(l, amount + estimate.fee), valueWeight: FontWeight.w500),
          ],
        ),
      ],
    ];
  }

  /// The way the contact is paid, its epic1 link, and Change: its other ways in a picker. One
  /// picked leaves this screen for it.
  Widget _wayRow(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final first = widget.name.trim().split(RegExp(r'\s+')).first;
    final epic1 = recipientMethodWord(l, RecipientKind.epic1);
    return KitRow(
      key: epic1OtherWayKey,
      leading: KitIconWell(MethodIcons.ofRecipient(RecipientKind.epic1), color: t.accentText),
      title: epic1,
      value: l.sendRouteChange,
      chevron: true,
      semanticsLabel: metaLine([epic1, l.sendRouteChange]),
      onTap: _busy ? null : () => KitPickerSheet.show<Object>(
        context: context,
        title: l.sendRouteAddressesOf(first),
        selected: widget.link,
        choices: [
          KitChoice<Object>(value: widget.link, title: epic1, subtitle: shortAddress(_info!.address), leading: KitIconWell(MethodIcons.ofRecipient(RecipientKind.epic1))),
          for (final (i, w) in widget.others.indexed)
            KitChoice<Object>(
              key: ValueKey('epic1-other-way-$i'),
              value: w,
              title: w.kind == null ? l.sendRoutePaired : recipientMethodWord(l, w.kind!),
              subtitle: w.address == null ? null : shortAddress(w.address!),
              leading: KitIconWell(w.kind == null ? EpicGlyphs.sealed : MethodIcons.ofRecipient(w.kind!)),
            ),
        ],
        onSelected: (v) {
          if (v is Epic1OtherWay && mounted && !_busy) Navigator.pop(this.context, v);
        },
      ),
    );
  }

  Widget _reviewAction(BuildContext context) {
    final l = context.l10n;
    final amount = _parsed;
    // Also while another page pays this link.
    final busy = _busy || ref.watch(epic1PayingProvider.select((links) => links.contains(widget.link)));
    return BusyButton(
      key: epic1SendButtonKey,
      kit: true,
      label: amount == null ? l.deskE1PhSend : l.sendReviewSendButton(epicText(l, amount)),
      busyLabel: l.sendSending,
      busy: busy,
      sends: true,
      // Only with the fee of exactly this amount on the page.
      onPressed: busy || _stored || amount == null || _estimate?.amount != amount ? null : () => _send(amount, _message.text),
    );
  }

  /// The head of a payment made: the mark, the headline and the amount under it, as Send's
  /// tracker has them.
  List<Widget> _head(BuildContext context, {required Widget mark, required String headline, bool sent = true}) {
    final l = context.l10n;
    final t = context.tokens;
    final message = _sent;
    return [
      if (!sent) const SizedBox(height: 22),
      Center(child: mark),
      SizedBox(height: sent ? 14 : 28),
      Semantics(
        header: true,
        liveRegion: true,
        child: Text(
          headline,
          textAlign: TextAlign.center,
          // The waves pass behind it.
          style: KitType.pageTitle.copyWith(
            fontSize: 26,
            letterSpacing: -0.52,
            color: t.text,
            shadows: [Shadow(color: t.bg, blurRadius: 10), Shadow(color: t.bg, blurRadius: 22)],
          ),
        ),
      ),
      if (_paid case final amount?) ...[
        const SizedBox(height: 8),
        Text(
          metaLine([epicText(l, amount), if (message.isNotEmpty) message]),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: KitType.address.copyWith(fontSize: 17).copyWith(color: t.dim),
        ),
      ],
      const SizedBox(height: 32),
    ];
  }

  /// The payment's steps: the wallet's own once it lists the payment, and the same three
  /// before that.
  List<KitStep> _steps(BuildContext context, TxEntry? tx) {
    final l = context.l10n;
    if (tx != null) {
      final progress = paymentProgress(
        l,
        tx,
        tipHeight(ref),
        now: ref.read(clockProvider)(),
        target: confirmationsTargetOf(ref),
      );
      if (progress != null) return progress.steps;
    }
    return [
      KitStep(title: l.phoneProgSent, state: KitStepState.done),
      KitStep(
        title: l.phoneProgWaitingAnswer,
        state: KitStepState.now,
      ),
      KitStep(title: l.txStepConfirmed, state: KitStepState.later),
    ];
  }

  /// Whether nothing shows that the payment arrived: as its row says, or, until it is listed, as
  /// the call did. Only Send again, on its page, sends it.
  bool _undelivered(TxEntry? tx) => tx?.canSendAgain ?? !(_payment?.delivered ?? true);

  List<Widget> _waiting(BuildContext context, TxEntry? tx) {
    final undelivered = _undelivered(tx);
    final l = context.l10n;
    final payment = _payment!;
    final amount = _paid;
    final message = _sent;
    return [
      ..._head(
        context,
        mark: undelivered ? const KitResultMark(ok: false) : SendMark(key: _mark),
        headline: undelivered ? deliveryWord(l, tx?.openDelivery ?? TxDelivery.uncertain) : l.deskE1PhWaiting,
      ),
      if (undelivered) ...[
        Text(
          l.txDetailsNotDeliveredBody,
          key: epic1UndeliveredKey,
          textAlign: TextAlign.center,
          style: KitType.body.copyWith(color: context.tokens.dim),
        ),
        const SizedBox(height: 20),
      ],
      if (!undelivered || tx != null) KitSteps(key: epic1WaitingKey, steps: _steps(context, tx), margin: EdgeInsets.zero),
      const SizedBox(height: 12),
      _facts(
        context,
        payment.address,
        sealed: tx?.sealed ?? false,
        rows: [
          if (amount != null) KitKv(label: l.deskE1PhAmount, value: epicExact(l, amount)),
          if (message.isNotEmpty) KitKv(label: l.deskE1PhNote, valueText: message),
        ],
      ),
    ];
  }

  /// `.btn.ghost` at the frames' 44: dim text, weight 500, no ground.
  ButtonStyle _ghostStyle(BuildContext context) => TextButton.styleFrom(
    foregroundColor: context.tokens.dim,
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    minimumSize: const Size.fromHeight(44),
    textStyle: KitType.button.copyWith(fontWeight: FontWeight.w500),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Kit.rButton)),
  );

  /// A payment on its way is left with Done and waits on its own, or cancelled here.
  Widget _waitingAction(BuildContext context, TxEntry? tx) {
    final l = context.l10n;
    void close() => Navigator.pop(context, true);
    // Send again is on the payment's page.
    final view = tx != null && _undelivered(tx);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (view) ...[
          BusyButton(
            kit: true,
            label: l.phoneSendViewPayment,
            onPressed: _busy
                ? null
                : () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(builder: (_) => TxDetailsScreen(txKey: tx.key)),
                  ),
          ),
          const SizedBox(height: 6),
          TextButton(key: epic1DoneKey, style: _ghostStyle(context), onPressed: _busy ? null : close, child: Text(l.commonClose)),
        ] else
          BusyButton(key: epic1DoneKey, kit: true, label: l.commonClose, onPressed: _busy ? null : close),
        const SizedBox(height: 6),
        TextButton(
          key: epic1CancelUnlockKey,
          style: _ghostStyle(context),
          onPressed: _busy ? null : _cancel,
          child: Text(l.deskE1PhCancelUnlock),
        ),
      ],
    );
  }

  List<Widget> _end(BuildContext context, TxEntry? tx, {required bool sent}) {
    final l = context.l10n;
    final address = _payment?.address ?? _info?.address;
    return [
      ..._head(
        context,
        mark: sent
            ? KeyedSubtree(key: epic1SentKey, child: SendMark(key: _mark, posting: tx?.posting ?? false))
            : const KitResultMark(ok: false),
        sent: sent,
        headline: sent ? l.deskE1PhSent : l.sendTrackCancelled,
      ),
      if (sent && tx != null) ...[
        KitSteps(steps: _steps(context, tx), margin: EdgeInsets.zero),
        const SizedBox(height: 12),
      ],
      if (address != null) _facts(context, address, sealed: sent && (tx?.sealed ?? false)),
    ];
  }

  /// The way to a sent payment's own page, and Close; Done alone where there is no such page.
  Widget _doneAction(BuildContext context, TxEntry? tx) {
    final l = context.l10n;
    void close() => Navigator.pop(context, _stage == _Stage.sent);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tx == null)
          BusyButton(key: epic1DoneKey, kit: true, label: l.deskE1PhDone, onPressed: close)
        else ...[
          BusyButton(
            kit: true,
            label: l.phoneSendViewPayment,
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (_) => TxDetailsScreen(txKey: tx.key)),
            ),
          ),
          const SizedBox(height: 6),
          TextButton(key: epic1DoneKey, style: _ghostStyle(context), onPressed: close, child: Text(l.commonClose)),
        ],
      ],
    );
  }
}
