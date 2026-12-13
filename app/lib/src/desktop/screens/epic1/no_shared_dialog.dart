// SPDX-License-Identifier: Apache-2.0
/// "No shared mailbox" on the desktop, over the Review dialog: the pay call failed at once
/// because this wallet's list holds no default mailbox. Nothing was sent. The dialog adds the
/// recipient's mailbox after the test of Settings › Mailboxes and returns it; Send then pays
/// again. Cancel goes back with the amount and the message kept. The phone's is
/// `ui/epic1/epic1_no_shared.dart`.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../epic1.dart';
import '../../../mailboxes.dart';
import '../../../relay_alias.dart' show mailboxName;
import '../../data/desk_errors.dart' show deskErrorText;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import '../settings/settings_mailboxes.dart' show DeskMailboxProbe, DeskRefusalLine;

/// Keys for tests.
const Key deskNoSharedKey = ValueKey('e1-no-shared');
const Key deskNoSharedInputKey = ValueKey('e1-no-shared-input');
const Key deskNoSharedAddPayKey = ValueKey('e1-no-shared-add-pay');
const Key deskNoSharedCancelKey = ValueKey('e1-no-shared-cancel');

/// The key of the default mailbox [host]'s row, for tests.
Key deskNoSharedDefaultKey(String host) => ValueKey('e1-no-shared-default-${mailboxKey(host)}');

/// Opens the step for [wallet]; the host added, or null when it was left.
Future<String?> showDeskNoSharedMailbox(BuildContext context, {required Epic1Wallet wallet, required List<String> shipped}) =>
    showEDialog<String>(context, builder: (_) => DeskNoSharedMailbox(wallet: wallet, shipped: shipped));

class DeskNoSharedMailbox extends ConsumerStatefulWidget {
  const DeskNoSharedMailbox({super.key, required this.wallet, required this.shipped});

  final Epic1Wallet wallet;

  /// The default mailboxes, offered as rows that fill the field.
  final List<String> shipped;

  @override
  ConsumerState<DeskNoSharedMailbox> createState() => _DeskNoSharedMailboxState();
}

class _DeskNoSharedMailboxState extends ConsumerState<DeskNoSharedMailbox> {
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
    final wallet = widget.wallet;
    final check = checkTypedMailbox(_field.text, wallet.mailboxes().length);
    if (check.refusal != null) {
      setState(() => _refusal = check.refusal);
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
        _error = refusal == null ? deskErrorText(e, context.l10n) : null;
      });
    }
  }

  void _fill(String host) {
    _field.text = host;
    _field.selection = TextSelection.collapsed(offset: host.length);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final failed = _probe != null && !_probe!.passed;
    final typed = checkTypedMailbox(_field.text, 0).host != null;
    final testing = _testing;
    return EDialog(
      key: deskNoSharedKey,
      title: l.deskNsmTitle,
      description: l.deskNsmBody,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.deskNsmFieldLabel, style: ts.small.copyWith(color: c.dim)),
          SizedBox(height: Sp.x1p5),
          EInput(
            key: deskNoSharedInputKey,
            controller: _field,
            hint: l.deskNsmFieldHint,
            mono: true,
            autofocus: true,
            invalid: _refusal != null,
            enabled: !_busy,
            semanticLabel: l.deskNsmFieldLabel,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (typed && !_busy) _add(anyway: failed);
            },
          ),
          SizedBox(height: Sp.x1p5),
          if (_refusal case final refusal?)
            DeskRefusalLine(mailboxRefusalText(l, refusal))
          else if (_error case final error?)
            DeskRefusalLine(error)
          else
            Text(l.deskNsmFieldHelp, style: ts.caption.copyWith(color: c.dim)),
          if (testing != null && failed) ...[
            SizedBox(height: Sp.x3),
            // The dialog's own buttons act on a failed test: "Add anyway and pay", Cancel.
            DeskMailboxProbe(
              host: testing,
              probe: _probe,
              busy: _busy,
              anywayLabel: l.deskNsmAddAnywayAndPay,
              buttons: false,
              onCancel: () => setState(() {
                _testing = null;
                _probe = null;
              }),
              onAnyway: () => _add(anyway: true),
            ),
          ],
          if (widget.shipped.isNotEmpty) ...[
            SizedBox(height: Sp.x4),
            Text(l.deskNsmDefaults, style: ts.small.copyWith(color: c.dim)),
            SizedBox(height: Sp.x1p5),
            for (final host in widget.shipped)
              _DefaultRow(key: deskNoSharedDefaultKey(host), host: mailboxName(host), onTap: _busy ? null : () => _fill(mailboxName(host))),
          ],
        ],
      ),
      actions: [
        EButton(key: deskNoSharedCancelKey, label: l.commonCancel, onPressed: _busy ? null : () => Navigator.of(context).pop()),
        EButton.primary(
          key: deskNoSharedAddPayKey,
          label: _busy && testing != null ? l.deskSlTesting(testing) : (failed ? l.deskNsmAddAnywayAndPay : l.deskNsmAddAndPay),
          busy: _busy,
          onPressed: !typed || _busy ? null : () => _add(anyway: failed),
        ),
      ],
    );
  }
}

/// A default mailbox: its host; a press writes it into the field.
class _DefaultRow extends StatelessWidget {
  const _DefaultRow({super.key, required this.host, required this.onTap});

  final String host;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    return Padding(
      padding: EdgeInsets.only(bottom: Sp.x1),
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: host,
        excludeSemantics: true,
        child: EInkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Rad.sm),
          focusColor: c.s3,
          hoverColor: c.s3,
          child: Container(
            constraints: BoxConstraints(minHeight: 44.u),
            padding: EdgeInsets.symmetric(horizontal: Sp.x3),
            alignment: AlignmentDirectional.centerStart,
            decoration: BoxDecoration(border: Border.all(color: c.line), borderRadius: BorderRadius.circular(Rad.sm)),
            child: Text(
              host,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ts.mono(color: onTap == null ? c.faint : c.text),
            ),
          ),
        ),
      ),
    );
  }
}
