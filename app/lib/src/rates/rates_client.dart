// SPDX-License-Identifier: Apache-2.0
/// Fetches, verifies and keeps the signed rates files (`latest.json`, `currencies.json`,
/// `history/<code>.json`, `daily/<code>.json`). No Riverpod here: `rates_providers.dart` wires
/// it to the app.
///
/// One request asks for every currency, so the server never learns which one the user chose;
/// only a chart or a History CSV export asks for one currency's history and daily prices. A file
/// that does not verify (unknown key, bad signature, wrong type, expired, older serial) is
/// dropped with one log line and the last good one stays, in memory and on disk. Every request
/// carries no User-Agent and no cookies ([httpGet]).
///
/// Never throttled: a request carries `If-None-Match` with the stored `ETag` (a 304 keeps the
/// snapshot), at most one request per file is in flight (concurrent callers share it), a 429 or
/// 5xx answer holds that file back (its `Retry-After`, else 1, 2, 4 minutes and so on up to the
/// refresh interval) while the kept snapshot stays in use, `currencies.json` is asked for once a
/// day and a history only when a chart or an export asks. [jittered] spreads the refresh timer.
library;

import 'dart:async';
import 'dart:math';

import '../btlabs_public.dart';
import '../log.dart';
import '../net/http.dart';
import 'rates_cache.dart';
import 'rates_models.dart';

/// What the server answered to one ask for a file.
class RatesAnswer {
  const RatesAnswer(this.status, {this.body, this.etag, this.retryAfter});

  /// No answer at all (offline, refused by the network mode, timed out, over the size limit).
  const RatesAnswer.none() : this(0);

  /// The HTTP status; 0 for no answer.
  final int status;

  /// The body of a 200 answer.
  final String? body;

  /// The `ETag` header.
  final String? etag;

  /// The `Retry-After` header in seconds, when it gave a number.
  final Duration? retryAfter;

  /// The server says to slow down: 429 or any 5xx.
  bool get throttled => status == 429 || status >= 500;
}

/// Fetches [url] with [ifNoneMatch] as the `If-None-Match` header when given. Never throws.
typedef RatesFetch = Future<RatesAnswer> Function(Uri url, Duration timeout, int maxBytes, {String? ifNoneMatch});

/// The default [RatesFetch]: a plain [httpGet] asking for JSON.
Future<RatesAnswer> fetchRatesFile(Uri url, Duration timeout, int maxBytes, {String? ifNoneMatch}) async {
  try {
    final r = await httpGet(
      url,
      headers: {'accept': 'application/json', 'if-none-match': ?ifNoneMatch},
      timeout: timeout,
      maxBytes: maxBytes,
    );
    final seconds = int.tryParse((r.headers['retry-after'] ?? '').trim());
    return RatesAnswer(
      r.status,
      body: r.status == 200 ? r.body : null,
      etag: r.headers['etag'],
      retryAfter: seconds == null || seconds < 0 ? null : Duration(seconds: seconds),
    );
  } on Object catch (error) {
    logInfo('rates', 'no answer: ${error.runtimeType}');
    return const RatesAnswer.none();
  }
}

/// [base] with plus or minus [spread] (a fraction, 0.2 for 20 %) of random jitter from [random].
Duration jittered(Duration base, Random random, {double spread = 0.2}) =>
    Duration(microseconds: (base.inMicroseconds * (1 - spread + 2 * spread * random.nextDouble())).round());

/// The outcome of one ask for `latest.json`.
class RatesRefresh {
  const RatesRefresh({this.snapshot, this.refused});

  /// The file the server sent (or confirmed with a 304), verified and young enough to show; null
  /// otherwise.
  final RatesSnapshot? snapshot;

  /// Why the file was not taken, when the server answered with one that did not verify (or
  /// was too old to show); null when it did not answer or the file was taken.
  final RejectReason? refused;

  /// The server gave no file at all (or the ask was held back).
  bool get offline => snapshot == null && refused == null;
}

/// How long a history stays in memory before it is asked for again.
const Duration ratesHistoryHold = Duration(minutes: 5);

/// `currencies.json` is asked for at most this often.
const Duration ratesCatalogEvery = Duration(days: 1);

/// A `Retry-After` longer than this is cut to it.
const Duration ratesRetryAfterMax = Duration(days: 1);

final RegExp _codeRe = RegExp(r'^[a-z0-9]{2,10}$');

class _Hold {
  int failures = 0;
  DateTime? until;
}

/// The client of the rates API.
class RatesClient {
  RatesClient({
    required this.fetch,
    required this.keyring,
    required this.cache,
    required this.now,
    required this.timeout,
    required this.maxAge,
    this.refreshEvery = const Duration(minutes: 5),
    this.latestUrl,
    this.currenciesUrl,
    this.historyUrl,
    this.dailyUrl,
  });

  /// How a file is fetched.
  final RatesFetch fetch;

  /// The keys that may sign the rates files.
  final Keyring keyring;

  /// The last good files on disk.
  final RatesCache cache;

