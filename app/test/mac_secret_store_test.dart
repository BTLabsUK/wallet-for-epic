// SPDX-License-Identifier: Apache-2.0
// The macOS store (mac_secret_store.dart) on a fake login keychain that behaves as measured on a
// Mac with throwaway keychains: an entry belongs to the signature that made it, for good; another
// one's read or write needs a dialog, or fails with -25308 when none may show; a locked keychain
// lists its entries but gives and takes no value.
import 'dart:io';

import 'package:epic_wallet/src/mac_keychain.dart' show FileStoreLock;
import 'package:epic_wallet/src/mac_secret_store.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:flutter_test/flutter_test.dart';

const old = MacSecretStore.oldService;
const signed = 'TEAM123456';

/// The process was killed.
class Killed implements Exception {}

class Entry {
  Entry(this.value, this.owner);
  String value;
  final String owner;
  final Set<String> allowed = {};
}

/// The keychain itself; outlives the processes ([Mac]) that use it.
class Disk {
  final Map<(String, String), Entry> entries = {};
  bool locked = false;

  /// The answer to each dialog, in order; the last one stays. True is "Always Allow".
  List<bool> answers = [false];
  int dialogs = 0;

  void addOld(String key, String value, {String owner = signed}) => entries[(old, key)] = Entry(value, owner);
  String? oldValue(String key) => entries[(old, key)]?.value;
  Iterable<(String, String)> get ours => entries.keys.where((k) => k.$1 == MacSecretStore.service);

  bool answer() {
    dialogs++;
    return answers.length > 1 ? answers.removeAt(0) : answers.single;
  }
}

/// One running copy of the app, signed as [build] (its designated requirement).
class Mac implements MacKeychain {
  Mac(this.disk, {this.build = signed, String? team}) : _team = team ?? build;

  final Disk disk;
  final String build;
  final String _team;

  /// Killed before the change with this number; [after] kills right behind it instead.
  int? killAt;
  bool after = false;
  int changes = 0;

  /// The next read of an old entry fails, for once.
  bool failOldRead = false;

  /// What the next write of the one entry stores instead of its value.
  String? garble;

  @override
  Future<String> team() async => _team;

  @override
  Future<List<String>> accounts(String service) async => [
    for (final k in disk.entries.keys)
      if (k.$1 == service) k.$2,
  ];

  void _open(Entry? e, bool ask) {
    if (disk.locked) {
      if (!ask || !disk.answer()) throw const KeychainRefused(-25308);
      disk.locked = false;
    }
    if (e == null || e.owner == build || e.allowed.contains(build)) return;
    if (!ask || !disk.answer()) throw const KeychainRefused(-25308);
    e.allowed.add(build);
  }

  void _change(void Function() change) {
    final n = ++changes;
    if (n == killAt && !after) throw Killed();
    change();
    if (n == killAt) throw Killed();
  }

  @override
  Future<String?> read(String service, String account, {required bool ask}) async {
    await null;
    final e = disk.entries[(service, account)];
    if (e == null) return null;
    if (service == old && failOldRead) {
      failOldRead = false;
      throw const KeychainRefused(-25293);
    }
    _open(e, ask);
    return e.value;
  }

  @override
  Future<void> write(String service, String account, String value, {required bool ask}) async {
    await null;
    final e = disk.entries[(service, account)];
    _open(e, ask);
    final v = service == old ? value : garble ?? value;
    if (service != old) garble = null;
    _change(() => e == null ? disk.entries[(service, account)] = Entry(v, build) : e.value = v);
  }

  @override
  Future<void> delete(String service, String account) async {
    final e = disk.entries[(service, account)];
    if (e == null) return;
    if (e.owner != build) throw const KeychainRefused(-25244);
    _change(() => disk.entries.remove((service, account)));
  }
}

/// A lock between the stores of one test.
class Lock implements StoreLock {
  Future<void> _last = Future.value();

  @override
  Future<T> hold<T>(Future<T> Function() action) {
    final next = _last.then((_) => action());
    _last = next.then<void>((_) {}, onError: (_) {});
    return next;
  }
}

