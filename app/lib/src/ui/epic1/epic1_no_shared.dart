// SPDX-License-Identifier: Apache-2.0
/// "No shared mailbox", over Send's Review: the pay call failed at once because this wallet's
/// list holds no default mailbox. Nothing was sent. The sheet adds the recipient's mailbox
/// after the test of Settings › Mailboxes and returns it; Send then pays again. Cancel goes
/// back to Review with the amount and the message kept.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../epic1.dart';
import '../../errors.dart';
import '../../l10n.dart';
import '../../mailboxes.dart';
import '../../providers.dart' show epic1Provider;
import '../../relay_alias.dart' show mailboxName;
import '../common.dart' show BusyButton;
import '../kit/kit_button.dart';
import '../kit/kit_group.dart';
import '../kit/kit_row.dart';
import '../kit/kit_sheet.dart';
import '../kit/kit_tokens.dart';
import '../mailboxes_sheet.dart' show MailboxField, MailboxProbeBlock;
import '../theme/tokens.dart';

/// Keys for tests.
const Key epic1NoSharedSheetKey = ValueKey('epic1-no-shared');
const Key epic1NoSharedFieldKey = ValueKey('epic1-no-shared-field');
const Key epic1NoSharedAddPayKey = ValueKey('epic1-no-shared-add-pay');
const Key epic1NoSharedAnywayKey = ValueKey('epic1-no-shared-anyway');
const Key epic1NoSharedCancelKey = ValueKey('epic1-no-shared-cancel');

/// The key of the default mailbox [host]'s row, for tests.
Key epic1NoSharedDefaultKey(String host) => ValueKey('epic1-no-shared-default-${mailboxKey(host)}');

/// Opens the step; the host added, or null when it was left.
Future<String?> showNoSharedMailboxSheet(BuildContext context, {required List<String> shipped}) => showKitSheet<String>(
  context: context,
  builder: (_) => NoSharedMailboxSheet(shipped: shipped),
);

class NoSharedMailboxSheet extends ConsumerStatefulWidget {
  const NoSharedMailboxSheet({super.key, required this.shipped});

  /// The default mailboxes, offered as rows that fill the field.
  final List<String> shipped;

  @override
  ConsumerState<NoSharedMailboxSheet> createState() => _NoSharedMailboxSheetState();
}

class _NoSharedMailboxSheetState extends ConsumerState<NoSharedMailboxSheet> {
  final _field = TextEditingController();
  MailboxRefusal? _refusal;
  String? _testing;
  MailboxProbe? _probe;
  bool _busy = false;

  /// An error that is not one of the red lines, under the field.
  String? _error;

  @override
  void initState() {
    super.initState();
    // A new text drops the last refusal and the last test.
    _field.addListener(() {
      if (_busy) return;
      setState(() {
        _refusal = null;
        _error = null;
        _testing = null;
        _probe = null;
      });
    });
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  Future<void> _add({bool anyway = false}) async {
    final wallet = ref.read(epic1Provider);
    final count = wallet == null ? 0 : wallet.mailboxes().length;
    final check = checkTypedMailbox(_field.text, count);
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
    try {
      await addMailboxAndStore(wallet, host, anyway: anyway);
      if (mounted) Navigator.of(context).pop(host);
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
        _error = refusal == null ? describeError(context.l10n, e) : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final failed = _probe != null && !_probe!.passed;
    final typed = checkTypedMailbox(_field.text, 0).host != null;
    final testing = _testing;
    return KitSheet(
      key: epic1NoSharedSheetKey,
      title: l.deskNsmTitle,
      primary: BusyButton(
        key: epic1NoSharedAddPayKey,
        kit: true,
        label: failed ? l.deskNsmAddAnywayAndPay : l.deskNsmAddAndPay,
        busy: _busy,
        busyLabel: testing == null ? null : l.deskSlTesting(testing),
        onPressed: !typed || _busy ? null : () => _add(anyway: failed),
      ),
      secondary: KitButton(
        key: epic1NoSharedCancelKey,
        label: l.commonCancel,
        kind: KitButtonKind.ghost,
        onPressed: _busy ? null : () => Navigator.of(context).pop(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Text(l.deskNsmBody, style: KitType.body.copyWith(color: t.dim)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
            child: MailboxField(
              key: epic1NoSharedFieldKey,
              controller: _field,
              label: l.deskNsmFieldLabel,
              hint: l.deskNsmFieldHint,
              helper: l.deskNsmFieldHelp,
              refusal: _refusal,
              enabled: !_busy,
              onSubmitted: (_) {
                if (typed && !_busy) _add(anyway: failed);
              },
            ),
          ),
          if (testing != null && failed)
            Padding(
              padding: const EdgeInsets.fromLTRB(Kit.gutter, 12, Kit.gutter, 0),
              // The sheet's own buttons act on a failed test: "Add anyway and pay", Cancel.
              child: MailboxProbeBlock(
                host: testing,
                probe: _probe,
                busy: _busy,
                anywayLabel: l.deskNsmAddAnywayAndPay,
                anywayKey: epic1NoSharedAnywayKey,
                buttons: false,
                onCancel: () => setState(() {
                  _testing = null;
                  _probe = null;
                }),
                onAnyway: () => _add(anyway: true),
              ),
            ),
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Semantics(liveRegion: true, child: Text(error, style: KitType.rowSub.copyWith(color: t.risk))),
            ),
          if (widget.shipped.isNotEmpty) ...[
            KitGroupLabel(l.deskNsmDefaults),
            KitGroup(
              onSheet: true,
              children: [
                for (final host in widget.shipped)
                  KitRow(
                    key: epic1NoSharedDefaultKey(host),
                    title: mailboxName(host),
                    enabled: !_busy,
                    onTap: _busy
                        ? null
                        : () {
                            final name = mailboxName(host);
                            _field.text = name;
                            _field.selection = TextSelection.collapsed(offset: name.length);
                          },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
