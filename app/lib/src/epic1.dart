// SPDX-License-Identifier: Apache-2.0
/// epic1 payments (`/tmp/epic-build/epictx/ui-spec.md`): epic1 links,
/// in-person codes and `.epictx` files, as the app sees them.
///
/// A session with them implements [Epic1Capable]; [Epic1Of.epic1] reads its [Epic1Wallet], null for one
/// without (older fakes, a locked wallet). [LepicWalletSession] runs it on LEPIC, which picks the
/// relay mode itself (the NetGate mode, as for other relay calls); [FakeEpic1] answers in tests
/// and the desktop mock.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'history/domain_check_book.dart' show DomainCheckLog, MemoryDomainCheckLog;
import 'mailbox_list.dart';
import 'models.dart';
import 'recipient.dart' show epic1Shaped;
import 'wallet_service.dart' show WalletSession, fakeTx;

export 'mailbox_list.dart';

/// The stage of an in-person code: a send to receive ([send], S1) or a request to pay
/// ([request], I1).
enum InPersonStage { send, request }

/// The relay an in-person answer is posted to.
class Epic1Host {
  const Epic1Host({required this.host, required this.port, this.localNetwork = false});

  final String host;
  final int port;

  /// An address on the local network rather than the internet.
  final bool localNetwork;

  /// `host` alone for port 443, otherwise `host:port`, as the UI shows it.
  String get label => port == 443 ? host : '$host:$port';

  @override
  bool operator ==(Object other) =>
      other is Epic1Host && other.host == host && other.port == port && other.localNetwork == localNetwork;

  @override
  int get hashCode => Object.hash(host, port, localNetwork);
}

/// The epic1 address as a link, from [Epic1Wallet.publicLink], or a request link from
/// [Epic1Wallet.makeLink].
class Epic1LinkMade {
  const Epic1LinkMade({required this.link, required this.qr, required this.address});

  /// The link text, `epic:epic1…`, to copy or share.
  final String link;

  /// The text drawn as the link's QR code: the core's short text (the address and the amount,
  /// in upper case for a link with neither an amount nor a server), or the whole [link] when it
  /// carries a message ([epic1RequestQrText]).
  final String qr;

  /// The epic1 address the link pays.
  final String address;
}

/// The text a link's QR code draws. The core's short text [qr] leaves the message out, so a
/// link with a [message] draws the whole [link]: the payer's Send then gets the message (a
/// merchant's Payment ID) with the amount.
String epic1RequestQrText({required String link, required String qr, String? message}) =>
    (message?.trim().isNotEmpty ?? false) ? link : qr;

/// What a link asks, from [Epic1Wallet.readLink]. Nothing is stored.
class Epic1LinkInfo {
  const Epic1LinkInfo({required this.address, this.amount, this.message, this.label, this.httpHost});

  final String address;

  /// The amount asked, in base units; null when the payer chooses it.
  final BigInt? amount;

  /// The payee's message, shown as quoted text.
  final String? message;
  final String? label;

  /// The host of the link's first `http` or `tor` entry, shown before the user pays; null when
  /// the payment goes to the payee's mailbox on the wallet's relays.
  final String? httpHost;
}

/// The longest message, in characters, a link or an epic1 payment takes on screen.
const int epic1MessageMax = 120;

/// A payment to an epic1 link, from [Epic1Wallet.payLink].
class Epic1Payment {
  const Epic1Payment({required this.txId, required this.slateId, required this.address, this.delivered = true});

  final int txId;
  final String slateId;
  final String address;

  /// Whether a server took the payment. When false it is stored, and only Send again sends it.
  final bool delivered;
}

/// An answer this wallet made to a payment that came to one of its links.
class Epic1Answer {
  const Epic1Answer({required this.txId, required this.slateId, required this.mailbox, required this.posted});

  final int txId;
  final String slateId;

  /// The relay the answer goes to: the one the payment was read from.
  final String mailbox;
  final bool posted;
}

/// The most mailboxes a wallet's list holds.
const int mailboxMax = 16;

/// What a mailbox row shows: connected with or without push, known to offer no push (the wallet
/// does not use it), not answering, or not tried yet in this session.
enum MailboxState { ok, noPush, noMux, down, connecting }

/// How a mailbox has answered in this session.
class MailboxHealth {
  const MailboxHealth({this.push, this.noMux = false, this.lastSuccess, this.failures = 0, this.lastError});

  /// Whether the mailbox offered to tell the wallet when mail arrives; null before it greeted.
  final bool? push;

  /// The mailbox is known to offer no push (mux/1): it can be reached, but the wallet posts no
  /// epic1 mail there and reads no slot on it. Not the same as a mailbox that does not answer.
  final bool noMux;

  /// The last read or post that worked; null while none has.
  final DateTime? lastSuccess;

  /// Failures since [lastSuccess].
  final int failures;

  /// The last error as the mailbox gave it.
  final String? lastError;
}

/// A mailbox of the wallet's list, from [Epic1Wallet.mailboxes].
class Mailbox {
  const Mailbox({required this.host, required this.origin, this.health = const MailboxHealth(), this.names = const []});

  /// `host`, or `host:port` off 443.
  final String host;
  final MailboxOrigin origin;
  final MailboxHealth health;

  /// Every name the list holds for it: more than [host] when one server is listed twice
  /// (`mailboxRows`).
  List<String> get hosts => names.isEmpty ? [host] : names;
  final List<String> names;

