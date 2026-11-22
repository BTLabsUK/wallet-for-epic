/// The app's trust policy: which conveniences may be sent to or shown for a peer.
///
/// [Relationship] is what the user has with a contact. Every function here takes the facts it
/// needs and a clock, so it is pure.
///
/// Bits never relax a security check: a feature bit only decides whether a convenience is sent
/// to a wallet. Signatures, the address proof, the four words and sealed envelopes are checked
/// elsewhere and are never skipped because of anything in this file.
library;

import '../models.dart' show TxEntry, TxKind, TxStatus;

/// Feature registry (u32, only grows). Values are masks, not bit numbers.
const int featureMarker = 1 << 0;
const int featurePairRequests = 1 << 1;
const int featureAddressProof = 1 << 2;
const int featureStatusNotices = 1 << 3;
/// Bit 4 (linked-device forwarding) is reserved and never claimed: both linked devices run the
/// same release, so forwarding needs no capability check.
const int featureLinkedDevicesReserved = 1 << 4;
/// Bit 5 was claimed up to 26.11.5 by wallets that could be listed at a paired service. It is
/// reserved and never claimed or read now.
const int featureListingReserved = 1 << 5;

/// Profile registry (u32, only grows; a bit is never reused): what a contact's card says about
/// its owner (card tag `0x80`, docs/design/peer-profile.md 3.3). A bit only takes an offer away
/// or changes wording; unknown bits are kept and ignored.
const int profileNoPayments = 1 << 0;
const int profileAutomated = 1 << 1;

/// The contact's card says it takes no payments: no Send or Request, its address refused.
bool statedNoPayments(int profile) => profile & profileNoPayments != 0;

/// The contact's card says it is automated: wording only.
bool statedAutomated(int profile) => profile & profileAutomated != 0;

/// The host bits (4 and 5) this build claims to other LEPIC wallets: one constant of the build,
/// the same for every user, never a setting (LEPIC's `WalletConfig.host_features`). Neither is
/// claimed (above).
const int appHostFeatures = 0;

/// A mailbox send with no answer for this long offers "Cancel and send to their public Epicbox address".
const Duration mailboxUnansweredAfter = Duration(hours: 24);

/// At this age an unanswered mailbox send is gone from the relay; Cancel becomes the main action.
const Duration mailboxGoneAfter = Duration(days: 7);

/// A paired contact not heard from for this long shows "Not heard from … since".
const Duration notHeardAfter = Duration(days: 90);

enum RelationshipKind { none, contact, paired, verified, keysChanged, ended }

enum EndedReason { mismatch, cancelled, unpaired, expired, notHeard }

/// What the user has with a contact, derived by the app from its address book and the pairing.
class Relationship {
  const Relationship(
    this.kind, {
    this.waiting = false,
    this.endedReason,
    this.hasEpicboxAddress = false,
    this.peerFeatures = 0,
    this.peerProfile = 0,
  });

  const Relationship.none() : this(RelationshipKind.none);

  final RelationshipKind kind;

  /// A pairing that was started and is not answered yet (a sub-state of [RelationshipKind.contact]).
  final bool waiting;

  /// Only for [RelationshipKind.ended].
  final EndedReason? endedReason;

  /// The contact has an Epicbox address (proven, or from the address book).
  final bool hasEpicboxAddress;

  /// The peer's `0x82` kept in the pairing record (0 for a record without one).
  final int peerFeatures;

  /// The profile word of the contact's card (0 for none); see [profileNoPayments].
  final int peerProfile;

  bool get inContacts => kind != RelationshipKind.none;
  bool get isPaired =>
      kind == RelationshipKind.paired || kind == RelationshipKind.verified;
  bool get isContactOnly => kind == RelationshipKind.contact;
}

/// The contact line the page shows, if any.
enum ContactLineKind { none, notHeardSince }

class ContactLine {
  const ContactLine(this.kind, [this.since]);
  const ContactLine.none() : this(ContactLineKind.none);

  final ContactLineKind kind;

  /// The date for [ContactLineKind.notHeardSince].
  final DateTime? since;
}

/// Where an unanswered mailbox send stands.
enum MailboxSendStage { waiting, notAnswered, neverPickedUp }

/// How an unanswered mailbox send stands, by the time since it was sent.
MailboxSendStage mailboxSendStage(DateTime sentAt, DateTime now) {
  final age = now.difference(sentAt);
  if (age >= mailboxGoneAfter) return MailboxSendStage.neverPickedUp;
  if (age >= mailboxUnansweredAfter) return MailboxSendStage.notAnswered;
  return MailboxSendStage.waiting;
}

