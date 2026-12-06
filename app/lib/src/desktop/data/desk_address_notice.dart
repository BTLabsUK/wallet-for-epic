// SPDX-License-Identifier: Apache-2.0
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../address_notice.dart';
import '../../log.dart';
import '../../providers.dart' show secretStoreProvider;
import '../../wallet_registry.dart' show WalletRegistry;
import 'state.dart';

/// Whether the open wallet still has [AddressNotice] to see (address_notice.dart): a wallet from
/// before the update, once. False with no wallet open.
final deskAddressNoticeProvider = AsyncNotifierProvider.family<DeskAddressNotice, bool, AddressNotice>(DeskAddressNotice.new);

class DeskAddressNotice extends AsyncNotifier<bool> {
  DeskAddressNotice(this.notice);

  final AddressNotice notice;

  @override
  Future<bool> build() async {
    final account = ref.watch(deskProvider.select((s) => s.account));
    if (account == null) return false;
    return addressNoticeDue(ref.read(secretStoreProvider), notice, chain: account.network, walletId: _walletIdOf(account.id));
  }

  /// OK or Receive: never again for this wallet.
  Future<void> dismiss() async {
    final account = ref.read(deskProvider).account;
    state = const AsyncData(false);
    if (account == null) return;
    try {
      await markAddressNoticeSeen(ref.read(secretStoreProvider), notice, chain: account.network, walletId: _walletIdOf(account.id));
    } on Object catch (e) {
      logWarn('desk', '${notice.name} notice marker not saved: ${e.runtimeType}');
    }
  }

  /// The registry id as the wallet's config id: null for wallet 1 (`legacy-<chain>`), as
  /// [WalletEntry.walletId] has it.
  static String? _walletIdOf(String? id) => id == null || id.startsWith(WalletRegistry.legacyPrefix) ? null : id;
}

/// Whether the open wallet was restored from its phrase and has not seen its Legacy Epicbox
/// address notice yet (address_notice.dart): once per restore. False with no wallet open.
final deskRestoreNoticeProvider = AsyncNotifierProvider<DeskRestoreNotice, bool>(DeskRestoreNotice.new);

class DeskRestoreNotice extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final account = ref.watch(deskProvider.select((s) => s.account));
    if (account == null) return false;
    return restoreNoticeDue(ref.read(secretStoreProvider), chain: account.network, walletId: DeskAddressNotice._walletIdOf(account.id));
  }

  /// As it shows, or when Legacy Epicbox is off: never again for this restore.
  Future<void> dismiss() async {
    final account = ref.read(deskProvider).account;
    state = const AsyncData(false);
    if (account == null) return;
    try {
      await markRestoreNoticeSeen(ref.read(secretStoreProvider), chain: account.network, walletId: DeskAddressNotice._walletIdOf(account.id));
    } on Object catch (e) {
      logWarn('desk', 'restore notice marker not saved: ${e.runtimeType}');
    }
  }
}
