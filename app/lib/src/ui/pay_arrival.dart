// SPDX-License-Identifier: Apache-2.0
/// A payment coming in: which payments are, the screens its sheet waits for, and the arrival card.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n.dart';
import '../wallet_service.dart';
import 'common.dart';
import 'theme/tokens.dart';
import 'tx_details_screen.dart';
import 'payment_steps.dart';

/// Key of the arrival card, for tests.
const Key payArrivalKey = ValueKey('pay-arrival');

/// Whether [tx] is an incoming payment on its way in: signed here and not yet confirmed.
bool isArriving(TxEntry tx) =>
    !txAmount(tx).outgoing &&
    !tx.toSelf &&
    tx.status != TxStatus.cancelled &&
    tx.kind != TxKind.coinbase &&
    // A request this wallet sent that nobody has paid: nothing is arriving yet.
    !tx.awaitingPayer &&
    isPending(tx) &&
    tx.source == TxSource.wallet;

/// Screens open that an arrival sheet must not cover ([HoldsArrivals]).
int arrivalHolds = 0;

/// A screen that closes itself or goes on by itself (a scanner, a payment or pairing step, a new
/// PIN): the arrival sheet of a payment waits until it is gone. Opened over it, the sheet would be
/// what such a screen closes. In a pane with its own navigator the screen holds nothing.
mixin HoldsArrivals<T extends StatefulWidget> on State<T> {
  late final bool _holds;

  @override
  void initState() {
    super.initState();
    _holds =
        context.findAncestorStateOfType<NavigatorState>() ==
        context.findRootAncestorStateOfType<NavigatorState>();
    if (_holds) arrivalHolds++;
  }

  @override
  void dispose() {
    if (_holds) arrivalHolds--;
    super.dispose();
  }
}

/// The details of the payment whose arrival the user chose to view. The sheet of the next one
/// waits until they are closed.
class ArrivalDetails extends StatefulWidget {
  const ArrivalDetails({super.key, required this.txKey});

  final String txKey;

  @override
  State<ArrivalDetails> createState() => _ArrivalDetailsState();
}

class _ArrivalDetailsState extends State<ArrivalDetails> with HoldsArrivals {
  @override
  Widget build(BuildContext context) => TxDetailsScreen(txKey: widget.txKey);
}

/// "+12.5 EPIC from Bob · Arriving", with the receiving steps, while a payment comes in.
class ArrivalCard extends ConsumerWidget {
  const ArrivalCard({super.key, required this.tx});

  final TxEntry tx;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final theme = Theme.of(context);
    final hidden = amountDisplay(ref).hidden;
    final who = txPartyName(ref, tx);
    final word = paymentStepWordOf(ref, tx, tipHeight(ref));
    final amount = signedEpic(l, tx, hidden: hidden);
    return Card(
      key: payArrivalKey,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              container: true,
              liveRegion: true,
              child: Text(
                who == null ? amount : l.payArrivalFrom(amount, who),
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 2),
            Text(word, style: theme.textTheme.bodyMedium?.copyWith(color: t.info)),
            const SizedBox(height: 12),
            PaymentTimeline(tx: tx),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => TxDetailsScreen(txKey: tx.key)),
                ),
                child: Text(l.payOpen),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
