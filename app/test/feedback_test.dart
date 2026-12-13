// SPDX-License-Identifier: Apache-2.0
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:epic_wallet/src/advanced.dart' show NetworkMode;
import 'package:epic_wallet/src/app.dart';
import 'package:epic_wallet/src/app_log.dart';
import 'package:epic_wallet/src/app_version.dart' show bindingCommit, coreCommit, coreVersion;
import 'package:epic_wallet/src/feedback.dart';
import 'package:epic_wallet/src/last_session.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/relay_directory.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/support_clean.dart';
import 'package:epic_wallet/src/support_report.dart';
import 'package:epic_wallet/src/ui/feedback_screen.dart';
import 'package:epic_wallet/src/ui/help_screen.dart';
import 'package:epic_wallet/src/ui/home_screen.dart' show onionNoticeTag;
import 'package:epic_wallet/src/ui/notices.dart' show noticeKey, noticeProvider;
import 'package:epic_wallet/src/ui/settings_history.dart';
import 'support/fake_history_files.dart';
import 'package:epic_wallet/src/ui/settings_screen.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pin_pad.dart';
import 'support/settings_modes.dart' show useNetworkModeFile;
import 'support/tips.dart';

final _l = englishStrings;

const _pin = '123456';
const _phrase =
    'abandon ability able about above absent absorb abstract absurd abuse '
    'access accident';
const _address =
    'esWn9r2zQj5eKkVh3sT4YpX7cBdF8gHmNaLuRvS6tE1iPo2wZxC9@box.epic.invalid';

const _details = FeedbackDetails(
  appVersion: '1.1.2 (12)',
  platform: 'android 14',
  network: 'Mainnet',
  node: 'node.lab.invalid',
  relay: 'box.epic.invalid',
  sync: 'Up to date at height 3600000, epicbox connected',
);

class _KeptSession implements LastSessionSource {
  _KeptSession(this.kept);

  final LastSessionLog kept;
  int offers = 0;

  @override
  bool get due => offers == 0;

  @override
  void offered() => offers++;

  @override
  Future<LastSessionLog?> read() async => kept;

  @override
  void clean() {}
}

class _NoRelays implements RelayDirectory {
  @override
  Future<List<RelayStatus>> relays(String chain) async => const [];
}

class _NoPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
}

class _Harness {
  final store = MemorySecretStore()
    ..values['wallet.mainnet.pinSealed'] = fakeSealedPassword(_pin);
  final session = FakeWalletSession();
  late final service = FakeWalletService(
    existingWallets: {'/fake/wallets/mainnet'},
    session: session,
  );
  final outlet = FakeFeedbackOutlet();
  MemoryLogSink log = MemoryLogSink();

  /// LEPIC's log ring; null is none, as in a test run, and the log's tail goes instead.
  List<LogRingFile>? ring;
  Uri? url;

  /// The kept last session, when the test has one.
  LastSessionSource? lastSession;
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          walletServiceProvider.overrideWithValue(service),
          walletDirProvider.overrideWithValue(
            (chain) async => '/fake/wallets/${chain.name}',
          ),
          secretStoreProvider.overrideWithValue(store),
          biometricStoreProvider.overrideWithValue(
            MemoryBiometricStore(available: false),
          ),
          updatePlatformProvider.overrideWithValue(null),
          relayDirectoryProvider.overrideWithValue(_NoRelays()),
          slateFilesProvider.overrideWithValue(FakeSlateFiles()),
          historyFilesProvider.overrideWithValue(FakeHistoryFiles()),
          priceSourceProvider.overrideWithValue(_NoPrice()),
          clockProvider.overrideWithValue(() => DateTime(2026, 10, 1, 9, 5)),
          feedbackOutletProvider.overrideWithValue(outlet),
          feedbackLogProvider.overrideWithValue(log),
          feedbackRingProvider.overrideWithValue(() async => ring),
          lastSessionProvider.overrideWithValue(lastSession),
          feedbackUrlProvider.overrideWithValue(url),
          feedbackPlatformProvider.overrideWithValue('android 14'),
          feedbackCleanContextProvider.overrideWithValue(const CleanContext()),
        ],
        child: const WalletApp(),
      ),
    );
    await tester.pumpAndSettle();
    container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await typePin(tester, _pin);
    await tester.pumpAndSettle();
    expect(container.read(sessionProvider), isNotNull);
    // The Tor address toast floats over the top and takes the touches there.
    container.read(noticeProvider.notifier).dismissTag(onionNoticeTag);
    await tester.pumpAndSettle();
  }

  /// Settings, then Help & feedback, then Send feedback.
  Future<void> openFeedback(WidgetTester tester) async {
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    // A floating notice from the unlock would sit over taps by position.
    container.read(noticeProvider.notifier).clear();
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(settingsHelpKey));
    await tap(tester, find.byKey(helpFeedbackKey));
    expect(find.text(_l.feedbackAttachLogs), findsOneWidget);
  }
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    // Lazy lists build only what is on screen.
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
  }
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> enter(WidgetTester tester, String label, String text) async {
  await tester.enterText(find.widgetWithText(TextField, label), text);
  await tester.pumpAndSettle();
}

