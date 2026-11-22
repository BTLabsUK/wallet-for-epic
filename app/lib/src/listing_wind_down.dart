// SPDX-License-Identifier: Apache-2.0
/// Ends the listings an earlier version made. Up to 26.11.5 a wallet could be listed at a paired
/// service, which then handed payers a listing address of the wallet: one Epicbox address per
/// (service key, generation). That feature is gone and has no screen. For a wallet that still
/// holds such a listing this
///
/// 1. leaves the service: an `unlist` signed by the listing key, posted over the pairing, as the
///    Leave button did;
/// 2. keeps reading the listing address for [listingDrainWindow] after that, so a payment a payer
///    was already given the address for still arrives;
/// 3. deletes the stored record once nothing is left to read.
///
/// Nothing runs by itself: the app calls [ListingWindDown.run] on unlock, on resume and from its
/// foreground tick. A wallet that never had a listing reads one absent value and stops.
///
/// The stored record is one JSON value in the app's [SecretStore]: `{"v":1,"entries":[…]}`, an
/// entry holding `dkey` (service key, hex), `pairing`, `handle` (hex), `state` (`joined` while
/// listed), `gen` and `address` (the listed generation and its address) and `retired`
/// (`[{gen, address, until}]`, `until` in milliseconds). `leaveSince` is added here.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' show min;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'log.dart';
import 'network_gate.dart';
import 'providers.dart';
import 'secret_store_api.dart';
import 'wallet_service.dart';

/// How long a listing address is still read after the wallet left its service.
const Duration listingDrainWindow = Duration(days: 7);

/// The most listings one drain call takes (LEPIC's limit).
const int listingDrainBatch = 16;

/// The domain an `unlist` is signed under.
const String domainUnlist = 'epic-unlist/1';

/// The bytes of an `unlist` before its signature, the message [domainUnlist] signs: fields as
/// `tag | length (2 bytes, big-endian) | value`, in tag order. `01` type (3), `02` net (0
/// mainnet, 1 floonet), `03` the listing address, `04` the service key (33 bytes), `05` the
/// handle (16 bytes), `06` issued (unix seconds, 8 bytes big-endian).
Uint8List unlistUnsigned({
  required int net,
  required String address,
  required List<int> serviceKey,
  required List<int> handle,
  required int issued,
}) {
  final out = BytesBuilder();
  void field(int tag, List<int> value) {
    out.add([tag, value.length >> 8, value.length & 0xff]);
    out.add(value);
  }

  field(1, const [3]);
  field(2, [net]);
  field(3, ascii.encode(address));
  field(4, serviceKey);
  field(5, handle);
  field(6, [for (var i = 7; i >= 0; i--) (issued >> (8 * i)) & 0xff]);
  return out.toBytes();
}

/// [unsigned] with the `FF` signature field after it: the DER [signature] as LEPIC returns it.
Uint8List unlistSigned(Uint8List unsigned, List<int> signature) =>
    Uint8List.fromList([...unsigned, 0xff, signature.length >> 8, signature.length & 0xff, ...signature]);

List<int> _fromHex(String hex) {
  if (hex.length.isOdd) throw const FormatException('odd hex');
  return [for (var i = 0; i < hex.length; i += 2) int.parse(hex.substring(i, i + 2), radix: 16)];
}

class ListingWindDown {
  ListingWindDown({
    required WalletSession? Function() session,
    required SecretStore store,
    required Chain chain,
    String? walletId,
    required bool Function() online,
    this.onReceived,
    DateTime Function()? clock,
  }) : // The parameters keep their public names; the fields are private.
       // ignore: prefer_initializing_formals
       _session = session,
       // ignore: prefer_initializing_formals
       _store = store,
       _net = chain == Chain.mainnet ? 0 : 1,
       // ignore: prefer_initializing_formals
       _online = online,
       _clock = clock ?? DateTime.now,
       key = keyFor(chain, walletId);

  /// The open wallet's session, or null when it is not open now.
  final WalletSession? Function() _session;
  final SecretStore _store;
  final int _net;
  final bool Function() _online;
  final DateTime Function() _clock;

