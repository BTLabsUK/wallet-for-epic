// SPDX-License-Identifier: Apache-2.0
/// Feedback reports: what the user wrote, a few facts about the app, and optionally the log:
/// the files of LEPIC's log ring as they are, redacted at the source ([readLogRing]). The text
/// and facts are cleaned of secrets (`support_clean.dart`): hosts stay in clear, addresses and
/// keys go as a 6…4 fingerprint (the owner's decision, 2026-12-04). So is the newest part of
/// `wfe.log`, which goes instead where there is no ring (the web) and with the desktop's
/// "Include full details". The preview shows exactly what is shared, saved or sent.
///
/// "Send" seals the report to the developer and posts it to the support intake, the same format
/// as the Electron GUI's "Report a problem" (`support_report.dart`). Share or save hands over the
/// same text as a file.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_info.dart' show appBuildId;
import 'app_log.dart';
import 'app_version.dart' show bindingCommit, coreCommit, coreVersion;
import 'l10n.dart';
import 'last_session.dart';
import 'models.dart' show TxEntry, TxFlow, TxNodePost, TxOrigin, TxStatus;
import 'settings_file/host_settings.dart' show appConfig;
import 'slate_files.dart';
import 'node/node_report.dart' show NodeReportData, nodeReportLogBytes;
import 'support_clean.dart';
import 'support_report.dart';

/// [text] as a support URL: https, or http to this machine only, for a local intake. Null for
/// anything else.
Uri? parseFeedbackUrl(String text) {
  final uri = Uri.tryParse(text.trim());
  if (uri == null || uri.host.isEmpty) return null;
  if (uri.scheme == 'https') return uri;
  const local = {'localhost', '127.0.0.1', '10.0.2.2', '::1'};
  if (uri.scheme == 'http' && local.contains(uri.host)) return uri;
  return null;
}

/// Where "Send" posts reports: the support intake. Null only in a build made with an empty or
/// bad `WFE_SUPPORT_URL`, which leaves share or save.
final feedbackUrlProvider = Provider<Uri?>(
  (ref) => switch (supportUrlSetting) {
    final url? => parseFeedbackUrl(url),
    // No `support.report` in app-config.toml: share or save only.
    null => null,
  },
);

/// How much of `wfe.log` a report attaches where it does: the newest 256 KB, days of normal
/// use, and small enough for any mail app to attach. LEPIC's ring is no bigger
/// ([logRingBytes]).
const int feedbackLogBytes = 256 * 1024;

/// Longest message the form takes.
const int maxFeedbackMessageChars = 5000;

/// The log whose tail a report attaches where it attaches no ring. Tests hand in a
/// [MemoryLogSink].
final feedbackLogProvider = Provider<LogSink>((ref) => AppLog.sink);

/// Reads LEPIC's log ring for a report ([readLogRing]): null where there is none, and the
/// report attaches the tail of [feedbackLogProvider] instead. Tests hand in their own files.
final feedbackRingProvider = Provider<Future<List<LogRingFile>?> Function()>(
  (ref) => readLogRing,
);

/// Facts about the app a report states. Balances, amounts and addresses are never among
/// them; payments go only as [payments].
class FeedbackDetails {
  const FeedbackDetails({
    required this.appVersion,
    required this.platform,
    required this.network,
    required this.node,
    required this.relay,
    required this.sync,
    this.listener,
    this.logLevel,
    this.payments = const [],
  });

  final String appVersion;
  final String platform;
  final String network;

  /// Host names (the relay's with its port when not 443), in clear; never full URLs.
  final String node;
  final String relay;
  final String sync;

  /// The Legacy (epicbox) listener: its relay, its state and why it is not connected, when
  /// known. Null where the screen has none to tell.
  final String? listener;

  /// The log level while the log was written (`normal`, `detailed`); the desktop only.
  final String? logLevel;

  /// The payments not yet in a block, one [paymentFact] line each.
  final List<String> payments;
}