  MailboxState get state => switch (health) {
    MailboxHealth(noMux: true) => MailboxState.noMux,
    MailboxHealth(failures: > 0) => MailboxState.down,
    MailboxHealth(lastSuccess: null) => MailboxState.connecting,
    MailboxHealth(push: true) => MailboxState.ok,
    _ => MailboxState.noPush,
  };
}

/// The test of a mailbox before it is added: a secure connection, then the Epicmail greeting,
/// then whether it offers push. A step after a failed one is not checked (null).
class MailboxProbe {
  const MailboxProbe({required this.tls, this.greeting, this.push});

  final bool tls;
  final bool? greeting;

  /// Whether the mailbox offered push; null when the greeting did not come.
  final bool? push;

  bool get passed => tls && greeting == true && push == true;
}

/// The user's edits of the default list, which the app stores (`settings.toml [mailboxes]`).
class MailboxEdit {
  const MailboxEdit({this.added = const [], this.removed = const []});

  final List<String> added;
  final List<String> removed;
}

/// A mailbox added: its test result and the edits to store.
class MailboxAdded {
  const MailboxAdded({required this.probe, required this.edit});

  final MailboxProbe probe;
  final MailboxEdit edit;
}

/// [Epic1Wallet.addMailbox] without `anyway` for a mailbox that did not pass the test: nothing
/// was added.
class MailboxProbeFailed extends WalletError {
  const MailboxProbeFailed(this.host, this.probe, {super.message = 'mailbox did not pass the test'})
    : super(kind: WalletErrorKind.mailboxProbeFailed);

  /// The mailbox as it was typed.
  final String host;
  final MailboxProbe probe;
}

/// A pay that found no default mailbox in the payer's list: nothing was sent. [shipped] is the
/// default list, empty when the core did not give it.
class NoSharedMailbox extends WalletError {
  const NoSharedMailbox(this.shipped, {super.message = 'no shared mailbox'}) : super(kind: WalletErrorKind.noSharedMailbox);

  final List<String> shipped;
}

/// A `.epictx` file or `BEGINEPICTX.` text opened by [Epic1Wallet.openEpictx].
class EpictxOpened {
  const EpictxOpened({this.contactId, required this.native, required this.slateJson, this.reference, this.expires});

  /// The paired contact whose signature it carries; null for an anonymous one.
  final String? contactId;

  /// The body is a `lepic.v1` slate.
  final bool native;

  /// The slate as JSON, for [WalletSession.inspectSlate] and the existing receive/finalize.
  final String slateJson;

  /// The sender's own reference, shown and never trusted.
  final String? reference;

  /// When the sender stops honouring it; advisory.
  final DateTime? expires;
}

/// An in-person code to show, from [Epic1Wallet.inPersonRequest] or [Epic1Wallet.inPersonSend].
class InPersonCodeMade {
  const InPersonCodeMade({required this.txId, required this.slateId, required this.bytes, required this.ttlCutoff, this.mailbox});

  final int txId;
  final String slateId;

  /// The raw code: one byte-mode QR code, or the parts [Epic1Wallet.qrParts] gives.
  final Uint8List bytes;

  /// The code is good until this height (expiry line: blocks left from the tip).
  final BigInt ttlCutoff;

  /// `domain:port` of the reply mailbox the code names; null when the answer comes back by
  /// scan or paste.
  final String? mailbox;

  /// The code as text to copy, paste and show beside the QR (desktop has no scanner).
  String get text => base64Url.encode(bytes);
}

/// The domain a checkout request is signed for, as the code claims it: shown as the payee's
/// only after [Epic1Wallet.inPersonRequestVerify] gives [InPersonDomainState.checked].
class InPersonClaim {
  const InPersonClaim({required this.domain, required this.key});

  final String domain;

  /// The key that signed the code, as 64 hex digits.
  final String key;
}

/// A route a checkout request names beside its mailbox: the shop's own host, `http` or `tor`.
class InPersonRoute {
  const InPersonRoute({required this.method, required this.value});

  final String method;
  final String value;

  /// The shop's own host (`http` or `tor`); the reply mailbox's route is `epicbox`.
  bool get isDirect => method == 'http' || method == 'tor';
}

/// What the core made of the domain's file for a code ([Epic1Wallet.inPersonRequestVerify]).
enum InPersonDomainState { unsigned, checked, refused }

/// [InPersonDomainState] with the domain the code names and, when refused, why (a snake_case
/// word such as `bad_signature`).
class InPersonDomainCheck {
  const InPersonDomainCheck({required this.state, this.domain, this.reason});

  final InPersonDomainState state;
  final String? domain;
  final String? reason;
}

/// What one route did with a posted answer.
enum InPersonRouteOutcome { accepted, refused, failed }

class InPersonRoutePost {
  const InPersonRoutePost({required this.route, required this.outcome, this.reason});

  final InPersonRoute route;
  final InPersonRouteOutcome outcome;

  /// For a refusal, the shop's reason when it gave one: `already_finalized`, `expired`,
  /// `inputs_spent`, `bad_answer` or `cancelled`; for a failure, what went wrong.
  final String? reason;
}

/// An answer posted by [Epic1Wallet.inPersonPost].
class InPersonPosted {
  const InPersonPosted({required this.checkCode, this.routes = const []});