  /// A listing address received or finalized a payment: the lists read again.
  final void Function()? onReceived;

  /// Where the record is stored. The name is the one installed data is under.
  final String key;

  static String keyFor(Chain chain, String? walletId) => 'directory.${chain.name}.${walletId ?? 'legacy'}';

  List<Map<String, Object?>>? _entries;
  bool _busy = false;
  bool _done = false;

  /// Nothing is left to do for this wallet.
  bool get done => _done;

  /// One pass. Does nothing while another runs, while the wallet is offline, or once [done].
  Future<void> run() async {
    if (_done || _busy) return;
    _busy = true;
    try {
      if (_entries == null && !await _load()) return;
      if (_entries!.isEmpty) return await _finish();
      final session = _session();
      final keys = session?.listingKeys;
      if (session == null || keys == null || !_online()) return;
      await _leave(session.pairing, keys);
      final read = await _drain(keys);
      await _prune(read);
    } on Object catch (e) {
      logWarn('listings', 'wind-down failed: ${e.runtimeType}');
    } finally {
      _busy = false;
    }
  }

  /// Reads the record. False when the store cannot be read now: the next pass tries again, and
  /// nothing is written over a record that was not seen.
  Future<bool> _load() async {
    final String? raw;
    try {
      raw = await _store.read(key);
    } on Object catch (e) {
      logWarn('listings', 'stored listings not readable: ${e.runtimeType}');
      return false;
    }
    final entries = <Map<String, Object?>>[];
    if (raw != null) {
      try {
        final j = jsonDecode(raw);
        if (j is Map && j['v'] == 1 && j['entries'] is List) {
          for (final e in j['entries'] as List) {
            if (e is Map && e['dkey'] is String && e['pairing'] is String && e['handle'] is String) {
              entries.add({for (final f in e.entries) '${f.key}': f.value});
            }
          }
        }
      } on FormatException {
        // A value that does not read holds no listing.
      }
    }
    _entries = entries;
    if (raw == null) _done = true;
    return true;
  }

  Future<void> _save() => _store.write(key, jsonEncode({'v': 1, 'entries': _entries}));

  Future<void> _finish() async {
    await _store.delete(key);
    _done = true;
  }

  static ({int generation, String address})? _listed(Map<String, Object?> e) {
    final gen = e['gen'];
    final address = e['address'];
    if (e['state'] != 'joined' || gen is! num || address is! String) return null;
    return (generation: gen.toInt(), address: address);
  }

  static List<Map<String, Object?>> _retired(Map<String, Object?> e) => [
    for (final r in (e['retired'] is List ? e['retired'] as List : const []))
      if (r is Map && r['gen'] is num && r['until'] is num) {for (final f in r.entries) '${f.key}': f.value},
  ];

  /// Moves the listed generation of [e] to the retired ones, read for [listingDrainWindow] more.
  void _retire(Map<String, Object?> e) {
    final listed = _listed(e);
    e['state'] = 'notJoined';
    e['gen'] = null;
    e['address'] = null;
    e.remove('leaveSince');
    if (listed == null) return;
    e['retired'] = [
      ..._retired(e),
      {'gen': listed.generation, 'address': listed.address, 'until': _clock().add(listingDrainWindow).millisecondsSinceEpoch},
    ];
  }

