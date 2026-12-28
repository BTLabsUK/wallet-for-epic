// SPDX-License-Identifier: Apache-2.0
import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../address_format.dart' show displayCase;
import '../address_format.dart' as address_format show shortAddress;
import '../advanced.dart' show AdvancedFeature, NetworkModeRestricted;
import '../amount.dart';
import '../checkout_request.dart' show isExpiryCancel;
import '../devices/device_ending.dart';
import 'info_hint.dart' show InfoHint;
import '../contacts.dart' show contactNameFor, contactsProvider;
import '../l10n.dart';
import '../log.dart' show logWarn;
import '../trust/contact_trust.dart' show mailboxStageWord;
import '../network_gate.dart' show NetGate;
import '../phrase_clipboard.dart' show copySecretToClipboard;
import '../pairing_providers.dart' show pairingNameProvider, pairingSlateProvider, pairingSupportedProvider;
import '../price.dart';
import '../rates/money_format.dart';
import '../rates/rates_models.dart' show Currency;
import '../providers.dart';
import '../settings.dart';
import '../stall_retry.dart';
import '../text_join.dart';
import '../wallet_service.dart';
import '../trust_ids.dart' show TrustId;
import 'home_screen.dart';
import 'launch_screen.dart';
import 'address_view.dart' show ShortAddressText;
import 'method_names.dart' show methodKindOfTransport;
import 'kit/kit_copy.dart' show KitCopyIconButton;
import 'kit/kit_ground.dart' show KitGround;
import 'kit/kit_hexagon.dart' show KitHexagon;
import 'kit/kit_rail.dart' show KitRail;
import 'kit/kit_tokens.dart' show Kit, KitType;
import 'motion_switches.dart';
import 'notices.dart';
import 'badge.dart';
import 'epic1/epic1_sealed.dart' show Epic1SealedBadge;
import 'finished_not_posted.dart' show isPostElsewhere;
import 'theme/brand.dart';
import 'theme/protocol.dart';
import 'theme/tokens.dart';
import 'tx_details_screen.dart';
import 'via.dart';
import 'tx_label.dart';
import 'tip.dart';
import 'payment_steps.dart' show paymentStepWord;

export '../models.dart' show txAmount;
export '../text_join.dart';

export 'badge.dart';
export 'notices.dart';

/// Replaces the whole navigation stack with the shell of the open wallet, on its Home tab.
void goHome(BuildContext context) {
  ProviderScope.containerOf(
    context,
    listen: false,
  ).read(shellTabProvider.notifier).go(ShellTab.home);
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
    (_) => false,
  );
}

/// The name of the route that holds the Send flow over the shell.
const sendFlowRouteName = 'send-flow';

final Set<Object> _sendHolders = {};

/// Send tells here whether it holds a payment that was sent or is being sent ([owner] is its
/// state): such a Send is not closed by another flow opening over the shell.
void sendHoldsPayment(Object owner, bool holds) => holds ? _sendHolders.add(owner) : _sendHolders.remove(owner);

/// Closes every screen over the shell, except a Send route that holds a payment (sent or being
/// sent): that one stays, and a request to open Send brings it forward instead of a new one.
/// Returns whether such a Send route is left open.
bool popToShell(NavigatorState navigator) {
  navigator.popUntil((route) => route.isFirst || (_sendHolders.isNotEmpty && route.settings.name == sendFlowRouteName));
  return _sendHolders.isNotEmpty;
}

/// Opens [flow] over the wallet shell and closes every screen over the shell first. With
/// [recipient] (a scanned code, Send again), the Send form takes it as the recipient; with
/// [pairingTo], the paired contact with no address, paid through its mailbox.
void showShellFlow(BuildContext context, ShellFlow flow, {String? recipient, String? pairingTo}) {
  final container = ProviderScope.containerOf(context, listen: false);
  if (recipient != null) {
    container.read(sendRecipientProvider.notifier).hand(recipient);
  } else if (pairingTo != null) {
    container.read(sendRecipientProvider.notifier).handPairing(pairingTo);
  }
  container.read(shellFlowProvider.notifier).open(flow);
  popToShell(Navigator.of(context));
}

/// The web preview build (tool/build_preview.sh) has no lock: a const of its define, false in
/// every real build, so what it guards is removed from them.
const bool previewNoLock = bool.fromEnvironment('WFE_WEB_FAKE');

/// Closes the wallet and returns to the unlock screen. [reason] is manual unless the auto-lock
/// locks it ([LockReason.timeout]), which lets the unlock screen start biometrics itself.
/// [handOff] as [SessionNotifier.lock].
void lockWallet(
  BuildContext context,
  WidgetRef ref, {
  LockReason reason = LockReason.manual,
  bool Function(WalletSession session)? handOff,
}) {
  ref.read(lockReasonProvider.notifier).set(reason);
  // Nothing of the open wallet stays over the unlock screen: a card's View would open its rows.
  ref.read(noticeProvider.notifier).clear();
  ref.read(sessionProvider.notifier).lock(handOff: handOff);
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const LaunchScreen()),
    (_) => false,
  );
}

/// Says how an action ended that may outlast the open wallet ([lockWallet] clears the notices):
/// at once while a wallet is open, else once this one is open again, so nothing of it shows over
/// the unlock screen. Take it before the action starts. In memory only: the payment itself is in
/// Activity.
///
/// A payment holds a due lock up, so the lock can follow its end at once and clear what was said:
/// a lock within [_noticeRead] has it said again, once, when this wallet is open again.
void Function(String text, {required NoticeLevel level}) noticeWhenOpen(ProviderContainer container) {
  final wallet = container.read(walletConfigProvider)?.dataDir;
  return (text, {required level}) {
    bool open() => container.read(sessionProvider) != null && container.read(walletConfigProvider)?.dataDir == wallet;
    void show() => container.read(noticeProvider.notifier).show(text, level: level);
    void showOnceOpen() {
      late final ProviderSubscription<WalletSession?> waiting;
      waiting = container.listen(sessionProvider, (_, _) {
        if (!open()) return;
        waiting.close();
        show();
      });
    }

    if (!open()) return showOnceOpen();
    show();
    final clock = container.read(clockProvider);
    final shown = clock();
    late final ProviderSubscription<WalletSession?> locked;
    locked = container.listen(sessionProvider, (_, session) {
      locked.close();
      if (session == null && clock().difference(shown) < _noticeRead) showOnceOpen();
    });
  };
}

/// How long a notice was on screen before the user can be taken to have read it.
const _noticeRead = Duration(seconds: 3);

/// Copies [text]; false when the clipboard refused it. No notice: the control that copied says
/// Copied in place (`KitCopyButton`, `KitCopyIconButton`, `KitCopy` in `kit/kit_copy.dart`).
/// Never use this for the recovery phrase.
Future<bool> copyText(String text) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    return true;
  } on PlatformException catch (e) {
    logWarn('ui', 'copy refused: ${e.code}');
    return false;
  }
}

/// [copyText] for secret text (a payment file, pairing words or a link): marked sensitive on
/// Android and cleared after [secretClipboardLifetime] ([copySecretToClipboard]).
Future<bool> copySecretText(String text) async {
  if (await copySecretToClipboard(text)) return true;
  return copyText(text);
}

/// The height of the line under the app bar that [SlotScaffold.idle] draws in.
const double progressSlotHeight = 2;

/// A 2 dp line under the app bar for a screen's own status, such as [SlotProgress]. It
/// is laid over the top edge and reserves nothing, so nothing moves when work starts or ends. Notices dock under it
/// ([NoticeDock]).
class ProgressSlot extends StatelessWidget {
  const ProgressSlot({super.key, this.idle});

  final Widget? idle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: progressSlotHeight,
      child: ClipRect(child: idle ?? const SizedBox.shrink()),
    );
  }
}

/// A thin progress bar under the app bar, for [SlotScaffold.idle]: work that runs while the
/// screen stays usable. Indeterminate when [value] is null.
class SlotProgress extends StatelessWidget {
  const SlotProgress({super.key, this.value, required this.label});

  final double? value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: LinearProgressIndicator(
        minHeight: 2,
        value: value,
        semanticsLabel: label,
      ),
    );
  }
}

/// A [Scaffold] with a [ProgressSlot] under the app bar and the places a notice shows on the
/// phone: the lanes of a passing card ([NoticeLanes]: the kit's headers and some pages hold a
/// `NoticeLane`; the [NoticeDock] at the top of the body stands in where none is on show) and
/// the [NoticeQuietDock] (the quiet line, a chip at the bottom of the body). A card takes its
/// own room and the content under it moves down while it passes; the quiet line takes none.
/// With [centered], [body] sits in the middle of the
/// space (and scrolls when it does not fit). [idle] is what the slot shows, such as a
/// [SlotProgress]. Every phone page stands on the [KitGround] (the glow and the hex); under
/// the home shell it keeps the shell's.
class SlotScaffold extends StatefulWidget {
  const SlotScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.centered = false,
    this.idle,
    this.breathing = false,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.rail,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final bool centered;
  final Widget? idle;

  /// The ground's light swells and fades slowly ([ProtocolBackdrop.breathing]).
  final bool breathing;

  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  /// The shell's side rail (`KitRail`) beside the body, at the edge [KitRail.onRight] says: the
  /// slot, the notice lanes and the docks stay over the body. The body no longer sees the inset
  /// of that edge.
  final Widget? rail;

  @override
  State<SlotScaffold> createState() => _SlotScaffoldState();
}

class _SlotScaffoldState extends State<SlotScaffold> {
  /// The body keeps its state when the rail comes or goes (a window resized, a phone unfolded).
  final _lanes = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final body = widget.body;
    final rail = widget.rail;
    // The slot is a line laid over the top edge, not a row: the frames have no 2 dp above the
    // content.
    final lanes = NoticeLanes(
      key: _lanes,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // The dock's card takes its room above the body; the quiet line sits at the body's
          // bottom edge and takes none.
          NoticeDockLayout(body: widget.centered ? CenteredScroll(child: body) : body),
          Positioned(top: 0, left: 0, right: 0, child: ProgressSlot(idle: widget.idle)),
          const NoticeQuietDock(),
        ],
      ),
    );
    final scaffold = Scaffold(
      appBar: widget.appBar,
      floatingActionButton: widget.floatingActionButton,
      bottomNavigationBar: widget.bottomNavigationBar,
      body: rail == null
          ? lanes
          : Builder(
              builder: (context) {
                final right = KitRail.onRight(context);
                // The body comes first, as it does before a bottom bar: it is built before the
                // rail. The row runs towards the rail's edge.
                return Row(
                  textDirection: right ? TextDirection.ltr : TextDirection.rtl,
                  children: [
                    Expanded(child: MediaQuery.removePadding(context: context, removeLeft: !right, removeRight: right, child: lanes)),
                    rail,
                  ],
                );
              },
            ),
    );
    return KitGround(breathing: widget.breathing, child: scaffold);
  }
}