/// A payment not yet in a block, in one line of a report: the wallet's own number for it, its
/// direction and status, the flags its actions follow, and LEPIC's record of its posts to the
/// node. No amount, address, slate id or message.
String paymentFact({required int? id, required String kind, required String status, required List<String> flags, TxNodePost? post}) => [
  '#${id ?? '?'} $kind $status',
  if (flags.isNotEmpty) '[${flags.join(', ')}]',
  if (post != null)
    'node: ${post.attempts} posts, last ${post.last.name} '
        '${DateTime.fromMillisecondsSinceEpoch(post.lastAtUnix * 1000, isUtc: true).toIso8601String()}'
        '${post.reason == null ? '' : ' (${post.reason})'}'
        '${post.nextHeight == null ? '' : ', next at ${post.nextHeight}'}'
        '${post.accepted ? ', accepted once' : ''}',
].join(' ');

/// The payments of [txs] not yet in a block, as [paymentFact] lines.
List<String> openPaymentFacts(Iterable<TxEntry> txs) => [
  for (final t in txs)
    if (t.blockHeight == null && (t.status == TxStatus.awaitingRecipient || t.status == TxStatus.awaitingConfirmation))
      paymentFact(
        id: t.id,
        kind: t.kind.name,
        status: t.status.name,
        flags: [
          if (t.flow == TxFlow.invoice) 'invoice',
          if (t.checkout != null) 'checkout',
          if (t.origin != TxOrigin.thisWallet) t.origin.name,
          if (t.kernelExcess != null) 'finalized',
          if (t.cancellable) 'cancellable',
          if (t.repostable) 'not posted',
          if (t.posting) 'posting',
          if (t.relayCancellable) 'relay cancellable',
          if (t.recoverable) 'recoverable',
          if (t.recovery case final r?) 'recovery ${r.state.name}',
          if (t.undelivered) 'undelivered',
          if (t.delivery case final d?) 'delivery ${d.name}',
          if (t.unansweredAtUnix != null) 'unanswered',
          if (t.senderReportedPostedAtUnix != null) 'sender says posted',
          if (t.senderReportedCancelledAtUnix != null) 'sender cancelled',
          if (t.receiverDeclinedAtUnix != null) 'receiver declined',
          if (t.issuerPosted) 'requester posted',
          if (t.unverified) 'unverified',
        ],
        post: t.nodePost,
      ),
];

