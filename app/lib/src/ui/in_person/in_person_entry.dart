// SPDX-License-Identifier: Apache-2.0
/// The phone's ways into epic1 in-person payments. Receive, Send and the
/// scanner call these; the screens behind them live in this folder.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../checkout_request.dart' show CheckoutSource, invoiceCodeForOtherNetwork, logInvoiceLinkNotOpened;
import '../../epic1.dart';
import '../../l10n.dart';
import '../../models.dart';
import '../../providers.dart';
import '../../settings.dart' show autoLockHoldProvider;
import '../app_dialog.dart';
import '../epic1/epic1_common.dart' show showEpic1OffSheet;
import '../kit/kit_icons.dart';
import '../tx_details_screen.dart' show TxDetailsScreen;
import '../work_status.dart';
import 'in_person_logic.dart';
import 'in_person_read_busy.dart';
import 'in_person_scan.dart';
import 'in_person_screens.dart';

/// Receive › "Request in person": amount and message, then the code and the check.
Future<void> openRequestInPerson(BuildContext context) => Navigator.of(context).push<void>(
  MaterialPageRoute<void>(builder: (_) => const InPersonFormScreen(stage: InPersonStage.request)),
);

/// Send › "Pay in person": amount, then the send code and the check.
Future<void> openPayInPerson(BuildContext context) => Navigator.of(context).push<void>(
  MaterialPageRoute<void>(builder: (_) => const InPersonFormScreen(stage: InPersonStage.send)),
);

/// Scanned, pasted or opened [text] that may be an in-person code or answer. Handles it and
/// returns true, or returns false when it is neither.
Future<bool> openInPersonText(BuildContext context, String text) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final wallet = container.read(epic1Provider);
  if (wallet == null) return false;
  switch (readInPersonText(wallet, text)) {
    case null:
      return false;
    case InPersonArmored(:final bytes):
      return _openAnswer(context, container, wallet, bytes);
    case InPersonBytes(:final bytes, :final fromQr):
      return _openCode(context, container, wallet, bytes, fromQr: fromQr);
    case InPersonPart(:final part):
      // More parts to come: the scanner goes on until it has them all.
      final got = await Navigator.of(context).push<InPersonScanned>(
        MaterialPageRoute<InPersonScanned>(builder: (_) => InPersonScanScreen(first: part)),
      );
      if (got == null || !context.mounted) return true;
      // A classic payment's animated code: the caller's classic-code route says so.
      if (got.classic) return false;
      final bytes = got.bytes;
      if (bytes != null) await _openWhole(context, container, wallet, bytes);
      final other = got.text;
      if (other != null && context.mounted) await openInPersonText(context, other);
      return true;
  }
}

/// An `epiccash://invoice/1/…` link: a shop's checkout request. It opens only with a checked
/// domain ([CheckoutSource.link]); a link the wallet cannot read says so.
Future<void> openInvoiceLink(BuildContext context, String text, {CheckoutSource source = CheckoutSource.link}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final wallet = container.read(epic1Provider);
  if (wallet == null) return;
  // One read at a time: a link that comes while another code is read is not opened.
  if (container.read(inPersonReadingProvider)) return;
  Uint8List? bytes;
  try {
    bytes = wallet.inPersonLinkParse(text.trim());
  } on Object {
    bytes = null;
  }
  WalletErrorKind? why;
  if (bytes != null &&
      await _openCode(context, container, wallet, bytes, fromQr: false, source: source, refused: (kind) => why = kind)) {
    return;
  }
  final otherNetwork =
      why == WalletErrorKind.epic1WrongNetwork || invoiceCodeForOtherNetwork(bytes, container.read(walletConfigProvider)?.chain);
  logInvoiceLinkNotOpened(otherNetwork: otherNetwork, why: why);
  if (!context.mounted) return;
  final l = context.l10n;
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => InPersonEndScreen(
        title: l.deskCoTitle,
        headline: l.deskCoNotOpened,
        below: Text(
          otherNetwork ? l.deskE1ErrCodeWrongNetwork : l.deskCoWhyBadLink,
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}

/// A whole in-person code or answer another scanner read as an animated code (Home's scan
/// reads one as the payment QR it looks like): its review, or an answer's check; with epic1
/// off, the stop that says epic1 is off.
Future<void> openScannedInPerson(BuildContext context, Uint8List bytes) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final wallet = container.read(epic1Provider);
  if (wallet == null) return;
  if (!container.read(epic1OnProvider)) {
    await showEpic1OffSheet(context);
    return;
  }
  await _openWhole(context, container, wallet, bytes);
}

/// A whole animated code, read by a scanner: its review or its answer's check, or a refusal
/// that says why. A code for another network says so; an altered one, or an answer for
/// another device, is no code this wallet can use.
Future<void> _openWhole(BuildContext context, ProviderContainer container, Epic1Wallet wallet, Uint8List bytes) async {
  WalletErrorKind? why;
  if (await _openCode(context, container, wallet, bytes, fromQr: true, refused: (kind) => why = kind)) return;
  if (!context.mounted) return;
  final l = context.l10n;
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => InPersonEndScreen(
        title: l.deskIpScanTitle,
        headline: why == WalletErrorKind.epic1WrongNetwork ? l.deskE1ErrCodeWrongNetwork : l.deskE1ErrNotInPerson,
      ),
    ),
  );
}

