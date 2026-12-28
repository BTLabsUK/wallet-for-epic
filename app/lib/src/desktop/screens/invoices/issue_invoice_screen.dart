// SPDX-License-Identifier: Apache-2.0
/// Request a payment: a paired contact whose wallet pays requests, or a
/// payment file for anyone; how much and why. Nothing leaves the wallet, so no password.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n.dart' show LocalizedFormatException, invoiceNotDelivered;
import '../../../models.dart' show PairingFailure, PairingRecord, PairingState, WalletError, WalletErrorKind, pairingFailureOf;
import '../../../network_gate.dart' show NetBlocked;
import '../../../pairing_text.dart' show pairingFailureBody, pairingFailureText;
import '../../../slate_files.dart' show invoiceFileName;
import '../../../trust_ids.dart';
import '../../data/history_files.dart';
import '../../data/invoice_state.dart';
import '../../data/desk_errors.dart' show deskErrorText;
import '../../data/pairing_state.dart';
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import '../pairing/pair_screens.dart' show showDeskCheckWords;
import '../transfer/epicbox_notice.dart' show EpicboxDownNotice;
import '../transfer/file_panels.dart' show FileChip, ResultGlyph;
import '../transfer/qr_payment.dart';
import 'invoice_parts.dart';
import 'issuer_actions.dart' show scanRequestReply;

/// The To select's value for an invoice anyone can pay, handed over as a file or a QR code.
const String _fileItem = '\u0001file'; // l10n-ok

/// The keys of the invoice for anyone, for tests and the tour: the form's Create button, the
/// created view, its Save as file, Show QR code and Done buttons.
const Key deskRequestCreateKey = ValueKey('desk-request-create');
const Key deskRequestFileDoneKey = ValueKey('desk-request-file-done');
const Key deskRequestSaveFileKey = ValueKey('desk-request-save-file');
const Key deskRequestQrKey = ValueKey('desk-request-qr');
const Key deskRequestDoneKey = ValueKey('desk-request-done');

/// The paired contacts a request can go to: verified, and their card says they pay requests.
List<PairingRecord> deskRequestPayers(Iterable<PairingRecord> all) => [
  for (final r in all)
    if (r.state == PairingState.verified && r.caps.paysInvoices) r,
];

/// What Send invoice says when the wallet did not send it: what failed, and what to do where
/// the first line does not say. [name] is the contact's, for the pairing failures that name it.
({String title, String? body}) issueInvoiceFailure(AppLocalizations l, Object error, {String name = ''}) {
  if (error is InvoiceError) {
    switch (error.problem) {
      case InvoiceProblem.notDelivered || InvoiceProblem.relayDown:
        return (title: l.deskInvIssuerNotDelivered, body: null);
      case InvoiceProblem.nodeDown:
        return (title: l.deskInvIssuerNodeDown, body: null);
      default:
    }
    final source = error.source;
    return source == null ? (title: l.deskInvIssuerFailed, body: null) : issueInvoiceFailure(l, source, name: name);
  }
  // The contact's card or the pairing's state refused it: the pairing words name why.
  if (pairingFailureOf(error) case final failure?) {
    return (title: pairingFailureText(l, failure, name: name), body: pairingFailureBody(l, failure, name: name));
  }
  // An argument the wallet refused carries English detail only; the generic line reads better.
  if (error is WalletError && (error.kind == WalletErrorKind.invalidArgument || error.kind == WalletErrorKind.other)) {
    return (title: l.deskInvIssuerFailed, body: null);
  }
  // The network mode, a busy wallet, the network off: the app's usual words for each.
  if (error is WalletError || error is NetBlocked) return (title: deskErrorText(error, l), body: null);
  return (title: l.deskInvIssuerFailed, body: null);
}

/// The contact's words were not checked: the core sends requests only to verified contacts.
bool _notVerified(Object error) =>
    pairingFailureOf(error is InvoiceError ? error.source ?? error : error) == PairingFailure.notVerified;

/// A request opened with its fields filled in (Home's field): [to] is a pairing id or a
/// [Contact], none for a request to pick the payer later; [anyone] opens it on the invoice for
/// anyone instead.
class RequestArgs {
  const RequestArgs({this.to, this.anyone = false, this.amount, this.message});

  final Object? to;
  final bool anyone;
  final String? amount;
  final String? message;
}

