// SPDX-License-Identifier: Apache-2.0
import 'advanced.dart' show NetworkMode;
import 'cancel_final.dart' show CancelResult, cancelAsked;
import 'wallet/wallet_notice.dart' show NoticeTone;
import 'epic1.dart' show MailboxProbeFailed;
import 'l10n.dart';
import 'network_gate.dart';
import 'pairing_text.dart';
import 'pin_wrap.dart' show KeyWrapUnavailable, PinKeyLost;
import 'relay_refusal.dart' show withRefusalWait;
import 'secret_store_api.dart' show BiometricsChanged;
import 'wallet_service.dart';

/// Why the wallet refused a payment file, for the reasons the file screens name: a response
/// file for a payment this wallet did not send, a payment already received or cancelled here,
/// and the response to a send cancelled here. Null for every other error, which keeps the
/// screen's usual text.
String? slateRefusalText(AppLocalizations l, Object error) => switch (error) {
  WalletError(slateRefusal: SlateRefusal.notSent) => l.slateRefusedNotSent,
  WalletError(slateRefusal: SlateRefusal.alreadyReceived) => l.slateRefusedAlready,
  WalletError(slateRefusal: SlateRefusal.sendCancelled) => l.slateRefusedCancelled,
  _ => null,
};

/// What kind of error [error] is, for a log line: the wallet error's kind or the type's name,
/// never the message, which may hold an address.
String errorKind(Object error) => error is WalletError ? error.kind.name : '${error.runtimeType}';

/// The notice for a Cancel that ended with [result] ([cancelAsked]). The phone shows it as it
/// is; the desktop words the results it already had itself and shows this for the rest. Null
/// for [CancelResult.keptOpen], which shows nothing.
String? cancelAnswerText(AppLocalizations l, CancelResult result) => switch (result) {
  CancelResult.cancelled => l.txDetailsPaymentCancelled,
  CancelResult.alreadyCancelled => l.cancelAlreadyCancelled,
  CancelResult.spentElsewhere => l.cancelSpentElsewhere,
  CancelResult.onChain => l.errorOnChain,
  CancelResult.inPool => l.errorInPool,
  CancelResult.needsSpendBack => l.errorNeedsSpendBack,
  CancelResult.nodeSilent => l.errorPoolUnread,
  CancelResult.spendingBack => l.txDetailsRecoverStarted,
  CancelResult.keptOpen => null,
};

/// The words for a cancel that failed: the node's refusal in its own words when it was one
/// ([cancelRefusalOf]), else [failed].
String cancelFailedText(AppLocalizations l, CancelResult? refusal, String failed) =>
    (refusal == null ? null : cancelAnswerText(l, refusal)) ?? failed;

/// Why a payment only a spend back ends ([needsSpendBack]) cannot be recovered now, when the core
/// would refuse the recovery ([recoverable] false): a recovery still open, a paid request whose
/// coins come back when it expires, or a send that may already be on the network. Null when
/// Recover coins can ask.
String? recoverNotNowText(
  AppLocalizations l, {
  required bool needsSpendBack,
  required bool recoverable,
  required TxRecovery? recovery,
  required bool paidRequest,
}) {
  if (!needsSpendBack || recoverable) return null;
  if (recovery?.open ?? false) return l.errorRecoveryOpen;
  return paidRequest ? l.recoverNotNowRequest : l.errorNotRecoverable;
}

/// How the notice for [result] reads: done (the payment ended), news, or a warning that the
/// node did not answer.
NoticeTone cancelToneOf(CancelResult result) => switch (result) {
  CancelResult.cancelled || CancelResult.spentElsewhere || CancelResult.alreadyCancelled =>
    NoticeTone.success,
  CancelResult.nodeSilent => NoticeTone.warning,
  _ => NoticeTone.neutral,
};

