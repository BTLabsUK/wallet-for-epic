// SPDX-License-Identifier: Apache-2.0
/// What the settings file tells the app: notices for the person (a bad line, a conflict,
/// a change not saved) and change events for the code that follows the settings.
library;

import 'host_settings.dart';
import 'settings_layout.dart';

enum SettingsNoticeKind {
  /// Not valid TOML: nothing of the file is used; the last good settings are.
  syntaxError,

  /// A key's value was not used ([SettingsNotice.problem]); the last good value is.
  badValue,

  /// A key the layout does not have, kept in the file. Once per key per run.
  unknownKey,

  /// The app and a hand edit changed the same key; the file's value was kept.
  conflict,

  /// The file was gone and was written again from the settings in use.
  recreated,

  /// The file could not be written, or has errors and is left as it is; the change holds until
  /// the app closes.
  writeFailed,

  /// The file could not be read; the built-in settings are in use, with no Legacy Epicbox
  /// server.
  readFailed,
}

/// One notice. The text for the person is `settingsNoticeText` (settings_notice_text.dart),
/// in the app's language.
class SettingsNotice {
  const SettingsNotice(this.kind, {required this.file, this.line, this.key, this.problem});

  final SettingsNoticeKind kind;

  /// The file's name (`settings.toml`).
  final String file;

  /// 1-based, where the notice has one.
  final int? line;

  /// The dotted key (`node.servers`), for [SettingsNoticeKind.badValue], `unknownKey` and
  /// `conflict`.
  final String? key;

  final ValueProblem? problem;

  @override
  bool operator ==(Object other) =>
      other is SettingsNotice &&
      other.kind == kind &&
      other.file == file &&
      other.line == line &&
      other.key == key &&
      other.problem == problem;

  @override
  int get hashCode => Object.hash(kind, file, line, key, problem);

  /// English, for the log.
  @override
  String toString() => [
    '$file${line == null ? '' : ', line $line'}: ${kind.name}',
    ?key,
    ?problem?.name,
  ].join(' ');
}

/// The settings changed, from the app ([appKeys]) or the file (the other keys of [keys]).
class SettingsChange {
  const SettingsChange(this.before, this.after, this.keys, {this.appKeys = const {}});
  final HostSettings before;
  final HostSettings after;

  /// Every key whose value changed.
  final Set<String> keys;

  /// The keys the app set in this change; the rest came from the file.
  final Set<String> appKeys;

  /// The Epicbox server in use (the first of the Epicbox list) changed.
  bool get epicboxUseChanged => before.epicboxUse != after.epicboxUse;
}

/// The node or Epicbox server every wallet uses (the first of its list) changed ([key] is
/// [node] or [epicbox]): the node to reconnect to, or the server every wallet's address now
/// names.
class UseChange {
  const UseChange(this.key, this.from, this.to, {required this.fromApp});

  static const String node = 'node';
  static const String epicbox = 'epicbox';

  final String key;
  final String from;
  final String to;

  /// Set in the app; false for a hand edit of the file.
  final bool fromApp;

  bool get isNode => key == node;

  @override
  String toString() => 'UseChange($key: $from -> $to, ${fromApp ? 'app' : 'file'})';
}
