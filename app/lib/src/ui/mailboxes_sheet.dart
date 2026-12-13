// SPDX-License-Identifier: Apache-2.0
/// The phone's Mailboxes sheet (Settings › Network & privacy › Mailboxes): the epic1 mailbox
/// list with where each comes from and how it answers, a field that filters it and adds a
/// mailbox after a test, a bin per row, and Reset to defaults once the list is edited. Health
/// is shown only: a failing mailbox stays listed.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../epic1.dart';
import '../errors.dart';
import '../l10n.dart';
import '../mailboxes.dart';
import '../models.dart' show WalletError, WalletErrorKind;
import '../providers.dart' show epic1Provider, networkChoiceProvider;
import '../relay_alias.dart' show mailboxName, relayName;
import '../relay_directory.dart' show RelayStatus, ServerIcon, relayStatusProvider;
import '../server_list.dart' show serverIconFor;
import '../settings.dart' show clockProvider;
import '../settings_file/host_settings.dart' show hostSettings;
import 'address_view.dart' show HostText;
import 'kit/kit_button.dart';
import 'kit/kit_headers.dart' show KitIconButton;
import 'kit/kit_help_sheet.dart' show showKitHelp;
import 'kit/kit_icons.dart';
import 'kit/kit_settings.dart' show KitTag;
import 'kit/kit_sheet.dart';
import 'kit/kit_tokens.dart';
import 'notices.dart';
import 'phone_sheet.dart';
import 'server_list_sheet.dart' show ServerTile;
import 'theme/tokens.dart';

/// The key of the sheet, for tests.
const Key mailboxesSheetKey = ValueKey('mailboxes-sheet');

/// The key of the field at the top, for tests.
const Key mailboxesFieldKey = ValueKey('mailboxes-field');

/// The key of the "Add {host}" row, for tests.
const Key mailboxesAddKey = ValueKey('mailboxes-add');

/// The key of the row that suggests adding [host], for tests.
Key mailboxesSuggestKey(String host) => ValueKey('mailboxes-suggest-${mailboxKey(host)}');

/// The key of the line that stands in for the rows when none match, for tests.
const Key mailboxesNoneKey = ValueKey('mailboxes-none');

/// The key of the test's progress block, for tests.
const Key mailboxesProbeKey = ValueKey('mailboxes-probe');

/// The key of "Add anyway" under a failed test, for tests.
const Key mailboxesAddAnywayKey = ValueKey('mailboxes-add-anyway');

/// The key of Cancel under a failed test, for tests.
const Key mailboxesProbeCancelKey = ValueKey('mailboxes-probe-cancel');

/// The key of Reset to defaults, for tests.
const Key mailboxesResetKey = ValueKey('mailboxes-reset');

/// The key of the red line under the field, for tests.
const Key mailboxesRefusalKey = ValueKey('mailboxes-refusal');

/// The key of [host]'s row, for tests.
Key mailboxesRowKey(String host) => ValueKey('mailboxes-row-${mailboxKey(host)}');

/// The key of [host]'s bin, for tests.
Key mailboxesRemoveKey(String host) => ValueKey('mailboxes-remove-${mailboxKey(host)}');

/// Opens the Mailboxes sheet over the current screen.
Future<void> showMailboxesSheet(BuildContext context) => showPhoneSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.85,
    minChildSize: 0.5,
    maxChildSize: 1,
    builder: (context, scroll) => MailboxesSheet(scrollController: scroll),
  ),
);

/// Opens the help on mailboxes: what they are and how the list works.
Future<void> showMailboxesHelp(BuildContext context) {
  final l = context.l10n;
  return showKitHelp(
    context,
    title: l.deskMbTitle,
    lines: [l.deskMbHelp1, l.deskMbHelp2, l.deskMbHelp3, l.deskMbHelp4, l.deskMbHelp5],
  );
}

/// The icon the status site holds for the mailbox at a host, or for its operator.
final _mailboxIconProvider = Provider.autoDispose.family<ServerIcon?, String>((ref, host) {
  final preset = ref.watch(networkChoiceProvider).value?.preset;
  if (preset == null) return null;
  final relays = ref.watch(relayStatusProvider(preset)).value ?? const <RelayStatus>[];
  final own = relays.where((r) => relayName(r.relay.label) == relayName(host)).firstOrNull;
  return serverIconFor(own?.icon, own?.operator, [for (final r in relays) (operator: r.operator, icon: r.icon)]);
});

class MailboxesSheet extends ConsumerStatefulWidget {
  const MailboxesSheet({super.key, this.scrollController});

