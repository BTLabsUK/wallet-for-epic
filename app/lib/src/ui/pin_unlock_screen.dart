// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_log.dart';
import '../dev_networks.dart';
import '../errors.dart';
import '../l10n.dart';
import '../pin_wrap.dart' show KeyWrapUnavailable, PinKeyLost;
import '../providers.dart';
import '../restore_scan.dart' show historyImportOfferProvider;
import '../screen_lock.dart' show ScreenLockAnswer;
import '../secret_store_api.dart' show BiometricsChanged;
import '../trust_ids.dart';
import '../vault.dart';
import '../wallet_service.dart';
import 'centered_body.dart';
import 'kit/kit_brand_tile.dart';
import 'kit/kit_button.dart';
import 'kit/kit_check_row.dart';
import 'kit/kit_sheet.dart';
import 'kit/kit_status_pill.dart';
import 'kit/kit_tokens.dart';
import 'network_menu.dart';
import 'theme/tokens.dart';
import 'common.dart';
import 'launch_screen.dart';
import 'pin.dart';
import 'restore_screen.dart' show RestoreScreen;
import 'set_pin.dart';
import 'theme/brand.dart' show BrandHero;
import 'wallet_delete.dart';
import 'work_status.dart';

/// Opens the wallet with the PIN or biometrics.
class PinUnlockScreen extends ConsumerStatefulWidget {
  const PinUnlockScreen({super.key, this.stranded = false, this.auto = false});

  /// The wallet's files are there but no PIN opens them ([VaultStage.stranded]): its recovery
  /// phrase does, so the screen offers Restore in place of the keypad.
  final bool stranded;

  /// The wallet has no PIN yet ([WalletVault.hiddenSecret]): it opens by itself, with the look of
  /// the launch screen. The keypad shows only if a PIN is in force after all.
  final bool auto;

  @override
  ConsumerState<PinUnlockScreen> createState() => _PinUnlockScreenState();
}

class _PinUnlockScreenState extends ConsumerState<PinUnlockScreen> {
  /// The passphrase field's text (a passphrase wallet); the PIN is typed on the keypad.
  final _pin = TextEditingController();
  String _digits = '';
  String? _pinError;
  String? _error;
  bool _busy = false;
  late bool _auto = widget.auto;

  /// The Keystore lost the PIN key ([PinKeyLost]): no PIN, and no copy of it, opens the wallet.
  bool _keyLost = false;

  /// The step of a Forgot PIN delete under way, for the line under the bar.
  DeleteStep? _deleting;
  bool _biometrics = false;

  /// The phone's Keystore did not release the PIN key: the wallet is intact, so Try again
  /// stands where Forgot PIN was.
  bool _keyRefused = false;

  /// The biometric prompt is up. The PIN field stays usable meanwhile: a prompt the system
  /// never answers must not hold the screen.
  bool _reading = false;

  /// When LEPIC checks the PIN being tried, while it waits after repeated failures.
  DateTime? _checkAt;

  /// The copy step of a first unlock after the update, while it runs; null otherwise.
  StoreMigrationProgress? _copy;

  /// The damaged-database question is open: the unlock waits for the answer, and no check runs.
  bool _asking = false;

