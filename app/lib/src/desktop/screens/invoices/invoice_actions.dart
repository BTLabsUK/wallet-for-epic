// SPDX-License-Identifier: Apache-2.0
/// Payer actions other screens call (Activity's Invoice block, Overview): retry a reply that
/// was not delivered. Owned by the payer part; the bodies show its dialogs. Cancel is the
/// payment page's (tx_detail.dart).
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models.dart' show Epic1Via;
import '../../data/invoice_state.dart';
import '../../data/models.dart' show Tx;
import '../../data/state.dart' show deskProvider;
import '../in_person/in_person_dialogs.dart' show sendDeskInPersonAgain;
import 'pay_dialogs.dart';

/// Sends a [PayState.notDelivered] payment's stored reply again; signs nothing. A toast says
/// whether it went. An In Person request's answer goes by its code's own way.
Future<void> retryInvoicePayment(BuildContext context, WidgetRef ref, IncomingInvoice invoice) {
  final tx = (ref.read(deskProvider).txs ?? const <Tx>[]).where((t) => t.id == invoice.txId).firstOrNull;
  return tx?.epic1Via == Epic1Via.inPerson ? sendDeskInPersonAgain(context, ref, tx!) : retryPayment(context, invoice);
}
