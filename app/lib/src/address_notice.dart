// SPDX-License-Identifier: Apache-2.0
/// The notices a wallet from before an update sees once about an address the update changed, on
/// the phone and on the desktop; a wallet made or restored on this version never does. Each is
/// one marker per wallet in the secret store: absent means the wallet is from before, 'seen' once
/// shown or dismissed, or set at creation.
library;

import 'secret_store_api.dart';
import 'tor_build.dart' as build;

enum AddressNotice {
  /// The epic1 address comes from the wallet's key alone now: links and codes shared before no
  /// longer pay it.
  epic1('epic1_address_notice'),

  /// The onion got its own key (LEPIC ADR 0044): the old Tor address stopped working. A build
  /// without Tor shows nothing.
  onion('onion_notice');

  const AddressNotice(this._prefix);

  final String _prefix;

  /// The per-wallet marker key: [chain] is [Chain.name], [walletId] null for wallet 1 (the
  /// phone's config and the desktop's registry both name it so).
  String key(String chain, String? walletId) => '$_prefix.$chain.${walletId ?? 'legacy'}';
}

/// The tag of the notice about the changed Tor address, on the phone and the desktop.
const String onionNoticeTag = 'onion-notice';

/// The tag of the notice about the changed epic1 address, on the phone and the desktop.
const String epic1AddressNoticeTag = 'epic1-address-notice';

/// The marker's value, once shown, dismissed, or written at creation.
const String addressNoticeSeen = 'seen';

/// Whether [notice] is due for this wallet: no marker yet. A store that cannot be read answers
/// no, so a notice never shows twice because of a bad read.
Future<bool> addressNoticeDue(SecretStore store, AddressNotice notice, {required String chain, String? walletId, bool torBuilt = build.torBuilt}) async {
  if (notice == AddressNotice.onion && !torBuilt) return false;
  try {
    return await store.read(notice.key(chain, walletId)) == null;
  } on Object {
    return false;
  }
}

/// Marks [notice] as seen for this wallet, after it shows.
Future<void> markAddressNoticeSeen(SecretStore store, AddressNotice notice, {required String chain, String? walletId}) =>
    store.write(notice.key(chain, walletId), addressNoticeSeen);

/// At creation or restore: a wallet made on this version sees none of the notices above. A wallet
/// restored from its phrase ([restored]) sees the restore notice once; a new one never does, nor
/// one restored on a server the user picked or kept for it.
Future<void> markNewWalletNoticesSeen(SecretStore store, {required String chain, String? walletId, bool restored = false}) async {
  for (final n in AddressNotice.values) {
    await markAddressNoticeSeen(store, n, chain: chain, walletId: walletId);
  }
  await store.write(_restoreKey(chain, walletId), restored ? _restoreNoticeDue : addressNoticeSeen);
}

/// The markers of a wallet made on this version, for a store a test or a tool fills.
Map<String, String> newWalletNoticesSeen(String chain, String? walletId, {bool restored = false}) => {
  for (final n in AddressNotice.values) n.key(chain, walletId): addressNoticeSeen,
  _restoreKey(chain, walletId): restored ? _restoreNoticeDue : addressNoticeSeen,
};

// ---- After a restore from the phrase: the wallet's Legacy Epicbox address, once.
//
// The key at the start of the address comes from the phrase, the server after the @ from this
// app: a wallet restored from another app gets a new address, and copies saved elsewhere (an
// exchange's withdrawal address) stop reaching it. Unlike the notices above, the marker says
// 'due' only when a restore wrote it; absent (a wallet from before) or 'seen' shows nothing.

/// The tag of the notice after a restore, on the phone and the desktop.
const String restoreAddressNoticeTag = 'restore-address-notice';

const String _restoreNoticeDue = 'due';

String _restoreKey(String chain, String? walletId) => 'restore_address_notice.$chain.${walletId ?? 'legacy'}';

/// Whether the wallet was restored from its phrase and has not seen its address notice yet. A
/// store that cannot be read answers no.
Future<bool> restoreNoticeDue(SecretStore store, {required String chain, String? walletId}) async {
  try {
    return await store.read(_restoreKey(chain, walletId)) == _restoreNoticeDue;
  } on Object {
    return false;
  }
}

/// Marks the restore notice as seen, before it shows: once per restore.
Future<void> markRestoreNoticeSeen(SecretStore store, {required String chain, String? walletId}) =>
    store.write(_restoreKey(chain, walletId), addressNoticeSeen);
