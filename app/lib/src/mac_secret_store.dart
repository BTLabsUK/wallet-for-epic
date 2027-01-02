// SPDX-License-Identifier: Apache-2.0
/// The secret store on macOS: every value in one entry of the login keychain.
///
/// Up to 26.12.3 flutter_secure_storage kept one entry per value. macOS ties each entry to the
/// signature of the app that made it, for good: a rewrite by another build changes the value and
/// not the owner. So entries of an ad-hoc signed build asked for the Mac's password one by one,
/// and again each time until "Always Allow". The one entry here is made by the signed app and
/// opens for every later build of the same team. Its name carries the Team ID, so a build
/// without one uses an entry of its own and cannot take over the signed app's.
///
/// The old entries ([oldService]) are copied and stay:
///  - [open], once per start, takes in every old value that macOS gives out without a dialog,
///    writes the one entry, reads it back and compares. A stop at any point leaves the old
///    entries as they were and either no new entry or a whole one.
///  - What needs a dialog is counted, and [askNow] asks for it in one go, once. After a refusal
///    macOS asks again only when a value is needed.
///  - A refused read throws [KeychainRefused]: never null, which would mean "nothing saved". A
///    value whose old entry exists but was never read is not written over.
///
/// Pure Dart: the keychain and the lock between processes come in through [MacKeychain] and
/// [StoreLock]; `mac_keychain.dart` has the real ones.
library;

import 'dart:async';
import 'dart:convert';

import 'log.dart';
import 'secret_store_api.dart';

/// macOS did not let the app at a keychain entry: the user refused, the keychain is locked, or a
/// dialog was needed and not allowed. [status] is the OSStatus.
class KeychainRefused implements Exception {
  const KeychainRefused(this.status);

  final int status;

  @override
  String toString() => 'KeychainRefused: $status';
}

/// The few calls into the login keychain. With `ask` false macOS shows no dialog and a call that
/// would need one throws [KeychainRefused].
abstract interface class MacKeychain {
  /// The Team ID the running app is signed with; empty for an ad-hoc signature.
  Future<String> team();

  /// The account names of [service]'s entries; needs no access to their values.
  Future<List<String>> accounts(String service);

  /// The value, or null when there is no such entry.
  Future<String?> read(String service, String account, {required bool ask});

  /// Changes the entry in one step, or adds it; it never deletes one to add it again.
  Future<void> write(String service, String account, String value, {required bool ask});

  /// Deletes the entry; nothing when there is none.
  Future<void> delete(String service, String account);
}

/// Runs [action] while no other process of the app changes the store.
abstract interface class StoreLock {
  Future<T> hold<T>(Future<T> Function() action);
}

/// The values, and the keys whose old entry does not hold the same: [apart]. A key in [apart]
/// without a value was deleted here while its old entry stayed. [asked]: keys whose old entry
/// the user was asked for and refused.
class _Content {
  _Content(this.values, this.apart, this.asked);

  _Content.empty() : this({}, {}, {});

  factory _Content.decode(String text) {
    final json = jsonDecode(text);
    if (json is! Map || json['v'] != 1) throw const FormatException('not a store of version 1');
    return _Content(
      (json['values'] as Map).cast<String, String>().map(MapEntry.new),
      {...(json['apart'] as List).cast<String>()},
      {...(json['asked'] as List).cast<String>()},
    );
  }

  final Map<String, String> values;
  final Set<String> apart;
  final Set<String> asked;

  String encode() => jsonEncode({'v': 1, 'values': values, 'apart': [...apart], 'asked': [...asked]});
}

class MacSecretStore implements SecretStore {
  MacSecretStore({required this._keychain, required this._lock, DateTime Function()? now}) : _now = now ?? DateTime.now;

  final MacKeychain _keychain;
  final StoreLock _lock;
  final DateTime Function() _now;

  /// flutter_secure_storage's service, one entry per value.
  static const String oldService = 'flutter_secure_storage_service';
  static const String service = 'uk.btlabs.btwallet.store';

  /// After a refusal no dialog follows for this long: one press of Unlock reads several values.
  static const Duration quietAfterRefusal = Duration(seconds: 5);

  /// After this many refusals nothing asks again until the next start, so a read on a timer
  /// cannot bring the dialog back over and over.
  static const int maxRefusals = 3;

  String? _team;
  String get _account => _team!.isEmpty ? 'adhoc' : _team!;

  /// The old entries were taken in, in this run.
  bool _taken = false;

  /// The one entry could not be made or does not decode: this run works on the old entries, and
  /// the one entry stays as it is.
  bool _oldOnly = false;

  /// Old entries whose value needs a dialog and is not in the one entry.
  List<String> _waiting = [];

  /// Those of [_waiting] the user was not asked for yet.
  int _unasked = 0;
  bool _entryWaits = false;

