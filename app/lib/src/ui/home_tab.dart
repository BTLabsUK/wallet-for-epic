// SPDX-License-Identifier: Apache-2.0
/// The Home tab of the phone shell (HANDOFF 9, "Home header and status", "Home lists", "Home
/// slot"): the logo and the connection pill, the balance with its fiat value and the eye, two
/// chips for money on its way, Send and Receive, the slot card, and the five latest payments.
///
/// Home shows things by state: it reads no level. Where a switch is meant (what the Advanced
/// setting shows) it reads [advancedPrefsProvider]. The shell ([HomeScreen]) owns the timers
/// and notices; this widget only draws.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../advanced.dart' show NetworkMode;
import '../announcements/announcement_card.dart' show AnnouncementToast, firstLiveAnnouncementProvider;
import '../amount.dart';
import '../errors.dart';
import '../l10n.dart';
import '../models.dart';
import '../pairing_providers.dart' show invoicesShownProvider, pairingSupportedProvider;
import '../payment_prefs.dart';
import '../providers.dart';
import '../recent_activity.dart';
import '../restore_scan.dart';
import '../settings.dart';
import '../settings_file/settings_providers.dart' show hostSettingsProvider;
import '../trust_ids.dart';
import '../devices/phone_devices.dart' show watchHistory;
import 'adaptive.dart';
import 'common.dart';
import 'home_screen.dart' show homeCardGap;
import 'home_change.dart';
import 'home_slot.dart';
import 'home_status.dart' show showConnectionsSheet;
import 'home_value_line.dart';
import 'invoice_request_screen.dart' show InvoiceRequestScreen;
import 'net_view.dart';
import 'network_mode_text.dart' show networkModeName;
import 'kit/kit_button.dart';
import 'kit/kit_chip.dart';
import 'kit/kit_group.dart';
import 'kit/kit_headers.dart';
import 'kit/kit_icons.dart';
import 'kit/kit_row.dart';
import 'kit/kit_sheet.dart';
import 'kit/kit_status_pill.dart';
import 'kit/kit_support.dart';
import 'kit/kit_tokens.dart';
import 'phone_tx_row.dart';
import 'restore_card.dart';
import 'restore_screen.dart' show ScanProgressView;
import 'shell_header.dart' show balanceSheetKey;
import 'status.dart';
import 'theme/brand.dart';
import 'theme/tokens.dart';
import 'tip.dart';
import 'tour/phone_tour.dart';

/// The key of Home's balance figure, for tests.
const Key homeFigureKey = ValueKey('home-figure');

/// The key of Home's pill, for tests.
const Key homePillKey = ValueKey('home-pill');

/// The keys of the action grid and of its Request and Scan buttons, for tests.
const Key homeActionsKey = ValueKey('home-actions');
const Key homeRequestKey = ValueKey('home-request');
const Key homeScanKey = ValueKey('home-scan');

/// Home: the first tab of the shell. [onRefresh] is the pull-to-refresh the shell runs.
///
/// By the window's width (docs/design/adaptive-layout.md): a phone gets the page as drawn; a
/// wider window loses the header (the side rail has the logo and the connection) and gets a
/// band, the balance beside the action grid (under it where the labels would not fit), over
/// the lists; where the shell splits its body the balance and the cards are the first pane,
/// the grid and Recent the second.
class HomeTab extends ConsumerWidget {
  const HomeTab({super.key, required this.onRefresh, this.onScan});

  final Future<void> Function() onRefresh;