  final ScrollController? scrollController;

  @override
  ConsumerState<MailboxesSheet> createState() => _MailboxesSheetState();
}

class _MailboxesSheetState extends ConsumerState<MailboxesSheet> {
  final _field = TextEditingController();
  MailboxRefusal? _refusal;

  /// The host under test, with its result once it came; null when no test shows.
  String? _testing;
  MailboxProbe? _probe;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // The list filters as the text changes; a new text drops the last refusal and test.
    _field.addListener(() {
      setState(() {
        _refusal = null;
        if (!_busy) {
          _testing = null;
          _probe = null;
        }
      });
    });
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  NoticeNotifier get _notices => ref.read(noticeProvider.notifier);

  void _refresh() {
    if (mounted) ref.read(mailboxListProvider.notifier).refresh();
  }

  Future<void> _add(List<Mailbox> list, {bool anyway = false}) async {
    final wallet = ref.read(epic1Provider);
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
      _notices.show(l.slAdded(mailboxName(host)), level: NoticeLevel.success);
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
      if (refusal == null) _notices.show(describeError(l, e), level: NoticeLevel.error);
    }
  }

  /// Tests and adds a suggested mailbox, as if it had been typed.
  void _addSuggested(List<Mailbox> list, String host) {
    _field.text = host;
    _add(list);
  }

  void _cancelTest() => setState(() {
    _testing = null;
    _probe = null;
  });

  Future<void> _remove(List<Mailbox> list, Mailbox m) async {
    final l = context.l10n;
    final wallet = ref.read(epic1Provider);
    if (wallet == null) return;
    if (list.length <= 1) {
      _notices.show(l.slKeepOne, level: NoticeLevel.warning);
      return;
    }
    if (removesLastDefault(list, m.host)) {
      final ok = await confirmRemoveLastDefault(context, m.host);
      if (ok != true || !mounted) return;
    }
    try {
      final before = await removeMailboxAndStore(wallet, m);
      _refresh();
      _notices.show(
        l.slRemoved(m.host),
        level: NoticeLevel.info,
        action: NoticeAction(l.slUndo, () async {
          await restoreMailboxEdit(wallet, before);
          _refresh();
        }),
      );
    } on WalletError catch (e) {
      if (!mounted) return;
      _notices.show(e.kind == WalletErrorKind.mailboxLast ? l.slKeepOne : describeError(l, e), level: NoticeLevel.warning);
    }
  }

  Future<void> _reset() async {
    final wallet = ref.read(epic1Provider);
    if (wallet == null) return;
    final l = context.l10n;
    await restoreMailboxEdit(wallet, const MailboxEdit());
    _refresh();
    _notices.show(l.slReset, level: NoticeLevel.success);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final list = ref.watch(mailboxListProvider);
    final now = ref.watch(clockProvider)();
    final canEdit = ref.watch(epic1Provider) != null;
    final q = _field.text.trim().toLowerCase();
    final shown = mailboxesMatching(list, q);
    final toAdd = q.isEmpty ? null : mailboxToAdd(list, _field.text);
    final suggested = canEdit && _testing == null ? (mailboxSuggestions(list, q)..remove(toAdd)) : const <String>[];
    final edited = mailboxesEdited(list, hostSettings.config.mailboxesShipped);
    final foot = MediaQuery.viewInsetsOf(context).bottom + MediaQuery.paddingOf(context).bottom;

    return Column(
      key: mailboxesSheetKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 4, 4),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(l.deskMbTitle, style: KitType.sheetTitle.copyWith(color: t.text)),
                ),
              ),
              KitIconButton(icon: KitIcons.info, label: l.deskMbHelpSem, bare: true, onPressed: () => showMailboxesHelp(context)),
              KitIconButton(icon: KitIcons.close, label: l.commonClose, bare: true, onPressed: () => Navigator.of(context).maybePop()),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: MailboxField(
            key: mailboxesFieldKey,
            controller: _field,
            label: l.deskMbFieldLabel,
            enabled: !_busy,
            refusal: _refusal,
            onSubmitted: (_) {
              if (toAdd != null || (q.isNotEmpty && shown.isEmpty)) _add(list);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Text(l.deskMbReadsAll, style: KitType.rowSub.copyWith(color: t.dim)),
        ),
        Expanded(
          child: ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              if (canEdit && _testing == null && toAdd != null)
                _AddRow(key: mailboxesAddKey, host: toAdd, onTap: () => _add(list)),
              if (_testing != null) ...[
                MailboxProbeBlock(
                  key: mailboxesProbeKey,
                  host: _testing!,
                  probe: _probe,
                  busy: _busy,
                  anywayLabel: l.deskMbAddAnyway,
                  anywayKey: mailboxesAddAnywayKey,
                  cancelKey: mailboxesProbeCancelKey,
                  onCancel: _cancelTest,
                  onAnyway: () => _add(list, anyway: true),
                ),
                const SizedBox(height: 8),
              ],
              for (final m in shown)
                MailboxRow(
                  key: mailboxesRowKey(m.host),
                  mailbox: m,
                  icon: ref.watch(_mailboxIconProvider(m.host)),
                  now: now,
                  last: list.length <= 1,
                  removeKey: mailboxesRemoveKey(m.host),
                  onRemove: canEdit ? () => _remove(list, m) : null,
                ),
              for (final host in suggested)
                _AddRow(key: mailboxesSuggestKey(host), host: host, onTap: () => _addSuggested(list, host)),
              if (shown.isEmpty && toAdd == null && suggested.isEmpty && _testing == null && _refusal == null)
                Padding(
                  key: mailboxesNoneKey,
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(mailboxNoneText(l, _field.text), style: KitType.body.copyWith(color: t.dim)),
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: Text(l.deskMbCount(shown.length), style: KitType.rowSub.copyWith(color: t.dim))),
                  if (edited && canEdit)
                    KitButton(
                      key: mailboxesResetKey,
                      label: l.slResetDefaults,
                      kind: KitButtonKind.ghost,
                      small: true,
                      expand: false,
                      onPressed: _busy ? null : _reset,
                    ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: foot),
      ],
    );
  }
}

