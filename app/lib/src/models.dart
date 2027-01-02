/// The wallet's data types, shared by the UI, [WalletService] and the LEPIC adapter.
///
/// They began as the generated types of the earlier Rust core and keep its field names, so
/// the UI and the tests did not change when the core did.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:characters/characters.dart';

import 'chain.dart';
import 'contact_label.dart';
import 'history/domain_check_book.dart' show CheckoutMark, DomainStatus;
import 'recipient.dart';
import 'wallet/approval.dart';

export 'chain.dart';
export 'wallet/approval.dart' show Approval;

/// Why a payment was cancelled.
enum CancelReason {
  /// The user cancelled it.
  user,

  /// An earlier version released a finished send the network refused. Only stored history
  /// carries it now; recovery took its place ([recovered]).
  release,

  /// Its answer never came before its cutoff: no kernel of it can be mined.
  expiry,

  /// A received payment or an issued request that was answered but not mined before its cutoff.
  /// Its kernel may still be mined. On a send only from an earlier version: a payment this wallet
  /// signed keeps its coins past its cutoff ([TxEntry.signedPastLimit]).
  expiryNotMined,

  /// The node refused every post of it until its cutoff. Only from an earlier version.
  expiryRefused,

  /// A chain reorganisation took its inputs and they did not come back within the wait. Its
  /// coins are spendable again and LEPIC corrected the balance.
  expiryReorged,

  /// The recipient's answer came at or too near the 14-day limit, so it was cancelled
  /// instead of finished.
  lateAnswer,

  /// The send failed before it reached the recipient (the transport failed), and the core
  /// cancelled it at once.
  failed,

  /// A recovery ([TxEntry.recovery]) spent its inputs back to this wallet and was confirmed.
  recovered,

  /// Another wallet on the same recovery phrase spent its inputs while it was open, so it can
  /// never be mined. For a send to this wallet, both entries.
  spentElsewhere,
}

/// Where the post of a payment's slate to a route of a payment link or a contact's mailbox
/// stands ([TxEntry.delivery]).
enum TxDelivery {
  /// Being posted right now: whether a route takes it is not known yet.
  sending,

  /// No route took it and it was left for the user to send again.
  waiting,

  /// A route took it.
  sent,

  /// Posted, but the route did not answer; it may have arrived.
  uncertain,

  /// No route took it, or its time ran out.
  failed,
}

/// What the node did with the latest post of a finished send ([TxNodePost.last]): took it,
/// did not take it (refused, or its pool was full), or did not answer; or does not have it, which
/// [TxNodePost.accepted] tells apart: taken and dropped, or never known to be taken. Nothing posts a payment again by itself.
enum NodePostResult { accepted, refused, unreachable, dropped }

/// Whether the node does not have the payment of [p], and no block has it.
bool nodeDropped(TxNodePost? p) => p?.last == NodePostResult.dropped;

/// Whether the latest post of a payment went unanswered: the node may have taken it all the same.
bool nodeSilent(TxNodePost? p) => p?.last == NodePostResult.unreachable;

/// Whether the payment page, phone and desktop, shows Recover coins on a [recoverable] payment: not
/// while the network has it and it only waits for its block, nor while the issuer of the invoice it
/// pays says it posted it ([issuerPosted]), unless the node does not have it ([nodePost]) or it was
/// [givenOut] as a file or code; Cancel payment then leads to Recover coins. Past its time limit it
/// shows all the same, and while a recovery the node did not confirm can be sent again.
bool showsRecover({
  required bool recoverable,
  required bool onNetwork,
  required bool issuerPosted,
  required bool givenOut,
  required TxNodePost? nodePost,
  required bool pastLimit,
  required bool recovering,
}) => recoverable && (pastLimit || recovering || !(onNetwork || (issuerPosted && !givenOut && !nodeDropped(nodePost))));

/// Stands for the post of a payment the core calls posted without a record of it (an older
/// version made it, or its block was replaced): the next check of the node writes one.
const TxNodePost uncheckedPost = (attempts: 0, last: NodePostResult.unreachable, answer: NodePostAnswer.unreachable, reason: null, lastAtUnix: 0, accepted: false);

/// Whether the node was not asked yet about the payment of [p] ([uncheckedPost]); the core's own
/// record of such a check has no attempts either.
bool nodeUnchecked(TxNodePost? p) => p == uncheckedPost;

/// What the node's latest answer to a post says, by class ([TxNodePost.answer]); LEPIC's
/// `NodePostAnswer`.
enum NodePostAnswer {
  /// The node took it, or its pool held it already.
  accepted,

  /// Refused: the chain holds its kernel, the payment is confirmed.
  alreadyOnChain,

  /// Refused: coins of it were spent elsewhere, the payment is cancelled.
  spentInputs,

  /// The node's pool is full.
  overCapacity,

  /// The node could not read its own chain.
  chainUnread,

  /// The pool refused it.
  refused,

  /// No answer from the node itself (connection, timeout, proxy, or a text the core does not
  /// know).
  unreachable,

  /// The node took it, and neither its pool nor the chain has it any more.
  dropped,
}

/// The posts of a finished send to the node ([TxEntry.nodePost]), as LEPIC records them: how
/// many, what the node did with the latest and its answer's class, when, its text when it
/// refused it or could not be reached, and whether the node ever accepted one.
typedef TxNodePost = ({int attempts, NodePostResult last, NodePostAnswer answer, String? reason, int lastAtUnix, bool accepted});

/// Where a recovery of a send stands ([TxEntry.recovery]).
enum RecoveryState {
  /// Its post is under way: no node answered yet.
  posting,

  /// The push was not answered; the user can recover again.
  uncertain,

  /// The node took it.
  posted,

  /// On chain, waiting for its confirmations.
  confirming,

  /// Confirmed: the send is cancelled and its coins are back.
  done,

  /// It did not happen; the send is as it was ([TxRecovery.error]).
  failed,
}

/// The latest recovery of a send: a send to this wallet of the send's own inputs
/// (`recover_transaction`). The send counts as cancelled only once it is [RecoveryState.done].
class TxRecovery {
  final RecoveryState state;
  final int confirmations;
  final int needed;

  /// Its fee in nanoepic, once known.
  final BigInt? fee;

  /// Why it failed, for [RecoveryState.failed].
  final String? error;

  /// The ids of its own two entries, the send and the receive of the same coins.
  final int? sentTxId;
  final int? receivedTxId;

  const TxRecovery({
    required this.state,
    this.confirmations = 0,
    this.needed = 0,
    this.fee,
    this.error,
    this.sentTxId,
    this.receivedTxId,
  });

  /// True while it can still complete.
  bool get open => state != RecoveryState.done && state != RecoveryState.failed;

  /// Whether the entry [id] is one of its own two: a move of this wallet's coins, not a payment.
  bool owns(int? id) => id != null && (id == sentTxId || id == receivedTxId);

  @override
  int get hashCode => Object.hash(state, confirmations, needed, fee, error, sentTxId, receivedTxId);

  @override
  bool operator ==(Object other) =>
      other is TxRecovery &&
      state == other.state &&
      confirmations == other.confirmations &&
      needed == other.needed &&
      fee == other.fee &&
      error == other.error &&
      sentTxId == other.sentTxId &&
      receivedTxId == other.receivedTxId;
}

/// The rows Activity lists of [rows]: without the two entries of a finished recovery, which are
/// no payments. The recovered payment's own row tells it.
List<T> activityRows<T>(Iterable<T> rows, ({int? id, TxRecovery? recovery}) Function(T) of) {
  final done = rows.map((row) => of(row).recovery).nonNulls.where((r) => r.state == RecoveryState.done).toList();
  return rows.where((row) => !done.any((r) => r.owns(of(row).id))).toList();
}

/// What the Epicbox relay answered to a cancel told to it (`relayCancelTransaction`). The
/// payment stays as it was here until the app cancels it locally as well.
enum RelayCancel {
  /// The relay took the cancel and tells the other party.
  cancelled,

  /// The relay does not know the payment, or this address is not one of its parties.
  notFound,

  /// The payment never had a relay id: nothing to tell.
  noRelayId,

  /// This relay cannot cancel payments.
  unsupported,
}

/// An address book entry: a name and at most one address of each kind (RFC 0002 17.2): an
/// Epicbox address, a Link · HTTP address (a wallet URL) and a Link · Tor address (an onion),
/// never a list. An empty `id` in `save_contact` creates a new one.
///
/// [address], given to the constructor, goes into the field of its kind as [parseRecipient]
/// reads it; an explicit [epicbox], [http] or [tor] wins over it. The address book is the
/// device's, shared by its wallets: nothing here belongs to one wallet.
class Contact {
  final String id;
  final String name;
  final String? note;

  /// The user's label for this contact; display only, never sent anywhere.
  final ContactLabel label;

  /// `<key>@<relay>`.
  final String? epicbox;

  /// The wallet URL, `http(s)://host[:port][/path]`.
  final String? http;

  /// `<56 characters>.onion`.
  final String? tor;

  /// An epic1 link, `epic:epic1…?epicbox=…` (`tepic1` on the test network), paid while
  /// epic1 is on. A bare epic1 address is saved as its link, `epic:<address>`.
  final String? epic1;

  // No pairing here: the address book is shared by every wallet on the device, a pairing is
  // one wallet's. The wallet's pairing record names its contact ([PairingRecord.contactId]).

  Contact({
    required this.id,
    required this.name,
    String? address,
    String? epicbox,
    String? http,
    String? tor,
    String? epic1,
    this.note,
    this.label = ContactLabel.wallet,
  }) : epicbox = _blank(epicbox) ?? _ofKind(address, RecipientKind.epicbox),
       http = _blank(http) ?? _ofKind(address, RecipientKind.http),
       tor = _blank(tor) ?? _ofKind(address, RecipientKind.tor),
       epic1 = _blank(epic1) ?? _ofKind(address, RecipientKind.epic1);

  static String? _blank(String? s) => s == null || s.trim().isEmpty ? null : s;

  static String? _ofKind(String? address, RecipientKind kind) {
    if (_blank(address) == null) return null;
    return parseRecipient(address!).kind == kind ? address : null;
  }

  /// The address classic Send uses when nothing else says: Epicbox, else Tor, else HTTP; empty
  /// when the contact has none of them (the epic1 link is paid by the epic1 flow).
  String get address => epicbox ?? tor ?? http ?? '';

  /// Every address, in [contactKinds] order, the epic1 link last.
  List<String> get addresses => [?epicbox, ?http, ?tor, ?epic1];

  /// The address of [kind], or null.
  String? addressOf(RecipientKind kind) => switch (kind) {
    RecipientKind.epicbox => epicbox,
    RecipientKind.http => http,
    RecipientKind.tor => tor,
    RecipientKind.epic1 => epic1,
  };

  /// The kinds this contact has an address of, in [contactKinds] order.
  List<RecipientKind> get kinds => [
    for (final k in contactKinds)
      if (addressOf(k) != null) k,
  ];

  /// [kinds] without the epic1 link: the addresses the classic Send form pays.
  List<RecipientKind> get methodKinds => [
    for (final k in kinds)
      if (k != RecipientKind.epic1) k,
  ];

  /// This contact with the address of [kind] set to [value]; null removes it.
  Contact withAddress(RecipientKind kind, String? value) => Contact(
    id: id,
    name: name,
    note: note,
    label: label,
    epicbox: kind == RecipientKind.epicbox ? value : epicbox,
    http: kind == RecipientKind.http ? value : http,
    tor: kind == RecipientKind.tor ? value : tor,
    epic1: kind == RecipientKind.epic1 ? value : epic1,
  );

  /// This contact with another id, name or note; [clearNote] removes the note.
  Contact copyWith({
    String? id,
    String? name,
    String? note,
    bool clearNote = false,
    ContactLabel? label,
  }) => Contact(
    id: id ?? this.id,
    name: name ?? this.name,
    note: clearNote ? null : note ?? this.note,
    label: label ?? this.label,
    epicbox: epicbox,
    http: http,
    tor: tor,
    epic1: epic1,
  );

  @override
  int get hashCode => Object.hash(id, name, note, label, epicbox, http, tor, epic1);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Contact &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          note == other.note &&
          label == other.label &&
          epicbox == other.epicbox &&
          http == other.http &&
          tor == other.tor &&
          epic1 == other.epic1;
}

/// The kinds of contact address in the order a contact lists them: Epicbox, Link · HTTP,
/// Link · Tor, epic1 link.
const List<RecipientKind> contactKinds = [
  RecipientKind.epicbox,
  RecipientKind.http,
  RecipientKind.tor,
  RecipientKind.epic1,
];

/// `amount` is the amount to send, as requested; `fee` comes on top of it.
///
/// The rest is what the send would spend and get back: [inputCount] of the wallet's outputs
/// worth [locked] (`amount + fee + change`), locked from the send until it confirms, and
/// [change] in [changeOutputs] outputs (zero when there is no change). A core that does not
/// report them leaves them zero.
class FeeEstimate {
  final BigInt amount;
  final BigInt fee;
  final int inputCount;
  final BigInt change;
  final BigInt locked;
  final int changeOutputs;

  FeeEstimate({
    required this.amount,
    required this.fee,
    this.inputCount = 0,
    BigInt? change,
    BigInt? locked,
    this.changeOutputs = 0,
  }) : change = change ?? BigInt.zero,
       locked = locked ?? BigInt.zero;

  /// The same payment at [fee]: what it costs now ([WalletError.neededFee]).
  /// [amount] when the fee comes out of it, as in a split.
  FeeEstimate atFee(BigInt fee, {BigInt? amount}) => FeeEstimate(
    amount: amount ?? this.amount,
    fee: fee,
    inputCount: inputCount,
    change: change,
    locked: locked,
    changeOutputs: changeOutputs,
  );

  @override
  int get hashCode =>
      amount.hashCode ^
      fee.hashCode ^
      inputCount.hashCode ^
      change.hashCode ^
      locked.hashCode ^
      changeOutputs.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeeEstimate &&
          runtimeType == other.runtimeType &&
          amount == other.amount &&
          fee == other.fee &&
          inputCount == other.inputCount &&
          change == other.change &&
          locked == other.locked &&
          changeOutputs == other.changeOutputs;
}

/// What a send the core cannot build from the coins at hand (change too small for the change
/// outputs asked for, too heavy) says, with [WalletErrorKind.invalidArgument].
const String sendUnbuildable = 'This send cannot be built from the coins available.';

/// What a consolidation with fewer than two spendable outputs says (LEPIC's
/// `nothingToConsolidate`), with [WalletErrorKind.invalidArgument]. Nothing was stored.
const String nothingToConsolidate = 'Nothing to consolidate: fewer than two spendable outputs.';

/// How a send chooses the outputs it spends, as `epic-wallet send --selection_strategy`.
enum SelectionStrategy {
  /// The fewest of the smallest outputs that cover amount and fee: the rest of the balance
  /// stays spendable while the send confirms. The default.
  smallest,

  /// Every spendable output: the whole balance is locked until the send confirms, and one
  /// larger output comes back. Suits sending everything.
  all,
}

/// How the wallet's node hands a finished payment to the network (Settings › Payments, "Post
/// payments"). Read each time the wallet posts; changing it touches no payment already posted.
enum PostWay {
  /// Passed from node to node first, then announced to every node (Dandelion stem). The default.
  stem,

  /// Announced to every node right away (Dandelion fluff).
  fluff;

  /// [name] read back; anything else is the default, [stem].
  static PostWay parse(Object? name) => PostWay.values.firstWhere((v) => v.name == name, orElse: () => PostWay.stem);
}

/// The fewest and most outputs a send's change, or a split, may be cut into.
const int minChangeOutputs = 1;
const int maxChangeOutputs = 10;
const int minSplitOutputs = 2;
const int maxSplitOutputs = 10;

/// How a send chooses its inputs and change. Calls given none use [SendOptions.standard].
class SendOptions {
  final SelectionStrategy strategy;

  /// The outputs the change is split into, in equal parts, [minChangeOutputs] to
  /// [maxChangeOutputs]; each one adds to the fee. No change makes no change output.
  final int changeOutputs;

  /// What the user approved; null for an estimate.
  final Approval? approval;

  /// False when [strategy] and [changeOutputs] were not chosen ([SendOptions.approved] without a
  /// plan): the send picks them as one given no options does.
  final bool _planned;

  const SendOptions({
    this.strategy = SelectionStrategy.smallest,
    this.changeOutputs = 1,
  }) : approval = null,
       _planned = true;

  /// The options of a send the user approved: [plan] as the estimate had it, null included.
  SendOptions.approved(SendOptions? plan, Approval this.approval)
    : strategy = plan?.strategy ?? SelectionStrategy.smallest,
      changeOutputs = plan?.changeOutputs ?? 1,
      _planned = plan != null;

  /// The choice of inputs and change alone, as an estimate takes it; null when none was made.
  SendOptions? get plan => !_planned
      ? null
      : approval == null
      ? this
      : SendOptions(strategy: strategy, changeOutputs: changeOutputs);

  /// Smallest, one change output.
  static const SendOptions standard = SendOptions();

  @override
  int get hashCode => strategy.hashCode ^ changeOutputs.hashCode ^ approval.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SendOptions &&
          strategy == other.strategy &&
          changeOutputs == other.changeOutputs &&
          approval == other.approval &&
          _planned == other._planned;

  @override
  String toString() => 'SendOptions(${strategy.name}, $changeOutputs${approval == null ? '' : ', $approval'})';
}

/// An output's state, as `epic-wallet outputs` shows it.
enum WalletOutputStatus {
  /// Not on chain yet: change or a received output of a transaction in progress.
  unconfirmed,
  unspent,

  /// An input of a send that is not confirmed yet.
  locked,
  spent,
}

/// Where an output counts in [WalletSummary].
enum OutputCategory {
  spendable,
  awaitingConfirmation,
  awaitingFinalization,
  immature,
  locked,

  /// This wallet's output of an invoice it issued that is not paid yet: no balance figure
  /// counts it.
  unpaidInvoice,
}

/// Where the node's chain holds a transaction kernel ([WalletSession.kernelOnChain]).
class KernelLocation {
  const KernelLocation({required this.height, required this.mmrIndex});

  /// The block the kernel was mined in.
  final int height;
  final int mmrIndex;
}

/// One output (coin) of the wallet, from [WalletSession.outputs].
class WalletOutput {
  /// The Pedersen commitment, 66 lowercase hex characters.
  final String commitment;
  final BigInt value;
  final WalletOutputStatus status;

  /// Where it counts in the summary; null for a spent output and an unconfirmed coinbase.
  final OutputCategory? category;

  /// A mining reward, spendable only from [lockHeight].
  final bool isCoinbase;

  /// The height it was mined at, or for an output not on chain yet, the tip it was made at.
  final BigInt height;

  /// The first height at which it may be spent.
  final BigInt lockHeight;

  /// Its position in the chain's output set, once found there.
  final BigInt? mmrIndex;

  /// Zero while unconfirmed.
  final BigInt confirmations;

  /// The transaction that made it or, once a send locks or spends it, that send.
  final int? txId;

  const WalletOutput({
    required this.commitment,
    required this.value,
    required this.status,
    this.category,
    required this.isCoinbase,
    required this.height,
    required this.lockHeight,
    this.mmrIndex,
    required this.confirmations,
    this.txId,
  });

  @override
  int get hashCode => Object.hash(
    commitment,
    value,
    status,
    category,
    isCoinbase,
    height,
    lockHeight,
    mmrIndex,
    confirmations,
    txId,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WalletOutput &&
          commitment == other.commitment &&
          value == other.value &&
          status == other.status &&
          category == other.category &&
          isCoinbase == other.isCoinbase &&
          height == other.height &&
          lockHeight == other.lockHeight &&
          mmrIndex == other.mmrIndex &&
          confirmations == other.confirmations &&
          txId == other.txId;
}

/// A send to the wallet itself (split or consolidate), finalized and posted.
class SelfSentTx {
  /// The outgoing transaction: it spent the inputs and holds the change outputs.
  final int txId;

  /// The incoming transaction: it holds the output of [amount].
  final int receivedTxId;
  final BigInt amount;
  final BigInt fee;

  /// How many outputs it spent.
  final int inputCount;

  /// How many outputs it made: the received one and the change.
  final int outputCount;

  const SelfSentTx({
    required this.txId,
    required this.receivedTxId,
    required this.amount,
    required this.fee,
    required this.inputCount,
    required this.outputCount,
  });

  @override
  int get hashCode =>
      Object.hash(txId, receivedTxId, amount, fee, inputCount, outputCount);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SelfSentTx &&
          txId == other.txId &&
          receivedTxId == other.receivedTxId &&
          amount == other.amount &&
          fee == other.fee &&
          inputCount == other.inputCount &&
          outputCount == other.outputCount;
}

/// What `import_history` did.
/// Why [WalletSession.importLegacyHistory] imported nothing, or that it did.
enum LegacyHistoryStatus {
  imported,

  /// Imported before; links and dates were brought up to date.
  alreadyImported,

  /// The folder holds no wallet database.
  noHistory,

  /// A wallet of epic-wallet before 3.3 (GUI 5.3 or older), whose database is not read.
  oldFormat,