/// Is "Cancel and send to their public Epicbox address" offered for a mailbox send made at [sentAt]: unanswered for
/// 24 hours, the contact paired or verified, and an Epicbox address known. No compatibility
/// needed: the new send is an ordinary slate.
bool mayCancelAndSendByEpicbox(Relationship r, DateTime sentAt, DateTime now) =>
    r.isPaired &&
    r.hasEpicboxAddress &&
    mailboxSendStage(sentAt, now) != MailboxSendStage.waiting;

/// Why Send starts on the public address for a paired contact, in the order they are checked.
enum PlainReason { none, notHeard, unanswered, notAnswering, relayDown }

/// Where Send stands on the paired address for a contact: not offered at all, on, or offered but
/// starting on the public address for [reason]. [since] is the date of [PlainReason.notHeard]
/// and [PlainReason.unanswered]. [serverDown]: the paired address starts selected although its
/// Epicbox server is not answering, because the public address uses the same server; Send warns
/// about the server on either option.
class MailboxDefault {
  const MailboxDefault.hidden() : offered = false, reason = PlainReason.none, since = null, serverDown = false;
  const MailboxDefault.on({this.serverDown = false}) : offered = true, reason = PlainReason.none, since = null;
  const MailboxDefault.off(this.reason, [this.since]) : offered = true, serverDown = false;

  final bool offered;
  final PlainReason reason;
  final DateTime? since;
  final bool serverDown;

  bool get on => offered && reason == PlainReason.none;
}

/// The route rule: whether Send offers the paired address for a payment to a contact, and which
/// address the selector starts on. Hidden unless the contact is paired or verified, the card opens
/// sealed and Epicbox is [online]. The "Seal transaction files" switch does not gate it.
/// [relayDown]: the pairing's Epicbox server is not answering; with [relayShared] (the contact's
/// public address lives on the same server) the public address is no better, so the paired
/// address stays the start and the result carries [MailboxDefault.serverDown].
MailboxDefault mailboxDefault({
  required Relationship r,
  required bool opensSealed,
  required bool online,
  required DateTime now,
  DateTime? lastSealedIn,
  DateTime? unansweredSince,
  bool notAnswering = false,
  bool relayDown = false,
  bool relayShared = false,
}) {
  if (!r.isPaired || !opensSealed || !online) return const MailboxDefault.hidden();
  final line = contactLine(r, now, lastSealedIn: lastSealedIn);
  switch (line.kind) {
    case ContactLineKind.notHeardSince:
      return MailboxDefault.off(PlainReason.notHeard, line.since);
    case ContactLineKind.none:
      break;
  }
  if (unansweredSince != null) return MailboxDefault.off(PlainReason.unanswered, unansweredSince);
  if (notAnswering) return const MailboxDefault.off(PlainReason.notAnswering);
  if (relayDown) return relayShared ? const MailboxDefault.on(serverDown: true) : const MailboxDefault.off(PlainReason.relayDown);
  return const MailboxDefault.on();
}

/// The oldest of [sentAt] (the send times of the sends still waiting through one pairing) that
/// is at least [mailboxUnansweredAfter] old with no sealed message from the contact since; else null.
DateTime? mailboxUnansweredAmong(Iterable<DateTime> sentAt, DateTime? lastSealedIn, DateTime now) {
  DateTime? oldest;
  for (final at in sentAt) {
    if (now.difference(at) < mailboxUnansweredAfter) continue;
    if (lastSealedIn != null && !lastSealedIn.isBefore(at)) continue;
    if (oldest == null || at.isBefore(oldest)) oldest = at;
  }
  return oldest;
}

/// Send time of the oldest outgoing send through [pairingId] that is awaitingRecipient, at least
/// [mailboxUnansweredAfter] old, with [lastSealedIn] null or before it; else null. Cancelled,
/// declined, confirming and confirmed sends never count.
DateTime? mailboxUnansweredSince(Iterable<TxEntry> txs, String pairingId, DateTime? lastSealedIn, DateTime now) =>
    mailboxUnansweredAmong([
      for (final t in txs)
        if (t.pairingId == pairingId && t.kind == TxKind.sent && t.status == TxStatus.awaitingRecipient)
          DateTime.fromMillisecondsSinceEpoch(t.createdAtUnix * 1000, isUtc: true),
    ], lastSealedIn, now);

/// The line for the contact page. [lastSealedIn] is when a sealed envelope from the contact
/// last opened. "Not heard from" needs a paired or verified contact and 90 days since then.
ContactLine contactLine(
  Relationship r,
  DateTime now, {
  DateTime? lastSealedIn,
}) {
  if (!r.isPaired || statedAutomated(r.peerProfile)) return const ContactLine.none();
  if (lastSealedIn != null && now.difference(lastSealedIn) > notHeardAfter) {
    return ContactLine(ContactLineKind.notHeardSince, lastSealedIn);
  }
  return const ContactLine.none();
}