  /// Four digits shown only now, after posting.
  final String checkCode;

  /// One per route, the reply mailbox first, then each direct route.
  final List<InPersonRoutePost> routes;

  bool get anyAccepted => routes.isEmpty || routes.any((r) => r.outcome == InPersonRouteOutcome.accepted);

  /// The shop's own routes, without the reply mailbox.
  Iterable<InPersonRoutePost> get direct => routes.where((r) => r.route.isDirect);

  /// The shop's first refusal on a direct route, whatever the mailbox did: the payment is to be
  /// cancelled. The shop's word is final (a duplicate of the answer it took is accepted, so
  /// `already_finalized` means another answer won). Null when no direct route refused, or when
  /// one of them took the answer.
  InPersonRoutePost? get refusal {
    if (direct.any((r) => r.outcome == InPersonRouteOutcome.accepted)) return null;
    return direct.where((r) => r.outcome == InPersonRouteOutcome.refused).firstOrNull;
  }

  /// Nothing took the answer and every direct route was an `http` one left untried because the
  /// wallet reaches relays over Tor only: Retry cannot work while that mode holds.
  bool get torOnlyUnreachable =>
      !anyAccepted &&
      direct.isNotEmpty &&
      direct.every((r) => r.outcome == InPersonRouteOutcome.failed && r.reason == inPersonTorExpected);
}

/// The reason LEPIC gives an `http` route it did not try in Tor-only mode.
const String inPersonTorExpected = 'tor_expected';

/// A scanned or pasted code, from [Epic1Wallet.inPersonRead]. Nothing is stored.
class InPersonCodeInfo {
  const InPersonCodeInfo({required this.slateId, required this.stage, required this.amount, this.fee, this.message, required this.ttlCutoff, this.mailbox, this.claim, this.direct = const []});

  final String slateId;
  final InPersonStage stage;
  final BigInt amount;

  /// The fee of the send; for a request, the estimated fee of paying it (null: no estimate).
  final BigInt? fee;
  final String? message;
  final BigInt ttlCutoff;

  /// The mailbox the answer is posted to; null when it is shown back.
  final Epic1Host? mailbox;

  /// The domain a checkout request claims; null for a code without one.
  final InPersonClaim? claim;

  /// The shop's own routes the answer is also posted to.
  final List<InPersonRoute> direct;
}

/// The answer to a scanned code, from [Epic1Wallet.inPersonReceive] or [Epic1Wallet.inPersonPay].
/// It is stored.
class InPersonAnswerMade {
  const InPersonAnswerMade({required this.txId, required this.slateId, required this.envelope, required this.armored, required this.checkCode, this.mailbox}) : again = false;

  /// The answer of a payment made before that the wallet does not give out: it can still send it
  /// ([Epic1Wallet.inPersonPost]), but there is nothing to show.
  InPersonAnswerMade.again({required this.txId, required this.slateId, this.mailbox}) : envelope = Uint8List(0), armored = '', checkCode = '', again = true;

  final int txId;
  final String slateId;

  /// The sealed answer to show back as a QR code when [mailbox] is null.
  final Uint8List envelope;

  /// [envelope] as `BEGINEPICTX.` text, to copy.
  final String armored;

  /// The four digits of [envelope]. Shown only once the other phone has the answer: seen earlier,
  /// they let someone else make an answer with the same digits.
  final String checkCode;

  final Epic1Host? mailbox;

  /// No new payment: the one made before, whose [envelope], [armored] and [checkCode] are empty.
  final bool again;

  /// The code named no server, so the answer goes back as a QR code and is posted nowhere.
  bool get byQr => !again && mailbox == null;
}

/// One answer taken for a code this wallet showed.
class InPersonAnswer {
  const InPersonAnswer({required this.number, required this.checkCode, required this.sameCode, required this.receivedAt});

  /// From 1.
  final int number;
  final String checkCode;

  /// An earlier answer had the same check code: show "Two devices answered with the same code."
  final bool sameCode;
  final DateTime receivedAt;
}

/// A code this wallet showed and the answers taken for it, from [Epic1Wallet.inPersonAnswers].
class InPersonStatus {
  const InPersonStatus({required this.txId, required this.slateId, required this.stage, required this.ttlCutoff, this.mailbox, this.closed = false, this.finalized, this.answers = const []});

  final int txId;
  final String slateId;
  final InPersonStage stage;
  final BigInt ttlCutoff;
  final String? mailbox;

  /// An answer is stored: the code is not shown any more, the check may still wait.
  final bool closed;

  /// The number of the answer finalized.
  final int? finalized;
  final List<InPersonAnswer> answers;
}

/// An answer taken by [Epic1Wallet.inPersonTake] (pasted or scanned back). Nothing finalized.
class InPersonTaken {
  const InPersonTaken({required this.txId, required this.slateId, required this.stage, required this.answer, required this.checkCode, this.sameCode = false, this.duplicate = false});

  final int txId;
  final String slateId;
  final InPersonStage stage;

  /// The answer's number, for [Epic1Wallet.inPersonFinalize].
  final int answer;
  final String checkCode;
  final bool sameCode;

  /// The same answer was taken before; nothing new was stored.
  final bool duplicate;
}

/// The parts of an animated QR code read so far, from [Epic1Wallet.qrRead].
class InPersonQrProgress {
  const InPersonQrProgress({required this.complete, required this.received, required this.total, this.bytes});

