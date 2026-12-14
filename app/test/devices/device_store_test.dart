// SPDX-License-Identifier: Apache-2.0
import 'package:epic_wallet/src/devices/device_model.dart';
import 'package:epic_wallet/src/devices/device_store.dart';
import 'package:epic_wallet/src/models.dart' show Chain;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:flutter_test/flutter_test.dart';

String withCode(String name, String code) => '$name $code';

void main() {
  test('a device with no links keeps its id and name from one wallet open to the next', () async {
    final secrets = MemorySecretStore();
    // Each open (unlock, wallet switch, restart) builds a new service, and so a new load.
    final first = await DeviceStore(secrets, chain: Chain.mainnet, walletId: 'w1').load(defaultName: 'Desktop', withCode: withCode, keep: true);
    final second = await DeviceStore(secrets, chain: Chain.mainnet, walletId: 'w1').load(defaultName: 'Desktop', withCode: withCode, keep: true);
    expect(second.deviceId, first.deviceId);
    expect(second.deviceName, first.deviceName);
    expect(first.deviceName, 'Desktop ${deviceCode(first.deviceId)}');
  });

  test('a read-only look at a wallet with no book writes nothing', () async {
    final secrets = MemorySecretStore();
    await DeviceStore(secrets, chain: Chain.mainnet, walletId: 'w1').load(defaultName: '');
    expect(secrets.values, isEmpty);
  });

  test('a store that cannot be read is not written over by the stand-in book', () async {
    final secrets = _Unreadable();
    final store = DeviceStore(secrets, chain: Chain.mainnet, walletId: 'w1');
    await store.load(defaultName: 'Desktop', withCode: withCode, keep: true);
    expect(secrets.writes, 0);
  });
}

class _Unreadable extends MemorySecretStore {
  int writes = 0;
  @override
  Future<String?> read(String key) async => throw StateError('locked');
  @override
  Future<void> write(String key, String value) async => writes++;
}