/// [child] in the middle of the space it gets, scrolling when it does not fit. For a short
/// body such as [CenteredBody], in a scaffold or a tab.
class CenteredScroll extends StatelessWidget {
  const CenteredScroll({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// [atomic] as text with its unit after a no-break space, as a row shows it ([epicFor],
/// [AmountSurface.row]: four decimals, cut off, never rounded). The exact amount, for commit
/// surfaces, is [epicExact].
String epicText(AppLocalizations l, BigInt atomic) => epicFor(l, atomic);

/// [atomic] with every decimal and its unit ([AmountSurface.exact]): where money is committed
/// or inspected (the review, the payment's details, its QR code), the balance sheet.
String epicExact(AppLocalizations l, BigInt atomic) =>
    epicFor(l, atomic, surface: AmountSurface.exact);

/// What an amount shows while balances are hidden.
const String hiddenAmount = '•••••';

/// [base] in the data face every amount but the balance headline wears: JetBrains Mono with
/// tabular figures, so digits line up from row to row.
TextStyle amountStyle(BuildContext context, [TextStyle? base]) =>
    (base ?? const TextStyle()).copyWith(
      fontFamily: context.tokens.monoFamily,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

/// An amount's text ([epicFor], [epicText], [epicExact], [signedEpic]) in [amountStyle]: the
/// phone's one amount widget, the desktop's being `EMoney`.
class AmountText extends StatelessWidget {
  const AmountText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: amountStyle(context, style),
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow,
  );
}

/// The exact amount behind a headline figure, for its tooltip: a tap on the phone, a hover
/// with a mouse. None while amounts are hidden.
Widget exactAmountTip(
  BuildContext context,
  BigInt atomic, {
  required bool hidden,
  required Widget child,
}) {
  if (hidden) return child;
  // The desktop's screens may sit outside the phone's localizations (its tests do): English then.
  final l = Localizations.of<AppLocalizations>(context, AppLocalizations) ?? englishStrings;
  return Tip.value(l.balanceExactTip(epicExact(l, atomic)), child: child);
}

/// [epicText], or [epicExact] with [exact], or [hiddenAmount] when [hidden].
String shownEpic(
  AppLocalizations l,
  BigInt atomic, {
  required bool hidden,
  bool exact = false,
}) => hidden
    ? hiddenAmount
    : exact
    ? epicExact(l, atomic)
    : epicText(l, atomic);

/// An epicbox address short enough for a list or a title: the first and last 6 characters of
/// the key around an ellipsis, then `@relay`. With [ownServer] (the host of the wallet's own
/// epicbox server), `@relay` is dropped when it is that server, since it tells the user nothing.
/// URLs, and keys already short, come back as they are. Show the full address wherever the user
/// may need to check or copy it.
String shortAddress(String address, {String? ownServer, bool relay = true}) {
  // Scheme and host in lower case, as every address is shown; a key keeps its case.
  final text = displayCase(address.trim());
  final lower = text.toLowerCase();
  // A link: its host:port whole, without the scheme (address_format.dart's compact form);
  // a host is never cut inside, and the full link stays on the details.
  if (lower.startsWith('http://') || lower.startsWith('https://')) {
    return address_format.shortAddress(text, compact: true);
  }
  // An onion: the ends of its 56 characters, then `.onion`, which says what it is.
  if (lower.endsWith('.onion')) {
    final name = text.substring(0, text.length - '.onion'.length);
    return name.length <= 14
        ? text
        : '${name.substring(0, 6)}…${name.substring(name.length - 6)}.onion';
  }
  final at = text.indexOf('@');
  final key = at < 0 ? text : text.substring(0, at);
  // A row names no server unless Server details is on: the key alone ([relay] false).
  var server = at < 0 || !relay ? '' : text.substring(at);
  if (ownServer != null && server.isNotEmpty) {
    final host = server.substring(1).split(':').first.toLowerCase();
    if (host == ownServer.trim().toLowerCase()) server = '';
  }
  final shortKey = key.length <= 14
      ? key
      : '${key.substring(0, 6)}…${key.substring(key.length - 6)}';
  return '$shortKey$server';
}

/// `2,500,000`, with [l]'s thousands separator.
String groupDigits(AppLocalizations l, Object number) => localInt(l, number);

/// The display settings every amount depends on: hidden or not, the fiat price and the currency.
({bool hidden, double? price, Currency currency}) amountDisplay(WidgetRef ref) {
  final settings = ref.watch(appSettingsProvider).value ?? const AppSettings();
  return (
    hidden: settings.hideBalances,
    // Price is off in Node only and Kill switch: the figure is hidden, never a stale one.
    price: settings.showFiat && !ref.watch(networkModeProvider).restricted ? ref.watch(priceProvider).value : null,
    currency: ref.watch(displayCurrencyProvider),
  );
}

/// `≈ $1.23` for [atomic], or null when there is no price or amounts are hidden.
///
/// With [short], as beside a balance or in a row, a value of 1,000 or more shows no cents:
/// the value is rounded to the currency's decimals first, so 999.995 shows as `1,000`. It is an
/// estimate either way.
String? approxFiat(
  AppLocalizations l,
  BigInt atomic,
  ({bool hidden, double? price, Currency currency}) display, {
  bool short = false,
}) {
  final price = display.price;
  if (price == null || display.hidden) return null;
  return approxText(localDigits(l, fiatText(atomic, price, display.currency, short: short)));
}

/// The value of [atomic] in the shown currency: `$1,327.13`, `1,327.13 CHF` (the currency's sign
/// before the figure, its code after it when it has none), with [approx] a leading `≈`. The
/// currency's own decimals. Null when there is no price or amounts are hidden.
String? phoneFiat(
  AppLocalizations l,
  BigInt atomic,
  ({bool hidden, double? price, Currency currency}) display, {
  bool approx = false,
}) {
  final price = display.price;
  if (price == null || display.hidden) return null;
  final figure = localDigits(l, MoneyFormat.amount(display.currency, (atomic / atomicPerEpic * price).abs()));
  return approx ? approxText(figure) : figure;
}

// Dates.

DateTime localTime(int unixSeconds) =>
    DateTime.fromMillisecondsSinceEpoch(unixSeconds * 1000);

/// `21 Sep 2026, 14:05`.
String formatDateTime(AppLocalizations l, DateTime t) =>
    l.dateWithTime(localDay(l, t), localClock(l, t));

/// Whole days from [t]'s local date to [now]'s: 0 for today, 1 for yesterday.
int daysAgo(DateTime t, DateTime now) => DateTime(
  now.year,
  now.month,
  now.day,
).difference(DateTime(t.year, t.month, t.day)).inDays;

/// A short day with no clock, for a narrow cell: `Today`, `Yesterday`, `21 Sep`, and with the
/// year once it is another year's.
String shortDay(AppLocalizations l, DateTime t, DateTime now) =>
    switch (daysAgo(t, now)) {
      0 => l.dateToday,
      1 => l.dateYesterday,
      _ when t.year == now.year => localDayMonth(l, t),
      _ => localDay(l, t),
    };

/// A day heading: `Today`, `Yesterday`, else `21 Sep 2026`.
String dayLabel(AppLocalizations l, DateTime t, DateTime now) =>
    switch (daysAgo(t, now)) {
      0 => l.dateToday,
      1 => l.dateYesterday,
      _ => localDay(l, t),
    };

/// A short time for a list row: `14:05` for today (the day word adds nothing and the row is
/// narrow), `Yesterday, 14:05`, `21 Sep, 14:05`, and the year added for other years.
String shortDate(AppLocalizations l, DateTime t, DateTime now) {
  final time = localClock(l, t);
  return switch (daysAgo(t, now)) {
    0 => time,
    1 => l.dateWithTime(l.dateYesterday, time),
    _ when t.year == now.year => l.dateWithTime(localDayMonth(l, t), time),
    _ => localDay(l, t),
  };
}

// Transactions.

/// `+5.0000 EPIC`, `−1.0000 EPIC` (a true minus, [minusSign]), or [hiddenAmount]; by the
/// display rule, or with every decimal when [exact].
String signedEpic(
  AppLocalizations l,
  TxEntry tx, {
  required bool hidden,
  bool exact = false,
}) {
  if (hidden) return hiddenAmount;
  final (:amount, :outgoing) = txAmount(tx);
  final text = shownEpic(l, amount, hidden: false, exact: exact);
  return '${outgoing ? minusSign : '+'}$text';
}

bool _outgoingKind(TxEntry tx) =>
    tx.kind == TxKind.sent || tx.kind == TxKind.sentCancelled;

/// A payment's label as a title, or null when it has none.
String? _labelOf(TxEntry tx) {
  final label = tx.label?.trim();
  return label == null || label.isEmpty ? null : label;
}

/// The row title, the same style for every row: the user's label, else the contact's name,
/// else the other side's short address, else what kind of payment it is. The status is never
/// in the title, only in the second line.
String txTitle(
  AppLocalizations l,
  TxEntry tx, {
  String? contactName,
  String? ownServer,
  bool relay = true,
}) {
  if (_labelOf(tx) case final label?) return label;
  final counterparty = tx.counterparty;
  final special = _specialTitle(l, tx, hasCounterparty: counterparty != null);
  if (special != null) return special;
  return contactName ??
      (counterparty == null
          ? _directionNoun(l, tx)
          : shortAddress(counterparty, ownServer: ownServer, relay: relay));
}

/// What a labelled row's second line adds after the date, so the name or address the label
/// replaced is not lost: the contact's name, else the short address; null without a label or
/// when there is nothing to add.
String? txTitleAside(TxEntry tx, {String? contactName, String? ownServer, bool relay = true}) {
  if (_labelOf(tx) == null) return null;
  final counterparty = tx.counterparty;
  return contactName ??
      (counterparty == null
          ? null
          : shortAddress(counterparty, ownServer: ownServer, relay: relay));
}

/// The details title: the label, else the contact's name, else what kind of payment it is. The
/// address is in the "Sent to" / "Received from" row just below, in full.
String txHeading(AppLocalizations l, TxEntry tx, {String? contactName}) =>
    _labelOf(tx) ??
    _specialTitle(l, tx, hasCounterparty: false) ??
    contactName ??
    _directionNoun(l, tx);

/// A payment from the wallet to itself, by the sides it went between: this device or a linked
/// device by name.
String moveTitle(AppLocalizations l, TxMove m) => switch ((m.from, m.to)) {
  (null, null) => l.deskTxThisWallet,
  (null, final to?) => l.txMovedToDevice(to),
  (final from?, null) => l.txMovedFromDevice(from),
  (final from?, final to?) => from == to ? l.txMovedWithinDevice(from) : l.txMovedToDevice(to),
};

/// Titles that describe where a payment came from rather than who: mining and a chain scan
/// (which knows no sender, unless the user typed one).
String? _specialTitle(
  AppLocalizations l,
  TxEntry tx, {
  required bool hasCounterparty,
}) {
  if (tx.move case final m?) return moveTitle(l, m);
  if (tx.origin == TxOrigin.linkedDevice) return l.txSentFromDevice(tx.deviceName ?? '');
  if (tx.kind == TxKind.coinbase) return l.txMiningReward;
  if (tx.toSelf) return l.deskTxThisWallet;
  // A shop's checkout request: the checked domain, or that the requester is unknown.
  if (tx.checkout case final c?) {
    final domain = c.domain;
    return domain == null ? l.deskCoPaymentToUnknown : l.deskCoPaymentTo(domain);
  }
  if (tx.origin == TxOrigin.otherWallet) {
    if (!_outgoingKind(tx)) {
      final device = tx.deviceName;
      if (device == null) return l.txReceivedByOtherWallet;
      // The device's word until this install's chain check finds the coins.
      return isReportedReceive(tx) ? l.txReceivingOnDevice(device) : l.txReceivedOnDevice(device);
    }
    return tx.unverified ? l.txSentFromOtherWalletUnverified : l.txSentFromOtherWallet;
  }
  if (tx.source == TxSource.restored && !hasCounterparty) {
    return l.txRestoredFunds;
  }
  return null;
}

/// What a row with no one to name is: an epic1 exchange by its method (epic1 link, In person),
/// as the desktop's rows; else its direction.
String _directionNoun(AppLocalizations l, TxEntry tx) => tx.epic1Via != null
    ? MethodIcons.epic1Name(l, tx.epic1Via!)
    : _outgoingKind(tx)
    ? l.txOutgoingPayment
    : tx.isRequest
    ? l.txPaymentRequest
    : l.txIncomingPayment;

/// A record that came only from a history backup, pending there or a request paid there: this
/// wallet has nothing of its own to say how it ended, so it is neither pending nor done.
bool isFromBackupUnknown(TxEntry tx) =>
    tx.source == TxSource.imported &&
    (tx.status == TxStatus.awaitingRecipient ||
        tx.status == TxStatus.awaitingConfirmation ||
        (tx.isRequest && tx.status == TxStatus.confirmed && paidStanding(tx) == PaidStanding.unchecked));

/// Not final yet: waiting for the other side or for the chain.
bool isPending(TxEntry tx) =>
    !isFromBackupUnknown(tx) &&
    (tx.status == TxStatus.awaitingRecipient ||
        tx.status == TxStatus.awaitingConfirmation);

/// Blocks on top of the one holding [tx], counting that block, or null when either height is
/// unknown.
int? txConfirmations(TxEntry tx, BigInt? tip) {
  final height = tx.blockHeight;
  if (height == null || tip == null) return null;
  final n = tip - height + BigInt.one;
  return n.isNegative ? 0 : n.toInt();
}

/// Confirmations after which the list calls a transaction completed, when no balance says
/// otherwise. Screens pass [confirmationsTargetOf] as `target`: the balance's own count, as
/// LEPIC counts.
final int confirmationsTarget = minimumConfirmations.toInt();

/// The confirmations a payment needs before its row says Completed: the count the balance
/// was worked out with ([WalletSummary.minimumConfirmations]), so a row never says Completed
/// while the balance still has its coins as confirming. LEPIC counts with its own number
/// whatever the app asks for. Before the first balance, [minimumConfirmationsProvider].
int confirmationsTargetOf(WidgetRef ref) =>
    ref.watch(countedConfirmationsProvider).toInt();

/// Where a transaction stands, in the words its status chip uses.
enum TxPhase {
  waitingRecipient,
  waitingSender,

  /// A request this wallet sent that the payer has not paid ([TxEntry.awaitingPayer]).
  waitingPayer,
  confirming,

  /// A mining reward on the chain whose output cannot be spent yet ([TxEntry.rewardLockHeight]
  /// past [tip]): the desktop's Maturing.
  maturing,
  completed,
  cancelled,

  /// A pending record from a history backup that this wallet cannot follow up.
  fromBackup,
}

/// The line a chain reorganisation adds under a payment's status ([TxEntry.chainReplaced]), or
/// null when it touched none or the payment has ended.
String? txReorgNote(AppLocalizations l, TxEntry tx) {
  if (tx.status == TxStatus.cancelled || tx.status == TxStatus.confirmed) return null;
  return switch (tx.chainReplaced) {
    TxChainReplaced.inputsReplaced => l.errorInputsReorged,
    TxChainReplaced.reopened => l.txDetailsReorgReopened,
    TxChainReplaced.recent => l.txDetailsReorgRecent,
    null => null,
  };
}

TxPhase txPhase(TxEntry tx, BigInt? tip, {int? target}) {
  if (isFromBackupUnknown(tx)) return TxPhase.fromBackup;
  final n = txConfirmations(tx, tip);
  final needed = target ?? confirmationsTarget;
  return switch (tx.status) {
    TxStatus.cancelled => TxPhase.cancelled,
    TxStatus.awaitingRecipient => TxPhase.waitingRecipient,
    TxStatus.awaitingConfirmation when tx.awaitingPayer => TxPhase.waitingPayer,
    // Confirmed until a reorganisation replaced its block: open again, waiting for a block, not
    // for the sender.
    TxStatus.awaitingConfirmation when tx.chainReplaced == TxChainReplaced.reopened => TxPhase.confirming,
    // A paid request has arrived: it waits only for the chain.
    TxStatus.awaitingConfirmation when tx.isRequest => TxPhase.confirming,
    TxStatus.awaitingConfirmation
        when tx.blockHeight == null &&
            !tx.toSelf &&
            (tx.kind == TxKind.received ||
                tx.kind == TxKind.receivedCancelled) =>
      TxPhase.waitingSender,
    TxStatus.awaitingConfirmation => TxPhase.confirming,
    // A reward is on the chain from its first block; it waits for its lock, not for a count.
    TxStatus.confirmed when txMaturing(tx, tip) => TxPhase.maturing,
    TxStatus.confirmed when n != null && n < needed => TxPhase.confirming,
    TxStatus.confirmed => TxPhase.completed,
  };
}

/// Whether Activity calls the incoming [tx] Received ([txStatusLabel]): until then it is on its
/// way, and it can still be cancelled.
bool paymentReceived(TxEntry tx, BigInt? tip, {required int target}) =>
    !isReportedReceive(tx) && txPhase(tx, tip, target: target) == TxPhase.completed;

/// The title of the arrival sheet and of the first payment's page. A payment cancelled while they
/// are open is no longer on its way.
String arrivalTitle(AppLocalizations l, TxEntry tx, BigInt? tip, {required int target}) =>
    tx.status == TxStatus.cancelled || senderCancelled(tx)
        ? l.txDetailsPaymentCancelled
        : paymentReceived(tx, tip, target: target)
        ? l.firstPaymentReceived
        : l.paymentReceiving;

/// Whether [tx] is a mining reward whose output's lock height is past [tip] (null tip: not
/// known to be).
bool txMaturing(TxEntry tx, BigInt? tip) =>
    tx.kind == TxKind.coinbase &&
    tip != null &&
    tx.rewardLockHeight != null &&
    tx.rewardLockHeight! > tip;

/// Blocks a maturing reward still waits for, or null when it is not maturing.
int? rewardBlocksLeft(TxEntry tx, BigInt? tip) =>
    txMaturing(tx, tip) ? (tx.rewardLockHeight! - tip!).toInt() : null;

/// Blocks a reward's output locks for, from the block that made it: the maturity the detail
/// names; null until both heights are known.
int? rewardMaturityOf(TxEntry tx) =>
    tx.kind == TxKind.coinbase && tx.rewardLockHeight != null && tx.blockHeight != null
        ? (tx.rewardLockHeight! - tx.blockHeight!).toInt()
        : null;

/// [tx] as the wallet's history has it now; as it was given while the history does not have it.
TxEntry liveRow(WidgetRef ref, TxEntry tx) =>
    ref.watch(homeProvider.select((h) => h.value?.transactions))?.where((x) => x.slateId != null && x.slateId == tx.slateId).firstOrNull ?? tx;

/// `Waiting for recipient`, `Confirming 1/3`, `Completed`, …; `Waiting for Anna` for a
/// payment to or from the paired contact [pairedWith] through its mailbox ([txMailboxName]).
/// When [tx] was made, from its creation time.
DateTime txSentAt(TxEntry tx) => DateTime.fromMillisecondsSinceEpoch(tx.createdAtUnix * 1000);

String txStatusLabel(
  AppLocalizations l,
  TxEntry tx,
  BigInt? tip, {
  int? target,
  DateTime? now,
  String? pairedWith,
}) => switch (txPhase(tx, tip, target: target)) {
  // The linked device's word: pending until this install's chain check finds it, never the
  // sender's wait.
  _ when isReportedReceive(tx) => l.historySectionPending,
  // Its coins are on their way back: how the payment stood says nothing now.
  _ when tx.recovering => recoveringWord(l, tx.recovery),
  TxPhase.waitingRecipient || TxPhase.waitingSender || TxPhase.waitingPayer when tx.openDelivery != null => deliveryWord(l, tx.openDelivery!),
  // A checkout payment: the shop completes it, refuses it, or lets it expire.
  TxPhase.waitingRecipient when tx.checkout?.posted ?? false => l.deskCoStatusPosted,
  TxPhase.waitingRecipient when tx.checkout != null => l.deskCoStatusWaiting,
  TxPhase.cancelled when tx.checkout?.refused ?? false => l.deskCoStatusRefused,
  TxPhase.cancelled when tx.checkout != null && isExpiryCancel(tx.cancelReason) => l.deskCoStatusExpired,
  TxPhase.waitingRecipient when now != null && invoicePaymentStalled(tx, now) =>
    l.txStatusStalled,
  // The requester's word, not the network's: the payment moves on only when this wallet sees it.
  TxPhase.waitingRecipient when tx.issuerPosted => l.txStatusRequesterPosted,
  // Through a paired contact's mailbox, unanswered for a day or gone from the relay after
  // seven: the stage, not the name (trust policy).
  TxPhase.waitingRecipient when pairedWith != null && now != null && _outgoingKind(tx) && mailboxStageWord(l, txSentAt(tx), now) != null =>
    mailboxStageWord(l, txSentAt(tx), now)!,
  TxPhase.waitingRecipient when pairedWith != null => l.txStatusWaitingFor(pairedWith),
  // An invoice this wallet paid: it answered, and the requester posts it (the desktop's word).
  TxPhase.waitingRecipient when invoiceAnswered(tx) => l.deskInvPayDelivered,
  // Over a stock Epicbox server, a day without an answer: still waiting, and worth a look.
  TxPhase.waitingRecipient when sendUnanswered(tx) => l.mailboxNotAnswered,
  TxPhase.waitingRecipient => l.txStatusWaitingRecipient,
  // The sender's word: the wallet clears it by itself (sender_cancel.dart).
  TxPhase.waitingSender when senderCancelled(tx) => l.txStatusSenderCancelled,
  // The sender's word, not the chain's: never Received before a block.
  TxPhase.waitingSender when now != null && senderReportsPosted(tx, now: now) =>
    l.txStatusSenderPosted,
  // Through the sender's pairing: its wallet finalizes by itself, so it is the one awaited.
  TxPhase.waitingSender when pairedWith != null => l.txStatusWaitingFor(pairedWith),
  TxPhase.waitingSender => l.txStatusWaitingSender,
  TxPhase.waitingPayer => l.txStatusWaitingPayer,
  // Finished under Kill switch: a device that is online posts it.
  TxPhase.confirming when isPostElsewhere(tx) => l.txPostElsewhere,
  // Finished, and not seen on the network: the node refused it, was busy or gave no answer.
  TxPhase.confirming when tx.repostable => notPostedTitle(l, tx.nodePost),
  // Finished moments ago and its post may still be under way: no warning yet.
  TxPhase.confirming when tx.posting => postingWord(l, tx.nodePost, l.postFinishedPosting),
  TxPhase.confirming when (txConfirmations(tx, tip) ?? 0) == 0 => l.deskTxStatusWaitingBlock,
  TxPhase.confirming when NetGate.killSwitch => l.lastKnownConfirming(
    l.payConfirmingOf(txConfirmations(tx, tip) ?? 0, target ?? confirmationsTarget),
  ),
  TxPhase.confirming => l.payConfirmingOf(
    txConfirmations(tx, tip) ?? 0,
    target ?? confirmationsTarget,
  ),
  // A completed row says which way the money went, as the desktop does.
  TxPhase.maturing => l.outputsWordImmature,
  TxPhase.completed => _outgoingKind(tx) ? l.txStatusSent : l.txStatusReceived,
  // Another linked device's payment whose coins this device released: it may still send it.
  TxPhase.cancelled when tx.origin == TxOrigin.linkedDevice =>
    deviceEndingLabel(l, tx.deviceEnding ?? DeviceEnding.releasedHere, tx.deviceName ?? ''),
  TxPhase.cancelled when senderCancelled(tx) => l.txStatusSenderCancelled,
  TxPhase.cancelled when receiverDeclined(tx) => l.txStatusReceiverDeclined,
  // Its coins went in a payment from another device with this phrase (the desktop's statusOf).
  TxPhase.cancelled when tx.cancelReason == CancelReason.spentElsewhere => l.txNodeSpentInputs,
  TxPhase.cancelled => l.txStatusCancelled,
  TxPhase.fromBackup => l.txStatusFromBackup,
};

/// A linked device's payment that failed there: the one ending in the warning colour; one
/// cancelled, expired or released is grey, as any cancelled payment (the desktop's statusOf).
bool deviceFailed(TxEntry tx) => tx.origin == TxOrigin.linkedDevice && tx.deviceEnding == DeviceEnding.failed;

/// The mark before a status word: a check for a completed payment, the timelapse glyph while
/// confirming, an hourglass while waiting for the other side, an empty ring otherwise.
(IconData, Color) txStatusMark(BuildContext context, TxPhase phase) {
  final t = context.tokens;
  return switch (phase) {
    TxPhase.completed => (Icons.check_circle_outline, t.ok),
    TxPhase.confirming => (Icons.timelapse, t.info),
    // Waiting for the other side, or for a reward's lock, is work under way, so the
    // in-progress blue.
    TxPhase.maturing ||
    TxPhase.waitingRecipient ||
    TxPhase.waitingSender ||
    TxPhase.waitingPayer => (Icons.hourglass_empty, t.info),
    TxPhase.cancelled ||
    TxPhase.fromBackup => (Icons.radio_button_unchecked, t.dim),
  };
}

/// The short method name a finished row shows after its status, as the desktop's
/// Activity rows do: Epicbox, Link · HTTP, Link · Tor, Direct · File, or epic1 link and In person
/// for an epic1 exchange; a payment through a paired contact's [mailbox] went by Epicbox. Null for a reward, another wallet's or a
/// restored payment, and for a transport the app does not name.
String? txRowMethod(AppLocalizations l, TxEntry tx, {String? mailbox}) {
  if (tx.kind == TxKind.coinbase ||
      tx.origin == TxOrigin.otherWallet ||
      tx.source == TxSource.restored) {
    return null;
  }
  if (mailbox != null) return MethodIcons.shortName(l, MethodKind.epicbox);
  // A shop's checkout request is answered as an in-person code is, but it is the shop's.
  if (tx.checkout != null) return l.txCheckoutMethod;
  if (tx.epic1Via case final via?) return MethodIcons.epic1Name(l, via);
  final kind = methodKindOfTransport(tx.transport);
  return kind == null ? null : MethodIcons.shortName(l, kind);
}

/// The second line of a payment row: the status word with its mark (the word in
/// [WalletTokens.info] while under way, dim otherwise), the short method name on a finished
/// row, then the time, dim; two lines when one is not enough. Replaces the chip in lists.
class TxStatusLine extends ConsumerWidget {
  const TxStatusLine({
    super.key,
    required this.tx,
    required this.tip,
    required this.date,
    this.aside,
  });

  final TxEntry tx;
  final BigInt? tip;
  final String date;

  /// A name after the date, on a row whose label took the title ([txTitleAside]).
  final String? aside;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final theme = Theme.of(context);
    final target = confirmationsTargetOf(ref);
    final phase = txPhase(tx, tip, target: target);
    final now = ref.watch(clockProvider)();
    // The sender reports it posted: still waiting, but under way, so in the info colour.
    final reported = phase == TxPhase.waitingSender && senderReportsPosted(tx, now: now);
    final (markIcon, mark) = txStatusMark(context, phase);
    // Finished under Kill switch waits for another device: the hourglass, as for any wait.
    final icon = isPostElsewhere(tx) ? Icons.hourglass_empty : markIcon;
    final failed = deviceFailed(tx);
    final color = reported ? t.info : (failed ? t.warn : mark);
    // Under way (confirming, or waiting for the other side) is the in-progress blue on the
    // words too, as the detail's dot.
    final inProgress = reported ||
        switch (phase) {
          TxPhase.confirming ||
          TxPhase.maturing ||
          TxPhase.waitingRecipient ||
          TxPhase.waitingSender ||
          TxPhase.waitingPayer => true,
          TxPhase.completed || TxPhase.cancelled || TxPhase.fromBackup => false,
        };
    final base = theme.textTheme.bodySmall?.copyWith(
      color: t.dim,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final mailbox = txMailboxName(ref, tx);
    final method = isPending(tx) ? null : txRowMethod(context.l10n, tx, mailbox: mailbox);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          // On the first line's middle.
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 5),
        // One text, so the time, status and method share the line; the time comes first, so
        // a long status or method never cuts it off: it is how two like payments tell
        // apart. When they do not fit the line wraps after a dot ([metaSpans]), never cutting
        // the time.
        Flexible(
          flex: 3,
          child: Text.rich(
            TextSpan(
              children: metaSpans([
                TextSpan(text: date, style: base),
                TextSpan(
                  text: paymentStepWord(
                    context.l10n,
                    tx,
                    tip,
                    target: target,
                    now: now,
                    who: txPartyName(ref, tx),
                    pairedWith: mailbox,
                  ),
                  style: inProgress ? base?.copyWith(color: t.info) : (failed ? base?.copyWith(color: t.warn) : base),
                ),
                if (method != null) TextSpan(text: method, style: base),
                if (aside != null) TextSpan(text: aside, style: base),
              ], dot: base),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: base,
          ),
        ),
        if (tx.sealed) ...[
          const SizedBox(width: 6),
          const Epic1SealedBadge(compact: true),
        ],
        if (tx.manualFields.isNotEmpty) ...[
          const SizedBox(width: 6),
          ManualTag(editedAtUnix: tx.manualEditedAtUnix, compact: true),
        ],
      ],
    );
  }
}

/// A payment's progress for [StatusTimeline], or null where a timeline would add nothing to
/// the status text: cancelled payments, backup records, mining rewards, restored or imported
/// rows. The current step names what the wallet waits for ("Waiting for recipient").
///
/// A payment through a paired contact's [mailbox] names it (DESIGN 1.2): "Sent through Anna's
/// mailbox" with its relay, then "Answer from Anna", "Checking Anna's mailbox" while it is awaited.
///
/// The Send trackers show the same steps ([sendSteps]); [waiting] is their sub-line under the
/// current "Recipient signed" step ("Waiting for Anna's wallet"), [held] under the done first
/// step while the coins wait locked.
List<TimelineStep>? txTimeline(
  AppLocalizations l,
  TxEntry tx,
  BigInt? tip, {
  int? target,
  DateTime? now,
  ({String name, String relay})? mailbox,
  String? waiting,
  String? held,
}) {
  // Another wallet made it: this wallet saw only the coins move, so there are no steps.
  if (tx.source != TxSource.wallet || tx.kind == TxKind.coinbase || tx.origin == TxOrigin.otherWallet || tx.recovering) return null;
  final phase = txPhase(tx, tip, target: target);
  final confirming = switch (txConfirmations(tx, tip) ?? 0) {
    0 => l.txStepConfirming,
    final n => l.payConfirmingOf(n, target ?? confirmationsTarget),
  };
  // Each step: label once done, label while current, label before it is reached. The same
  // five names in every state, as the desktop lists them: the status card above
  // says what the wallet waits for; the current Confirming step carries its count.
  final List<(String, String, String)> steps;
  final int? at;
  // Not in the network yet: the step under way says so ("Not on the network", "Posting…").
  final posted = tx.repostable || tx.posting ? txStatusLabel(l, tx, tip, target: target, now: now) : l.txStepPosted;
  if (_outgoingKind(tx)) {
    steps = _sendLabels(l, confirming, posted);
    at = switch (phase) {
      TxPhase.waitingRecipient => 1,
      TxPhase.confirming when tx.repostable || tx.posting => 2,
      TxPhase.confirming => 3,
      TxPhase.completed => steps.length,
      _ => null,
    };
  } else if (tx.isRequest) {
    // Nothing arrives before the payer pays.
    steps = [
      (l.txStepRequested, l.txStepRequested, l.txStepRequested),
      (tx.notOnNetwork ? l.deskIpStepReceived : l.txStepPaid, l.txStepPaid, l.txStepPaid),
      (l.txStepConfirmed, tx.notOnNetwork ? txStatusLabel(l, tx, tip, target: target, now: now) : confirming, l.txStepConfirming),
      (l.txStatusCompleted, l.txStatusCompleted, l.txStatusCompleted),
    ];
    at = switch (phase) {
      TxPhase.waitingPayer => 1,
      TxPhase.confirming => 2,
      TxPhase.completed => steps.length,
      _ => null,
    };
  } else {
    steps = [
      (l.txStepArrived, l.txStepArrived, l.txStepArrived),
      (l.txStepSenderFinished, l.txStepSenderFinished, l.txStepSenderFinished),
      // The sender's wallet posts it; this wallet knows it only from the chain.
      (l.txStepPosted, l.txStepPosted, l.txStepPosted),
      (l.txStepConfirmed, confirming, l.txStepConfirming),
      (l.txStatusCompleted, l.txStatusCompleted, l.txStatusCompleted),
    ];
    at = switch (phase) {
      // Its sender cancelled it: no step comes next.
      TxPhase.waitingSender when senderCancelled(tx) => null,
      TxPhase.waitingSender => 1,
      TxPhase.confirming => 3,
      TxPhase.completed => steps.length,
      _ => null,
    };
  }
  if (at == null) return null;
  if (mailbox != null && _outgoingKind(tx)) {
    final (:name, :relay) = mailbox;
    final answer = l.txStepAnswerFrom(name);
    return [
      TimelineStep(
        l.txStepSentMailbox(name),
        TimelineState.done,
        detail: relay.isEmpty ? null : l.contactDeliveredVia(relay),
      ),
      if (at == 1)
        TimelineStep(answer, TimelineState.current, detail: l.txStepCollecting(name))
      else
        TimelineStep(answer, TimelineState.done),
      ..._stepsAt(steps, at).skip(2),
    ];
  }
  if (_outgoingKind(tx)) return sendSteps(l, at, confirming: confirming, posted: posted, waiting: waiting, held: held);
  return _stepsAt(steps, at);
}

/// An outgoing payment's five steps, the same for every method and screen: Payment
/// started, Recipient signed, Posted to the network, Confirming, Completed. [at] is the current
/// step (5 when all are done); [confirming] the Confirming step's words while current ("2 of 6
/// confirmations"), [posted] the Posted step's while current. [waiting] is the sub-line of a current "Recipient signed", [held] that of
/// the first step until the payment is posted.
List<TimelineStep> sendSteps(
  AppLocalizations l,
  int at, {
  String? confirming,
  String? posted,
  String? waiting,
  String? held,
}) => [
  for (final (i, step) in _stepsAt(_sendLabels(l, confirming ?? l.txStepConfirming, posted ?? l.txStepPosted), at).indexed)
    switch (i) {
      0 when held != null && at < 3 => TimelineStep(step.label, step.state, detail: held),
      1 when waiting != null && at == 1 => TimelineStep(step.label, step.state, detail: waiting),
      _ => step,
    },
];

/// The outgoing steps' labels once done, while current, before reached.
List<(String, String, String)> _sendLabels(AppLocalizations l, String confirming, String posted) => [
  (l.txStepStarted, l.txStepStarted, l.txStepStarted),
  (l.txStepAccepted, l.txStepAccepted, l.txStepAccepted),
  (l.txStepPosted, posted, l.txStepPosted),
  (l.txStepConfirmed, confirming, l.txStepConfirming),
  (l.txStatusCompleted, l.txStatusCompleted, l.txStatusCompleted),
];

List<TimelineStep> _stepsAt(List<(String, String, String)> steps, int at) => [
  for (final (i, (done, now, todo)) in steps.indexed)
    i < at
        ? TimelineStep(done, TimelineState.done)
        : i == at
        ? TimelineStep(now, TimelineState.current)
        : TimelineStep(todo, TimelineState.todo),
];

/// Pending transactions first, then the rest, each newest first.
List<TxEntry> pendingFirst(Iterable<TxEntry> txs) {
  int newest(TxEntry a, TxEntry b) => b.timeUnix.compareTo(a.timeUnix);
  return [
    ...txs.where(isPending).toList()..sort(newest),
    ...txs.where((t) => !isPending(t)).toList()..sort(newest),
  ];
}

/// The height payments count their confirmations at: the one the balance was worked out at
/// ([WalletSummary.lastConfirmedHeight]), which arrives with the list in one refresh, so rows
/// and balance always agree. The node's own tip, which a status check may have read a block
/// or more later, only until the wallet has a balance.
BigInt? tipHeight(WidgetRef ref) {
  final counted = ref.watch(
    homeProvider.select((h) => h.value?.summary.lastConfirmedHeight),
  );
  if (counted != null && counted > BigInt.zero) return counted;
  return ref.watch(nodeTipProvider).value?.height;
}

/// The host of the open wallet's epicbox server, for [shortAddress].
String? ownEpicboxServer(WidgetRef ref) =>
    ref.watch(walletConfigProvider.select((c) => c?.epicboxDomain));

/// The name saved for [address] in the address book, when there is one.
String? contactName(WidgetRef ref, String? address) {
  final contacts = ref.watch(contactsProvider).value;
  return contacts == null ? null : contactNameFor(contacts, address);
}

/// The name of [tx]'s other side: the saved contact of its address, else the pairing it was
/// exchanged with ([TxEntry.pairingId]: a payment through a contact's mailbox has no address,
/// and a request's counterparty is the contact's mailbox, which no address-book entry holds),
/// else, for a payment of a paired contact's request, that pairing's name.
String? txPartyName(WidgetRef ref, TxEntry tx) {
  final saved = contactName(ref, tx.counterparty);
  if (saved != null) return saved;
  final linked = txPairingName(ref, tx);
  final slate = tx.slateId;
  if (linked != null || slate == null || !txAmount(tx).outgoing) return linked;
  if (tx.flow != TxFlow.invoice) return txMailboxName(ref, tx);
  final pairingId = ref.watch(paidInvoiceProvider(slate)).value?.pairingId;
  if (pairingId == null) return null;
  final name = ref.watch(pairingNameProvider(pairingId));
  return name.isEmpty ? null : name;
}

/// [tx]'s other side as a payment's page names it ("from Sam"): [name] (its [txPartyName]), else
/// its address cut short as in the list, or null when neither is known.
String? txPartyShown(WidgetRef ref, TxEntry tx, {required String? name}) {
  final address = tx.counterparty;
  return name ?? (address == null ? null : shortAddress(address, ownServer: ownEpicboxServer(ref)));
}

/// [line], which holds a [txPartyShown], with a short address's server on a line of its own:
/// together they are wider than a phone, and would break inside the key.
String serverOnOwnLine(String line) =>
    line.replaceFirstMapped(RegExp(r'(…[^\s@]{6})@'), (m) => '${m[1]}\n@');

/// The name of the pairing [tx] was exchanged with ([TxEntry.pairingId]), or null; nothing
/// while Pairing is off.
String? txPairingName(WidgetRef ref, TxEntry tx) {
  final id = tx.pairingId;
  if (id == null || !ref.watch(pairingSupportedProvider)) return null;
  final name = ref.watch(pairingNameProvider(id));
  return name.isEmpty ? null : name;
}

/// The paired contact a payment went to or came from through its mailbox (RFC 9.1, a payment
/// with no address), by name, or null. LEPIC's link ([TxEntry.pairingId]) names it at every
/// state, both ways; without one (a core that does not tell), lists ask only for a send still
/// waiting for its answer, as each ask reads the wallet's payments, and [any] asks for any
/// such send (one detail page).
String? txMailboxName(WidgetRef ref, TxEntry tx, {bool any = false}) {
  if (tx.sealedFile) return null;
  if (tx.pairingId != null) return txPairingName(ref, tx);
  final slate = tx.slateId;
  if (slate == null || tx.counterparty != null || tx.kind != TxKind.sent) return null;
  if (!any && tx.status != TxStatus.awaitingRecipient) return null;
  if (!ref.watch(pairingSupportedProvider)) return null;
  final pairingId = ref.watch(pairingSlateProvider(slate)).value?.pairingId;
  if (pairingId == null) return null;
  final name = ref.watch(pairingNameProvider(pairingId));
  return name.isEmpty ? null : name;
}

/// The badge with a transaction's status: warn while it waits for the other side, info while
/// it confirms or its sender reports it posted (the icon beside it shows the progress, so no
/// spinner), neutral once it is over (completed, from a backup, cancelled).
class TxStatusChip extends ConsumerWidget {
  const TxStatusChip({super.key, required this.tx, required this.tip});

