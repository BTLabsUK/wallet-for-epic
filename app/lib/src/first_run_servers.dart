// SPDX-License-Identifier: Apache-2.0
/// First run: a fresh install's wallet starts on a node that answers from here. When the
/// first-start step is answered (`first_start.dart`), before any wallet exists, the nodes of the
/// settings file are asked all at once with a short timeout. The one in use (the first of the
/// list) gives way, when it does not answer, to the first that does, which becomes the one in
/// use (moved to the top of the list, as Switch server does). Nothing answering, or a probe that
/// could not run, leaves the list as it is.
///
/// Only then: an install that already has a wallet never gets here; node failover is for the
/// session (`node_failover.dart`). The Epicbox server is part of the address: a new wallet takes
/// the first of its list, and only the user changes it.
///
/// Pure Dart: the phone and the desktop pass their own probe and their way to save.
library;

import 'dart:async';

import 'log.dart';
import 'net/probe_not_run.dart';
import 'server_list_file.dart' show useServerValues;
import 'settings_file/host_settings.dart';

/// How long the whole pick may take: each probe has its own shorter timeout.
const Duration firstRunPickLimit = Duration(seconds: 10);

/// Asks every node of [settings]' list at once ([nodeAnswers]: true when it answered, false or an
/// error when not, [ProbeNotRun] when it could not ask) and returns the first that answered, or
/// null when the one in use did or could not be asked: it stays.
Future<String?> pickFirstRunServers(
  HostSettings settings, {
  required Future<bool> Function(String url) nodeAnswers,
}) async {
  final nodes = settings.nodeUrls;
  Future<bool?> ask(String url) async {
    try {
      return await nodeAnswers(url).timeout(firstRunPickLimit);
    } on ProbeNotRun {
      return null;
    } on Object {
      return false;
    }
  }

  final answered = await Future.wait([for (final n in nodes) ask(n)]);
  if (nodes.isEmpty || answered.first != false) return null;
  for (var i = 1; i < nodes.length; i++) {
    if (answered[i] == true) return nodes[i];
  }
  return null;
}

/// [pickFirstRunServers], then the node it moved to saved through [save] (the settings file's
/// values, [useServerValues]). Returns the pick.
Future<String?> moveToAnsweringServers(
  HostSettings settings, {
  required Future<bool> Function(String url) nodeAnswers,
  required Future<void> Function(Map<String, Object> values) save,
}) async {
  final node = await pickFirstRunServers(settings, nodeAnswers: nodeAnswers);
  if (node == null) {
    logInfo('network', 'first run: the node in use stays');
    return null;
  }
  await save(useServerValues(settings, node: node));
  logInfo('network', 'first run: node ${Uri.tryParse(node)?.host ?? '?'} in use, the first of the list that answers here');
  return node;
}

/// The pick under way, if first run started one: wallet creation waits for it
/// ([firstRunServersSettled]) so the new wallet opens on the node picked.
Future<void>? _pending;

/// Runs [pick] as first run's server pick; [firstRunServersSettled] waits for it.
void startFirstRunServers(Future<void> Function() pick) {
  _pending = pick().catchError((Object e) {
    logWarn('network', 'first run: server check failed: ${e.runtimeType}');
  });
}

/// Waits for first run's server pick, at most [firstRunPickLimit] and a little; at once when
/// none runs.
Future<void> firstRunServersSettled() async {
  final pending = _pending;
  if (pending == null) return;
  await pending.timeout(firstRunPickLimit + const Duration(seconds: 2), onTimeout: () {});
}

/// For tests: forgets a pick.
void resetFirstRunServers() => _pending = null;
