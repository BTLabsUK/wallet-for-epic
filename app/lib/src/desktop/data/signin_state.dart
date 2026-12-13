// SPDX-License-Identifier: Apache-2.0
/// The desktop's side of Sign in with Epic Cash (`signin/signin.dart`): the open wallet's sites.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models.dart' show Chain;
import '../../providers.dart' show secretStoreProvider;
import '../../signin/signin_sites.dart';
import 'state.dart';

/// The chain of an account, from its network name.
Chain deskAccountChain(String network) => network == 'floonet' ? Chain.floonet : Chain.mainnet;

final _deskStoreProvider = Provider<SignInSiteStore?>((ref) {
  final account = ref.watch(
    deskProvider.select((s) => s.account == null ? null : (s.account!.id, s.account!.network)),
  );
  if (account == null) return null;
  return SignInSiteStore(ref.watch(secretStoreProvider), chain: deskAccountChain(account.$2), walletId: account.$1);
});

/// The open desktop wallet's sites (Settings › Security › Sites).
final SignInSitesProvider deskSignInSitesProvider = AsyncNotifierProvider(() => SignInSites(_deskStoreProvider));
