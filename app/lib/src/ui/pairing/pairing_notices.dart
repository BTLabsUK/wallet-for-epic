// SPDX-License-Identifier: Apache-2.0
/// The pairing events as notices: docked under the app bar, one line, the next
/// step as its action. Mounted on home, so they show wherever the user is. A request that
/// arrives from an address not in Contacts is dismissed here, before anyone sees it.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../amount.dart';
import '../../connection_grace.dart';
import '../../connection_state.dart' show rawWalletStatusProvider, walletStatusProvider;
import '../status.dart' show EpicboxState;
import '../../contacts.dart';
import '../../listing_wind_down.dart' show listingWindDownProvider;
import '../../notice_digest.dart';
import '../../notice_digest_text.dart';
import '../../l10n.dart';
import '../../log.dart' show logInfo;
import '../../pairing_providers.dart';
import '../../pairing_text.dart';
import '../../presence/presence.dart' show Presence, presenceProvider;
import '../../relay_moves.dart' show relayMoveToAsk;
import '../../providers.dart' show homeProvider, noticeDigestProvider, pendingInvoicesProvider, sessionProvider;
import '../../settings_file/host_settings.dart' show appConfig;
import '../../scan/scan_checks.dart' show CodeOrigin;
import '../../wallet/wallet_notice.dart' show NoticeCertainty, WalletNoticeKind, noticeTone;
import '../../wallet_service.dart';
import '../common.dart';
import '../contact_page.dart';
import '../invoices_screen.dart';
import '../kept_messages_sheet.dart' show showKeptMessagesSheet;
import '../scan_route.dart' show showPairingSheet;
import 'invite_links.dart';
import 'pair_check.dart';
import 'pair_incoming.dart' show openPairingLink;
import 'relay_move_sheet.dart' show askPhoneRelayMove;

/// Screens and dialogs that show a pairing's words, or open them on its next answer, add a
/// test here while they are up: the "answered" and "paired" notices for an event one of them
/// handles would only repeat what it shows.
final Set<bool Function(PairingEvent e)> pairingWordsOnScreen = {};

/// Pages that show an event's news themselves (a contact's relay or keys on its page): the
/// notice would repeat it, with a way to the page that is already open.
final Set<bool Function(PairingEvent e)> pairingNewsOnScreen = {};

/// The tag of a contact's relay and keys notices: its page closes them when it opens.
String pairingContactNoticeTag(String pairingId) => 'pairing-contact:$pairingId';

/// How a digest counts the routine news of a contact; null for a notice that always shows alone.
HeldKind? heldKindOf(PairingEventKind kind) => switch (kind) {
  PairingEventKind.invoiceFromContact => HeldKind.invoice,
  PairingEventKind.requestWithdrawn => HeldKind.withdrawn,
  _ => null,
};

/// Whether [e] is an answer a screen already turns into the words check, or news an open page
/// already shows.
bool pairingEventOnScreen(PairingEvent e) =>
    ((e.kind == PairingEventKind.replied || e.kind == PairingEventKind.confirmed || e.kind == PairingEventKind.heard) &&
        pairingWordsOnScreen.any((handles) => handles(e))) ||
    pairingNewsOnScreen.any((shows) => shows(e));

/// Invites whose "No answer from" was said this session.
final Set<String> _noAnswerSaid = {};

/// A notice that is only logged: null, so none shows.
({String text, NoticeLevel level})? _logged(String what) {
  logInfo('pairing', what);
  return null;
}