  bool _starting = false;
  DateTime? _refusedAt;
  int _refusals = 0;

  // Every operation runs alone in this process; [_lock] keeps other processes out of a change.
  Future<void> _last = Future.value();

  Future<T> _turn<T>(Future<T> Function() action) {
    final next = _last.then((_) => action());
    _last = next.then<void>((_) {}, onError: (_) {});
    return next;
  }

  /// At start, before the first read: takes in the old entries without a dialog. Returns how many
  /// dialogs macOS would show for the rest that the user was not asked for before.
  Future<int> open() => _turn(() async {
    try {
      await _takeIn();
    } on KeychainRefused {
      _entryWaits = true;
    }
    return _entryWaits ? 1 : _unasked;
  });

  /// Asks for what [open] left, one dialog after the other, and stops at the first refusal. Until
  /// [started] nothing asks again.
  Future<void> askNow() => _turn(() async {
    _starting = true;
    try {
      if (_entryWaits) {
        // Mostly a locked keychain: one password opens it, and the rest needs no dialog.
        await _ask(() => _keychain.read(service, _account, ask: true));
        await _takeIn();
        _entryWaits = false;
      }
      for (final key in [..._waiting]) {
        final value = await _readOld(key, ask: true);
        if (value != null) await _adopt(key, value);
        _waiting.remove(key);
      }
    } on KeychainRefused catch (e) {
      logWarn('secrets', 'keychain refused (${e.status}); ${_waiting.length} old entries not read');
      await _noteAsked();
    }
  });

  /// Notes the refused keys, so [open] does not bring them up at every start.
  Future<void> _noteAsked() async {
    if (_entryWaits || _waiting.isEmpty) return;
    try {
      await _lock.hold(() async {
        final raw = await _keychain.read(service, _account, ask: false);
        await _save(_decode(raw)..asked.addAll(_waiting), raw);
      });
    } on Object catch (e) {
      logWarn('secrets', 'refused entries not noted: $e');
    }
  }

  /// The first screen is up: a value that is needed from here on may ask again.
  void started() => _starting = false;

  @override
  Future<String?> read(String key) => _turn(() async {
    final content = await _content();
    if (content == null) return _readOld(key, ask: true);
    final value = content.values[key];
    if (value != null || content.apart.contains(key)) return value;
    // Not taken in: refused so far, or written by another build since the start.
    final old = await _readOld(key, ask: true);
    if (old != null) await _adopt(key, old);
    return old;
  });

  @override
  Future<void> write(String key, String value) => _turn(() async {
    if (await _content() == null) return _keychain.write(oldService, key, value, ask: true);
    await _change(key, value);
  });

  @override
  Future<void> delete(String key) => _turn(() async {
    if (await _content() == null) return _keychain.delete(oldService, key);
    await _change(key, null);
  });

  /// The one entry's content, asked for when macOS wants a dialog (a locked keychain); null when
  /// this run works on the old entries.
  Future<_Content?> _content() async {
    if (_oldOnly) return null;
    String? raw;
    try {
      if (!_taken) await _takeIn();
      if (_oldOnly) return null;
      raw = await _keychain.read(service, _account, ask: false);
    } on KeychainRefused {
      raw = await _ask(() => _keychain.read(service, _account, ask: true));
      if (!_taken) await _takeIn();
      if (_oldOnly) return null;
      raw = await _keychain.read(service, _account, ask: false);
    }
    return _decode(raw);
  }

  _Content _decode(String? raw) => raw == null ? _Content.empty() : _Content.decode(raw);

  /// Runs a call that may show a dialog, unless one was refused a moment ago.
  Future<T> _ask<T>(Future<T> Function() call) async {
    final at = _refusedAt;
    if (at != null && (_starting || _refusals >= maxRefusals || _now().difference(at) < quietAfterRefusal)) {
      throw const KeychainRefused(-25308);
    }
    try {
      return await call();
    } on KeychainRefused {
      _refusedAt = _now();
      _refusals++;
      rethrow;
    }
  }

  /// An old entry's value; null when there is none.
  Future<String?> _readOld(String key, {required bool ask}) async {
    try {
      return await _keychain.read(oldService, key, ask: false);
    } on KeychainRefused {
      if (!ask) rethrow;
      return _ask(() => _keychain.read(oldService, key, ask: true));
    }
  }