  /// The database is encrypted, damaged or not an epic-wallet database.
  unreadable,

  /// The database kept changing while it was copied: the old wallet is running.
  sourceBusy,
  tooLarge,

  /// The history belongs to a wallet with another recovery phrase.
  otherWallet,

  /// This wallet already holds a different imported history.
  otherHistory,
}

/// What [WalletSession.importLegacyHistory] did. Counts are of records, not of money.
class LegacyHistoryImport {
  final LegacyHistoryStatus status;
  final int transactions;

  /// Payments a scan had already found, now shown under the old wallet's transaction.
  final int linked;

  /// Records of the old wallet left out.
  final int skipped;

  /// Fields where the old wallet recorded another sender or method than the user typed for the
  /// payment here. Not empty only when [applied] is false: the user's choices are still to be
  /// made, and the import runs again with them (`useOldWallet`).
  final List<ImportConflict> conflicts;

  /// False while [conflicts] wait for the user's choices.
  final bool applied;

  /// Fields the user chose the old wallet's value for.
  final int replaced;

  const LegacyHistoryImport({
    required this.status,
    this.transactions = 0,
    this.linked = 0,
    this.skipped = 0,
    this.conflicts = const [],
    this.applied = true,
    this.replaced = 0,
  });

  @override
  int get hashCode =>
      status.hashCode ^
      transactions.hashCode ^
      linked.hashCode ^
      skipped.hashCode ^
      Object.hashAll(conflicts) ^
      applied.hashCode ^
      replaced.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegacyHistoryImport &&
          status == other.status &&
          transactions == other.transactions &&
          linked == other.linked &&
          skipped == other.skipped &&
          _listEquals(conflicts, other.conflicts) &&
          applied == other.applied &&
          replaced == other.replaced;
}

class ImportReport {
  /// Records that matched a transaction already shown and filled in its details.
  final int merged;

  /// Records with no match, now shown as imported history.
  final int added;

  /// Records already known from an earlier import.
  final int skipped;
  final int contactsAdded;

  /// Fields where the file has another value than one the user entered here (label, note, or
  /// a restored row's sender or method). Not empty only when [applied] is false: nothing was
  /// written, and the import runs again with the user's choices.
  final List<ImportConflict> conflicts;

  /// False when [conflicts] stopped the import before anything was written.
  final bool applied;

  /// Fields the user chose the file's value for.
  final int replaced;

  /// Pairings the file brought back (RFC 10.5).
  final int pairingsAdded;

  /// Of those, the ones the file says were in use on another device: they wait for
  /// [PairingApi.useImportedPairings] before this device collects for them (RFC 9.5).
  final int pairingsOtherDevice;

  /// Notes, labels, and a scan-found payment's sender or method the file filled in where
  /// this wallet had none.
  final int notesAdded;
  final int labelsAdded;
  final int detailsAdded;

  /// Invoices (issued or paid) whose outcome the file brought back.
  final int invoicesAdded;

  /// Contacts this wallet starred again.
  final int starsAdded;

  /// The wallet's name the file carries, for the app to give back where it names wallets.
  final String? walletName;

  /// The app settings the file carries (`backup_settings.dart`), for the app to apply; null
  /// for a file without any.
  final Map<String, Object?>? settings;

  const ImportReport({
    required this.merged,
    required this.added,
    required this.skipped,
    required this.contactsAdded,
    this.conflicts = const [],
    this.applied = true,
    this.replaced = 0,
    this.pairingsAdded = 0,
    this.pairingsOtherDevice = 0,
    this.notesAdded = 0,
    this.labelsAdded = 0,
    this.detailsAdded = 0,
    this.invoicesAdded = 0,
    this.starsAdded = 0,
    this.walletName,
    this.settings,
  });

  ImportReport copyWith({
    int? contactsAdded,
    int? starsAdded,
    int? pairingsAdded,
    int? pairingsOtherDevice,
  }) => ImportReport(
    merged: merged,
    added: added,
    skipped: skipped,
    contactsAdded: contactsAdded ?? this.contactsAdded,
    conflicts: conflicts,
    applied: applied,
    replaced: replaced,
    pairingsAdded: pairingsAdded ?? this.pairingsAdded,
    pairingsOtherDevice: pairingsOtherDevice ?? this.pairingsOtherDevice,
    notesAdded: notesAdded,
    labelsAdded: labelsAdded,
    detailsAdded: detailsAdded,
    invoicesAdded: invoicesAdded,
    starsAdded: starsAdded ?? this.starsAdded,
    walletName: walletName,
    settings: settings,
  );

  /// This report with [added] pairings, [otherDevice] of them maybe in use elsewhere too.
  ImportReport withPairings(int added, {int otherDevice = 0}) =>
      copyWith(pairingsAdded: added, pairingsOtherDevice: otherDevice);

  @override
  int get hashCode => Object.hash(
    merged,
    added,
    skipped,
    contactsAdded,
    Object.hashAll(conflicts),
    applied,
    replaced,
    pairingsAdded,
    pairingsOtherDevice,
    notesAdded,
    labelsAdded,
    detailsAdded,
    invoicesAdded,
    starsAdded,
    walletName,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImportReport &&
          runtimeType == other.runtimeType &&
          merged == other.merged &&
          added == other.added &&
          skipped == other.skipped &&
          contactsAdded == other.contactsAdded &&
          _listEquals(conflicts, other.conflicts) &&
          applied == other.applied &&
          replaced == other.replaced &&
          pairingsAdded == other.pairingsAdded &&
          pairingsOtherDevice == other.pairingsOtherDevice &&
          notesAdded == other.notesAdded &&
          labelsAdded == other.labelsAdded &&
          detailsAdded == other.detailsAdded &&
          invoicesAdded == other.invoicesAdded &&
          starsAdded == other.starsAdded &&
          walletName == other.walletName &&
          jsonEncode(settings) == jsonEncode(other.settings);
}

/// The longest label [WalletSession.setTxLabel] keeps, in characters.
const int txLabelMaxLength = 60;

/// The transports a user may name for a restored transaction, as LEPIC names them.
const Set<String> txTransports = {'epicbox', 'http', 'tor', 'file'};

/// A field of a transaction the user entered rather than the chain or the wallet. A label
/// fits any transaction; the others only one a scan restored ([TxSource.restored]).
enum ManualField {
  label,

  /// Who paid, typed by the user. Never verified and never used for payment proofs.
  counterparty,

  /// How it came, as LEPIC names transports: `epicbox`, `http`, `tor`, `file`.
  transport,
  note,
}

/// A field where a history file disagrees with what the user entered here.
class ImportConflict {
  /// [TxEntry.key] of the transaction, as shown before the import.
  final String key;
  final ManualField field;

  /// The value here; null when there is none.
  final String? mine;

  /// The file's value.
  final String theirs;

  /// The transaction's time and net amount (negative for a send), to show which one it is.
  final int timeUnix;
  final BigInt amount;

  const ImportConflict({
    required this.key,
    required this.field,
    this.mine,
    required this.theirs,
    required this.timeUnix,
    required this.amount,
  });

  /// What `importHistory(useBackup:)` names this conflict by.
  String get id => '$key|${field.name}';

  @override
  int get hashCode => Object.hash(key, field, mine, theirs, timeUnix, amount);

  @override
  bool operator ==(Object other) =>
      other is ImportConflict &&
      key == other.key &&
      field == other.field &&
      mine == other.mine &&
      theirs == other.theirs &&
      timeUnix == other.timeUnix &&
      amount == other.amount;
}

class ListenerEvent {
  final ListenerEventKind kind;
  final String? slateId;

  /// Local id of the transaction, for `Received`, `Repeated` and `Finalized`, when the core
  /// names it.
  final int? txId;
  final String message;

  /// For `Received`, `Finalized`, `Expired` and `Delayed`: the slate's amount (what arrived,
  /// or what we sent), in the smallest unit. `None` for every other kind.
  final BigInt? amount;

  /// For `Disconnected`: why the connection ended, as LEPIC reports it (close frame, I/O error,
  /// timeout). No secrets.
  final String? reason;

  /// For `Disconnected`: milliseconds LEPIC waits before the next attempt.
  final int? retryInMs;

  const ListenerEvent({
    required this.kind,
    this.slateId,
    this.txId,
    required this.message,
    this.amount,
    this.reason,
    this.retryInMs,
  });

  @override
  int get hashCode =>
      kind.hashCode ^
      slateId.hashCode ^
      txId.hashCode ^
      message.hashCode ^
      amount.hashCode ^
      reason.hashCode ^
      retryInMs.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ListenerEvent &&
          runtimeType == other.runtimeType &&
          kind == other.kind &&
          slateId == other.slateId &&
          txId == other.txId &&
          message == other.message &&
          amount == other.amount &&
          reason == other.reason &&
          retryInMs == other.retryInMs;
}

/// What the epicbox listener did.
enum ListenerEventKind {
  /// Subscribed at the relay; `message` is the address it listens on.
  connected,

  /// The connection dropped or could not be made; it retries with backoff.
  disconnected,

  /// Signed an incoming send and returned it to the sender.
  received,

  /// A payment answered before arrived again and got the same answer. Nothing changed; it is
  /// not a second payment. `txId` names the transaction from the first time.
  repeated,

  /// Finalized and posted one of our sends.
  finalized,

  /// A slate could not be handled, or the relay reported an error.
  error,

  /// The answer to one of our sends came at or too near its 14-day limit. The send was
  /// cancelled, not finished: nothing was sent and the funds are unlocked. `amount` is set.
  expired,

  /// The answer to one of our sends arrived, but the node could not be reached to check its
  /// 14-day limit, even after retrying for about 30 s. Nothing was finished yet; the epicbox
  /// server delivers it again and it finishes once the node answers. Sent once per slate
  /// per listener run.
  delayed,

  /// The listener ended; no more events follow.
  stopped,

  /// Presence paused the relays (the app is away or the system blocks its network): the
  /// sockets are closed on purpose and the subscription waits for the resume.
  paused,
}

/// Who can reach the HTTP listener.
enum HttpExposure {
  /// This computer only, on `127.0.0.1`.
  localOnly,

  /// Every network interface, on `0.0.0.0`, for a port forwarded from the internet. Anyone
  /// who reaches the port can send this wallet payments.
  internet,
}

enum HttpListenerEventKind {
  /// Listening on `port`.
  started,

  /// Another program holds `port`. The listener did not start; no more events follow.
  portInUse,

  /// `port` could not be listened on. The listener did not start; no more events follow.
  bindFailed,

  /// Signed a payment and answered it; `repeated` when the same payment came again and got
  /// the first answer, which is not a second payment.
  received,

  /// Refused a payment for `refusal`. Nothing was stored.
  refused,

  /// The listener stopped and its port is free; no more events follow.
  stopped,
}

/// Why the HTTP listener refused a payment.
enum HttpRefusal {
  /// The slate was checked and refused for good.
  rejected,

  /// The wallet could not take it now (locked, node unreachable, scan pending).
  unavailable,
}

/// What the HTTP listener did. Never names the sender, its address or the slate.
class HttpListenerEvent {
  final HttpListenerEventKind kind;

  /// For `started`, `portInUse` and `bindFailed`.
  final int? port;

  /// For `received`.
  final int? txId;

  /// For `received`, in the smallest unit.
  final BigInt? amount;

  /// For `received`.
  final bool repeated;

  /// For `refused`.
  final HttpRefusal? refusal;

  const HttpListenerEvent({
    required this.kind,
    this.port,
    this.txId,
    this.amount,
    this.repeated = false,
    this.refusal,
  });

  @override
  int get hashCode =>
      kind.hashCode ^
      port.hashCode ^
      txId.hashCode ^
      amount.hashCode ^
      repeated.hashCode ^
      refusal.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HttpListenerEvent &&
          kind == other.kind &&
          port == other.port &&
          txId == other.txId &&
          amount == other.amount &&
          repeated == other.repeated &&
          refusal == other.refusal;
}

/// A send over HTTP the other wallet answered and this wallet finalized.
class HttpSent {
  final int txId;
  final String slateId;

  /// The node accepted it. False: finalized and stored, but the node refused it; repost it.
  final bool posted;

  const HttpSent({
    required this.txId,
    required this.slateId,
    required this.posted,
  });

  @override
  int get hashCode => txId.hashCode ^ slateId.hashCode ^ posted.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HttpSent &&
          txId == other.txId &&
          slateId == other.slateId &&
          posted == other.posted;
}

/// What the wallet's tor did. Never names a sender, the slate or a key.
/// A TLS host that is also an onion service with the host's certificate: connections to
/// [host]:[port] through tor dial [onion]:[onionPort] instead (LEPIC's onion routes).
typedef TorOnionRoute = ({String host, int port, String onion, int onionPort});

enum TorEventKind {
  /// Starting and connecting to the Tor network, [TorEvent.progress] percent done.
  starting,

  /// Connected to the Tor network: sends to onions work from now on.
  bootstrapped,

  /// The onion is being published.
  publishing,

  /// Other wallets can reach this one at [TorEvent.onion].
  ready,

  /// Tor failed for [TorEvent.failure]. After [TorFailure.listener] or [TorFailure.keys] tor
  /// keeps running for sends; after any other `stopped` follows.
  failed,

  /// A send or resend over Tor started to reach the other wallet; up to about 150 seconds.
  sending,

  /// Signed a payment that came in over Tor and answered it.
  received,

  /// Refused a payment that came in over Tor for [TorEvent.refusal].
  refused,

  /// Tor and its listener stopped; no more events follow.
  stopped,
}

/// Why the wallet's tor is not working.
enum TorFailure {
  /// No tor binary at the path given to `startTor`.
  missing,

  /// Tor did not start, or its control port did not answer.
  start,

  /// No progress connecting: no network, or the network blocks Tor.
  network,

  /// The computer's clock is wrong.
  clock,

  /// The wallet's own listener did not start, so the onion would lead nowhere.
  listener,

  /// Tor exited after it had connected.
  stopped,

  /// The onion was not published in time.
  publish,

  /// Tor refused the onion key or published another onion.
  keys,
}

class TorEvent {
  final TorEventKind kind;

  /// For `starting`, 0 to 100.
  final int? progress;

  /// For `ready`: `<56 characters>.onion`.
  final String? onion;

  /// For `failed`.
  final TorFailure? failure;

  /// For `received`.
  final int? txId;

  /// For `received`, in the smallest unit.
  final BigInt? amount;

  /// For `received`.
  final bool repeated;

  /// For `refused`.
  final HttpRefusal? refusal;

  /// For `bootstrapped`, `publishing` and `ready`: the port of tor's SOCKS proxy on
  /// 127.0.0.1, for the app's own requests. It changes when tor restarts.
  final int? socksPort;

  const TorEvent({
    required this.kind,
    this.progress,
    this.onion,
    this.failure,
    this.txId,
    this.amount,
    this.repeated = false,
    this.refusal,
    this.socksPort,
  });

  @override
  int get hashCode =>
      kind.hashCode ^
      progress.hashCode ^
      onion.hashCode ^
      failure.hashCode ^
      txId.hashCode ^
      amount.hashCode ^
      repeated.hashCode ^
      refusal.hashCode ^
      socksPort.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TorEvent &&
          kind == other.kind &&
          progress == other.progress &&
          onion == other.onion &&
          failure == other.failure &&
          txId == other.txId &&
          amount == other.amount &&
          repeated == other.repeated &&
          refusal == other.refusal &&
          socksPort == other.socksPort;
}

enum TorStatusKind {
  /// Not started, stopped, or ended after a failure.
  off,
  starting,

  /// Sends work; the onion is not published, or could not be ([TorStatus.failure]).
  bootstrapped,
  publishing,

  /// Sends work and other wallets can reach this one at [TorStatus.onion].
  ready,
}

/// The wallet's tor now.
class TorStatus {
  final TorStatusKind kind;

  /// For `starting`, 0 to 100.
  final int? progress;

  /// For `ready`.
  final String? onion;

  /// Why the onion is not published while tor runs for sends: `listener` or `keys`.
  final TorFailure? failure;

  /// tor's SOCKS port on 127.0.0.1 while it can carry requests. It moves when tor's network
  /// is turned off and on (a refresh after a network change).
  final int? socksPort;

  const TorStatus({
    required this.kind,
    this.progress,
    this.onion,
    this.failure,
    this.socksPort,
  });

  static const off = TorStatus(kind: TorStatusKind.off);

  @override
  int get hashCode =>
      kind.hashCode ^
      progress.hashCode ^
      onion.hashCode ^
      failure.hashCode ^
      socksPort.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TorStatus &&
          kind == other.kind &&
          progress == other.progress &&
          onion == other.onion &&
          failure == other.failure &&
          socksPort == other.socksPort;
}

class NodeTip {
  final BigInt height;
  final String nodeVersion;

  /// Whether the node says it can take transactions; null for nodes that do not say (before
  /// 4.1.0), which are judged by their height alone.
  final bool? readyForTxs;

  const NodeTip({
    required this.height,
    required this.nodeVersion,
    this.readyForTxs,
  });

  @override
  int get hashCode => height.hashCode ^ nodeVersion.hashCode ^ readyForTxs.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NodeTip &&
          runtimeType == other.runtimeType &&
          height == other.height &&
          nodeVersion == other.nodeVersion &&
          readyForTxs == other.readyForTxs;
}

/// Progress of `EpicWallet::refresh`. Only the last event of a successful refresh has `summary`.
class RefreshProgress {
  /// 0..=100, never falling.
  final int percent;

  /// Short, for the user: "Checking your funds", "Scanning the chain", "Up to date".
  final String message;

  /// The balances after the refresh; set on the last event only.
  final WalletSummary? summary;

  const RefreshProgress({
    required this.percent,
    required this.message,
    this.summary,
  });

  @override
  int get hashCode => percent.hashCode ^ message.hashCode ^ summary.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RefreshProgress &&
          runtimeType == other.runtimeType &&
          percent == other.percent &&
          message == other.message &&
          summary == other.summary;
}

/// Progress of a scan or refresh, forwarded from epic-wallet's `StatusMessage`.
class ScanProgress {
  /// 0..=100, or `None` for messages that carry no percentage.
  final int? percent;
  final String message;
  final bool finished;

  /// What the scan did; on the `finished` event of a core that reports it, else null.
  final ScanResult? result;

  const ScanProgress({
    this.percent,
    required this.message,
    required this.finished,
    this.result,
  });

  @override
  int get hashCode => percent.hashCode ^ message.hashCode ^ finished.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScanProgress &&
          runtimeType == other.runtimeType &&
          percent == other.percent &&
          message == other.message &&
          finished == other.finished;
}

/// What a completed scan did, as LEPIC counts it. [resumed]: it continued a stopped scan, and
/// the counts cover only the part scanned this time. [unlocked] and [deleted] come only with
/// `deleteUnconfirmed`.
class ScanResult {
  const ScanResult({
    this.resumed = false,
    this.found = 0,
    this.restored = 0,
    this.revived = 0,
    this.unlocked = 0,
    this.deleted = 0,
    this.report,
  });

  final bool resumed;

  /// Outputs found on the chain, stored before or not.
  final int found;

  /// Found but not stored; now stored, each with a received transaction.
  final int restored;

  /// Stored as spent but unspent on the chain; their transactions were cancelled.
  final int revived;

  /// Locked but on the chain; spendable again, their transactions cancelled.
  final int unlocked;

  /// Unconfirmed and not on the chain; deleted, their transactions cancelled.
  final int deleted;

  /// What a scan from the start of the chain decided about the payments still open; null for
  /// a scan from any other height.
  final ScanReport? report;
}

/// What a scan from the start of the chain found, after the chain decided the payments.
class ScanReport {
  const ScanReport({required this.decided, required this.onChain, this.conflicts = const []});

  /// Every payment could be read from the node. False: [conflicts] may hold payments a later
  /// refresh confirms or closes.
  final bool decided;

  /// The coins on the chain: what a fresh restore of the phrase finds, without the change of
  /// open payments.
  final BigInt onChain;

  /// The payments still open, in id order, and what the scan did to each.
  final List<ScanConflict> conflicts;

  /// Nothing open and every payment read: the scan needs no list.
  bool get clean => decided && conflicts.isEmpty;
}

/// What a scan did to an open payment ([ScanConflict.action]).
enum ScanAction {
  /// Nothing: the scan ran without Delete unconfirmed.
  listed,

  /// Cancelled; [ScanConflict.cancelled] says how.
  cancelled,

  /// The chain holds its kernel.
  confirmed,

  /// It was posted, so the scan spends its coins back, as Recover does.
  spendingBack,

  /// It stays open; [ScanConflict.kept] says why.
  kept,
}

/// Why a scan with Delete unconfirmed kept a payment open.
enum ScanKept {
  /// The node's pool holds it: a block may still mine it.
  inPool,

  /// The node did not answer the pool read.
  poolUnread,

  /// The node could not be asked about it.
  nodeUnread,

  /// A spend back of it is under way.
  recoveryOpen,

  /// The node refused its spend back.
  spendBackRefused,

  /// Its spend back could not be built.
  spendBackFailed,

