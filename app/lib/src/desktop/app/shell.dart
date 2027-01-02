// SPDX-License-Identifier: Apache-2.0
import '../../app_info.dart';
import '../../boosts.dart' show PollDriver, Poller;
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind, kBackMouseButton, kForwardMouseButton;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../pairing_text.dart' show InviteSource;
import '../../price.dart' show priceStateOfProvider;
import '../../settings.dart' show clockProvider;
import '../../settings_file/host_settings.dart' show appConfig;
import '../../stale_open.dart';
import '../desk_l10n.dart';
import '../data/desk_update.dart' show deskAppVersion, deskUpdateAutoProvider, deskUpdateProvider;
import '../../ui/notices.dart' show NoticeLevel, arrivalNotice, arrivalNoticeTag, noticeProvider;
import '../../wallet/wallet_notice.dart' show NoticeCertainty, NoticeTone, WalletNoticeKind, noticeTone;
import '../../log.dart' show logError;
import '../../notice_digest.dart' show DigestPlace, HeldNotice, NoticeDigest, raiseNotice;
import '../../notice_digest_text.dart';
import '../../ui/pairing/pairing_notices.dart' show heldKindOf, pairingEventOnScreen, pairingNoticeOf;
import '../../models.dart' show PairingEvent, PairingEventKind, PairingRecord;
import '../data/devices_state.dart' show deskDeviceServiceProvider;
import '../data/listing_wind_down_state.dart' show deskListingWindDownProvider;
import '../../devices/device_service.dart' show DeviceSyncTrigger;
import '../data/pairing_state.dart' show deskPairingsProvider, deskPairingCall, deskInvoicesShownProvider, deskKeysBackProvider, deskNoticeDigestsProvider, deskPairingApiProvider, deskPairingEventsProvider, deskPairsProvider;
import '../data/invoice_state.dart' show InvoiceNotice, InvoiceNoticeKind, deskInvoiceBadgeProvider, deskInvoiceNoticesProvider;
import '../data/invoices.dart' show cleanInvoiceText, invoiceLineMaxChars;
import '../screens/invoices/proto_panel.dart' show ProtoButton;
import '../screens/pairing/pair_screens.dart' show deskOpenPairingText, showDeskCheckWords;
import '../screens/pairing/relay_move_dialog.dart' show deskAskRelayMove;
import '../../relay_moves.dart' show relayMoveToAsk;
import '../../ui/invite_link_gate.dart';
import '../../scan/incoming_link.dart' show incomingLinkProvider, linkBusyProvider;
import '../../scan/scan_checks.dart' show CodeOrigin;
import '../../checkout_request.dart' show looksLikeInvoiceLink;
import '../screens/in_person/in_person_entry.dart' show openDeskInvoiceLink;
import '../../signin/signin_link.dart' show parseSignInLink;
import '../screens/signin/signin_dialog.dart' show openDeskSignIn;
import '../screens/transfer/send_screen.dart' show SendArgs;
import '../../ui/pairing/invite_links.dart';
import '../data/desk_errors.dart' show deskErrorText;
import '../data/node_fit_facts.dart' show NodeFitFacts, nodeFitFactsProvider;
import '../screens/settings/history_conflicts.dart' show showHistoryConflicts;
import '../screens/settings/settings_advanced.dart' show advancedHas, AdvancedFeature;
import '../screens/settings/settings_frame.dart' show SettingsColumn, settingsTakeover;
import '../screens/wallet/home_field.dart' show openHomeField;
import '../screens/settings/search/search_slot.dart' show SettingsSearchKeys, settingsQueryProvider;
import '../screens/settings/search/settings_sections.dart' show settingsFallback, setViewProvider;
import '../widgets/kit.dart';
import 'desk_app.dart' show deskNavigatorKey;
import 'desk_failover.dart';
import 'service_rows.dart';
import 'screens.dart';
import 'close_guard.dart';
import 'desk_window.dart' show deskWindowProvider;
import 'mock_shots.dart' show mockLaneLog;
import 'payment_outcome.dart' show deskPaymentOutcomeProvider;
import 'system_notice.dart';
import 'last_session_offer.dart';
import 'old_app_offer.dart';
import 'status_bar.dart' show DeskStatusBar;
import 'title_bar.dart' show showDeskShortcuts;
import 'tour.dart';

export 'service_rows.dart' show ServiceRows;

/// The app version About, the title bar's tooltip and the support report show, with the
/// build's commit.
final String deskVersion = withBuildId(deskAppVersion);


/// "Ctrl+L", or "⌘L" on macOS.
String deskKeys(String key) => defaultTargetPlatform == TargetPlatform.macOS ? '⌘$key' : 'Ctrl+$key';

/// The window title of each in-app place: `<page> · BT Wallet`.
String deskPageTitle(AppLocalizations l, DeskRoute r) {
  final page = switch (r.section) {
    DeskSection.receive => switch (r) {
      DeskRoute.importTx => l.deskShellTitleImportTx,
      DeskRoute.finalize => l.deskShellTitleFinalizeTx,
      _ => l.deskShellNavReceive,
    },
    final s? => deskNavLabel(l, s),
    null => '',
  };
  return page.isEmpty ? appName : '$page · $appName';
}

/// The frame of every in-app page. The tabs are in the title bar (title_bar.dart), so the page
/// has the window's width, with the status bar at its foot; a Settings page gets the Settings
/// column beside it ([settingsTakeover]). Below [Bp.phone] the frame is a top bar with the
/// statuses and a bottom bar with the places.
/// Ctrl+L locks, Ctrl+Q quits (⌘ on macOS). The tour opens over it.
class DeskShell extends ConsumerStatefulWidget {
  const DeskShell({super.key, required this.at});

