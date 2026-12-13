// SPDX-License-Identifier: Apache-2.0
// First run never moves the Legacy Epicbox address: with the first Epicbox server not answering
// and the second answering, a new wallet and a restored one are made on the first, also when the
// node moves. The phone's create and restore share configAfterFirstRunServers. A restore moves it
// only to the server the user picked.
import 'dart:io';

import 'package:epic_wallet/src/desktop/data/desk_first_run_servers.dart';
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/state.dart' show deskApiProvider;
import 'package:epic_wallet/src/first_run_servers.dart';
import 'package:epic_wallet/src/first_run_servers_phone.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/send_preflight.dart';
import 'package:epic_wallet/src/settings_file/host_settings.dart';
import 'package:epic_wallet/src/settings_file/settings_providers.dart' show hostSettingsProvider;
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _password = 'test-pass-1234';
const _n1 = 'https://n1.example';
const _n2 = 'https://n2.example';

/// The first node does not answer.
class _Service extends FakeWalletService {
  _Service() : super(password: _password);

  @override
  Future<NodeTip> nodeTip({required WalletConfig config}) async =>
      config.nodeUrl == _n1 ? throw StateError('down') : NodeTip(height: BigInt.from(2500000), nodeVersion: '3.6.0');
}

/// The first Epicbox server does not answer.
class _Probe extends FakeRelayProbe {
  @override
  Future<bool> reachable(EpicboxRelay relay) async {
    probed.add(relay);
    return relay.host != 'r1.example';
  }
}

class _Config extends WalletConfigNotifier {
  @override
  WalletConfig? build() => mainnetPreset.config(dataDir: '/fake', nodeUrl: _n1, relay: const EpicboxRelay(host: 'r1.example'));
}

final _phonePick = FutureProvider<void>(phoneFirstRunServers);
final _deskPick = FutureProvider<void>(deskFirstRunServers);

void main() {
  late HostSettings before;

  setUp(() {
    before = hostSettings;
    hostSettings = before.withValues(const {
      'node.servers': [_n1, _n2],
      'epicbox.servers': ['r1.example', 'r2.example'],
    });
  });

  tearDown(() {
    hostSettings = before;
    resetFirstRunServers();
  });

  testWidgets('phone: the config a new or restored wallet is made with keeps the server', (tester) async {
    final probe = _Probe();
    late WidgetRef widgetRef;
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          walletServiceProvider.overrideWithValue(_Service()),
          secretStoreProvider.overrideWithValue(MemorySecretStore()),
          relayProbeProvider.overrideWithValue(probe),
          walletConfigProvider.overrideWith(_Config.new),
        ],
        child: Consumer(
          builder: (_, ref, _) {
            widgetRef = ref;
            return const SizedBox();
          },
        ),
      ),
    );
    startFirstRunServers(() => widgetRef.read(_phonePick.future));
    final config = await configAfterFirstRunServers(widgetRef);
    expect(config!.nodeUrl, _n2);
    expect(config.epicboxDomain, 'r1.example');
    expect(widgetRef.read(hostSettingsProvider).epicboxUse, 'r1.example');
    expect(probe.probed, isEmpty);
  });

  for (final (restore, picked) in [(false, null), (true, null), (true, 'r2.example')]) {
    test('desktop: a ${restore ? 'restored' : 'new'} wallet ${picked == null ? 'keeps the server' : 'is on the picked server'}', () async {
      final support = await Directory.systemTemp.createTemp('first-run-address-test-');
      final service = _Service();
      final wallet = LepicDeskWallet(
        service: service,
        walletDir: (chain) async {
          final dir = Directory(WalletRegistry.firstWalletDir(support.path, chain));
          await dir.create(recursive: true);
          return dir.path;
        },
        secrets: MemorySecretStore(),
        filesDir: () async => support,
        nodePoll: const Duration(hours: 1),
      );
      final probe = _Probe();
      final container = ProviderContainer(
        overrides: [deskApiProvider.overrideWithValue(wallet), relayProbeProvider.overrideWithValue(probe)],
      );
      addTearDown(() async {
        container.dispose();
        await wallet.dispose();
        await support.delete(recursive: true);
      });
      startFirstRunServers(() => container.read(_deskPick.future));
      if (restore) {
        await wallet.restoreWallet(name: 'Main', password: _password, phrase: service.phrase.split(' '), epicbox: picked);
      } else {
        await wallet.createWallet(name: 'Main', password: _password);
      }
      expect(service.createdConfig!.nodeUrl, _n2);
      final server = picked ?? 'r1.example';
      expect(hostSettings.epicboxUse, server);
      expect(hostSettings.epicboxLabels, unorderedEquals(['r1.example', 'r2.example']));
      expect(probe.probed, isEmpty, reason: 'the server need not answer');
      // The first time it listens is on that server.
      expect(await wallet.unlock(_password), isTrue);
      expect(service.session.openedConfig!.epicboxDomain, server);
      expect((await wallet.status()).epicbox.domain, server);
    });
  }
}
