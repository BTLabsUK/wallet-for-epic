// SPDX-License-Identifier: Apache-2.0
/// Keeps the app and `settings.toml` in step, both ways (docs/settings-file.md): writes the
/// default copy on the first start (nothing is ever merged into an existing file), writes
/// every change the app makes at once (a per-key merge with hand edits made meanwhile), and on
/// the desktop reloads the file live when it is edited. A file that cannot be read or parsed
/// is never written: a change made in the app meanwhile holds for this run only.
library;

import 'dart:async';

import '../log.dart';
import 'host_settings.dart';
import 'plain_http_nodes.dart' show withPlainHttpKept;
import 'settings_backend.dart';
import 'settings_layout.dart';
import 'settings_migrate.dart';
import 'settings_notice.dart';
import 'toml_edit.dart';

class SettingsFileController {
  SettingsFileController._(this.backend, this.shippedText, this.shipped, this._publishGlobal)
    : _settings = shipped;

  /// Opens the settings: on the first start writes [shippedText] (the default copy) as it is
  /// (a file backend), then reads; a key the file lacks reads as the default copy's, and a
  /// missing `epicbox.servers` is written ([migrateSettingsText]). A file that cannot be read or
  /// parsed leaves the default copy's settings in use with no Legacy Epicbox server. [config] is
  /// `app-config.toml`, read-only. With [watch], follows
  /// edits of the file ([debounce] after the last change). With [publishGlobal], keeps the
  /// process-wide [hostSettings] current. Throws [StateError] when [shippedText] itself is not
  /// a complete, good file.
  static Future<SettingsFileController> open({
    required SettingsBackend backend,
    required String shippedText,
    required AppConfig config,
    bool watch = false,
    bool publishGlobal = false,
    Duration debounce = const Duration(milliseconds: 500),
  }) async {
    final shipped = HostSettings.fromText(shippedText, config: config);
    final c = SettingsFileController._(backend, shippedText, shipped, publishGlobal);
    if (publishGlobal) {
      hostSettings = shipped;
      shippedHostSettings = shipped;
    }
    await c._queued(c._open);
    if (watch) {
      c._watch = backend.changes()?.listen((_) {
        c._debounce?.cancel();
        c._debounce = Timer(debounce, () => unawaited(c.reload()));
      });
    }
    return c;
  }

  final SettingsBackend backend;
  final String shippedText;

  /// The default copy's settings: "Reset to defaults" takes these.
  final HostSettings shipped;

  final bool _publishGlobal;

  HostSettings _settings;

  /// The last good text read or written: the base of the per-key merge. Null while there is
  /// no stored text (the web before its first change, or a file that could not be read).
  String? _base;

  /// The file is there but has not been read this run.
  bool _unread = false;

  bool _saved = true;

  /// A broken text already reported, so the same text is not reported again.
  String? _broken;

  Set<ValueIssue> _issuesShown = {};
  final Set<String> _unknownShown = {};
  final List<SettingsNotice> _notices = [];
  final _noticeCtl = StreamController<SettingsNotice>.broadcast(sync: true);
  final _changeCtl = StreamController<SettingsChange>.broadcast(sync: true);
  final _useCtl = StreamController<UseChange>.broadcast(sync: true);
  StreamSubscription<void>? _watch;
  Timer? _debounce;
  Future<void> _queue = Future.value();
  bool _closed = false;

  /// The settings in use.
  HostSettings get settings => _settings;

  /// Whether the settings in use are the file's; false while a change holds for this run only.
  bool get saved => _saved;

  /// Whether [key]'s value in use is the file's own (or the default for a key it lacks): the
  /// file was read and the key has no bad value.
  bool reads(String key) => !_unread && !_issuesShown.any((i) => i.key == key);

  /// Every notice of this run, oldest first.
  List<SettingsNotice> get notices => List.unmodifiable(_notices);

  Stream<SettingsNotice> get noticeStream => _noticeCtl.stream;

  /// Every change of the settings in use, from the app or the file.
  Stream<SettingsChange> get changes => _changeCtl.stream;

