// SPDX-License-Identifier: Apache-2.0
// First run's server pick: the node in use stays when it answers (or could not be asked); one
// that does not gives way to the first of its list that does, which becomes the first of the
// list. Nothing answering leaves the list as it was. The Epicbox servers are never asked.
import 'package:epic_wallet/src/first_run_servers.dart';
import 'package:epic_wallet/src/net/probe_not_run.dart';
import 'package:epic_wallet/src/settings_file/host_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_settings.dart';

const _n1 = 'https://n1.example';
const _n2 = 'https://n2.example';
const _n3 = 'https://n3.example';

HostSettings _settings() => testSettings().withValues({
  'node.servers': [_n1, _n2, _n3],
  'epicbox.servers': ['r1.example', 'r2.example', 'r3.example'],
});

Future<({String? pick, Map<String, Object>? saved})> _run({Set<String> dead = const {}, bool notRun = false}) async {
  Map<String, Object>? saved;
  final pick = await moveToAnsweringServers(
    _settings(),
    nodeAnswers: (url) async {
      if (notRun) throw const ProbeNotRun();
      return !dead.contains(url);
    },
    save: (values) async => saved = values,
  );
  return (pick: pick, saved: saved);
}

void main() {
  test('a node in use that answers stays; nothing is written', () async {
    final r = await _run(dead: {_n2});
    expect(r.pick, isNull);
    expect(r.saved, isNull);
  });

  test('a node that does not answer gives way to the first that does; nothing else is written', () async {
    final r = await _run(dead: {_n1, _n2});
    expect(r.pick, _n3);
    expect(r.saved, {
      'node.servers': [_n3, _n1, _n2],
    });
  });

  test('nothing answering, or probes that could not run: the list stays', () async {
    expect((await _run(dead: {_n1, _n2, _n3})).saved, isNull);
    expect((await _run(notRun: true)).saved, isNull);
  });

  test('no pick under way: creation does not wait', () async {
    resetFirstRunServers();
    await firstRunServersSettled();
  });
}
