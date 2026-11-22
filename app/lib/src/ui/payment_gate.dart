// SPDX-License-Identifier: Apache-2.0
/// Which payment methods Send and Receive show: the ones Settings › Transactions offers
/// (`AppSettings.payments`), plus any a payment in use still needs. A method is never taken
/// away under a payment half-way: a file send waiting for its reply keeps Direct · File Transfer,
/// and an address
/// of that kind pasted into Send keeps its method (see the screens).
library;

import '../models.dart';

/// Sends to a classic Epicbox address that still wait for the recipient's reply: Settings warns
/// before Epicbox is turned off while any is (the reply arrives once it is on again). A contact's
/// or an epic1 link's payment goes by mailbox, which the switch does not reach, so it is not counted.
int pendingEpicboxSends(Iterable<TxEntry>? txs) =>
    txs
        ?.where(
          (x) =>
              x.kind == TxKind.sent &&
              x.status == TxStatus.awaitingRecipient &&
              x.transport == 'epicbox' &&
              x.pairingId == null &&
              x.epic1Via == null,
        )
        .length ??
    0;

/// A payment made by file that still waits for the other wallet's reply: Finalize happens
/// from Direct · File Transfer, so it stays on Receive and Send while one is open.
bool hasPendingFileSend(Iterable<TxEntry>? txs) =>
    txs?.any(
      (x) =>
          x.kind == TxKind.sent &&
          x.status == TxStatus.awaitingRecipient &&
          x.transport == 'file',
    ) ??
    false;
