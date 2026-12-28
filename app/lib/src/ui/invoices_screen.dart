// SPDX-License-Identifier: Apache-2.0
/// Invoices from paired contacts the user allows (RFC 0002 11): home's entry with its badge, the list, and the
/// notices for what the collects find. Paying is the review screen's, behind the PIN gate;
/// nothing here pays. The list also holds the requests this wallet sent, and home's
/// entry turns their events into notices.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_log.dart';
import '../log.dart' show logInfo;
import '../contacts.dart';
import '../errors.dart';
import '../pairing_providers.dart';
import '../presence/presence.dart' show presenceProvider;
import '../l10n.dart';
import '../notice_digest.dart';
import '../providers.dart';
import '../wallet/wallet_notice.dart';
import '../wallet_service.dart';
import 'common.dart';
import 'help_screen.dart' show HelpId, openHelp;
import 'kit/kit_headers.dart';
import 'kit/kit_icons.dart';
import 'invoice_request_screen.dart';
import 'invoice_review_screen.dart';
import 'invoice_rows.dart';
import 'settings_invoices.dart';
import 'theme/brand.dart';
import 'theme/tokens.dart';
import 'tour/tour_target.dart';
import 'tx_details_screen.dart';

/// The most of a service's message the app shows. LEPIC caps it too; this keeps one line.
const int invoiceMessageMaxLength = 120;

/// Control, format and bidi characters: a hostile message could reorder or hide text with
/// them. LEPIC strips them before Dart sees the message; this is the second fence.
final RegExp _unsafeChars = RegExp(
  '[\u0000-\u001F\u007F-\u009F\u00AD\u061C\u180E\u200B-\u200F\u2028-\u202E'
  '\u2060-\u2069\uFEFF]',
);