  /// The clock (UTC or local; compared as instants).
  final DateTime Function() now;

  /// How long to wait for an answer.
  final Duration timeout;

  /// Rates older than this are not shown (`rates.max_age_h`).
  final Duration maxAge;

  /// The refresh interval (`rates.refresh_min`): the longest a file is held back after a 429 or
  /// 5xx that came without `Retry-After`.
  final Duration refreshEvery;

  /// `rates.latest`; null: no rates.
  final String? latestUrl;

  /// `rates.currencies`; null: the bundled catalogue only.
  final String? currenciesUrl;

  /// `rates.history` with `{code}` in it; null: no charts.
  final String? historyUrl;

  /// `rates.daily` with `{code}` in it; null: no daily prices (the History CSV's rate columns
  /// then come from the history alone).
  final String? dailyUrl;

  final Map<String, ({RatesHistory history, DateTime at, String? etag})> _histories = {};
  final Map<String, ManifestState> _historyStates = {};
  final Map<String, Future<Object?>> _inFlight = {};
  final Map<String, _Hold> _holds = {};

  bool _young(RatesSnapshot s) => now().toUtc().difference(s.asOf) <= maxAge;

  /// One run of [work] per [key] at a time: a caller that comes while one runs gets its result.
  Future<T> _once<T>(String key, Future<T> Function() work) {
    final running = _inFlight[key];
    if (running != null) return running.then((v) => v as T);
    final f = work();
    _inFlight[key] = f;
    f.whenComplete(() {
      if (identical(_inFlight[key], f)) _inFlight.remove(key);
    });
    return f;
  }

  /// When the file [key] (`latest`, `currencies`, `history:<code>`, `daily:<code>`) may be asked
  /// for again after a 429 or 5xx; null when it is not held back.
  DateTime? holdUntil(String key) {
    final until = _holds[key]?.until;
    return until != null && now().isBefore(until) ? until : null;
  }

  void _cleared(String key) => _holds.remove(key);

  void _throttled(String key, RatesAnswer answer) {
    final hold = _holds.putIfAbsent(key, _Hold.new);
    hold.failures = min(hold.failures + 1, 30);
    final fallback = Duration(minutes: 1 << min(hold.failures - 1, 20));
    var wait = answer.retryAfter ?? (fallback < refreshEvery ? fallback : refreshEvery);
    if (wait > ratesRetryAfterMax) wait = ratesRetryAfterMax;
    if (wait < const Duration(seconds: 1)) wait = const Duration(seconds: 1);
    hold.until = now().add(wait);
    logInfo('rates', '$key: ${answer.status}, held back ${wait.inSeconds} s');
  }

  /// The last good `latest.json` from disk, with its signature checked again; null when none,
  /// when it fails the check or when it is older than [maxAge].
  Future<RatesSnapshot?> loadCached() async {
    final kept = await cache.read(ratesLatestSlot);
    if (kept == null) return null;
    final s = await loadCachedRates(kept.envelope, keyring: keyring, state: kept.state);
    if (s == null) {
      logWarn('rates', 'kept rates fail the check');
      return null;
    }
    return _young(s) ? s : null;
  }

  /// Asks for `latest.json`. A file that verifies is kept (when it is a new one) and returned; a
  /// 304 returns the kept one; a refused, missing or held-back ask changes nothing.
  Future<RatesRefresh> refresh() => _once(ratesLatestSlot, _refresh);

  Future<RatesRefresh> _refresh() async {
    final url = latestUrl;
    if (url == null || holdUntil(ratesLatestSlot) != null) return const RatesRefresh();
    final kept = await cache.read(ratesLatestSlot);
    final answer = await fetch(Uri.parse(url), timeout, btlabsMaxEnvelopeBytes, ifNoneMatch: kept?.etag);
    if (answer.throttled) {
      _throttled(ratesLatestSlot, answer);
      return const RatesRefresh();
    }
    if (answer.status == 304) {
      _cleared(ratesLatestSlot);
      if (kept == null) return const RatesRefresh();
      await cache.write(ratesLatestSlot, kept.touched(checkedAt: now().toUtc()));
      final s = await loadCachedRates(kept.envelope, keyring: keyring, state: kept.state);
      if (s == null) {
        logWarn('rates', 'kept rates fail the check');
        return const RatesRefresh();
      }
      return _young(s) ? RatesRefresh(snapshot: s) : const RatesRefresh(refused: RejectReason.expired);
    }
    final body = answer.body;
    if (answer.status != 200 || body == null) return const RatesRefresh();
    _cleared(ratesLatestSlot);
    final result = await verifyRates(body, keyring: keyring, state: kept?.state, now: now().toUtc());
    switch (result) {
      case Rejected(:final reason):
        logWarn('rates', 'rates refused: ${reason.code}');
        return RatesRefresh(refused: reason);
      case Accepted(:final manifest, :final state, :final unchanged):
        if (!unchanged || kept == null || kept.state != state || kept.etag != answer.etag) {
          await cache.write(
            ratesLatestSlot,
            CachedEnvelope(envelope: body, state: state, etag: answer.etag, checkedAt: now().toUtc()),
          );
        }
        if (!_young(manifest)) return const RatesRefresh(refused: RejectReason.expired);
        return RatesRefresh(snapshot: manifest);
    }
  }

