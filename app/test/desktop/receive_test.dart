// SPDX-License-Identifier: Apache-2.0
// Receive: no QR code on open in any state, the Epicbox reveal keeps the hero's size,
// the compact reveal opens and closes in the same time, panels grow with their switch, and
// the page carries none of the banned words.
import 'package:epic_wallet/src/tor_build.dart';
import 'package:epic_wallet/src/desktop/app/tour.dart' show TourTarget;
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/epic1/link_card.dart' show Epic1ReceivePanel;
import 'package:epic_wallet/src/desktop/screens/transfer/receive_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'advanced_on.dart';

final _l = englishStrings;

const _args = [
  ReceiveArgs(),
  ReceiveArgs(epicbox: RxEpicbox.off),
  ReceiveArgs(http: RxHttp.on, tor: RxTor.on),
  ReceiveArgs(http: RxHttp.starting, tor: RxTor.connecting),
  ReceiveArgs(epicbox: RxEpicbox.down, http: RxHttp.failed, tor: RxTor.failed),
];

Future<ProviderContainer> _pump(WidgetTester tester, ReceiveArgs args, {double width = 1440, double height = 900, bool reduce = false}) async {
  tester.view.physicalSize = Size(width - 224, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero))]);
  addTearDown(container.dispose);
  await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
  await tester.runAsync(() => advancedOn(container));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildDeskTheme(Brightness.dark),
        home: MediaQuery(
          data: MediaQueryData(size: Size(width - 224, 900), disableAnimations: reduce),
          child: Scaffold(body: ReceiveScreen(arg: args)),
        ),
      ),
    ),
  );
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle();
  }
  return container;
}

/// Internet on: the QR code is the internet address's (this computer's 127.0.0.1 has none).
Future<void> _internet(WidgetTester tester, ProviderContainer container) async {
  final n = container.read(deskProvider.notifier);
  await tester.runAsync(() => n.saveSettings(container.read(deskProvider).settings.copyWith(publicMode: true)));
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle();
  }
}

/// Swaps the Epicbox address to the top: epic1 is on in the mock, so it comes first.
Future<void> _classic(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const ValueKey('rx-show-code')));
  await tester.tap(find.byKey(const ValueKey('rx-show-code')));
  await tester.pumpAndSettle();
}

// The top code shows from the start (item 17); the others open on demand.
const _images = ['rx-qr-image-http', 'rx-qr-image-tor'];

/// [testWidgets] that takes the page down itself: the relay-software provider is autoDispose,
/// and unmounting schedules its disposal on a zero timer, which must run before the test ends.
void _testWidgets(String name, WidgetTesterCallback body, {bool? skip}) => testWidgets(name, (tester) async {
  await body(tester);
  await tester.pumpWidget(const SizedBox());
  await tester.pump(Duration.zero);
}, skip: skip);