/// The text of the preview screen, line by line as it shows them.
/// A report's log files: every file but the facts.
List<SupportFile> _logs(SupportReport report) => [
  for (final f in report.files)
    if (f.name != supportFactsFile) f,
];

String previewText(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(of: find.byType(ListView), matching: find.byType(Text)),
    )
    .map((t) => t.data)
    .join('\n');

void main() {
  previewLargeLog();
  group('report', () {
    test('states the facts, redacts the message and attaches the log', () {
      final report = buildFeedbackReport(
        message: 'Restore failed with $_phrase and PIN 123456, paid $_address',
        details: _details,
        log: 'INFO dart.unlock: PIN 654321\nWARN x: sent to $_address\n',
        at: DateTime.utc(2026, 10, 1, 8, 5),
      ).text;
      expect(report, contains('Created: 2026-10-01T08:05:00.000Z'));
      expect(
        report,
        contains(
          'Restore failed with [recovery phrase removed] and PIN [redacted], paid esWn9r…ZxC9@box.epic.invalid',
        ),
      );
      expect(report, isNot(contains('Contact:')));
      expect(report, contains('version: 1.1.2 (12)'));
      expect(report, contains('ui: phone'));
      expect(report, contains('platform: android 14'));
      expect(report, isNot(contains('network:')), reason: 'mainnet is never named');
      expect(report, contains('node: node.lab.invalid'));
      expect(report, contains('epicbox: box.epic.invalid'));
      expect(report, contains('sync: Up to date at height 3600000'));
      expect(report, contains('core: $coreVersion (${coreCommit.substring(0, 12)})'));
      expect(report, contains('binding: ${bindingCommit.substring(0, 12)}'));
      expect(report, contains('== app/wfe.log =='));
      expect(report, isNot(contains('== $supportFactsFile ==')), reason: 'the head has the facts');
      expect(report, contains('INFO dart.unlock: PIN [redacted]'));
      expect(report, contains('WARN x: sent to esWn9r…ZxC9@box.epic.invalid'));
      for (final secret in ['abandon', '123456', '654321', 'esWn9r2zQj5']) {
        expect(report, isNot(contains(secret)), reason: secret);
      }
    });

    // The owner's decision of 2026-12-04: the facts go as the first file too, so a tool that shows
    // only some of the head still has them all, the relay and the listener's state in clear.
    test('carries the facts as its first file, hosts and the listener in clear', () {
      final report = buildFeedbackReport(
        message: 'Payments do not arrive',
        details: const FeedbackDetails(
          appVersion: '1.1.2 (12)',
          platform: 'android 14',
          network: 'Mainnet',
          node: 'my-node.example.net',
          relay: 'my-relay.example.net:3420',
          sync: 'Up to date',
          listener: 'my-relay.example.net:3420, reconnecting: connection reset by peer',
        ),
        log: 'INFO app: epicbox subscribed at my-relay.example.net:3420\n',
        at: DateTime.utc(2026, 12, 4),
      );
      final facts = report.files.first;
      expect(facts.name, supportFactsFile);
      expect(facts.text, contains('node: my-node.example.net'));
      expect(facts.text, contains('epicbox: my-relay.example.net:3420'));
      expect(facts.text, contains('listener: my-relay.example.net:3420, reconnecting: connection reset by peer'));
      expect(facts.text, contains('core: $coreVersion'));
      expect(report.app['listener'], 'my-relay.example.net:3420, reconnecting: connection reset by peer');
      expect(_logs(report).single.text, contains('epicbox subscribed at my-relay.example.net:3420'));
    });

    test('lists the payments not yet in a block: status, flags and posts, no amount or address', () {
      final txs = [
        fakeTx(
          id: 6,
          slateId: 'refused-slate',
          kind: TxKind.sent,
          status: TxStatus.awaitingConfirmation,
          createdAtUnix: 1790000000,
          amountDebited: BigInt.from(150000000),
          counterparty: _address,
          repostable: true,
          cancellable: true,
          nodePost: (attempts: 2, last: NodePostResult.refused, answer: NodePostAnswer.refused, reason: 'Transaction pool full', lastAtUnix: 1790000600, nextHeight: 2500120, accepted: false),
        ),
        fakeTx(
          id: 7,
          kind: TxKind.received,
          status: TxStatus.awaitingConfirmation,
          createdAtUnix: 1790000000,
          amountCredited: BigInt.from(250000000),
          senderReportedPostedAtUnix: 1790000300,
          cancellable: true,
        ),
        fakeTx(id: 8, kind: TxKind.sent, status: TxStatus.confirmed, createdAtUnix: 1790000000, blockHeight: BigInt.from(2500100)),
      ];
      final payments = openPaymentFacts(txs);
      expect(payments, [
        '#6 sent awaitingConfirmation [cancellable, not posted] node: 2 posts, last refused 2026-09-21T14:23:20.000Z (Transaction pool full), next at 2500120',
        '#7 received awaitingConfirmation [cancellable, sender says posted]',
      ]);
      final report = buildFeedbackReport(
        message: 'A payment hangs',
        details: FeedbackDetails(
          appVersion: '1.1.2 (12)',
          platform: 'android 14',
          network: 'Mainnet',
          node: 'node.lab.invalid',
          relay: 'box.epic.invalid',
          sync: 'Up to date',
          payments: payments,
        ),
        at: DateTime.utc(2026, 12, 4),
      );
      expect(report.app['open payments'], '2');
      expect(report.files.singleWhere((f) => f.name == 'app/payments.txt').text, payments.join('\n'));
      for (final secret in ['refused-slate', '1.5', '2.5', '150000000', 'esWn9r']) {
        expect(report.text, isNot(contains(secret)), reason: secret);
      }
      final none = buildFeedbackReport(message: 'x', details: _details, at: DateTime.utc(2026, 12, 4));
      expect(none.files.where((f) => f.name == 'app/payments.txt'), isEmpty);
      expect(none.app.containsKey('open payments'), isFalse);
    });

    test('never carries what the wallet learned about another wallet\'s key', () {
      const row = 'INFO trust: peer_compat $_address last_marked_at=2026-10-02T10:00:00Z claimed=0x3 works=1';
      for (final full in [false, true]) {
        final report = buildFeedbackReport(
          message: 'Anna cannot pay me',
          details: _details,
          log: '$row\nINFO trust: last_unmarked_at=2026-10-03T10:00:00Z\n',
          at: DateTime.utc(2026, 10, 1, 8, 5),
          fullDetails: full,
        ).text;
        expect(report, contains('peer_compat [redacted]'), reason: 'full $full');
        for (final secret in ['esWn9r', '2026-10-02', '2026-10-03', '0x3', 'works=1']) {
          expect(report, isNot(contains(secret)), reason: '$secret full $full');
        }
      }
    });

    test('names a private node in clear, in the facts and the log', () {
      final report = buildFeedbackReport(
        message: 'Sync stuck',
        details: const FeedbackDetails(
          appVersion: '0.1.0',
          platform: 'android 14',
          network: 'Mainnet',
          node: '192.168.1.24',
          relay: 'box.epic.invalid',
          sync: 'Syncing',
        ),
        log: 'WARN node: http://192.168.1.24:3413 timed out\n',
        at: DateTime.utc(2026),
      );
      expect(report.app['node'], '192.168.1.24');
      expect(_logs(report).single.text, contains('http://192.168.1.24:3413 timed out'));
    });

    test('says when no log is attached and no email was given', () {
      final report = buildFeedbackReport(
        message: 'Nice app',
        details: _details,
        at: DateTime.utc(2026, 10, 1),
      ).text;
      expect(report, isNot(contains('Contact:')));
      expect(report, contains('Logs: none attached'));
    });

    test('attaches the log ring as it is, oldest file first, in place of the log', () {
      // The ring was redacted at the source: nothing of it is cleaned again or left out.
      const older = '2026-10-01T08:00:00.000Z INFO dart: unlock tag=unlock\n';
      const newer = '2026-10-01T08:05:00.000Z WARN lepic_wallet::send: slate posted relay=box.epic.invalid\n';
      final report = buildFeedbackReport(
        message: 'm',
        details: _details,
        ring: [(name: 'lepic.1.log', text: older), (name: 'lepic.0.log', text: newer)],
        log: 'INFO dart.unlock: from wfe.log\n',
        at: DateTime.utc(2026),
        fullDetails: true,
      );
      expect([for (final f in report.files) f.name], [supportFactsFile, 'app/lepic.1.log', 'app/lepic.0.log']);
      expect([for (final f in _logs(report)) f.text], [older, newer]);
      expect(report.files.every((f) => !f.cut), isTrue);
      expect(report.text, isNot(contains('from wfe.log')));
      expect(report.app, isNot(contains('log details')), reason: 'the ring never holds full details');
    });

    test('attaches no log when the ring holds no file', () {
      final report = buildFeedbackReport(message: 'm', details: _details, ring: const [], at: DateTime.utc(2026));
      expect([for (final f in report.files) f.name], [supportFactsFile]);
      expect(report.text, contains('Logs: none attached'));
    });

    test('caps the log at 256 KB, keeping the newest whole lines', () {
      final log = StringBuffer();
      for (var i = 0; log.length < 400 * 1024; i++) {
        log.writeln('line ${i.toString().padLeft(6, '0')} ${'lorem ' * 9}');
      }
      final text = log.toString();
      final file = buildFeedbackReport(
        message: 'm',
        details: _details,
        log: text,
        at: DateTime.utc(2026),
      ).files.last;
      expect(file.cut, isTrue);
      final tail = file.text.substring(file.text.indexOf('\n') + 1);
      expect(tail.length, lessThanOrEqualTo(feedbackLogBytes));
      expect(tail.startsWith('line '), isTrue);
      expect(text.endsWith(tail), isTrue);
    });

    test('sends to the support intake unless the build says otherwise', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(
        container.read(feedbackUrlProvider),
        Uri.parse('https://support.lab.invalid/v1/report'),
      );
    });

    test('takes https feedback URLs, and http only to this machine', () {
      expect(parseFeedbackUrl('https://feedback.example.com/in'), isNotNull);
      expect(parseFeedbackUrl('http://127.0.0.1:8765/'), isNotNull);
      expect(parseFeedbackUrl('http://10.0.2.2:8765/'), isNotNull);
      expect(parseFeedbackUrl('http://feedback.example.com/in'), isNull);
      expect(parseFeedbackUrl(''), isNull);
      expect(parseFeedbackUrl('ftp://x'), isNull);
    });

    test('seals and posts the report as the GUI does, and reports a refusal', () {
      // flutter_test answers every HttpClient with 400; this test needs a real one.
      return HttpOverrides.runWithHttpOverrides(_postsToLoopback, _RealHttp());
    });

    test('names files by the minute', () {
      expect(
        feedbackFileName(DateTime(2026, 10, 1, 9, 5)),
        'epic-wallet-feedback-20261001-0905.txt',
      );
    });
  });

  group('feedback screen', () {
    testWidgets('previews exactly what is shared, with the log redacted', (
      tester,
    ) async {
      final h = _Harness();
      h.log.write(LogLevel.info, 'unlock', 'PIN 123456 accepted');
      h.log.write(LogLevel.warn, 'send', 'to $_address');
      await h.pump(tester);
      await h.openFeedback(tester);
      // Without a feedback server there is no Send, only share or save.
      expect(find.widgetWithText(FilledButton, _l.feedbackSend), findsNothing);

      await enter(tester, _l.feedbackMessageLabel, 'My phrase $_phrase does not work');
      await tap(tester, find.text('What is sent'));
      final preview = previewText(tester);
      expect(preview, contains('[recovery phrase removed] does not work'));
      expect(preview, isNot(contains('network:')));
      expect(preview, contains('node: node.lab.invalid'));
      expect(preview, contains('epicbox: box.epic.invalid'));
      expect(preview, contains('platform: android 14'));
      expect(preview, contains('dart.unlock: PIN [redacted] accepted'));
      expect(preview, contains('to esWn9r…ZxC9@box.epic.invalid'));
      for (final secret in ['abandon', '123456', 'esWn9r2zQj5']) {
        expect(preview, isNot(contains(secret)), reason: secret);
      }
      await pageBack(tester);
      await tester.pumpAndSettle();

      await tap(tester, find.text('Share or save'));
      await tap(tester, find.text('Share'));
      expect(h.outlet.shared, hasLength(1));
      final shared = h.outlet.shared.single;
      expect(shared.name, 'epic-wallet-feedback-20261001-0905.txt');
      // The shared file is the previewed text, line for line.
      expect(shared.report.trimRight(), preview.trimRight());
      expect(find.text(_l.feedbackThanks), findsOneWidget);
      expect(find.text(_l.feedbackAttachLogs), findsNothing);
    });

    testWidgets(
      'asks for a message and can leave logs out',
      (tester) async {
        final h = _Harness();
        h.log.write(LogLevel.info, 'app', 'start');
        await h.pump(tester);
        await h.openFeedback(tester);
        await tap(tester, find.text(_l.feedbackShareOrSave));
        expect(
          find.text(_l.feedbackMessageMissing),
          findsOneWidget,
        );
        expect(h.outlet.shared, isEmpty);

        await enter(tester, _l.feedbackMessageLabel, 'The balance looks wrong');
        await tap(tester, find.text(_l.feedbackAttachLogs));
        await tap(tester, find.text(_l.feedbackShareOrSave));
        await tap(tester, find.text('Save to device'));
        final saved = h.outlet.saved.single.report;
        expect(saved, isNot(contains('Contact:')));
        expect(saved, contains('Logs: none attached'));
        expect(saved, isNot(contains('dart.app: start')));
        expect(
          find.text('Saved epic-wallet-feedback-20261001-0905.txt'),
          findsOneWidget,
        );
      },
    );

    testWidgets('sends to the feedback server when the build names one', (
      tester,
    ) async {
      final h = _Harness()..url = Uri.parse('https://feedback.example.com/in');
      await h.pump(tester);
      await h.openFeedback(tester);
      await enter(tester, _l.feedbackMessageLabel, 'Please add dark mode');

      h.outlet.postError = FeedbackSendError(
        (l) => l.feedbackServerAnswered(503),
      );
      await tap(tester, find.widgetWithText(FilledButton, _l.feedbackSend));
      // The note closes the list, below the form and the backup banner.
      await tester.scrollUntilVisible(find.text('The feedback server answered 503.'), 100, scrollable: find.byType(Scrollable).first);
      expect(find.text('The feedback server answered 503.'), findsOneWidget);

      h.outlet.postError = null;
      await tap(tester, find.widgetWithText(FilledButton, _l.feedbackSend));
      final post = h.outlet.posted.single;
      expect(post.url.host, 'feedback.example.com');
      expect(post.report.description, 'Please add dark mode');
      expect(post.report.app['sync'], isNotEmpty);
      expect(find.text(_l.feedbackSent), findsOneWidget);
    });

    testWidgets('sends the log ring rather than the log where there is one', (tester) async {
      const line = '2026-10-01T08:05:00.000Z INFO dart: unlock tag=unlock\n';
      final h = _Harness()
        ..url = Uri.parse('https://feedback.example.com/in')
        ..ring = [(name: 'lepic.0.log', text: line)];
      await h.pump(tester);
      h.log.write(LogLevel.info, 'app', 'only in wfe.log');
      await h.openFeedback(tester);
      await enter(tester, _l.feedbackMessageLabel, 'Sync stuck');
      await tap(tester, find.widgetWithText(FilledButton, _l.feedbackSend));
      final files = _logs(h.outlet.posted.single.report);
      expect([for (final f in files) f.name], ['app/lepic.0.log']);
      expect(files.single.text, line);
    });

    testWidgets('a frozen last session: one notice after unlock, its Send sends that log and trace', (tester) async {
      const ringLine = '2026-10-31T21:00:00.000Z INFO dart: unlock tag=unlock\n';
      final kept = _KeptSession(
        const LastSessionLog(
          end: LastSessionEnd.froze,
          cause: 'anr',
          version: '26.10.26',
          ring: [(name: 'lepic.0.log', text: ringLine)],
          trace: 'Input dispatching timed out\nto $_address\n"main" prio=5 tid=1 Blocked\n',
        ),
      );
      final h = _Harness()
        ..url = Uri.parse('https://feedback.example.com/in')
        ..lastSession = kept;
      // Home shows no notices while the wallet is empty.
      h.session.summaryValue = WalletSummary(
        lastConfirmedHeight: BigInt.from(10),
        minimumConfirmations: BigInt.one,
        total: BigInt.from(100000000),
        spendable: BigInt.from(100000000),
        awaitingConfirmation: BigInt.zero,
        awaitingFinalization: BigInt.zero,
        immature: BigInt.zero,
        locked: BigInt.zero,
        validatedWithNode: true,
      );
      await h.pump(tester);
      expect(kept.offers, 1);
      final notice = find.byKey(noticeKey);
      expect(find.descendant(of: notice, matching: find.text(_l.deskLastSessionFroze)), findsOneWidget);
      await tap(tester, find.descendant(of: notice, matching: find.text(_l.feedbackSend)));
      // The report form, its message started, the last session's log said.
      expect(find.text(_l.deskLastSessionReportFroze), findsOneWidget);
      expect(find.textContaining(_l.deskLastSessionAttached), findsOneWidget);
      await tap(tester, find.widgetWithText(FilledButton, _l.feedbackSend));
      final report = h.outlet.posted.single.report;
      expect(report.description, 'The app stopped responding.');
      expect(report.app['last session'], 'anr');
      expect(report.app['last session version'], '26.10.26');
      expect([for (final f in _logs(report)) f.name], ['app/last-session/lepic.0.log', 'app/last-session/trace.txt']);
      expect(_logs(report).first.text, ringLine);
      final trace = report.files.last.text;
      expect(trace, contains('"main" prio=5'));
      // Cleaned like the log: no address.
      expect(trace, isNot(contains(_address)));
      // Once: no second notice for the same end.
      expect(kept.offers, 1);
    });

    testWidgets('a frozen last session waits while the wallet is empty', (tester) async {
      final kept = _KeptSession(const LastSessionLog(end: LastSessionEnd.froze, cause: 'anr', version: '26.10.26', ring: []));
      final h = _Harness()..lastSession = kept;
      await h.pump(tester);
      expect(kept.offers, 0);
      expect(find.text(_l.deskLastSessionFroze), findsNothing);
    });

    testWidgets('Node only: Send waits with the reason, sharing the report does not', (
      tester,
    ) async {
      final h = _Harness()..url = Uri.parse('https://feedback.example.com/in');
      useNetworkModeFile(NetworkMode.nodeOnly);
      await h.pump(tester);
      await h.openFeedback(tester);
      await enter(tester, _l.feedbackMessageLabel, 'Please add dark mode');
      await tester.scrollUntilVisible(find.text('Off in Node only. Save the report as a file instead.'), 100, scrollable: find.byType(Scrollable).first);
      expect(find.text('Off in Node only. Save the report as a file instead.'), findsOneWidget);
      final send = find.widgetWithText(FilledButton, _l.feedbackSend);
      await tester.ensureVisible(send);
      expect(tester.widget<FilledButton>(send).onPressed, isNull);
      // Saving or sharing the report needs no network.
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Share or save'),
            )
            .onPressed,
        isNotNull,
      );
      expect(h.outlet.posted, isEmpty);
    });

    testWidgets('help links to it', (tester) async {
      final h = _Harness();
      await h.pump(tester);
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => const HelpScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(helpFeedbackKey));
      expect(find.byType(FeedbackScreen), findsOneWidget);
    });
  });
}