  final TxEntry tx;
  final BigInt? tip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = confirmationsTargetOf(ref);
    final now = ref.watch(clockProvider)();
    final tone = switch (txPhase(tx, tip, target: target)) {
      // Its sender cancelled it: over, as a cancelled payment, though not cleared yet.
      TxPhase.waitingSender when senderCancelled(tx) => BadgeTone.neutral,
      TxPhase.waitingSender when senderReportsPosted(tx, now: now) => BadgeTone.info,
      // Waiting for the other side is work under way, not a warning.
      TxPhase.waitingRecipient ||
      TxPhase.waitingSender ||
      TxPhase.waitingPayer => BadgeTone.info,
      TxPhase.confirming || TxPhase.maturing => BadgeTone.info,
      // Failed on the linked device that made it: a warning.
      TxPhase.cancelled when deviceFailed(tx) => BadgeTone.warn,
      // Cancelled is over, not wrong: the same neutral badge as a completed payment.
      TxPhase.completed || TxPhase.fromBackup || TxPhase.cancelled => BadgeTone.neutral,
    };
    final badge = EBadge(
      txStatusLabel(
        context.l10n,
        tx,
        tip,
        target: target,
        now: now,
        pairedWith: txMailboxName(ref, tx),
      ),
      tone: tone,
    );
    // A status another device told, not yet the chain's: the mark says so.
    final reported = isReportedReceive(tx);
    if (!reported && (tx.origin != TxOrigin.linkedDevice || tx.blockHeight != null)) return badge;
    final name = tx.deviceName ?? '';
    final l = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        badge,
        InfoHint(l.devicesStatusInfo(name), size: InfoHint.inRow, title: reported ? l.txReceivingOnDevice(name) : l.txSentFromDevice(name)),
      ],
    );
  }
}