  /// The user's choice between the PIN and the passphrase field, over the stored mode. Only a
  /// wallet that ever had a passphrase is offered it: if the app stopped between the new
  /// sealed text and the recorded mode, the field would otherwise not fit the secret.
  bool? _passphraseChosen;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareUnlock());
  }

  @override
  void dispose() {
    _digits = '';
    _pin.clear();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _prepareUnlock() async {
    final config = ref.read(walletConfigProvider);
    if (config == null || widget.stranded) return;
    // Only a cold start or the auto-lock starts biometrics; after Lock wallet the user taps.
    final autoPrompt = ref.read(lockReasonProvider.notifier).takeAutoPrompt();
    final vault = ref.read(vaultProvider);
    if (_auto) return _openWithoutPin();
    // The count survives a restart; say what the next try costs before it is made.
    var failures = 0;
    try {
      failures = await ref.read(walletServiceProvider).pinFailures(config: config);
    } on PinKeyLost catch (error) {
      // The PIN cannot open this wallet any more: said before a PIN is typed, with Forgot PIN.
      if (mounted) {
        setState(() {
          _error = describeError(context.l10n, error);
          _keyLost = true;
        });
      }
      return;
    } catch (error) {
      // A Keystore that cannot answer now: the attempt reads the count again, and biometrics
      // are offered as ever.
      logWarn('unlock', 'PIN count not read: ${describeError(englishStrings, error)}');
    }
    final biometrics = await vault.biometricsEnabled(config.chain);
    if (!mounted) return;
    setState(() {
      _biometrics = biometrics;
      if (failures > 0) {
        _pinError = describePinRejection(context.l10n, PinRejected(failures));
      }
    });
    if (biometrics && autoPrompt) await _unlockWithBiometrics();
  }

  Future<void> _unlockWithBiometrics() async {
    final config = ref.read(walletConfigProvider);
    if (config == null || _busy || _reading) return;
    final vault = ref.read(vaultProvider);
    setState(() => _reading = true);
    final String? pin;
    try {
      pin = await vault.readBiometricPin(config.chain);
    } on Object catch (error) {
      // As an unlock that failed: said under the field, the PIN still usable. A new enrollment
      // has turned biometrics off; Settings turns them on again.
      logWarn('unlock', 'biometric read failed: ${describeError(englishStrings, error)}');
      if (mounted) {
        setState(() {
          _error = describeError(context.l10n, error);
          if (error is BiometricsChanged) _biometrics = false;
        });
      }
      return;
    } finally {
      if (mounted) setState(() => _reading = false);
    }
    // Unlocked with the PIN meanwhile, or gone.
    if (!mounted || _busy || ref.read(sessionProvider) != null) return;
    if (pin == null) {
      // Dismissed, or the copy is gone after a new enrollment.
      final still = await vault.biometricsEnabled(config.chain);
      if (mounted) setState(() => _biometrics = still);
      return;
    }
    final String found = pin;
    await _attempt(
      (vault, config) => vault.unlockWithBiometricPin(config, found),
      (vault, config) => vault.startOverWithBiometricPin(config, found),
    );
  }

  Future<void> _openWithoutPin() => _attempt(
    (vault, config) => vault.openWithoutPin(config),
    (vault, config) => vault.startOverWithoutPin(config),
  );

  Future<void> _unlockWithPin(String pin) async {
    await _attempt((vault, config) => vault.unlock(config, pin), (vault, config) => vault.startOver(config, pin));
  }

  /// Runs one unlock; [open] answers null when the biometric prompt was dismissed. An [open]
  /// that finds the wallet database damaged asks ([_DamagedSheet]), and only a yes runs
  /// [startOver], which carries the same PIN as [open] and nothing else keeps it.
  Future<void> _attempt(
    Future<WalletSession?> Function(WalletVault vault, WalletConfig config) open,
    Future<WalletSession> Function(WalletVault vault, WalletConfig config) startOver,
  ) async {
    final config = ref.read(walletConfigProvider);
    if (config == null || _busy) return;
    final l = context.l10n;
    final vault = ref.read(vaultProvider);
    setState(() {
      _busy = true;
      _error = null;
      _keyRefused = false;
    });
    final checkAt = await pinCheckTime(ref);
    if (mounted) setState(() => _checkAt = checkAt);
    // LEPIC's open copies the records into the encrypted store on the first unlock after the
    // update; the line shows while it does. It restarts cleanly, so nothing asks to wait.
    final copying = ref.read(walletServiceProvider).storeMigrationProgress.listen((p) {
      if (mounted) setState(() => _copy = p.finished ? null : p);
    });
    try {
      var startedOver = false;
      WalletSession? session;
      try {
        session = await open(vault, config);
      } on WalletError catch (e) {
        if (e.kind != WalletErrorKind.damagedDatabase && e.kind != WalletErrorKind.damagedKept) rethrow;
        // The core set the damaged database aside and kept it; no open works until a start
        // over, and that is the user's choice.
        logWarn('unlock', 'wallet database damaged: set aside and kept');
        if (!mounted) return;
        setState(() {
          _checkAt = null;
          _asking = true;
        });
        final confirmed = await showKitSheet<bool>(context: context, builder: (_) => _DamagedSheet(setAside: e.setAside));
        if (!mounted) return;
        setState(() => _asking = false);
        if (confirmed != true) {
          // Still locked; the next unlock asks again.
          _pin.clear();
          setState(() {
            _digits = '';
            _error = l.errorDatabaseDamaged;
          });
          return;
        }
        final again = await pinCheckTime(ref);
        if (mounted) setState(() => _checkAt = again);
        // A new, empty database: the restore scan brings the coins back (restore_scan.dart).
        session = await startOver(vault, config);
        startedOver = true;
        logWarn('unlock', 'wallet opened with a new database; the damaged one is kept');
      }
      if (session == null) {
        // Dismissed, or the copy is gone after a new enrollment.
        final still = await vault.biometricsEnabled(config.chain);
        if (mounted) setState(() => _biometrics = still);
        return;
      }
      await ref.read(sessionProvider.notifier).open(session);
      if (session.storeOpen == StoreOpenOutcome.plainFallback) {
        // Nothing to do about it and the wallet works the same: the log has it.
        logWarn('unlock', 'records are stored without the extra encryption layer');
      }
      if (startedOver) {
        ref
            .read(noticeProvider.notifier)
            .show(l.unlockDatabaseRebuilt, level: NoticeLevel.warning, persistent: true);
        ref.read(historyImportOfferProvider.notifier).set(true);
      }
      if (mounted) goHome(context);
    } on PinRejected catch (rejection) {
      _pin.clear();
      final still = await vault.biometricsEnabled(config.chain);
      if (!mounted) return;
      setState(() {
        _digits = '';
        _auto = false;
        _biometrics = still;
        _pinError = describePinRejection(l, rejection);
      });
    } on KeyWrapUnavailable catch (error) {
      // The PIN typed stays, for Try again.
      logWarn('unlock', 'unlock failed: ${describeError(englishStrings, error)}');
      if (mounted) {
        setState(() {
          _error = describeError(l, error);
          _keyRefused = true;
        });
      }
    } catch (error) {
      logWarn('unlock', 'unlock failed: ${describeError(englishStrings, error)}');
      _pin.clear();
      if (mounted) {
        setState(() {
          _digits = '';
          _error = describeError(l, error);
          _keyLost = error is PinKeyLost;
        });
      }
    } finally {
      unawaited(copying.cancel());
      if (mounted) {
        setState(() {
          _busy = false;
          _asking = false;
          _checkAt = null;
          _copy = null;
        });
      }
    }
  }

  /// After a Keystore refusal: the PIN still in the field, else biometrics.
  Future<void> _tryAgain() async {
    setState(() {
      _keyRefused = false;
      _error = null;
    });
    final typed = _digits.isNotEmpty ? _digits : _pin.text;
    if (typed.isNotEmpty) {
      await _unlockWithPin(typed);
    } else if (_biometrics) {
      await _unlockWithBiometrics();
    }
  }

  /// Forgot PIN: while the recovery phrase is not saved, the phone's screen lock lets its owner
  /// choose a new PIN. Otherwise the wallet can go and come back from its phrase ([_remove]).
  Future<void> _forgotPin() async {
    final config = ref.read(walletConfigProvider);
    if (config == null) return;
    if (!_keyLost) {
      final l = context.l10n;
      String? copy;
      try {
        copy = await ref.read(vaultProvider).pinResetCopy(config.chain);
      } on Exception catch (error) {
        logWarn('unlock', 'reset copy not read: ${error.runtimeType}');
      }
      if (!mounted) return;
      if (copy != null) {
        final answer = await askScreenLock(context, reason: l.setPinNewTitle);
        if (!mounted) return;
        if (answer == ScreenLockAnswer.passed) {
          final pin = await Navigator.of(context)
              .push<String>(MaterialPageRoute(builder: (_) => const SetPinScreen(choose: true)));
          if (pin == null || !mounted) return;
          Future<WalletSession> reset(WalletVault vault, WalletConfig config, {bool startOver = false}) async {
            final session = await vault.resetPin(config, pin, startOver: startOver);
            ref.invalidate(usesPassphraseProvider);
            return session;
          }

          return _attempt(reset, (vault, config) => reset(vault, config, startOver: true));
        }
        // A screen lock taken off the phone leaves the sheet below.
        if (answer != ScreenLockAnswer.none) return;
      }
    }
    await _remove(forgot: !_keyLost);
  }

  Future<void> _remove({bool forgot = false}) async {
    final config = ref.read(walletConfigProvider);
    if (config == null) return;
    final l = context.l10n;
    final confirmed = await showKitSheet<bool>(context: context, builder: (_) => _ForgotSheet(forgot: forgot));
    if (confirmed != true || !mounted) return;
    setState(() {
      _busy = true;
      _deleting = DeleteStep.files;
    });
    try {
      // The same clean-up as Settings › Delete: backup note, shared files.
      await deleteWalletEverywhere(
        ref,
        config,
        onStep: (step) {
          if (mounted) setState(() => _deleting = step);
        },
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LaunchScreen()),
        (_) => false,
      );
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _deleting = null;
          _error = describeError(l, error);
        });
      }
    }
  }

  void _switchMode(bool passphrase) {
    _pin.clear();
    setState(() {
      _digits = '';
      _passphraseChosen = passphrase;
      _pinError = null;
    });
  }

  /// A wallet without a PIN opens: the launch screen's look, so a start shows one screen.
  Widget _openingBody(BuildContext context) {
    final l = context.l10n;
    final error = _error;
    return SlotScaffold(
      centered: true,
      body: CenteredBody(
        children: [
          const BrandHero(),
          const SizedBox(height: 32),
          if (error == null || _busy) ...[
            if (_copy != null)
              StoreCopyLine(progress: _copy!)
            else ...[
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 16),
              WorkStatus(
                lines: [_deleting == null ? l.workStarting : deleteStepText(l, _deleting!)],
                showAfter: const Duration(milliseconds: 400),
              ),
            ],
          ] else ...[
            ErrorText(error),
            BusyButton(label: l.launchTryAgain, onPressed: _openWithoutPin),
            if (_keyLost) KitButton(label: l.pinResetDelete, kind: KitButtonKind.ghost, onPressed: _remove, semanticsId: TrustIds.unlockForgot),
          ],
        ],
      ),
    );
  }

  /// The wallet on this phone opens with its recovery phrase only. Never a way to make a new one
  /// over it.
  Widget _restoreBody(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return SlotScaffold(
      centered: true,
      body: CenteredBody(
        children: [
          const Center(child: KitBrandTile(size: Kit.brandTileSmall)),
          const SizedBox(height: 25),
          Semantics(header: true, child: Text(l.unlockRestoreTitle, style: KitType.unlockTitle.copyWith(color: t.text), textAlign: TextAlign.center)),
          const SizedBox(height: 8),
          Text(l.unlockRestoreBody, style: KitType.body.copyWith(color: t.dim, height: 1.45), textAlign: TextAlign.center),
          const SizedBox(height: 32),
          if (_error != null) ErrorText(_error!),
          KitButton(
            label: l.firstRunRestore,
            onPressed: _busy ? null : () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const RestoreScreen())),
          ),
          const SizedBox(height: 6),
          KitButton(label: l.pinResetDelete, kind: KitButtonKind.ghost, onPressed: _busy ? null : _remove, semanticsId: TrustIds.unlockForgot),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stranded) return _restoreBody(context);
    if (_auto) return _openingBody(context);
    final l = context.l10n;
    final t = context.tokens;
    final config = ref.watch(walletConfigProvider);
    final checkAt = _checkAt;
    final passphrase = _passphraseChosen ?? (ref.watch(usesPassphraseProvider).value ?? false);
    final canSwitch = ref.watch(passphraseEverUsedProvider).value ?? false;
    final title = config != null && ref.watch(devNetworksProvider) ? '${l.unlockTitle}${networkSuffix(l, config.chain)}' : l.unlockTitle;
    final top = <Widget>[
      // The frame: tile `margin-top: 40`, title 34 below it, dots 30 below the title. The tile's
      // box carries its 9 px of corner-mark room, so 9 comes off each gap beside it.
      const KitBrandTile(size: Kit.brandTileSmall),
      const SizedBox(height: 34 - 9),
      Semantics(header: true, child: Text(title, style: KitType.unlockTitle.copyWith(color: t.text), textAlign: TextAlign.center)),
      const SizedBox(height: 30),
    ];
    // One slot for the check's bar or the message: nothing around it moves whether a check
    // runs, failed or has not started.
    final Widget? progress = _busy && !_asking
        ? (_copy != null
              ? StoreCopyLine(progress: _copy!)
              : Column(mainAxisSize: MainAxisSize.min, children: [
                  PinCheckBar(
                    status: _deleting == null ? null : deleteStepText(l, _deleting!),
                    lines: _deleting == null ? [l.workChecking, l.workOpening] : const [],
                  ),
                  if (checkAt != null) ...[const SizedBox(height: 8), PinWaitNote(until: checkAt)],
                ]))
        : null;
    // Forgot PIN and the switch wait with the keys while a check runs, and look no different
    // unless it lasts ([PinBusyDim]); Forgot PIN sits right above the keys.
    final footer = <Widget>[
      // Quiet, over Forgot: the way out when the stored mode and the secret disagree.
      if (canSwitch)
        PinBusyDim(
          busy: _busy,
          child: KitButton(
            label: passphrase ? l.passphraseUsePinInstead : l.passphraseUsePassphraseInstead,
            kind: KitButtonKind.ghost,
            small: true,
            expand: false,
            onPressed: () {
              if (!_busy) _switchMode(!passphrase);
            },
            semanticsId: TrustIds.unlockSwitchMode,
          ),
        ),
      // A healthy wallet the Keystore holds back is not one to delete.
      if (_keyRefused)
        KitButton(label: l.unlockTryAgain, onPressed: _busy || _reading ? null : _tryAgain, semanticsId: TrustIds.unlockRetry)
      else
        // The frame draws Forgot PIN in gold (`color: var(--gold)`); the ghost takes its text from
        // the dim token, so it reads the gold one here.
        PinBusyDim(
          busy: _busy,
          child: Theme(
            data: Theme.of(context).copyWith(extensions: [t.copyWith(dim: t.accentText)]),
            child: KitButton(
              label: passphrase ? l.passphraseForgot : l.pinForgot,
              kind: KitButtonKind.ghost,
              onPressed: () {
                if (!_busy) _forgotPin();
              },
              semanticsId: TrustIds.unlockForgot,
              tall: true,
            ),
          ),
        ),
    ];
    final Widget content = passphrase
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Center(child: Column(mainAxisSize: MainAxisSize.min, children: top)),
                      PinField(
                        key: const ValueKey('unlock-passphrase'),
                        controller: _pin,
                        label: l.passphraseLabel,
                        enabled: !_busy,
                        errorText: _pinError,
                        onCompleted: _unlockWithPin,
                        passphrase: true,
                        reserveError: true,
                      ),
                      const SizedBox(height: 8),
                      PinMessage(_pinError == null ? _error : null, child: progress),
                    ]),
                  ),
                ),
              ),
              ...footer.reversed,
            ],
          ))
        // The one pad ([PinPad]): the tile, the title, the dots and the message each have
        // their room, the keys are fixed at the foot, so a wrong PIN or a check moves nothing.
        : PinPad(
            key: const ValueKey('unlock-pin'),
            brand: true,
            title: title,
            digits: _digits,
            enabled: !_busy && !_keyRefused,
            message: _pinError ?? _error,
            messageChild: progress,
            onChanged: (v) => setState(() {
              _digits = v;
              // A new try clears the last answer.
              if (v.isNotEmpty) _pinError = null;
            }),
            onCompleted: _unlockWithPin,
            biometrics: _biometrics,
            onBiometrics: _biometrics && !_busy && !_reading ? _unlockWithBiometrics : null,
            above: footer,
          );
    return SlotScaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              // The pad brings its own foot ([PinPad.foot]).
              padding: EdgeInsets.only(bottom: !passphrase || MediaQuery.paddingOf(context).bottom > 0 ? 0 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The frame's `.bar`: 44 high, the pill centred in it. The pill's touch box is
                  // 48 (Android's guideline): it hangs 2 px over each edge of the bar, and
                  // KitHitReach lets those 2 px take taps, so nothing below moves.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
                    child: KitHitReach(
                      min: Kit.touchMin,
                      child: SizedBox(
                        height: Kit.flowHeader,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            PositionedDirectional(
                              end: 0,
                              top: (Kit.flowHeader - Kit.touchMin) / 2,
                              height: Kit.touchMin,
                              // The way to the servers before a wallet is open; the app is ready to open
                              // the wallet without them. Always Ready: node and relay state (walletStatusProvider)
                              // come from the open wallet's tip and listener, so nothing is known before unlock.
                              child: KitStatusPill(ready: true, onTap: _busy ? null : () => showNetworkMenu(context), semanticsId: TrustIds.unlockServers),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(child: content),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Forgot PIN (HANDOFF 7.8), or Delete wallet without [forgot]: says the phrase brings the wallet
/// back, asks for a tick that it is at hand, then Keep wallet or Delete wallet. Pops true to
/// delete.
class _ForgotSheet extends StatefulWidget {
  const _ForgotSheet({required this.forgot});

  final bool forgot;

  @override
  State<_ForgotSheet> createState() => _ForgotSheetState();
}

class _ForgotSheetState extends State<_ForgotSheet> {
  bool _understood = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return KitSheet(
      title: widget.forgot ? l.pinResetTitle : l.pinResetDelete,
      primaryLabel: l.pinResetKeep,
      primaryId: TrustIds.unlockResetKeep,
      onPrimary: () => Navigator.pop(context, false),
      secondary: KitButton(
        label: l.pinResetDelete,
        kind: _understood ? KitButtonKind.danger : KitButtonKind.off,
        onPressed: _understood ? () => Navigator.pop(context, true) : null,
        semanticsId: TrustIds.unlockResetDelete,
      ),
      // The frame: a 14 px `.hint` 10 under the title, the check in a `.grp` 16 below, the
      // buttons 18 below and 6 apart.
      titleGap: 10,
      buttonsGap: 6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('${l.phoneUnlockResetBody}\n\n${l.phoneUnlockResetOpen}', style: KitType.body.copyWith(color: t.dim, fontSize: 14, height: 1.45)),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
            child: KitCheckRow(label: l.pinResetConfirm, value: _understood, onChanged: (v) => setState(() => _understood = v), semanticsId: TrustIds.unlockResetCheck),
          ),
        ],
      ),
    );
  }
}

