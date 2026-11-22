// SPDX-License-Identifier: Apache-2.0
// A payment the other install of the wallet read (one epic1 address, one reader per slot): its
// `recv` notice shows here as a pending "Receiving on <device>" row with the payer's message
// until this install's own chain check confirms it. The notice is only an update: it never
// counts toward a balance or a total, nothing of it reaches the wallet's log, a `status` or
// the cap ends it, and duplicates or replays add no row.
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart' show deskTx;
import 'package:epic_wallet/src/desktop/data/models.dart' show TxState;
import 'package:epic_wallet/src/desktop/screens/wallet/tx_display.dart' show statusOf, whoOf;
import 'package:epic_wallet/src/devices/device_history.dart';
import 'package:epic_wallet/src/devices/device_locks.dart' show holdMaxAge;
import 'package:epic_wallet/src/devices/device_model.dart';
import 'package:epic_wallet/src/pairing_fake.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/ui/common.dart' show TxPhase, txHeading, txPhase, txStatusLabel;
import 'package:epic_wallet/src/ui/tx_details_screen.dart' show txExplanation;
import 'package:epic_wallet/src/ui/home_parts.dart' show ownChangeOffChain;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'two_devices.dart';

const _message = 'For lunch';
final _amount = BigInt.from(30000000);

/// An hour before the test clock starts: within the cap, so an ending is told.
final _createdAt = DateTime.utc(2026, 10, 27, 11).millisecondsSinceEpoch ~/ 1000;

/// The answer the reading install [side] made to the payment, as LEPIC lists it there.
TxEntry _answer({bool confirmed = false, TxKind kind = TxKind.received, CancelReason? cancelReason}) => fakeTx(
  id: 5,
  slateId: 'e1-1',
  kind: kind,
  status: kind == TxKind.receivedCancelled
      ? TxStatus.cancelled
      : confirmed
      ? TxStatus.confirmed
      : TxStatus.awaitingConfirmation,
  confirmed: confirmed,
  blockHeight: confirmed ? BigInt.from(1001) : null,
  amountCredited: _amount,
  outputCommits: [cm(20)],
  messages: const [SlateMessage(role: SlateRole.sender, text: _message)],
  transport: 'epic1',
  epic1Via: Epic1Via.link,
  cancellable: !confirmed,
  cancelReason: cancelReason,
  createdAtUnix: _createdAt,
);

/// What the other install's chain check lists of the same coins.
TxEntry _onChain(Clock clock) => fakeTx(
  id: 10,
  kind: TxKind.received,
  status: TxStatus.confirmed,
  confirmed: true,
  blockHeight: BigInt.from(1001),
  amountCredited: _amount,
  outputCommits: [cm(20)],
  origin: TxOrigin.otherWallet,
  timeUnix: clock.now.millisecondsSinceEpoch ~/ 1000,
);

Future<List<TxEntry>> _history(Side side) async => mergeDeviceHistory(await side.session.transactions(refresh: false), side.service.book);

String _describe(List<TxEntry> rows) => rows.map((r) => '${r.key}:${r.origin.name}:${r.kind.name}:${r.status.name}:${r.deviceName}').join(', ');