class IssueInvoiceScreen extends ConsumerStatefulWidget {
  const IssueInvoiceScreen({super.key, this.arg});

  /// A pairing id or a [Contact] (its pairing) to ask.
  final Object? arg;

  @override
  ConsumerState<IssueInvoiceScreen> createState() => _IssueInvoiceScreenState();
}

class _IssueInvoiceScreenState extends ConsumerState<IssueInvoiceScreen> {
  final _amount = TextEditingController();
  final _message = TextEditingController();
  String? _to;

  /// The invoice for anyone is chosen; null until the user picks, when it is the choice only
  /// while no paired contact pays requests.
  bool? _toFile;

  /// The invoice made for anyone with its amount and message, and where its file was saved
  /// (null until the save dialog saved it).
  RequestFileMade? _made;
  int _madeAmount = 0;
  String? _madeMessage;
  String? _path;
  bool _submitted = false;
  bool _busy = false;
  ({String title, String? body})? _failure;

  /// The pairing whose words are to be checked before it can be asked: the failure offers it.
  String? _check;

  @override
  void initState() {
    super.initState();
    _apply(widget.arg);
  }

  @override
  void didUpdateWidget(IssueInvoiceScreen old) {
    super.didUpdateWidget(old);
    if (widget.arg != old.arg) _apply(widget.arg);
  }

  void _apply(Object? a) {
    if (a is RequestArgs) {
      _apply(a.to);
      if (a.anyone) _toFile = true;
      if (a.amount != null) _amount.text = a.amount!;
      if (a.message != null) _message.text = a.message!;
      return;
    }
    if (a is String) {
      _to = a;
    } else if (a is Contact) {
      _to = ref.read(deskContactPairingProvider(a.id))?.id;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _message.dispose();
    super.dispose();
  }

  String? _amountError() {
    final l = context.l10n;
    if (_amount.text.trim().isEmpty) return l.deskInvIssuerAmountMissing;
    final int p;
    try {
      p = parseEpicIn(l, _amount.text);
    } on AmountFormatException catch (e) {
      // Epic's supply cap is the parser's: no request asks for more.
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

  String? get _msg => _message.text.trim().isEmpty ? null : _message.text.trim();

  Future<void> _request() async {
    setState(() {
      _submitted = true;
      _failure = null;
    });
    // Only a payer listed now: a pairing gone meanwhile asks for a contact again.
    final payers = deskRequestPayers(ref.read(deskPairingsProvider).value ?? const <PairingRecord>[]);
    final to = payers.where((r) => r.id == _to).firstOrNull?.id;
    if (to == null || _amountError() != null || _messageBytes > requestMessageMaxBytes) return;
    setState(() => _busy = true);
    final l = context.l10n;
    final name = ref.read(deskPairingNameProvider(to));
    try {
      final sent = await ref
          .read(deskInvoicesProvider.notifier)
          .request(PaymentRequestDraft(pairingId: to, payerName: name, amount: parseEpicIn(l, _amount.text), message: _msg));
      if (!mounted) return;
      final (text, tone) = sent.notDelivered ? (invoiceNotDelivered(l, sent.delivery!, name), ETone.neutral) : (l.reqSent(name), ETone.ok);
      showEToast(context, text, tone: tone);
      ref.read(deskNavProvider.notifier).go(DeskRoute.invoices, InvoicesTab.issue);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = issueInvoiceFailure(l, e, name: name);
          _check = _notVerified(e) ? to : null;
        });
      }
    }
  }