void main() {
  late Disk disk;
  late Lock lock;
  DateTime now = DateTime(2026, 12, 28);
  MacSecretStore start([Mac? mac]) => MacSecretStore(keychain: mac ?? Mac(disk), lock: lock, now: () => now);

  // What a wallet of 26.12.2 has: its settings, the store prefix and the sealed seed.
  const wallet = {
    'desk.settings': '{"lang":"pl"}',
    'lepic:mainnet:storePrefix': 'ab12',
    'lepic:mainnet:ab12:seed': 'sealed',
  };

  setUp(() {
    disk = Disk();
    lock = Lock();
    now = DateTime(2026, 12, 28);
  });

  Future<void> opens(MacSecretStore store) async {
    for (final e in wallet.entries) {
      expect(await store.read(e.key), e.value, reason: e.key);
    }
  }

  group('update from one entry per value', () {
    test('signed before: no dialog, one entry, the old ones stay, a second start too', () async {
      wallet.forEach(disk.addOld);
      for (var i = 0; i < 2; i++) {
        final store = start();
        expect(await store.open(), 0);
        await opens(store);
      }
      expect(disk.dialogs, 0);
      expect(disk.ours, [(MacSecretStore.service, signed)]);
      expect({for (final k in wallet.keys) k: disk.oldValue(k)}, wallet);
    });

    test('a later build of the same team reads it without the old entries', () async {
      wallet.forEach(disk.addOld);
      await start().open();
      disk.entries.removeWhere((k, _) => k.$1 == old);
      final store = start();
      expect(await store.open(), 0);
      await opens(store);
    });

    test('a kill at any change leaves a wallet that opens', () async {
      for (final after in [false, true]) {
        for (var n = 1; n <= 8; n++) {
          disk = Disk();
          wallet.forEach(disk.addOld);
          final killed = Mac(disk)
            ..killAt = n
            ..after = after;
          final store = start(killed);
          try {
            await store.open();
            await store.write('desk.settings', '{"lang":"de"}');
            await store.write('desk.new', 'x');
            await store.delete('desk.new');
          } on Killed {
            // Gone.
          }
          final next = start();
          expect(await next.open(), 0);
          expect(await next.read('lepic:mainnet:storePrefix'), 'ab12');
          expect(await next.read('lepic:mainnet:ab12:seed'), 'sealed');
          expect(await next.read('desk.settings'), anyOf('{"lang":"pl"}', '{"lang":"de"}'), reason: 'kill $n');
          expect(disk.dialogs, 0);
        }
      }
    });

    test('a copy that reads back differently is not used', () async {
      wallet.forEach(disk.addOld);
      final store = start(Mac(disk)..garble = '{"v":1,"val');
      expect(await store.open(), 0);
      await opens(store);
      expect(disk.ours, isEmpty);
      await store.write('desk.settings', 'new');
      expect(disk.oldValue('desk.settings'), 'new');
      // The next start copies.
      final next = start();
      await next.open();
      expect(await next.read('desk.settings'), 'new');
      expect(disk.ours, hasLength(1));
    });

    test('an entry that does not decode is left alone; the old ones serve', () async {
      wallet.forEach(disk.addOld);
      disk.entries[(MacSecretStore.service, signed)] = Entry('broken', signed);
      final store = start();
      expect(await store.open(), 0);
      await opens(store);
      await store.write('desk.settings', 'new');
      expect(disk.entries[disk.ours.single]!.value, 'broken');
    });
  });

  group('entries that need a dialog', () {
    setUp(() => wallet.forEach((k, v) => disk.addOld(k, v, owner: 'adhoc-1')));

    test('asked in one go, then never again', () async {
      disk.answers = [true];
      final store = start();
      expect(await store.open(), 3);
      expect(disk.dialogs, 0, reason: 'nothing before the line in the app');
      await store.askNow();
      store.started();
      expect(disk.dialogs, 3);
      await opens(store);
      final next = start();
      expect(await next.open(), 0);
      await opens(next);
      expect(disk.dialogs, 3);
    });

    test('Deny: an error, never "nothing saved"; no more dialogs in the start', () async {
      final store = start();
      await store.open();
      await store.askNow();
      expect(disk.dialogs, 1);
      for (final k in wallet.keys) {
        await expectLater(store.read(k), throwsA(isA<KeychainRefused>()));
      }
      expect(disk.dialogs, 1);
    });

    test('after Deny a needed value asks again; the start does not', () async {
      final first = start();
      await first.open();
      await first.askNow();
      final store = start();
      expect(await store.open(), 0);
      store.started();
      disk.answers = [true];
      expect(await store.read('lepic:mainnet:storePrefix'), 'ab12');
      expect(disk.dialogs, 2);
    });

    test('a read on a timer cannot bring the dialog back over and over', () async {
      final store = start();
      await store.open();
      await store.askNow();
      store.started();
      for (var i = 0; i < 20; i++) {
        now = now.add(const Duration(minutes: 1));
        await expectLater(store.read('desk.settings'), throwsA(isA<KeychainRefused>()));
      }
      expect(disk.dialogs, MacSecretStore.maxRefusals);
    });

    test('a value nobody could read is not written over', () async {
      final store = start();
      await store.open();
      await store.askNow();
      await expectLater(store.write('lepic:mainnet:storePrefix', 'cd34'), throwsA(isA<KeychainRefused>()));
      await store.write('desk.new', 'x');
      expect(await store.read('desk.new'), 'x');
      expect(disk.oldValue('lepic:mainnet:storePrefix'), 'ab12');
    });

    test('deleted here while macOS keeps the old entry: stays deleted', () async {
      final store = start();
      await store.open();
      await store.delete('desk.settings');
      expect(disk.oldValue('desk.settings'), isNotNull);
      expect(await store.read('desk.settings'), isNull);
      final next = start();
      await next.open();
      expect(await next.read('desk.settings'), isNull);
      expect(disk.dialogs, 0);
    });
  });

  group('a locked keychain', () {
    test('at the first start after the update: an error, then all is there once unlocked', () async {
      wallet.forEach(disk.addOld);
      disk.locked = true;
      final store = start();
      expect(await store.open(), greaterThan(0));
      await store.askNow();
      await expectLater(store.read('lepic:mainnet:storePrefix'), throwsA(isA<KeychainRefused>()));
      disk.locked = false;
      final next = start();
      expect(await next.open(), 0);
      await opens(next);
    });

    test('later: one password opens all', () async {
      wallet.forEach(disk.addOld);
      await start().open();
      disk
        ..locked = true
        ..answers = [true];
      final store = start();
      expect(await store.open(), 1);
      await store.askNow();
      await opens(store);
      expect(disk.dialogs, 1);
    });

    test('while the app runs: a read throws, and nothing is lost', () async {
      wallet.forEach(disk.addOld);
      final store = start();
      await store.open();
      store.started();
      disk.locked = true;
      await expectLater(store.read('desk.settings'), throwsA(isA<KeychainRefused>()));
      await expectLater(store.write('desk.settings', 'x'), throwsA(isA<KeychainRefused>()));
      disk.locked = false;
      await opens(store);
    });

    test('a fresh install writes its first value after the unlock', () async {
      disk
        ..locked = true
        ..answers = [true];
      final store = start();
      expect(await store.open(), 0);
      await store.write('desk.settings', 'x');
      expect(await store.read('desk.settings'), 'x');
      expect(disk.oldValue('desk.settings'), 'x');
      expect(disk.dialogs, 1);
    });
  });

  group('back to 26.12.3 and forward again', () {
    test('the old version finds the current values, and its changes come back', () async {
      wallet.forEach(disk.addOld);
      final store = start();
      await store.open();
      await store.write('desk.settings', 'new');
      await store.write('desk.added', '1');
      expect(disk.oldValue('desk.settings'), 'new');
      expect(disk.oldValue('desk.added'), '1');
      disk.entries[(old, 'desk.settings')]!.value = 'by 26.12.3';
      disk.addOld('desk.other', '2');
      final next = start();
      expect(await next.open(), 0);
      expect(await next.read('desk.settings'), 'by 26.12.3');
      expect(await next.read('desk.other'), '2');
    });

    test('an old entry that could not follow a change does not undo it', () async {
      wallet.forEach((k, v) => disk.addOld(k, v, owner: 'adhoc-1'));
      disk.answers = [true];
      final store = start();
      await store.open();
      await store.askNow();
      for (final e in disk.entries.values) {
        e.allowed.clear();
      }
      final dialogs = disk.dialogs;
      await store.write('desk.settings', 'new');
      expect(disk.oldValue('desk.settings'), wallet['desk.settings']);
      final next = start();
      expect(await next.open(), 0);
      expect(await next.read('desk.settings'), 'new');
      expect(disk.dialogs, dialogs);
    });
  });

  group('changes do not lose each other', () {
    test('two processes write at the same time', () async {
      wallet.forEach(disk.addOld);
      final a = start(), b = start();
      await Future.wait([a.open(), b.open()]);
      await Future.wait([
        for (var i = 0; i < 10; i++) ...[a.write('a$i', '$i'), b.write('b$i', '$i')],
      ]);
      final next = start();
      await next.open();
      disk.entries.removeWhere((k, _) => k.$1 == old);
      for (var i = 0; i < 10; i++) {
        expect(await next.read('a$i'), '$i');
        expect(await next.read('b$i'), '$i');
      }
      await opens(next);
    });

    test('a write that fails leaves the content whole, here and in the old entry', () async {
      wallet.forEach(disk.addOld);
      final mac = Mac(disk);
      final store = start(mac);
      await store.open();
      final before = disk.entries[disk.ours.single]!.value;
      mac.garble = 'cut';
      await expectLater(store.write('desk.settings', 'x'), throwsA(isA<SecretProtectError>()));
      expect(disk.entries[disk.ours.single]!.value, before);
      expect(disk.oldValue('desk.settings'), wallet['desk.settings']);
      await opens(store);
    });

    test("a write that fails does not undo another process's change", () async {
      wallet.forEach(disk.addOld);
      final mac = Mac(disk);
      final a = start(), b = start(mac);
      await Future.wait([a.open(), b.open()]);
      final first = a.write('desk.settings', 'a');
      mac.garble = 'cut';
      await expectLater(b.write('desk.settings', 'b'), throwsA(isA<SecretProtectError>()));
      await first;
      expect(disk.oldValue('desk.settings'), 'a');
      final next = start();
      await next.open();
      expect(await next.read('desk.settings'), 'a');
    });

    test('an old entry that cannot be read is left alone, also when the write fails', () async {
      wallet.forEach(disk.addOld);
      final mac = Mac(disk);
      final store = start(mac);
      await store.open();
      mac
        ..failOldRead = true
        ..garble = 'cut';
      await expectLater(store.write('desk.settings', 'x'), throwsA(isA<SecretProtectError>()));
      expect(disk.oldValue('desk.settings'), wallet['desk.settings']);
      mac.failOldRead = true;
      await store.write('desk.settings', 'y');
      final next = start();
      await next.open();
      expect(await next.read('desk.settings'), 'y');
    });

    test('the lock file keeps a second holder out', () async {
      final dir = await Directory.systemTemp.createTemp('store-lock');
      addTearDown(() => dir.delete(recursive: true));
      final file = '${dir.path}/secrets.lock';
      // Another process, since a process never waits for its own lock.
      final script = File('${dir.path}/hold.py')
        ..writeAsStringSync('import fcntl,sys,time\nf=open(sys.argv[1],"a")\nfcntl.lockf(f,fcntl.LOCK_EX)\nprint("held",flush=True)\ntime.sleep(0.6)\n');
      final other = await Process.start('python3', [script.path, file]);
      await other.stdout.first;
      final watch = Stopwatch()..start();
      await FileStoreLock(() async => dir.path).hold(() async {});
      expect(watch.elapsedMilliseconds, greaterThan(300));
      await other.exitCode;
    }, skip: Platform.isWindows);
  });

  group('a build without a Team ID', () {
    test('has an entry of its own and leaves the old ones as they are', () async {
      wallet.forEach(disk.addOld);
      await start().open();
      disk.answers = [true];
      final dev = start(Mac(disk, build: 'adhoc-9', team: ''));
      expect(await dev.open(), 3);
      await dev.askNow();
      await opens(dev);
      await dev.write('desk.settings', 'dev');
      await dev.write('dev.only', '1');
      expect(disk.oldValue('desk.settings'), wallet['desk.settings']);
      expect(disk.oldValue('dev.only'), isNull);
      final dialogs = disk.dialogs;
      final store = start();
      expect(await store.open(), 0);
      await opens(store);
      expect(disk.dialogs, dialogs);
    });
  });
}
