// SPDX-License-Identifier: Apache-2.0
/// One model for every notice the wallet hears about a payment or an invoice, and one handler
/// both platforms call. A notice is only an update: nothing is certain until this install's own
/// wallet sees the payment confirmed on the chain, and a notice never changes a balance or the
/// stored history by itself.
///
/// Where a notice comes from ([NoticeSource]) and how sure it is ([NoticeCertainty]) decide its
/// tone here and nowhere else ([noticeTone]): only a confirmed one may use the success level.
/// The platforms keep the wording and where it shows.
library;

import '../devices/device_service.dart' show ForwardKind, ForwardedNotice;
import '../log.dart';
import '../models.dart';
import '../sender_cancel.dart' show SenderCancelRelease;
import '../wallet_service.dart' show WalletSession;

/// Who told this wallet.
enum NoticeSource {
  /// The other side of a payment or an invoice (a payer, a payee, a service).
  counterparty,

  /// A paired contact, over its pairing.
  contact,

  /// The linked device of this wallet passed on what reached it only.
  linkedDevice,
}

/// How sure the notice is. Only this install's own chain check makes one [confirmed].
enum NoticeCertainty { reported, confirmed }

/// The tone a platform shows a notice in: the phone's level, the desktop's toast tone.
enum NoticeTone { neutral, warning, success }

/// What a notice says happened.
enum WalletNoticeKind {
  /// A paired contact's invoice was parked for review.
  invoiceReceived,

  /// The service of an invoice this wallet paid reports it posted the payment.
  invoicePosted,

  /// This wallet declined an invoice and told its sender.
  invoiceDeclined,

  /// The sender withdrew an invoice before it was paid.
  invoiceWithdrawn,

  /// The sender withdrew an invoice this wallet has already paid: Cancel while it can.
  paidInvoiceWithdrawn,

  /// An invoice ran out of time unanswered.
  invoiceExpired,

  /// A payment for an invoice this install did not issue was refused. Unverified.
  unknownInvoicePayment,

  /// An answer to a send this install did not make arrived. Unverified.
  unknownSendAnswer,

  /// As those two, but too many already wait for the other install: it was not kept. Unverified.
  unknownAnswerRefused,

  /// The sender's coins of a payment this wallet was receiving were spent in another
  /// transaction: the sender recovered them, or completed the answer of another install on this
  /// phrase. The core cannot tell which.
  receiveSuperseded,

  /// The sender of a payment this wallet answered reports it posted.
  paymentPosted,

  /// The sender of a payment this wallet answered reports it cancelled.
  paymentCancelled,

  /// The receiver of a send this wallet made refused it unanswered: the send is erased.
  paymentDeclined,

  /// A new payment to this wallet was refused: too many received payments wait for their
  /// senders ([WalletNotice.receiptCap]).
  paymentRefused,

  /// The recovery of a send this wallet made moved on.
  recoveryChanged,

  /// The post of a payment's slate went uncertain or failed, or an uncertain one was sent.
  deliveryChanged,

  /// A contact's request to pay reached the linked device: it is paid there.
  invoiceOnDevice,

  /// A paired contact asks this wallet to pay.
  contactRequest,

  /// The payer of an invoice this wallet issued paid it; this wallet finalized it.
  issuerPaid,

  /// The payer declined an invoice this wallet issued.
  issuerDeclined,

  /// The user withdrew an invoice this wallet issued.
  issuerWithdrawn,

  /// An invoice this wallet issued ran out of time unpaid.
  issuerExpired,
}

/// Kinds that ask the user to look: a problem or something unverified.
const _warnings = {
  WalletNoticeKind.paidInvoiceWithdrawn,
  WalletNoticeKind.unknownInvoicePayment,
  WalletNoticeKind.unknownSendAnswer,
  WalletNoticeKind.unknownAnswerRefused,
  WalletNoticeKind.paymentDeclined,
  WalletNoticeKind.paymentRefused,
  WalletNoticeKind.issuerDeclined,
  WalletNoticeKind.issuerWithdrawn,
};

/// The tone of a notice of [kind]: a warning for a problem, success only when [certainty] is
/// confirmed, neutral for every report.
NoticeTone noticeTone(WalletNoticeKind kind, NoticeCertainty certainty) {
  if (_warnings.contains(kind)) return NoticeTone.warning;
  return certainty == NoticeCertainty.confirmed ? NoticeTone.success : NoticeTone.neutral;
}

class WalletNotice {
  const WalletNotice({
    required this.kind,
    required this.slateId,
    required this.source,
    required this.at,
    this.certainty = NoticeCertainty.reported,
    this.name,
    this.amount,
    this.kernelExcess,
    this.receiptCap,
    this.sender,
    this.declinedNote,
  });