/// The direction of [tx] in a rounded square whose edge shows its progress: green in, red
/// out, grey when cancelled ([WalletTokens.txSent] and kin). See [TxProgressSquare] for the edge.
class TxIcon extends ConsumerWidget {
  const TxIcon({super.key, required this.tx, required this.tip});

  final TxEntry tx;

  /// The node's tip, for the confirmations a confirming payment has.
  final BigInt? tip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = context.l10n;
    final (IconData icon, Color fg, String label) = switch (tx.kind) {
      _ when tx.status == TxStatus.cancelled => (
        Icons.block,
        t.txCancelled,
        l.txIconCancelled,
      ),
      // A reward is money in, so green like a receipt; the bolt tells it apart.
      TxKind.coinbase => (Icons.bolt, t.txReceived, l.txMiningReward),
      TxKind.received ||
      TxKind.receivedCancelled => (
        Icons.south_west,
        t.txReceived,
        l.txIconIncoming,
      ),
      TxKind.sent ||
      TxKind.sentCancelled => (Icons.north_east, t.txSent, l.txIconOutgoing),
    };
    final target = confirmationsTargetOf(ref);
    final phase = txPhase(tx, tip, target: target);
    return TxProgressSquare(
      payment: tx.key,
      phase: phase,
      fraction: phase == TxPhase.confirming
          ? txConfirmedShare(txConfirmations(tx, tip) ?? 0, target)
          : 0,
      child: Icon(icon, size: 20, color: fg, semanticLabel: label),
    );
  }
}

