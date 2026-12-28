// SPDX-License-Identifier: Apache-2.0
/// How many payments of this wallet are still open, one count for the phone and the desktop,
/// and the line a dialog shows when there are any. The desktop's rows are read in
/// desktop/data/open_payments_desk.dart: the web build takes this file and none of the desktop's.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart' show PairingRecord, TxEntry;
import '../providers.dart' show sessionProvider;

/// A wallet that is busy answers late: the dialog opens without the count then.
const _readWait = Duration(seconds: 2);

/// The open payments among [entries] ([TxEntry.open]). With [pairings], only the ones through
/// one of them.
int countOpenPayments(Iterable<TxEntry> entries, {Set<String>? pairings}) =>
    countBySlate([for (final e in entries) if (e.open) (e.slateId, e.pairingId)], pairings);

/// The pairings the payments with the contact [contactId] run through: [pairing], and the
/// contact's earlier ones among [pairings].
Set<String> contactPairingIds(Iterable<PairingRecord> pairings, String contactId, {required String pairing}) =>
    {pairing, for (final r in pairings) if (r.contactId == contactId) r.id};

/// A payment to this wallet itself has two entries of one slate and counts once.
int countBySlate(List<(String?, String?)> open, Set<String>? pairings) {
  final slates = <String>{};
  var without = 0;
  for (final (slate, pairing) in open) {
    if (pairings != null && !pairings.contains(pairing)) continue;
    slate == null || slate.isEmpty ? without++ : slates.add(slate);
  }
  return slates.length + without;
}

/// The phone's open payments now, or null when the wallet is closed or does not answer.
Future<int?> readOpenPayments(BuildContext context, {Set<String>? pairings}) => readCount(() async {
  final session = ProviderScope.containerOf(context, listen: false).read(sessionProvider);
  if (session == null) return null;
  return countOpenPayments(await session.transactions(refresh: false), pairings: pairings);
});

/// What [count] answers, or null when it fails or takes too long.
Future<int?> readCount(Future<int?> Function() count) async {
  try {
    return await count().timeout(_readWait);
  } on Object {
    return null;
  }
}

bool _counting = false;

/// [ask] with what [count] answers. Null for a second press while the first one still counts, and
/// when the page is gone by then.
Future<T?> askWithCount<T>(BuildContext context, Future<int?> Function() count, Future<T?> Function(int? open) ask) async {
  if (_counting) return null;
  _counting = true;
  final int? open;
  try {
    open = await count();
  } finally {
    _counting = false;
  }
  return context.mounted ? ask(open) : null;
}

/// [body] with [line] of the count under it; [body] alone when none is open or known.
String withOpenPayments(String body, int? open, String Function(int count) line) =>
    (open ?? 0) > 0 ? '$body\n\n${line(open!)}' : body;

/// The line in an open dialog: [read] once, then [text] of the count when any payment is open.
class OpenPaymentsLine extends StatefulWidget {
  const OpenPaymentsLine({super.key, required this.read, required this.text, this.style, this.padding = EdgeInsets.zero});

  final Future<int?> Function(BuildContext context) read;
  final String Function(int count) text;
  final TextStyle? style;
  final EdgeInsetsGeometry padding;

  @override
  State<OpenPaymentsLine> createState() => _OpenPaymentsLineState();
}

class _OpenPaymentsLineState extends State<OpenPaymentsLine> {
  int _open = 0;

  @override
  void initState() {
    super.initState();
    unawaited(widget.read(context).then((n) {
      if (mounted && n != null) setState(() => _open = n);
    }));
  }

  @override
  Widget build(BuildContext context) =>
      _open == 0 ? const SizedBox.shrink() : Padding(padding: widget.padding, child: Text(widget.text(_open), style: widget.style));
}
