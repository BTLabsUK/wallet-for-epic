// SPDX-License-Identifier: Apache-2.0
/// Receive with epic1 on: the epic1 address panel, the page's main code, and In person among
/// the other ways. "Ask for an amount" turns the payment link into a request link in place;
/// Clear and leaving go back. The desktop has no share action: Copy link is the way out.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../epic1.dart';
import '../../../l10n.dart' show LocalizedFormatException;
import '../../../models.dart' show WalletError, WalletErrorKind;
import '../../../trust_ids.dart';
import '../../../ui/theme/epic1_mark.dart' show Epic1Glyph;
import '../../data/desk_errors.dart' show deskErrorText;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import '../in_person/in_person_entry.dart' show openDeskRequestInPerson;

/// A request link and what it asks.
typedef _Request = ({Epic1LinkMade link, BigInt? amount, String? message});

/// The epic1 address panel of Receive: the code of the link shown, the address, whether
/// payments can arrive, the link, and Copy link, Ask for an amount and, with [onInvoice], Issue
/// an invoice.
class Epic1ReceivePanel extends StatefulWidget {
  const Epic1ReceivePanel({super.key, required this.made, required this.line, this.onInvoice, this.onMailboxes});

  /// The payment link: the public address as a link.
  final Epic1LinkMade made;

  /// Whether payments can arrive; null while the state is not known yet.
  final MethodLine? line;
  final VoidCallback? onInvoice;

  /// Opens the mailbox list: set while no mailbox can be reached, a link after the line.
  final VoidCallback? onMailboxes;

  @override
  State<Epic1ReceivePanel> createState() => _Epic1ReceivePanelState();
}

class _Epic1ReceivePanelState extends State<Epic1ReceivePanel> {
  _Request? _request;

  Future<void> _ask() async {
    final asked = await showEDialog<_Request>(context, builder: (_) => _AskAmountDialog(current: _request));
    if (asked != null && mounted) setState(() => _request = asked);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final request = _request;
    final link = request?.link ?? widget.made;
    final line = widget.line;
    final head = Row(
      children: [
        Epic1Glyph(size: 20.u, columns: 5, color: c.dim),
        SizedBox(width: Sp.x2p5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(header: true, child: Text(l.receiveEpic1Label, style: ts.h3)),
              SizedBox(height: Sp.x1),
              Text(l.deskRecvEpicboxIntro, style: ts.small),
            ],
          ),
        ),
      ],
    );
    final qr = EQrReveal(
      key: ValueKey('e1-qr-${link.link}'),
      address: link.link,
      qr: link.qr,
      form: QrRevealForm.covered,
      title: request == null ? l.deskRecvQrPayment : l.deskRecvQrRequest,
      method: 'epic1',
      fixed: true,
      epic1: true,
    );
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EAddress(widget.made.address, key: const ValueKey('rx-epic1-address'), large: true, copyLabel: l.deskRecvCopyEpic1),
        SizedBox(height: Sp.x2),
        Text(l.deskRecvCheckSix, style: ts.caption),
        SizedBox(height: Sp.x4),
        if (line == null) const Align(alignment: Alignment.centerLeft, child: ESpinner()) else EStateLine(
            line,
            key: const ValueKey('e1-state'),
            trailing: widget.onMailboxes == null
                ? null
                : EButton.ghost(key: const ValueKey('e1-mailboxes'), label: l.deskMbTitle, size: EBtnSize.inline, onPressed: widget.onMailboxes),
          ),
        SizedBox(height: Sp.x5),
        Text(request == null ? l.deskE1PaymentLink : l.deskE1RequestLink, style: ts.small),
        SizedBox(height: Sp.x1),
        Semantics(
          label: request == null ? l.deskE1PaymentLink : l.deskE1RequestLink,
          value: link.link,
          child: ExcludeSemantics(
            child: Text(shortMiddle(link.link), key: const ValueKey('e1-link-text'), style: ts.mono(size: Fs.sm), maxLines: 1, overflow: TextOverflow.clip),
          ),
        ),
        if (request != null) ...[
          SizedBox(height: Sp.x3),
          Row(
            key: const ValueKey('e1-link-asks'),
            children: [
              Text(request.amount == null ? l.deskE1AnyAmount : l.deskE1LinkAsks(epicTextL(l, request.amount!.toInt())), style: ts.strong),
              SizedBox(width: Sp.x3),
              Expanded(child: Text(request.message ?? '', style: ts.small, maxLines: 1, overflow: TextOverflow.ellipsis)),
              Semantics(
                button: true,
                label: l.deskRecvClearRequestSem,
                excludeSemantics: true,
                child: EButton.ghost(key: const ValueKey('e1-any-amount'), label: l.slClear, size: EBtnSize.inline, onPressed: () => setState(() => _request = null)),
              ),
            ],
          ),
        ],
        SizedBox(height: Sp.x4),
        Wrap(
          spacing: Sp.x2,
          runSpacing: Sp.x2,
          children: [
            ECopyButton(
              key: const ValueKey('e1-copy-link'),
              text: link.link,
              label: l.deskE1CopyLink,
              withLabel: true,
              kind: EBtnKind.primary,
              size: EBtnSize.md,
              semanticsId: TrustIds.e1CopyLink,
            ),
            EButton.ghost(key: const ValueKey('e1-ask-amount'), label: l.phoneRecvAsk, icon: EIcons.coins, size: EBtnSize.md, semanticsId: TrustIds.e1AskAmount, onPressed: _ask),
            if (widget.onInvoice != null) EButton.ghost(label: l.deskInvIssueAction, icon: EIcons.request, size: EBtnSize.md, onPressed: widget.onInvoice),
          ],
        ),
      ],
    );
    // The address is the page's object: the ticked card that leads the main column.
    return EPageObject(
      child: EPanel(
        key: const ValueKey('e1-receive-panel'),
        padding: EdgeInsets.all(Sp.x6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            head,
            SizedBox(height: Sp.x5),
            LayoutBuilder(
              // The code beside the words from a width that leaves them a column of their own.
              builder: (context, box) => box.maxWidth < 560.u
                  ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Align(alignment: Alignment.centerLeft, child: qr), SizedBox(height: Sp.x5), info])
                  : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [qr, SizedBox(width: Sp.x6), Expanded(child: info)]),
            ),
          ],
        ),
      ),
    );
  }
}