  final bool complete;
  final int received;
  final int total;

  /// Once [complete]: the code or answer for [Epic1Wallet.inPersonRead] or
  /// [Epic1Wallet.inPersonTake].
  final Uint8List? bytes;
}

/// The epic1 calls of an open wallet (spec section 5). Errors are [WalletError]s with the
/// kinds of spec section 6 (`WalletErrorKind.epic1CannotPay` …).
abstract interface class Epic1Wallet {
  // Links.

  /// The public address (index 0) as a link without an amount: Receive shows it, and no new
  /// address is issued for it.
  Future<Epic1LinkMade> publicLink();

  /// Makes a request link: the address asking [amount] (null: any amount) with [message]. Nothing
  /// is stored, and the payer may change both.
  Future<Epic1LinkMade> makeLink({BigInt? amount, String? message});

  /// Reads a pasted or scanned link. Throws notAnEpic1Link, epic1WrongNetwork, epic1CannotPay.
  Future<Epic1LinkInfo> readLink(String link);

  /// Pays [link] [amount] with [message], once the review showed them and the payee. The
  /// payment goes to the payee's mailbox on every relay of the list.
  Future<Epic1Payment> payLink({
    required String link,
    BigInt? amount,
    required BigInt minimumConfirmations,
    String? message,
    SendOptions? options,
  });

  /// Answers made to payments that came to this wallet's links.
  Future<List<Epic1Answer>> answers();

  /// Reads the delivery mailboxes of the account's addresses once after a restore; the count found.
  Future<int> restore();

  // Mailboxes.

  /// Sets the wallet's mailbox list: [shipped] plus [added] minus [removed]. It applies to the
  /// running session at once; the app stores [added] and [removed].
  void setMailboxes({required List<String> shipped, required List<String> added, required List<String> removed});

  /// The list, defaults first, each with its origin and health.
  List<Mailbox> mailboxes();

  /// An event each time the list or a mailbox's health changes: [mailboxes] may read
  /// differently.
  Stream<void> mailboxesChanged();

  /// The wallet found no mailbox of the list answering, and none has come back since.
  bool noneReachable();

  /// Tests [host] and adds it; the edits to store. Throws [MailboxProbeFailed] when it did not
  /// pass and [anyway] is false, mailboxLocal for a local or private address, mailboxFull at
  /// [mailboxMax], invalidArgument for a host that is not `host` or `host:port`.
  Future<MailboxAdded> addMailbox(String host, {bool anyway = false});

  /// Removes [host]; the edits to store. Throws mailboxLast for the only mailbox.
  Future<MailboxEdit> removeMailbox(String host);

  // Files.

  /// Opens a `.epictx` file's text or pasted `BEGINEPICTX.` text.
  Future<EpictxOpened> openEpictx(String text);

  // In person.

  /// "Request in person": a request code for [amount]. [ttlBlocks] null is LEPIC's 30.
  Future<InPersonCodeMade> inPersonRequest({required BigInt amount, String? message, int? ttlBlocks});

  /// "Pay in person": a send code for [amount]. Inputs stay locked until an answer is
  /// finalized, the code expires or it is cancelled.
  Future<InPersonCodeMade> inPersonSend({required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options});

  /// Reads a scanned or pasted code (raw bytes, or [InPersonCodeMade.text] decoded).
  Future<InPersonCodeInfo> inPersonRead(List<int> code, {required BigInt minimumConfirmations, SendOptions? options});

  /// Receives a send code: the answer to show or post.
  Future<InPersonAnswerMade> inPersonReceive(List<int> code, {String? message});

  /// Pays a request code for exactly [amount], the amount shown.
  Future<InPersonAnswerMade> inPersonPay(List<int> code, {required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options});

  /// Posts a stored answer to the mailbox its code named and to each direct route. Returns its
  /// check code (four digits shown to the user only now, after posting; the other side
  /// finalizes the answer showing the same) and what each route did. Refusals cancel nothing.
  Future<InPersonPosted> inPersonPost({required String slateId});

  /// The answer stored for a payment, to show it again: nothing is posted. Throws codeExpired
  /// when there is none, and what [inPersonPost] throws once the payment ended or passed its limit.
  Future<InPersonAnswerMade> inPersonAnswer(String slateId);

  /// The code an `epiccash://invoice/1/…` link carries. Throws invalidArgument for text that
  /// is no invoice link or over 8 KiB, invalidSlate for a payload that is not a request.
  Uint8List inPersonLinkParse(String text);

  /// Whether [file], fetched from the domain [code]'s claim names, proves that claim.
  InPersonDomainCheck inPersonRequestVerify(List<int> code, List<int> file);

  /// This wallet's record of checkout requests paid and the key each requester's domain
  /// showed, kept in the wallet's meta store.
  DomainCheckLog get checkoutLog;

  /// The answers taken so far for a code this wallet showed (the pairing collect fetches
  /// them from the reply mailbox).
  Future<InPersonStatus> inPersonAnswers(String slateId);

  /// Takes an answer scanned or pasted back (its bytes, or `BEGINEPICTX.` text as UTF-8).
  Future<InPersonTaken> inPersonTake(List<int> answer);

  /// "Matches": finalizes answer [answer] and posts it. The code takes no more answers.
  Future<TxEntry> inPersonFinalize({required String slateId, required int answer});

