// SPDX-License-Identifier: Apache-2.0
// Item 11: the Epicbox switch offer waits for the connection grace after start and resume,
// shows only while the shell is the screen on top, and is compact (a title, one line, Switch,
// and the close button for Not now).
import 'package:epic_wallet/src/connection_grace.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/relay_switch.dart';
import 'package:epic_wallet/src/relay_switch_providers.dart';
import 'package:epic_wallet/src/network.dart' show EpicboxRelay;
import 'package:epic_wallet/src/ui/common.dart' show SlotScaffold;
import 'package:epic_wallet/src/ui/relay_down.dart';
import 'package:epic_wallet/src/ui/notices.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final AppLocalizations _l = lookupAppLocalizations(const Locale('en'));

const _to = 'epicbox.example.net';

class _Offer extends RelaySwitchNotifier {
  @override
  RelaySwitchOffer? build() => null;

  void show() => state = RelaySwitchOffer(
    from: EpicboxRelay(host: 'epicbox.example.org'),
    to: EpicboxRelay(host: _to),
    name: _to,
  );

  int waited = 0;

  @override
  void keepWaiting() {
    waited++;
    state = null;
  }
}

Future<ProviderContainer> _pump(WidgetTester tester, {required bool grace}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        relaySwitchProvider.overrideWith(_Offer.new),
        connectionGraceLengthProvider.overrideWithValue(grace ? const Duration(seconds: 20) : Duration.zero),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SlotScaffold(
          appBar: AppBar(actions: const [RelayDownNotices()]),
          body: const SizedBox.expand(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(RelayDownNotices)));
}

Finder get _title => find.text(_l.statusRelayDownTitle);

void main() {
  testWidgets('no offer during the grace; it shows once the grace is over', (tester) async {
    final c = await _pump(tester, grace: true);
    (c.read(relaySwitchProvider.notifier) as _Offer).show();
    await tester.pumpAndSettle();
    expect(_title, findsNothing);
    expect(c.read(noticeProvider).latest, isNull);
    expect(c.read(connectionGraceProvider), isTrue);
    c.read(connectionGraceProvider.notifier).end();
    await tester.pumpAndSettle();
    expect(_title, findsOneWidget);
  });

  testWidgets('compact: title, one line, Switch, no Not now; closed, it waits', (tester) async {
    final c = await _pump(tester, grace: false);
    final offer = c.read(relaySwitchProvider.notifier) as _Offer;
    offer.show();
    await tester.pumpAndSettle();
    expect(_title, findsOneWidget);
    expect(find.text(_l.statusRelayDownShort(_to)), findsOneWidget);
    expect(find.descendant(of: find.byKey(noticeKey), matching: find.text(_l.statusSwitch)), findsOneWidget);
    expect(find.text(_l.pairNotNow), findsNothing);
    // Closing the card is Not now.
    await tester.tap(find.byKey(noticeCloseKey));
    await tester.pumpAndSettle();
    expect(offer.waited, 1);
  });

  testWidgets('not over another screen: a screen pushed over the shell takes it away', (tester) async {
    final c = await _pump(tester, grace: false);
    (c.read(relaySwitchProvider.notifier) as _Offer).show();
    await tester.pumpAndSettle();
    expect(c.read(noticeProvider).latest?.tag, relayOfferNoticeTag);
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.push(MaterialPageRoute<void>(builder: (_) => const SlotScaffold(body: Text('details'))));
    await tester.pumpAndSettle();
    expect(find.text('details'), findsOneWidget);
    expect(c.read(noticeProvider).latest, isNull);
    expect(_title, findsNothing);
    // Back on the shell: the offer, still standing, shows again.
    nav.pop();
    await tester.pumpAndSettle();
    expect(_title, findsOneWidget);
  });
}