  /// Another action changed it during the scan.
  changed,
}

/// A payment a scan found still open.
class ScanConflict {
  ScanConflict({required this.txId, required this.action, BigInt? change, BigInt? locked, this.cancelled, this.kept})
      : change = change ?? BigInt.zero,
        locked = locked ?? BigInt.zero;

  final int txId;

  /// The value of its unconfirmed outputs the balance counts.
  final BigInt change;

  /// The value of the coins it locks.
  final BigInt locked;
  final ScanAction action;

  /// How the cancel ended, when [action] is [ScanAction.cancelled].
  final CancelOutcome? cancelled;

  /// Why it stays open, when [action] is [ScanAction.kept].
  final ScanKept? kept;
}

/// How a slate travelled or was written: JSON, or a sealed native `lepic.v1` slate.
enum SlateFormat { legacy, native }

/// A transaction slate travelling between two wallets as JSON.
class Slate {
  final String slateId;
  final String json;

  const Slate({required this.slateId, required this.json});

  @override
  int get hashCode => slateId.hashCode ^ json.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Slate &&
          runtimeType == other.runtimeType &&
          slateId == other.slateId &&
          json == other.json;
}

/// The answer to a received slate.
class ReceivedSlate extends Slate {
  /// The slate was received before: [json] is the answer given then, byte for byte, and
  /// nothing changed in the wallet. Show it as already answered, not as a second payment.
  final bool repeated;

  /// How the answer was written: `native` when the slate came as a native one.
  final SlateFormat format;

  const ReceivedSlate({
    required super.slateId,
    required super.json,
    this.repeated = false,
    this.format = SlateFormat.legacy,
  });

  @override
  int get hashCode => super.hashCode ^ repeated.hashCode ^ format.hashCode;

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is ReceivedSlate &&
      repeated == other.repeated &&
      format == other.format;
}

/// Which side of the money a slate message's author is on.
enum SlateRole { sender, receiver }

/// A participant's message as the slate carries it, epic-wallet's `send --message`. It travels
/// with the slate, so the other party sees it, unlike [TxEntry.note].
class SlateMessage {
  final SlateRole role;
  final String text;

  const SlateMessage({required this.role, required this.text});

  @override
  int get hashCode => role.hashCode ^ text.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SlateMessage &&
          runtimeType == other.runtimeType &&
          role == other.role &&
          text == other.text;
}

/// The longest slate message LEPIC signs, in UTF-8 bytes; it cuts a longer one there.
const int slateMessageMaxBytes = 256;

/// The text of the first message by [role] in [messages], or null.
String? messageBy(List<SlateMessage> messages, SlateRole role) =>
    messages.where((m) => m.role == role).firstOrNull?.text;

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// How far the QR texts of a payment scanned so far got. [json] is set once every part is
/// recovered; it is the file's text, not yet read as a payment.
class QrSlateProgress {
  final bool complete;

  /// Parts recovered so far, from the plain parts and the extra ones.
  final int received;

  /// Parts of the code; 0 when no text was given.
  final int count;
  final String? json;

  const QrSlateProgress({
    required this.complete,
    required this.received,
    required this.count,
    this.json,
  });

  @override
  int get hashCode => Object.hash(complete, received, count, json);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QrSlateProgress &&
          complete == other.complete &&
          received == other.received &&
          count == other.count &&
          json == other.json;
}

/// A slate's header, read without touching the wallet.
class SlateInfo {
  final String slateId;
  final BigInt amount;
  final BigInt fee;
  final SlateStage stage;

  /// The parties' messages, in the order they joined. Their signatures are not checked.
  final List<SlateMessage> messages;

  const SlateInfo({
    required this.slateId,
    required this.amount,
    required this.fee,
    required this.stage,
    this.messages = const [],
  });

  @override
  int get hashCode =>
      slateId.hashCode ^
      amount.hashCode ^
      fee.hashCode ^
      stage.hashCode ^
      Object.hashAll(messages);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SlateInfo &&
          runtimeType == other.runtimeType &&
          slateId == other.slateId &&
          amount == other.amount &&
          fee == other.fee &&
          stage == other.stage &&
          _listEquals(messages, other.messages);
}

/// A payment request paid from a file ([WalletSession.payRequestFile]): the answer (I2) to
/// hand back to whoever asked, who finishes and posts it.
class PaidRequestFile {
  final int txId;
  final String slateId;

  /// What the issuer receives.
  final BigInt amount;

  /// What this wallet pays on top.
  final BigInt fee;

  /// The answer slate's JSON.
  final String json;

  const PaidRequestFile({
    required this.txId,
    required this.slateId,
    required this.amount,
    required this.fee,
    required this.json,
  });

  @override
  int get hashCode => Object.hash(txId, slateId, amount, fee, json);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaidRequestFile &&
          txId == other.txId &&
          slateId == other.slateId &&
          amount == other.amount &&
          fee == other.fee &&
          json == other.json;
}

/// What a slate file asks this wallet to do.
enum SlateStage {
  /// Someone sends to us: sign it with `receive_slate` and return the response.
  send,

  /// The recipient's answer to one of our sends: `finalize_and_post` it.
  response,

  /// A payment request (an invoice, I1) someone asks this wallet to pay: reviewed, then paid
  /// with [WalletSession.payRequestFile] behind the PIN, which returns the answer file.
  request,

  /// The payer's answer to a request this wallet issued (I2, or the finalized I3):
  /// `finalize_and_post` finishes and posts it, as it does a [response].
  requestAnswer,
}

/// Whose spend a transaction row is. A row of this wallet's own log is [thisWallet].
enum TxOrigin {
  thisWallet,

  /// The chain shows coins of this wallet spent that this wallet's log has no send for: another
  /// wallet using the same recovery phrase sent them. Outgoing and confirmed, the amount is the
  /// spent inputs minus the change found; the fee and the recipient are unknown.
  otherWallet,

  /// A send another device linked to this wallet made (Linked devices); [TxEntry.deviceName]
  /// says which.
  linkedDevice,
}

/// How a linked device's payment that did not go through ended, as this device's row of it
/// reads ([TxEntry.deviceEnding]).
enum DeviceEnding {
  /// The coins were released on this device (by hand, or the device was removed); the other
  /// device may still send the payment.
  releasedHere,

  /// The other device cancelled it.
  cancelled,

  /// It failed on the other device; [TxEntry.deviceWhy] says why, as a code.
  failed,

  /// It ran out of time: the other device said so, or this device's fallback did.
  expired,
}

/// A payment from this wallet to itself, both sides one row: who paid and who collected it.
class TxMove {
  const TxMove({required this.amount, this.from, this.to});

  /// What went from one side to the other. The wallet is short only the fee.
  final BigInt amount;

  /// The linked device that paid it; null when this device did.
  final String? from;

  /// The linked device that collected it; null when this device did.
  final String? to;
}

/// The amount a transaction moved, excluding the fee, and whether it left the wallet. A move
/// between the wallet's own sides ([TxEntry.move]) left only its fee.
({BigInt amount, bool outgoing}) txAmount(TxEntry tx) {
  if (tx.move != null) return (amount: tx.fee ?? BigInt.zero, outgoing: true);
  final net = tx.amountCredited - tx.amountDebited;
  if (!net.isNegative) return (amount: net, outgoing: false);
  final sent = -net - (tx.fee ?? BigInt.zero);
  return (amount: sent.isNegative ? BigInt.zero : sent, outgoing: true);
}

/// The epic1 way a transaction went: a link paid, or an in-person code.
enum Epic1Via {
  link('link'),
  inPerson('in_person');

  const Epic1Via(this.stored);

  /// The value kept in the history archive.
  final String stored;

  static Epic1Via? fromStored(String? s) => values.where((v) => v.stored == s).firstOrNull;
}

/// Whether a payment was sealed, so that only the two wallets in it could read its slates: it
/// went through an epic1 link ([Epic1Via.link]), or LEPIC links it to a pairing ([pairingId],
/// written only where LEPIC sealed the slate) and its slate was never handed over plain
/// ([sentPlain]). An in-person code is not sealed.
bool txSealed({Epic1Via? epic1Via, String? pairingId, bool sentPlain = false}) =>
    !sentPlain && (epic1Via == Epic1Via.link || (pairingId != null && epic1Via != Epic1Via.inPerson));

/// The price of one EPIC in a currency, noted when the wallet first saw a payment: what the
/// History CSV's fiat columns multiply the amount by. Never fetched afterwards.
class PaymentRate {
  const PaymentRate({required this.price, required this.currency, required this.atUnix});

  /// Per EPIC; above zero.
  final double price;

  /// Lower-case code (`usd`), as the currency catalogue names it.
  final String currency;

  /// When the price was fetched (unix seconds).
  final int atUnix;

  @override
  int get hashCode => Object.hash(price, currency, atUnix);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentRate && price == other.price && currency == other.currency && atUnix == other.atUnix;
}

/// One transaction: epic-wallet's log merged with the app's history archive.
class TxEntry {
  /// Stable across restores: `s:<slate>`, else `k:<kernel>`, else `c:<commit>`, else `l:<id>`.
  final String key;

  /// Local log id, used for cancel. `None` for imported records.
  final int? id;
  final String? slateId;
  final TxKind kind;
  final TxStatus status;
  final TxSource source;
  final int createdAtUnix;

  /// The time the list is ordered and dated by: when the payment started, or for a row only the
  /// chain told of (restored, another wallet's, a reward) its block's time when known.
  final int timeUnix;
  final bool confirmed;
  final BigInt? blockHeight;
  final int? blockTimeUnix;
  final BigInt amountCredited;
  final BigInt amountDebited;
  final BigInt? fee;
  final int numInputs;
  final int numOutputs;
  final String? kernelExcess;

  /// Hex commitments of the outputs this transaction created for us (receive or change).
  final List<String> outputCommits;

  /// Epicbox address or URL of the other side, when known.
  final String? counterparty;

  /// The linked device that made this send, for a row of [TxOrigin.linkedDevice]; null else.
  final String? deviceName;

  /// For a row of [TxOrigin.otherWallet] while a device is linked: the linked device said these
  /// coins are none of its payments, so a third install of the wallet spent or received them.
  /// False while it has not said so: such a row is most likely the linked device's.
  final bool thirdInstall;

  /// A payment from this wallet to itself shown as one row ([foldMoves]): its own epic1 link
  /// paid and collected, by this device or the linked one. Null for any other row.
  final TxMove? move;

  /// A mining reward's output lock height, read from the output once known; null for other
  /// kinds, and until the output is read. Spendable from the block at this height on.
  final BigInt? rewardLockHeight;

  /// For a row of [TxOrigin.linkedDevice] that did not go through (status cancelled): how it
  /// ended. Null for a payment under way or confirmed.
  final DeviceEnding? deviceEnding;

  /// The other device's code for a failed payment (`notDelivered`, `refused`, `inputsSpent`,
  /// `other`); null when it gave none.
  final String? deviceWhy;

  /// What carried the slate, as LEPIC names it (`epicbox`, `file`, `http`, `tor`), when known.
  /// Not sent over the remote protocol.
  final String? transport;

  /// The user's private note. It stays on this device and in history backups.
  final String? note;

  /// The user's name for this transaction, shown as its title. Null when there is none.
  final String? label;

  /// Which fields the user entered: [label] when set, and on a restored row the sender
  /// ([counterparty]), method ([transport]) and [note] typed in its details. Shown as
  /// "Added by you"; a manual [counterparty] is never used for payment proofs.
  final Set<ManualField> manualFields;

  /// When the user last changed [manualFields] (unix seconds); null when none is set.
  final int? manualEditedAtUnix;

  /// The parties' signed slate messages, which both sides see. Empty for a restored or imported
  /// row.
  final List<SlateMessage> messages;
  final BigInt? ttlCutoffHeight;

  /// True when `cancel_transaction(id)` is allowed.
  final bool cancellable;

  /// True for a finished payment the node does not have, as far as the wallet knows: it never
  /// took it, or no longer holds it. `repost_transaction(key)` posts it again; nothing else does.
  final bool repostable;

  /// True for a send LEPIC finalized moments ago and is still posting, as far as the app can
  /// tell: LEPIC records the finalize before its post, so the row reads finalized while the
  /// node is asked. Shown as "Posting…", not "Not on the network"; [repostable] stays false
  /// until the post has really failed (refused, or still finalized after `postingFor`). Also true
  /// while the node was not asked about a payment yet ([nodeUnchecked]): "Checking…".
  final bool posting;

  /// True while this finished payment is not known to be on the network: [repostable] or [posting].
  bool get notOnNetwork => repostable || posting;

  /// True once the node took this payment or a block has it.
  bool get onNetwork => status == TxStatus.confirmed || blockHeight != null || (status == TxStatus.awaitingConfirmation && !notOnNetwork);

  /// True while this payment's own coins are on their way back ([recovery]) and no block has the
  /// payment: it can not be posted again meanwhile (the core refuses it).
  bool get recovering => (recovery?.open ?? false) && blockHeight == null;

  /// True when both sides are this wallet (a recovery, a split, a consolidation): its own coins
  /// moving, never a payment coming in.
  bool get toSelf => transport == 'self';

  /// True for a send no attempt has delivered (every attempt failed, or the app was killed
  /// before the first): only the user sends it again. Never true for the send being made right
  /// now, nor for a paid invoice, whose answer has its own state.
  final bool undelivered;

  /// Whether the user can send this payment again: [undelivered], or a payment to a contact or
  /// an epic1 address of which nothing shows that it arrived.
  bool get canSendAgain => (undelivered || deliveryUnknown) && !issuerPosted;

  /// What the list, the page and every notice say about getting this payment's latest message
  /// to the other side ([deliveryWord]); null when there is nothing to say. An answer to a
  /// received payment is only named once it was given up.
  TxDelivery? get openDelivery {
    final open = delivery == TxDelivery.sent ? null : delivery;
    final senderReported = senderReportedPostedAtUnix != null || senderReportedCancelledAtUnix != null;
    return switch (status) {
      TxStatus.awaitingRecipient when issuerPosted => null,
      TxStatus.awaitingRecipient when undelivered && open != TxDelivery.sending => TxDelivery.failed,
      TxStatus.awaitingRecipient when open == TxDelivery.sending || deliveryUnknown || (flow == TxFlow.invoice && !(checkout?.refused ?? false)) => open,
      TxStatus.awaitingConfirmation when awaitingPayer => open,
      TxStatus.awaitingConfirmation when kind == TxKind.received && open == TxDelivery.failed && blockHeight == null && !senderReported => open,
      _ => null,
    };
  }

  /// A payment this wallet made, no invoice and no row of the archive.
  bool get _ownPayment => kind == TxKind.sent && source == TxSource.wallet && flow == TxFlow.payment;

  /// A payment to a contact or an epic1 address whose server did not confirm it. A payment to an
  /// Epicbox address no wallet answered yet ([unansweredAtUnix]) was confirmed.
  bool get deliveryUnknown =>
      _ownPayment && status == TxStatus.awaitingRecipient && delivery == TxDelivery.uncertain && unansweredAtUnix == null;

  /// A sealed file made by hand for a paired contact: LEPIC files a payment through the
  /// contact's mailbox under Epicbox.
  bool get sealedFile =>
      _ownPayment && pairingId != null && counterparty == null && transport != 'epicbox' && delivery == null;

  /// Why the status is what it is, when that is not obvious, e.g. an imported send that never
  /// reached the chain.
  final String? statusDetail;

  /// True for a finished send with no open recovery whose inputs are all still held for it
  /// and pay the fee: [WalletSession.recoverTransaction] can spend them back to this wallet.
  final bool recoverable;

  /// The send's latest recovery, in any state.
  final TxRecovery? recovery;

  /// True when the Epicbox relay still holds this payment under an id, so a cancel can be
  /// told to the relay and through it to the other party (`relayCancelTransaction`): it has a
  /// relay id and is not finalized or posted.
  final bool relayCancellable;

  /// True when only a spend back ([WalletSession.recoverTransaction], at a fee) ends this
  /// payment: a cancel of it is refused with [WalletErrorKind.needsSpendBack]. A posted send, a
  /// finalized one the node did not refuse or that was given out as a file, a QR code or text
  /// ([WalletSession.finishedPaymentText]), a paid invoice, and both entries of such a send to
  /// this wallet. Its cutoff does not end it ([signedPastLimit]).
  final bool needsSpendBack;

  /// When this wallet finalized the send (unix seconds), if it did.
  final int? finalizedAtUnix;

  /// For a cancelled payment: why, when known.
  final CancelReason? cancelReason;

  /// Who started it: the sender ([TxFlow.payment]) or the receiver with an invoice
  /// ([TxFlow.invoice]). Imported and restored rows are payments.
  final TxFlow flow;

  /// For a row a scan found with no record ([TxSource.restored]): which scan, when LEPIC says.
  /// Null for other rows and for entries stored before LEPIC recorded it.
  final TxFoundDuring? foundDuring;

  /// Live state, never stored in the history file: a chain reorganisation touched this
  /// transaction ([TxChainReplaced]). Null for an ended one and when LEPIC reports none.
  final TxChainReplaced? chainReplaced;

  /// False when [timeUnix] is the time of the scan, not of the output's block (LEPIC could
  /// not read the block header). True for every other row.
  final bool datedByBlock;

  /// When the sender of this incoming Epicbox payment reported that it posted the transaction
  /// (unix seconds), while LEPIC still holds it waiting and the report is under an hour old;
  /// null otherwise. The sender's word only: [senderReportsPosted] says when to show it.
  final int? senderReportedPostedAtUnix;

  /// When the money moved: the block's time once it has one, else [timeUnix]. A row of a history
  /// file keeps the time the file gave it. For the CSV, the outputs, the balance chart, the
  /// backup reminder, the address a contact was last paid at and an invoice's paid time.
  int get settledUnix => source == TxSource.imported ? timeUnix : blockTimeUnix ?? timeUnix;

  /// When the sender of this incoming payment, already answered by this wallet, reported that
  /// it cancelled it (unix seconds); null otherwise. LEPIC keeps it after the payment ends here
  /// and drops it once the payment confirms. [senderCancelled] says when to show it.
  final int? senderReportedCancelledAtUnix;

  /// When the receiver of this send refused it unanswered (unix seconds); null otherwise. Only
  /// on a send the core could not erase then (one to this wallet itself, one an open recovery
  /// holds) or one an older version recorded: a declined send is erased, and
  /// [InvoiceEventKind.paymentDeclined] says so. [receiverDeclined] says when to show it.
  final int? receiverDeclinedAtUnix;

  /// The words the receiver gave when it declined this send ([receiverDeclinedAtUnix]); null
  /// when it gave none. Untrusted text: show it as plain text, never as markup or a link.
  final String? receiverDeclinedNote;

  /// The price of one EPIC this wallet noted when it first saw the payment (`PaymentRate`);
  /// null for a payment it saw before it noted any, or with no price at hand. From the archive,
  /// never from LEPIC.
  final PaymentRate? fiatRate;

  /// When a refresh marked this send over stock Epicbox unanswered, a day after it was made
  /// (unix seconds); null otherwise, and once the send is answered or ends. The recipient may
  /// be offline, or may have refused the payment without being able to say so. An answer that
  /// comes later still completes it. [sendUnanswered] says when to show it.
  final int? unansweredAtUnix;

  /// The pairing this payment was exchanged with (sealed to or from it, through its mailbox
  /// or as a sealed file), as LEPIC links it; null for any other row. The row and its details
  /// name the contact by it, as a mailbox payment has no address.
  final String? pairingId;

  /// Whose spend this is; [TxOrigin.thisWallet] for everything this wallet sent or received.
  final TxOrigin origin;

  /// Hex commitments of the inputs the transaction spent, when LEPIC lists them (the rows of
  /// [TxOrigin.otherWallet]); empty otherwise.
  final List<String> spentCommits;

  /// A [TxOrigin.otherWallet] send that only the node's answers show so far: no completed scan
  /// has covered its blocks yet (LEPIC clears it after the next one). False for every other row.
  final bool unverified;

  /// How an epic1 exchange carried this row (a link or an in-person code), when the app
  /// recorded one; null for every other row. LEPIC lists these as file sends.
  final Epic1Via? epic1Via;

  /// A checkout request this wallet paid: the shop's checked domain, or none for an unknown
  /// requester, and whether the shop refused the answer. Null for every other row.
  final CheckoutMark? checkout;

  /// An invoice payment this wallet made (paired or in person, not a checkout: [checkout] has its
  /// own mark) whose requester reports that it posted it. Their word only: it changes the words
  /// on the row, never the payment's state, its progress or its Cancel.
  final bool issuerPosted;

  /// The slate of this sealed payment was also handed over plain, by an earlier version that
  /// could (recorded in [Meta.plainResends]).
  final bool sentPlain;

  /// Where the post of this payment's slate stands, when the wallet posted it to a route of a
  /// payment link or a contact's mailbox; null for every other row.
  final TxDelivery? delivery;

  /// The posts of this finished send to the node, once there was one; null otherwise.
  final TxNodePost? nodePost;

  /// Sealed between the two wallets in it: [txSealed].
  bool get sealed => txSealed(epic1Via: epic1Via, pairingId: pairingId, sentPlain: sentPlain);

