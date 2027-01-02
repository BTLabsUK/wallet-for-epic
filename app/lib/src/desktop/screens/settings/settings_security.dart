// SPDX-License-Identifier: Apache-2.0
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n.dart' show autoLockLabel;
import '../../../settings.dart' show autoLockChoices;
import '../../desk_l10n.dart';
import '../../../secret_store.dart' show BiometricCancelled;
import '../../data/desk_biometrics.dart';
import '../../data/desk_errors.dart' show deskErrorText;
import '../../widgets/biometric_button.dart' show biometricHint;
import '../../widgets/kit.dart';
import '../onboarding/unlock_screen.dart' show rememberWho;
import '../signin/sites_dialog.dart' show showDeskSignInSites;
import 'dialogs.dart';
import 'setting_ids.dart';
import 'settings_frame.dart';

/// States of the page for the tour's shots.
enum SecurityShot { autoLockOpen }

/// The button that opens Recovery phrase from Security.
const settingsPhraseOpenKey = ValueKey('settings-phrase-open');
const settingsSitesOpenKey = ValueKey('settings-sites-open');

/// Settings › Security, in the phone's order: the recovery phrase (its own page), auto-lock,
/// the password and this computer's Remember. Delete wallet is under Wallet › Remove.
class SettingsSecurityScreen extends ConsumerStatefulWidget {
  const SettingsSecurityScreen({super.key, this.arg});

  final Object? arg;

  @override
  ConsumerState<SettingsSecurityScreen> createState() => _SettingsSecurityScreenState();
}

class _SettingsSecurityScreenState extends ConsumerState<SettingsSecurityScreen> {
  /// Whether this wallet opens at start without its password (Unlock's Remember).
  bool _remembered = false;

  @override
  void initState() {
    super.initState();
    _readRemembered();
  }

  /// The open wallet's list id; empty in the mock, which answers for its selected wallet.
  String get _walletId => ref.read(deskProvider).account?.id ?? '';

  Future<void> _readRemembered() async {
    try {
      final r = await ref.read(deskApiProvider).isRemembered(_walletId);
      if (mounted) setState(() => _remembered = r);
    } on Object {
      // Unknown: the row stays hidden.
    }
  }

