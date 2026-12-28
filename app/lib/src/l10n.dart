// SPDX-License-Identifier: Apache-2.0
/// Localisation helpers: the `context.l10n` shortcut, the languages offered in settings, and
/// number and date text in the reader's conventions.
///
/// Strings live in `lib/l10n/app_<locale>.arb`; `flutter gen-l10n` (run by pub get, run, build
/// and test) turns them into [AppLocalizations]. Log lines, the feedback report and files meant
/// for other programs stay in English and never go through here.
library;

import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart' show initializeDateFormatting;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import '../l10n/app_localizations.dart';
import 'history/domain_check_book.dart' show CheckoutMark;
import 'models.dart' show NodePostAnswer, RecoveryState, TxDelivery, TxNodePost, TxRecovery, nodeDropped, nodeSilent, nodeUnchecked;
import 'network.dart' show chainShownName;
import 'network_gate.dart' show NetGate;
import 'wallet_service.dart' show Chain;

export '../l10n/app_localizations.dart';

/// The delegates for MaterialApp: the app's strings, then material_ui's Material, Cupertino and
/// widgets localisations. [AppLocalizations.localizationsDelegates] still lists the framework's
/// deprecated delegates in Flutter 3.50 (flutter/flutter#191072), whose strings Material widgets
/// from material_ui do not read; use this until gen-l10n emits material_ui's.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension L10nContext on BuildContext {
  /// The strings for the app's current language.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// A language the app is translated into, named in that language, as language pickers do.
typedef AppLanguage = ({String code, String name});

/// Every translation, in the order settings lists them. Keep in step with `lib/l10n/`.
const List<AppLanguage> appLanguages = [
  (code: 'en', name: 'English'),
  (code: 'de', name: 'Deutsch'),
  (code: 'pl', name: 'Polski'),
  (code: 'ru', name: 'Русский'),
  (code: 'zh', name: '简体中文'),
  (code: 'th', name: 'ไทย'),
];

/// English strings, for tests and for code that must not depend on the user's language.
AppLocalizations get englishStrings => lookupAppLocalizations(const Locale('en'));

/// A [FormatException] whose message the user reads, produced in their language when shown.
/// [message] stays English, for logs.
class LocalizedFormatException extends FormatException {
  LocalizedFormatException(this.text, [Object? source])
    : super(text(englishStrings), source);

  final String Function(AppLocalizations l) text;
}

// Numbers.

/// [canonical] number text, as `formatEpic` and `fiatText` write it (`,` between thousands, `.`
/// before decimals), in the separators of [l]'s language: `1,234.5` is `1.234,5` in German and
/// `1 234,5` (with a no-break space) in Polish and Russian.
///
/// Display only. Amount fields take `.` or `,` as the decimal separator and no grouping, so put
/// [localDecimal] text in a field, never this.
String localDigits(AppLocalizations l, String canonical) {
  final symbols = NumberFormat.decimalPattern(l.localeName).symbols;
  final group = symbols.GROUP_SEP;
  final decimal = symbols.DECIMAL_SEP;
  if (group == ',' && decimal == '.') return canonical;
  final out = StringBuffer();
  for (final char in canonical.split('')) {
    out.write(switch (char) {
      ',' => group,
      '.' => decimal,
      _ => char,
    });
  }
  return out.toString();
}

/// An ungrouped amount such as `1.5` with [l]'s decimal separator (`1,5` in German), for text
/// the app puts into an amount field. `parseEpic` reads either separator back.
String localDecimal(AppLocalizations l, String canonical) {
  final decimal = NumberFormat.decimalPattern(l.localeName).symbols.DECIMAL_SEP;
  return decimal == '.' ? canonical : canonical.replaceAll('.', decimal);
}

/// A whole number with [l]'s thousands separator: `2,500,000`, `2.500.000`, `2 500 000`.
String localInt(AppLocalizations l, Object number) =>
    NumberFormat.decimalPattern(l.localeName).format(
      number is BigInt ? number.toInt() : number as num,
    );

/// A percentage as [l]'s language writes it (`40%` in English, `40 %` with a no-break space
/// in German, Polish and Russian): the one way every percent on both platforms is shown.
/// [value] is 0–100; a fraction is rounded unless [decimals] keeps some.
String percentText(AppLocalizations l, num value, {int decimals = 0}) =>
    l.percentValue(decimals == 0 ? localInt(l, value.round()) : localDigits(l, value.toStringAsFixed(decimals)));

// Dates. English keeps the day-first style the app always had ("21 Sep 2026"); the other
// languages use CLDR's patterns ("21. Sept. 2026", "2026年9月21日").

bool _dateData = false;