class _RealHttp extends HttpOverrides {}

Future<void> _postsToLoopback() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  final received = <({String? type, String body})>[];
  var status = HttpStatus.ok;
  server.listen((request) async {
    received.add((
      type: request.headers.contentType?.mimeType,
      body: await utf8.decodeStream(request),
    ));
    request.response.statusCode = status;
    request.response.write('{"ok":true,"id":"ab12cd34"}');
    await request.response.close();
  });
  final url = Uri.parse('http://127.0.0.1:${server.port}/v1/report');
  const outlet = PlatformFeedbackOutlet();
  final report = buildFeedbackReport(
    message: 'Café report',
    details: _details,
    at: DateTime.utc(2026),
  );
  expect(await outlet.post(url, report), 'ab12cd34');
  expect(received.single.type, 'application/json');
  final body = jsonDecode(received.single.body) as Map<String, dynamic>;
  // The intake takes exactly these keys.
  expect(body.keys.toList()..sort(), ['app', 'bundle', 'v']);
  expect(body['v'], 2);
  expect(body['app'], 'wfe-1.1.2');
  final bundle = base64.decode(body['bundle'] as String);
  expect(ascii.decode(bundle.sublist(0, 8)), 'EPICSUP1');
  expect(
    bundle.sublist(8, 16).map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
    supportKeyId,
  );
  // Sealed: the message is not readable on the wire.
  expect(received.single.body, isNot(contains('Caf')));

  status = HttpStatus.serviceUnavailable;
  await expectLater(
    outlet.post(url, report),
    throwsA(
      isA<FeedbackSendError>().having(
        (e) => e.message,
        'message',
        'The feedback server answered 503.',
      ),
    ),
  );
}

