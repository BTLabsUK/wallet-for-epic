// SPDX-License-Identifier: Apache-2.0
/// One approval is one payment, for the phone and the desktop. LEPIC refuses a second payment
/// with the slate id of an approval, and one that costs more than the fee the user saw; what is
/// needed here is that every try of one approval gives it the same id.
library;

import 'dart:math';

/// One approval of a payment by the user. LEPIC makes at most one payment per [slateId]
/// (`WalletErrorKind.slateIdTaken`) and none that costs more than [maxFee]
/// (`WalletErrorKind.feeAboveMaximum`).
class Approval {
  Approval(this.maxFee, {String? slateId}) : _slateId = slateId ?? _newSlateId();

  /// The network fee the user saw.
  final BigInt maxFee;

  /// The slate id of the payment. A payment of an invoice or a request keeps the id of whoever
  /// asked.
  String get slateId => _slateId;
  String _slateId;

  /// The payment made with [slateId] was cancelled before this approval: this one is another.
  void renew() => _slateId = _newSlateId();

  @override
  String toString() => 'Approval($slateId, $maxFee)';
}

/// The approvals of one payment screen, sheet or dialog. Keep it as long as that is open.
class Approvals {
  String? _what;
  Approval? _last;

  /// The approval of [what] with the [maxFee] on screen. [what] names the payment itself (its
  /// amount and who gets it, not how it goes there): the same payment keeps its slate id,
  /// however often it is pressed, by whatever method, and also when it is approved again with a
  /// new fee, because an earlier try may have stored it. Another one gets a new id.
  Approval give(String what, {required BigInt maxFee}) {
    if (_what != what) _last = null;
    _what = what;
    return _last = Approval(maxFee, slateId: _last?.slateId);
  }

  /// The payment approved last was made: the next approval is another payment, also of the same
  /// amount to the same recipient.
  void ended() => _last = null;
}

/// A random UUID (version 4), as LEPIC takes a slate id.
String _newSlateId() {
  final random = Random.secure();
  final bytes = [for (var i = 0; i < 16; i++) random.nextInt(256)];
  bytes[6] = bytes[6] & 0x0f | 0x40;
  bytes[8] = bytes[8] & 0x3f | 0x80;
  final hex = [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