  /// Leaves every service the wallet is still listed at. A listing whose pairing is gone cannot
  /// be left and is retired as it is. A post that fails is tried again on later passes, for
  /// [listingDrainWindow] from the first try; the listing is read all that time.
  Future<void> _leave(PairingApi pairing, ListingKeys keys) async {
    var changed = false;
    for (final e in _entries!) {
      final listed = _listed(e);
      if (listed == null) continue;
      final PairingRecord? rec;
      try {
        rec = await pairing.pairing(e['pairing']! as String);
      } on Object {
        continue;
      }
      final now = _clock();
      if (rec == null || rec.state == PairingState.ended) {
        _retire(e);
        changed = true;
        continue;
      }
      final since = e['leaveSince'];
      if (since is! num) {
        e['leaveSince'] = now.millisecondsSinceEpoch;
        changed = true;
      }
      try {
        final serviceKey = e['dkey']! as String;
        final unsigned = unlistUnsigned(
          net: _net,
          address: listed.address,
          serviceKey: _fromHex(serviceKey),
          handle: _fromHex(e['handle']! as String),
          issued: now.millisecondsSinceEpoch ~/ 1000,
        );
        final sig = await keys.signWithListing(serviceKey, listed.generation, domainUnlist, unsigned);
        await pairing.postPayload(id: rec.id, bytes: unlistSigned(unsigned, sig));
        _retire(e);
        changed = true;
      } on Object catch (error) {
        final first = since is num ? DateTime.fromMillisecondsSinceEpoch(since.toInt()) : now;
        // A stored key or handle that does not read can never be posted.
        if (error is FormatException || !now.isBefore(first.add(listingDrainWindow))) {
          _retire(e);
          changed = true;
        } else {
          logWarn('listings', 'unlist not posted: ${error.runtimeType}');
        }
      }
    }
    if (changed) await _save();
  }

  /// Reads every listing once: the listed generations and all retired ones, a retired one past
  /// its window included (its last read). Answers the listings that were read.
  Future<Set<(String, int)>> _drain(ListingKeys keys) async {
    final all = <(String, int)>{
      for (final e in _entries!) ...[
        if (_listed(e) case final listed?) (e['dkey']! as String, listed.generation),
        for (final r in _retired(e)) (e['dkey']! as String, (r['gen']! as num).toInt()),
      ],
    }.toList();
    final read = <(String, int)>{};
    var received = false;
    for (var i = 0; i < all.length; i += listingDrainBatch) {
      final batch = all.sublist(i, min(i + listingDrainBatch, all.length));
      try {
        final results = await keys.drainListings(batch);
        for (var n = 0; n < results.length && n < batch.length; n++) {
          final report = results[n].report;
          if (report == null) {
            logWarn('listings', 'listing not read: ${results[n].error?.kind.name}');
            continue;
          }
          read.add(batch[n]);
          if (report.received > 0 || report.finalized > 0) received = true;
        }
      } on Object catch (e) {
        // The call failed as a whole, before any relay was contacted: this batch waits for the
        // next pass.
        logWarn('listings', 'listings not read: ${e.runtimeType}');
      }
    }
    if (received) onReceived?.call();
    return read;
  }

  /// Drops the retired listings that are past their window and were [read] in this pass, then
  /// the entries with nothing left; with no entry left the stored record is deleted.
  Future<void> _prune(Set<(String, int)> read) async {
    final now = _clock().millisecondsSinceEpoch;
    var changed = false;
    final kept = <Map<String, Object?>>[];
    for (final e in _entries!) {
      final before = _retired(e);
      final after = [
        for (final r in before)
          if ((r['until']! as num) > now || !read.contains((e['dkey']! as String, (r['gen']! as num).toInt()))) r,
      ];
      if (after.length != before.length) {
        e['retired'] = after;
        changed = true;
      }
      if (_listed(e) != null || after.isNotEmpty) {
        kept.add(e);
      } else {
        changed = true;
      }
    }
    _entries = kept;
    if (kept.isEmpty) return _finish();
    if (changed) await _save();
  }
}

/// The open wallet's wind-down on the phone, or null while locked. Made at unlock, which runs it
/// once; the app's foreground tick and its resume run it again.
final listingWindDownProvider = Provider<ListingWindDown?>((ref) {
  final session = ref.watch(sessionProvider);
  final config = ref.watch(walletConfigProvider.select((c) => c == null ? null : (chain: c.chain, walletId: c.walletId)));
  if (session == null || config == null) return null;
  final windDown = ListingWindDown(
    session: () => session,
    store: ref.watch(secretStoreProvider),
    chain: config.chain,
    walletId: config.walletId,
    online: () => !NetGate.epicboxOff && !torOnlyWaiting,
    onReceived: () {
      if (ref.exists(homeProvider)) ref.invalidate(homeProvider);
    },
  );
  unawaited(windDown.run());
  return windDown;
});