  /// Opens the scanner, for the action grid's Scan button; without it the grid has none.
  final VoidCallback? onScan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final home = ref.watch(homeProvider);
    final scan = ref.watch(scanProvider);
    final restoreUnfinished = ref.watch(restoreScanProvider.select((r) => r.required));
    final importOffer = ref.watch(historyImportOfferProvider);
    final live = ref.watch(firstLiveAnnouncementProvider);
    final announcement = walletEmpty(home) ? null : live;
    final slotted = ref.watch(homeSlotVisibleProvider).isNotEmpty;
    final showError = home.hasError && !home.isLoading;
    // A card of the page's own follows the slot: the restore, the scan or an error.
    final carded = restoreUnfinished || importOffer || scan.running || scan.error != null || showError;
    final data = home.value;
    final transactions = activityRows(watchHistory(ref, data?.transactions ?? const <TxEntry>[]), (t) => (id: t.id, recovery: t.recovery));
    final recent = pendingFirst(transactions).take(recentActivityCount).toList();
    // A wallet before its first payment, at rest: nothing found yet and no search under way.
    final fresh =
        data != null &&
        transactions.isEmpty &&
        !restoreUnfinished &&
        !importOffer &&
        !scan.running &&
        scan.error == null &&
        !home.hasError;
    final t = context.tokens;
    final cards = <Widget>[
      // A message from BT Labs: above the cards, until dismissed. No space is kept when
      // nothing is live.
      if (announcement != null) ...[
        KitGroup(
          key: const ValueKey('home-announcement'),
          children: [AnnouncementToast(announcement, swipeToDismiss: true)],
        ),
        const SizedBox(height: homeCardGap),
      ],
      // The cards carry the gutter themselves.
      const HomeSlot(),
      // A card under the slot's card keeps the gap the cards keep between them; Recent's heading
      // keeps its own.
      if (slotted && carded) const SizedBox(height: homeCardGap),
      // Passing cards: in the page under the slot's notices, at their margins and width, so a
      // card is never over the logo or the pill.
      NoticeLane(gap: homeCardGap, lead: slotted && !carded ? homeCardGap : 0),
      // An unfinished restore: its own card, with the scan in it.
      if (restoreUnfinished || importOffer)
        const Padding(padding: EdgeInsets.fromLTRB(Kit.gutter, 0, Kit.gutter, homeCardGap), child: RestoreCard())
      else if (scan.running || scan.error != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(Kit.gutter, 0, Kit.gutter, homeCardGap),
          child: Container(
            padding: const EdgeInsets.all(Kit.gutter),
            decoration: BoxDecoration(color: t.group, borderRadius: BorderRadius.circular(Kit.rGroup)),
            child: ScanProgressView(scan: scan),
          ),
        ),
      // The recovery phrase reminder is a notice (the shell), not a card.
      if (showError)
        Padding(
          padding: const EdgeInsets.fromLTRB(Kit.gutter, 0, Kit.gutter, homeCardGap),
          child: ErrorText(describeError(l, home.error!)),
        ),
    ];
    final recentList = _Recent(loaded: data != null, recent: recent, fresh: fresh);
    Widget balance([Widget? actions]) => _Balance(summary: data?.summary, transactions: transactions, actions: actions);
    // One scrolling page: [top], then [list]. Pull to refresh works on a short list too.
    // [fill] stands in for [list] where the list is made to the room under [top].
    Widget page(Widget top, List<Widget> list, {double maxWidth = contentMaxWidth, Widget? fill}) => RefreshIndicator(
      onRefresh: onRefresh,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: top),
              SliverPadding(padding: const EdgeInsets.only(bottom: _pageBottom), sliver: fill ?? SliverList.list(children: list)),
            ],
          ),
        ),
      ),
    );
    // A page under the lane for a passing card: the card shows there while its place in the
    // page is scrolled out of view, or when a finger is on the page (the page keeps its rows
    // where they are).
    Widget lanePage(Widget page, {bool header = false}) => SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [if (header) const _HomeHeader(), const NoticeLane.header(gap: homeCardGap), Expanded(child: page)],
      ),
    );
    if (WidthClass.of(context) == WidthClass.compact) {
      return lanePage(page(balance(Row(children: _sendReceive(context))), [...cards, recentList]), header: true);
    }
    final grid = _ActionGrid(onScan: onScan);
    // With no header above, the page starts a little lower.
    Widget top(Widget child, {double by = _wideTop}) => Padding(padding: EdgeInsets.only(top: by), child: child);
    // Two panes, each a page of its own. A pane keeps its own safe area: only its outer edges
    // have one.
    final split = PaneSplit.of(context);
    if (split != null) {
      // Side by side the grid stands level with the balance; under a fold it starts its pane.
      final gridTop = split.axis == Axis.horizontal ? _wideTop + _gridTop : _wideTop;
      // Recent has a pane to fill: the rows that fit under the grid without scrolling, never
      // fewer than on a phone. Its heading takes about a row's height.
      final filled = SliverLayoutBuilder(
        builder: (context, box) {
          final row = MediaQuery.textScalerOf(context).scale(_recentRowExtent);
          final room = box.viewportMainAxisExtent - box.precedingScrollExtent - _pageBottom - MediaQuery.paddingOf(context).bottom;
          final rows = math.max(recentActivityCount, (room / row).floor() - 1);
          return SliverToBoxAdapter(
            child: _Recent(loaded: data != null, recent: pendingFirst(transactions).take(rows).toList(), fresh: fresh),
          );
        },
      );
      return SplitPanes(
        first: lanePage(page(top(balance()), cards)),
        second: SafeArea(
          bottom: false,
          child: page(top(Padding(padding: const EdgeInsets.symmetric(horizontal: Kit.gutter), child: grid), by: gridTop), const [], fill: filled),
        ),
      );
    }
    // One pane: the band, then the lists at the band's width. The grid stands beside the
    // balance while both have room, the grid for its labels in full and the balance for its
    // figure; else under it, as the two buttons do on a phone.
    final band = LayoutBuilder(
      builder: (context, box) {
        final gridMin = _ActionGrid.minWidth(context);
        final gridMax = box.maxWidth - Kit.gutter - _balanceMinWidth;
        if (gridMax < gridMin) return top(balance(grid));
        return top(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: balance()),
              Padding(
                padding: const EdgeInsetsDirectional.only(top: _gridTop, end: Kit.gutter),
                child: SizedBox(width: (box.maxWidth / 2 - Kit.gutter).clamp(gridMin, gridMax), child: grid),
              ),
            ],
          ),
        );
      },
    );
    return lanePage(page(band, [...cards, recentList], maxWidth: _bandMaxWidth));
  }
}