/// Asks before the last default mailbox goes while added ones remain; true to remove.
Future<bool?> confirmRemoveLastDefault(BuildContext context, String host) {
  final l = context.l10n;
  return showKitSheet<bool>(
    context: context,
    builder: (sheet) => KitSheet(
      title: l.deskMbLastDefaultTitle,
      primaryLabel: l.deskSlRemoveHost(host),
      primaryKind: KitButtonKind.danger,
      onPrimary: () => Navigator.of(sheet).pop(true),
      secondaryLabel: l.commonCancel,
      onSecondary: () => Navigator.of(sheet).pop(false),
      child: Text(l.deskMbLastDefaultText, style: KitType.body.copyWith(color: sheet.tokens.dim)),
    ),
  );
}

/// The mailbox field: a host, filtered as typed, with a clear button and the red line of a
/// refusal under it. The text stays after a refusal.
class MailboxField extends StatelessWidget {
  const MailboxField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.helper,
    this.refusal,
    this.enabled = true,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? helper;
  final MailboxRefusal? refusal;
  final bool enabled;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    OutlineInputBorder border(Color c) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(Kit.rField), borderSide: BorderSide(color: c));
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => TextField(
        controller: controller,
        enabled: enabled,
        keyboardType: TextInputType.url,
        autocorrect: false,
        enableSuggestions: false,
        textInputAction: TextInputAction.done,
        style: KitType.body.copyWith(fontFamily: t.monoFamily, color: t.text),
        cursorColor: t.accent,
        onSubmitted: onSubmitted,
        decoration: InputDecoration(
          labelText: label,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          hintText: hint ?? l.slFieldHint,
          hintMaxLines: 1,
          helperText: helper,
          helperMaxLines: 3,
          helperStyle: KitType.rowSub.copyWith(color: t.dim),
          error: refusal == null
              ? null
              : Text(mailboxRefusalText(l, refusal!), key: mailboxesRefusalKey, style: KitType.rowSub.copyWith(color: t.risk)),
          labelStyle: KitType.body.copyWith(color: t.dim),
          hintStyle: KitType.body.copyWith(color: t.faint),
          filled: true,
          fillColor: t.fill,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: border(Colors.transparent),
          enabledBorder: border(Colors.transparent),
          focusedBorder: border(t.accent),
          errorBorder: border(t.risk),
          focusedErrorBorder: border(t.risk),
          suffixIcon: controller.text.isEmpty || !enabled
              ? null
              : IconButton(
                  tooltip: l.slClear,
                  icon: const Icon(KitIcons.close, size: 20),
                  onPressed: controller.clear,
                ),
        ),
      ),
    );
  }
}

