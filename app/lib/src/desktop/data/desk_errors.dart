// SPDX-License-Identifier: Apache-2.0
/// The words of the desktop's errors: what screens show for an error the data layer threw.
/// Screens import this, never the LEPIC adapter (`lepic_desk_wallet.dart`).
library;

import 'package:flutter/services.dart' show PlatformException;

import '../../advanced.dart' show NetworkMode;
import '../../errors.dart' show describeError, leftWaiting, leftWaitingText, slateRefusalText;
import '../../l10n.dart' show AppLocalizations, englishStrings;
import '../../models.dart';
import '../../mac_secret_store.dart' show KeychainRefused;
import '../../network_gate.dart';
import '../../relay_refusal.dart' show withRefusalWait;
import '../../secret_store_api.dart' show SecretProtectError;
import '../../ui/network_mode_text.dart' show networkModeName;
import 'models.dart' show DeskError;

/// A second scan asked while one runs.
const String scanRunning = 'A scan is already running.'; // l10n-ok: the English the tests compare; the throws word deskErrScanRunning

/// Why a cancel was refused: LEPIC reports a payment in the pool or on chain as invalid input.
const String cancelRefusedText = 'Not cancelled: the node already has this payment.'; // l10n-ok: the English the tests compare; the throws word deskErrCancelRefused

/// A keychain read or write macOS refused (`KeychainRefused`; flutter_secure_storage reports the
/// OSStatus as the code): the login keychain's password is wrong (-25293) or it is locked and may not ask
/// (-25308), the user cancelled its prompt (-128), or the app lacks the entitlement (-34018).
/// An unsigned app meets these after every update (a new signature) or a password change.
bool isMacKeychainRefusal(Object error) =>
    error is KeychainRefused || error is PlatformException && const {'-25293', '-25308', '-128', '-34018'}.contains(error.code);

/// The title over [deskErrorText] when a post failed: a node that gave no answer did not refuse
/// the payment.
String notPostedErrorTitle(Object e, AppLocalizations l) => e is DeskError && e.nodeUnreachable ? l.txStatusNodeSilent : l.deskErrNotPosted;

/// [deskErrorText] for a call that pays: with the payment left behind ([leftWaiting]), where it
/// waits. A [DeskError] says it in its own words.
String deskPaymentErrorText(Object error, AppLocalizations l) =>
    error is! DeskError && leftWaiting(error) ? leftWaitingText(l, error, deskErrorText(error, l)) : deskErrorText(error, l);

