// SPDX-License-Identifier: Apache-2.0
// The sites a wallet has signed in to: a sign-in adds a site or moves it to the top and keeps
// its first time, the list is stored per wallet and chain, Remove site takes one off, an
// unreadable store is never overwritten, and "Signed in today / on <date>" for a row.
import 'dart:async';
import 'dart:convert';

import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart' show Chain;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/signin/signin.dart';
import 'package:epic_wallet/src/signin/signin_flow.dart' show signInWhenText;
import 'package:epic_wallet/src/signin/signin_sites.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

SignInRequest _request(String origin, {String? keyOrigin, String accountId = '02aa'}) => SignInRequest(
  origin: origin,
  host: Uri.parse(origin).host,
  keyOrigin: keyOrigin ?? origin,
  related: keyOrigin != null && keyOrigin != origin,
  accountId: accountId,
  expiresAtMs: 0,
  returnMode: SignInReturn.post,
  localDev: false,
);

/// A store whose read fails.
class _Broken extends MemorySecretStore {
  _Broken(super.values);

  @override
  Future<String?> read(String key) async => throw StateError('locked');
}

/// A store whose reads wait for [hold].
class _Held extends MemorySecretStore {
  Completer<void>? hold;

  @override
  Future<String?> read(String key) async {
    await hold?.future;
    return values[key];
  }
}

/// The open wallet's id.
class _Wallet extends Notifier<String> {
  @override
  String build() => 'w1';

  void open(String id) => state = id;
}