  /// The payment page offers Cancel, phone and desktop: a payment of this wallet's that is not
  /// confirmed or ended and that this wallet has in no block, posted included. What the cancel
  /// does is the core's answer ([cancelAsked], cancel_final.dart), never this row's state.
  bool get cancelOffered => source == TxSource.wallet && open;

  /// The wallet's own list has it as not finished, a payment a scan found included.
  bool get open =>
      id != null &&
      source != TxSource.imported &&
      kind != TxKind.coinbase &&
      // The received side of this wallet's own move: only its sent side can be cancelled.
      !(toSelf && kind == TxKind.received) &&
      blockHeight == null &&
      (status == TxStatus.awaitingRecipient || status == TxStatus.awaitingConfirmation);

  /// A payment out of this wallet that it signed and that is in no block: it can go through, so
  /// its coins stay locked until it is mined, recovered or cancelled.
  bool get signedUnmined =>
      source == TxSource.wallet &&
      blockHeight == null &&
      (status == TxStatus.awaitingRecipient || status == TxStatus.awaitingConfirmation) &&
      (needsSpendBack || (kind == TxKind.sent && status == TxStatus.awaitingConfirmation));

  /// [signedUnmined] with its cutoff reached at the chain's height [tip]: the core posts or
  /// delivers it no more, and it can still be mined.
  bool signedPastLimit(BigInt? tip) =>
      signedUnmined && tip != null && ttlCutoffHeight != null && tip >= ttlCutoffHeight!;

  const TxEntry({
    required this.key,
    this.id,
    this.slateId,
    required this.kind,
    required this.status,
    required this.source,
    required this.createdAtUnix,
    required this.timeUnix,
    required this.confirmed,
    this.blockHeight,
    this.blockTimeUnix,
    required this.amountCredited,
    required this.amountDebited,
    this.fee,
    required this.numInputs,
    required this.numOutputs,
    this.kernelExcess,
    required this.outputCommits,
    this.counterparty,
    this.deviceName,
    this.thirdInstall = false,
    this.move,
    this.rewardLockHeight,
    this.deviceEnding,
    this.deviceWhy,
    this.transport,
    this.note,
    this.label,
    this.manualFields = const {},
    this.manualEditedAtUnix,
    this.messages = const [],
    this.ttlCutoffHeight,
    required this.cancellable,
    required this.repostable,
    this.undelivered = false,
    this.posting = false,
    this.statusDetail,
    required this.recoverable,
    this.recovery,
    this.relayCancellable = false,
    this.needsSpendBack = false,
    this.finalizedAtUnix,
    this.cancelReason,
    this.flow = TxFlow.payment,
    this.foundDuring,
    this.chainReplaced,
    this.datedByBlock = true,
    this.senderReportedPostedAtUnix,
    this.senderReportedCancelledAtUnix,
    this.receiverDeclinedAtUnix,
    this.receiverDeclinedNote,
    this.fiatRate,
    this.unansweredAtUnix,
    this.pairingId,
    this.origin = TxOrigin.thisWallet,
    this.spentCommits = const [],
    this.unverified = false,
    this.epic1Via,
    this.checkout,
    this.issuerPosted = false,
    this.sentPlain = false,
    this.delivery,
    this.nodePost,
  });

  /// This row as one the linked device [name] received (Linked devices), with the payer's
  /// [message] it heard of when the row has none.
  TxEntry withDeviceName(String name, {String? message}) => TxEntry(
    key: key,
    id: id,
    slateId: slateId,
    kind: kind,
    status: status,
    source: source,
    createdAtUnix: createdAtUnix,
    timeUnix: timeUnix,
    confirmed: confirmed,
    blockHeight: blockHeight,
    blockTimeUnix: blockTimeUnix,
    amountCredited: amountCredited,
    amountDebited: amountDebited,
    fee: fee,
    numInputs: numInputs,
    numOutputs: numOutputs,
    kernelExcess: kernelExcess,
    outputCommits: outputCommits,
    counterparty: counterparty,
    deviceName: name,
    thirdInstall: thirdInstall,
    move: move,
    rewardLockHeight: rewardLockHeight,
    deviceEnding: deviceEnding,
    deviceWhy: deviceWhy,
    transport: transport,
    note: note,
    label: label,
    manualFields: manualFields,
    manualEditedAtUnix: manualEditedAtUnix,
    messages: messages.isEmpty && message != null ? [SlateMessage(role: SlateRole.sender, text: message)] : messages,
    ttlCutoffHeight: ttlCutoffHeight,
    cancellable: cancellable,
    repostable: repostable,
    undelivered: undelivered,
    posting: posting,
    statusDetail: statusDetail,
    recoverable: recoverable,
    recovery: recovery,
    relayCancellable: relayCancellable,
    needsSpendBack: needsSpendBack,
    finalizedAtUnix: finalizedAtUnix,
    cancelReason: cancelReason,
    flow: flow,
    foundDuring: foundDuring,
    chainReplaced: chainReplaced,
    datedByBlock: datedByBlock,
    senderReportedPostedAtUnix: senderReportedPostedAtUnix,
    senderReportedCancelledAtUnix: senderReportedCancelledAtUnix,
    receiverDeclinedAtUnix: receiverDeclinedAtUnix,
    receiverDeclinedNote: receiverDeclinedNote,
    fiatRate: fiatRate,
    unansweredAtUnix: unansweredAtUnix,
    pairingId: pairingId,
    origin: origin,
    spentCommits: spentCommits,
    unverified: unverified,
    epic1Via: epic1Via,
    checkout: checkout,
    issuerPosted: issuerPosted,
    sentPlain: sentPlain,
    delivery: delivery,
    nodePost: nodePost,
  );

  /// This row as one sent through the pairing [pairing] (the fakes mark their mailbox sends so).
  TxEntry withPairing(String pairing) => TxEntry(
    key: key,
    id: id,
    slateId: slateId,
    kind: kind,
    status: status,
    source: source,
    createdAtUnix: createdAtUnix,
    timeUnix: timeUnix,
    confirmed: confirmed,
    blockHeight: blockHeight,
    blockTimeUnix: blockTimeUnix,
    amountCredited: amountCredited,
    amountDebited: amountDebited,
    fee: fee,
    numInputs: numInputs,
    numOutputs: numOutputs,
    kernelExcess: kernelExcess,
    outputCommits: outputCommits,
    counterparty: counterparty,
    deviceName: deviceName,
    thirdInstall: thirdInstall,
    move: move,
    rewardLockHeight: rewardLockHeight,
    deviceEnding: deviceEnding,
    deviceWhy: deviceWhy,
    transport: transport,
    note: note,
    label: label,
    manualFields: manualFields,
    manualEditedAtUnix: manualEditedAtUnix,
    messages: messages,
    ttlCutoffHeight: ttlCutoffHeight,
    cancellable: cancellable,
    repostable: repostable,
    undelivered: undelivered,
    posting: posting,
    statusDetail: statusDetail,
    recoverable: recoverable,
    recovery: recovery,
    relayCancellable: relayCancellable,
    needsSpendBack: needsSpendBack,
    finalizedAtUnix: finalizedAtUnix,
    cancelReason: cancelReason,
    flow: flow,
    foundDuring: foundDuring,
    chainReplaced: chainReplaced,
    datedByBlock: datedByBlock,
    senderReportedPostedAtUnix: senderReportedPostedAtUnix,
    senderReportedCancelledAtUnix: senderReportedCancelledAtUnix,
    receiverDeclinedAtUnix: receiverDeclinedAtUnix,
    receiverDeclinedNote: receiverDeclinedNote,
    fiatRate: fiatRate,
    unansweredAtUnix: unansweredAtUnix,
    pairingId: pairing,
    origin: origin,
    spentCommits: spentCommits,
    unverified: unverified,
    epic1Via: epic1Via,
    checkout: checkout,
    issuerPosted: issuerPosted,
    sentPlain: sentPlain,
    delivery: delivery,
    nodePost: nodePost,
  );

  /// This row as one a third install of the wallet made ([thirdInstall]).
  TxEntry withThirdInstall() => TxEntry(
    key: key,
    id: id,
    slateId: slateId,
    kind: kind,
    status: status,
    source: source,
    createdAtUnix: createdAtUnix,
    timeUnix: timeUnix,
    confirmed: confirmed,
    blockHeight: blockHeight,
    blockTimeUnix: blockTimeUnix,
    amountCredited: amountCredited,
    amountDebited: amountDebited,
    fee: fee,
    numInputs: numInputs,
    numOutputs: numOutputs,
    kernelExcess: kernelExcess,
    outputCommits: outputCommits,
    counterparty: counterparty,
    deviceName: deviceName,
    thirdInstall: true,
    move: move,
    rewardLockHeight: rewardLockHeight,
    deviceEnding: deviceEnding,
    deviceWhy: deviceWhy,
    transport: transport,
    note: note,
    label: label,
    manualFields: manualFields,
    manualEditedAtUnix: manualEditedAtUnix,
    messages: messages,
    ttlCutoffHeight: ttlCutoffHeight,
    cancellable: cancellable,
    repostable: repostable,
    undelivered: undelivered,
    posting: posting,
    statusDetail: statusDetail,
    recoverable: recoverable,
    recovery: recovery,
    relayCancellable: relayCancellable,
    needsSpendBack: needsSpendBack,
    finalizedAtUnix: finalizedAtUnix,
    cancelReason: cancelReason,
    flow: flow,
    foundDuring: foundDuring,
    chainReplaced: chainReplaced,
    datedByBlock: datedByBlock,
    senderReportedPostedAtUnix: senderReportedPostedAtUnix,
    senderReportedCancelledAtUnix: senderReportedCancelledAtUnix,
    receiverDeclinedAtUnix: receiverDeclinedAtUnix,
    receiverDeclinedNote: receiverDeclinedNote,
    fiatRate: fiatRate,
    unansweredAtUnix: unansweredAtUnix,
    pairingId: pairingId,
    origin: origin,
    spentCommits: spentCommits,
    unverified: unverified,
    epic1Via: epic1Via,
    checkout: checkout,
    issuerPosted: issuerPosted,
    sentPlain: sentPlain,
    delivery: delivery,
    nodePost: nodePost,
  );

  /// This row as [to], a payment from this wallet to itself: its other side's [credited] and
  /// [outputs] folded in, so it moves only the fee ([foldMoves]).
  TxEntry withMove(TxMove to, {required BigInt credited, required List<String> outputs}) =>
      _withCoins(move: to, credited: credited, outputs: outputs, thirdInstall: false);

  /// This spend by another wallet with the coins it left over, [credited] in all, folded in
  /// ([foldOtherWalletChange]): the row then shows what left the wallet.
  TxEntry withReturned({required BigInt credited, required List<String> outputs}) =>
      _withCoins(move: move, credited: credited, outputs: outputs, thirdInstall: thirdInstall);

  TxEntry _withCoins({required TxMove? move, required BigInt credited, required List<String> outputs, required bool thirdInstall}) => TxEntry(
    key: key,
    id: id,
    slateId: slateId,
    kind: kind,
    status: status,
    source: source,
    createdAtUnix: createdAtUnix,
    timeUnix: timeUnix,
    confirmed: confirmed,
    blockHeight: blockHeight,
    blockTimeUnix: blockTimeUnix,
    amountCredited: credited,
    amountDebited: amountDebited,
    fee: fee,
    numInputs: numInputs,
    numOutputs: numOutputs,
    kernelExcess: kernelExcess,
    outputCommits: outputs,
    counterparty: counterparty,
    deviceName: deviceName,
    thirdInstall: thirdInstall,
    move: move,
    rewardLockHeight: rewardLockHeight,
    deviceEnding: deviceEnding,
    deviceWhy: deviceWhy,
    transport: transport,
    note: note,
    label: label,
    manualFields: manualFields,
    manualEditedAtUnix: manualEditedAtUnix,
    messages: messages,
    ttlCutoffHeight: ttlCutoffHeight,
    cancellable: cancellable,
    repostable: repostable,
    undelivered: undelivered,
    posting: posting,
    statusDetail: statusDetail,
    recoverable: recoverable,
    recovery: recovery,
    relayCancellable: relayCancellable,
    needsSpendBack: needsSpendBack,
    finalizedAtUnix: finalizedAtUnix,
    cancelReason: cancelReason,
    flow: flow,
    foundDuring: foundDuring,
    chainReplaced: chainReplaced,
    datedByBlock: datedByBlock,
    senderReportedPostedAtUnix: senderReportedPostedAtUnix,
    senderReportedCancelledAtUnix: senderReportedCancelledAtUnix,
    receiverDeclinedAtUnix: receiverDeclinedAtUnix,
    receiverDeclinedNote: receiverDeclinedNote,
    fiatRate: fiatRate,
    unansweredAtUnix: unansweredAtUnix,
    pairingId: pairingId,
    origin: origin,
    spentCommits: spentCommits,
    unverified: unverified,
    epic1Via: epic1Via,
    checkout: checkout,
    issuerPosted: issuerPosted,
    sentPlain: sentPlain,
    delivery: delivery,
    nodePost: nodePost,
  );

  /// This mining reward with its output's lock [height] known.
  TxEntry withRewardLockHeight(BigInt? height) => TxEntry(
    key: key,
    id: id,
    slateId: slateId,
    kind: kind,
    status: status,
    source: source,
    createdAtUnix: createdAtUnix,
    timeUnix: timeUnix,
    confirmed: confirmed,
    blockHeight: blockHeight,
    blockTimeUnix: blockTimeUnix,
    amountCredited: amountCredited,
    amountDebited: amountDebited,
    fee: fee,
    numInputs: numInputs,
    numOutputs: numOutputs,
    kernelExcess: kernelExcess,
    outputCommits: outputCommits,
    counterparty: counterparty,
    deviceName: deviceName,
    thirdInstall: thirdInstall,
    move: move,
    rewardLockHeight: height,
    deviceEnding: deviceEnding,
    deviceWhy: deviceWhy,
    transport: transport,
    note: note,
    label: label,
    manualFields: manualFields,
    manualEditedAtUnix: manualEditedAtUnix,
    messages: messages,
    ttlCutoffHeight: ttlCutoffHeight,
    cancellable: cancellable,
    repostable: repostable,
    undelivered: undelivered,
    posting: posting,
    statusDetail: statusDetail,
    recoverable: recoverable,
    recovery: recovery,
    relayCancellable: relayCancellable,
    needsSpendBack: needsSpendBack,
    finalizedAtUnix: finalizedAtUnix,
    cancelReason: cancelReason,
    flow: flow,
    foundDuring: foundDuring,
    chainReplaced: chainReplaced,
    datedByBlock: datedByBlock,
    senderReportedPostedAtUnix: senderReportedPostedAtUnix,
    senderReportedCancelledAtUnix: senderReportedCancelledAtUnix,
    receiverDeclinedAtUnix: receiverDeclinedAtUnix,
    receiverDeclinedNote: receiverDeclinedNote,
    fiatRate: fiatRate,
    unansweredAtUnix: unansweredAtUnix,
    pairingId: pairingId,
    origin: origin,
    spentCommits: spentCommits,
    unverified: unverified,
    epic1Via: epic1Via,
    checkout: checkout,
    issuerPosted: issuerPosted,
    sentPlain: sentPlain,
    delivery: delivery,
    nodePost: nodePost,
  );

  /// A request this wallet sent: an invoice it issued, paid or not. LEPIC keeps it as an
  /// incoming transaction like a signed receive.
  bool get isRequest =>
      flow == TxFlow.invoice &&
      (kind == TxKind.received || kind == TxKind.receivedCancelled);

  /// A request this wallet sent that the payer has not paid yet: LEPIC still holds it as
  /// received, the only state in which it can be cancelled.
  bool get awaitingPayer =>
      isRequest &&
      status == TxStatus.awaitingConfirmation &&
      cancellable &&
      blockHeight == null;

  @override
  int get hashCode =>
      key.hashCode ^
      id.hashCode ^
      slateId.hashCode ^
      kind.hashCode ^
      status.hashCode ^
      source.hashCode ^
      createdAtUnix.hashCode ^
      timeUnix.hashCode ^
      confirmed.hashCode ^
      blockHeight.hashCode ^
      blockTimeUnix.hashCode ^
      amountCredited.hashCode ^
      amountDebited.hashCode ^
      fee.hashCode ^
      numInputs.hashCode ^
      numOutputs.hashCode ^
      kernelExcess.hashCode ^
      outputCommits.hashCode ^
      counterparty.hashCode ^
      deviceName.hashCode ^
      thirdInstall.hashCode ^
      rewardLockHeight.hashCode ^
      deviceEnding.hashCode ^
      deviceWhy.hashCode ^
      transport.hashCode ^
      note.hashCode ^
      label.hashCode ^
      Object.hashAllUnordered(manualFields) ^
      manualEditedAtUnix.hashCode ^
      Object.hashAll(messages) ^
      ttlCutoffHeight.hashCode ^
      cancellable.hashCode ^
      repostable.hashCode ^
      undelivered.hashCode ^
      posting.hashCode ^
      statusDetail.hashCode ^
      recoverable.hashCode ^
      recovery.hashCode ^
      relayCancellable.hashCode ^
      needsSpendBack.hashCode ^
      finalizedAtUnix.hashCode ^
      cancelReason.hashCode ^
      flow.hashCode ^
      foundDuring.hashCode ^
      chainReplaced.hashCode ^
      datedByBlock.hashCode ^
      senderReportedPostedAtUnix.hashCode ^
      senderReportedCancelledAtUnix.hashCode ^
      receiverDeclinedAtUnix.hashCode ^
      receiverDeclinedNote.hashCode ^
      fiatRate.hashCode ^
      unansweredAtUnix.hashCode ^
      pairingId.hashCode ^
      origin.hashCode ^
      Object.hashAll(spentCommits) ^
      unverified.hashCode ^
      epic1Via.hashCode ^
      checkout.hashCode ^
      issuerPosted.hashCode ^
      sentPlain.hashCode ^
      delivery.hashCode ^
      nodePost.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TxEntry &&
          runtimeType == other.runtimeType &&
          key == other.key &&
          id == other.id &&
          slateId == other.slateId &&
          kind == other.kind &&
          status == other.status &&
          source == other.source &&
          createdAtUnix == other.createdAtUnix &&
          timeUnix == other.timeUnix &&
          confirmed == other.confirmed &&
          blockHeight == other.blockHeight &&
          blockTimeUnix == other.blockTimeUnix &&
          amountCredited == other.amountCredited &&
          amountDebited == other.amountDebited &&
          fee == other.fee &&
          numInputs == other.numInputs &&
          numOutputs == other.numOutputs &&
          kernelExcess == other.kernelExcess &&
          outputCommits == other.outputCommits &&
          counterparty == other.counterparty &&
          deviceName == other.deviceName &&
          thirdInstall == other.thirdInstall &&
          rewardLockHeight == other.rewardLockHeight &&
          deviceEnding == other.deviceEnding &&
          deviceWhy == other.deviceWhy &&
          transport == other.transport &&
          note == other.note &&
          label == other.label &&
          manualFields.length == other.manualFields.length &&
          manualFields.containsAll(other.manualFields) &&
          manualEditedAtUnix == other.manualEditedAtUnix &&
          _listEquals(messages, other.messages) &&
          ttlCutoffHeight == other.ttlCutoffHeight &&
          cancellable == other.cancellable &&
          repostable == other.repostable &&
          undelivered == other.undelivered &&
          posting == other.posting &&
          statusDetail == other.statusDetail &&
          recoverable == other.recoverable &&
          recovery == other.recovery &&
          relayCancellable == other.relayCancellable &&
          needsSpendBack == other.needsSpendBack &&
          finalizedAtUnix == other.finalizedAtUnix &&
          cancelReason == other.cancelReason &&
          flow == other.flow &&
          foundDuring == other.foundDuring &&
          chainReplaced == other.chainReplaced &&
          datedByBlock == other.datedByBlock &&
          senderReportedPostedAtUnix == other.senderReportedPostedAtUnix &&
          senderReportedCancelledAtUnix == other.senderReportedCancelledAtUnix &&
          receiverDeclinedAtUnix == other.receiverDeclinedAtUnix &&
          receiverDeclinedNote == other.receiverDeclinedNote &&
          fiatRate == other.fiatRate &&
          unansweredAtUnix == other.unansweredAtUnix &&
          pairingId == other.pairingId &&
          origin == other.origin &&
          _listEquals(spentCommits, other.spentCommits) &&
          unverified == other.unverified &&
          epic1Via == other.epic1Via &&
          checkout == other.checkout &&
          issuerPosted == other.issuerPosted &&
          sentPlain == other.sentPlain &&
          delivery == other.delivery &&
          nodePost == other.nodePost;
}

/// [tx] is "to be posted elsewhere": a send finalized and not posted ([TxEntry.repostable]:
/// LEPIC stores it so, as one the node refused, when Kill switch finalizes it without a node)
/// while [killSwitch] holds every connection, so the finished payment is saved or shown to
/// post it from a device that is online. Out of Kill switch the wallet posts it itself (the
/// desktop's `Tx.postElsewhere` is the same test). One posted before without an answer
/// ([nodeSilent]) may be on the network already, so it is not.
bool toPostElsewhere(TxEntry tx, {required bool killSwitch}) =>
    killSwitch && tx.repostable && !tx.confirmed && !tx.recovering && !nodeSilent(tx.nodePost);

/// A finished payment (a send finalized and not posted) read without posting it: what
/// "Post a finished payment" shows before it posts ([WalletSession.inspectFinished]).
class FinishedPayment {
  const FinishedPayment({required this.slateId, required this.amount, required this.fee, this.kernelExcess});

