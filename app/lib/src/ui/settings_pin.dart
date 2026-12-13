// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors.dart';
import '../l10n.dart';
import '../password_estimate.dart';
import '../password_lists.dart';
import '../providers.dart';
import '../vault.dart';
import 'centered_body.dart';
import 'common.dart';
import 'info_hint.dart';
import 'pin.dart';
import 'theme/brand.dart';
import 'pay_arrival.dart' show HoldsArrivals;

/// Asks for the current PIN, then a new one twice. Pops true when the PIN changed. With
/// [passphrase], the new one is a passphrase ([isValidPassphrase]) that replaces the PIN.
class ChangePinScreen extends ConsumerStatefulWidget {
  const ChangePinScreen({super.key, this.passphrase = false});

  final bool passphrase;

  @override
  ConsumerState<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends ConsumerState<ChangePinScreen> with HoldsArrivals<ChangePinScreen> {
  final _current = TextEditingController();
  String _digits = '';
  String? _currentPin;
  String? _pinError;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _current.clear();
    _digits = '';
    _currentPin = null;
    _current.dispose();
    super.dispose();
  }

  /// Checks the current PIN or passphrase. Answers null when it is the right one (kept for
  /// the change), else the sentence shown ([_pinError] or [_error]).
  Future<String?> _checkCurrent(String pin) async {
    final config = ref.read(walletConfigProvider);
    final session = ref.read(sessionProvider);
    if (config == null || session == null || _busy) return '';
    setState(() {
      _busy = true;
      _pinError = null;
      _error = null;
    });
    try {
      // Checked first so a wrong PIN is caught before choosing a new one; LEPIC counts it like
      // any other wrong PIN.
      await ref.read(vaultProvider).checkPin(session, config, pin);
      if (mounted) setState(() => _currentPin = pin);
      return null;
    } on PinRejected catch (rejection) {
      if (!mounted) return '';
      final sentence = describePinRejection(context.l10n, rejection);
      setState(() => _pinError = sentence);
      return sentence;
    } catch (error) {
      if (!mounted) return '';
      final sentence = describeError(context.l10n, error);
      setState(() => _error = sentence);
      return sentence;
    } finally {
      _current.clear();
      if (mounted) {
        setState(() {
          _busy = false;
          _digits = '';
        });
      }
    }
  }

