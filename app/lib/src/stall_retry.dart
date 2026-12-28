// SPDX-License-Identifier: Apache-2.0
/// When a paid invoice waits too long for whoever asked to post it: "Stalled", with Send again.
/// Phone and desktop share the rule. Nothing here sends anything.
library;

import 'wallet_service.dart';

/// A paid invoice whose payment is still not on the network this long after it was paid reads
/// "Stalled".
const Duration stalledAfter = Duration(minutes: 20);

DateTime _created(TxEntry tx) =>
    DateTime.fromMillisecondsSinceEpoch(tx.createdAtUnix * 1000);

/// A payment of an invoice this wallet made, still waiting for whoever asked to finish and
/// post it.
bool invoiceAnswered(TxEntry tx) =>
    tx.flow == TxFlow.invoice &&
    tx.kind == TxKind.sent &&
    tx.status == TxStatus.awaitingRecipient &&
    tx.slateId != null;

/// A payment of an invoice this wallet made, waiting for the service to finish and post it.
/// Not a request for anyone ([requestAnswerWaiting]): nothing can deliver that answer again.
bool invoicePaymentWaiting(TxEntry tx) => invoiceAnswered(tx) && !_forAnyone(tx);

/// A paid request for anyone (a QR code or a file), waiting for whoever asked to scan or open
/// the answer and post the payment. Only they can finish it: it is never stalled; the payer can
/// show the answer again until it is posted or runs out.
bool requestAnswerWaiting(TxEntry tx) => invoiceAnswered(tx) && _forAnyone(tx);

/// Paid to no address and to no paired contact: a request for anyone.
bool _forAnyone(TxEntry tx) => tx.counterparty == null && tx.pairingId == null;

/// [invoicePaymentWaiting] for [stalledAfter] or longer at [now], with nothing better known: not
/// the issuer's word that it posted it, nor how its delivery stands.
bool invoicePaymentStalled(TxEntry tx, DateTime now) =>
    invoicePaymentWaiting(tx) && !tx.issuerPosted && tx.openDelivery == null && now.difference(_created(tx)) >= stalledAfter;
