// SPDX-License-Identifier: Apache-2.0
/// Issuer actions other screens call (Requests › Sent, Activity's Invoice block): scan the
/// payer's answer to a request for anyone, withdraw a waiting request, repost a finalized
/// one, cancel one that was never posted.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../desk_l10n.dart';
import '../../data/invoice_state.dart';
import '../../widgets/kit.dart';
import '../../../help/help_content.dart' show HelpAnchor;
import '../scan/desk_scan.dart' show DeskPasted, DeskScanned;
import '../transfer/finalize_screen.dart' show FinalizeArgs;
import '../../../slate_files.dart' show invoiceFileName;
import '../../data/desk_errors.dart' show deskErrorText, notPostedErrorTitle;
import '../../data/history_files.dart';
import '../transfer/file_panels.dart' show FileChip;
import '../transfer/qr_payment.dart' show DeskQrKind, deskScanSlate, showDeskSlateQr;
import '../wallet/cancel_note.dart';
import 'invoice_parts.dart';
import 'issue_tab.dart' show requestStateText;

String _payer(IssuedRequest r) => r.payerName ?? shortAddress(r.payerAddress, compact: true);

/// Who can no longer pay a withdrawn request, as the phone words it (`anyoneWording`): a
/// request for anyone has no payer to name.
String _withdrawPayer(AppLocalizations l, IssuedRequest r) =>
    r.inPerson ? l.reqToAnyoneCode : (r.byFile ? l.reqToAnyone : _payer(r));

/// A yes/no question in the app's dialog; true when [confirm] was chosen.
Future<bool> _ask(BuildContext context, {required String title, required String body, required String confirm, required String keep, String? helpAnchor}) async {
  final ok = await showEDialog<bool>(
    context,
    builder: (ctx) => EDialog(
      title: title,
      description: body,
      icon: EIcons.alert,
      tone: ETone.warn,
      body: helpAnchor == null ? null : DeskCancelNote(anchor: helpAnchor, inDialog: true),
      actions: [
        InvButton(label: keep, width: InvW.md, onPressed: () => Navigator.of(ctx).pop(false)),
        InvButton(label: confirm, kind: EBtnKind.danger, width: InvW.md, onPressed: () => Navigator.of(ctx).pop(true)),
      ],
    ),
  );
  return ok ?? false;
}

/// The payer's answer to a request for anyone, scanned as a QR code: Finalize takes it, as an
/// opened answer file. Offered while the request waits, so a scan that failed or was stopped
/// can be tried again.
Future<void> scanRequestReply(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final got = await deskScanSlate(context, ref, title: l.qrScanReply, hint: l.deskQrAimReply, notSlate: (l) => l.qrScanNotReply);
  if (!context.mounted || got == null) return;
  final text = switch (got) {
    DeskScanned(:final value) => value,
    DeskPasted(:final text) => text,
  };
  ref.read(deskNavProvider.notifier).go(DeskRoute.finalize, FinalizeArgs(text: text));
}

/// Asks, then withdraws a waiting request.
Future<void> showWithdrawRequest(BuildContext context, WidgetRef ref, IssuedRequest request) async {
  final l = context.l10n;
  final yes = await _ask(
    context,
    title: l.deskInvIssuerWithdrawTitle,
    body: l.deskInvIssuerWithdrawBody(_withdrawPayer(l, request)),
    confirm: l.deskInvIssuerWithdraw,
    keep: l.deskInvIssuerKeep,
    helpAnchor: HelpAnchor.requests,
  );
  if (!yes || !context.mounted) return;
  try {
    await ref.read(deskInvoicesProvider.notifier).withdraw(request.slateId);
    if (context.mounted) showEToast(context, l.deskInvIssuerWithdrawn, tone: ETone.neutral);
  } on Object {
    if (!context.mounted) return;
    // The payer may have answered meanwhile: how the invoice stands says why.
    final now = ref.read(deskInvoicesProvider)?.sent.where((r) => r.slateId == request.slateId).firstOrNull;
    final (text, tone) = now == null || now.state == RequestState.waiting ? (l.deskInvFailed, ETone.risk) : requestStateText(l, now);
    showEToast(context, text, tone: tone);
  }
}