/// [confirmations] of [target] as a share of the tile's edge, 0 to 1.
double txConfirmedShare(int confirmations, int target) =>
    target <= 0 ? 1 : (confirmations / target).clamp(0.0, 1.0);

/// What a payment tile's edge does in a [TxPhase].
enum TxEdgeKind {
  /// Final or not followed: the 1 dp hairline only.
  hairline,

  /// Confirming: the current mark's line fills clockwise to the confirmations' share.
  fill,

  /// Waiting for the other side: a short run of the line travels round the square.
  run,
}

TxEdgeKind txEdgeKind(TxPhase phase) => switch (phase) {
  TxPhase.confirming => TxEdgeKind.fill,
  // Waiting shows in the status line (the hourglass), not on the tile: a moving fragment on
  // a static square read as a glitch. The run stays for a determinate use.
  TxPhase.waitingRecipient ||
  TxPhase.waitingSender ||
  TxPhase.waitingPayer ||
  TxPhase.maturing ||
  TxPhase.completed ||
  TxPhase.cancelled ||
  TxPhase.fromBackup => TxEdgeKind.hairline,
};

/// The tile's side.
const double txTileSize = 40;

/// The halo round a live tile, outside its square.
const double txTileHalo = 3;

/// The share of the edge the waiting run covers.
const double txEdgeRunShare = 0.16;