  /// The parts of an animated QR code for [bytes] (code or answer); one part when it fits.
  List<String> qrParts(List<int> bytes);

  /// Reads the distinct QR texts scanned so far, in any order.
  InPersonQrProgress qrRead(List<String> parts);
}

/// A session that holds epic1 calls: the LEPIC session and [FakeWalletSession].
abstract interface class Epic1Capable {
  Epic1Wallet? get epic1Wallet;
}

extension Epic1Of on WalletSession {
  /// This session's epic1 calls, or null for one without them.
  Epic1Wallet? get epic1 {
    // A pattern, not `is`, as in PushOf (wallet_service.dart).
    if (this case final Epic1Capable c) return c.epic1Wallet;
    return null;
  }
}

/// Whether [text] looks like an epic1 link (`epic:epic1…` or a bare `epic1…` address; `tepic1`
/// on the test network), for routing what is typed, pasted or scanned.
/// LEPIC's [Epic1Wallet.readLink] is the real check.
bool looksLikeEpic1Link(String text) => epic1Shaped(text);

/// [text] cut in the middle to [keep] characters: the scheme and start, then the end.
String shortMiddle(String text, {int keep = 44}) {
  if (text.length <= keep) return text;
  final head = (keep * 0.6).round();
  return '${text.substring(0, head)}…${text.substring(text.length - (keep - head - 1))}';
}

/// Whether [text] is a `BEGINEPICTX.` armored envelope (an epic1 file or answer).
bool looksLikeEpictx(String text) => text.trimLeft().startsWith('BEGINEPICTX.');

/// [Epic1Wallet] in memory, for widget tests and the desktop mock. Nothing touches the
/// network; calls succeed unless a test sets [failNext].
class FakeEpic1 implements Epic1Wallet {
  /// The next call throws this, once.
  WalletError? failNext;

  /// Addresses [readLink] refuses as made by an older wallet version, as LEPIC does.
  final Set<String> olderAddresses = {};

  /// In-person codes and answers name no Epicbox server: the answer goes by scan or paste.
  bool inPersonNoMailbox = false;

  /// Holds [inPersonRead] until a test completes it.
  Completer<void>? inPersonReadHold;

  /// Holds [inPersonPost] until a test completes it (or completes it with an error).
  Completer<void>? inPersonPostHold;

  /// [inPersonAnswers] and [inPersonPost] fail as a server that does not answer.
  bool inPersonServerDown = false;

  /// [inPersonTake] gets an answer the mailbox already brought: like LEPIC it returns the
  /// earlier record, adding none.
  bool inPersonTakeKnown = false;

  /// The height a new in-person code expires at.
  BigInt inPersonCutoff = BigInt.from(1030);

  /// The claim [inPersonRead] reports, and the verdict [inPersonRequestVerify] gives.
  InPersonClaim? inPersonClaim;

  /// The fee [inPersonRead] names for a request; null: the read could not tell it.
  BigInt? inPersonFee = BigInt.from(700000);
  InPersonDomainCheck inPersonVerdict = const InPersonDomainCheck(state: InPersonDomainState.checked, domain: 'shop.example');

  /// The routes [inPersonPost] reports; none for a plain code.
  List<InPersonRoutePost> inPersonRoutes = const [];

  /// The code [inPersonLinkParse] returns: a request.
  Uint8List inPersonLinkCode = Uint8List.fromList([1, 2, 3]);

  /// The list as [setMailboxes], [addMailbox] and [removeMailbox] leave it.
  List<String> mailboxShipped = const [];
  List<String> mailboxAdded = const [];
  List<String> mailboxRemoved = const [];

  /// The health [mailboxes] reports per host ([mailboxKey]); not tried yet when absent.
  final Map<String, MailboxHealth> mailboxHealth = {};

  /// The test result [addMailbox] gets per host ([mailboxKey]); passed when absent.
  final Map<String, MailboxProbe> mailboxProbes = {};

  /// Holds [addMailbox]'s test until a test completes it.
  Completer<void>? probeHold;

  /// The hosts [addMailbox] was given, with `anyway`, in order.
  final List<({String host, bool anyway})> mailboxAdds = [];

  /// Mailboxes [addMailbox] put in the list, and their count at the last [NoSharedMailbox]: a
  /// pay with no default mailbox fails until one is added after it, as LEPIC accepts the
  /// payee's mailbox once added.
  int _mailboxesSaved = 0;
  int? _noSharedAt;

  /// What [mailboxesChanged] gives.
  final StreamController<void> mailboxChanges = StreamController<void>.broadcast();

  /// The message each [payLink] sent, as LEPIC reads its argument: null takes the link's
  /// message, an empty one sends none.
  final List<String?> sentMessages = [];

  /// What [readLink] reports as the host of the link's `http` entry; none by default.
  String? linkHttpHost;

  /// What [readLink] reports as the message of a link that carries none; none by default.
  String? linkMessage;

  /// The amount and message of each [payLink] call, in order.
  final List<({BigInt? amount, String? message})> paid = [];

  /// The message of the last [inPersonSend].
  String? inPersonMessage;

  /// A mock wallet lists each payment [payLink] and [inPersonPay] make: it gets the slate id and
  /// the amount and gives the payment's id in its own list. Unset, the payment gets the fake's own id.
  int Function(String slateId, BigInt? amount)? onPaid;

