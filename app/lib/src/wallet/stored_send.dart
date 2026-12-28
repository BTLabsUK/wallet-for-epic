// SPDX-License-Identifier: Apache-2.0
/// What a failed send left in the wallet, one answer for the phone and the desktop.
///
/// LEPIC stores an Epicbox, HTTP or Tor send and locks its coins before it delivers, so a
/// delivery that fails leaves the payment waiting (resend or cancel). Its error names that payment
/// ([WalletError.waitingTxId]) when the core could tell; for every other error the rows before the
/// send and after the failure are compared here: take a [SendBefore] right before the send, and
/// [SendBefore.leftBehind] after it failed.
library;

import '../epic1.dart' show NoSharedMailbox;
import '../errors.dart' show endedByCore, leftWaiting, refusedByApproval;
import '../log.dart' show logWarn;
import '../models.dart';
import '../wallet_service.dart' show WalletSession;

/// How a stored send's recipient is matched to the address it was sent to.
enum SentToMatch {
  /// The row's recipient is the address as given (Epicbox).
  exact,

  /// The row names no recipient, or one that contains the address's host (Tor), or, for an
  /// http(s) URL, the same host and port with the URL's path under it. LEPIC records the
  /// listener URL in full (`https://host:443/path/v2/foreign`), also when the address was typed
  /// without a port or the endpoint.
  host,
}

/// The wallet's rows (and, when asked, its spendable balance) right before a send.
class SendBefore {
  SendBefore._(this._session, this._keys, this._spendable);

  final WalletSession _session;
  final Set<String> _keys;
  final BigInt? _spendable;

  /// Reads the rows of [session] as they are now, without a refresh; with
  /// [minimumConfirmations] also its spendable balance, so [StoredSend.nothingStored] can tell.
  static Future<SendBefore> take(WalletSession session, {BigInt? minimumConfirmations}) async {
    final keys = {for (final t in await session.transactions(refresh: false)) t.key};
    final spendable = minimumConfirmations == null
        ? null
        : (await session.summary(refresh: false, minimumConfirmations: minimumConfirmations)).spendable;
    return SendBefore._(session, keys, spendable);
  }

  /// What the send of [amount] to [to] that failed with [error] left behind. Rows that cannot be
  /// read again answer [StoredSend.unknown].
  Future<StoredSend> leftBehind({
    required WalletError error,
    required String to,
    required BigInt amount,
    required SentToMatch match,
    BigInt? minimumConfirmations,
  }) async {
    final List<TxEntry> after;
    try {
      after = await _session.transactions(refresh: false);
    } on Object {
      return StoredSend.unknown;
    }
    // Refused by the approval: this send stored nothing, whatever the wallet did meanwhile.
    if (refusedByApproval(error)) return StoredSend._(payment: null, stored: false, nothingStored: true);
    // One the other side cancelled on the relay too: it is open here until it is cancelled here.
    if (error.txId case final id?) {
      return StoredSend._(payment: after.where((t) => t.id == id).firstOrNull, stored: true, nothingStored: false);
    }
    final fresh = [for (final t in after) if (!_keys.contains(t.key) && t.kind == TxKind.sent) t];
    final waiting = fresh
        .where(
          (t) =>
              t.status == TxStatus.awaitingRecipient &&
              t.id != null &&
              txAmount(t).amount == amount &&
              switch (match) {
                SentToMatch.exact => t.counterparty?.trim() == to,
                SentToMatch.host => sentToHost(t.counterparty, to),
              },
        )
        .toList();
    var nothing = false;
    final before = _spendable;
    if (before != null && minimumConfirmations != null && waiting.isEmpty) {
      try {
        final spendable = (await _session.summary(refresh: false, minimumConfirmations: minimumConfirmations)).spendable;
        nothing = spendable == before && after.length == _keys.length && after.every((t) => _keys.contains(t.key));
      } on Object {
        // Not known, so not said.
      }
    }
    return StoredSend._(payment: waiting.length == 1 ? waiting.single : null, stored: fresh.isNotEmpty, nothingStored: nothing);
  }
}

/// What a failed send left in the wallet ([SendBefore.leftBehind]).
class StoredSend {
  const StoredSend._({this.payment, required this.stored, required this.nothingStored});

  /// The rows could not be read again: the send may wait in the history.
  static const StoredSend unknown = StoredSend._(stored: true, nothingStored: false);