  final DeskLocation at;

  @override
  ConsumerState<DeskShell> createState() => _DeskShellState();
}

class _DeskShellState extends ConsumerState<DeskShell> {
  Timer? _ownAsk;
  Timer? _behindAsk;

  /// The tick of the listings an earlier version made (`listing_wind_down.dart`): their drains,
  /// every `epicbox.collect_every_s` (LEPIC reads the mailboxes on its own). Nothing once they
  /// are ended.
  PollDriver? _listings;

  Timer? _linkRetry;

  /// The place a notice opened while a dialog was open ([_goWhenFree]).
  Timer? _noticeRetry;

  /// Adds the open time to the local count the node's fit check reads (this computer only).
  Timer? _openCount;

  /// A payment code a browser opened as a link: Send opens with it, read as
  /// a paste from a link; a checkout request opens its review. Over a dialog or the tour it waits, so nothing in progress is closed.
  void _openLink() {
    _linkRetry?.cancel();
    _linkRetry = null;
    if (!mounted || ref.read(linkBusyProvider) || ref.read(incomingLinkProvider) == null) return;
    if (deskNavHeld(ref)) {
      _linkRetry = Timer(const Duration(seconds: 2), _openLink);
      return;
    }
    final link = ref.read(incomingLinkProvider.notifier).take();
    if (link == null) return;
    // A site's sign-in request opens its dialog over the current screen.
    if (parseSignInLink(link.text) case final signIn?) {
      unawaited(openDeskSignIn(context, signIn));
      return;
    }
    // A shop's checkout request opens its own review over the current screen (ADR 0068).
    if (looksLikeInvoiceLink(link.text)) {
      unawaited(openDeskInvoiceLink(context, link.text));
      return;
    }
    ref.read(deskNavProvider.notifier).go(DeskRoute.send, SendArgs(code: link.text, codeOrigin: CodeOrigin.link));
  }

  /// Every mailbox now, then the old listings, for an open or a resume.
  Future<void> _open() async {
    final api = ref.read(deskPairingApiProvider);
    if (api.supported) await api.deliveryWake(open: true);
    await ref.read(deskListingWindDownProvider)?.run();
  }

  /// An incoming pair invite (a tapped link, a scheme open): the confirm dialog, never a
  /// pairing by itself.
  Future<void> _pairInvite(BuildContext _, InviteLink link) async {
    if (!mounted) return;
    // A core without pairing: says so, never the pairing calls (as the phone's sheet).
    if (!ref.read(deskPairingApiProvider).supported) {
      showEToast(context, context.l10n.scanPairingUnavailable, tone: ETone.warn);
      return;
    }
    await deskOpenPairingText(context, ref, link.invite, source: InviteSource.opened);
  }