/// The text and level of [e]'s notice, or null for an event that shows none.
({String text, NoticeLevel level})? pairingNoticeOf(AppLocalizations l, PairingEvent e) {
  final name = e.name;
  // A request of this wallet's that ran out unanswered: once per request, and only when it
  // has a name to say ("No answer from" alone said nothing). Its row stays.
  if (e.kind == PairingEventKind.failed && (e.failure ?? PairingFailure.invalid) == PairingFailure.noAnswer) {
    if (name.trim().isEmpty) return null;
    final id = e.pairingId;
    if (id != null && !_noAnswerSaid.add(id)) return null;
  }
  String epic(BigInt? a) => a == null ? '' : epicFor(l, a, unit: false);
  return switch (e.kind) {
    PairingEventKind.replied => (text: l.noticePairingReplied(name), level: NoticeLevel.success),
    PairingEventKind.confirmed => (text: l.noticePairingConfirmed(name), level: NoticeLevel.success),
    PairingEventKind.heard => (text: l.pairPairedWith(name), level: NoticeLevel.success),
    PairingEventKind.peerVerified => (text: l.pairConfirmedToo(name), level: NoticeLevel.info),
    PairingEventKind.ended => (text: pairingEndedText(l, e.endedReason ?? PairingEndReason.neverFinished, name), level: NoticeLevel.warning),
    PairingEventKind.failed => (text: pairingFailureText(l, e.failure ?? PairingFailure.invalid, name: name), level: NoticeLevel.warning),
    PairingEventKind.keysRestored => (text: '${l.contactKeysBack(name)} ${l.contactKeysBackBody}', level: NoticeLevel.success),
    PairingEventKind.keysChanged => (text: l.noticeKeysChanged(name), level: NoticeLevel.warning),
    // Nothing the user can do now, and nothing the app cannot do: the log keeps it.
    PairingEventKind.keyCheckRefused => _logged('old keys of a contact not checked (one check a day)'),
    // A contact's payment news is a report: its tone comes from the one notice model.
    PairingEventKind.invoiceFromContact => (text: l.noticeRequest(name, epic(e.amount)), level: noticeLevelOf(noticeTone(WalletNoticeKind.contactRequest, NoticeCertainty.reported))),
    PairingEventKind.homeRelayUnreachable => (text: l.noticeRelayDown(name), level: NoticeLevel.warning),
    PairingEventKind.outboxStuck => _logged('a message to a contact is retrying'),
    // Named when the contact is known; the general line when it is not.
    PairingEventKind.sealedUnopenable => (text: name.trim().isEmpty ? l.openSealedOtherTitle : l.noticeSealedUnopenable(name), level: NoticeLevel.warning),
    PairingEventKind.secondReply => (text: l.pairSecondReplyTitle(name), level: NoticeLevel.warning),
    PairingEventKind.duplicateRequests => (text: l.reqTwoSame(name, e.count, epic(e.amount)), level: NoticeLevel.warning),
    PairingEventKind.tooManyRequests => (text: l.noticeTooMany(name), level: NoticeLevel.warning),
    PairingEventKind.requestWithdrawn => (text: l.noticeWithdrew(name), level: NoticeLevel.info),
    PairingEventKind.unpaired => (text: l.noticeUnpaired(name), level: NoticeLevel.warning),
    PairingEventKind.eventsMissed => _logged('some updates were missed; the lists were read again'),
    // The payment's row, the contact page and the tracker move on by themselves.
    PairingEventKind.contactUpdated ||
    PairingEventKind.addressUpdated ||
    PairingEventKind.sealedReceived ||
    PairingEventKind.outboxDelivered ||
    PairingEventKind.paymentFinalized => null,
  };
}

/// Listens to the open wallet's pairing events and shows each as a notice with the screen its
/// next step lives on. Draws nothing.
class PairingNotices extends ConsumerStatefulWidget {
  const PairingNotices({super.key});

  @override
  ConsumerState<PairingNotices> createState() => _PairingNoticesState();
}

class _PairingNoticesState extends ConsumerState<PairingNotices> {
  /// The tick of the listings an earlier version made (`listing_wind_down.dart`): their drains,
  /// every `epicbox.collect_every_s` (LEPIC reads the mailboxes on its own). Nothing once they
  /// are ended.
  PollDriver? _listings;

  /// A service's relay move sheet is up: the next waits until it closes.
  bool _askingMove = false;

  Future<void> _windDown() async => ref.read(listingWindDownProvider)?.run();

  /// Every mailbox now, then the old listings, for an open. A return wakes the mailboxes
  /// through presence (presence/app_parts.dart) and only winds the listings down here.
  Future<void> _open() async {
    final api = ref.read(pairingApiProvider);
    if (api.supported) await api.deliveryWake(open: true);
    await _windDown();
  }

