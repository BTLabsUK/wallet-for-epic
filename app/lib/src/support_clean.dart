// SPDX-License-Identifier: Apache-2.0
/// Cleans text before it goes into a problem report: the Electron GUI's `logSanitize.js` rules,
/// then the app's own [redact]. A report must be enough to diagnose a session or a receive
/// (the owner's decision of 2026-12-04), so it keeps:
///
/// - every host name and IP address in clear: nodes, relays and mailboxes, shipped or added by
///   the user, and the hosts of URLs
/// - addresses and keys as a fingerprint, their first 6 and last 4 characters, the relay of an
///   Epicbox address in clear: `esWWab…K3oa@relay.example`, `abcdef…wxyz.onion`,
///   `epic1qpzry9…4khc`, as LEPIC's log ring writes them. Never whole, never left out.
/// - reasons and error texts, heights, times, ports and versions
///
/// and takes out, whatever the report's options:
///
/// - slatepacks, and slates line by line (not the rest of the log after one)
/// - recovery phrases of 8 or more words, in any case and with any separators, one typo allowed
/// - values after password / secret / token / seed / key / nonce / cookie… and `--password`,
///   `Basic` / `Bearer` credentials, and `user:password@` in URLs
/// - home folders (`/home/<user>`, `C:\Users\<user>`, UNC `\\host\`) → `~`, and the user and
///   computer names when given
/// - emails → `<email-n>` (the same one is the same name in one report), long hex → `<hex-n>`,
///   long base64 → `<blob>`
/// - amounts, as buckets (`[<10 EPIC]`, [redact]'s rule 6): no amount goes with an address.
library;

import 'bip39_words.dart';
import 'redact.dart';

const Set<String> _commonNames = {
  'user', 'users', 'admin', 'administrator', 'test', 'server', 'root', 'home', 'epic', 'wallet',
  'node', 'owner', 'guest', 'default', 'public', 'pc', 'desktop', 'laptop', 'local', 'localhost',
  'main', 'info', 'debug', 'error', 'warn', 'app', 'data', 'log', 'logs', 'system', 'windows',
  'linux', 'mac', 'host',
};

/// Who is reporting, so their home folder and names come out too. All optional.
class CleanContext {
  const CleanContext({this.home, this.username, this.hostname});

  final String? home;
  final String? username;
  final String? hostname;
}

/// The pseudonyms of one report: `<email-1>`, `<hex-2>`…
class CleanIds {
  final Map<String, String> _names = {};
  final Map<String, int> _counts = {};

  String of(String kind, String value) => _names.putIfAbsent(
    '$kind ${value.toLowerCase()}',
    () => '<$kind-${_counts[kind] = (_counts[kind] ?? 0) + 1}>',
  );
}

const int _maxLine = 8000;

final _secretKey = RegExp(
  r'''\b((?:wallet[_ ]?)?(?:pass(?:word|phrase)?|secret|api[_-]?secret|owner[_-]?api[_-]?secret|token|seed|mnemonic|recovery[_ ]phrase|phrase|private[_ ]?key|priv[_ ]?key|secret[_ ]?key|blind(?:ing)?(?:[_ ]?factor)?|nonce|authorization|cookie))(\s*["']?\s*[:=]\s*|\s+(?=["']))(?!["']?<redacted>|(?:Basic|Bearer) <redacted>)("(?:[^"\\\r\n]|\\.)*"|'(?:[^'\\\r\n]|\\.)*'|[^\s"',;})\]]+)''',
  caseSensitive: false,
);
final _passArg = RegExp(r'''(--pass(?:word)?(?:\s+|=))(?!<redacted>)("[^"]*"|'[^']*'|\S+)''');
final _auth = RegExp(r'\b(Basic|Bearer)\s+(?!<redacted>)[A-Za-z0-9+/=._~-]{6,}');
final _userinfo = RegExp(r'''\b([a-z][a-z0-9+.-]{1,15}://)[^/\s@"'<>]{1,200}@''', caseSensitive: false);
final _slateKeys = RegExp(
  r'"(?:participant_data|num_participants|part_sig|public_blind_excess|blinding_factor|sta|tx|offset|kernels)"\s*:',
);
final _winHome = RegExp(
  r'''(?:\b[A-Za-z]:|\\\\[^\\/\s"'<>|]+\\{1,2}[^\\/\s"'<>|]+)?(\\{1,2}|/)(?:Users|Documents and Settings)(?:\\{1,2}|/)(?!<user>)(?:[^\\/"'<>|*?\r\n:]{1,64}?(?=\\)|[^\\/\s"'<>|*?:,;)\]]+)''',
);
final _unixHome = RegExp(r'''(?<![\w.~-])/(?:home|Users|var/home)/(?!<user>)[^/\s"'<>|*?:,;)\]]+|(?<![\w.~-])/root(?=/|\b)''');
final _unc = RegExp(r'\\\\(?!<host>)([A-Za-z0-9][A-Za-z0-9._$-]{0,62})(?=\\)');
final _onion = RegExp(r'\b[a-z2-7]{56}\b');
// A bech32 word such as a slatepack address, `epic1…`: letters, `1`, then 32 or more of
// bech32's characters, in one case (LEPIC's `bech32_parts`).
final _bech32 = RegExp(r'(?<![\w…<-])([a-z]+1)([02-9ac-hj-np-z]{32,})(?![\w…])|(?<![\w…<-])([A-Z]+1)([02-9AC-HJ-NP-Z]{32,})(?![\w…])');
final _base58 = RegExp(r'(?<![\w…<-])[1-9A-HJ-NP-Za-km-z]{40,}(?![\w…])');
final _hex = RegExp(r'(?<![\w…<-])[0-9a-fA-F]{32,}(?![\w…])');
final _base64 = RegExp(r'(?<![\w+/…<])[A-Za-z0-9+/]{48,}={0,2}(?![\w+/=…])');
final _email = RegExp(
  // Not after an ellipsis: the tail of an address fingerprint (esWn9r…ZxC9@relay) is no mailbox.
  r'(?<![\w.%+…-])[A-Za-z0-9._%+-]{1,64}@[A-Za-z0-9-]{1,63}(?:\.[A-Za-z0-9-]{1,63})*\.[A-Za-z]{2,24}\b',
);