  @override
  void initState() {
    super.initState();
    registerInviteHandler(InviteKind.pair, _pairInvite);
    // The user's own node is asked every 15 s (failover's way back, the syncing offer); the
    // timer lives with the shell, not in the provider, so a test's container keeps none.
    _ownAsk = Timer.periodic(ownAskBackEvery, (_) {
      if (mounted) unawaited(ref.read(deskFailoverWatchProvider.notifier).askOwn());
    });
    _behindAsk = Timer.periodic(behindAskEvery, (_) {
      if (mounted) unawaited(ref.read(deskFailoverWatchProvider.notifier).askBehind());
    });
    HardwareKeyboard.instance.addHandler(_onKey);
    ref.read(deskSystemNotifierProvider).onTap = _systemNoticeTapped;
    // The shell shows once the wallet is unlocked: every mailbox, then the tick.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ensureDeskNoticeHost(context);
      if (mounted) _open().ignore();
      // A link that came before the unlock.
      if (mounted) _openLink();
      // After unlock, once: the last session froze or crashed, its log can be sent.
      if (mounted) unawaited(offerDeskLastSessionReport(context, ref));
      // macOS: the app from before the rename is still installed; offer to move it to the Bin.
      if (mounted) unawaited(offerDeskOldAppRemoval(context, ref));
      // A wallet not opened for a while says so, once per open.
      final stale = mounted ? ref.read(staleOpenShownProvider.notifier).take(ref.read(clockProvider)()) : null;
      if (stale != null && mounted) {
        showEToast(context, context.l10n.contactsStaleOpened(stale), tone: ETone.info, event: true);
        // The check runs in the background; a contact it gets no answer from shows "Not answering".
        unawaited(deskPairingCall(ref, (api) => api.checkContacts()).then<void>((_) {}, onError: (Object _) {}));
      }
    });
    final boosts = ref.read(deskApiProvider).boosts;
    if (boosts != null) {
      _listings = PollDriver(
        boosts,
        Poller.relays,
        base: Duration(seconds: appConfig.number('epicbox.collect_every_s')),
        tick: () async {
          // Locked: the tick reads nothing.
          if (ref.read(deskProvider).account != null) await ref.read(deskListingWindDownProvider)?.run();
          return true;
        },
      )..start();
    }
    _openCount = Timer.periodic(NodeFitFacts.tick, (_) {
      if (mounted) unawaited(ref.read(nodeFitFactsProvider).addOpen(NodeFitFacts.tick).catchError((Object _) {}));
    });
    // The tour, offered after the unlock until it is answered (tour.dart).
    if (deskTourAuto) unawaited(offerDeskTour(context));
    // A domain-backed contact's relay move not shown yet: asked once, as a dialog.
    ref.listenManual(deskPairingsProvider, (_, next) {
      final records = next.value;
      if (records == null || !mounted) return;
      final move = relayMoveToAsk(records);
      if (move != null) unawaited(_askMove(move));
    }, fireImmediately: true);
    // Update checks from the first unlock on, for the rest of the run (once).
    if (ref.read(deskUpdateAutoProvider)) ref.read(deskUpdateProvider.notifier).schedule();
    // The clipboard is never read here: a pairing link is pasted on the Pair page by a press.
    _focus = AppLifecycleListener(
      onResume: () {
        // First, so no request below goes out on a node connection the system cut: kept-open ones
        // are dropped, and a node still not answering is asked again at once.
        ref.read(deskFailoverWatchProvider.notifier).resumed();
        // The window came back to the front: the other devices are read at once.
        unawaited(ref.read(deskDeviceServiceProvider)?.sync(DeviceSyncTrigger.resume));
        unawaited(ref.read(deskListingWindDownProvider)?.run());
        // The mailboxes too, as the phone does on resume (the shell exists only unlocked; the
        // read stays off in Node only, Kill switch and with Epicbox off).
        if (mounted) _open().ignore();
        // The price's state is read off the clock again: a sleep stops its timer.
        ref.invalidate(priceStateOfProvider);
      },
    );
  }

  AppLifecycleListener? _focus;

  /// The hidden Settings place last answered with a fallback toast (once per place).
  DeskLocation? _fellBack;

  /// Around the Settings takeover: Esc bubbles up to it from the page and the column.
  final _settingsFocus = FocusNode(debugLabel: 'settings takeover', skipTraversal: true);

  /// Esc in Settings goes back to the wallet page it came from: not while a text field or a
  /// menu has it (those take Esc first and stop it), a dialog or the tour is open, a search
  /// is typed (Esc clears it first), or a notice is on show (Esc closes that first).
  bool _onSettingsEsc(KeyEvent e) {
    if (e is! KeyDownEvent || e.logicalKey != LogicalKeyboardKey.escape || !mounted) return false;
    final hw = HardwareKeyboard.instance;
    if (hw.isShiftPressed || hw.isControlPressed || hw.isMetaPressed || hw.isAltPressed) return false;
    if (ref.read(deskNavProvider).route.section != DeskSection.settings) return false;
    if (ref.read(noticeProvider.notifier).hasClosable) return false;
    if (deskTextFocused() || deskNavHeld(ref) || ref.read(settingsQueryProvider).trim().isNotEmpty) return false;
    ref.read(deskNavProvider.notifier).leaveSettings();
    return true;
  }

  /// A widget outside Settings has the focus (an open menu in the title bar): Esc is its own.
  bool _focusElsewhere() {
    final f = FocusManager.instance.primaryFocus;
    return f != null && f is! FocusScopeNode;
  }

  /// Ctrl+L / ⌘L locks, Ctrl+Q / ⌘Q quits, wherever the focus is (6.1.6 app menu). Esc in
  /// Settings when nothing in it has the focus (the focus tree would not see the key).
  bool _onKey(KeyEvent e) {
    if (e is! KeyDownEvent || !mounted) return false;
    if (_onQuestion(e)) return true;
    if (e.logicalKey == LogicalKeyboardKey.escape) {
      final inside = _settingsFocus.hasFocus;
      return !inside && !_focusElsewhere() && deskOpenMenus.value == 0 && _onSettingsEsc(e);
    }
    final hw = HardwareKeyboard.instance;
    if (!(hw.isControlPressed || hw.isMetaPressed) || hw.isShiftPressed || hw.isAltPressed) return false;
    if (e.logicalKey == LogicalKeyboardKey.keyL) {
      unawaited(lockOrTell(ref));
      return true;
    }
    if (e.logicalKey == LogicalKeyboardKey.keyQ) {
      unawaited(deskClose(ref));
      return true;
    }
    // Ctrl+K from a wallet page: Home's field, focused (a name, an amount, an address or a
    // code). Inside Settings the search's own keys take it.
    if (e.logicalKey == LogicalKeyboardKey.keyK && ref.read(deskNavProvider).route.section != DeskSection.settings && !deskNavHeld(ref)) {
      openHomeField(ref);
      return true;
    }
    return false;
  }

  /// ? outside a text field lists the keyboard shortcuts.
  bool _onQuestion(KeyEvent e) {
    if (e.character != '?') return false;
    final hw = HardwareKeyboard.instance;
    if (hw.isControlPressed || hw.isMetaPressed || hw.isAltPressed || deskTextFocused() || ref.read(deskTourProvider).open) return false;
    unawaited(showDeskShortcuts());
    return true;
  }

  bool _askingOld = false;

  Future<void> _askOldHistory(List<ImportConflict> conflicts) async {
    if (_askingOld) return;
    _askingOld = true;
    try {
      final choices = await showHistoryConflicts(context, conflicts, oldWallet: true);
      if (!mounted) return;
      await ref.read(deskProvider.notifier).resolveOldHistory(choices);
    } on Object catch (e) {
      if (mounted) showEToast(context, deskErrorText(e, context.l10n), tone: ETone.warn);
    } finally {
      _askingOld = false;
    }
  }

  bool _askingMove = false;

  Future<void> _askMove(PairingRecord p) async {
    if (_askingMove) return;
    _askingMove = true;
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) await deskAskRelayMove(context, ref, p);
    } on Object catch (e) {
      if (mounted) showEToast(context, deskErrorText(e, context.l10n), tone: ETone.warn);
    } finally {
      _askingMove = false;
    }
  }

  @override
  void dispose() {
    unregisterInviteHandler(InviteKind.pair, _pairInvite);
    HardwareKeyboard.instance.removeHandler(_onKey);
    _ownAsk?.cancel();
    _behindAsk?.cancel();
    _noticeRetry?.cancel();
    _linkRetry?.cancel();
    _listings?.stop();
    _openCount?.cancel();
    _focus?.dispose();
    _settingsFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    _listen(context);
    final shown = _shownAt(context, widget.at);
    // A link opened over Send starts a new Send (its SendArgs is the key), as from any other page.
    // Otherwise the key stays a ValueKey<DeskRoute>: ValueKey equality compares the type too.
    final linked = shown.route == DeskRoute.send && shown.arg is SendArgs && (shown.arg as SendArgs).code != null;
    final page = KeyedSubtree(key: linked ? ValueKey<SendArgs>(shown.arg! as SendArgs) : ValueKey<DeskRoute>(shown.route), child: deskScreen(shown));
    // The page's text is selectable and copyable (selectable.dart); the bars are not.
    // The light backdrop sits under the page and stays put while the page scrolls.
    final main = Material(
      color: c.bg,
      child: DeskBackdrop(child: DeskSelectable(child: page)),
    );
    final tour = ref.watch(deskTourProvider.select((t) => t.open));
    final tourStart = ref.watch(deskTourProvider.select((t) => t.start));
    final frame = _frame(context, shown, main);
    // Invites a browser opened (pairing, device link) go to their feature's confirm dialog.
    return InviteLinkGate(
      onUnreadable: (context) => showEToast(context, context.l10n.inviteLinkUnreadable, tone: ETone.warn),
      onNoHandler: (context, kind) => showEToast(context, inviteNoHandlerText(context.l10n, kind), tone: ETone.info),
      child: Title(
        title: deskPageTitle(context.l10n, shown.route),
        color: c.accent,
        child: Stack(
          children: [
            Positioned.fill(child: ExcludeFocus(excluding: tour, child: frame)),
            if (tour) Positioned.fill(child: DeskTourOverlay(key: ValueKey(tourStart), startAt: tourStart)),
            // The clickable prototype (any build on the mock wallet): plays the other side of invoices.
            if (!tour) const ProtoButton(),
          ],
        ),
      ),
    );
  }

  bool get _inFront {
    final window = ref.read(deskWindowProvider);
    return window.state.value.focused && window.visible.value;
  }

  /// Whether news also goes to the system's notifications.
  bool get _toSystem => !_inFront && ref.read(deskProvider).settings.systemNotices;

  /// The payload of an invoice's system notification, before its slate id; a payment's is its id.
  static const _invoicePayload = 'invoice:'; // l10n-ok: a notification payload

  /// A click on a system notification: the window comes forward, the payment or invoice opens.
  void _systemNoticeTapped(String? payload) {
    mockLaneLog('system notice tapped, payload $payload'); // l10n-ok: test lane log
    if (!mounted) return;
    unawaited(ref.read(deskWindowProvider).show());
    if (payload != null && payload.startsWith(_invoicePayload)) return _openInvoice(payload.substring(_invoicePayload.length));
    _openIncoming(int.tryParse(payload ?? ''));
  }

  void _openInvoice(String slateId) => _goWhenFree(DeskRoute.invoiceReview, slateId);

  /// A contact's invoice: the phone's sentence with View, and the system's notification while the
  /// window is not in front. With amounts hidden it names the sender only.
  void _invoiceNotice(PairingEvent e, String text) {
    final l = context.l10n;
    final slateId = e.slateId ?? '';
    final hidden = ref.read(deskProvider).settings.hideAmounts || e.amount == null;
    showEToast(
      context,
      hidden ? e.name : text,
      text: hidden ? l.invoiceNoticeReceived : null,
      tone: ETone.info,
      event: true,
      // Its own notice: two invoices with the same words do not fold into one View.
      tag: 'invoice-received:$slateId',
      action: (label: l.homeNoticeView, run: () => _openInvoice(slateId)),
    );
    if (!_toSystem) return;
    unawaited(
      ref.read(deskSystemNotifierProvider).show(title: l.invoiceNoticeReceived, body: hidden ? e.name : text, payload: '$_invoicePayload$slateId', openLabel: l.deskSysNoticeOpen),
    );
  }

  void _openIncoming(int? txId) => _goWhenFree(DeskRoute.activity, txId);

  /// A place a notice opens. Over a dialog or the tour it waits, as a link does ([_openLink]):
  /// the page under a payment's review is the one that says how the payment ended.
  void _goWhenFree(DeskRoute route, Object? arg) {
    _noticeRetry?.cancel();
    _noticeRetry = null;
    if (!mounted) return;
    if (deskNavHeld(ref)) {
      _noticeRetry = Timer(const Duration(seconds: 2), () => _goWhenFree(route, arg));
      return;
    }
    ref.read(deskNavProvider.notifier).go(route, arg);
  }

  /// The notice of a payment that arrived: the phone's sentence, the amount in the data face,
  /// with View. It stays in Home's slot until closed, as on the phone; raised on another page
  /// it also passes once as a card there.
  Future<void> _incomingNotice(BuildContext context, IncomingPayment p) async {
    final l = context.l10n;
    // The list in state is reloaded after the event: ask the wallet for the payment itself, so the
    // sender is named as on the phone. Worded without it when the wallet cannot say.
    Tx? tx;
    try {
      tx = (await ref.read(deskApiProvider).transactions()).where((t) => (p.slateId != null && t.slateId == p.slateId) || (p.txId != null && t.id == p.txId)).firstOrNull;
    } on Object {
      tx = null;
    }
    if (!mounted || !context.mounted || (tx?.toSelf ?? false)) return;
    final s = ref.read(deskProvider);
    // No contact: the address, short, as on its row.
    final sender = tx?.counterparty?.trim() ?? '';
    final name = tx?.contactName ?? (sender.isEmpty ? null : shortAddress(sender, compact: true));
    final amount = p.amount ?? tx?.amount;
    final shown = s.settings.hideAmounts || amount == null ? null : formatEpicL(l, amount);
    // Received only where Activity says so; until then it can still be cancelled.
    final arrived = tx?.state == TxState.confirmed;
    final text = arrivalNotice(l, amount: shown, from: name, arrived: arrived);
    final txId = p.txId ?? tx?.id;
    // Its own notice: two payments with the same words do not fold into one View.
    final slate = p.slateId ?? tx?.slateId ?? '';
    final payment = slate.isNotEmpty ? slate : txId?.toString();
    showEToast(
      context,
      text,
      tone: ETone.ok,
      amount: shown,
      event: true,
      persistent: true,
      announce: true,
      tag: payment == null ? null : arrivalNoticeTag(payment, arrived: arrived),
      action: (label: l.homeNoticeView, run: () => _openIncoming(txId)),
    );
    mockLaneLog('payment notice: in front $_inFront, system notices ${s.settings.systemNotices}'); // l10n-ok: test lane log
    if (_toSystem) {
      final title = arrived ? l.deskSysNoticeTitle : l.paymentReceiving;
      unawaited(ref.read(deskSystemNotifierProvider).show(title: title, body: text, payload: '${txId ?? ''}', openLabel: l.deskSysNoticeOpen));
    }
  }

  /// What the shell listens to while it shows: links, invoice and pairing news, digests, the
  /// device service, failover, contacts' keys and the old wallet's history.
  void _listen(BuildContext context) {
    ref.listen(incomingLinkProvider, (_, link) {
      if (link != null) _openLink();
    });
    // What the wallet learned of invoices by itself, as a toast.
    ref.listen(deskInvoiceNoticesProvider, (_, next) {
      final n = next.value;
      if (n != null && mounted) _invoiceToast(context, n);
    });
    // A payment that arrived: a notice with View, and the system's own notification
    // while the window is not in front.
    ref.listen(deskIncomingProvider, (_, next) {
      final p = next.value;
      if (p != null && !next.isLoading && mounted) unawaited(_incomingNotice(context, p));
    });
    // A payment that was on its way got into a block, or was cancelled, since the last load: its
    // notice goes.
    ref.listen(deskProvider.select((s) => s.txs), (before, txs) {
      if (txs == null) return;
      bool over(List<Tx>? list, String id) =>
          list?.any(
            (t) => (t.slateId == id || '${t.id}' == id) && (t.confirmations > 0 || t.state == TxState.confirmed || t.state == TxState.cancelled),
          ) ??
          false;
      ref.read(noticeProvider.notifier).dismissArrived((id) => over(txs, id) && !over(before, id));
    });
    // What the pairing engine found (RFC 10.4), as a toast; the screens that wait open the
    // words check themselves, Pending invites keeps the rest.
    ref.listen(deskPairingEventsProvider, (_, next) {
      final e = next.value;
      // Reloading keeps the last value: each event is told once.
      if (e == null || next.isLoading) return;
      // A mailbox payment's answer was finalized: Activity shows it posted.
      if (e.kind == PairingEventKind.paymentFinalized) unawaited(ref.read(deskProvider.notifier).refresh());
      final n = pairingNoticeOf(context.l10n, e);
      if (n == null || !mounted || pairingEventOnScreen(e)) return;
      final id = e.pairingId;
      // An answer to an invite, on any screen: the toast opens the words check.
      final check = (e.kind == PairingEventKind.replied || e.kind == PairingEventKind.confirmed) && id != null
          ? (label: context.l10n.noticeCheckWords, run: () => unawaited(showDeskCheckWords(context, ref, id)))
          : null;
      final invoice = e.kind == PairingEventKind.invoiceFromContact;
      void toast() {
        if (!mounted) return;
        if (invoice) return _invoiceNotice(e, n.text);
        showEToast(
          context,
          n.text,
          tone: switch (n.level) {
            NoticeLevel.success => ETone.ok,
            NoticeLevel.info => ETone.info,
            NoticeLevel.warning => ETone.warn,
            NoticeLevel.error => ETone.risk,
          },
          action: check,
          event: true,
        );
      }
      final held = heldKindOf(e.kind);
      if (held == null) return toast();
      raiseNotice(
        ref.read(deskApiProvider).messageChecks?.notices,
        HeldNotice(
          held,
          slateId: e.slateId,
          named: true,
          show: toast,
          // Behind other windows each invoice of a run is told by itself: the digest has no sender.
          apart: invoice ? () async => mounted && _toSystem : null,
        ),
      );
    });
    // The result of a run with several notices. Reloading keeps the last value: a digest shows
    // once.
    ref.listen(deskNoticeDigestsProvider, (_, next) {
      final digest = next.value;
      if (digest != null && !next.isLoading && mounted) _digestToast(context, digest, _goWhenFree);
    });
    // Linked devices: the service lives while the shell is up (it reads the channel every 5 s,
    // minimized too).
    ref.watch(deskDeviceServiceProvider);
    // Node failover keeps the wallet on a node that answers while the shell shows; the status bar
    // names the node in use, nothing else is said.
    ref.listen(deskFailoverWatchProvider, (_, _) {});
    // A contact whose keys came back docks the notice on its page, whenever that opens.
    ref.listen(deskKeysBackProvider, (_, _) {});
    // The old wallet's history differs from details the user typed: the same per-field
    // "Details differ" choice as a history backup, Mine until they say otherwise.
    ref.listen(deskProvider.select((s) => s.oldHistory), (_, next) {
      if (next.isNotEmpty && mounted) unawaited(_askOldHistory(next));
    });
  }

  /// The place to show for [at].
  DeskLocation _shownAt(BuildContext context, DeskLocation at) {
    // A place of a part switched off (Outputs, Pairing, Invoices) reads as Home, or as the
    // Settings landing for a Settings page. A Settings page a switch hides falls back to the
    // first entry of its group, with a toast that says what shows it (review 14).
    if (deskRouteShown(ref, at.route)) {
      return at;
    } else if (at.route.section == DeskSection.settings) {
      final back = settingsFallback(context.l10n, ref.watch(setViewProvider), at.route);
      final shown = DeskLocation(deskRouteShown(ref, back.route) ? back.route : deskSettingsHome(ref));
      if (back.notice != null && _fellBack != at) {
        _fellBack = at;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) showEToast(context, back.notice!, tone: ETone.info, event: true);
        });
      }
      return shown;
    } else {
      return const DeskLocation(DeskRoute.overview);
    }
  }

  /// The window around [main]: the phone frame, Settings with its own column, or the wallet's.
  Widget _frame(BuildContext context, DeskLocation shown, Widget main) {
    final c = context.dc;
    final width = MediaQuery.sizeOf(context).width;
    if (width < Bp.phone) {
      return Scaffold(
        backgroundColor: c.bg,
        body: SafeArea(child: Column(children: [_PhoneTopBar(section: shown.route.section), Expanded(child: FocusTraversalGroup(child: main))])),
        bottomNavigationBar: _PhoneNav(section: shown.route.section),
      );
    } else if (shown.route.section == DeskSection.settings && settingsTakeover(context)) {
      // Settings has a column of its own beside the page. Esc and "← Wallet" go back to the
      // wallet page it came from.
      final nav = ref.read(deskNavProvider.notifier);
      return Scaffold(
        backgroundColor: c.bg,
        // The search's keys first (Esc clears a query), then Esc back to the wallet.
        body: Focus(
          focusNode: _settingsFocus,
          skipTraversal: true,
          onKeyEvent: (_, e) => _onSettingsEsc(e) ? KeyEventResult.handled : KeyEventResult.ignored,
          child: SettingsSearchKeys(
            onLeave: nav.leaveSettings,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FocusTraversalGroup(child: SettingsColumn(route: shown.route)),
                      Expanded(child: FocusTraversalGroup(child: main)),
                    ],
                  ),
                ),
                const DeskStatusBar(),
              ],
            ),
          ),
        ),
      );
    } else {
      // The tabs are in the title bar (title_bar.dart): the page has the window's whole width.
      return Scaffold(
        backgroundColor: c.bg,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [Expanded(child: FocusTraversalGroup(child: main)), const DeskStatusBar()],
        ),
      );
    }
  }
}

