// SPDX-License-Identifier: Apache-2.0
/// The epic1 parts of Receive: the sheet "Ask for an amount" that makes a request link, the strip
/// that says what the request asks, and the line saying whether payments can arrive.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../amount.dart';
import '../../connection_state.dart' show walletStatusProvider;
import '../../trust_ids.dart';
import '../../epic1.dart';
import '../../errors.dart';
import '../../l10n.dart';
import '../../epicmail_mark.dart';
import '../../mailboxes.dart' show mailboxListProvider, noMailboxReachable;
import '../mailboxes_sheet.dart' show showMailboxesSheet;
import '../../relay_software.dart' show ownRelayIsEpicmail;
import '../../providers.dart';
import '../../models.dart' show WalletError, WalletErrorKind;
import '../fiat_amount_field.dart';
import '../kit/kit_button.dart';
import '../kit/kit_chip.dart';
import '../kit/kit_sheet.dart';
import '../kit/kit_tokens.dart';
import '../status.dart' show EpicboxState;
import '../theme/tokens.dart';

/// Keys for tests and the screenshot tour.
const Key epic1CopyLinkKey = ValueKey('epic1-copy-link');
const Key epic1ShareLinkKey = ValueKey('epic1-share-link');
const Key epic1AskAmountKey = ValueKey('epic1-ask-amount');
const Key epic1AmountFieldKey = ValueKey('epic1-amount-field');
const Key epic1MessageFieldKey = ValueKey('epic1-message-field');
const Key epic1MakeLinkKey = ValueKey('epic1-make-link');
const Key epic1RequestStripKey = ValueKey('epic1-request-strip');
const Key epic1ClearRequestKey = ValueKey('epic1-clear-request');
const Key epic1ListeningKey = ValueKey('epic1-listening');
const Key epic1MailboxesLinkKey = ValueKey('epic1-mailboxes');
const Key epic1RequestInPersonKey = ValueKey('epic1-request-in-person');

/// A request link and what it asks.
typedef Epic1Request = ({Epic1LinkMade link, BigInt? amount, String? message});

/// Opens "Ask for an amount", filled with [current]'s amount and message; the request link made,
/// or null when the sheet was closed.
Future<Epic1Request?> askEpic1Amount(BuildContext context, {Epic1Request? current}) =>
    showKitSheet<Epic1Request>(context: context, builder: (_) => _AskAmountSheet(current: current));

/// What the request link asks, under the QR code: "Asks {amount}" or "Any amount", the message in
/// one line, and Clear, which goes back to the payment link.
class Epic1RequestStrip extends StatelessWidget {
  const Epic1RequestStrip({super.key, required this.request, required this.onClear});

  final Epic1Request request;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final amount = request.amount;
    final message = request.message;
    return Row(
      key: epic1RequestStripKey,
      children: [
        KitChip(amount == null ? l.deskE1PhAnyAmount : l.deskE1PhLinkAsks(epicFor(l, amount))),
        const SizedBox(width: 10),
        Expanded(
          child: message == null
              ? const SizedBox.shrink()
              : Text(message, maxLines: 1, overflow: TextOverflow.ellipsis, style: KitType.rowSub.copyWith(color: t.dim)),
        ),
        Semantics(
          button: true,
          label: l.deskRecvClearRequestSem,
          excludeSemantics: true,
          child: KitButton(key: epic1ClearRequestKey, label: l.slClear, kind: KitButtonKind.ghost, expand: false, onPressed: onClear),
        ),
      ],
    );
  }
}

/// Whether payments to the epic1 address can arrive: "Listening for payments" with a green dot
/// while the listener runs; connecting, offline or blocked otherwise. While every mailbox
/// fails, "No mailbox can be reached." in red and a link to the list.
class Epic1ListeningLine extends ConsumerWidget {
  const Epic1ListeningLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    // As the header shows it: offline only once it lasts; a stopped listener (null) at once.
    final epicbox = ref.watch(walletStatusProvider.select((s) => s.epicbox));
    // The relay says it runs Epicmail: "Connected · Epicmail" with its logo, while it is connected.
    final noMailbox = noMailboxReachable(ref.watch(mailboxListProvider), told: ref.read(mailboxListProvider.notifier).told);
    final epicmail = !noMailbox && epicbox == EpicboxState.online && ownRelayIsEpicmail(ref);
    final (String word, Color color) = noMailbox
        ? (l.deskRecvNoMailbox, t.risk)
        : switch (epicbox) {
            EpicboxState.online => (l.phoneRecvListening, t.ok),
            EpicboxState.blocked => (l.statusEpicboxBlocked, t.risk),
            null || EpicboxState.offline => (l.statusEpicboxOffline, t.risk),
            EpicboxState.connecting => (l.statusEpicboxConnecting, t.dim),
          };
    return Semantics(
      container: true,
      liveRegion: true,
      child: Row(
        key: epic1ListeningKey,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                boxShadow: [BoxShadow(color: color.withValues(alpha: .16), spreadRadius: 3)],
              ),
            ),
          ),
          const SizedBox(width: 9),
          Flexible(
            child: epicmail
                ? EpicmailName.connected(l, style: KitType.rowSub.copyWith(color: t.dim), size: 14)
                : Text(word, style: KitType.rowSub.copyWith(color: !noMailbox && epicbox == EpicboxState.online ? t.dim : color)),
          ),
          if (noMailbox)
            TextButton(
              key: epic1MailboxesLinkKey,
              onPressed: () => showMailboxesSheet(context),
              style: TextButton.styleFrom(foregroundColor: t.accent, minimumSize: const Size(44, 44), textStyle: KitType.rowSub),
              child: Text(l.deskMbTitle),
            ),
        ],
      ),
    );
  }
}

