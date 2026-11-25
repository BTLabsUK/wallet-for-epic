// SPDX-License-Identifier: Apache-2.0
// A payment from the wallet to itself (an epic1 link of its own, paid on one linked device and
// collected on the other, or on the same one) is one row: a move that cost only the fee.
import 'package:epic_wallet/l10n/app_localizations_en.dart';
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart' show deskTx;
import 'package:epic_wallet/src/devices/device_history.dart';
import 'package:epic_wallet/src/ui/common.dart' show moveTitle;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

String _c(int i) => '08${i.toRadixString(16).padLeft(64, '0')}';

final _fee = BigInt.from(800000);
final _sent = BigInt.from(400000000);

/// This device's send of 4 EPIC with 1 EPIC of change, from a 5.008 coin.
TxEntry _pay({String slate = 'e1', TxKind kind = TxKind.sent, String? transport}) => fakeTx(
  key: 'pay',
  slateId: slate,
  kind: kind,
  amountCredited: BigInt.from(100000000),
  amountDebited: _sent + BigInt.from(100000000) + _fee,
  fee: _fee,
  outputCommits: [_c(9)],
  transport: transport,
);

/// This device's receive of the same payment.
TxEntry _collect({String? slate = 'e1'}) => fakeTx(key: 'collect', slateId: slate, amountCredited: _sent, outputCommits: [_c(2)], createdAtUnix: 1790000050);

void main() {
  final l = AppLocalizationsEn();

  test('one install pays its own link: one row, short only the fee', () {
    final rows = foldMoves([_pay(), _collect(), fakeTx(key: 'other', slateId: 'x')]);
    expect(rows.map((r) => r.key), ['pay', 'other']);
    final move = rows.first;
    expect(move.move, isNotNull);
    expect(move.move!.amount, _sent);
    expect(move.move!.from, isNull);
    expect(move.move!.to, isNull);
    expect(move.amountDebited - move.amountCredited, _fee);
    expect(move.outputCommits, containsAll([_c(9), _c(2)]));
    expect(txAmount(move), (amount: _fee, outgoing: true));
    expect(moveTitle(l, move.move!), l.deskTxThisWallet);
  });

  test('paid here, collected on the linked device (its receive by the chain check)', () {
    final theirs = fakeTx(key: 'chain', origin: TxOrigin.otherWallet, amountCredited: _sent, outputCommits: [_c(2)]).withDeviceName('Phone');
    final rows = foldMoves([_pay(), theirs], slateOfOutput: {_c(2): 'e1'});
    expect(rows.single.move!.to, 'Phone');
    expect(rows.single.move!.from, isNull);
    expect(moveTitle(l, rows.single.move!), 'Moved to Phone');
    expect(rows.single.thirdInstall, isFalse);
  });

  test('paid on the linked device, collected here', () {
    final theirs = fakeTx(key: 'd:dev:e1', slateId: 'e1', kind: TxKind.sent, origin: TxOrigin.linkedDevice, amountDebited: _sent + _fee, fee: _fee).withDeviceName('Phone');
    final rows = foldMoves([theirs, _collect()]);
    final move = rows.single;
    expect(move.key, 'd:dev:e1');
    expect(move.move!.from, 'Phone');
    expect(move.move!.to, isNull);
    expect(moveTitle(l, move.move!), 'Moved from Phone');
    expect(txAmount(move).amount, _fee);
    // The desktop: the fee as its figure, its title, and no response file to wait for.
    final tx = deskTx(move, tip: 1000, minConf: 10, fallbackId: -1);
    expect(tx.amount, _fee.toInt());
    expect(tx.move, isNotNull);
    expect(tx.byFile, isFalse);
  });

  test('a split, a cancelled send and an unanswered send stay as they are', () {
    final split = [_pay(transport: 'self'), _collect()];
    expect(foldMoves(split).length, 2);
    final cancelled = [_pay(kind: TxKind.sentCancelled), _collect()];
    expect(foldMoves(cancelled).length, 2);
    final alone = [_pay()];
    expect(identical(foldMoves(alone), alone), isTrue);
    final otherSlate = [_pay(), _collect(slate: 'e2')];
    expect(foldMoves(otherSlate).every((r) => r.move == null), isTrue);
  });

  test('a linked device\'s pending send by file offers no Finalize here', () {
    final theirs = fakeTx(key: 'd:dev:f1', slateId: 'f1', kind: TxKind.sent, status: TxStatus.awaitingRecipient, confirmed: false, origin: TxOrigin.linkedDevice, amountDebited: _sent + _fee, fee: _fee).withDeviceName('Phone');
    expect(deskTx(theirs, tip: 1000, minConf: 10, fallbackId: -1).byFile, isFalse);
  });
}
