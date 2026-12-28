// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../desk_l10n.dart';
import '../../data/api.dart' show DeskWalletApi;
import '../../data/desk_errors.dart' show deskErrorText;
import '../../data/net_mode_view.dart';
import '../../../network_gate.dart' show NetBlock;
import '../../../amount.dart' show epicFor;
import '../../../models.dart' show ScanConflict, ScanReport;
import '../../../scan_report_text.dart';
import '../../data/open_payments_desk.dart';
import '../../../ui/scan_start.dart';
import '../wallet/tx_display.dart' show titleOf;
import '../../widgets/kit.dart';
import '../wallet/restore_scan_panel.dart' show RestoreScanProgress;
import '../../data/settings_registry.dart' show settingsEntry;
import '../../widgets/more_options.dart' show moreOptionsOpen;
import 'search/settings_sections.dart' show SetGate, setGateReasons, setJoinReasons, setViewProvider;
import 'setting_ids.dart';
import 'settings_frame.dart';
import 'settings_advanced.dart' show advancedHas, AdvancedFeature;

/// Start states of Settings › Recheck balance.
enum RescanShot { running }

/// Why a scan ended, for the result card.
enum _End { finished, stopped }

class SettingsRescanScreen extends ConsumerStatefulWidget {
  const SettingsRescanScreen({super.key, this.arg});

  final Object? arg;

  @override
  ConsumerState<SettingsRescanScreen> createState() => _SettingsRescanScreenState();
}

class _SettingsRescanScreenState extends ConsumerState<SettingsRescanScreen> {
  bool _running = false;
  bool _asking = false;
  bool _stopping = false;
  _End? _end;
  bool _deleteUnconfirmed = false;

  /// Where the scan starts, as on the phone (`scan_start.dart`): the start (block 0, the
  /// default), a month's block (mainnet), or with Advanced › Recheck from a
  /// height a typed height. Made on first use: the network comes from the account.
  late final _scanStart = ScanStartController(dates: _datesOk);

  /// The reveal key of the Delete unconfirmed row the view or Advanced › Recheck from a height
  /// hides.
  static const _revealKey = 'rescan-start';

  /// The hidden options are in use: shown by the view and the switch, or revealed here.
  bool get _choice => advancedHas(ref, AdvancedFeature.recheckFromHeight) || moreOptionsOpen(ref, _revealKey);

  /// Dates map to heights only on mainnet.
  bool get _datesOk => (ref.read(deskProvider).account?.network ?? 'mainnet') == 'mainnet'; // l10n-ok: network id

  /// Delete unconfirmed is shown and on. The core then scans the whole chain and refuses any
  /// start height (lepic-ffi session.rs `scan`), so no start is offered or passed.
  bool get _deleting => _choice && _deleteUnconfirmed;

  /// Whether the scan that ran had Delete unconfirmed on.
  bool _deleted = false;

  String? _failure;
  int? _percent;
  bool _finished = false;
  ScanCounts? _counts;

  /// The total balance before the scan and after it; null when it could not be read.
  int? _before;
  int? _after;

  /// Newest line first.
  final List<String> _log = [];
  StreamSubscription<ScanStep>? _scan;

  /// The scan answered once: before that a Stop reaches no scan, so Stop waits.
  bool _live = false;

  /// The wallet the scan runs on, kept to stop it when the screen goes.
  DeskWalletApi? _api;

  @override
  void initState() {
    super.initState();
    if (widget.arg == RescanShot.running) WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    // Leaving the screen ends the scan: nothing would show its result.
    if (_running) unawaited(_api?.stopRescan());
    _scan?.cancel();
    _scanStart.dispose();
    super.dispose();
  }

  Future<int?> _total() async {
    try {
      return (await ref.read(deskApiProvider).balance()).total;
    } on Object {
      return null;
    }
  }

