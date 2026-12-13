// SPDX-License-Identifier: Apache-2.0
import 'dart:io';

import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/server_list.dart' show ServerKind;
import 'package:epic_wallet/src/server_list_file.dart' show useServerValues;
import 'package:epic_wallet/src/settings_file/host_settings.dart';
import 'package:epic_wallet/src/settings_file/settings_backend.dart';
import 'package:epic_wallet/src/settings_file/settings_backend_io.dart';
import 'package:epic_wallet/src/settings_file/settings_controller.dart';
import 'package:epic_wallet/src/settings_file/settings_layout.dart';
import 'package:epic_wallet/src/settings_file/settings_notice.dart';
import 'package:epic_wallet/src/settings_file/settings_notice_text.dart';
import 'package:epic_wallet/src/settings_file/settings_providers.dart';
import 'package:epic_wallet/l10n/app_localizations_en.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_settings.dart';

const _lab = 'https://node.lab.invalid';
const _net = 'https://node.net.invalid:3413';
const _lan = 'http://192.0.2.10:3413';

void main() {
  late Directory dir;
  late File file;
  final shippedText = testSettingsText();
  final config = testConfig();
  final shipped = HostSettings.fromText(shippedText, config: config);
  final opened = <SettingsFileController>[];

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('settings_file_test');
    file = File('${dir.path}/settings.toml');
  });

  tearDown(() async {
    for (final c in opened) {
      await c.close();
    }
    opened.clear();
    await dir.delete(recursive: true);
  });

  Future<SettingsFileController> open({bool watch = false, String? shippedCopy}) async {
    final c = await SettingsFileController.open(
      backend: FileSettingsBackend(dir),
      shippedText: shippedCopy ?? shippedText,
      config: config,
      watch: watch,
    );
    opened.add(c);
    return c;
  }

  /// A hand edit: [from] replaced by [to] in the file's text.
  Future<void> handEdit(String from, String to) async {
    final text = await file.readAsString();
    expect(text, contains(from));
    await file.writeAsString(text.replaceFirst(from, to));
  }

  int lineOf(String text, String needle) => text.substring(0, text.indexOf(needle)).split('\n').length;

  test('the first start writes the default copy byte for byte; later starts read it, unmerged', () async {
    final c = await open();
    expect(await file.readAsString(), shippedText);
    expect(c.settings, shipped);
    expect(c.notices, isEmpty);
    await c.close();
    opened.clear();

    // A hand-made short list stays short: no default server joins it.
    final short = '[node]\nservers = ["$_net"]\n[epicbox]\nservers = ["box.net.invalid"]\n';
    await file.writeAsString(short);
    final again = await open();
    expect(again.settings.nodeUrls, [_net]);
    expect(again.settings.epicboxLabels, ['box.net.invalid']);
    expect(again.settings.value('online.status_site'), shipped.value('online.status_site'), reason: 'a missing key reads as the default copy');
    expect(await file.readAsString(), short, reason: 'nothing is written on open');
    expect(again.notices, isEmpty);
  });

  /// The default copy as 718ac6682 shaped it: the extra Epicbox servers under `[epicbox] meeting`.
  String oldShape(List<String> meeting) => shippedText.replaceFirstMapped(
    RegExp(r'\[epicbox\]\n(?:#[^\n]*\n)*servers = \[\n(?:  "[^"]*",\n)*\]\n'),
    (m) =>
        '${m[0]}# Where other wallets also find you, besides your own server at the top of the list above.\n'
        'meeting = [\n${[for (final h in meeting) '  "$h",\n'].join()}]\n',
  );

  test('an older file: its added extra Epicbox servers become added mailboxes, once, with no notice', () async {
    final shippedMailbox = config.mailboxesShipped.first;
    final old = oldShape([shippedMailbox, 'mine.example', '192.168.1.5', 'relay.onion', 'localhost:443']);
    expect(old, contains('meeting = ['));
    await file.writeAsString(old);

    final c = await open();
    expect(c.notices, isEmpty, reason: 'no unknown-key notice for epicbox.meeting');
    expect(c.settings.mailboxesAdded, ['mine.example'], reason: 'a default, local, private and onion host stay out');
    expect(c.settings.mailboxesRemoved, isEmpty);
    final after = await file.readAsString();
    expect(after, isNot(contains('meeting')));
    expect(after, contains('[mailboxes]'));
    expect(after.replaceFirst(RegExp(r'\n\n\[mailboxes\][\s\S]*$'), '\n'), shippedText, reason: 'nothing else changes');
    await c.close();
    opened.clear();

    // Once: the next start reads the new key as it is and writes nothing.
    final again = await open();
    expect(again.notices, isEmpty);
    expect(again.settings.mailboxesAdded, ['mine.example']);
    expect(await file.readAsString(), after);
  });

  test('an older file with the default extra servers: the old key goes, no mailbox is added', () async {
    await file.writeAsString(oldShape(['*']));
    final c = await open();
    expect(c.notices, isEmpty);
    expect(c.settings.mailboxesAdded, isEmpty);
    expect(await file.readAsString(), shippedText);
  });

  test('a pick moves the server to the top in place: comments, unknown keys and order stay', () async {
    await file.writeAsString(shippedText.replaceFirst('[epicbox]\n', '[epicbox]\n# my own note\nmine = "kept"\n'));
    final c = await open();
    expect(c.notices.single.kind, SettingsNoticeKind.unknownKey);
    final uses = <UseChange>[];
    c.useChanges.listen(uses.add);

    await c.setAll(useServerValues(c.settings, node: _lan, relay: 'box.stack.invalid'));
    final after = await file.readAsString();
    expect(after, contains('# my own note\nmine = "kept"\n'));
    expect(c.settings.nodeUse, _lan);
    expect(c.settings.nodeUrls.length, shipped.nodeUrls.length, reason: 'moved, not added');
    expect(c.settings.epicboxUse, 'box.stack.invalid');
    expect(uses.map((u) => '${u.key} ${u.fromApp}'), ['${UseChange.node} true', '${UseChange.epicbox} true']);
    expect(after, endsWith(shippedText.substring(shippedText.indexOf('[online]'))), reason: 'only the lists moved');
    expect(c.notices, hasLength(1), reason: 'the unknown key is named once');
  });

  test('the server in use picked again writes nothing; another pick is still first after a restart', () async {
    final c = await open();
    await c.setAll(useServerValues(c.settings, relay: c.settings.epicboxUse));
    expect(await file.readAsString(), shippedText);
    await c.setAll(useServerValues(c.settings, relay: 'box.stack.invalid'));
    await c.close();
    opened.clear();
    expect((await open()).settings.epicboxUse, 'box.stack.invalid');
  });

  test('the built-in node ports: written as [local_node] only while they differ; back at the defaults the section goes', () async {
    final c = await open();
    final api = c.settings.config.localNodeApiPort, p2p = c.settings.config.localNodeP2pPort;
    await c.setAll(localNodePortValues(c.settings, api: api, p2p: p2p));
    expect(await file.readAsString(), shippedText, reason: 'the defaults write nothing');

    await c.setAll(localNodePortValues(c.settings, api: 13413, p2p: p2p));
    var text = await file.readAsString();
    expect(text, startsWith(shippedText));
    expect(text, endsWith('\n[local_node]\napi_port = 13413\n'));
    expect(text, isNot(contains('p2p_port')), reason: 'the P2P port is at its default');
    expect(c.settings.localNodeApiPort, 13413);
    expect(c.settings.localNodeP2pPort, p2p);
    expect(c.notices, isEmpty);

    await c.setAll(localNodePortValues(c.settings, api: 13413, p2p: 13414));
    text = await file.readAsString();
    expect(text, endsWith('\n[local_node]\napi_port = 13413\np2p_port = 13414\n'));

    await c.setAll(localNodePortValues(c.settings, api: api, p2p: 13414));
    text = await file.readAsString();
    expect(text, endsWith('\n[local_node]\np2p_port = 13414\n'));

    await c.setAll(localNodePortValues(c.settings, api: api, p2p: p2p));
    expect(await file.readAsString(), shippedText, reason: 'the empty section went with its last key');
    expect(c.settings.localNodePortsSet, isFalse);
    expect(c.notices, isEmpty);
  });

  test('a hand-edited [local_node] applies live; a bad port is skipped with a notice and the file is not rewritten', () async {
    final c = await open();
    await file.writeAsString('$shippedText\n[local_node]\napi_port = 13413\n');
    await c.reload();
    expect(c.settings.localNodeApiPort, 13413);
    expect(c.notices, isEmpty);

    await file.writeAsString('$shippedText\n[local_node]\napi_port = 80\n');
    await c.reload();
    expect(c.settings.localNodeApiPort, 13413, reason: 'the last good value stays');
    expect(c.notices.single.kind, SettingsNoticeKind.badValue);
    expect(c.notices.single.key, 'local_node.api_port');
    expect(await file.readAsString(), '$shippedText\n[local_node]\napi_port = 80\n');
  });

  test('a picked server not in the list joins it at the top', () {
    final v = useServerValues(shipped, node: 'https://new.example.invalid');
    expect((v['node.servers']! as List).first, 'https://new.example.invalid');
    expect((v['node.servers']! as List).length, shipped.nodeUrls.length + 1);
    expect(ServerKind.values, contains(ServerKind.relay));
  });

  group('per-key merge with hand edits', () {
    test('only the app changed: the app value is written', () async {
      final c = await open();
      await c.set('online.status_site', false);
      expect(await file.readAsString(), contains('status_site = false'));
      expect(c.notices, isEmpty);
    });

    test('only the file changed: its value stays next to the app change', () async {
      final c = await open();
      await handEdit('  "$_lab",\n', '');
      await c.set('online.status_site', false);
      final text = await file.readAsString();
      expect(text, isNot(contains('"$_lab"')));
      expect(text, contains('status_site = false'));
      expect(c.settings.nodeUse, 'https://node.epic.invalid:3413', reason: 'the next node is in use');
      expect(c.notices, isEmpty);
    });

    test('both changed one key: the file wins and a notice says so', () async {
      final c = await open();
      final uses = <UseChange>[];
      c.useChanges.listen(uses.add);
      await handEdit('"$_lab"', '"$_net"');
      await c.setAll(useServerValues(c.settings, node: _lan));
      expect(c.settings.nodeUse, _net);
      expect(c.notices.single, const SettingsNotice(SettingsNoticeKind.conflict, file: 'settings.toml', key: 'node.servers'));
      expect(settingsNoticeText(AppLocalizationsEn(), c.notices.single), 'settings.toml was edited at the same time; its value for node.servers is kept.');
      expect(uses.single.fromApp, isFalse);
    });
  });

  group('the desktop watcher', () {
    test('reloads a hand reorder after the quiet time; ignores its own writes', () async {
      final c = await open(watch: true);
      final changes = <SettingsChange>[];
      final uses = <UseChange>[];
      c.changes.listen(changes.add);
      c.useChanges.listen(uses.add);

      await c.setAll(useServerValues(c.settings, relay: 'box.stack.invalid'));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      expect(changes, hasLength(1), reason: 'the own write is not read back as an edit');
      expect(changes.single.appKeys, {'epicbox.servers'});
      expect(changes.single.epicboxUseChanged, isTrue);

      // An editor saving by rename, in two steps: box.net.invalid moved to the top.
      final tmp = File('${dir.path}/settings.toml.swp');
      final now = await file.readAsString();
      final edited = now
          .replaceFirst('"box.stack.invalid"', '"swap"')
          .replaceFirst('"box.net.invalid"', '"box.stack.invalid"')
          .replaceFirst('"swap"', '"box.net.invalid"');
      await tmp.writeAsString(edited.substring(0, 10));
      await tmp.writeAsString(edited);
      await tmp.rename(file.path);
      await _until(() => c.settings.epicboxUse == 'box.net.invalid');
      expect(changes, hasLength(2));
      expect(changes.last.appKeys, isEmpty);
      expect(uses.map((u) => '${u.to} ${u.fromApp}'), [
        'box.stack.invalid true',
        'box.net.invalid false',
      ]);
    });
  });

  group('a broken file', () {
    test('while running: the last good settings stay; a change holds for this run, the file keeps its bytes', () async {
      final c = await open();
      final good = c.settings;
      final text = await file.readAsString();
      final broken = text.replaceFirst('[online]', '[online');
      await file.writeAsString(broken);
      await c.reload();
      expect(c.settings, good);
      expect(c.notices.single.kind, SettingsNoticeKind.syntaxError);
      expect(c.notices.single.line, lineOf(broken, '[online'));
      await c.reload();
      expect(c.notices, hasLength(1), reason: 'the same broken text is named once');

      await c.set('online.status_site', false);
      expect(c.settings.value('online.status_site'), isFalse);
      expect(c.settings.epicboxUse, good.epicboxUse);
      expect(c.saved, isFalse);
      expect(c.notices.last.kind, SettingsNoticeKind.writeFailed);
      expect(await file.readAsString(), broken);
      expect(dir.listSync().map((e) => e.uri.pathSegments.last), isNot(contains(contains('.bad'))));

      // Corrected: taken up, and the next change is written.
      await file.writeAsString(text);
      await c.reload();
      expect(c.settings, good);
      expect(c.saved, isTrue);
      await c.set('online.price', false);
      expect(await file.readAsString(), text.replaceFirst('price = true', 'price = false'));
    });

    test('not seen before the write: not written over either', () async {
      final c = await open();
      final broken = shippedText.replaceFirst('[online]', '[online');
      await file.writeAsString(broken);
      await c.setAll(useServerValues(c.settings, relay: 'box.stack.invalid'));
      expect(await file.readAsString(), broken);
      expect(c.settings.epicboxUse, 'box.stack.invalid');
      expect(c.notices.last.kind, SettingsNoticeKind.writeFailed);
    });

    test('at the start: no Legacy Epicbox server, the rest as shipped; the file keeps its bytes', () async {
      final text = shippedText.replaceFirst('  "box.epic.invalid",\n', '  "box.own.invalid",\n');
      final broken = text.replaceFirst('[online]', '[online');
      await file.writeAsString(broken);
      final c = await open();
      expect(c.settings.hasEpicbox, isFalse);
      expect(c.settings.epicboxUse, '');
      expect(c.settings.nodeUrls, shipped.nodeUrls);
      expect(c.settings.value('network.mode'), shipped.value('network.mode'));
      expect(c.notices.single.kind, SettingsNoticeKind.syntaxError);
      expect(await file.readAsString(), broken);

      await c.set('online.status_site', false);
      expect(c.settings.value('online.status_site'), isFalse);
      expect(c.settings.hasEpicbox, isFalse);
      expect(c.notices.last.kind, SettingsNoticeKind.writeFailed);
      expect(await file.readAsString(), broken);

      // Corrected: the file's own server is back, and the next change is written.
      await file.writeAsString(text);
      await c.reload();
      expect(c.settings.epicboxUse, 'box.own.invalid');
      await c.set('online.price', false);
      expect(await file.readAsString(), text.replaceFirst('price = true', 'price = false'));
    });

    test('at the start, corrected and not read again before a write: the file wins over the empty list', () async {
      final broken = shippedText.replaceFirst('[online]', '[online');
      await file.writeAsString(broken);
      final c = await open();
      await file.writeAsString(shippedText);
      await c.setAll(useServerValues(c.settings, relay: 'box.stack.invalid'));
      expect(c.settings.epicboxUse, shipped.epicboxUse);
      expect(c.notices.last.kind, SettingsNoticeKind.conflict);
      expect(await file.readAsString(), shippedText);
    });

    test('that cannot be read at the start: the same', () async {
      final text = shippedText.replaceFirst('"box.epic.invalid"', '"box.own.invalid"');
      await file.writeAsString(text);
      await Process.run('chmod', ['000', file.path]); // a rename over it would still go through
      final c = await open();
      expect(c.settings.hasEpicbox, isFalse);
      expect(c.settings.nodeUrls, shipped.nodeUrls);
      expect(c.notices.single.kind, SettingsNoticeKind.readFailed);
      await c.set('online.status_site', false);
      expect(c.settings.value('online.status_site'), isFalse);
      expect(c.notices.last.kind, SettingsNoticeKind.writeFailed);
      await Process.run('chmod', ['600', file.path]);
      expect(await file.readAsString(), text);
      await c.reload();
      expect(c.settings.epicboxUse, 'box.own.invalid');
    }, testOn: '!windows');

    test('a bad epicbox.servers at the start is no server, and its bytes stay after a write of another key', () async {
      final bad = shippedText.replaceFirst('"box.epic.invalid"', '"box epic"   ');
      await file.writeAsString(bad);
      final c = await open();
      expect(c.settings.hasEpicbox, isFalse);
      expect((c.notices.single.key, c.notices.single.problem), ('epicbox.servers', ValueProblem.notEpicboxServer));
      expect(await file.readAsString(), bad);
      await c.set('online.status_site', false);
      expect(await file.readAsString(), bad.replaceFirst('status_site = true', 'status_site = false'));
      expect(c.settings.hasEpicbox, isFalse);
    });

    test('a bad value is skipped with its line; the last good value stays', () async {
      final c = await open();
      await handEdit('"$_lab"', '"node.lab.invalid"');
      await c.reload();
      final text = await file.readAsString();
      expect(c.settings.nodeUse, _lab);
      final n = c.notices.single;
      expect((n.kind, n.key, n.problem, n.line), (
        SettingsNoticeKind.badValue,
        'node.servers',
        ValueProblem.notNodeAddress,
        lineOf(text, 'servers = ['),
      ));
      expect(
        settingsNoticeText(AppLocalizationsEn(), n),
        'settings.toml, line ${n.line}: not a node address. The last good value is in use.',
      );
    });
  });

  group('the Legacy Epicbox server stays', () {
    // A later release's default copy, with another server first.
    final reordered = shippedText
        .replaceFirst('"box.epic.invalid"', '"swap"')
        .replaceFirst('"box.lab.invalid"', '"box.epic.invalid"')
        .replaceFirst('"swap"', '"box.lab.invalid"');
    final noServers = shippedText.replaceFirst(RegExp(r'servers = \[\n(?:  "box[^"]*",\n)+\]\n'), '');
    final files = {
      'a custom order': shippedText.replaceFirst('  "box.epic.invalid",\n', '  "box.own.invalid",\n  "box.epic.invalid",\n'),
      'the untouched default': shippedText,
      'no epicbox.servers': noServers,
    };

    for (final MapEntry(key: name, value: text) in files.entries) {
      test('$name, opened after the shipped list was reordered', () async {
        expect(HostSettings.fromText(reordered, config: config).epicboxUse, 'box.lab.invalid');
        // The server the file gave before the reorder.
        final before = HostSettings.fromText(text == noServers ? shippedText : text, config: config).epicboxUse;
        await file.writeAsString(text);
        expect((await open(shippedCopy: reordered)).settings.epicboxUse, before);
      });
    }

    test('a file without epicbox.servers gets the [import] list once; nothing else changes', () async {
      await file.writeAsString(noServers);
      final c = await open(shippedCopy: reordered);
      expect(c.notices, isEmpty);
      expect(c.settings.epicboxLabels, config.importEpicboxServers);
      final after = await file.readAsString();
      expect(HostSettings.fromText(after, config: config).epicboxLabels, config.importEpicboxServers);
      for (final line in noServers.split('\n')) {
        expect(after, contains(line));
      }
      await open();
      expect(await file.readAsString(), after);
    });

    test('the key taken out while the app runs: the value stays, and the next write puts it back', () async {
      await file.writeAsString(shippedText);
      final c = await open(shippedCopy: reordered);
      await c.setAll(useServerValues(c.settings, relay: 'box.net.invalid'));
      final own = c.settings.epicboxLabels;
      await file.writeAsString(noServers);
      await c.reload();
      expect(c.settings.epicboxLabels, own);
      await c.set('online.status_site', false);
      expect(c.settings.epicboxLabels, own);
      expect(HostSettings.fromText(await file.readAsString(), config: config).epicboxLabels, own);
    });
  });

  test('an unknown key is kept and named once per run', () async {
    final c = await open();
    await handEdit('[epicbox]\n', '[epicbox]\nuse = "box.epic.invalid"\n');
    await c.reload();
    await handEdit('price = true', 'price = false');
    await c.reload();
    expect(c.notices.single.kind, SettingsNoticeKind.unknownKey);
    expect(c.notices.single.key, 'epicbox.use');
    await c.set('online.status_site', false);
    expect(await file.readAsString(), contains('use = "box.epic.invalid"'));
    expect(c.notices, hasLength(1));
  });

  test('a deleted file is written again from the settings in use', () async {
    final c = await open();
    await c.setAll(useServerValues(c.settings, node: _lan));
    final text = await file.readAsString();
    await file.delete();
    await c.reload();
    expect(await file.readAsString(), text);
    expect(c.notices.single.kind, SettingsNoticeKind.recreated);
    expect(c.settings.nodeUse, _lan);
  });

  test('empty lists are taken: none configured, no crash', () async {
    final c = await open();
    await c.setAll({'node.servers': const <String>[], 'epicbox.servers': const <String>[]});
    expect(c.settings.hasNode, isFalse);
    expect(c.settings.hasEpicbox, isFalse);
    expect(await file.readAsString(), contains('servers = []'));
  });

  test('two controllers on one folder do not undo each other', () async {
    final a = await open();
    final b = await open();
    await Future.wait([
      a.setAll(useServerValues(a.settings, node: _lan)),
      b.setAll(useServerValues(b.settings, relay: 'box.stack.invalid')),
      a.set('online.status_site', false),
      b.set('online.update_check', false),
    ]);
    final text = await file.readAsString();
    expect(text, contains('status_site = false'));
    expect(text, contains('update_check = false'));
    await b.reload();
    expect(b.settings.nodeUse, _lan, reason: 'B read what A wrote');
    expect(b.settings.epicboxUse, 'box.stack.invalid');
    expect(a.notices, isEmpty);
    expect(b.notices, isEmpty);
  });

  group('the web store', () {
    test('keeps the default copy until the first change, then the edited text', () async {
      final store = MemorySecretStore();
      final c = await SettingsFileController.open(backend: StoreSettingsBackend(store), shippedText: shippedText, config: config);
      opened.add(c);
      expect(store.values, isEmpty);
      expect(c.settings, shipped);
      await c.set('online.status_site', false);
      expect(store.values['app.settingsToml'], shippedText.replaceFirst('status_site = true', 'status_site = false'));
    });
  });

  group('providers', () {
    test('hostSettingsProvider follows the controller; notices are listed and dismissed', () async {
      final c = await open();
      final container = ProviderContainer(overrides: [settingsFileProvider.overrideWithValue(c)]);
      addTearDown(container.dispose);
      final sub = container.listen(hostSettingsProvider, (_, _) {});
      addTearDown(sub.close);
      container.listen(settingsNoticesProvider, (_, _) {});

      await container.read(hostSettingsProvider.notifier).setAll(useServerValues(c.settings, relay: 'box.stack.invalid'));
      expect(container.read(hostSettingsProvider).epicboxUse, 'box.stack.invalid');

      await handEdit('"box.stack.invalid"', '"x y"');
      await c.reload();
      final notices = container.read(settingsNoticesProvider);
      expect(notices.single.problem, ValueProblem.notEpicboxServer);
      container.read(settingsNoticesProvider.notifier).dismiss(notices.single);
      expect(container.read(settingsNoticesProvider), isEmpty);
    });

    test('without a controller the provider starts from the process-wide test settings', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(hostSettingsProvider).nodeUse, testSettings().nodeUse);
    });
  });
}

Future<void> _until(bool Function() done, {Duration timeout = const Duration(seconds: 5)}) async {
  final end = DateTime.now().add(timeout);
  while (!done()) {
    if (DateTime.now().isAfter(end)) fail('timed out');
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}