  final String slateId;
  final BigInt amount;
  final BigInt fee;
  final String? kernelExcess;

  @override
  bool operator ==(Object other) =>
      other is FinishedPayment && other.slateId == slateId && other.amount == amount && other.fee == fee && other.kernelExcess == kernelExcess;

  @override
  int get hashCode => Object.hash(slateId, amount, fee, kernelExcess);
}

/// How long a sender's posted report shows, as LEPIC keeps it.
const senderReportWindow = Duration(hours: 1);

/// Whether [tx] shows that its sender reports it posted: an incoming Epicbox or epic1 payment
/// (not a request) still waiting for its sender, with a report under [senderReportWindow] old
/// at [now]. Advisory: the payment counts only once the chain confirms it, and then this is
/// false. LEPIC lists an epic1 receive as a file receive ([TxEntry.epic1Via] marks it). Other
/// Link (HTTP, Tor) and Direct (QR Payment, File Transfer) payments never show it.
bool senderReportsPosted(TxEntry tx, {required DateTime now}) {
  final at = tx.senderReportedPostedAtUnix;
  if (at == null) return false;
  if (tx.kind != TxKind.received || tx.isRequest) return false;
  if (tx.transport != 'epicbox' && tx.epic1Via == null) return false;
  if (tx.status != TxStatus.awaitingConfirmation || tx.blockHeight != null) return false;
  return now.difference(DateTime.fromMillisecondsSinceEpoch(at * 1000)) < senderReportWindow;
}

/// Whether [tx] is the row of a receive the linked device reports ([TxOrigin.otherWallet]) and
/// this install's own wallet has not seen on the chain yet. It reads as pending, never as
/// received; once this install's chain row exists, that row replaces it.
bool isReportedReceive(TxEntry tx) =>
    tx.origin == TxOrigin.otherWallet && tx.deviceName != null && !tx.confirmed && tx.blockHeight == null;

/// Whether [tx] is an incoming payment (not a request) whose sender reported that it cancelled
/// it, and which has not confirmed: still waiting here ([senderCancelPending]) or already
/// released. Reads "Cancelled by the sender".
bool senderCancelled(TxEntry tx) =>
    tx.senderReportedCancelledAtUnix != null &&
    !tx.isRequest &&
    (tx.kind == TxKind.received || tx.kind == TxKind.receivedCancelled) &&
    tx.status != TxStatus.confirmed &&
    !tx.confirmed &&
    tx.blockHeight == null;

/// Whether [tx] is a send this wallet made whose receiver refused it unanswered and that is
/// still stored (see [TxEntry.receiverDeclinedAtUnix]). Reads "Declined by the receiver".
bool receiverDeclined(TxEntry tx) =>
    tx.receiverDeclinedAtUnix != null &&
    !tx.isRequest &&
    (tx.kind == TxKind.sent || tx.kind == TxKind.sentCancelled);

/// Whether [tx] is a send over stock Epicbox still waiting for its answer a day after it was
/// made ([TxEntry.unansweredAtUnix]). Reads "Not answered yet".
bool sendUnanswered(TxEntry tx) =>
    tx.unansweredAtUnix != null && !tx.isRequest && tx.kind == TxKind.sent && tx.status == TxStatus.awaitingRecipient;

/// [senderCancelled] and still waiting for its sender here: the app releases it by itself
/// (sender_cancel.dart), and Cancel is offered at once, without [receiveCancelHold].
bool senderCancelPending(TxEntry tx) =>
    senderCancelled(tx) && tx.kind == TxKind.received && tx.status == TxStatus.awaitingConfirmation;

/// How long after this wallet signs an incoming payment its Cancel stays out of the way. The
/// sender finalizes and posts in that time, and this wallet, having returned its signature,
/// cannot stop it: a cancel then would only mislead. Nothing of this wallet's is locked
/// meanwhile, so waiting costs nothing. After the hold, Cancel is there to clear a payment the
/// sender never posted; LEPIC asks the node first either way and refuses one the network has.
const receiveCancelHold = Duration(minutes: 15);

/// Where Cancel stands for an incoming payment this wallet signed ([TxEntry.createdAtUnix] is
/// the moment it took the payment in and returned its half). Pure: the screens read it with
/// their clock. See [incomingCancelOf].
class IncomingCancel {
  const IncomingCancel({
    required this.signedAgo,
    required this.holdLeft,
    this.senderCancelled = false,
  });

  /// How long ago this wallet signed, never negative.
  final Duration signedAgo;

  /// What is left of [receiveCancelHold]; zero once it is over.
  final Duration holdLeft;

  /// The sender reports it cancelled the payment ([senderCancelPending]): Cancel is offered at
  /// once, as an ordinary button, whatever the hold says.
  final bool senderCancelled;

  /// Whether the screen offers Cancel: the sender cancelled, or the hold is over. A sender's
  /// report that it posted ([senderReportsPosted]) is a claim this wallet has not seen on the
  /// chain, and holds nothing back.
  bool get offered => senderCancelled || holdLeft == Duration.zero;

  /// Whole minutes of the hold left, at least 1 while any is left, for a "becomes possible in
  /// N minutes" line.
  int get holdMinutesLeft => holdLeft == Duration.zero ? 0 : (holdLeft.inSeconds / 60).ceil();
}

/// [IncomingCancel] for [tx] at [now]. For a payment that is not an incoming one still waiting
/// for its sender ([TxKind.received], no block, not a request) Cancel is simply offered, so
/// callers keep the other rules (LEPIC's `cancellable`, invoices) in one place.
IncomingCancel incomingCancelOf(TxEntry tx, {required DateTime now}) {
  final waitingSender = tx.kind == TxKind.received &&
      !tx.isRequest &&
      tx.status == TxStatus.awaitingConfirmation &&
      tx.blockHeight == null;
  if (!waitingSender) {
    return const IncomingCancel(signedAgo: Duration.zero, holdLeft: Duration.zero);
  }
  return incomingCancelAt(
    signedAt: DateTime.fromMillisecondsSinceEpoch(tx.createdAtUnix * 1000),
    now: now,
    senderCancelled: senderCancelPending(tx),
  );
}

/// [IncomingCancel] for a payment signed at [signedAt], for screens whose rows keep the time
/// and the sender's report but not the entry (the desktop's `Tx`).
IncomingCancel incomingCancelAt({required DateTime signedAt, required DateTime now, bool senderCancelled = false}) {
  var ago = now.difference(signedAt);
  if (ago.isNegative) ago = Duration.zero;
  final left = receiveCancelHold - ago;
  return IncomingCancel(
    signedAgo: ago,
    holdLeft: left.isNegative ? Duration.zero : left,
    senderCancelled: senderCancelled,
  );
}

/// How a chain reorganisation touched a transaction (LEPIC `ChainReplaced`).
enum TxChainReplaced {
  /// An open send waiting for inputs a reorganisation took. Only the user posts it again.
  inputsReplaced,

  /// Confirmed until its block was replaced; open again, with no confirmed height.
  reopened,

  /// An open incoming payment while the wallet saw a block replaced in the last 60 blocks.
  recent,
}

/// Which scan found an output with no record (LEPIC `FoundDuring`).
enum TxFoundDuring {
  /// The first scan after a restore from the recovery phrase: the wallet held it before.
  restore,

  /// Any later scan (a balance recheck), or the first scan of a new wallet.
  rescan,
}

enum TxKind { coinbase, received, sent, receivedCancelled, sentCancelled }

/// Which side started a transaction. With [TxKind] it tells the four kinds apart: an
/// incoming payment was received and an outgoing one sent; an incoming invoice was issued by
/// this wallet (a request) and an outgoing one paid by it.
enum TxFlow { payment, invoice }

/// Where a transaction row comes from.
enum TxSource {
  /// Made by this wallet (live in epic-wallet's log).
  wallet,

  /// Rebuilt by a scan from an unspent output; details beyond amount and height are unknown.
  restored,

  /// From an imported history file, with no live row in this wallet.
  imported,
}

/// Where a transaction stands, as far as this wallet can tell.
enum TxStatus {
  /// Our send, not yet signed by the recipient (not finalized).
  awaitingRecipient,

  /// Finalized send, or a receive we signed, not yet seen on chain.
  awaitingConfirmation,
  confirmed,
  cancelled,
}

/// Everything needed to locate a wallet on disk and reach its node and epicbox relay.
class WalletConfig {
  /// Directory owned by this wallet. The wallet creates `wallet_data/` inside it.
  final String dataDir;
  final Chain chain;

  /// Node base URL, e.g. `https://node.example.org` or `http://127.0.0.1:<port>`.
  final String nodeUrl;

  /// Basic-auth secret (user `epic`) sent with every node request. Optional: public nodes need
  /// none. With owner access the node's own sync status gates a refresh; without it the core
  /// judges sync from the foreign API tip (see `core/node.rs`).
  final String? nodeApiSecret;

  /// Epicbox relay domain used for the wallet's address, e.g. `epicbox.example.org`.
  final String epicboxDomain;
  final int epicboxPort;

  /// The wallet's id in the desktop wallet registry. Null for the single wallet of a phone and
  /// for registry wallet 1 of 0.1.0 (`legacy-<chain>`), whose store keys keep the old prefix.
  final String? walletId;

  const WalletConfig({
    required this.dataDir,
    required this.chain,
    required this.nodeUrl,
    this.nodeApiSecret,
    required this.epicboxDomain,
    required this.epicboxPort,
    this.walletId,
    this.offline = false,
  });

  /// Kill switch: the session refuses its node and relay at once (LEPIC's `WalletConfig.offline`
  /// once the pinned LEPIC has it, [walletOfflineSessions]); cold File and QR payments use the
  /// last confirmed tip and finalizing stores without posting. Entering or leaving Kill switch
  /// opens the session again.
  final bool offline;

  WalletConfig withOffline(bool on) => WalletConfig(
    dataDir: dataDir,
    chain: chain,
    nodeUrl: nodeUrl,
    nodeApiSecret: nodeApiSecret,
    epicboxDomain: epicboxDomain,
    epicboxPort: epicboxPort,
    walletId: walletId,
    offline: on,
  );

  @override
  int get hashCode =>
      walletId.hashCode ^
      dataDir.hashCode ^
      chain.hashCode ^
      nodeUrl.hashCode ^
      nodeApiSecret.hashCode ^
      epicboxDomain.hashCode ^
      epicboxPort.hashCode ^
      offline.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WalletConfig &&
          runtimeType == other.runtimeType &&
          dataDir == other.dataDir &&
          walletId == other.walletId &&
          chain == other.chain &&
          nodeUrl == other.nodeUrl &&
          nodeApiSecret == other.nodeApiSecret &&
          epicboxDomain == other.epicboxDomain &&
          epicboxPort == other.epicboxPort &&
          offline == other.offline;
}

/// The single error type every API call returns. Dart receives it as a thrown exception.
class WalletError implements Exception {
  final WalletErrorKind kind;
  final String message;

  /// The transaction the failed call stored and left behind, inputs locked, when a later step
  /// failed or its clean-up cancel failed: cancel it or try its step again. Null when none.
  final int? txId;

  /// The payment the failed call left stored and waiting ([txId]): the core sends it later by
  /// itself, so a second one beside it would pay twice. Null when none waits, also for one the
  /// recipient cancelled on the relay, and for the earlier payment [WalletErrorKind.slateIdTaken]
  /// names: this call stored nothing.
  int? get waitingTxId => kind == WalletErrorKind.cancelledOnRelay || kind == WalletErrorKind.slateIdTaken ? null : txId;

  /// Whether the failed call may have stored its payment with nothing here to tell: the
  /// payments could not be read after it.
  final bool mayBeStored;

  /// The file a damaged database was moved to, for [WalletErrorKind.damagedDatabase] and
  /// [WalletErrorKind.damagedKept]. Null for every other kind.
  final String? setAside;

  /// The seconds a mailbox or peer asked the wallet to wait before the next try, when its
  /// refusal named a wait (a rate limit or a full slot). Null otherwise.
  final int? retryAfterSecs;

  /// Set when a server refused the post (as against not answering), with the mailbox the
  /// refusal names. Null for every other error.
  final PostRefusal? refusal;

  /// Which of the two payment file refusals the screens name this is, for a
  /// [WalletErrorKind.invalidSlate] that is one of them. Null for every other error.
  final SlateRefusal? slateRefusal;

  /// The network fee the payment would cost now, for [WalletErrorKind.feeAboveMaximum]. Null for
  /// every other error.
  final BigInt? neededFee;

  const WalletError({
    required this.kind,
    required this.message,
    this.txId,
    this.neededFee,
    this.setAside,
    this.retryAfterSecs,
    this.refusal,
    this.slateRefusal,
    this.mayBeStored = false,
  });

  @override
  int get hashCode =>
      kind.hashCode ^
      message.hashCode ^
      txId.hashCode ^
      mayBeStored.hashCode ^
      setAside.hashCode ^
      retryAfterSecs.hashCode ^
      refusal.hashCode ^
      slateRefusal.hashCode ^
      neededFee.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WalletError &&
          runtimeType == other.runtimeType &&
          kind == other.kind &&
          message == other.message &&
          txId == other.txId &&
          mayBeStored == other.mayBeStored &&
          setAside == other.setAside &&
          retryAfterSecs == other.retryAfterSecs &&
          refusal == other.refusal &&
          slateRefusal == other.slateRefusal &&
          neededFee == other.neededFee;

  @override
  String toString() => 'WalletError(${kind.name}): $message';
}

/// A payment file the wallet refused for a reason the screens name. Every other refused file
/// has one text.
enum SlateRefusal {
  /// A response file for a payment this wallet did not send: the wallet's own response file
  /// opened in it, most often. It belongs to the sender of the payment file.
  notSent,

  /// A payment file for a payment this wallet already has: received before with other
  /// content, or cancelled or expired here. The sender has to make a new one.
  alreadyReceived,

  /// A response to a payment this wallet sent and then cancelled, or that expired here: its
  /// coins are back, so the response finishes nothing.
  sendCancelled,
}

/// A server refused a post: a payment, an answer or a cancel it would not take.
class PostRefusal {
  /// The mailbox that refused, `host` or `host:port` as addresses write it. Null when the
  /// refusal names none: the recipient's Epicbox server then.
  final String? mailbox;

  const PostRefusal({this.mailbox});

  @override
  int get hashCode => mailbox.hashCode;

  @override
  bool operator ==(Object other) => other is PostRefusal && other.mailbox == mailbox;

  @override
  String toString() => 'PostRefusal(${mailbox ?? 'unnamed'})';
}

/// How [WalletSession.cancelTransaction] ended.
enum CancelOutcome {
  /// Cancelled now: its coins are spendable again.
  cancelled,

  /// It was cancelled already; nothing changed.
  alreadyCancelled,

  /// Another device with this phrase spent a coin of it, so it can never be mined: it ended
  /// cancelled and its change is gone.
  spentElsewhere,
}

/// How [WalletSession.recoverTransaction] ended.
enum RecoverOutcome {
  /// The node took the spend back; [TxEntry.recovery] shows where it stands.
  recovering,

  /// The spend back is stored, and the node did not confirm that it has it
  /// ([RecoveryState.uncertain]). Only another press sends it again.
  uncertain,

  /// The node refused the spend back ([RecoveryState.failed]): the payment is as it was.
  refused,

  /// Another device with this phrase spent a coin of the send: it ended cancelled, and
  /// nothing was left to spend back.
  spentElsewhere,
}

enum WalletErrorKind {
  invalidMnemonic,
  wrongPassword,
  walletAlreadyExists,
  walletNotFound,
  nodeUnreachable,
  notEnoughFunds,
  invalidSlate,
  invalidArgument,

  /// The epicbox relay or the recipient's HTTP listener could not be reached, or refused.
  transportFailed,

  /// No pending invoice has the id given to pay or decline: it was paid, declined, withdrawn
  /// or has expired. Nothing was changed.
  invoiceNotFound,

  /// The amount given to pay an invoice is not the invoiced amount. Nothing was paid.
  amountMismatch,

  /// The invoice was paid already (here, or its answer was stored). Nothing more was paid.
  invoiceAlreadyPaid,

  /// The invoice's kernel is locked until a block above the chain's tip; it cannot be paid.
  /// Nothing was stored.
  invoiceLockedAboveTip,

  /// The invoice or its answer differs from what was stored for it. Nothing was paid.
  invoiceChanged,

  /// The invoice's time limit (or height) does not fit this chain: made on another network, or
  /// by a wallet whose node is far off. Nothing was paid.
  invoiceNotForThisChain,

  /// A wallet is still open on another network, or a call on this wallet is still running
  /// (network switch, delete). Waiting a moment and trying again usually works.
  chainBusy,

  /// A call on this wallet is still running, or the wallet is being deleted. `delete_wallet`
  /// returns it after waiting 20 s. Trying again in a moment usually works.
  walletBusy,

  /// The network mode refused the connection (Node only, Kill switch): LEPIC's own gate.
  networkOff,

  /// The recipient answered at or too near the payment's 14-day limit. The payment was
  /// cancelled instead of finished: nothing was sent and the funds are unlocked.
  paymentExpired,

  /// A payment this wallet signed is past its cutoff: it is not posted or delivered again, and
  /// it can still go through ([TxEntry.signedPastLimit]).
  signedPastLimit,

  /// A paid request of this wallet is past its cutoff: it is not posted again.
  requestPastLimit,

  /// The wallet was rebuilt from its phrase (a restore, or a damaged database) and the scan
  /// from block 0 has not finished yet: no new output key is handed out, so receiving, sending
  /// and invoices are refused until it does. A scan with no start height finishes it.
  restoreScanRequired,

  /// [WalletService.resetPassword] was given a valid phrase of another wallet: nothing changed.
  phraseMismatch,

  /// The wallet database was damaged; the core set it aside and kept it ([WalletError.setAside]
  /// names the file). Nothing new was made, and opening again fails with [damagedKept]. Once the
  /// user asks, [WalletService.startOver] makes a new, empty database, and a scan from block 0
  /// brings the funds back. History, labels and messages are not in the new one.
  damagedDatabase,

  /// No wallet database, and a damaged one set aside earlier is kept ([WalletError.setAside]
  /// names it). Opening again never helps: [WalletService.startOver] once the user asks.
  damagedKept,

  /// The address given to an HTTP send is not an `http(s)://host[:port][/path]` URL, or
  /// names a `.onion` host. Nothing was stored.
  httpUrlInvalid,

  /// Plain `http` to another computer without the user's consent. Nothing was stored.
  plainHttpNotAllowed,

  /// The address given to a Tor send is not an onion v3 address, or has a typo. Nothing was
  /// stored.
  onionAddressInvalid,

  /// The wallet's tor is not running or not yet connected. Before the send nothing was
  /// stored; when tor stopped during the delivery the send is stored and waits.
  torNotRunning,

  /// The other wallet is not online with Tor on, or was not reached in time. The send is
  /// stored and waits with its inputs locked: resend it later or cancel it.
  onionUnreachable,

  /// A scanned text is not a payment QR at all (an address, a link, a number).
  notQrSlate,

  /// A scanned text is a QR code of another kind of data than a payment.
  foreignQrCode,

  /// Scanned parts belong to two different payments.
  mixedQrCodes,

  /// A payment QR that is damaged or from a newer version.
  invalidQrCode,

  /// A payment QR that holds more than the wallet accepts.
  qrCodeTooLarge,

  /// A pairing step did not go through; the message is a [PairingFailure] name.
  pairingFailed,

  /// Posting a send failed because the chain shows its inputs already spent: another wallet
  /// using the same recovery phrase spent them. The send is released; a refresh follows.
  inputsSpentElsewhere,

  /// A send, finalize or invoice payment was refused because a chain reorganisation took its
  /// inputs. The send stays open; only the user posts it again.
  inputsReorged,

  /// Posting failed because another payment of this wallet that is on chain already spent its
  /// coins: a cancelled payment that went through after all (a spend back refused), or a spend
  /// back that won (the cancelled payment's late post refused). It is ended; a refresh follows.
  inputsSpentByOwnPayment,

  /// Posting failed because the other party's coins in it are already spent: on the receiving
  /// side, a payment its payer cancelled and spent back. It is ended.
  peerInputsSpent,

  /// A send or an answer the relay refused because the other party cancelled the payment
  /// there. LEPIC cancelled it here as well: nothing is left to do with it.
  cancelledOnRelay,

  /// The core in this build cannot do it: an older LEPIC, or a call this kind of wallet does
  /// not take (a PIN wallet's password). Nothing was changed.
  unsupported,