  /// Saves the new PIN or passphrase and closes the screen. Answers null then, else the
  /// sentence shown; the current one is asked again.
  Future<String?> _change(String newPin) async {
    final config = ref.read(walletConfigProvider);
    final session = ref.read(sessionProvider);
    final currentPin = _currentPin;
    if (config == null || session == null || currentPin == null) return '';
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final biometricsKept = await ref
          .read(vaultProvider)
          .changePin(
            session,
            config,
            currentPin: currentPin,
            newPin: newPin,
          );
      ref.invalidate(usesPassphraseProvider);
      if (!mounted) return null;
      final l = context.l10n;
      ref
          .read(noticeProvider.notifier)
          .show(
            widget.passphrase
                ? (biometricsKept ? l.passphraseSet : l.passphraseSetBiometricsOff)
                : biometricsKept
                ? l.settingsPinChanged
                : l.settingsPinChangedBiometricsOff,
            level: biometricsKept ? NoticeLevel.success : NoticeLevel.warning,
          );
      Navigator.pop(context, true);
      return null;
    } on PinRejected catch (rejection) {
      if (!mounted) return '';
      final sentence = describePinRejection(context.l10n, rejection);
      setState(() {
        _currentPin = null;
        _pinError = sentence;
      });
      return sentence;
    } catch (error) {
      if (!mounted) return '';
      final sentence = describeError(context.l10n, error);
      setState(() {
        _currentPin = null;
        _error = sentence;
      });
      return sentence;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The pad's frame under the app bar: the safe area, at most 600 wide.
  Widget _padBody(Widget pad) => SafeArea(
    top: false,
    child: Center(
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: pad),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final usesPassphrase = ref.watch(usesPassphraseProvider).value ?? false;
    final appBar = AppBar(
      title: Text(
        !widget.passphrase
            ? l.settingsPinTitle
            : usesPassphrase
            ? l.settingsChangePassphrase
            : l.passphraseSetTitle,
      ),
    );
    // A PIN is typed on the pad ([PinPad]), a passphrase in a field. A PIN changed for a PIN
    // is one pad for the current PIN, the new one and its repeat: nothing moves between them.
    if (!widget.passphrase && !usesPassphrase) {
      return SlotScaffold(
        appBar: appBar,
        body: _padBody(
          PinSetupView(
            askBiometrics: false,
            currentTitle: l.settingsPinEnterCurrent,
            checkCurrent: _checkCurrent,
            chooseTitle: l.settingsPinChooseNew(pinLength),
            save: _change,
          ),
        ),
      );
    }
    // A passphrase changed for a PIN: the new PIN on the pad, once the passphrase is checked.
    if (!widget.passphrase && _currentPin != null) {
      return SlotScaffold(
        appBar: appBar,
        body: _padBody(PinSetupView(askBiometrics: false, chooseTitle: l.settingsPinChooseNew(pinLength), save: _change)),
      );
    }
    // A PIN changed for a passphrase: the current PIN on the pad.
    if (!usesPassphrase && _currentPin == null) {
      return SlotScaffold(
        appBar: appBar,
        body: _padBody(
          PinPad(
            title: l.settingsPinEnterCurrent,
            digits: _digits,
            enabled: !_busy,
            message: _pinError ?? _error,
            messageChild: _busy ? const PinCheckBar() : null,
            onChanged: (v) => setState(() {
              _digits = v;
              // A new try clears the last answer.
              if (v.isNotEmpty) {
                _pinError = null;
                _error = null;
              }
            }),
            onCompleted: _checkCurrent,
          ),
        ),
      );
    }
    return SlotScaffold(
      centered: true,
      appBar: appBar,
      // Every step has one frame: the glyph, a progress line, a two-line heading, the field
      // with its error line, and the room of the confirm step's button ([PinStepFoot]); so
      // going from the current passphrase to the new one, a check running and an error move
      // nothing.
      body: CenteredBody(
        children: [
          const Center(
            child: GlyphTile(size: 80, child: Icon(Icons.lock_outline)),
          ),
          SizedBox(
            height: 24,
            child: Center(child: _busy ? const LinearProgressIndicator() : null),
          ),
          if (_currentPin == null) ...[
            PinStepTitle(l.passphraseEnterCurrent),
            const SizedBox(height: 16),
            PinField(
              controller: _current,
              label: l.passphraseCurrentLabel,
              enabled: !_busy,
              errorText: _pinError,
              reserveError: true,
              onCompleted: _checkCurrent,
              passphrase: true,
            ),
            const SizedBox(height: 8),
            PinStepFoot(child: _error == null ? null : ErrorText(_error!)),
          ] else
            // Kept on screen while the change runs: the progress line says it is busy.
            AbsorbPointer(
              absorbing: _busy,
              child: _PassphraseSetup(onDone: _change),
            ),
        ],
      ),
    );
  }
}

/// A new passphrase, typed twice: the heading, the two fields with their eyes, the hint under
/// the first ([_PassphraseHint]: the rules at rest), and Save. The rules are checked on Save:
/// too short or only digits under the first field, a mismatch under the second.
class _PassphraseSetup extends StatefulWidget {
  const _PassphraseSetup({required this.onDone});

  final ValueChanged<String> onDone;

  @override
  State<_PassphraseSetup> createState() => _PassphraseSetupState();
}

class _PassphraseSetupState extends State<_PassphraseSetup> {
  final _first = TextEditingController();
  final _second = TextEditingController();
  String? _firstError;
  String? _secondError;

  @override
  void dispose() {
    _first.clear();
    _second.clear();
    _first.dispose();
    _second.dispose();
    super.dispose();
  }