  /// Changes of the node in use (reconnect) and the Epicbox server in use (every wallet's
  /// address names the new server: the relay-change notice, and every open wallet's listener
  /// restarts): the first entry of either list, from the app or a hand edit.
  Stream<UseChange> get useChanges => _useCtl.stream;

  /// Sets one key; see [setAll].
  Future<void> set(String path, Object value) => setAll({path: value});

  /// Writes the app's changes to the file at once. [values] maps keys (`node.servers`) to
  /// values: bools and text lists. Throws [ArgumentError] for an unknown key
  /// or a bad value. A key the file changed since it was last read keeps the file's value
  /// (a conflict notice says so). A node taken out of the list takes its plain-http agreement
  /// with it ([withPlainHttpKept]).
  Future<void> setAll(Map<String, Object> values) {
    final all = withPlainHttpKept(values, _settings);
    final checked = {for (final e in all.entries) e.key: checkAppValue(e.key, e.value)};
    return _queued(() => _write(checked));
  }

  /// Reads the file now and applies a hand edit (the watcher calls this).
  Future<void> reload() => _queued(_reload);

  Future<void> close() async {
    _closed = true;
    _debounce?.cancel();
    await _watch?.cancel();
    await _queue;
    await _noticeCtl.close();
    await _changeCtl.close();
    await _useCtl.close();
  }

  Future<void> _queued(Future<void> Function() body) {
    final next = _queue.then((_) async {
      if (!_closed) await body();
    });
    _queue = next.catchError((Object e, StackTrace s) => logError('settings', e, s));
    return next;
  }

  // --- start ---------------------------------------------------------------------------------

  Future<void> _open() async {
    String? text;
    try {
      text = await backend.read();
    } on Object catch (e) {
      logWarn('settings', '${backend.fileName} could not be read: $e');
      if (!_unread) _notice(SettingsNotice(SettingsNoticeKind.readFailed, file: backend.fileName));
      _useUnread();
      return;
    }
    var stored = true;
    if (text == null ? backend.writesShippedFirst : _migrated(text) != null) {
      try {
        text = await backend.locked(() async {
          final now = await backend.read();
          final next = now == null ? shippedText : _migrated(now);
          if (next == null) return now;
          await backend.write(next);
          logInfo('settings', '${backend.fileName} written from ${now == null ? 'the default copy' : 'an older file'}');
          return next;
        });
      } on Object catch (e) {
        // In use all the same; a change made in the app says when it cannot be saved.
        logWarn('settings', '${backend.fileName} could not be written: $e');
        text = text == null ? shippedText : _migrated(text);
        stored = false;
      }
    }
    if (text == null) {
      _unread = false;
    } else if (_take(text)) {
      _saved = stored;
    } else {
      _useUnread();
    }
  }

  String? _migrated(String text) => migrateSettingsText(
    text,
    shipped: shipped.config.mailboxesShipped,
    epicboxServers: shipped.config.importEpicboxServers,
    shippedText: shippedText,
  );

  /// The file is there and cannot be used: no Legacy Epicbox server, as the one it names is not
  /// known. A second try that fails keeps what the app changed meanwhile.
  void _useUnread() {
    if (_unread) return;
    _unread = true;
    _saved = false;
    _use(_settings.withValues({'epicbox.servers': const <String>[]}), const {});
  }

  // --- file → app ---------------------------------------------------------------------------

  Future<void> _reload() async {
    if (_unread) return _open();
    String? text;
    try {
      text = await backend.read();
    } on Object catch (e) {
      logWarn('settings', '${backend.fileName} could not be read: $e');
      return;
    }
    if (text == null) {
      if (!backend.writesShippedFirst || _base == null) return;
      await _recreate();
      return;
    }
    if ((text == _base && _broken == null) || text == _broken) return;
    _take(text);
  }