  /// Copies into the one entry every old value that opens without a dialog and is missing there or
  /// differs. A difference means 26.12.3 or older ran since and changed it: [_mirror] keeps the
  /// two equal, or the key is in [_Content.apart].
  Future<void> _takeIn() => _lock.hold(() async {
    _team ??= await _keychain.team();
    final raw = await _keychain.read(service, _account, ask: false);
    final _Content content;
    try {
      content = _decode(raw);
    } on Object catch (e) {
      logWarn('secrets', 'the store entry does not decode (${e.runtimeType}); using the old entries');
      _oldOnly = true;
      return;
    }
    final waiting = <String>[];
    var copied = 0;
    for (final key in await _keychain.accounts(oldService)) {
      if (content.apart.contains(key)) continue;
      final String? old;
      try {
        old = await _keychain.read(oldService, key, ask: false);
      } on KeychainRefused {
        if (!content.values.containsKey(key)) waiting.add(key);
        continue;
      }
      if (old == null || content.values[key] == old) continue;
      _put(content, key, old);
      copied++;
    }
    if (copied > 0) {
      try {
        await _save(content, raw);
      } on Object catch (e) {
        // Nothing is lost: the old entries hold it all, and so did the one entry before this.
        logWarn('secrets', 'old entries not copied ($e)');
        _oldOnly = raw == null;
        if (_oldOnly) return;
      }
    }
    _waiting = waiting;
    _unasked = waiting.where((k) => !content.asked.contains(k)).length;
    _taken = true;
    if (copied > 0 || waiting.isNotEmpty) {
      logInfo('secrets', 'old keychain entries: $copied copied, ${waiting.length} need a dialog');
    }
  });

  /// Without a team the old entries are left alone ([_mirror]), so they no longer count.
  void _put(_Content content, String key, String old) {
    content.values[key] = old;
    content.asked.remove(key);
    if (_team!.isEmpty) content.apart.add(key);
  }

  /// Takes one old value in. The caller has the value either way.
  Future<void> _adopt(String key, String old) async {
    try {
      await _lock.hold(() async {
        final raw = await _keychain.read(service, _account, ask: false);
        final content = _decode(raw);
        if (content.values.containsKey(key) || content.apart.contains(key)) return;
        _put(content, key, old);
        await _save(content, raw);
      });
    } on Object catch (e) {
      logWarn('secrets', 'an old entry not copied yet: $e');
    }
  }

  /// Sets [key] to [value], or removes it for null.
  Future<void> _change(String key, String? value) async {
    // Never over a value nobody could read: a refusal here ends the write.
    final seen = (await _content())!;
    if (value != null && !seen.values.containsKey(key) && !seen.apart.contains(key)) await _readOld(key, ask: true);
    await _lock.hold(() async {
      // Read again under the lock: another process may have changed other keys.
      final raw = await _keychain.read(service, _account, ask: false);
      final content = _decode(raw);
      if (value != null && content.values[key] == value && !content.apart.contains(key)) return;
      // The first value ever, in a locked keychain: this is where macOS asks to unlock it.
      if (raw == null && value != null) await _save(content, null, ask: true);
      // What goes back into the old entry when the change fails: its content now, not before the lock.
      // One that cannot be read now stays as it is: nothing could put it back.
      String? before;
      var mirrored = false;
      try {
        before = await _readOld(key, ask: false);
        mirrored = await _mirror(key, value);
      } on KeychainRefused {
        // Not mirrored.
      }
      value == null ? content.values.remove(key) : content.values[key] = value;
      mirrored ? content.apart.remove(key) : content.apart.add(key);
      final next = content.encode();
      if (next == raw || raw == null && value == null && content.apart.isEmpty) return;
      try {
        await _save(content, raw ?? (value == null ? null : _Content.empty().encode()));
      } on Object {
        if (mirrored) await _mirror(key, before);
        rethrow;
      }
    });
    _waiting.remove(key);
  }

  /// REMOVE in the first release that nobody goes back from to 26.12.3 or older: the same change
  /// in the old entry, so that version finds the current state. Never a dialog. False when the old
  /// entry still holds something else.
  Future<bool> _mirror(String key, String? value) async {
    try {
      if (_team!.isEmpty) {
        // An entry made by an ad-hoc build would ask in the signed app.
        return value == null && !(await _keychain.accounts(oldService)).contains(key);
      }
      value == null
          ? await _keychain.delete(oldService, key)
          : await _keychain.write(oldService, key, value, ask: false);
      return true;
    } on KeychainRefused {
      return false;
    }
  }

  /// Writes [content] and reads it back. When it did not arrive whole, [before] goes back.
  Future<void> _save(_Content content, String? before, {bool ask = false}) async {
    final next = content.encode();
    try {
      await _keychain.write(service, _account, next, ask: false);
    } on KeychainRefused {
      if (!ask) rethrow;
      await _ask(() => _keychain.write(service, _account, next, ask: true));
    }
    if (await _keychain.read(service, _account, ask: false) == next) return;
    before == null
        ? await _keychain.delete(service, _account)
        : await _keychain.write(service, _account, before, ask: false);
    throw const SecretProtectError('the keychain did not keep the change');
  }
}
