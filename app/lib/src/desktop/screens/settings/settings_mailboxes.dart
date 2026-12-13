// SPDX-License-Identifier: Apache-2.0
/// Settings › Network & privacy › Mailboxes on the desktop: the epic1 mailbox list with where
/// each comes from and how it answers, a field that filters it and adds a mailbox after a
/// test, a bin per row, and Reset to defaults once the list is edited. Health is shown only:
/// a failing mailbox stays listed. The phone's is `ui/mailboxes_sheet.dart`.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../epic1.dart';
import '../../../mailboxes.dart';
import '../../../models.dart' show WalletError, WalletErrorKind;
import '../../../relay_alias.dart' show mailboxName;
import '../../../settings.dart' show clockProvider;
import '../../../settings_file/host_settings.dart' show hostSettings;
import '../../../ui/server_tile.dart';
import '../../data/desk_errors.dart' show deskErrorText;
import '../../data/server_look.dart' show relayLookOf;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import '../../widgets/server_list_panel.dart' show deskTileColors;

/// The desktop's open wallet's mailboxes.
final deskMailboxListProvider = NotifierProvider.autoDispose<MailboxListNotifier, List<Mailbox>>(
  () => MailboxListNotifier((ref) {
    ref.watch(deskProvider.select((s) => (s.account, s.session)));
    return ref.read(deskApiProvider).epic1;
  }),
);

/// The key of the group, for tests.
const Key deskMailboxesKey = ValueKey('privacy-mailboxes');

/// The key of the field, for tests.
const Key deskMailboxesFieldKey = ValueKey('mailboxes-field');

/// The key of the "Add {host}" row, for tests.
const Key deskMailboxesAddKey = ValueKey('mailboxes-add');

/// The key of the row that suggests adding [host], for tests.
Key deskMailboxesSuggestKey(String host) => ValueKey('mailboxes-suggest-${mailboxKey(host)}');

/// The key of the line that stands in for the rows when none match, for tests.
const Key deskMailboxesNoneKey = ValueKey('mailboxes-none');

/// The key of the test's progress block, for tests.
const Key deskMailboxesProbeKey = ValueKey('mailboxes-probe');

/// The key of "Add anyway" under a failed test, for tests.
const Key deskMailboxesAddAnywayKey = ValueKey('mailboxes-add-anyway');

/// The key of Reset to defaults, for tests.
const Key deskMailboxesResetKey = ValueKey('mailboxes-reset');

/// The key of the red line under the field, for tests.
const Key deskMailboxesRefusalKey = ValueKey('mailboxes-refusal');

/// The key of [host]'s bin, for tests.
Key deskMailboxesRemoveKey(String host) => ValueKey('mailboxes-remove-${mailboxKey(host)}');

/// The key of [host]'s row, for tests.
Key deskMailboxesRowKey(String host) => ValueKey('mailboxes-row-${mailboxKey(host)}');

/// The Mailboxes group of Network & privacy.
class MailboxesGroup extends ConsumerStatefulWidget {
  const MailboxesGroup({super.key});

  @override
  ConsumerState<MailboxesGroup> createState() => _MailboxesGroupState();
}

class _MailboxesGroupState extends ConsumerState<MailboxesGroup> {
  final _field = TextEditingController();
  MailboxRefusal? _refusal;
  String? _testing;
  MailboxProbe? _probe;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // The list filters as the text changes; a new text drops the last refusal and test.
    _field.addListener(() => setState(() {
      _refusal = null;
      if (!_busy) {
        _testing = null;
        _probe = null;
      }
    }));
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  Epic1Wallet? get _wallet => ref.read(deskApiProvider).epic1;

  void _refresh() {
    if (mounted) ref.read(deskMailboxListProvider.notifier).refresh();
  }