  /// Delete unconfirmed asks first when payments are open, or when they cannot be counted.
  Future<bool> _confirmDelete() async {
    final open = await readDeskOpenPayments(context);
    if (!mounted) return false;
    if (open == 0) return true;
    final l = context.l10n;
    final yes = await showEDialog<bool>(
      context,
      builder: (ctx) => EDialog(
        title: l.settingsRescanTitle,
        description: withOpenPayments(l.deskSetRescanDeleteHint, open, l.openPayments),
        icon: EIcons.refresh,
        actions: [
          EButton(label: l.commonCancel, onPressed: () => Navigator.pop(ctx, false)),
          EButton.primary(label: l.deskSetRescanRecheck, onPressed: () => Navigator.pop(ctx, true)),
        ],
      ),
    );
    return yes ?? false;
  }

  Future<void> _start() async {
    if (_asking) return;
    final l = context.l10n;
    final delete = _deleting;
    if (delete) {
      _asking = true;
      try {
        if (!await _confirmDelete() || !mounted) return;
      } finally {
        _asking = false;
      }
    }
    // Block 0 for the start, as the phone: never the core's "a little before the last scan".
    final from = delete ? null : _scanStart.start ?? BigInt.zero;
    setState(() {
      _running = true;
      _stopping = false;
      _end = null;
      _deleted = delete;
      _failure = null;
      _percent = null;
      _finished = false;
      _counts = null;
      _before = null;
      _after = null;
      _live = false;
      _log.clear();
    });
    final before = await _total();
    if (!mounted) return;
    setState(() => _before = before);
    final api = ref.read(deskApiProvider);
    _api = api;
    _scan = api.rescan(deleteUnconfirmed: delete, startHeight: from).listen(
      (step) {
        if (!mounted) return;
        setState(() {
          _live = true;
          _percent = step.percent ?? _percent;
          _finished = _finished || step.finished;
          _counts = step.counts ?? _counts;
          if (_log.firstOrNull != step.message) _log.insert(0, step.message);
        });
      },
      onError: (Object e) {
        if (mounted) {
          setState(() {
            _running = false;
            _stopping = false;
            _failure = deskErrorText(e, l);
          });
        }
      },
      onDone: () async {
        if (!mounted || !_running) return;
        final after = await _total();
        if (!mounted) return;
        setState(() {
          _running = false;
          _stopping = false;
          _after = after;
          _end = _finished ? _End.finished : _End.stopped;
          _log.insert(0, _finished ? l.deskSetRescanComplete : l.deskSetRescanStoppedLine);
        });
      },
    );
  }

