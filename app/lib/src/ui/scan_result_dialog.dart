// SPDX-License-Identifier: Apache-2.0
/// The phone's Recheck balance result for a scan from the start: the counts, the balance the
/// network holds, and each payment still open (or what Delete unconfirmed did with it). A row
/// opens the payment. A scan from a height has no report and keeps the toast.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n.dart';
import '../models.dart' show ScanConflict, ScanResult, TxEntry;
import '../providers.dart';
import '../scan_report_text.dart';
import '../settings.dart';
import 'app_dialog.dart';
import 'common.dart';
import 'theme/tokens.dart';
import 'tx_details_screen.dart';

/// Shows [result]'s report; the caller checks that it has one.
Future<void> showScanResult(BuildContext context, ScanResult result, {required bool deleted}) => showAppDialog<void>(
  context,
  builder: (context) => AppDialog(
    title: context.l10n.settingsRescanFinished,
    tone: DialogTone.ok,
    body: ScanResultBody(result: result, deleted: deleted),
    actions: [DialogButton.secondary(label: context.l10n.commonDone, onPressed: () => Navigator.pop(context))],
  ),
);

class ScanResultBody extends ConsumerWidget {
  const ScanResultBody({super.key, required this.result, required this.deleted});

  final ScanResult result;

  /// The scan ran with Delete unconfirmed: its counts show too.
  final bool deleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final theme = Theme.of(context);
    final report = result.report!;
    final hidden = ref.watch(appSettingsProvider).value?.hideBalances ?? false;
    final txs = ref.watch(homeProvider).value?.transactions ?? const <TxEntry>[];
    String money(BigInt v) => shownEpic(l, v, hidden: hidden);
    final dim = theme.textTheme.bodyMedium?.copyWith(color: t.dim);

    Widget count(String label, int n) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: dim)),
          Text('$n', style: theme.textTheme.bodyMedium),
        ],
      ),
    );

    Widget row(ScanConflict c) {
      final tx = txs.where((e) => e.id == c.txId).firstOrNull;
      final title = tx == null
          ? l.scanPaymentFallback('${c.txId}')
          : txTitle(l, tx, contactName: txPartyName(ref, tx), ownServer: ownEpicboxServer(ref));
      final amounts = scanAmountsLine(l, c, money);
      return ListTile(
        key: ValueKey('scan-open-${c.txId}'),
        contentPadding: EdgeInsets.zero,
        minTileHeight: 48,
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text([scanStatusWord(l, c), ?amounts].join(' · '), style: theme.textTheme.bodySmall?.copyWith(color: t.dim)),
        trailing: tx == null ? null : Icon(Icons.chevron_right, color: t.dim),
        // A payment the history does not list (yet) has no page to open.
        onTap: tx == null
            ? null
            : () {
                final nav = Navigator.of(context)..pop();
                nav.push(MaterialPageRoute<void>(builder: (_) => TxDetailsScreen(txKey: tx.key)));
              },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        count(l.deskSetRescanFound, result.found),
        count(l.deskSetRescanRestored, result.restored),
        count(l.deskSetRescanRevived, result.revived),
        if (deleted) ...[
          count(l.deskSetRescanUnlocked, result.unlocked),
          count(l.deskSetRescanDeleted, result.deleted),
        ],
        if (deleted)
          if (scanDeletedText(l, unlocked: result.unlocked, deleted: result.deleted, report: report) case final said?) ...[
            const SizedBox(height: 12),
            Text(said, key: const ValueKey('scan-deleted'), style: theme.textTheme.bodyMedium),
          ],
        const SizedBox(height: 12),
        Text(l.scanOnNetwork(money(report.onChain)), key: const ValueKey('scan-on-network'), style: theme.textTheme.bodyMedium),
        if (!report.decided) ...[
          const SizedBox(height: 12),
          Text(l.scanUndecided, key: const ValueKey('scan-undecided'), style: theme.textTheme.bodyMedium?.copyWith(color: t.warn)),
        ],
        if (report.conflicts.isNotEmpty) ...[
          const SizedBox(height: 16),
          Semantics(header: true, child: Text(l.scanOpenTitle, style: theme.textTheme.titleSmall)),
          for (final c in report.conflicts) row(c),
        ],
      ],
    );
  }
}