  /// The core ended the call before it finished (a lock, a stop); what it did so far may be
  /// stored.
  cancelled,

  /// The wallet's encrypted records do not open with the key from this phrase (the key check
  /// beside the database does not match). Nothing was changed or set aside; Recover with the
  /// phrase stays open.
  wrongKey,

  /// epic1 (`epic1.dart`). The link names no mailbox this wallet can reach. Nothing was stored.
  epic1CannotPay,

  /// A link or payment message that is too long or holds unsupported characters.
  epic1MessageInvalid,

  /// The payment or answer was completed already.
  epic1Finalized,

  /// Another answer to the in-person code has the same check code. Nothing was finished.
  inPersonSameCode,

  /// The link or code is for another network.
  epic1WrongNetwork,

  /// No such epic1 payment or in-person code: it expired or never was (LEPIC's epic1NotFound
  /// and inPersonNotFound).
  codeExpired,

  /// The text is not an epic1 link.
  notAnEpic1Link,

  /// An epic1 address or link made by an older version of the app: no longer readable. The
  /// payer uses the Epicbox address, or an address or link from the updated app.
  epic1OlderVersion,

  /// A relay given for a link is not `host` or `host:port`.
  epic1RelayInvalid,

  /// Mailboxes (`epic1.dart`). A local or private address: other wallets cannot reach a mailbox
  /// there. Nothing was added.
  mailboxLocal,

  /// The mailbox list has 16 entries already. Nothing was added.
  mailboxFull,

  /// The mailbox did not pass the test ([MailboxProbeFailed] carries the result). Nothing was
  /// added; it can be added anyway.
  mailboxProbeFailed,

  /// The last mailbox of the list cannot be removed.
  mailboxLast,

  /// The payer's mailbox list holds no default mailbox ([NoSharedMailbox] carries the default
  /// list). Nothing was sent and no coins are locked.
  noSharedMailbox,

  /// Another Epic wallet's saved transaction record opened as a payment file.
  savedTransaction,

  /// A newer build of the app wrote the wallet's records: this one opens none of it.
  walletTooNew,

  /// The transaction would carry more outputs than fit in one: Consolidate on Outputs first.
  slateTooLarge,

  /// The send already has a recovery under way: it cannot be recovered again until that ends.
  recoveryOpen,

  /// A send of a payment whose coins were sent back to this wallet, or that was tried: LEPIC
  /// sends it no more.
  resendRecovered,

  /// The send can no longer be recovered: the node holds it, or its inputs cannot pay a
  /// recovery.
  notRecoverable,

  /// The chain holds the payment's kernel: it was sent, and the wallet now shows it confirmed.
  /// Nothing was cancelled or recovered.
  onChain,

  /// The node's pool holds the payment, or it was pushed a few minutes ago: it may still be
  /// mined. Nothing changed.
  inPool,

  /// A posted send the pool no longer holds: only spending its coins back
  /// ([WalletSession.recoverTransaction]) can end it. Nothing changed.
  needsSpendBack,

  /// The node did not answer the read of its pool. Nothing changed.
  poolUnread,

  /// The payment was finalized and stored, but the node did not accept it; a refresh posts it
  /// again.
  notPosted,

  /// The payment would cost more than the fee it was approved with: nothing was stored or sent,
  /// and [WalletError.neededFee] is the fee it needs now.
  feeAboveMaximum,

  /// The approval this call belongs to made its payment before, and it may be on its way:
  /// [WalletError.txId] names it when the wallet can tell. This call stored nothing.
  slateIdTaken,

  /// Flow kinds, never shown: an in-person code that names no reply mailbox (the answer is
  /// shown back), an animated QR code still missing parts (keep scanning).
  inPersonNoMailbox,
  urCodeIncomplete,

  /// Sign in with Epic Cash (`signin/signin.dart`). The text is not a valid sign-in link.
  signInBadLink,

  /// The sign-in request expired, or expires too far ahead.
  signInExpired,

  /// The sign-in request is for another network.
  signInWrongNetwork,

  /// The site the link names as the account's does not list the asking site. Nothing was sent.
  signInNotRelated,

  /// The list of the site the link names as the account's could not be fetched or read.
  signInRelatedUnavailable,

  /// The site answered the sign-in with a refusal.
  signInSiteRefused,

  /// The site could not be reached with the answer.
  signInSiteUnreachable,
  io,
  other,
}

/// How an open found the wallet's records (LEPIC's store, `<wallet>/lepic`).
enum StoreOpenOutcome {
  /// The encrypted store opened as it was.
  encrypted,

  /// This open copied the plain database into the encrypted store, checked it and switched;
  /// the plain file is set aside as `wallet.sqlite3.pre-encryption`.
  migratedNow,

  /// The copy did not go through (disk full, any error before the switch): this session runs
  /// on the plain database and the next open tries again.
  plainFallback,
}

/// The copy step of a first open: [done] of [total] units (LEPIC counts database pages) copied
/// into the encrypted store. LEPIC sends copying events (which may end short of [total]), one
/// while it checks the copy, then one with [finished].
class StoreMigrationProgress {
  const StoreMigrationProgress({required this.done, required this.total, this.finished = false});

  final int done;
  final int total;

  /// The copy is through and checked; the open goes on.
  final bool finished;

  /// How far, 0..1; null before a total is known.
  double? get fraction => total <= 0 ? null : (done / total).clamp(0.0, 1.0);

  @override
  bool operator ==(Object other) =>
      other is StoreMigrationProgress && other.done == done && other.total == total && other.finished == finished;

  @override
  int get hashCode => Object.hash(done, total, finished);

  @override
  String toString() => 'StoreMigrationProgress($done/$total${finished ? ', finished' : ''})';
}

/// The key part of an epicbox address, before `@`. Services are matched on it alone: the
/// relay checks the signature with the key, never the domain, so the domain proves nothing.
String epicboxKey(String address) => address.trim().split('@').first;

/// The one of the payments [open] a review of a payment to the address [to] or of the pairing
/// [pairingId] names: one to the same recipient, the same way or the same one of [contacts] (the
/// id and addresses of each) by another way. Without one, a payment through a pairing that is
/// [removed]: nothing says who its recipient was. [paid] is the address and pairing of a payment;
/// null [pairings] are not read yet.
({T tx, bool removed})? repeatedPayment<T extends Object>(
  Iterable<T> open,
  (String?, String?) Function(T tx) paid,
  Iterable<(String, List<String>)> contacts,
  Iterable<PairingRecord>? pairings, {
  String? to,
  String? pairingId,
}) {
  bool same(String? a, String? b) => a != null && b != null && epicboxKey(a) == epicboxKey(b);
  PairingRecord? known(String? pairing) => pairings?.where((p) => p.id == pairing).firstOrNull;
  String? contactOf(String? address, String? pairing) =>
      known(pairing)?.contactId ?? contacts.where((c) => c.$2.any((a) => same(a, address))).firstOrNull?.$1;
  final contact = contactOf(to, pairingId);
  T? gone;
  for (final tx in open) {
    final (address, pairing) = paid(tx);
    if (pairingId != null && pairingId == pairing || same(to, address) || contact != null && contact == contactOf(address, pairing)) {
      return (tx: tx, removed: false);
    }
    if (address == null && pairing != null && pairings != null && known(pairing) == null) gone ??= tx;
  }
  return gone == null ? null : (tx: gone, removed: true);
}

/// The server of an epicbox address (`key@host[:port]`) or of a bare relay (`host[:port]`):
/// the host alone, lowercased. '' for an empty value.
String epicboxServer(String addressOrRelay) {
  final a = addressOrRelay.trim();
  final at = a.indexOf('@');
  return (at < 0 ? a : a.substring(at + 1)).split(':').first.toLowerCase();
}

/// Whether [address] (a contact's public epicbox address) lives on [relay] (a pairing's home
/// relay): Send's server-down rule, which keeps the paired address when the public one is no
/// better.
bool sameEpicboxServer(String? address, String relay) =>
    address != null && relay.isNotEmpty && epicboxServer(address) == epicboxServer(relay);

/// The longest an invoice may stay open; the default is 24 h. One that asks for more
/// is dropped.
const Duration maxInvoiceExpiry = Duration(hours: 48);

/// An invoice from a paired contact the user allows, parked until the user approves or
/// declines it. Nothing pays it but a call the user makes after the PIN or biometric gate.
class PendingInvoice {
  final String slateId;

  /// The address the invoice came from, for display only: its sender is [pairingId].
  final String senderAddress;

  /// The pairing whose key signed it (RFC 11.2); its record names the sender. Null only on a
  /// core without pairing.
  final String? pairingId;

  /// What the contact says the request is for (a deposit reference), untrusted like
  /// [message].
  final String? reference;

  /// What the service asks for, in the smallest unit. Paying needs this exact amount.
  final BigInt amount;

  /// The service's message: untrusted text. Render it as one plain line, never as a link.
  final String? message;
  final DateTime receivedAt;

  /// After this the invoice is gone and cannot be paid.
  final DateTime expiresAt;

  const PendingInvoice({
    required this.slateId,
    required this.senderAddress,
    required this.amount,
    this.message,
    required this.receivedAt,
    required this.expiresAt,
    this.pairingId,
    this.reference,
  });

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);

  /// Time left at [now], never negative.
  Duration timeLeftAt(DateTime now) {
    final left = expiresAt.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  @override
  int get hashCode =>
      slateId.hashCode ^
      senderAddress.hashCode ^
      amount.hashCode ^
      message.hashCode ^
      receivedAt.hashCode ^
      expiresAt.hashCode ^
      pairingId.hashCode ^
      reference.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PendingInvoice &&
          slateId == other.slateId &&
          senderAddress == other.senderAddress &&
          amount == other.amount &&
          message == other.message &&
          receivedAt == other.receivedAt &&
          expiresAt == other.expiresAt &&
          pairingId == other.pairingId &&
          reference == other.reference;
}

/// Where an invoice the user approved stands.
enum InvoiceStatus {
  /// Signed and stored, but the reply did not reach the service. Resend it; the user does
  /// not approve again.
  replyFailed,

  /// The reply reached the relay; the contact finalizes and posts it.
  replied,

  /// The contact reports it posted the payment (a receipt, with the kernel excess). It
  /// informs only: confirmation comes from the chain.
  posted,

  /// The contact withdrew the invoice after the user paid it. Offer a cancel the user
  /// confirms; never cancel on its own.
  withdrawn,
}

/// An invoice the user approved, as a transaction's details show it.
class PaidInvoice {
  final String slateId;
  final String senderAddress;

  /// The pairing that sent the invoice, as on [PendingInvoice.pairingId].
  final String? pairingId;
  final String? reference;
  final BigInt amount;
  final String? message;
  final InvoiceStatus status;

  /// Local id of the payment, for `cancelTransaction`.
  final int? txId;

  /// From the `posted` receipt.
  final String? kernelExcess;

  /// How the reply to the invoice was sealed for the contact; `legacy` where it is not known.
  /// Only the payment itself reports it: it is not stored, so a reopened record says `legacy`,
  /// and it is left out of `==`.
  final SlateFormat format;

  const PaidInvoice({
    required this.slateId,
    required this.senderAddress,
    required this.amount,
    this.message,
    required this.status,
    this.txId,
    this.kernelExcess,
    this.pairingId,
    this.reference,
    this.format = SlateFormat.legacy,
  });

  PaidInvoice withStatus(InvoiceStatus status, {String? kernelExcess}) =>
      PaidInvoice(
        slateId: slateId,
        senderAddress: senderAddress,
        pairingId: pairingId,
        reference: reference,
        amount: amount,
        message: message,
        status: status,
        txId: txId,
        kernelExcess: kernelExcess ?? this.kernelExcess,
        format: format,
      );

  @override
  int get hashCode =>
      slateId.hashCode ^
      senderAddress.hashCode ^
      amount.hashCode ^
      message.hashCode ^
      status.hashCode ^
      txId.hashCode ^
      kernelExcess.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaidInvoice &&
          slateId == other.slateId &&
          senderAddress == other.senderAddress &&
          amount == other.amount &&
          message == other.message &&
          status == other.status &&
          txId == other.txId &&
          kernelExcess == other.kernelExcess;
}

/// What happened to an invoice. `posted`, `declined` and `withdrawn` are the notices; they
/// inform and never move funds.
enum InvoiceEventKind {
  /// A paired contact's invoice was parked for review.
  received,

  /// Receipt: the contact reports it posted a paid invoice. `kernelExcess` is set.
  posted,

  /// This wallet declined the invoice and told the contact.
  declined,

  /// The contact withdrew the invoice (cancelled it, or its own expiry).
  withdrawn,

  /// The invoice's time ran out before the user answered it.
  expired,

  /// The payment of an invoice this wallet does not know arrived and was refused: another
  /// install on the same recovery phrase may have issued it. Its id and sender are not
  /// verified: inform the user only, never act on it.
  unknownInvoicePayment,

  /// The answer to a send this wallet does not know arrived: another install on the same
  /// recovery phrase may have made it, and LEPIC leaves it on the relay for that one for a day.
  /// Inform only, as [unknownInvoicePayment].
  unknownSendAnswer,

  /// As [unknownInvoicePayment] or [unknownSendAnswer], but too many already wait for the other
  /// install, so LEPIC kept nothing: it has to be sent again.
  unknownAnswerRefused,

  /// The sender's coins of a payment this wallet was receiving were spent in another
  /// transaction: the sender recovered them, or completed the answer of another install on this
  /// phrase. The core cannot tell which.
  /// When it was another install, a Recheck balance shows the coins here.
  receiveSuperseded,

  /// Not an invoice: the sender of an ordinary Epicbox payment this wallet answered reports
  /// that it posted the transaction (`kernelExcess` is set). Once per payment, only from its
  /// sender. Advisory: refresh now; the payment counts once the chain confirms it.
  paymentPosted,

  /// Not an invoice: the sender of a payment this wallet answered reports that it cancelled it.
  /// Only from its sender. The app releases the payment if it is still waiting
  /// (sender_cancel.dart); the node is asked first, so one already on the network stays.
  paymentCancelled,

  /// Not an invoice: the receiver of a send this wallet made refused it unanswered. The send
  /// never happened: the core erased it and freed its coins, so the list no longer has it.
  /// Once per send. The list is read again and the user is told.
  paymentDeclined,

  /// Not an invoice: the recovery of a send this wallet made moved on ([TxEntry.recovery]).
  /// The list is read again, and with it the payment's page. `slateId` is empty: the core
  /// names the send by its local id only. Nothing is forwarded.
  recoveryChanged,

  /// Not an invoice: the post of a payment's slate to a route of a payment link or a contact's
  /// mailbox went uncertain or failed, or an uncertain one was sent ([TxEntry.delivery]). The
  /// list is read again. Nothing is forwarded.
  deliveryChanged,

  /// Not an invoice: a new payment to this wallet was refused because too many received
  /// payments still wait for their senders ([InvoiceEvent.receiptCap] says which limit).
  /// Nothing was stored. Once per refused delivery; a sender over stock Epicbox is not told.
  paymentRefused,
}

/// The limit on received payments still waiting for their senders that refused a new one.
enum ReceiptCap {
  /// The limit for one sender.
  perSender,

  /// The limit over all senders.
  total,
}

class InvoiceEvent {
  final InvoiceEventKind kind;
  final String slateId;

  /// For [InvoiceEventKind.posted] and [InvoiceEventKind.paymentPosted] only.
  final String? kernelExcess;

  /// For [InvoiceEventKind.paymentRefused]: the limit that was full; null for one a later core
  /// adds.
  final ReceiptCap? receiptCap;

  /// For [InvoiceEventKind.paymentRefused]: the sender's address or key as the transport names
  /// it, when it names one.
  final String? sender;

  /// For [InvoiceEventKind.paymentDeclined]: the words the receiver gave with its refusal (a
  /// shop's payment check), null when it gave none. The send is erased, so this is the only
  /// place they arrive. Untrusted text: show it as plain text, never as markup or a link.
  final String? declinedNote;

  const InvoiceEvent({
    required this.kind,
    required this.slateId,
    this.kernelExcess,
    this.receiptCap,
    this.sender,
    this.declinedNote,
  });

  @override
  int get hashCode =>
      kind.hashCode ^ slateId.hashCode ^ kernelExcess.hashCode ^ receiptCap.hashCode ^ sender.hashCode ^ declinedNote.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoiceEvent &&
          kind == other.kind &&
          slateId == other.slateId &&
          kernelExcess == other.kernelExcess &&
          receiptCap == other.receiptCap &&
          sender == other.sender &&
          declinedNote == other.declinedNote;
}

/// What one collect of the paired contacts' mailboxes did for invoices
/// ([WalletSession.collectInvoices]).
class InvoiceCollectReport {
  /// Invoices from paired contacts the user allows, now pending.
  final int parked;

  /// Notices accepted (receipts, withdrawals).
  final int notices;

  const InvoiceCollectReport({this.parked = 0, this.notices = 0});

  @override
  int get hashCode => Object.hash(parked, notices);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoiceCollectReport && parked == other.parked && notices == other.notices;
}

/// How long an invoice stays payable: default day, for invoices the wallet pays and
/// the ones it issues. LEPIC's `pendingInvoices` and `sweepInvoices` take it in seconds.
const Duration invoiceExpiry = Duration(hours: 24);

/// [text] cut to at most [maxBytes] UTF-8 bytes on a character boundary, as Send cuts a
/// message, trimmed, and null when nothing is left.
String? cutMessage(String? text, {int maxBytes = slateMessageMaxBytes}) {
  final kept = StringBuffer();
  var bytes = 0;
  for (final c in (text ?? '').trim().characters) {
    final n = utf8.encode(c).length;
    if (bytes + n > maxBytes) break;
    kept.write(c);
    bytes += n;
  }
  final out = kept.toString().trim();
  return out.isEmpty ? null : out;
}

/// Where an invoice this wallet issued stands. Only [waiting] moves, and only once: every
/// other state is final.
enum IssuedInvoiceState {
  /// Sent to the payer, not paid yet. It can be withdrawn.
  waiting,

  /// The payer paid; this wallet finalized and posted the payment. Confirmation comes from
  /// the chain like any received payment.
  paid,

  /// The payer declined it, and the app withdrew it.
  declined,

  /// The user withdrew it.
  withdrawn,

  /// Its time ran out unpaid, and the wallet cancelled it.
  expired,
}

/// Where the payment of an invoice called paid stands. Only [onNetwork] is said as paid.
enum PaidStanding {
  onNetwork,

  /// Finished and not known to be on the network, or still with the other side.
  notPosted,

  /// Finished moments ago, and its post may still be under way ([TxEntry.posting]).
  posting,
  cancelled,

  /// Not known: paid by a history backup's word only, or the node was not asked yet
  /// ([nodeUnchecked]).
  unchecked,
}

/// Every place that words or counts a paid invoice, of either side, asks here.
PaidStanding paidStanding(TxEntry tx) {
  if (tx.status == TxStatus.cancelled) return PaidStanding.cancelled;
  // Without a local id no scan of this wallet found it.
  if (tx.source != TxSource.wallet && (tx.id == null || (tx.status != TxStatus.confirmed && tx.blockHeight == null))) {
    return PaidStanding.unchecked;
  }
  if (nodeUnchecked(tx.nodePost)) return PaidStanding.unchecked;
  if (tx.posting) return PaidStanding.posting;
  return tx.repostable || tx.status == TxStatus.awaitingRecipient ? PaidStanding.notPosted : PaidStanding.onNetwork;
}

/// How this phone shared a request for anyone when it made it ([IssuedInvoice.shared]).
enum RequestShared {
  /// Shown as an In Person code; the answer comes back as a code to scan.
  qr,

  /// Saved as a payment file; the answer comes back as a file.
  file;

  /// Read from the wallet's meta: null for anything else.
  static RequestShared? fromStored(String? s) => values.where((v) => v.name == s).firstOrNull;
}

/// An invoice this wallet issued: a request to the payer at [payerAddress], their invoice
/// address, to pay [amount]. Its payment arrives on the wallet's payments address. Nothing
/// about it ever pays from this wallet.
class IssuedInvoice {
  final String slateId;

  /// Local id of the invoice's transaction, for a withdrawal. Null for a request a history
  /// backup brought back: LEPIC no longer holds it, so it is shown and never acted on.
  final int? txId;
  final String payerAddress;

  /// The paired contact asked (RFC 11.2), when the engine names it; its mailbox is never
  /// shown as an address, so [payerAddress] is empty then.
  final String? pairingId;

  /// What the payer is asked for, in the smallest unit.
  final BigInt amount;

  /// The message signed into the invoice, as cut for it.
  final String? message;
  final DateTime issuedAt;

  /// When the wallet cancels it unpaid.
  final DateTime expiresAt;
  final IssuedInvoiceState state;

  /// How a request for anyone went out, as this phone recorded it when it made it. Null for one
  /// made before this was recorded, on another device, or sent to a contact.
  final RequestShared? shared;

  /// How the posts of its payment to the node went ([TxEntry.nodePost]).
  final TxNodePost? nodePost;

  /// Where its payment stands once [state] is paid ([paidStanding]).
  final PaidStanding standing;