  void _save() {
    final l = context.l10n;
    final first = _first.text;
    setState(() {
      _firstError = isValidPassphrase(first) ? null : l.passphraseChoose(minPassphraseLength);
      _secondError = _firstError == null && first != _second.text ? l.passphraseMismatch : null;
    });
    if (_firstError == null && _secondError == null) widget.onDone(first);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.passphraseChooseTitle,
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        PasswordField(
          key: const ValueKey('passphrase-new'),
          controller: _first,
          label: l.passphraseLabel,
          errorText: _firstError,
          textInputAction: TextInputAction.next,
        ),
        _PassphraseHint(controller: _first),
        PasswordField(
          key: const ValueKey('passphrase-repeat'),
          controller: _second,
          label: l.passphraseRepeat,
          errorText: _secondError,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 20),
        BusyButton(label: l.commonSave, onPressed: _save),
      ],
    );
  }
}

/// The estimator while the passphrase screen is open ([loadPasswordEstimator], the desktop's
/// word lists); released after it closes.
final _estimatorProvider = FutureProvider.autoDispose<PasswordEstimator>((ref) => loadPasswordEstimator());

/// The small print under a new passphrase: "14 characters · about 300 years to crack", and
/// before anything is typed the rules ([AppLocalizations.passphraseRules]), so its line is never
/// blank (the desktop's shows the least length at rest), the phone twin of the desktop's `PasswordHint` (same [characterCount] and
/// [PasswordEstimator.crackTime], so both read the same). The count follows every keystroke;
/// the time comes [estimateDelay] after typing stops. It only informs: nothing here blocks
/// Save, the rules alone decide what it accepts, and no colour judges the passphrase. Screen
/// readers hear the time in a live region, [announceDelay] after typing stops and only when
/// it changed. The info icon opens an [InfoSheet] with how the time is estimated. The
/// passphrase and the estimate never leave this widget.
class _PassphraseHint extends ConsumerStatefulWidget {
  const _PassphraseHint({required this.controller});

  final TextEditingController controller;

  static const estimateDelay = Duration(milliseconds: 150);
  static const announceDelay = Duration(seconds: 1);

  @override
  ConsumerState<_PassphraseHint> createState() => _PassphraseHintState();
}

class _PassphraseHintState extends ConsumerState<_PassphraseHint> {
  Timer? _estimateTimer;
  Timer? _announceTimer;
  int _count = 0;
  String? _time;
  String _announced = '';

  @override
  void initState() {
    super.initState();
    _count = widget.controller.text.characters.length;
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _estimateTimer?.cancel();
    _announceTimer?.cancel();
    super.dispose();
  }

  void _changed() {
    final count = widget.controller.text.characters.length;
    _estimateTimer?.cancel();
    _announceTimer?.cancel();
    if (count == 0) {
      setState(() {
        _count = 0;
        _time = null;
        _announced = '';
      });
      return;
    }
    if (count != _count) setState(() => _count = count);
    _estimateTimer = Timer(_PassphraseHint.estimateDelay, _estimate);
  }

  void _estimate() {
    final estimator = ref.read(_estimatorProvider).value;
    final text = widget.controller.text;
    if (!mounted || estimator == null || text.isEmpty) return;
    setState(() => _time = crackTimeText(context.l10n, estimator.crackTime(text)));
    _announceTimer = Timer(_PassphraseHint.announceDelay - _PassphraseHint.estimateDelay, () {
      if (mounted && _time != null && _time != _announced) setState(() => _announced = _time!);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Estimate as soon as the lists are ready, if typing came first.
    ref.listen(_estimatorProvider, (_, next) {
      if (next.hasValue && widget.controller.text.isNotEmpty && _estimateTimer?.isActive != true) _estimate();
    });
    final l = context.l10n;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final line = _count == 0
        ? l.passphraseRules(minPassphraseLength)
        : metaLine([characterCount(l, _count), ?_time]);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 12),
      // At least a touch target high, so the info icon fits; a long rule wraps.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Flexible(
              child: Semantics(
                liveRegion: true,
                label: _announced,
                child: ExcludeSemantics(
                  child: Text(
                    line,
                    key: const ValueKey('passphrase-hint'),
                    style: small,
                  ),
                ),
              ),
            ),
            if (_count > 0) ...[
              const SizedBox(width: 4),
              InfoHint(
                l.deskKitPasswordNote,
                key: const ValueKey('passphrase-hint-info'),
                title: l.deskKitPasswordNoteLabel,
                icon: Icons.info_outline,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
