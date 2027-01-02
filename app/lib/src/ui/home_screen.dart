// SPDX-License-Identifier: Apache-2.0
import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../amount.dart' show epicFor;
import '../app_task.dart';
import '../checkout_request.dart' show looksForRequesterPost;
import '../contacts.dart' show contactNameFor, contactsProvider;
import '../l10n.dart';
import '../btlabs_onions.dart';
import '../net/tor_net.dart';
import '../phone_tor.dart';
import '../presence/presence.dart' show Presence, presenceProvider;
import '../tor_phone.dart';
import '../providers.dart';
import '../scan/incoming_link.dart';
import '../scan/scan_checks.dart' show CodeOrigin;
import '../screen_lock.dart' show screenLockProvider;
import '../settings.dart';
import '../scan/scan_router.dart' show cleanUntrustedText;
import '../slate_files.dart';
import '../trust_ids.dart';
import '../updater.dart';
import '../wallet/wallet_notice.dart' show WalletNotice, WalletNoticeKind;
import '../wallet_service.dart';
import '../watch_mode.dart';
import 'common.dart';
import 'last_session_offer.dart';
import 'contacts_screen.dart';
import 'first_payment/first_payment.dart';
import 'first_payment/first_receive_screen.dart';
import 'first_payment/payment_moment.dart' show PaymentMomentPage;
import 'home_slot.dart' show walletEmpty;
import 'home_tab.dart';
import 'phone_motion.dart';
import 'phone_tab_pager.dart';
import 'kit/kit_icons.dart';
import 'pay_arrival.dart' show ArrivalDetails, arrivalHolds, isArriving;
import 'receive_arriving.dart' show showReceiveArrival;
import 'kit/kit_tab_bar.dart';
import 'invoices_screen.dart' show InvoicesEntry;
import 'tx_details_screen.dart';
import 'history_screen.dart';
import 'pairing/pairing_notices.dart';
import 'receive_screen.dart' show ReceiveScreen;
import 'scan_route.dart';
import '../devices/phone_devices.dart' show DeviceLifecycle;
import 'scan_screen.dart' show ScanCode, qrScannerProvider;
import 'send_screen.dart' show SendBack, SendView, trackedSendProvider;
import 'set_pin.dart' show SetPinScreen;
import 'shell_header.dart';
import 'settings_screen.dart';
import 'slate_file_screen.dart';
import 'status.dart';
import 'kit/kit_ground.dart' show KitGround;
import 'tour/phone_tour.dart';
import 'epicbox_down.dart' show EpicboxDownNotices;
import 'mailbox_notices.dart' show MailboxNotices;
import 'node_notices.dart' show NodeNotices;
import '../settings_file/host_settings.dart' show appConfig;
import '../errors.dart' show errorKind;
import '../log.dart' show logInfo, logWarn;
import '../payment_prefs.dart' show PaymentPrefs;
import '../address_notice.dart';
import '../secret_store_api.dart' show SecretStore;
export '../address_notice.dart' show epic1AddressNoticeTag, onionNoticeTag;
import '../advanced.dart' show NetworkMode;
import 'adaptive.dart';
import 'home_status.dart' show directIconShown, showConnectionsSheet;
import 'kit/kit_empty_state.dart';
import 'kit/kit_rail.dart';
import 'list_detail.dart';
import 'net_view.dart';
import 'network_mode_text.dart' show networkModeName;
import '../pairing_providers.dart' show pairingApiProvider, pairingCall;
import '../stale_open.dart';
import '../signin/signin_link.dart' show looksLikeSignInLink;
import 'invite_link_gate.dart';

/// How often home refreshes against the node while it is on screen and the app is in front.
Duration get autoRefreshInterval => appConfig.nodeRefresh;

/// How often home asks the node for its tip between refreshes; a new block refreshes at once,
/// as the desktop does. Epic's blocks come in bursts (three in a minute is common), so a
/// refresh each minute alone could go from Confirming 0/6 to completed with nothing between.
/// While a payment can move with the next block it asks more often (watch mode,
/// watch_mode.dart).
Duration get tipCheckInterval => appConfig.nodeTipCheck;

/// The space between the cards of the Wallet tab (tiles, status, destinations, reminders).
const double homeCardGap = 12;

/// The history backup reminder shows only with at least this many payments not in a backup.
const int historyReminderMinPayments = 10;

/// How long the history backup reminder stays away after the last export, the last "Not now",
/// or (for a wallet never exported nor dismissed) the first time it had something to remind of.
const Duration historyReminderPause = Duration(days: 30);

/// The reminder never shows while a payment this recent is in the list, so it does not pop up
/// right after a send or a receive.
const Duration historyReminderQuiet = Duration(minutes: 10);

/// How many payments a history backup would keep that the last export does not have, ignoring
/// when to remind. A payment counts once, when it is newer than the export ([exportedAt], Unix
/// seconds), was pending in the export and has settled since, or has a different note than in
/// the export ([snapshot]). Restored and imported rows are left out: a restore or an import
/// brings them back anyway.
int unbackedPayments(
  Iterable<TxEntry> txs, {
  int? exportedAt,
  HistoryExportSnapshot? snapshot,
}) {
  bool changed(TxEntry t) {
    if (exportedAt == null || t.settledUnix > exportedAt) return true;
    if (snapshot == null) return false;
    final settled =
        snapshot.pendingKeys.contains(t.key) &&
        (t.status == TxStatus.confirmed || t.status == TxStatus.cancelled);
    return settled ||
        snapshot.noteHashes[t.key] != HistoryExportSnapshot.noteHash(t.note);
  }

  return txs.where((t) => t.source == TxSource.wallet && changed(t)).length;
}

/// How many payments the history backup reminder should name, or null when it stays hidden:
/// fewer than [historyReminderMinPayments] not in a backup; a wallet payment from the last
/// [historyReminderQuiet]; or less than [historyReminderPause] since the latest of the last
/// export ([exportedAt]), the last dismissal ([dismissedAt]) and, as a start for a wallet with
/// neither, [firstSeenAt] (when the reminder first had something to remind of). All Unix
/// seconds. With none of the three known the reminder waits for [firstSeenAt] to be stored.
int? paymentsNotInBackup(
  Iterable<TxEntry> txs, {
  required DateTime now,
  int? exportedAt,
  int? dismissedAt,
  int? firstSeenAt,
  HistoryExportSnapshot? snapshot,
}) {
  final n = unbackedPayments(txs, exportedAt: exportedAt, snapshot: snapshot);
  if (n < historyReminderMinPayments) return null;
  final nowSeconds = now.millisecondsSinceEpoch ~/ 1000;
  final quietFrom = nowSeconds - historyReminderQuiet.inSeconds;
  if (txs.any((t) => t.source == TxSource.wallet && t.settledUnix > quietFrom)) {
    return null;
  }
  final marks = [exportedAt, dismissedAt, firstSeenAt].nonNulls;
  if (marks.isEmpty) return null;
  final since = marks.reduce((a, b) => a > b ? a : b);
  if (now.difference(localTime(since)) < historyReminderPause) return null;
  return n;
}

