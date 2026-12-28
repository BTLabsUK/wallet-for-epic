// SPDX-License-Identifier: Apache-2.0
/// The desktop's ways into epic1 in-person payments. Receive, Send and file opening
/// call these; the screens behind them live in this folder. The desktop has no scanner: it
/// shows codes and takes pasted ones.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../checkout_request.dart' show CheckoutSource, invoiceCodeForOtherNetwork, isCheckout, logInvoiceLinkNotOpened, looksLikeInvoiceLink;
import '../../../epic1.dart';
import '../../../models.dart' show Chain;
import '../../../wallet_service.dart' show WalletError, WalletErrorKind;
import '../../../ui/in_person/in_person_logic.dart';
import '../../../ui/in_person/in_person_read_busy.dart';
import '../../../camera/camera_presence.dart';
import '../../../ui/in_person/in_person_scan.dart' show InPersonScanned;
import '../../data/api.dart' show DeskWalletApi;
import '../../data/guarded_epic1.dart' show paymentRowsOf;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import '../scan/desk_scan.dart';
import 'in_person_reader.dart';
import 'in_person_dialogs.dart';
import 'checkout_dialog.dart';
import '../epic1/epic1_files.dart' show jumpToEpic1SwitchIn, showEpic1OffStopIn;
import '../transfer/finalize_screen.dart' show FinalizeArgs;
import '../transfer/import_tx_screen.dart' show ImportArgs;

/// Receive › "Request in person": amount and message, then the code and the check.
Future<void> openDeskRequestInPerson(BuildContext context) => showEDialog<void>(
  context,
  dismissible: false,
  builder: (_) => const DeskInPersonCodeDialog(stage: InPersonStage.request),
);

/// Send › "Pay in person": amount, then the send code and the check.
Future<void> openDeskPayInPerson(BuildContext context) => showEDialog<void>(
  context,
  dismissible: false,
  builder: (_) => const DeskInPersonCodeDialog(stage: InPersonStage.send),
);

/// A whole in-person code's [bytes] read by a classic scan: its review, or the answer's check.
Future<void> openDeskInPersonBytes(BuildContext context, Uint8List bytes) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final api = container.read(deskApiProvider);
  final wallet = api.epic1;
  if (wallet == null) return;
  await _openBytes(context, api, wallet, bytes, true);
}

/// An `epiccash://invoice/1/…` [text] (ADR 0068) from [source]: the checkout review, or why it
/// is not opened. Pair and device links never come here.
Future<void> openDeskInvoiceLink(BuildContext context, String text, {CheckoutSource source = CheckoutSource.link}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final api = container.read(deskApiProvider);
  final wallet = api.epic1;
  if (wallet == null) return;
  if (!container.read(deskEpic1OnProvider)) {
    await showEpic1OffStopIn(context, () => jumpToEpic1SwitchIn(container));
    return;
  }
  // One read at a time: a link that comes while another code is read is not opened.
  if (container.read(inPersonReadingProvider)) return;
  final l = context.l10n;
  Uint8List? bytes;
  WalletErrorKind? why;
  try {
    bytes = wallet.inPersonLinkParse(text.trim());
  } on WalletError catch (e) {
    why = e.kind;
  } on Object {
    bytes = null;
  }
  if (bytes != null && await _openBytes(context, api, wallet, bytes, false, source: source, refused: (kind) => why = kind)) return;
  final otherNetwork =
      why == WalletErrorKind.epic1WrongNetwork || invoiceCodeForOtherNetwork(bytes, Chain.values.asNameMap()[api.network]);
  logInvoiceLinkNotOpened(otherNetwork: otherNetwork, why: why);
  if (!context.mounted) return;
  await showEDialog<void>(
    context,
    builder: (_) => DeskCheckoutNotOpenedDialog(why: otherNetwork ? l.deskE1ErrCodeWrongNetwork : l.deskCoWhyBadLink),
  );
}