  /// Where a paired contact's copy stands ([TxEntry.delivery]); null when nothing is queued for it.
  final TxDelivery? delivery;

  const IssuedInvoice({
    required this.slateId,
    required this.txId,
    required this.payerAddress,
    required this.amount,
    this.message,
    required this.issuedAt,
    required this.expiresAt,
    required this.state,
    this.pairingId,
    this.shared,
    this.nodePost,
    this.standing = PaidStanding.onNetwork,
    this.delivery,
  });

  /// It waits, and the contact's mailbox is not known to have it.
  bool get notDelivered => state == IssuedInvoiceState.waiting && delivery != null && delivery != TxDelivery.sent;

  /// Only an unpaid, unanswered invoice this wallet still holds can be withdrawn.
  bool get withdrawable => state == IssuedInvoiceState.waiting && txId != null;

  /// Saved as a payment file for anyone ([PairingApi.requestFile]): no payer address and no
  /// paired contact.
  bool get byFile => payerAddress.isEmpty && pairingId == null;

  /// Time left at [now], never negative.
  Duration timeLeftAt(DateTime now) {
    final left = expiresAt.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  IssuedInvoice withState(IssuedInvoiceState state) => withPairing(pairingId, state: state);

  /// This invoice for the paired contact [pairingId].
  IssuedInvoice withPairing(String? pairingId, {IssuedInvoiceState? state}) => IssuedInvoice(
    slateId: slateId,
    txId: txId,
    payerAddress: payerAddress,
    pairingId: pairingId,
    amount: amount,
    message: message,
    issuedAt: issuedAt,
    expiresAt: expiresAt,
    state: state ?? this.state,
    shared: shared,
    nodePost: nodePost,
    standing: standing,
    delivery: delivery,
  );

  @override
  int get hashCode =>
      slateId.hashCode ^
      txId.hashCode ^
      payerAddress.hashCode ^
      pairingId.hashCode ^
      amount.hashCode ^
      message.hashCode ^
      issuedAt.hashCode ^
      expiresAt.hashCode ^
      state.hashCode ^
      shared.hashCode ^
      nodePost.hashCode ^
      standing.hashCode ^
      delivery.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IssuedInvoice &&
          slateId == other.slateId &&
          txId == other.txId &&
          payerAddress == other.payerAddress &&
          pairingId == other.pairingId &&
          amount == other.amount &&
          message == other.message &&
          issuedAt == other.issuedAt &&
          expiresAt == other.expiresAt &&
          state == other.state &&
          shared == other.shared &&
          nodePost == other.nodePost &&
          standing == other.standing &&
          delivery == other.delivery;
}

/// The message the receiver of the money signed into [tx]: the issuer's, in an invoice.
String? _receiverMessage(TxEntry tx) =>
    tx.messages.where((m) => m.role == SlateRole.receiver).firstOrNull?.text;

/// The request [tx] is, from LEPIC's transaction, or null when it is not one. [recorded] is
/// the state the app kept for it: an ending it learned (declined, withdrawn) wins,
/// since LEPIC says only cancelled; otherwise the transaction says waiting, paid or, once
/// cancelled, expired. The payer is LEPIC's counterparty, empty when it kept none. [shared]
/// is how the app recorded a request for anyone went out.
IssuedInvoice? issuedInvoiceOf(TxEntry tx, {IssuedInvoiceState? recorded, RequestShared? shared}) {
  final slateId = tx.slateId;
  // Only a request LEPIC made holds an id it can act on; one a history backup brought back,
  // perhaps onto a row a scan found, is shown and never acted on.
  final txId = tx.source == TxSource.wallet ? tx.id : null;
  if (!tx.isRequest || slateId == null) return null;
  if (txId == null) {
    // From a history backup: shown with the end the backup recorded, or paid when its payment
    // is on the chain (a request paid by file is settled only later). One still open when the
    // backup was made cannot be finished here; its history row says it is from a backup.
    final onChain = tx.status == TxStatus.confirmed || tx.blockHeight != null;
    if (recorded == null || recorded == IssuedInvoiceState.waiting) {
      if (!onChain || tx.status == TxStatus.cancelled) return null;
      recorded = IssuedInvoiceState.paid;
    }
  }
  final issuedAt = DateTime.fromMillisecondsSinceEpoch(tx.createdAtUnix * 1000);
  final fromTx = tx.status == TxStatus.cancelled
      ? IssuedInvoiceState.expired
      : tx.awaitingPayer
      ? IssuedInvoiceState.waiting
      : IssuedInvoiceState.paid;
  return IssuedInvoice(
    slateId: slateId,
    txId: txId,
    payerAddress: tx.counterparty ?? '',
    amount: tx.amountCredited,
    message: _receiverMessage(tx),
    issuedAt: issuedAt,
    expiresAt: issuedAt.add(invoiceExpiry),
    state: recorded == null || recorded == IssuedInvoiceState.waiting
        ? fromTx
        : recorded,
    pairingId: tx.pairingId,
    shared: shared,
    nodePost: tx.nodePost,
    standing: paidStanding(tx),
    delivery: tx.delivery,
  );
}

/// The requests among [txs], newest first, each with the state [recorded] gives for its slate
/// id. A cancelled one without a record is left out: the relay never took it, so it was
/// never sent; the history row still shows it. [shared] gives how each went out, where the
/// app recorded it.
List<IssuedInvoice> requestsOf(
  Iterable<TxEntry> txs,
  IssuedInvoiceState? Function(String? slateId) recorded, {
  RequestShared? Function(String? slateId)? shared,
}) =>
    [
      for (final t in txs)
        if (t.status != TxStatus.cancelled || recorded(t.slateId) != null)
          ?issuedInvoiceOf(t, recorded: recorded(t.slateId), shared: shared?.call(t.slateId)),
    ]..sort((a, b) {
      final byTime = b.issuedAt.compareTo(a.issuedAt);
      return byTime != 0 ? byTime : (b.txId ?? -1).compareTo(a.txId ?? -1);
    });

/// The invoice [tx] paid, from LEPIC's transaction, or null when it paid none. [status] and
/// [kernelExcess] are what the app recorded of the reply and the receipt; without a record
/// the reply is taken as delivered, since LEPIC stored the payment. One still waiting for the
/// issuer goes by its own delivery: what the mailbox is not known to have is not delivered.
PaidInvoice? paidInvoiceOf(
  TxEntry tx, {
  InvoiceStatus? status,
  String? kernelExcess,
}) {
  final slateId = tx.slateId;
  final outgoing = tx.kind == TxKind.sent || tx.kind == TxKind.sentCancelled;
  if (tx.flow != TxFlow.invoice || !outgoing || slateId == null) return null;
  final undelivered = tx.openDelivery != null && tx.openDelivery != TxDelivery.sending;
  final reply = status ?? InvoiceStatus.replied;
  return PaidInvoice(
    slateId: slateId,
    senderAddress: tx.counterparty ?? '',
    amount: tx.amountDebited - tx.amountCredited - (tx.fee ?? BigInt.zero),
    message: _receiverMessage(tx),
    status: undelivered && reply == InvoiceStatus.replied ? InvoiceStatus.replyFailed : reply,
    txId: tx.source == TxSource.wallet ? tx.id : null,
    kernelExcess: kernelExcess,
  );
}

/// What happened to an invoice this wallet issued: the state it moved to, once.
enum IssuerEventKind {
  paid,
  declined,
  withdrawn,
  expired,
}

/// The event an issued invoice raises on moving to [state]; none for [waiting], where every
/// invoice starts.
IssuerEventKind? issuerEventFor(IssuedInvoiceState state) => switch (state) {
  IssuedInvoiceState.waiting => null,
  IssuedInvoiceState.paid => IssuerEventKind.paid,
  IssuedInvoiceState.declined => IssuerEventKind.declined,
  IssuedInvoiceState.withdrawn => IssuerEventKind.withdrawn,
  IssuedInvoiceState.expired => IssuerEventKind.expired,
};

class IssuerEvent {
  final IssuerEventKind kind;
  final String slateId;

  /// The payer's address, when known, so a notice can name them.
  final String? payerAddress;

  /// The paired contact asked, as on [IssuedInvoice.pairingId].
  final String? pairingId;

  const IssuerEvent({
    required this.kind,
    required this.slateId,
    this.payerAddress,
    this.pairingId,
  });

  @override
  int get hashCode => kind.hashCode ^ slateId.hashCode ^ payerAddress.hashCode ^ pairingId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IssuerEvent &&
          kind == other.kind &&
          slateId == other.slateId &&
          payerAddress == other.payerAddress &&
          pairingId == other.pairingId;
}

/// What one drain of the payments address did.
class PaymentsDrainReport {
  /// Payments to this wallet signed and answered.
  final int received;

  /// Answers finalized and posted: sends of this wallet, and paid invoices it issued.
  final int finalized;

  const PaymentsDrainReport({
    this.received = 0,
    this.finalized = 0,
  });

  @override
  int get hashCode => received.hashCode ^ finalized.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentsDrainReport &&
          received == other.received &&
          finalized == other.finalized;
}

/// Mirrors epic-wallet's `WalletInfo`.
class WalletSummary {
  final BigInt lastConfirmedHeight;
  final BigInt minimumConfirmations;
  final BigInt total;
  final BigInt spendable;
  final BigInt awaitingConfirmation;
  final BigInt awaitingFinalization;
  final BigInt immature;
  final BigInt locked;

  /// False when the refresh against the node failed and the numbers come from the local DB.
  final bool validatedWithNode;

  /// Of [locked], the coins this wallet holds back for a linked device's payment: spendable to
  /// the core, so in the balance (`walletFigure`), not in [spendable]. Null: none held.
  final BigInt? held;

  /// Payments the refresh that just ended left as they were: a node lookup for them failed or
  /// gave an implausible answer, and a later refresh decides them. Above zero, the refresh was
  /// partial ([partial]). Zero when the numbers do not come from a refresh that just ended.
  final int skippedPayments;

  /// The refresh that just ended could not check every payment.
  bool get partial => skippedPayments > 0;

  const WalletSummary({
    required this.lastConfirmedHeight,
    required this.minimumConfirmations,
    required this.total,
    required this.spendable,
    required this.awaitingConfirmation,
    required this.awaitingFinalization,
    required this.immature,
    required this.locked,
    required this.validatedWithNode,
    this.held,
    this.skippedPayments = 0,
  });

  WalletSummary copyWith({BigInt? minimumConfirmations}) => WalletSummary(
    lastConfirmedHeight: lastConfirmedHeight,
    minimumConfirmations: minimumConfirmations ?? this.minimumConfirmations,
    total: total,
    spendable: spendable,
    awaitingConfirmation: awaitingConfirmation,
    awaitingFinalization: awaitingFinalization,
    immature: immature,
    locked: locked,
    validatedWithNode: validatedWithNode,
    held: held,
    skippedPayments: skippedPayments,
  );

  @override
  int get hashCode =>
      lastConfirmedHeight.hashCode ^
      minimumConfirmations.hashCode ^
      total.hashCode ^
      spendable.hashCode ^
      awaitingConfirmation.hashCode ^
      awaitingFinalization.hashCode ^
      immature.hashCode ^
      locked.hashCode ^
      validatedWithNode.hashCode ^
      held.hashCode ^
      skippedPayments.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WalletSummary &&
          runtimeType == other.runtimeType &&
          lastConfirmedHeight == other.lastConfirmedHeight &&
          minimumConfirmations == other.minimumConfirmations &&
          total == other.total &&
          spendable == other.spendable &&
          awaitingConfirmation == other.awaitingConfirmation &&
          awaitingFinalization == other.awaitingFinalization &&
          immature == other.immature &&
          locked == other.locked &&
          validatedWithNode == other.validatedWithNode &&
          held == other.held &&
          skippedPayments == other.skippedPayments;
}

/// Confirmations before an output counts as spendable, until a balance says otherwise: the
/// core's default (6; LEPIC ADR 0027: the old GUI counted 3, upstream's CLI 10). Each wallet
/// stores its own count, 1–30 ([WalletSession.minimumConfirmations]), and the app never counts
/// with its own number once a balance is there; see `countedConfirmationsProvider` in
/// providers.dart. It lives here, in plain Dart, so the wallet core
/// (lepic_wallet_service.dart and what it imports) builds without Flutter.
const int defaultMinimumConfirmations = 6;

/// The smallest and largest minimum confirmations a wallet accepts, as LEPIC validates them.
const int minMinimumConfirmations = 1;
const int maxMinimumConfirmations = 30;

// Pairing (LEPIC RFC 0002): two wallets pair once, then payment files and invoices between
// them are sealed. The core keeps the records; these are the app's view of them. Event and
// record fields carry ids and names, never keys or secrets (RFC 10.4).

/// Where a pairing stands (RFC 7.6, 10.2). Waiting and Ended are views the core derives
/// from stored facts (heard, ended reason), never stored states themselves.
enum PairingState {
  /// This wallet made a code or sent a request nobody has answered yet.
  pendingInvite,

  /// This wallet answered a code and waits for the inviter's confirm.
  pendingReply,

  /// Stored, but the other wallet has not been heard from in this pairing yet ("Waiting for
  /// Anna's wallet"): nothing is sealed to it until it is.
  waiting,

  /// Paired; the four words are not checked yet ("Paired, not verified").
  paired,

  /// Paired and the user confirmed the four words match (or a request between two contacts
  /// finished, which proves both addresses).
  verified,

  /// A key check found other keys for a known contact: sealing and invoices pause until the
  /// user checks the words again or keeps the old or the new keys (RFC 7.8, cases C-12).
  keysChanged,

  /// Over: the words did not match on either side, the other side removed it, or its wallet
  /// never finished. Kept with its history until the user removes it; sends in flight settle.
  ended;

  /// Paired in some form: a peer card is held and the peer was heard.
  bool get isPaired => this == PairingState.paired || this == PairingState.verified || this == PairingState.keysChanged;

  /// A record the core keeps (not a pending code or answer): waiting, paired or ended.
  bool get isRecord => isPaired || this == PairingState.waiting || this == PairingState.ended;

  bool get isPending => this == PairingState.pendingInvite || this == PairingState.pendingReply;
}

/// Why a pairing ended.
enum PairingEndReason {
  /// This side pressed They do not match.
  mismatch,

  /// The other side reported the words do not match.
  peerMismatch,

  /// The other side removed the pairing and said so.
  unpaired,

  /// The other wallet was never heard from within 7 days of collecting.
  neverFinished,
}

/// What the other side's card says it is (card tag 03).
@Deprecated('Kept so stores, backups and linked-device payloads still read; the card profile (peerProfile) says automated and no payments, and nothing is decided by this.')
enum PairingParty { person, shop, exchange }

/// Seal payments for a contact (RFC 7.6, 9.3).
enum SealMode {
  /// Payment files to the contact are sealed (the default).
  on,

  /// The user turned it off: files are plain.
  off,

  /// The last file went plain after the contact could not open a sealed one; the next send
  /// asks, sealed preselected, and the next sealed answer turns it back on.
  degraded,
}

/// How a pairing began.
enum PairingWay {
  /// A code: the QR scanned, or the link shared or pasted.
  link,
}

/// What the user decided on the four words. [skip] stays for the core's sake; the app no
/// longer offers it (Back is "later").
enum PairingCheck { match, mismatch, skip }

/// What the user chose for a contact whose keys changed (RFC 7.8).
enum KeysChoice { keepOld, useNew }

/// One entry of the word table: an emoji and its name (`sas_table.dart`).
class SasWord {
  const SasWord(this.emoji, this.name);

  final String emoji;
  final String name;

  @override
  int get hashCode => Object.hash(emoji, name);

  @override
  bool operator ==(Object other) => other is SasWord && emoji == other.emoji && name == other.name;

  @override
  String toString() => '$emoji $name';
}

/// What the other side's card says its wallet does (card tag 0B).
class PairingCaps {
  const PairingCaps({
    this.opensSealed = true,
    this.paysInvoices = true,
    this.issuesInvoices = false,
    this.sharedInbox = false,
  });

  /// From the card's u16 bits: 0 opens sealed files, 1 pays invoices, 2 issues invoices, 3 a
  /// service's shared inbox. The wallet reads no other bit.
  factory PairingCaps.fromBits(int bits) => PairingCaps(
    opensSealed: bits & 1 != 0,
    paysInvoices: bits & 2 != 0,
    issuesInvoices: bits & 4 != 0,
    sharedInbox: bits & 8 != 0,
  );

  final bool opensSealed;
  final bool paysInvoices;
  final bool issuesInvoices;
  final bool sharedInbox;

  int get bits => (opensSealed ? 1 : 0) | (paysInvoices ? 2 : 0) | (issuesInvoices ? 4 : 0) | (sharedInbox ? 8 : 0);

  @override
  int get hashCode => bits;

  @override
  bool operator ==(Object other) => other is PairingCaps && bits == other.bits;
}

/// One pairing, as the core keeps it (RFC 7.6), pending ones included.
class PairingRecord {
  const PairingRecord({
    required this.id,
    required this.state,
    required this.way,
    required this.inviter,
    required this.createdAt,
    this.name,
    this.label,
    this.kind = PairingParty.person,
    this.caps = const PairingCaps(),
    this.sas = const [],
    this.verifiedAt,
    this.allowInvoices = false,
    this.seal = SealMode.on,
    this.homeRelay = '',
    this.contactId,
    this.paymentsAddress,
    this.lastSealedIn,
    this.expiresAt,
    this.inviteLink,
    this.expectAddress,
    this.peerHeardAt,
    this.peerVerifiedAt,
    this.peerFeatures = 0,
    this.peerProfile = 0,
    this.endedReason,
    this.endedAt,
    this.relayDown = false,
    this.notAnswering = false,
    this.otherDevice = false,
    this.checksKeys = false,
    this.requestedRelay,
    this.peerDomain,
    this.peerDomainAttestation,
    this.domainStatus,
    this.domainProvable = false,
    this.domainChecking = false,
    this.verifiedByDomain = false,
    this.relayMove = RelayMoveState.none,
    this.movedAt,
    this.awaiting = false,
  });

  /// The record's local id: never sent, never a key.
  final String id;
  final PairingState state;
  final PairingWay way;

  /// This wallet made the invite (A); false when it answered one (B) or paired in person.
  final bool inviter;
  final DateTime createdAt;

  /// The name the other side chose for itself (its card's claim), null until it is known.
  /// Never trusted: the user's own label is the address-book contact's name.
  final String? name;

  /// For an invite this wallet made: the name of whom it is for, when the user started it
  /// from a contact. Shown in Pending invites.
  final String? label;
  final PairingParty kind;
  final PairingCaps caps;

  /// The four words of the check; empty until paired.
  final List<SasWord> sas;
  final DateTime? verifiedAt;

  /// The contact may send this wallet requests to pay. Only on for a [PairingState.verified]
  /// record (RFC 11.1).
  final bool allowInvoices;

  final SealMode seal;

  /// The relay the contact delivers through ("Delivered via"), `domain[:port]`.
  final String homeRelay;

  /// The address-book contact this pairing is attached to (RFC 7.6 `app_contact`), or null.
  /// The only link between the two: the shared address book knows nothing of pairings.
  final String? contactId;

  /// The contact's Epicbox address, proven by its wallet (the card's tag 09 under a verified
  /// address proof), for plain sends and the attach rules. Null for a peer that sent no proof.
  final String? paymentsAddress;

  /// When the last sealed message from the contact opened; since pairing when none has.
  final DateTime? lastSealedIn;

  /// For a pending invite or answer: when it stops being answered.
  final DateTime? expiresAt;

  /// For a code this wallet made: the link, to share or copy again.
  final String? inviteLink;

  /// For a pending pairing: the address a request went to (this wallet asked), or the address
  /// the request came from (this wallet answered). The reply or confirm must prove that key.
  final String? expectAddress;

  /// When the other wallet was first heard from in this pairing (its finished notice, a card
  /// update, a verdict, a sealed slate, or this side's They match). Null while Waiting.
  final DateTime? peerHeardAt;

  /// "Anna confirmed too": the other side pressed They match on these words. A line, never a
  /// state.
  final DateTime? peerVerifiedAt;

  /// The other wallet's feature bits as this pairing holds them (0: none received). The app
  /// reads them through the trust policy only.
  final int peerFeatures;

  /// The profile word of the contact's card (tag `0x80`, 0 when absent): what the contact says
  /// about itself. Decoded from the stored card on every read, never stored by the app. Read
  /// through the trust policy only (`statedNoPayments`, `statedAutomated`).
  final int peerProfile;

  /// Set once the pairing ended; the state is then [PairingState.ended].
  final PairingEndReason? endedReason;
  final DateTime? endedAt;

  /// The contact's relay is not answering (RFC 8.4 backoff, cases C-05).
  final bool relayDown;

  /// A contact check after a long gap got no answer from this contact (a shop or an exchange):
  /// "Not answering", until it is heard again or paired again. Not kept across a restart.
  final bool notAnswering;

  /// Imported from a backup whose pairings were in use on another device and not yet taken
  /// over here (RFC 9.5).
  final bool otherDevice;