  /// The payment the core stored for this send, waiting for its recipient with its coins
  /// locked; null when none matches, or more than one (another send of the same amount to the
  /// same recipient meanwhile): nothing tells them apart, so none is offered to cancel or resend.
  final TxEntry? payment;

  /// A new sent row of any recipient or amount is in the history, or the rows could not be read
  /// again.
  final bool stored;

  /// Nothing changed: no new row, and the spendable balance as before. Only told when the
  /// balance was taken before ([SendBefore.take] with minimum confirmations).
  final bool nothingStored;
}

/// [error] of a paying call as a [WalletError]: one of another kind (a crash in the core, a
/// platform error) can also come after the payment was made.
WalletError asWalletError(Object error) =>
    error is WalletError ? error : WalletError(kind: WalletErrorKind.other, message: '$error');

/// The sent rows of [session] whose keys are not in [before], not cancelled, of [amount] (null:
/// any); with [toSelf] only payments to this wallet itself. Null when the list cannot be read.
Future<List<TxEntry>?> newSentRows(WalletSession session, Set<String> before, {BigInt? amount, bool toSelf = false}) async {
  try {
    return [
      for (final t in await session.transactions(refresh: false))
        if (!before.contains(t.key) &&
            t.kind == TxKind.sent &&
            t.status != TxStatus.cancelled &&
            t.id != null &&
            (!toSelf || t.toSelf) &&
            (amount == null || txAmount(t).amount == amount))
          t,
    ];
  } on Object catch (e) {
    logWarn('send', 'payment list: ${e is WalletError ? e.kind.name : e.runtimeType}');
    return null;
  }
}

/// Runs [pay], a call that makes a payment of [amount] (null: any) and names it in some of its
/// errors only. When it fails with an error that names none, the rows of [session] before and
/// after tell: exactly one new sent row of that amount is the payment, and the error thrown
/// names it ([WalletError.waitingTxId]); several, or rows that cannot be read, make it one that
/// may have stored its payment ([WalletError.mayBeStored]). No new row: the error as it was, as
/// is one that says itself that its payment is stored ([leftWaiting]) or that the core ended it
/// ([endedByCore]). With [toSelf] only a payment to this wallet itself counts (a split).
///
/// Rows that cannot be read before the payment do not stop it.
Future<T> namingStored<T>(WalletSession session, BigInt? amount, Future<T> Function() pay, {bool toSelf = false}) async {
  Set<String>? before;
  try {
    before = {for (final t in await session.transactions(refresh: false)) t.key};
  } on Object {
    before = null;
  }
  try {
    return await pay();
  } on NoSharedMailbox {
    // Asked before anything is made.
    rethrow;
  } on Object catch (e) {
    final error = asWalletError(e);
    if (leftWaiting(error) || endedByCore(error.kind) || refusedByApproval(error)) rethrow;
    final fresh = before == null ? null : await newSentRows(session, before, amount: amount, toSelf: toSelf);
    if (fresh != null && fresh.isEmpty) rethrow;
    final named = fresh?.length == 1 ? fresh!.single.id : null;
    throw WalletError(
      kind: error.kind,
      message: error.message,
      txId: named,
      mayBeStored: named == null,
      setAside: error.setAside,
      retryAfterSecs: error.retryAfterSecs,
      refusal: error.refusal,
      slateRefusal: error.slateRefusal,
    );
  }
}

/// Whether a row that names [counterparty] can be a send to the listener [to]
/// ([SentToMatch.host]).
bool sentToHost(String? counterparty, String to) =>
    counterparty == null || _sameListener(counterparty, to) || counterparty.toLowerCase().contains(to.toLowerCase());

/// Whether [recorded], the listener URL LEPIC stored, is the http(s) URL [typed]: the same
/// scheme, host and port (the scheme's own when none is typed), the typed path being the start
/// of the recorded one.
bool _sameListener(String recorded, String typed) {
  final a = Uri.tryParse(recorded.trim());
  final b = Uri.tryParse(typed.trim());
  if (a == null || b == null || !a.hasAuthority || !b.hasAuthority) return false;
  if (a.scheme.toLowerCase() != b.scheme.toLowerCase() || a.host.toLowerCase() != b.host.toLowerCase() || a.port != b.port) return false;
  final path = b.path.replaceAll(RegExp(r'/+$'), '');
  return a.path == path || a.path.startsWith('$path/');
}
