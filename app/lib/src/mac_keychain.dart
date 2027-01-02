// SPDX-License-Identifier: Apache-2.0
/// The macOS halves of `mac_secret_store.dart`: the login keychain over `Keychain.swift`, and a
/// lock file in the data folder that keeps a second process of the app out of a change.
library;

import 'dart:io';

import 'package:flutter/services.dart';

import 'log.dart';
import 'mac_secret_store.dart';

class ChannelMacKeychain implements MacKeychain {
  const ChannelMacKeychain();

  static const _channel = MethodChannel('epic_wallet/keychain');

  Future<T?> _call<T>(String method, [Map<String, Object>? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on PlatformException catch (e) {
      throw KeychainRefused(int.tryParse(e.code) ?? 0);
    }
  }

  @override
  Future<String> team() async => await _call<String>('team') ?? '';

  @override
  Future<List<String>> accounts(String service) async =>
      (await _call<List<Object?>>('accounts', {'service': service}) ?? const []).cast<String>();

  @override
  Future<String?> read(String service, String account, {required bool ask}) =>
      _call<String>('read', {'service': service, 'account': account, 'ask': ask});

  @override
  Future<void> write(String service, String account, String value, {required bool ask}) =>
      _call<void>('write', {'service': service, 'account': account, 'value': value, 'ask': ask});

  @override
  Future<void> delete(String service, String account) =>
      _call<void>('delete', {'service': service, 'account': account});
}

/// An advisory lock on `secrets.lock` in the data folder; the system drops it when the process
/// ends. Without a usable file the change goes on unlocked: a full disk must not stop the wallet.
class FileStoreLock implements StoreLock {
  const FileStoreLock(this._directory);

  final Future<String> Function() _directory;

  @override
  Future<T> hold<T>(Future<T> Function() action) async {
    RandomAccessFile? file;
    try {
      final path = '${await _directory()}${Platform.pathSeparator}secrets.lock';
      file = await File(path).open(mode: FileMode.append);
      await file.lock(FileLock.blockingExclusive);
    } on Object catch (e) {
      logWarn('secrets', 'store not locked: ${e is FileSystemException ? e.osError?.errorCode : e.runtimeType}');
    }
    try {
      return await action();
    } finally {
      // Closing drops the lock.
      await file?.close();
    }
  }
}