/// A service's [message] as the app shows it: one line of plain text, unsafe characters
/// removed, runs of space folded, at most [invoiceMessageMaxLength] characters. Null when
/// nothing is left.
String? invoiceMessageLine(String? message) {
  if (message == null) return null;
  final line = message
      .replaceAll(_unsafeChars, ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (line.isEmpty) return null;
  final chars = line.runes.toList();
  if (chars.length <= invoiceMessageMaxLength) return line;
  return '${String.fromCharCodes(chars.take(invoiceMessageMaxLength - 1))}…';
}

/// The name of the contact whose pairing sent an invoice: the address-book name, else the
/// name the contact chose; null when there is none (an invoice by file or QR code names no
/// one). Never anything the invoice says about itself.
String? invoicePairingName(Iterable<PairingRecord> pairings, Iterable<Contact> contacts, String? pairingId) {
  final r = pairings.where((p) => p.id == pairingId).firstOrNull;
  final name = r == null ? '' : pairingName(r, contacts).trim();
  return name.isEmpty ? null : name;
}

/// [invoicePairingName] in words: the unknown requester when there is none.
String invoiceSenderName(
  AppLocalizations l,
  Iterable<PairingRecord> pairings,
  Iterable<Contact> contacts,
  String? pairingId,
) => invoicePairingName(pairings, contacts, pairingId) ?? l.invoiceUnknownRequester;

/// `5 h 12 min left`, `12 min left`, or under a minute.
String invoiceTimeLeft(AppLocalizations l, Duration left) {
  if (left < const Duration(minutes: 1)) return l.invoiceTimeLeftUnderMinute;
  // Rounded up, so the last minute reads "1 min left" until it is under a minute.
  final minutes = (left.inSeconds / 60).ceil();
  if (minutes < 60) return l.invoiceTimeLeftMinutes(minutes);
  return l.invoiceTimeLeftHours(minutes ~/ 60, minutes % 60);
}

/// The key of home's Invoices button, for tests.
const Key invoicesEntryKey = ValueKey('invoices-entry');

/// Home's app bar button to the invoices, with a badge of the pending ones, when the wallet
/// handles invoices. Being on home collects the paired contacts' mailboxes once at start
/// ([pendingInvoicesProvider]) and again when the app comes back to the front. It also turns
/// invoice events into notices; none of them pays or cancels anything. With [visible] false
/// it draws nothing and keeps all of that, so home can show the way to the invoices elsewhere.
class InvoicesEntry extends ConsumerStatefulWidget {
  const InvoicesEntry({super.key, this.visible = true});

  final bool visible;

  @override
  ConsumerState<InvoicesEntry> createState() => _InvoicesEntryState();
}

class _InvoicesEntryState extends ConsumerState<InvoicesEntry> {
  @override
  void initState() {
    super.initState();
    // Each return to the front reads the pending invoices again (presence counts the returns).
    ref.listenManual(presenceProvider.select((p) => p.returned), (_, _) => unawaited(_collect()));
    // The one notice handler hears them from the wallet's open on; this words them.
    ref.listenManual<WalletNotice?>(walletNoticesProvider, (_, notice) {
      if (notice != null) unawaited(_notify(notice));
    });
    ref.listenManual<IssuerNotice?>(issuerNoticeProvider, (_, notice) {
      if (notice != null) _notifyIssuer(notice.event);
    });
  }

  Future<void> _collect() async {
    final session = ref.read(invoiceSessionProvider);
    if (!mounted || session == null) return;
    try {
      await ref.read(pendingInvoicesProvider.notifier).refresh();
    } catch (_) {
      // The Invoices screen shows it when the user goes there.
    }
  }

  /// Words a notice of the one handler ([walletNoticesProvider]); its level comes from its
  /// tone ([noticeTone]). Home words a sender's posted report.
  Future<void> _notify(WalletNotice n) async {
    if (!mounted) return;
    final notices = ref.read(noticeProvider.notifier);
    final l = context.l10n;
    final level = noticeLevelOf(n.tone);
    void view(String text, VoidCallback? open, {String? tag}) => notices.show(
      text,
      level: level,
      action: open == null ? null : NoticeAction(l.homeNoticeView, open),
      event: true,
      tag: tag,
    );
    // Routine news waits for the end of its run ([NoticeBatch]).
    void hold(HeldKind kind, {void Function()? show, Future<bool> Function()? apart}) =>
        raiseNotice(ref.read(sessionProvider)?.checks.notices, HeldNotice(kind, slateId: n.slateId, show: show, apart: apart));
    // Who sent it, read before the list drops it.
    final invoice = ref.read(pendingInvoicesProvider).value?.where((i) => i.slateId == n.slateId).firstOrNull;
    switch (n.kind) {
      // An open Invoices or Review screen shows it at once, not on its next visit: a new one
      // listed, an ended one gone and its Approve off.
      case WalletNoticeKind.invoiceReceived || WalletNoticeKind.invoiceWithdrawn || WalletNoticeKind.invoiceExpired || WalletNoticeKind.invoiceDeclined:
        ref.read(pendingInvoicesProvider.notifier).reload().ignore();
      default:
        break;
    }
    switch (n.kind) {
      case WalletNoticeKind.invoiceReceived:
        hold(HeldKind.invoice, show: () => view(l.invoiceNoticeReceived, () => _openInvoice(n.slateId)));
      case WalletNoticeKind.invoicePosted:
        final payer = ref.read(sessionProvider);
        hold(HeldKind.paid, apart: payer == null ? null : () async => await paidNotPosted(payer, n.slateId) ?? true, show: () async {
          final open = await _openPayment(n.slateId);
          // The requester by name, a person as much as a service, as the payment page says it.
          final session = ref.read(sessionProvider);
          PaidInvoice? paid;
          try {
            paid = session == null ? null : await session.paidInvoice(slateId: n.slateId);
          } on WalletError {
            paid = null;
          }
          if (!mounted) return;
          final who = invoiceSenderName(
            l,
            ref.read(pairingsProvider).value ?? const [],
            ref.read(contactsProvider).value ?? const [],
            paid?.pairingId ?? invoice?.pairingId,
          );
          view(l.invoiceDetailsPosted(who), open, tag: 'invoice-posted:${n.slateId}');
        });
      case WalletNoticeKind.invoiceWithdrawn:
        // Held before the check below: no prompt for an invoice withdrawn in the same run.
        hold(HeldKind.withdrawn);
        final session = ref.read(sessionProvider);
        final paid = session == null ? null : await session.paidInvoice(slateId: n.slateId);
        if (!mounted) return;
        if (paid == null) {
          // The sender by name, a person as much as a service.
          final text = invoice == null
              ? l.invoiceNoticeWithdrawn
              : l.deskInvNoticeWithdrawn(
                  invoiceSenderName(l, ref.read(pairingsProvider).value ?? const [], ref.read(contactsProvider).value ?? const [], invoice.pairingId),
                );
          hold(HeldKind.withdrawn, show: () => view(text, null));
        } else {
          // The way to the payment: its page offers Cancel while it is in no block, through the
          // one Cancel flow (cancelAsked).
          final open = await _openPayment(n.slateId);
          if (!mounted) return;
          notices.show(
            l.invoiceNoticeWithdrawnPaid,
            level: noticeLevelOf(noticeTone(WalletNoticeKind.paidInvoiceWithdrawn, n.certainty)),
            action: open == null ? null : NoticeAction(l.homeNoticeView, open),
            event: true,
          );
        }
      case WalletNoticeKind.invoiceExpired:
        hold(HeldKind.expired, show: () => view(l.invoiceNoticeExpired, null));
      case WalletNoticeKind.invoiceDeclined:
        // The review screen says so itself.
        hold(HeldKind.declined);
      // Unverified (anyone can raise it): a notice only, naming no one.
      case WalletNoticeKind.unknownInvoicePayment:
        view(l.deskInvNoticeUnknownPayment, null);
      case WalletNoticeKind.unknownSendAnswer:
        view(l.deskInvNoticeUnknownAnswer, null);
      case WalletNoticeKind.unknownAnswerRefused:
        view(l.deskInvNoticeUnknownRefused, null);
      case WalletNoticeKind.receiveSuperseded:
        // The balance may be stale: check it again by itself instead of telling the user to.
        logInfo('invoices', 'a receive was superseded: rechecking the balance');
        ref.read(scanProvider.notifier).recheckByItself();
      case WalletNoticeKind.paymentCancelled:
        // The row words it.
        hold(HeldKind.cancelled);
      case WalletNoticeKind.paymentDeclined:
        // The wallet erased the send, so no row is left to word it. Only the wallet that made
        // the send says so; its linked device reads the list.
        hold(HeldKind.cancelled);
        if (n.source != NoticeSource.counterparty) break;
        // The receiver's own words with its refusal (ADR 0072), when it gave any: one plain
        // line under a title, never a link. The event is the only place they arrive.
        final note = invoiceMessageLine(n.declinedNote);
        if (note == null) {
          view(l.deskInvNoticeSendDeclined, null);
        } else {
          notices.show(l.deskInvNoticeSendDeclinedNote(note), title: l.deskInvNoticeSendDeclinedTitle, level: level, event: true);
        }
      // Nothing was stored, so no row words it. The session tells each slate once.
      // The sender by name when the transport names one: the contact, else the short address.
      case WalletNoticeKind.paymentRefused:
        final sender = n.sender?.trim() ?? '';
        final who = sender.isEmpty
            ? null
            : contactForKey(ref.read(contactsProvider).value ?? const [], sender)?.name ?? shortAddress(sender, relay: false);
        final perSender = n.receiptCap == ReceiptCap.perSender;
        view(
          switch ((perSender, who)) {
            (true, null) => l.deskInvNoticePaymentRefusedSender,
            (true, final from?) => l.deskInvNoticePaymentRefusedSenderFrom(from),
            (false, null) => l.deskInvNoticePaymentRefused,
            (false, final from?) => l.deskInvNoticePaymentRefusedFrom(from),
          },
          null,
        );
      case WalletNoticeKind.invoiceOnDevice:
        view(l.devicesForwardedInvoice(n.name ?? ''), null);
      // Home words a posted report; the row and the payment's page show the rest.
      default:
        break;
    }
  }

  /// What happened to a request this wallet sent, as a notice. None of them pays anything.
  void _notifyIssuer(IssuerEvent event) {
    if (!mounted) return;
    final l = context.l10n;
    final notices = ref.read(noticeProvider.notifier);
    final view = NoticeAction(
      l.homeNoticeView,
      _detailsOf('s:${event.slateId}'),
    );
    // Routine news waits for the end of its run ([NoticeBatch]).
    final session = ref.read(sessionProvider);
    void hold(HeldKind kind, void Function() show, {Future<bool> Function()? apart}) =>
        raiseNotice(session?.checks.notices, HeldNotice(kind, slateId: event.slateId, show: show, apart: apart));
    switch (event.kind) {
      // Finalized here, not yet confirmed: reported, so not the success level.
      case IssuerEventKind.paid:
        hold(HeldKind.paid, () async {
          final waits = session == null ? false : await paidNotPosted(session, event.slateId);
          // Cancelled since: its row says so.
          if (!mounted || waits == null) return;
          notices.show(
            waits ? l.issuerNoticeNotPosted : l.issuerNoticePaid,
            level: noticeLevelOf(noticeTone(WalletNoticeKind.issuerPaid, NoticeCertainty.reported)),
            action: view,
            event: true,
            // One notice per invoice: the same words do not replace another's.
            tag: 'issuer-paid:${event.slateId}',
          );
        }, apart: session == null ? null : () async => await paidNotPosted(session, event.slateId) ?? true);
      case IssuerEventKind.declined:
        notices.show(
          l.issuerNoticeDeclined,
          level: noticeLevelOf(noticeTone(WalletNoticeKind.issuerDeclined, NoticeCertainty.reported)),
          action: view,
          event: true,
        );
      case IssuerEventKind.withdrawn:
        // The user withdrew it a moment ago; nothing to open.
        notices.show(l.issuerNoticeWithdrawn, level: noticeLevelOf(noticeTone(WalletNoticeKind.issuerWithdrawn, NoticeCertainty.reported)), event: true);
      case IssuerEventKind.expired:
        hold(HeldKind.expired, () => notices.show(
          l.issuerNoticeExpired,
          level: noticeLevelOf(noticeTone(WalletNoticeKind.issuerExpired, NoticeCertainty.reported)),
          action: view,
          event: true,
        ));
    }
  }

  void _openInvoices() {
    // The notice outlives home: a lock replaces it with the unlock screen.
    if (!mounted) return;
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const InvoicesScreen()));
  }

  /// The invoice [slateId] to review, from the fresh list; the list when it is not in it.
  Future<void> _openInvoice(String slateId) async {
    // The notice outlives home: a lock replaces it with the unlock screen.
    if (!mounted) return;
    List<PendingInvoice> list = const [];
    try {
      list = await ref.read(pendingInvoicesProvider.future);
    } catch (_) {
      // The list says why.
    }
    if (!mounted) return;
    final invoice = list.where((i) => i.slateId == slateId).firstOrNull;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => invoice == null ? const InvoicesScreen() : InvoiceReviewScreen(invoice: invoice)),
    );
  }

  /// The payment of [slateId] in home's list, reloaded once when the list lacks it.
  Future<TxEntry?> _findPayment(String slateId) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        if (attempt > 0) ref.invalidate(homeProvider);
        final data = await ref.read(homeProvider.future);
        final tx = data.transactions
            .where((t) => t.slateId == slateId)
            .firstOrNull;
        if (tx != null) return tx;
      } catch (_) {
        // Worded without the payment.
      }
      if (!mounted) return null;
    }
    return null;
  }

  VoidCallback _detailsOf(String key) => () {
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TxDetailsScreen(txKey: key)),
    );
  };

  /// A way to the payment of [slateId] once home's list has it, else null.
  Future<VoidCallback?> _openPayment(String slateId) async {
    final tx = await _findPayment(slateId);
    return tx == null ? null : _detailsOf(tx.key);
  }

  @override
  Widget build(BuildContext context) {
    // Invoices off (Settings › Advanced) or none on this core: no entry, nothing collected.
    final session = ref.watch(invoiceSessionProvider);
    if (session == null) {
      return const SizedBox.shrink();
    }
    // Watched even when hidden: it is what collects the contacts' mailboxes at start.
    final count = ref.watch(pendingInvoiceCountProvider);
    if (!widget.visible) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      key: invoicesEntryKey,
      tooltip: context.l10n.invoicesEntryTooltip(count),
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        backgroundColor: scheme.primary,
        textColor: scheme.onPrimary,
        child: const Icon(Icons.receipt_long_outlined),
      ),
      onPressed: _openInvoices,
    );
  }
}

