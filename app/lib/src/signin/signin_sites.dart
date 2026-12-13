// SPDX-License-Identifier: Apache-2.0
/// The sites a wallet has signed in to (Settings › Security › Sites): the app's own record, one
/// list per wallet in the secret store. LEPIC keeps none; a site's key is derived again at each
/// sign-in, so removing a site here forgets it in the wallet only.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../log.dart';
import '../models.dart' show Chain;
import '../providers.dart' show secretStoreProvider, walletConfigProvider;
import '../secret_store_api.dart';
import 'signin.dart';
import 'signin_link.dart' show originHost;

/// One site signed in to.
@immutable
class SignInSite {
  const SignInSite({
    required this.host,
    required this.origin,
    required this.keyOrigin,
    required this.accountId,
    required this.firstMs,
    required this.lastMs,
  });

  /// The site's name as the approve screen showed it.
  final String host;

  /// The site's origin: what tells one site from another.
  final String origin;

  /// The origin its key is for: [origin], or the site whose account it shares.
  final String keyOrigin;

  /// The key the site sees for this wallet.
  final String accountId;

  /// The first and the latest sign-in, in milliseconds since the epoch.
  final int firstMs;
  final int lastMs;

  DateTime get first => DateTime.fromMillisecondsSinceEpoch(firstMs);
  DateTime get last => DateTime.fromMillisecondsSinceEpoch(lastMs);

  /// The site shares the account of another site.
  bool get related => keyOrigin != origin;

  /// [keyOrigin] without its scheme, for display.
  String get keyHost {
    final h = originHost(keyOrigin);
    return h.isEmpty ? keyOrigin : h;
  }

  Map<String, Object?> toJson() => {
    'host': host,
    'origin': origin,
    'keyOrigin': keyOrigin,
    'accountId': accountId,
    'first': firstMs,
    'last': lastMs,
  };

  /// The site in [json]; null for an entry that is not one.
  static SignInSite? fromJson(Object? json) {
    if (json is! Map) return null;
    final host = json['host'], origin = json['origin'], keyOrigin = json['keyOrigin'];
    final accountId = json['accountId'], first = json['first'], last = json['last'];
    if (host is! String || origin is! String || host.isEmpty || origin.isEmpty) return null;
    if (first is! int || last is! int) return null;
    return SignInSite(
      host: host,
      origin: origin,
      keyOrigin: keyOrigin is String && keyOrigin.isNotEmpty ? keyOrigin : origin,
      accountId: accountId is String ? accountId : '',
      firstMs: first,
      lastMs: last,
    );
  }
}

/// [sites] with a sign-in to [request]'s site at [now]: a site already listed keeps its first
/// time and moves to the top; a new one starts there.
List<SignInSite> withSignIn(List<SignInSite> sites, SignInRequest request, DateTime now) {
  final at = now.millisecondsSinceEpoch;
  final known = sites.where((s) => s.origin == request.origin).firstOrNull;
  return [
    SignInSite(
      host: request.host,
      origin: request.origin,
      keyOrigin: request.keyOrigin,
      accountId: request.accountId,
      firstMs: known?.firstMs ?? at,
      lastMs: at,
    ),
    for (final s in sites)
      if (s.origin != request.origin) s,
  ];
}

/// The stored list of one wallet. Keyed by chain and wallet id, as the linked devices are
/// (`devices/device_store.dart`).
class SignInSiteStore {
  SignInSiteStore(this._store, {required Chain chain, String? walletId}) : key = keyFor(chain, walletId);

  final SecretStore _store;
  final String key;

  static String keyFor(Chain chain, String? walletId) => 'signin.sites.${chain.name}.${walletId ?? 'legacy'}';

  /// The store could not be read: [save] then leaves the stored value alone.
  bool _unreadable = false;