/// An amount or a message, or both, for a request link. Make link makes it here, so an amount or
/// a message the core refuses shows under its field. Pops the request made.
class _AskAmountDialog extends ConsumerStatefulWidget {
  const _AskAmountDialog({this.current});

  final _Request? current;

  @override
  ConsumerState<_AskAmountDialog> createState() => _AskAmountDialogState();
}

class _AskAmountDialogState extends ConsumerState<_AskAmountDialog> {
  late final _amount = TextEditingController(text: widget.current?.amount == null ? '' : formatEpic(widget.current!.amount!.toInt()));
  late final _message = TextEditingController(text: widget.current?.message ?? '');
  String? _amountError;
  String? _messageError;
  bool _busy = false;

  bool get _given => _amount.text.trim().isNotEmpty || _message.text.trim().isNotEmpty;

  @override
  void dispose() {
    _amount.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _done() async {
    final l = context.l10n;
    final e1 = ref.read(deskApiProvider).epic1;
    if (e1 == null || _busy || !_given) return;
    BigInt? amount;
    if (_amount.text.trim().isNotEmpty) {
      try {
        final nano = parseEpicIn(l, _amount.text);
        if (nano <= 0) {
          setState(() => _amountError = l.deskSendErrAmountZero);
          return;
        }
        amount = BigInt.from(nano);
      } on LocalizedFormatException catch (e) {
        setState(() => _amountError = e.text(l));
        return;
      }
    }
    final text = _message.text.trim();
    final message = text.isEmpty ? null : text;
    setState(() => _busy = true);
    try {
      final link = await e1.makeLink(amount: amount, message: message);
      if (mounted) Navigator.pop(context, (link: link, amount: amount, message: message));
    } on Object catch (e) {
      if (!mounted) return;
      final onMessage = e is WalletError && e.kind == WalletErrorKind.epic1MessageInvalid;
      setState(() {
        _busy = false;
        if (onMessage) {
          _messageError = deskErrorText(e, l);
        } else {
          _amountError = deskErrorText(e, l);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return EDialog(
      key: const ValueKey('e1-ask-dialog'),
      title: l.phoneRecvAsk,
      icon: EIcons.coins,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EField(
            label: l.deskE1PhAmount,
            error: _amountError,
            child: EInput(
              key: const ValueKey('e1-ask-amount-input'),
              controller: _amount,
              autofocus: true,
              invalid: _amountError != null,
              semanticLabel: l.deskE1PhAmount,
              onChanged: (_) => setState(() => _amountError = null),
              onSubmitted: (_) => _done(),
            ),
          ),
          SizedBox(height: Sp.x4),
          EField(
            label: l.deskE1PhMessage,
            error: _messageError,
            help: l.deskRecvAskHelper,
            child: EInput(
              key: const ValueKey('e1-ask-message-input'),
              controller: _message,
              invalid: _messageError != null,
              semanticLabel: l.deskE1PhMessage,
              inputFormatters: [LengthLimitingTextInputFormatter(epic1MessageMax)],
              onChanged: (_) => setState(() => _messageError = null),
              onSubmitted: (_) => _done(),
            ),
          ),
        ],
      ),
      actions: [
        EButton(label: l.commonCancel, onPressed: () => Navigator.pop(context)),
        EButton.primary(key: const ValueKey('e1-make-link'), label: l.deskE1MakeLink, busy: _busy, onPressed: _given && !_busy ? _done : null),
      ],
    );
  }
}

/// In person, among Receive's other ways with epic1 on.
class Epic1OtherWays extends StatelessWidget {
  const Epic1OtherWays({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ts = context.ts;
    final c = context.dc;
    // One row per way: its glyph, what it is, the button at the end.
    return EPanel(
      key: const ValueKey('e1-other-ways'),
      padding: EdgeInsets.symmetric(horizontal: Sp.x4, vertical: Sp.x3p5),
      child: Row(
        children: [
          Container(
            width: Ctl.sm,
            height: Ctl.sm,
            decoration: BoxDecoration(color: c.s3, borderRadius: BorderRadius.circular(Rad.sm)),
            child: Icon(EIcons.phone, size: Ctl.iconSm, color: c.dim),
          ),
          SizedBox(width: Sp.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.deskE1InPerson, style: ts.strong),
                Text(l.deskE1InPersonSub, style: ts.small),
              ],
            ),
          ),
          SizedBox(width: Sp.x3),
          EButton(
            key: const ValueKey('e1-request-in-person'),
            label: l.deskE1RequestInPerson,
            size: EBtnSize.sm,
            semanticsId: TrustIds.e1RequestInPerson,
            onPressed: () => openDeskRequestInPerson(context),
          ),
        ],
      ),
    );
  }
}
