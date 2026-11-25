// SPDX-License-Identifier: Apache-2.0
/// Which wallet on this computer is linked to another device, and to which: the name that
/// "Linked to {name}" shows in Settings › Wallets, the wallet switcher and the title bar.
/// Read only: the book is read, never saved, and a wallet with no book or a book that does not
/// read has no mark.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../devices/device_store.dart';
import '../../log.dart' show logWarn;
import '../../models.dart' show Chain;
import '../../providers.dart' show secretStoreProvider;
import 'devices_state.dart';
import 'state.dart';

/// The name of the device wallet [key] (its id and network) is linked to, or null.
/// With Linked devices off there is none. The open wallet follows its live book, so a link made
/// or removed shows at once; the others are read from the store.
final linkedMarkProvider = FutureProvider.family<String?, ({String id, String network})>((ref, key) async {
  if (!ref.watch(deskLinkedDevicesOnProvider)) return null;
  final open = ref.watch(deskProvider.select((s) => s.account == null ? null : (s.account!.id, s.account!.network)));
  if (open != null && open.$1 == key.id && open.$2 == key.network) {
    final view = ref.watch(deskDeviceViewProvider);
    if (view != null && view.loaded) return view.book.linked?.name;
  }
  try {
    final store = DeviceStore(ref.watch(secretStoreProvider), chain: key.network == 'floonet' ? Chain.floonet : Chain.mainnet, walletId: key.id);
    final book = await store.load(defaultName: '');
    return book.linked?.name;
  } on Object catch (e) {
    logWarn('devices', 'linked mark not read: ${e.runtimeType}');
    return null;
  }
});
