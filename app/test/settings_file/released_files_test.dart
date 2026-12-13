// SPDX-License-Identifier: Apache-2.0
// An update from a released version keeps the Legacy Epicbox server (the first of
// `epicbox.servers`) and leaves the file as it is: the settings.toml each release wrote
// (test/fixtures/settings_toml), opened with the shipped default copy and configuration.
import 'dart:convert';
import 'dart:io';

import 'package:epic_wallet/src/advanced.dart' show NetworkMode;
import 'package:epic_wallet/src/network_gate.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/settings_file/host_settings.dart';
import 'package:epic_wallet/src/settings_file/settings_backend_io.dart';
import 'package:epic_wallet/src/settings_file/settings_controller.dart';
import 'package:epic_wallet/src/settings_file/settings_notice.dart';
import 'package:epic_wallet/src/settings_file/settings_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toml/toml.dart';

import '../support/test_settings.dart';

const _first = {
  '26.10.24': 'epicbox.epiccash.com',
  '26.11.0': 'epicbox.epiccash.com',
  '26.11.9': 'epicbox.btlabs.uk',
  '26.12.1': 'epicbox.btlabs.uk',
};
const _own = 'box.own.invalid:8443';
final _servers = RegExp(r'servers = \[\n(?:  "epicbox[^"]*",\n)+\]\n');

/// The shipped files, read from the package folder.
class _Assets extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(await File(key).readAsBytes());
}

void main() {
  late Directory dir;
  late File file;
  SettingsFileController? open;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('released_files_test');
    file = File('${dir.path}/settings.toml');
  });

  tearDown(() async {
    await open?.close();
    open = null;
    hostSettings = testSettings();
    shippedHostSettings = hostSettings;
    NetGate.set(NetworkMode.standard);
    await dir.delete(recursive: true);
  });

  /// The app's own start on the folder.
  Future<SettingsFileController> start([Map<String, String> store = const {}, List<String> walletIds = const []]) async =>
      open = await openAppSettingsOn(
        backend: FileSettingsBackend(dir),
        store: MemorySecretStore({...store}),
        bundle: _Assets(),
        walletIds: () async => walletIds,
      );

  String released(String version) => File('test/fixtures/settings_toml/$version.toml').readAsStringSync();

  for (final MapEntry(key: version, value: first) in _first.entries) {
    test("$version's file: the same first server, not a byte changed", () async {
      await file.writeAsString(released(version));
      final bytes = await file.readAsBytes();
      final c = await start();
      expect(c.settings.epicboxUse, first);
      expect(await file.readAsBytes(), bytes);
      expect(c.notices, isEmpty);
    });

    test("$version's file with an own server first: the same", () async {
      await file.writeAsString(released(version).replaceFirst('  "$first",\n', '  "$_own",\n  "$first",\n'));
      final bytes = await file.readAsBytes();
      final c = await start();
      expect(c.settings.epicboxUse, _own);
      expect(await file.readAsBytes(), bytes);
      expect(c.notices, isEmpty);
    });

    test("$version's file without epicbox.servers: the server 26.12.1 uses for it", () async {
      final text = released(version).replaceFirst(_servers, '');
      expect(text, isNot(contains('"epicbox.')));
      await file.writeAsString(text);
      final c = await start();
      expect(c.settings.epicboxUse, 'epicbox.btlabs.uk');
      expect(c.notices, isEmpty);
      // Written, so a later default order does not change it.
      expect((TomlDocument.parse(await file.readAsString()).toMap()['epicbox'] as Map)['servers'], shippedSettings().config.importEpicboxServers);
    });

    test("$version's file without epicbox.servers, 26.10.23's server not imported yet: that server", () async {
      await file.writeAsString(released(version).replaceFirst(_servers, ''));
      expect((await start({'app.relay.mainnet': _own})).settings.epicboxUse, _own);
      expect((TomlDocument.parse(await file.readAsString()).toMap()['epicbox'] as Map)['servers'], contains(_own));
    });
  }

  test('app-config keys typed into settings.toml by hand: an unknown-key notice each, not a byte changed', () async {
    await file.writeAsString(
      released('26.12.1').replaceFirst(
        '[epicbox]\n',
        '[epicbox]   # mine\r\n\tpairing_servers=3 # three\n  link_servers   =   2\n\n\n# a note  \n',
      ),
    );
    final bytes = await file.readAsBytes();
    final c = await start();
    expect(c.settings.epicboxUse, 'epicbox.btlabs.uk');
    expect([for (final n in c.notices) '${n.kind.name} ${n.key}'], [
      '${SettingsNoticeKind.unknownKey.name} epicbox.pairing_servers',
      '${SettingsNoticeKind.unknownKey.name} epicbox.link_servers',
    ]);
    expect(await file.readAsBytes(), bytes);
  });

  // 26.10.23 kept an Epicbox server per wallet; since 26.10.24 one serves them all.
  group('26.10.23 with two wallets on two servers, updated directly', () {
    const id = '0123456789abcdef0123456789abcdef';
    final records = {
      'desk.wallet.mainnet': jsonEncode({'epicbox': 'one.invalid'}),
      'desk.wallet.mainnet.$id': jsonEncode({'epicbox': 'two.invalid'}),
    };

    test('both get the server that was in use', () async {
      final c = await start({...records, 'app.relay.mainnet': 'two.invalid'}, [id]);
      expect(c.settings.epicboxLabels.take(3), ['two.invalid', 'one.invalid', 'epicbox.btlabs.uk']);
    });

    test("with none stored as in use, both get the first wallet's", () async {
      final c = await start(records, [id]);
      expect(c.settings.epicboxLabels.take(3), ['one.invalid', 'two.invalid', 'epicbox.btlabs.uk']);
    });
  });
}