/// Asks before a start over: the wallet database could not be read and the core set it aside
/// as [setAside]. Pops true for Start over; Cancel and a dismissal leave the wallet locked.
class _DamagedSheet extends StatelessWidget {
  const _DamagedSheet({required this.setAside});

  /// The path of the kept file; the sheet shows its name.
  final String? setAside;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final text = KitType.body.copyWith(color: t.dim, fontSize: 14, height: 1.45);
    final file = setAside?.split(RegExp(r'[/\\]')).last ?? '';
    return KitSheet(
      title: l.deskErrDbDamaged,
      primaryLabel: l.dbDamagedStartOver,
      onPrimary: () => Navigator.pop(context, true),
      secondaryLabel: l.commonCancel,
      onSecondary: () => Navigator.pop(context, false),
      titleGap: 10,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.dbDamagedWhat, style: text),
            if (file.isNotEmpty) ...[
              const SizedBox(height: 10),
              // The mono block of a text to copy (pairing_parts.dart); a long name wraps.
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: t.fill, borderRadius: BorderRadius.circular(Kit.rButtonSmall)),
                child: SelectableText(file, style: KitType.rowSub.copyWith(fontFamily: t.monoFamily, color: t.text, height: 1.45)),
              ),
            ],
            const SizedBox(height: 12),
            Text(l.dbDamagedStartOverText, style: text),
            const SizedBox(height: 12),
            Text(l.dbDamagedNotInNew, style: text),
          ],
        ),
      ),
    );
  }
}

/// The copy step of a first unlock after the update: "Encrypting wallet records…" and a bar.
class StoreCopyLine extends StatelessWidget {
  const StoreCopyLine({super.key, required this.progress});

  final StoreMigrationProgress progress;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fraction = progress.fraction;
    return Semantics(
      liveRegion: true,
      child: Column(
        key: const ValueKey('store-copy'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              const SizedBox(width: 10),
              Flexible(child: Text(l.storeEncrypting, textAlign: TextAlign.center)),
            ],
          ),
          if (fraction != null) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(value: fraction),
          ],
        ],
      ),
    );
  }
}