/// Posts a [RequestState.notPosted] request's payment again.
Future<void> repostRequestPayment(BuildContext context, WidgetRef ref, IssuedRequest request) async {
  final l = context.l10n;
  try {
    await ref.read(deskInvoicesProvider.notifier).repost(request.slateId);
    if (context.mounted) showEToast(context, l.deskInvIssuerReposted, tone: ETone.ok);
  } on Object catch (e) {
    if (context.mounted) showEToast(context, notPostedErrorTitle(e, l), text: deskErrorText(e, l), tone: ETone.risk);
  }
}

/// Asks, then cancels a paid request that was never posted:
/// the payment will not arrive.
Future<void> showCancelRequestPayment(BuildContext context, WidgetRef ref, IssuedRequest request) async {
  final l = context.l10n;
  final yes = await _ask(
    context,
    title: l.deskInvIssuerCancelTitle,
    body: l.deskInvIssuerCancelBody(_payer(request)),
    confirm: l.deskInvIssuerCancel,
    keep: l.deskInvIssuerKeep,
  );
  if (!yes || !context.mounted) return;
  try {
    await ref.read(deskInvoicesProvider.notifier).cancelRequestPayment(request.slateId);
    if (context.mounted) showEToast(context, l.deskInvPayerCancelled, tone: ETone.neutral);
  } on InvoiceError catch (e) {
    if (!context.mounted) return;
    final text = switch (e.problem) {
      InvoiceProblem.onItsWay => l.deskInvPayerOnItsWay,
      InvoiceProblem.cannotCheck || InvoiceProblem.nodeDown => l.deskInvPayerCannotCheck,
      _ => l.deskInvFailed,
    };
    showEToast(context, text, tone: ETone.risk);
  } on Object {
    if (context.mounted) showEToast(context, l.deskInvFailed, tone: ETone.risk);
  }
}

/// Save as file and Show QR code for a request for anyone that waits to be paid, from its
/// details: the same file the request made, kept by the wallet until it is paid, withdrawn or
/// expired. Nothing shows for a request whose file was not kept (made before it was).
class RequestFileAgain extends ConsumerStatefulWidget {
  const RequestFileAgain({super.key, required this.slateId, this.issuedAt});

  final String slateId;

  /// When the request was made: its file keeps that day.
  final DateTime? issuedAt;

  @override
  ConsumerState<RequestFileAgain> createState() => _RequestFileAgainState();
}

class _RequestFileAgainState extends ConsumerState<RequestFileAgain> {
  late final Future<String?> _json = ref.read(deskApiProvider).requestFileText(widget.slateId).then<String?>((j) => j, onError: (Object _) => null);
  String? _path;

  Future<void> _save(String json) async {
    final path = await ref.read(deskHistoryFilesProvider).save(
      name: invoiceFileName(widget.slateId, at: widget.issuedAt),
      bytes: Uint8List.fromList(utf8.encode(json)),
      title: context.l10n.reqFileTitle,
    );
    if (mounted && path != null) setState(() => _path = path);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FutureBuilder<String?>(
      future: _json,
      builder: (context, snap) {
        final json = snap.data;
        if (json == null) return const SizedBox.shrink();
        return Wrap(
          spacing: Sp.x3,
          runSpacing: Sp.x3,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            InvButton(key: const ValueKey('request-again-save'), label: l.reqSaveFile, icon: EIcons.file, width: InvW.md, onPressed: () => _save(json)),
            InvButton(
              key: const ValueKey('request-again-qr'),
              label: l.qrShow,
              icon: EIcons.qr,
              width: InvW.md,
              onPressed: () => showDeskSlateQr(context, kind: DeskQrKind.request, json: json, onScanReply: () => scanRequestReply(context, ref), shown: true),
            ),
            if (_path != null) FileChip(_path!),
          ],
        );
      },
    );
  }
}