  /// A new pairing added to a contact that has one already, still checking whether that old
  /// pairing's keys are back (RFC 7.8): the contact keeps using the old one meanwhile.
  final bool checksKeys;

  /// The relay the contact asked to move to and this wallet has not followed yet, `host[:port]`.
  /// Kept by the core from the stored card, so it outlasts a restart.
  final String? requestedRelay;

  /// The domain the contact claims in this pairing, normalised (lower case, no trailing dot),
  /// null when it claims none. Unverified until [domainStatus] says proven.
  final String? peerDomain;

  /// The claim's attestation as the core stored it (the signed extension value): what a new
  /// check of a changed claim is told apart by.
  final Uint8List? peerDomainAttestation;

  /// Where the claim of [peerDomain] stands (`domain_check.dart`); null when there is no claim.
  /// What `isDomainBacked` reads.
  final DomainStatus? domainStatus;

  /// This wallet answered the contact's code in this run of the app, the pairing is Paired and
  /// the contact claims [peerDomain]: a proof of the domain ends it Verified without the words
  /// (`PairingApi.proveByDomain`). Kept in memory only: after a restart the words stay.
  final bool domainProvable;

  /// The proof of [peerDomain] that can end the pairing Verified ([domainProvable]) is being
  /// fetched now. A screen shows that it checks; it waits for nothing.
  final bool domainChecking;

  /// The pairing is Verified because the contact's domain proved its key, not by the words
  /// (kept in the wallet's meta file). Words checked later make it a words check.
  final bool verifiedByDomain;

  /// Where [requestedRelay] stands under the move rules (`relay_moves.dart`).
  final RelayMoveState relayMove;

  /// When this wallet moved the contact to [homeRelay], within the last 30 days; null otherwise.
  final DateTime? movedAt;

  /// Something is under way with this contact: a message waiting to go out, a payment not yet
  /// finished, or an invoice from it waiting for an answer (`ContactView.awaiting`). The
  /// foreground check reads only these between its full checks.
  final bool awaiting;

  /// The other side removed this pairing and said so (RFC 7.6): nothing sent through it
  /// arrives any more. Kept, with its history, until the user removes it here too.
  bool get removedByPeer => endedReason == PairingEndReason.unpaired;

  /// Over, whatever the reason.
  bool get ended => state == PairingState.ended;

  /// When the contact was last heard from through this pairing: its last sealed message, or
  /// the pairing itself when that is later.
  DateTime get heardAt {
    final sealed = lastSealedIn;
    return sealed != null && sealed.isAfter(createdAt) ? sealed : createdAt;
  }

  /// The name to show: the label, else the claimed name, else empty.
  String get shownName => label ?? name ?? '';

  /// Allow invoices can be switched on.
  bool get canAllowInvoices => state == PairingState.verified;

  /// Seal and invoices are paused until the user decides on changed keys.
  bool get paused => state == PairingState.keysChanged;

  /// Payment files to the contact are sealed now.
  bool get seals => state.isPaired && !paused && seal != SealMode.off && caps.opensSealed;

  /// A payment can go through the contact's mailbox (RFC 9.1): paired or verified (heard, not
  /// ended), and its wallet opens sealed messages. The seal switch plays no part.
  bool get paysByMailbox => (state == PairingState.paired || state == PairingState.verified) && caps.opensSealed;

  bool expiredAt(DateTime now) => expiresAt != null && !now.isBefore(expiresAt!);

  PairingRecord copyWith({
    PairingState? state,
    String? name,
    String? label,
    List<SasWord>? sas,
    DateTime? verifiedAt,
    bool clearVerified = false,
    bool? allowInvoices,
    SealMode? seal,
    String? contactId,
    bool clearContact = false,
    DateTime? lastSealedIn,
    DateTime? expiresAt,
    bool? relayDown,
    bool? notAnswering,
    bool? otherDevice,
    String? homeRelay,
    PairingCaps? caps,
    PairingParty? kind,
    String? paymentsAddress,
    String? expectAddress,
    DateTime? peerHeardAt,
    DateTime? peerVerifiedAt,
    bool clearPeerVerified = false,
    int? peerFeatures,
    int? peerProfile,
    PairingEndReason? endedReason,
    DateTime? endedAt,
    String? requestedRelay,
    bool clearRequestedRelay = false,
    String? peerDomain,
    Uint8List? peerDomainAttestation,
    DomainStatus? domainStatus,
    bool? domainProvable,
    bool? domainChecking,
    bool? verifiedByDomain,
    RelayMoveState? relayMove,
    DateTime? movedAt,
    bool? awaiting,
  }) => PairingRecord(
    id: id,
    state: state ?? this.state,
    way: way,
    inviter: inviter,
    createdAt: createdAt,
    name: name ?? this.name,
    label: label ?? this.label,
    kind: kind ?? this.kind,
    caps: caps ?? this.caps,
    sas: sas ?? this.sas,
    verifiedAt: clearVerified ? null : verifiedAt ?? this.verifiedAt,
    allowInvoices: allowInvoices ?? this.allowInvoices,
    seal: seal ?? this.seal,
    homeRelay: homeRelay ?? this.homeRelay,
    contactId: clearContact ? null : contactId ?? this.contactId,
    paymentsAddress: paymentsAddress ?? this.paymentsAddress,
    lastSealedIn: lastSealedIn ?? this.lastSealedIn,
    expiresAt: expiresAt ?? this.expiresAt,
    inviteLink: inviteLink,
    expectAddress: expectAddress ?? this.expectAddress,
    peerHeardAt: peerHeardAt ?? this.peerHeardAt,
    peerVerifiedAt: clearPeerVerified ? null : peerVerifiedAt ?? this.peerVerifiedAt,
    peerFeatures: peerFeatures ?? this.peerFeatures,
    peerProfile: peerProfile ?? this.peerProfile,
    endedReason: endedReason ?? this.endedReason,
    endedAt: endedAt ?? this.endedAt,
    relayDown: relayDown ?? this.relayDown,
    notAnswering: notAnswering ?? this.notAnswering,
    otherDevice: otherDevice ?? this.otherDevice,
    checksKeys: checksKeys,
    requestedRelay: clearRequestedRelay ? null : requestedRelay ?? this.requestedRelay,
    peerDomain: peerDomain ?? this.peerDomain,
    peerDomainAttestation: peerDomainAttestation ?? this.peerDomainAttestation,
    domainStatus: domainStatus ?? this.domainStatus,
    domainProvable: domainProvable ?? this.domainProvable,
    domainChecking: domainChecking ?? this.domainChecking,
    verifiedByDomain: verifiedByDomain ?? this.verifiedByDomain,
    relayMove: relayMove ?? this.relayMove,
    movedAt: movedAt ?? this.movedAt,
    awaiting: awaiting ?? this.awaiting,
  );
}

/// Where a contact's asked-for relay move stands (`relay_moves.dart`).
enum RelayMoveState {
  /// No move waiting.
  none,

  /// A domain-backed contact asked and the request was never shown: the dialog or sheet shows it once.
  ask,

  /// Shown and closed without a choice: Accept and Refuse wait on the contact page.
  open,

  /// The user refused it: a quiet line with Accept on the contact page.
  refused,

  /// The relay is not a public DNS name: not followed, a quiet line on the contact page.
  notPublic,
}

/// The pairing the address-book contact [contactId] uses, of [pairings] (newest first), or
/// null when none attached to it is stored (waiting, paired, verified, keys changed or ended). A contact can carry several: a re-pair after the
/// other side restored its wallet adds one, and when the key check is refused the old ones
/// stay. Only one is still read by the other side, so a payment goes through the one heard
/// from last ([PairingRecord.heardAt]), never simply the newest. One whose keys
/// changed comes first, as the contact waits on the user's choice; one still checking keys
/// is taken only when nothing else is, and one the other side removed (RFC 7.6) last of all.
PairingRecord? contactPairingOf(Iterable<PairingRecord> pairings, String contactId) {
  final attached = [
    for (final r in pairings)
      if (r.contactId == contactId && r.state.isRecord) r,
  ];
  final alive = [for (final r in attached) if (!r.ended) r];
  if (alive.isEmpty) return attached.firstOrNull;
  // One the other wallet has not been heard in yet stands only while nothing paired does.
  final heard = [for (final r in alive) if (r.state != PairingState.waiting) r];
  if (heard.isEmpty) return alive.first;
  final changed = heard.where((r) => r.state == PairingState.keysChanged).firstOrNull;
  if (changed != null) return changed;
  final settled = [for (final r in heard) if (!r.checksKeys) r];
  final pool = settled.isEmpty ? heard : settled;
  PairingRecord? best;
  for (final r in pool) {
    if (best == null || r.heardAt.isAfter(best.heardAt)) best = r;
  }
  return best;
}

/// Whether a newer pairing of [p]'s contact is still checking whether [p]'s keys are back
/// ([PairingRecord.checksKeys]): invoices arrive on that one, while the contact page shows [p].
bool keyCheckOpenFor(Iterable<PairingRecord> pairings, PairingRecord p) {
  final contactId = p.contactId;
  if (contactId == null) return false;
  return pairings.any((r) => r.id != p.id && r.contactId == contactId && r.checksKeys && !r.ended);
}

/// Whether the pairing [r] vouches for a contact whose Epicbox address is [epicbox] (every
/// contact alike, never one by name): a contact holds one Epicbox address, and "Verified" is
/// only ever about it. True for a contact with none, or with the address the pairing delivered
/// itself (its card's payments address, the same key at any relay). A pairing that delivered
/// none, as LEPIC's cards leave it out, never vouches for an address it did not bring.
bool pairingVouchesFor(PairingRecord r, String? epicbox) {
  if (epicbox == null || epicbox.trim().isEmpty) return true;
  final delivered = r.paymentsAddress;
  return delivered != null && epicboxKey(delivered) == epicboxKey(epicbox);
}

/// The one rule of attaching the pairing [r] to the address-book [contact]: refused with
/// [PairingFailure.otherAddress] when the contact has an Epicbox address the pairing does not
/// vouch for ([pairingVouchesFor]), never overwritten. Else the contact to store when the
/// pairing's address fills its empty Epicbox slot, or null when nothing changes. Its HTTP and
/// Tor addresses stay as they are. A pairing the contact has already is no refusal: attaching
/// runs the key check (RFC 7.8), whose mismatch is the user's choice (Keys changed).
Contact? contactForPairing(Contact contact, PairingRecord r) {
  if (!pairingVouchesFor(r, contact.epicbox)) throw pairingError(PairingFailure.otherAddress);
  final delivered = r.paymentsAddress;
  if (contact.epicbox != null || delivered == null || parseRecipient(delivered).kind != RecipientKind.epicbox) return null;
  return contact.withAddress(RecipientKind.epicbox, delivered);
}

/// An invite opened from a link or pairing words, before the user answers it (RFC 7.2).
class PairingInvitePreview {
  const PairingInvitePreview({
    required this.token,
    required this.name,
    required this.expiresAt,
    this.kind = PairingParty.person,
    this.homeRelay = '',
    this.wordsAvailable = true,
    this.inviteKey,
  });

  /// Opaque: hands the opened invite back to [PairingApi.acceptInvite].
  final String token;

  /// The name the inviter chose: a claim, not checked yet.
  final String name;
  final DateTime expiresAt;
  final PairingParty kind;

  final String homeRelay;

  /// The relay the answer goes to is reachable now; false sends the answer by hand.
  final bool wordsAvailable;

  /// The inviter's pairing key (tag 08 of the link), which the key picture is drawn from; null
  /// when the link has none or fails its check.
  final Uint8List? inviteKey;
}

/// Why a pairing step did not go through. The core's `WalletError` carries it as
/// [WalletErrorKind.pairingFailed] with the name as message; [pairingFailureOf] reads it.
enum PairingFailure {
  /// The invite's time ran out (C-14).
  expired,

  /// The invite was answered already (C-15).
  alreadyUsed,

  /// The inviter cancelled it.
  cancelled,

  /// No confirm within an hour (C-16).
  noAnswer,

  /// This wallet answered an invite and the inviter's confirmation never came within the
  /// invite's window: the answer was removed, nothing is kept (no half pairing).
  notCompleted,

  /// The confirm did not match the invite's commitment: changed on the way.
  changedOnTheWay,

  /// Made by a newer wallet.
  newerVersion,

  /// The words open no invite (C-33).
  notFound,

  /// Not a pairing link, or damaged (C-28: a partial scan).
  invalid,

  /// No relay could be reached for the answer or the words.
  relayUnreachable,

  /// Pairing words: not one built-in relay took the invite or could be asked for it.
  noRelay,

  /// Pairing words: as [noRelay], the relays' handshakes refused as a network filter does
  /// (relay_block.dart).
  relaysBlocked,

  /// The card scanned is this wallet's own.
  ownCard,

  /// A sealed file for another wallet or install (RFC 9.5).
  sealedForOther,

  /// Made by a wallet on the other network (mainnet or the test network).
  wrongNetwork,

  /// The contact picked for a pairing has an Epicbox address the pairing does not vouch for
  /// ([contactForPairing]): not attached.
  otherAddress,

  /// A request's answer proved another key than the address the request went to: "This
  /// answer came from another wallet." Nothing was stored.
  otherWallet,

  /// A proof was required (a request's answer, or attaching to a contact with an address) and
  /// none came. Nothing changed.
  addressProofMissing,

  /// That address already has a pairing in progress (a code waiting, a wallet not heard yet,
  /// or its own request here): open that row instead.
  inProgress,

  /// Both wallets started a pairing with each other; this one lost to the other by the
  /// lower-key rule, and the other survives. Nothing to do.
  crossed,

  /// An invite's answer names another contact kind than the invite did. Nothing was stored.
  kindDiffers,

  /// The pairing ended: nothing new goes through it.
  ended,

  /// The other wallet has not been heard yet: a sealed send or invoice must wait.
  waiting,

  /// The contact's card says its wallet does not pay invoices: none was sent.
  refusesInvoices,

  /// Requests go only between contacts who checked the words: none was sent.
  notVerified,
}

/// The [PairingFailure] behind [error], or null for any other error.
PairingFailure? pairingFailureOf(Object error) {
  if (error is! WalletError || error.kind != WalletErrorKind.pairingFailed) return null;
  return PairingFailure.values.asNameMap()[error.message] ?? PairingFailure.invalid;
}

/// The error a pairing call throws for [failure].
WalletError pairingError(PairingFailure failure) => WalletError(kind: WalletErrorKind.pairingFailed, message: failure.name);

/// What the engine tells the app about pairings (RFC 10.4). Fields carry ids, names and
/// amounts, never keys.
enum PairingEventKind {
  /// The inviter: someone answered the invite; the words check is next.
  replied,

  /// The answerer: the inviter confirmed; the words check is next.
  confirmed,

  /// A pending pairing ended without pairing ([PairingEvent.failure] says why).
  failed,

  /// A paired contact's card changed (higher seq).
  contactUpdated,

  /// A re-pair found the old keys: nothing changed for the user.
  keysRestored,

  /// A key check found other keys (C-12).
  keysChanged,

  /// A re-pair was added to a contact, but its key check was refused (RFC 7.8: one a day per
  /// slot): the new pairing is the contact's, and its old keys were not checked.
  keyCheckRefused,

  /// A sealed message from a contact opened.
  sealedReceived,

  /// A sealed file was for another wallet or install.
  sealedUnopenable,

  /// A contact the user allows sent a request to pay.
  invoiceFromContact,

  /// A contact's relay stopped answering.
  homeRelayUnreachable,

  /// A message waiting in the outbox reached the contact's relay.
  outboxDelivered,

  /// A message has not reached the contact's relay for a day.
  outboxStuck,

  /// Wallet events were dropped before the app read them: lists must be read again.
  eventsMissed,

  /// A second wallet answered an invite that was already used (C-15).
  secondReply,

  /// Same-amount requests from one contact within 10 minutes.
  duplicateRequests,

  /// A contact went over the parked-invoice cap; extra requests were dropped.
  tooManyRequests,

  /// A contact withdrew a request (before or after it was paid).
  requestWithdrawn,

  /// A contact's answer to a payment sent through its mailbox was finalized and posted
  /// ([PairingEvent.slateId]); may come again for the same payment.
  paymentFinalized,

  /// The other side removed the pairing [PairingEvent.pairingId] and said so (RFC 7.6). The
  /// record is now ended.
  unpaired,

  /// The other wallet was heard for the first time: the pairing left Waiting ("Paired with
  /// Anna").
  heard,

  /// The other side's They match arrived ("Anna confirmed too").
  peerVerified,

  /// A proven address for the contact was set or changed.
  addressUpdated,

  /// The pairing ended on the other side's word or by time ([PairingEvent.endedReason]).
  ended,
}

class PairingEvent {
  const PairingEvent(
    this.kind, {
    this.pairingId,
    this.name = '',
    this.failure,
    this.slateId,
    this.amount,
    this.count = 0,
    this.endedReason,
  });

  final PairingEventKind kind;
  final String? pairingId;

  /// For [PairingEventKind.ended].
  final PairingEndReason? endedReason;

  /// The contact's name as the app shows it (its label, else its claimed name).
  final String name;
  final PairingFailure? failure;
  final String? slateId;
  final BigInt? amount;
  final int count;

  @override
  int get hashCode => Object.hash(kind, pairingId, name, failure, slateId, amount, count, endedReason);

  @override
  bool operator ==(Object other) =>
      other is PairingEvent &&
      kind == other.kind &&
      pairingId == other.pairingId &&
      name == other.name &&
      failure == other.failure &&
      slateId == other.slateId &&
      amount == other.amount &&
      count == other.count &&
      endedReason == other.endedReason;
}

/// What a slate that came through a pairing was for (RFC 3.3, TLV `04`).
enum SlatePurpose { payment, deposit, withdrawal, refund, request }

/// A transaction a paired contact took part in, by its slate ([PairingApi.slateOf]): who and
/// what for.
class PairingSlate {
  const PairingSlate({required this.pairingId, required this.purpose});

  final String pairingId;
  final SlatePurpose purpose;

  @override
  int get hashCode => Object.hash(pairingId, purpose);

  @override
  bool operator ==(Object other) => other is PairingSlate && other.pairingId == pairingId && other.purpose == purpose;
}

/// A payment file or paste as [PairingApi.openSlate] opened it. A plain one comes back as it
/// is ([slateJson]); a sealed one says what it holds, and is acted on sealed
/// ([PairingApi.receiveSealed], [PairingApi.finalizeSealed]).
class OpenedSlate {
  const OpenedSlate({
    this.slateJson,
    this.pairingId,
    this.sealed = false,
    this.stage,
    this.slateId,
    this.amount,
    this.fee,
    this.purpose,
    this.reference,
    this.messages = const [],
  });

  /// The slate as plain JSON: the text itself for a plain file; for a sealed one only when
  /// the engine hands it out (the fake does, LEPIC does not).
  final String? slateJson;

  /// The paired contact it came from (sealed, or plain from a known card), or null.
  final String? pairingId;

  /// It was sealed. False with a [pairingId] is a paired contact's plain file.
  final bool sealed;

  /// What a sealed file holds, for the screen before the user acts on it.
  final SlateStage? stage;
  final String? slateId;
  final BigInt? amount;
  final BigInt? fee;
  final SlatePurpose? purpose;
  final String? reference;

  /// A sealed file's messages whose signatures verify, cleaned (LEPIC hands them out).
  final List<SlateMessage> messages;
}

/// The answer to a sealed payment ([PairingApi.receiveSealed]): sealed to the sender when it
/// can be, else plain slate JSON, to send back the way the payment came.
class SealedReply {
  const SealedReply({required this.slateId, required this.answer, required this.sealed, this.repeated = false});

  final String slateId;
  final String answer;
  final bool sealed;

  /// The payment was answered before; this is the same answer.
  final bool repeated;
}

/// A sealed payment request paid ([PairingApi.paySealedRequest]): [paid] with its answer in
/// [PaidRequestFile.json], sealed to the contact that sent the request when [sealed], else
/// plain slate JSON.
class PaidSealedRequest {
  const PaidSealedRequest({required this.paid, required this.sealed});

  final PaidRequestFile paid;
  final bool sealed;
}

/// What a contact check found for one contact (`PairingApi.checkContacts`).
enum ContactCheckOutcome {
  /// Heard from after the check was sent.
  reachable,

  /// Answered with a card on another relay: followed, or the user was told it was refused.
  moved,

  /// Its home relay did not answer, or nothing was heard before the wait ended.
  notAnswering,

  /// The check could not be sent; the contact's state is as it was.
  failed,
}

/// One opaque payload a pairing received (`contact_post_payload` on the other side), kept by
/// the engine until [PairingApi.ackPayloads] takes it off. A private pairing (linked devices)
/// carries them, and a contact pairing once Paired or Verified; the engine
/// reads nothing in [bytes].
class PairingPayload {
  const PairingPayload({required this.id, required this.pairingId, required this.bytes, required this.receivedAt});

  /// The engine's id for the payload, for [PairingApi.ackPayloads].
  final String id;

  /// The pairing it came through.
  final String pairingId;
  final List<int> bytes;
  final DateTime receivedAt;
}
