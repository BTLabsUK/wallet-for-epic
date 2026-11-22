// SPDX-License-Identifier: Apache-2.0
/// The epic1 link of a contact, checked by LEPIC: the contact editors (phone and desktop) and
/// epic1 Send use it. A bare epic1 address is read as `epic:<address>`, a link without an
/// amount.
library;

import 'epic1.dart' show Epic1Wallet;
import 'l10n.dart';
import 'models.dart' show Contact, WalletError, WalletErrorKind;
import 'recipient.dart' show epic1AsLink, epic1Shaped;

/// What LEPIC makes of a text of epic1 shape.
enum Epic1Check {
  /// A link or bare address this wallet can pay: stored as typed.
  link,

  /// A link or address of the other network.
  otherNetwork,

  /// A link whose servers this wallet cannot reach.
  cannotPay,

  /// A link or address made by an older version of the app: no longer readable.
  olderVersion,

  /// Not an epic1 link or address.
  invalid,
}

/// Checks [text] with [wallet]'s `readLink`, LEPIC's own parser. A bare address is read as
/// `epic:<address>`, so a mistyped one is [Epic1Check.invalid]. With no wallet (locked) only
/// the shape is known: a link counts.
Future<Epic1Check> checkEpic1(Epic1Wallet? wallet, String text) async {
  final t = text.trim().replaceAll(RegExp(r'\s'), '');
  if (!epic1Shaped(t)) return Epic1Check.invalid;
  if (wallet == null) return Epic1Check.link;
  try {
    await wallet.readLink(epic1AsLink(t));
    return Epic1Check.link;
  } on WalletError catch (e) {
    return switch (e.kind) {
      WalletErrorKind.epic1CannotPay => Epic1Check.cannotPay,
      WalletErrorKind.epic1WrongNetwork => Epic1Check.otherNetwork,
      WalletErrorKind.epic1OlderVersion => Epic1Check.olderVersion,
      _ => Epic1Check.invalid,
    };
  }
}

/// The line under the field for [check]; null for a payable link. [invalid] is the field's own
/// "not a valid address" sentence.
String? epic1CheckText(AppLocalizations l, Epic1Check check, {required String invalid}) => switch (check) {
  Epic1Check.link => null,
  Epic1Check.otherNetwork => l.deskE1ErrWrongNetwork,
  Epic1Check.cannotPay => l.deskE1ErrCannotPay,
  Epic1Check.olderVersion => l.deskE1ErrOlderVersion,
  Epic1Check.invalid => invalid,
};

/// The link Send pays [contact] by first: its epic1 link while epic1 is on, whatever other way
/// it has (an address of a method, a pairing), which stays the other choice. Null with epic1
/// off or no link: the classic way. The same rule on the phone and the desktop.
String? contactEpic1First(Contact contact, {required bool epic1On}) => epic1On ? contact.epic1 : null;
