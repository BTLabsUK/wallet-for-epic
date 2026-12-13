// SPDX-License-Identifier: Apache-2.0
import 'dart:io';

import 'package:epic_wallet/src/models.dart' show Chain;
import 'package:epic_wallet/src/settings_file/host_settings.dart';
import 'package:epic_wallet/src/settings_file/settings_layout.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_settings.dart';

String get _defaultText => File('assets/config/settings.default.toml').readAsStringSync();
String get _configText => File('assets/config/app-config.toml').readAsStringSync();

void main() {
  group('the shipped pair', () {
    test('the default copy has every key of settings.toml, all good, and nothing else', () {
      final doc = parseSettingsToml(_defaultText);
      for (final k in settingsKeys) {
        // An optional key (the built-in node's ports, the mailbox edits) is in the file only
        // while set.
        final set = k.byDefault == null;
        expect(rawValue(doc, k.path), set ? isNotNull : isNull, reason: k.path);
      }
      final s = HostSettings.fromText(_defaultText, config: AppConfig.fromText(_configText));
      expect(s.localNodePortsSet, isFalse);
      expect(s.localNodeApiPort, s.config.localNodeApiPort, reason: 'the built-in node ports come from app-config.toml');
      expect(s.localNodeP2pPort, s.config.localNodeP2pPort);
      final read = readSettings(_defaultText, shipped: s);
      expect(read.issues, isEmpty);
      expect(read.unknown, isEmpty);
      expect(s.statusEnabled && s.updatesCheck && s.priceEnabled, isTrue);
    });

    test('app-config.toml has every key, all good', () {
      final doc = parseSettingsToml(_configText);
      for (final k in configKeys) {
        if (k.byDefault == null) expect(rawValue(doc, k.path), isNotNull, reason: k.path);
      }
      final c = AppConfig.fromText(_configText);
      expect(c.torOnions.where((o) => !o.tls).single.onionPort, 80);
      expect(c.updateManifests, hasLength(3));
      expect(c.supportDonation, isNotNull);
      expect(c.supportDonationEpic1, startsWith('epic1'));
      expect(c.supportSignedFiles, ['https://epiccash.btlabs.uk/api/v1/btlabs.json', 'https://raw.githubusercontent.com/BTLabsUK/btlabs-epic.github.io/main/btlabs.json'],
          reason: "BT Labs' server first, then the GitHub raw copy");
      // The payment in a block that the explorer link opens (height 3,822,831).
      const kernel = '093af0208b979776f9c7d66c6489821615b88fdd088dcbb40421b1141b32e96a12';
      expect(c.explorerPage(Chain.mainnet, kernel: kernel, height: 3822831), 'https://explorer.epiccash.com/kernel/$kernel');
      expect(c.explorerPage(Chain.mainnet, height: 3822831), 'https://explorer.epiccash.com/blockdetail/3822831');
      expect(c.explorerPage(Chain.floonet, kernel: kernel, height: 1), 'https://floo-explorer.btlabs.uk/kernel/$kernel');
      expect(c.explorerPage(Chain.floonet, height: 12), 'https://floo-explorer.btlabs.uk/block/12');
      expect(c.statusReach(3415), contains('port=3415'));
      expect(c.localNodeApiPort, isNot(c.localNodeP2pPort));
      expect(c.sendWait, const Duration(minutes: 30));
      expect(AppConfig.fromText(_configText.replaceFirst('send_wait_s = 1800', 'send_wait_s = 120')).sendWait,
          const Duration(seconds: 120));
    });

    test('an app-config.toml with the retired watch keys still loads; watch_for_s is capped at 600', () {
      const old = 'watch_fast_every_s = 4\nwatch_fast_for_s = 120\nwatch_slow_every_s = 10\n';
      final withOld = _configText.replaceFirst('watch_for_s', '${old}watch_for_s');
      expect(withOld, isNot(_configText));
      expect(AppConfig.fromText(withOld).watchFor, const Duration(seconds: 300));
      final tooLong = _configText.replaceFirst(RegExp(r'watch_for_s = \d+'), 'watch_for_s = 601');
      expect(() => AppConfig.fromText(tooLong), throwsStateError);
    });

    test('the first entry of each list is in use; the next node is the fallback', () {
      final s = HostSettings.fromText(_defaultText, config: AppConfig.fromText(_configText));
      expect(s.nodeUse, s.nodeUrls.first);
      expect(s.nodeFallback, s.nodeUrls[1]);
      expect(s.epicboxUse, s.epicboxServers.first.label);
      expect(s.deviceLinkServers, s.config.mailboxesShipped.take(1));
      expect(s.config.importEpicboxServers, ['epicbox.btlabs.uk', 'epicbox.stackwallet.com', 'epicbox.epicnet.us', 'epicbox.epiccash.com']);
      expect(s.nodeServers.first.operator, isNotNull, reason: 'operators by domain');
    });
  });

  group('the test pair', () {
    test('has the shipped layout with example hosts only', () {
      final s = testSettings();
      final shipped = HostSettings.fromText(_defaultText, config: AppConfig.fromText(_configText));
      expect(s.values.keys.toSet(), shipped.values.keys.toSet());
      expect(s.config.values.keys.toSet(), shipped.config.values.keys.toSet());
      for (final h in s.allHosts) {
        final ok =
            h.endsWith('.invalid') ||
            h.startsWith('192.0.2.') ||
            h.startsWith('198.51.100.') ||
            h.startsWith('203.0.113.') ||
            h.endsWith('.onion');
        expect(ok, isTrue, reason: h);
      }
      expect(hostSettings.nodeUse, s.nodeUse, reason: 'flutter_test_config loads it');
    });
  });

  group('readSettings', () {
    final shipped = testSettings();

    test('a missing key reads as the default copy; nothing is merged', () {
      final r = readSettings('[node]\nservers = ["https://n.example.invalid"]\n', shipped: shipped);
      expect(r.settings.nodeUse, 'https://n.example.invalid');
      expect(r.settings.nodeUrls, ['https://n.example.invalid'], reason: 'no default server joins');
      expect(r.settings.epicboxServers, shipped.epicboxServers);
      expect(r.settings.statusEnabled, shipped.statusEnabled);
      expect(r.issues, isEmpty);
    });

    test('a bad value is skipped with its line and problem; the last good value is used', () {
      const text = '[node]\nservers = ["ftp://n.example.invalid"]\n\n[online]\nstatus_site = "yes"\n';
      final lastGood = shipped.withValues({'node.servers': ['https://good.example.invalid']});
      final r = readSettings(text, shipped: shipped, lastGood: lastGood);
      expect(r.issues, [
        const ValueIssue('node.servers', 2, ValueProblem.notNodeAddress),
        const ValueIssue('online.status_site', 5, ValueProblem.notSwitch),
      ]);
      expect(r.settings.nodeUse, 'https://good.example.invalid');
      expect(r.settings.statusEnabled, shipped.statusEnabled);
    });

    test('listener_challenge_rounds is 3 as shipped; 2 to 10 load, 0, 1 and 11 do not', () {
      expect(AppConfig.fromText(_configText).listenerChallengeRounds, 3);
      String rounds(int n) => _configText.replaceFirst('listener_challenge_rounds = 3', 'listener_challenge_rounds = $n');
      for (final good in [2, 10]) {
        expect(AppConfig.fromText(rounds(good)).listenerChallengeRounds, good);
      }
      for (final bad in [0, 1, 11]) {
        expect(() => AppConfig.fromText(rounds(bad)), throwsStateError, reason: '$bad');
      }
    });

    test('mux is on and mux_waiting_check_s is 300 when left out; both load as written, the check 1 to 86400', () {
      final c = AppConfig.fromText(_configText);
      expect(c.epicboxMux, isTrue);
      expect(c.epicboxMuxWaitingCheckS, 300);
      final set = AppConfig.fromText(
        _configText.replaceFirst('[epicbox]', '[epicbox]\nmux = false\nmux_waiting_check_s = 60'),
      );
      expect(set.epicboxMux, isFalse);
      expect(set.epicboxMuxWaitingCheckS, 60);
      for (final bad in [0, 86401]) {
        expect(
          () => AppConfig.fromText(_configText.replaceFirst('[epicbox]', '[epicbox]\nmux_waiting_check_s = $bad')),
          throwsStateError,
          reason: '$bad',
        );
      }
    });

    test('[local_node] sets the built-in node ports; a port under 1024 or equal text is skipped', () {
      final r = readSettings('[local_node]\napi_port = 13413\np2p_port = 13414\n', shipped: shipped);
      expect(r.issues, isEmpty);
      expect(r.unknown, isEmpty);
      expect(r.settings.localNodePortsSet, isTrue);
      expect(r.settings.localNodeApiPort, 13413);
      expect(r.settings.localNodeP2pPort, 13414);
      expect(r.settings.nodeUrls, shipped.nodeUrls, reason: 'the rest reads as the default copy');

      final bad = readSettings('[local_node]\napi_port = 80\np2p_port = "x"\n', shipped: shipped);
      expect(bad.issues, [const ValueIssue('local_node.api_port', 2, ValueProblem.notPort), const ValueIssue('local_node.p2p_port', 3, ValueProblem.notPort)]);
      expect(bad.settings.localNodeApiPort, shipped.config.localNodeApiPort);
      expect(bad.settings.localNodeP2pPort, shipped.config.localNodeP2pPort);

      final one = readSettings('[local_node]\napi_port = 13413\n', shipped: shipped);
      expect(one.settings.localNodeApiPort, 13413);
      expect(one.settings.localNodeP2pPort, shipped.config.localNodeP2pPort, reason: 'a key left out keeps the default');
    });

    test('localNodePortValues writes a port only while it differs from the default', () {
      final v = localNodePortValues(shipped, api: shipped.config.localNodeApiPort, p2p: 13414);
      expect(v, {'local_node.api_port': notSet, 'local_node.p2p_port': 13414});
      expect(checkAppValue('local_node.api_port', notSet), notSet, reason: 'the "not set" value passes as a removal');
      expect(() => checkAppValue('local_node.api_port', 80), throwsArgumentError);
    });

    test('a bad Epicbox server is not used', () {
      final r = readSettings('[epicbox]\nservers = ["a.example.invalid", "b.example.invalid:99999"]\n', shipped: shipped);
      expect(r.issues.single, const ValueIssue('epicbox.servers', 2, ValueProblem.notEpicboxServer));
      expect(r.settings.epicboxServers, isEmpty, reason: "the default server is not the user's");
    });

    test('a new device link starts on the first of the mailbox list, whatever the Epicbox list holds', () {
      final defaults = shipped.config.mailboxesShipped;
      final s = shipped.withValues({
        'epicbox.servers': const ['own.example.invalid'],
        'mailboxes.removed': [...defaults.skip(1)],
        'mailboxes.added': ['${defaults.first}:443', 'mine.example'],
      });
      expect(s.deviceLinkServers, [defaults.first]);
    });

    test('a new device link has no server when the mailbox list is empty', () {
      final defaults = shipped.config.mailboxesShipped;
      final s = shipped.withValues({'mailboxes.removed': [...defaults]});
      expect(s.deviceLinkServers, isEmpty);
    });

    test('empty lists are read as none configured, without a crash', () {
      final r = readSettings('[node]\nservers = []\n[epicbox]\nservers = []\n', shipped: shipped);
      expect(r.issues, isEmpty);
      expect(r.settings.hasNode, isFalse);
      expect(r.settings.nodeUse, '');
      expect(r.settings.nodeFallback, '');
      expect(r.settings.hasEpicbox, isFalse);
      expect(r.settings.epicboxUse, '');
    });

    test('unknown keys are named with their lines; old layouts too', () {
      const text = 'version = 1\n[node]\nuse = "https://a.example.invalid"\n[future]\nx = 1\n';
      final r = readSettings(text, shipped: shipped);
      expect(r.unknown.map((u) => '${u.key}@${u.line}'), ['version@1', 'node.use@3', 'future@4']);
    });

    test('a syntax error names its line', () {
      expect(
        () => readSettings('[node\nservers = []\n', shipped: shipped),
        throwsA(isA<SettingsSyntaxError>().having((e) => e.line, 'line', 1)),
      );
      expect(
        () => readSettings('[online]\nprice = true\nprice = false\n', shipped: shipped),
        throwsA(isA<SettingsSyntaxError>().having((e) => e.line, 'line', 3)),
      );
    });
  });

  group('values', () {
    final s = testSettings();

    test('withValues checks what the app sets', () {
      final n = s.withValues({'epicbox.servers': ['n.example.invalid:8443']});
      expect(n.epicboxServers.single.label, 'n.example.invalid:8443');
      expect(n.epicboxUse, 'n.example.invalid:8443');
      expect(() => s.withValues({'node.servers': ['not a url']}), throwsArgumentError);
      expect(() => s.withValues({'node.use': 'https://a.example.invalid'}), throwsArgumentError);
      expect(s.withValues({'node.check_timeout_s': 3}).config.nodeCheckTimeout, const Duration(seconds: 3));
    });

    test('operators come from app-config.toml by domain, the longest first', () {
      expect(s.config.operatorOf('node.lab.invalid'), 'BT Labs');
      expect(s.config.operatorOf('deep.box.net.invalid'), 'EpicNet');
      expect(s.config.operatorOf('lab.invalid'), 'BT Labs');
      expect(s.config.operatorOf('other.invalid'), isNull);
      expect(s.nodeServers.last.operator, 'Test LAN');
    });

    test('allHosts names every host and leaves domain lists out', () {
      final hosts = s.allHosts;
      expect(hosts, containsAll(['node.lab.invalid', 'box.epic.invalid', '192.0.2.10']));
      expect(hosts, contains('statusaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa.onion'));
      expect(hosts, isNot(contains('.vpn.invalid')));
      expect(hosts, isNot(contains('BT Labs')));
    });

    test('the explorer link: the kernel, else the block, on the wallet\'s chain', () {
      expect(s.explorerPage(Chain.mainnet, kernel: '09ab', height: 12), 'https://explorer.example.invalid/kernel/09ab');
      expect(s.explorerPage(Chain.mainnet, kernel: '', height: 12), 'https://explorer.example.invalid/blockdetail/12');
      expect(s.explorerPage(Chain.mainnet, height: 12), 'https://explorer.example.invalid/blockdetail/12');
      expect(s.explorerPage(Chain.mainnet), isNull);
      expect(s.explorerPage(Chain.floonet, kernel: '09ab', height: 12), 'https://floo.example.invalid/kernel/09ab');
      expect(s.explorerPage(Chain.floonet, height: 12), 'https://floo.example.invalid/block/12');
      expect(s.explorerPage(Chain.usernet, kernel: '09ab', height: 12), isNull, reason: 'usernet has no explorer');
    });
  });

  group('an entry left out of app-config.toml is not configured', () {
    AppConfig without(List<String> keys) => AppConfig.fromText(testConfigWithout(keys));

    test('donation', () => expect(without(['donation']).supportDonation, isNull));
    test('the epic1 donation address', () {
      final c = without(['donation_epic1']);
      expect(c.supportDonationEpic1, isNull);
      expect(c.supportDonation, isNotNull);
    });
    test('an epic1 donation address that is not one stops the build', () {
      final text = testConfigText().replaceFirst(RegExp(r'donation_epic1 = "epic1q'), 'donation_epic1 = "epic1x');
      expect(text, isNot(testConfigText()));
      expect(() => AppConfig.fromText(text), throwsStateError);
    });
    test('the signed files', () {
      final c = AppConfig.fromText(testConfigText().replaceFirst(RegExp(r'signed_files = \[[^\]]*\]'), 'signed_files = []'));
      expect(c.supportSignedFiles, isEmpty);
      expect(AppConfig.fromText(testConfigText()).supportSignedFiles, hasLength(2));
    });
    test('explorer', () {
      final c = without(['[explorer]']);
      expect([c.explorerPage(Chain.mainnet, kernel: '09ab', height: 1), c.explorerPage(Chain.floonet, kernel: '09ab', height: 1)], everyElement(isNull));
    });
    test('the whole status site', () {
      final c = without(['[status]']);
      expect([c.statusDirectory, c.statusIcons, c.statusIp, c.statusReach(1)], everyElement(isNull));
    });
    test('one status address', () {
      final c = without(['icons']);
      expect(c.statusIcons, isNull);
      expect(c.statusDirectory, isNotNull);
    });
    test('the reach check', () => expect(without(['ip', 'reach', 'reach_timeout_s']).statusIp, isNull));
    test('the rates API', () {
      final c = without(['[rates]']);
      expect([c.ratesLatest, c.ratesCurrencies, c.ratesHistory, c.ratesDaily], everyElement(isNull));
    });
    test('one rates address', () {
      final c = without(['currencies']);
      expect(c.ratesCurrencies, isNull);
      expect(c.ratesLatest, isNotNull);
      expect(c.ratesHistory, contains('{code}'));
      expect(c.ratesDaily, contains('{code}'));
    });
    test('the update manifests', () {
      final c = AppConfig.fromText(testConfigText().replaceFirst(RegExp(r'manifests = \[[^\]]*\]'), 'manifests = []'));
      expect(c.updateManifests, isEmpty);
    });
    test('support report', () {
      final c = without(['report']);
      expect(c.supportReport, isNull);
    });
    test('each link', () {
      final c = without(['website', 'community']);
      expect(c.linkWebsite, isNull);
      expect(c.linkCommunity, isNull);
      expect(c.linkSource, isNotNull);
    });
    test('a timing key is needed while its address is there', () {
      expect(() => without(['timeout_s']), throwsStateError, reason: 'status, rates, updates, support timeouts with their addresses');
      expect(() => without(['[status]', 'reach_timeout_s']), returnsNormally);
    });
    test('[contacts] reads as 7 days and 120 s', () {
      final c = without(['[contacts]']);
      expect(c.contactsStaleAfter, const Duration(days: 7));
      expect(c.contactsCheckWait, const Duration(seconds: 120));
    });
    test('a required key is still required', () {
      expect(() => without(['listen_port']), throwsStateError);
    });
  });
}