/// Turns anything thrown by the wallet layer into a sentence for the user, in [l]'s language.
///
/// Never returns a stack trace. Unknown errors get a generic message. Log lines pass
/// [englishStrings], so the log stays readable for whoever receives it.
///
/// Some errors carry the core's own sentence, which is English. English shows it as it is.
/// Other languages show the matching translation where the sentence is one of the core's
/// fixed history-file messages, and otherwise a translated summary with the core's first line
/// as detail.
String describeError(AppLocalizations l, Object error) {
  if (error is PinKeyLost) return l.errorPinKeyLost;
  if (error is KeyWrapUnavailable) return l.errorKeystoreRefused;
  if (error is BiometricsChanged) return l.errorBiometricsChanged;
  if (error is WalletError) {
    // The response to a send cancelled here: the core's sentence names a transaction number.
    if (error.slateRefusal == SlateRefusal.sendCancelled) return l.slateRefusedCancelled;
    return withRefusalWait(l, error, switch (error.kind) {
      WalletErrorKind.invalidMnemonic => l.errorInvalidMnemonic,
      WalletErrorKind.wrongPassword => l.errorWrongPassword,
      WalletErrorKind.walletAlreadyExists => l.errorWalletAlreadyExists,
      WalletErrorKind.walletNotFound => l.errorWalletNotFound,
      WalletErrorKind.nodeUnreachable => l.errorNodeUnreachable,
      WalletErrorKind.notEnoughFunds => l.errorNotEnoughFunds,
      // An invoice that cannot be paid: before LEPIC named these, they came as invalidSlate.
      WalletErrorKind.invalidSlate ||
      WalletErrorKind.invoiceAlreadyPaid ||
      WalletErrorKind.invoiceLockedAboveTip ||
      WalletErrorKind.invoiceChanged => l.errorInvalidSlate,
      WalletErrorKind.invoiceNotForThisChain => l.reqOtherChain,
      WalletErrorKind.invalidArgument ||
      WalletErrorKind.invoiceNotFound ||
      WalletErrorKind.amountMismatch =>
        _coreSentence(l, error.message) ??
            _withDetail(l.errorInvalidInput, error.message),
      // A mailbox that refused is named; a server that did not answer is not.
      WalletErrorKind.transportFailed => switch (error.refusal?.mailbox) {
        final mailbox? => l.deskErrRelayRefused(mailbox),
        null => _withDetail(l.errorTransportFailed, error.message),
      },
      WalletErrorKind.chainBusy => l.errorChainBusy,
      WalletErrorKind.walletBusy => l.errorWalletBusy,
      WalletErrorKind.networkOff => l.netBlockKillSwitch,
      // The core's sentence says whether the funds are unlocked now or at the next refresh;
      // the fallback claims neither.
      WalletErrorKind.paymentExpired =>
        (l.localeName == 'en' ? _plainSentence(error.message) : null) ??
            l.errorPaymentExpired,
      WalletErrorKind.io => _withDetail(l.errorIo, error.message),
      // Set aside and kept by the core; Unlock asks before a start over.
      WalletErrorKind.damagedDatabase || WalletErrorKind.damagedKept => l.errorDatabaseDamaged,
      // A bad address or URL: the core's sentence names what is wrong with it.
      WalletErrorKind.httpUrlInvalid ||
      WalletErrorKind.plainHttpNotAllowed ||
      WalletErrorKind.onionAddressInvalid =>
        _coreSentence(l, error.message) ??
            _withDetail(l.errorInvalidInput, error.message),
      // A Tor send that did not happen or did not arrive: the input was fine, so no "Invalid
      // input"; the detail ("tor did not connect in time", "not reached") is for the log.
      WalletErrorKind.torNotRunning => l.errorTorNotRunning,
      WalletErrorKind.onionUnreachable => l.errorOnionUnreachable,
      // The scanner words these itself; elsewhere a QR that is no payment reads like a file
      // that is none.
      WalletErrorKind.notQrSlate ||
      WalletErrorKind.foreignQrCode ||
      WalletErrorKind.mixedQrCodes ||
      WalletErrorKind.invalidQrCode ||
      WalletErrorKind.qrCodeTooLarge => l.errorInvalidSlate,
      WalletErrorKind.pairingFailed => pairingFailureText(
        l,
        pairingFailureOf(error) ?? PairingFailure.invalid,
      ),
      // Receive, send or an invoice before the restore's scan from block 0 has finished; Home
      // shows that scan (restore_scan.dart).
      WalletErrorKind.restoreScanRequired => l.errorRestoreScanRequired,
      // The key check beside the encrypted records did not match: nothing was touched.
      WalletErrorKind.wrongKey => l.errorStoreWrongKey,
      // Another wallet with this phrase spent the coins; the send is released and a refresh follows.
      WalletErrorKind.inputsSpentElsewhere => l.errorInputsSpentElsewhere,
      // A reorganisation took the coins: the send stays open and LEPIC posts it again by itself.
      WalletErrorKind.inputsReorged => l.errorInputsReorged,
      // A late post of a cancelled payment whose coins were moved: the node only says "internal
      // error", LEPIC tells which coins were gone.
      WalletErrorKind.inputsSpentByOwnPayment ||
      WalletErrorKind.peerInputsSpent => l.errorPaymentCancelledCoinsMoved,
      WalletErrorKind.cancelledOnRelay => l.errorCancelledOnRelay,
      WalletErrorKind.epic1CannotPay => l.deskE1ErrCannotPay,
      WalletErrorKind.mailboxLocal => l.deskMbRefusedLocal,
      WalletErrorKind.mailboxFull => l.deskMbFull,
      WalletErrorKind.mailboxProbeFailed => l.deskMbProbeFailedTitle(error is MailboxProbeFailed ? error.host : ''),
      WalletErrorKind.mailboxLast => l.slKeepOne,
      WalletErrorKind.noSharedMailbox => l.deskNsmBody,
      WalletErrorKind.epic1MessageInvalid => l.deskE1ErrMessageInvalid,
      WalletErrorKind.epic1Finalized => l.deskE1ErrFinalized,
      WalletErrorKind.epic1WrongNetwork => l.deskE1ErrWrongNetwork,
      WalletErrorKind.codeExpired => l.deskE1ErrCodeExpired,
      WalletErrorKind.notAnEpic1Link => l.deskE1ErrNotLink,
      WalletErrorKind.epic1OlderVersion => l.deskE1ErrOlderVersion,
      WalletErrorKind.epic1RelayInvalid => l.deskE1ErrRelayInvalid,
      WalletErrorKind.savedTransaction => l.deskE1ErrSavedTx,
      WalletErrorKind.walletTooNew => l.deskE1ErrWalletTooNew,
      WalletErrorKind.slateTooLarge => l.errorSlateTooLarge,
      WalletErrorKind.recoveryOpen => l.errorRecoveryOpen,
      WalletErrorKind.resendRecovered => l.errorResendRecovered,
      WalletErrorKind.notRecoverable => l.errorNotRecoverable,
      WalletErrorKind.onChain => l.errorOnChain,
      WalletErrorKind.inPool => l.errorInPool,
      WalletErrorKind.needsSpendBack => l.errorNeedsSpendBack,
      WalletErrorKind.poolUnread => l.errorPoolUnread,
      WalletErrorKind.notPosted => l.errorNotPosted,
      // The sign-in sheet names the sites where the link gives them (signin_flow.dart).
      WalletErrorKind.signInBadLink => l.deskSignInErrBadLink,
      WalletErrorKind.signInExpired => l.deskSignInErrExpired,
      WalletErrorKind.signInWrongNetwork => l.deskSignInErrWrongNetwork,
      WalletErrorKind.signInNotRelated => l.deskSignInErrNotRelatedPlain,
      WalletErrorKind.signInRelatedUnavailable => l.deskSignInErrRelatedDownPlain,
      WalletErrorKind.signInSiteRefused => l.deskSignInErrRefused,
      WalletErrorKind.signInSiteUnreachable => l.deskSignInErrUnreachable,
      // Flow kinds: the epic1 screens handle them (the answer shown back, keep scanning).
      WalletErrorKind.inPersonNoMailbox ||
      WalletErrorKind.urCodeIncomplete ||
      WalletErrorKind.phraseMismatch ||
      WalletErrorKind.unsupported ||
      WalletErrorKind.cancelled ||
      WalletErrorKind.other => _withDetail(l.errorOther, error.message),
    });
  }
  if (error is ScanFailed) return _withDetail(l.errorScanFailed, error.detail);
  // Plain http:// to another device with the Tor switch on: a Tor exit could take it.
  if (error is PlainHttpOffWithTor) return l.sendPlainHttpOffWithTor;
  // The network mode refused it (network_gate.dart). The Advanced page's own lines say why.
  if (error is NetBlocked) {
    if (error.epicboxOff) return l.netBlockEpicboxOff;
    return switch (error.mode) {
      NetworkMode.torOnly => l.advModeTorOnlyLine,
      NetworkMode.killSwitch => l.netBlockKillSwitch,
      _ => l.netBlockNodeOnly,
    };
  }
  if (error is LocalizedFormatException) return error.text(l);
  if (error is FormatException) return error.message;
  return l.errorUnexpected;
}

