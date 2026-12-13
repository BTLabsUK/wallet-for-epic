// SPDX-License-Identifier: Apache-2.0
/// Home's slot (HANDOFF 7.1): one card under the balance. Things that need the user come first
/// (an invoice to review), then calmer cards (a reminder, a message from BT Labs).
///
/// The slot reads one list, [homeSlotItemsProvider]. **This is where other features plug in**:
/// the `announcements` branch adds its signed messages as [HomeSlotItem]s to that provider's
/// list, with `needsYou` false, and the slot draws them as an info card (title, one line, an
/// icon, a tap) after anything that needs the user. Nothing else on Home changes for that.
/// "Later" sets an item aside until the wallet is opened again ([homeSlotLaterProvider]).
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../amount.dart' show atomicPerEpic;
import '../contacts.dart' show contactsProvider;
import '../devices/device_providers.dart' show withDeviceHistory;
import '../devices/phone_devices.dart' show phoneDevices;
import '../l10n.dart';
import '../models.dart';
import '../pairing_providers.dart' show pairingsProvider;
import '../providers.dart';
import '../settings.dart';
import '../trust_ids.dart';
import '../log.dart' show logWarn;
import 'backup_screen.dart' show BackupScreen, backedUpProvider;
import 'common.dart';
import 'first_payment/first_payment.dart' show firstMomentProvider;
import 'home_screen.dart' show paymentsNotInBackup, unbackedPayments, updateNoticeTag;
import 'settings_history.dart' show exportHistoryBackup;
import 'invoice_review_screen.dart';
import 'invoices_screen.dart' show invoiceSenderName;
import 'kit/kit_group.dart';
import 'kit/kit_icons.dart';
import 'kit/kit_row.dart';
import 'kit/kit_sheet.dart';
import 'kit/kit_slot_card.dart';
import 'kit/kit_tokens.dart' show Kit;
import 'set_pin.dart' show setFirstPin;
import 'theme/tokens.dart';
import '../updater.dart';

/// Where a card sits among the slot's pages, and how it asks to be put away.
class HomeSlotPage {
  const HomeSlotPage({required this.pages, required this.page, required this.onLater});

  final int pages;
  final int page;
  final VoidCallback onLater;
}

/// One thing Home's slot can show.
abstract class HomeSlotItem {
  const HomeSlotItem();

  /// Stable across rebuilds; "Later" remembers it.
  String get id;

  /// Needs a decision from the user: drawn first, in the gold card.
  bool get needsYou;

  Widget build(BuildContext context, WidgetRef ref, HomeSlotPage page);
}

/// A notice that stays until closed ([Notice.persistent]): the card of the one notice system
/// (notices.dart), in the slot's own place. It goes before everything else, the higher level
/// first; its close button, or its action, takes it out of the engine and so out of the slot.
class NoticeSlotItem extends HomeSlotItem {
  const NoticeSlotItem(this.notice);

  final Notice notice;

  @override
  String get id => 'notice-${notice.tag ?? notice.id}';

  @override
  bool get needsYou => true;

  @override
  Widget build(BuildContext context, WidgetRef ref, HomeSlotPage page) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NoticeCard(notice: notice),
        KitPageDots(count: page.pages, index: page.page),
      ],
    ),
  );
}

/// The key of the update's line in the slot.
const updateLineKey = ValueKey<String>('home-update-line');

/// A known update, after its card passed (home_screen.dart [showUpdateNotice]): one line that
/// stays while the update is offered and changes in place: available, the install permission,
/// the download with its progress, the install, a failure. Install (or Try again) is the tap.
/// No close button: the line goes when the update is installed.
class UpdateSlotItem extends HomeSlotItem {
  const UpdateSlotItem();

  @override
  String get id => 'update';

  @override
  bool get needsYou => true;

  @override
  Widget build(BuildContext context, WidgetRef ref, HomeSlotPage page) {
    final l = context.l10n;
    final t = context.tokens;
    final state = ref.watch(updateProvider);
    final updater = ref.read(updateProvider.notifier);
    final version = state.update?.versionName ?? '';
    final progress = state.progress ?? 0;
    final pct = (progress * 100).floor();
    final (title, action, icon) = switch (state.phase) {
      UpdatePhase.needsPermission => (state.text?.call(l) ?? l.updateAllowInstalls, l.updateInstallButton, KitIcons.download),
      UpdatePhase.downloading => (l.updateDownloading(version, pct), null, KitIcons.download),
      UpdatePhase.installing => (l.updateInstalling(version), null, KitIcons.download),
      UpdatePhase.failed => (state.text?.call(l) ?? l.updateFailed, l.updateTryAgain, KitIcons.error),
      _ => (l.updateAvailable(version), l.updateInstallButton, KitIcons.download),
    };
    return KeyedSubtree(
      key: updateLineKey,
      child: KitSlotCard(
        title: title,
        leading: KitWell(icon: icon, info: state.phase != UpdatePhase.failed),
        action: action,
        trailing: state.phase == UpdatePhase.downloading
            ? SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 2,
                  color: t.info,
                  backgroundColor: t.hair,
                  semanticsLabel: l.updateDownloadProgressLabel,
                  semanticsValue: '$pct%',
                ),
              )
            : null,
        pages: page.pages,
        page: page.page,
        onTap: action == null ? null : updater.install,
      ),
    );
  }
}

