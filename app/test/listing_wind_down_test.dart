// SPDX-License-Identifier: Apache-2.0
// The wind-down of the listings an earlier version made (listing_wind_down.dart): a wallet that
// was listed at a paired service leaves it with no screen, keeps reading the listing address for
// 7 days, then deletes the stored record. A record that does not read, a store that cannot be
// read and a wallet that never had a listing must neither fail nor lose what is stored.
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;
import 'package:epic_wallet/src/listing_wind_down.dart';
import 'package:epic_wallet/src/pairing_fake.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

const _address = 'esZiRUEzSveopWLetnKQRyLmuxGPf6QdDGgJZc2bgoJMDxcEnYba@relay.example:443';
const _dkey = '027bc02d1c66a7b3a887de49f7770b16e846a6b7de832c309aa9c1dbaa125f4816';
const _handle = '49d384f5a873d89120ba91987e3c716f';
const _issued = 1799999990;

/// The unlist of [_address] at [_dkey] with [_handle], issued at [_issued] on mainnet, before
/// its signature: written out, so a change of the layout fails here.
const _unsignedHex =
    '01000103'
    '02000100'
    '030046'
    '65735a695255457a5376656f70574c65746e4b5152794c6d75784750663651644447674a5a633262676f4a4d44786345'
    '6e5962614072656c61792e6578616d706c653a343433'
    '040021027bc02d1c66a7b3a887de49f7770b16e846a6b7de832c309aa9c1dbaa125f4816'
    '05001049d384f5a873d89120ba91987e3c716f'
    '060008000000006b49d1f6';

const _der =
    '3045022100e9fe316a3105d98a91eb6817ce94ea1caea7fb6ac633787b62a914d044334834'
    '022005ddaeb99fff406cc72aea6c35f39f433888266d84212304d87c017636dd553d';

List<int> _bytes(String hex) => [for (var i = 0; i < hex.length; i += 2) int.parse(hex.substring(i, i + 2), radix: 16)];

