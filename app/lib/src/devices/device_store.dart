// SPDX-License-Identifier: Apache-2.0
/// Where a wallet's [DeviceBook] is kept: one JSON value in the app's [SecretStore], keyed by
/// chain and wallet like the other per-wallet app data (`phone.tor_receiving.<chain>.<wallet>`).
library;

import 'dart:convert';

import '../log.dart';
import '../models.dart' show Chain;
import '../secret_store_api.dart';
import 'device_model.dart';

class DeviceStore {
  DeviceStore(this._store, {required Chain chain, String? walletId}) : key = keyFor(chain, walletId);

  final SecretStore _store;
  final String key;

  static String keyFor(Chain chain, String? walletId) => 'devices.${chain.name}.${walletId ?? 'legacy'}';

  /// The store could not be read: what [load] returned is a stand-in, and [save] leaves the
  /// stored book alone rather than overwrite links it could not see.
  bool _unreadable = false;

  /// The stored book, or a fresh one named [defaultName] (a new device id) when there is none
  /// or it does not read; [withCode] adds the new id's short code to the name. With [keep]
  /// (the wallet's own service) a fresh book is saved when nothing was stored, so the device keeps
  /// its id and name from one open to the next; a read-only peek leaves the store as it was.
  Future<DeviceBook> load({required String defaultName, String Function(String name, String code)? withCode, bool keep = false}) async {
    final String? raw;
    try {
      raw = await _store.read(key);
    } catch (e) {
      // A keyring that is locked or missing: no linked devices this run, nothing lost.
      logWarn('devices', 'linked devices not readable: ${e.runtimeType}');
      _unreadable = true;
      return DeviceBook.fresh(defaultName, withCode: withCode);
    }
    _unreadable = false;
    if (raw != null) {
      try {
        final book = DeviceBook.fromJson(jsonDecode(raw));
        if (book != null) return book;
      } on FormatException {
        // Falls through to a fresh book.
      }
      logWarn('devices', 'stored linked devices did not read; starting fresh');
      return DeviceBook.fresh(defaultName, withCode: withCode);
    }
    // Kept at once: a device not linked yet must not get a new id and name each time the
    // wallet opens, or the name shown here differs from the one the other device saw.
    final fresh = DeviceBook.fresh(defaultName, withCode: withCode);
    if (!keep) return fresh;
    try {
      await save(fresh);
    } catch (e) {
      logWarn('devices', 'new device name not saved: ${e.runtimeType}');
    }
    return fresh;
  }

  Future<void> save(DeviceBook book) async {
    if (_unreadable) return;
    await _store.write(key, jsonEncode(book.toJson()));
  }

  /// Forgets everything (the wallet was deleted).
  Future<void> clear() => _store.delete(key);
}
