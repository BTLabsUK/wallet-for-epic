// SPDX-License-Identifier: Apache-2.0
/// Unlock with Touch ID (macOS) or Windows Hello: a copy of a wallet's password, sealed by the
/// system so that it opens only after that check ([BiometricSeal]). The password stays the way in
/// that always works; nothing depends on the copy.
///
/// The phone's rules (`vault.dart`): off until turned on with the password; per wallet; it also
/// confirms payments; never offered for the recovery phrase, Change password, exports, Delete or
/// the payment setting. Other fingerprints than at the time end it ([BiometricsChanged]); a copy
/// the wallet refuses is dropped; a password change renews it or, when that fails, drops it.
///
/// Not on Linux. The sealed text lies in the [SecretStore].
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../log.dart';
import '../../providers.dart' show secretStoreProvider;
import '../../secret_store.dart' show BiometricCancelled;
import '../../secret_store_api.dart';
import '../desk_l10n.dart' show AppLocalizations;
import 'hello_seal.dart';

/// Whether this system has a check of this kind at all; false on Linux and in the browser.
final bool deskBiometricsBuilt = !kIsWeb && (Platform.isMacOS || Platform.isWindows);

/// Which check it is: its own name in every text, never "fingerprint" for Windows Hello, which
/// also takes the Windows PIN.
enum DeskBiometricKind {
  touchId,
  windowsHello;

  String label(AppLocalizations l) => this == touchId ? l.deskBioTouchId : l.deskBioWindowsHello;
}

/// The system's half. Calls that show its dialog throw [BiometricCancelled] when it was not
/// confirmed, and [BiometricsChanged] once the key is gone for good.
abstract interface class BiometricSeal {
  DeskBiometricKind get kind;

  /// Set up in the system and usable now.
  Future<bool> available();

  /// Seals [secret] for the wallet [id] and checks once that it opens. With [like], the seal it
  /// replaces: only while that one would still open.
  Future<String> seal(String id, String secret, {required String reason, String? like});

  Future<String> open(String id, String sealed, {required String reason});

  /// Removes what the system keeps for [id].
  Future<void> drop(String id);
}

/// A check that can also wait for the finger with no dialog, while the lock screen shows its sign.
abstract interface class BiometricListener {
  /// [BiometricSeal.open] without a dialog: the system's sign stands at [sign], a square in the
  /// window. [BiometricCancelled] also after [stop]. [BiometricRefused] after wrong fingers. [BiometricNoSign] when it cannot ask in the
  /// window.
  Future<String> listen(String sealed, {required String reason, required Rect sign});

  /// The sign moved with the screen.
  Future<void> place(Rect sign);

  Future<void> stop();
}

/// The finger was not one of this Mac's, or there were too many wrong ones: said by the app, since no
/// dialog did.
class BiometricRefused implements Exception {
  const BiometricRefused();
}

/// Nothing can be asked in the window here: the system's dialog is the way.
class BiometricNoSign implements Exception {
  const BiometricNoSign();
}

class DeskBiometrics {
  DeskBiometrics({required this._store, this._seal});

  final SecretStore _store;
  final BiometricSeal? _seal;

  static String _key(String id) => 'desk.biometrics.$id';

  /// The check this computer offers now; null without one.
  Future<DeskBiometricKind?> kind() async {
    final seal = _seal;
    if (seal == null) return null;
    try {
      return await seal.available() ? seal.kind : null;
    } on Object catch (e) {
      logWarn('biometrics', 'not available: ${e.runtimeType}');
      return null;
    }
  }

  Future<bool> isOn(String id) async => _seal != null && await _store.read(_key(id)) != null;

  /// Turns it on for the wallet [id]. The caller has checked [password].
  Future<void> turnOn(String id, String password, {required String reason}) async {
    final seal = _seal!;
    try {
      await _store.write(_key(id), await seal.seal(id, password, reason: reason));
    } on Object {
      await forget(id);
      rethrow;
    }
    logInfo('biometrics', '${seal.kind.name} on');
  }

  /// The password of the wallet [id], after the system's check; null while off.
  Future<String?> password(String id, {required String reason}) => _open(id, (sealed) => _seal!.open(id, sealed, reason: reason));

  /// Whether the lock screen can wait for the finger without a dialog ([listen]).
  bool get listens => _seal is BiometricListener;