  Future<void> _recreate() async {
    try {
      final written = await backend.locked(() async {
        if (await backend.read() != null) return null;
        final t = _goodText();
        await backend.write(t);
        return t;
      });
      if (written == null) {
        // Another process wrote it meanwhile: read what it wrote.
        await _reload();
        return;
      }
      _base = written;
      _saved = true;
      logInfo('settings', '${backend.fileName} was missing, written again');
      _notice(SettingsNotice(SettingsNoticeKind.recreated, file: backend.fileName));
    } on Object catch (e) {
      logWarn('settings', '${backend.fileName} could not be written: $e');
      _notice(SettingsNotice(SettingsNoticeKind.writeFailed, file: backend.fileName));
    }
  }

  /// Uses a text read from the backend or just written. False when it is broken.
  bool _take(String text, {Set<String> appKeys = const {}}) {
    final SettingsRead read;
    try {
      read = readSettings(text, shipped: shipped, lastGood: _base == null ? null : _settings);
    } on SettingsSyntaxError catch (e) {
      if (_broken != text) {
        logWarn('settings', '$e');
        _notice(SettingsNotice(SettingsNoticeKind.syntaxError, file: backend.fileName, line: e.line));
      }
      _broken = text;
      return false;
    }
    _broken = null;
    _unread = false;
    _saved = true;
    _base = text;
    final issues = read.issues.toSet();
    for (final i in read.issues) {
      if (_issuesShown.contains(i)) continue;
      logWarn('settings', '${backend.fileName}, $i');
      _notice(
        SettingsNotice(SettingsNoticeKind.badValue, file: backend.fileName, line: i.line ?? 1, key: i.key, problem: i.problem),
      );
    }
    _issuesShown = issues;
    for (final u in read.unknown) {
      if (!_unknownShown.add(u.key)) continue;
      logWarn('settings', '${backend.fileName}, $u');
      _notice(SettingsNotice(SettingsNoticeKind.unknownKey, file: backend.fileName, line: u.line ?? 1, key: u.key));
    }
    _use(read.settings, appKeys);
    return true;
  }

  void _use(HostSettings next, Set<String> appKeys) {
    final before = _settings;
    final keys = {
      for (final k in settingsKeys)
        if (!deepEquals(before.value(k.path), next.value(k.path))) k.path,
    };
    if (keys.isEmpty) return;
    _settings = next;
    if (_publishGlobal) hostSettings = next;
    final applied = appKeys.intersection(keys);
    _changeCtl.add(SettingsChange(before, next, keys, appKeys: applied));
    // The one in use is the first of its list: a pick, a reorder or a removal can change it.
    final uses = [
      (UseChange.node, before.nodeUse, next.nodeUse, 'node.servers'),
      (UseChange.epicbox, before.epicboxUse, next.epicboxUse, 'epicbox.servers'),
    ];
    for (final (key, from, to, list) in uses) {
      if (from == to) continue;
      final change = UseChange(key, from, to, fromApp: applied.contains(list));
      logInfo('settings', '$change');
      _useCtl.add(change);
    }
  }

  // --- app → file ---------------------------------------------------------------------------