/// The core reported a failed scan in its last progress event without throwing.
class ScanFailed implements Exception {
  const ScanFailed(this.detail);

  /// The core's English text, after "Scan failed:".
  final String detail;

  @override
  String toString() => 'ScanFailed: $detail';
}

/// History-file messages the core writes for people, without a final full stop.
const List<String> _historyFileMessages = [
  'This is not a history file',
  'This history file',
];

/// The core's fixed history-file sentences, translated. Exact English text: the core's tests
/// pin it (core/export.rs, core/session.rs). A message code in the bridge would replace this.
final List<(RegExp, String Function(AppLocalizations l, RegExpMatch m))>
_historyFileTranslations = [
  (
    RegExp(r'^This is not a history file exported by this app\.?$'),
    (l, _) => l.errorHistoryNotOurs,
  ),
  (
    RegExp(r'^This history file was made by a newer version of the app\.?$'),
    (l, _) => l.errorHistoryNewer,
  ),
  (
    RegExp(r'^This history file is damaged\.?$'),
    (l, _) => l.errorHistoryDamaged,
  ),
  (
    RegExp(r'^This history file belongs to a different wallet\.?$'),
    (l, _) => l.errorHistoryOtherWallet,
  ),
  (
    RegExp(
      r'^This history file is from (another network|\w+, but this wallet is on \w+)\.?$',
    ),
    (l, m) => l.errorHistoryOtherNetwork,
  ),
];