/// The desktop toast's tone for a notice's [NoticeTone].
ETone eToneOf(NoticeTone tone) => switch (tone) {
  NoticeTone.neutral => ETone.neutral,
  NoticeTone.warning => ETone.warn,
  NoticeTone.success => ETone.ok,
};

/// A notice about an invoice, in the app's language. None says money came in: each is a report
/// until the chain confirms the payment.
void _invoiceToast(BuildContext context, InvoiceNotice n) {
  final l = context.l10n;
  // The recipient's own words with a declined send (ADR 0072): one plain line, never a link.
  final note = n.kind == InvoiceNoticeKind.sendDeclined ? cleanInvoiceText(n.note, max: invoiceLineMaxChars) : '';
  if (note.isNotEmpty) {
    showEToast(
      context,
      l.deskInvNoticeSendDeclinedTitle,
      text: l.deskInvNoticeSendDeclinedNote(note),
      tone: eToneOf(noticeTone(WalletNoticeKind.paymentDeclined, NoticeCertainty.reported)),
      event: true,
    );
    return;
  }
  final (text, kind) = switch (n.kind) {
    InvoiceNoticeKind.paid => (l.deskInvNoticePaid(n.who, formatEpicL(l, n.amount)), WalletNoticeKind.issuerPaid),
    InvoiceNoticeKind.notPosted => (l.issuerNoticeNotPosted, WalletNoticeKind.issuerPaid),
    InvoiceNoticeKind.declined => (l.deskInvNoticeDeclined(n.who), WalletNoticeKind.issuerDeclined),
    InvoiceNoticeKind.issuedExpired => (l.deskInvNoticeIssuedExpired, WalletNoticeKind.issuerExpired),
    InvoiceNoticeKind.withdrawn => (l.deskInvNoticeWithdrawn(n.who), WalletNoticeKind.invoiceWithdrawn),
    InvoiceNoticeKind.expired => (l.deskInvNoticeExpired, WalletNoticeKind.invoiceExpired),
    InvoiceNoticeKind.unknownPayment => (l.deskInvNoticeUnknownPayment, WalletNoticeKind.unknownInvoicePayment),
    InvoiceNoticeKind.unknownAnswer => (l.deskInvNoticeUnknownAnswer, WalletNoticeKind.unknownSendAnswer),
    InvoiceNoticeKind.unknownRefused => (l.deskInvNoticeUnknownRefused, WalletNoticeKind.unknownAnswerRefused),
    InvoiceNoticeKind.receiveSuperseded => (l.deskInvNoticeReceiveSuperseded, WalletNoticeKind.receiveSuperseded),
    InvoiceNoticeKind.requestOnDevice => (l.devicesForwardedInvoice(n.who), WalletNoticeKind.invoiceOnDevice),
    InvoiceNoticeKind.sendDeclined => (l.deskInvNoticeSendDeclined, WalletNoticeKind.paymentDeclined),
    // Named when the sender is known; a transport that names none gets the plain sentence.
    InvoiceNoticeKind.paymentRefused => (
      n.who.isEmpty ? l.deskInvNoticePaymentRefused : l.deskInvNoticePaymentRefusedFrom(n.who),
      WalletNoticeKind.paymentRefused,
    ),
    InvoiceNoticeKind.paymentRefusedSender => (
      n.who.isEmpty ? l.deskInvNoticePaymentRefusedSender : l.deskInvNoticePaymentRefusedSenderFrom(n.who),
      WalletNoticeKind.paymentRefused,
    ),
  };
  // Every one is a report: its tone comes from the one rule (wallet_notice.dart). Each passes by
  // itself and stays up across pages, as every notice does.
  showEToast(
    context,
    text,
    tone: eToneOf(noticeTone(kind, NoticeCertainty.reported)),
    event: true,
    // One notice per invoice, as on the phone: the same words do not replace another's.
    tag: kind == WalletNoticeKind.issuerPaid ? 'issuer-paid:${n.slateId}' : null,
  );
}