/// A code's [bytes]: its review, or why it cannot be used. A whole QR code that is no code
/// may be an answer. When it is neither, [refused] hears why the code was not read. While the
/// code is read a dialog says so ([InPersonReadBusyDialog]), and no second code is read.
Future<bool> _openCode(
  BuildContext context,
  ProviderContainer container,
  Epic1Wallet wallet,
  Uint8List bytes, {
  required bool fromQr,
  CheckoutSource source = CheckoutSource.scan,
  void Function(WalletErrorKind kind)? refused,
}) async {
  final link = source == CheckoutSource.link;
  if (container.read(inPersonReadingProvider)) return true;
  try {
    final info = await readInPersonBusy(
      container,
      () => wallet.inPersonRead(bytes, minimumConfirmations: container.read(countedConfirmationsProvider)),
      show: (done) {
        if (!context.mounted) return;
        unawaited(
          showAppDialog<void>(
            context,
            dismissible: false,
            builder: (_) => InPersonReadBusy(done: done, child: InPersonReadBusyDialog(checkout: link)),
          ),
        );
      },
    );
    if (!context.mounted) return true;
    // A link carries a shop's request only: a send code in one is no request this wallet pays.
    if (link && info.stage != InPersonStage.request) return false;
    final session = container.read(sessionProvider);
    final paid = session == null ? null : await paymentOfRequest(info, () => session.transactions(refresh: false));
    if (!context.mounted) return true;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => paid != null ? TxDetailsScreen(txKey: paid.key) : InPersonReviewScreen(code: bytes, info: info, source: source)),
    );
    return true;
  } on WalletError catch (e) {
    if (!context.mounted) return true;
    if (e.kind == WalletErrorKind.codeExpired) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (context) => link
              ? InPersonEndScreen(title: context.l10n.deskCoTitle, headline: context.l10n.deskCoExpired)
              : InPersonEndScreen(title: context.l10n.deskIpScanTitle, headline: context.l10n.deskE1ErrCodeExpired),
        ),
      );
      return true;
    }
    refused?.call(e.kind);
    if (fromQr) return _openAnswer(context, container, wallet, bytes);
    return false;
  }
}

/// An answer to a code this wallet showed, taken outside the code's screen: the check.
Future<bool> _openAnswer(BuildContext context, ProviderContainer container, Epic1Wallet wallet, List<int> bytes) async {
  final InPersonTaken taken;
  try {
    taken = await wallet.inPersonTake(bytes);
  } on Object {
    return false;
  }
  if (context.mounted) await openInPersonCheck(context, wallet, taken);
  return true;
}

/// The check code question for the answer [taken]; only its Matches finishes the payment.
Future<void> openInPersonCheck(BuildContext context, Epic1Wallet wallet, InPersonTaken taken) {
  final hold = ProviderScope.containerOf(context, listen: false).read(autoLockHoldProvider.notifier);
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => InPersonCodeScreen(watch: InPersonCodeWatch.answered(wallet: wallet, taken: taken, hold: hold.payment)),
    ),
  );
}

/// The key of the dialog shown while a code is read, for tests.
const Key inPersonReadBusyKey = ValueKey('in-person-read-busy');

/// A code or a checkout request is being read: the bar and "Checking…", until its review or
/// the reason it cannot be used replaces it.
class InPersonReadBusyDialog extends StatelessWidget {
  const InPersonReadBusyDialog({super.key, required this.checkout});

  /// A shop's request from a link; else a scanned or pasted code.
  final bool checkout;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppDialog(
      key: inPersonReadBusyKey,
      icon: checkout ? KitIcons.invoice : KitIcons.scan,
      title: checkout ? l.deskCoTitle : l.deskIpScanTitle,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LinearProgressIndicator(),
          const SizedBox(height: 10),
          WorkStatus(text: l.workChecking),
        ],
      ),
    );
  }
}
