// SPDX-License-Identifier: Apache-2.0
/// The Node and Epicbox lists the phone and the desktop share: one editable list per kind,
/// `settings.toml`'s (`server_list_file.dart`). The first entry is the one in use; the status
/// site never adds to a list.
///
/// A list is its [ServerList.entries] (values in list order: a node URL or a relay label).
/// [ServerList.removed] is not stored (a removed server is simply gone); only a settings
/// backup's merge reads it. Nothing here reads or writes a file or the network.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart' show immutable, listEquals, setEquals;

import 'network.dart' show EpicboxRelay;
import 'public_servers.dart' show nodeKey;
import 'relay_alias.dart';
import 'relay_directory.dart' show ServerIcon;
import 'relay_label.dart';

export 'relay_label.dart';

/// A list's kind: nodes or Epicbox relays.
enum ServerKind { node, relay }

/// What makes two values the same server: `host:port` for nodes, the label for relays.
String serverKeyOf(ServerKind kind, String value) => kind == ServerKind.node
    ? (nodeKey(value) ?? value)
    : (EpicboxRelay.parse(value)?.label ?? value);

/// Whether [a] and [b] are the same server of [kind]; a relay's second name is that relay.
bool sameServer(ServerKind kind, String a, String b) => kind == ServerKind.node
    ? serverKeyOf(kind, a) == serverKeyOf(kind, b)
    : relayName(a) == relayName(b);

/// Whether picking [value] changes nothing while [current] is in use. A relay in use under its
/// second name is the same server with another legacy address, so a pick of it still switches.
bool sameChoice(ServerKind kind, String value, String current) => serverKeyOf(kind, value) == serverKeyOf(kind, current);

/// The rows of a list of [values], in order: a relay saved under two names is one row, under
/// the name the app shows.
List<String> rowsOfServers(ServerKind kind, Iterable<String> values) =>
    kind == ServerKind.node ? [...values] : [...groupByRelay(values).keys];

/// One kind's list: the values in their order, and the keys of public servers the user removed.
@immutable
class ServerList {
  const ServerList({this.entries = const [], this.removed = const {}, this.added = const {}});

  final List<String> entries;
  final Set<String> removed;

  /// Keys of the servers the user typed in ("Added by you"), as opposed to built-in and
  /// directory servers. A server the directory lists is not one any more ([absorb]). Lists
  /// stored before this existed hold none.
  final Set<String> added;

  /// Whether the user typed [value] in: every name its server is listed under.
  bool isAddedByUser(ServerKind kind, String value) {
    final names = [for (final e in entries) if (sameServer(kind, e, value)) e];
    return (names.isEmpty ? [value] : names).every((n) => added.contains(serverKeyOf(kind, n)));
  }

  /// The list a first use starts with: [builtIn] in its order, then [carried] (what an older
  /// version's own list held), one row per server.
  factory ServerList.seed(
    ServerKind kind,
    Iterable<String> builtIn, {
    Iterable<String> carried = const [],
  }) {
    final list = const ServerList().absorb(kind, [...builtIn, ...carried]);
    // What an older version's own list held was typed in by the user.
    final own = {for (final v in carried) serverKeyOf(kind, v)}..removeAll([for (final v in builtIn) serverKeyOf(kind, v)]);
    return own.isEmpty ? list : ServerList(entries: list.entries, removed: list.removed, added: own);
  }

  /// A stored list, or null when [raw] is missing or broken (the caller seeds again).
  static ServerList? decode(String? raw) {
    if (raw == null) return null;
    try {
      final d = jsonDecode(raw);
      if (d is! Map) return null;
      return ServerList(
        entries: [
          if (d['entries'] is List)
            for (final e in d['entries'] as List)
              if (e is String && e.isNotEmpty) e,
        ],
        removed: {
          if (d['removed'] is List)
            for (final e in d['removed'] as List)
              if (e is String && e.isNotEmpty) e,
        },
        added: {
          if (d['added'] is List)
            for (final e in d['added'] as List)
              if (e is String && e.isNotEmpty) e,
        },
      );
    } on FormatException {
      return null;
    }
  }

  String encode() => jsonEncode({
    'entries': entries,
    'removed': [...removed],
    if (added.isNotEmpty) 'added': [...added],
  });

  bool has(ServerKind kind, String value) {
    final k = serverKeyOf(kind, value);
    return entries.any((e) => serverKeyOf(kind, e) == k);
  }

  /// Whether a row is [value]'s server, under this or another of its names.
  bool hasRow(ServerKind kind, String value) => entries.any((e) => sameServer(kind, e, value));

  /// Directory servers seen now: those neither listed nor removed join the end, in order.
  ServerList absorb(ServerKind kind, Iterable<String> public) {
    final out = [...entries];
    final keys = {for (final e in entries) serverKeyOf(kind, e)};
    for (final v in public) {
      final k = serverKeyOf(kind, v);
      if (removed.contains(k) || !keys.add(k)) continue;
      out.add(v);
    }
    // A server the directory lists is public, whoever typed it in first.
    final publicKeys = {for (final v in public) serverKeyOf(kind, v)};
    final stillAdded = {for (final a in added) if (!publicKeys.contains(a)) a};
    if (listEquals(out, entries) && setEquals(stillAdded, added)) return this;
    return ServerList(entries: out, removed: removed, added: stillAdded);
  }