String _escape(String s) => s.replaceAllMapped(RegExp(r'[.*+?^${}()|[\]\\]'), (m) => '\\${m[0]}');

/// [text] cleaned for a report. Pass one [ids] for every text of one report, so the same
/// email has the same name in all of them.
final _ipv4 = RegExp(
  r'(?<![\w.])(?:(?:25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.){3}(?:25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)(?![\w.]*\d)',
);
final _ipv6 = RegExp(r'(?<![\w:])(?:[0-9A-Fa-f]{0,4}:){2,7}(?:[0-9A-Fa-f]{1,4}|:)?(?![\w:])');

/// [text] with every IP address but loopback as `<ip-n>`: for the built-in node's files, whose
/// IP addresses are its peers'. Those are third parties, not hosts the wallet chose, so they stay
/// hidden while the app's own log keeps its hosts in clear; the node's status keeps the peer count.
String hidePeerIps(String text, CleanIds ids) {
  var t = text.replaceAllMapped(
    _ipv4,
    (m) => RegExp(r'^(127\.|0\.0\.0\.0$)').hasMatch(m[0]!) ? m[0]! : ids.of('ip', m[0]!),
  );
  t = t.replaceAllMapped(_ipv6, (m) {
    final s = m[0]!;
    final colons = ':'.allMatches(s).length;
    final ip = s.contains('::')
        ? RegExp('[0-9a-f]', caseSensitive: false).hasMatch(s) || s == '::'
        : colons >= 5 && RegExp('[a-f]', caseSensitive: false).hasMatch(s) || colons == 7;
    if (!ip || s == '::1' || s == '::' || RegExp(r'^[0-9:]+$').hasMatch(s) && !s.contains('::')) return s;
    return ids.of('ip', s);
  });
  return t;
}

