// SPDX-License-Identifier: Apache-2.0
/// The phone's own screen lock (PIN, pattern, password, fingerprint or face), which stands in
/// for the wallet's PIN until its owner sets one.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart' show AndroidAuthMessages;

import 'app_log.dart';

/// What came of asking for the screen lock. [none]: the phone has none.
enum ScreenLockAnswer { passed, cancelled, none, failed }

abstract interface class ScreenLock {
  /// Whether the phone has a screen lock.
  Future<bool> isSet();

  /// Shows the system's check. [reason] says what it is for and is never empty.
  Future<ScreenLockAnswer> ask({required String title, required String reason, required String cancel});

  /// What the phone calls its biometrics ("Face ID", "Touch ID"); null where it has no one name.
  Future<String?> biometricName();
}

/// Only a check the system passed counts as [ScreenLockAnswer.passed].
class PlatformScreenLock implements ScreenLock {
  PlatformScreenLock([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  static bool get _mobile =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<bool> isSet() async {
    if (!_mobile) return false;
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException catch (error) {
      logWarn('screen lock', 'not readable: ${error.code}');
      // Asked for then: the check itself says whether there is one.
      return true;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<ScreenLockAnswer> ask({required String title, required String reason, required String cancel}) async {
    if (!await isSet()) return ScreenLockAnswer.none;
    try {
      final passed = await _auth.authenticate(
        localizedReason: reason,
        authMessages: [AndroidAuthMessages(signInTitle: title, signInHint: '', cancelButton: cancel)],
        // A call or a glance at another app must not fail the check.
        persistAcrossBackgrounding: true,
      );
      return passed ? ScreenLockAnswer.passed : ScreenLockAnswer.cancelled;
    } on LocalAuthException catch (error) {
      switch (error.code) {
        case LocalAuthExceptionCode.userCanceled ||
            LocalAuthExceptionCode.timeout ||
            LocalAuthExceptionCode.systemCanceled:
          return ScreenLockAnswer.cancelled;
        case LocalAuthExceptionCode.noCredentialsSet:
          return ScreenLockAnswer.none;
        default:
          logWarn('screen lock', 'check failed: ${error.code.name}');
          return ScreenLockAnswer.failed;
      }
    } on Exception catch (error) {
      logWarn('screen lock', 'check failed: ${error.runtimeType}');
      return ScreenLockAnswer.failed;
    }
  }

  @override
  Future<String?> biometricName() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return null;
    try {
      final kinds = await _auth.getAvailableBiometrics();
      if (kinds.contains(BiometricType.face)) return 'Face ID';
      if (kinds.contains(BiometricType.fingerprint)) return 'Touch ID';
    } on Exception catch (error) {
      logWarn('screen lock', 'biometrics not readable: ${error.runtimeType}');
    }
    return null;
  }
}

/// For tests and the web preview: answers with [answer] and keeps the reasons it was given.
class MemoryScreenLock implements ScreenLock {
  MemoryScreenLock([this.answer = ScreenLockAnswer.passed, this.name]);

  ScreenLockAnswer answer;
  String? name;
  final reasons = <String>[];

  @override
  Future<bool> isSet() async => answer != ScreenLockAnswer.none;

  @override
  Future<ScreenLockAnswer> ask({required String title, required String reason, required String cancel}) async {
    reasons.add(reason);
    return answer;
  }

  @override
  Future<String?> biometricName() async => name;
}

final screenLockProvider = Provider<ScreenLock>((ref) => PlatformScreenLock());