void main() {
  late Clock clock;
  late Side a;
  late Side b;

  setUp(() async {
    clock = Clock();
    final net = FakePrivateNet();
    a = Side('Desktop', clock: clock, net: net);
    b = Side('Phone', clock: clock, net: net);
    await linkBoth(a, b);
  });

  test('a pending notice, then the chain: one row throughout, the message kept, confirmed from the chain row only', () async {
    a.session.transactionsValue = [_answer()];
    await settle(a, b);
    var rows = await _history(b);
    expect(rows, hasLength(1), reason: _describe(rows));
    final pending = rows.single;
    expect(pending.key, 'c:${cm(20)}', reason: 'the key the chain row carries too');
    expect(pending.origin, TxOrigin.otherWallet);
    expect(pending.deviceName, 'Desktop');
    expect(pending.kind, TxKind.received);
    expect(pending.status, TxStatus.awaitingConfirmation);
    expect(pending.confirmed, isFalse);
    expect(pending.blockHeight, isNull);
    expect(pending.amountCredited, _amount);
    expect(messageBy(pending.messages, SlateRole.sender), _message);
    expect(pending.cancellable, isFalse);
    expect(txPhase(pending, BigInt.from(1000), target: 10), TxPhase.waitingSender, reason: 'phone');
    expect(deskTx(pending, tip: 1000, minConf: 10, fallbackId: -1).state, TxState.waitingRecipient, reason: 'desktop');
    expect(deskTx(pending, tip: 1000, minConf: 10, fallbackId: -1).receivedOn, 'Desktop');
    // The device's word reads as pending on both, never as received or the sender's wait.
    final l = englishStrings;
    expect(txHeading(l, pending), 'Receiving on Desktop');
    expect(txStatusLabel(l, pending, BigInt.from(1000), target: 10), 'Pending');
    expect(txExplanation(l, pending, BigInt.from(1000), target: 10), startsWith('Desktop, linked to this wallet, reports this payment.'));
    final desk = deskTx(pending, tip: 1000, minConf: 10, fallbackId: -1);
    expect(whoOf(l, desk), 'Receiving on Desktop');
    expect(statusOf(l, desk).$1, 'Pending');

    // The reading install confirms first: nothing changes here until this chain check does.
    a.session.transactionsValue = [_answer(confirmed: true)];
    await settle(a, b);
    rows = await _history(b);
    expect(rows.single.confirmed, isFalse, reason: _describe(rows));

    // This install's chain check finds the coins: the chain's row takes the pending one's place.
    b.session.transactionsValue = [_onChain(clock)];
    await b.sync();
    rows = await _history(b);
    expect(rows, hasLength(1), reason: _describe(rows));
    expect(rows.single.id, 10);
    expect(rows.single.confirmed, isTrue);
    expect(rows.single.deviceName, 'Desktop');
    expect(messageBy(rows.single.messages, SlateRole.sender), _message);
    expect(txHeading(l, rows.single), 'Received on Desktop', reason: 'the chain row keeps its wording');
    expect(whoOf(l, deskTx(rows.single, tip: 1000, minConf: 10, fallbackId: -1)), 'Received on Desktop');

    // The reading install keeps its own row and no other.
    expect(_describe(await _history(a)), _describe(a.session.transactionsValue));
  });

  group('a notice without the chain never counts', () {
    test('balance, totals and the wallet log stay as they were', () async {
      final summary = b.session.summaryValue;
      a.session.transactionsValue = [_answer()];
      await settle(a, b);
      final rows = await _history(b);
      expect(rows, hasLength(1));
      expect(b.session.summaryValue, same(summary), reason: 'the balance is LEPIC\'s alone');
      expect(await b.session.transactions(refresh: false), isEmpty, reason: 'nothing written to the wallet');
      expect(ownChangeOffChain(rows), BigInt.zero, reason: 'not the wallet\'s own change');
      expect(senderReportsPosted(rows.single, now: clock.now), isFalse, reason: 'not in the sender-posted figure');
      expect(deskTx(rows.single, tip: 1000, minConf: 10, fallbackId: -1).senderPosted, isFalse);
    });

    test("the reading install's receive expires: a status ends the row", () async {
      a.session.transactionsValue = [_answer()];
      await settle(a, b);
      expect(await _history(b), hasLength(1));
      a.session.transactionsValue = [_answer(kind: TxKind.receivedCancelled, cancelReason: CancelReason.expiry)];
      await settle(a, b);
      expect(b.service.book.heard['e1-1']!.ended, isTrue);
      expect(await _history(b), isEmpty);
      // Told once: a later run sends nothing more.
      final announced = a.service.book.announced['recv:e1-1'];
      await settle(a, b);
      expect(a.service.book.announced['recv:e1-1'], announced);
    });

    test('nobody ends it: it goes after the cap, and a later notice does not bring it back', () async {
      a.session.transactionsValue = [_answer()];
      await settle(a, b);
      clock.now = clock.now.add(holdMaxAge - const Duration(minutes: 1));
      await b.sync();
      expect(await _history(b), hasLength(1), reason: 'within the cap');
      clock.now = clock.now.add(const Duration(minutes: 2));
      await b.sync();
      expect(b.service.book.heard['e1-1']!.ended, isTrue);
      expect(await _history(b), isEmpty);
      // The reading install tells it again (its row confirmed, then listed unconfirmed).
      a.session.transactionsValue = [_answer(confirmed: true)];
      await settle(a, b);
      a.session.transactionsValue = [_answer()];
      await settle(a, b);
      expect(await _history(b), isEmpty);
    });
  });

  group('duplicates and replays', () {
    test('the same payment told twice: one row, dated by the first notice', () async {
      a.session.transactionsValue = [_answer()];
      await settle(a, b);
      final first = (await _history(b)).single.timeUnix;
      clock.now = clock.now.add(const Duration(hours: 1));
      // Its row confirmed then listed unconfirmed again: the reading install tells it again.
      a.session.transactionsValue = [_answer(confirmed: true)];
      await settle(a, b);
      a.session.transactionsValue = [_answer()];
      await settle(a, b);
      final rows = await _history(b);
      expect(rows, hasLength(1), reason: _describe(rows));
      expect(rows.single.timeUnix, first);
    });

    test('a replay after the chain confirmed it adds nothing', () async {
      a.session.transactionsValue = [_answer()];
      await settle(a, b);
      b.session.transactionsValue = [_onChain(clock)];
      await b.sync();
      a.session.transactionsValue = [_answer(confirmed: true)];
      await settle(a, b);
      a.session.transactionsValue = [_answer()];
      await settle(a, b);
      final rows = await _history(b);
      expect(rows, hasLength(1), reason: _describe(rows));
      expect(rows.single.id, 10);
    });

    test('this install answered the same payment too: its own row, no second one', () async {
      b.session.transactionsValue = [
        fakeTx(id: 9, slateId: 'e1-1', kind: TxKind.received, status: TxStatus.awaitingConfirmation, amountCredited: _amount, outputCommits: [cm(21)], cancellable: true),
      ];
      a.session.transactionsValue = [_answer()];
      await settle(a, b);
      final rows = await _history(b);
      expect(rows, hasLength(1), reason: _describe(rows));
      expect(rows.single.id, 9);
    });
  });

  test('what was heard survives a restart, ended or not', () async {
    a.session.transactionsValue = [_answer()];
    await settle(a, b);
    final book = b.service.book;
    final again = DeviceBook.fromJson(book.toJson())!;
    expect(again.heard['e1-1']!.amount, _amount);
    expect(again.heard['e1-1']!.heardAt.millisecondsSinceEpoch, book.heard['e1-1']!.heardAt.millisecondsSinceEpoch);
    expect(again.heard['e1-1']!.ended, isFalse);
    expect(mergeDeviceHistory(const [], again), hasLength(1));
    // An older book without it reads as nothing heard.
    expect(DeviceBook.fromJson({...book.toJson()}..remove('heard'))!.heard, isEmpty);
  });
}