/// The notice for a listener event: what happened to which payment, never the raw message.
/// [tx] is the transaction with the event's slate id, else its tx id, when the list has it.
/// [arrived]: the incoming payment is confirmed already ([paymentReceived]).
String paymentNotice(
  AppLocalizations l,
  ListenerEvent event,
  TxEntry? tx, {
  String? contactName,
  bool hidden = false,
  bool arrived = false,
  String? ownServer,
}) {
  final counterparty = tx?.counterparty;
  final who =
      contactName ??
      (counterparty == null
          ? null
          : shortAddress(counterparty, ownServer: ownServer));
  switch (event.kind) {
    case ListenerEventKind.received:
      final amount = event.amount ?? (tx == null ? null : txAmount(tx).amount);
      final shown = hidden || amount == null ? null : epicText(l, amount);
      return arrivalNotice(l, amount: shown, from: contactName, arrived: arrived);
    case ListenerEventKind.finalized:
      // Told before the node is asked: finished says nothing yet of the network.
      if (tx != null && tx.repostable) return notPostedTitle(l, tx.nodePost);
      if (tx != null && tx.posting) return l.deskFinPosting;
      // Finished and posted, not yet confirmed: "Completed" is kept for the balance's confirmations.
      return who == null ? l.homeNoticeFinished : l.homeNoticeFinishedTo(who);
    case ListenerEventKind.expired:
      // The core says whether the funds are unlocked yet or unlock at the next refresh, in
      // English; other languages get the sentence that claims neither.
      return l.localeName == 'en' ? event.message : l.errorPaymentExpired;
    case ListenerEventKind.delayed:
      // Shown once per payment by home; the core retries and the payment is unchanged.
      return l.homeNoticeDelayed;
    case ListenerEventKind.error:
      return l.homeNoticePaymentFailed;
    case ListenerEventKind.connected ||
        ListenerEventKind.disconnected ||
        ListenerEventKind.repeated ||
        ListenerEventKind.stopped ||
        ListenerEventKind.paused:
      // Never a notice: the first three and a pause change the listener's state, not `ListenerState.last`;
      // a repeat is only logged (providers.dart).
      return event.message;
  }
}

/// The notice for a sender's report that it posted the incoming payment [tx] (null when the
/// list does not have it): the sender's word, with the amount unless balances are [hidden].
/// Never "received": the payment counts once the chain confirms it.
String senderPostedNotice(AppLocalizations l, TxEntry? tx, {bool hidden = false}) {
  final amount = hidden || tx == null ? null : epicText(l, txAmount(tx).amount);
  return amount == null
      ? l.homeNoticeSenderPosted
      : l.homeNoticeSenderPostedAmount(amount);
}

/// The level of a listener event's notice: a payment that arrived or finished is a success, a
/// payment that expired or waits on the node is a warning, and a
/// relay or payment failure is an error.
NoticeLevel paymentNoticeLevel(ListenerEventKind kind, {TxEntry? tx}) => switch (kind) {
  ListenerEventKind.finalized when tx?.repostable ?? false => NoticeLevel.warning,
  ListenerEventKind.finalized when tx?.posting ?? false => NoticeLevel.info,
  ListenerEventKind.received ||
  ListenerEventKind.finalized => NoticeLevel.success,
  ListenerEventKind.expired || ListenerEventKind.delayed => NoticeLevel.warning,
  ListenerEventKind.error => NoticeLevel.error,
  // Never a notice; see [paymentNotice].
  ListenerEventKind.connected ||
  ListenerEventKind.disconnected ||
  ListenerEventKind.repeated ||
  ListenerEventKind.stopped ||
  ListenerEventKind.paused => NoticeLevel.info,
};

/// Whether home's figures are on screen while a refresh against the node runs: the background
/// refresh after a local first load, or a reload in place.
bool _syncing(AsyncValue<HomeData> home) {
  final data = home.value;
  return data != null && (home.isLoading || data.syncing);
}