  void _startTick() {
    final boosts = ref.read(sessionProvider)?.boosts;
    if (boosts == null) return;
    _listings ??= PollDriver(
      boosts,
      Poller.relays,
      base: Duration(seconds: appConfig.number('epicbox.collect_every_s')),
      tick: () async {
        // Locked: the tick reads nothing.
        if (ref.read(sessionProvider) != null) await _windDown();
        return true;
      },
    );
    _listings!.start();
  }


  /// An incoming pair invite (a tapped link, a scheme open): the confirm sheet, never a
  /// pairing by itself.
  Future<void> _pairInvite(BuildContext _, InviteLink link) async {
    if (!mounted) return;
    // A core without pairing: the sheet that says so, never the pairing calls.
    if (!ref.read(pairingSupportedProvider)) return showPairingSheet(context, link.invite, origin: CodeOrigin.link);
    await openPairingLink(context, ref, link.invite, source: InviteSource.opened);
  }

  @override
  void dispose() {
    unregisterInviteHandler(InviteKind.pair, _pairInvite);
    _listings?.stop();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Home shows once the wallet is open or unlocked: every mailbox, then the tick.
    registerInviteHandler(InviteKind.pair, _pairInvite);
    // The listings' tick runs only in front.
    ref.listenManual(presenceProvider.select((p) => p.presence == Presence.front), (_, front) {
      if (!front) _listings?.stop();
    });
    ref.listenManual(presenceProvider.select((p) => p.returned), (_, _) {
      _startTick();
      _windDown().ignore();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _open().ignore();
    });
    _startTick();
    ref.listenManual<AsyncValue<PairingEvent>>(pairingEventsProvider, (_, next) {
      final e = next.value;
      if (e == null || !mounted) return;
      unawaited(_show(e));
    });
    // Reloading keeps the last value: a digest shows once.
    ref.listenManual<AsyncValue<NoticeDigest>>(noticeDigestProvider, (_, next) {
      final digest = next.value;
      if (digest != null && !next.isLoading && mounted) _showDigest(digest);
    });
    // A contact whose keys came back docks the notice on its page, whenever that opens.
    ref.listenManual(keysBackProvider, (_, _) {});
    // A service asks to move to another relay: the sheet, once.
    ref.listenManual(pairingsProvider, (_, next) {
      final records = next.value;
      if (records == null || !mounted) return;
      final move = relayMoveToAsk(records);
      if (move != null) unawaited(_askMove(move));
    }, fireImmediately: true);
  }