void main() {
  final t1 = DateTime.utc(2026, 11, 2, 9);
  final t2 = DateTime.utc(2026, 12, 10, 15);

  test('a sign-in adds the site on top; a second one keeps its first time', () {
    var sites = withSignIn(const [], _request('https://shop.example'), t1);
    sites = withSignIn(sites, _request('https://dex.example'), t1);
    expect([for (final s in sites) s.host], ['dex.example', 'shop.example']);
    sites = withSignIn(sites, _request('https://shop.example', accountId: '02bb'), t2);
    expect([for (final s in sites) s.host], ['shop.example', 'dex.example']);
    expect(sites.first.first, t1.toLocal());
    expect(sites.first.last, t2.toLocal());
    expect(sites.first.accountId, '02bb');
    expect(sites, hasLength(2));
  });

  test('a site that shares another site\'s account keeps that site as its key\'s owner', () {
    final site = withSignIn(const [], _request('https://forum.example', keyOrigin: 'https://shop.example'), t1).single;
    expect(site.related, isTrue);
    expect(site.keyHost, 'shop.example');
    final own = withSignIn(const [], _request('https://shop.example'), t1).single;
    expect(own.related, isFalse);
    expect(own.keyHost, 'shop.example');
  });

  test('the list is stored per chain and wallet, and read back latest first', () async {
    final secrets = MemorySecretStore();
    final store = SignInSiteStore(secrets, chain: Chain.mainnet, walletId: 'w1');
    expect(store.key, 'signin.sites.mainnet.w1');
    expect(SignInSiteStore(secrets, chain: Chain.floonet).key, 'signin.sites.floonet.legacy');
    expect(await store.load(), isEmpty);
    var sites = withSignIn(const [], _request('https://shop.example'), t2);
    sites = withSignIn(sites, _request('https://forum.example', keyOrigin: 'https://shop.example'), t1);
    await store.save(sites);
    final read = await SignInSiteStore(secrets, chain: Chain.mainnet, walletId: 'w1').load();
    expect([for (final s in read) s.host], ['shop.example', 'forum.example']);
    expect(read.last.keyOrigin, 'https://shop.example');
    expect(read.last.accountId, '02aa');
    expect(read.last.firstMs, t1.millisecondsSinceEpoch);
    // Another wallet, or the other chain, sees none of it.
    expect(await SignInSiteStore(secrets, chain: Chain.mainnet, walletId: 'w2').load(), isEmpty);
    expect(await SignInSiteStore(secrets, chain: Chain.floonet, walletId: 'w1').load(), isEmpty);
    await store.clear();
    expect(secrets.values, isEmpty);
  });

  test('entries that are not sites are left out; a value that is not JSON reads as empty', () async {
    final secrets = MemorySecretStore({
      'signin.sites.mainnet.w1': jsonEncode({
        'v': 1,
        'sites': [
          {'host': 'shop.example', 'origin': 'https://shop.example', 'first': 1, 'last': 2},
          {'host': '', 'origin': 'https://x.example', 'first': 1, 'last': 2},
          {'host': 'y.example', 'origin': 'https://y.example', 'first': 'soon', 'last': 2},
          'text',
        ],
      }),
      'signin.sites.mainnet.w2': 'not json',
    });
    final read = await SignInSiteStore(secrets, chain: Chain.mainnet, walletId: 'w1').load();
    expect(read.single.host, 'shop.example');
    expect(read.single.keyOrigin, 'https://shop.example');
    expect(read.single.accountId, '');
    expect(await SignInSiteStore(secrets, chain: Chain.mainnet, walletId: 'w2').load(), isEmpty);
  });

  test('a list that could not be read is not written over', () async {
    final secrets = _Broken({'signin.sites.mainnet.w1': 'kept'});
    final store = SignInSiteStore(secrets, chain: Chain.mainnet, walletId: 'w1');
    expect(await store.load(), isEmpty);
    await store.save(withSignIn(const [], _request('https://shop.example'), t1));
    expect(secrets.values['signin.sites.mainnet.w1'], 'kept');
  });

  test('the notifier records a sign-in, removes a site and stores both', () async {
    final secrets = MemorySecretStore();
    final storeProvider = Provider<SignInSiteStore?>(
      (ref) => SignInSiteStore(secrets, chain: Chain.mainnet, walletId: 'w1'),
    );
    final SignInSitesProvider provider = AsyncNotifierProvider(() => SignInSites(storeProvider));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(await container.read(provider.future), isEmpty);
    final sites = container.read(provider.notifier)..now = () => t1;
    await sites.record(_request('https://shop.example'), into: sites.current);
    await sites.record(_request('https://dex.example'), into: sites.current);
    expect([for (final s in container.read(provider).value!) s.host], ['dex.example', 'shop.example']);
    await sites.remove('https://dex.example');
    expect([for (final s in container.read(provider).value!) s.host], ['shop.example']);
    final stored = await SignInSiteStore(secrets, chain: Chain.mainnet, walletId: 'w1').load();
    expect(stored.single.origin, 'https://shop.example');
    expect(stored.single.firstMs, t1.millisecondsSinceEpoch);
  });

  test('a sign-in noted while another wallet opens is not written to either list', () async {
    final secrets = _Held()..hold = Completer<void>();
    final wallet = NotifierProvider<_Wallet, String>(_Wallet.new);
    final storeProvider = Provider<SignInSiteStore?>(
      (ref) => SignInSiteStore(secrets, chain: Chain.mainnet, walletId: ref.watch(wallet)),
    );
    final SignInSitesProvider provider = AsyncNotifierProvider(() => SignInSites(storeProvider));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(provider, (_, _) {});
    final sites = container.read(provider.notifier);
    final noting = sites.record(_request('https://shop.example'), into: sites.current);
    container.read(wallet.notifier).open('w2');
    secrets.hold!.complete();
    await noting;
    expect(await container.read(provider.future), isEmpty);
    expect(secrets.values, isEmpty);
  });

  test('a sign-in that ends after another wallet opened is not noted in the new list', () async {
    final secrets = MemorySecretStore({
      'signin.sites.mainnet.w1': jsonEncode({
        'v': 1,
        'sites': [
          {'host': 'old.example', 'origin': 'https://old.example', 'first': 1, 'last': 2},
        ],
      }),
    });
    final wallet = NotifierProvider<_Wallet, String>(_Wallet.new);
    final storeProvider = Provider<SignInSiteStore?>(
      (ref) => SignInSiteStore(secrets, chain: Chain.mainnet, walletId: ref.watch(wallet)),
    );
    final SignInSitesProvider provider = AsyncNotifierProvider(() => SignInSites(storeProvider));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    // The sign-in starts on w1, with nothing watching the list (the sheet only reads it).
    expect((await container.read(provider.future)).single.host, 'old.example');
    final sites = container.read(provider.notifier);
    final started = sites.current;
    container.read(wallet.notifier).open('w2');
    await sites.record(_request('https://shop.example', accountId: '02w1'), into: started);
    expect(secrets.values.keys, ['signin.sites.mainnet.w1'], reason: 'w2 gets no list');
    expect((await SignInSiteStore(secrets, chain: Chain.mainnet, walletId: 'w1').load()).single.host, 'old.example');
    // A sign-in started on w2 is noted in w2's list only.
    final now = container.read(provider.notifier);
    await now.record(_request('https://dex.example'), into: now.current);
    final w2 = await SignInSiteStore(secrets, chain: Chain.mainnet, walletId: 'w2').load();
    expect([for (final s in w2) s.host], ['dex.example']);
  });

  test('two changes at once each see the other', () async {
    final secrets = MemorySecretStore();
    final storeProvider = Provider<SignInSiteStore?>(
      (ref) => SignInSiteStore(secrets, chain: Chain.mainnet, walletId: 'w1'),
    );
    final SignInSitesProvider provider = AsyncNotifierProvider(() => SignInSites(storeProvider));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final sites = container.read(provider.notifier)..now = () => t1;
    await sites.record(_request('https://shop.example'), into: sites.current);
    await sites.record(_request('https://dex.example'), into: sites.current);
    await Future.wait([sites.remove('https://shop.example'), sites.remove('https://dex.example')]);
    expect(container.read(provider).value, isEmpty);
    expect(await SignInSiteStore(secrets, chain: Chain.mainnet, walletId: 'w1').load(), isEmpty);
  });

  test('no wallet open: nothing is recorded', () async {
    final SignInSitesProvider provider = AsyncNotifierProvider(
      () => SignInSites(Provider<SignInSiteStore?>((ref) => null)),
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final sites = container.read(provider.notifier);
    await sites.record(_request('https://shop.example'), into: sites.current);
    expect(await container.read(provider.future), isEmpty);
  });

  test('a row says today, or the day', () {
    final l = englishStrings;
    final now = DateTime(2026, 12, 10, 18);
    expect(signInWhenText(l, DateTime(2026, 12, 10, 0, 5), now: now), l.deskSignInSignedToday);
    expect(signInWhenText(l, DateTime(2026, 11, 2, 9), now: now), isNot(l.deskSignInSignedToday));
    expect(signInWhenText(l, DateTime(2026, 11, 2, 9), now: now), isNot(contains('2026')));
    expect(signInWhenText(l, DateTime(2025, 11, 2, 9), now: now), contains('2025'));
  });
}