  /// The last good `currencies.json` from disk, checked again; null when none or it fails.
  Future<CurrencyCatalog?> loadCachedCatalog() async {
    final kept = await cache.read(ratesCurrenciesSlot);
    if (kept == null) return null;
    final c = await loadCachedCurrencies(kept.envelope, keyring: keyring, state: kept.state);
    if (c == null) logWarn('rates', 'kept currencies fail the check');
    return c;
  }

  /// Asks for `currencies.json`, at most once a day ([ratesCatalogEvery] since the server last
  /// confirmed it). The verified catalogue when the server sent a new one (a higher serial than
  /// the kept one); null when it was not asked, did not answer, sent the file already held, or
  /// sent one that does not verify.
  Future<CurrencyCatalog?> refreshCatalog() => _once(ratesCurrenciesSlot, _refreshCatalog);

  Future<CurrencyCatalog?> _refreshCatalog() async {
    final url = currenciesUrl;
    if (url == null || holdUntil(ratesCurrenciesSlot) != null) return null;
    final kept = await cache.read(ratesCurrenciesSlot);
    final checked = kept?.checkedAt;
    if (kept != null && checked != null && now().toUtc().difference(checked) < ratesCatalogEvery) return null;
    final answer = await fetch(Uri.parse(url), timeout, currenciesMaxEnvelopeBytes, ifNoneMatch: kept?.etag);
    if (answer.throttled) {
      _throttled(ratesCurrenciesSlot, answer);
      return null;
    }
    if (answer.status == 304) {
      _cleared(ratesCurrenciesSlot);
      if (kept != null) await cache.write(ratesCurrenciesSlot, kept.touched(checkedAt: now().toUtc()));
      return null;
    }
    final body = answer.body;
    if (answer.status != 200 || body == null) return null;
    _cleared(ratesCurrenciesSlot);
    final result = await verifyCurrencies(body, keyring: keyring, state: kept?.state, now: now().toUtc());
    switch (result) {
      case Rejected(:final reason):
        logWarn('rates', 'currencies refused: ${reason.code}');
        return null;
      case Accepted(:final manifest, :final state, :final unchanged):
        await cache.write(
          ratesCurrenciesSlot,
          unchanged && kept != null
              ? kept.touched(etag: answer.etag, checkedAt: now().toUtc())
              : CachedEnvelope(envelope: body, state: state, etag: answer.etag, checkedAt: now().toUtc()),
        );
        return unchanged ? null : manifest;
    }
  }

  /// The price history of [code], fetched on demand, verified and kept in memory for
  /// [ratesHistoryHold]. Null when it cannot be had: no address, a bad code, offline, or a file
  /// that does not verify or names another currency. While the server holds the file back (429,
  /// 5xx) the copy in memory is returned.
  Future<RatesHistory?> history(String code) => _series('history', historyUrl, code);

  /// The daily prices of [code] (`daily/<code>.json`: one `all` series, a point per day since
  /// the first day of data), as [history] gets its file and with its own copy, serial and hold.
  /// Null as for [history]; a server without the file answers 404, which is null too.
  Future<RatesHistory?> daily(String code) => _series('daily', dailyUrl, code);

  Future<RatesHistory?> _series(String kind, String? template, String code) {
    final c = code.toLowerCase();
    if (template == null || !_codeRe.hasMatch(c)) return Future.value(null);
    return _once('$kind:$c', () => _fetchSeries('$kind:$c', template.replaceAll('{code}', c), c));
  }

  Future<RatesHistory?> _fetchSeries(String key, String address, String c) async {
    final held = _histories[key];
    if (held != null && now().difference(held.at) < ratesHistoryHold) return held.history;
    if (holdUntil(key) != null) return held?.history;
    final answer = await fetch(Uri.parse(address), timeout, btlabsMaxEnvelopeBytes, ifNoneMatch: held?.etag);
    if (answer.throttled) {
      _throttled(key, answer);
      return held?.history;
    }
    if (answer.status == 304 && held != null) {
      _cleared(key);
      _histories[key] = (history: held.history, at: now(), etag: held.etag);
      return held.history;
    }
    final body = answer.body;
    if (answer.status != 200 || body == null) return held?.history;
    _cleared(key);
    final result = await verifyRatesHistory(body, keyring: keyring, state: _historyStates[key], now: now().toUtc());
    switch (result) {
      case Rejected(:final reason):
        logWarn('rates', '$key refused: ${reason.code}');
        return held?.history;
      case Accepted(:final manifest, :final state):
        if (manifest.code != c) {
          logWarn('rates', '$key names ${manifest.code}');
          return held?.history;
        }
        _historyStates[key] = state;
        _histories[key] = (history: manifest, at: now(), etag: answer.etag);
        return manifest;
    }
  }
}