  /// Asks the core to stop; the scan ends at its next page and the balance is read again.
  Future<void> _stop() async {
    setState(() => _stopping = true);
    await ref.read(deskApiProvider).stopRescan();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    final l = context.l10n;
    final log = Container(
      constraints: BoxConstraints(maxHeight: 220.u),
      decoration: c.well,
      child: Semantics(
        label: l.deskSetRescanLog,
        // A scroll view of a column: lines are added at the top, which a lazy list under the
        // text selection cannot take.
        child: SingleChildScrollView(
          padding: EdgeInsets.all(Sp.x3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final line in _log) Text(line, style: ts.mono(size: Fs.xs, color: c.dim))],
          ),
        ),
      ),
    );
    final percent = _percent;
    // Offline without a local node, or Tor only without Tor: nothing to recheck against.
    final block = ref.watch(deskNodeBlockProvider);
    final reason = block == NetBlock.killSwitch ? l.recheckOffKill : netBlockReason(l, block);
    // The scan a restore owes runs: its progress here, and no second scan.
    final restore = ref.watch(deskProvider.select((s) => s.status?.restoreScan));
    final restoreRuns = !_running && restore?.state == RestoreScanState.running;
    final shown = advancedHas(ref, AdvancedFeature.recheckFromHeight);
    // Hidden here: what shows the rows, for the ⇕ control and each row's marker.
    final gate = settingsEntry(SetId.recheckDrop)?.gate ?? SetGate.none;
    final by = shown ? null : setJoinReasons(l, setGateReasons(l, gate, ref.watch(setViewProvider)));
    return SettingsFrame(
      route: DeskRoute.settingsRescan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The page title says Recheck balance; the group needs no second heading.
          ESetGroup(
            revealKey: _revealKey,
            hidden: !_running && !shown ? [_deleteRow(context, advancedBy: by)] : const [],
            rows: [
              if (!_running)
                ESetRow(
                  text: l.deskSetRescanText,
                  control: ERowControl(child: EButton.primary(label: _end != null || _failure != null ? l.deskSetRescanRecheckAgain : l.deskSetRescanRecheck, icon: EIcons.scan, size: EBtnSize.sm, onPressed: block == NetBlock.none && !restoreRuns ? _start : null)),
                  below: reason != null || restoreRuns
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (reason != null) Text(reason, key: const ValueKey('rescan-net-blocked'), style: ts.small),
                            if (restoreRuns) ...[
                              Text(l.deskSetRescanRestoreRunning, key: const ValueKey('rescan-restore-runs'), style: ts.small),
                              SizedBox(height: Sp.x2),
                              RestoreScanProgress(percent: restore!.percent),
                            ],
                          ],
                        )
                      : null,
                ),
              // Where to start: the phone's block, with heights behind the switch (or revealed).
              if (!_running)
                ESetRow(
                  anchor: SetId.recheckFrom,
                  title: l.deskSetRescanStartHeading,
                  stacked: true,
                  control: _deleting
                      ? Text(l.restoreScanningFromStart, key: const ValueKey('rescan-from-start'), style: ts.body)
                      : ScanStart(controller: _scanStart, heights: _choice),
                ),
              if (!_running && shown) _deleteRow(context),
              if (_running)
                ESetRow(
                  text: l.deskSetRescanScanning,
                  stacked: true,
                  control: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          ESpinner(size: Ctl.iconSm),
                          SizedBox(width: Sp.x2),
                          Expanded(
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                _stopping ? l.deskSetRescanStopping : (percent == null ? l.deskSetFrameChecking : l.deskSetRescanChecking(percent)),
                                style: ts.strong,
                              ),
                            ),
                          ),
                          ERowControl(child: EButton(label: l.deskSetLnodeStop, icon: EIcons.stop, size: EBtnSize.sm, busy: _stopping, onPressed: _stopping || !_live ? null : _stop)),
                        ],
                      ),
                      SizedBox(height: Sp.x3),
                      EProgress(value: percent == null ? null : percent / 100),
                      SizedBox(height: Sp.x3),
                      EDetails(title: l.deskSetRescanLog, initiallyOpen: true, child: log),
                    ],
                  ),
                ),
            ],
          ),
          if (_end != null) _result(context),
          if (_failure != null) ENotice(title: l.deskSetRescanFailed, text: _failure, tone: ETone.risk, icon: EIcons.error),
          if (!_running && _log.isNotEmpty) ...[
            SizedBox(height: Sp.x4),
            EDetails(title: l.deskSetRescanLog, child: log),
          ],
        ],
      ),
    );
  }

  /// The Delete unconfirmed row of Advanced › Recheck from a height, with its control in the
  /// control column.
  Widget _deleteRow(BuildContext context, {String? advancedBy}) {
    final l = context.l10n;
    return ESetRow(
      anchor: SetId.recheckDrop,
      advancedBy: advancedBy,
      title: l.deskSetRescanDeleteUnconfirmed,
      hint: l.deskSetRescanDeleteHint,
      control: ESwitch(
        key: const ValueKey('rescan-delete-unconfirmed'),
        value: _deleteUnconfirmed,
        semanticLabel: l.deskSetRescanDeleteUnconfirmed,
        onChanged: (v) => setState(() => _deleteUnconfirmed = v),
      ),
    );
  }

  Widget _result(BuildContext context) {
    final l = context.l10n;
    final finished = _end == _End.finished;
    final counts = _counts;
    Widget money(int? nano) => nano == null ? Text(l.deskSetRescanNotRead) : EMoney(nano);
    return ESetGroup(
      title: finished ? l.deskSetRescanFinished : l.deskSetRescanStoppedLine,
      rows: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Sp.x5, vertical: Sp.x4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  [
                    if (finished) ...[
                      l.deskSetRescanUpToDate,
                      if (_deleted && counts != null)
                        ?scanDeletedText(l, unlocked: counts.unlocked, deleted: counts.deleted, report: counts.report),
                      if (counts?.resumed == true) l.deskSetRescanResumed,
                    ] else ...[
                      l.deskSetRescanStoppedEarly,
                      if (_deleted) l.deskSetRescanNotDeleted,
                    ],
                  // Chinese sentences follow each other without a space; Thai separates them with one.
                  ].join(l.localeName == 'zh' ? '' : ' '),
                  style: context.ts.bodyDim,
                ),
              ),
              SizedBox(height: Sp.x3),
              EFacts([
                (l.deskSetRescanBefore, money(_before)),
                (l.deskSetRescanAfter, money(_after)),
                if (counts != null) ...[
                  (l.deskSetRescanFound, Text('${counts.found}')),
                  (l.deskSetRescanRestored, Text('${counts.restored}')),
                  (l.deskSetRescanRevived, Text('${counts.revived}')),
                  if (_deleted) ...[
                    (l.deskSetRescanUnlocked, Text('${counts.unlocked}')),
                    (l.deskSetRescanDeleted, Text('${counts.deleted}')),
                  ],
                ],
              ]),
              // A scan from the start reads the open payments too (a scan from a height has no report).
              if (finished && counts?.report != null) ..._report(context, counts!.report!),
            ],
          ),
        ),
      ],
    );
  }

  /// The scan's report: the balance the network holds, and each payment still open (or what
  /// Delete unconfirmed did with it); a row opens the payment.
  List<Widget> _report(BuildContext context, ScanReport report) {
    final l = context.l10n;
    final ts = context.ts;
    final hidden = ref.watch(deskProvider.select((s) => s.settings.hideAmounts));
    final txs = ref.watch(deskProvider.select((s) => s.txs)) ?? const <Tx>[];
    // Hidden amounts read as EMoney shows them.
    String cash(BigInt nano) => hidden ? '••••••' : epicFor(l, nano);
    Widget row(ScanConflict c) {
      final tx = txs.where((t) => t.id == c.txId).firstOrNull;
      final amounts = scanAmountsLine(l, c, cash);
      final title = tx == null ? l.scanPaymentFallback('${c.txId}') : titleOf(l, tx);
      return Semantics(
        button: true,
        child: EInkWell(
          key: ValueKey('rescan-open-${c.txId}'),
          borderRadius: BorderRadius.circular(Rad.sm),
          onTap: () => ref.read(deskNavProvider.notifier).go(DeskRoute.activity, c.txId),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: Sp.x2, vertical: Sp.x2),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: ts.strong, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text([scanStatusWord(l, c), ?amounts].join(' · '), style: ts.small),
                    ],
                  ),
                ),
                SizedBox(width: Sp.x2),
                Icon(EIcons.chevronRight, size: 18.u, color: context.dc.dim),
              ],
            ),
          ),
        ),
      );
    }

    return [
      SizedBox(height: Sp.x3),
      Text(l.scanOnNetwork(cash(report.onChain)), key: const ValueKey('rescan-on-network'), style: ts.body),
      if (!report.decided) ...[SizedBox(height: Sp.x3), ENotice(title: l.scanUndecided, tone: ETone.warn)],
      if (report.conflicts.isNotEmpty) ...[
        SizedBox(height: Sp.x4),
        Semantics(header: true, child: Text(l.scanOpenTitle, style: ts.label)),
        SizedBox(height: Sp.x1),
        for (final c in report.conflicts) row(c),
      ],
    ];
  }
}
