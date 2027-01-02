// SPDX-License-Identifier: Apache-2.0
/// Windows Hello as a [BiometricSeal]. Windows gives an app no secret behind Hello, only a key
/// that signs after the user confirmed (`windows/runner/hello.cpp`). Its signature (RSA, PKCS #1
/// v1.5, SHA-256) is the same every time for the same bytes, so the signature of a random
/// challenge is the key the password is sealed under: no confirmation, no signature, no password.
///
/// That the signature repeats is checked when it is turned on; if it does not, it stays off.
/// Windows Hello takes the Windows PIN as well as a face or a finger, on every PC.
library;

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart' show sha256;
import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';

import '../../log.dart';
import '../../secret_store.dart' show BiometricCancelled;
import '../../secret_store_api.dart' show BiometricsChanged;
import 'desk_biometrics.dart';

/// Keys behind Windows Hello, by name. [create] and [sign] show its dialog; they throw
/// [BiometricCancelled], or [BiometricsChanged] when the key is gone (a reset Windows PIN).
abstract interface class HelloKeys {
  Future<bool> available();
  Future<void> create(String name);
  Future<Uint8List> sign(String name, Uint8List challenge);
  Future<void> delete(String name);
}

class HelloSeal implements BiometricSeal {
  const HelloSeal(this._keys);

  final HelloKeys _keys;
  static final _aes = AesGcm.with256bits();
  static final _random = Random.secure();

  @override
  DeskBiometricKind get kind => DeskBiometricKind.windowsHello;

  @override
  Future<bool> available() => _keys.available();

  static String _name(String id) => 'btwallet-${sha256.convert(utf8.encode(id)).toString().substring(0, 24)}';

  static Future<SecretKey> _keyOf(List<int> signature) =>
      Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(secretKey: SecretKey(signature), info: utf8.encode('wfe-hello-v1'));

  @override
  Future<String> seal(String id, String secret, {required String reason, String? like}) async {
    final name = _name(id);
    final Uint8List challenge, signature;
    if (like == null) {
      challenge = Uint8List.fromList([for (var i = 0; i < 32; i++) _random.nextInt(256)]);
      await _keys.create(name);
      signature = await _keys.sign(name, challenge);
      if (!_same(signature, await _keys.sign(name, challenge))) {
        logWarn('biometrics', 'Windows Hello signs the same bytes differently');
        throw const BiometricCancelled('differs');
      }
    } else {
      challenge = base64.decode((jsonDecode(like) as Map)['challenge'] as String);
      signature = await _keys.sign(name, challenge);
    }
    final box = await _aes.encrypt(utf8.encode(secret), secretKey: await _keyOf(signature), aad: utf8.encode(id));
    return jsonEncode({'v': 1, 'challenge': base64.encode(challenge), 'box': base64.encode(box.concatenation())});
  }

  static bool _same(Uint8List a, Uint8List b) => a.isNotEmpty && base64.encode(a) == base64.encode(b);

  @override
  Future<String> open(String id, String sealed, {required String reason}) async {
    final json = jsonDecode(sealed) as Map;
    final signature = await _keys.sign(_name(id), base64.decode(json['challenge'] as String));
    final box = SecretBox.fromConcatenation(
      base64.decode(json['box'] as String),
      nonceLength: _aes.nonceLength,
      macLength: _aes.macAlgorithm.macLength,
    );
    try {
      return utf8.decode(await _aes.decrypt(box, secretKey: await _keyOf(signature), aad: utf8.encode(id)));
    } on SecretBoxAuthenticationError {
      // Another key under the same name: this one never opens it again.
      throw const BiometricsChanged();
    }
  }

  @override
  Future<void> drop(String id) => _keys.delete(_name(id));
}

class ChannelHelloKeys implements HelloKeys {
  const ChannelHelloKeys();

  static const _channel = MethodChannel('epic_wallet/hello');

  /// KeyCredentialStatus.NotFound.
  static const _notFound = '2';

  Future<T?> _call<T>(String method, [Map<String, Object>? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on PlatformException catch (e) {
      logInfo('biometrics', 'Windows Hello $method: ${e.code}');
      if (method == 'sign' && e.code == _notFound) throw const BiometricsChanged();
      throw BiometricCancelled(e.code);
    }
  }

  @override
  Future<bool> available() async => await _call<bool>('available') ?? false;

  @override
  Future<void> create(String name) => _call<void>('create', {'name': name});

  @override
  Future<Uint8List> sign(String name, Uint8List challenge) async =>
      (await _call<Uint8List>('sign', {'name': name, 'challenge': challenge}))!;

  @override
  Future<void> delete(String name) => _call<void>('delete', {'name': name});
}
