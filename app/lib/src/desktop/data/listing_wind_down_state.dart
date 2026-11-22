// SPDX-License-Identifier: Apache-2.0
/// The desktop's [ListingWindDown] (`listing_wind_down.dart`, shared with the phone) for the open
/// wallet. The unlock runs it once; the shell's 45 s tick and a window focus run it again.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../listing_wind_down.dart';
import '../../models.dart' show Chain;
import '../../network_gate.dart';
import '../../providers.dart' show secretStoreProvider;
import 'state.dart';

/// The open wallet's wind-down, or null while locked. Its session follows the wallet through a
/// reopen, like the devices' host does.
final deskListingWindDownProvider = Provider<ListingWindDown?>((ref) {
  final account = ref.watch(deskProvider.select((s) => s.account == null ? null : (s.account!.id, s.account!.network)));
  if (account == null) return null;
  final session = ref.read(deskApiProvider).listingSession();
  if (session == null) return null;
  final windDown = ListingWindDown(
    session: session,
    store: ref.watch(secretStoreProvider),
    chain: account.$2 == 'floonet' ? Chain.floonet : Chain.mainnet,
    walletId: account.$1,
    online: () => !NetGate.epicboxOff && !torOnlyWaiting,
    onReceived: () => unawaited(ref.read(deskProvider.notifier).reloadWallet()),
  );
  unawaited(windDown.run());
  return windDown;
});
