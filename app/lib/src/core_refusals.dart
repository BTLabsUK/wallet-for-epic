// SPDX-License-Identifier: Apache-2.0
/// What some of the core's refusals say, read from their text at the seam
/// (`mapLepicError`) and nowhere else: screens decide by [WalletError.refusal] and
/// [WalletError.slateRefusal]. Plain Dart: the wallet core reads these.
///
/// Exact English text: the core's tests pin it (lepic-wallet-contacts delivery/epicbox.rs,
/// lepic-epicbox mux and client; lepic-wallet finalize.rs and receive.rs word the payment file
/// refusals). Error kinds for the file refusals in the bridge would replace this.
library;

import 'models.dart';
import 'network.dart' show EpicboxRelay;

/// The refusal in [message], or null when no server refused the post: it was unreachable, or
/// the error is about something else. [mailbox] is the one the core names (`WalletError.mailbox`,
/// `host[:port]`); null when the refusal names none.
PostRefusal? postRefusalOf(String message, {String? mailbox}) {
  if (!message.contains('refused the post')) return null;
  if (mailbox == null || mailbox.isEmpty) return const PostRefusal();
  return PostRefusal(mailbox: EpicboxRelay.parse(mailbox)?.label ?? mailbox);
}

/// Which payment file refusal [message] is, the message of an invalid slate: a response to a
/// payment this wallet did not send (`FinalizeError::UnknownSlate`), or a payment file under
/// the id of a payment this wallet already has (`ReceiveError::AlreadyReceived`). Null for
/// every other reason. Only the first line counts: the lines after it are the error's sources.
SlateRefusal? slateRefusalOf(String message) {
  final reason = message.split('\n').first;
  if (reason.contains('answers no transaction this wallet sent')) return SlateRefusal.notSent;
  if (reason.contains('was already received as transaction')) return SlateRefusal.alreadyReceived;
  return null;
}

final RegExp _sendEnded = RegExp(r'transaction \d+ is (cancelled|expired) and cannot be finalized');

/// Whether [message], the message of an invalid argument, refuses the response to a send this
/// wallet cancelled or let expire (`FinalizeError::NotFinalizable`). Only the first line
/// counts, as in [slateRefusalOf].
bool isSendCancelledRefusal(String message) => _sendEnded.hasMatch(message.split('\n').first);