String _hex(List<int> bytes) => [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();

/// The stored record of one listing, as the earlier version wrote it.
Map<String, Object?> _entry({
  String dkey = _dkey,
  String pairing = 'pairing-1',
  String handle = _handle,
  String state = 'joined',
  int? gen = 2,
  String? address = _address,
  List<Map<String, Object?>> retired = const [],
}) => {
  'dkey': dkey,
  'pairing': pairing,
  'handle': handle,
  'state': state,
  'gen': gen,
  'address': address,
  'retired': retired,
};

String _book(List<Map<String, Object?>> entries) => jsonEncode({'v': 1, 'entries': entries});

/// A pairing whose posts fail while [down].
class _Pairing extends FakePairing {
  _Pairing(super.session);

  bool down = false;
  int tries = 0;

  @override
  Future<void> postPayload({required String id, required List<int> bytes}) {
    tries++;
    if (down) throw const WalletError(kind: WalletErrorKind.transportFailed, message: 'relay not reached');
    return super.postPayload(id: id, bytes: bytes);
  }
}

class _Session extends FakeWalletSession {
  @override
  // ignore: overridden_fields
  late final _Pairing pairing = _Pairing(this);
}

/// A store that cannot be read while [locked], and counts what is written to it.
class _Store extends MemorySecretStore {
  bool locked = false;
  int writes = 0;
  int deletes = 0;

  @override
  Future<String?> read(String key) {
    if (locked) throw StateError('keystore locked');
    return super.read(key);
  }

  @override
  Future<void> write(String key, String value) {
    writes++;
    return super.write(key, value);
  }

  @override
  Future<void> delete(String key) {
    deletes++;
    return super.delete(key);
  }
}

void main() {
  final key = ListingWindDown.keyFor(Chain.mainnet, 'w1');
  late _Session session;
  late _Store store;
  late DateTime now;
  late bool online;
  late int received;

  ListingWindDown windDown({WalletSession? Function()? open}) => ListingWindDown(
    session: open ?? () => session,
    store: store,
    chain: Chain.mainnet,
    walletId: 'w1',
    online: () => online,
    onReceived: () => received++,
    clock: () => now,
  );

  /// The stored entries, or null once the record is deleted.
  List<Map<String, Object?>>? stored() {
    final raw = store.values[key];
    if (raw == null) return null;
    return [for (final e in (jsonDecode(raw) as Map)['entries'] as List) (e as Map).cast<String, Object?>()];
  }

  setUp(() {
    now = DateTime.fromMillisecondsSinceEpoch(_issued * 1000);
    session = _Session();
    session.pairing.clock = () => now;
    store = _Store();
    online = true;
    received = 0;
  });

  test('the record is stored where the earlier version wrote it', () {
    expect(ListingWindDown.keyFor(Chain.mainnet, 'w1'), 'directory.mainnet.w1');
    expect(ListingWindDown.keyFor(Chain.floonet, null), 'directory.floonet.legacy');
  });

  test('the unlist bytes: the fields in tag order, then the signature field', () {
    final unsigned = unlistUnsigned(net: 0, address: _address, serviceKey: _bytes(_dkey), handle: _bytes(_handle), issued: _issued);
    expect(_hex(unsigned), _unsignedHex);
    expect(_hex(unlistSigned(unsigned, _bytes(_der))), '${_unsignedHex}ff0047$_der');
    expect(domainUnlist, 'epic-unlist/1');
    expect(_hex(unlistUnsigned(net: 1, address: 'a', serviceKey: const [2], handle: const [3], issued: 1)),
        '010001030200010103000161040001020500010306000800000000 00000001'.replaceAll(' ', ''));
  });

  test('a listed wallet leaves its service, is read for 7 days more, then the record is deleted', () async {
    final rec = session.pairing.seedPaired(name: 'Names', id: 'pairing-1');
    store.values[key] = _book([_entry()]);
    final w = windDown();

    await w.run();
    // The unlist, signed by the listing key of this service at the listed generation.
    final unsigned = Uint8List.fromList(_bytes(_unsignedHex));
    final sig = sha256.convert([...utf8.encode('$_dkey 2 epic-unlist/1 '), ...unsigned]).bytes;
    expect(session.pairing.posted, hasLength(1));
    expect(session.pairing.posted.single.id, rec.id);
    expect(_hex(session.pairing.posted.single.bytes), '${_unsignedHex}ff0020${_hex(sig)}');
    // No longer listed; the address is read until the window ends.
    final e = stored()!.single;
    expect(e['state'], 'notJoined');
    expect(e['gen'], isNull);
    expect(e['address'], isNull);
    expect(e.containsKey('leaveSince'), isFalse);
    expect(e['retired'], [
      {'gen': 2, 'address': _address, 'until': now.add(listingDrainWindow).millisecondsSinceEpoch},
    ]);
    expect(session.fakeListing.drains, [(_dkey, 2)]);
    expect(w.done, isFalse);

    // Later passes only read.
    now = now.add(const Duration(days: 3));
    await w.run();
    now = now.add(const Duration(days: 4)).subtract(const Duration(seconds: 1));
    await w.run();
    expect(session.pairing.posted, hasLength(1));
    expect(session.fakeListing.drains, hasLength(3));
    expect(stored(), hasLength(1));

    // Past the window: one last read, then nothing is left.
    now = now.add(const Duration(seconds: 2));
    await w.run();
    expect(session.fakeListing.drains, hasLength(4));
    expect(stored(), isNull);
    expect(w.done, isTrue);
    await w.run();
    expect(session.fakeListing.drains, hasLength(4));
    expect(session.pairing.posted, hasLength(1));
    expect(received, 0);
  });

  test('a wallet opened again after it left goes on reading, and posts nothing more', () async {
    session.pairing.seedPaired(name: 'Names', id: 'pairing-1');
    store.values[key] = _book([_entry()]);
    await windDown().run();
    expect(session.pairing.posted, hasLength(1));

    now = now.add(const Duration(days: 1));
    final again = windDown();
    await again.run();
    expect(session.pairing.posted, hasLength(1));
    expect(session.fakeListing.drains, [(_dkey, 2), (_dkey, 2)]);
    expect(again.done, isFalse);
  });

  test('a payment that arrives at a listing address is reported, once per pass', () async {
    session.pairing.seedPaired(name: 'Names', id: 'pairing-1');
    store.values[key] = _book([
      _entry(retired: [
        {'gen': 1, 'address': 'old', 'until': now.add(const Duration(days: 2)).millisecondsSinceEpoch},
      ]),
    ]);
    session.fakeListing.reports[(_dkey, 1)] = const PaymentsDrainReport(received: 1);
    session.fakeListing.reports[(_dkey, 2)] = const PaymentsDrainReport(finalized: 1);
    await windDown().run();
    expect(session.fakeListing.drains, [(_dkey, 1), (_dkey, 2)]);
    expect(received, 1);
  });

  test('a listing whose pairing is gone or ended is retired with no post, and still read', () async {
    session.pairing.seedPaired(
      name: 'Ended',
      id: 'pairing-2',
      state: PairingState.ended,
      endedReason: PairingEndReason.unpaired,
    );
    const other = '03aa';
    store.values[key] = _book([_entry(), _entry(dkey: other, pairing: 'pairing-2', gen: 5, address: 'second')]);
    final w = windDown();
    await w.run();
    expect(session.pairing.tries, 0);
    final until = now.add(listingDrainWindow).millisecondsSinceEpoch;
    expect([for (final e in stored()!) e['state']], ['notJoined', 'notJoined']);
    expect(stored()![0]['retired'], [
      {'gen': 2, 'address': _address, 'until': until},
    ]);
    expect(stored()![1]['retired'], [
      {'gen': 5, 'address': 'second', 'until': until},
    ]);
    expect(session.fakeListing.drains, [(_dkey, 2), (other, 5)]);

    now = now.add(listingDrainWindow).add(const Duration(minutes: 1));
    await w.run();
    expect(stored(), isNull);
    expect(w.done, isTrue);
  });

  test('a post that fails is tried again; the listing is read all the while and retired after 7 days', () async {
    session.pairing.seedPaired(name: 'Names', id: 'pairing-1');
    session.pairing.down = true;
    store.values[key] = _book([_entry()]);
    final first = now;
    final w = windDown();

    await w.run();
    expect(session.pairing.tries, 1);
    expect(stored()!.single['state'], 'joined');
    expect(stored()!.single['leaveSince'], first.millisecondsSinceEpoch);
    expect(session.fakeListing.drains, [(_dkey, 2)]);

    // The first try counts, also for a wallet opened again.
    now = now.add(const Duration(days: 6));
    final again = windDown();
    await again.run();
    expect(session.pairing.tries, 2);
    expect(stored()!.single['state'], 'joined');
    expect(stored()!.single['leaveSince'], first.millisecondsSinceEpoch);

    // The relay answers again: the wallet leaves, and is read 7 days from now.
    session.pairing.down = false;
    now = now.add(const Duration(hours: 1));
    await again.run();
    expect(session.pairing.posted, hasLength(1));
    expect(stored()!.single['state'], 'notJoined');
    expect((stored()!.single['retired']! as List).single, {
      'gen': 2,
      'address': _address,
      'until': now.add(listingDrainWindow).millisecondsSinceEpoch,
    });
  });

  test('a post that never goes through: the listing is retired 7 days after the first try', () async {
    session.pairing.seedPaired(name: 'Names', id: 'pairing-1');
    session.pairing.down = true;
    store.values[key] = _book([_entry()]);
    final w = windDown();
    await w.run();
    now = now.add(listingDrainWindow);
    await w.run();
    expect(session.pairing.tries, 2);
    expect(session.pairing.posted, isEmpty);
    final e = stored()!.single;
    expect(e['state'], 'notJoined');
    expect(e.containsKey('leaveSince'), isFalse);
    expect((e['retired']! as List).single, {
      'gen': 2,
      'address': _address,
      'until': now.add(listingDrainWindow).millisecondsSinceEpoch,
    });

    // Read for 7 days more, then dropped.
    now = now.add(listingDrainWindow).add(const Duration(seconds: 1));
    await w.run();
    expect(stored(), isNull);
    expect(w.done, isTrue);
  });

  test('a stored handle that does not read cannot be posted: retired at once, still read', () async {
    session.pairing.seedPaired(name: 'Names', id: 'pairing-1');
    store.values[key] = _book([_entry(handle: 'not hex')]);
    await windDown().run();
    expect(session.pairing.tries, 0);
    expect(stored()!.single['state'], 'notJoined');
    expect(session.fakeListing.drains, [(_dkey, 2)]);
  });

  test('a listing that could not be read at the end of its window is kept until it is read', () async {
    final past = now.subtract(const Duration(hours: 1)).millisecondsSinceEpoch;
    store.values[key] = _book([
      _entry(state: 'notJoined', gen: null, address: null, retired: [
        {'gen': 2, 'address': _address, 'until': past},
      ]),
    ]);
    final w = windDown();

    // The listing answers with an error.
    session.fakeListing.failures[(_dkey, 2)] = const WalletError(kind: WalletErrorKind.transportFailed, message: 'relay not reached');
    await w.run();
    expect(stored(), hasLength(1));
    // The call fails as a whole.
    session.fakeListing.failures.clear();
    session.fakeListing.drainFailure = const WalletError(kind: WalletErrorKind.transportFailed, message: 'no epicbox');
    await w.run();
    expect(stored(), hasLength(1));
    expect(w.done, isFalse);

    await w.run();
    expect(stored(), isNull);
    expect(w.done, isTrue);
    expect(session.pairing.tries, 0);
  });

  test('older generations of a listing are read too, each dropped after its own window', () async {
    session.pairing.seedPaired(name: 'Names', id: 'pairing-1');
    store.values[key] = _book([
      _entry(gen: 3, retired: [
        {'gen': 1, 'address': 'first', 'until': now.subtract(const Duration(days: 1)).millisecondsSinceEpoch},
        {'gen': 2, 'address': 'second', 'until': now.add(const Duration(days: 1)).millisecondsSinceEpoch},
      ]),
    ]);
    await windDown().run();
    expect(session.fakeListing.drains, [(_dkey, 1), (_dkey, 2), (_dkey, 3)]);
    expect([for (final r in stored()!.single['retired']! as List) (r as Map)['gen']], [2, 3]);
  });

  test('more listings than one call takes are read in batches of 16', () async {
    store.values[key] = _book([
      for (var i = 0; i < 20; i++)
        _entry(dkey: '02${i.toRadixString(16).padLeft(2, '0')}', pairing: 'gone-$i', gen: i, address: 'a$i'),
    ]);
    await windDown().run();
    expect([for (final b in session.fakeListing.batches) b.length], [listingDrainBatch, 4]);
    expect(session.fakeListing.drains, hasLength(20));
    expect(stored(), hasLength(20));
  });

  test('a wallet that never had a listing: one read, nothing posted, read or written', () async {
    final w = windDown();
    await w.run();
    expect(w.done, isTrue);
    await w.run();
    expect(store.writes, 0);
    expect(session.pairing.tries, 0);
    expect(session.fakeListing.batches, isEmpty);
    expect(store.values, isEmpty);
  });

  test('a record with no listing left, or a value that does not read, is deleted and nothing else happens', () async {
    for (final raw in [
      _book([]),
      'not json',
      '[]',
      '{"v":1}',
      '{"v":1,"entries":[7,{"dkey":1},{"pairing":"p","handle":"h"}]}',
    ]) {
      store.values[key] = raw;
      final w = windDown();
      await w.run();
      expect(store.values.containsKey(key), isFalse, reason: raw);
      expect(w.done, isTrue, reason: raw);
    }
    expect(store.writes, 0);
    expect(session.pairing.tries, 0);
    expect(session.fakeListing.batches, isEmpty);
  });

  test('an entry that is not listed and has nothing to read is dropped; odd fields do not fail', () async {
    store.values[key] = _book([
      _entry(state: 'notJoined', gen: null, address: null),
      {'dkey': _dkey, 'pairing': 'pairing-1', 'handle': _handle, 'state': 'joined', 'gen': 'two', 'retired': 'none'},
      {'dkey': _dkey, 'pairing': 'pairing-1', 'handle': _handle, 'state': 'checking', 'retired': [3, {'gen': 1}]},
    ]);
    final w = windDown();
    await w.run();
    expect(stored(), isNull);
    expect(w.done, isTrue);
    expect(session.pairing.tries, 0);
  });

  test('a store that cannot be read: nothing is written or deleted, and the next pass reads it', () async {
    session.pairing.seedPaired(name: 'Names', id: 'pairing-1');
    final record = _book([_entry()]);
    store.values[key] = record;
    store.locked = true;
    final w = windDown();
    await w.run();
    expect(w.done, isFalse);
    expect(store.values[key], record);
    expect(store.writes, 0);
    expect(store.deletes, 0);
    expect(session.pairing.tries, 0);

    store.locked = false;
    await w.run();
    expect(session.pairing.posted, hasLength(1));
    expect(stored()!.single['state'], 'notJoined');
  });

  test('offline, or with no open wallet, nothing is posted or read and the record stays', () async {
    session.pairing.seedPaired(name: 'Names', id: 'pairing-1');
    final record = _book([_entry()]);
    store.values[key] = record;

    online = false;
    final w = windDown();
    await w.run();
    final closed = windDown(open: () => null);
    online = true;
    await closed.run();
    expect(store.values[key], record);
    expect(session.pairing.tries, 0);
    expect(session.fakeListing.batches, isEmpty);
    expect(w.done, isFalse);
    expect(closed.done, isFalse);

    await w.run();
    expect(session.pairing.posted, hasLength(1));
  });

  test('a pass that starts while another runs does nothing', () async {
    session.pairing.seedPaired(name: 'Names', id: 'pairing-1');
    store.values[key] = _book([_entry()]);
    final w = windDown();
    await Future.wait([w.run(), w.run()]);
    expect(session.pairing.posted, hasLength(1));
    expect(session.fakeListing.drains, [(_dkey, 2)]);
  });

  test('a floonet wallet signs for floonet', () async {
    final floonet = ListingWindDown.keyFor(Chain.floonet, 'w1');
    session.pairing.seedPaired(name: 'Names', id: 'pairing-1');
    store.values[floonet] = _book([_entry()]);
    await ListingWindDown(session: () => session, store: store, chain: Chain.floonet, walletId: 'w1', online: () => true, clock: () => now)
        .run();
    final bytes = session.pairing.posted.single.bytes;
    expect(_hex(bytes.sublist(0, 8)), '0100010302000101');
  });
}