  /// Adds [value] at [at] (else last); its key leaves [removed], so it stays. A listed server
  /// leaves the list as it is. [own] marks a server the user typed in ("Added by you").
  ServerList add(ServerKind kind, String value, {int? at, bool own = false}) {
    final k = serverKeyOf(kind, value);
    if (has(kind, value)) return this;
    final out = [...entries];
    out.insert(at == null ? out.length : at.clamp(0, out.length), value);
    return ServerList(entries: out, removed: {...removed}..remove(k), added: own ? {...added, k} : added);
  }

  /// Takes [value] out and remembers its key as removed. [at] is where it was, for Undo;
  /// null when it was not listed.
  ({ServerList list, int? at}) remove(ServerKind kind, String value) {
    final k = serverKeyOf(kind, value);
    final i = entries.indexWhere((e) => serverKeyOf(kind, e) == k);
    if (i < 0) return (list: this, at: null);
    // [added] keeps the key, so Undo brings the badge back.
    return (list: ServerList(entries: [...entries]..removeAt(i), removed: {...removed, k}, added: added), at: i);
  }

  /// Takes a row out: every name its server is listed under. [was] is for [restoreRow].
  ({ServerList list, List<({String value, int at})> was}) removeRow(ServerKind kind, String value) {
    var list = this;
    final was = <({String value, int at})>[];
    for (final e in entries) {
      if (!sameServer(kind, e, value)) continue;
      final r = list.remove(kind, e);
      if (r.at == null) continue;
      list = r.list;
      was.add((value: e, at: r.at!));
    }
    return (list: list, was: was);
  }

  /// Puts back what [removeRow] took out.
  ServerList restoreRow(ServerKind kind, List<({String value, int at})> was) =>
      was.reversed.fold(this, (list, w) => list.add(kind, w.value, at: w.at));

  @override
  bool operator ==(Object other) =>
      other is ServerList &&
      listEquals(other.entries, entries) &&
      setEquals(other.removed, removed) &&
      setEquals(other.added, added);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(entries), Object.hashAll(removed.toList()..sort()), Object.hashAll(added.toList()..sort()));
}

/// What the field at the top holds when Add is tapped: the value as the list stores it, or
/// null when it is not a server address ("Not a server address. Use host or host:port.").
///
/// A node is `host` or `host:port` (https unless `http://` is typed; a host needs a dot unless
/// it has a port); a relay is `host` or `host:port`, with a `wss://` or `https://` in front
/// dropped. Spaces, paths, queries and user names are refused.
String? typedServerValue(ServerKind kind, String text) =>
    kind == ServerKind.node ? typedNodeUrl(text) : typedRelayLabel(text);

/// A typed node address as the wallet stores it (`https://host[:port]`), or null.
String? typedNodeUrl(String text) {
  var t = text.trim();
  if (t.isEmpty || t.contains(' ')) return null;
  if (!t.contains('://')) t = 'https://$t';
  final u = Uri.tryParse(t);
  if (u == null ||
      (u.scheme != 'https' && u.scheme != 'http') ||
      u.host.isEmpty ||
      (!u.host.contains('.') && !u.hasPort) ||
      u.userInfo.isNotEmpty ||
      u.hasQuery ||
      (u.path.isNotEmpty && u.path != '/')) {
    return null;
  }
  return u.hasPort
      ? '${u.scheme}://${u.host.toLowerCase()}:${u.port}'
      : '${u.scheme}://${u.host.toLowerCase()}';
}

/// Whether a row matches what is typed: the host, or the operator's name. A typed scheme is
/// ignored, so a pasted `https://node…` still finds its row.
bool serverMatches(String query, {required String host, String? operator}) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  final needle = q.replaceFirst(RegExp(r'^[a-z]+://'), '').replaceFirst(RegExp(r'/+$'), '');
  return host.toLowerCase().contains(needle) || (operator ?? '').toLowerCase().contains(q);
}

/// The initials a tile shows when the operator has no icon: two letters from the first two
/// words of the operator's name (a camel-cased name splits), or the first two of a one-word
/// name; without a name, the first two of the host's first label past `node.`, `epicbox.` or
/// `www.`.
String serverInitials(String? operator, String host) {
  final name = (operator ?? '').trim();
  if (name.isNotEmpty) {
    final words = name
        .replaceAllMapped(RegExp(r'(?<=[a-z])(?=[A-Z])'), (_) => ' ')
        .split(RegExp(r'[\s\-_.]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.length >= 2) return (words[0][0] + words[1][0]).toUpperCase();
    if (words.length == 1) {
      final w = words[0];
      return (w.length >= 2 ? w.substring(0, 2) : w).toUpperCase();
    }
  }
  final labels = host
      .replaceFirst(RegExp(r'^[a-z]+://'), '')
      .split(':')
      .first
      .split('.')
      .where((p) => p.isNotEmpty && !const {'node', 'epicbox', 'www'}.contains(p))
      .toList();
  if (labels.isEmpty) return '?';
  final w = labels.first;
  return (w.length >= 2 ? w.substring(0, 2) : w).toUpperCase();
}

/// The icon for a row: the server's own from the monitor, else one the monitor holds for
/// another server of the same operator (spaces, dots and case aside), else null.
/// [known] is every (operator, icon) the monitor listed, nodes and relays alike.
ServerIcon? serverIconFor(
  ServerIcon? own,
  String? operator,
  Iterable<({String? operator, ServerIcon? icon})> known,
) {
  if (own != null) return own;
  final name = _operatorKey(operator);
  if (name.isEmpty) return null;
  for (final k in known) {
    if (k.icon != null && _operatorKey(k.operator) == name) return k.icon;
  }
  return null;
}

/// An operator's name for matching: letters and digits only, lower case, so the app's "BT Labs"
/// is the monitor's "btlabs".
String _operatorKey(String? name) =>
    (name ?? '').toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