/// A mailbox of the list: its tile and dot, the host with Default or Added by you, its state
/// in the state's colour, who runs it and when it last answered, and a bin. The bin of the last
/// mailbox shows dim; a press says one must stay.
class MailboxRow extends StatelessWidget {
  const MailboxRow({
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
    final t = context.tokens;
    final m = mailbox;
    final shipped = m.origin == MailboxOrigin.shipped;
    final stateColor = switch (m.state) {
      MailboxState.ok => t.ok,
      MailboxState.noPush || MailboxState.noMux => t.warn,
      MailboxState.down => t.risk,
      MailboxState.connecting => t.info,
    };
    final state = mailboxStateText(l, m);
    final seen = mailboxSeenText(l, m, now);
    final tag = shipped ? l.serverDefault : l.slAddedByYou;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.group,
          border: Border.all(color: t.hair),
          borderRadius: BorderRadius.circular(Kit.rGroup),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: ServerTile(
                    operator: mailboxOperator(m),
                    host: m.host,
                    icon: icon,
                    state: mailboxTileState(m.state),
                    pulse: m.state == MailboxState.connecting,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MergeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // The tag goes under a host that needs the line.
                          Wrap(
                            spacing: 8,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [HostText(m.host, style: KitType.rowSub.copyWith(color: t.text)), KitTag(tag)],
                          ),
                          const SizedBox(height: 2),
                          Text(state, style: KitType.rowSub.copyWith(color: stateColor)),
                          Text(seen, style: KitType.rowSub.copyWith(color: t.dim)),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  key: removeKey,
                  tooltip: l.deskSlRemoveHost(m.host),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  icon: Icon(KitIcons.delete, color: last || onRemove == null ? t.dim.withValues(alpha: 0.4) : t.dim),
                  onPressed: onRemove,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The test of a mailbox: "Testing {host}…" and its three steps, each running, then its
/// result. A failed test keeps the results, says why it is not added, and offers Cancel and
/// [anywayLabel] ("Add anyway", "Add anyway and pay").
class MailboxProbeBlock extends StatelessWidget {
  const MailboxProbeBlock({
    super.key,
    required this.host,
    required this.probe,
    required this.busy,
    required this.anywayLabel,
    required this.onCancel,
    required this.onAnyway,
    this.anywayKey,
    this.cancelKey,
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
  final Key? cancelKey;

  /// Cancel and [anywayLabel] under a failed test; off where the sheet's own buttons act.
  final bool buttons;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final failed = probe != null && !probe!.passed;
    final lines = mailboxProbeLines(l, busy && !failed ? null : probe);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: t.group,
        border: Border.all(color: failed ? t.risk.withValues(alpha: 0.5) : t.hair),
        borderRadius: BorderRadius.circular(Kit.rGroup),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              failed ? l.deskMbProbeFailedTitle(host) : l.deskSlTesting(host),
              style: KitType.body.copyWith(color: t.text, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: 18,
                    child: line.running
                        ? Padding(
                            padding: const EdgeInsets.all(2),
                            child: CircularProgressIndicator(strokeWidth: 2, color: t.info),
                          )
                        : Icon(
                            line.ok == true ? KitIcons.check : (line.ok == false ? KitIcons.close : KitIcons.info),
                            size: 18,
                            color: line.ok == true ? t.ok : (line.ok == false ? t.risk : t.faint),
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      line.result == null ? line.step : l.deskMbProbeLine(line.step, line.result!),
                      style: KitType.rowSub.copyWith(color: t.dim),
                    ),
                  ),
                ],
              ),
            ),
          if (failed) ...[
            const SizedBox(height: 8),
            Text(l.deskMbProbeFailedText, style: KitType.rowSub.copyWith(color: t.dim)),
            if (buttons) ...[
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  KitButton(
                    key: cancelKey,
                    label: l.commonCancel,
                    kind: KitButtonKind.ghost,
                    small: true,
                    expand: false,
                    onPressed: busy ? null : onCancel,
                  ),
                  KitButton(
                    key: anywayKey,
                    label: anywayLabel,
                    small: true,
                    expand: false,
                    busy: busy,
                    onPressed: busy ? null : onAnyway,
                  ),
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
class _AddRow extends StatelessWidget {
  const _AddRow({super.key, required this.host, required this.onTap});

  final String host;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        label: l.slAddRow(host),
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(Kit.rGroup),
            child: Ink(
              decoration: BoxDecoration(
                border: Border.all(color: t.hair2),
                borderRadius: BorderRadius.circular(Kit.rGroup),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Icon(KitIcons.add, size: 20, color: t.accent),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l.slAddRow(host), style: KitType.body.copyWith(color: t.text))),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
