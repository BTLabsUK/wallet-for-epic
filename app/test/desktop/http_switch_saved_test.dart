// SPDX-License-Identifier: Apache-2.0
// The Link · HTTP switch is saved in the app's settings file: turned off in Settings, it stays
// off at the next start (the wallet opens with the file's switch).
import 'package:epic_wallet/src/desktop/data/state.dart';
import 'package:epic_wallet/src/desktop/data/desk_store.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// A fresh app start on [store]: its settings read before the first frame, as main does.
Future<ProviderContainer> _start(DeskStore store) async {
  final boot = await DeskBoot.load(store);
  final container = ProviderContainer(
    overrides: [
      deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero)),
      deskStoreProvider.overrideWithValue(store),
      deskBootProvider.overrideWithValue(boot),
    ],
    retry: (_, _) => null,
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('HTTP turned on then off is saved off for the next start', () async {
    final store = DeskStore(MemorySecretStore());
    final first = await _start(store);
    final n = first.read(deskProvider.notifier);
    await n.setHttp(true);
    expect((await store.settings()).payments.linkHttp, isTrue);
    await n.setHttp(false);
    expect((await store.settings()).payments.linkHttp, isFalse);
    expect((await DeskBoot.load(store)).settings.payments.linkHttp, isFalse);
  });
}