// The preview must open with the whole 256 KB log, at once, and show its first and last
// lines; it never silently fails (the web had no dart:io Platform, and a throw inside the
// report build left nothing on screen).
void previewLargeLog() {
  group('feedback preview, large log', () {
    testWidgets('opens with a 256 KB log and shows its last line', (tester) async {
      final h = _Harness();
      h.log = MemoryLogSink(capacity: 100000);
      var bytes = 0;
      var i = 0;
      while (bytes < 300 * 1024) {
        final body = 'line $i tip height ${2500000 + i} from node.lab.invalid, '
            'send to $_address, slate ${'ab' * 32} posted, balance spendable=${i * 7}';
        h.log.write(LogLevel.values[i % 3], 'dart.t${i % 5}', body);
        bytes += body.length + 40;
        i++;
      }
      await h.pump(tester);
      await h.openFeedback(tester);
      await enter(tester, _l.feedbackMessageLabel, 'The preview with a big log');
      // No wall-clock bound: under a loaded machine it says nothing about the screen.
      await tap(tester, find.text('What is sent'));
      expect(find.byKey(feedbackPreviewListKey), findsOneWidget, reason: 'the preview opened');
      expect(find.textContaining('The preview with a big log'), findsOneWidget);
      expect(find.textContaining('== app/wfe.log =='), findsOneWidget);
      final list = tester.widget<ListView>(find.byKey(feedbackPreviewListKey));
      final count = list.childrenDelegate.estimatedChildCount!;
      expect(count, greaterThan(500), reason: 'one row per line of the 256 KB tail');
      // The end of the log is reachable and is the newest line.
      final scroll = tester.state<ScrollableState>(
        find.descendant(of: find.byKey(feedbackPreviewListKey), matching: find.byType(Scrollable)),
      );
      // The extent is an estimate until the rows are built, so the jump repeats until it
      // lands on the end (as a reader's scrolling does).
      for (var j = 0; j < 100; j++) {
        scroll.position.jumpTo(scroll.position.maxScrollExtent);
        await tester.pumpAndSettle();
        if (scroll.position.pixels >= scroll.position.maxScrollExtent - 0.5) break;
      }
      expect(find.textContaining('line ${i - 1} tip height'), findsOneWidget);
      expect(find.textContaining('esWn9r…ZxC9@box.epic.invalid'), findsWidgets);
      expect(find.textContaining('esWn9r2zQj5'), findsNothing);
    });

    testWidgets('a report that cannot be built shows the error under the button', (tester) async {
      final h = _Harness();
      h.log = _ThrowingLog();
      await h.pump(tester);
      await h.openFeedback(tester);
      await enter(tester, _l.feedbackMessageLabel, 'hello');
      await tap(tester, find.text('What is sent'));
      // The log tail failure is caught and written into the report, so the preview opens.
      expect(find.byKey(feedbackPreviewListKey), findsOneWidget);
      expect(find.textContaining('The log could not be read'), findsOneWidget);
    });
  });
}

class _ThrowingLog extends MemoryLogSink {
  @override
  Future<String> tail(int maxBytes) async => throw StateError('no log here');
}