void main() {
  for (final width in [1200.0, 1340.0, 1440.0, 1600.0]) {
    _testWidgets('only the Epicbox QR code on open in any state at $width px, nothing overflows', (tester) async {
      for (final a in _args) {
        await _pump(tester, a, width: width);
        for (final k in _images) {
          expect(find.byKey(ValueKey(k)), findsNothing, reason: '$k with $a');
        }
        expect(tester.takeException(), isNull);
      }
    });
  }

  _testWidgets('the Epicbox code shows once swapped in: no blur, no Show QR or Hide QR on it', (tester) async {
    await _pump(tester, const ReceiveArgs());
    await _classic(tester);
    expect(find.byKey(const ValueKey('rx-qr-image-epicbox')), findsOneWidget);
    expect(find.byKey(const ValueKey('rx-qr-epicbox')), findsNothing);
    // The one Show QR code is the epic1 address's among the other ways, which swaps epic1 back in.
    expect(find.text(_l.deskKitQrShow), findsOneWidget);
    expect(find.text(_l.deskKitQrHide), findsNothing);
    expect(find.text(_l.deskKitQrOf(_l.deskRecvEpicboxAddress)), findsOneWidget);
  });

  _testWidgets('Ask for amount makes the Epicbox code a link with the amount; closing it brings the address back', (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied.add((call.arguments as Map)['text'] as String);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await _pump(tester, const ReceiveArgs());
    await _classic(tester);
    final reveal = find.byKey(const ValueKey('rx-qr-image-epicbox'));
    expect(reveal, findsOneWidget);
    expect(find.byKey(const ValueKey('rx-ask')), findsNothing);
    final address = tester.widgetList<EQrReveal>(find.byType(EQrReveal)).first.address;
    expect(address, isNot(startsWith('epic:')));
    await tester.ensureVisible(find.byKey(const ValueKey('rx-ask-open')));
    await tester.tap(find.byKey(const ValueKey('rx-ask-open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rx-ask')), findsOneWidget);
    // No amount yet: the plain address, nothing to copy.
    expect(tester.widgetList<EQrReveal>(find.byType(EQrReveal)).first.address, address);
    await tester.enterText(find.byKey(const ValueKey('rx-ask-amount')), '12.5');
    await tester.enterText(find.byKey(const ValueKey('rx-ask-note')), 'Table 4');
    await tester.pumpAndSettle();
    expect(tester.widgetList<EQrReveal>(find.byType(EQrReveal)).first.address, 'epic:$address?amount=12.5&message=Table%204');
    await tester.ensureVisible(find.byKey(const ValueKey('rx-ask-copy')));
    await tester.tap(find.byKey(const ValueKey('rx-ask-copy')));
    await tester.pumpAndSettle();
    expect(copied, ['epic:$address?amount=12.5&message=Table%204']);
    await tester.ensureVisible(find.byKey(const ValueKey('rx-ask-close')));
    await tester.tap(find.byKey(const ValueKey('rx-ask-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rx-ask')), findsNothing);
    expect(tester.widgetList<EQrReveal>(find.byType(EQrReveal)).first.address, address);
  });

  _testWidgets('the HTTP reveal opens and closes in the same number of frames', (tester) async {
    await _internet(tester, await _pump(tester, const ReceiveArgs(http: RxHttp.on)));
    final panel = find.byKey(const ValueKey('rx-panel-http'));
    Future<int> frames() async {
      var n = 0;
      var last = tester.getSize(panel).height;
      var still = 0;
      while (still < 2 && n < 60) {
        await tester.pump(const Duration(milliseconds: 16));
        n++;
        final h = tester.getSize(panel).height;
        still = h == last ? still + 1 : 0;
        last = h;
      }
      return n - 2;
    }

    final closed = tester.getSize(panel).height;
    // The page scrolls: the toggle sits below a 900 px window.
    await tester.ensureVisible(find.byKey(const ValueKey('rx-qr-http')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rx-qr-http')));
    final open = await frames();
    expect(tester.getSize(panel).height, greaterThan(closed + 150));
    await tester.ensureVisible(find.byKey(const ValueKey('rx-qr-http')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rx-qr-http')));
    final close = await frames();
    expect(tester.getSize(panel).height, closed);
    expect((open - close).abs(), lessThanOrEqualTo(1));
    expect(open, inInclusiveRange(13, 17));
  });

  _testWidgets('with reduced motion the reveal swaps in one frame', (tester) async {
    await _internet(tester, await _pump(tester, const ReceiveArgs(http: RxHttp.on), reduce: true));
    await tester.ensureVisible(find.byKey(const ValueKey('rx-qr-http')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rx-qr-http')));
    await tester.pump();
    expect(find.byKey(const ValueKey('rx-qr-image-http')), findsOneWidget);
  });

  _testWidgets('the HTTP panel stays with Link · HTTP off, one line with its switch; on, grown with the address switches instead', (tester) async {
    final container = await _pump(tester, const ReceiveArgs());
    final panel = find.byKey(const ValueKey('rx-panel-http'));
    final own = find.byKey(const ValueKey('rx-switch-http'));
    expect(panel, findsOneWidget, reason: 'Link · HTTP off: the card stays, so it is turned on here');
    expect(own, findsOneWidget);
    expect(container.read(deskProvider).settings.payments.linkHttp, isFalse);
    // Under epic1 the Epicbox panel and Other ways sit above it: below the fold at 900 px.
    await tester.ensureVisible(own);
    await tester.pumpAndSettle();
    await tester.tap(own);
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();
    }
    expect(container.read(deskProvider).settings.payments.linkHttp, isTrue);
    expect(panel, findsOneWidget);
    expect(own, findsNothing, reason: "on, the switches are the addresses'");
    expect(find.byKey(const ValueKey('http-local-switch')), findsOneWidget);
    expect(find.byKey(const ValueKey('rx-qr-http')), findsNothing, reason: 'no QR code for 127.0.0.1');
  });

  _testWidgets('two columns from 1340 px start on one line, the side head in the top bar; one column below', (tester) async {
    // epic1 is on in the mock: its address panel is the page's main code, the Epicbox panel one
    // of the other ways (dbed8ee78).
    final main = find.byType(Epic1ReceivePanel);
    final side = find.byWidgetPredicate((w) => w is TourTarget && w.id == 'receive-others');
    await _pump(tester, const ReceiveArgs(http: RxHttp.on, tor: RxTor.on), width: 1440);
    final hero = tester.getRect(main);
    final others = tester.getRect(side);
    final head = tester.getRect(find.ancestor(of: find.text(_l.deskRecvOtherWays), matching: find.byType(ESectionHead)));
    expect(others.left, greaterThan(hero.right));
    expect(others.top, moreOrLessEquals(hero.top, epsilon: 0.5), reason: 'both columns start on one line');
    // The side column's head sits in the top bar, over its column.
    expect(head.bottom, lessThan(hero.top));
    expect(head.left, moreOrLessEquals(others.left, epsilon: 0.5));
    await _pump(tester, const ReceiveArgs(http: RxHttp.on, tor: RxTor.on), width: 1200);
    final hero2 = tester.getRect(main);
    expect(tester.getRect(find.text(_l.deskRecvOtherWays)).top, greaterThan(hero2.bottom));
  });

  _testWidgets('the header carries no method icons: the panels say each state', (tester) async {
    await _pump(tester, const ReceiveArgs(http: RxHttp.on));
    // A method's icon stands only in its own panel, beside its state line.
    final icons = find.byType(EMethodIcon);
    expect(icons, findsWidgets);
    for (final e in icons.evaluate()) {
      expect(find.ancestor(of: find.byWidget(e.widget), matching: find.byType(EPanel)), findsWidgets);
    }
    expect(find.byKey(const ValueKey('rx-state-http')), findsWidgets);
  });

  _testWidgets('Tor not connected: the banner is the one message', (tester) async {
    await _pump(tester, const ReceiveArgs(http: RxHttp.on, tor: RxTor.failed));
    expect(find.byKey(const ValueKey('rx-tor-notice')), findsOneWidget);
    // The banner offers Retry; the Tor line keeps only its state, with no second Retry.
    expect(find.descendant(of: find.byKey(const ValueKey('rx-panel-tor')), matching: find.text('Retry')), findsNothing);
    final line = tester.widget<EStateLine>(find.byKey(const ValueKey('rx-state-tor')).first);
    expect(line.line.detail, isNull);
    expect(line.line.state, EState.risk);
    // The chip keeps its words in the neutral look, never a second red signal.
    final chip = tester.widget<EBadge>(find.byKey(const ValueKey('tor-chip')));
    expect(chip.tone, BadgeTone.neutral);
  }, skip: !torBuilt);

  _testWidgets('no banned words on the page', (tester) async {
    for (final a in _args) {
      await _pump(tester, a);
      for (final t in tester.widgetList<Text>(find.byType(Text))) {
        final s = (t.data ?? t.textSpan?.toPlainText() ?? '').toLowerCase();
        expect(s.contains('listener') || s.contains('relay') || s.contains('epic address'), isFalse, reason: s);
      }
    }
  });
}