/// The widest the band and the lists under it get in one pane.
const double _bandMaxWidth = 840;

/// The narrowest the balance block stands beside the grid, its gutters counted: a narrow
/// phone's width, where the figure still shows at its size.
const double _balanceMinWidth = 320;

/// Above the first thing on a page that has no header.
const double _wideTop = 12;

/// From there to the action grid beside the balance: its first row level with the figure.
const double _gridTop = 28;

/// Under the last thing on a page.
const double _pageBottom = 16;

/// The height of a Recent row at the standard text size.
const double _recentRowExtent = 62;

/// One of Home's actions: a quiet button that takes its share of a row. It stands on the
/// ground where the hex is strongest, so it is filled like a card ([KitButton.onGround]).
Widget _action(String label, IconData icon, VoidCallback onPressed, {String? id, Key? key}) => Expanded(
  child: KitButton(key: key, label: label, icon: icon, kind: KitButtonKind.quiet, onPressed: onPressed, semanticsId: id, onGround: true),
);

/// Send and Receive, two equal quiet buttons in a row: neither is more urgent than the other.
List<Widget> _sendReceive(BuildContext context) => [
  _action(context.l10n.homeSendButton, KitIcons.send, () => showShellFlow(context, ShellFlow.send), id: TrustIds.tabSend),
  const SizedBox(width: 10),
  _action(context.l10n.homeReceiveButton, KitIcons.receive, () => showShellFlow(context, ShellFlow.receive), id: TrustIds.tabReceive),
];

/// Home's actions on a window wider than a phone: Send and Receive, and under them Request and
/// Scan. Request shows where Receive has a row that opens a new invoice; Scan shows when the
/// shell gives [onScan]. One button alone takes its row; with neither there is one row.
class _ActionGrid extends ConsumerWidget {
  const _ActionGrid({required this.onScan});

  final VoidCallback? onScan;

  /// The narrowest the grid shows every label in full, in [context]'s language and text size:
  /// two buttons and the 10 between them, each its widest label, the 20 icon, the 8 after it
  /// and the button's 20 at each side.
  static double minWidth(BuildContext context) {
    final l = context.l10n;
    final painter = TextPainter(textDirection: Directionality.of(context), textScaler: MediaQuery.textScalerOf(context), maxLines: 1);
    var widest = 0.0;
    for (final label in [l.homeSendButton, l.homeReceiveButton, l.deskOvRequest, l.phoneTabScan]) {
      painter
        ..text = TextSpan(text: label, style: KitType.button.copyWith(fontWeight: FontWeight.w600))
        ..layout();
      widest = math.max(widest, painter.width);
    }
    painter.dispose();
    return 2 * (widest.ceilToDouble() + 68) + 10;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final onScan = this.onScan;
    // As Receive decides its row (receive_screen.dart): the wallet makes invoices, or Epicbox
    // is on with an address and no epic1 link, whose own row asks in another way.
    final payments =
        ref.watch(appSettingsProvider.select((s) => s.value?.payments)) ??
        (ref.watch(phonePaymentsProvider) ? PaymentPrefs.phoneDefaults : PaymentPrefs.defaults);
    final request =
        (ref.watch(invoicesShownProvider) && ref.watch(pairingSupportedProvider)) ||
        (payments.epicbox &&
            !ref.watch(hostSettingsProvider.select((h) => h.epicboxServers.isEmpty)) &&
            ref.watch(addressProvider).hasValue &&
            !(ref.watch(epic1OnProvider) && ref.watch(epic1PublicProvider).value != null));
    final more = [
      if (request)
        _action(
          l.deskOvRequest,
          KitIcons.invoice,
          () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const InvoiceRequestScreen())),
          key: homeRequestKey,
        ),
      if (request && onScan != null) const SizedBox(width: 10),
      if (onScan != null) _action(l.phoneTabScan, KitIcons.scan, onScan, key: homeScanKey),
    ];
    return Column(
      key: homeActionsKey,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(children: _sendReceive(context)),
        if (more.isNotEmpty) ...[const SizedBox(height: 10), Row(children: more)],
      ],
    );
  }
}

