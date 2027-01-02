// SPDX-License-Identifier: Apache-2.0
/// [WalletService] over the LEPIC library (`package:lepic`, pinned by `tools/lepic.rev`).
///
/// The app's only core. It implements [WalletService], so the UI and its fakes never see
/// LEPIC's own types. Notes, contacts, imported records and history files are the app's own, in
/// `history/`.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show ExternalLibrary, Uint64List;
import 'package:lepic/lepic.dart' as lepic;
// The binding's lepic.dart does not export these two files yet (`sealedFileExtension`, the in-person QR
// parts): drop this import when it does.
// ignore: implementation_imports
import 'package:lepic/src/rust/api/contact.dart' as lepic_contact show sealedFileExtension;
// ignore: implementation_imports
import 'package:lepic/src/rust/api/in_person.dart' as lepic_in_person show inPersonLinkParse, inPersonQrParts, inPersonQrRead, inPersonRequestVerify;
import 'package:meta/meta.dart' show visibleForTesting;

import 'history/export.dart';
import 'history/meta_store.dart';
import 'history/domain_check_book.dart' show DomainCheckLog;
import 'history/wallet_history.dart';
import 'history/payment_rate_note.dart';
import 'history/tx_rates.dart' show TxRates;
import 'seed_contacts.dart';
import 'sealed_text.dart' show isSealedText, sealedExtensionHook;
import 'advanced.dart' show NetworkMode;
import 'contact_store.dart';
import 'domain_check.dart';
import 'epic1.dart';
import 'finished_payment.dart';
import 'key_picture.dart' show inviteKeyOf;
import 'legacy/gui_contacts.dart' show AddressChecks;
import 'listener_receives.dart';
import 'log.dart';
import 'message_checks.dart';
import 'net/lan_node_relay.dart';
import 'net/tor_net.dart' show TorNet;
import 'net/tor_switch.dart';
import 'mailbox_apply.dart';
import 'network_gate.dart';
import 'pin_wrap.dart';
import 'tor_build.dart';
import 'trust/policy.dart' show appHostFeatures, statedAutomated;
import 'send_route.dart' show HostScope, plainHttpGoesDirect, plainHttpHeldNow, urlHostScope;
import 'redact.dart';
import 'relay_moves.dart';
import 'core_refusals.dart';
import 'sealed_file.dart';
import 'secret_store_api.dart';
import 'settings_file/host_settings.dart';
import 'signin/signin.dart';
import 'wallet_service.dart';
import 'watch_mode.dart' show postingFor;

/// Loads the LEPIC library, which the package's build hook bundles on Android, iOS, Linux and
/// Windows (`tools/lepic.sh build`); macOS gets it from the app's own hook (`hook/build.dart`,
/// libraries from `tools/build-apple.sh lepic`).
///
/// A release build opens the bundled file by its place in the bundle ([bundledLepicLibrary]),
/// never through flutter_rust_bridge's search, which tries the directory in
/// `FRB_DART_LOAD_EXTERNAL_LIBRARY_NATIVE_LIB_DIR` and a path under the working directory
/// first, so another file there would be loaded in place of the checked one. Debug and test
/// runs keep that search, except on iOS and macOS, whose loader finds the framework only by its
/// full path in the bundle.
///
/// Outside a Flutter bundle (a plain `dart run`, live tests) the load by name fails, so
/// those pass [libraryPath], the library file itself, for example
/// `third_party/lepic-flutter/native/x86_64-unknown-linux-gnu/liblepic_ffi.so`.
Future<void> initLepic({String? libraryPath}) async {
  await lepic.RustLib.init(
    externalLibrary: libraryPath != null
        ? ExternalLibrary.open(libraryPath)
        : _releaseBuild || Platform.isIOS || Platform.isMacOS
        ? ExternalLibrary.open(bundledLepicLibrary())
        : null,
  );
}


const bool _releaseBuild = bool.fromEnvironment('dart.vm.product');

