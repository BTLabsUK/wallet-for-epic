// SPDX-License-Identifier: Apache-2.0
// Rows no notice explains: the chain check of one device finds coins of the wallet that another
// install spent. It asks the linked device (`whose`); that device answers with the payment's own
// notice, and the row reads as its payment with the amount and fee, or says the coins are none of
// its own (`notMine`), and only then the row names a third install.
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart' show deskTx;
import 'package:epic_wallet/src/devices/device_history.dart';
import 'package:epic_wallet/src/devices/device_wire.dart';
import 'package:epic_wallet/src/pairing_fake.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'two_devices.dart';

final _k1 = '09${'1' * 64}';

/// 4 EPIC (fee 0.008) from coin 2 (5 EPIC): its change is 0.992 EPIC.
final _amount = BigInt.from(400000000);
final _fee = BigInt.from(800000);
final _inputs = BigInt.from(500000000);
final _change = _inputs - _amount - _fee;

/// The sending device's own send, confirmed before it ever told the other device.
TxEntry _sent() => fakeTx(
  id: 7,
  slateId: 'pay-1',
  kind: TxKind.sent,
  status: TxStatus.confirmed,
  confirmed: true,
  blockHeight: BigInt.from(1001),
  amountDebited: _inputs,
  amountCredited: _change,
  fee: _fee,
  finalizedAtUnix: 1790000100,
  kernelExcess: _k1,
  outputCommits: [cm(20)],
  counterparty: 'esSameWalletKey@epicbox.epiccash.com',
);

/// LEPIC's "sent from another wallet" row for coin 2, its change found too.
TxEntry _spend() => fakeTx(
  key: 'l:spend',
  kind: TxKind.sent,
  status: TxStatus.confirmed,
  confirmed: true,
  blockHeight: BigInt.from(1001),
  amountCredited: _change,
  amountDebited: _inputs,
  outputCommits: [cm(20)],
  origin: TxOrigin.otherWallet,
  spentCommits: [cm(2)],
);

/// Coin 2 spent by tx [txId] (none: a spend this device's records do not hold), change 20.
List<WalletOutput> _afterSpend({int? txId}) => [
  coin(1, 5),
  coin(2, 5, status: WalletOutputStatus.spent, txId: txId),
  coin(3, 2),
  coin(20, 1, txId: txId),
];

void _onChain(Side side) {
  side.session.outputsValue = _afterSpend();
  side.session.transactionsValue = [_spend()];
  side.session.kernelsOnChain = {_k1: const KernelLocation(height: 1001, mmrIndex: 1)};
}

Future<List<TxEntry>> _history(Side side) async => mergeDeviceHistory(await side.session.transactions(refresh: false), side.service.book);

void main() {
  late Side phone;
  late Side desk;

  setUp(() async {
    final clock = Clock();
    final net = FakePrivateNet();
    phone = Side('Mobile P7', clock: clock, net: net);
    desk = Side('Desktop', clock: clock, net: net);
    await linkBoth(phone, desk);
  });

  test('a send of the linked device no notice explained: asked, it answers, the row is its payment with amount and fee', () async {
    // The phone's send confirmed before it told the desktop: it never announces it.
    phone.session.transactionsValue = [_sent()];
    phone.session.outputsValue = _afterSpend(txId: 7);
    _onChain(desk);
    await desk.sync();
    var rows = await _history(desk);
    expect(rows.single.origin, TxOrigin.otherWallet);
    expect(rows.single.thirdInstall, isFalse, reason: 'no answer yet: no third install');
    expect(desk.service.book.asked, contains(cm(2)));

    await settle(phone, desk);
    rows = await _history(desk);
    expect(rows, hasLength(1));
    final row = rows.single;
    expect(row.origin, TxOrigin.linkedDevice);
    expect(row.deviceName, 'Mobile P7');
    expect(row.slateId, 'pay-1');
    expect(row.fee, _fee);
    expect(row.amountDebited - row.amountCredited, _amount + _fee);
    expect(row.thirdInstall, isFalse);
    expect(desk.service.book.disowned, isEmpty);
  });

  test('a spend neither device made: the linked device says so, and only then a third install is named', () async {
    // The phone's chain check found coin 2 spent too, by no payment of its own.
    phone.session.outputsValue = _afterSpend();
    phone.session.transactionsValue = [_spend()];
    _onChain(desk);
    await desk.sync();
    expect((await _history(desk)).single.thirdInstall, isFalse);

    await settle(phone, desk);
    final row = (await _history(desk)).single;
    expect(row.origin, TxOrigin.otherWallet);
    expect(row.deviceName, isNull);
    expect(row.thirdInstall, isTrue);
    expect(deskTx(row, tip: 1020, minConf: 10, fallbackId: -1).thirdInstall, isTrue);
  });

  test('the linked device has not found the coin: it says nothing, and the row names no third install', () async {
    _onChain(desk);
    await settle(phone, desk);
    final row = (await _history(desk)).single;
    expect(row.thirdInstall, isFalse);
    expect(desk.service.book.asked, [cm(2)], reason: 'each coin is asked once');
  });

  test('whose and notMine bodies: 1 to 16 commitments', () {
    for (final t in [NoticeType.whose, NoticeType.notMine]) {
      expect(noticeBodyValid(t, {'coins': [cm(2)]}), isTrue);
      expect(noticeBodyValid(t, {'coins': [for (var i = 0; i < maxWhoseCoins; i++) cm(i)]}), isTrue);
      expect(noticeBodyValid(t, {'coins': [for (var i = 0; i <= maxWhoseCoins; i++) cm(i)]}), isFalse);
      expect(noticeBodyValid(t, {'coins': <String>[]}), isFalse);
      expect(noticeBodyValid(t, {'coins': ['zz']}), isFalse);
      expect(noticeBodyValid(t, {}), isFalse);
    }
  });
}
