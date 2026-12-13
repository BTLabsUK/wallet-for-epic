// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_log.dart';
import '../../settings.dart';

const MethodChannel _channel = MethodChannel('epic_wallet/moment_sound');

/// Plays one of the payment sounds on Android and iOS (MomentSound.kt, MomentSound.swift): the
/// first payment's ('play', payment_received.wav), the shorter one of every later payment
/// ('playLater', payment_later.wav) or the sent payment's ('playSent', payment_sent.wav). The
/// phone's silent switch mutes it and music goes on under it. A no-op elsewhere; a failure is only
/// logged.
Future<void> _play(String sound) async {
  if (kIsWeb ||
      (defaultTargetPlatform != TargetPlatform.android &&
          defaultTargetPlatform != TargetPlatform.iOS)) {
    return;
  }
  try {
    await _channel.invokeMethod<void>(sound);
  } on MissingPluginException {
    logWarn('moment', 'payment sound: no plugin');
  } on PlatformException catch (e) {
    logWarn('moment', 'payment sound: ${e.code}');
  }
}

/// [sound] and a light tap, each unless its switch in Settings is off.
void Function() _feedback(Ref ref, String sound) => () {
  final settings = ref.read(appSettingsProvider).value ?? const AppSettings();
  if (settings.paymentSound) unawaited(_play(sound));
  if (settings.paymentHaptics) unawaited(HapticFeedback.lightImpact());
};

/// The sound and the light tap of the first payment, called once a moment. Tests override it.
final momentFeedbackProvider = Provider<void Function()>((ref) => _feedback(ref, 'play'));

/// The same for a later payment's arrival sheet, with its shorter sound.
final laterFeedbackProvider = Provider<void Function()>((ref) => _feedback(ref, 'playLater'));

/// The same for "Payment sent".
final sentFeedbackProvider = Provider<void Function()>((ref) => _feedback(ref, 'playSent'));

/// Whether a payment's moment shows its final state without moving: the system's reduced motion,
/// or "Payment animations" off.
bool paymentStill(BuildContext context, WidgetRef ref) =>
    MediaQuery.disableAnimationsOf(context) ||
    !(ref.read(appSettingsProvider).value?.paymentAnimations ?? true);

/// [paymentStill] for a build: it follows the switch.
bool watchPaymentStill(BuildContext context, WidgetRef ref) =>
    MediaQuery.disableAnimationsOf(context) ||
    !ref.watch(appSettingsProvider.select((s) => s.value?.paymentAnimations ?? true));