/// A digest as one toast that counts the updates and unfolds into one line per kind, each a
/// way to the place that lists what it counts.
void _digestToast(BuildContext context, NoticeDigest digest, void Function(DeskRoute route, Object? arg) go) {
  final l = context.l10n;
  (DeskRoute, Object?) routeOf(DigestPlace place) => switch (place) {
    DigestPlace.invoices => (DeskRoute.invoices, InvoicesTab.pay),
    DigestPlace.sentInvoices => (DeskRoute.invoices, InvoicesTab.issue),
  };
  showEToast(
    context,
    noticeDigestText(l, digest),
    tone: ETone.info,
    event: true,
    items: [
      for (final item in noticeDigestItems(l, digest))
        (
          label: item.text,
          run: () {
            final (route, arg) = routeOf(item.place);
            go(route, arg);
          },
        ),
    ],
  );
}

/// Back: an open dialog or the tour holds it (Esc closes those); then the screen's inner step
/// ([DeskStepBack]); then the previous place, until Overview.
void deskBack(WidgetRef ref) {
  if (deskNavHeld(ref)) return;
  if (DeskStepBack.tryStepBack()) return;
  ref.read(deskNavProvider.notifier).back();
}

void deskForward(WidgetRef ref) {
  if (deskNavHeld(ref)) return;
  ref.read(deskNavProvider.notifier).forward();
}