  /// Makes the invoice for anyone (DESIGN §3.2); the created view hands it over as a file or a
  /// QR code. Nothing is spent, so no password; the request waits in Requests sent.
  Future<void> _create() async {
    setState(() {
      _submitted = true;
      _failure = null;
    });
    if (_amountError() != null || _messageBytes > requestMessageMaxBytes) return;
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final amount = parseEpicIn(l, _amount.text);
      final message = _msg;
      final made = await ref.read(deskInvoicesProvider.notifier).requestFile(amount, message);
      if (!mounted) return;
      setState(() {
        _made = made;
        _madeAmount = amount;
        _madeMessage = message;
      });
    } on Object catch (e) {
      if (mounted) setState(() => _failure = (title: deskErrorText(e, l), body: null));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The system save dialog for the made request; closing it changes nothing.
  Future<void> _saveMade(RequestFileMade made) async {
    final path = await ref.read(deskHistoryFilesProvider).save(
      name: invoiceFileName(made.slateId),
      bytes: Uint8List.fromList(utf8.encode(made.json)),
      title: context.l10n.reqFileTitle,
    );
    if (mounted && path != null) setState(() => _path = path);
  }

  /// Another request: the form again, empty.
  void _another() => setState(() {
    _made = null;
    _path = null;
    _submitted = false;
    _amount.clear();
    _message.clear();
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final st = ref.watch(deskProvider);
    final book = ref.watch(deskInvoicesProvider);
    final relayDown = st.status?.epicboxHealth == ServiceHealth.down;
    final payers = deskRequestPayers(ref.watch(deskPairingsProvider).value ?? const <PairingRecord>[]);
    final amountErr = _submitted ? _amountError() : null;
    final bytes = _messageBytes;
    final hours = (book?.expiry ?? defaultInvoiceExpiry).inHours;
    final to = payers.where((r) => r.id == _to).firstOrNull;
    // Request files off (the core or the Invoices switch): contacts only.
    final byFile = deskRequestFilesOn(ref);
    // The file is the choice the user made, or the only one while no contact pays requests.
    final toFile = byFile && (_toFile ?? (payers.isEmpty && to == null));
    final made = _made;
    final expiry = Row(
      children: [
        Icon(EIcons.clock, size: Ctl.iconSm, color: c.dim),
        SizedBox(width: Sp.x2),
        Expanded(child: Text(l.deskInvIssuerExpiry(hours), style: ts.bodyDim)),
      ],
    );
    if (made != null) {
      final line = Divider(height: 1, thickness: 1, color: c.line);
      // The page's panel at the form's width: what was made, the two ways to hand it over as
      // equal rows, then where to go next.
      return EPage(
        title: l.reqNewTitle,
        width: EPageWidth.mid,
        onBack: () => ref.read(deskNavProvider.notifier).back(),
        child: EPanel(
          key: deskRequestFileDoneKey,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.all(Sp.panel),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const ResultGlyph(),
                        SizedBox(width: Sp.x4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.reqCreatedTitle, style: ts.h2),
                              SizedBox(height: Sp.x1),
                              Text(l.reqCreatedLead, style: ts.bodyDim),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: Sp.x5),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: Sp.x3,
                      children: [
                        EMoney(_madeAmount, size: Fs.h1, weight: FontWeight.w600),
                        Text(l.deskInvUnpaid, style: ts.small),
                      ],
                    ),
                    if (_madeMessage case final message?) ...[
                      SizedBox(height: Sp.x1),
                      Text(message, style: ts.body),
                    ],
                  ],
                ),
              ),
              line,
              ESetRow(
                leading: EIcons.file,
                title: l.reqHandFile,
                text: l.reqHandFileText,
                wrap: true,
                control: InvButton(key: deskRequestSaveFileKey, label: l.reqSaveFile, icon: EIcons.file, width: InvW.md, onPressed: () => _saveMade(made)),
                below: _path == null ? null : FileChip(_path!),
              ),
              line,
              ESetRow(
                leading: EIcons.qr,
                title: l.reqHandQr,
                text: l.reqHandQrText,
                wrap: true,
                control: InvButton(
                  key: deskRequestQrKey,
                  label: l.qrShow,
                  icon: EIcons.qr,
                  width: InvW.md,
                  onPressed: () => showDeskSlateQr(context, kind: DeskQrKind.request, json: made.json, onScanReply: () => scanRequestReply(context, ref), shown: true),
                ),
              ),
              line,
              Padding(
                padding: EdgeInsets.all(Sp.panel),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    expiry,
                    SizedBox(height: Sp.x5),
                    Wrap(
                      spacing: Sp.x3,
                      runSpacing: Sp.x2,
                      children: [
                        InvButton(
                          key: deskRequestDoneKey,
                          label: l.commonDone,
                          icon: EIcons.check,
                          kind: EBtnKind.primary,
                          size: EBtnSize.md,
                          width: InvW.md,
                          onPressed: () => ref.read(deskNavProvider.notifier).go(DeskRoute.invoices, made.slateId),
                        ),
                        InvButton(label: l.deskInvIssuerAnother, icon: EIcons.request, size: EBtnSize.md, width: InvW.md, onPressed: _another),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(byFile ? l.reqNewLead : l.reqNewLeadContacts, style: ts.bodyDim),
        SizedBox(height: Sp.x5),
        if (relayDown && !toFile) ...[
          const EpicboxDownNotice(),
          SizedBox(height: Sp.x5),
        ],
        EField(
          label: l.reqNewTo,
          // No file to save on a core without request files: the hint names contacts only.
          help: payers.isEmpty ? (byFile ? l.reqNoPayers : l.reqNoPayersContacts) : (byFile ? l.reqNewToHint : l.reqNewToHintContacts),
          error: _submitted && !toFile && to == null && payers.isNotEmpty ? l.reqPickContact : null,
          child: SizedBox(
            width: InvW.lg * 1.4,
            child: ESelect<String>(
              semanticLabel: l.reqNewTo,
              value: toFile ? _fileItem : to?.id ?? '',
              items: [
                if (payers.isNotEmpty || !byFile) ESelectItem('', l.reqPickContact),
                for (final r in payers) ESelectItem(r.id, deskPairingName(r, st.contacts), subtitle: l.trustVerified),
                if (byFile) ESelectItem(_fileItem, l.reqToFile),
              ],
              onChanged: (id) => setState(() {
                _toFile = id == _fileItem;
                if (id != _fileItem) _to = id.isEmpty ? null : id;
                _failure = null;
              }),
            ),
          ),
        ),
        SizedBox(height: Sp.x5),
        EField(
          label: l.deskInvIssuerAmount,
          help: l.deskInvIssuerAmountHelp,
          error: amountErr,
          child: SizedBox(
            width: InvW.lg,
            child: EInput(
              semanticsId: TrustIds.invIssueAmount,
              controller: _amount,
              mono: true,
              invalid: amountErr != null,
              hint: '0.00',
              trailing: Padding(padding: EdgeInsets.only(right: Sp.x3), child: Text(epicUnit, style: ts.small.copyWith(color: c.dim))),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              semanticLabel: l.deskInvIssuerAmount,
              onChanged: (_) => setState(() => _failure = null),
            ),
          ),
        ),
        SizedBox(height: Sp.x5),
        EField(
          label: l.deskInvIssuerMessage,
          optional: true,
          help: l.deskSendMessageCount(bytes, requestMessageMaxBytes),
          error: bytes > requestMessageMaxBytes ? l.deskInvIssuerMessageLong : null,
          child: EInput(controller: _message, maxLines: 3, semanticLabel: l.deskInvIssuerMessage, onChanged: (_) => setState(() {})),
        ),
        SizedBox(height: Sp.x4),
        expiry,
        if (_failure != null) ...[
          SizedBox(height: Sp.x4),
          ENotice(
            tone: ETone.risk,
            icon: EIcons.error,
            title: _failure!.title,
            text: _failure!.body,
            actions: [
              if (_check case final id?)
                EButton(semanticsId: TrustIds.pairContactCheck, label: l.noticeCheckWords, size: EBtnSize.sm, onPressed: () => showDeskCheckWords(context, ref, id, recheck: true)),
            ],
          ),
        ],
        SizedBox(height: Sp.x6),
        Wrap(
          spacing: Sp.x3,
          runSpacing: Sp.x2,
          children: [
            if (toFile)
              InvButton(
                key: deskRequestCreateKey,
                label: l.reqCreate,
                icon: EIcons.request,
                kind: EBtnKind.primary,
                size: EBtnSize.md,
                width: InvW.md,
                busy: _busy,
                onPressed: _busy ? null : _create,
              )
            else
              InvButton(
                semanticsId: TrustIds.invIssueSend,
                label: l.reqNewSend,
                icon: EIcons.request,
                kind: EBtnKind.primary,
                size: EBtnSize.md,
                width: InvW.md,
                busy: _busy,
                onPressed: _busy || relayDown || payers.isEmpty ? null : _request,
              ),
          ],
        ),
      ],
    );

    return EPage(
      title: l.reqNewTitle,
      width: EPageWidth.mid,
      onBack: () => ref.read(deskNavProvider.notifier).back(),
      child: EPanel(child: form),
    );
  }
}