  final WalletNoticeKind kind;

  /// The payment's or the invoice's slate id; empty for [WalletNoticeKind.recoveryChanged].
  final String slateId;
  final NoticeSource source;
  final NoticeCertainty certainty;
  final DateTime at;

  /// Who it names: the linked device for [NoticeSource.linkedDevice], else the contact.
  final String? name;
  final BigInt? amount;

  /// For a posted report: the kernel excess the other side named.
  final String? kernelExcess;

  /// For [WalletNoticeKind.paymentRefused]: the limit that was full, when the core names it.
  final ReceiptCap? receiptCap;

  /// For [WalletNoticeKind.paymentRefused]: the sender's address or key, when the transport
  /// names one.
  final String? sender;

  /// For [WalletNoticeKind.paymentDeclined]: the receiver's note with its refusal, when it gave
  /// one. Untrusted text, raw: the platform cleans it to one plain line.
  final String? declinedNote;

  NoticeTone get tone => noticeTone(kind, certainty);

  /// A wallet event of LEPIC's: what the other side of a payment or invoice reports.
  factory WalletNotice.fromInvoiceEvent(InvoiceEvent e, {required DateTime at}) => WalletNotice(
    kind: switch (e.kind) {
      InvoiceEventKind.received => WalletNoticeKind.invoiceReceived,
      InvoiceEventKind.posted => WalletNoticeKind.invoicePosted,
      InvoiceEventKind.declined => WalletNoticeKind.invoiceDeclined,
      InvoiceEventKind.withdrawn => WalletNoticeKind.invoiceWithdrawn,
      InvoiceEventKind.expired => WalletNoticeKind.invoiceExpired,
      InvoiceEventKind.unknownInvoicePayment => WalletNoticeKind.unknownInvoicePayment,
      InvoiceEventKind.unknownSendAnswer => WalletNoticeKind.unknownSendAnswer,
      InvoiceEventKind.unknownAnswerRefused => WalletNoticeKind.unknownAnswerRefused,
      InvoiceEventKind.receiveSuperseded => WalletNoticeKind.receiveSuperseded,
      InvoiceEventKind.paymentPosted => WalletNoticeKind.paymentPosted,
      InvoiceEventKind.paymentCancelled => WalletNoticeKind.paymentCancelled,
      InvoiceEventKind.paymentDeclined => WalletNoticeKind.paymentDeclined,
      InvoiceEventKind.recoveryChanged => WalletNoticeKind.recoveryChanged,
      InvoiceEventKind.deliveryChanged => WalletNoticeKind.deliveryChanged,
      InvoiceEventKind.paymentRefused => WalletNoticeKind.paymentRefused,
    },
    slateId: e.slateId,
    source: NoticeSource.counterparty,
    at: at,
    kernelExcess: e.kernelExcess,
    receiptCap: e.receiptCap,
    sender: e.sender,
    declinedNote: e.declinedNote,
  );

  /// What the linked device passed on, as if it had reached this device.
  factory WalletNotice.fromForwarded(ForwardedNotice n, {required DateTime at}) => WalletNotice(
    kind: switch (n.kind) {
      ForwardKind.posted => WalletNoticeKind.paymentPosted,
      ForwardKind.cancelled => WalletNoticeKind.paymentCancelled,
      ForwardKind.declined => WalletNoticeKind.paymentDeclined,
      ForwardKind.invoice => WalletNoticeKind.invoiceOnDevice,
    },
    slateId: n.slateId,
    source: NoticeSource.linkedDevice,
    at: at,
    name: n.device,
    kernelExcess: n.kernel,
  );

  /// An issued invoice's news.
  factory WalletNotice.fromIssuerEvent(IssuerEvent e, {required DateTime at}) => WalletNotice(
    kind: switch (e.kind) {
      IssuerEventKind.paid => WalletNoticeKind.issuerPaid,
      IssuerEventKind.declined => WalletNoticeKind.issuerDeclined,
      IssuerEventKind.withdrawn => WalletNoticeKind.issuerWithdrawn,
      IssuerEventKind.expired => WalletNoticeKind.issuerExpired,
    },
    slateId: e.slateId,
    source: NoticeSource.counterparty,
    at: at,
  );
}