/// An amount or a message, or both, for a request link. Make link makes it here, so an amount or
/// a message the core refuses shows under its field.
class _AskAmountSheet extends ConsumerStatefulWidget {
  const _AskAmountSheet({this.current});

  final Epic1Request? current;

  @override
  ConsumerState<_AskAmountSheet> createState() => _AskAmountSheetState();
}

class _AskAmountSheetState extends ConsumerState<_AskAmountSheet> with FiatAmountField<_AskAmountSheet> {
  late final _amount = TextEditingController(text: widget.current?.amount == null ? '' : formatEpic(widget.current!.amount!));
  late final _message = TextEditingController(text: widget.current?.message ?? '');
  String? _amountError;
  String? _messageError;
  bool _busy = false;

  bool get _given => _amount.text.trim().isNotEmpty || _message.text.trim().isNotEmpty;

  /// The field's amount in atomic EPIC (the exact one kept over a unit switch); throws a
  /// [FormatException] for one that cannot be read.
  BigInt _read() => keptAmount ?? (fiatEntry ? fiatTextToAtomic(_amount.text) : parseEpic(_amount.text));

  @override
  TextEditingController get amountController => _amount;

  @override
  BigInt? get typedAmount {
    if (_amount.text.trim().isEmpty) return null;
    try {
      final amount = _read();
      return amount == BigInt.zero ? null : amount;
    } on FormatException {
      return null;
    }
  }

  @override
  void fiatEntryChanged() => setState(() => _amountError = null);

  @override
  void dispose() {
    _amount.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _done() async {
    final l = context.l10n;
    final epic1 = ref.read(epic1Provider);
    if (epic1 == null || _busy || !_given) return;
    BigInt? amount;
    if (_amount.text.trim().isNotEmpty) {
      try {
        amount = _read();
        if (amount == BigInt.zero) throw AmountFormatException(AmountProblem.malformed, (l) => l.amountEnterExample, _amount.text);
      } catch (e) {
        setState(() => _amountError = describeError(l, e));
        return;
      }
    }
    final text = _message.text.trim();
    final message = text.isEmpty ? null : text;
    setState(() => _busy = true);
    try {
      final link = await epic1.makeLink(amount: amount, message: message);
      if (mounted) Navigator.pop(context, (link: link, amount: amount, message: message));
    } catch (e) {
      if (!mounted) return;
      final onMessage = e is WalletError && e.kind == WalletErrorKind.epic1MessageInvalid;
      setState(() {
        _busy = false;
        if (onMessage) {
          _messageError = describeError(l, e);
        } else {
          _amountError = describeError(l, e);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: KitSheet(
        title: l.phoneRecvAsk,
        primary: KitButton(key: epic1MakeLinkKey, label: l.deskE1PhMakeLink, busy: _busy, onPressed: _given && !_busy ? _done : null),
        secondary: KitButton(label: l.commonCancel, kind: KitButtonKind.ghost, onPressed: () => Navigator.pop(context), semanticsId: TrustIds.receiveAskCancel),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: epic1AmountFieldKey,
                controller: _amount,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                decoration: InputDecoration(labelText: l.deskE1PhAmount, suffixText: watchAmountUnit(), errorText: _amountError),
                onChanged: (_) => setState(() {
                  keptAmount = null;
                  _amountError = null;
                }),
              ),
              // "≈ $12.40 [⇅ USD]": the amount in the other unit, and the switch, as on Send's keypad.
              ?watchFiatLine(context),
              const SizedBox(height: 12),
              TextField(
                key: epic1MessageFieldKey,
                controller: _message,
                maxLength: epic1MessageMax,
                decoration: InputDecoration(labelText: l.deskE1PhMessage, errorText: _messageError),
                onChanged: (_) => setState(() => _messageError = null),
                onSubmitted: (_) => _done(),
              ),
              const SizedBox(height: 4),
              Text(l.deskRecvAskHelper, style: KitType.rowSub.copyWith(color: t.dim)),
            ],
          ),
        ),
      ),
    );
  }
}