  /// The sites, latest sign-in first. Empty when nothing is stored or it cannot be read.
  Future<List<SignInSite>> load() async {
    final String? raw;
    try {
      raw = await _store.read(key);
    } catch (e) {
      logWarn('signin', 'the site list could not be read: ${e.runtimeType}');
      _unreadable = true;
      return const [];
    }
    _unreadable = false;
    if (raw == null || raw.isEmpty) return const [];
    try {
      final json = jsonDecode(raw);
      final list = json is Map ? json['sites'] : null;
      if (list is! List) return const [];
      final sites = [for (final entry in list) ?SignInSite.fromJson(entry)];
      return sites..sort((a, b) => b.lastMs.compareTo(a.lastMs));
    } on FormatException {
      logWarn('signin', 'the site list is not readable JSON');
      return const [];
    }
  }

  Future<void> save(List<SignInSite> sites) async {
    if (_unreadable) return;
    await _store.write(
      key,
      jsonEncode({
        'v': 1,
        'sites': [for (final s in sites) s.toJson()],
      }),
    );
  }

  /// Forgets the list: the wallet is being deleted.
  Future<void> clear() => _store.delete(key);
}

/// The sites of the open wallet, for the list and the approve screen. One per platform shell:
/// [phoneSignInSitesProvider] here, the desktop's in `desktop/data/signin_state.dart`.
class SignInSites extends AsyncNotifier<List<SignInSite>> {
  SignInSites(this._storeProvider);

  final ProviderListenable<SignInSiteStore?> _storeProvider;

  /// The clock; tests set it.
  @visibleForTesting
  DateTime Function() now = DateTime.now;

  /// The store [build] read the list from: the wallet the list in [future] is for.
  SignInSiteStore? _loaded;

  /// The changes run one after the other, each on the list the one before left.
  Future<void> _last = Future.value();

  @override
  Future<List<SignInSite>> build() async {
    final store = ref.watch(_storeProvider);
    _loaded = store;
    return await store?.load() ?? const [];
  }

  /// The open wallet's list, as a token: a sign-in keeps it from its start and gives it to
  /// [record], which then writes only to that wallet's list. Null while no wallet is open.
  SignInSiteStore? get current => ref.mounted ? ref.read(_storeProvider) : null;

  /// Notes a sign-in to [request]'s site in the list of [into] ([current] when the sign-in
  /// started). Another wallet open since then: nothing is noted. A list that cannot be stored is
  /// only logged: the sign-in itself is done.
  Future<void> record(SignInRequest request, {required SignInSiteStore? into}) {
    if (into == null) return Future.value();
    return _change((sites) => withSignIn(sites, request, now()), into: into);
  }

  /// Takes the site at [origin] off the list. The site keeps its own record.
  Future<void> remove(String origin) => _change(
    (sites) => [
      for (final s in sites)
        if (s.origin != origin) s,
    ],
  );

  Future<void> _change(List<SignInSite> Function(List<SignInSite> sites) change, {SignInSiteStore? into}) {
    final run = _last.then((_) => _apply(change, into));
    _last = run.catchError((Object _) {});
    return run;
  }

  Future<void> _apply(List<SignInSite> Function(List<SignInSite> sites) change, SignInSiteStore? into) async {
    if (!ref.mounted) return;
    final store = ref.read(_storeProvider);
    if (store == null || (into != null && !identical(store, into))) return;
    final List<SignInSite> before;
    try {
      before = await future;
    } catch (_) {
      return;
    }
    // The open wallet changed while the list loaded, or the list read is still the one of the
    // wallet before: writing it would give one wallet's sites to another.
    if (!ref.mounted || !identical(ref.read(_storeProvider), store) || !identical(_loaded, store)) return;
    final next = change(before);
    state = AsyncData(next);
    try {
      await store.save(next);
    } catch (e) {
      logWarn('signin', 'the site list could not be stored: ${e.runtimeType}');
    }
  }
}

typedef SignInSitesProvider = AsyncNotifierProvider<SignInSites, List<SignInSite>>;

final _phoneStoreProvider = Provider<SignInSiteStore?>((ref) {
  final config = ref.watch(
    walletConfigProvider.select((c) => c == null ? null : (chain: c.chain, walletId: c.walletId)),
  );
  if (config == null) return null;
  return SignInSiteStore(ref.watch(secretStoreProvider), chain: config.chain, walletId: config.walletId);
});

/// The phone wallet's sites.
final SignInSitesProvider phoneSignInSitesProvider = AsyncNotifierProvider(() => SignInSites(_phoneStoreProvider));