/// The report. [ring] is LEPIC's log ring, oldest file first, attached as it is: it was
/// redacted at the source. Without it, [log] is the attached log tail; both are null when the
/// user turned logs off. The message, the facts and [log] are cleaned here, whatever the caller
/// did. [fullDetails] ("Include full details") is the desktop's choice of the app's own log
/// over the ring; the caller passes [log] for it, cleaned the same way, and the report says so.
///
/// The facts go twice: in the report's head and as [supportFactsFile], its first file, so a
/// tool that prints only some of the head still shows them all.
///
/// With [lastSession] (the report the "stopped responding last time" notice opens), [ring] and
/// [log] are the last session's, kept at this start, and go as `app/last-session/...`, with
/// Android's trace of the end, cleaned like the log, and the end among the facts.
SupportReport buildFeedbackReport({
  required String message,
  required FeedbackDetails details,
  List<LogRingFile>? ring,
  String? log,
  required DateTime at,
  String ui = 'phone',
  CleanContext context = const CleanContext(),
  bool fullDetails = false,
  LastSessionLog? lastSession,
  NodeReportData? node,
}) {
  // One set of names for the facts and the log, so an email or long hex is the same <email-n>
  // or <hex-n> in both; the message gets its own, as in the GUI.
  final ids = CleanIds();
  String clean(String text) => cleanForReport(text, context: context, ids: ids);
  String cleanNode(String text) => hidePeerIps(clean(text), ids);
  final dir = lastSession == null ? 'app' : 'app/last-session';
  final trace = ring != null || log != null ? lastSession?.trace : null;
  final facts = {
    'version': details.appVersion,
    if (appBuildId.isNotEmpty) 'app commit': appBuildId,
    'core': '$coreVersion (${_short(coreCommit)})',
    'binding': _short(bindingCommit),
    'ui': ui,
    'platform': clean(details.platform),
    // Mainnet, the only network a user sees, is never named.
    if (details.network.toLowerCase() != 'mainnet') 'network': details.network,
    'node': clean(details.node.trim()),
    'epicbox': clean(details.relay.trim()),
    if (details.listener case final l?) 'listener': clean(l),
    'sync': clean(details.sync),
    'log level': ?details.logLevel,
    if (fullDetails && ring == null && log != null) 'log details': 'full',
    if (lastSession != null) ...{
      'last session': lastSession.cause,
      if (lastSession.version case final v? when v.isNotEmpty) 'last session version': v,
      if (lastSession.endedAt case final at?) 'last session ended': at.toUtc().toIso8601String(),
    },
    if (details.payments.isNotEmpty) 'open payments': '${details.payments.length}',
  };
  return SupportReport(
    created: at,
    description: cleanForReport(message.trim(), context: context),
    app: facts,
    files: [
      SupportFile(
        name: supportFactsFile,
        text: [for (final MapEntry(:key, :value) in facts.entries) '$key: $value'].join('\n'),
      ),
      if (ring != null)
        ...[for (final f in ring) tailFile('$dir/${f.name}', f.text, max: logRingBytes)]
      else if (log != null)
        tailFile('$dir/wfe.log', clean(log), max: feedbackLogBytes),
      if (trace != null)
        // The freeze's threads: the main thread is at the start, so the start is what stays.
        _headFile('$dir/trace.txt', clean(trace), feedbackLogBytes),
      // The built-in node: the snapshot, its own log and its output, cleaned like the app's
      // log, and its peers' IP addresses as <ip-n>: third parties, not hosts the wallet chose.
      if (node != null && lastSession == null) ...[
        SupportFile(name: 'node/status.txt', text: cleanNode(node.status)),
        if (node.serverLog.isNotEmpty)
          tailFile('node/epic-server.log', cleanNode(node.serverLog), max: nodeReportLogBytes),
        if (node.stdoutTail.isNotEmpty)
          tailFile('node/stdout.log', cleanNode(node.stdoutTail), max: nodeReportLogBytes),
      ],
      // The payments now, also in a report of the last session.
      if (details.payments.isNotEmpty) SupportFile(name: 'app/payments.txt', text: clean(details.payments.join('\n'))),
    ],
  );
}

/// The first 12 characters of a commit.
String _short(String commit) => commit.length > 12 ? commit.substring(0, 12) : commit;

/// The first [max] bytes of [text], to a whole line, with a note when the rest was left out.
SupportFile _headFile(String name, String text, int max) {
  final bytes = utf8.encode(text);
  if (bytes.length <= max) return SupportFile(name: name, text: text);
  var head = utf8.decode(bytes.sublist(0, max), allowMalformed: true);
  final nl = head.lastIndexOf('\n');
  if (nl > 0) head = head.substring(0, nl + 1);
  return SupportFile(name: name, text: '$head[… later lines left out …]\n', cut: true);
}

/// The kept last session ([LastSessionSource]), for the notice and its report. Tests hand in
/// their own.
final lastSessionProvider = Provider<LastSessionSource?>((ref) => lastSession);

/// `epic-wallet-feedback-<yyyyMMdd-HHmm>.txt`, in local time.
String feedbackFileName(DateTime at) {
  String two(int v) => v.toString().padLeft(2, '0');
  return 'epic-wallet-feedback-${at.year}${two(at.month)}${two(at.day)}'
      '-${two(at.hour)}${two(at.minute)}.txt';
}

/// A report the server did not take. [text] words the reason for the screen; [message] is the
/// English, for logs.
class FeedbackSendError implements Exception {
  FeedbackSendError(this.text) : message = text(englishStrings);