  Future<void> _forget() async {
    final l = context.l10n;
    try {
      await ref.read(deskApiProvider).forgetRemembered(_walletId);
    } on Object catch (e) {
      if (mounted) showEToast(context, l.deskSetAcctNotForgotten, text: deskErrorText(e, l), tone: ETone.risk);
      return;
    }
    if (!mounted) return;
    setState(() => _remembered = false);
    showEToast(context, l.deskSetAcctForgotten, text: l.deskSetAcctForgottenText, tone: ETone.ok);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final nav = ref.read(deskNavProvider.notifier);
    return SettingsFrame(
      route: DeskRoute.settingsSecurity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ESetGroup(
            rows: [
              ESetRow(
                anchor: SetId.phraseGo,
                title: l.deskSetFramePhrase,
                hint: l.deskSetPhraseIntro,
                control: ERowControl(
                  child: EButton(
                    key: settingsPhraseOpenKey,
                    label: l.commonOpen,
                    icon: EIcons.key,
                    size: EBtnSize.sm,
                    onPressed: () => nav.go(DeskRoute.settingsPhrase),
                  ),
                ),
              ),
              _AutoLockRow(open: widget.arg == SecurityShot.autoLockOpen),
              if (!deskNoLock && ref.watch(deskProvider.select((d) => d.account != null))) const _PayPasswordRow(),
              if (!deskNoLock) ESetRow(
                anchor: SetId.password,
                title: l.deskSetDlgPassword,
                hint: l.deskSetAcctPasswordHint,
                control: ERowControl(child: EButton(label: l.deskSetAcctChangePassword, size: EBtnSize.sm, icon: EIcons.lock, onPressed: () => showChangePasswordDialog(context))),
              ),
              if (!deskNoLock && ref.watch(deskProvider.select((d) => d.account != null))) const _BiometricRow(),
              if (_remembered)
                ESetRow(
                  anchor: SetId.remembered,
                  title: l.deskSetAcctRemembered,
                  hint: l.deskSetAcctRememberedHint(rememberWho(l)),
                  control: ERowControl(child: EButton(label: l.deskSetAcctForget, icon: EIcons.lock, size: EBtnSize.sm, onPressed: _forget)),
                ),
              // The sites this wallet has signed in to.
              if (ref.watch(deskProvider.select((d) => d.account != null)))
                ESetRow(
                  anchor: SetId.sites,
                  title: l.deskSignInSites,
                  hint: l.deskSignInSitesLead,
                  control: ERowControl(
                    child: EButton(
                      key: settingsSitesOpenKey,
                      label: l.deskSignInSitesView,
                      icon: EIcons.web,
                      size: EBtnSize.sm,
                      onPressed: () => showDeskSignInSites(context),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Auto-lock: after how many minutes without a key or the mouse (the phone's choices), or
/// Never (testers looked for an Off in the list; a separate switch was missed). Never keeps the
/// minutes, so choosing a time again needs no second step. Lock wallet works either way.
class _AutoLockRow extends ConsumerWidget {
  const _AutoLockRow({this.open = false});

  /// The list opens with the page (the tour's shot).
  final bool open;

  /// The list's value for Never; the minutes are all positive.
  static const _never = -1;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(deskProvider.select((d) => d.settings));
    void save(DeskSettings next) => ref.read(deskProvider.notifier).saveSettings(next);
    return ESetRow(
      anchor: SetId.autolock,
      title: l.settingsAutoLock,
      hint: l.deskSetAcctAutoLockHint,
      control: ERowControl(
        child: ESelect<int>(
          key: const ValueKey('auto-lock-minutes'),
          size: EBtnSize.sm,
          semanticLabel: l.settingsAutoLock,
          value: s.autoLockOn ? s.autoLockMinutes : _never,
          openInitially: open,
          items: [
            for (final m in autoLockChoices) ESelectItem(m, autoLockLabel(l, m)),
            ESelectItem(_never, autoLockLabel(l, null)),
          ],
          onChanged: (m) => save(
            m == _never ? s.copyWith(autoLockOn: false) : s.copyWith(autoLockOn: true, autoLockMinutes: m),
          ),
        ),
      ),
    );
  }
}

/// Ask for password on payments, this wallet only. On by default. Off, Send, the Epic 1.0 review,
/// in person, checkout and invoice or request payment skip the password field while the wallet is
/// unlocked; their review or approve step stays. Unlock, the recovery phrase, Change password,
/// exports and Remove wallet still ask. Turning it off warns and asks the password once; turning
/// it back on asks nothing.
class _PayPasswordRow extends ConsumerWidget {
  const _PayPasswordRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final asks = ref.watch(deskProvider.select((d) => d.settings.askPayPassword));
    Future<void> changed(bool ask) async {
      if (!ask && await showEDialog<bool>(context, builder: (_) => const _PasswordDialog.payOff()) != true) return;
      final n = ref.read(deskProvider.notifier);
      await n.saveSettings(ref.read(deskProvider).settings.copyWith(askPayPassword: ask));
    }

    return ESetRow(
      anchor: SetId.payPassword,
      title: l.deskSetAcctPayPassword,
      hint: l.deskSetAcctPayPasswordHint,
      control: ERowControl(child: ESwitch(value: asks, semanticLabel: l.deskSetAcctPayPassword, onChanged: changed)),
    );
  }
}

/// Touch ID or Windows Hello for this wallet (`desk_biometrics.dart`): off by default. Turning it
/// on asks the password and the system's check once; turning it off asks nothing. Hidden where
/// the computer has none set up.
class _BiometricRow extends ConsumerWidget {
  const _BiometricRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final id = ref.watch(deskProvider.select((d) => d.account?.id ?? ''));
    final state = ref.watch(deskBiometricProvider(id)).value;
    final kind = state?.kind;
    if (kind == null) return const SizedBox.shrink();
    Future<void> changed(bool on) async {
      if (on) {
        await showEDialog<bool>(context, builder: (_) => _PasswordDialog.biometric(id: id, kind: kind));
      } else {
        await ref.read(deskBiometricsProvider).forget(id);
      }
      ref.invalidate(deskBiometricProvider(id));
    }

    return ESetRow(
      anchor: SetId.biometrics,
      title: l.deskBioUse(kind.label(l)),
      hint: biometricHint(l, kind),
      control: ERowControl(child: ESwitch(value: state!.on, semanticLabel: l.deskBioUse(kind.label(l)), onChanged: changed)),
    );
  }
}

/// Asks the wallet's password once; true when it was right and the change is made. Without
/// [kind], the warning before payments stop asking: anyone at the unlocked computer can send.
/// With it, Touch ID or Windows Hello is turned on for the wallet [id].
class _PasswordDialog extends ConsumerStatefulWidget {
  const _PasswordDialog.payOff() : id = '', kind = null;
  const _PasswordDialog.biometric({required this.id, required DeskBiometricKind this.kind});

  final String id;
  final DeskBiometricKind? kind;

  @override
  ConsumerState<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends ConsumerState<_PasswordDialog> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_busy) return;
    final l = context.l10n;
    if (_password.text.isEmpty) {
      setState(() => _error = l.deskInvPayerEnterPassword);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    bool ok;
    try {
      ok = await ref.read(deskApiProvider).checkPassword(_password.text);
      if (ok && widget.kind != null) {
        await ref.read(deskBiometricsProvider).turnOn(widget.id, _password.text, reason: l.deskBioReasonTurnOn);
      }
    } on BiometricCancelled {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l.deskBioNotConfirmed(widget.kind!.label(l));
      });
      return;
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = deskErrorText(e, l);
      });
      return;
    }
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _error = l.deskSetDlgPwWrong;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final kind = widget.kind;
    return PopScope(
      canPop: !_busy,
      child: EDialog(
        title: kind == null ? l.deskSetAcctPayOffTitle : l.deskBioTurnOn(kind.label(l)),
        description: kind == null ? l.deskSetAcctPayOffBody : biometricHint(l, kind),
        icon: kind == null ? EIcons.alert : EIcons.biometric,
        tone: kind == null ? ETone.warn : ETone.gold,
        dismissible: !_busy,
        body: EForm(
          onSubmit: _busy ? null : _confirm,
          child: EField(
            label: l.deskInvPayerPassword,
            error: _error,
            reserveError: true,
            child: EPasswordInput(
              controller: _password,
              autofocus: true,
              invalid: _error != null,
              semanticLabel: l.deskInvPayerPassword,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
          ),
        ),
        actions: [
          EButton(label: kind == null ? l.deskSetAcctPayOffKeep : l.commonCancel, tabStop: false, onPressed: _busy ? null : () => Navigator.of(context).pop(false)),
          if (kind == null)
            EButton(kind: EBtnKind.danger, label: l.deskSetAcctPayOffConfirm, busy: _busy, onPressed: _confirm)
          else
            EButton.primary(label: l.deskBioTurnOn(kind.label(l)), busy: _busy, onPressed: _confirm),
        ],
      ),
    );
  }
}