/// Whether the place on show stays: a dialog is open (the review of a payment until it ended is
/// one) or the tour is.
bool deskNavHeld(WidgetRef ref) => (deskNavigatorKey.currentState?.canPop() ?? false) || ref.read(deskTourProvider).open;

/// The app-wide Back, Forward and Esc keys, around every screen (bare and in the shell); the
/// rules are in keyboard.dart. Mouse Back/Forward (buttons 8/16), Alt+Left/Right, Backspace
/// outside a text field; Esc first closes a visible tooltip.
class DeskNavKeys extends ConsumerStatefulWidget {
  const DeskNavKeys({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DeskNavKeys> createState() => _DeskNavKeysState();
}

class _DeskNavKeysState extends ConsumerState<DeskNavKeys> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent e) {
    if (e is! KeyDownEvent || !mounted) return false;
    final hw = HardwareKeyboard.instance;
    final key = e.logicalKey;
    // A tooltip is the top-most thing: one Esc closes it, the next one what is under it.
    if (key == LogicalKeyboardKey.escape) return !hw.isShiftPressed && Tooltip.dismissAllToolTips();
    if (hw.isControlPressed || hw.isMetaPressed || hw.isShiftPressed) return false;
    // The keyboard's own Back / Forward keys.
    if (key == LogicalKeyboardKey.browserBack || key == LogicalKeyboardKey.browserForward) {
      if (deskNavHeld(ref)) return false;
      key == LogicalKeyboardKey.browserBack ? deskBack(ref) : deskForward(ref);
      return true;
    }
    if (hw.isAltPressed) {
      if (key != LogicalKeyboardKey.arrowLeft && key != LogicalKeyboardKey.arrowRight) return false;
      // Alt+arrow moves by word in a text field (Option on macOS); a half-typed form stays.
      if (deskTextFocused()) return false;
      if (deskNavHeld(ref)) return false;
      key == LogicalKeyboardKey.arrowLeft ? deskBack(ref) : deskForward(ref);
      return true;
    }
    if (key == LogicalKeyboardKey.backspace && !deskTextFocused() && !deskNavHeld(ref)) {
      deskBack(ref);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (e) {
      if (e.kind != PointerDeviceKind.mouse) return;
      if (e.buttons & kBackMouseButton != 0) deskBack(ref);
      if (e.buttons & kForwardMouseButton != 0) deskForward(ref);
    },
    child: widget.child,
  );
}

/// True while the wallet locks (the lock button spins, Ctrl+L waits).
class DeskLocking extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool v) => state = v;
}