String cleanForReport(String text, {CleanContext context = const CleanContext(), CleanIds? ids}) {
  final names = ids ?? CleanIds();
  var t = text;
  String sub(RegExp re, String Function(Match m) fn) => t = t.replaceAllMapped(re, fn);

  // No pattern works on more than _maxLine characters at once.
  sub(
    RegExp('[^\\r\\n]{$_maxLine}[^\\r\\n]+'),
    (m) => '${m[0]!.substring(0, _maxLine)} [rest of a long line left out]',
  );

  // Whole blocks: slatepacks, slates, recovery phrases.
  t = _cutSlatepacks(t);
  sub(RegExp(r'[^\r\n]*\{[^\r\n]*'), (m) {
    final line = m[0]!;
    return _slateKeys.hasMatch(line) ? '${line.substring(0, line.indexOf('{'))}[slate removed]' : line;
  });
  t = _cutPhrases(t, 8);

  // Secret-looking values.
  sub(_passArg, (m) => '${m[1]}<redacted>');
  sub(_auth, (m) => '${m[1]} <redacted>');
  sub(_secretKey, (m) {
    final value = m[3]!;
    if (RegExp(r'''^["']?(?:true|false|null|none|set|unset|\*+|<[a-z]+>)["']?$''', caseSensitive: false).hasMatch(value)) {
      return m[0]!;
    }
    final quote = value.startsWith('"') || value.startsWith("'") ? value[0] : '';
    return '${m[1]}${m[2]}$quote<redacted>$quote';
  });
  sub(_userinfo, (m) => m[1]!);

  // Home folders and names.
  final home = context.home?.replaceFirst(RegExp(r'[\\/]+$'), '') ?? '';
  if (home.length >= 3) {
    final variants = {home, if (home.contains('\\')) ...[home.replaceAll('\\', '\\\\'), home.replaceAll('\\', '/')]}.toList()
      ..sort((a, b) => b.length - a.length);
    final windows = RegExp(r'^[A-Za-z]:|\\').hasMatch(home);
    for (final v in variants) {
      sub(RegExp('${_escape(v)}(?![\\w\\u00C0-\\uFFFF])', caseSensitive: !windows), (_) => '~');
    }
  }
  sub(_winHome, (_) => '~');
  sub(_unixHome, (_) => '~');
  sub(_unc, (_) => r'\\<host>');
  for (final (name, mark) in [(context.username, '<user>'), (context.hostname, '<host>')]) {
    final n = (name ?? '').trim();
    if (n.length < 3 || _commonNames.contains(n.toLowerCase())) continue;
    sub(
      RegExp('(?<![\\p{L}\\p{N}_<])${_escape(n)}(?![\\p{L}\\p{N}_>])', caseSensitive: false, unicode: true),
      (_) => mark,
    );
  }

  // Long hex first (commitments and kernels are on the chain; a key in hex goes whole), then
  // addresses and keys as their fingerprint, the relay after an Epicbox address's `@` kept.
  // Host names and IP addresses stay as they are.
  sub(_hex, (m) => names.of('hex', m[0]!));
  sub(_onion, (m) => addressFingerprint(m[0]!));
  sub(_bech32, (m) => m[1] != null ? '${m[1]}${addressFingerprint(m[2]!)}' : '${m[3]}${addressFingerprint(m[4]!)}');
  sub(_base58, (m) {
    final key = m[0]!;
    // All digits or all letters is not a key (a long number, a word).
    if (RegExp(r'^[0-9]+$').hasMatch(key) || RegExp(r'^[A-Za-z]+$').hasMatch(key)) return key;
    return addressFingerprint(key);
  });
  // An Epicbox address (esWWab…K3oa@relay) has the shape of an email; [_email] skips it.
  sub(_email, (m) => names.of('email', m[0]!));

  // Blobs.
  sub(_base64, (m) {
    final s = m[0]!;
    return RegExp('[0-9]').hasMatch(s) && RegExp('[A-Za-z]').hasMatch(s) ? '<blob>' : s;
  });

  // The app's own rules, line by line (its slate rule would take the rest of the text), with
  // amounts as buckets.
  return t.split('\n').map(redact).join('\n');
}

String _cutSlatepacks(String t) {
  const begin = 'BEGINSLATEPACK.', end = 'ENDSLATEPACK.';
  final out = StringBuffer();
  var at = 0;
  for (var i = t.indexOf(begin); i >= 0; i = t.indexOf(begin, at)) {
    final e = t.indexOf(end, i + begin.length);
    final nl = t.indexOf('\n', i);
    final next = t.indexOf(begin, i + begin.length);
    final int stop;
    if (e >= 0 && (next < 0 || e < next)) {
      stop = e + end.length;
    } else {
      stop = nl >= 0 ? nl : t.length;
    }
    out
      ..write(t.substring(at, i))
      ..write('[slatepack removed]');
    at = stop;
  }
  out.write(t.substring(at));
  return out.toString();
}

/// Runs of recovery-phrase words in any case, separated by anything but letters, with at most
/// one other word inside (a typo): (start, end) of each run of at least [min] words (the GUI's
/// `phraseRuns`).
List<(int, int)> phraseRuns(String s, {int min = 12}) {
  final runs = <(int, int)>[];
  int? start;
  var end = 0, words = 0, misses = 0;
  var typo = false;
  void close() {
    if (start != null && words + (typo ? 1 : 0) >= min) runs.add((start!, end));
    start = null;
  }

  var prevEnd = 0;
  for (final m in RegExp('[A-Za-z]+').allMatches(s)) {
    final w = m[0]!.toLowerCase();
    final gap = m.start - prevEnd;
    prevEnd = m.end;
    // A long gap (a new paragraph of other text) ends a run.
    if (start != null && gap > 12) close();
    if (bip39Words.contains(w)) {
      if (start == null) {
        start = m.start;
        words = 0;
        misses = 0;
        typo = false;
      }
      if (misses > 0) typo = true;
      words++;
      end = m.end;
    } else if (start != null && misses == 0 && w.length >= 3 && w.length <= 8) {
      misses++;
    } else {
      close();
    }
  }
  close();
  return runs;
}

/// Whether [text] holds what looks like a recovery phrase: 8 or more words.
bool looksLikePhrase(String text) => phraseRuns(text, min: 8).isNotEmpty;

String _cutPhrases(String t, int min) {
  final runs = phraseRuns(t, min: min);
  if (runs.isEmpty) return t;
  final out = StringBuffer();
  var at = 0;
  for (final (a, b) in runs) {
    out
      ..write(t.substring(at, a))
      ..write('[recovery phrase removed]');
    at = b;
  }
  out.write(t.substring(at));
  return out.toString();
}