/// [error] in [l]'s language; English without [l] (logs, and callers not yet localised).
String deskErrorText(Object error, [AppLocalizations? l]) {
  l ??= englishStrings;
  if (error is DeskError) return error.text(l);
  if (error is SecretProtectError) return l.deskErrSecretProtect;
  if (error is PlainHttpOffWithTor) return l.sendPlainHttpOffWithTor;
  // The network mode refused it (network_gate.dart).
  if (error is NetBlocked) {
    return error.mode == NetworkMode.torOnly ? l.advModeTorOnlyHint : l.statusOffByMode(networkModeName(l, error.mode));
  }
  if (isMacKeychainRefusal(error)) return l.deskErrMacKeychain;
  if (error is! WalletError) return l.deskErrSomethingWrong;
  final detail = error.message.split('\n').first.trim();
  final text = switch (error.kind) {
    WalletErrorKind.wrongPassword => l.deskErrWrongPassword,
    WalletErrorKind.invalidMnemonic => l.deskErrPhraseInvalid,
    WalletErrorKind.walletAlreadyExists => l.deskErrWalletExists,
    WalletErrorKind.walletNotFound => l.deskErrWalletNotFound,
    WalletErrorKind.nodeUnreachable => l.deskErrNodeNotAnswering,
    WalletErrorKind.notEnoughFunds => l.deskErrNotEnoughFunds,
    // Two refusals say why (`core_refusals.dart`); every other file has one text.
    WalletErrorKind.invalidSlate => slateRefusalText(l, error) ?? l.deskErrNotTxFile,
    WalletErrorKind.notQrSlate ||
    WalletErrorKind.foreignQrCode ||
    WalletErrorKind.mixedQrCodes ||
    WalletErrorKind.invalidQrCode ||
    WalletErrorKind.qrCodeTooLarge => l.deskErrNotTxFile,
    // A mailbox that refused is named; a server that did not answer is not.
    WalletErrorKind.transportFailed => switch (error.refusal?.mailbox) {
      final mailbox? => l.deskErrRelayRefused(mailbox),
      null => l.deskErrEpicboxUnreachable,
    },
    WalletErrorKind.httpUrlInvalid => l.deskErrNotHttpAddress,
    WalletErrorKind.plainHttpNotAllowed => l.deskErrPlainHttp,
    WalletErrorKind.onionAddressInvalid => l.deskErrNotOnion,
    WalletErrorKind.torNotRunning => l.deskErrTorNotConnected,
    WalletErrorKind.onionUnreachable => l.deskErrOnionUnreachable,
    WalletErrorKind.chainBusy || WalletErrorKind.walletBusy => l.deskErrWalletBusy,
    WalletErrorKind.networkOff => l.statusOffByMode(networkModeName(l, NetGate.mode)),
    WalletErrorKind.paymentExpired when error.mayBeStored => l.errorAnswerLateUnknown,
    WalletErrorKind.paymentExpired => detail.isEmpty ? l.deskErrPaymentExpired : detail,
    WalletErrorKind.invoiceNotFound => l.deskErrInvoiceNotFound,
    WalletErrorKind.amountMismatch => l.deskErrAmountMismatch,
    WalletErrorKind.invoiceAlreadyPaid => l.deskInvPayerAlreadyAnswered,
    WalletErrorKind.invoiceLockedAboveTip => l.deskErrInvoiceLocked,
    WalletErrorKind.invoiceChanged => l.deskErrInvoiceChanged,
    // The response to a send cancelled here says so (`core_refusals.dart`).
    WalletErrorKind.invalidArgument when error.slateRefusal != null => slateRefusalText(l, error) ?? l.deskErrNotAccepted,
    WalletErrorKind.invalidArgument => detail == sendUnbuildable ? l.deskErrSendUnbuildable : detail == nothingToConsolidate ? l.deskErrNothingToConsolidate : detail.isEmpty ? l.deskErrNotAccepted : l.deskErrNotAcceptedDetail(detail),
    WalletErrorKind.io => detail.isEmpty ? l.deskErrDisk : l.deskErrDiskDetail(detail),
    WalletErrorKind.restoreScanRequired => l.restoreUnfinishedRunning,
    WalletErrorKind.inputsReorged => l.errorInputsReorged,
    WalletErrorKind.phraseMismatch => l.deskOnbForgotOtherWallet(l.deskOnbUnlockThisWallet),
    WalletErrorKind.notPosted => l.errorNotPosted,
    // The phone's text; it says the relay's wait itself.
    WalletErrorKind.feeAboveMaximum || WalletErrorKind.slateIdTaken || WalletErrorKind.signedPastLimit ||
    WalletErrorKind.requestPastLimit || WalletErrorKind.epic1OlderVersion || WalletErrorKind.slateTooLarge ||
    WalletErrorKind.recoveryOpen || WalletErrorKind.notRecoverable || WalletErrorKind.signInBadLink ||
    WalletErrorKind.signInExpired || WalletErrorKind.signInWrongNetwork || WalletErrorKind.signInNotRelated ||
    WalletErrorKind.signInRelatedUnavailable || WalletErrorKind.signInSiteRefused || WalletErrorKind.signInSiteUnreachable ||
    WalletErrorKind.damagedDatabase || WalletErrorKind.damagedKept || WalletErrorKind.invoiceNotForThisChain || WalletErrorKind.pairingFailed ||
    WalletErrorKind.wrongKey || WalletErrorKind.inputsSpentElsewhere || WalletErrorKind.inputsSpentByOwnPayment || WalletErrorKind.peerInputsSpent || WalletErrorKind.cancelledOnRelay ||
    WalletErrorKind.epic1CannotPay || WalletErrorKind.mailboxLocal || WalletErrorKind.mailboxFull || WalletErrorKind.mailboxProbeFailed ||
    WalletErrorKind.mailboxLast || WalletErrorKind.noSharedMailbox || WalletErrorKind.epic1MessageInvalid || WalletErrorKind.epic1Finalized || WalletErrorKind.inPersonSameCode ||
    WalletErrorKind.epic1WrongNetwork || WalletErrorKind.codeExpired || WalletErrorKind.notAnEpic1Link || WalletErrorKind.epic1RelayInvalid ||
    WalletErrorKind.savedTransaction || WalletErrorKind.walletTooNew || WalletErrorKind.resendRecovered || WalletErrorKind.onChain ||
    WalletErrorKind.inPool || WalletErrorKind.needsSpendBack || WalletErrorKind.poolUnread => null,
    // Flow kinds: the epic1 screens handle them (the answer shown back, keep scanning).
    WalletErrorKind.inPersonNoMailbox ||
    WalletErrorKind.urCodeIncomplete ||
    WalletErrorKind.unsupported ||
    WalletErrorKind.cancelled ||
    WalletErrorKind.other => detail.isEmpty ? l.deskErrSomethingWrong : detail,
  };
  return text == null ? describeError(l, error) : withRefusalWait(l, error, text);
}

/// Why tor is down or the onion is not published, for the Tor line.
String torFailureText(AppLocalizations l, TorFailure? f) => switch (f) {
  TorFailure.missing => l.deskErrTorMissing,
  TorFailure.network => l.deskErrTorNetwork,
  TorFailure.clock => l.deskErrTorClock,
  TorFailure.publish || TorFailure.keys || TorFailure.listener => l.deskErrOnionNotPublished,
  TorFailure.start => l.deskErrTorStart,
  TorFailure.stopped || null => l.deskErrTorStopped,
};
