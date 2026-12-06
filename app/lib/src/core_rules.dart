// SPDX-License-Identifier: Apache-2.0
/// The core's argument and state rules, checked by the fakes ([FakeWalletSession] and the
/// desktop's MockDeskWallet) before they act, so a test fails where LEPIC would refuse. Each
/// names the LEPIC line it mirrors (paths under the LEPIC repository's `crates/`). Arguments
/// and stored state only: nothing here models the chain or the node.
library;

import 'models.dart' show WalletError, WalletErrorKind;
import 'wallet_service.dart' show FakeWalletSession;

/// A scan that deletes unconfirmed entries scans the whole chain and takes no start height,
/// 0 included (lepic-ffi/src/session.rs:1356).
void checkScanStart({required BigInt? startHeight, required bool deleteUnconfirmed}) {
  if (deleteUnconfirmed && startHeight != null) {
    throw const WalletError(kind: WalletErrorKind.invalidArgument, message: 'a scan with delete_unconfirmed starts from the beginning of the chain');
  }
}

/// One scan of a wallet at a time: a second while one runs is `WalletBusy`
/// (lepic-ffi/src/session.rs:141, claimed at :1363).
void checkScanFree({required bool running}) {
  if (running) throw const WalletError(kind: WalletErrorKind.walletBusy, message: 'a scan of this wallet is running');
}

/// Cancel, recover and post again name a payment the wallet stores. An unknown one is
/// `UnknownTransaction`, InvalidArgument at the FFI (lepic-ffi/src/api/error.rs:585; cancel
/// lepic-wallet/src/cancel.rs:182, recover lepic-wallet/src/recover.rs:66, post
/// lepic-wallet/src/finalize.rs:1196).
void checkKnownTx({required bool known, required Object id}) {
  if (!known) throw WalletError(kind: WalletErrorKind.invalidArgument, message: 'unknown transaction $id');
}

/// Cancel moves a payment to cancelled. A confirmed one cannot go there: `InvalidTransition`,
/// InvalidArgument at the FFI (lepic-wallet/src/state.rs:70, cancel.rs:225,
/// lepic-ffi/src/api/error.rs:595). One cancelled already changes nothing: true here, and the
/// core answers `AlreadyCancelled`.
bool checkCancellable({required bool confirmed, required bool cancelled}) {
  if (confirmed) throw const WalletError(kind: WalletErrorKind.invalidArgument, message: 'a confirmed transaction cannot be cancelled');
  return cancelled;
}

/// Posting again takes a payment that is finalized or posted; any other is `NotPostable`,
/// InvalidArgument at the FFI (lepic-wallet/src/finalize.rs:1198, lepic-ffi/src/api/error.rs:759).
void checkPostable({required bool postable}) {
  if (!postable) {
    throw const WalletError(kind: WalletErrorKind.invalidArgument, message: 'only a finalized send that is not confirmed can be posted again');
  }
}

/// A post again the node refused or did not answer: `NotPosted` (lepic-wallet/src/finalize.rs:1199,
/// lepic-ffi/src/api/error.rs:756), which the app reads as [WalletErrorKind.notPosted]
/// (lepic_wallet_service.dart `mapLepicError`). The node's answer lands on the payment's nodePost.
const WalletError notPostedError = WalletError(kind: WalletErrorKind.notPosted, message: 'the node did not take the transaction');