/// Where a Flutter bundle keeps the LEPIC library: by name on Android, which looks only in the
/// app's own native library folder; `lib/` beside the executable on Linux; beside the
/// executable on Windows; the `lepic_ffi.framework` the build embeds on iOS and macOS, by its
/// full path in the bundle.
@visibleForTesting
String bundledLepicLibrary({String? os, String? executable}) {
  final system = os ?? Platform.operatingSystem;
  final exe = executable ?? Platform.resolvedExecutable;
  final dir = exe.substring(0, max(exe.lastIndexOf('/'), exe.lastIndexOf(r'\')));
  return switch (system) {
    'android' => 'liblepic_ffi.so',
    'linux' => '$dir/lib/liblepic_ffi.so',
    'windows' => '$dir\\lepic_ffi.dll',
    // The framework the build embeds: Frameworks/ at the bundle's top on iOS, beside MacOS/
    // in Contents on macOS.
    'ios' => '$dir/Frameworks/lepic_ffi.framework/lepic_ffi',
    'macos' => '${dir.substring(0, dir.lastIndexOf('/'))}/Frameworks/lepic_ffi.framework/lepic_ffi',
    _ => 'lepic_ffi.framework/lepic_ffi',
  };
}

/// LEPIC info lines that come on a timer and say nothing new (the refresh every minute was
/// a third of a support log): logged as debug, so only Detailed logging keeps them.
const Set<(String, String)> lepicRoutineLines = {
  ('lepic_wallet::refresh', 'refresh completed'),
};

/// Logs one entry of `LepicRuntime.logs()` under its own target:
/// `lepic_wallet::send: slate received in send slate_id=… height=…`. Trace entries are
/// dropped; debug ones, and [lepicRoutineLines], reach the log only while [AppLog.detailed]
/// is on. The app's own lines, which also go to LEPIC's log ring ([AppLog.ring]) and come back
/// on this stream under `dart`, are in the log already and are dropped.
void logLepicEntry(lepic.LogEntry entry) {
  if (entry.target == dartTarget || entry.target.startsWith('$dartTarget.')) return;
  final level = switch (entry.level) {
    lepic.LogLevel.error => LogLevel.error,
    lepic.LogLevel.warn => LogLevel.warn,
    lepic.LogLevel.info
        when lepicRoutineLines.contains((entry.target, entry.message)) =>
      LogLevel.debug,
    lepic.LogLevel.info => LogLevel.info,
    lepic.LogLevel.debug => LogLevel.debug,
    lepic.LogLevel.trace => null,
  };
  if (level == null) return;
  final line = StringBuffer(entry.message);
  // Nested spans of the same name, and the fields each span and the event repeat, are
  // written once.
  final spans = [
    for (final (i, span) in entry.spans.indexed)
      if (i == 0 || entry.spans[i - 1] != span) span,
  ];
  if (spans.isNotEmpty) line.write(' in ${spans.join('>')}');
  final written = <(String, String)>{};
  for (final field in entry.fields) {
    if (!written.add((field.name, field.value))) continue;
    final value = field.name == 'loss'
        ? (isLossCode(field.value) ? field.value : redacted)
        : lepicKeptFields.contains(field.name)
        ? redactQuoted(field.value)
        : redacted;
    line.write(' ${field.name}=$value');
  }
  AppLog.record(level, entry.target, line.toString());
}

/// How a node check with no wallet open reaches [nodeUrl]: directly for a node on this computer
/// or network; through the app's tor while that carries the app's requests; directly where the
/// Tor switch is off. Throws [NetBlocked] when the switch is on (or Tor only) and tor does not
/// carry yet: nothing leaves the device directly.
@visibleForTesting
lepic.NodeRoute nodeRouteFor(String nodeUrl) {
  if (isLocalAddressUrl(nodeUrl)) return const lepic.NodeRoute();
  final proxy = TorNet.proxy;
  if (TorSwitch.carried && proxy != null) {
    return lepic.NodeRoute(socks: '${proxy.host}:${proxy.port}');
  }
  if (TorSwitch.on || NetGate.torOnly) {
    throw NetBlocked(NetGate.mode, 'direct http ${Uri.tryParse(nodeUrl.trim())?.host ?? ''}');
  }
  return const lepic.NodeRoute();
}

/// The log line of a payment call LEPIC refused. A refused slate also carries LEPIC's reason
/// (a reply file, a payment already received or cancelled, a field it could not read): the
/// screens show one text for all of them, and a problem report needs to tell them apart.
String refusalLogLine(String what, WalletError e) {
  final reason = e.kind == WalletErrorKind.invalidSlate ? e.message.split('\n').first.trim() : '';
  return '$what refused: ${e.kind.name}${reason.isEmpty ? '' : ': $reason'}';
}

/// LEPIC's error as the app's. The switch is exhaustive, so a kind LEPIC adds breaks the build
/// here instead of reaching the UI unmapped.
WalletError mapLepicError(lepic.WalletError error) {
  // A pairing call's own failure says which, for the pairing screens' words.
  if (lepicPairingFailure(error.kind, error.message) case final failure?) return pairingError(failure);
  final kind = switch (error.kind) {
    lepic.WalletErrorKind.contactsOffline ||
    lepic.WalletErrorKind.invalidPairingText ||
    lepic.WalletErrorKind.inviteExpired ||
    lepic.WalletErrorKind.alreadyPaired ||
    lepic.WalletErrorKind.pairingNotFound ||
    lepic.WalletErrorKind.sealedForAnotherWallet ||
    lepic.WalletErrorKind.sealedUnopenable ||
    lepic.WalletErrorKind.pairingWordsNotFound ||
    lepic.WalletErrorKind.invalidPairingWords ||
    // A device link scanned in the contact pairing flow, or a contact invite in Link a device.
    lepic.WalletErrorKind.wrongPairingClass ||
    // Pairing v3: [lepicPairingFailure] words each one above; listed so the switch stays whole.
    lepic.WalletErrorKind.otherAddress ||
    lepic.WalletErrorKind.addressProofMissing ||
    lepic.WalletErrorKind.pairingInProgress ||
    lepic.WalletErrorKind.pairingCrossed ||
    lepic.WalletErrorKind.pairingKindDiffers ||
    lepic.WalletErrorKind.pairingEnded ||
    lepic.WalletErrorKind.pairingWaiting => WalletErrorKind.pairingFailed,
    // A payment that asked for a proof this wallet does not sign (another key's, or any for a
    // listing address): refused, nothing signed or stored.
    lepic.WalletErrorKind.foreignProofAddress => WalletErrorKind.invalidArgument,
    // A contact that is not in the state the call needs; the screens check it first.
    lepic.WalletErrorKind.invalidContactName ||
    lepic.WalletErrorKind.contactNotFound ||
    // A relay move the contact did not ask for (or no longer asks for): nothing moved.
    lepic.WalletErrorKind.relayMoveNotRequested ||
    lepic.WalletErrorKind.sealingOff ||
    lepic.WalletErrorKind.noSlateToSend ||
    lepic.WalletErrorKind.keyCheckRefused ||
    // Reached only past lepicPairingFailure, which names them.
    lepic.WalletErrorKind.contactNotVerified ||
    lepic.WalletErrorKind.contactRefusesInvoices => WalletErrorKind.invalidArgument,
    lepic.WalletErrorKind.invalidMnemonic => WalletErrorKind.invalidMnemonic,
    lepic.WalletErrorKind.wrongPassword => WalletErrorKind.wrongPassword,
    lepic.WalletErrorKind.walletAlreadyExists =>
      WalletErrorKind.walletAlreadyExists,
    lepic.WalletErrorKind.walletNotFound => WalletErrorKind.walletNotFound,
    lepic.WalletErrorKind.nodeUnreachable => WalletErrorKind.nodeUnreachable,
    lepic.WalletErrorKind.notEnoughFunds => WalletErrorKind.notEnoughFunds,
    lepic.WalletErrorKind.invalidSlate => WalletErrorKind.invalidSlate,
    lepic.WalletErrorKind.invalidArgument => WalletErrorKind.invalidArgument,
    // A split that cannot be built from the coins at hand; one short error for both.
    lepic.WalletErrorKind.changeTooSmall ||
    lepic.WalletErrorKind.tooHeavy ||
    lepic.WalletErrorKind.nothingToConsolidate =>
      WalletErrorKind.invalidArgument,
    lepic.WalletErrorKind.transportFailed => WalletErrorKind.transportFailed,
    lepic.WalletErrorKind.chainBusy => WalletErrorKind.chainBusy,
    lepic.WalletErrorKind.walletBusy => WalletErrorKind.walletBusy,
    lepic.WalletErrorKind.paymentExpired => WalletErrorKind.paymentExpired,
    lepic.WalletErrorKind.inputsSpentElsewhere => WalletErrorKind.inputsSpentElsewhere,
    lepic.WalletErrorKind.inputsReorged => WalletErrorKind.inputsReorged,
    lepic.WalletErrorKind.inputsSpentByOwnTransaction => WalletErrorKind.inputsSpentByOwnPayment,
    lepic.WalletErrorKind.peerInputsSpent => WalletErrorKind.peerInputsSpent,
    // The relay refused a send or an answer: the other party cancelled it there, and LEPIC
    // cancelled it here too.
    lepic.WalletErrorKind.cancelledOnRelay => WalletErrorKind.cancelledOnRelay,
    // A Kill switch session (WalletConfig.offline) refused its node or relay.
    lepic.WalletErrorKind.offline => WalletErrorKind.networkOff,
    lepic.WalletErrorKind.notUrCode => WalletErrorKind.notQrSlate,
    lepic.WalletErrorKind.foreignUrCode => WalletErrorKind.foreignQrCode,
    lepic.WalletErrorKind.mixedUrCodes => WalletErrorKind.mixedQrCodes,
    lepic.WalletErrorKind.invalidUrCode => WalletErrorKind.invalidQrCode,
    lepic.WalletErrorKind.urCodeTooLarge => WalletErrorKind.qrCodeTooLarge,
    lepic.WalletErrorKind.io => WalletErrorKind.io,
    lepic.WalletErrorKind.damagedDatabase => WalletErrorKind.damagedDatabase,
    lepic.WalletErrorKind.damagedKept => WalletErrorKind.damagedKept,
    lepic.WalletErrorKind.httpUrlInvalid => WalletErrorKind.httpUrlInvalid,
    lepic.WalletErrorKind.plainHttpNotAllowed =>
      WalletErrorKind.plainHttpNotAllowed,
    lepic.WalletErrorKind.onionAddressInvalid =>
      WalletErrorKind.onionAddressInvalid,
    lepic.WalletErrorKind.torNotRunning => WalletErrorKind.torNotRunning,
    lepic.WalletErrorKind.onionUnreachable => WalletErrorKind.onionUnreachable,
    lepic.WalletErrorKind.secretStore => WalletErrorKind.io,
    lepic.WalletErrorKind.foreignWallet => WalletErrorKind.invalidArgument,
    lepic.WalletErrorKind.phraseMismatch => WalletErrorKind.phraseMismatch,
    // A cancel or recover the node's view refuses: each has its own answer on screen, and
    // the Cancel flow (`cancel_final.dart`) acts on the kind.
    lepic.WalletErrorKind.onChain => WalletErrorKind.onChain,
    lepic.WalletErrorKind.inPool => WalletErrorKind.inPool,
    lepic.WalletErrorKind.needsSpendBack => WalletErrorKind.needsSpendBack,
    lepic.WalletErrorKind.poolUnread => WalletErrorKind.poolUnread,
    lepic.WalletErrorKind.notPosted => WalletErrorKind.notPosted,
    lepic.WalletErrorKind.feeAboveMaximum => WalletErrorKind.feeAboveMaximum,
    lepic.WalletErrorKind.slateIdTaken => WalletErrorKind.slateIdTaken,
    // A history file of another wallet or a damaged one.
    lepic.WalletErrorKind.foreignAppData ||
    lepic.WalletErrorKind.damagedAppData => WalletErrorKind.invalidArgument,
    // A recovery already open, or a send whose inputs cannot pay one: the screens offer it
    // only on a recoverable send, so this is a race.
    lepic.WalletErrorKind.recoveryOpen => WalletErrorKind.recoveryOpen,
    lepic.WalletErrorKind.notRecoverable => WalletErrorKind.notRecoverable,
    lepic.WalletErrorKind.invoiceNotFound => WalletErrorKind.invoiceNotFound,
    lepic.WalletErrorKind.amountMismatch => WalletErrorKind.amountMismatch,
    lepic.WalletErrorKind.invoiceAlreadyPaid =>
      WalletErrorKind.invoiceAlreadyPaid,
    lepic.WalletErrorKind.invoiceLockedAboveTip =>
      WalletErrorKind.invoiceLockedAboveTip,
    lepic.WalletErrorKind.invoiceChanged => WalletErrorKind.invoiceChanged,
    lepic.WalletErrorKind.invoiceNotForThisChain =>
      WalletErrorKind.invoiceNotForThisChain,
    // An undelivered issue or resend is a transport failure; `payInvoice` catches the kind
    // before it gets here and answers `InvoiceStatus.replyFailed`.
    lepic.WalletErrorKind.notDelivered => WalletErrorKind.transportFailed,
    lepic.WalletErrorKind.restoreScanRequired =>
      WalletErrorKind.restoreScanRequired,
    // Another Epic wallet's saved_txs record opened as a payment file: not one to answer.
    lepic.WalletErrorKind.savedTransaction => WalletErrorKind.savedTransaction,
    // A pay with no default mailbox in the payer's list: the step that adds the payee's
    // mailbox reads the default list from app-config.toml.
    lepic.WalletErrorKind.noSharedMailbox => WalletErrorKind.noSharedMailbox,
    // Every entry of a link tried, none took the payment.
    lepic.WalletErrorKind.epic1NoMoreRelays => WalletErrorKind.transportFailed,
    // A wallet newer than this build wrote the store: this build opens none of it, and nothing
    // changed.
    lepic.WalletErrorKind.walletTooNew => WalletErrorKind.walletTooNew,
    // Too many outputs for one transaction: the text points to Consolidate.
    lepic.WalletErrorKind.slateTooLarge => WalletErrorKind.slateTooLarge,
    // In-person codes and epic1 links (`epic1.dart`): each has its own line on screen.
    lepic.WalletErrorKind.inPersonNotFound || lepic.WalletErrorKind.epic1NotFound => WalletErrorKind.codeExpired,
    lepic.WalletErrorKind.inPersonNoMailbox => WalletErrorKind.inPersonNoMailbox,
    lepic.WalletErrorKind.urCodeIncomplete => WalletErrorKind.urCodeIncomplete,
    // Sign in with Epic Cash (`signin/signin.dart`): each has its own line on the approve screen.
    lepic.WalletErrorKind.signInBadLink => WalletErrorKind.signInBadLink,
    lepic.WalletErrorKind.signInExpired => WalletErrorKind.signInExpired,
    lepic.WalletErrorKind.signInWrongNetwork => WalletErrorKind.signInWrongNetwork,
    lepic.WalletErrorKind.signInNotRelated => WalletErrorKind.signInNotRelated,
    lepic.WalletErrorKind.signInRelatedUnavailable => WalletErrorKind.signInRelatedUnavailable,
    lepic.WalletErrorKind.signInSiteRefused => WalletErrorKind.signInSiteRefused,
    lepic.WalletErrorKind.signInSiteUnreachable => WalletErrorKind.signInSiteUnreachable,
    lepic.WalletErrorKind.epic1CannotPay => WalletErrorKind.epic1CannotPay,
    // The mailbox list (Settings › Mailboxes, the pay step that adds the payee's).
    lepic.WalletErrorKind.mailboxInvalid => WalletErrorKind.invalidArgument,
    lepic.WalletErrorKind.mailboxNotPublic => WalletErrorKind.mailboxLocal,
    lepic.WalletErrorKind.mailboxListFull => WalletErrorKind.mailboxFull,
    lepic.WalletErrorKind.lastMailbox => WalletErrorKind.mailboxLast,
    lepic.WalletErrorKind.epic1RelayInvalid => WalletErrorKind.epic1RelayInvalid,
    lepic.WalletErrorKind.epic1MessageInvalid => WalletErrorKind.epic1MessageInvalid,
    lepic.WalletErrorKind.epic1Finalized => WalletErrorKind.epic1Finalized,
    lepic.WalletErrorKind.inPersonSameCode => WalletErrorKind.inPersonSameCode,
    lepic.WalletErrorKind.epic1WrongNetwork => WalletErrorKind.epic1WrongNetwork,
    lepic.WalletErrorKind.notAnEpic1Link => WalletErrorKind.notAnEpic1Link,
    // An epic1 address or link of LEPIC 0.5 or earlier: nothing stored, the old format's line.
    lepic.WalletErrorKind.earlierEpic1Address => WalletErrorKind.epic1OlderVersion,
    // Decided on by kind, never by the core's English message.
    lepic.WalletErrorKind.unsupported => WalletErrorKind.unsupported,
    lepic.WalletErrorKind.cancelled => WalletErrorKind.cancelled,
    // The encrypted records refuse the key this phrase gives: nothing changed or moved.
    lepic.WalletErrorKind.wrongKey => WalletErrorKind.wrongKey,
    lepic.WalletErrorKind.changedDuringCancel ||
    lepic.WalletErrorKind.other ||
    lepic.WalletErrorKind.locked ||
    lepic.WalletErrorKind.panic => WalletErrorKind.other,
  };
  final split =
      error.kind == lepic.WalletErrorKind.changeTooSmall ||
      error.kind == lepic.WalletErrorKind.tooHeavy;
  return WalletError(
    kind: kind,
    txId: error.txId,
    neededFee: error.neededFee,
    setAside: error.setAside,
    retryAfterSecs: error.retryAfterSecs,
    // The link of an earlier release names its mailbox too; that is no refusal.
    refusal: kind == WalletErrorKind.epic1OlderVersion ? null : postRefusalOf(error.message, mailbox: error.mailbox),
    // The payment file refusals the screens name have no kind of their own either.
    slateRefusal: switch (kind) {
      WalletErrorKind.invalidSlate => slateRefusalOf(error.message),
      WalletErrorKind.invalidArgument when isSendCancelledRefusal(error.message) => SlateRefusal.sendCancelled,
      _ => null,
    },
    message: split
        ? sendUnbuildable
        : error.kind == lepic.WalletErrorKind.nothingToConsolidate
        ? nothingToConsolidate
        : error.message,
  );
}

/// The core no longer holds a minimum password length: a new password (create, restore, import,
/// reset, change) of under 8 characters is refused here, before any call to it. Opening takes
/// whatever the wallet was made with.
void _requireNewPassword(String password) {
  if (password.runes.length < 8) {
    throw const WalletError(kind: WalletErrorKind.invalidArgument, message: 'password has fewer than 8 characters');
  }
}

Future<T> _guard<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on lepic.WalletError catch (error) {
    throw mapLepicError(error);
  }
}

/// LEPIC's copy-step event as the app's: copying counts pages; checking holds the bar full
/// while the copy is compared; finished ends it.
StoreMigrationProgress lepicStoreMigrationProgress(lepic.StoreMigrationProgress p) => switch (p.stage) {
  lepic.StoreMigrationStage.copying => StoreMigrationProgress(done: p.done, total: p.total),
  lepic.StoreMigrationStage.checking => StoreMigrationProgress(done: p.total, total: p.total),
  lepic.StoreMigrationStage.finished => StoreMigrationProgress(done: p.total, total: p.total, finished: true),
};

/// How LEPIC found the records at the unlock, as the app's. A fallback's reason (English, for
/// the log only) and a rollback set aside (LEPIC requires the restore scan itself) are logged.
StoreOpenOutcome lepicStoreOpen(lepic.StoreAtRest s) {
  if (s.rollbackSetAside) logWarn('store', 'a plain database made after a downgrade was set aside; a scan from genesis follows');
  if (s.state == lepic.StoreAtRestState.fellBackToPlain) {
    logWarn('store', 'records not encrypted this session: ${redact(s.reason)}');
  }
  return switch (s.state) {
    lepic.StoreAtRestState.encrypted => StoreOpenOutcome.encrypted,
    lepic.StoreAtRestState.migratedNow => StoreOpenOutcome.migratedNow,
    lepic.StoreAtRestState.fellBackToPlain => StoreOpenOutcome.plainFallback,
  };
}

T _guardSync<T>(T Function() call) {
  try {
    return call();
  } on lepic.WalletError catch (error) {
    throw mapLepicError(error);
  }
}

/// [_guard] for a call that reaches the network beyond the node: refused in Node only and Kill
/// switch ([NetGate]) before LEPIC is asked, whatever the caller checked.
Future<T> _netGuard<T>(String what, Future<T> Function() call) async {
  NetGate.check(what);
  return _guard(call);
}

/// [_guard] for a call that reaches only the node in use (no payment): Node only lets it run,
/// Kill switch refuses it.
Future<T> _nodeNetGuard<T>(String what, Future<T> Function() call) async {
  NetGate.checkNode(what);
  return _guard(call);
}

/// [_guardStream] for a stream that reaches the network beyond the node: in Node only and Kill
/// switch only a [NetBlocked] error.
Stream<T> _netStream<T>(String what, Stream<T> Function() make) => NetGate.restricted
    ? Stream.error(NetBlocked(NetGate.mode, what))
    : _guardStream(make());

/// [_netGuard] for a call over classic Epicbox (a send, a resend, a drain): refused by the mode and
/// with the Epicbox switch off ([NetGate.checkEpicbox]).
Future<T> _epicboxGuard<T>(String what, Future<T> Function() call) async {
  NetGate.checkEpicbox(what);
  return _guard(call);
}

/// [_guard] for a call to a mailbox (contacts, epic1 links, in-person answers): refused only by
/// the network mode ([NetGate.checkMailboxes]), never by the Epicbox switch.
Future<T> _mailboxGuard<T>(String what, Future<T> Function() call) async {
  NetGate.checkMailboxes(what);
  return _guard(call);
}

/// [_netStream] for the Epicbox listener.
Stream<T> _epicboxStream<T>(String what, Stream<T> Function() make) {
  try {
    NetGate.checkEpicbox(what);
  } on NetBlocked catch (e) {
    return Stream.error(e);
  }
  return _guardStream(make());
}

/// A Direct send over plain `http` to an internet address is refused while the Tor switch is
/// on ([plainHttpOffNow]): it would go through a Tor exit, which could take the payment
/// (tor_routes.dart, [torStops]). To this device or the local network it goes direct in Normal
/// ([plainHttpGoesDirect]: Tor cannot reach it); Tor only refuses it to anything but this
/// device. `https` and onions go through the wallet's Tor, which LEPIC waits for.
void _torRefusesPlainHttp(String url, String what) {
  if (plainHttpHeldNow(url)) throw PlainHttpOffWithTor(what);
}

Stream<T> _guardStream<T>(Stream<T> stream) => stream.transform(
  StreamTransformer.fromHandlers(
    handleError: (error, stack, sink) => sink.addError(
      error is lepic.WalletError ? mapLepicError(error) : error,
      stack,
    ),
  ),
);

/// Usernet is `Chain.mainnet` to LEPIC: epic-wallet derives mainnet Epicbox addresses there
/// too, and LEPIC's interop chain runs that way.
lepic.Chain _lepicChain(Chain chain) => switch (chain) {
  Chain.mainnet || Chain.usernet => lepic.Chain.mainnet,
  Chain.floonet => lepic.Chain.floonet,
};

WalletSummary _summary(lepic.WalletSummary s) => WalletSummary(
  lastConfirmedHeight: s.lastConfirmedHeight,
  minimumConfirmations: s.minimumConfirmations,
  total: s.total,
  spendable: s.spendable,
  awaitingConfirmation: s.awaitingConfirmation,
  awaitingFinalization: s.awaitingFinalization,
  immature: s.immature,
  locked: s.locked,
  validatedWithNode: s.validatedWithNode,
  skippedPayments: s.skippedPayments.toInt(),
);

lepic.HttpExposure _lepicExposure(HttpExposure e) => switch (e) {
  HttpExposure.localOnly => lepic.HttpExposure.localOnly,
  HttpExposure.internet => lepic.HttpExposure.internet,
};

/// LEPIC's HTTP listener event as the app's.
HttpListenerEvent lepicHttpEvent(
  lepic.HttpListenerEvent e,
) => HttpListenerEvent(
  kind: switch (e.kind) {
    lepic.HttpListenerEventKind.started => HttpListenerEventKind.started,
    lepic.HttpListenerEventKind.portInUse => HttpListenerEventKind.portInUse,
    lepic.HttpListenerEventKind.bindFailed => HttpListenerEventKind.bindFailed,
    lepic.HttpListenerEventKind.received => HttpListenerEventKind.received,
    lepic.HttpListenerEventKind.refused => HttpListenerEventKind.refused,
    lepic.HttpListenerEventKind.stopped => HttpListenerEventKind.stopped,
  },
  port: e.port,
  txId: e.txId,
  amount: e.amount,
  repeated: e.repeated,
  refusal: switch (e.refusal) {
    lepic.HttpRefusal.rejected => HttpRefusal.rejected,
    lepic.HttpRefusal.unavailable => HttpRefusal.unavailable,
    null => null,
  },
);

HttpRefusal? _refusal(lepic.HttpRefusal? r) => switch (r) {
  lepic.HttpRefusal.rejected => HttpRefusal.rejected,
  lepic.HttpRefusal.unavailable => HttpRefusal.unavailable,
  null => null,
};

TorFailure? _torFailure(lepic.TorFailureKind? f) => switch (f) {
  lepic.TorFailureKind.missing => TorFailure.missing,
  lepic.TorFailureKind.start => TorFailure.start,
  lepic.TorFailureKind.network => TorFailure.network,
  lepic.TorFailureKind.clock => TorFailure.clock,
  lepic.TorFailureKind.listener => TorFailure.listener,
  lepic.TorFailureKind.stopped => TorFailure.stopped,
  lepic.TorFailureKind.publish => TorFailure.publish,
  lepic.TorFailureKind.keys => TorFailure.keys,
  null => null,
};

/// LEPIC's tor event as the app's.
TorEvent lepicTorEvent(lepic.TorEvent e) => TorEvent(
  kind: switch (e.kind) {
    lepic.TorEventKind.starting => TorEventKind.starting,
    lepic.TorEventKind.bootstrapped => TorEventKind.bootstrapped,
    lepic.TorEventKind.publishing => TorEventKind.publishing,
    lepic.TorEventKind.ready => TorEventKind.ready,
    lepic.TorEventKind.failed => TorEventKind.failed,
    lepic.TorEventKind.sending => TorEventKind.sending,
    lepic.TorEventKind.received => TorEventKind.received,
    lepic.TorEventKind.refused => TorEventKind.refused,
    lepic.TorEventKind.stopped => TorEventKind.stopped,
  },
  progress: e.progress,
  onion: e.onion,
  failure: _torFailure(e.failure),
  txId: e.txId,
  amount: e.amount,
  repeated: e.repeated,
  refusal: _refusal(e.refusal),
  socksPort: e.socksPort,
);

/// LEPIC's listener event as the app's. `repeated` stays apart from `received`: it is a slate
/// answered before, not a new payment.
ListenerEvent lepicListenerEvent(lepic.ListenerEvent e) {
  final kind = switch (e.kind) {
    lepic.ListenerEventKind.connected => ListenerEventKind.connected,
    lepic.ListenerEventKind.disconnected => ListenerEventKind.disconnected,
    lepic.ListenerEventKind.received => ListenerEventKind.received,
    lepic.ListenerEventKind.repeated => ListenerEventKind.repeated,
    lepic.ListenerEventKind.finalized => ListenerEventKind.finalized,
    lepic.ListenerEventKind.error => ListenerEventKind.error,
    lepic.ListenerEventKind.stopped => ListenerEventKind.stopped,
    lepic.ListenerEventKind.paused => ListenerEventKind.paused,
  };
  return ListenerEvent(
    kind: kind,
    txId: e.txId,
    message: e.message,
    reason: e.reason,
    retryInMs: e.retryInMs?.toInt(),
  );
}

/// The app's send options as LEPIC's. Strategy All spends every output, a consolidating
/// send, so its change is always one output, whatever count it was given.
/// [exclude]: commitments no coin selection may take (coins another linked device holds). The
/// slate id and the most fee are the approval's; [maxFee] alone is for a payment under the asker's id.
lepic.SendOptions lepicSendOptions(SendOptions o, {Set<String> exclude = const {}, BigInt? maxFee}) => lepic.SendOptions(
  strategy: switch (o.strategy) {
    SelectionStrategy.smallest => lepic.SelectionStrategy.smallest,
    SelectionStrategy.all => lepic.SelectionStrategy.all,
  },
  changeOutputs: o.strategy == SelectionStrategy.all ? 1 : o.changeOutputs,
  excludeOutputs: exclude.isEmpty ? const [] : [...exclude],
  slateId: o.approval?.slateId,
  maxFee: maxFee ?? o.approval?.maxFee,
);

FeeEstimate lepicFeeEstimate(lepic.FeeEstimate e) => FeeEstimate(
  amount: e.amount,
  fee: e.fee,
  inputCount: e.inputCount,
  change: e.change,
  locked: e.locked,
  changeOutputs: e.changeOutputs,
);

WalletOutput lepicWalletOutput(lepic.WalletOutput o) => WalletOutput(
  commitment: o.commitment,
  value: o.value,
  status: switch (o.status) {
    lepic.OutputStatus.unconfirmed => WalletOutputStatus.unconfirmed,
    lepic.OutputStatus.unspent => WalletOutputStatus.unspent,
    lepic.OutputStatus.locked => WalletOutputStatus.locked,
    lepic.OutputStatus.spent => WalletOutputStatus.spent,
  },
  category: switch (o.category) {
    null => null,
    lepic.OutputCategory.spendable => OutputCategory.spendable,
    lepic.OutputCategory.awaitingConfirmation =>
      OutputCategory.awaitingConfirmation,
    lepic.OutputCategory.awaitingFinalization =>
      OutputCategory.awaitingFinalization,
    lepic.OutputCategory.immature => OutputCategory.immature,
    lepic.OutputCategory.locked => OutputCategory.locked,
    lepic.OutputCategory.unpaidInvoice => OutputCategory.unpaidInvoice,
  },
  isCoinbase: o.isCoinbase,
  height: o.height,
  lockHeight: o.lockHeight,
  mmrIndex: o.mmrIndex,
  confirmations: o.confirmations,
  txId: o.txId,
);

SelfSentTx lepicSelfSentTx(lepic.SelfSentTx t) => SelfSentTx(
  txId: t.txId,
  receivedTxId: t.receivedTxId,
  amount: t.amount,
  fee: t.fee,
  inputCount: t.inputCount,
  outputCount: t.outputCount,
);

/// LEPIC's answer to a received slate as the app's, keeping whether it was a repeat.
ReceivedSlate lepicReceivedSlate(lepic.ReceivedSlate s) => ReceivedSlate(
  slateId: s.slateId,
  json: s.json,
  repeated: s.repeated,
  format: lepicSlateFormat(s.format),
);

/// LEPIC's slate format as the app's.
SlateFormat lepicSlateFormat(lepic.SlateWire f) => switch (f) {
  lepic.SlateWire.legacy => SlateFormat.legacy,
  lepic.SlateWire.native => SlateFormat.native,
};

/// LEPIC's slate messages as the app's.
List<SlateMessage> lepicMessages(List<lepic.SlateMessage> messages) => [
  for (final m in messages)
    SlateMessage(
      role: switch (m.role) {
        lepic.SlateRole.sender => SlateRole.sender,
        lepic.SlateRole.receiver => SlateRole.receiver,
      },
      text: m.text,
    ),
];

/// LEPIC's recovery of a send as the app's. [running]: its post is under way. LEPIC stores it as
/// uncertain until the node answered, which is no outcome yet.
TxRecovery? lepicRecovery(lepic.TransactionRecovery? r, {bool running = false}) => r == null
    ? null
    : TxRecovery(
        state: switch (r.state) {
          lepic.RecoveryState.uncertain => running ? RecoveryState.posting : RecoveryState.uncertain,
          lepic.RecoveryState.posted => RecoveryState.posted,
          lepic.RecoveryState.confirming => RecoveryState.confirming,
          lepic.RecoveryState.done => RecoveryState.done,
          lepic.RecoveryState.failed => RecoveryState.failed,
        },
        confirmations: r.confirmations.toInt(),
        needed: r.needed.toInt(),
        fee: r.fee,
        error: r.error,
        sentTxId: r.sentTxId,
        receivedTxId: r.receivedTxId,
      );

/// A message as LEPIC takes it: trimmed, and none when blank.
String? _message(String? text) {
  final t = text?.trim() ?? '';
  return t.isEmpty ? null : t;
}

/// LEPIC's reading of a slate. A finalized S3 reads as an answer and a finalized I3 as a
/// request's answer, which finalizing refuses with LEPIC's own error.
SlateInfo lepicSlateInfo(lepic.SlateInfo info) => SlateInfo(
  slateId: info.slateId,
  amount: info.amount,
  fee: info.fee,
  stage: lepicSlateStage(info.stage),
  messages: lepicMessages(info.messages),
);

/// A contact's waiting invoice as the app's (RFC 11): no address, the contact's pairing, its
/// reference and the issuer's message, which LEPIC passes only when its signature verifies.
PendingInvoice lepicContactInvoice(lepic.ContactInvoiceView i) {
  final received = DateTime.fromMillisecondsSinceEpoch(i.receivedAtMs.toInt());
  final expires = i.expires;
  return PendingInvoice(
    slateId: i.slateId,
    senderAddress: '',
    amount: i.amount,
    receivedAt: received,
    expiresAt: expires == null ? received.add(invoiceExpiry) : DateTime.fromMillisecondsSinceEpoch(expires.toInt() * 1000),
    pairingId: i.contactId,
    reference: i.reference,
    message: i.message,
  );
}

/// The invoice event in a LEPIC wallet event, or null for any other event and for the
/// issuer's side (`invoiceFinalized`, `invoiceDeclined`, an expired invoice this wallet
/// issued), which the app, a payer only, does not show. The app's own `declined` comes from
/// [LepicWalletSession.declineInvoice].
InvoiceEvent? lepicInvoiceEvent(lepic.WalletEvent e) {
  if (e.kind == lepic.WalletEventKind.recoveryChanged) {
    return const InvoiceEvent(kind: InvoiceEventKind.recoveryChanged, slateId: '');
  }
  final slateId = e.slateId;
  if (slateId == null) return null;
  final kind = switch (e.kind) {
    lepic.WalletEventKind.invoicePosted => InvoiceEventKind.posted,
    lepic.WalletEventKind.invoiceWithdrawn => InvoiceEventKind.withdrawn,
    lepic.WalletEventKind.invoiceExpired when e.txId == null =>
      InvoiceEventKind.expired,
    // Unverified: only ever a notice (another install on this phrase may own the slate).
    lepic.WalletEventKind.unknownSlate when e.slateStage == 'I2' =>
      InvoiceEventKind.unknownInvoicePayment,
    lepic.WalletEventKind.unknownSlate => InvoiceEventKind.unknownSendAnswer,
    lepic.WalletEventKind.unknownSlateRefused => InvoiceEventKind.unknownAnswerRefused,
    lepic.WalletEventKind.receiveSuperseded => InvoiceEventKind.receiveSuperseded,
    // An ordinary Epicbox payment's sender reports it posted: advisory, LEPIC checked who.
    lepic.WalletEventKind.paymentPosted => InvoiceEventKind.paymentPosted,
    // The sender of a payment this wallet answered reports it cancelled: LEPIC checked who and
    // cancelled nothing; the app releases it (sender_cancel.dart).
    lepic.WalletEventKind.paymentCancelled => InvoiceEventKind.paymentCancelled,
    // The receiver of a send this wallet made refused it unanswered: LEPIC erased the send.
    lepic.WalletEventKind.paymentDeclined => InvoiceEventKind.paymentDeclined,
    lepic.WalletEventKind.deliveryChanged => InvoiceEventKind.deliveryChanged,
    // A new payment to this wallet refused at a limit on waiting receipts: advisory.
    lepic.WalletEventKind.paymentRefused => InvoiceEventKind.paymentRefused,
    _ => null,
  };
  if (kind == null) return null;
  return InvoiceEvent(
    kind: kind,
    slateId: slateId,
    kernelExcess:
        kind == InvoiceEventKind.posted || kind == InvoiceEventKind.paymentPosted
        ? e.kernelExcess
        : null,
    receiptCap: kind != InvoiceEventKind.paymentRefused
        ? null
        : switch (e.receiptCap) {
            lepic.ReceiptCap.perSender => ReceiptCap.perSender,
            lepic.ReceiptCap.total => ReceiptCap.total,
            null => null,
          },
    sender: kind == InvoiceEventKind.paymentRefused ? e.sender : null,
    declinedNote: kind == InvoiceEventKind.paymentDeclined ? e.declinedNote : null,
  );
}

/// The issuer's side of a LEPIC wallet event: the state an invoice this wallet issued moved
/// to, or null for any other event. `invoiceExpired` is the issuer's only with a `txId`
/// (LEPIC cancelled it); without one it was a waiting invoice to pay.
({String slateId, IssuedInvoiceState state})? lepicIssuerEvent(
  lepic.WalletEvent e,
) {
  final slateId = e.slateId;
  if (slateId == null) return null;
  final state = switch (e.kind) {
    lepic.WalletEventKind.invoiceFinalized => IssuedInvoiceState.paid,
    lepic.WalletEventKind.invoiceDeclined => IssuedInvoiceState.declined,
    lepic.WalletEventKind.invoiceExpired when e.txId != null =>
      IssuedInvoiceState.expired,
    _ => null,
  };
  return state == null ? null : (slateId: slateId, state: state);
}

/// The local transaction id in a history key this service made (`l:<id>`).
int lepicTxId(String key) {
  final id = key.startsWith('l:') ? int.tryParse(key.substring(2)) : null;
  if (id == null) {
    throw WalletError(
      kind: WalletErrorKind.invalidArgument,
      message: 'not a LEPIC transaction key: $key',
    );
  }
  return id;
}

/// The transports whose undelivered sends LEPIC marks itself: Epicbox, HTTP and Tor.
const resendTransports = {'epicbox', 'http', 'tor'};

/// What LEPIC is given when the Node list is empty (`[node] servers = []`): it opens a wallet
/// only with a node address, so it gets one that never answers (an RFC 2606 `.invalid` name
/// never resolves). The app keeps the empty address, so its screens say no node is set, and
/// nothing connects until a node is added.
const noNodeUrl = 'https://no-node.invalid';

/// The same for an empty Epicbox list (`[epicbox] servers = []`): LEPIC gets a server that never
/// answers rather than none, so the wallet still has its address key (the `.wfeh` files are
/// matched by it) and a server added later moves the open wallet onto it like any other
/// change. The app keeps the empty name and shows no address.
const noEpicboxDomain = 'epicbox.invalid';

/// The core's refusal to finish or post [e] past its cutoff, said for a payment that is signed
/// already. Null when [e] is not: its answer came too late, and the core cancelled it.
WalletError? pastLimitError(TxEntry e) {
  if (e.signedUnmined) return const WalletError(kind: WalletErrorKind.signedPastLimit, message: 'a signed payment past its cutoff');
  if (e.status != TxStatus.awaitingConfirmation) return null;
  return const WalletError(kind: WalletErrorKind.requestPastLimit, message: 'a paid request past its cutoff');
}

/// A LEPIC transaction as a history row. Keys are `l:<tx id>` ([lepicTxId]) until the merge
/// gives the stable one: a row a scan restored is then known by its output's commitment, which
/// a restore finds again while the id changes. Notes, labels, contacts and imported rows are
/// the app's, so `note` and `label` stay empty here; `messages` are the slate's, which
/// LEPIC verified.
///
/// [sending]: a send of [d] runs right now, so what LEPIC says of its delivery is not final.
/// [posting]: [d] is finalized and its post may still be under way ([TxEntry.posting]).
/// [recovering]: Recover coins of [d] runs right now ([lepicRecovery]).
TxEntry lepicTxEntry(lepic.TransactionDetails d, {bool sending = false, bool posting = false, bool recovering = false, String? pairingId}) {
  final outgoing = d.direction == lepic.TxDirection.outgoing;
  final ended =
      d.status == lepic.TxStatus.cancelled ||
      d.status == lepic.TxStatus.expired;
  final status = switch (d.status) {
    lepic.TxStatus.sent => TxStatus.awaitingRecipient,
    lepic.TxStatus.received ||
    lepic.TxStatus.finalized ||
    lepic.TxStatus.posted => TxStatus.awaitingConfirmation,
    lepic.TxStatus.confirmed => TxStatus.confirmed,
    lepic.TxStatus.cancelled || lepic.TxStatus.expired => TxStatus.cancelled,
  };
  final createdAt = d.createdAtMs ~/ 1000;
  final confirmedAt = d.confirmedAtMs == null ? null : d.confirmedAtMs! ~/ 1000;
  final imported = d.imported;
  // Posted by the core's word, with no answer of the node on record.
  final unchecked = d.status == lepic.TxStatus.posted && d.post == null && imported == null;
  // An output a scan found with no record; also one the old wallet's own scan found, which it
  // knew no more about.
  final foundByScan =
      d.origin == lepic.TxOrigin.foundByScan ||
      (imported != null &&
          imported.kind == lepic.ImportedTxKind.received &&
          d.slateId == null);
  // A block reward: one this wallet built for a mining node, one a scan found on the chain (a
  // linked phone learns of the desktop's rewards this way) or one the old wallet imported. It
  // is this wallet's own however it came: never a row the user explains (restored).
  final coinbase = d.coinbase || imported?.kind == lepic.ImportedTxKind.coinbase;
  return TxEntry(
    key: 'l:${d.txId}',
    id: d.txId,
    slateId: d.slateId,
    kind: coinbase
        ? TxKind.coinbase
        : switch ((outgoing, ended)) {
            (true, false) => TxKind.sent,
            (true, true) => TxKind.sentCancelled,
            (false, false) => TxKind.received,
            (false, true) => TxKind.receivedCancelled,
          },
    status: status,
    source: foundByScan && !coinbase ? TxSource.restored : TxSource.wallet,
    createdAtUnix: createdAt,
    // A row keeps the time it started, so the list does not move when a block takes it. One the
    // chain alone told of has no start of its own: its block's time.
    timeUnix: foundByScan || coinbase || d.origin == lepic.TxOrigin.otherWallet ? confirmedAt ?? createdAt : createdAt,
    confirmed: status == TxStatus.confirmed,
    blockHeight: d.confirmedHeight,
    blockTimeUnix: confirmedAt,
    amountCredited: d.amountCredited,
    amountDebited: d.amountDebited,
    fee: d.fee,
    numInputs: imported?.inputCount ?? 0,
    numOutputs: imported?.outputCount ?? 0,
    kernelExcess: d.kernelExcess,
    outputCommits: d.outputCommits,
    // A row for coins another wallet on this phrase spent or received: confirmed, no fee, no
    // counterparty; the direction picks sent or received.
    origin: d.origin == lepic.TxOrigin.otherWallet ? TxOrigin.otherWallet : TxOrigin.thisWallet,
    spentCommits: d.spentCommits,
    unverified: d.unverified,
    counterparty: d.counterparty,
    transport: d.transport,
    messages: lepicMessages(d.messages),
    // A signed payment's last block is the one the core stops posting it at; the slate may set none.
    ttlCutoffHeight: d.postCutoffHeight ?? d.ttlCutoffHeight,
    cancellable:
        d.status == lepic.TxStatus.sent || d.status == lepic.TxStatus.received,
    // Finished, and the node did not take it or no longer has it: a post again is the user's.
    // While its first post may still be under way it is posting instead, never "Not on the
    // network".
    repostable: switch (d.status) {
      lepic.TxStatus.finalized => !posting,
      lepic.TxStatus.posted => switch (d.post?.answer) {
        null || lepic.NodePostAnswer.accepted || lepic.NodePostAnswer.alreadyOnChain => false,
        _ => true,
      },
      _ => false,
    },
    posting: unchecked || d.status == lepic.TxStatus.finalized && posting,
    // LEPIC also says undelivered during the first attempt of a send still running: not then.
    // A payment to a contact or an epic1 address has its delivery instead; a file has neither.
    undelivered:
        !sending &&
        outgoing &&
        d.status == lepic.TxStatus.sent &&
        ((d.undelivered && resendTransports.contains(d.transport)) ||
            (d.flow == lepic.TxFlow.payment &&
                (d.delivery?.state == lepic.DeliveryState.queued || d.delivery?.state == lepic.DeliveryState.failed))),
    recoverable: d.recoverable,
    recovery: lepicRecovery(d.recovery, running: recovering),
    relayCancellable: d.relayCancellable,
    needsSpendBack: d.needsSpendBack,
    cancelReason: d.cancelledReason != null
        ? switch (d.cancelledReason!) {
            lepic.CancelledReason.recovered => CancelReason.recovered,
            lepic.CancelledReason.spentElsewhere => CancelReason.spentElsewhere,
          }
        : d.status == lepic.TxStatus.expired
        ? switch (d.expiredReason) {
            lepic.ExpiredReason.notMined => CancelReason.expiryNotMined,
            lepic.ExpiredReason.rejectedByNode => CancelReason.expiryRefused,
            lepic.ExpiredReason.inputsReorged => CancelReason.expiryReorged,
            // An orphaned block reward: no reason of its own here yet.
            lepic.ExpiredReason.noAnswer || lepic.ExpiredReason.orphaned || null => CancelReason.expiry,
          }
        : null,
    statusDetail: imported == null ? null : importedDetail(d, imported),
    flow: switch (d.flow) {
      lepic.TxFlow.payment => TxFlow.payment,
      lepic.TxFlow.invoice => TxFlow.invoice,
    },
    foundDuring: switch (d.found?.during) {
      lepic.FoundDuring.restore => TxFoundDuring.restore,
      lepic.FoundDuring.rescan => TxFoundDuring.rescan,
      null => null,
    },
    chainReplaced: switch (d.chainReplaced) {
      lepic.ChainReplaced.inputsReplaced => TxChainReplaced.inputsReplaced,
      lepic.ChainReplaced.reopened => TxChainReplaced.reopened,
      lepic.ChainReplaced.recent => TxChainReplaced.recent,
      null => null,
    },
    datedByBlock: d.found?.datedByBlock ?? true,
    senderReportedPostedAtUnix: d.senderReportedPostedAtMs == null
        ? null
        : d.senderReportedPostedAtMs! ~/ 1000,
    senderReportedCancelledAtUnix: d.senderReportedCancelledAtMs == null
        ? null
        : d.senderReportedCancelledAtMs! ~/ 1000,
    receiverDeclinedAtUnix: d.receiverDeclinedAtMs == null
        ? null
        : d.receiverDeclinedAtMs! ~/ 1000,
    receiverDeclinedNote: d.receiverDeclinedNote,
    unansweredAtUnix: d.unansweredAtMs == null ? null : d.unansweredAtMs! ~/ 1000,
    pairingId: pairingId,
    // A payment that came to this wallet's epic1 address: a link's payment unless the history
    // file says it was taken in person (the merge prefers that mark).
    epic1Via: !outgoing && d.receivedAtEpic1 ? Epic1Via.link : null,
    delivery: switch (d.delivery?.state) {
      // The other side answered: a later resend that fails says nothing about this payment.
      != null when const {lepic.TxStatus.finalized, lepic.TxStatus.posted, lepic.TxStatus.confirmed}.contains(d.status) => TxDelivery.sent,
      lepic.DeliveryState.queued || lepic.DeliveryState.uncertain || lepic.DeliveryState.failed when sending => TxDelivery.sending,
      lepic.DeliveryState.queued => TxDelivery.waiting,
      lepic.DeliveryState.sent => TxDelivery.sent,
      lepic.DeliveryState.uncertain => TxDelivery.uncertain,
      lepic.DeliveryState.failed => TxDelivery.failed,
      null => null,
    },
    nodePost: switch (d.post) {
      final p? => (
        attempts: p.attempts,
        // The core counts a full pool as not reached and a dropped payment as accepted.
        last: switch (p.lastOutcome) {
          _ when p.answer == lepic.NodePostAnswer.overCapacity => NodePostResult.refused,
          _ when p.answer == lepic.NodePostAnswer.dropped => NodePostResult.dropped,
          lepic.NodePostOutcome.accepted => NodePostResult.accepted,
          lepic.NodePostOutcome.refused => NodePostResult.refused,
          lepic.NodePostOutcome.unreachable => NodePostResult.unreachable,
        },
        answer: nodePostAnswerOf(p.answer),
        reason: p.lastError,
        lastAtUnix: p.lastAttemptAtMs ~/ 1000,
        accepted: p.acceptedOnce,
      ),
      null => unchecked ? uncheckedPost : null,
    },
  );
}

/// LEPIC's class of the node's answer to a post as the app's.
NodePostAnswer nodePostAnswerOf(lepic.NodePostAnswer a) => switch (a) {
  lepic.NodePostAnswer.accepted => NodePostAnswer.accepted,
  lepic.NodePostAnswer.alreadyOnChain => NodePostAnswer.alreadyOnChain,
  lepic.NodePostAnswer.spentInputs => NodePostAnswer.spentInputs,
  lepic.NodePostAnswer.overCapacity => NodePostAnswer.overCapacity,
  lepic.NodePostAnswer.chainUnread => NodePostAnswer.chainUnread,
  lepic.NodePostAnswer.refused => NodePostAnswer.refused,
  lepic.NodePostAnswer.unreachable => NodePostAnswer.unreachable,
  lepic.NodePostAnswer.dropped => NodePostAnswer.dropped,
};

/// Where an imported transaction came from and how the blockchain judged it, in words.
String importedDetail(lepic.TransactionDetails d, lepic.ImportedTx imported) {
  final open =
      d.status == lepic.TxStatus.sent ||
      d.status == lepic.TxStatus.received ||
      d.status == lepic.TxStatus.finalized ||
      d.status == lepic.TxStatus.posted;
  return switch (imported.check) {
    lepic.ChainCheck.cancelledButOnChain => 'The older wallet had cancelled this, but the blockchain has it, so the funds count.',
    lepic.ChainCheck.unspentNotOnChain =>
      'The older wallet showed these funds as unspent, but the blockchain does not have them, '
          'so they are not in the balance.',
    _ when open =>
      'Started in the older wallet and not finished there. Finish or cancel it in the older '
          'wallet; cancelling it here only hides it.',
    _ =>
      'Imported from the older wallet, where it was transaction ${imported.sourceId}.',
  };
}

/// Prefixes every key, so each wallet's LEPIC vault stays apart from the app's other secrets.
class _PrefixedStore implements lepic.SecretStore {
  _PrefixedStore(this._inner, this._prefix);

  final SecretStore _inner;
  final String _prefix;

  @override
  Future<String?> read(String key) => _inner.read('$_prefix$key');

  @override
  Future<void> write(String key, String value) =>
      _inner.write('$_prefix$key', value);

  @override
  Future<void> delete(String key) => _inner.delete('$_prefix$key');
}

/// [_inner], noting the last [KeyWrapUnavailable] one of its calls threw: LEPIC turns any store
/// failure into its own error, which no longer says that the Keystore refused.
class _RefusalWatch implements lepic.SecretStore {
  _RefusalWatch(this._inner);

  final lepic.SecretStore _inner;
  KeyWrapUnavailable? refused;

  Future<T> _watch<T>(Future<T> call) async {
    try {
      return await call;
    } on KeyWrapUnavailable catch (error) {
      refused = error;
      rethrow;
    }
  }

  @override
  Future<String?> read(String key) => _watch(_inner.read(key));

  @override
  Future<void> write(String key, String value) => _watch(_inner.write(key, value));

  @override
  Future<void> delete(String key) => _watch(_inner.delete(key));
}

class LepicWalletService implements WalletService {
  /// [runtime] is called once, on first use; tests pass a `MockChain` runtime.
  ///
  /// With [oneWalletPerChain] (the app on a device), a chain's store keys stay the same when
  /// its data directory moves ([_storePrefix]). Tests keep several wallets of one chain in one
  /// store, so theirs follow the directory.
  LepicWalletService({
    required this._secrets,
    lepic.LepicRuntime Function()? runtime,
    this.oneWalletPerChain = false,
    this.contactsDir,
    this.keyWrap,
  }) : _makeRuntime = runtime ?? _defaultRuntime;

  final SecretStore _secrets;
  final bool oneWalletPerChain;

  /// Seals each wallet's PIN key and failure count with the phone's secure hardware
  /// ([HardwarePinStore]); null keeps them plain in [_secrets] (desktop, tests).
  final KeyWrap? keyWrap;

  /// The app data folder holding the address book every wallet of a network shares
  /// (`contact_store.dart`, [contactsDirOf]); null keeps each wallet's contacts in its own
  /// archive (tests).
  final Future<String> Function()? contactsDir;

  /// The prefix pinned for each chain, once read.
  final Map<Chain, String> _pinnedPrefixes = {};
  final lepic.LepicRuntime Function() _makeRuntime;
  lepic.LepicRuntime? _runtimeValue;

  /// Chain of the last wallet config seen, for [validateEpicboxAddress] and [inspectSlate],
  /// which the interface asks without one.
  Chain _chain = Chain.mainnet;

  /// One runtime for every service built without `runtime:`: tests that make several services
  /// share LEPIC's pool and log stream. The phone builds one service.
  static lepic.LepicRuntime? _shared;

  static lepic.LepicRuntime _defaultRuntime() => _shared ??= _newRuntime();

  static lepic.LepicRuntime _newRuntime() {
    // LEPIC has no level setter: Detailed logging reaches it when the runtime starts.
    final runtime = lepic.LepicRuntime(
      logLevel: AppLog.detailed ? lepic.LogLevel.debug : lepic.LogLevel.info,
    );
    // The stream's error reaches the zone instead; onError covers a future pin.
    runtime.logs().listen(
      logLepicEntry,
      onError: (Object error) => logWarn('lepic', 'log stream ended: $error'),
    );
    if (AppLog.ringDir case final dir?) unawaited(_openLogRing(runtime, dir));
    return runtime;
  }

  /// Opens LEPIC's log ring in [dir], the folder `startLogging` named, and from then on sends
  /// the app's own lines there too ([AppLog.ring]), so the ring a report attaches holds both,
  /// redacted at the source. Tests name none.
  static Future<void> _openLogRing(lepic.LepicRuntime runtime, String dir) async {
    try {
      await runtime.openLogRing(dir: dir, maxBytes: BigInt.from(logRingBytes));
      AppLog.ring = (level, tag, message) => runtime.logMessage(
        level: switch (level) {
          LogLevel.error => lepic.LogLevel.error,
          LogLevel.warn => lepic.LogLevel.warn,
          LogLevel.info => lepic.LogLevel.info,
          LogLevel.debug => lepic.LogLevel.debug,
        },
        tag: tag,
        message: message,
      );
    } on Object catch (error) {
      logWarn('log', 'no log ring: ${error is lepic.WalletError ? error.kind.name : error.runtimeType}');
    }
  }

  lepic.LepicRuntime get _runtime => _runtimeValue ??= _withMigration(_makeRuntime());

  /// The copy step of the first open after the update that encrypts the records, from LEPIC's
  /// `storeMigrationProgress` ([_withMigration]). Most opens copy nothing and send nothing.
  final StreamController<StoreMigrationProgress> _storeMigration = StreamController<StoreMigrationProgress>.broadcast();

  @override
  Stream<StoreMigrationProgress> get storeMigrationProgress {
    // Subscribed before the open that copies: the screens listen, then open.
    _runtime;
    return _storeMigration.stream;
  }

  /// The copy-step events of every runtime, by runtime: LEPIC keeps one subscriber per runtime
  /// (a new one replaces the old), and services built without `runtime:` share one.
  static final Expando<Stream<StoreMigrationProgress>> _migrationOf = Expando('store migration');

  /// [runtime], with its copy-step events subscribed once, before any open, and passed on to
  /// [storeMigrationProgress].
  lepic.LepicRuntime _withMigration(lepic.LepicRuntime runtime) {
    try {
      final events = _migrationOf[runtime] ??= runtime.storeMigrationProgress().map(lepicStoreMigrationProgress).asBroadcastStream();
      events.listen(
        _storeMigration.add,
        onError: (Object error) => logWarn('store', 'copy progress ended: ${error is lepic.WalletError ? error.kind.name : error.runtimeType}'),
      );
    } on Object catch (error) {
      // A runtime with no copy events (a test double): the opens report none.
      logWarn('store', 'no copy progress: ${error.runtimeType}');
    }
    return runtime;
  }

  /// LEPIC keeps its database in a subdirectory, so it never meets epic-wallet's `wallet_data/`
  /// or the app's `wfe_meta.json` beside it.
  Future<lepic.WalletConfig> _config(WalletConfig config) {
    _chain = config.chain;
    final dir = Directory('${config.dataDir}${Platform.pathSeparator}lepic')
      ..createSync(recursive: true);
    return _lepicConfig(config, dir.path);
  }

  /// Whether the Tor switch is on for [config]'s wallet, asked before its session opens. LEPIC
  /// then waits for tor from the first connection (`WalletConfig.torWanted`), so a tor that
  /// never starts (no tor bundle) blocks the node, Epicbox and Direct sends instead of letting
  /// them go directly. Each app's main sets it; without it (tests, the web) no tor is wanted.
  static Future<bool> Function(WalletConfig config)? torWantedFor;

  /// What LEPIC is given for [config] (tests).
  @visibleForTesting
  static Future<lepic.WalletConfig> lepicConfigOf(WalletConfig config) => _lepicConfig(config, config.dataDir);

  /// A plain-http node on the local network goes to LEPIC through a loopback relay
  /// ([lanNodeUrl]): LEPIC refuses plain http to anything but loopback. The onion routes are
  /// the settings file's TLS ones ([settingsOnionRoutes]) from the first connection; the app
  /// replaces them later with [WalletSession.setOnionRoutes] (the signed list).
  static Future<lepic.WalletConfig> _lepicConfig(WalletConfig config, String dataDir) async =>
      lepic.WalletConfig(
        policy: hostPolicyOf(appConfig),
        dataDir: dataDir,
        chain: _lepicChain(config.chain),
        nodeUrl: config.nodeUrl.trim().isEmpty ? noNodeUrl : await lanNodeUrl(config.nodeUrl),
        nodeApiSecret: config.nodeApiSecret,
        epicboxDomain: config.epicboxDomain.trim().isEmpty ? noEpicboxDomain : config.epicboxDomain,
        epicboxPort: config.epicboxPort,
        onionRoutes: [
          for (final r in settingsOnionRoutes())
            lepic.OnionRoute(host: r.host, port: r.port, onion: r.onion, onionPort: r.onionPort),
        ],
        tuning: netTuningOf(appConfig),
        offline: config.offline,
        // Kill switch runs no tor, and the build without Tor has none.
        torWanted: torBuilt && !config.offline && await (torWantedFor?.call(config) ?? Future.value(false)),
        hostFeatures: appHostFeatures,
        profile: 0,
        // The app claims no domain; a service's wallet (the CLI) does.
        domain: null,
      );

  /// The host's policy for the wallet core: how long a contact's message that fails to apply is
  /// held, from `[contacts]` of `app-config.toml`. Fields not set here keep the core's default.
  static lepic.HostPolicy hostPolicyOf(AppConfig c) => lepic.HostPolicy(
    contactHoldAttempts: c.number('contacts.hold_attempts'),
    contactHoldPatienceS: BigInt.from(c.number('contacts.hold_patience_s')),
    listenerHeldRounds: c.number('epicbox.listener_held_rounds'),
    listenerChallengeRounds: c.number('epicbox.listener_challenge_rounds'),
    quarantineMaxBytes: BigInt.from(c.number('contacts.quarantine_max_bytes')),
    earlyNoticeMaxCount: c.number('notices.early_notice_max_count'),
    earlyNoticeMaxAgeS: BigInt.from(c.number('notices.early_notice_max_age_s')),
  );

  /// The wallet core's timeouts, retries and limits: `[node]`, `[epicbox]`, `[http]` and `[tor]`
  /// of `app-config.toml`, under the same names (LEPIC's ADR 0030).
  static lepic.NetTuning netTuningOf(AppConfig c) => lepic.NetTuning(
    node: lepic.NodeTuning(
      connectTimeoutS: c.number('node.connect_timeout_s'),
      requestTimeoutS: c.number('node.request_timeout_s'),
      idleTimeoutS: c.number('node.idle_timeout_s'),
      retryAttempts: c.number('node.retry_attempts'),
      retryBackoffMinMs: c.number('node.retry_backoff_min_ms'),
      retryBackoffMaxMs: c.number('node.retry_backoff_max_ms'),
      outputsPerRequest: c.number('node.outputs_per_request'),
      concurrentRequests: c.number('node.concurrent_requests'),
    ),
    epicbox: lepic.EpicboxTuning(
      connectTimeoutS: c.number('epicbox.connect_timeout_s'),
      responseTimeoutS: c.number('epicbox.response_timeout_s'),
      pingIntervalS: c.number('epicbox.ping_interval_s'),
      reconnectMinS: c.number('epicbox.reconnect_min_s'),
      reconnectMaxS: c.number('epicbox.reconnect_max_s'),
      drainTimeoutS: c.number('epicbox.drain_timeout_s'),
      torConnectTimeoutS: c.number('epicbox.tor_connect_timeout_s'),
      onionDiscoveryTimeoutS: c.number('epicbox.onion_discovery_timeout_s'),
      onionDiscoveryRetryS: c.number('epicbox.onion_discovery_retry_s'),
      collectEveryS: c.number('epicbox.collect_every_s'),
    ),
    http: lepic.HttpTuning(
      headerTimeoutS: c.number('http.header_timeout_s'),
      bodyTimeoutS: c.number('http.body_timeout_s'),
      requestTimeoutS: c.number('http.request_timeout_s'),
      answerTimeoutS: c.number('http.answer_timeout_s'),
      maxConnections: c.number('http.max_connections'),
      maxConnectionsPerAddress: c.number('http.max_connections_per_address'),
      requestsPerMinute: c.number('http.requests_per_minute'),
      receivesPerMinute: c.number('http.receives_per_minute'),
      sendConnectTimeoutS: c.number('http.send_connect_timeout_s'),
      sendRequestTimeoutS: c.number('http.send_request_timeout_s'),
    ),
    tor: lepic.TorTuning(
      bootstrapTimeoutS: c.number('tor.bootstrap_timeout_s'),
      coldBootstrapTimeoutS: c.number('tor.cold_bootstrap_timeout_s'),
      stallTimeoutS: c.number('tor.stall_timeout_s'),
      coldStallTimeoutS: c.number('tor.cold_stall_timeout_s'),
      publishTimeoutS: c.number('tor.publish_timeout_s'),
      connectTimeoutS: c.number('tor.connect_timeout_s'),
      requestTimeoutS: c.number('tor.request_timeout_s'),
    ),
  );

  /// The settings file's onion routes LEPIC takes: TLS ones only (the connection still checks
  /// the host's certificate). None before the settings are open (a bare core check).
  static List<OnionRoute> settingsOnionRoutes() => [
    if (hostSettingsLoaded)
      for (final r in hostSettings.torOnions)
        if (r.tls) r,
  ];

  /// `<anything>/wallets/<32 hex>/<chain>`, the folder of a registry wallet.
  static final RegExp _registryFolder = RegExp(
    r'[\\/]wallets[\\/][0-9a-f]{32}[\\/](mainnet|floonet|usernet)[\\/]?$',
  );

  /// The prefix of the wallet's LEPIC entries in the app's store.
  ///
  /// It used to name the absolute data directory, which moves with an app container or a
  /// profile. With [oneWalletPerChain] the prefix is pinned once per chain under
  /// [storePrefixKey]: a wallet created before pinning keeps the path prefix its entries
  /// already have, and a new wallet gets a random id. Nothing is copied or deleted. Until a
  /// prefix is pinned, everything but [creating] uses the path prefix. A registry wallet
  /// ([WalletConfig.walletId], other than `legacy-…`) skips all that: its prefix is
  /// `lepic:<chain>:id-<walletId>:`.
  Future<String> _storePrefix(
    WalletConfig config, {
    bool creating = false,
  }) async {
    final chain = config.chain;
    final id = config.walletId;
    if (id != null && !id.startsWith('legacy-')) {
      return 'lepic:${chain.name}:id-$id:';
    }
    final pathPrefix = 'lepic:${chain.name}:${config.dataDir}:';
    if (!oneWalletPerChain) return pathPrefix;
    if (id == null && _registryFolder.hasMatch(config.dataDir)) {
      // A registry wallet's config lost its id: wallet 1's pinned prefix would be wrong.
      throw StateError('a registry wallet config needs its walletId');
    }
    final cached = _pinnedPrefixes[chain];
    if (cached != null) return cached;
    final pinKey = storePrefixKey(chain);
    final pinned = await _secrets.read(pinKey);
    if (pinned != null) return _pinnedPrefixes[chain] = pinned;
    final String prefix;
    if (await lepic.walletExists(
      runtime: _runtime,
      store: lepic.lepicSecretStore(_PrefixedStore(_secrets, pathPrefix)),
    )) {
      prefix = pathPrefix;
    } else if (creating) {
      final random = Random.secure();
      final id = [
        for (var i = 0; i < 16; i++)
          random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ].join();
      prefix = 'lepic:${chain.name}:id-$id:';
    } else {
      return pathPrefix;
    }
    await _secrets.write(pinKey, prefix);
    if (await _secrets.read(pinKey) != prefix) {
      throw StateError('the store did not keep the wallet key prefix');
    }
    logInfo('lepic', 'pinned the ${chain == Chain.mainnet ? '' : '${chain.name} '}wallet store keys');
    return _pinnedPrefixes[chain] = prefix;
  }

  /// [_storePrefix] for tests. A registry wallet's prefix needs no runtime or pin.
  @visibleForTesting
  Future<String> storePrefixFor(WalletConfig config) => _storePrefix(config);

  /// Where the store keeps the pinned prefix of [chain]'s wallet entries.
  static String storePrefixKey(Chain chain) =>
      'lepic:${chain.name}:storePrefix';

  Future<_PrefixedStore> _storeKeys(
    WalletConfig config, {
    bool creating = false,
  }) async {
    final prefix = await _storePrefix(config, creating: creating);
    final wrap = keyWrap;
    return _PrefixedStore(
      wrap == null ? _secrets : HardwarePinStore(_secrets, wrap, prefix),
      prefix,
    );
  }

  Future<lepic.AppSecretStore> _store(
    WalletConfig config, {
    bool creating = false,
  }) async =>
      lepic.lepicSecretStore(await _storeKeys(config, creating: creating));

  @override
  bool validateMnemonic({required String phrase}) =>
      lepic.validateMnemonic(phrase: phrase);

  @override
  String walletFingerprint({required String mnemonic, required Chain chain}) =>
      _guardSync(
        () => lepic.walletFingerprint(
          mnemonic: mnemonic,
          chain: _lepicChain(chain),
        ),
      );

  @override
  Future<SlateInfo> inspectSlate({required String json}) => _guard(
    () async => lepicSlateInfo(
      await lepic.inspectSlate(json: json, chain: _lepicChain(_chain)),
    ),
  );

  @override
  Future<List<String>> encodeQrSlate({
    required String json,
    required int maxFragmentLen,
    int? singleCodeMaxLen,
  }) => _guard(
    () => lepic.encodeUrSlate(
      json: json,
      maxFragmentLen: maxFragmentLen,
      singleCodeMaxLen: singleCodeMaxLen,
    ),
  );

  @override
  Future<QrSlateProgress> decodeQrSlate({required List<String> parts}) => _guard(
    () async {
      final p = await lepic.decodeUrSlate(parts: parts);
      return QrSlateProgress(
        complete: p.complete,
        received: p.receivedFragments,
        count: p.fragmentCount,
        json: p.json,
      );
    },
  );

  @override
  bool validateEpicboxAddress({required String address}) => lepic
      .validateEpicboxAddress(address: lepicEpicboxAddress(address), chain: _lepicChain(_chain));

  @override
  bool epicboxAddressOtherChain({required String address}) =>
      lepic.validateEpicboxAddress(
        address: lepicEpicboxAddress(address),
        chain: _lepicChain(_chain) == lepic.Chain.mainnet
            ? lepic.Chain.floonet
            : lepic.Chain.mainnet,
      );

  @override
  bool validateOnionAddress({required String address}) =>
      lepic.validateOnionAddress(address: address);

  @override
  Future<bool> walletExists({required WalletConfig config}) => _guard(
    () async =>
        lepic.walletExists(runtime: _runtime, store: await _store(config)),
  );

  @override
  Future<NodeTip> nodeTip({required WalletConfig config}) => _guard(() async {
    // Node only: the node in use alone, not the others of the list (their checks). Kill
    // switch asks nothing. No wallet is open, so LEPIC has no tor: the request goes through
    // the app's tor while that carries the app's requests, directly only where the Tor
    // switch is off, and never directly to a node off this network while it is on.
    NetGate.dial(NetDial.http, config.nodeUrl);
    final route = nodeRouteFor(config.nodeUrl);
    // LEPIC asks the node only: no wallet folder is made (the setup screen's test passes an
    // empty one, which made `/lepic` and failed) and the open wallet's chain stays.
    final tip = await lepic.nodeTip(
      runtime: _runtime,
      config: await _lepicConfig(config, config.dataDir),
      route: route,
    );
    return NodeTip(
      height: tip.height,
      nodeVersion: tip.nodeVersion,
      readyForTxs: tip.readyForTxs,
    );
  });

  @override
  Future<WalletSession> create({
    required WalletConfig config,
    String? mnemonic,
    required String password,
    BigInt? restoreFromHeight,
  }) => _guard(
    () async {
      _requireNewPassword(password);
      return _session(
        config,
        await lepic.EpicWallet.create(
          runtime: _runtime,
          config: await _config(config),
          store: await _store(config, creating: true),
          mnemonic: mnemonic,
          password: password,
          restoreFromHeight: restoreFromHeight,
        ),
      );
    },
  );

  @override
  Future<WalletSession> importWalletSeed({
    required WalletConfig config,
    required String seedFile,
    required String seedPassword,
    required String password,
  }) => _guard(
    () async {
      _requireNewPassword(password);
      return _session(
        config,
        await lepic.EpicWallet.importWalletSeed(
          runtime: _runtime,
          config: await _config(config),
          store: await _store(config, creating: true),
          seedFile: seedFile,
          seedPassword: seedPassword,
          password: password,
        ),
      );
    },
  );

  @override
  Future<WalletSession> open({
    required WalletConfig config,
    required String password,
  }) => _guard(
    () async => _session(
      config,
      await lepic.EpicWallet.open(
        runtime: _runtime,
        config: await _config(config),
        store: await _store(config),
        password: password,
      ),
    ),
  );

  @override
  Future<WalletSession> startOver({
    required WalletConfig config,
    required String password,
  }) => _guard(
    () async => _session(
      config,
      await lepic.EpicWallet.startOver(
        runtime: _runtime,
        config: await _config(config),
        store: await _store(config),
        password: password,
      ),
    ),
  );

  /// [wallet] with its history archive, `<dataDir>/wfe_meta.json`. A wallet whose archive
  /// cannot be read is closed again.
  Future<LepicWalletSession> _session(
    WalletConfig config,
    lepic.EpicWallet wallet,
  ) async {
    final sealer = LepicAppDataSealer(wallet);
    final walletId = sealedWalletId(config.walletId, config.chain.name);
    ContactStore? contacts;
    try {
      contacts = await _sharedContacts(config.chain, walletId, sealer);
      final session = (await LepicWalletSession.openOn(
        wallet,
        config.dataDir,
        config.chain,
        contacts: contacts,
        sealer: sealer,
        walletId: walletId,
      ))
        ..nodeUrl = config.nodeUrl
        ..nodeApiSecret = config.nodeApiSecret;
      await session.opened();
      return session;
    } catch (_) {
      await contacts?.detach(walletId, sealer);
      wallet.lock();
      wallet.dispose();
      rethrow;
    }
  }

  /// The address book of [chain]'s wallets, sealed, with this wallet attached; null without
  /// [contactsDir]. A book that cannot be read (its folder unreadable) never keeps a wallet from
  /// opening: the wallet then keeps its own list.
  Future<ContactStore?> _sharedContacts(Chain chain, String walletId, AppDataSealer sealer) async {
    final dir = contactsDir;
    if (dir == null) return null;
    try {
      final root = await dir();
      final own = contactsDirOf(root, chain.name);
      if (own != root) await ContactStore.moveFromShared(root, own, walletId);
      return await ContactStore.openSealed(own, walletId, sealer);
    } on Object catch (e) {
      logWarn('contacts', 'the shared address book could not be opened (${e.runtimeType})');
      return null;
    }
  }

  @override
  Future<PinWallet> createWithPin({
    required WalletConfig config,
    String? mnemonic,
    required String pin,
    BigInt? restoreFromHeight,
  }) => _guard(() async {
    final created = await lepic.EpicWallet.createWithPin(
      runtime: _runtime,
      config: await _config(config),
      store: await _store(config, creating: true),
      mnemonic: mnemonic,
      pin: pin,
      restoreFromHeight: restoreFromHeight,
    );
    return (
      session: await _session(config, created.wallet) as WalletSession,
      sealedPassword: created.sealedPassword,
    );
  });

  /// A store failure while the Keystore refused one of the calls throws that refusal
  /// ([KeyWrapUnavailable]): the wallet is intact, and the unlock screen says so.
  @override
  Future<WalletSession> openWithPin({
    required WalletConfig config,
    required String pin,
    required String sealedPassword,
  }) => _openWithPin(config, pin, sealedPassword, lepic.EpicWallet.openWithPin);

  /// As [openWithPin], Keystore refusal included: the two share the PIN's attempts.
  @override
  Future<WalletSession> startOverWithPin({
    required WalletConfig config,
    required String pin,
    required String sealedPassword,
  }) => _openWithPin(config, pin, sealedPassword, lepic.EpicWallet.startOverWithPin);

  Future<WalletSession> _openWithPin(
    WalletConfig config,
    String pin,
    String sealedPassword,
    Future<lepic.EpicWallet> Function({
      required lepic.LepicRuntime runtime,
      required lepic.WalletConfig config,
      required lepic.AppSecretStore store,
      required String pin,
      required String sealedPassword,
    })
    openWallet,
  ) async {
    _RefusalWatch? store;
    try {
      return await _guard(() async {
        final walletConfig = await _config(config);
        final watched = store = _RefusalWatch(await _storeKeys(config));
        return _session(
          config,
          await openWallet(
            runtime: _runtime,
            config: walletConfig,
            store: lepic.lepicSecretStore(watched),
            pin: pin,
            sealedPassword: sealedPassword,
          ),
        );
      });
    } on WalletError catch (error) {
      final refused = store?.refused;
      if (error.kind != WalletErrorKind.io || refused == null) rethrow;
      logWarn('unlock', 'the Keystore refused the PIN key (${refused.code})');
      throw refused;
    }
  }

  /// LEPIC keeps the count in the wallet's store as `lepic.pin-failures` (documented on
  /// `EpicWallet.openWithPin`). A count that does not parse costs LEPIC the longest wait, so it
  /// reads as a large one here too.
  ///
  /// The count is read before a PIN is tried (the unlock screen, the PIN prompt): with
  /// [keyWrap], the Keystore key that attempt rotates to is made meanwhile, while the user
  /// types ([HardwarePinStore.prepareNextKey]).
  @override
  Future<int> pinFailures({required WalletConfig config}) async {
    final text = await (await _storeKeys(config)).read('lepic.pin-failures');
    final wrap = keyWrap;
    if (wrap != null) {
      unawaited(HardwarePinStore(_secrets, wrap, await _storePrefix(config)).prepareNextKey());
    }
    if (text == null) return 0;
    return int.tryParse(text.trim()) ?? 0x7fffffff;
  }

  @override
  Future<void> deleteWallet({required WalletConfig config}) => _guard(() async {
    await lepic.deleteWallet(
      runtime: _runtime,
      config: await _config(config),
      store: await _store(config),
    );
    // After LEPIC, which refuses while a wallet on the directory is open.
    await MetaStore.deleteFiles(config.dataDir);
    // Only this wallet's key to the shared book; the book goes with the last one.
    final dir = contactsDir;
    if (dir != null) {
      final id = sealedWalletId(config.walletId, config.chain.name);
      await ContactStore.removeWalletKey(contactsDirOf(await dir(), config.chain.name), id);
      // Earlier builds kept one book for every network: a wrap of this wallet there goes too.
      if (config.chain != Chain.mainnet) await ContactStore.removeWalletKey(await dir(), id);
    }
  });

  /// The PIN key goes before its count, as LEPIC deletes them: a count gone first would give
  /// the key fresh tries.
  @override
  Future<void> forgetVault({required WalletConfig config}) => _guard(() async {
    final store = await _storeKeys(config);
    for (final name in ['vault', 'vault-next', 'pin-key', 'pin-key-pending', 'pin-failures']) {
      await store.delete('lepic.$name');
    }
  });

  @override
  Future<void> resetPassword({
    required WalletConfig config,
    required String mnemonic,
    required String newPassword,
  }) => _guard(() async {
    _requireNewPassword(newPassword);
    return lepic.resetPassword(
      runtime: _runtime,
      config: await _config(config),
      store: await _store(config),
      mnemonic: mnemonic,
      newPassword: newPassword,
    );
  });
}

/// What a history file names as the program that wrote it. Informational only.
const String historyAppVersion = 'wfe-lepic';

/// The files LEPIC keeps in a wallet's `lepic` folder once it encrypts
/// the records. The first open copies the plain database into the encrypted one, checks it and
/// switches, then renames the plain one aside; a plain database an older build made after a
/// rollback is set aside by its time. Never renamed: they are on disk (install contract).
const String lepicPlainStoreFile = 'wallet.sqlite3';
const String lepicEncryptedStoreFile = 'wallet.enc.sqlite3';
const String lepicStoreCheckFile = 'wallet.enc.sqlite3.check';
const String lepicPreEncryptionFile = 'wallet.sqlite3.pre-encryption';
const String lepicAfterRollbackPrefix = 'wallet.sqlite3.after-rollback-';

/// The app's files sealed by an open LEPIC wallet (`sealed_file.dart`): LEPIC's `sealAppData`
/// and `openAppData`, with LEPIC's refusals as [SealedOpenError].
class LepicAppDataSealer implements AppDataSealer {
  LepicAppDataSealer(this._wallet);

  final lepic.EpicWallet _wallet;

  @override
  Future<Uint8List> seal(Uint8List payload) async {
    try {
      return await _wallet.sealAppData(payload: payload);
    } on lepic.WalletError catch (e) {
      throw mapLepicError(e);
    }
  }

  @override
  Future<Uint8List> open(Uint8List file) async {
    try {
      return await _wallet.openAppData(file: file);
    } on lepic.WalletError catch (e) {
      throw switch (e.kind) {
        lepic.WalletErrorKind.foreignAppData => const SealedOpenError(SealedOpenProblem.foreign),
        lepic.WalletErrorKind.damagedAppData => const SealedOpenError(SealedOpenProblem.damaged),
        lepic.WalletErrorKind.unsupported => const SealedOpenError(SealedOpenProblem.newer),
        lepic.WalletErrorKind.invalidArgument => const SealedOpenError(SealedOpenProblem.notOurs),
        _ => mapLepicError(e),
      };
    }
  }
}

/// An open LEPIC wallet. Public so tests can wrap a stand-in `EpicWallet`; without [history]
/// it keeps notes and contacts in memory only.
class LepicWalletSession
    implements WalletSession, ListingKeys, Epic1Capable, EpicboxPush, SignInCapable {
  LepicWalletSession(
    this._wallet, {
    WalletHistory? history,
  }) : _history = history ?? WalletHistory.memory() {
    sealedExtensionHook = (text) => lepic_contact.sealedFileExtension(text: text);
    // The record as it was before this session's first refresh replaces it.
    final at = _history.lastActivity?.atUnix;
    _lastActivityAtOpen = at == null ? null : DateTime.fromMillisecondsSinceEpoch(at * 1000, isUtc: true);
    // The drain goes over the classic Epicbox address, the collect over the mailboxes: once
    // its transport is off ([NetGate.epicboxOff], [NetGate.mailboxesOff]), what it last found
    // or failed is not shown.
    // The delivery loop follows the mode: every change sets it again (the Epicbox switch
    // leaves it as it is).
    _gateWatch = [
      NetGate.epicboxSwitch.listen((_) {
        _forgetChecksOff();
        applyDelivery();
      }),
      NetGate.changes.listen((_) {
        _forgetChecksOff();
        applyDelivery();
      }),
    ];
    // Retry: the drain and a full look at the contacts, each failure shown at once.
    checks.retrier = () async {
      try {
        await drainPayments();
      } on Object catch (error) {
        logWarn('invoices', 'payments drain failed: ${error.runtimeType}');
      }
      await _pairing.deliveryWake();
    };
    // LEPIC's events are heard from the open on, before any screen asks.
    _watchEvents();
  }

  late final List<StreamSubscription<Object?>> _gateWatch;

  /// A check's result goes when its transport is off: the classic drain with the Epicbox
  /// switch or the mode, the mailbox collect with the mode.
  void _forgetChecksOff() {
    if (NetGate.epicboxOff) checks.forget(CheckSource.drain);
    if (NetGate.mailboxesOff) checks.forget(CheckSource.collect);
  }

  @override
  late final MessageChecks checks = MessageChecks(showAfter: appConfig.checkShowAfter, digestGrace: appConfig.digestGrace, settle: () => _inTurn(() async {}));

  @override
  late final Boosts boosts = _LepicBoosts(_wallet);

  /// A payment step whose answer comes through the contacts' mailboxes: the core's delivery
  /// loop ticks at least every 5 s for 2 min.
  void _collectSoon() => boosts.boost(Poller.relays, const Duration(minutes: 2), boostMinInterval);

  /// The node the wallet uses (open, then [setServers]). Offline still lets a refresh, a scan
  /// or the HTTP listener run when it is local ([isLocalAddressUrl]); null counts as not local.
  String? nodeUrl;

  /// The node in use's API secret, for the app's own post of a finished payment.
  String? nodeApiSecret;


  /// [_guard] for a payment call that reaches only the node (a transaction file or QR Payment
  /// made, signed, finalized or posted, an estimate): Node only lets it use the node in use;
  /// in Kill switch LEPIC makes, signs and finalizes without a node and refuses the posting
  /// itself (its own gate), so nothing is checked here. A refusal is logged under [what].
  Future<T> _nodeGuard<T>(String what, Future<T> Function() call) async {
    try {
      return await _guard(call);
    } on WalletError catch (e) {
      logInfo('wallet', refusalLogLine(what, e));
      rethrow;
    }
  }

  /// [_netStream] for a stream that reaches only the node and is not a payment (a scan):
  /// Node only lets it run, Kill switch refuses it.
  Stream<T> _nodeStream<T>(String what, Stream<T> Function() make) => NetGate.killSwitch
      ? Stream.error(NetBlocked(NetGate.mode, what))
      : _guardStream(make());

  /// The address a Direct send goes to, as given; refused in Node only and Kill switch (no Link
  /// at all). With the Tor switch on, plain `http` off this computer is refused.
  Future<String> _directUrl(String url, String what) async {
    NetGate.check(what);
    _torRefusesPlainHttp(url, what);
    return url;
  }

  /// [wallet] with the archive in [dataDir], as every open does. Public so tests can drive it with a stand-in wallet.
  @visibleForTesting
  /// With [sealer] and [walletId] the archive is sealed (`wfe_meta.sealed`) and [contacts] is
  /// the sealed book this wallet is attached to, detached again on [dispose].
  static Future<LepicWalletSession> openOn(
    lepic.EpicWallet wallet,
    String dataDir,
    Chain chain, {
    ContactStore? contacts,
    AppDataSealer? sealer,
    String? walletId,
  }) async {
    final history = await WalletHistory.open(dataDir, chain, contacts: contacts, sealer: sealer, walletId: walletId);
    try {
      await history.seedContacts(bundledSeedContacts);
    } on Object catch (e) {
      logWarn('contacts', 'seed contacts not added (${e.runtimeType})');
    }
    final session = LepicWalletSession(wallet, history: history);
    if (contacts != null && contacts.sealed && sealer != null && walletId != null) {
      session._detachBook = () => contacts.detach(walletId, sealer);
    }
    return session;
  }

  /// Ends this wallet's use of the sealed address book.
  Future<void> Function()? _detachBook;

  /// How LEPIC found the records at this unlock (`storeAtRest`), read once by
  /// `LepicWalletService._session` right after the open.
  @override
  StoreOpenOutcome get storeOpen => _storeOpen;
  StoreOpenOutcome _storeOpen = StoreOpenOutcome.encrypted;

  /// Reads [storeOpen] from LEPIC, then retires the plain copies (see [_retirePlainCopies]). A
  /// wallet that cannot say (a test double) counts as encrypted, which shows no fallback notice,
  /// and retires nothing.
  @visibleForTesting
  Future<void> readStoreOpen() async {
    try {
      _storeOpen = lepicStoreOpen(await _wallet.storeAtRest());
    } on Object catch (error) {
      logWarn('store', 'open state not read: ${error is lepic.WalletError ? error.kind.name : error.runtimeType}');
      return;
    }
    if (_storeOpen != StoreOpenOutcome.plainFallback) await _retirePlainCopies();
  }

  /// What every open does before the session is handed out: the store's state, the mailbox
  /// list set ([applyMailboxes]) and delivery started.
  @visibleForTesting
  Future<void> opened() async {
    await readStoreOpen();
    try {
      applyMailboxes(epic1Wallet, hostSettings);
    } on WalletError catch (error) {
      logWarn('mailboxes', 'list not set: ${error.kind.name}');
    }
    applyDelivery();
    _watchMailboxes();
  }

  /// Starts, keeps or ends the session's delivery loop in the mode the network gate gives
  /// ([lepicRelayMode]). A new session has no loop until this runs; a lock ends it. A failure
  /// (a locked wallet, no Epicbox server configured) is logged only.
  @visibleForTesting
  void applyDelivery() {
    if (_wallet.isDisposed) return;
    try {
      _wallet.setDelivery(mode: lepicRelayMode());
    } on lepic.WalletError catch (error) {
      logWarn('relays', 'delivery mode not set: ${error.kind.name}');
    }
  }

  /// Tells [_LepicEpic1.mailboxesChanged]: the list was set or edited, or a push session moved
  /// (a mailbox's health may read differently).
  final StreamController<void> _mailboxChanges = StreamController<void>.broadcast();

  /// LEPIC said no mailbox of the list can be reached, and none has come back since.
  bool _noneReachable = false;
  StreamSubscription<lepic.EpicboxSessionEvent>? _mailboxSessions;

  /// Follows the push sessions for the mailbox list's health, from the open to [dispose].
  void _watchMailboxes() {
    if (_mailboxSessions != null || _wallet.isDisposed) return;
    _mailboxSessions = _wallet.watchEpicboxSessions().listen(
      (e) {
        if (e.kind == lepic.EpicboxSessionEventKind.noneReachable) _noneReachable = true;
        if (e.kind == lepic.EpicboxSessionEventKind.mailboxBack) _noneReachable = false;
        _mailboxChanges.add(null);
      },
      // No Epicbox relay configured: the list has no health to follow.
      onError: (Object error) => logWarn('mailboxes', 'sessions not followed: ${error.runtimeType}'),
      cancelOnError: true,
    );
  }

  /// Days an `after-rollback` plain database is kept before [_retirePlainCopies] deletes it, so
  /// a downgrade made a few weeks ago can still be looked at. The `pre-encryption` copy goes at
  /// once: encryption shipped in 26.10.25 and LEPIC ADR 0032 has the app retire it one release on.
  static const _afterRollbackKeepDays = 30;

  /// Deletes the plaintext database copies left by the move to encryption, once per unlock and
  /// never on a plain fallback. Never fails or delays the unlock: an error is logged by kind only
  /// (a message could carry a path).
  Future<void> _retirePlainCopies() async {
    try {
      final r = await _wallet.retirePlainStore(olderThanDays: _afterRollbackKeepDays);
      if (r.deleted.isNotEmpty || r.kept.isNotEmpty) {
        logInfo('store', 'plain copies retired: ${r.deleted.length} deleted, ${r.kept.length} kept');
      }
    } on Object catch (error) {
      logWarn('store', 'plain copies not retired: ${error is lepic.WalletError ? error.kind.name : error.runtimeType}');
    }
  }

  @override
  bool get contactsAvailable => _history.contactsAvailable;

  @override
  DateTime? get lastActivityAtOpen => _lastActivityAtOpen;
  DateTime? _lastActivityAtOpen;

  /// Hands [way] to the core, which pushes every transaction by it. The core opens on stem
  /// and stores nothing: every open hands the stored way here (`SessionNotifier.open`, the
  /// desktop's `_handPostWay`), and so does every change of the setting.
  @override
  Future<void> setPostWay(PostWay way) async {
    _wallet.setPushPropagation(propagation: way == PostWay.fluff ? lepic.Propagation.fluff : lepic.Propagation.stem);
    _postWay = way;
  }

  /// The "Post payments" way the core was last given, for the app's own post of a finished
  /// payment ([postFinished]); "Quietly first", as the core opens, until then.
  PostWay _postWay = PostWay.stem;

  /// The way the core pushes by now, read back from it.
  @visibleForTesting
  PostWay get corePostWay => _wallet.pushPropagation() == lepic.Propagation.fluff ? PostWay.fluff : PostWay.stem;

  /// The least time between two saves of the activity record: refresh runs often.
  static const _activityEvery = Duration(minutes: 1);
  DateTime? _activitySavedAt;

  /// Saves that the wallet just synced to [height]: the time (UTC) and the height, in the
  /// history archive. At most once a [_activityEvery]; a failed write is logged and tried again
  /// on the next sync. Never delays or fails the sync.
  void _recordActivity(BigInt height) {
    final now = DateTime.now().toUtc();
    final saved = _activitySavedAt;
    if (saved != null && now.difference(saved) < _activityEvery) return;
    _activitySavedAt = now;
    unawaited(
      _history.recordActivity(now, height).catchError((Object error) {
        _activitySavedAt = null;
        logWarn('history', 'last activity not saved (${error.runtimeType})');
      }),
    );
  }

  final lepic.EpicWallet _wallet;
  final WalletHistory _history;

  /// The archive (tests: a real-core twin records what a notice records, as [_onWalletEvent]).
  @visibleForTesting
  WalletHistory get history => _history;

  @override
  void dispose() {
    _walletEvents?.cancel();
    _walletEvents = null;
    unawaited(_mailboxSessions?.cancel());
    _mailboxSessions = null;
    for (final w in _gateWatch) {
      unawaited(w.cancel());
    }
    _pairing.close();
    _invoiceEvents.close();
    _issuerEvents.close();
    checks.dispose();
    _history.close();
    final detach = _detachBook;
    _detachBook = null;
    if (detach != null) unawaited(detach());
    if (_wallet.isDisposed) return;
    _wallet.lock();
    _wallet.dispose();
  }

  /// The sends whose Recover coins runs right now.
  final Set<int> _recovering = {};

  /// LEPIC's stored transactions, and the sends whose Recover coins ran while they were read.
  Future<(List<lepic.TransactionDetails>, Set<int>)> _stored() async {
    final recovering = {..._recovering};
    final stored = await _wallet.transactions();
    return (stored, recovering..addAll(_recovering));
  }

  /// LEPIC's rows, before the archive is merged in, each with the pairing it was exchanged
  /// with.
  Future<List<TxEntry>> _live() async {
    final (stored, recovering) = await _stored();
    final rows = [
      for (final d in stored)
        lepicTxEntry(d, sending: _isSending(d), posting: _posting(d), recovering: recovering.contains(d.txId), pairingId: await _pairingOfTx(d)),
    ];
    _listed = true;
    return _withRewardLocks(rows);
  }

  /// Lock heights of the mining rewards' outputs, by commitment, read from the outputs once
  /// per reward (as the desktop does): a row says only that it is a reward, its output says
  /// until when it matures.
  final Map<String, BigInt> _rewardLocks = {};

  /// Rewards whose output was looked for and not found: not asked for again.
  final Set<String> _rewardLockMisses = {};

  Future<List<TxEntry>> _withRewardLocks(List<TxEntry> rows) async {
    final unknown = [
      for (final t in rows)
        if (t.kind == TxKind.coinbase && _rewardLockOf(t) == null && !_rewardLockMisses.contains(t.key)) t,
    ];
    if (unknown.isNotEmpty) {
      try {
        final outputs = await _wallet.outputs();
        for (final o in outputs) {
          if (o.isCoinbase) _rewardLocks[o.commitment] = o.lockHeight;
        }
        for (final t in unknown) {
          final byTx = outputs.where((o) => o.isCoinbase && t.id != null && o.txId == t.id);
          for (final o in byTx) {
            _rewardLocks[o.commitment] = o.lockHeight;
          }
          if (_rewardLockOf(t) == null) {
            final first = byTx.firstOrNull;
            if (first != null) {
              _rewardLocks['tx:${t.key}'] = first.lockHeight;
            } else {
              _rewardLockMisses.add(t.key);
            }
          }
        }
      } on Object catch (e) {
        logWarn('history', 'reward locks not read: ${e.runtimeType}');
      }
    }
    return [
      for (final t in rows)
        if (t.kind != TxKind.coinbase)
          t
        else if (_rewardLockOf(t) case final lock?)
          t.withRewardLockHeight(lock)
        else
          t,
    ];
  }

  BigInt? _rewardLockOf(TxEntry t) {
    for (final c in t.outputCommits) {
      final lock = _rewardLocks[c];
      if (lock != null) return lock;
    }
    return _rewardLocks['tx:${t.key}'];
  }

  /// When each finalized row was first read finalized; [_settled] for one whose post is known
  /// to have ended (it was already finalized at the first list read, or the app's own post of
  /// it ended). LEPIC stores a finalize, and tells the app, before it posts, so a row read
  /// meanwhile is finalized for as long as the node takes to answer (the listener's finalize
  /// of an Epicbox reply, whose post the app never sees end).
  final Map<int, DateTime> _finalizedSeen = {};
  static final DateTime _settled = DateTime.fromMillisecondsSinceEpoch(0);

  /// Whether the first full list read is done ([_finalizedSeen]).
  bool _listed = false;

  /// The clock [_posting] reads; tests move it.
  @visibleForTesting
  static DateTime Function() postingClock = DateTime.now;

  /// Whether [d] is finalized and its post may still be under way: first read finalized under
  /// [postingFor] ago, and no post of it known to have ended. After that a row still finalized
  /// was refused or not reached, and reads "Not on the network".
  bool _posting(lepic.TransactionDetails d) {
    if (d.status != lepic.TxStatus.finalized) {
      _finalizedSeen.remove(d.txId);
      return false;
    }
    final now = postingClock();
    final seen = _finalizedSeen.putIfAbsent(d.txId, () => _listed ? now : _settled);
    return now.difference(seen) < postingFor;
  }

  /// Runs [post], one of the app's own posts, and then counts the rows it may have posted
  /// ([txId], or every row being posted when unknown) as settled: a refusal it met shows at once.
  Future<T> _posted<T>(Future<T> Function() post, {int? txId}) async {
    try {
      return await post();
    } finally {
      if (txId != null) {
        _finalizedSeen[txId] = _settled;
      } else {
        _finalizedSeen.updateAll((_, _) => _settled);
      }
    }
  }

  /// The pairing [d] was sealed to or from ([_contactOfTx]), asked only of the rows a pairing
  /// can make: a mailbox payment or a sealed file either way, which have no counterparty
  /// (LEPIC keeps them as file exchanges, and a mailbox send as `epicbox` once its answer is
  /// in), and a request. A row with none is asked again while it is open, as LEPIC links a
  /// receive to its pairing just after storing it: at every read in its first [_noContactFor],
  /// then after [_noContactFor] or at LEPIC's next event.
  Future<String?> _pairingOfTx(lepic.TransactionDetails d) async {
    if (d.origin != lepic.TxOrigin.wallet) return null;
    if (d.counterparty != null && d.flow != lepic.TxFlow.invoice) return null;
    final asked = _noContactAt[d.txId];
    if (asked != null && DateTime.now().difference(asked) >= _noContactFor) {
      _txContacts.remove(d.txId);
      _noContactAt.remove(d.txId);
    }
    final fresh = !_txContacts.containsKey(d.txId);
    final contact = await _contactOfTx(d.txId);
    final ended = d.status == lepic.TxStatus.confirmed ||
        d.status == lepic.TxStatus.cancelled ||
        d.status == lepic.TxStatus.expired;
    if (contact != null || ended) {
      _noContactAt.remove(d.txId);
    } else if (DateTime.now().millisecondsSinceEpoch - d.createdAtMs.toInt() < _noContactFor.inMilliseconds) {
      // Stored under a minute ago: LEPIC may link it any moment, so every read asks, as before.
      _txContacts.remove(d.txId);
      _noContactAt.remove(d.txId);
    } else if (fresh) {
      _noContactAt[d.txId] = DateTime.now();
    }
    return contact;
  }

  /// When an open row was last found with no pairing ([_pairingOfTx]).
  final Map<int, DateTime> _noContactAt = {};

  /// How long an open row's "no pairing" answer is kept.
  static const Duration _noContactFor = Duration(seconds: 60);

  /// Asks the open rows with no pairing again at the next list read.
  void _askNoContactAgain() {
    for (final id in _noContactAt.keys) {
      _txContacts.remove(id);
    }
    _noContactAt.clear();
  }

  @override
  late final Epic1Wallet epic1Wallet = _LepicEpic1(this);

  @override
  late final SignInWallet signInWallet = _LepicSignIn(this);

  /// The stored row of [txId], as the history shows it. Only its own pairing is asked: the
  /// history takes a row's pairing from that row alone.
  Future<TxEntry> _entry(int txId) async {
    final (stored, recovering) = await _stored();
    final live = [
      for (final d in stored)
        lepicTxEntry(d, sending: _isSending(d), posting: _posting(d), recovering: recovering.contains(d.txId), pairingId: d.txId == txId ? await _pairingOfTx(d) : null),
    ];
    final shown = _history
        .transactions(live)
        .where((t) => t.id == txId)
        .firstOrNull;
    if (shown != null) return shown;
    final d = await _wallet.transaction(txId: txId);
    return lepicTxEntry(d, sending: _isSending(d), posting: _posting(d));
  }

  /// [_entry] of a payment the core has just made, [made] when its row cannot be read: the
  /// payment stands, and a call that made it never fails for the read after it.
  Future<TxEntry> _madeEntry(int txId, TxEntry Function() made) async {
    try {
      return await _entry(txId);
    } on Object catch (error) {
      logWarn('history', 'a payment just made is not read back (${error.runtimeType})');
      return made();
    }
  }

  /// The row of [sent], a payment the core has stored and sent.
  Future<TxEntry> _sentEntry(lepic.SentTx sent, {String? counterparty, String? pairingId}) =>
      _madeEntry(sent.txId, () => _rowMade(
        sent.txId,
        sent.slateId,
        kind: TxKind.sent,
        status: TxStatus.awaitingRecipient,
        debited: sent.amount + sent.fee,
        fee: sent.fee,
        counterparty: counterparty,
        pairingId: pairingId,
      ));

  /// Runs [finish], which finishes a payment and posts it, and returns its row. The row before
  /// is kept for its amounts: they are all there is when it cannot be read after. With neither,
  /// the payment is finished all the same: the row then says its id, its slate and whether it
  /// was posted, and debits and credits nothing, as its amount is not known. [slate] reads the
  /// answer's slate id, to tell one that came too late from a payment finished before, which the
  /// core refuses past its cutoff alike, and its stage: an answered invoice pays this wallet.
  Future<TxEntry> _finished(Future<({String? id, lepic.SlateStage? stage})> Function() slate, Future<lepic.FinalizedTx> Function() finish) async {
    Future<({String? id, lepic.SlateStage? stage})> read() => Future.sync(slate).onError<Object>((_, _) => (id: null, stage: null));
    var before = const <lepic.TransactionDetails>[];
    try {
      before = await _wallet.transactions();
    } on Object catch (error) {
      logWarn('history', 'the rows before a finalize are not read (${error.runtimeType})');
    }
    final lepic.FinalizedTx done;
    try {
      done = await finish();
    } on Object catch (error) {
      final after = await _settleFinalized();
      final kind = error is lepic.WalletError ? error.kind : null;
      if (kind == lepic.WalletErrorKind.paymentExpired || kind == lepic.WalletErrorKind.notPosted) {
        final (:id, stage: _) = await read();
        // Mining rewards have no slate id either.
        bool ours(lepic.TransactionDetails d) => id != null && d.slateId == id;
        final stored = after.where(ours).firstOrNull;
        // Finished and stored: the row says what the node did with it, the error does not.
        if (stored != null && kind == lepic.WalletErrorKind.notPosted) return _madeEntry(stored.txId, () => lepicTxEntry(stored));
        final row = before.where(ours).firstOrNull ?? stored;
        if (row != null) throw pastLimitError(lepicTxEntry(row)) ?? error;
        // Not known which payment it is: nothing says that it was not sent before.
        if (kind == lepic.WalletErrorKind.paymentExpired) throw const WalletError(kind: WalletErrorKind.paymentExpired, message: '', mayBeStored: true);
      }
      rethrow;
    }
    // Its post ended: a row never read finalized before does not count as being posted now.
    _finalizedSeen[done.txId] = _settled;
    final row = before.where((d) => d.txId == done.txId).firstOrNull;
    final incoming = row == null && const {lepic.SlateStage.i1, lepic.SlateStage.i2}.contains((await read()).stage);
    return _madeEntry(done.txId, () {
      if (row == null) {
        return _rowMade(done.txId, done.slateId, kind: incoming ? TxKind.received : TxKind.sent, status: TxStatus.awaitingConfirmation, repostable: !done.posted);
      }
      final was = lepicTxEntry(row);
      return _rowMade(
        done.txId,
        done.slateId,
        kind: was.kind,
        status: TxStatus.awaitingConfirmation,
        credited: was.amountCredited,
        debited: was.amountDebited,
        fee: was.fee,
        counterparty: was.counterparty,
        repostable: !done.posted,
      );
    });
  }

  /// Counts every finalized row as settled, after a finish that failed without naming its payment:
  /// one it stored but could not post shows at once. Returns the rows finished by now, none when
  /// they cannot be read.
  Future<List<lepic.TransactionDetails>> _settleFinalized() async {
    try {
      final rows = await _wallet.transactions();
      for (final d in rows) {
        if (d.status == lepic.TxStatus.finalized) _finalizedSeen[d.txId] = _settled;
      }
      return [
        for (final d in rows)
          if (d.status case lepic.TxStatus.finalized || lepic.TxStatus.posted || lepic.TxStatus.confirmed) d,
      ];
    } on Object catch (error) {
      logWarn('history', 'the rows after a failed finalize are not read (${error.runtimeType})');
      return const [];
    }
  }

  static TxEntry _rowMade(
    int txId,
    String slateId, {
    required TxKind kind,
    required TxStatus status,
    BigInt? credited,
    BigInt? debited,
    BigInt? fee,
    String? counterparty,
    String? pairingId,
    bool repostable = false,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return TxEntry(
      key: 's:$slateId',
      id: txId,
      slateId: slateId,
      kind: kind,
      status: status,
      source: TxSource.wallet,
      createdAtUnix: now,
      timeUnix: now,
      confirmed: false,
      amountCredited: credited ?? BigInt.zero,
      amountDebited: debited ?? BigInt.zero,
      fee: fee,
      numInputs: 0,
      numOutputs: 0,
      outputCommits: const [],
      counterparty: counterparty,
      pairingId: pairingId,
      cancellable: status == TxStatus.awaitingRecipient,
      repostable: repostable,
      recoverable: false,
    );
  }

  /// The LEPIC id behind a history key: `l:<id>`, a key ending `#l<id>` (one side of a
  /// self-send), or the row shown under [key]. The keys do not depend on the pairings, so none
  /// is asked.
  Future<int> _txIdOf(String key) async {
    if (key.startsWith('l:')) return lepicTxId(key);
    final own = RegExp(r'#l(\d+)$').firstMatch(key);
    if (own != null) return int.parse(own.group(1)!);
    final id = _history
        .transactions([
          for (final d in await _wallet.transactions()) lepicTxEntry(d, sending: _isSending(d), posting: _posting(d)),
        ])
        .where((t) => t.key == key)
        .firstOrNull
        ?.id;
    return id ?? lepicTxId(key);
  }

  @override
  Future<String> mnemonic({required String password}) =>
      _guard(() => _wallet.mnemonic(password: password));

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _guard(() {
    _requireNewPassword(newPassword);
    return _wallet.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  });

  @override
  Future<String> mnemonicWithPin({
    required String pin,
    required String sealedPassword,
  }) => _guard(
    () => _wallet.mnemonicWithPin(pin: pin, sealedPassword: sealedPassword),
  );

  @override
  Future<void> checkPin({
    required String pin,
    required String sealedPassword,
  }) => _guard(() => _wallet.checkPin(pin: pin, sealedPassword: sealedPassword));

  @override
  Future<bool> checkPassword({required String password}) =>
      _guard(() => _wallet.checkPassword(password: password));

  @override
  Future<String> changePin({
    required String sealedPassword,
    required String oldPin,
    required String newPin,
  }) => _guard(
    () => _wallet.changePin(
      sealedPassword: sealedPassword,
      oldPin: oldPin,
      newPin: newPin,
    ),
  );

  @override
  Future<void> confirmPinChange({required String sealedPassword}) =>
      _guard(() => _wallet.confirmPinChange(sealedPassword: sealedPassword));

  @override
  Future<CancelOutcome> cancelTransaction({required int txId}) => _guard(() async {
    return _cancelOutcomeOf(await _wallet.cancelTransaction(txId: txId));
  });

  static CancelOutcome _cancelOutcomeOf(lepic.CancelOutcome o) => switch (o) {
    lepic.CancelOutcome.cancelled => CancelOutcome.cancelled,
    lepic.CancelOutcome.alreadyCancelled => CancelOutcome.alreadyCancelled,
    lepic.CancelOutcome.spentElsewhere => CancelOutcome.spentElsewhere,
  };

  static ScanAction _scanActionOf(lepic.ConflictAction a) => switch (a) {
    lepic.ConflictAction.listed => ScanAction.listed,
    lepic.ConflictAction.cancelled => ScanAction.cancelled,
    lepic.ConflictAction.confirmed => ScanAction.confirmed,
    lepic.ConflictAction.spendingBack => ScanAction.spendingBack,
    lepic.ConflictAction.kept => ScanAction.kept,
  };

  static ScanKept _scanKeptOf(lepic.ScanKeptReason k) => switch (k) {
    lepic.ScanKeptReason.inPool => ScanKept.inPool,
    lepic.ScanKeptReason.poolUnread => ScanKept.poolUnread,
    lepic.ScanKeptReason.nodeUnread => ScanKept.nodeUnread,
    lepic.ScanKeptReason.recoveryOpen => ScanKept.recoveryOpen,
    lepic.ScanKeptReason.spendBackRefused => ScanKept.spendBackRefused,
    lepic.ScanKeptReason.spendBackFailed => ScanKept.spendBackFailed,
    lepic.ScanKeptReason.changed => ScanKept.changed,
  };

  @override
  Future<RelayCancel> relayCancelTransaction({required int txId}) => _guard(() async {
    final outcome = await _wallet.relayCancelTransaction(txId: txId);
    return switch (outcome) {
      lepic.RelayCancelOutcome.cancelled => RelayCancel.cancelled,
      lepic.RelayCancelOutcome.notFoundOrNotParticipant => RelayCancel.notFound,
      lepic.RelayCancelOutcome.noRelayId => RelayCancel.noRelayId,
      lepic.RelayCancelOutcome.unsupported => RelayCancel.unsupported,
    };
  });

  /// Posts a finished send again. Logs one line per post: the node's answer the core recorded
  /// on a refusal, or that the node took it.
  @override
  Future<void> repostTransaction({required String key}) async {
    final txId = await _guard(() => _txIdOf(key));
    try {
      await _guard(() => _posted(() => _wallet.repostTransaction(txId: txId), txId: txId));
    } on WalletError catch (e) {
      logWarn('wallet', 'repost: ${e.kind.name}, answer ${await _postAnswerName(txId)}');
      if (e.kind == WalletErrorKind.paymentExpired) throw pastLimitError(await _guard(() async => lepicTxEntry(await _wallet.transaction(txId: txId)))) ?? e;
      rethrow;
    }
    logInfo('wallet', 'repost: accepted');
  }

  /// The name of the node's last answer to a post of [txId] the core recorded, for a log line.
  Future<String> _postAnswerName(int txId) async {
    try {
      final post = (await _wallet.transaction(txId: txId)).post;
      return post == null ? 'none' : nodePostAnswerOf(post.answer).name;
    } catch (_) {
      return 'unread';
    }
  }

  // The cold flow (Kill switch). The finished payment's text is LEPIC's (its finishedPayment
  // getter: the stored S3, or an issued invoice's I3); reading and posting one is
  // the app's own (finished_payment.dart), through the node in use and the network mode's gate.

  @override
  Future<String> finishedPaymentText({required int txId}) => _guard(() => _wallet.finishedPayment(txId: txId));

  @override
  Future<FinishedPayment> inspectFinished(String text) async => readFinishedPayment(text).payment;

  @override
  Future<void> postFinished(String text) async {
    final node = nodeUrl;
    if (node == null || node.trim().isEmpty) {
      NetGate.checkNode('post finished');
      throw const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'post finished: no node');
    }
    await pushFinishedPayment(
      text,
      nodeUrl: node,
      fluff: _postWay == PostWay.fluff,
      nodeApiSecret: nodeApiSecret,
      kernelOnChain: kernelOnChain,
    );
  }

  @override
  Future<RecoverOutcome> recoverTransaction({required String key}) => _nodeNetGuard('recover', () async {
    final txId = await _txIdOf(key);
    _recovering.add(txId);
    final lepic.RecoverResult result;
    try {
      result = await _wallet.recoverTransaction(txId: txId);
    } finally {
      _recovering.remove(txId);
    }
    return switch (result.outcome) {
      lepic.RecoverOutcome.recovering => switch (result.transaction.recovery?.state) {
        lepic.RecoveryState.uncertain => RecoverOutcome.uncertain,
        lepic.RecoveryState.failed => RecoverOutcome.refused,
        _ => RecoverOutcome.recovering,
      },
      lepic.RecoverOutcome.spentElsewhere => RecoverOutcome.spentElsewhere,
    };
  });

  /// The amount [estimateMax] last returned. A send of exactly the wallet's current maximum is
  /// a send-all and takes every coin into one change output, as the max estimate did, so fee
  /// and amount match.
  BigInt? _maxAmount;

  /// Send-all: every coin but the [heldOutputs] into one change output.
  lepic.SendOptions _sendAll([Approval? approval]) =>
      lepicSendOptions(_withApproval(const SendOptions(strategy: SelectionStrategy.all), approval), exclude: heldOutputs);

  static SendOptions _withApproval(SendOptions plan, Approval? approval) =>
      approval == null ? plan : SendOptions.approved(plan, approval);

  /// Runs [call], a payment made with [approval]. LEPIC refuses its slate id when an earlier try
  /// made the payment. One that was cancelled since leaves nothing paid: this press then is
  /// another approval, and [call] runs again with its id.
  Future<T> _approved<T>(Approval? approval, Future<T> Function() call) async {
    try {
      return await call();
    } on lepic.WalletError catch (e) {
      if (approval == null || e.kind != lepic.WalletErrorKind.slateIdTaken || !await _isCancelled(e.txId)) rethrow;
      approval.renew();
      return call();
    }
  }

  Future<bool> _isCancelled(int? txId) async {
    if (txId == null) return false;
    try {
      final tx = (await transactions(refresh: false)).where((t) => t.id == txId).firstOrNull;
      return tx != null && tx.status == TxStatus.cancelled && !tx.needsSpendBack && !tx.repostable;
    } on Object catch (e) {
      logWarn('send', 'the earlier payment was not read: ${e.runtimeType}');
      return false;
    }
  }
  // Every call that chooses coins passes [heldOutputs] to LEPIC: sends through [_optionsFor] or
  // [estimateMax], invoice payments and request files through [_heldOnly]; a non-empty set turns
  // LEPIC's default, null, into the standard options with the exclusion. Split and Consolidate
  // take no exclusion in LEPIC, so they wait while any coin is held ([_noneHeld]). The calls
  // that spend ask the linked devices first ([_askHeld]); estimates use what is known.
  @override
  Set<String> heldOutputs = const {};

  @override
  Future<void> Function()? beforeSpend;

  // LEPIC's kernel lookup. A failure stays a failure: the linked devices read it as "unknown",
  // never as "absent" (null), which would end payments that are still on their way.
  @override
  Future<KernelLocation?> kernelOnChain(String excessHex, {int? minHeight}) => _guard(() async {
    final found = await _wallet.kernelOnChain(
      excess: excessHex,
      minHeight: minHeight == null ? null : BigInt.from(minHeight),
    );
    return found == null ? null : KernelLocation(height: found.height.toInt(), mmrIndex: found.mmrIndex.toInt());
  });

  /// Asks [beforeSpend] what other devices hold. It never fails or stops the payment.
  Future<void> _askHeld() async {
    try {
      await beforeSpend?.call();
    } on Object catch (error) {
      logWarn('send', 'linked devices not asked: ${error.runtimeType}');
    }
  }

  /// [_optionsFor] for a call that spends: the linked devices are asked first.
  Future<lepic.SendOptions?> _spendOptions(BigInt amount, BigInt minimumConfirmations, [SendOptions? options]) async {
    await _askHeld();
    return _optionsFor(amount, minimumConfirmations, options);
  }

  /// [_heldOnly] for a call that spends: the linked devices are asked first.
  Future<lepic.SendOptions?> _spendHeldOnly({required BigInt? maxFee}) async {
    await _askHeld();
    return _heldOnly(maxFee: maxFee);
  }

  /// LEPIC's default options, or the standard ones without the [heldOutputs] and with [maxFee].
  /// A paid invoice or request keeps the slate id of whoever asked.
  lepic.SendOptions? _heldOnly({BigInt? maxFee}) =>
      heldOutputs.isEmpty && maxFee == null ? null : lepicSendOptions(SendOptions.standard, exclude: heldOutputs, maxFee: maxFee);

  /// Split and Consolidate spend every spendable coin: refused while another device holds some.
  void _noneHeld(String what) {
    if (heldOutputs.isEmpty) return;
    throw WalletError(kind: WalletErrorKind.walletBusy, message: '$what waits: coins are held by a linked device');
  }

  /// The caller's [options] when they have a plan. Else send-all when [amount] is still the
  /// wallet's maximum, checked again now: a max remembered from before the balance changed must
  /// not turn a typed amount into a send-all. Null (LEPIC's default) otherwise. The approval in
  /// [options] goes along either way.
  Future<lepic.SendOptions?> _optionsFor(
    BigInt amount,
    BigInt minimumConfirmations, [
    SendOptions? options,
  ]) async {
    if (options?.plan != null) return lepicSendOptions(options!, exclude: heldOutputs);
    final approval = options?.approval;
    final standard = heldOutputs.isEmpty && approval == null
        ? null
        : lepicSendOptions(_withApproval(SendOptions.standard, approval), exclude: heldOutputs);
    if (_maxAmount == null || amount != _maxAmount) return standard;
    final now = await _wallet.estimateMax(
      minimumConfirmations: minimumConfirmations,
      options: _sendAll(),
    );
    _maxAmount = now.amount;
    return now.amount == amount ? _sendAll(approval) : standard;
  }

  @override
  Future<Slate> createSendSlate({
    required BigInt amount,
    required BigInt minimumConfirmations,
    String? message,
    SendOptions? options,
  }) => _nodeGuard('send file', () async {
    final slate = await _approved(
      options?.approval,
      () async => _wallet.createSendSlate(
        amount: amount,
        minimumConfirmations: minimumConfirmations,
        message: _message(message),
        options: await _spendOptions(amount, minimumConfirmations, options),
      ),
    );
    return Slate(slateId: slate.slateId, json: slate.json);
  });

  @override
  Future<String> epicboxAddress() => _guard(_wallet.epicboxAddress);

  @override
  Future<String> fingerprint() => _guard(_wallet.fingerprint);

  @override
  Future<FeeEstimate> estimateFee({
    required BigInt amount,
    required BigInt minimumConfirmations,
    SendOptions? options,
  }) => _nodeGuard('fee estimate', () async {
    final e = await _wallet.estimateFee(
      amount: amount,
      minimumConfirmations: minimumConfirmations,
      options: await _optionsFor(amount, minimumConfirmations, options),
    );
    return lepicFeeEstimate(e);
  });

  @override
  Future<FeeEstimate> estimateMax({required BigInt minimumConfirmations}) =>
      _nodeGuard('max estimate', () async {
        final e = await _wallet.estimateMax(
          minimumConfirmations: minimumConfirmations,
          options: _sendAll(),
        );
        _maxAmount = e.amount;
        return lepicFeeEstimate(e);
      });

  @override
  Future<List<WalletOutput>> outputs() => _guard(() async {
    final list = await _wallet.outputs();
    return [for (final o in list) lepicWalletOutput(o)];
  });

  /// Split into [outputs] outputs: all spendable outputs into that many. [approval] when it is
  /// made, none for an estimate.
  static lepic.SelfSendRequest _splitRequest(int outputs, [Approval? approval]) => lepic.SelfSendRequest(
    inputs: lepic.SelfInputs.all,
    named: const [],
    outputs: lepic.SelfOutputs.count,
    count: outputs,
    amounts: Uint64List(0),
    slateId: approval?.slateId,
    maxFee: approval?.maxFee,
  );

  @override
  Future<FeeEstimate> estimateSplit({
    required int outputs,
    required BigInt minimumConfirmations,
  }) => _nodeGuard('split estimate', () async {
    _noneHeld('split');
    return lepicFeeEstimate(
      await _wallet.estimateSendToSelf(
        request: _splitRequest(outputs),
        minimumConfirmations: minimumConfirmations,
      ),
    );
  });

  @override
  Future<SelfSentTx> splitOutputs({
    required int outputs,
    required BigInt minimumConfirmations,
    Approval? approval,
  }) => _nodeGuard('split', () async {
    await _askHeld();
    _noneHeld('split');
    return lepicSelfSentTx(
      await _approved(
        approval,
        () => _wallet.sendToSelf(
          request: _splitRequest(outputs, approval),
          minimumConfirmations: minimumConfirmations,
        ),
      ),
    );
  });

  @override
  Future<FeeEstimate> estimateConsolidate({
    required BigInt minimumConfirmations,
  }) => _nodeGuard('consolidate estimate', () async {
    _noneHeld('consolidate');
    return lepicFeeEstimate(
      await _wallet.estimateSendToSelf(
        request: _splitRequest(1),
        minimumConfirmations: minimumConfirmations,
      ),
    );
  });

  @override
  Future<SelfSentTx> consolidateOutputs({
    required BigInt minimumConfirmations,
    Approval? approval,
  }) => _nodeGuard('consolidate', () async {
    await _askHeld();
    _noneHeld('consolidate');
    return lepicSelfSentTx(
      await _approved(
        approval,
        () => _wallet.sendToSelf(
          request: _splitRequest(1, approval),
          minimumConfirmations: minimumConfirmations,
        ),
      ),
    );
  });

  @override
  Future<void> setServers({required WalletConfig config}) => _guard(() async {
    await _wallet.setServers(
      config: await LepicWalletService._lepicConfig(
        config,
        '${config.dataDir}${Platform.pathSeparator}lepic',
      ),
    );
    nodeUrl = config.nodeUrl;
    nodeApiSecret = config.nodeApiSecret;
  });

  @override
  void dropNodeConnections() {
    try {
      _wallet.dropNodeConnections();
    } catch (error) {
      // A locked wallet has nothing to drop.
      logInfo('node', 'connections not dropped: ${error.runtimeType}');
    }
  }

  @override
  Future<NodeTip> nodeTipFor({required WalletConfig config}) =>
      _guard(() async {
        // Node only: the node in use alone, not the others of the list (their checks).
        NetGate.dial(NetDial.http, config.nodeUrl);
        final tip = await _wallet.nodeTipFor(
          config: await LepicWalletService._lepicConfig(config, config.dataDir),
        );
        return NodeTip(
          height: tip.height,
          nodeVersion: tip.nodeVersion,
          readyForTxs: tip.readyForTxs,
        );
      });

  @override
  Future<TxEntry> finalizeAndPost({required String slateJson}) =>
      _nodeGuard(
        'finalize',
        () => _finished(
          () async {
            final slate = jsonDecode(slateJson) as Map<String, Object?>;
            return (id: slate['id'] as String?, stage: slate['sta'] == 'I2' ? lepic.SlateStage.i2 : null);
          },
          () => _posted(() => _wallet.finalizeAndPost(slateJson: slateJson)),
        ),
      );

  @override
  Future<TxEntry> sendEpicbox({
    required BigInt amount,
    required BigInt minimumConfirmations,
    required String address,
    String? message,
    SendOptions? options,
  }) => _epicboxGuard('send over Epicbox', () async {
    final tx = await _counted(
      () => _approved(
        options?.approval,
        () async => _wallet.sendEpicbox(
          amount: amount,
          minimumConfirmations: minimumConfirmations,
          address: lepicEpicboxAddress(address),
          message: _message(message),
          options: await _spendOptions(amount, minimumConfirmations, options),
        ),
      ),
    );
    return _sentEntry(tx, counterparty: address);
  });

  /// The sends under way, each with the row it sends again or, for a new one, when it began:
  /// LEPIC calls a row undelivered until its first attempt ends, which is not known yet.
  final _sends = <({int? txId, int since})>[];

  /// Whether a send of [d] itself runs right now; every other row keeps its status.
  bool _isSending(lepic.TransactionDetails d) =>
      _sends.any((s) => s.txId == null ? d.createdAtMs >= s.since : s.txId == d.txId);

  /// Runs [send], of a new row or again of [txId], counted in [_sends].
  Future<T> _counted<T>(Future<T> Function() send, {int? txId}) async {
    final running = (txId: txId, since: DateTime.now().millisecondsSinceEpoch);
    _sends.add(running);
    try {
      return await send();
    } finally {
      _sends.remove(running);
    }
  }

  /// [resend], a send again of payment [txId]. LEPIC refuses it once a recovery of the payment
  /// is stored, open or failed (send.rs resendable_slate, NotResendable; the contact outbox
  /// answers UnknownTransaction): that refusal says so ([WalletErrorKind.resendRecovered]). It
  /// refuses a signed payment past its cutoff the same way ([WalletErrorKind.signedPastLimit]).
  Future<T> _resendOf<T>(int? txId, Future<T> Function() resend) async {
    try {
      return await resend();
    } on lepic.WalletError catch (error) {
      if (txId != null &&
          (error.kind == lepic.WalletErrorKind.invalidArgument || error.kind == lepic.WalletErrorKind.noSlateToSend)) {
        final row = await _wallet.transaction(txId: txId).then<lepic.TransactionDetails?>((d) => d, onError: (Object _) => null);
        if (row?.recovery != null) {
          throw const WalletError(kind: WalletErrorKind.resendRecovered, message: 'a recovery of this payment is stored');
        }
        if (row != null) {
          final entry = lepicTxEntry(row);
          final tip = (await _wallet.summary(refresh: false)).lastConfirmedHeight;
          if (entry.signedPastLimit(tip)) throw pastLimitError(entry) ?? error;
        }
      }
      rethrow;
    }
  }

  /// Payment [txId]'s current message, posted again to [contact]'s mailbox.
  Future<bool> _postPayment(String contact, int txId) =>
      _wallet.contactPostSlate(contactId: contact, txId: txId, purpose: lepic.SlatePurpose.payment, relayMode: lepicRelayMode());

  @override
  Future<bool> sendAgain({required String key}) async {
    final row = await _guard(() async => _wallet.transaction(txId: await _txIdOf(key)));
    final txId = row.txId;
    // LEPIC files a contact's payment under Epicbox too, with no address of its own.
    if (row.transport != 'file' && row.counterparty != null) {
      await _epicboxGuard('resend over Epicbox', () => _counted(txId: txId, () => _resendOf(txId, () => _wallet.resendEpicbox(txId: txId))));
      return true;
    }
    // To a contact or an epic1 address.
    return _mailboxGuard(
      'send a payment again',
      () => _counted(
        txId: txId,
        () => _resendOf(txId, () async {
          final contact = await _wallet.contactOfTransaction(txId: txId);
          if (contact != null) return _postPayment(contact, txId);
          final paid = await _wallet.epic1PostNext(slateId: row.slateId ?? '', relayMode: lepicRelayMode());
          return paid.posted != null;
        }),
      ),
    );
  }

  @override
  Stream<ListenerEvent> startListener() => _epicboxStream('listener', () => _listenerEvents(_wallet.startListener()));

  Stream<ListenerEvent> _listenerEvents(Stream<lepic.ListenerEvent> events) => events.map(lepicListenerEvent);

  @override
  Stream<ListenerEvent> startListenerVia({required String group, int? waitingEveryS}) => _epicboxStream(
    'listener',
    () => _listenerEvents(_wallet.startListenerVia(via: lepic.ListenVia(group: group, waitingEveryS: waitingEveryS))),
  );

  @override
  List<PushSession> pushSessions() => _wallet.isDisposed
      ? const <PushSession>[]
      : [for (final v in _guardSync(_wallet.epicboxSessions)) _pushSessionOf(v)];

  @override
  Stream<PushEvent> watchPushSessions() => _guardStream(_wallet.watchEpicboxSessions()).map(
    (e) => PushEvent(
      kind: e.kind == lepic.EpicboxSessionEventKind.mailQueued ? PushEventKind.mailQueued : PushEventKind.state,
      relay: e.relay,
      group: e.group,
      state: e.state == null ? null : _pushStateOf(e.state!),
    ),
  );

  static PushState _pushStateOf(lepic.EpicboxSessionState s) => switch (s) {
    lepic.EpicboxSessionState.connecting => PushState.connecting,
    lepic.EpicboxSessionState.attached => PushState.attached,
    lepic.EpicboxSessionState.reconnecting => PushState.reconnecting,
    lepic.EpicboxSessionState.paused => PushState.paused,
    lepic.EpicboxSessionState.notOffered => PushState.notOffered,
    lepic.EpicboxSessionState.stopped => PushState.stopped,
  };

  static PushSession _pushSessionOf(lepic.EpicboxSessionView v) => PushSession(
    relay: v.relay,
    group: v.group,
    state: _pushStateOf(v.state),
    socketsOpened: v.socketsOpened.toInt(),
    attaches: v.attaches.toInt(),
    resumes: v.resumes.toInt(),
    mails: v.mails.toInt(),
    duplicates: v.duplicates.toInt(),
    stallReconnects: v.stallReconnects.toInt(),
  );

  @override
  Future<void> stopListener() async {
    if (!_wallet.isDisposed) _guardSync(_wallet.stopListener);
  }

  @override
  Future<void> pauseNetwork() async {
    if (!_wallet.isDisposed) _guardSync(_wallet.pauseNetwork);
  }

  @override
  Future<void> resumeNetwork() async {
    if (!_wallet.isDisposed) _guardSync(_wallet.resumeNetwork);
  }

  @override
  Future<void> reconnectNetwork() async {
    if (!_wallet.isDisposed) _guardSync(_wallet.reconnectNetwork);
  }

  @override
  Future<HttpSent> sendHttp({
    required BigInt amount,
    required BigInt minimumConfirmations,
    required String url,
    required bool allowPlainHttp,
    String? message,
    SendOptions? options,
  }) => _nodeGuard('send over HTTP', () async {
    final to = await _directUrl(url, 'send over HTTP');
    final tx = await _counted(
      () => _approved(options?.approval, () => _directWhenLocal(to, () async => _wallet.sendHttp(
        amount: amount,
        minimumConfirmations: minimumConfirmations,
        url: to,
        allowPlainHttp: allowPlainHttp,
        message: _message(message),
        options: await _spendOptions(amount, minimumConfirmations, options),
      ))),
    );
    return HttpSent(txId: tx.txId, slateId: tx.slateId, posted: tx.posted);
  });

  @override
  Future<HttpSent> resendHttp({
    required int txId,
    required String url,
    required bool allowPlainHttp,
  }) => _nodeGuard('resend over HTTP', () async {
    final to = await _directUrl(url, 'resend over HTTP');
    final tx = await _counted(
      txId: txId,
      () => _resendOf(txId, () => _directWhenLocal(to, () => _wallet.resendHttp(
        txId: txId,
        url: to,
        allowPlainHttp: allowPlainHttp,
      ))),
    );
    return HttpSent(txId: tx.txId, slateId: tx.slateId, posted: tx.posted);
  });

  @override
  Stream<HttpListenerEvent> startHttpListener({
    required HttpExposure exposure,
    required int port,
  }) => NetGate.torOnly && exposure == HttpExposure.internet
      // Tor only: no clearnet listener; one on 127.0.0.1 behind the onion stays.
      ? Stream.error(const NetBlocked(NetworkMode.torOnly, 'HTTP listener'))
      // Node only and Kill switch: no Link listener at all.
      : _netStream(
          'HTTP listener',
          () => _wallet
              // No coinbase building for a mining node from the phone's listener.
              .startHttpListener(exposure: _lepicExposure(exposure), port: port, coinbase: lepic.HttpCoinbase.off)
              .map(lepicHttpEvent),
        );

  @override
  Future<void> stopHttpListener() async {
    if (!_wallet.isDisposed) _guardSync(_wallet.stopHttpListener);
  }

  @override
  Future<String> signDeviceLink(List<int> transcript) =>
      _guard(() async => _hexOf(await _wallet.deviceLinkSign(transcript: transcript)));

  @override
  Future<bool> verifyDeviceLink({required List<int> transcript, required String signature}) async {
    final bytes = _bytesOfHex(signature);
    if (bytes == null) return false;
    return _guard(() => _wallet.deviceLinkVerify(transcript: transcript, signature: bytes));
  }

  static String _hexOf(List<int> bytes) => [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();

  /// [hex] as bytes, or null for anything but an even run of hex digits.
  static Uint8List? _bytesOfHex(String hex) {
    if (hex.isEmpty || hex.length.isOdd || !RegExp(r'^[0-9a-fA-F]+$').hasMatch(hex)) return null;
    return Uint8List.fromList([for (var i = 0; i < hex.length; i += 2) int.parse(hex.substring(i, i + 2), radix: 16)]);
  }

  @override
  Future<String> onionAddress() => _guard(_wallet.onionAddress);

  @override
  Stream<TorEvent> startTor({required String torBinary, String? libDir}) =>
      // Tor carries the node in Node only (the user's switch) and publishes no onion there, so
      // no Link listener runs behind it; Kill switch starts none.
      _nodeStream('tor', () =>
        _wallet
            .startTor(torBinary: torBinary, libDir: libDir, publishOnion: torPublishesOnion)
            .map(lepicTorEvent),
      );

  @override
  Future<void> stopTor() async {
    if (!_wallet.isDisposed) _guardSync(_wallet.stopTor);
  }

  @override
  Future<void> setEpicboxOverTor(bool on) async {
    if (!_wallet.isDisposed) {
      _guardSync(() => _wallet.setEpicboxOverTor(enabled: on));
    }
  }

  @override
  Future<void> setNodeAndHttpOverTor(bool on) async {
    if (_wallet.isDisposed) return;
    _httpOverTor = on;
    _guardSync(() {
      _wallet.setNodeOverTor(enabled: on);
      if (_directSends == 0) _wallet.setHttpOverTor(enabled: on);
    });
  }

  /// HTTP sends over Tor as [setNodeAndHttpOverTor] last set it (on when the wallet opens).
  bool _httpOverTor = true;

  /// Plain http sends to the local network running now with HTTP over Tor turned off for them.
  int _directSends = 0;

  /// [call] for a send to [url]: plain http to this device or the local network goes direct
  /// while HTTP sends go over Tor (tor cannot reach the local network), then they go over Tor
  /// again. One send runs at a time from Send; another http send meanwhile would go direct too.
  Future<T> _directWhenLocal<T>(String url, Future<T> Function() call) async {
    // This device stays direct in LEPIC itself; only the local network needs HTTP over Tor off.
    if (!_httpOverTor || !plainHttpOffNow || NetGate.torOnly || urlHostScope(url) != HostScope.network || !plainHttpGoesDirect(url)) return call();
    _directSends++;
    _guardSync(() => _wallet.setHttpOverTor(enabled: false));
    try {
      return await call();
    } finally {
      _directSends--;
      if (_directSends == 0 && !_wallet.isDisposed) _guardSync(() => _wallet.setHttpOverTor(enabled: _httpOverTor));
    }
  }

  @override
  Future<void> expectTor() async {
    if (!_wallet.isDisposed) _guardSync(_wallet.expectTor);
  }

  @override
  Future<bool> epicboxThroughTor() async =>
      !_wallet.isDisposed && _guardSync(_wallet.epicboxThroughTor);

  @override
  Future<void> setOnionRoutes(List<TorOnionRoute> routes) async {
    if (_wallet.isDisposed) return;
    _guardSync(
      () => _wallet.setOnionRoutes(
        routes: [
          for (final r in routes)
            lepic.OnionRoute(
              host: r.host,
              port: r.port,
              onion: r.onion,
              onionPort: r.onionPort,
            ),
        ],
      ),
    );
  }

  @override
  Future<void> refreshTor({required bool networkChanged}) =>
      _nodeNetGuard('tor refresh', () => _wallet.refreshTor(networkChanged: networkChanged));

  @override
  Future<void> torNetworkLost() => _guard(() => _wallet.torNetworkLost());

  @override
  Future<TorStatus> torStatus() async {
    if (_wallet.isDisposed) return TorStatus.off;
    final s = _guardSync(_wallet.torStatus);
    return TorStatus(
      kind: switch (s.kind) {
        lepic.TorStatusKind.off => TorStatusKind.off,
        lepic.TorStatusKind.starting => TorStatusKind.starting,
        lepic.TorStatusKind.bootstrapped => TorStatusKind.bootstrapped,
        lepic.TorStatusKind.publishing => TorStatusKind.publishing,
        lepic.TorStatusKind.ready => TorStatusKind.ready,
      },
      progress: s.progress,
      onion: s.onion,
      failure: _torFailure(s.failure),
      socksPort: s.socksPort,
    );
  }

  @override
  Future<HttpSent> sendTor({
    required BigInt amount,
    required BigInt minimumConfirmations,
    required String onion,
    String? message,
    SendOptions? options,
  }) => _netGuard('send over Tor', () async {
    final tx = await _counted(
      () => _approved(
        options?.approval,
        () async => _wallet.sendTor(
          amount: amount,
          minimumConfirmations: minimumConfirmations,
          onion: onion,
          message: _message(message),
          options: await _spendOptions(amount, minimumConfirmations, options),
        ),
      ),
    );
    return HttpSent(txId: tx.txId, slateId: tx.slateId, posted: tx.posted);
  });

  @override
  Future<HttpSent> resendTor({required int txId, required String onion}) =>
      _netGuard('resend over Tor', () async {
        final tx = await _counted(
          txId: txId,
          () => _resendOf(txId, () => _wallet.resendTor(txId: txId, onion: onion)),
        );
        return HttpSent(txId: tx.txId, slateId: tx.slateId, posted: tx.posted);
      });

  @override
  Future<ReceivedSlate> receiveSlate({required String slateJson}) => _nodeGuard('receive file', 
    () async =>
        lepicReceivedSlate(await _wallet.receiveSlate(slateJson: slateJson)),
  );

  @override
  Stream<ScanProgress> scan({
    BigInt? startHeight,
    bool deleteUnconfirmed = false,
  }) => _nodeStream('scan', () =>
    _wallet
        .scan(startHeight: startHeight, deleteUnconfirmed: deleteUnconfirmed)
        // cancelScan ends the stream with `cancelled`: a stop, not a failure.
        .handleError(
          (Object _) {},
          test: (e) =>
              e is lepic.WalletError &&
              e.kind == lepic.WalletErrorKind.cancelled,
        )
        .map(
          (p) => ScanProgress(
            percent: p.percent,
            message: p.message,
            finished: p.finished,
            result: switch (p.result) {
              final r? => ScanResult(
                resumed: r.resumed,
                found: r.found.toInt(),
                restored: r.restored.toInt(),
                revived: r.revived.toInt(),
                unlocked: r.unlocked.toInt(),
                deleted: r.deleted.toInt(),
                report: switch (r.report) {
                  final rep? => ScanReport(
                    decided: rep.decided,
                    onChain: rep.onChain,
                    conflicts: [
                      for (final c in rep.conflicts)
                        ScanConflict(
                          txId: c.txId,
                          change: c.change,
                          locked: c.locked,
                          action: _scanActionOf(c.action),
                          cancelled: switch (c.cancelled) {
                            final o? => _cancelOutcomeOf(o),
                            null => null,
                          },
                          kept: switch (c.kept) {
                            final k? => _scanKeptOf(k),
                            null => null,
                          },
                        ),
                    ],
                  ),
                  null => null,
                },
              ),
              null => null,
            },
          ),
        ),
  );

  @override
  void cancelScan() {
    if (!_wallet.isDisposed) _guardSync(_wallet.cancelScan);
  }

  @override
  Future<bool> restoreScanRequired() => _guard(_wallet.restoreScanRequired);

  /// LEPIC counts balances with its own confirmations and reports them in the summary
  /// (`countedConfirmationsProvider`), so [minimumConfirmations] changes nothing.
  @override
  Future<WalletSummary> summary({
    required bool refresh,
    required BigInt minimumConfirmations,
  }) => _guard(() async {
    if (refresh) NetGate.checkNode('refresh');
    final s = _summary(await _wallet.summary(refresh: refresh));
    if (refresh && s.validatedWithNode) _recordActivity(s.lastConfirmedHeight);
    return s;
  });

  @override
  Future<int> minimumConfirmations() =>
      _guard(() async => (await _wallet.minimumConfirmations()).toInt());

  /// LEPIC stores the count per wallet, re-splits every balance and emits balance events. The
  /// core refuses only 0; the app keeps 1–30 ([minMinimumConfirmations]) and refuses the rest
  /// as [WalletErrorKind.invalidArgument] before the call.
  @override
  Future<void> setMinimumConfirmations(int count) => _guard(() {
    if (count < minMinimumConfirmations || count > maxMinimumConfirmations) {
      throw WalletError(kind: WalletErrorKind.invalidArgument, message: 'minimum confirmations $count is not 1 to 30');
    }
    return _wallet.setMinimumConfirmations(count: BigInt.from(count));
  });

  /// As the old core: with the node out of reach the refresh still ends with the local balances,
  /// marked as not checked with the node, so Home shows them instead of an error.
  @override
  Stream<RefreshProgress> refresh({
    required BigInt minimumConfirmations,
  }) async* {
    NetGate.checkNode('refresh');
    try {
      // `await for`, not `yield*`: only it raises the stream's error here.
      await for (final p in _guardStream(_wallet.refresh())) {
        final summary = p.summary == null ? null : _summary(p.summary!);
        if (summary != null && summary.validatedWithNode) _recordActivity(summary.lastConfirmedHeight);
        // A partial refresh: the next one decides the payments left. Shown by both platforms.
        if (summary != null && summary.partial) logWarn('sync', 'refresh partial: ${summary.skippedPayments} payments not checked');
        yield RefreshProgress(percent: p.percent, message: p.message, summary: summary);
      }
    } on WalletError catch (error) {
      if (error.kind != WalletErrorKind.nodeUnreachable) rethrow;
      // Locked while the node did not answer: the handle is gone and has nothing left to read.
      if (_wallet.isDisposed) return;
      final local = _summary(
        await _guard(() => _wallet.summary(refresh: false)),
      );
      yield RefreshProgress(
        percent: 100,
        message: 'Could not reach the node',
        summary: WalletSummary(
          lastConfirmedHeight: local.lastConfirmedHeight,
          minimumConfirmations: local.minimumConfirmations,
          total: local.total,
          spendable: local.spendable,
          awaitingConfirmation: local.awaitingConfirmation,
          awaitingFinalization: local.awaitingFinalization,
          immature: local.immature,
          locked: local.locked,
          validatedWithNode: false,
        ),
      );
    }
  }

  @override
  Future<List<TxEntry>> transactions({required bool refresh}) =>
      _guard(() async {
        if (refresh) {
          NetGate.checkNode('refresh');
          await _wallet.summary(refresh: true);
        }
        final live = await _live();
        await _markEpic1Received(live);
        await _noteRates(live);
        final txs = _history.transactions(live);
        if (!refresh) return txs;
        // Listener payments waiting too long, or too many (listener_receives.dart).
        final expired = listenerReceivesToCancel(txs, DateTime.now());
        if (expired.isEmpty) return txs;
        var cancelled = 0;
        for (final id in expired) {
          try {
            await _wallet.cancelTransaction(txId: id);
            cancelled++;
          } on Object catch (e) {
            logWarn('history', 'listener payment not cancelled: ${e.runtimeType}');
          }
        }
        logInfo('history', 'listener payments cancelled: $cancelled');
        return cancelled == 0 ? txs : _history.transactions(await _live());
      });

  /// Slate ids of received file rows already looked up in LEPIC's epic1 answers.
  final Set<String> _epic1Looked = {};

  /// Marks the received rows of [live] that answered an epic1 link ([Meta.epic1Payments]):
  /// LEPIC lists them as file receives. Looks up each new row once a session; never fails
  /// the listing.
  Future<void> _markEpic1Received(List<TxEntry> live) async {
    final marks = _history.meta.epic1Payments;
    final fresh = {
      for (final t in live)
        if (t.kind == TxKind.received && t.transport == 'file' && t.slateId != null &&
            !marks.containsKey(t.slateId) && !_epic1Looked.contains(t.slateId))
          t.slateId!,
    };
    if (fresh.isEmpty) return;
    try {
      final answered = {for (final a in await _wallet.epic1Answers()) a.slateId};
      _epic1Looked.addAll(fresh);
      await _history.recordEpic1(fresh.where(answered.contains), Epic1Via.link);
    } on Object catch (e) {
      logWarn('history', 'epic1 answers not read (${e.runtimeType})');
    }
  }

  /// Notes the price the app shows against each new payment of [live] ([Meta.paymentRates]),
  /// when there is one; never fails the listing.
  Future<void> _noteRates(List<TxEntry> live) async {
    try {
      final rate = paymentRateNow();
      final ids = paymentsToRate(live, _history.meta.paymentRates.keys.toSet(), rate, DateTime.now());
      if (rate != null && ids.isNotEmpty) await _history.recordRates(ids, rate);
    } on Object catch (e) {
      logWarn('history', 'payment price not saved (${e.runtimeType})');
    }
  }

  /// Saves how the epic1 exchange [slateId] went; a failed write is logged, never thrown.
  Future<void> _markEpic1(String slateId, Epic1Via via) async {
    try {
      await _history.recordEpic1([slateId], via);
    } on Object catch (e) {
      logWarn('history', 'epic1 mark not saved (${e.runtimeType})');
    }
  }

  /// Records whether a route [took] the answer of the request paid under [slateId], as the reply
  /// of a paid invoice is; its lists and page read it. A route that took it stays recorded when a
  /// later post fails, and so does the payment's own end. An answer to a send code pays nothing.
  Future<void> _notePosted(String slateId, {required bool took}) async {
    try {
      final known = _history.paidInvoiceRecord(slateId)?.status;
      if (known != null && !(took && known == InvoiceStatus.replyFailed)) return;
      if (await _paidInvoice(slateId) == null) return;
      await _history.putPaidInvoice(slateId, took ? InvoiceStatus.replied : InvoiceStatus.replyFailed);
      if (!_invoiceEvents.isClosed) _invoiceEvents.add(InvoiceEvent(kind: InvoiceEventKind.deliveryChanged, slateId: slateId));
    } on Object catch (e) {
      logWarn('history', 'in-person post not saved (${e.runtimeType})');
    }
  }

  /// LEPIC stores heights and times as it confirms, so nothing is left to fill in.
  @override
  Future<int> enrichHistory() async => 0;

  @override
  Future<void> setTxNote({required String key, String? note}) =>
      _guard(() async => _history.setNote(await _live(), key, note));

  @override
  Future<void> setTxLabel({required String key, String? label}) =>
      _guard(() async => _history.setLabel(await _live(), key, label));

  @override
  Future<void> setTxDetails({
    required String key,
    String? counterparty,
    String? transport,
    String? note,
  }) => _guard(
    () async => _history.setDetails(
      await _live(),
      key,
      counterparty: counterparty,
      transport: transport,
      note: note,
    ),
  );

  @override
  Future<List<Contact>> contacts() async => _history.contacts();

  @override
  Future<Contact> saveContact({required Contact contact}) =>
      _history.saveContact(contact);

  @override
  Future<void> deleteContact({required String id}) =>
      _history.deleteContact(id);

  @override
  Future<List<String>> favouriteContacts() async => [..._history.favourites()];

  @override
  Future<void> setFavouriteContact({required String id, required bool favourite}) =>
      _history.setFavourite(id, favourite);

  @override
  Chain get chain => _history.chain;

  /// The history as a `.wfeh` file LEPIC seals under a key from the seed, so only a wallet
  /// with the same recovery phrase opens it.
  @override
  Future<Uint8List> exportHistory({String? walletName, Map<String, Object?>? settings}) => _guard(() async {
    final payload = _history.exportPayload(
      await _live(),
      walletFp: walletFingerprint(await _wallet.epicboxAddress()),
      appVersion: historyAppVersion,
      lastConfirmedHeight: (await _wallet.summary(refresh: false))
          .lastConfirmedHeight,
    );
    final pairings = await _pairing.exportBackup();
    final full = (pairings == null ? payload : payload.withPairings(pairings))
        .withExtras(walletName: walletName, settings: settings);
    return _wallet.sealAppData(payload: full.encode());
  });

  @override
  Future<String> exportHistoryCsv({TxRates? rates}) => _guard(() async {
    final summary = await _wallet.summary(refresh: false);
    return _history.csv(
      await _live(),
      summary.lastConfirmedHeight,
      target: summary.minimumConfirmations.toInt(),
      rates: rates,
    );
  });

  @override
  Future<ImportReport> importHistory({
    required Uint8List data,
    Map<String, bool>? useBackup,
  }) => _guard(() async {
        final payload = HistoryPayload.decode(await _openHistoryFile(data));
        final report = await _history.importPayload(
          payload,
          await _live(),
          walletFp: walletFingerprint(await _wallet.epicboxAddress()),
          useBackup: useBackup,
          // The contact form's checks, as the contacts file import uses.
          checks: AddressChecks(
            epicbox: (a) => lepic.validateEpicboxAddress(
              address: lepicEpicboxAddress(a),
              chain: _lepicChain(_history.chain),
            ),
            onion: (a) => lepic.validateOnionAddress(address: a),
          ),
        );
        if (!report.applied) return report;
        // Restored pairings may still be in use on the device the backup came from.
        final pairings = await _pairing.importBackup(payload.pairings);
        return report.withPairings(pairings, otherDevice: pairings);
      });

  @override
  Future<LegacyHistoryImport> importLegacyHistory({
    required String sourceDir,
    Map<String, bool>? useOldWallet,
  }) => _guard(() async {
    final r = await _wallet.importLegacyHistory(sourceDir: sourceDir);
    final status = switch (r.status) {
        lepic.LegacyImportStatus.imported => LegacyHistoryStatus.imported,
        lepic.LegacyImportStatus.alreadyImported =>
          LegacyHistoryStatus.alreadyImported,
        lepic.LegacyImportStatus.noHistory => LegacyHistoryStatus.noHistory,
        lepic.LegacyImportStatus.oldFormat => LegacyHistoryStatus.oldFormat,
        lepic.LegacyImportStatus.unreadable => LegacyHistoryStatus.unreadable,
        lepic.LegacyImportStatus.sourceBusy => LegacyHistoryStatus.sourceBusy,
        lepic.LegacyImportStatus.tooLarge => LegacyHistoryStatus.tooLarge,
        lepic.LegacyImportStatus.otherWallet => LegacyHistoryStatus.otherWallet,
        lepic.LegacyImportStatus.otherHistory =>
          LegacyHistoryStatus.otherHistory,
    };
    // What the user typed for a payment a scan found, against what the old wallet recorded
    // for it: the same per-field choice as a history backup, Mine unless they say otherwise.
    final read =
        status == LegacyHistoryStatus.imported ||
        status == LegacyHistoryStatus.alreadyImported;
    final live = read ? await _live() : const <TxEntry>[];
    final List<ImportConflict> conflicts =
        read ? _history.legacyConflicts(live) : const [];
    var replaced = 0;
    if (conflicts.isNotEmpty) {
      if (useOldWallet == null) {
        return LegacyHistoryImport(
          status: status,
          transactions: r.transactions,
          conflicts: conflicts,
          applied: false,
        );
      }
      replaced = await _history.resolveLegacyConflicts(live, useOldWallet);
    }
    return LegacyHistoryImport(
      status: status,
      transactions: r.transactions,
      linked: r.linked,
      skipped: r.skipped,
      replaced: replaced,
    );
  });

  /// LEPIC's answer for a history file, in the old core's sentences the UI translates.
  Future<Uint8List> _openHistoryFile(Uint8List data) async {
    try {
      final payload = await _wallet.openAppData(file: data);
      // A wallet's own sealed archive or key opens with the same key, but is no history file.
      if (isSealedAppPayload(payload)) throw historyError(historyNotOurs);
      return payload;
    } on lepic.WalletError catch (e) {
      throw switch (e.kind) {
        lepic.WalletErrorKind.foreignAppData => historyError(
          historyOtherWallet,
        ),
        lepic.WalletErrorKind.damagedAppData => historyError(historyDamaged),
        lepic.WalletErrorKind.unsupported => historyError(historyNewer),
        lepic.WalletErrorKind.invalidArgument => historyError(historyNotOurs),
        _ => mapLepicError(e),
      };
    }
  }

  // Invoices from paired contacts (RFC 0002 11). LEPIC keeps the pairings, their mailboxes
  // and the waiting invoices; the app keeps what became of each invoice it paid or issued,
  // in `wfe_meta.json`. Nothing here pays but [payInvoice], which only the
  // review screen calls after the PIN or biometric gate; no event leads to it.

  /// The confirmations LEPIC's balance counts a coin spendable with, so an invoice is paid
  /// from what the balance shows as spendable.
  Future<BigInt> _balanceConfirmations() async =>
      (await _wallet.summary(refresh: false)).minimumConfirmations;

  BigInt get _expirySecs => BigInt.from(invoiceExpiry.inSeconds);

  StreamSubscription<lepic.WalletEvent>? _walletEvents;
  final StreamController<InvoiceEvent> _invoiceEvents =
      StreamController<InvoiceEvent>.broadcast();
  final StreamController<IssuerEvent> _issuerEvents =
      StreamController<IssuerEvent>.broadcast();

  /// The notices about slates this wallet stored nothing of, told in this session.
  final Set<(InvoiceEventKind, String)> _told = {};

  /// Invoices this wallet was asked to pay and has not answered: LEPIC deletes a waiting one
  /// it withdraws, so only this tells a real withdraw from an event about something else.
  final Set<String> _waitingSlates = {};

  /// Events are handled one at a time, so the archive changes in the order LEPIC reported.
  /// A withdrawal and a reconcile of issued invoices take their turn here too.
  Future<void> _eventTail = Future.value();

  /// Runs [step] after every event and step before it.
  Future<T> _inTurn<T>(Future<T> Function() step) {
    final result = _eventTail.then((_) => step());
    _eventTail = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Subscribes to LEPIC's events at the wallet's open, so a notice found by a collect
  /// updates the archive before the app's event goes out.
  void _watchEvents() {
    if (_walletEvents != null || _wallet.isDisposed) return;
    _walletEvents = _wallet.events().listen(
      (e) => unawaited(
        _inTurn(() => _onWalletEvent(e))
        // One failed event must not stop the ones after it.
        .catchError(
          (Object error) =>
              logWarn('invoices', 'invoice event failed: ${error.runtimeType}'),
        ),
      ),
      onError: (Object error) =>
          logWarn('invoices', 'wallet events ended: $error'),
    );
  }

  Future<void> _onWalletEvent(lepic.WalletEvent e) async {
    // The node did not take a finalized send: its row reads "Not on the network" at once, with
    // the repost and cancel the screens already offer, instead of "Posting…" until [postingFor].
    if (e.kind == lepic.WalletEventKind.notPosted) {
      final tx = e.txId;
      if (tx != null) _finalizedSeen[tx] = _settled;
      logWarn('wallet', 'send not posted: ${e.message ?? ''}');
      return;
    }
    // The event stream lagged: the lists are read again and one notice says so.
    if (e.kind == lepic.WalletEventKind.missed) {
      logWarn('wallet', 'events missed: ${e.missed}');
      _pairing.eventsMissed();
      return;
    }
    // LEPIC may have linked a row to its pairing meanwhile.
    _askNoContactAgain();
    try {
      await _pairing.onWalletEvent(e);
    } on Object catch (error) {
      // Only the pairing's notice is lost; an invoice in the same event still counts.
      logWarn('pairing', 'pairing event failed: ${error.runtimeType}');
    }
    final slate = e.slateId;
    // A contact's invoice waits to be paid; its answer's delivery moves the paid invoice.
    if (slate != null) {
      switch (e.kind) {
        case lepic.WalletEventKind.invoiceFromContact:
          _waitingSlates.add(slate);
          if (!_invoiceEvents.isClosed) _invoiceEvents.add(InvoiceEvent(kind: InvoiceEventKind.received, slateId: slate));
          return;
        case lepic.WalletEventKind.outboxDelivered || lepic.WalletEventKind.outboxStuck:
          // Only an answer still on its way moves: a delivery report that comes after the
          // issuer posted the payment (or withdrew the invoice) must not set it back.
          final status = _history.paidInvoiceRecord(slate)?.status;
          if (status == InvoiceStatus.replied || status == InvoiceStatus.replyFailed) {
            await _history.setPaidInvoiceStatus(
              slate,
              e.kind == lepic.WalletEventKind.outboxDelivered ? InvoiceStatus.replied : InvoiceStatus.replyFailed,
            );
          } else if (status != null) {
            return;
          }
          // An invoice this wallet sent, or its answer to one: lists and pages show the delivery.
          if (!_invoiceEvents.isClosed) {
            _invoiceEvents.add(InvoiceEvent(kind: InvoiceEventKind.deliveryChanged, slateId: slate));
          }
          return;
        default:
      }
    }
    final issued = lepicIssuerEvent(e);
    if (issued != null) return _onIssuerEvent(issued.slateId, issued.state);
    final event = lepicInvoiceEvent(e);
    if (event == null) return;
    try {
      switch (event.kind) {
        case InvoiceEventKind.posted:
          final moved = await _history.setPaidInvoiceStatus(
            event.slateId,
            InvoiceStatus.posted,
            kernelExcess: event.kernelExcess,
          );
          // A payment answered without a contact's reply record (a shop's checkout request,
          // another in-person request): no contact sends it a notice, so LEPIC raised this from
          // this wallet's own look in the node's pool.
          if (!moved && await _paidInvoice(event.slateId) != null) {
            await _history.putPaidInvoice(
              event.slateId,
              InvoiceStatus.posted,
              kernelExcess: event.kernelExcess,
            );
          }
        case InvoiceEventKind.withdrawn:
          // Only an invoice this wallet was asked to pay counts: a waiting one, or one it paid.
          final waiting = _waitingSlates.remove(event.slateId);
          if (await _paidInvoice(event.slateId) == null) {
            if (!waiting) return;
          } else {
            // Only a paid one has a record; a waiting one LEPIC deleted itself.
            await _history.setPaidInvoiceStatus(
              event.slateId,
              InvoiceStatus.withdrawn,
            );
          }
        case InvoiceEventKind.received:
          _waitingSlates.add(event.slateId);
        case InvoiceEventKind.declined || InvoiceEventKind.expired:
          _waitingSlates.remove(event.slateId);
        case InvoiceEventKind.unknownInvoicePayment ||
            InvoiceEventKind.unknownSendAnswer ||
            InvoiceEventKind.unknownAnswerRefused ||
            InvoiceEventKind.receiveSuperseded ||
            InvoiceEventKind.paymentRefused:
          // A relay that did not settle the message delivers it again: each is told once per slate.
          if (!_told.add((event.kind, event.slateId))) return;
        case InvoiceEventKind.paymentPosted ||
            InvoiceEventKind.paymentCancelled ||
            InvoiceEventKind.paymentDeclined ||
            InvoiceEventKind.recoveryChanged ||
            InvoiceEventKind.deliveryChanged:
          // LEPIC raises it once per payment and records the report itself.
          break;
      }
    } on WalletError catch (error) {
      logWarn(
        'invoices',
        'could not record an invoice notice: ${error.kind.name}',
      );
    }
    if (!_invoiceEvents.isClosed) _invoiceEvents.add(event);
  }

  @override
  bool get supportsInvoices => true;

  /// LEPIC issues, pays and finishes requests as files for anyone (`issue_invoice_slate`,
  /// `pay_invoice_slate`; `finalize_and_post` takes the answer).
  @override
  bool get supportsRequestFiles => true;

  /// Pays the request (I1) in [slateJson] with LEPIC's `pay_invoice_slate`, which checks the
  /// amount against the one signed into it, and returns the answer (I2).
  @override
  Future<PaidRequestFile> payRequestFile({required String slateJson, required BigInt amount, BigInt? maxFee}) =>
      _nodeGuard('pay request file', () async {
        final paid = await _wallet.payInvoiceSlate(
          slateJson: slateJson,
          amount: amount,
          minimumConfirmations: await _balanceConfirmations(),
          options: await _spendHeldOnly(maxFee: maxFee),
        );
        logInfo('invoices', 'request file paid');
        await _keepRequestAnswer(paid.slateId, paid.json);
        return PaidRequestFile(txId: paid.txId, slateId: paid.slateId, amount: paid.amount, fee: paid.fee, json: paid.json);
      });

  /// Keeps the answer to a paid request ([Meta.requestAnswers]): LEPIC keeps no copy to hand
  /// out, and whoever asked may need it shown again. Drops the answers of payments that no
  /// longer wait.
  Future<void> _keepRequestAnswer(String slateId, String json) async {
    try {
      final waiting = {
        for (final d in await _wallet.transactions())
          if (d.slateId case final id? when d.status == lepic.TxStatus.sent && d.direction == lepic.TxDirection.outgoing) id,
      };
      await _history.putRequestAnswer(slateId, json, waiting: waiting);
    } on Object catch (error) {
      // The payment stands; only showing its answer again later is lost.
      logWarn('invoices', 'could not keep a request answer: ${error.runtimeType}');
    }
  }

  @override
  Future<String?> requestAnswer({required String slateId}) => _guard(() async {
    final json = _history.requestAnswer(slateId);
    if (json == null) return null;
    for (final d in await _wallet.transactions()) {
      if (d.slateId != slateId || d.direction != lepic.TxDirection.outgoing) continue;
      final entry = lepicTxEntry(d, sending: _isSending(d), posting: _posting(d));
      return entry.status == TxStatus.awaitingRecipient ? json : null;
    }
    return null;
  });

  @override
  Future<String?> requestFile({required String slateId}) => _guard(() async {
    final json = _history.requestFile(slateId);
    if (json == null) return null;
    return (await issuedInvoice(slateId: slateId))?.withdrawable == true ? json : null;
  });

  /// A request as a file for anyone (I1), kept as an issued invoice waiting for its payer,
  /// with its text, to save or show again while it waits.
  Future<Slate> _issueFile({required BigInt amount, String? message, RequestShared? shared}) => _nodeGuard('request file', () async {
    if (amount <= BigInt.zero) {
      throw const WalletError(kind: WalletErrorKind.invalidArgument, message: 'the amount must be above zero');
    }
    final slate = await _wallet.issueInvoiceSlate(amount: amount, message: cutMessage(message));
    try {
      await _history.putIssuedInvoice(slate.slateId, shared: shared, json: slate.json);
    } on WalletError catch (error) {
      // The file is made; only the app's view of it is lost. The sweep ends it.
      logWarn('invoices', 'could not record an issued invoice: ${error.kind.name}');
    }
    logInfo('invoices', 'request saved as a file');
    return Slate(slateId: slate.slateId, json: slate.json);
  });

  late final _LepicPairing _pairing = _LepicPairing(this);

  @override
  PairingApi get pairing => _pairing;

  /// Invoices come only from paired contacts (RFC 0002 11): their mailboxes read now, then the
  /// sweep.
  @override
  Future<InvoiceCollectReport> collectInvoices() => _mailboxGuard('invoice collect', () async {
    final before = (await _wallet.contactInvoices()).length;
    // What the sweep expires is news of the same run; a wake that fails fails the check.
    await checks.notices.during(() async {
      await _pairing._wake(open: true);
      await _sweep();
    });
    final after = (await _wallet.contactInvoices()).length;
    return InvoiceCollectReport(parked: after > before ? after - before : 0);
  });

  /// Expires invoices on both sides: waiting ones to pay are deleted, issued ones cancelled,
  /// each with its event. A failure is logged only; the next collect sweeps again. The payments
  /// it lists as cancellable are signed: their coins stay locked, and each payment's own page
  /// offers Recover coins, at any time. The invoice's time only changes the words around it
  /// (overdue).
  Future<void> _sweep() async {
    try {
      await _wallet.sweepInvoices(expirySecs: _expirySecs);
    } on lepic.WalletError catch (error) {
      logWarn('invoices', 'invoice sweep failed: ${error.kind.name}');
    }
  }

  @override
  Future<List<PendingInvoice>> pendingInvoices() => _guard(() async {
    final pending = [
      for (final i in await _wallet.contactInvoices()) lepicContactInvoice(i),
    ];
    _waitingSlates.addAll(pending.map((i) => i.slateId));
    return pending;
  });

  @override
  Future<PaidInvoice> payInvoice({
    required String slateId,
    required BigInt amount,
    BigInt? maxFee,
  }) => _mailboxGuard('pay invoice', () async {
    final pending = (await _wallet.contactInvoices()).where((i) => i.slateId == slateId).firstOrNull;
    if (pending == null) {
      throw const WalletError(
        kind: WalletErrorKind.invoiceNotFound,
        message: 'no pending invoice with that id',
      );
    }
    // Sealed to the contact and queued for its mailbox; its delivery moves the status.
    final paid = await _counted(
      () async => _wallet.contactPayInvoice(
        slateId: slateId,
        amount: amount,
        minimumConfirmations: await _balanceConfirmations(),
        options: await _spendHeldOnly(maxFee: maxFee),
        relayMode: lepicRelayMode(),
      ),
    );
    _collectSoon();
    final result = PaidInvoice(
      slateId: slateId,
      senderAddress: '',
      amount: pending.amount,
      status: await _deliveryOf(paid.txId) == TxDelivery.sent ? InvoiceStatus.replied : InvoiceStatus.replyFailed,
      txId: paid.txId,
      pairingId: pending.contactId,
      format: lepicSlateFormat(paid.format),
    );
    _waitingSlates.remove(slateId);
    try {
      // As answered: what the mailbox has is read from the transaction ([paidInvoiceOf]).
      await _history.putPaidInvoice(slateId, InvoiceStatus.replied);
    } on Object catch (error) {
      // The payment stands either way; only its details screen loses the invoice.
      logWarn('invoices', 'could not record a paid invoice: ${error is WalletError ? error.kind.name : error.runtimeType}');
    }
    return result;
  });

  @override
  Future<PaidInvoice> resendInvoiceReply({required String slateId}) =>
      _mailboxGuard('invoice reply', () async {
        final paid = await _paidInvoice(slateId);
        if (paid == null) {
          throw const WalletError(
            kind: WalletErrorKind.invalidArgument,
            message: 'no paid invoice with that id',
          );
        }
        // "Send again": the outbox posts the same answer once more (RFC 8.6).
        final txId = paid.txId;
        Future<PaidInvoice> again(Future<void> Function() post) async {
          await _counted(txId: txId, () => _resendOf(txId, post));
          await _history.setPaidInvoiceStatus(slateId, InvoiceStatus.replied);
          return paid.withStatus(InvoiceStatus.replied);
        }

        for (final c in await _wallet.contacts()) {
          final entry = (await _wallet.contactOutbox(contactId: c.contactId)).where((o) => o.slateId == slateId).firstOrNull;
          if (entry != null) return again(() => _wallet.contactOutboxResend(id: entry.id, relayMode: lepicRelayMode()));
        }
        // No stored message left: the answer is posted from the payment itself.
        final contact = txId == null ? null : await _wallet.contactOfTransaction(txId: txId);
        if (contact == null) throw const WalletError(kind: WalletErrorKind.invalidArgument, message: 'nothing to send again for this invoice');
        return again(() async {
          if (!await _postPayment(contact, txId!)) throw const WalletError(kind: WalletErrorKind.transportFailed, message: 'no server took the answer');
        });
      });

  @override
  Future<void> declineInvoice({required String slateId}) => _guard(() async {
    await _wallet.contactDeclineInvoice(slateId: slateId);
    _collectSoon();
    _waitingSlates.remove(slateId);
    if (!_invoiceEvents.isClosed) {
      _invoiceEvents.add(
        InvoiceEvent(kind: InvoiceEventKind.declined, slateId: slateId),
      );
    }
  });

  @override
  Future<PaidInvoice?> paidInvoice({required String slateId}) =>
      _guard(() => _paidInvoice(slateId));

  /// The invoice paid under [slateId], from LEPIC's payment (`flow` invoice, outgoing) and
  /// what the archive recorded of its reply and receipt; null when LEPIC has no such payment.
  Future<PaidInvoice?> _paidInvoice(String slateId) async {
    final record = _history.paidInvoiceRecord(slateId);
    final rows = await _wallet.transactions();
    for (final d in rows) {
      if (d.slateId != slateId) continue;
      final paid = paidInvoiceOf(
        lepicTxEntry(d, sending: _isSending(d), posting: _posting(d)),
        status: record?.status,
        kernelExcess: record?.kernelExcess,
      );
      if (paid == null) continue;
      // Contact invoices only (RFC 11): the contact it was sealed to names it.
      final contact = await _contactOfTx(d.txId);
      return PaidInvoice(
        slateId: paid.slateId,
        senderAddress: paid.senderAddress,
        pairingId: contact,
        amount: paid.amount,
        message: paid.message,
        status: paid.status,
        txId: paid.txId,
        kernelExcess: paid.kernelExcess,
      );
    }
    // One a history backup brought back: shown as recorded, never resent.
    final live = [for (final d in rows) lepicTxEntry(d, sending: _isSending(d), posting: _posting(d))];
    for (final t in _history.transactions(live)) {
      if (t.source == TxSource.wallet || t.slateId != slateId) continue;
      final paid = paidInvoiceOf(t, status: record?.status, kernelExcess: record?.kernelExcess);
      if (paid == null) continue;
      return PaidInvoice(
        slateId: paid.slateId,
        senderAddress: paid.senderAddress,
        pairingId: t.pairingId,
        amount: paid.amount,
        message: paid.message,
        status: paid.status,
        kernelExcess: paid.kernelExcess,
      );
    }
    return null;
  }

  @override
  Stream<InvoiceEvent> invoiceEvents() {
    return _invoiceEvents.stream;
  }

  // Issuing invoices. LEPIC keeps an issued invoice as an incoming transaction
  // with `flow` invoice, so the requests come from its store; `wfe_meta.json`
  // (`issued_invoices`) keeps only the state the app learned, which LEPIC reports as
  // cancelled, and moves it once, from waiting, on LEPIC's events. Nothing here pays.

  /// The requests in LEPIC's store, newest first, with the states the archive recorded.
  Future<List<IssuedInvoice>> _requests() async {
    final live = [
      for (final d in await _wallet.transactions())
        lepicTxEntry(d, sending: _isSending(d), posting: _posting(d)),
    ];
    // With the ended requests a history backup brought back, which LEPIC no longer holds as
    // requests (a paid one's output may be a row a scan found).
    final requests = requestsOf([
      ...live,
      for (final t in _history.transactions(live))
        if (t.source != TxSource.wallet && t.isRequest) t,
    ], _history.issuedInvoiceState, shared: _history.requestShared);
    return [
      for (final r in requests)
        if (r.txId case final id?) r.withPairing(await _contactOfTx(id)) else r,
    ];
  }

  /// The paired contact a transaction was sealed to or from; once known it never changes, so
  /// it is asked once.
  final Map<int, String?> _txContacts = {};

  Future<String?> _contactOfTx(int txId) async {
    try {
      final id = _txContacts.containsKey(txId) ? _txContacts[txId] : _txContacts[txId] = await _wallet.contactOfTransaction(txId: txId);
      return _pairing._folded[id] ?? id;
    } on lepic.WalletError catch (error) {
      // Shown without its contact; asked again next time.
      logInfo('contacts', 'contact of a payment not read: ${error.kind.name}');
      return null;
    }
  }

  Future<IssuedInvoice?> _request(String slateId) async =>
      (await _requests()).where((i) => i.slateId == slateId).firstOrNull;

  /// Moves [slateId] to [state] and tells the app, once.
  Future<void> _settleIssued(
    String slateId,
    IssuedInvoiceState state, {
    String? payerAddress,
    String? pairingId,
  }) async {
    final kind = issuerEventFor(state);
    if (kind == null) return;
    bool moved;
    try {
      moved = await _history.settleIssuedInvoice(slateId, state);
    } on WalletError catch (error) {
      logWarn(
        'invoices',
        'could not record an issued invoice: ${error.kind.name}',
      );
      return;
    }
    if (moved && !_issuerEvents.isClosed) {
      _issuerEvents.add(
        IssuerEvent(kind: kind, slateId: slateId, payerAddress: payerAddress, pairingId: pairingId),
      );
    }
  }

  /// An issuer event from LEPIC, for a request still waiting. A decline is final, so the app
  /// withdraws the request itself, which frees the output LEPIC set aside for it. A repeated
  /// event finds it no longer waiting and changes nothing. A request
  /// without a record (its write failed) is moved and told too: a live event is news, unlike
  /// the catch-up in [_reconcileIssued], which stays silent for such a request.
  Future<void> _onIssuerEvent(String slateId, IssuedInvoiceState state) async {
    final recorded = _history.issuedInvoiceState(slateId);
    if (recorded != null && recorded != IssuedInvoiceState.waiting) return;
    final issued = await _request(slateId);
    if (issued == null) return;
    // LEPIC moved its transaction already for a payment or an expiry. A decline counts only
    // for a request it still holds; anything else is settled by what LEPIC says.
    if (state == IssuedInvoiceState.declined) {
      if (!issued.withdrawable) return;
      try {
        await _wallet.cancelTransaction(txId: issued.txId!);
      } on lepic.WalletError catch (error) {
        // It stays waiting: the sweep cancels it when its time runs out.
        logWarn(
          'invoices',
          '${state.name} invoice not withdrawn: ${error.kind.name}',
        );
        return;
      }
    }
    await _settleIssued(slateId, state, payerAddress: issued.payerAddress, pairingId: issued.pairingId);
  }

  /// Asks the paired contact [contactId] for [amount] (RFC 11.2): sealed, queued for its
  /// mailbox, posted once now when the mode allows. The payment comes back by collecting.
  Future<IssuedInvoice> _issueToContact({
    required String contactId,
    required BigInt amount,
    String? message,
  }) => _guard(() async {
    if (amount <= BigInt.zero) {
      throw const WalletError(
        kind: WalletErrorKind.invalidArgument,
        message: 'the amount must be above zero',
      );
    }
    final text = cutMessage(message);
    final now = DateTime.now();
    final expires = now.add(invoiceExpiry);
    final lepic.IssuedInvoice sent;
    try {
      sent = await _counted(
        () => _wallet.contactIssueInvoice(
          contactId: contactId,
          amount: amount,
          message: text,
          purpose: lepic.SlatePurpose.request,
          expires: BigInt.from(expires.millisecondsSinceEpoch ~/ 1000),
          relayMode: lepicRelayMode(),
        ),
      );
    } on lepic.WalletError catch (error) {
      final failure = lepicPairingFailure(error.kind, error.message);
      if (failure != null) throw pairingError(failure);
      rethrow;
    }
    _txContacts[sent.txId] = contactId;
    _collectSoon();
    final issued = IssuedInvoice(
      slateId: sent.slateId,
      txId: sent.txId,
      payerAddress: '',
      pairingId: contactId,
      amount: sent.amount,
      message: text,
      issuedAt: now,
      expiresAt: expires,
      state: IssuedInvoiceState.waiting,
      delivery: await _deliveryOf(sent.txId),
    );
    try {
      await _history.putIssuedInvoice(issued.slateId);
    } on WalletError catch (error) {
      // The request went out; only the app's view of it is lost. The sweep ends it.
      logWarn(
        'invoices',
        'could not record an issued invoice: ${error.kind.name}',
      );
    }
    logInfo('invoices', 'request to a paired contact: ${issued.delivery?.name}');
    return issued;
  });

  /// Whether the contact's mailbox took the message of [txId]; not yet, when nothing says so.
  Future<TxDelivery> _deliveryOf(int txId) async {
    try {
      return lepicTxEntry(await _wallet.transaction(txId: txId)).delivery ?? TxDelivery.waiting;
    } on Object {
      return TxDelivery.waiting;
    }
  }

  @override
  Future<List<IssuedInvoice>> issuedInvoices() => _guard(() async {
    return _inTurn(_reconcileIssued);
  });

  /// Settles waiting records from LEPIC's transactions, for events the app missed: the
  /// listener or a drain finalized one while nothing listened, or a sweep cancelled one.
  /// A request without a record (its write failed, or `wfe_meta.json` was lost) shows what
  /// LEPIC says and raises no notice. Returns the requests as settled.
  Future<List<IssuedInvoice>> _reconcileIssued() async {
    final requests = await _requests();
    return [
      for (final i in requests)
        // Only a request LEPIC holds settles here: one a history backup brought back is not
        // news, so it raises no notice.
        if (i.txId != null &&
            i.state != IssuedInvoiceState.waiting &&
            _history.issuedInvoiceState(i.slateId) ==
                IssuedInvoiceState.waiting)
          await _settledAs(i)
        else
          i,
    ];
  }

  Future<IssuedInvoice> _settledAs(IssuedInvoice i) async {
    await _settleIssued(i.slateId, i.state, payerAddress: i.payerAddress, pairingId: i.pairingId);
    return i;
  }

  /// Reconciled as [issuedInvoices] is, so a details screen does not show a request as
  /// waiting after an event the app missed.
  @override
  Future<IssuedInvoice?> issuedInvoice({required String slateId}) =>
      _guard(() async {
        final requests = await _inTurn(_reconcileIssued);
        return requests.where((i) => i.slateId == slateId).firstOrNull;
      });

  /// Whether the relay holds the invoice this wallet issued as [txId]
  /// ([lepic.TransactionDetails.relayCancellable]). Asked before it is cancelled: never true
  /// after.
  Future<bool> _relayHoldsIssued(int txId) async {
    try {
      return (await _wallet.transactions()).any((t) => t.txId == txId && t.relayCancellable);
    } on Object catch (e) {
      logWarn('invoices', 'not known whether the relay holds the invoice: ${e is lepic.WalletError ? e.kind.name : e.runtimeType}');
      return false;
    }
  }

  /// Tells the relay that the invoice this wallet issued as [txId] is withdrawn. A relay that
  /// cannot be asked is logged and ignored: the invoice is withdrawn here already.
  Future<void> _relayCancelIssued(int txId) async {
    try {
      final outcome = await _wallet.relayCancelTransaction(txId: txId);
      logInfo('invoices', 'relay told of the withdrawal: ${outcome.name}');
    } on Object catch (e) {
      logWarn('invoices', 'relay not told of the withdrawal: ${e is lepic.WalletError ? e.kind.name : e.runtimeType}');
    }
  }

  @override
  Future<IssuedInvoice> withdrawInvoice({required String slateId}) =>
      _mailboxGuard('withdraw invoice', () async {
        return _inTurn(() async {
          final issued = await _request(slateId);
          if (issued == null || !issued.withdrawable) {
            throw const WalletError(
              kind: WalletErrorKind.invalidArgument,
              message: 'only a waiting invoice can be withdrawn',
            );
          }
          // Here first, as [cancelTellingRelay]: a cancel LEPIC refuses tells nobody. LEPIC sends
          // a LEPIC payer the `withdrawn` notice; the relay then refuses an answer to the invoice.
          final onRelay = await _relayHoldsIssued(issued.txId!);
          await _wallet.cancelTransaction(txId: issued.txId!);
          if (onRelay) await _relayCancelIssued(issued.txId!);
          await _settleIssued(
            slateId,
            IssuedInvoiceState.withdrawn,
            payerAddress: issued.payerAddress,
            pairingId: issued.pairingId,
          );
          return issued.withState(IssuedInvoiceState.withdrawn);
        });
      });

  @override
  Future<PaymentsDrainReport> drainPayments() => NetGate.epicboxOff
      // Nothing to drain without Epicbox: no check, and an earlier drain's result goes.
      ? Future.sync(() {
          checks.forget(CheckSource.drain);
          return const PaymentsDrainReport();
        })
      : checks.run(
    CheckSource.drain,
    () => _epicboxGuard('payments drain', () async {
      final report = await _wallet.drainEpicbox();
      await _sweep();
      return report;
    }),
    outcomeOf: (r) => CheckOutcome(
      received: r.received,
      finalized: r.finalized,
      held: r.held,
      rejected: r.rejected,
      dropped: r.dropped,
      buffered: r.buffered,
    ),
  ).then((r) => PaymentsDrainReport(received: r.received, finalized: r.finalized));

  @override
  Stream<IssuerEvent> issuerEvents() {
    return _issuerEvents.stream;
  }

  @override
  Future<Uint8List> signWithListing(String serviceKeyHex, int generation, String domain, Uint8List message) =>
      _guard(() async {
        final hex = await _wallet.signWithAddressKeyAt(serviceKey: serviceKeyHex, generation: generation, domain: domain, message: message);
        return Uint8List.fromList([for (var i = 0; i + 1 < hex.length; i += 2) int.parse(hex.substring(i, i + 2), radix: 16)]);
      });

  @override
  Future<List<ListingDrainResult>> drainListings(List<(String, int)> listings) => _epicboxGuard('listing drain', () async {
    final drains = await _wallet.drainEpicboxListings(
      listings: [for (final (key, generation) in listings) lepic.ListingRef(serviceKey: key, generation: generation)],
    );
    await _sweep();
    return [
      for (final d in drains)
        if (d.report case final r?)
          (report: PaymentsDrainReport(received: r.received, finalized: r.finalized), error: null)
        else
          (report: null, error: mapLepicError(d.error!)),
    ];
  });
}

// ---------------------------------------------------------------------------------------
// epic1 (`epic1.dart`, ui-spec §5): the per-wallet switch, links, files and in-person codes
// over LEPIC's calls. The relay calls take the mode from the network mode and the Epicbox
// switch ([lepicRelayMode]); the ones that only make or read a code work in every mode (an
// in-person code is then answered by scan).

Epic1Host _inPersonHost(lepic.InPersonHost h) =>
    Epic1Host(host: h.host, port: h.port, localNetwork: h.localNetwork);

InPersonStage _inPersonStage(lepic.SlateStage s) => switch (s) {
  lepic.SlateStage.i1 => InPersonStage.request,
  _ => InPersonStage.send,
};

Epic1Payment _epic1Payment(lepic.Epic1Paid p) => Epic1Payment(txId: p.txId, slateId: p.slateId, address: p.address, delivered: p.posted != null);

InPersonCodeMade _inPersonCode(lepic.InPersonCode c) => InPersonCodeMade(
  txId: c.txId,
  slateId: c.slateId,
  bytes: c.bytes,
  ttlCutoff: c.ttlCutoff,
  mailbox: c.mailbox,
);

InPersonAnswerMade _inPersonAnswer(lepic.InPersonReply r) => InPersonAnswerMade(
  txId: r.txId,
  slateId: r.slateId,
  envelope: r.envelope,
  armored: r.armored,
  checkCode: r.checkCode,
  mailbox: r.mailbox == null ? null : _inPersonHost(r.mailbox!),
);

DateTime _msAt(int ms) => DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

/// [Epic1Wallet] on a LEPIC wallet: one per [LepicWalletSession] (`epic1Wallet`).
/// [Boosts] on LEPIC's (ADR 0058). Every boost of this process starts here, so [changed]
/// fires here too.
class _LepicBoosts implements Boosts {
  _LepicBoosts(this._wallet);

  final lepic.EpicWallet _wallet;
  final _changed = StreamController<void>.broadcast(sync: true);

  static lepic.Poller _of(Poller poller) => switch (poller) {
    Poller.relays => lepic.Poller.relays,
    Poller.node => lepic.Poller.node,
  };

  @override
  int boost(Poller poller, Duration duration, Duration interval) {
    if (_wallet.isDisposed) return 0;
    final id = _wallet.boost(poller: _of(poller), durationSecs: duration.inSeconds, intervalSecs: interval.inSeconds);
    _changed.add(null);
    return id.toInt();
  }

  @override
  void end(int id) {
    if (!_wallet.isDisposed && _wallet.endBoost(id: BigInt.from(id))) _changed.add(null);
  }

  @override
  Duration interval(Poller poller, Duration base) => _wallet.isDisposed
      ? base
      : Duration(seconds: _wallet.pollInterval(poller: _of(poller), baseSecs: base.inSeconds));

  @override
  Stream<void> get changed => _changed.stream;
}

/// [SignInWallet] on a LEPIC wallet: one per [LepicWalletSession] (`signInWallet`). LEPIC reads
/// the link, asks the other site when the link names one, signs and delivers; both calls reach
/// sites, so Node only and Kill switch refuse them here.
class _LepicSignIn implements SignInWallet {
  _LepicSignIn(this._s);

  final LepicWalletSession _s;

  @override
  Future<SignInRequest> check(String link) =>
      _netGuard('sign in', () async => _request(await _s._wallet.signInCheck(link: link)));

  @override
  Future<SignInDone> approve(String link) => _netGuard('sign in', () async {
    final done = await _s._wallet.signInApprove(link: link);
    return SignInDone(redirectUrl: done.redirectUrl);
  });

  static SignInRequest _request(lepic.SignInRequest r) => SignInRequest(
    origin: r.origin,
    host: r.host,
    keyOrigin: r.keyOrigin,
    related: r.related,
    accountId: r.accountId,
    expiresAtMs: r.expiresAtMs,
    returnMode: switch (r.returnMode) {
      lepic.SignInReturn.post => SignInReturn.post,
      lepic.SignInReturn.redirect => SignInReturn.redirect,
    },
    localDev: r.localDev,
  );
}

class _LepicEpic1 implements Epic1Wallet {
  _LepicEpic1(this._s);

  final LepicWalletSession _s;

  lepic.EpicWallet get _w => _s._wallet;

  @override
  DomainCheckLog get checkoutLog => _s._history.domainCheckLog();

  @override
  Future<Epic1LinkMade> publicLink() => _guard(() async => _linkMade(await _w.epic1Address()));

  @override
  Future<Epic1LinkMade> makeLink({BigInt? amount, String? message}) => _guard(() async {
    final m = _message(message);
    final l = await _w.epic1LinkMake(amount: amount, message: m);
    return Epic1LinkMade(link: l.link, qr: epic1RequestQrText(link: l.link, qr: l.qr, message: m), address: l.address);
  });

  static Epic1LinkMade _linkMade(lepic.Epic1Link l) => Epic1LinkMade(link: l.link, qr: l.qr, address: l.address);

  @override
  Future<Epic1LinkInfo> readLink(String link) => _guard(() async {
    final r = await _w.epic1LinkRead(link: link.trim());
    return Epic1LinkInfo(
      address: r.address,
      amount: r.amount,
      message: r.message,
      label: r.label,
      httpHost: r.httpHost,
    );
  });

  @override
  Future<Epic1Payment> payLink({
    required String link,
    BigInt? amount,
    required BigInt minimumConfirmations,
    String? message,
    SendOptions? options,
  }) => _mailboxGuard('pay an epic1 link', () async {
    final paid = await _s._counted(
      () => _s._approved(
        options?.approval,
        () async => _w.epic1Pay(
          link: link.trim(),
          amount: amount,
          minimumConfirmations: minimumConfirmations,
          // As the field has it: null is the link's message, an empty one sends none.
          message: message,
          options: await _s._spendOptions(amount ?? BigInt.zero, minimumConfirmations, options),
          // The whole list: a payee's mailbox the user adds at NoSharedMailbox is on it.
          mailboxes: const [],
          relayMode: lepicRelayMode(),
          requireProof: false,
        ),
      ),
    );
    await _s._markEpic1(paid.slateId, Epic1Via.link);
    _s._collectSoon();
    return _epic1Payment(paid);
  });

  @override
  Future<List<Epic1Answer>> answers() => _guard(() async => [
    for (final a in await _w.epic1Answers())
      Epic1Answer(txId: a.txId, slateId: a.slateId, mailbox: a.mailbox, posted: a.posted),
  ]);

  @override
  Future<int> restore() => _mailboxGuard('epic1 restore', () async {
    final r = await _w.epic1Restore(relayMode: lepicRelayMode());
    // A mailbox not read is no failure, and the screen does not name them (spec §8).
    for (final n in r.notRead) {
      logInfo('epic1', 'restore: a mailbox not read (${n.reason.name})');
    }
    return r.taken;
  });

  /// [call] with LEPIC's error as the app's, for the synchronous list calls.
  T _list<T>(T Function() call) {
    try {
      return call();
    } on lepic.WalletError catch (error) {
      throw mapLepicError(error);
    }
  }

  @override
  void setMailboxes({required List<String> shipped, required List<String> added, required List<String> removed}) {
    _list(() => _w.mailboxSet(shipped: shipped, added: added, removed: removed));
    _s._mailboxChanges.add(null);
  }

  @override
  List<Mailbox> mailboxes() => [
    for (final m in _list(_w.mailboxList))
      Mailbox(
        host: m.host,
        origin: switch (m.origin) {
          lepic.MailboxOrigin.shipped => MailboxOrigin.shipped,
          lepic.MailboxOrigin.added => MailboxOrigin.added,
        },
        health: MailboxHealth(
          push: m.push,
          noMux: m.noMux,
          lastSuccess: m.lastSuccessAtMs == null ? null : _msAt(m.lastSuccessAtMs!),
          failures: m.failures,
          lastError: m.lastError,
        ),
      ),
  ];

  @override
  bool noneReachable() => _s._noneReachable;

  @override
  Stream<void> mailboxesChanged() => _s._mailboxChanges.stream;

  @override
  Future<MailboxAdded> addMailbox(String host, {bool anyway = false}) => _mailboxGuard('add a mailbox', () async {
    final lepic.MailboxAdded r;
    try {
      r = await _w.mailboxAdd(host: host.trim(), anyway: anyway);
    } on lepic.WalletError catch (error) {
      throw mapLepicError(error);
    }
    final probe = _probeOf(r.probe);
    if (!r.added) throw MailboxProbeFailed(host, probe);
    _s._mailboxChanges.add(null);
    return MailboxAdded(probe: probe, edit: MailboxEdit(added: r.changes.added, removed: r.changes.removed));
  });

  @override
  Future<MailboxEdit> removeMailbox(String host) async {
    final r = _list(() => _w.mailboxRemove(host: host.trim()));
    _s._mailboxChanges.add(null);
    return MailboxEdit(added: r.changes.added, removed: r.changes.removed);
  }

  /// LEPIC's test as the app's: a step not reached is null.
  static MailboxProbe _probeOf(lepic.MailboxProbe p) {
    bool? step(lepic.MailboxProbeStep s) => switch (s) {
      lepic.MailboxProbeStep.passed => true,
      lepic.MailboxProbeStep.failed => false,
      lepic.MailboxProbeStep.notReached => null,
    };
    return MailboxProbe(tls: step(p.tls) ?? false, greeting: step(p.greeting), push: step(p.push));
  }

  @override
  Future<EpictxOpened> openEpictx(String text) => _guard(() async {
    final v = await _w.epictxOpen(text: text.trim());
    return EpictxOpened(
      contactId: v.contactId,
      native: v.native,
      slateJson: v.slateJson,
      reference: v.reference,
      expires: v.expires == null ? null : _msAt(v.expires!.toInt() * 1000),
    );
  });

  @override
  Future<InPersonCodeMade> inPersonRequest({required BigInt amount, String? message, int? ttlBlocks}) =>
      _guard(() async => _inPersonMarked(_inPersonCode(
        await _w.inPersonInvoice(
          amount: amount,
          message: _message(message),
          ttlBlocks: ttlBlocks == null ? null : BigInt.from(ttlBlocks),
          relayMode: lepicRelayMode(),
        ),
      )));

  @override
  Future<InPersonCodeMade> inPersonSend({
    required BigInt amount,
    required BigInt minimumConfirmations,
    String? message,
    SendOptions? options,
  }) => _s._nodeGuard('send in person', () async => _inPersonMarked(_inPersonCode(
    await _s._approved(
      options?.approval,
      () async => _w.inPersonSend(
        amount: amount,
        minimumConfirmations: minimumConfirmations,
        message: _message(message),
        options: await _s._spendOptions(amount, minimumConfirmations, options),
        relayMode: lepicRelayMode(),
      ),
    ),
  )));

  @override
  Future<InPersonCodeInfo> inPersonRead(List<int> code, {required BigInt minimumConfirmations, SendOptions? options}) =>
      _guard(() async {
        final r = await _w.inPersonRead(
          code: code,
          minimumConfirmations: minimumConfirmations,
          options: await _s._optionsFor(BigInt.zero, minimumConfirmations, options),
          relayMode: lepicRelayMode(),
        );
        // Before the payment: the app may end between the payment and a mark written after it.
        await _s._markEpic1(r.slateId, Epic1Via.inPerson);
        return InPersonCodeInfo(
          slateId: r.slateId,
          stage: _inPersonStage(r.stage),
          amount: r.amount,
          fee: r.fee,
          message: r.message,
          ttlCutoff: r.ttlCutoff,
          mailbox: r.mailbox == null ? null : _inPersonHost(r.mailbox!),
          claim: r.claim == null ? null : InPersonClaim(domain: r.claim!.domain, key: r.claim!.key),
          direct: [for (final d in r.direct) InPersonRoute(method: d.method, value: d.value)],
        );
      });

  @override
  Future<InPersonAnswerMade> inPersonReceive(List<int> code, {String? message}) =>
      _s._nodeGuard('receive in person', () async => _inPersonMarked(_inPersonAnswer(
        await _w.inPersonReceive(code: code, message: _message(message), relayMode: lepicRelayMode()),
      )));

  @override
  Future<InPersonAnswerMade> inPersonPay(
    List<int> code, {
    required BigInt amount,
    required BigInt minimumConfirmations,
    String? message,
    SendOptions? options,
  }) => _s._nodeGuard('pay in person', () async => _inPersonMarked(_inPersonAnswer(
    await _w.inPersonPay(
      code: code,
      amount: amount,
      minimumConfirmations: minimumConfirmations,
      message: _message(message),
      options: await _s._spendOptions(amount, minimumConfirmations, options),
      relayMode: lepicRelayMode(),
    ),
  )));

  @override
  Future<InPersonPosted> inPersonPost({required String slateId}) =>
      _mailboxGuard('post an in-person answer', () async {
        final lepic.InPersonPosted posted;
        try {
          posted = await _w.inPersonPost(slateId: slateId, relayMode: lepicRelayMode());
        } on Object catch (e) {
          // With no route to go by, the answer is meant to be shown.
          final shown = e is lepic.WalletError && e.kind == lepic.WalletErrorKind.inPersonNoMailbox;
          if (!shown) await _s._notePosted(slateId, took: false);
          rethrow;
        }
        if (posted.routes.isNotEmpty) await _s._notePosted(slateId, took: posted.routes.any((r) => r.outcome == lepic.InPersonPostOutcome.accepted));
        return InPersonPosted(
          checkCode: posted.checkCode,
          routes: [
            for (final r in posted.routes)
              InPersonRoutePost(
                route: InPersonRoute(method: r.route.method, value: r.route.value),
                outcome: switch (r.outcome) {
                  lepic.InPersonPostOutcome.accepted => InPersonRouteOutcome.accepted,
                  lepic.InPersonPostOutcome.refused => InPersonRouteOutcome.refused,
                  lepic.InPersonPostOutcome.failed => InPersonRouteOutcome.failed,
                },
                reason: r.reason,
              ),
          ],
        );
      });

  @override
  Future<InPersonAnswerMade> inPersonAnswer(String slateId) =>
      _guard(() async => _inPersonAnswer(await _w.inPersonAnswer(slateId: slateId)));

  @override
  Uint8List inPersonLinkParse(String text) => _guardSync(() => lepic_in_person.inPersonLinkParse(text: text.trim()));

  @override
  InPersonDomainCheck inPersonRequestVerify(List<int> code, List<int> file) => _guardSync(() {
    final c = lepic_in_person.inPersonRequestVerify(code: code, file: file, chain: _lepicChain(_s.chain));
    return InPersonDomainCheck(
      state: switch (c.state) {
        lepic.InPersonDomainState.unsigned => InPersonDomainState.unsigned,
        lepic.InPersonDomainState.checked => InPersonDomainState.checked,
        lepic.InPersonDomainState.refused => InPersonDomainState.refused,
      },
      domain: c.domain,
      reason: c.reason,
    );
  });

  @override
  Future<InPersonStatus> inPersonAnswers(String slateId) => _guard(() async {
    final c = await _w.inPersonAnswers(slateId: slateId);
    return InPersonStatus(
      txId: c.txId,
      slateId: c.slateId,
      stage: _inPersonStage(c.stage),
      ttlCutoff: c.ttlCutoff,
      mailbox: c.mailbox,
      closed: c.closed,
      finalized: c.finalized,
      answers: [
        for (final a in c.answers)
          InPersonAnswer(number: a.number, checkCode: a.checkCode, sameCode: a.sameCode, receivedAt: _msAt(a.receivedAtMs)),
      ],
    );
  });

  @override
  Future<InPersonTaken> inPersonTake(List<int> answer) => _guard(() async {
    final t = await _w.inPersonTake(answer: answer);
    return InPersonTaken(
      txId: t.txId,
      slateId: t.slateId,
      stage: _inPersonStage(t.stage),
      answer: t.answer,
      checkCode: t.checkCode,
      sameCode: t.sameCode,
      duplicate: t.duplicate,
    );
  });

  @override
  Future<TxEntry> inPersonFinalize({required String slateId, required int answer}) =>
      _s._nodeGuard(
        'finalize in person',
        () => _s._finished(
          // The id is known even when the code shown cannot be read.
          () async => (id: slateId, stage: await Future.sync(() => _w.inPersonAnswers(slateId: slateId)).then<lepic.SlateStage?>((c) => c.stage, onError: (Object _) => null)),
          () => _s._posted(() => _w.inPersonFinalize(slateId: slateId, answer: answer)),
        ),
      );

  /// [made] after its slate is marked as an in-person exchange.
  Future<T> _inPersonMarked<T extends Object>(T made) async {
    final slateId = switch (made) {
      InPersonCodeMade c => c.slateId,
      InPersonAnswerMade a => a.slateId,
      _ => null,
    };
    if (slateId != null) await _s._markEpic1(slateId, Epic1Via.inPerson);
    return made;
  }

  @override
  List<String> qrParts(List<int> bytes) =>
      _guardSync(
        () => lepic_in_person.inPersonQrParts(
          bytes: bytes,
          maxFragmentLen: qrFragmentLen,
          singleCodeMaxLen: qrSingleCodeMaxLen,
        ),
      );

  @override
  InPersonQrProgress qrRead(List<String> parts) => _guardSync(() {
    final p = lepic_in_person.inPersonQrRead(parts: parts);
    return InPersonQrProgress(
      complete: p.complete,
      received: p.receivedFragments,
      total: p.fragmentCount,
      bytes: p.bytes,
    );
  });
}

// ---------------------------------------------------------------------------------------
// Pairing (RFC 0002) over LEPIC's contact calls. The engine keeps the pairings, their
// keys, mailboxes, outbox and contact invoices; this adapter maps them to the app's
// [PairingApi] and carries what the app needs between calls (an invite's link and words for
// Pending invites, the answer to send by hand, what the user chose before the words check).
// Relay calls take the mode from the network mode alone ([NetGate.mailboxesOff]); the Epicbox
// switch does not reach them.

/// The relay mode of a contact call: offline by the mode (Node only, Kill switch), else online.
lepic.ContactRelayMode lepicRelayMode() => NetGate.mailboxesOff ? lepic.ContactRelayMode.offline : lepic.ContactRelayMode.online;

PairingState lepicPairingState(lepic.PairingState s) => switch (s) {
  lepic.PairingState.pendingInvite => PairingState.pendingInvite,
  lepic.PairingState.pendingReply => PairingState.pendingReply,
  lepic.PairingState.paired => PairingState.paired,
  lepic.PairingState.verified => PairingState.verified,
  lepic.PairingState.keysChanged => PairingState.keysChanged,
};

/// The app's state of a stored pairing, from LEPIC's derived status (ended, then keys changed,
/// then waiting until the other wallet was heard, then paired or verified).
PairingState lepicPairingStatus(lepic.PairingStatus s) => switch (s) {
  lepic.PairingStatus.waiting => PairingState.waiting,
  lepic.PairingStatus.paired => PairingState.paired,
  lepic.PairingStatus.verified => PairingState.verified,
  lepic.PairingStatus.keysChanged => PairingState.keysChanged,
  lepic.PairingStatus.ended => PairingState.ended,
};

PairingEndReason lepicPairingEndReason(lepic.PairingEndReason r) => switch (r) {
  lepic.PairingEndReason.mismatch => PairingEndReason.mismatch,
  lepic.PairingEndReason.peerMismatch => PairingEndReason.peerMismatch,
  lepic.PairingEndReason.unpaired => PairingEndReason.unpaired,
  lepic.PairingEndReason.neverFinished => PairingEndReason.neverFinished,
};

PairingParty lepicPairingParty(lepic.ContactKind? k) => switch (k) {
  lepic.ContactKind.shop => PairingParty.shop,
  lepic.ContactKind.exchange => PairingParty.exchange,
  lepic.ContactKind.person || null => PairingParty.person,
};

SlatePurpose lepicSlatePurpose(lepic.SlatePurpose p) => switch (p) {
  lepic.SlatePurpose.payment => SlatePurpose.payment,
  lepic.SlatePurpose.depositRequest => SlatePurpose.deposit,
  lepic.SlatePurpose.withdrawal => SlatePurpose.withdrawal,
  lepic.SlatePurpose.refund => SlatePurpose.refund,
  lepic.SlatePurpose.request => SlatePurpose.request,
};

SlateStage lepicSlateStage(lepic.SlateStage s) => switch (s) {
  lepic.SlateStage.s1 => SlateStage.send,
  lepic.SlateStage.s2 || lepic.SlateStage.s3 => SlateStage.response,
  lepic.SlateStage.i1 => SlateStage.request,
  lepic.SlateStage.i2 || lepic.SlateStage.i3 => SlateStage.requestAnswer,
};

/// The app's pairing failure for LEPIC's contact errors, or null for any other kind. [attach]:
/// the call was `contact_attach`, whose `OtherAddress` means the contact's address is not the
/// pairing's, not that an answer came from another wallet.
PairingFailure? lepicPairingFailure(lepic.WalletErrorKind k, [String message = '', bool attach = false]) => switch (k) {
  // LEPIC words why a text was refused; the kind alone says only "not readable".
  lepic.WalletErrorKind.invalidPairingText when message.contains('other network') => PairingFailure.wrongNetwork,
  lepic.WalletErrorKind.invalidPairingText when message.contains('newer wallet') => PairingFailure.newerVersion,
  lepic.WalletErrorKind.invalidPairingText || lepic.WalletErrorKind.invalidPairingWords => PairingFailure.invalid,
  lepic.WalletErrorKind.inviteExpired => PairingFailure.expired,
  lepic.WalletErrorKind.alreadyPaired => PairingFailure.alreadyUsed,
  lepic.WalletErrorKind.pairingWordsNotFound || lepic.WalletErrorKind.pairingNotFound => PairingFailure.notFound,
  lepic.WalletErrorKind.contactsOffline => PairingFailure.relayUnreachable,
  lepic.WalletErrorKind.sealedForAnotherWallet => PairingFailure.sealedForOther,
  lepic.WalletErrorKind.sealedUnopenable => PairingFailure.changedOnTheWay,
  // Pairing v3 (LEPIC schema v13).
  lepic.WalletErrorKind.otherAddress => attach ? PairingFailure.otherAddress : PairingFailure.otherWallet,
  lepic.WalletErrorKind.addressProofMissing => PairingFailure.addressProofMissing,
  lepic.WalletErrorKind.pairingInProgress => PairingFailure.inProgress,
  lepic.WalletErrorKind.pairingCrossed => PairingFailure.crossed,
  lepic.WalletErrorKind.pairingKindDiffers => PairingFailure.kindDiffers,
  lepic.WalletErrorKind.pairingEnded => PairingFailure.ended,
  lepic.WalletErrorKind.pairingWaiting => PairingFailure.waiting,
  lepic.WalletErrorKind.contactRefusesInvoices => PairingFailure.refusesInvoices,
  // An invoice between contacts needs the words checked on both sides.
  lepic.WalletErrorKind.contactNotVerified => PairingFailure.notVerified,
  _ => null,
};

class _LepicPairing implements PairingApi {
  _LepicPairing(this._s);

  final LepicWalletSession _s;

  lepic.EpicWallet get _w => _s._wallet;

  final StreamController<PairingEvent> _events = StreamController<PairingEvent>.broadcast();
  final StreamController<String> _privatePaired = StreamController<String>.broadcast();

  /// The contacts' relay moves this wallet made, showed or refused, in the wallet's meta file.
  late final MoveLog _moves = _s._history.relayMoveLog();

  /// The contacts' domain claims: the file each domain serves is fetched here, judged by the
  /// core, and the last check kept in the wallet's meta file.
  late final DomainCheck _domain = DomainCheck(
    log: _s._history.domainCheckLog(),
    verify: (id, file) async {
      final verdict = await _w.contactDomainVerify(contactId: id, file: file);
      return (proven: verdict.proven, refused: verdict.refused);
    },
  );

  /// Checks the claimed domains that are due ([DomainCheck.due]), one at a time, and tells the
  /// lists when a status changed. Never throws; runs after a collect, not in it.
  Future<void> _checkDomains({String? only}) async {
    try {
      for (final c in await _w.contacts()) {
        if (c.peerDomain == null || (only != null && c.contactId != only)) continue;
        final before = _record(c);
        if (!_domain.due(before)) continue;
        final status = await _domain.run(before);
        // A proof that came after the words showed still ends the pairing Verified, quietly.
        if (status == DomainStatus.proven && before.domainProvable) {
          await proveByDomain(c.contactId);
        } else if (status != before.domainStatus) {
          _contactsChanged(c.contactId);
        }
      }
    } on Object catch (error) {
      logWarn('pairing', 'domain check failed: ${error.runtimeType}');
    }
  }

  @override
  Future<void> checkDomain(String id) => _checkDomains(only: id);

  /// Applies the move [relay] that contact [id] asked for. False when the core would not (none
  /// is pending any more, the pairing ended): nothing moved.
  Future<bool> _applyMove(String id, String relay) async {
    try {
      await _w.contactApplyRelayMove(contactId: id, relay: relay);
      return true;
    } on lepic.WalletError {
      return false;
    }
  }

  /// Records that [id] moved from [from] to [to], for the "Moved here on" line. A meta file
  /// this app may not write loses the line, never the move.
  Future<void> _recordMove(String id, String from, String to) async {
    try {
      await _moves.recordMove(id, relayLabelOf(from), relayLabelOf(to), DateTime.now());
    } on Object catch (error) {
      logWarn('pairing', 'relay move not recorded: ${error.runtimeType}');
    }
  }

  /// Makes each waiting move that goes without asking ([movesSilently]) and records it; true
  /// when one was made. A domain-backed contact's waits for the user.
  Future<bool> _settleMoves(List<lepic.ContactView> contacts) async {
    var moved = false;
    for (final c in contacts) {
      final relay = c.requestedRelay;
      if (relay == null || !movesSilently(_record(c))) continue;
      if (await _applyMove(c.contactId, relay)) {
        await _recordMove(c.contactId, c.homeRelay ?? '', relay);
        moved = true;
      }
    }
    return moved;
  }

  /// Settles contact [id]'s move (its event, a check's answer) and tells the list, which shows
  /// a request that waits for the user.
  Future<void> _settleContact(String id) async {
    try {
      await _settleMoves([await _w.contact(contactId: id)]);
    } on lepic.WalletError {
      return;
    }
    _contactsChanged(id);
  }

  @override
  Future<void> settleRelayMoves() => _call(() async {
    if (await _settleMoves(await _w.contacts())) _contactsChanged();
  });

  @override
  Future<void> acceptRelayMove(String id, String relay) => _call(() async {
    if (!isPublicRelayHost(relay)) return;
    final from = (await _w.contact(contactId: id)).homeRelay ?? '';
    await _w.contactApplyRelayMove(contactId: id, relay: relay);
    await _recordMove(id, from, relay);
    _contactsChanged(id);
  });

  @override
  Future<void> refuseRelayMove(String id, String relay) async {
    await _moves.refuse(id, relayLabelOf(relay));
    _contactsChanged(id);
  }

  @override
  Future<void> markRelayMoveShown(String id, String relay) async {
    await _moves.markShown(id, relayLabelOf(relay));
    _contactsChanged(id);
  }

  /// Contacts a check got no answer from, with when it was sent (Unix ms): "Not answering" until
  /// the contact is heard after that, or checked again. Not kept across a restart.
  final Map<String, int> _notAnswering = {};

  bool _isNotAnswering(lepic.ContactView c) {
    final sent = _notAnswering[c.contactId];
    return sent != null && c.endedReason == null && (c.lastSealedInMs ?? c.createdAtMs).toInt() <= sent;
  }

  /// A paired automated contact (its card says so) whose pairing has not ended: the contacts a check asks. People are
  /// offline often and are not checked.
  bool _checkable(lepic.ContactView c, {bool anyKind = false}) =>
      (anyKind || statedAutomated(c.peerProfile)) &&
      (c.state == lepic.PairingState.paired || c.state == lepic.PairingState.verified) &&
      c.endedReason == null &&
      !c.removedByPeer;

  void _contactsChanged([String? id]) {
    if (!_events.isClosed) _events.add(PairingEvent(PairingEventKind.contactUpdated, pairingId: id));
  }

  @override
  Future<Map<String, ContactCheckOutcome>> checkContacts({Duration? wait, Duration every = contactCheckEvery, Set<String>? only}) async {
    final outcomes = <String, ContactCheckOutcome>{};
    if (!supported || !NetGate.pairing || NetGate.mailboxesOff) return outcomes;
    if (_checkRunning) return outcomes;
    _checkRunning = true;
    final window = wait ?? appConfig.contactsCheckWait;
    // Who was asked, and when (Unix ms, read before the call so an answer is always later).
    final asked = <String, int>{};
    final sentAt = <String, int>{};
    try {
      for (final c in await _w.contacts()) {
        if (only != null ? !only.contains(c.contactId) || !_checkable(c, anyKind: true) : !_checkable(c)) continue;
        final at = DateTime.now().millisecondsSinceEpoch;
        try {
          await _w.contactCheck(contactId: c.contactId);
          asked[c.contactId] = at;
        } on lepic.WalletError catch (error) {
          logWarn('pairing', 'contact check not sent: ${error.kind.name}');
          outcomes[c.contactId] = ContactCheckOutcome.failed;
        }
      }
      sentAt.addAll(asked);
      var waited = Duration.zero;
      var changed = false;
      void settle(String id, ContactCheckOutcome outcome) {
        outcomes[id] = outcome;
        asked.remove(id);
        if (outcome == ContactCheckOutcome.notAnswering) {
          _notAnswering[id] = sentAt[id]!;
          changed = true;
        } else if (_notAnswering.remove(id) != null) {
          changed = true;
        }
      }
      while (asked.isNotEmpty && waited < window && supported) {
        final step = window - waited < every ? window - waited : every;
        await Future<void>.delayed(step);
        waited += step;
        try {
          await _wake(quiet: true);
        } on lepic.WalletError catch (error) {
          logWarn('pairing', 'contact check read failed: ${error.kind.name}');
        }
        final now = {for (final c in await _w.contacts()) c.contactId: c};
        for (final id in asked.keys.toList()) {
          final c = now[id];
          final sent = asked[id]!;
          final relay = c?.requestedRelay;
          if (c == null || c.endedReason != null) {
            // Removed or ended meanwhile: not ours to judge.
            asked.remove(id);
            outcomes.remove(id);
          } else if (relay != null) {
            await _settleContact(id);
            settle(id, ContactCheckOutcome.moved);
          } else if ((c.lastSealedInMs ?? 0).toInt() > sent) {
            settle(id, ContactCheckOutcome.reachable);
          } else if (c.homeRelay != null && _relaysDown.contains(c.homeRelay)) {
            settle(id, ContactCheckOutcome.notAnswering);
          }
        }
      }
      // No word in the whole wait.
      for (final id in asked.keys.toList()) {
        settle(id, ContactCheckOutcome.notAnswering);
      }
      if (changed) _contactsChanged();
    } on lepic.WalletError catch (error) {
      logWarn('pairing', 'contact check failed: ${error.kind.name}');
    } finally {
      _checkRunning = false;
    }
    return outcomes;
  }

  bool _checkRunning = false;

  /// What the engine does not list again: an invite's link and words, the answer to send by
  /// hand, the confirmation of a reply pasted by hand, how a pairing was made.
  final Map<String, String> _inviteLinks = {};
  final Map<String, String> _replyLinks = {};
  final Map<String, String> _confirmLinks = {};
  final Map<String, PairingWay> _ways = {};

  /// The address-book contact a pending pairing attaches to once it completes.
  final Map<String, String> _attachLater = {};

  /// Answers that did not reach the relay: they go by hand.
  final Set<String> _unposted = {};

  /// Relays that did not answer (`domain:port`) since the last [deliveryWake] began.
  final Set<String> _relaysDown = {};

  /// What a slate a contact took part in was for, from the events.
  final Map<String, PairingSlate> _slates = {};

  /// Key checks this wallet started (RFC 7.8): the new pairing and the old one it checks.
  final Map<String, String> _checking = {};

  /// New pairings the engine folded into the old one when the key check found the old keys, with
  /// that old one, which their payments belong to since.
  /// It deletes them once their last message is out, later and with no event, so
  /// they are never listed meanwhile: a contact has one pairing, the old one.
  final Map<String, String> _folded = {};

  /// A call to LEPIC: its pairing errors as the app's [PairingFailure], the rest mapped.
  /// [attach]: the call attaches a pairing ([lepicPairingFailure]).
  Future<T> _call<T>(Future<T> Function() call, {bool attach = false}) async {
    try {
      return await call();
    } on lepic.WalletError catch (error) {
      final failure = lepicPairingFailure(error.kind, error.message, attach);
      if (failure != null) throw pairingError(failure);
      throw mapLepicError(error);
    }
  }

  DateTime _ms(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);

  List<SasWord> _sas(List<lepic.SasEntry> e) => [for (final w in e) SasWord(w.emoji, w.name)];

  /// [inviter], [inviteLink] and [way] are given for a private pairing (a device link).
  PairingRecord _record(lepic.ContactView c, {bool? inviter, String? inviteLink, PairingWay? way}) => withRelayMoves(PairingRecord(
    id: c.contactId,
    // A private pairing in progress is listed with its pending state; a stored one by LEPIC's
    // derived status.
    state: c.state == lepic.PairingState.pendingInvite || c.state == lepic.PairingState.pendingReply
        ? lepicPairingState(c.state)
        : lepicPairingStatus(c.status),
    way: way ?? _ways[c.contactId] ?? PairingWay.link,
    // The inviter of a pairing whose answer came by hand: its confirm can be sent again.
    inviter: inviter ?? _confirmLinks.containsKey(c.contactId),
    inviteLink: inviteLink,
    createdAt: _ms(c.createdAtMs.toInt()),
    name: c.claimedName,
    label: c.label.isEmpty ? null : c.label,
    kind: lepicPairingParty(c.kind),
    sas: _sas(c.sas),
    verifiedAt: c.verifiedAtMs == null ? null : _ms(c.verifiedAtMs!.toInt()),
    allowInvoices: c.allowInvoices,
    seal: switch (c.seal) {
      lepic.SealState.on_ => SealMode.on,
      lepic.SealState.off => SealMode.off,
      lepic.SealState.degraded => SealMode.degraded,
    },
    homeRelay: c.homeRelay ?? '',
    contactId: c.appContact,
    // Since pairing until a sealed message opens, as LEPIC counts it for "lapsed".
    lastSealedIn: _ms((c.lastSealedInMs ?? c.createdAtMs).toInt()),
    relayDown: c.homeRelay != null && _relaysDown.contains(c.homeRelay),
    notAnswering: _isNotAnswering(c),
    otherDevice: c.importedFromBackup,
    checksKeys: _checking.containsKey(c.contactId),
    // Only from a verified address proof of this pairing; a pairing made before 26.10.25 has
    // none, and nothing here stands in for it.
    paymentsAddress: c.paymentsAddress,
    peerHeardAt: c.peerHeardAtMs == null ? null : _ms(c.peerHeardAtMs!.toInt()),
    peerVerifiedAt: c.peerVerifiedAtMs == null ? null : _ms(c.peerVerifiedAtMs!.toInt()),
    peerFeatures: c.peerFeatures,
    awaiting: c.awaiting,
    peerProfile: c.peerProfile,
    // What the contact's card says its wallet does: one without bit 1 is refused invoices.
    caps: PairingCaps.fromBits(c.peerCaps),
    endedReason: c.endedReason == null ? null : lepicPairingEndReason(c.endedReason!),
    endedAt: c.endedAtMs == null ? null : _ms(c.endedAtMs!.toInt()),
    requestedRelay: c.requestedRelay,
    peerDomain: c.peerDomain,
    peerDomainAttestation: c.peerDomainAttestation,
    domainStatus: _domain.statusOf(c.contactId, c.peerDomain),
    domainProvable: _domainProvable(c),
    domainChecking: _proving.containsKey(c.contactId) && _domainProvable(c),
    verifiedByDomain: c.verifiedAtMs != null && _domain.log.book.verified.containsKey(c.contactId),
  ), _moves.book, DateTime.now());

  /// The contacts whose code this wallet answered in this run of the app ([acceptInvite]): the
  /// invite's commitment bound their card, so a proof of their domain stands for the words.
  /// Kept in memory only; after a restart the words stay.
  final Set<String> _answeredHere = {};

  /// The [proveByDomain] running for each pairing: a second call meanwhile shares it.
  final Map<String, Future<bool>> _proving = {};

  bool _domainProvable(lepic.ContactView c) =>
      _answeredHere.contains(c.contactId) &&
      c.peerDomain != null &&
      c.state == lepic.PairingState.paired &&
      c.verifiedAtMs == null &&
      c.endedReason == null &&
      !c.removedByPeer;

  @override
  Future<bool> proveByDomain(String id) {
    final running = _proving[id];
    if (running != null) return running;
    // The screens show the check while it runs ([PairingRecord.domainChecking]), so its start
    // and its end are both a change, whatever it found.
    final check = _proveByDomain(id).whenComplete(() {
      _proving.remove(id);
      _contactsChanged(id);
    });
    _proving[id] = check;
    _contactsChanged(id);
    return check;
  }

  Future<bool> _proveByDomain(String id) async {
    try {
      final before = _record(await _w.contact(contactId: id));
      if (!before.domainProvable) return false;
      final status = before.domainStatus == DomainStatus.proven ? DomainStatus.proven : await _domain.run(before);
      if (status != DomainStatus.proven) {
        if (status != before.domainStatus) _contactsChanged(id);
        return false;
      }
      return await _verifyByDomain(id);
    } on Object catch (error) {
      logWarn('pairing', 'domain proof failed: ${error.runtimeType}');
      return false;
    }
  }

  /// Ends [id]'s pairing Verified as They match does, when it can still be: the words were
  /// not answered meanwhile. The contact's wallet is told as by the words.
  Future<bool> _verifyByDomain(String id) async {
    final now = await _w.contact(contactId: id);
    if (!_domainProvable(now) || _domain.statusOf(id, now.peerDomain) != DomainStatus.proven) return false;
    await _w.pairingSas(contactId: id, decision: lepic.SasDecision.match, relayMode: lepicRelayMode());
    _answeredHere.remove(id);
    try {
      await _domain.log.markVerified(id, DateTime.now().millisecondsSinceEpoch);
    } on Object catch (error) {
      logWarn('pairing', 'verified by domain not kept: ${error.runtimeType}');
    }
    logInfo('pairing', 'verified by domain');
    _contactsChanged(id);
    return true;
  }

  PairingRecord _pending(lepic.PendingPairingView p) => PairingRecord(
    id: p.contactId,
    state: p.inviter ? PairingState.pendingInvite : PairingState.pendingReply,
    way: _ways[p.contactId] ?? PairingWay.link,
    inviter: p.inviter,
    createdAt: _ms(p.createdAtMs.toInt()),
    name: p.inviter ? null : p.inviteName,
    label: p.label.isEmpty ? null : p.label,
    expiresAt: _ms(p.expiresAtMs.toInt()),
    inviteLink: _inviteLinks[p.contactId],
    expectAddress: p.expectAddress,
    homeRelay: p.homeRelay,
    // An answer the relay did not take, or a home relay that did not answer the last collect:
    // past its time such a pairing still waits for one drain (LEPIC LATE_DRAIN_WAIT).
    relayDown: _unposted.contains(p.contactId) || _relaysDown.contains(p.homeRelay),
    contactId: _attachLater[p.contactId],
  );

  /// The name the app shows for [contactId]: the user's label, else the name it chose.
  Future<String> _nameOf(String? contactId) async {
    if (contactId == null) return '';
    try {
      final c = await _w.contact(contactId: contactId);
      if (c.label.isNotEmpty) return c.label;
      final app = c.appContact;
      if (app != null) {
        final saved = (await _s.contacts()).where((x) => x.id == app).firstOrNull;
        if (saved != null) return saved.name;
      }
      return c.claimedName ?? '';
    } on lepic.WalletError {
      return '';
    }
  }

  /// LEPIC's transaction id of the slate [slateId] (the newest when there are two).
  Future<int?> _txOfSlate(String slateId) async {
    int? id;
    for (final t in await _w.transactions()) {
      if (t.slateId == slateId && (id == null || t.txId > id)) id = t.txId;
    }
    return id;
  }

  @override
  bool get supported => !_w.isDisposed;

  @override
  Future<List<PairingRecord>> pairings() => _call(() async {
    final pending = [for (final p in await _w.pairingsPending()) _pending(p)];
    var contacts = await _w.contacts();
    if (await _settleMoves(contacts)) contacts = await _w.contacts();
    final paired = [
      for (final c in contacts)
        if (!_folded.containsKey(c.contactId)) _record(c),
    ];
    // Newest first, as the app lists them; a new pairing still checking the keys of its
    // contact's old one last, so the contact's pairing stays the old one, which stays whatever
    // the check finds.
    final checking = [for (final r in paired.reversed) if (_checking.containsKey(r.id)) r];
    return [...pending.reversed, for (final r in paired.reversed) if (!_checking.containsKey(r.id)) r, ...checking];
  });

  @override
  Future<PairingRecord?> pairing(String id) async {
    for (final r in await pairings()) {
      if (r.id == id) return r;
    }
    return null;
  }

  @override
  Future<PairingRecord?> pairingForContact(String contactId) => _call(() async {
    final found = [
      for (final c in (await _w.pairingsForAppContact(appContact: contactId)).reversed)
        if (!_folded.containsKey(c.contactId)) _record(c),
    ];
    return contactPairingOf(found, contactId);
  });

  @override
  Future<List<KeptMessage>> keptMessages() => _call(() async {
    final kept = [
      for (final m in await _w.contactQuarantine())
        KeptMessage(
          id: m.id,
          contactId: m.contactId,
          code: m.reason,
          firstSeen: _ms(m.firstSeenMs.toInt()),
          attempts: m.attempts,
          size: m.size.toInt(),
        ),
    ]..sort((a, b) => a.firstSeen.compareTo(b.firstSeen));
    _s.checks.setUnreadable(kept.length);
    return kept;
  });

  @override
  Future<int> retryKept({String? id}) => _call(() async {
    final done = await _w.contactQuarantineRetry(id: id, relayMode: lepicRelayMode());
    logInfo('pairing', 'quarantine retried ${done.retried}, ${done.kept} left');
    // The count of one message is its own; the status shows them all.
    final left = id == null ? done.kept : (await _w.contactQuarantine()).length;
    _s.checks.setUnreadable(left);
    if (done.cleared > 0 && !_events.isClosed) _events.add(const PairingEvent(PairingEventKind.contactUpdated));
    return left;
  });

  @override
  Future<bool> removeKept(String id) => _call(() async {
    final gone = await _w.contactQuarantineDiscard(id: id);
    _s.checks.setUnreadable((await _w.contactQuarantine()).length);
    return gone;
  });


  @override
  Future<PairingRecord> standingCode({required String name}) => _call(() async {
    // LEPIC keeps the standing code and makes it anew when it was answered, has under a day
    // left, names another relay than the wallet's now or another name (withdrawing the old
    // one then). Online on the wallet's own relay; it sends nothing.
    final invite = await _w.pairingStandingInvite(name: name.trim());
    final id = invite.contactId;
    _inviteLinks[id] = invite.link;
    _ways[id] = PairingWay.link;
    return PairingRecord(
      id: id,
      state: PairingState.pendingInvite,
      way: PairingWay.link,
      inviter: true,
      createdAt: DateTime.now(),
      name: name.trim(),
      expiresAt: _ms(invite.expiresAtMs.toInt()),
      inviteLink: invite.link,
    );
  });

  @override
  Future<int> setOwnName(String name) => _call(() => _w.contactsSetOwnName(name: name.trim()));

  @override
  Future<void> cancelInvite(String id) => _call(() => _w.pairingCancel(contactId: id));

  /// A reply or confirmation pasted by hand.
  Future<PairingRecord> _enterLink(String link) => _call(() async {
    final r = await _w.pairingEnterLink(text: link, relayMode: lepicRelayMode());
    final id = r.contactId;
    if (r.outcome == lepic.PairingLinkOutcome.ignored || id == null) throw pairingError(PairingFailure.notFound);
    if (r.link case final confirm?) _confirmLinks[id] = confirm;
    await _attachPending(id);
    return (await pairing(id)) ?? (throw pairingError(PairingFailure.notFound));
  });

  @override
  Future<PairingRecord> openReply(String link) => _enterLink(link);

  @override
  Future<PairingRecord> openConfirm(String link) => _enterLink(link);

  @override
  Future<String> confirmLink(String id) async => _confirmLinks[id] ?? (throw pairingError(PairingFailure.notFound));

  PairingInvitePreview _preview(String link, lepic.InvitePreview p) => PairingInvitePreview(
    token: link,
    name: p.claimedName,
    expiresAt: _ms(p.expiresAtMs.toInt()),
    kind: lepicPairingParty(p.kind),
    homeRelay: p.homeRelay,
    wordsAvailable: lepicRelayMode() == lepic.ContactRelayMode.online,
    inviteKey: inviteKeyOf(link),
  );

  @override
  Future<PairingInvitePreview> openInvite(String link) => _call(() async {
    final preview = await _w.pairingPreview(link: link.trim());
    _refuseOwn(preview);
    return _preview(link.trim(), preview);
  });

  /// This wallet's own invite, opened here: refused before "Pair with …?", which
  /// LEPIC would only refuse on the answer. LEPIC's preview knows every invite this wallet
  /// made, standing, waiting or cancelled, also after a restart.
  void _refuseOwn(lepic.InvitePreview p) {
    if (p.own) throw pairingError(PairingFailure.ownCard);
  }

  @override
  Future<PairingRecord> acceptInvite({
    required String token,
    required String name,
    String? contactId,
    bool byHand = false,
  }) => _call(() async {
    final answer = await _w.pairingAccept(
      link: token,
      name: name.trim(),
      byHand: byHand,
      relayMode: lepicRelayMode(),
      pairingClass: lepic.PairingClass.contact,
    );
    final id = answer.contactId;
    _replyLinks[id] = answer.replyLink;
    _ways[id] = PairingWay.link;
    // A code's answer may end Verified by the domain.
    _answeredHere.add(id);
    if (contactId != null) _attachLater[id] = contactId;
    if (!answer.posted && !byHand) _unposted.add(id);
    return (await pairing(id)) ??
        PairingRecord(
          id: id,
          state: PairingState.pendingReply,
          way: PairingWay.link,
          inviter: false,
          createdAt: DateTime.now(),
          relayDown: _unposted.contains(id),
          contactId: contactId,
        );
  });

  @override
  Future<String> replyLink(String id) async => _replyLinks[id] ?? (throw pairingError(PairingFailure.notFound));

  @override
  Future<PairingRecord?> checkWords(String id, PairingCheck check) => _call(() async {
    await _w.pairingSas(
      contactId: id,
      decision: switch (check) {
        PairingCheck.match => lepic.SasDecision.match,
        PairingCheck.mismatch => lepic.SasDecision.mismatch,
        PairingCheck.skip => lepic.SasDecision.skip,
      },
      relayMode: lepicRelayMode(),
    );
    // Words checked now: the pairing no longer stands on its domain proof.
    if (check != PairingCheck.skip && _domain.log.book.verified.containsKey(id)) await _domain.log.markVerified(id, null);
    // A mismatch ends the record and keeps it: the ended record comes back.
    if (check == PairingCheck.mismatch) {
      if (_privateLinks.containsKey(id) || (await _w.privatePairings()).any((c) => c.contactId == id)) return _privateOf(id);
      try {
        return _record(await _w.contact(contactId: id));
      } on lepic.WalletError catch (error) {
        if (error.kind == lepic.WalletErrorKind.contactNotFound) return null;
        rethrow;
      }
    }
    if (_privateLinks.containsKey(id) || (await _w.privatePairings()).any((c) => c.contactId == id)) return _privateOf(id);
    return _record(await _w.contact(contactId: id));
  });

  @override
  Future<void> deliveryWake({bool open = false, bool quiet = false}) async {
    if (!supported || NetGate.mailboxesOff) return;
    // What the sweep expires is news of the same run.
    await _s.checks.notices.during(() async {
      try {
        await _wake(open: open, quiet: quiet);
      } on lepic.WalletError catch (error) {
        logWarn('pairing', 'delivery wake failed: ${error.kind.name}');
      } finally {
        // Contact invoices arrive with this read: what ran out expires on the same beat.
        if (!_s._wallet.isDisposed) await _s._sweep();
      }
    });
  }

  /// One round of LEPIC's delivery now, as the check of the contacts' mailboxes: a relay that
  /// does not answer comes back as an event ([_relaysDown]). [open]: LEPIC takes back at once a
  /// mailbox another install of the wallet took over, and the messages kept unread are tried
  /// again.
  Future<void> _wake({bool open = false, bool quiet = false}) => _s.checks.run<int>(
    CheckSource.collect,
    () async {
      _relaysDown.clear();
      await _w.deliveryWake(open: open);
      final unreadable = await _tendQuarantine(retry: open);
      // A claimed domain is checked after the read, not in it; what is not due is skipped.
      unawaited(_checkDomains());
      return unreadable;
    },
    quiet: quiet,
    outcomeOf: (unreadable) => CheckOutcome(unreadable: unreadable),
  );

  /// How many messages the wallet keeps unread (LEPIC's quarantine), for the status. Old ones are
  /// removed; with [retry] (on open, which an update also goes through) the rest are tried again.
  /// A failure leaves them for the next time.
  Future<int> _tendQuarantine({required bool retry}) async {
    try {
      final keep = Duration(days: appConfig.number('contacts.quarantine_keep_days'));
      final oldest = DateTime.now().subtract(keep).millisecondsSinceEpoch;
      var kept = await _w.contactQuarantine();
      for (final m in kept) {
        if (m.firstSeenMs.toInt() < oldest) await _w.contactQuarantineDiscard(id: m.id);
      }
      kept = kept.where((m) => m.firstSeenMs.toInt() >= oldest).toList();
      if (kept.isEmpty || !retry) return kept.length;
      final done = await _w.contactQuarantineRetry(relayMode: lepicRelayMode());
      logInfo('pairing', 'quarantine retried ${done.retried}, ${done.kept} left');
      return done.kept;
    } on lepic.WalletError catch (error) {
      logWarn('pairing', 'quarantine not tended: ${error.kind.name}');
      return 0;
    }
  }

  @override
  Future<void> removePairing(String id) => _call(() async {
    // The other side is told, best effort, so it stops sending through it (RFC 7.6).
    await _w.contactUnpair(contactId: id, relayMode: lepicRelayMode());
  });

  @override
  Future<PairingRecord> setSeal(String id, bool on) => _call(() async {
    await _w.contactSetSeal(contactId: id, seal: on);
    return _record(await _w.contact(contactId: id));
  });

  @override
  Future<int> setAllowInvoices(String id, bool on) => _call(() async {
    final before = on ? 0 : (await _w.contactInvoices()).where((i) => i.contactId == id).length;
    await _w.contactSetAllowInvoices(contactId: id, allow: on);
    if (on) return 0;
    final after = (await _w.contactInvoices()).where((i) => i.contactId == id).length;
    return before - after;
  });

  /// Attaches a pending pairing that completed to the contact it was made for.
  Future<void> _attachPending(String id) async {
    final app = _attachLater.remove(id);
    if (app == null) return;
    try {
      await attach(id, app);
    } on WalletError catch (error) {
      logWarn('pairing', 'could not attach a pairing: ${error.kind.name}');
    }
  }

  @override
  Future<PairingRecord> attach(String id, String? contactId, {String? contactAddress}) => _call(attach: true, () async {
    // The one check of every way in (pickers, the same-name offer, an invite made from a
    // contact) is LEPIC's: refused, nothing changed, when the contact's Epicbox address is not
    // the one the pairing proves (`OtherAddress`) or the pairing proves none, as one made
    // before 26.10.25 (`AddressProofMissing`). The proven address is written into the book by
    // the app at Verified only ([writeProvenAddress]), never here.
    // The contact's own address when the caller gave none (a pairing attached as it completes).
    final given = contactAddress ?? (contactId == null ? null : (await _s.contacts()).where((c) => c.id == contactId).firstOrNull?.epicbox);
    final address = given == null || given.trim().isEmpty ? null : lepicEpicboxAddress(given);
    // A contact that has a pairing already: the new one checks whether its keys are back.
    final before = contactId == null ? const <lepic.ContactView>[] : await _w.pairingsForAppContact(appContact: contactId);
    await _w.contactAttach(contactId: id, appContact: contactId, appAddress: contactId == null ? null : address);
    final old = before
        .where((c) => c.contactId != id && c.state != lepic.PairingState.keysChanged && c.status != lepic.PairingStatus.ended)
        .firstOrNull;
    if (old != null) {
      try {
        // No check allowed now (one a day per slot): LEPIC puts the new pairing in keys
        // changed at once and says so (contactKeysChanged), so the dead old one is not used.
        final started = await _w.contactKeyCheck(new_: id, old: old.contactId, relayMode: lepicRelayMode());
        if (started == lepic.KeyCheckStart.sent) _checking[id] = old.contactId;
      } on lepic.WalletError catch (error) {
        logWarn('pairing', 'key check not started: ${error.kind.name}');
        // Said, not silent: the contact now uses the new pairing.
        if (error.kind == lepic.WalletErrorKind.keyCheckRefused && !_events.isClosed) {
          _events.add(PairingEvent(PairingEventKind.keyCheckRefused, pairingId: id, name: await _nameOf(id)));
        }
      }
    }
    return _record(await _w.contact(contactId: id));
  });

  @override
  Future<PairingRecord> resolveKeysChanged(String id, KeysChoice choice) => _call(() async {
    final app = (await _w.contact(contactId: id)).appContact;
    await _w.contactKeysResolve(
      new_: id,
      decision: choice == KeysChoice.keepOld ? lepic.KeysDecision.keepOld : lepic.KeysDecision.useNew,
    );
    if (choice == KeysChoice.useNew) {
      // The new keys are the contact's: its older pairings are the ones the other side lost
      // (a restore), dead, so they do not stay on the contact as if they worked.
      final kept = await _w.contact(contactId: id);
      if (app != null) {
        for (final c in await _w.pairingsForAppContact(appContact: app)) {
          if (c.contactId != id && c.createdAtMs < kept.createdAtMs) await _w.contactRemove(contactId: c.contactId);
        }
      }
      return _record(kept);
    }
    final kept = app == null ? null : (await _w.pairingsForAppContact(appContact: app)).lastOrNull;
    if (kept == null) throw pairingError(PairingFailure.notFound);
    return _record(kept);
  });

  @override
  Future<IssuedInvoice> requestPayment({required String id, required BigInt amount, String? message}) =>
      _s._issueToContact(contactId: id, amount: amount, message: message);

  @override
  Future<Slate> requestFile({required BigInt amount, String? message, RequestShared? shared}) =>
      _s._issueFile(amount: amount, message: message, shared: shared);

  @override
  Future<String> sealSlate({required String id, required String slateJson}) => _call(() async {
    final slateId = (jsonDecode(slateJson) as Map<String, Object?>)['id'];
    final txId = slateId is String ? await _txOfSlate(slateId) : null;
    if (txId == null) throw const WalletError(kind: WalletErrorKind.invalidSlate, message: 'no transaction for this slate');
    return _w.contactSealSlate(contactId: id, txId: txId);
  });

  @override
  Future<OpenedSlate> openSlate(String text) => _call(() async {
    if (!isSealedLepicText(text)) return OpenedSlate(slateJson: text);
    final v = await _w.sealedOpen(text: text.trim());
    return OpenedSlate(
      pairingId: v.contactId,
      sealed: true,
      stage: lepicSlateStage(v.stage),
      slateId: v.slateId,
      amount: v.amount,
      fee: v.fee,
      purpose: v.purpose == null ? null : lepicSlatePurpose(v.purpose!),
      reference: v.reference,
      messages: lepicMessages(v.messages),
    );
  });

  @override
  Future<PaidSealedRequest> paySealedRequest(String text, {required BigInt amount, BigInt? maxFee}) => _s._nodeGuard('pay sealed request', () async {
    final a = await _call(
      () async => _w.sealedPay(
        text: text.trim(),
        amount: amount,
        minimumConfirmations: await _s._balanceConfirmations(),
        options: await _s._spendHeldOnly(maxFee: maxFee),
      ),
    );
    logInfo('invoices', 'sealed request paid');
    await _s._keepRequestAnswer(a.slateId, a.answer);
    return PaidSealedRequest(
      paid: PaidRequestFile(txId: a.txId, slateId: a.slateId, amount: a.amount, fee: a.fee, json: a.answer),
      sealed: a.sealed,
    );
  });

  @override
  Future<SealedReply> receiveSealed(String text, {String? message}) => _call(() async {
    final a = await _w.sealedReceive(text: text.trim(), message: _message(message));
    return SealedReply(slateId: a.slateId, answer: a.answer, sealed: a.sealed);
  });

  @override
  Future<TxEntry> finalizeSealed(String text) => _call(
    () => _s._finished(
      () => _w.sealedOpen(text: text.trim()).then((slate) => (id: slate.slateId, stage: slate.stage)),
      () => _w.sealedFinalize(text: text.trim()),
    ),
  );

  @override
  Future<TxEntry> sendViaMailbox({
    required String id,
    required BigInt amount,
    required BigInt minimumConfirmations,
    String? message,
    SendOptions? options,
  }) => _call(() async {
    // LEPIC checks the pairing before it locks anything, makes the payment and queues it
    // sealed for the contact's mailbox (RFC 9.1), posted when relays may be reached; one it
    // could not queue it cancels. The answer comes back by collecting.
    final sent = await _s._approved(
      options?.approval,
      () async => _w.contactSend(
        contactId: id,
        amount: amount,
        minimumConfirmations: minimumConfirmations,
        message: _message(message),
        options: await _s._spendOptions(amount, minimumConfirmations, options),
        purpose: lepic.SlatePurpose.payment,
        relayMode: lepicRelayMode(),
      ),
    );
    _slates[sent.slateId] = PairingSlate(pairingId: id, purpose: SlatePurpose.payment);
    _s._collectSoon();
    return _s._sentEntry(sent, pairingId: id);
  });

  // The engine marks pairings restored from a backup; they work here as they are.
  @override
  Future<int> useImportedPairings() => _call(() async => (await _w.contacts()).where((c) => c.importedFromBackup).length);

  @override
  Future<PairingSlate?> slateOf(String slateId) => _call(() async {
    final known = _slates[slateId];
    if (known != null) return known;
    final txId = await _txOfSlate(slateId);
    final contact = txId == null ? null : await _w.contactOfTransaction(txId: txId);
    return contact == null ? null : PairingSlate(pairingId: contact, purpose: SlatePurpose.payment);
  });

  @override
  Stream<PairingEvent> events() {
    return _events.stream;
  }

  // Private pairings (linked devices): LEPIC's private class, never listed with the contacts.

  /// Private invites this run made, by id: their link for the QR, and that this side invited.
  final Map<String, String> _privateLinks = {};

  @override
  bool get privateSupported => true;

  PairingRecord _privateRecord(lepic.ContactView c) =>
      _record(c, inviter: _privateLinks.containsKey(c.contactId), inviteLink: _privateLinks[c.contactId], way: PairingWay.link);

  @override
  Stream<String> privatePaired() => _privatePaired.stream;

  @override
  Future<List<PairingRecord>> privatePairings() => _call(() async {
    final all = [for (final c in await _w.privatePairings()) _privateRecord(c)];
    return all.reversed.toList();
  });

  Future<PairingRecord> _privateOf(String id) async {
    for (final c in await _w.privatePairings()) {
      if (c.contactId == id) return _privateRecord(c);
    }
    throw pairingError(PairingFailure.notFound);
  }

  @override
  Future<PairingRecord> makePrivateInvite({required String name, required String homeRelay, Duration expiry = privateInviteExpiry}) =>
      _call(() async {
        // The shortest expiry LEPIC offers; the link flow itself gives up after [expiry].
        final invite = await _w.pairingInvite(
          name: name.trim(),
          kind: lepic.ContactKind.person,
          expiry: lepic.InviteExpiry.oneHour,
          relayMode: lepicRelayMode(),
          // No words: no meeting relay is asked.
          homeRelay: homeRelay,
          pairingClass: lepic.PairingClass.private,
        );
        _privateLinks[invite.contactId] = invite.link;
        return _privateOf(invite.contactId);
      });

  @override
  Future<PairingRecord> acceptPrivateInvite({required String link, required String name}) => _call(() async {
    final answer = await _w.pairingAccept(
      link: link.trim(),
      name: name.trim(),
      byHand: false,
      relayMode: lepicRelayMode(),
      pairingClass: lepic.PairingClass.private,
    );
    return _privateOf(answer.contactId);
  });

  @override
  Future<void> postPayload({required String id, required List<int> bytes}) => _call(() async {
    await _w.contactPostPayload(contactId: id, payload: Uint8List.fromList(bytes), relayMode: lepicRelayMode());
  });

  @override
  Future<List<PairingPayload>> payloads() => _call(() async => [
    for (final p in await _w.contactPayloads())
      PairingPayload(id: p.id, pairingId: p.contactId, bytes: p.payload, receivedAt: _ms(p.receivedAtMs.toInt())),
  ]);

  @override
  Future<void> ackPayloads(List<String> ids) => _call(() async {
    if (ids.isNotEmpty) await _w.contactPayloadsAck(ids: ids);
  });

  /// A LEPIC wallet event about a contact, as the app's, or nothing for any other.
  Future<void> onWalletEvent(lepic.WalletEvent e) async {
    final id = e.contactId;
    final slateId = e.slateId;
    if (e.kind == lepic.WalletEventKind.contactRelayMoveRequested) {
      if (id != null && !_events.isClosed) await _settleContact(id);
      return;
    }
    if (e.kind == lepic.WalletEventKind.homeRelayUnreachable && e.relay != null) _relaysDown.add(e.relay!);
    if (e.kind == lepic.WalletEventKind.contactKeysRestored && id != null) {
      // The old pairing [id] has its keys back: the new one checking it was folded into it.
      for (final fresh in [for (final c in _checking.entries) if (c.value == id) c.key]) {
        _checking.remove(fresh);
        _folded[fresh] = id;
      }
    }
    if (e.kind == lepic.WalletEventKind.contactKeysChanged && id != null) _checking.remove(id);
    // A payment a contact sent sealed, whatever purpose its sender named, is an ordinary
    // receive from that contact.
    if ((e.kind == lepic.WalletEventKind.contactPaymentFinalized || e.kind == lepic.WalletEventKind.withdrawalFromContact) &&
        id != null &&
        slateId != null) {
      _slates[slateId] = PairingSlate(pairingId: id, purpose: SlatePurpose.payment);
    }
    if (e.kind == lepic.WalletEventKind.pairingReplied || e.kind == lepic.WalletEventKind.pairingConfirmed) {
      if (id != null) {
        _unposted.remove(id);
        await _attachPending(id);
      }
    }
    // The contact's confirm is in: a proven domain ends the pairing Verified, with or without
    // the words on screen.
    if (e.kind == lepic.WalletEventKind.pairingConfirmed && id != null && _answeredHere.contains(id)) {
      unawaited(proveByDomain(id));
    }
    final kind = switch (e.kind) {
      lepic.WalletEventKind.pairingReplied => PairingEventKind.replied,
      lepic.WalletEventKind.pairingConfirmed => PairingEventKind.confirmed,
      lepic.WalletEventKind.pairingFailed => PairingEventKind.failed,
      lepic.WalletEventKind.contactUpdated => switch (e.contactChange) {
        lepic.ContactChange.heard => PairingEventKind.heard,
        lepic.ContactChange.peerVerified => PairingEventKind.peerVerified,
        lepic.ContactChange.address => PairingEventKind.addressUpdated,
        lepic.ContactChange.ended => PairingEventKind.ended,
        lepic.ContactChange.card || null => PairingEventKind.contactUpdated,
      },
      lepic.WalletEventKind.homeRelayUnreachable => PairingEventKind.homeRelayUnreachable,
      lepic.WalletEventKind.contactKeysRestored => PairingEventKind.keysRestored,
      lepic.WalletEventKind.contactKeysChanged => PairingEventKind.keysChanged,
      lepic.WalletEventKind.invoiceFromContact => PairingEventKind.invoiceFromContact,
      lepic.WalletEventKind.withdrawalFromContact || lepic.WalletEventKind.sealedReceived => PairingEventKind.sealedReceived,
      lepic.WalletEventKind.sealedUnopenable => PairingEventKind.sealedUnopenable,
      lepic.WalletEventKind.outboxDelivered => PairingEventKind.outboxDelivered,
      lepic.WalletEventKind.outboxStuck => PairingEventKind.outboxStuck,
      lepic.WalletEventKind.contactPaymentFinalized => PairingEventKind.paymentFinalized,
      lepic.WalletEventKind.contactUnpaired => PairingEventKind.unpaired,
      _ => null,
    };
    if (kind == null || _events.isClosed) return;
    // A linked device's pairing (the private class) is no contact: the link flow and the
    // device service show its news. As a contact notice it offered a words check with no
    // contact behind it. That it was made goes to the device service ([privatePaired]).
    if (id != null && (_privateLinks.containsKey(id) || (await _w.privatePairings()).any((c) => c.contactId == id))) {
      final made = kind == PairingEventKind.replied || kind == PairingEventKind.confirmed;
      if (made && !_privatePaired.isClosed) _privatePaired.add(id);
      return;
    }
    // The relay's contact: the event names the relay, the app the contact whose it is.
    var contact = id;
    if (contact == null && e.relay != null) {
      contact = (await _w.contacts()).where((c) => c.homeRelay == e.relay).firstOrNull?.contactId;
    }
    _events.add(
      PairingEvent(
        kind,
        pairingId: contact,
        name: await _nameOf(contact),
        failure: switch (e.pairingFailure) {
          lepic.PairingFailureReason.changedOnTheWay => PairingFailure.changedOnTheWay,
          lepic.PairingFailureReason.expired => PairingFailure.noAnswer,
          lepic.PairingFailureReason.notConfirmed => PairingFailure.notCompleted,
          lepic.PairingFailureReason.refused => PairingFailure.alreadyUsed,
          lepic.PairingFailureReason.otherAddress => PairingFailure.otherWallet,
          lepic.PairingFailureReason.addressProofMissing => PairingFailure.addressProofMissing,
          lepic.PairingFailureReason.crossed => PairingFailure.crossed,
          lepic.PairingFailureReason.kindDiffers => PairingFailure.kindDiffers,
          null => null,
        },
        slateId: slateId,
        amount: e.amount,
        endedReason: e.endedReason == null ? null : lepicPairingEndReason(e.endedReason!),
      ),
    );
  }

  /// The app missed wallet events: every list is read again.
  void eventsMissed() {
    if (!_events.isClosed) _events.add(const PairingEvent(PairingEventKind.eventsMissed));
  }

  void close() {
    _events.close();
    _privatePaired.close();
  }

  /// The pairings for the `.wfeh` backup (RFC 9.5): LEPIC's own document, which holds no
  /// secret.
  Future<Map<String, Object?>?> exportBackup() async {
    if ((await _w.contacts()).isEmpty) return null;
    return {'lepic': await _w.contactsExport()};
  }

  /// Takes the pairings of a backup in; they are marked as possibly in use elsewhere too.
  Future<int> importBackup(Map<String, Object?>? backup) async {
    final document = backup?['lepic'];
    if (document is! String) return 0;
    final before = {for (final c in await _w.contacts()) c.contactId};
    final summary = await _w.contactsImport(document: document);
    if (summary.imported > 0) {
      // A restored pairing may be stale or gone: ask each one once, whatever its kind.
      final restored = {for (final c in await _w.contacts()) c.contactId}.difference(before);
      if (restored.isNotEmpty) unawaited(checkContacts(only: restored).then<void>((_) {}, onError: (Object _) {}));
    }
    return summary.imported;
  }
}

/// LEPIC's armored sealed text (RFC 3.5): `BEGINEPICSEALED` or, with native slates, `BEGINEPICTX.`
/// after optional whitespace.
bool isSealedLepicText(String text) => isSealedText(text);

/// [address] with its Epicbox server: a bare key names the settings' `epicbox.default`. LEPIC
/// refuses an address without one and has no default of its own.
String lepicEpicboxAddress(String address) {
  final a = address.trim();
  if (a.isEmpty || a.contains('@') || a.contains('://') || !hostSettingsLoaded) return address;
  return '$a@${hostSettings.epicboxDefault}';
}