final deskLockingProvider = NotifierProvider<DeskLocking, bool>(DeskLocking.new);

/// Lock: back to the unlock screen, the wallet closed. [then] is Unlock's argument (an
/// `UnlockPick` to have another wallet selected).
Future<void> lockWallet(WidgetRef ref, {Object? then}) async {
  if (deskNoLock) return;
  if (ref.read(deskLockingProvider)) return;
  ref.read(deskLockingProvider.notifier).set(true);
  // A payment under way is never ended by the lock: the lock waits for it.
  final shown = deskNavigatorKey.currentContext;
  if (ref.read(deskApiProvider).busy && shown != null) showEToast(shown, shown.l10n.deskShellLocksAfterSend, tone: ETone.neutral);
  final outcomes = ref.read(deskPaymentOutcomeProvider.notifier);
  var locked = false;
  try {
    await ref.read(deskProvider.notifier).lock();
    locked = true;
  } finally {
    ref.read(deskLockingProvider.notifier).set(false);
    if (!locked) outcomes.lockFailed();
  }
  // A payment the lock waited for, or whose notice is still up: Unlock says how it ended.
  outcomes.locked(() {
    // Nothing of the wallet stays over the unlock screen: open dialogs and the tour go.
    deskNavigatorKey.currentState?.popUntil((r) => r.isFirst);
    ref.read(deskTourProvider.notifier).close();
    ref.read(noticeProvider.notifier).clear();
    ref.read(deskNavProvider.notifier).reset(DeskRoute.unlock, then);
  });
}