/// The logo at the start and the connection pill at the end.
class _HomeHeader extends ConsumerWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final status = watchWalletStatus(ref);
    final mode = ref.watch(networkModeProvider);
    final state = watchNetHealth(ref, mode, status);
    final label = netHealthLabel(l, state, status);
    // `.bar`: 44 tall at the safe area's top, 16 in; the logo, a spacer, the pill.
    return SizedBox(
      height: 44,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
        child: Row(
          children: [
            // The logo is the mark alone: it names the app to a screen reader.
            Semantics(label: l.shellTitle, image: true, excludeSemantics: true, child: const EpicMark(size: 26)),
            const SizedBox(width: 10),
            // Flexible: at large text the word ellipsizes beside the logo instead of overflowing.
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                // The bar is 44 as drawn; the pill's 48 tall target reaches past it.
                child: OverflowBox(
                  maxHeight: 48,
                  alignment: AlignmentDirectional.centerEnd,
                  child: KitStatusPill(
                    key: homePillKey,
                    ready: state == HomeConnection.ready || state == HomeConnection.paused,
          connecting: state == HomeConnection.connecting,
                    label: label,
                    modeMark: netModeMark(mode),
                    modeName: mode == NetworkMode.standard ? null : networkModeName(l, mode),
                    showState: state != HomeConnection.paused,
                    onTap: () => showConnectionsSheet(context),
                    semanticsId: TrustIds.homeStatus,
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

/// The balance block: the caption with the eye, the figure (what can be spent now) with its
/// unit, the value line ([HomeValueLine]: a tap swaps it to the price of one EPIC), the chips
/// for money on its way (the change of open sends in one confirming chip, [openChange]), and
/// its buttons ([actions]: on a phone Send and Receive). A tap on the
/// figure opens the balance sheet. With no balance yet a placeholder holds the figure's place;
/// with no connection the last known figure shows and the caption says so.
class _Balance extends ConsumerWidget {
  const _Balance({required this.summary, required this.transactions, this.actions});

  final WalletSummary? summary;
  final List<TxEntry> transactions;

  /// The buttons under the balance: Send and Receive on a phone, the action grid where it
  /// stands under the balance. Null where the grid stands beside it or in the other pane.
  final Widget? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final display = amountDisplay(ref);
    final hidden = display.hidden;
    final lastKnown = ref.watch(balanceLastKnownProvider);
    final summary = this.summary;
    final target = confirmationsTargetOf(ref);
    final sends = openChange(transactions, tipHeight(ref), target: target, nameOf: (tx) => txPartyName(ref, tx));
    final change = changeSum(sends);
    final free = summary?.spendable ?? BigInt.zero;
    final open = openReceived(transactions, tipHeight(ref), target: target, now: ref.watch(clockProvider)());
    var signed = BigInt.zero;
    var received = BigInt.zero;
    if (summary != null) {
      final others = comingFromOthers(summary, sends);
      final left = others.offered - open.offered;
      signed = open.signed < left ? open.signed : left;
      if (signed < BigInt.zero) signed = BigInt.zero;
      received = others.confirming + signed;
    }
    // Home shows the balance with the payments coming in, from the moment they are signed, and
    // with the change on its way back; the line above says the first are confirming and the
    // chip says when the change is back.
    final figure = summary == null ? null : free + change + received;
    final count = math.min(open.confirmations ?? 0, target);
    // Coins confirming that no listed payment brought (another wallet of the same phrase sent).
    final listed = open.confirmations != null;
    // Beside coins of its own the figure does not say how much is new: a chip does.
    final newBeside = lastKnown || !listed || free + change > BigInt.zero ? received : BigInt.zero;
    final arriving = newBeside + (summary?.immature ?? BigInt.zero);
    final settled = figure == null || figure <= BigInt.zero || received <= BigInt.zero
        ? 1.0
        : 1 - math.max(received / figure, _settlingLeast) * (1 - (target <= 0 ? 1 : count / target));
    final inSends = change > BigInt.zero ? BigInt.zero : summary?.locked ?? BigInt.zero;
    void openSheet() {
      final s = summary;
      if (s == null) return;
      showKitSheet<void>(
        context: context,
        builder: (_) => BalanceSheet(summary: s, hidden: hidden, sends: sends, target: target, signed: signed),
      );
    }

    final eye = Tip(
      hidden ? l.homeShowBalances : l.homeHideBalances,
      above: true,
      // The button says the same words itself: a screen reader reads them once.
      excludeFromSemantics: true,
      child: kitId(
        TrustIds.homeEye,
        KitPress(
          onTap: () => ref.read(appSettingsProvider.notifier).setHideBalances(!hidden),
          radius: Kit.rPill,
          semanticsLabel: hidden ? l.homeShowBalances : l.homeHideBalances,
          child: SizedBox(
            width: Kit.touchMin,
            height: Kit.touchMin,
            child: Icon(hidden ? KitIcons.eyeOff : KitIcons.eye, size: 14, color: t.dim),
          ),
        ),
      ),
    );
    // `.lbl`: the word at 13 and the 14 eye 6 after it. The eye's target is 48 wide and tall,
    // so the eye is pulled 11 back and a 28 spacer at the start keeps the line centred.
    final caption = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (summary != null) const SizedBox(width: 28),
        Flexible(
          child: Text(
            lastKnown
                ? l.phoneHomeBalanceLastKnown
                : received > BigInt.zero && listed
                ? (count == 0 ? l.deskTxStatusWaitingBlock : l.homeReceivedConfirming('$count', '$target'))
                : change + received > BigInt.zero
                ? l.homeWalletBalance
                : l.phoneKitAvailable,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: KitType.rowSub.copyWith(color: t.dim),
          ),
        ),
        if (summary != null) Transform.translate(offset: const Offset(-11, 0), child: eye),
      ],
    );
    final Widget figureWidget = figure == null
        ? const _FigurePlaceholder()
        : _Figure(balance: figure, received: received, settled: settled, hidden: hidden, onTap: openSheet, label: l.phoneHomeBalanceSheetHint);
    final chips = <Widget>[
      if (!hidden && change > BigInt.zero)
        kitId(
          TrustIds.homeChange,
          KitChip(
            changeWhen(l, sends, amount: free > BigInt.zero ? epicFor(l, change, unit: false) : null),
            leading: PhoneProgressMark(fraction: changeFraction(sends, target), size: 13),
            info: true,
            onGround: true,
            onTap: openSheet,
            semanticsLabel: changeWhen(l, sends, amount: free > BigInt.zero ? epicText(l, change) : null),
          ),
        ),
      if (!hidden && arriving > BigInt.zero)
        KitChip(
          l.phoneHomeArriving(epicFor(l, arriving, unit: false)),
          leading: PhoneProgressMark(fraction: newBeside > BigInt.zero ? (count / math.max(target, 1)).clamp(0.1, 1.0) : 2 / 3, size: 13),
          info: true,
          onGround: true,
          onTap: openSheet,
          semanticsLabel: l.phoneHomeArriving(epicText(l, arriving)),
        ),
      if (!hidden && inSends > BigInt.zero)
        KitChip(
          l.phoneHomeInSends(epicFor(l, inSends, unit: false)),
          icon: KitIcons.lock,
          iconSize: 12,
          onGround: true,
          onTap: openSheet,
          semanticsLabel: l.phoneHomeInSends(epicText(l, inSends)),
        ),
    ];
    return PhoneTourTarget(
      id: 'tour-balance',
      // `.bal` after a 26 gap under the bar: caption 16, amount +8, fiat +8, buttons +24, the
      // section 34 below. The caption's target is 48 tall, so everything under it is pulled up
      // by 16, the 13 above is what the 26 leaves under the 44 bar's 48 pill target (measured
      // against the frame), and the section head gives back the 16.
      child: Padding(
        // With chips the frame lifts the block by 10 (`margin-top: 16` instead of 26).
        padding: EdgeInsets.fromLTRB(Kit.gutter, chips.isEmpty ? 13 : 3, Kit.gutter, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: caption),
            Transform.translate(
              offset: const Offset(0, -16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(padding: const EdgeInsets.only(top: 8), child: figureWidget),
                  // The value line, 8 under the figure. Its tap target reaches past the line, so it
                  // stands in this column itself and the gap is a box of its own.
                  if (figure != null && display.price != null) ...[
                    const SizedBox(height: 8),
                    HomeValueLine(balance: figure, display: display),
                  ],
                  // `.chips`: 12 below the fiat, 28 tall, 18 above the buttons. The chips' target is
                  // 48 tall, so 10 comes off each side and the spacing is what is left.
                  if (chips.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Wrap(alignment: WrapAlignment.center, spacing: 8, children: chips),
                    ),
                  if (actions != null) ...[SizedBox(height: chips.isEmpty ? 24 : 8), actions!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The balance's place while the first read is on its way.
class _FigurePlaceholder extends StatelessWidget {
  const _FigurePlaceholder();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 64,
    child: Center(
      child: SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 2, color: context.tokens.dim),
      ),
    ),
  );
}

/// The figure at 50 with its fraction dimmed and the gold EPIC at its top right. It keeps to
/// one line: a long figure shrinks. While coins in it are confirming, the part past [settled]
/// (0 to 1, from its start) is drawn lighter and fills in with each confirmation. When
/// [received], the coins coming in, grows, a light passes over the figure once.
class _Figure extends StatelessWidget {
  const _Figure({required this.balance, required this.received, required this.settled, required this.hidden, required this.onTap, required this.label});

  final BigInt balance;
  final BigInt received;
  final double settled;
  final bool hidden;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final text = hidden ? hiddenAmount : localDigits(l, surfaceEpic(balance, AmountSurface.hero));
    // The fraction is the last run of digits after a separator; a hidden figure has none.
    final cut = hidden ? null : RegExp(r'[.,٫]\p{Nd}+$', unicode: true).firstMatch(text);
    final whole = cut == null ? text : text.substring(0, cut.start);
    final fraction = cut == null ? '' : text.substring(cut.start);
    final base = KitType.homeBalance.copyWith(color: t.text, fontFeatures: const [FontFeature.tabularFigures()]);
    final spoken = hidden ? l.homeBalanceHiddenLabel : epicExact(l, balance);
    return Semantics(
      button: true,
      label: '${l.homeWalletBalance}: $spoken',
      hint: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: kitId(
          TrustIds.homeBalance,
          // A long figure shrinks about the centre; the button keeps 48 dp of height for a finger.
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ArrivalLight(
                      received: received,
                      hidden: hidden,
                      child: _Settling(
                        settled: hidden ? 1 : settled,
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: whole),
                              if (fraction.isNotEmpty)
                                TextSpan(
                                  text: fraction,
                                  style: TextStyle(color: t.text.withValues(alpha: KitType.homeBalanceFraction)),
                                ),
                            ],
                          ),
                          key: homeFigureKey,
                          maxLines: 1,
                          softWrap: false,
                          textScaler: TextScaler.noScaling,
                          style: base,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 8, top: 6),
                      child: Text(epicUnit, textScaler: TextScaler.noScaling, style: KitType.unit.copyWith(color: t.accentText)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The least share of the figure drawn lighter before the first confirmation, so a small payment
/// into a large balance shows too.
const double _settlingLeast = 0.3;

/// Passes a gold light over [child] once, from its start, when [received] grows. Under another
/// page, sheet or dialog it waits until [child] is in front. None with animations removed or the amounts [hidden].
class _ArrivalLight extends StatefulWidget {
  const _ArrivalLight({required this.received, required this.hidden, required this.child});

  final BigInt received;
  final bool hidden;
  final Widget child;

  @override
  State<_ArrivalLight> createState() => _ArrivalLightState();
}

class _ArrivalLightState extends State<_ArrivalLight> with SingleTickerProviderStateMixin {
  late final AnimationController _at = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  bool _due = false;

  /// Half the light's width, as a share of the figure's.
  static const double _half = 0.35;

  @override
  void didUpdateWidget(_ArrivalLight old) {
    super.didUpdateWidget(old);
    if (widget.received > old.received) _due = true;
    _play();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _play();
  }

  void _play() {
    final seen = TickerMode.valuesOf(context).enabled && (ModalRoute.isCurrentOf(context) ?? true);
    final still = MediaQuery.disableAnimationsOf(context);
    // The payment's sheet opens a frame after the figure grows: the light comes when it closes.
    if (!seen && _at.isAnimating) {
      _at.reset();
      _due = true;
    }
    if (!_due || !seen) return;
    _due = false;
    if (!still && !widget.hidden) _at.forward(from: 0);
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final light = context.tokens.accentText;
    return AnimatedBuilder(
      animation: _at,
      child: widget.child,
      builder: (_, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (rect) {
          final mid = _at.isAnimating ? Curves.easeInOut.transform(_at.value) * (1 + 2 * _half) - _half : -_half;
          final clear = light.withValues(alpha: 0);
          // Past either end the light is off the figure.
          double alpha(double x) => (1 - (x - mid).abs() / _half).clamp(0, 1);
          final stops = [0.0, (mid - _half).clamp(0.0, 1.0), mid.clamp(0.0, 1.0), (mid + _half).clamp(0.0, 1.0), 1.0];
          return LinearGradient(
            begin: AlignmentDirectional.centerStart,
            end: AlignmentDirectional.centerEnd,
            colors: [for (final x in stops) Color.lerp(clear, light, alpha(x))!],
            stops: stops,
          ).createShader(rect, textDirection: Directionality.of(context));
        },
        child: child,
      ),
    );
  }
}

/// Draws [child] whole up to [settled] of its width and lighter after it. The edge moves when
/// [settled] does, and stands still otherwise.
class _Settling extends StatelessWidget {
  const _Settling({required this.settled, required this.child});

  final double settled;
  final Widget child;

  static const double _light = 0.6;
  static const double _edge = 0.08;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: settled.clamp(0, 1)),
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 600),
    curve: Curves.easeOut,
    child: child,
    builder: (_, at, child) => ShaderMask(
      blendMode: BlendMode.dstIn,
      // Only the alpha counts. At 1 the edge is past the end: all of it whole.
      shaderCallback: (rect) {
        final start = at * (1 + _edge) - _edge;
        return LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [
            Colors.black,
            at >= 1 ? Colors.black : Colors.black.withValues(alpha: _light),
          ],
          stops: [start.clamp(0, 1), (start + _edge).clamp(0, 1)],
        ).createShader(rect, textDirection: Directionality.of(context));
      },
      child: child,
    ),
  );
}

/// The balance sheet: what can be spent now; the change of open sends in one row that says
/// when it is back ([changeWhen]); the other balances that are not zero (payments
/// arriving, offered, mining rewards, coins a send holds when it has no change); and the total
/// of the rows, payments only offered left out. While change is confirming, a note says why.
class BalanceSheet extends StatelessWidget {
  const BalanceSheet({
    super.key,
    required this.summary,
    required this.hidden,
    this.sends = const [],
    this.target = 6,
    this.signed,
  });

  final WalletSummary summary;
  final bool hidden;

  /// The open sends with change ([openChange]).
  final List<OpenChange> sends;

  /// The confirmations the balance counts with.
  final int target;

  /// Payments coming in that are signed and in no block yet ([openReceived]): part of Arriving.
  final BigInt? signed;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final change = changeSum(sends);
    final others = comingFromOthers(summary, sends);
    final signed = this.signed ?? BigInt.zero;
    final arriving = others.confirming + signed;
    final offered = _clampZero(others.offered - signed);
    // While change confirms, the coins its sends hold are spent: only what is held for a
    // linked device stays in.
    final held = change > BigInt.zero ? summary.held ?? BigInt.zero : summary.locked;
    final total = summary.spendable + change + arriving + held + summary.immature;
    String shown(BigInt v) => shownEpic(l, v, hidden: hidden, exact: true);
    KitRow row(String title, BigInt amount, {String? help}) =>
        KitRow(title: title, subtitle: help, subtitleLines: 3, value: shown(amount), size: KitRowSize.list);
    return KitSheet(
      key: balanceSheetKey,
      title: l.balanceSheetTitle,
      primaryLabel: l.commonDone,
      onPrimary: () => Navigator.of(context).maybePop(),
      primaryKind: KitButtonKind.quiet,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KitGroup(
            onSheet: true,
            children: [
              row(l.phoneBalanceAvailableNow, summary.spendable),
              if (change > BigInt.zero)
                KitRow(
                  title: changeWhen(l, sends),
                  titleColor: t.info,
                  leading: PhoneProgressMark(fraction: changeFraction(sends, target), size: 14),
                  value: shown(change),
                  size: KitRowSize.list,
                ),
              if (arriving > BigInt.zero) row(l.phoneBalanceArriving, arriving, help: l.balanceConfirmingHelp),
              if (offered > BigInt.zero) row(l.homeBalanceNotOnChain, offered, help: l.balanceNotOnChainHelp),
              if (held > BigInt.zero) row(l.homeBalanceLocked, held, help: l.balanceLockedHelp),
              if (summary.immature > BigInt.zero) row(l.homeBalanceImmature, summary.immature, help: l.balanceImmatureHelp),
              // With nothing else in, Available now is the total: one row says it.
              if (total != summary.spendable) row(l.balanceTotal, total),
            ],
          ),
          if (change > BigInt.zero)
            Padding(
              // Lined up with the group's text, as a group label is.
              padding: const EdgeInsets.fromLTRB(Kit.gutter + 4, 12, Kit.gutter + 4, 0),
              child: Text(l.phoneBalanceChangeNote(target), style: KitType.rowSub.copyWith(color: t.dim)),
            ),
        ],
      ),
    );
  }
}

BigInt _clampZero(BigInt v) => v < BigInt.zero ? BigInt.zero : v;

/// The "Recent" heading and its rows. Before the first payment a [fresh] wallet shows the list
/// as empty slots ([_RecentSlots]); a wallet that is being restored or searched shows nothing.
/// [loaded] is false until the first read.
class _Recent extends ConsumerWidget {
  const _Recent({required this.loaded, required this.recent, required this.fresh});

  final bool loaded;
  final List<TxEntry> recent;
  final bool fresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    if (!loaded) return const SizedBox.shrink();
    if (recent.isEmpty) return fresh ? const _RecentSlots() : const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KitSectionHead(
          l.phoneHomeRecent,
          // `.sec` sits 34 under the buttons, 14 under the slot's page dots (Home-busy).
          top: ref.watch(homeSlotVisibleProvider).isEmpty ? 18 : 13,
          trailing: kitId(
            TrustIds.homeSeeall,
            KitPress(
              onTap: () => ref.read(shellTabProvider.notifier).go(ShellTab.activity),
              radius: Kit.rButton,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Kit.touchMin),
                child: Center(
                  widthFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(l.phoneHomeSeeAll, style: KitType.rowSub.copyWith(color: t.accentText, fontWeight: FontWeight.w500)),
                  ),
                ),
              ),
            ),
          ),
        ),
        KitGroup(children: [for (final tx in recent) PhoneTxRow(tx: tx, dated: true)]),
      ],
    );
  }
}

