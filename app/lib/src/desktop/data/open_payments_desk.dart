// SPDX-License-Identifier: Apache-2.0
/// The open payments among the desktop's rows, counted as in ui/open_payments.dart.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show BuildContext;

import '../../ui/open_payments.dart';
import 'models.dart' show Tx;
import 'state.dart' show deskApiProvider;

export '../../ui/open_payments.dart' show OpenPaymentsLine, askWithCount, contactPairingIds, withOpenPayments;

/// [countOpenPayments] over the desktop's rows.
int countDeskOpenPayments(Iterable<Tx> rows, {Set<String>? pairings}) =>
    countBySlate([for (final t in rows) if (deskPaymentOpen(t)) (t.slateId, t.pairingId)], pairings);

/// `TxEntry.open` read from a desktop row. A row that is no record of this wallet's has a
/// negative id.
bool deskPaymentOpen(Tx t) => t.id >= 0 && t.pending && t.height == null && !t.coinbase && !t.fromBackup;

/// [readOpenPayments] on the desktop.
Future<int?> readDeskOpenPayments(BuildContext context, {Set<String>? pairings}) => readCount(() async {
  final rows = await ProviderScope.containerOf(context, listen: false).read(deskApiProvider).transactions();
  return countDeskOpenPayments(rows, pairings: pairings);
});
