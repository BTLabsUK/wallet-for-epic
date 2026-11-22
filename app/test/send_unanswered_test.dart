// SPDX-License-Identifier: Apache-2.0
// A send over stock Epicbox the core marks unanswered after a day: the status word and the
// sentence on both platforms; a payment already answered or ended reads as ever.

import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart' show deskTx;
import 'package:epic_wallet/src/desktop/screens/wallet/tx_display.dart';
import 'package:epic_wallet/src/desktop/widgets/surfaces.dart' show ETone;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/tx_details_screen.dart' show txExplanation;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;
final _now = DateTime(2026, 11, 20, 12);
final _tip = BigInt.from(1000);
int _unix(Duration ago) => _now.subtract(ago).millisecondsSinceEpoch ~/ 1000;

/// Sent two days ago, marked unanswered a day later.
TxEntry _send({bool unanswered = true, TxStatus status = TxStatus.awaitingRecipient, TxKind kind = TxKind.sent}) => fakeTx(
  slateId: 'sent-1',
  id: 4,
  kind: kind,
  status: status,
  amountDebited: BigInt.from(150000000),
  transport: 'epicbox',
  counterparty: 'esRecipient@epicbox.epiccash.com',
  cancellable: true,
  createdAtUnix: _unix(const Duration(days: 2)),
  unansweredAtUnix: unanswered ? _unix(const Duration(days: 1)) : null,
);

void main() {
  test('phone: the row says not answered yet and the details say what that means', () {
    expect(sendUnanswered(_send()), isTrue);
    expect(txStatusLabel(_l, _send(), _tip, now: _now), _l.mailboxNotAnswered);
    expect(txExplanation(_l, _send(), _tip, now: _now), _l.txDetailsUnanswered);
  });

  test('phone: a send without the mark, or one that ended, reads as before', () {
    final plain = _send(unanswered: false);
    expect(sendUnanswered(plain), isFalse);
    expect(txStatusLabel(_l, plain, _tip, now: _now), isNot(_l.mailboxNotAnswered));
    expect(txExplanation(_l, plain, _tip, now: _now), isNot(_l.txDetailsUnanswered));
    final cancelled = _send(status: TxStatus.cancelled, kind: TxKind.sentCancelled);
    expect(sendUnanswered(cancelled), isFalse);
    expect(txStatusLabel(_l, cancelled, _tip, now: _now), isNot(_l.mailboxNotAnswered));
  });

  test('desktop: the row warns with the same words', () {
    final tx = deskTx(_send(), tip: 1000, minConf: 10, fallbackId: -1, now: _now);
    expect(tx.unanswered, isTrue);
    expect(statusOf(_l, tx), (_l.mailboxNotAnswered, ETone.warn));
    final plain = deskTx(_send(unanswered: false), tip: 1000, minConf: 10, fallbackId: -1, now: _now);
    expect(plain.unanswered, isFalse);
    expect(statusOf(_l, plain).$1, isNot(_l.mailboxNotAnswered));
  });
}