/// Whether the update's line shows: an update is known and offered, and its card is not on show.
bool _updateLine(UpdateState state, NoticeBoard board) {
  if (state.update == null || state.phase == UpdatePhase.idle || state.phase == UpdatePhase.upToDate) return false;
  final card = board.tagged(updateNoticeTag);
  return card == null || card.tier != NoticeTier.card;
}

/// An invoice waiting for the user's approval.
class InvoiceSlotItem extends HomeSlotItem {
  const InvoiceSlotItem(this.invoice);

  final PendingInvoice invoice;

  @override
  String get id => 'invoice-${invoice.slateId}';

  @override
  bool get needsYou => true;

  @override
  Widget build(BuildContext context, WidgetRef ref, HomeSlotPage page) {
    final l = context.l10n;
    final pairings = ref.watch(pairingsProvider).value ?? const <PairingRecord>[];
    final contacts = ref.watch(contactsProvider).value ?? const <Contact>[];
    final display = amountDisplay(ref);
    final who = invoiceSenderName(l, pairings, contacts, invoice.pairingId);
    final amount = shownEpic(l, invoice.amount, hidden: display.hidden);
    final fiat = phoneFiat(l, invoice.amount, display, approx: true);
    return KitNeedsYouCard(
      title: l.phoneHomeInvoiceTitle(who),
      subtitle: l.phoneHomeInvoiceBody(fiat == null ? amount : '$amount · $fiat'),
      reviewLabel: l.phoneReview,
      laterLabel: l.phoneLater,
      pages: page.pages,
      page: page.page,
      reviewId: TrustIds.homeReview,
      laterId: TrustIds.homeLater,
      // News to answer, not a warning: the quiet blue card.
      info: true,
      onLater: page.onLater,
      onReview: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => InvoiceReviewScreen(invoice: invoice))),
    );
  }
}

/// A calm card: an icon, a title, a line, a tap. For reminders and messages.
class InfoSlotItem extends HomeSlotItem {
  const InfoSlotItem({required this.id, required this.title, this.subtitle, this.icon = KitIcons.info, this.action, this.onOpen});

  @override
  final String id;
  final String title;
  final String? subtitle;
  final IconData icon;

  /// The gold link under the text, as the frame draws a reminder's ("Back up now").
  final String? action;
  final void Function(BuildContext context)? onOpen;

  @override
  bool get needsYou => false;

  @override
  Widget build(BuildContext context, WidgetRef ref, HomeSlotPage page) => KitSlotCard(
    title: title,
    subtitle: subtitle,
    icon: icon,
    action: action,
    pages: page.pages,
    page: page.page,
    onTap: onOpen == null ? null : () => onOpen!(context),
  );
}

/// A history backup that is due: payments a restore from the phrase cannot bring back. "Not now"
/// puts the reminder off for 30 days; Export runs the backup.
class HistoryBackupSlotItem extends HomeSlotItem {
  const HistoryBackupSlotItem({required this.chain, required this.count, required this.exported});

  final Chain chain;
  final int count;

  /// Whether a backup was ever exported (the words differ).
  final bool exported;

  @override
  String get id => 'history-backup';

  @override
  bool get needsYou => true;

  @override
  Widget build(BuildContext context, WidgetRef ref, HomeSlotPage page) {
    final l = context.l10n;
    return KitNeedsYouCard(
      title: exported ? l.homeHistoryChangedSinceBackup(count) : l.homeHistoryNotBackedUp(count),
      reviewLabel: l.homeHistoryExportButton,
      laterLabel: l.homeHistoryReminderNotNow,
      icon: KitIcons.backup,
      pages: page.pages,
      page: page.page,
      reviewId: TrustIds.homeBackupExport,
      laterId: TrustIds.homeBackupNotNow,
      onLater: () => ref.read(appSettingsProvider.notifier).dismissHistoryReminder(chain, ref.read(clockProvider)()),
      onReview: () => exportHistoryBackup(context, ref),
    );
  }
}

