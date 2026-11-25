// SPDX-License-Identifier: Apache-2.0
// A spend by another wallet with this recovery phrase whose change the chain check recorded as a
// receive before the refresh saw the coins go is one row: what left the wallet.
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart' show deskTx;
import 'package:epic_wallet/src/devices/device_history.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

String _c(int i) => '08${i.toRadixString(16).padLeft(64, '0')}';

BigInt _epic(String v) {
  final parts = '$v.0'.split('.');
  return BigInt.parse(parts[0]) * BigInt.from(100000000) + BigInt.parse(parts[1].padRight(8, '0'));
}

/// The case a user saw: 30,345.538 spent at the tip of a refresh, its 29,345.53 change found a
/// few blocks earlier and five minutes before.
TxEntry _spend({BigInt? credited, List<String>? spent}) => fakeTx(
  key: 'spend',
  kind: TxKind.sent,
  origin: TxOrigin.otherWallet,
  amountDebited: _epic('30345.538'),
  amountCredited: credited ?? BigInt.zero,
  blockHeight: BigInt.from(3813900),
  createdAtUnix: 1790000300,
  spentCommits: spent ?? [_c(1)],
);

TxEntry _received({String key = 'change', String amount = '29345.53', int height = 3813895, int at = 1790000000, int output = 2}) => fakeTx(
  key: key,
  origin: TxOrigin.otherWallet,
  amountCredited: _epic(amount),
  blockHeight: BigInt.from(height),
  createdAtUnix: at,
  outputCommits: [_c(output)],
);

void main() {
  test('the change recorded as a receive folds into the spend: one row, what left', () {
    final rows = foldMoves([_spend(), _received(), fakeTx(key: 'mine', amountCredited: _epic('5'))]);
    expect(rows.map((r) => r.key), ['spend', 'mine']);
    final spend = rows.first;
    expect(spend.amountCredited, _epic('29345.53'));
    expect(spend.amountDebited, _epic('30345.538'));
    expect(txAmount(spend), (amount: _epic('1000.008'), outgoing: true));
    expect(spend.outputCommits, [_c(2)]);
    expect(spend.move, isNull);
    // The desktop row: the net as its figure, the change as credited.
    final tx = deskTx(spend, tip: 3813910, minConf: 10, fallbackId: -1);
    expect(tx.amount, _epic('1000.008').toInt());
    expect(tx.credited, _epic('29345.53').toInt());
  });

  test('a spend LEPIC already credited some change takes the rest', () {
    final rows = foldMoves([_spend(credited: _epic('100')), _received(amount: '200', output: 3)]);
    expect(rows.single.amountCredited, _epic('300'));
  });

  test('far below the spend and recorded long before: a receive of its own', () {
    final rows = [_spend(), _received(height: 3813900 - otherWalletChangeBlocks - 1, at: 1790000300 - otherWalletChangeSeconds - 1)];
    expect(foldMoves(rows).length, 2);
  });

  test('far below in blocks but recorded with the spend: its change', () {
    final rows = foldMoves([_spend(), _received(height: 3812000, at: 1790000200)]);
    expect(rows.single.key, 'spend');
  });

  test('a receive above the spend, one the spend used, or one that leaves no outflow stays', () {
    expect(foldMoves([_spend(), _received(height: 3813901)]).length, 2);
    expect(foldMoves([_spend(spent: [_c(2)]), _received()]).length, 2);
    expect(foldMoves([_spend(), _received(amount: '30345.538')]).length, 2);
  });

  test("a linked device's receive is no change of another wallet's spend", () {
    final theirs = _received().withDeviceName('Phone');
    expect(foldMoves([_spend(), theirs]).length, 2);
  });

  test('each receive goes to the nearest spend at or above its block', () {
    final low = fakeTx(
      key: 'low',
      kind: TxKind.sent,
      origin: TxOrigin.otherWallet,
      amountDebited: _epic('10'),
      blockHeight: BigInt.from(3813890),
      createdAtUnix: 1789999000,
      spentCommits: [_c(7)],
    );
    final rows = foldMoves([_spend(), _received(key: 'a', amount: '4', height: 3813885, at: 1789998900, output: 4), _received(), low]);
    expect(rows.map((r) => r.key), ['spend', 'low']);
    expect(rows.first.amountCredited, _epic('29345.53'));
    expect(rows.last.amountCredited, _epic('4'));
  });

  test('no spend by another wallet: the same list', () {
    final rows = [_received(), fakeTx(key: 'mine')];
    expect(identical(foldMoves(rows), rows), isTrue);
  });
}