/// The wallet shell: the tab bar (Home, Activity, Scan, Contacts, Settings) under the current
/// tab. Scan opens the scanner as a flow; Send and Receive open as full-screen routes over the
/// tab bar, asked for through [shellFlowProvider]. The shell also owns the timers, the notices
/// and the hosts that listen for events (invoices, pairing, linked devices, relay).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _timer;
  bool _tipBusy = false;

  /// Ends the node boosts this screen started when it closes.
  late final BlockWatch _blockWatch = ref.read(blockWatchProvider);

  /// The tip check: every [tipCheckInterval], faster while the node is boosted (watch mode).
  /// Off while the app is not in front.
  late final PollDriver _tip = PollDriver(
    ref.read(sessionProvider)!.boosts,
    Poller.node,
    base: tipCheckInterval,
    tick: _checkTip,
  );

  /// Payments whose "could not reach the node" notice was already shown.
  final Set<String> _delayedShown = {};

  @override
  void initState() {
    super.initState();
    _startRefreshTimer();
    _tip.start();
    // The refresh and the tip check run in front only: they stop when the app leaves and start
    // again when presence has finished a return (lock check, network, delivery wake).
    ref.listenManual(presenceProvider.select((p) => p.presence == Presence.front), (_, front) {
      if (!front) _left();
    });
    ref.listenManual(presenceProvider.select((p) => p.returned), (_, _) => _returned());
    // Each list read can start a boost: a new payment, a step, a block.
    ref.listenManual(homeProvider, (previous, next) {
      final data = next.value;
      if (data == null || !mounted) return;
      final tip = data.summary.lastConfirmedHeight;
      final now = ref.read(clockProvider)();
      // A payment that was on its way got into a block, or was cancelled, since the last load:
      // its notice goes.
      bool over(List<TxEntry>? txs, String id) =>
          txs?.any((t) => (t.slateId == id || t.key == id) && (t.status == TxStatus.confirmed || t.status == TxStatus.cancelled)) ??
          false;
      final before = previous?.value?.transactions;
      ref.read(noticeProvider.notifier).dismissArrived((id) => over(data.transactions, id) && !over(before, id));
      final watch = _blockWatch..saw(data.transactions, tip, now: now);
      watch.boostNode(
        ref.read(sessionProvider)?.boosts,
        data.transactions,
        tip,
        minConfirmations: data.summary.minimumConfirmations.toInt(),
        now: now,
      );
      _checkFirstPayment();
      _seeArrivals(data.transactions);
    }, fireImmediately: true);
    ref.listenManual(firstPaymentWaitProvider, (_, _) => _checkFirstPayment());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Home opens at start and on every unlock: each is an opening. A resume that needs no
      // unlock checks from `WalletApp`.
      ref.read(updateProvider.notifier).checkOnOpening();
      _openIncoming();
      _sayFileError();
      _openLink();
      // After unlock, once: the last session froze or crashed, its log can be sent.
      _offerLastSession();
      unawaited(_offerAddressNotice());
      _noteStaleOpen();
      unawaited(_askForPin());
    });
    // A notice held for the tour comes when it closes: the first run after a restore opens it.
    ref.listenManual(phoneTourProvider.select((t) => t.open), (was, open) {
      if (was == true && !open) unawaited(_offerAddressNotice());
    });
    // Home shows no notices while the wallet is empty: one that is due waits for coins.
    ref.listenManual(homeProvider.select(walletEmpty), (was, empty) {
      if (was != true || empty) return;
      _offerLastSession();
      unawaited(_offerAddressNotice());
    });
  }

  /// The notice about a last session that froze or closed. It waits while the wallet is empty,
  /// and for the next opening when the coins are the first payment's.
  void _offerLastSession() {
    if (!mounted || walletEmpty(ref.read(homeProvider))) return;
    if (ref.read(firstMomentProvider) != null || ref.read(firstPaymentWaitProvider).value == true) return;
    unawaited(offerLastSessionReport(context, ref));
  }

  /// A wallet not opened for a while says so, once per open (`stale_open.dart`).
  void _noteStaleOpen() {
    if (!mounted) return;
    final days = ref.read(staleOpenShownProvider.notifier).take(ref.read(clockProvider)());
    if (days == null) return;
    logInfo('home', 'wallet not opened for $days days; checking paired contacts');
    // The check runs in the background; a contact it gets no answer from shows "Not answering".
    unawaited(pairingCall(ref, (api) => api.checkContacts()).then<void>((_) {}, onError: (Object _) {}));
  }

  /// One notice per opening a wallet from before an update sees about an address it changed
  /// (address_notice.dart), the epic1 address first: once, also when closed without its action.
  /// Not during the tour, not while the wallet is empty, and never over another notice: it waits.
  Future<void> _offerAddressNotice() async {
    if (!mounted || ref.read(phoneTourProvider).open || _addressNoticeOffered) return;
    if (walletEmpty(ref.read(homeProvider))) return;
    final config = ref.read(walletConfigProvider);
    if (config == null) return;
    final store = ref.read(secretStoreProvider);
    final chain = config.chain.name;
    if (await restoreNoticeDue(store, chain: chain, walletId: config.walletId)) {
      if (mounted && !_addressNoticeOffered) await _offerRestoreNotice(store, chain, config.walletId);
      return;
    }
    AddressNotice? due;
    for (final n in AddressNotice.values) {
      if (!await addressNoticeDue(store, n, chain: chain, walletId: config.walletId)) continue;
      // The old Tor address matters only to a wallet receiving over Tor now; otherwise it waits.
      if (n == AddressNotice.onion && !await _receivesOverTor()) {
        logInfo('home', 'onion notice held: Tor receiving is off');
        continue;
      }
      due = n;
      break;
    }
    if (due == null || !mounted || _addressNoticeOffered) return;
    _addressNoticeOffered = true;
    try {
      await markAddressNoticeSeen(store, due, chain: chain, walletId: config.walletId);
    } on Object catch (e) {
      logWarn('home', '${due.name} notice marker not saved: ${e.runtimeType}');
      return;
    }
    // Home's slot pages through the notices that stay: it shows beside any other.
    if (mounted) _showAddressNotice(due);
  }

  /// Whether this opening offered an address notice: one per opening, also when the tour's end
  /// asks again.
  bool _addressNoticeOffered = false;

  /// After a restore from the phrase, once: the Legacy Epicbox address may differ from the one
  /// saved elsewhere (an exchange). Nothing while Legacy Epicbox is off.
  Future<void> _offerRestoreNotice(SecretStore store, String chain, String? walletId) async {
    _addressNoticeOffered = true;
    final prefs = await ref.read(appSettingsProvider.future).then<PaymentPrefs?>((s) => s.payments, onError: (Object _) => null);
    try {
      await markRestoreNoticeSeen(store, chain: chain, walletId: walletId);
    } on Object catch (e) {
      logWarn('home', 'restore notice marker not saved: ${e.runtimeType}');
      return;
    }
    if (!(prefs?.epicbox ?? true)) {
      logInfo('home', 'restore notice skipped: Legacy Epicbox is off');
      return;
    }
    if (!mounted) return;
    final l = context.l10n;
    ref.read(noticeProvider.notifier).show(
      l.deskRestoreAddrText,
      level: NoticeLevel.info,
      persistent: true,
      tag: restoreAddressNoticeTag,
      link: NoticeAction(l.deskRestoreAddrLink, () => ref.read(shellFlowProvider.notifier).open(ShellFlow.receive)),
      event: true,
    );
  }

  void _showAddressNotice(AddressNotice due) {
    if (!mounted) return;
    final l = context.l10n;
    final notices = ref.read(noticeProvider.notifier);
    switch (due) {
      case AddressNotice.epic1:
        notices.show(
          l.deskE1AddrChangedText,
          title: l.deskE1AddrChangedPhTitle,
          level: NoticeLevel.info,
          persistent: true,
          tag: epic1AddressNoticeTag,
          action: NoticeAction(l.homeReceiveButton, () => ref.read(shellFlowProvider.notifier).open(ShellFlow.receive)),
          event: true,
        );
      case AddressNotice.onion:
        notices.show(l.torAddressChangedTitle, level: NoticeLevel.info, persistent: true, tag: onionNoticeTag, event: true);
    }
  }

  /// A wallet with coins and no PIN on a phone without a screen lock: nothing else can ask who
  /// opens it, so "Set a PIN" comes up at each opening until one is set. It can be closed.
  Future<void> _askForPin() async {
    try {
      if (await ref.read(hasPinProvider.future) || !mounted) return;
      if (await ref.read(screenLockProvider).isSet() || !mounted) return;
      final waits = await ref.read(firstPaymentWaitProvider.future);
      if (waits || !mounted) return;
      final home = await ref.read(homeProvider.future);
      if (!mounted || home.summary.spendable + home.summary.awaitingConfirmation <= BigInt.zero) return;
      if (ref.read(firstMomentProvider) != null || ModalRoute.of(context)?.isCurrent == false) return;
      await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const SetPinScreen()));
    } on Exception catch (e) {
      logWarn('home', 'PIN not asked for: ${e.runtimeType}');
    }
  }

  Future<bool> _receivesOverTor() async {
    final prefs = await ref.read(appSettingsProvider.future).then<PaymentPrefs?>((s) => s.payments, onError: (Object _) => null);
    if (!mounted) return false;
    return (prefs?.linkTor ?? false) || directIconShown(ref.read(phoneTorProvider));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _firstTimer?.cancel();
    _arrivalTimer?.cancel();
    _tip.stop();
    _blockWatch.endBoosts();
    super.dispose();
  }

  /// [wake] asks the delivery loop to look now; a return leaves that to presence, which wakes
  /// it once.
  Future<void> _refresh({bool wake = true}) async {
    ref.invalidate(nodeTipProvider);
    final mail = ref.read(pairingApiProvider);
    if (wake && mail.supported) unawaited(mail.deliveryWake());
    try {
      await ref.read(homeProvider.notifier).reload();
    } catch (error) {
      // The error line shows it.
      logWarn('home', 'refresh failed: ${errorKind(error)}');
    }
  }

  /// Refreshes unless the app is not in front, or a refresh or scan is already running.
  /// Also under another screen: Outputs and the transaction details show the same figures, and
  /// they stood still while the header kept saying Synced.
  void _autoRefresh({bool wake = true}) {
    if (!mounted || !_inFront) return;
    if (_syncing(ref.read(homeProvider)) || ref.read(scanProvider).running) {
      return;
    }
    // The minute's timer counts from this refresh: after a block's refresh it only covers a
    // node that is stuck or does not answer.
    _startRefreshTimer();
    _refresh(wake: wake);
  }

  bool get _inFront => ref.read(presenceProvider).presence == Presence.front;

  void _startRefreshTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(autoRefreshInterval, (_) => _autoRefresh());
  }

  void _returned() {
    if (!mounted) return;
    _tip.start();
    _startRefreshTimer();
    _autoRefresh(wake: false);
    _checkFirstPayment();
    _checkArrivals();
  }

  Timer? _firstTimer;

  /// The first-receive page said "Payment coming in" already.
  bool _firstComing = false;

  /// Opens the page of the first payment, over whatever is in front, once the list has it. The
  /// first-receive page says it is coming in first; a payment's own screen, with the answer to
  /// hand over, closes first.
  void _checkFirstPayment() {
    if (!mounted || !_inFront || (_firstTimer?.isActive ?? false)) return;
    if (ref.read(firstMomentProvider) != null || ref.read(firstPaymentWaitProvider).value != true) return;
    final tx = firstPaymentOf(ref.read(homeProvider).value?.transactions ?? const []);
    if (tx == null) return;
    if (slatePaymentScreensOpen > 0) {
      _firstTimer = Timer(const Duration(milliseconds: 500), _checkFirstPayment);
    } else if (firstReceiveScreensOpen > 0 && !_firstComing) {
      _firstComing = true;
      _firstTimer = Timer(const Duration(milliseconds: 1500), _checkFirstPayment);
    } else {
      // After the frame: the list's listeners run while widgets may be building.
      WidgetsBinding.instance.addPostFrameCallback((_) => _openFirstPayment(tx.key));
      WidgetsBinding.instance.ensureVisualUpdate();
    }
  }

  void _openFirstPayment(String txKey) {
    if (!mounted || ref.read(firstMomentProvider) != null) return;
    final chain = ref.read(walletConfigProvider)?.chain;
    if (chain == null) return;
    ref.read(firstMomentProvider.notifier).shown(txKey);
    _firstPageOpen = true;
    unawaited(
      ref.read(vaultProvider).firstPaymentShown(chain).then<void>(
        (_) {
          if (mounted) ref.invalidate(firstPaymentWaitProvider);
        },
        onError: (Object e) => logWarn('home', 'first payment mark not saved: ${e.runtimeType}'),
      ),
    );
    unawaited(
      Navigator.of(context).push(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 140),
          reverseTransitionDuration: const Duration(milliseconds: 140),
          pageBuilder: (_, _, _) => _FirstPaymentPage(txKey: txKey),
          transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
        ),
      ).whenComplete(() => _firstPageOpen = false),
    );
  }

  bool _firstPageOpen = false;

  /// Payments that were on their way in on a list since Home opened; null before the first list.
  Set<String>? _arrivalsSeen;

  /// Arrived while the app is in front, their sheet still to open, oldest first.
  final List<String> _arrivals = [];
  String? _arrivalOpen;
  Timer? _arrivalTimer;

  /// Every payment after the first gets its sheet once, when the list first has it signed. One
  /// that was there when Home opened, or came in while the app was not in front, gets none: its
  /// notice in Home's slot and its row say it.
  void _seeArrivals(List<TxEntry> txs) {
    final coming = txs.where(isArriving).toList()..sort((a, b) => a.timeUnix.compareTo(b.timeUnix));
    final seen = _arrivalsSeen;
    if (seen == null) {
      _arrivalsSeen = {for (final tx in coming) tx.key};
      return;
    }
    for (final tx in coming) {
      if (seen.add(tx.key) && _inFront && !isFirstPayment(ref, tx.key)) _arrivals.add(tx.key);
    }
    _checkArrivals();
  }

  /// Whether the sheet has to wait: the first payment's page comes first, and a sheet over Send,
  /// a payment's own screen or a dialog would be what they close when they end.
  bool get _arrivalsHeld {
    if (_sendOpen || slatePaymentScreensOpen > 0 || arrivalHolds > 0 || _firstPageOpen) return true;
    if (ref.read(phoneTourProvider).open) return true;
    if (ref.read(firstMomentProvider) == null && ref.read(firstPaymentWaitProvider).value == true) return true;
    Route<Object?>? top;
    Navigator.of(context).popUntil((route) {
      top = route;
      return true;
    });
    return top is PopupRoute;
  }

  /// Whether the sheet says [txKey] arrived, now or next.
  bool _arrivalSays(String? txKey) =>
      txKey != null &&
      (txKey == _arrivalOpen || (_arrivals.contains(txKey) && (_arrivalOpen != null || !_arrivalsHeld)));

  void _checkArrivals() {
    if (!mounted || _arrivals.isEmpty || !_inFront || (_arrivalTimer?.isActive ?? false)) return;
    // After the frame: the list's listeners run while widgets may be building.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openArrival());
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _openArrival() {
    if (!mounted || !_inFront || _arrivalOpen != null || (_arrivalTimer?.isActive ?? false)) return;
    final txs = ref.read(homeProvider).value?.transactions ?? const <TxEntry>[];
    _arrivals.removeWhere(
      (key) => isFirstPayment(ref, key) || !txs.any((t) => t.key == key && t.status != TxStatus.cancelled),
    );
    if (_arrivals.isEmpty) return;
    if (_arrivalsHeld) {
      _arrivalTimer = Timer(const Duration(milliseconds: 500), _openArrival);
      return;
    }
    final key = _arrivalOpen = _arrivals.removeAt(0);
    unawaited(
      showReceiveArrival(context, key).whenComplete(() {
        _arrivalOpen = null;
        _checkArrivals();
      }),
    );
  }

  void _left() {
    _timer?.cancel();
    _timer = null;
    _tip.stop();
  }

  /// Asks the node for its tip and refreshes when it is past the height home counts
  /// confirmations at: each block moves a payment's Confirming n/6 (the wallet's count). Skipped when a refresh
  /// would be ([_autoRefresh]). False when the node did not answer: the driver then waits
  /// longer. A node that answers again after failing has the payments it refused posted again
  /// at once.
  Future<bool> _checkTip() async {
    if (!mounted || _tipBusy || !_inFront) return true;
    final home = ref.read(homeProvider);
    final shown = home.value?.summary.lastConfirmedHeight;
    if (shown == null || shown == BigInt.zero || _syncing(home) || ref.read(scanProvider).running) {
      return true;
    }
    _tipBusy = true;
    try {
      final tip = await ref.refresh(nodeTipProvider.future);
      if (!mounted) return true;
      final back = _tip.failures >= 2;
      if (tip.height > shown || back) {
        _autoRefresh();
      } else if (home.value?.transactions.any((t) => looksForRequesterPost(t, ref.read(clockProvider)())) ?? false) {
        // The requester (a shop, a contact, a person) finalizes and posts an invoice payment:
        // the refresh looks for it in the node's pool, for a while after paying.
        _autoRefresh();
      } else if (home.value?.transactions.any((t) => postingNow(t, ref.read(clockProvider)(), ref.read(blockWatchProvider))) ?? false) {
        // Being posted: read the list again, so "Not on the network" does not wait for a block.
        unawaited(ref.read(homeProvider.notifier).relist());
      }
      return true;
    } catch (error) {
      // The status line shows a node that does not answer; the minute's refresh still runs.
      logInfo('home', 'tip check failed: ${errorKind(error)}');
      return false;
    } finally {
      _tipBusy = false;
    }
  }

  /// Opens a transaction file another app handed over, once a wallet is open to handle it.
  void _openIncoming() {
    final file = ref.read(incomingSlateProvider.notifier).take();
    if (file == null || !mounted) return;
    _open(SlateFileScreen(file: file));
  }

  /// A file another app handed over could not be opened: why.
  void _sayFileError() {
    if (!mounted) return;
    final l = context.l10n;
    final text = switch (ref.read(incomingFileErrorProvider.notifier).take()) {
      IncomingFileError.tooLarge => l.slateFileTooLarge,
      IncomingFileError.unreadable => l.deskFinUnreadableText,
      null => null,
    };
    if (text != null) ref.read(noticeProvider.notifier).show(text, level: NoticeLevel.warning);
  }

  /// Opens [screen] over home. Coming back does not refresh: screens that change the wallet
  /// reload home themselves, and the timer keeps it current.
  Future<void> _open(Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  /// Scans a QR code and opens what it is: Send for a payment code or an address, the QR
  /// Payment reader for a QR Payment code, and a sheet for anything else.
  Future<void> _scan() async {
    final text = await ref.read(qrScannerProvider).scanCode(context);
    if (text == null || !mounted) return;
    await openScannedText(
      context,
      ref,
      text,
      origin: CodeOrigin.qr,
      scanAgain: _scan,
    );
  }

  /// Opens a link another app handed over, once the wallet is open. Over another screen a
  /// payment link waits for the user's Open, so nothing in progress is closed.
  void _openLink() {
    final link = ref.read(incomingLinkProvider.notifier).take();
    if (link == null || !mounted) return;
    unawaited(_openLinkText(link.text));
  }

  Future<void> _openLinkText(String text) async {
    if (!mounted) return;
    // A sign-in link opens its sheet over any screen: a sheet closes nothing, and the link is
    // never a payment link.
    if ((ModalRoute.of(context)?.isCurrent ?? true) || looksLikeSignInLink(text)) {
      unawaited(openScannedText(context, ref, text, origin: CodeOrigin.link));
      return;
    }
    showLinkWaiting(ref, context.l10n, () {
      if (mounted) {
        unawaited(
          openScannedText(context, ref, text, origin: CodeOrigin.link),
        );
      }
    }, pairing: pairingLinkKind(text) != null);
  }


  /// Tells the user what the listener just did, in words, with a way to the transaction.
  Future<void> _notify(ListenerEvent event) async {
    TxEntry? tx;
    final slateId = event.slateId;
    if (event.kind == ListenerEventKind.error && slateId == null) {
      // A server problem the core retries on its own: nothing for the user to do.
      logWarn('home', 'listener error: ${event.message}');
      return;
    }
    if (event.kind == ListenerEventKind.delayed) {
      // Once per payment for as long as home is open, however often the answer is retried.
      if (slateId != null && !_delayedShown.add(slateId)) return;
    }
    final txId = event.txId;
    if (slateId != null || txId != null) {
      // The listener refreshes home right after this event; wait for that list.
      await Future<void>.delayed(Duration.zero);
      try {
        final data = await ref.read(homeProvider.future);
        tx = data.transactions
            .where((t) => slateId != null ? t.slateId == slateId : t.id == txId)
            .firstOrNull;
        // A recovery moves this wallet's own coins: its payment's page tells how it goes.
        final id = tx?.id;
        if (id != null && data.transactions.any((t) => t.recovery?.owns(id) ?? false)) return;
      } catch (error) {
        // Word it without the transaction.
        logInfo('home', 'list not read for a notice: ${errorKind(error)}');
      }
    }
    if (!mounted) return;
    // Send's tracker is showing this payment finish; a notice would say it twice.
    if (event.kind == ListenerEventKind.finalized &&
        tx != null &&
        tx.key == ref.read(trackedSendProvider) &&
        _sendOpen) {
      return;
    }
    // The scanned payment's own screen says it is accepted, the first payment's page that it
    // arrived; the notice would cover that.
    if (event.kind == ListenerEventKind.received &&
        (qrPaymentScreensOpen > 0 || isFirstPayment(ref, tx?.key))) {
      return;
    }
    final contacts = ref.read(contactsProvider).value ?? const <Contact>[];
    final hidden = ref.read(appSettingsProvider).value?.hideBalances ?? false;
    final arrived = tx != null && paymentReceived(tx, tipHeight(ref), target: confirmationsTargetOf(ref));
    final text = paymentNotice(
      context.l10n,
      event,
      tx,
      contactName: contactNameFor(contacts, tx?.counterparty),
      hidden: hidden,
      arrived: arrived,
      ownServer: ref.read(walletConfigProvider)?.epicboxDomain,
    );
    final key = tx?.key;
    // Written by the sender: shown as plain text, and not with the amounts hidden (it may name
    // one).
    final message = event.kind == ListenerEventKind.received && tx != null && !hidden
        ? cleanUntrustedText(messageBy(tx.messages, SlateRole.sender) ?? '')
        : null;
    _showNotice(
      message ?? text,
      title: message == null ? null : text,
      level: paymentNoticeLevel(event.kind, tx: tx),
      txKey: key,
      // A failed payment the list does not name yet still has a way in: Activity.
      activity: event.kind == ListenerEventKind.error && event.slateId != null && key == null,
      event: true,
      // An arriving payment stays until closed, in Home's slot; off Home it also passes once,
      // unless its sheet says it.
      // Its own notice: two payments with the same words do not fold into one View.
      stays: event.kind == ListenerEventKind.received,
      passes: event.kind != ListenerEventKind.received || !_arrivalSays(key),
      tag: event.kind == ListenerEventKind.received && (event.slateId ?? key) != null ? arrivalNoticeTag(event.slateId ?? key!, arrived: arrived) : null,
    );
  }

  /// The sender of an incoming payment reports it posted, here or on the linked device; the row
  /// says so already ([walletNoticesProvider] read the list first).
  void _notifyPosted(WalletNotice event) {
    final tx = ref
        .read(homeProvider)
        .value
        ?.transactions
        .where((t) => t.slateId == event.slateId)
        .firstOrNull;
    if (isFirstPayment(ref, tx?.key)) return;
    _showNotice(
      senderPostedNotice(
        context.l10n,
        tx,
        hidden: ref.read(appSettingsProvider).value?.hideBalances ?? false,
      ),
      level: noticeLevelOf(event.tone),
      txKey: tx?.key,
      event: true,
    );
  }

  /// A notice with a way to the payment when it is known, or to Activity when [activity]. It
  /// leaves on its own, or with [stays] waits in Home's slot until closed; the payment is
  /// always one tap away in the list too.
  void _showNotice(
    String text, {
    required NoticeLevel level,
    String? title,
    String? txKey,
    bool activity = false,
    bool event = false,
    bool stays = false,
    bool passes = true,
    String? tag,
  }) {
    final Widget? target = txKey != null
        ? TxDetailsScreen(txKey: txKey)
        : activity
        ? const HistoryScreen()
        : null;
    ref
        .read(noticeProvider.notifier)
        .show(
          text,
          title: title,
          level: level,
          event: event,
          persistent: stays,
          announce: stays,
          passes: passes,
          tag: tag,
          action: target == null
              ? null
              : NoticeAction(context.l10n.homeNoticeView, () {
                  // The notice outlives home: a lock replaces it with the unlock screen.
                  if (!mounted) return;
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => target),
                  );
                }),
        );
  }


  /// Opens the Send or Receive route over the tab bar, after anything over the shell is closed.
  /// A second request replaces the first: Send's "Receive" button, a scanned code.
  void _openFlow(ShellFlow flow) {
    if (!mounted) return;
    final navigator = Navigator.of(context);
    // A Send that has sent, or is sending, stays: a request for Send brings it forward (its form
    // takes a new recipient after the payment), another flow opens over it.
    final holding = popToShell(navigator);
    if (holding && flow == ShellFlow.send) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (flow == ShellFlow.send) _sendRoutes++;
      navigator
          .push(PhoneModalRoute<void>(settings: flow == ShellFlow.send ? const RouteSettings(name: sendFlowRouteName) : null, builder: (_) => ShellFlowRoute(flow: flow)))
          .whenComplete(() {
            if (flow == ShellFlow.send) _sendRoutes--;
          });
    });
  }

  /// A sent page that left by itself asks for its payment: Activity opens on it. With two
  /// panes the Send route closes and the payment shows beside the list; with one the payment's
  /// page comes over the Send page, and Back lands on Activity.
  void _openPayment(String txKey) {
    if (!mounted) return;
    final navigator = Navigator.of(context);
    ref.read(shellTabProvider.notifier).go(ShellTab.activity);
    WidgetsBinding.instance.ensureVisualUpdate();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_twoPanes) {
        navigator.pushReplacement(MaterialPageRoute<void>(builder: (_) => TxDetailsScreen(txKey: txKey)));
        return;
      }
      // The shell under the Send route builds Activity's list once the route is gone.
      navigator.popUntil((route) => route.isFirst);
      _showBeside(txKey, 5);
    });
  }

  /// Shows the payment in Activity's second pane, when the list has been built.
  void _showBeside(String txKey, int frames) {
    final list = _details[ShellTab.activity]?.currentState;
    if (list != null && list.show((_) => TxDetailsScreen(txKey: txKey))) return;
    if (!mounted) return;
    if (frames <= 0) {
      // No pane came: the payment still opens, over the shell.
      unawaited(Navigator.of(context).push<void>(MaterialPageRoute<void>(builder: (_) => TxDetailsScreen(txKey: txKey))));
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _showBeside(txKey, frames - 1));
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// The body has two panes (set when the shell lays out).
  bool _twoPanes = false;

  int _sendRoutes = 0;

  bool get _sendOpen => _sendRoutes > 0;

  void _goTab(int index) => ref.read(shellTabProvider.notifier).go(ShellTab.values[index]);

  /// The tabs that open a page beside their list on a wide window: the system's back asks them
  /// first.
  final _details = {
    for (final tab in const [ShellTab.activity, ShellTab.contacts, ShellTab.settings]) tab: GlobalKey<ListDetailState>(),
  };

  @override
  Widget build(BuildContext context) {
    ref.listen(incomingSlateProvider, (_, file) {
      if (file != null) _openIncoming();
    });
    ref.listen(incomingFileErrorProvider, (_, error) {
      if (error != null) _sayFileError();
    });
    ref.listen(incomingLinkProvider, (_, link) {
      if (link != null) _openLink();
    });
    ref.listen(
      linkDroppedBusyProvider,
      (_, _) => showLinkBusy(ref, context.l10n),
    );
    ref.listen(listenerProvider.select((s) => s.last), (_, event) {
      if (event != null) _notify(event);
    });
    // The one notice handler lives while home shows, from the wallet's open on. Home words a
    // sender's posted report; the Invoices entry the rest; the row words a cancel.
    ref.listen(walletNoticesProvider, (_, n) {
      if (n != null && n.kind == WalletNoticeKind.paymentPosted) _notifyPosted(n);
    });
    // The phone's Tor controller lives as long as the shell: it starts tor on unlock when Tor
    // receiving is on, and keeps it for a send. A listen, not a watch: progress ticks must
    // not rebuild the shell. The app's own requests (status, price, updates, support) follow
    // the switch's state through phoneTorFollow, with BT Labs' onions from the signed list.
    void follow(PhoneTorState s) {
      TorNet.onions = onionLookupOf(ref.read(onionDirectoryProvider));
      phoneTorFollow(s);
    }

    ref.listen(phoneTorProvider, (_, s) => follow(s));
    follow(ref.read(phoneTorProvider));
    // A request for Send or Receive (a button, a scanned code, a notification): take it and
    // open the route.
    ref.listen(shellFlowProvider, (_, flow) {
      if (flow == null) return;
      ref.read(shellFlowProvider.notifier).taken();
      _openFlow(flow);
    });
    // A sent page that has left by itself: open its payment under Activity.
    ref.listen(shellPaymentProvider, (_, txKey) {
      if (txKey == null) return;
      ref.read(shellPaymentProvider.notifier).taken();
      _openPayment(txKey);
    });
    // Once per phase, and per whole percent while downloading.
    ref.listen(
      updateProvider.select(
        (s) => (s.phase, ((s.progress ?? 0) * 100).floor(), s.text),
      ),
      (_, _) => showUpdateNotice(
        context.l10n,
        ref.read(updateProvider),
        ref.read(noticeProvider.notifier),
        ref.read(updateProvider.notifier),
        empty: walletEmpty(ref.read(homeProvider)),
      ),
    );
    final tab = ref.watch(shellTabProvider);
    final l = context.l10n;
    // A medium or expanded window, or one with a system side column: the side rail in place of
    // the bottom bar, with the same tabs. Read here, where the window's insets are whole.
    final rail = showsRail(context);
    final railRight = KitRail.onRight(context);
    final railRoom = rail ? KitRail.extent(context) : 0.0;
    // Home's header shows the connection on a compact window, so the rail leaves it out there.
    final railStatus = WidthClass.of(context).rail;
    List<KitTabItem> tabs(WidgetRef ref) => [
      KitTabItem(icon: KitIcons.home, iconOn: KitIcons.homeOn, label: l.phoneTabHome, semanticsId: TrustIds.tabHome),
      KitTabItem(
        icon: KitIcons.activity,
        iconOn: KitIcons.activityOn,
        label: l.historyTitle,
        badge: ref.watch(pendingInvoiceCountProvider),
        semanticsId: TrustIds.tabActivity,
      ),
      KitTabItem(icon: KitIcons.contacts, iconOn: KitIcons.contactsOn, label: l.contactsTitle, semanticsId: TrustIds.tabContacts),
      KitTabItem(icon: KitIcons.settings, iconOn: KitIcons.settingsOn, label: l.settingsTitle, semanticsId: TrustIds.tabSettings),
    ];

    // The Android back: a page open beside a list closes first; a tab other than Home goes to
    // Home; on Home the app goes to the background (leaveApp), as the system does. Screens over
    // the shell pop first. Invites the system opened (pairing, device link) go to their
    // feature's confirm sheet.
    return InviteLinkGate(
      onUnreadable: (context) => _showNotice(context.l10n.inviteLinkUnreadable, level: NoticeLevel.warning),
      onNoHandler: (context, kind) => _showNotice(inviteNoHandlerText(context.l10n, kind), level: NoticeLevel.info),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          // The tour takes back for its own steps.
          if (didPop || ref.read(phoneTourProvider).open) return;
          if (_details[ref.read(shellTabProvider)]?.currentState?.back() ?? false) return;
          if (ref.read(shellTabProvider) == ShellTab.home) {
            unawaited(leaveApp());
          } else {
            ref.read(shellTabProvider.notifier).go(ShellTab.home);
          }
        },
        child: PhoneTourAnchor(
          child: _Backdrop(
            child: SlotScaffold(
              idle: const ShellEdge(),
              // Read below the body's hosts: their invoice events listen before the first
              // collect of the mailboxes starts.
              bottomNavigationBar: rail
                  ? null
                  : Consumer(
                      builder: (context, ref, _) => KitTabBar(
                        selected: tab.index,
                        onSelect: _goTab,
                        onScan: _scan,
                        scanLabel: l.phoneTabScan,
                        scanId: TrustIds.tabScan,
                        items: tabs(ref),
                      ),
                    ),
              rail: !rail
                  ? null
                  : Consumer(
                      builder: (context, ref, _) => KitRail(
                        selected: tab.index,
                        onSelect: _goTab,
                        onScan: _scan,
                        scanLabel: l.phoneTabScan,
                        scanId: TrustIds.tabScan,
                        items: tabs(ref),
                        status: railStatus ? const _RailStatus() : null,
                      ),
                    ),
              body: Stack(
                children: [
                  // Hosts that listen for events; they draw nothing.
                  // Invoices keep their event wiring (a new invoice is a notice).
                  const InvoicesEntry(visible: false),
                  // Pairing events as notices.
                  const PairingNotices(),
                  // Linked devices' runs (resume, the 5 s reads while on screen).
                  const DeviceLifecycle(child: SizedBox.shrink()),
                  // The Epicbox server not answering or blocked: a notice while it lasts.
                  const EpicboxDownNotices(),
                  // No epic1 mailbox answers: a warning until one does.
                  const MailboxNotices(),
                  // The node not answering, Tor only waiting for Tor: a notice while it lasts.
                  const NodeNotices(),
                  Positioned.fill(
                    // A sideways swipe moves between the bar's tabs, the screens following the
                    // finger (reduced motion: a flick moves to the next one with no motion).
                    // Lists with swipe actions, carousels and the like win the gesture arena first,
                    // so they keep working.
                    // The tabs know where the body splits into two panes (none on a phone): the
                    // body is the window less the rail. Its width is read from the window: under
                    // a page that covers the shell this builds for a new window before the
                    // shell is laid out again.
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final window = MediaQuery.sizeOf(context);
                        final direction = Directionality.of(context);
                        final body = Rect.fromLTWH(railRight ? 0 : railRoom, 0, window.width - railRoom, math.min(box.maxHeight, window.height));
                        final split = PaneSplit.forBody(body: body, window: window, features: MediaQuery.displayFeaturesOf(context), direction: direction);
                        _twoPanes = split != null;
                        return PaneSplitScope(
                          body: body,
                          split: split,
                          child: PhoneTabs(
                            selected: tab.index,
                            onSelect: _goTab,
                            children: [
                              // Home is where the notices that stay are.
                              NoticeHome(active: tab == ShellTab.home, child: HomeTab(onRefresh: _refresh, onScan: _scan)),
                              // A tab's lanes show a passing card only while it is the tab on show.
                              // With two panes a row's page opens beside its list.
                              NoticeLanes(
                                active: tab == ShellTab.activity,
                                child: ListDetail(
                                  key: _details[ShellTab.activity],
                                  list: const HistoryScreen(),
                                  placeholder: KitEmptyState(icon: KitIcons.activity, title: l.paneActivityEmpty),
                                ),
                              ),
                              NoticeLanes(
                                active: tab == ShellTab.contacts,
                                child: ListDetail(
                                  key: _details[ShellTab.contacts],
                                  list: const ContactsScreen(),
                                  placeholder: KitEmptyState(icon: KitIcons.contacts, title: l.paneContactsEmpty),
                                ),
                              ),
                              NoticeLanes(
                                active: tab == ShellTab.settings,
                                child: ListDetail(
                                  key: _details[ShellTab.settings],
                                  list: const SettingsScreen(),
                                  placeholder: KitEmptyState(icon: KitIcons.settings, title: l.paneSettingsEmpty),
                                ),
                              ),
                            ],
                            flat: (screen) => GestureDetector(
                              behavior: HitTestBehavior.translucent,
                              onHorizontalDragEnd: (d) {
                                final v = d.primaryVelocity ?? 0;
                                if (v.abs() < 300) return;
                                final next = tab.index + (v < 0 ? 1 : -1);
                                if (next >= 0 && next < ShellTab.values.length) _goTab(next);
                              },
                              child: screen,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The connection at the rail's foot: what Home's pill says, and the way to the same sheet.
class _RailStatus extends ConsumerWidget {
  const _RailStatus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final status = watchWalletStatus(ref);
    final mode = ref.watch(networkModeProvider);
    final state = watchNetHealth(ref, mode, status);
    return KitRailStatus(
      ready: state == HomeConnection.ready || state == HomeConnection.paused,
          connecting: state == HomeConnection.connecting,
      label: netHealthLabel(l, state, status),
      modeMark: netModeMark(mode),
      modeName: mode == NetworkMode.standard ? null : networkModeName(l, mode),
      showState: state != HomeConnection.paused,
      onTap: () => showConnectionsSheet(context),
      semanticsId: TrustIds.homeStatus,
    );
  }
}

/// Home of a wallet just made with one tap, with its first-receive page over it.
void openNewWallet(BuildContext context) {
  final navigator = Navigator.of(context);
  goHome(context);
  navigator.push(
    PhoneModalRoute<void>(builder: (_) => const ShellFlowRoute(flow: ShellFlow.receive, newWallet: true)),
  );
}

/// The first payment's page, from the list: the sender and the message when there are any.
/// Close leaves Home with nothing over it; View payment opens the payment on it.
class _FirstPaymentPage extends ConsumerWidget {
  const _FirstPaymentPage({required this.txKey});

  final String txKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tx = ref.watch(homeProvider.select((h) => h.value?.transactions.where((t) => t.key == txKey).firstOrNull));
    final hidden = amountDisplay(ref).hidden;
    // The page writes the unit itself.
    final amount = switch (tx) {
      null => '',
      _ when hidden => hiddenAmount,
      _ => epicFor(context.l10n, txAmount(tx).amount, signed: true, unit: false),
    };
    NavigatorState toHome() {
      final navigator = Navigator.of(context);
      ref.read(shellTabProvider.notifier).go(ShellTab.home);
      popToShell(navigator);
      return navigator;
    }

    return PaymentMomentPage(
      amount: amount,
      title: tx == null
          ? context.l10n.paymentReceiving
          : arrivalTitle(context.l10n, tx, tipHeight(ref), target: confirmationsTargetOf(ref)),
      from: tx == null ? null : txPartyShown(ref, tx, name: txPartyName(ref, tx)),
      // Written by the sender: not with the amounts hidden (it may name one).
      message: tx == null || hidden ? null : messageBy(tx.messages, SlateRole.sender),
      onView: () => toHome().push(MaterialPageRoute<void>(builder: (_) => ArrivalDetails(txKey: txKey))),
      onClose: toHome,
    );
  }
}

/// Send or Receive as a full-screen route over the tab bar: a close button, the balance header
/// and today's screen. A finished payment closes the route. The Android back takes Send's own
/// steps back first.
///
/// Receive is the first-receive page while a wallet made with one tap has nothing yet.
class ShellFlowRoute extends ConsumerStatefulWidget {
  const ShellFlowRoute({super.key, required this.flow, this.newWallet = false});

  final ShellFlow flow;

  /// The wallet was just made: the first-receive page, before anything is read.
  final bool newWallet;

  @override
  ConsumerState<ShellFlowRoute> createState() => _ShellFlowRouteState();
}

class _ShellFlowRouteState extends ConsumerState<ShellFlowRoute> {
  final _sendBack = SendBack();

  /// Decided as the route opens: a payment that arrives does not swap the page under the user.
  late final bool _first = widget.newWallet || _waitsForFirst();

  bool _waitsForFirst() {
    if (widget.flow != ShellFlow.receive || ref.read(phoneTourProvider).open) return false;
    if (ref.read(firstPaymentWaitProvider).value != true) return false;
    return firstPaymentOf(ref.read(homeProvider).value?.transactions ?? const []) == null;
  }

  @override
  void initState() {
    super.initState();
    _first;
  }

  /// A payment is done: the route closes, and the next Send starts with a fresh form.
  void _done() {
    ref.read(sendRecipientProvider.notifier).clear();
    if (mounted) Navigator.of(context).pop();
  }

  /// The sent page left by itself: the next Send starts with a fresh form, and the shell opens
  /// the payment under Activity (it closes this route).
  void _toPayment(String txKey) {
    ref.read(sendRecipientProvider.notifier).clear();
    ref.read(shellPaymentProvider.notifier).open(txKey);
  }

  @override
  Widget build(BuildContext context) {
    final send = widget.flow == ShellFlow.send;
    final touring = ref.watch(phoneTourProvider.select((s) => s.open));
    return PopScope(
      canPop: !send && !touring,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // The tour opened this route: Back is its step back, not the route's own.
        if (touring) {
          final tour = ref.read(phoneTourProvider.notifier);
          (tour.back ?? tour.close)();
          return;
        }
        if (_sendBack.stepBack()) return;
        Navigator.of(context).pop();
      },
      child: _Backdrop(
        // Receive is the page the frames draw: its own header (close, title, help), no balance
        // bar. Send draws its own header per step (close on Who, back later), as the frames do,
        // and keeps its own insets: the review's sheet runs to the screen's edge.
        child: send
            ? SlotScaffold(body: SendView(onDone: _done, back: _sendBack, onPayment: _toPayment))
            : _first
            ? const FirstReceiveScreen()
            : const ReceiveScreen(),
      ),
    );
  }
}

/// The lit backdrop behind the shell. While the node syncs its light breathes slowly; with
/// reduced motion it does not.
class _Backdrop extends ConsumerWidget {
  const _Backdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => KitGround(
    breathing: watchWalletStatus(ref).node.state == NodeState.syncing,
    child: child,
  );
}


/// The notice tag of the update's cards (the version that passes once, a failure).
const String updateNoticeTag = 'update';

/// The cards of an update; the line that stays is Home's slot ([UpdateSlotItem]).
///
/// - available: one card ("Version X is available.", Install) the first time a version is
///   known, once per version, also across restarts ([UpdateNotifier.dismissNotice] keeps it).
///   None while the wallet is [empty]; the slot's line has it after that;
/// - failed: an error card (Try again); the slot's line says it too;
/// - up to date after a check from Settings: the quiet line;
/// - permission, download and install: no card, the slot's line updates in place;
/// - idle: the card goes; checking says nothing.
void showUpdateNotice(
  AppLocalizations l,
  UpdateState state,
  NoticeNotifier notices,
  UpdateNotifier updater, {
  bool empty = false,
}) {
  final update = state.update;
  final version = update?.versionName ?? '';
  switch (state.phase) {
    case UpdatePhase.idle:
      notices.dismissTag(updateNoticeTag);
    case UpdatePhase.checking || UpdatePhase.needsPermission || UpdatePhase.downloading || UpdatePhase.installing:
      break;
    case UpdatePhase.upToDate:
      final text = state.text;
      notices.show(text == null ? l.updateUpToDate : text(l), level: text == null ? NoticeLevel.success : NoticeLevel.info, tag: updateNoticeTag);
    case UpdatePhase.available:
      if (empty || updater.noticeDismissed(version)) return;
      notices.show(
        state.text?.call(l) ?? l.updateAvailable(version),
        level: NoticeLevel.info,
        action: NoticeAction(l.updateInstallButton, updater.install),
        tag: updateNoticeTag,
        event: true,
      );
      // Passed once: from now on the slot's line has it.
      unawaited(updater.dismissNotice(version));
    case UpdatePhase.failed:
      notices.show(
        state.text?.call(l) ?? l.updateFailed,
        level: NoticeLevel.error,
        action: NoticeAction(l.updateTryAgain, update == null ? updater.check : updater.install),
        tag: updateNoticeTag,
        event: true,
      );
  }
}