/// "Finish setting up, 1 of 2": the recovery phrase to save and the PIN to set, as a card of the
/// one notice system (notices.dart) drawn from the slot's own state. Continue lists both; the ×
/// hides it for [setupReminderEvery]. See [_setupItem] for when it shows.
class SetupSlotItem extends HomeSlotItem {
  const SetupSlotItem({required this.phraseDone, required this.pinDone, required this.closable});

  final bool phraseDone;
  final bool pinDone;

  /// False from [setupStaysFrom] on: the card stays until both are done.
  final bool closable;

  @override
  String get id => 'setup';

  @override
  bool get needsYou => false;

  @override
  Widget build(BuildContext context, WidgetRef ref, HomeSlotPage page) {
    final l = context.l10n;
    final done = (phraseDone ? 1 : 0) + (pinDone ? 1 : 0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NoticeCard(
            // Not in the engine (the id is no notice's): the slot shows it from its own state.
            notice: Notice(
              -1,
              l.setupProgress('$done', '2'),
              level: NoticeLevel.info,
              icon: KitIcons.security,
              persistent: true,
              action: NoticeAction(l.commonContinue, () => unawaited(_open(context, ref))),
            ),
            // It was there all along: a screen reader reads it in its place.
            live: false,
            closable: closable,
            onClose: () => unawaited(ref.read(setupHiddenProvider.notifier).hide()),
          ),
          KitPageDots(count: page.pages, index: page.page),
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final step = await showKitSheet<_SetupStep>(
      context: context,
      builder: (_) => _SetupSheet(phraseDone: phraseDone, pinDone: pinDone),
    );
    if (!context.mounted) return;
    switch (step) {
      case _SetupStep.phrase:
        await openBackup(context, ref);
      case _SetupStep.pin:
        await setFirstPin(context);
      case null:
        break;
    }
  }
}

enum _SetupStep { phrase, pin }

class _SetupSheet extends StatelessWidget {
  const _SetupSheet({required this.phraseDone, required this.pinDone});

  final bool phraseDone;
  final bool pinDone;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    KitRow row(_SetupStep step, String title, {required bool done, String? line}) => KitRow(
      size: KitRowSize.list,
      title: title,
      subtitle: line,
      subtitleLines: 2,
      chevron: !done,
      trailing: done ? Icon(KitIcons.success, size: 20, color: t.ok, semanticLabel: l.commonDone) : null,
      onTap: done ? null : () => Navigator.pop(context, step),
    );
    return KitSheet(
      title: l.setupTitle,
      child: KitGroup(
        onSheet: true,
        children: [
          row(_SetupStep.phrase, l.setupPhrase, done: phraseDone, line: l.setupPhraseLine),
          row(_SetupStep.pin, l.setPinTitle, done: pinDone),
        ],
      ),
    );
  }
}

/// Opens the back-up; "Done" there says so with a notice. The reminder leaves by itself: the
/// phrase is then backed up.
Future<void> openBackup(BuildContext context, WidgetRef ref) async {
  final notices = ref.read(noticeProvider.notifier);
  final done = context.l10n.homeBackedUpNotice;
  final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const BackupScreen()));
  if (saved == true) notices.show(done, level: NoticeLevel.success);
}

/// The card comes back this long after the user closed it.
const Duration setupReminderEvery = Duration(hours: 72);

/// A balance from which the card comes back at once when it was closed under it.
final BigInt setupReturnsFrom = BigInt.from(500) * atomicPerEpic;

/// A balance from which the card has no close button.
final BigInt setupStaysFrom = BigInt.from(3000) * atomicPerEpic;

/// When the user closed the card on [chain]'s wallet (milliseconds since the epoch). Stored
/// beside the vault's entries for the chain (`wallet.<chain>.*`), so deleting the wallet forgets
/// it too.
String backupNoticeKey(Chain chain) => 'wallet.${chain.name}.backupNoticeAt';

/// Set when the card was last closed with [setupReturnsFrom] or more in the wallet.
String setupClosedAtLimitKey(Chain chain) => 'wallet.${chain.name}.setupClosedAtLimit';

/// When the user last closed the card and whether that was at the limit, or null. Read again for
/// each session.
final setupHiddenProvider = AsyncNotifierProvider<SetupHidden, ({DateTime at, bool atLimit})?>(SetupHidden.new);