  /// [error] in the screen's words.
  factory FeedbackSendError.from(SupportSendError error) => switch (error.reason) {
    SupportFailure.timeout => FeedbackSendError((l) => l.feedbackServerNoAnswer),
    SupportFailure.offline => FeedbackSendError((l) => l.feedbackServerUnreachable),
    _ => FeedbackSendError((l) => l.feedbackServerAnswered(error.status ?? 0)),
  };

  final String Function(AppLocalizations l) text;
  final String message;

  @override
  String toString() => message;
}

/// Ways a report leaves the app.
abstract interface class FeedbackOutlet {
  /// Whether [share] works here.
  bool get canShare;

  /// Saves the report where the user picks, in a dialog titled [dialogTitle] where the
  /// platform shows one. False if they cancelled.
  Future<bool> save({
    required String name,
    required String report,
    required String dialogTitle,
  });

  /// Hands the report to another app as a file. False if dismissed.
  Future<bool> share({required String name, required String report});

  /// Seals the report and posts it to the support intake at [url]; answers the report id.
  /// Throws [FeedbackSendError] if it was not taken.
  Future<String> post(Uri url, SupportReport report);
}

/// How long Send waits before the report counts as not sent: the wait for Tor, the request
/// (the longer of `support.timeout_s` and `support.tor_timeout_s`, as the switch may change
/// meanwhile) and the sealing around them.
Duration get feedbackSendDeadline =>
    appConfig.torSendWait +
    (supportTorTimeout > supportTimeout ? supportTorTimeout : supportTimeout) +
    const Duration(seconds: 10);

/// [send] held to [feedbackSendDeadline]: one that never answers ends as a [FeedbackSendError]
/// the screen shows, never as a spinner without end.
Future<String> feedbackSendWithin(Future<String> send) =>
    send.timeout(feedbackSendDeadline, onTimeout: () => throw FeedbackSendError((l) => l.feedbackServerNoAnswer));

class PlatformFeedbackOutlet implements FeedbackOutlet {
  const PlatformFeedbackOutlet({this._timeout});

  final Duration? _timeout;

  /// [supportSendTimeout] unless given.
  Duration get timeout => _timeout ?? supportSendTimeout;

  @override
  bool get canShare => canShareFiles;

  @override
  Future<bool> save({
    required String name,
    required String report,
    required String dialogTitle,
  }) => saveBytesToDevice(
    name: name,
    bytes: Uint8List.fromList(utf8.encode(report)),
    dialogTitle: dialogTitle,
  );

  @override
  Future<bool> share({required String name, required String report}) =>
      shareBytes(name: name, bytes: Uint8List.fromList(utf8.encode(report)));

  @override
  Future<String> post(Uri url, SupportReport report) async {
    try {
      return await HttpSupportSender(url, timeout: timeout).send(
        report,
        appVersion: supportAppTag(report.app['version'] ?? ''),
      );
    } on SupportSendError catch (error) {
      throw FeedbackSendError.from(error);
    }
  }
}

/// Records what left the app, for widget tests.
class FakeFeedbackOutlet implements FeedbackOutlet {
  final List<({String name, String report})> saved = [];
  final List<({String name, String report})> shared = [];
  final List<({Uri url, SupportReport report})> posted = [];

  /// When set, [post] throws it.
  FeedbackSendError? postError;

  @override
  bool canShare = true;

  @override
  Future<bool> save({
    required String name,
    required String report,
    required String dialogTitle,
  }) async {
    saved.add((name: name, report: report));
    return true;
  }

  @override
  Future<bool> share({required String name, required String report}) async {
    shared.add((name: name, report: report));
    return true;
  }

  @override
  Future<String> post(Uri url, SupportReport report) async {
    if (postError case final error?) throw error;
    posted.add((url: url, report: report));
    return 'ab12cd34';
  }
}

final feedbackOutletProvider = Provider<FeedbackOutlet>(
  (ref) => const PlatformFeedbackOutlet(),
);