/// Pasted or opened [text] that may be an in-person code or answer. Handles it and returns
/// true, or returns false when it is neither.
Future<bool> openDeskInPersonText(BuildContext context, String text) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final api = container.read(deskApiProvider);
  final wallet = api.epic1;
  if (wallet == null) return false;
  // A pasted or opened invoice link is a link: it opens only with a checked domain.
  if (looksLikeInvoiceLink(text)) {
    await openDeskInvoiceLink(context, text);
    return true;
  }
  final read = readInPersonText(wallet, text);
  if (read == null) return false;
  // epic1 is off: a whole in-person code or answer stops with the off line. One part of an
  // animated code may be a classic payment's: the classic scan takes it.
  if (!container.read(deskEpic1OnProvider)) {
    if (read is InPersonPart) return false;
    await showEpic1OffStopIn(context, () => jumpToEpic1SwitchIn(container));
    return true;
  }
  switch (read) {
    case InPersonArmored(:final bytes):
      return _openAnswer(context, wallet, bytes);
    case InPersonBytes(:final bytes, :final fromQr):
      return _openBytes(context, api, wallet, bytes, fromQr);
    case InPersonPart(:final part):
      // One part of an animated code: only a camera reads the rest.
      final presence = await container.read(cameraPresenceProvider.notifier).recheck();
      if (!presence.offersScan || !context.mounted) return false;
      final reader = DeskInPersonReader(wallet, first: part, classic: api.decodeQrSlate);
      final got = await deskScanParts(context, title: context.l10n.scanQrTitle, hint: context.l10n.deskIpScanAim, reader: reader);
      if (got is! DeskScanned<InPersonScanned> || !context.mounted) return got is DeskScanned;
      // A classic payment's animated code: Finalize for an answer, else Import transaction.
      if (got.value case DeskClassicScanned(:final json)) {
        final nav = container.read(deskNavProvider.notifier);
        if (await api.isResponseText(json)) {
          nav.go(DeskRoute.finalize, FinalizeArgs(text: json));
        } else {
          nav.go(DeskRoute.importTx, ImportArgs(text: json));
        }
        return true;
      }
      final bytes = got.value.bytes;
      if (bytes == null) return false;
      WalletErrorKind? why;
      if (await _openBytes(context, api, wallet, bytes, true, refused: (kind) => why = kind) || !context.mounted) return true;
      // A whole code the camera read that is neither ours to pay nor an answer: say why.
      final l = context.l10n;
      await showEDialog<void>(
        context,
        builder: (_) => DeskInPersonRefusedDialog(title: why == WalletErrorKind.epic1WrongNetwork ? l.deskE1ErrCodeWrongNetwork : l.deskE1ErrNotInPerson),
      );
      return true;
  }
}

/// A whole code's [bytes], read from text or the camera: its review, or an answer's check.
/// While the code is read a dialog says so ([DeskInPersonReadBusyDialog]), and no second code
/// is read.
Future<bool> _openBytes(
  BuildContext context,
  DeskWalletApi api,
  Epic1Wallet wallet,
  Uint8List bytes,
  bool fromQr, {
  CheckoutSource source = CheckoutSource.scan,
  void Function(WalletErrorKind kind)? refused,
}) async {
  final link = source == CheckoutSource.link;
  final container = ProviderScope.containerOf(context, listen: false);
  if (container.read(inPersonReadingProvider)) return true;
  final InPersonCodeInfo info;
  try {
    info = await readInPersonBusy(
      container,
      () async => wallet.inPersonRead(bytes, minimumConfirmations: BigInt.from(await api.minimumConfirmations())),
      show: (done) {
        if (!context.mounted) return;
        unawaited(
          showEDialog<void>(
            context,
            dismissible: false,
            builder: (_) => InPersonReadBusy(done: done, child: DeskInPersonReadBusyDialog(checkout: link)),
          ),
        );
      },
    );
  } on Object catch (e) {
    if (!context.mounted) return true;
    if (deskInPersonExpired(e)) {
      await showEDialog<void>(
        context,
        builder: (_) => link ? const DeskCheckoutExpiredDialog() : const DeskInPersonExpiredDialog(),
      );
      return true;
    }
    if (e is WalletError) refused?.call(e.kind);
    return !link && fromQr && await _openAnswer(context, wallet, bytes);
  }
  if (!context.mounted) return true;
  // A link carries only a shop's request; anything else from one is not opened.
  if (link && info.stage != InPersonStage.request) return false;
  if (link || isCheckout(info)) {
    await showEDialog<void>(context, dismissible: false, builder: (_) => DeskCheckoutDialog(code: bytes, info: info, source: source));
    return true;
  }
  final paid = await paymentOfRequest(info, () => paymentRowsOf(wallet));
  if (!context.mounted) return true;
  if (paid != null) {
    container.read(deskNavProvider.notifier).go(DeskRoute.activity, paid.id);
    return true;
  }
  await showEDialog<void>(context, dismissible: false, builder: (_) => DeskInPersonReviewDialog(code: bytes, info: info));
  return true;
}

/// An answer to a code this wallet showed, pasted outside the code's dialog: the check.
Future<bool> _openAnswer(BuildContext context, Epic1Wallet wallet, Uint8List bytes) async {
  final InPersonTaken taken;
  try {
    taken = await wallet.inPersonTake(bytes);
  } on Object {
    return false;
  }
  if (context.mounted) await openDeskInPersonCheck(context, wallet, taken);
  return true;
}

/// The check code question for the answer [taken]; only its Matches finishes the payment.
Future<void> openDeskInPersonCheck(BuildContext context, Epic1Wallet wallet, InPersonTaken taken) => showEDialog<void>(
  context,
  dismissible: false,
  builder: (_) => DeskInPersonCodeDialog(stage: taken.stage, watch: InPersonCodeWatch.answered(wallet: wallet, taken: taken)),
);