class SetupHidden extends AsyncNotifier<({DateTime at, bool atLimit})?> {
  @override
  Future<({DateTime at, bool atLimit})?> build() async {
    ref.watch(sessionProvider);
    final config = ref.watch(walletConfigProvider);
    if (config == null) return null;
    final store = ref.read(secretStoreProvider);
    final ms = int.tryParse(await store.read(backupNoticeKey(config.chain)) ?? '');
    if (ms == null) return null;
    final atLimit = await store.read(setupClosedAtLimitKey(config.chain)) != null;
    return (at: DateTime.fromMillisecondsSinceEpoch(ms), atLimit: atLimit);
  }

  /// Hides the card now, and for [setupReminderEvery] after a restart too.
  Future<void> hide() async {
    final config = ref.read(walletConfigProvider);
    if (config == null) return;
    final now = ref.read(clockProvider)();
    final atLimit = _heldCoins(ref.read(homeProvider).value?.summary) >= setupReturnsFrom;
    state = AsyncData((at: now, atLimit: atLimit));
    try {
      final store = ref.read(secretStoreProvider);
      await store.write(backupNoticeKey(config.chain), '${now.millisecondsSinceEpoch}');
      if (atLimit) {
        await store.write(setupClosedAtLimitKey(config.chain), '1');
      } else {
        await store.delete(setupClosedAtLimitKey(config.chain));
      }
    } on Object catch (e) {
      logWarn('home', 'setup card time not saved: ${e.runtimeType}');
    }
  }
}

/// The coins the limits count: what can be spent and what is in a block.
BigInt _heldCoins(WalletSummary? s) => s == null ? BigInt.zero : s.spendable + s.awaitingConfirmation + s.immature;

/// Whether the wallet holds nothing and nothing is on its way, or its balance is not read yet:
/// Home then shows no notices.
bool walletEmpty(AsyncValue<HomeData> home) {
  final s = home.value?.summary;
  // Right after an unlock it still loads with the locked wallet's error.
  if (s == null) return home.isLoading || !home.hasError;
  return [s.spendable, s.awaitingConfirmation, s.awaitingFinalization, s.immature, s.locked].every((v) => v <= BigInt.zero);
}

/// "Finish setting up" as a slot item, or null: both are done, an answer is not known yet, the
/// wallet holds no coins, or it was closed less than [setupReminderEvery] ago. Closed under
/// [setupReturnsFrom], it comes back when the balance gets there; from [setupStaysFrom] it stays.
/// The first payment has Home to itself until its coins can be spent.
SetupSlotItem? _setupItem(Ref ref, bool? backedUp) {
  final hasPin = ref.watch(hasPinProvider).value;
  final hidden = ref.watch(setupHiddenProvider);
  final first = ref.watch(firstMomentProvider) != null;
  final home = ref.watch(homeProvider).value;
  final summary = home?.summary;
  if (backedUp == null || hasPin == null || (backedUp && hasPin) || summary == null || !hidden.hasValue) return null;
  final held = _heldCoins(summary);
  if (held <= BigInt.zero) return null;
  // After a send, what is not spendable is the change: the card stays.
  if (first && summary.spendable <= BigInt.zero && !home!.transactions.any((t) => txAmount(t).outgoing)) return null;
  final closable = held < setupStaysFrom;
  final closed = hidden.value;
  if (closable && closed != null && (closed.atLimit || held < setupReturnsFrom)) {
    if (ref.watch(clockProvider)().difference(closed.at) < setupReminderEvery) return null;
  }
  return SetupSlotItem(phraseDone: backedUp, pinDone: hasPin, closable: closable);
}

/// The backup reminder as a slot item, or null when none is due. It waits until the phrase is
/// written down: that backup comes first.
HistoryBackupSlotItem? _historyBackupItem(Ref ref, bool? backedUpAnswer) {
  final config = ref.watch(walletConfigProvider);
  final settings = ref.watch(appSettingsProvider).value;
  final backedUp = backedUpAnswer ?? true;
  if (config == null || settings == null || !backedUp) return null;
  final rows = withDeviceHistory(ref.watch(homeProvider).value?.transactions ?? const <TxEntry>[], ref.watch(phoneDevices.view));
  final chain = config.chain;
  final now = ref.watch(clockProvider)();
  final exportedAt = settings.historyExportedAt[chain.name];
  final firstSeenAt = settings.historyReminderFirstSeenAt[chain.name];
  final snapshot = settings.historyExportSnapshots[chain.name];
  if (firstSeenAt == null && unbackedPayments(rows, exportedAt: exportedAt, snapshot: snapshot) > 0) {
    // The 30 days of a wallet with no export and no dismissal start here.
    final notifier = ref.read(appSettingsProvider.notifier);
    Future.microtask(() => notifier.markHistoryReminderSeen(chain, now));
  }
  final count = paymentsNotInBackup(
    rows,
    now: now,
    exportedAt: exportedAt,
    dismissedAt: settings.historyReminderDismissedAt[chain.name],
    firstSeenAt: firstSeenAt,
    snapshot: snapshot,
  );
  if (count == null) return null;
  return HistoryBackupSlotItem(chain: chain, count: count, exported: exportedAt != null);
}