/// [lockWallet] where nothing waits for it (Ctrl+L, the lock buttons, the idle lock): a lock
/// that failed is told, and the wallet stays open. Quit calls [lockWallet] and tells it itself.
Future<void> lockOrTell(WidgetRef ref, {Object? then}) async {
  try {
    await lockWallet(ref, then: then);
  } on Object catch (e, st) {
    deskTellFailed((l) => l.deskBarLock, e, st);
  }
}

/// Logs [e] and tells it in a notice titled by [what] did not go through.
void deskTellFailed(String Function(AppLocalizations l) what, Object e, StackTrace st) {
  logError('desk', e, st);
  final shown = deskNavigatorKey.currentContext;
  if (shown == null || !shown.mounted) return;
  final l = shown.l10n;
  showEToast(shown, '${what(l)}: ${l.deskOutNotDoneTitle}', text: deskErrorText(e, l), tone: ETone.warn);
}

class _PhoneTopBar extends ConsumerWidget {
  const _PhoneTopBar({required this.section});

  final DeskSection? section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.dc;
    final locking = ref.watch(deskLockingProvider);
    return Container(
      height: 52.u,
      padding: EdgeInsets.symmetric(horizontal: Sp.x4),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
      child: Row(
        children: [
          // The brand is in the title bar above.
          const Spacer(),
          const ServiceRows(),
          TourTarget(
            id: 'nav-settings',
            child: EIconButton(
              icon: EIcons.settings,
              label: context.l10n.deskShellNavSettings,
              color: section == DeskSection.settings ? c.accentText : null,
              onPressed: () => ref.read(deskNavProvider.notifier).go(deskSettingsHome(ref)),
            ),
          ),
          if (deskNoLock)
            const SizedBox.shrink()
          else if (locking)
            SizedBox.square(dimension: Ctl.sm, child: Center(child: ESpinner(size: Ctl.iconSm)))
          else
            EIconButton(icon: EIcons.lock, label: context.l10n.deskShellLockWallet(deskKeys('L')), onPressed: () => lockOrTell(ref)),
        ],
      ),
    );
  }
}

/// Whether [route] is shown: Outputs needs its switch, the pairing places need Pairing, the
/// invoice places a wallet that takes invoices.
bool deskRouteShown(WidgetRef ref, DeskRoute route) {
  if (route == DeskRoute.outputs) return outputsShown(ref);
  if (route == DeskRoute.invoices || route == DeskRoute.invoiceReview) return invoicesShown(ref);
  return switch (route) {
    DeskRoute.pair => ref.watch(deskPairsProvider),
    DeskRoute.invoiceIssue || DeskRoute.settingsInvoices => ref.watch(deskInvoicesShownProvider),
    _ => true,
  };
}

/// Where Settings opens: Wallet, its first entry.
DeskRoute deskSettingsHome(WidgetRef ref) => DeskRoute.settingsAccount;

/// Advanced › Outputs, or a split or consolidation the node did not take yet (never hide what
/// is in use: its Broadcast again and Cancel live there).
bool outputsShown(WidgetRef ref) =>
    advancedHas(ref, AdvancedFeature.outputs) ||
    (ref.watch(deskProvider).txs?.any((t) => t.notPosted) ?? false);

/// Invoices in the tabs: a wallet that takes them, or an invoice to answer (never hide what is
/// in use).
bool invoicesShown(WidgetRef ref) =>
    ref.watch(deskInvoicesShownProvider) || (ref.watch(deskApiProvider).supportsInvoices && ref.watch(deskInvoiceBadgeProvider) > 0);

class _PhoneNav extends ConsumerWidget {
  const _PhoneNav({required this.section});

  final DeskSection? section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.dc;
    final invoices = invoicesShown(ref);
    final items = [
      for (final n in deskNav)
        if ((n.$1 != DeskSection.invoices || invoices) && (n.$1 != DeskSection.outputs || outputsShown(ref))) n,
    ];
    final index = items.indexWhere((n) => n.$1 == section);
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        backgroundColor: c.s1,
        indicatorColor: index < 0 ? Colors.transparent : c.s3,
        height: 64.u,
        labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: Fs.xs, color: c.dim)),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(size: Ctl.icon, color: index >= 0 && s.contains(WidgetState.selected) ? c.accentText : c.faint),
        ),
      ),
      child: NavigationBar(
        selectedIndex: index < 0 ? 0 : index,
        onDestinationSelected: (i) => ref.read(deskNavProvider.notifier).go(items[i].$2),
        destinations: [
          for (final (s, _, icon) in items)
            NavigationDestination(icon: Icon(icon), label: deskNavLabel(context.l10n, s)),
        ],
      ),
    );
  }
}