/// One lap of the waiting run; twice as long for a send waiting on its recipient, which may
/// take hours.
Duration txEdgeLap(TxPhase phase) => phase == TxPhase.waitingRecipient
    ? const Duration(milliseconds: 4800)
    : const Duration(milliseconds: 2400);

/// Laps the waiting run travels before it rests at the top centre, where each lap starts: a
/// payment can wait for hours, and a run that never stops redraws the list all that time. A
/// new phase or payment in the tile laps again.
const int txEdgeRunLaps = 5;

/// How long the fill takes to reach a new confirmation count.
const Duration txEdgeFillDuration = Duration(milliseconds: 900);

/// How long a landed payment's tile stays closed in [doneMarkEdge] before it is a hairline.
const Duration txEdgeLandDuration = Duration(milliseconds: 1300);

/// The landing halo's opacity, of [doneMarkEdge].
const double txEdgeLandHaloAlpha = 0.22;

/// The 40 dp rounded square of a payment tile, as a loader. Pending, its edge is the
/// timeline's current mark ([currentMarkEdge] line, [currentMarkHalo] halo): filling to
/// [fraction] while confirming, a run travelling round it while waiting. When it goes from
/// confirming to completed while shown, the edge closes in [doneMarkEdge] for
/// [txEdgeLandDuration], then it is the hairline. Final, cancelled and backup rows keep the
/// hairline. With reduced motion nothing moves: waiting shows the full mark, the fill cuts
/// and a landing cuts to the hairline. The square never changes size; it adds no semantics.
class TxProgressSquare extends StatefulWidget {
  const TxProgressSquare({
    super.key,
    required this.payment,
    required this.phase,
    required this.fraction,
    required this.child,
  });

  /// The payment shown ([TxEntry.key]). A tile built anew for the same payment, as a list
  /// does when it reorders, still sees the payment land.
  final String payment;

  final TxPhase phase;

  /// The confirmed share of the edge while [phase] is [TxPhase.confirming], 0 to 1.
  final double fraction;

  /// The glyph in the middle.
  final Widget child;

  @override
  State<TxProgressSquare> createState() => _TxProgressSquareState();
}

/// The phase each payment's tiles showed in the last frame, kept while a tile shows the
/// payment. A list that moves a payment drops its old tile and builds a new one in the same
/// frame, and two tiles may show one payment, so what a frame shows is written after it, in
/// a microtask, and a payment no tile holds is forgotten then.
abstract final class _TxEdgeMemory {
  static final Map<String, TxPhase> _phases = {};
  static final Map<String, TxPhase> _shown = {};
  static final Map<String, int> _holders = {};
  static bool _queued = false;

  static TxPhase? phaseOf(String payment) => _phases[payment];

  static void hold(String payment) =>
      _holders[payment] = (_holders[payment] ?? 0) + 1;

  static void show(String payment, TxPhase phase) {
    _shown[payment] = phase;
    _commitLater();
  }

  static void release(String payment) {
    final left = (_holders[payment] ?? 1) - 1;
    if (left > 0) {
      _holders[payment] = left;
    } else {
      _holders.remove(payment);
      _commitLater();
    }
  }

  static void _commitLater() {
    if (_queued) return;
    _queued = true;
    scheduleMicrotask(() {
      _queued = false;
      _phases.addAll(_shown);
      _shown.clear();
      _phases.removeWhere((payment, _) => !_holders.containsKey(payment));
    });
  }
}