/// Recent before the first payment: the heading, and the list drawn as empty slots that fade
/// out downwards. The first slot says what lands in it. Nothing here takes a tap, and the first
/// payment's row takes the first slot's place without moving the list.
class _RecentSlots extends ConsumerWidget {
  const _RecentSlots();

  /// The lines that stand in for a name, a date and an amount, one set per empty slot.
  static const List<(double, double, double)> _lines = [(132, 84, 52), (108, 96, 44), (120, 72, 48)];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KitSectionHead(
          l.phoneHomeRecent,
          top: ref.watch(homeSlotVisibleProvider).isEmpty ? 18 : 13,
          // No "See all" yet. Its height stays, so the heading and the list sit where they
          // will when the first payment lands.
          trailing: const SizedBox(height: Kit.touchMin),
        ),
        ShaderMask(
          blendMode: BlendMode.dstIn,
          // Only the alpha counts: whole at the top, gone at the bottom.
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [t.bg, t.bg.withValues(alpha: 0)],
            stops: const [0.36, 1],
          ).createShader(rect),
          child: KitGroup(
            children: [
              KitRow(
                leading: const _Slot(icon: KitIcons.receive),
                title: l.phoneHomeFirstPayment,
                subtitle: l.phoneHomeFirstPaymentHint,
                subtitleLines: 2,
              ),
              for (final (name, date, amount) in _lines)
                ExcludeSemantics(child: _SlotRow(name: name, date: date, amount: amount)),
            ],
          ),
        ),
      ],
    );
  }
}