/// Everything the slot could show, needs-you first; nothing while the wallet is empty. Add new
/// kinds here.
final homeSlotItemsProvider = Provider<List<HomeSlotItem>>((ref) {
  final invoices = ref.watch(pendingInvoicesProvider).value ?? const <PendingInvoice>[];
  // The one reader of the phrase answer in this chain: two providers reading it separately
  // fail when a screen over Home pauses them and the answer changes meanwhile.
  final backedUp = ref.watch(backedUpProvider).value;
  final backup = _historyBackupItem(ref, backedUp);
  final setup = _setupItem(ref, backedUp);
  // Calm cards follow what needs the user, in this order: the wallet's own reminders, then (from
  // the `announcements` branch) the messages from BT Labs.
  // A warning that stays leads: it is the one thing on Home that says something is wrong.
  final board = ref.watch(noticeProvider);
  final notices = slotNotices(board);
  // The update's line follows the notices; it rebuilds on a phase, not on each progress tick.
  final update = ref.watch(updateProvider.select((s) => _updateLine(s, board)));
  if (walletEmpty(ref.watch(homeProvider))) return const [];
  return [
    for (final n in notices) NoticeSlotItem(n),
    if (update) const UpdateSlotItem(),
    for (final i in invoices) InvoiceSlotItem(i),
    ?backup,
    ?setup,
  ];
});

/// The ids the user put away with "Later" in this session.
final homeSlotLaterProvider = NotifierProvider<HomeSlotLaterNotifier, Set<String>>(HomeSlotLaterNotifier.new);

class HomeSlotLaterNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    // A new session starts clean.
    ref.watch(sessionProvider);
    return const {};
  }

  void put(String id) => state = {...state, id};
}

/// What the slot draws now: [homeSlotItemsProvider] without what was put away, items that need
/// the user first.
final homeSlotVisibleProvider = Provider<List<HomeSlotItem>>((ref) {
  final later = ref.watch(homeSlotLaterProvider);
  final items = [for (final i in ref.watch(homeSlotItemsProvider)) if (!later.contains(i.id)) i];
  return [...items.where((i) => i.needsYou), ...items.where((i) => !i.needsYou)];
});

/// The slot on Home: the first card, with page dots when there are more; a swipe turns the page.
class HomeSlot extends ConsumerStatefulWidget {
  const HomeSlot({super.key});

  @override
  ConsumerState<HomeSlot> createState() => _HomeSlotState();
}

class _HomeSlotState extends ConsumerState<HomeSlot> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    // News that stays and just arrived (an arriving payment) is the page on show, also behind
    // a warning that goes first. Other notices that stay wait their turn in the pages.
    ref.listen(noticeProvider.select((b) => b.staying.where((n) => n.announce).lastOrNull), (was, now) {
      // Closing the newest leaves an older one last: no turn for that.
      if (now == null || now.id <= (was?.id ?? -1)) return;
      final at = ref.read(homeSlotVisibleProvider).indexWhere((i) => i is NoticeSlotItem && i.notice.id == now.id);
      if (at >= 0 && at != _page) setState(() => _page = at);
    });
    final items = ref.watch(homeSlotVisibleProvider);
    if (items.isEmpty) return const SizedBox.shrink();
    final page = _page.clamp(0, items.length - 1);
    final item = items[page];
    void turn(int by) => setState(() => _page = (page + by).clamp(0, items.length - 1));
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: items.length < 2
          ? null
          : (d) {
              final v = d.primaryVelocity ?? 0;
              final rtl = Directionality.of(context) == TextDirection.rtl;
              if (v.abs() < 200) return;
              turn((v < 0) != rtl ? 1 : -1);
            },
      child: KeyedSubtree(
        key: ValueKey('home-slot-${item.id}'),
        child: item.build(
          context,
          ref,
          HomeSlotPage(
            pages: items.length,
            page: page,
            onLater: () => ref.read(homeSlotLaterProvider.notifier).put(item.id),
          ),
        ),
      ),
    );
  }
}