/// [t] in [format], with CLDR's names and patterns of every language loaded first (once, and at
/// once: the Future only reports it). Material's localizations load them too, but a screen
/// built without them (the desktop's settings in a test) formats the restore start as well.
String _date(DateFormat Function() format, DateTime t) {
  if (!_dateData) {
    initializeDateFormatting();
    _dateData = true;
  }
  return format().format(t);
}

/// `21 Sep 2026`.
String localDay(AppLocalizations l, DateTime t) =>
    _date(() => l.localeName == 'en' ? DateFormat('d MMM y', 'en') : DateFormat.yMMMd(l.localeName), t);

/// `21 September`, the month in full.
String localDayMonthLong(AppLocalizations l, DateTime t) =>
    _date(() => l.localeName == 'en' ? DateFormat('d MMMM', 'en') : DateFormat.MMMMd(l.localeName), t);

/// `21 Sep`.
String localDayMonth(AppLocalizations l, DateTime t) =>
    _date(() => l.localeName == 'en' ? DateFormat('d MMM', 'en') : DateFormat.MMMd(l.localeName), t);

/// `September 2021`, `Wrzesień 2021`, `2021年9月`: a month and its year as a value on its own
/// (the restore start), capitalised: Polish and Russian write the month small only inside a
/// sentence.
String localMonthYear(AppLocalizations l, DateTime t) {
  final s = _date(() => DateFormat.yMMMM(l.localeName), t);
  return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

/// `Sep`, `Sept.`, `9月`: a month's short name on its own (the standalone form: `wrz`, not
/// a date's), in a month picker's grid.
String localMonthShort(AppLocalizations l, DateTime t) =>
    _date(() => DateFormat.LLL(l.localeName), t);

/// `2021`, `2021年`: a year as a picker's header shows it.
String localYear(AppLocalizations l, DateTime t) => _date(() => DateFormat.y(l.localeName), t);

/// `14:05`, on the 24-hour clock in every language the app has.
String localClock(AppLocalizations l, DateTime t) =>
    _date(() => DateFormat.Hm(l.localeName), t);

// Names.

/// A chain's name, for the development builds only (`devNetworksBuild`): release builds show
/// no network name anywhere, so these are English literals and not in the l10n tables.
/// [l] is kept so the callers need no change.
String chainName(AppLocalizations l, Chain chain) => chainShownName(chain);

/// One sentence on what a chain is, for the development network picker (English only).
String chainDescription(AppLocalizations l, Chain chain) => switch (chain) {
  Chain.mainnet => 'The real Epic Cash network.',
  Chain.floonet => 'A public test network. Its coins have no value.',
  Chain.usernet => 'A test network running on this computer.',
};

/// ` (Test network)` to put after a title on a test network, empty for Mainnet. The
/// callers show it only when `devNetworksProvider` is on.
String networkSuffix(AppLocalizations l, Chain chain) => switch (chain) {
  Chain.mainnet => '',
  Chain.floonet || Chain.usernet => ' (${chainShownName(chain)})',
};

/// Plain words for an auto-lock choice: `Never`, `Immediately`, `After 5 minutes`.
String autoLockLabel(AppLocalizations l, int? minutes) => switch (minutes) {
  null => l.autoLockNever,
  0 => l.autoLockImmediately,
  _ => l.autoLockAfterMinutes(minutes),
};


/// The line under a payment's Message: which way the text went. The sender's message on an
/// incoming payment is "From the sender"; this wallet's own is "Sent to the recipient" (or to
/// the sender, for the receiver's message on an invoice).
String messageHint(AppLocalizations l, {required bool incoming, required bool bySender}) =>
    switch ((incoming, bySender)) {
      (false, true) => l.txDetailsMessageHintToRecipient,
      (true, true) => l.txDetailsMessageHintFromSender,
      (false, false) => l.txDetailsMessageHintFromRecipient,
      (true, false) => l.txDetailsMessageHintToSender,
    };

/// The status word of a payment whose coins are being recovered; one no node confirmed asks for
/// the press its page asks for ([recoveryLine]).
String recoveringWord(AppLocalizations l, TxRecovery? r) => r?.state == RecoveryState.uncertain ? l.txStatusRecoverAgain : l.txStatusRecovering;

/// The line on a payment whose coins are being recovered; null when no recovery runs or it is done
/// (the payment then shows as cancelled), nor for a failed one once the payment is [onNetwork].
String? recoveryLine(AppLocalizations l, TxRecovery? r, {bool onNetwork = false}) => switch (r?.state) {
  RecoveryState.uncertain => l.txDetailsRecoveryUncertain,
  RecoveryState.posting || RecoveryState.posted => l.txDetailsRecoveryWaiting,
  RecoveryState.confirming => l.txDetailsRecoveryConfirming(r!.confirmations, r.needed),
  RecoveryState.failed when !onNetwork => l.txDetailsRecoveryFailed,
  RecoveryState.failed || RecoveryState.done || null => null,
};

/// The value of a payment's Node's answer row: the class of the node's latest answer in words,
/// and the number of posts. The node's own text shows only under Technical details.
String nodeAnswer(AppLocalizations l, TxNodePost p) => l.txDetailsNodeAnswer(nodeAnswerWord(l, p), p.attempts);

/// The class of the node's answer to a post, in words; phone and desktop.
String nodeAnswerWord(AppLocalizations l, TxNodePost p) => switch (p.answer) {
  NodePostAnswer.accepted => l.txNodeAccepted,
  NodePostAnswer.alreadyOnChain => l.txNodeOnChain,
  NodePostAnswer.spentInputs => l.txNodeSpentInputs,
  NodePostAnswer.overCapacity => l.txStatusNodeBusy,
  NodePostAnswer.chainUnread => l.txNodeChainUnread,
  NodePostAnswer.refused => l.txNodeRefused,
  NodePostAnswer.unreachable => l.txNodeUnreachable,
  NodePostAnswer.dropped => l.txNodeMissing,
};

/// The heading of a finished payment the wallet has not seen on the network, by what the node did
/// with its latest post ([post]); phone and desktop. [other] is the page's own.
String notPostedTitle(AppLocalizations l, TxNodePost? post, {String? other}) =>
    nodeUnchecked(post) ? l.workChecking : nodeSilent(post) ? l.txStatusNodeSilent : other ?? l.txStatusNotPosted;

/// The line under [notPostedTitle]. Only a node that refused the payment did not take it
/// ([refused], the page's own words): one that gave no answer may have, and one never asked
/// said nothing. Whether this wallet [pays] says if it is told not to pay again yet.
String notPostedText(AppLocalizations l, TxNodePost? post, {required bool pays, String? refused}) => nodeDropped(post)
    ? l.txDetailsNodeMissing
    : nodeSilent(post)
    ? switch ((pays, NetGate.killSwitch)) {
        (true, false) => l.txDetailsNodeSilent,
        (true, true) => l.txDetailsNodeSilentOffline,
        (false, false) => l.txDetailsNodeSilentIncoming,
        (false, true) => l.txDetailsNodeSilentOfflineIncoming,
      }
    : post == null
    ? l.phoneProgNotPosted
    : refused ?? l.txDetailsNodeMissing;

/// The status of a payment still posting: [own], the page's word, unless the node was not asked yet.
String postingWord(AppLocalizations l, TxNodePost? post, String own) => nodeUnchecked(post) ? l.workChecking : own;

/// The line under [postingWord].
String postingText(AppLocalizations l, TxNodePost? post, String own, {required bool pays}) =>
    nodeUnchecked(post) ? notPostedText(l, post, pays: pays) : own;

/// Heading and line of a payment just finished and not seen on the network: still being posted,
/// or [notPosted] by the node's answer [post].
({String title, String text}) finishedWords(AppLocalizations l, {required bool notPosted, required bool pays, TxNodePost? post}) => notPosted
    ? (title: notPostedTitle(l, post, other: l.deskSlotNotPosted), text: notPostedText(l, post, pays: pays))
    : (title: postingWord(l, post, l.deskFinPosting), text: postingText(l, post, l.deskFinPostingText, pays: pays));

/// The value of a payment's Delivery row.
String deliveryWord(AppLocalizations l, TxDelivery d) => switch (d) {
  TxDelivery.sending => l.sendSending,
  TxDelivery.waiting => l.txDeliveryWaiting,
  TxDelivery.sent => l.txStatusSent,
  TxDelivery.uncertain => l.deskTxSendUnconfirmed,
  TxDelivery.failed => l.txStatusNotDelivered,
};

/// Whether nothing shows that the message arrived: the state reads as a warning.
bool deliveryFailed(TxDelivery? d) => d == TxDelivery.failed || d == TxDelivery.uncertain;

/// How a payment approved from a shop's checkout request stands. The shop's server posts it; posted
/// is this wallet's own finding in the node's pool ([CheckoutMark.posted]).
String checkoutWaitText(AppLocalizations l, CheckoutMark mark, TxDelivery? open) {
  final domain = mark.domain;
  if (mark.posted) return domain == null ? l.deskCoPostedUnknown : l.deskCoPosted(domain);
  if (open == TxDelivery.failed && domain != null) return l.deskInvPayerNotDeliveredTitle(domain);
  if (open != null && open != TxDelivery.sending) return deliveryWord(l, open);
  return domain == null ? l.deskCoApprovedUnknown : l.deskCoApproved(domain);
}

/// What a sent invoice says while the mailbox of [payer] is not known to have it.
String invoiceNotDelivered(AppLocalizations l, TxDelivery d, String payer) =>
    d == TxDelivery.waiting ? l.deskInvIssuerNotSentText(payer) : deliveryWord(l, d);
