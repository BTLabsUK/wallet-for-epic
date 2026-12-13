// SPDX-License-Identifier: Apache-2.0
/// A wallet made with one tap has no PIN: the phone's screen lock answers for it until its owner
/// sets one, at the latest with the first payment. The PIN sheet asks here first ([passWithoutPin]).
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_log.dart';
import '../errors.dart';
import '../l10n.dart';
import '../providers.dart';
import '../screen_lock.dart';
import '../vault.dart';
import '../wallet_service.dart';
import 'common.dart';
import 'pin.dart';
import 'settings_sections.dart' show biometricsProvider;
import 'pay_arrival.dart' show HoldsArrivals;

/// What the PIN sheet is asked for, for a wallet without a PIN. [payment] sets one; [phrase] and
/// [delete] go on with the screen lock alone.
enum PinGate { payment, phrase, delete }

/// Asks for the phone's screen lock; [reason] says what for. A check that could not run says so.
Future<ScreenLockAnswer> askScreenLock(BuildContext context, {required String reason}) async {
  final l = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  final answer = await container
      .read(screenLockProvider)
      .ask(title: l.screenLockTitle, reason: reason, cancel: l.commonCancel);
  if (answer == ScreenLockAnswer.failed) {
    container.read(noticeProvider.notifier).show(l.screenLockFailed, level: NoticeLevel.warning);
  }
  return answer;
}

/// Sets the first PIN of a wallet that has none: the screen lock, then [SetPinScreen]. Answers
/// the PIN, or null when the user went back.
Future<String?> setFirstPin(BuildContext context) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final answer = await askScreenLock(context, reason: context.l10n.setPinTitle);
  if (answer == ScreenLockAnswer.cancelled || answer == ScreenLockAnswer.failed || !navigator.mounted) return null;
  return navigator.push<String>(MaterialPageRoute(builder: (_) => const SetPinScreen()));
}

/// Runs [action] for a wallet without a PIN, after its [gate]. Null when the wallet has a PIN and
/// the PIN sheet has to ask; otherwise what came of it, with a null value when the user cancelled.
Future<({T? value})?> passWithoutPin<T extends Object>(
  BuildContext context, {
  required PinGate gate,
  required Future<T> Function(String pin) action,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final known = container.read(hasPinProvider);
  if (known.value == true && !known.isLoading) return null;
  final config = container.read(walletConfigProvider);
  if (config == null) return null;
  final vault = container.read(vaultProvider);
  final l = context.l10n;
  Future<String?> hidden() async {
    try {
      return await vault.hiddenSecret(config.chain);
    } on Exception catch (error) {
      logWarn('pin', 'store not read: ${error.runtimeType}');
      return null;
    }
  }

  final secret = await hidden();
  if (secret == null) return null;
  if (!context.mounted) return (value: null);
  String? pin;
  var sets = gate == PinGate.payment;
  if (!sets) {
    final reason = gate == PinGate.phrase ? l.screenLockShowPhrase : l.screenLockDelete;
    switch (await askScreenLock(context, reason: reason)) {
      case ScreenLockAnswer.passed:
        pin = secret;
      case ScreenLockAnswer.none when gate == PinGate.delete:
        pin = secret;
      case ScreenLockAnswer.none:
        sets = true;
      case ScreenLockAnswer.cancelled || ScreenLockAnswer.failed:
        return (value: null);
    }
    if (!context.mounted) return (value: null);
  }
  if (sets) {
    pin = await setFirstPin(context);
    // Left while the PIN was being saved: it is the one to ask for now.
    if (pin == null) return await hidden() == null ? null : (value: null);
  }
  try {
    return (value: await action(pin!));
  } on PinRejected {
    await vault.hiddenSecretRejected(config.chain);
    container.invalidate(hasPinProvider);
    return null;
  } catch (error) {
    container.read(noticeProvider.notifier).show(describeError(l, error), level: NoticeLevel.error);
    return (value: null);
  }
}

/// "Set a PIN": six digits, twice, then the biometrics offer where the phone has them. Pops the
/// PIN. With [choose] (a forgotten PIN) it only asks for the new one; the caller puts it in place.
class SetPinScreen extends ConsumerStatefulWidget {
  const SetPinScreen({super.key, this.choose = false});

  final bool choose;

  @override
  ConsumerState<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends ConsumerState<SetPinScreen> with HoldsArrivals<SetPinScreen> {
  Future<String?> _save(String pin) async {
    final config = ref.read(walletConfigProvider);
    final session = ref.read(sessionProvider);
    if (config == null || session == null) return '';
    final l = context.l10n;
    final vault = ref.read(vaultProvider);
    try {
      await vault.setPin(session, config, pin);
      ref.invalidate(hasPinProvider);
      await ref.read(hasPinProvider.future);
    } on PinRejected catch (rejection) {
      final hasPin = await ref.refresh(hasPinProvider.future);
      if (!mounted) return '';
      if (!hasPin) return describePinRejection(l, rejection);
      // One was set before after all; the sheet asks for it.
      Navigator.pop(context);
      return null;
    } catch (error) {
      logWarn('pin', 'first PIN not set: ${describeError(englishStrings, error)}');
      return describeError(l, error);
    }
    await _offerBiometrics(config, session, pin);
    if (mounted) Navigator.pop(context, pin);
    return null;
  }

  /// The PIN is set whatever comes of this; Settings offers it again.
  Future<void> _offerBiometrics(WalletConfig config, WalletSession session, String pin) async {
    final l = context.l10n;
    try {
      if (!await ref.read(biometricStoreProvider).isAvailable()) return;
      final name = await ref.read(screenLockProvider).biometricName();
      if (!mounted) return;
      final use = await showPinBiometricsOffer(
        context,
        question: name == null ? l.setPinBiometrics : l.setPinBiometricsNamed(name),
      );
      if (!use) return;
      await ref.read(vaultProvider).enableBiometrics(session, config, pin);
    } catch (error) {
      logWarn('pin', 'biometrics not turned on: ${describeError(englishStrings, error)}');
    } finally {
      ref.invalidate(biometricsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SlotScaffold(
      appBar: AppBar(title: Text(widget.choose ? l.setPinNewTitle : l.setPinTitle)),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: widget.choose
                ? PinSetupView(
                    askBiometrics: false,
                    chooseTitle: l.settingsPinChooseNew(pinLength),
                    onDone: (pin, _) => Navigator.pop(context, pin),
                  )
                : PinSetupView(askBiometrics: false, chooseHint: l.setPinHint, save: _save),
          ),
        ),
      ),
    );
  }
}
