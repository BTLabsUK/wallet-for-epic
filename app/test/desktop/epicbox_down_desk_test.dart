// SPDX-License-Identifier: Apache-2.0
// The wallet's Epicbox server does not answer, or this network blocks it, while the others are
// healthy: Overview, Send, Receive, Issue invoice and Settings say it, no button names a server,
// and the link opens Legacy Epicbox servers (Settings has the list on the page). Overview's
// notice keeps quiet where it has nothing to say.
import 'package:epic_wallet/src/advanced.dart' show AdvancedFeature, AdvancedPrefs, NetworkMode;
import 'package:epic_wallet/src/connection_grace.dart';
import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/app/routes.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/models.dart';
import 'package:epic_wallet/src/desktop/data/state.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart' show EButton;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/ui/notices.dart' show NoticeCard;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'advanced_on.dart';

final _l = englishStrings;

class _Wallet extends MockDeskWallet {
  _Wallet({required this.blocked}) : super(delay: Duration.zero) {
    epicboxBlocked = blocked;
  }

  final bool blocked;
  final List<String> used = [];

  /// What a test changes while the app runs.
  ServiceHealth health = ServiceHealth.down;
  bool torStarting = false;
  bool empty = false;

  @override
  Future<Balance> balance() async =>
      empty ? const Balance(spendable: 0, awaitingConfirmation: 0, locked: 0, awaitingFinalization: 0) : await super.balance();

  @override
  Future<ServiceStatus> status() async {
    final s = await super.status();
    if (blocked) return s;
    return ServiceStatus(
      node: s.node,
      nodeHealth: s.nodeHealth,
      nodeHeight: s.nodeHeight,
      epicbox: s.epicbox,
      epicboxHealth: health,
      httpListener: s.httpListener,
      tor: torStarting ? ServiceHealth.checking : s.tor,
      torCanSend: !torStarting && s.torCanSend,
      lastUpdate: s.lastUpdate,
    );
  }

  @override
  Future<void> useEpicbox(String domain) {
    used.add(domain);
    return super.useEpicbox(domain);
  }
}

void main() {
  for (final blocked in [false, true]) {
    /// Receive and Settings lead with the state's word.
    String sentence(DeskRoute route) => blocked
        ? 'This network blocks box.epic.invalid.'
        : route == DeskRoute.receive || route == DeskRoute.settingsReceiving
        ? 'Not answering · box.epic.invalid. The wallet keeps trying.'
        : 'box.epic.invalid is not answering. The wallet keeps trying.';
    for (final route in [DeskRoute.overview, DeskRoute.send, DeskRoute.receive, DeskRoute.invoiceIssue, DeskRoute.settingsReceiving]) {
      testWidgets('${route.name}, ${blocked ? 'blocked' : 'down'}', (tester) async {
        tester.view.physicalSize = const Size(1280, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final wallet = _Wallet(blocked: blocked);
        final container = ProviderContainer(
          overrides: [deskApiProvider.overrideWithValue(wallet), connectionGraceLengthProvider.overrideWithValue(Duration.zero)],
          retry: (_, _) => null,
        );
        await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
        await tester.runAsync(() => advancedOn(container, only: {AdvancedFeature.invoices}));
        Future<void> settle() async {
          for (var i = 0; i < 12; i++) {
            await tester.pump(const Duration(milliseconds: 250));
          }
        }

        container.read(deskNavProvider.notifier).reset(route);
        await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const DeskApp()));
        await settle();
        if (route == DeskRoute.send) {
          await tester.enterText(find.byType(EditableText).first, 'esYQPAVQzBWPPTTEbsfpaSpXEwHYEW1xFEhNkhQA7sPTfZcSkMDB@box.example');
          await settle();
        }
        expect(find.textContaining(sentence(route), findRichText: true), findsWidgets);
        for (final b in tester.widgetList<EButton>(find.byType(EButton))) {
          expect(b.label, isNot(contains('.invalid')));
        }
        if (route != DeskRoute.settingsReceiving) {
          // The Overview's notice has its own buttons.
          final link = route == DeskRoute.overview
              ? find.descendant(of: find.byType(NoticeCard), matching: find.text(_l.serverEpicboxTitle))
              : find.widgetWithText(EButton, _l.serverEpicboxTitle);
          if (route == DeskRoute.overview) {
            expect(find.descendant(of: find.byType(NoticeCard), matching: find.textContaining('Switch to')), findsNothing);
          }
          await tester.tap(link);
          await settle();
          expect(container.read(deskNavProvider).route, DeskRoute.settingsReceiving);
        }
        expect(wallet.used, isEmpty);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        container.dispose();
        await tester.pump(const Duration(seconds: 2));
      });
    }
  }

  testWidgets("Overview's notice: after the grace, until the server is back; none at balance 0, in "
      'Offline or while Epicbox waits for Tor', (tester) async {
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final wallet = _Wallet(blocked: false);
    final container = ProviderContainer(
      overrides: [
        deskApiProvider.overrideWithValue(wallet),
        connectionGraceLengthProvider.overrideWithValue(const Duration(seconds: 30)),
      ],
      retry: (_, _) => null,
    );
    final notice = find.descendant(
      of: find.byType(NoticeCard),
      matching: find.textContaining('box.epic.invalid is not answering', findRichText: true),
    );
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
    }

    /// The wallet as [change] leaves it, read again.
    Future<void> now(Future<void> Function() change) async {
      await tester.runAsync(() async {
        await change();
        await container.read(deskProvider.notifier).refresh();
      });
      await settle();
    }

    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    final settings = container.read(deskProvider).settings;
    container.read(deskNavProvider.notifier).reset(DeskRoute.overview);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const DeskApp()));
    await settle();
    expect(notice, findsNothing);
    await tester.pump(const Duration(seconds: 30));
    await settle();
    expect(notice, findsOneWidget);

    await now(() async => wallet.health = ServiceHealth.ok);
    expect(notice, findsNothing);

    // Each quiet state, with the notice up before it.
    for (final (name, on, off) in [
      ('balance 0', () async => wallet.empty = true, () async => wallet.empty = false),
      (
        'Offline',
        () => wallet.saveSettings(settings.copyWith(advanced: const AdvancedPrefs(networkMode: NetworkMode.killSwitch))),
        () => wallet.saveSettings(settings),
      ),
      (
        'waiting for Tor',
        () async {
          wallet.torStarting = true;
          await wallet.setTor(true);
        },
        () async {
          wallet.torStarting = false;
          await wallet.setTor(false);
        },
      ),
    ]) {
      wallet.health = ServiceHealth.down;
      await now(off);
      expect(notice, findsOneWidget, reason: 'before $name');
      await now(on);
      expect(container.read(deskProvider).status?.epicboxHealth, ServiceHealth.down, reason: name);
      expect(notice, findsNothing, reason: name);
      await now(off);
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 2));
  });
}