  Future<void> _askMove(PairingRecord p) async {
    if (_askingMove) return;
    _askingMove = true;
    try {
      // Out of initState (the listener fires at once): the sheet needs a built context.
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) await askPhoneRelayMove(context, ref, p);
    } finally {
      _askingMove = false;
    }
  }

  Future<void> _show(PairingEvent e) async {
    final l = context.l10n;
    // A payment from a contact, a withdrawn request or a mailbox payment's answer changes the
    // wallet's transactions.
    if (e.kind == PairingEventKind.sealedReceived ||
        e.kind == PairingEventKind.requestWithdrawn ||
        e.kind == PairingEventKind.paymentFinalized ||
        e.kind == PairingEventKind.eventsMissed) {
      ref.invalidate(homeProvider);
    }
    // A request from a contact: an open Invoices screen lists it now.
    if (e.kind == PairingEventKind.invoiceFromContact ||
        e.kind == PairingEventKind.requestWithdrawn ||
        e.kind == PairingEventKind.eventsMissed) {
      ref.read(pendingInvoicesProvider.notifier).reload().ignore();
    }
    final event = e;
    final notice = pairingNoticeOf(l, event);
    if (notice == null || pairingEventOnScreen(event)) return;
    // Item 11: no server warning during the connection grace after start and resume; the
    // contact's page still says it.
    if (event.kind == PairingEventKind.homeRelayUnreachable && ref.read(connectionGraceProvider)) return;
    // Nor while our own Epicbox connection is down (no network, say): the status at the top
    // already says so, and the contact's server is not the one to blame.
    if (event.kind == PairingEventKind.homeRelayUnreachable &&
        (ref.read(walletStatusProvider).epicbox != EpicboxState.online || ref.read(rawWalletStatusProvider).epicbox != EpicboxState.online)) {
      return;
    }
    // A message that could not be opened is news only when it is kept and can be opened from
    // the kept messages: otherwise nothing can be done, and the log has it.
    if (event.kind == PairingEventKind.sealedUnopenable) {
      var kept = false;
      try {
        kept = (await ref.read(pairingApiProvider).keptMessages()).isNotEmpty;
      } on Object {
        // Unknown: not shown.
      }
      if (!mounted) return;
      if (!kept) {
        logInfo('pairing', 'a message could not be opened and is not kept');
        return;
      }
    }
    final id = event.pairingId;
    // An answer or a confirm gives the record its words: the list read before the event does
    // not have them yet, and the action would be missing.
    if (id != null && (event.kind == PairingEventKind.replied || event.kind == PairingEventKind.confirmed)) {
      await ref.read(pairingsProvider.notifier).reload();
      if (!mounted) return;
    }
    final contactId = id == null ? null : ref.read(pairingByIdProvider(id))?.contactId;
    final contact = contactId == null
        ? null
        : (ref.read(contactsProvider).value ?? const <Contact>[]).where((c) => c.id == contactId).firstOrNull;
    // The navigator now, while this widget is mounted: the action may run after it was rebuilt
    // away, and a context of its own would then open nothing.
    final nav = Navigator.of(context);
    void push(Widget screen) => nav.push<void>(MaterialPageRoute<void>(builder: (_) => screen));
    final NoticeAction? action = switch (event.kind) {
      PairingEventKind.replied || PairingEventKind.confirmed when id != null && (ref.read(pairingByIdProvider(id))?.sas.isNotEmpty ?? false) =>
        NoticeAction(l.noticeCheckWords, () => push(CheckWordsScreen(pairingId: id))),
      PairingEventKind.sealedUnopenable => NoticeAction(l.noticeOpen, () => unawaited(showKeptMessagesSheet(nav.context))),
      PairingEventKind.keysChanged ||
      PairingEventKind.keysRestored ||
      PairingEventKind.homeRelayUnreachable ||
      PairingEventKind.heard ||
      PairingEventKind.peerVerified ||
      PairingEventKind.ended ||
      PairingEventKind.unpaired when contact != null =>
        NoticeAction(l.noticeOpen, () => push(ContactPage(contactId: contact.id, initial: contact))),
      PairingEventKind.invoiceFromContact ||
      PairingEventKind.duplicateRequests ||
      PairingEventKind.tooManyRequests => NoticeAction(l.noticeView, () => push(const InvoicesScreen())),
      _ => null,
    };
    final tag = switch (event.kind) {
      PairingEventKind.homeRelayUnreachable || PairingEventKind.keysChanged || PairingEventKind.keysRestored when id != null =>
        pairingContactNoticeTag(id),
      _ => null,
    };
    final notices = ref.read(noticeProvider.notifier);
    // Old keys not checked is news the user must not miss: it stays until closed.
    void show() => notices.show(
      notice.text,
      level: notice.level,
      action: action,
      tag: tag,
      event: true,
    );
    final held = heldKindOf(event.kind);
    if (held == null) return show();
    raiseNotice(ref.read(sessionProvider)?.checks.notices, HeldNotice(held, slateId: event.slateId, named: true, show: show));
  }

  /// The result of a run with several notices: one line that counts them, unfolding into one
  /// line per kind, each opening the place that lists what it counts.
  void _showDigest(NoticeDigest digest) {
    final l = context.l10n;
    final nav = Navigator.of(context);
    Widget placeOf(DigestPlace place) => switch (place) {
      DigestPlace.invoices => const InvoicesScreen(),
      DigestPlace.sentInvoices => const InvoicesScreen(segment: InvoicesSegment.sent),
    };
    ref.read(noticeProvider.notifier).show(
      noticeDigestText(l, digest),
      level: NoticeLevel.info,
      items: [
        for (final item in noticeDigestItems(l, digest))
          NoticeAction(item.text, () => nav.push<void>(MaterialPageRoute<void>(builder: (_) => placeOf(item.place)))),
      ],
      event: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the open wallet's wind-down of old listings alive while Home is up.
    ref.watch(listingWindDownProvider);
    return const SizedBox.shrink();
  }
}
