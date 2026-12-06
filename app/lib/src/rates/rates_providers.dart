// SPDX-License-Identifier: Apache-2.0
/// Riverpod wiring of the rates client: the snapshot ([ratesSnapshotProvider]), the currency
/// catalogue ([currencyCatalogProvider]) and a price history ([ratesHistoryProvider]).
///
/// Nothing here starts a timer: `price.dart`'s [PriceNotifier] asks for a refresh (only while
/// prices are on and the app is on screen), so a wallet with prices off makes no request.
library;

import 'dart:async';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../btlabs_keys.dart';
import '../btlabs_public.dart';
import '../log.dart';
import '../settings.dart' show clockProvider;
import '../settings_file/host_settings.dart' show appConfig;
import 'rates_cache.dart';
import 'rates_client.dart';
import 'rates_file.dart';
import 'rates_models.dart';

/// How rates files are fetched; tests override it.
final ratesFetchProvider = Provider<RatesFetch>((ref) => fetchRatesFile);

/// The keys that may sign the rates files; tests override it with test keys.
final ratesKeyringProvider = Provider<Keyring>((ref) => ratesKeyring);

/// The rates cache in the data folder (memory only in the browser); tests override it.
final ratesCacheProvider = Provider<RatesCache>((ref) => RatesCache(defaultRatesFile()));

/// The client of the rates API, built from `app-config.toml`'s `[rates]`.
final ratesClientProvider = Provider<RatesClient>((ref) {
  final config = appConfig;
  return RatesClient(
    fetch: ref.watch(ratesFetchProvider),
    keyring: ref.watch(ratesKeyringProvider),
    cache: ref.watch(ratesCacheProvider),
    now: ref.watch(clockProvider),
    timeout: config.ratesTimeout,
    maxAge: config.ratesMaxAge,
    refreshEvery: config.ratesRefresh,
    latestUrl: config.ratesLatest,
    currenciesUrl: config.ratesCurrencies,
    historyUrl: config.ratesHistory,
    dailyUrl: config.ratesDaily,
  );
});

/// The newest verified `latest.json`: the price of 1 EPIC in every currency, the EPIC status, its
/// change and the age of each exchange rate (`RatesSnapshot.asOf`, `fxAgeDays`). Starts from the
/// copy kept on disk (null when there is none or it is older than `rates.max_age_h`), so an offline
/// start shows the last rates. [RatesNotifier.refresh] asks the server.
final ratesSnapshotProvider = AsyncNotifierProvider<RatesNotifier, RatesSnapshot?>(RatesNotifier.new);

/// Holds [ratesSnapshotProvider]'s state.
class RatesNotifier extends AsyncNotifier<RatesSnapshot?> {
  DateTime? _askedAt;

  @override
  Future<RatesSnapshot?> build() => ref.watch(ratesClientProvider).loadCached();

  /// Asks the server for the rates (and, at most once a day, for a newer catalogue) and returns
  /// the snapshot to show: the new one, or the one held when the server gave none. A second call
  /// within half the refresh interval returns the one held without a request, so a change of
  /// display currency costs nothing. Never throws.
  Future<RatesSnapshot?> refresh() async {
    await future;
    if (!ref.mounted) return null;
    final now = ref.read(clockProvider);
    final every = appConfig.ratesRefresh;
    final at = _askedAt;
    if (at != null && state.value != null && now().difference(at) < every ~/ 2) return state.value;
    _askedAt = now();
    final result = await ref.read(ratesClientProvider).refresh();
    if (!ref.mounted) return result.snapshot;
    final fresh = result.snapshot;
    if (fresh != null) {
      if (state.value?.serial != fresh.serial || state.value?.asOf != fresh.asOf) state = AsyncData(fresh);
    } else {
      final held = state.value;
      if (held != null && now().toUtc().difference(held.asOf) > appConfig.ratesMaxAge) state = const AsyncData(null);
    }
    unawaited(ref.read(currencyCatalogProvider.notifier).refresh());
    return state.value;
  }
}

/// The currency catalogue: the bundled one (`assets/currencies/currencies.json`, the 14 currencies
/// of the first release), replaced by a newer verified `currencies.json` from the API. Empty only
/// if the bundled file cannot be read.
final currencyCatalogProvider = AsyncNotifierProvider<CurrencyCatalogNotifier, CurrencyCatalog>(CurrencyCatalogNotifier.new);

/// Holds [currencyCatalogProvider]'s state.
class CurrencyCatalogNotifier extends AsyncNotifier<CurrencyCatalog> {
  @override
  Future<CurrencyCatalog> build() async {
    var bundled = CurrencyCatalog.empty;
    try {
      bundled = parseBundledCurrencies(await rootBundle.loadString('assets/currencies/currencies.json')) ?? bundled;
    } on Object catch (error) {
      logWarn('rates', 'bundled currencies not read: ${error.runtimeType}');
    }
    // The kept copy is read behind the bundled one, so the list is there at once.
    unawaited(_adoptKept());
    return bundled;
  }

  Future<void> _adoptKept() async {
    final kept = await ref.read(ratesClientProvider).loadCachedCatalog();
    if (kept == null || !ref.mounted) return;
    final held = state.value;
    if (held == null || kept.serial > held.serial) state = AsyncData(kept);
  }

  /// Asks for a newer catalogue (the client holds this to once a day). Never throws.
  Future<void> refresh() async {
    final fresh = await ref.read(ratesClientProvider).refreshCatalog();
    if (fresh == null || !ref.mounted) return;
    final held = state.value;
    if (held == null || fresh.serial > held.serial) state = AsyncData(fresh);
  }
}

/// The price history of a lower-case currency code for a chart: fetched when something watches
/// it, kept in memory by the client. Null when it cannot be had.
final ratesHistoryProvider = FutureProvider.family<RatesHistory?, String>(
  (ref, code) => ref.read(ratesClientProvider).history(code),
);
