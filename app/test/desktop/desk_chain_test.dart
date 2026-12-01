// SPDX-License-Identifier: Apache-2.0
// The node layer's chain follows a dev build's network switch on Welcome: a node on floonet is
// not measured against the mainnet tip because the app started on mainnet.

import 'package:epic_wallet/src/desktop/data/desk_node.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/state.dart' show deskApiProvider;
import 'package:epic_wallet/src/models.dart' show Chain;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the chain follows a switch of network after it was first read', () async {
    final api = MockDeskWallet();
    final c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(api)]);
    addTearDown(c.dispose);
    final seen = <Chain>[];
    c.listen(deskChainProvider, (_, next) => seen.add(next), fireImmediately: true);
    expect(seen, [Chain.mainnet]);
    await api.useNetwork('floonet');
    await Future<void>.delayed(Duration.zero);
    expect(c.read(deskChainProvider), Chain.floonet);
    expect(seen, [Chain.mainnet, Chain.floonet]);
  });
}