/// What a notice that reached this device only is for the linked device, or null for one that
/// is not passed on: a payer's report about a payment, a contact's request to pay.
ForwardKind? forwardKindOf(WalletNoticeKind kind) => switch (kind) {
  WalletNoticeKind.paymentPosted => ForwardKind.posted,
  WalletNoticeKind.paymentCancelled => ForwardKind.cancelled,
  WalletNoticeKind.paymentDeclined => ForwardKind.declined,
  WalletNoticeKind.invoiceReceived => ForwardKind.invoice,
  _ => null,
};

/// What the handler needs of a platform.
abstract interface class WalletNoticeHost {
  /// Reads the payment list again, so the rows show the report.
  Future<void> relist();

  /// One check against the node: at once, or once after the running one ends.
  void checkChain();

  /// Runs the release of incoming payments their senders cancelled ([SenderCancelRelease]),
  /// then reads the list again when one went.
  Future<void> releaseSenderCancelled();

  /// Passes [kind] for [slateId] on to the linked device, when there is one.
  void forward(ForwardKind kind, String slateId, String? kernel);

  /// Words [notice] and shows it, or holds it for its run's digest.
  Future<void> present(WalletNotice notice);

  /// The open wallet's payment rows as last read; empty when it is no longer open.
  List<TxEntry> get rows;
}

/// The one handler of wallet notices. Each platform builds one per open wallet with its
/// [WalletNoticeHost] and hands it every notice: LEPIC's events, the linked device's.
class WalletNoticeHandler {
  WalletNoticeHandler(this.host, {required this.session, required this.senderCancel});

  final WalletNoticeHost host;

  /// The open wallet the notices are about.
  final WalletSession session;

  /// The open wallet's release of payments their senders cancelled.
  final SenderCancelRelease senderCancel;

  Future<void> handle(WalletNotice n) async {
    if (n.source == NoticeSource.counterparty) {
      final kind = forwardKindOf(n.kind);
      if (kind != null) host.forward(kind, n.slateId, n.kernelExcess);
    }
    try {
      switch (n.kind) {
        case WalletNoticeKind.paymentPosted:
          logInfo('notice', 'a payment is reported posted');
          await host.relist();
          host.checkChain();
        case WalletNoticeKind.paymentCancelled:
          logInfo('notice', 'a payment is reported cancelled');
          senderCancel.owe();
          await host.relist();
          await host.releaseSenderCancelled();
        case WalletNoticeKind.paymentDeclined:
          logInfo('notice', 'a send is reported declined');
          await host.relist();
          if (await _cancelDeclined(n.slateId)) await host.relist();
        case WalletNoticeKind.invoicePosted:
          // The payee posted a payment this wallet answered (a shop's checkout request too):
          // its row reads posted at once.
          await host.relist();
        case WalletNoticeKind.recoveryChanged || WalletNoticeKind.deliveryChanged:
          await host.relist();
        case _:
          break;
      }
    } catch (error) {
      logInfo('notice', 'list not read: ${error.runtimeType}');
    }
    await host.present(n);
  }

  /// Cancels this wallet's own send of [slateId] that its receiver declined unanswered and that
  /// LEPIC could not erase (a send to this wallet, or one an open recovery holds), through the
  /// ordinary cancel, so its coins come back. LEPIC erases every other declined send itself, so
  /// the list has no row left for it. A send already cancelled is left alone, and a cancel LEPIC
  /// refuses because it already happened is fine. True when one was cancelled here.
  Future<bool> _cancelDeclined(String slateId) async {
    if (slateId.isEmpty) return false;
    var cancelled = false;
    for (final t in host.rows) {
      final id = t.id;
      if (id == null || t.slateId != slateId || t.kind != TxKind.sent || t.status != TxStatus.awaitingRecipient) continue;
      try {
        await session.cancelTransaction(txId: id);
        logInfo('notice', 'a declined send was cancelled');
        cancelled = true;
      } on WalletError catch (e) {
        // Already cancelled or gone: nothing left to do. Anything else stays for the user.
        logInfo('notice', 'a declined send was not cancelled: ${e.kind.name}');
      }
    }
    return cancelled;
  }
}

/// Whether the payment of the invoice [slateId] is not known to be on the network
/// ([paidStanding]) or not readable; null when it was cancelled since. The core reports it as
/// paid all the same, so both platforms ask when the notice shows.
Future<bool?> paidNotPosted(WalletSession session, String slateId) async {
  try {
    final found = {for (final t in await session.transactions(refresh: false)) if (t.slateId == slateId) paidStanding(t)};
    return found.contains(PaidStanding.cancelled) ? null : found.length != 1 || found.single != PaidStanding.onNetwork;
  } on WalletError catch (e) {
    logWarn('invoices', 'payment not read for a notice: ${e.kind.name}');
    return true;
  }
}