class _TxProgressSquareState extends State<TxProgressSquare>
    with TickerProviderStateMixin {
  late final AnimationController _fill = AnimationController(
    vsync: this,
    duration: txEdgeFillDuration,
    value: 1,
  );
  late final AnimationController _run = AnimationController(vsync: this)
    // The laps end where they start: a frame that lands past the last one could leave the run
    // part way round.
    ..addStatusListener((status) {
      if (!_run.isAnimating && status == AnimationStatus.completed) _run.value = 0;
    });

  /// The payment and phase the run lapped for (or is lapping for).
  (String, TxPhase)? _lapped;
  late final AnimationController _land = AnimationController(
    vsync: this,
    duration: txEdgeLandDuration,
  )..addStatusListener(_landed);
  late final Listenable _motion = Listenable.merge([_fill, _run, _land]);

  /// The fill tweens from [_from] to [_to] as [_fill] runs.
  late double _from = widget.fraction;
  late double _to = widget.fraction;
  bool _landing = false;
  bool _still = false;
  bool _seen = false;

  double get _filled =>
      _from + (_to - _from) * Curves.easeOutCubic.transform(_fill.value);

  @override
  void initState() {
    super.initState();
    _TxEdgeMemory.hold(widget.payment);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _settle(_to);
      _endLanding();
    }
    if (!_seen) {
      _seen = true;
      _follow(_TxEdgeMemory.phaseOf(widget.payment));
    }
    _syncRun();
  }

  @override
  void didUpdateWidget(TxProgressSquare old) {
    super.didUpdateWidget(old);
    if (old.payment != widget.payment) {
      // Another payment in this place: start from what it shows, without a tween.
      _TxEdgeMemory.release(old.payment);
      _TxEdgeMemory.hold(widget.payment);
      _endLanding();
      _settle(widget.fraction);
      _follow(_TxEdgeMemory.phaseOf(widget.payment));
    } else {
      _follow(old.phase);
    }
    _syncRun();
  }

  /// Moves the edge from [before], the phase last shown for this payment, to the widget's.
  void _follow(TxPhase? before) {
    final phase = widget.phase;
    _TxEdgeMemory.show(widget.payment, phase);
    if (before == TxPhase.confirming && phase == TxPhase.completed) {
      if (_still) return;
      // Close the edge, then hold it in the done colour.
      _from = _filled;
      _to = 1;
      _fill.forward(from: 0);
      _landing = true;
      _land.forward(from: 0);
      return;
    }
    if (_landing && phase == TxPhase.completed) return;
    _endLanding();
    if (phase != TxPhase.confirming || before != TxPhase.confirming) {
      // A new phase starts where it is, without a tween.
      _settle(widget.fraction);
    } else if (widget.fraction != _to) {
      if (_still) {
        _settle(widget.fraction);
      } else {
        _from = _filled;
        _to = widget.fraction;
        _fill.forward(from: 0);
      }
    }
  }

  /// Shows [fraction] at once.
  void _settle(double fraction) {
    _from = _to = fraction;
    if (_fill.value != 1) _fill.value = 1;
  }

  void _landed(AnimationStatus status) {
    if (status == AnimationStatus.completed) setState(_endLanding);
  }

  void _endLanding() {
    _landing = false;
    if (_land.isAnimating) _land.stop();
  }

  bool get _runMoves => !_still && txEdgeRunMoves;

  void _syncRun() {
    final run = txEdgeKind(widget.phase) == TxEdgeKind.run && _runMoves;
    if (!run) {
      if (_run.isAnimating) _run.stop();
      _lapped = null;
      return;
    }
    final lapping = (widget.payment, widget.phase);
    if (_lapped == lapping) return;
    _lapped = lapping;
    _run
      ..duration = txEdgeLap(widget.phase)
      ..value = 0
      ..repeat(count: txEdgeRunLaps);
  }

  @override
  void dispose() {
    _TxEdgeMemory.release(widget.payment);
    _fill.dispose();
    _run.dispose();
    _land.dispose();
    super.dispose();
  }

  TxEdgePainter _painter(WalletTokens t) {
    final radius = t.radiusSmall;
    if (_landing) {
      // Held, then fading out over the last quarter.
      final fade = 1 - ((_land.value - 0.75) / 0.25).clamp(0.0, 1.0);
      final done = doneMarkEdge(t);
      return TxEdgePainter(
        radius: radius,
        hairline: t.lineStrong,
        edge: done.withValues(alpha: done.a * fade),
        halo: done.withValues(alpha: txEdgeLandHaloAlpha * fade),
        extent: _filled,
      );
    }
    return switch (txEdgeKind(widget.phase)) {
      TxEdgeKind.hairline => TxEdgePainter(
        radius: radius,
        hairline: t.lineStrong,
      ),
      TxEdgeKind.fill => TxEdgePainter(
        radius: radius,
        hairline: t.lineStrong,
        edge: currentMarkEdge(t),
        halo: currentMarkHalo(t),
        extent: _filled,
      ),
      TxEdgeKind.run => TxEdgePainter(
        radius: radius,
        hairline: t.lineStrong,
        edge: currentMarkEdge(t),
        halo: currentMarkHalo(t),
        start: _runMoves ? _run.value : 0,
        extent: _runMoves ? txEdgeRunShare : 1,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Its own layer: a moving edge repaints the tile, not the list.
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: txTileSize,
        child: AnimatedBuilder(
          animation: _motion,
          builder: (context, child) =>
              CustomPaint(painter: _painter(t), child: child),
          child: Center(child: widget.child),
        ),
      ),
    );
  }
}

/// A payment tile's square: the [halo] outside it, the 1 dp [hairline] on it, and over that
/// the current mark's [currentMarkStroke] line in [edge], from [start] for [extent] of the
/// edge (shares of the perimeter, clockwise from the top centre).
class TxEdgePainter extends CustomPainter {
  const TxEdgePainter({
    required this.radius,
    required this.hairline,
    this.edge,
    this.halo,
    this.start = 0,
    this.extent = 0,
  });

  final double radius;
  final Color hairline;
  final Color? edge;
  final Color? halo;
  final double start;
  final double extent;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    if (halo case final halo?) {
      canvas.drawDRRect(
        RRect.fromRectAndRadius(
          box.inflate(txTileHalo),
          Radius.circular(radius + txTileHalo),
        ),
        RRect.fromRectAndRadius(box, Radius.circular(radius)),
        Paint()..color = halo,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(box.deflate(0.5), Radius.circular(radius - 0.5)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = hairline,
    );
    if (edge case final edge? when extent > 0) {
      const w = currentMarkStroke;
      canvas.drawPath(
        txEdgePath(box.deflate(w / 2), radius - w / 2, start, extent),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeCap = extent >= 1 ? StrokeCap.butt : StrokeCap.round
          ..color = edge,
      );
    }
  }

  @override
  bool shouldRepaint(TxEdgePainter old) =>
      old.radius != radius ||
      old.hairline != hairline ||
      old.edge != edge ||
      old.halo != halo ||
      old.start != start ||
      old.extent != extent;
}

/// The part of [rect]'s edge, corners rounded by [radius], from [start] for [extent], both
/// shares of the perimeter measured clockwise from the top centre. A part that passes the top
/// centre wraps round; an [extent] of 1 or more is the whole closed edge.
Path txEdgePath(Rect rect, double radius, double start, double extent) {
  final r = Radius.circular(radius);
  final loop = Path()
    ..moveTo(rect.center.dx, rect.top)
    ..lineTo(rect.right - radius, rect.top)
    ..arcToPoint(Offset(rect.right, rect.top + radius), radius: r)
    ..lineTo(rect.right, rect.bottom - radius)
    ..arcToPoint(Offset(rect.right - radius, rect.bottom), radius: r)
    ..lineTo(rect.left + radius, rect.bottom)
    ..arcToPoint(Offset(rect.left, rect.bottom - radius), radius: r)
    ..lineTo(rect.left, rect.top + radius)
    ..arcToPoint(Offset(rect.left + radius, rect.top), radius: r)
    ..close();
  if (extent >= 1) return loop;
  final metric = loop.computeMetrics().first;
  final length = metric.length;
  final from = (start % 1) * length;
  final to = from + extent.clamp(0.0, 1.0) * length;
  final part = metric.extractPath(from, math.min(to, length));
  if (to > length) {
    part.addPath(metric.extractPath(0, to - length), Offset.zero);
  }
  return part;
}

/// How [tx] travelled, for rows with no name and no address; null when that is not known.
Via? _spokenVia(TxEntry tx) {
  if (tx.counterparty != null || tx.checkout != null) return null;
  return switch (tx.epic1Via) {
    Epic1Via.inPerson => Via.inPerson,
    Epic1Via.link => Via.link,
    null => viaOfTransport(tx.transport),
  };
}

/// What a screen reader says for a payment row, as one sentence:
/// "Received 10 EPIC from Alice, completed, Today, 10:01".
/// [who] is the contact name or short address, [date] the row's date text. A [label] the user
/// gave the payment is said first.
String txSpokenLabel(
  AppLocalizations l,
  TxEntry tx, {
  required String? who,
  required String date,
  required String status,
  required bool hidden,
  String? label,
  bool sealed = false,
}) {
  final amount = hidden
      ? l.txSpokenHiddenAmount
      : epicText(l, txAmount(tx).amount);
  final out = _outgoingKind(tx);
  final String what;
  if (tx.move case final m?) {
    // The title it shows, then what it cost: the fee.
    what = '${moveTitle(l, m)}, $amount';
  } else if (tx.kind == TxKind.coinbase) {
    what = l.txSpokenMiningReward(amount);
  } else if (tx.origin == TxOrigin.otherWallet) {
    what = out
        ? l.txSpokenSentFromOtherWallet(amount)
        // The device's word until the chain's: the title it shows, then the amount.
        : tx.deviceName != null && isReportedReceive(tx)
        ? '${l.txReceivingOnDevice(tx.deviceName!)}, $amount'
        : tx.deviceName != null
        ? l.txSpokenReceivedOnDevice(tx.deviceName!, amount)
        : l.txSpokenReceivedByOtherWallet(amount);
  } else if (tx.source == TxSource.restored) {
    what = l.txSpokenRestoredFunds(amount);
  } else {
    final cancelled = tx.status == TxStatus.cancelled;
    final pending = !cancelled && (isPending(tx) || isFromBackupUnknown(tx));
    // No name and no address: the path it took, when known ("via file").
    final via = who == null ? _spokenVia(tx) : null;
    final v = via == null ? '' : viaPhrase(l, via);
    what = switch ((out, who)) {
      (true, null) when cancelled && via != null => l.txSpokenCancelledSendVia(amount, v),
      (false, null) when cancelled && via != null => l.txSpokenCancelledReceiveVia(amount, v),
      (true, null) when pending && via != null => l.txSpokenSendingVia(amount, v),
      (false, null) when pending && via != null && !tx.awaitingPayer => l.txSpokenReceivingVia(amount, v),
      (true, null) when !cancelled && !pending && via != null => l.txSpokenSentVia(amount, v),
      (false, null) when !cancelled && !pending && !tx.awaitingPayer && via != null => l.txSpokenReceivedVia(amount, v),
      (true, null) when cancelled => l.txSpokenCancelledSend(amount),
      (true, final w?) when cancelled => l.txSpokenCancelledSendTo(amount, w),
      (false, null) when cancelled => l.txSpokenCancelledReceive(amount),
      (false, final w?) when cancelled => l.txSpokenCancelledReceiveFrom(
        amount,
        w,
      ),
      (false, null) when tx.awaitingPayer => l.txSpokenRequesting(amount),
      (false, final w?) when tx.awaitingPayer => l.txSpokenRequestingFrom(
        amount,
        w,
      ),
      (true, null) when pending => l.txSpokenSending(amount),
      (true, final w?) when pending => l.txSpokenSendingTo(amount, w),
      (false, null) when pending => l.txSpokenReceiving(amount),
      (false, final w?) when pending => l.txSpokenReceivingFrom(amount, w),
      (true, null) => l.txSpokenSent(amount),
      (true, final w?) => l.txSpokenSentTo(amount, w),
      (false, null) => l.txSpokenReceived(amount),
      (false, final w?) => l.txSpokenReceivedFrom(amount, w),
    };
  }
  // English lower-cases the chip's word mid-sentence; other languages keep it, since German
  // nouns stay capitalised and Chinese has no case.
  // Only the first letter: a name in it keeps its case ("waiting for Anna").
  // A finished row's chip says Sent or Received, which the sentence starts with already:
  // "completed" there, so the word is not said twice.
  final said = status == l.txStatusSent || status == l.txStatusReceived ? l.txStatusCompleted : status;
  final spokenStatus = l.localeName == 'en' && said.isNotEmpty ? said[0].toLowerCase() + said.substring(1) : said;
  final row = l.txSpokenRow(what, spokenStatus, date);
  // The row's lock, said once after the rest.
  final sentence = sealed ? l.deskE1SpokenSealed(row) : row;
  final named = label?.trim() ?? '';
  return named.isEmpty ? sentence : l.txSpokenLabelled(named, sentence);
}

/// One transaction in a list. Tapping it opens its details, where cancel lives.
class TxTile extends ConsumerWidget {
  const TxTile({super.key, required this.tx});