/// The core's [detail] as the whole message: the app's own words for a known history-file
/// sentence (in English too, where they say more than the core's), else in English as it is,
/// else null so a translated summary goes in front.
String? _coreSentence(AppLocalizations l, String detail) {
  final sentence = _plainSentence(detail);
  if (sentence == null) return null;
  final line = detail.trim().split('\n').first.trim();
  for (final (pattern, translate) in _historyFileTranslations) {
    final match = pattern.firstMatch(line);
    if (match != null) return translate(l, match);
  }
  return l.localeName == 'en' ? sentence : null;
}

/// [detail]'s first line when it is already a sentence for the user, so no "Invalid input."
/// needs to go in front: it starts with a capital and ends with a full stop, question or
/// exclamation mark, or it is one of the core's history-file messages (given a full stop).
String? _plainSentence(String detail) {
  final line = detail.trim().split('\n').first.trim();
  if (line.isEmpty) return null;
  if (_historyFileMessages.any(line.startsWith)) {
    return RegExp(r'[.!?]$').hasMatch(line) ? line : '$line.';
  }
  final capital = RegExp(r'^[A-Z]').hasMatch(line);
  return capital && RegExp(r'[.!?]$').hasMatch(line) ? line : null;
}

String _withDetail(String summary, String detail) {
  final firstLine = detail.trim().split('\n').first;
  return firstLine.isEmpty ? summary : '$summary $firstLine';
}