  Future<void> _write(Map<String, Object> values) async {
    if (_unread) {
      final before = _settings;
      await _open();
      // The file reads again: what it says otherwise than the settings in use until now stays.
      if (!_unread) values = {...values}..removeWhere((k, v) => _keptByFile(k, v, before));
    }
    final wanted = {
      for (final e in values.entries)
        if (!deepEquals(_settings.value(e.key), e.value)) e.key: e.value,
    };
    if (wanted.isEmpty) return;
    if (_unread) return _useUnsaved(wanted);
    final notes = <SettingsNotice>[];
    final ({String text, Set<String> applied}) result;
    try {
      result = await backend.locked(() async {
        final text = await backend.read();
        String working;
        Map<String, dynamic>? fileDoc;
        if (text == null) {
          if (backend.writesShippedFirst && _base != null) {
            notes.add(SettingsNotice(SettingsNoticeKind.recreated, file: backend.fileName));
          }
          working = _goodText();
        } else {
          fileDoc = parseSettingsToml(text); // throws: a broken file is not written
          working = withEpicboxServers(text, _settings.epicboxLabels, shippedText: shippedText);
        }
        final base = _base;
        final baseDoc = base == null || fileDoc == null || text == base ? null : parseSettingsToml(base);
        final editor = TomlEditor(working, shipped: shippedText);
        final applied = <String>{};
        for (final e in wanted.entries) {
          if (baseDoc != null) {
            final fileValue = rawValue(fileDoc!, e.key);
            // A required key taken out of the file kept its value: the app's change is written.
            final gone = fileValue == null && settingsKeysByPath[e.key]!.byDefault == null;
            if (!gone && !deepEquals(fileValue, rawValue(baseDoc, e.key))) {
              // A hand edit changed this key too: the file's value stays.
              if (!_sameValue(e.key, fileValue, e.value)) {
                logWarn('settings', '${backend.fileName} edited at the same time: ${e.key} kept');
                notes.add(SettingsNotice(SettingsNoticeKind.conflict, file: backend.fileName, key: e.key));
              }
              continue;
            }
          }
          _edit(editor, e.key, e.value);
          applied.add(e.key);
        }
        if (editor.text != text) await backend.write(editor.text);
        return (text: editor.text, applied: applied);
      });
    } on Object catch (e) {
      logWarn('settings', '${backend.fileName} could not be written: $e');
      return _useUnsaved(wanted);
    }
    _broken = null;
    _take(result.text, appKeys: result.applied);
    notes.forEach(_notice);
  }

  /// Uses the app's [wanted] for this run only, and says so.
  void _useUnsaved(Map<String, Object> wanted) {
    _saved = false;
    _notice(SettingsNotice(SettingsNoticeKind.writeFailed, file: backend.fileName));
    _use(_settings.withValues(wanted), wanted.keys.toSet());
  }

  /// Whether the file, just read, changed [key] from [before]; names the conflict when its
  /// value is not the app's [value] either.
  bool _keptByFile(String key, Object value, HostSettings before) {
    if (deepEquals(before.value(key), _settings.value(key))) return false;
    if (!deepEquals(_settings.value(key), value)) {
      _notice(SettingsNotice(SettingsNoticeKind.conflict, file: backend.fileName, key: key));
    }
    return true;
  }

  bool _sameValue(String path, Object? raw, Object value) {
    final key = settingsKeysByPath[path]!;
    // An optional key left out of the file is at its "not set" value.
    if (raw == null) return key.byDefault != null && deepEquals(value, key.byDefault);
    final c = checkValue(key.kind, raw);
    return c.ok && deepEquals(c.value, value);
  }

  /// Sets [path] in [editor]'s text to [value] (the model's shape). An optional key at its
  /// "not set" value is taken out of the file instead: the default applies.
  void _edit(TomlEditor editor, String path, Object value) {
    final key = settingsKeysByPath[path]!;
    final kind = key.kind;
    if (key.byDefault != null && deepEquals(value, key.byDefault)) {
      editor.removeValue(path);
      return;
    }
    if (kind is TablesKind) {
      final raw = rawValue(parseSettingsToml(editor.text), path);
      final current = raw is List ? [for (final e in raw.whereType<Map>()) Map<String, Object?>.from(e)] : null;
      editor.setTables(path, kind, [for (final e in value as List) Map<String, Object?>.from(e as Map)], current: current);
    } else {
      editor.setValue(path, value);
    }
  }

  /// A good text holding the settings in use: the last good text (else the shipped one) with
  /// every key that differs from them set.
  String _goodText() {
    final start = _base ?? shippedText;
    final from = readSettings(start, shipped: shipped).settings;
    final editor = TomlEditor(start, shipped: shippedText);
    for (final k in settingsKeys) {
      if (!deepEquals(from.value(k.path), _settings.value(k.path))) _edit(editor, k.path, _settings.value(k.path));
    }
    return withEpicboxServers(editor.text, _settings.epicboxLabels, shippedText: shippedText);
  }

  void _notice(SettingsNotice n) {
    _notices.add(n);
    if (!_noticeCtl.isClosed) _noticeCtl.add(n);
  }
}