/// The two halves of the Invoices screen.
enum InvoicesSegment { toPay, sent }

/// Keys of the Invoices screen, for tests.
const Key invoicesSegmentsKey = ValueKey('invoices-segments');
const Key invoicesNewRequestKey = ValueKey('invoices-new-request');

/// Invoices to pay, oldest first, and the requests this wallet sent, under two segments with
/// live counts. Opening it and pulling down collect the contacts' mailboxes and drain the
/// payments address; the progress line shows for the first load only. With [segment], it
/// opens on that half; otherwise on To pay, or on Sent while there is nothing to pay and
/// something sent.
class InvoicesScreen extends ConsumerStatefulWidget {
  const InvoicesScreen({super.key, this.segment});

  final InvoicesSegment? segment;

  @override
  ConsumerState<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends ConsumerState<InvoicesScreen> {
  /// Keeps the time left current; the list changes it by the minute.
  late final Timer _tick = Timer.periodic(
    const Duration(seconds: 30),
    (_) => setState(() {}),
  );

  /// The user's choice, once they made one.
  late InvoicesSegment? _segment = widget.segment;

  @override
  void initState() {
    super.initState();
    _tick;
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    // Payments for requests this wallet sent come to the payments address.
    unawaited(ref.read(paymentsDrainProvider.notifier).drain());
    final mail = ref.read(pairingApiProvider);
    if (mail.supported) unawaited(mail.deliveryWake());
    try {
      await ref.read(pendingInvoicesProvider.notifier).refresh();
    } catch (_) {
      // The error line shows it.
    }
  }

  void _newRequest() => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const InvoiceRequestScreen()));

  void _pairedContacts() => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const InvoiceSettingsScreen()),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final invoices = ref.watch(pendingInvoicesProvider);
    final pairings = ref.watch(pairingsProvider).value ?? const <PairingRecord>[];
    final now = ref.watch(invoiceClockProvider)();
    final hidden = amountDisplay(ref).hidden;
    final toPay = [
      for (final i in invoices.value ?? const <PendingInvoice>[])
        if (!i.isExpiredAt(now)) i,
    ];
    final requests =
        ref.watch(issuedInvoicesProvider).value ?? const <IssuedInvoice>[];
    final contacts = ref.watch(contactsProvider).value ?? const <Contact>[];
    final segment =
        _segment ??
        (toPay.isEmpty && requests.isNotEmpty
            ? InvoicesSegment.sent
            : InvoicesSegment.toPay);

    Widget emptyState({
      required IconData icon,
      required String title,
      required String? caption,
      required String action,
      required VoidCallback onAction,
    }) => EmptyState(
      icon: Icon(icon),
      message: title,
      action: Column(
        children: [
          if (caption != null) ...[
            Text(
              caption,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: t.dim),
            ),
            const SizedBox(height: 16),
          ],
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: onAction,
            child: Text(action),
          ),
        ],
      ),
    );

    final List<Widget> rows = switch (segment) {
      InvoicesSegment.toPay when invoices.hasValue && toPay.isEmpty => [
        emptyState(
          icon: Icons.receipt_long_outlined,
          title: l.deskInvPayerEmptyText,
          caption: null,
          action: l.invoicesEmptyAction,
          onAction: _pairedContacts,
        ),
      ],
      InvoicesSegment.toPay => [
        for (final invoice in toPay)
          InvoiceRow(
            invoice: invoice,
            service: invoiceSenderName(l, pairings, contacts, invoice.pairingId),
            left: invoice.timeLeftAt(now),
            amount: shownEpic(l, invoice.amount, hidden: hidden),
          ),
      ],
      InvoicesSegment.sent when requests.isEmpty => [
        emptyState(
          icon: Icons.call_received,
          title: l.invoicesSentEmpty,
          caption: l.invoicesSentEmptyCaption,
          action: l.invoicesNewRequest,
          onAction: _newRequest,
        ),
      ],
      InvoicesSegment.sent => [
        for (final request in requests)
          RequestRow(
            request: request,
            payer: request.byFile
                ? l.reqByFile
                : payerName(
                    contacts,
                    request.payerAddress,
                    paired: request.pairingId == null ? null : ref.watch(pairingNameProvider(request.pairingId!)),
                  ),
            left: request.timeLeftAt(now),
            amount: shownEpic(l, request.amount, hidden: hidden),
          ),
      ],
    };

    ButtonSegment<InvoicesSegment> segmentOf(
      InvoicesSegment value,
      String label,
      int count,
    ) => ButtonSegment(
      value: value,
      label: Semantics(
        label: l.invoicesSegmentCount(label, count),
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 6),
            Text(
              localInt(l, count),
              style: TextStyle(fontFamily: t.monoFamily, fontSize: 13),
            ),
          ],
        ),
      ),
    );

    return SlotScaffold(
      // The first load only; a refresh after it keeps the list as it is.
      idle: invoices.isLoading && !invoices.hasValue
          ? SlotProgress(label: l.invoicesChecking)
          : null,
      // A page of its own: its header goes below the status bar, as on the other pages.
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KitPageHeader(
                  backLabel: l.phoneKitBack,
                  onBack: () => Navigator.of(context).maybePop(),
                  title: l.invoicesTitle,
                  onHelp: () => openHelp(context, HelpId.invoices),
                  bottomGap: 12,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 12, 8),
                  child: Row(children: [
                    Expanded(child: PhoneTourTarget(
                    id: 'tour-invoices-tabs',
                    child: SegmentedButton<InvoicesSegment>(
                    key: invoicesSegmentsKey,
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    segments: [
                      segmentOf(
                        InvoicesSegment.toPay,
                        l.invoicesToPaySection,
                        toPay.length,
                      ),
                      segmentOf(
                        InvoicesSegment.sent,
                        l.invoicesSegmentSent,
                        requests.length,
                      ),
                    ],
                    selected: {segment},
                    onSelectionChanged: (s) =>
                        setState(() => _segment = s.first),
                  ),
                  )),
                    // The header has no action slot: New invoice ends the tabs row, its 40 square on the gutter.
                    KitIconButton(key: invoicesNewRequestKey, icon: KitIcons.add, label: l.invoicesNewRequest, onPressed: _newRequest),
                  ]),
                ),
                if (invoices.hasError && !invoices.isLoading)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: ErrorText(describeError(l, invoices.error!)),
                        ),
                        TextButton(
                          onPressed: _refresh,
                          child: Text(l.commonRetry),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      // Pull to refresh works on an empty list too.
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 16),
                      children: rows,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
