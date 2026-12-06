// SPDX-License-Identifier: Apache-2.0
/// The last good rates files on disk: for each file (`latest`, `currencies`) the signed envelope
/// as received and the verifier's [ManifestState], so an offline start shows the last rates and
/// the anti-rollback serial survives a restart.
///
/// One file, `rates_cache.json`, in the data folder (`rates_file.dart`); in the browser memory
/// only. Reads and writes never throw: a file that cannot be read is no cache, one that cannot
/// be written is logged and the memory copy still serves this run.
library;

import 'dart:async';
import 'dart:convert';

import '../btlabs_public.dart' show ManifestState;
import '../log.dart';

/// The cache slot of `latest.json`.
const String ratesLatestSlot = 'latest';

/// The cache slot of `currencies.json`.
const String ratesCurrenciesSlot = 'currencies';

/// The cache file is not read when larger than this.
const int ratesCacheMaxBytes = 512 * 1024;

/// A text file that holds the whole cache.
abstract interface class RatesFile {
  /// The content, or null when there is none, it is over [maxBytes] or cannot be read.
  Future<String?> read(int maxBytes);

  /// Replaces the content, all or nothing.
  Future<void> write(String text);
}

/// One kept file: the envelope text and what the verifier remembers about it.
class CachedEnvelope {
  const CachedEnvelope({required this.envelope, required this.state, this.etag, this.checkedAt});

  /// The signed envelope exactly as the server sent it.
  final String envelope;

  /// Serial, signer, digest and revoked keys of it.
  final ManifestState state;

  /// The `ETag` the server sent with it, sent back as `If-None-Match`; null when it sent none.
  final String? etag;

  /// When the server last confirmed this file as current (a 200 or a 304); null when unknown.
  final DateTime? checkedAt;

  /// The same entry with [etag] and [checkedAt] replaced.
  CachedEnvelope touched({String? etag, required DateTime checkedAt}) =>
      CachedEnvelope(envelope: envelope, state: state, etag: etag ?? this.etag, checkedAt: checkedAt);

  Map<String, Object?> toJson() => {
    'envelope': envelope,
    'state': state.toJson(),
    if (etag != null) 'etag': etag,
    if (checkedAt != null) 'checked_at': checkedAt!.toUtc().millisecondsSinceEpoch,
  };

  static CachedEnvelope? fromJson(Object? json) {
    if (json is! Map) return null;
    final envelope = json['envelope'];
    final state = ManifestState.fromJson(json['state']);
    if (envelope is! String || state == null) return null;
    final etag = json['etag'];
    final checked = json['checked_at'];
    return CachedEnvelope(
      envelope: envelope,
      state: state,
      etag: etag is String && etag.length <= 256 ? etag : null,
      checkedAt: checked is int ? DateTime.fromMillisecondsSinceEpoch(checked, isUtc: true) : null,
    );
  }
}

/// The cache. [file] null keeps everything in memory.
class RatesCache {
  RatesCache(this.file);

  /// Where it lives; null for memory only.
  final RatesFile? file;

  Map<String, CachedEnvelope>? _slots;
  Future<void> _queue = Future.value();

  Future<Map<String, CachedEnvelope>> _load() async {
    final held = _slots;
    if (held != null) return held;
    final slots = <String, CachedEnvelope>{};
    try {
      final text = await file?.read(ratesCacheMaxBytes);
      final json = text == null ? null : jsonDecode(text);
      if (json is Map) {
        for (final slot in const [ratesLatestSlot, ratesCurrenciesSlot]) {
          final entry = CachedEnvelope.fromJson(json[slot]);
          if (entry != null) slots[slot] = entry;
        }
      }
    } on Object catch (error) {
      logInfo('rates', 'cache not read: ${error.runtimeType}');
    }
    return _slots ??= slots;
  }

  /// What is kept for [slot]; null when nothing.
  Future<CachedEnvelope?> read(String slot) async => (await _load())[slot];

  /// Keeps [entry] for [slot]. Writes are done one after the other.
  Future<void> write(String slot, CachedEnvelope entry) {
    final done = _queue.then((_) async {
      final slots = await _load();
      slots[slot] = entry;
      try {
        await file?.write(jsonEncode({for (final e in slots.entries) e.key: e.value.toJson()}));
      } on Object catch (error) {
        logInfo('rates', 'cache not written: ${error.runtimeType}');
      }
    });
    _queue = done;
    return done;
  }
}