  /// [password] from a finger alone, with no dialog, until [stopListening]. [sign]: where the
  /// system's sign stands in the window.
  Future<String?> listen(String id, {required String reason, required Rect sign}) {
    final turn = ++_listenTurn;
    return _open(id, (sealed) {
      // Stopped while the store was read: the stop is already through.
      if (turn != _listenTurn) throw const BiometricCancelled('stopped');
      return (_seal! as BiometricListener).listen(sealed, reason: reason, sign: sign);
    });
  }

  int _listenTurn = 0;

  Future<void> placeSign(Rect sign) async {
    if (_seal case final BiometricListener l) await l.place(sign);
  }

  Future<void> stopListening() async {
    _listenTurn++;
    if (_seal case final BiometricListener l) await l.stop();
  }

  Future<String?> _open(String id, Future<String> Function(String sealed) open) async {
    final sealed = _seal == null ? null : await _store.read(_key(id));
    if (sealed == null) return null;
    try {
      return await open(sealed);
    } on BiometricsChanged {
      logInfo('biometrics', 'the key is gone: off');
      await forget(id);
      rethrow;
    }
  }

  /// The wallet [id] has a new password.
  Future<void> passwordChanged(String id, String password) async {
    try {
      final old = _seal == null ? null : await _store.read(_key(id));
      if (old == null) return;
      await _store.write(_key(id), await _seal!.seal(id, password, reason: '', like: old));
    } on Object catch (e) {
      logInfo('biometrics', 'not renewed (${e.runtimeType}): off');
      await forget(id);
    }
  }

  Future<void> forget(String id) async {
    if (_seal == null) return;
    try {
      await _store.delete(_key(id));
      await _seal.drop(id);
    } on Object catch (e) {
      logWarn('biometrics', 'not removed: ${e.runtimeType}');
    }
  }
}

/// Touch ID through `macos/Runner/TouchId.swift`: a key in the Secure Enclave that works only
/// after a finger of the set enrolled when it was made.
class TouchIdSeal implements BiometricSeal, BiometricListener {
  const TouchIdSeal();

  static const _channel = MethodChannel('epic_wallet/touch_id');

  @override
  DeskBiometricKind get kind => DeskBiometricKind.touchId;

  Future<T?> _call<T>(String method, [Map<String, Object?>? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on PlatformException catch (e) {
      logInfo('biometrics', '$method: ${e.code} ${e.message ?? ''}');
      if (e.code == 'changed') throw const BiometricsChanged();
      if (e.code == 'refused') throw const BiometricRefused();
      if (e.code == 'no_sign') throw const BiometricNoSign();
      throw BiometricCancelled(e.code);
    }
  }

  @override
  Future<bool> available() async => await _call<bool>('available') ?? false;

  @override
  Future<String> seal(String id, String secret, {required String reason, String? like}) async {
    final sealed = (await _call<String>('seal', {'secret': secret, 'like': like}))!;
    // Making the key asks for no finger; turning it on does, once.
    if (like == null && await open(id, sealed, reason: reason) != secret) throw const BiometricCancelled('differs');
    return sealed;
  }

  @override
  Future<String> open(String id, String sealed, {required String reason}) async =>
      (await _call<String>('open', {'sealed': sealed, 'reason': reason}))!;

  @override
  Future<String> listen(String sealed, {required String reason, required Rect sign}) async =>
      (await _call<String>('listen', {'sealed': sealed, 'reason': reason, ..._at(sign)}))!;

  @override
  Future<void> place(Rect sign) => _call<void>('place', _at(sign));

  static Map<String, Object> _at(Rect sign) => {'x': sign.left, 'y': sign.top, 'side': sign.width};

  @override
  Future<void> stop() => _call<void>('stop');

  /// The key exists only inside the sealed text.
  @override
  Future<void> drop(String id) async {}
}

BiometricSeal? platformBiometricSeal() => !deskBiometricsBuilt
    ? null
    : Platform.isMacOS
    ? const TouchIdSeal()
    : const HelloSeal(ChannelHelloKeys());

/// One for the app: the wallet drops and renews the copy, the screens use it.
final deskBiometricsProvider = Provider<DeskBiometrics>(
  (ref) => DeskBiometrics(store: ref.watch(secretStoreProvider), seal: platformBiometricSeal()),
);

/// What the screens show for the wallet with this id: the check this computer offers, and whether
/// it is on.
final deskBiometricProvider = FutureProvider.autoDispose.family<({DeskBiometricKind? kind, bool on}), String>((ref, id) async {
  final b = ref.watch(deskBiometricsProvider);
  final kind = await b.kind();
  try {
    return (kind: kind, on: kind != null && await b.isOn(id));
  } on Object {
    return (kind: null, on: false);
  }
});