  /// As [onPaid], for [inPersonPay] alone when set: the core keeps that payment as a paid invoice
  /// (needsSpendBack, recoverable), a link payment as a send.
  int Function(String slateId, BigInt? amount)? onInPersonPaid;

  /// The approvals the paying calls were given, in order; null for a call without one.
  final List<Approval?> approvals = [];

  /// The payment each approved slate id made. Another call with the id is refused, as LEPIC does.
  final Map<String, int> approvedTx = {};

  /// The fee a paying call finds when it builds its payment. Unset, the one shown.
  BigInt? builtFee;

  void checkApproval(Approval? approval, {bool slateId = true}) {
    approvals.add(approval);
    if (approval == null) return;
    if (slateId && approvedTx.containsKey(approval.slateId)) {
      throw WalletError(kind: WalletErrorKind.slateIdTaken, message: 'fake', txId: approvedTx[approval.slateId]);
    }
    if (builtFee case final fee? when fee > approval.maxFee) {
      throw WalletError(kind: WalletErrorKind.feeAboveMaximum, message: 'fake', neededFee: fee);
    }
  }

  final Map<String, InPersonStatus> _codes = {};
  final List<Epic1Answer> answerList = [];
  final List<String> calls = [];
  int _next = 1;

  void _call(String name) {
    calls.add(name);
    final f = failNext;
    if (f != null) {
      failNext = null;
      throw f;
    }
  }

  String _slate() => '00000000-0000-4000-8000-${(_next++).toString().padLeft(12, '0')}';

  @override
  Future<Epic1LinkMade> publicLink() async {
    _call('publicLink');
    return Epic1LinkMade(link: 'epic:$_address', qr: 'epic:$_address'.toUpperCase(), address: _address);
  }

  static final String _address = 'epic1qfake${'q' * 52}';

  @override
  Future<Epic1LinkMade> makeLink({BigInt? amount, String? message}) async {
    _call('makeLink');
    final query = [
      if (amount != null) 'amount=$amount',
      if (message != null && message.isNotEmpty) 'message=${Uri.encodeQueryComponent(message)}',
    ].join('&');
    final link = query.isEmpty ? 'epic:$_address' : 'epic:$_address?$query';
    // The core's short text: the address and the amount, never the message.
    final short = amount == null ? 'epic:$_address'.toUpperCase() : 'epic:$_address?amount=$amount';
    return Epic1LinkMade(link: link, qr: epic1RequestQrText(link: link, qr: short, message: message), address: _address);
  }

  @override
  Future<Epic1LinkInfo> readLink(String link) async {
    _call('readLink');
    // As LEPIC: only an `epic:` link parses, in either case.
    if (!looksLikeEpic1Link(link) || !link.trim().toLowerCase().startsWith('epic:')) {
      throw const WalletError(kind: WalletErrorKind.notAnEpic1Link, message: 'not an epic1 link');
    }
    final query = link.contains('?') ? Uri.splitQueryString(link.substring(link.indexOf('?') + 1)) : const <String, String>{};
    final amount = query['amount'];
    final address = link.split('?').first.substring('epic:'.length).toLowerCase();
    if (olderAddresses.contains(address)) {
      throw const WalletError(kind: WalletErrorKind.epic1OlderVersion, message: 'epic1 address of an older wallet version');
    }
    return Epic1LinkInfo(
      address: address,
      amount: amount == null ? null : BigInt.parse(amount),
      message: query['message'] ?? linkMessage,
      httpHost: linkHttpHost,
    );
  }

  /// What [payLink] answers: false for a payment no server took.
  bool payDelivered = true;

