// SPDX-License-Identifier: Apache-2.0
/// The changes an older `settings.toml` needs, made once when the file is opened.
///
/// A file without `epicbox.servers` gets the list of `[import] epicbox_servers`
/// (`app-config.toml`), which never changes: a new order of the default copy's list does not
/// move the Legacy Epicbox server of an existing install.
///
/// The extra Epicbox servers (`[epicbox] meeting`, gone with the one epic1 address) become
/// mailboxes the user added (`[mailboxes] added`). A host goes over when Add would take it: a
/// public server name. Local and private hosts, onion hosts and the default mailboxes do not.
/// The old key is then deleted, so the file reads with no unknown-key notice.
library;

import 'package:toml/toml.dart';

import '../relay_label.dart' show isLocalRelay, typedRelayLabel;
import 'toml_edit.dart';

/// The key the extra Epicbox servers were kept under.
const String oldMeetingKey = 'epicbox.meeting';

/// The most mailboxes a list holds (`mailboxMax` in `epic1.dart`, LEPIC's limit).
const int _mailboxMax = 16;

/// [text] with both changes made, or null when it needs none (or cannot be read: the normal
/// read then reports it). [shipped] is the default mailbox list and [epicboxServers] the list
/// for a file without one (`app-config.toml`); [shippedText], the default copy, gives a new key
/// its comment.
String? migrateSettingsText(
  String text, {
  required List<String> shipped,
  required List<String> epicboxServers,
  String? shippedText,
}) {
  try {
    final moved = _withoutMeeting(text, shipped, shippedText) ?? text;
    final next = epicboxServers.isEmpty ? moved : withEpicboxServers(moved, epicboxServers, shippedText: shippedText);
    return next == text ? null : next;
  } on Object {
    return null;
  }
}

/// [text] with `epicbox.servers` set to [servers] when it lacks the key, else as it is. Also as
/// it is when the key has no place in it (`epicbox` written as something else). Throws when
/// [text] is not TOML.
String withEpicboxServers(String text, List<String> servers, {String? shippedText}) {
  final epicbox = TomlDocument.parse(text).toMap()['epicbox'];
  if (epicbox is Map ? epicbox.containsKey('servers') : epicbox != null) return text;
  try {
    final next = (TomlEditor(text, shipped: shippedText)..setValue('epicbox.servers', servers)).text;
    TomlDocument.parse(next);
    return next;
  } on Object {
    return text;
  }
}

/// [text] with the old key moved over, or null when it has none.
String? _withoutMeeting(String text, List<String> shipped, String? shippedText) {
  final doc = TomlDocument.parse(text).toMap();
  final epicbox = doc['epicbox'];
  if (epicbox is! Map || !epicbox.containsKey('meeting')) return null;
  final old = epicbox['meeting'];
  final current = (doc['mailboxes'] is Map ? (doc['mailboxes'] as Map)['added'] : null);
  final added = [
    if (current is List)
      for (final h in current)
        if (h is String) h,
  ];
  final known = {for (final h in [...shipped, ...added]) _key(h)};
  final room = _mailboxMax - shipped.length;
  final moved = <String>[];
  if (old is List) {
    for (final h in old) {
      if (h is! String) continue;
      final host = _publicHost(h);
      if (host == null || !known.add(_key(host))) continue;
      if (added.length + moved.length >= room) break;
      moved.add(host);
    }
  }
  final edit = TomlEditor(text, shipped: shippedText)..removeValue(oldMeetingKey);
  if (moved.isNotEmpty) edit.setValue('mailboxes.added', [...added, ...moved]);
  return edit.text;
}

/// [value] as Add would take it, or null: `*` (the old "the defaults"), a local or private
/// host, an onion host, or not a server name.
String? _publicHost(String value) {
  final host = typedRelayLabel(value);
  if (host == null || isLocalRelay(host)) return null;
  final name = host.split(':').first.toLowerCase();
  if (name.endsWith('.onion') || name.endsWith('.local')) return null;
  return host;
}

/// What makes two mailboxes the same (`mailboxKey` in `epic1.dart`).
String _key(String host) {
  final h = host.trim().toLowerCase();
  return h.endsWith(':443') ? h.substring(0, h.length - 4) : h;
}