/// An avatar's place with nothing in it yet: 40, radius 13, a dashed outline, and the [icon] of
/// what will fill it on the first one.
class _Slot extends StatelessWidget {
  const _Slot({this.icon});

  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return CustomPaint(
      painter: _DashedOutline(t.faint.withValues(alpha: 0.5)),
      child: SizedBox.square(
        dimension: Kit.avatar,
        child: icon == null ? null : Center(child: ExcludeSemantics(child: Icon(icon, size: 18, color: t.dim))),
      ),
    );
  }
}

/// One empty slot of the list: the avatar's outline and three quiet lines where a payment's
/// name, date and amount go. The height and the padding are a list row's.
class _SlotRow extends StatelessWidget {
  const _SlotRow({required this.name, required this.date, required this.amount});

  final double name;
  final double date;
  final double amount;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget line(double width) => Container(
      width: width,
      height: 8,
      decoration: BoxDecoration(color: t.fill, borderRadius: BorderRadius.circular(4)),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Kit.rowList),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            const _Slot(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [line(name), const SizedBox(height: 9), line(date)],
              ),
            ),
            line(amount),
          ],
        ),
      ),
    );
  }
}

/// A dashed rounded square, the outline of an avatar that is not there yet.
class _DashedOutline extends CustomPainter {
  const _DashedOutline(this.color);

  final Color color;

  static const double _stroke = 1.5;
  static const double _dash = 4;
  static const double _gap = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(_stroke / 2), const Radius.circular(Kit.rAvatar)));
    for (final metric in outline.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += _dash + _gap) {
        final end = at + _dash;
        canvas.drawPath(metric.extractPath(at, end > metric.length ? metric.length : end), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedOutline old) => old.color != color;
}