  @override
  Future<Epic1Payment> payLink({required String link, BigInt? amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    _call('payLink');
    final info = await readLink(link);
    final shipped = {for (final h in mailboxShipped) mailboxKey(h)};
    if (shipped.isNotEmpty && !_mailboxList().any((m) => shipped.contains(mailboxKey(m.host))) && !(_mailboxesSaved > (_noSharedAt ?? _mailboxesSaved))) {
      _noSharedAt = _mailboxesSaved;
      throw NoSharedMailbox(mailboxShipped);
    }
    checkApproval(options?.approval);
    paid.add((amount: amount, message: message));
    sentMessages.add(message == null ? info.message : (message.isEmpty ? null : message));
    final id = _next;
    final slate = _slate();
    final txId = onPaid?.call(slate, amount ?? info.amount) ?? id;
    if (options?.approval case final a?) approvedTx[a.slateId] = txId;
    return Epic1Payment(txId: txId, slateId: slate, address: info.address, delivered: payDelivered);
  }

  @override
  Future<List<Epic1Answer>> answers() async {
    _call('answers');
    return List.of(answerList);
  }

  @override
  Future<int> restore() async {
    _call('restore');
    return 0;
  }

  List<({String host, MailboxOrigin origin})> _mailboxList() => mergeMailboxes(mailboxShipped, mailboxAdded, mailboxRemoved);

  MailboxEdit get _mailboxEdit => MailboxEdit(added: List.of(mailboxAdded), removed: List.of(mailboxRemoved));

  @override
  void setMailboxes({required List<String> shipped, required List<String> added, required List<String> removed}) {
    _call('setMailboxes');
    mailboxShipped = List.of(shipped);
    mailboxAdded = List.of(added);
    mailboxRemoved = List.of(removed);
    mailboxChanges.add(null);
  }

  @override
  List<Mailbox> mailboxes() {
    _call('mailboxes');
    return [
      for (final m in _mailboxList())
        Mailbox(host: m.host, origin: m.origin, health: mailboxHealth[mailboxKey(m.host)] ?? const MailboxHealth()),
    ];
  }

  @override
  Stream<void> mailboxesChanged() => mailboxChanges.stream;

  /// What [noneReachable] says; set it, then add to [mailboxChanges].
  bool mailboxesNoneReachable = false;

  @override
  bool noneReachable() => mailboxesNoneReachable;

  @override
  Future<MailboxAdded> addMailbox(String host, {bool anyway = false}) async {
    _call('addMailbox');
    mailboxAdds.add((host: host, anyway: anyway));
    final key = mailboxKey(host);
    final list = _mailboxList();
    if (list.any((m) => mailboxKey(m.host) == key)) return MailboxAdded(probe: const MailboxProbe(tls: true, greeting: true, push: true), edit: _mailboxEdit);
    if (list.length >= mailboxMax) throw const WalletError(kind: WalletErrorKind.mailboxFull, message: 'the list is full');
    await probeHold?.future;
    final probe = mailboxProbes[key] ?? const MailboxProbe(tls: true, greeting: true, push: true);
    if (!probe.passed && !anyway) throw MailboxProbeFailed(host, probe);
    if (mailboxRemoved.any((h) => mailboxKey(h) == key)) {
      mailboxRemoved = [for (final h in mailboxRemoved) if (mailboxKey(h) != key) h];
    } else {
      mailboxAdded = [...mailboxAdded, host.trim()];
    }
    _mailboxesSaved++;
    mailboxChanges.add(null);
    return MailboxAdded(probe: probe, edit: _mailboxEdit);
  }

  @override
  Future<MailboxEdit> removeMailbox(String host) async {
    _call('removeMailbox');
    final key = mailboxKey(host);
    final list = _mailboxList();
    final at = list.indexWhere((m) => mailboxKey(m.host) == key);
    if (at < 0) return _mailboxEdit;
    if (list.length <= 1) throw const WalletError(kind: WalletErrorKind.mailboxLast, message: 'keep at least one');
    if (list[at].origin == MailboxOrigin.added) {
      mailboxAdded = [for (final h in mailboxAdded) if (mailboxKey(h) != key) h];
    } else {
      mailboxRemoved = [...mailboxRemoved, list[at].host];
    }
    mailboxChanges.add(null);
    return _mailboxEdit;
  }

  @override
  Future<EpictxOpened> openEpictx(String text) async {
    _call('openEpictx');
    if (!looksLikeEpictx(text)) throw const WalletError(kind: WalletErrorKind.invalidSlate, message: 'not an epictx');
    return const EpictxOpened(native: true, slateJson: '{}');
  }

  InPersonCodeMade _code(InPersonStage stage, BigInt amount) {
    final slateId = _slate();
    final bytes = Uint8List.fromList([stage.index, ...sha256.convert(utf8.encode('$slateId $amount')).bytes]);
    final mailbox = inPersonNoMailbox ? null : 'relay.example.invalid:443';
    _codes[slateId] = InPersonStatus(txId: _next, slateId: slateId, stage: stage, ttlCutoff: inPersonCutoff, mailbox: mailbox);
    return InPersonCodeMade(txId: _next, slateId: slateId, bytes: bytes, ttlCutoff: inPersonCutoff, mailbox: mailbox);
  }

  @override
  Future<InPersonCodeMade> inPersonRequest({required BigInt amount, String? message, int? ttlBlocks}) async {
    _call('inPersonRequest');
    if (ttlBlocks != null && ttlBlocks <= 10) throw const WalletError(kind: WalletErrorKind.invalidArgument, message: 'ttl');
    return _code(InPersonStage.request, amount);
  }

  @override
  Future<InPersonCodeMade> inPersonSend({required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    _call('inPersonSend');
    checkApproval(options?.approval);
    inPersonMessage = message;
    final made = _code(InPersonStage.send, amount);
    if (options?.approval case final a?) approvedTx[a.slateId] = made.txId;
    return made;
  }

  @override
  Future<InPersonCodeInfo> inPersonRead(List<int> code, {required BigInt minimumConfirmations, SendOptions? options}) async {
    _call('inPersonRead');
    await inPersonReadHold?.future;
    if (code.isEmpty || code.first > 1) throw const WalletError(kind: WalletErrorKind.invalidSlate, message: 'not a code');
    return InPersonCodeInfo(
      slateId: _slate(),
      stage: InPersonStage.values[code.first],
      amount: BigInt.from(100000000),
      fee: inPersonFee,
      ttlCutoff: inPersonCutoff,
      mailbox: inPersonNoMailbox ? null : const Epic1Host(host: 'relay.example.invalid', port: 443),
      claim: inPersonClaim,
    );
  }

  InPersonAnswerMade _answer({BigInt? paid}) {
    final slateId = _slate();
    final envelope = Uint8List.fromList(utf8.encode('BEGINEPICTX. fake $slateId. ENDEPICTX.'));
    return inPersonStored[slateId] = InPersonAnswerMade(txId: (paid == null ? null : (onInPersonPaid ?? onPaid)?.call(slateId, paid)) ?? _next, slateId: slateId, envelope: envelope, armored: utf8.decode(envelope), checkCode: '4821', mailbox: inPersonNoMailbox ? null : const Epic1Host(host: 'relay.example.invalid', port: 443));
  }

  @override
  Future<InPersonAnswerMade> inPersonReceive(List<int> code, {String? message}) async {
    _call('inPersonReceive');
    return _answer();
  }

  @override
  Future<InPersonAnswerMade> inPersonPay(List<int> code, {required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    _call('inPersonPay');
    // The issuer chose the slate id: only the fee counts here.
    checkApproval(options?.approval, slateId: false);
    return _answer(paid: amount);
  }

  @override
  Future<InPersonPosted> inPersonPost({required String slateId}) async {
    _call('inPersonPost');
    await inPersonPostHold?.future;
    if (inPersonServerDown) throw const WalletError(kind: WalletErrorKind.transportFailed, message: 'server down');
    return InPersonPosted(checkCode: '4821', routes: inPersonRoutes);
  }

  /// The answers [inPersonAnswer] gives out, by slate id.
  final Map<String, InPersonAnswerMade> inPersonStored = {};

  @override
  Future<InPersonAnswerMade> inPersonAnswer(String slateId) async {
    // Only read: [failNext] is for the call after it.
    calls.add('inPersonAnswer');
    return inPersonStored[slateId] ?? (throw const WalletError(kind: WalletErrorKind.codeExpired, message: 'no answer stored'));
  }

  @override
  Uint8List inPersonLinkParse(String text) {
    _call('inPersonLinkParse');
    if (!text.toLowerCase().startsWith('epiccash://invoice/1/') || text.length > 8192) {
      throw const WalletError(kind: WalletErrorKind.invalidArgument, message: 'not an invoice link');
    }
    return inPersonLinkCode;
  }

  @override
  InPersonDomainCheck inPersonRequestVerify(List<int> code, List<int> file) {
    _call('inPersonRequestVerify');
    return inPersonVerdict;
  }

  @override
  final DomainCheckLog checkoutLog = MemoryDomainCheckLog();

  /// Adds an answer to code [slateId], as the collect would.
  void answerCode(String slateId, {String checkCode = '4821'}) {
    final s = _codes[slateId]!;
    final same = s.answers.any((a) => a.checkCode == checkCode);
    _codes[slateId] = InPersonStatus(
      txId: s.txId,
      slateId: s.slateId,
      stage: s.stage,
      ttlCutoff: s.ttlCutoff,
      mailbox: s.mailbox,
      closed: true,
      answers: [...s.answers, InPersonAnswer(number: s.answers.length + 1, checkCode: checkCode, sameCode: same, receivedAt: DateTime.now())],
    );
  }

  @override
  Future<InPersonStatus> inPersonAnswers(String slateId) async {
    _call('inPersonAnswers');
    if (inPersonServerDown) throw const WalletError(kind: WalletErrorKind.transportFailed, message: 'server down');
    final s = _codes[slateId];
    if (s == null) throw const WalletError(kind: WalletErrorKind.codeExpired, message: 'no such code');
    return s;
  }

  @override
  Future<InPersonTaken> inPersonTake(List<int> answer) async {
    _call('inPersonTake');
    final open = _codes.values.where((c) => c.finalized == null).toList();
    if (open.isEmpty) throw const WalletError(kind: WalletErrorKind.invalidSlate, message: 'answers no open code');
    final c = open.last;
    if (!inPersonTakeKnown || c.answers.isEmpty) answerCode(c.slateId);
    final a = _codes[c.slateId]!.answers.last;
    return InPersonTaken(txId: c.txId, slateId: c.slateId, stage: c.stage, answer: a.number, checkCode: a.checkCode, sameCode: a.sameCode);
  }

  @override
  Future<TxEntry> inPersonFinalize({required String slateId, required int answer}) async {
    _call('inPersonFinalize');
    final s = _codes[slateId];
    if (s == null || answer < 1 || answer > s.answers.length) {
      throw const WalletError(kind: WalletErrorKind.codeExpired, message: 'no such code or answer');
    }
    if (s.finalized != null) throw const WalletError(kind: WalletErrorKind.epic1Finalized, message: 'finalized');
    if (s.answers.where((a) => a.checkCode == s.answers[answer - 1].checkCode).length > 1) {
      throw const WalletError(kind: WalletErrorKind.inPersonSameCode, message: 'same check code');
    }
    _codes[slateId] = InPersonStatus(txId: s.txId, slateId: slateId, stage: s.stage, ttlCutoff: s.ttlCutoff, mailbox: s.mailbox, closed: true, finalized: answer, answers: s.answers);
    return fakeTx(id: s.txId, slateId: slateId, kind: s.stage == InPersonStage.send ? TxKind.sent : TxKind.received);
  }

  @override
  List<String> qrParts(List<int> bytes) => ['ur:epic1/${base64Url.encode(bytes)}'];

  @override
  InPersonQrProgress qrRead(List<String> parts) {
    if (parts.isEmpty) return const InPersonQrProgress(complete: false, received: 0, total: 1);
    final b = base64Url.decode(parts.first.replaceFirst('ur:epic1/', ''));
    return InPersonQrProgress(complete: true, received: 1, total: 1, bytes: Uint8List.fromList(b));
  }
}