  final TxEntry tx;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final display = amountDisplay(ref);
    final tip = tipHeight(ref);
    final now = ref.watch(clockProvider)();
    final (:amount, :outgoing) = txAmount(tx);
    // A cancelled payment moved nothing, so it has no value to show.
    final fiat = tx.status == TxStatus.cancelled
        ? null
        : approxFiat(l, amount, display, short: true);
    final theme = Theme.of(context);
    final name = txPartyName(ref, tx);
    // A row names no server unless Server details is on: an address is its key alone.
    final relay = ref.watch(advancedPrefsProvider.select((a) => a.has(AdvancedFeature.serverDetails)));
    final title = txTitle(
      l,
      tx,
      contactName: name,
      ownServer: ownEpicboxServer(ref),
      relay: relay,
    );
    final date = shortDate(l, localTime(tx.timeUnix), now);
    final signed = signedEpic(l, tx, hidden: display.hidden);
    void open() => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TxDetailsScreen(txKey: tx.key)),
    );
    final counterparty = tx.counterparty;
    // No label and no name: the title is the short address.
    final addressTitle = counterparty != null &&
        name == null &&
        title == shortAddress(counterparty, ownServer: ownEpicboxServer(ref), relay: relay);
    final aside = txTitleAside(
      tx,
      contactName: name,
      ownServer: ownEpicboxServer(ref),
      relay: relay,
    );
    // The row's label field opens from a long press; the builder below hands its opener out.
    VoidCallback? edit;
    // One sentence for screen readers instead of the pieces (title, chip, date, amount, fiat),
    // so the status is said once and in order. It sits under the row, which is on top of it
    // only where there is something to read.
    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            key: ValueKey('tx-${tx.key}'),
            button: true,
            label: txSpokenLabel(
              l,
              tx,
              who:
                  name ??
                  (counterparty == null
                      ? null
                      : shortAddress(
                          counterparty,
                          ownServer: ownEpicboxServer(ref),
                          relay: relay,
                        )),
              date: date,
              // Said as the row shows it: the step word.
              status: paymentStepWord(
                l,
                tx,
                tip,
                target: confirmationsTargetOf(ref),
                now: now,
                who: name,
                pairedWith: txMailboxName(ref, tx),
              ),
              hidden: display.hidden,
              label: tx.label,
              sealed: tx.sealed,
            ),
            onTap: open,
            // A long press labels the payment in place; the pen left the row. Screen
            // readers offer it as the row's long-press action, named Add or Edit label.
            onLongPress: tx.origin == TxOrigin.linkedDevice ? null : () => edit?.call(),
            onLongPressHint: tx.origin == TxOrigin.linkedDevice
                ? null
                : (tx.label == null ? l.txLabelAdd : l.txLabelEdit),
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: open,
              onLongPress: () => edit?.call(),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IgnorePointer(
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: TxIcon(tx: tx, tip: tip),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The pen's target is 48 dp tall around a 24 dp line; the second line is
                  // drawn up into the room above and below the title.
                  SizedBox(
                    height: 48,
                    child: TxLabelEditor(
                      tx: tx,
                      style: theme.textTheme.bodyLarge,
                      // Short enough to leave the second line clear.
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      idle: (context, startEdit) {
                        // Another linked device's payment has no record here to label.
                        edit = tx.origin == TxOrigin.linkedDevice ? null : startEdit;
                        return IgnorePointer(
                          child: ExcludeSemantics(
                            // An address for a title is in the mono face, shrunk, never cut.
                            child: addressTitle
                                ? ShortAddressText(counterparty, ownServer: ownEpicboxServer(ref), relay: relay, style: theme.textTheme.bodyMedium)
                                : Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -8),
                    child: IgnorePointer(
                      child: ExcludeSemantics(
                        child: TxStatusLine(
                          tx: tx,
                          tip: tip,
                          date: date,
                          aside: aside,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // At most 40 % of the row, so a long title keeps some room.
            IgnorePointer(
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Amounts are data, so the mono face.
                        AmountText(
                          signed,
                          textAlign: TextAlign.end,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontSize: 14.5,
                            // The amount wears the direction, like the icon: green in, red
                            // out; a cancelled one is struck through in grey.
                            color: tx.status == TxStatus.cancelled
                                ? context.tokens.txCancelled
                                : outgoing
                                ? context.tokens.txSent
                                : context.tokens.txReceived,
                            decoration: tx.status == TxStatus.cancelled
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        if (fiat != null)
                          Text(
                            fiat,
                            textAlign: TextAlign.end,
                            style: theme.textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// An error sentence, announced to screen readers when it appears.
class ErrorText extends StatelessWidget {
  const ErrorText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline,
              color: color,
              semanticLabel: context.l10n.commonError,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message, style: TextStyle(color: color))),
          ],
        ),
      ),
    );
  }
}

/// A primary button that shows a spinner beside its words and ignores taps while [busy];
/// [busyLabel] replaces the words then ("Sending…"), so the state stays readable. [sends] marks the
/// buttons that send a payment: busy, they carry the hexagon instead of the spinner.
class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.busyLabel,
    this.semanticsId,
    this.kit = false,
    this.sends = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final String? busyLabel;
  final bool sends;

  /// The phone's button: 52 tall, the kit's 16 px label (`.btn`).
  final bool kit;

  /// The button's stable test id ([TrustId]).
  final String? semanticsId;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final sending = sends && busy;
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: Size.fromHeight(kit ? Kit.button : 48),
        textStyle: kit ? KitType.button : null,
        disabledBackgroundColor: sending ? t.surfaceHi : null,
        disabledForegroundColor: sending ? t.text : null,
        side: sending ? BorderSide(color: t.lineStrong) : null,
      ),
      child: TrustId(semanticsId, child: busy
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Under reduced motion a still glyph: a spinner that does not turn is a dot.
                sends
                    ? const KitHexagon(busy: true)
                    : MediaQuery.disableAnimationsOf(context)
                    ? const Icon(Icons.hourglass_empty, size: 18)
                    : const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                const SizedBox(width: 10),
                // A long label (one that names a host) shortens instead of overflowing.
                Flexible(child: Text(busyLabel ?? label, maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            )
          : Text(label)),
    );
  }
}

/// The one destructive look: an outlined button in the risk colour, for the action
/// that cancels, removes or deletes, on screens and as a dialog's confirm. The safe choice
/// beside it is a neutral [OutlinedButton].
class DangerButton extends StatelessWidget {
  const DangerButton({super.key, required this.onPressed, required this.child}) : icon = null, label = null;

  const DangerButton.icon({super.key, required this.onPressed, required Widget this.icon, required Widget this.label}) : child = null;

  final VoidCallback? onPressed;
  final Widget? child;
  final Widget? icon;
  final Widget? label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // The outlined risk style; disabled, the one disabled recipe (theme/tokens.dart).
    final style = OutlinedButton.styleFrom(
      foregroundColor: t.risk,
      disabledForegroundColor: t.faint,
      minimumSize: Size(48, t.controlHeight),
    ).copyWith(
      side: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? BorderSide.none : BorderSide(color: t.risk),
      ),
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? disabledButtonFill(t) : null,
      ),
    );
    if (icon != null) return OutlinedButton.icon(style: style, icon: icon, label: label!, onPressed: onPressed);
    return OutlinedButton(style: style, onPressed: onPressed, child: child!);
  }
}

/// A password input with a show/hide toggle.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.errorText,
    this.onSubmitted,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _obscure,
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        labelText: widget.label,
        errorText: widget.errorText,
        suffixIcon: IconButton(
          tooltip: _obscure
              ? context.l10n.passwordShow
              : context.l10n.passwordHide,
          icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }
}

/// Slate JSON in a scrollable monospace box with a copy button.
class SlateBox extends StatelessWidget {
  const SlateBox({super.key, required this.title, required this.json});

  final String title;
  final String json;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
                KitCopyIconButton(text: () => json, secret: true, label: context.l10n.slateCopyTooltip),
              ],
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: SingleChildScrollView(
                child: SelectableText(
                  json,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Multi-line field for pasting slate JSON.
class SlateInput extends StatelessWidget {
  const SlateInput({
    super.key,
    required this.controller,
    required this.label,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: 3,
      maxLines: 8,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.multiline,
      onChanged: onChanged,
      style: const TextStyle(fontFamily: 'monospace'),
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: true,
        suffixIcon: IconButton(
          tooltip: context.l10n.commonPaste,
          icon: const Icon(Icons.content_paste),
          onPressed: () async {
            final data = await Clipboard.getData(Clipboard.kTextPlain);
            final text = data?.text;
            if (text == null) return;
            controller.text = text;
            onChanged?.call(text);
          },
        ),
      ),
    );
  }
}

/// Body padding and a width cap, so screens stay readable on tablets and desktop. [bottom] is
/// the screen's main action, held at the foot of the screen (above the keyboard when it is
/// open) instead of wherever the form happens to end. With [scrolling], [children] stay at the
/// top and only [scrolling] scrolls under them (the recovery phrase's words); a screen shorter
/// than [pinnedMinHeight] scrolls as one list.
class ScreenBody extends StatelessWidget {
  const ScreenBody({super.key, required this.children, this.bottom, this.scrolling});

  final List<Widget> children;
  final Widget? bottom;
  final Widget? scrolling;

  /// The least height of the body (above [bottom]) that keeps [children] in view over [scrolling].
  static const double pinnedMinHeight = 360;

  @override
  Widget build(BuildContext context) {
    final bottom = this.bottom;
    final scrolling = this.scrolling;
    final padding = const EdgeInsets.all(16);
    final Widget list = scrolling == null
        ? ListView(padding: padding, children: [...children, const NoticeSlack()])
        : LayoutBuilder(
            builder: (context, box) => box.maxHeight < pinnedMinHeight
                ? ListView(padding: padding, children: [...children, scrolling, const NoticeSlack()])
                : Padding(
                    padding: padding.copyWith(bottom: 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...children,
                        Flexible(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.only(bottom: padding.bottom),
                            child: scrolling,
                          ),
                        ),
                      ],
                    ),
                  ),
          );
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: bottom == null
              ? list
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: list),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: context.tokens.line),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        child: bottom,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