  Future<void> _add(List<Mailbox> list, {bool anyway = false}) async {
    final wallet = _wallet;
    final check = checkTypedMailbox(_field.text, mailboxEntries(list));
    if (check.refusal != null || wallet == null) {
      setState(() => _refusal = check.refusal ?? MailboxRefusal.notAnAddress);
      return;
    }
    final host = check.host!;
    setState(() {
      _busy = true;
      _testing = mailboxName(host);
      if (!anyway) _probe = null;
    });
    final l = context.l10n;
    try {
      await addMailboxAndStore(wallet, host, anyway: anyway);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _testing = null;
        _probe = null;
      });
      _field.clear();
      _refresh();
      showEToast(context, l.slAdded(mailboxName(host)), tone: ETone.ok);
    } on MailboxProbeFailed catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _probe = e.probe;
        });
      }
    } on Object catch (e) {
      if (!mounted) return;
      final refusal = mailboxRefusalOf(e);
      setState(() {
        _busy = false;
        _testing = null;
        _probe = null;
        _refusal = refusal;
      });
      if (refusal == null) showEToast(context, deskErrorText(e, l), tone: ETone.risk);
    }
  }

  /// Tests and adds a suggested mailbox, as if it had been typed.
  void _addSuggested(List<Mailbox> list, String host) {
    _field.text = host;
    _add(list);
  }

  Future<void> _remove(List<Mailbox> list, Mailbox m) async {
    final l = context.l10n;
    final wallet = _wallet;
    if (wallet == null) return;
    if (list.length <= 1) {
      showEToast(context, l.slKeepOne, tone: ETone.warn);
      return;
    }
    if (removesLastDefault(list, m.host)) {
      final ok = await showEDialog<bool>(
        context,
        builder: (dialog) => EDialog(
          title: l.deskMbLastDefaultTitle,
          description: l.deskMbLastDefaultText,
          tone: ETone.warn,
          actions: [
            EButton(label: l.commonCancel, onPressed: () => Navigator.of(dialog).pop(false)),
            EButton(
              key: const ValueKey('mailboxes-remove-last-default'),
              label: l.deskSlRemoveHost(m.host),
              kind: EBtnKind.danger,
              onPressed: () => Navigator.of(dialog).pop(true),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    try {
      final before = await removeMailboxAndStore(wallet, m);
      if (!mounted) return;
      _refresh();
      showEToast(
        context,
        l.slRemoved(m.host),
        tone: ETone.info,
        action: (
          label: l.slUndo,
          run: () async {
            await restoreMailboxEdit(wallet, before);
            _refresh();
          },
        ),
      );
    } on WalletError catch (e) {
      if (!mounted) return;
      showEToast(context, e.kind == WalletErrorKind.mailboxLast ? l.slKeepOne : deskErrorText(e, l), tone: ETone.warn);
    }
  }

  Future<void> _reset() async {
    final wallet = _wallet;
    if (wallet == null) return;
    final l = context.l10n;
    await restoreMailboxEdit(wallet, const MailboxEdit());
    _refresh();
    if (mounted) showEToast(context, l.slReset, tone: ETone.ok);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final list = ref.watch(deskMailboxListProvider);
    final now = ref.watch(clockProvider)();
    final canEdit = _wallet != null;
    final nodes = ref.watch(deskProvider.select((s) => s.nodes)) ?? const <NodeServer>[];
    final boxes = ref.watch(deskProvider.select((s) => s.epicboxes)) ?? const <EpicboxServer>[];
    final q = _field.text.trim().toLowerCase();
    final shown = mailboxesMatching(list, q);
    final toAdd = q.isEmpty ? null : mailboxToAdd(list, _field.text);
    final suggested = canEdit && _testing == null ? (mailboxSuggestions(list, q)..remove(toAdd)) : const <String>[];
    final edited = mailboxesEdited(list, hostSettings.config.mailboxesShipped);

    return ESetGroup(
      key: deskMailboxesKey,
      title: l.deskMbTitle,
      trailing: EInfoHint(
        [l.deskMbHelp1, l.deskMbHelp2, l.deskMbHelp3, l.deskMbHelp4, l.deskMbHelp5].join('\n\n'),
        title: l.deskMbTitle,
        label: l.deskMbHelpSem,
      ),
      rows: [
        Padding(
          padding: EdgeInsets.all(Sp.x4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.deskMbFieldLabel, style: ts.small.copyWith(color: c.dim)),
              SizedBox(height: Sp.x1p5),
              EInput(
                key: deskMailboxesFieldKey,
                controller: _field,
                hint: l.slFieldHint,
                mono: true,
                leading: EIcons.search,
                invalid: _refusal != null,
                enabled: !_busy,
                semanticLabel: l.deskMbFieldLabel,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) {
                  if (toAdd != null || (q.isNotEmpty && shown.isEmpty)) _add(list);
                },
                trailing: _field.text.isEmpty || _busy
                    ? null
                    : EIconButton(icon: EIcons.close, label: l.slClear, size: EBtnSize.inline, onPressed: _field.clear),
              ),
              if (_refusal != null) ...[
                SizedBox(height: Sp.x1p5),
                DeskRefusalLine(mailboxRefusalText(l, _refusal!), key: deskMailboxesRefusalKey),
              ],
              SizedBox(height: Sp.x2),
              Text(l.deskMbReadsAll, style: ts.caption.copyWith(color: c.dim)),
              SizedBox(height: Sp.x3),
              if (canEdit && _testing == null && toAdd != null) _DeskAddRow(key: deskMailboxesAddKey, host: toAdd, onTap: () => _add(list)),
              if (_testing != null) ...[
                DeskMailboxProbe(
                  key: deskMailboxesProbeKey,
                  host: _testing!,
                  probe: _probe,
                  busy: _busy,
                  anywayLabel: l.deskMbAddAnyway,
                  anywayKey: deskMailboxesAddAnywayKey,
                  onCancel: () => setState(() {
                    _testing = null;
                    _probe = null;
                  }),
                  onAnyway: () => _add(list, anyway: true),
                ),
                SizedBox(height: Sp.x2),
              ],
              for (final m in shown)
                DeskMailboxRow(
                  key: deskMailboxesRowKey(m.host),
                  mailbox: m,
                  icon: relayLookOf(m.host, nodes, boxes).icon,
                  now: now,
                  last: list.length <= 1,
                  removeKey: deskMailboxesRemoveKey(m.host),
                  onRemove: canEdit ? () => _remove(list, m) : null,
                ),
              for (final host in suggested)
                _DeskAddRow(key: deskMailboxesSuggestKey(host), host: host, onTap: () => _addSuggested(list, host)),
              if (shown.isEmpty && toAdd == null && suggested.isEmpty && _testing == null && _refusal == null)
                Padding(
                  key: deskMailboxesNoneKey,
                  padding: EdgeInsets.symmetric(vertical: Sp.x2),
                  child: Semantics(liveRegion: true, child: Text(mailboxNoneText(l, _field.text), style: ts.small.copyWith(color: c.dim))),
                ),
              SizedBox(height: Sp.x2),
              Row(
                children: [
                  Expanded(child: Text(l.deskMbCount(shown.length), style: ts.caption.copyWith(color: c.dim))),
                  if (edited && canEdit)
                    EButton(
                      key: deskMailboxesResetKey,
                      label: l.slResetDefaults,
                      kind: EBtnKind.ghost,
                      size: EBtnSize.inline,
                      onPressed: _busy ? null : _reset,
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A refusal under a mailbox field: red, read out when it shows.
class DeskRefusalLine extends StatelessWidget {
  const DeskRefusalLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 2), child: Icon(EIcons.error, size: Ctl.iconSm, color: c.risk)),
          SizedBox(width: Sp.x1p5),
          Expanded(child: Text(text, style: context.ts.small.copyWith(color: c.risk))),
        ],
      ),
    );
  }
}

/// A mailbox of the list: its tile and dot, the host with Default or Added by you, its state
/// in the state's colour, who runs it and when it last answered, and a bin. The bin of the last
/// mailbox shows dim; a press says one must stay.
class DeskMailboxRow extends StatelessWidget {
  const DeskMailboxRow({
    super.key,
    required this.mailbox,
    required this.now,
    required this.last,
    required this.onRemove,
    this.removeKey,
    this.icon,
  });

  final Mailbox mailbox;

  /// The icon the status site holds for it; null for initials.
  final ServerIcon? icon;
  final DateTime now;
  final bool last;
  final VoidCallback? onRemove;
  final Key? removeKey;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final m = mailbox;
    final shipped = m.origin == MailboxOrigin.shipped;
    final stateColor = switch (m.state) {
      MailboxState.ok => c.ok,
      MailboxState.noPush || MailboxState.noMux => c.warn,
      MailboxState.down => c.risk,
      MailboxState.connecting => c.info,
    };
    return Container(
      constraints: BoxConstraints(minHeight: 52.u),
      margin: EdgeInsets.only(bottom: Sp.x1),
      padding: EdgeInsets.only(left: Sp.x2, right: Sp.x1),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(Rad.sm), border: Border.all(color: c.line)),
      child: Row(
        children: [
          ExcludeSemantics(
            child: ServerTileView(
              operator: mailboxOperator(m),
              host: m.host,
              icon: icon,
              state: mailboxTileState(m.state),
              pulse: m.state == MailboxState.connecting,
              colors: deskTileColors(c),
              fontFamily: ts.mono().fontFamily,
            ),
          ),
          SizedBox(width: Sp.x3),
          Expanded(
            child: MergeSemantics(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: Sp.x1p5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(m.host, maxLines: 1, overflow: TextOverflow.ellipsis, softWrap: false, style: ts.mono(size: Fs.sm, color: c.text)),
                        ),
                        SizedBox(width: Sp.x2),
                        EBadge(shipped ? l.deskSlDefault : l.slAddedByYou),
                      ],
                    ),
                    SizedBox(height: 2.u),
                    Text(mailboxStateText(l, m), style: ts.caption.copyWith(color: stateColor)),
                    Text(mailboxSeenText(l, m, now), style: ts.caption.copyWith(color: c.dim)),
                  ],
                ),
              ),
            ),
          ),
          EIconButton(
            key: removeKey,
            icon: EIcons.trash,
            label: l.deskSlRemoveHost(m.host),
            size: EBtnSize.inline,
            color: last ? c.faint : null,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

/// The test of a mailbox: "Testing {host}…" and its three steps, each running, then its
/// result. A failed test keeps the results, says why it is not added, and offers Cancel and
/// [anywayLabel] ("Add anyway", "Add anyway and pay").
class DeskMailboxProbe extends StatelessWidget {
  const DeskMailboxProbe({
    super.key,
    required this.host,
    required this.probe,
    required this.busy,
    required this.anywayLabel,
    required this.onCancel,
    required this.onAnyway,
    this.anywayKey,
    this.buttons = true,
  });

  final String host;

  /// The result; null while the test runs.
  final MailboxProbe? probe;
  final bool busy;
  final String anywayLabel;
  final VoidCallback onCancel;
  final VoidCallback onAnyway;
  final Key? anywayKey;

  /// Cancel and [anywayLabel] under a failed test; off where a dialog's footer holds them.
  final bool buttons;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final failed = probe != null && !probe!.passed;
    final lines = mailboxProbeLines(l, busy && !failed ? null : probe);
    return Container(
      padding: EdgeInsets.all(Sp.x3),
      decoration: BoxDecoration(
        color: c.s2,
        borderRadius: BorderRadius.circular(Rad.sm),
        border: Border.all(color: failed ? c.risk.withValues(alpha: 0.5) : c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              failed ? l.deskMbProbeFailedTitle(host) : l.deskSlTesting(host),
              style: ts.body.copyWith(color: c.text, fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(height: Sp.x2),
          for (final line in lines)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 2.u),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: 16.u,
                    child: line.running
                        ? ESpinner(size: 14.u, color: c.info)
                        : Icon(
                            line.ok == true ? EIcons.check : (line.ok == false ? EIcons.close : EIcons.info),
                            size: 16.u,
                            color: line.ok == true ? c.ok : (line.ok == false ? c.risk : c.faint),
                          ),
                  ),
                  SizedBox(width: Sp.x2),
                  Expanded(
                    child: Text(
                      line.result == null ? line.step : l.deskMbProbeLine(line.step, line.result!),
                      style: ts.small.copyWith(color: c.dim),
                    ),
                  ),
                ],
              ),
            ),
          if (failed) ...[
            SizedBox(height: Sp.x2),
            Text(l.deskMbProbeFailedText, style: ts.small.copyWith(color: c.dim)),
            if (buttons) ...[
              SizedBox(height: Sp.x3),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: Sp.x2,
                runSpacing: Sp.x2,
                children: [
                  EButton(label: l.commonCancel, size: EBtnSize.sm, onPressed: busy ? null : onCancel),
                  EButton.primary(key: anywayKey, label: anywayLabel, size: EBtnSize.sm, busy: busy, onPressed: busy ? null : onAnyway),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// "Add {host}": the first row while the field holds a host the list does not have, and one
/// after the list per mailbox it could take.
class _DeskAddRow extends StatelessWidget {
  const _DeskAddRow({super.key, required this.host, required this.onTap});

  final String host;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: Sp.x1),
      child: Semantics(
        button: true,
        label: l.slAddRow(host),
        excludeSemantics: true,
        child: EInkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Rad.sm),
          focusColor: c.s3,
          hoverColor: c.s3,
          child: Container(
            constraints: BoxConstraints(minHeight: 52.u),
            padding: EdgeInsets.symmetric(horizontal: Sp.x2),
            decoration: BoxDecoration(border: Border.all(color: c.lineStrong), borderRadius: BorderRadius.circular(Rad.sm)),
            child: Row(
              children: [
                SizedBox.square(dimension: 36.u, child: Center(child: Icon(EIcons.plus, size: 18.u, color: c.accentText))),
                SizedBox(width: Sp.x3),
                Expanded(
                  child: Text(l.slAddRow(host), maxLines: 1, overflow: TextOverflow.ellipsis, style: ts.body.copyWith(color: c.text, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
