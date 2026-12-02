// SPDX-License-Identifier: Apache-2.0
// The chain check on the desktop: Activity names coins another wallet on this recovery phrase
// spent or received, and the details say what it is, with no recipient and no known fee.
import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/data/devices_state.dart' show deskDevices;
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/devices/link_offer.dart' show deskLinkOfferKey;
import 'package:epic_wallet/src/desktop/screens/wallet/other_wallet_offer.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/devices/device_model.dart' show LinkedDevice;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

Future<void> _open(WidgetTester tester, {Object? arg, bool linked = false}) async {
  tester.view.physicalSize = const Size(1280, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero, otherWalletRows: true)),
      if (linked)
        deskDevices.devices.overrideWithValue([LinkedDevice(deviceId: 'b' * 32, name: 'Mobile P7', pairings: const {'s': 'p'}, linkedAt: DateTime.utc(2026))]),
    ],
    retry: (_, _) => null,
  );
  addTearDown(container.dispose);
  await tester.runAsync(() async {
    final n = container.read(deskProvider.notifier);
    await n.refresh();
    await n.saveSettings(container.read(deskProvider).settings.copyWith(tourSeen: true));
  });
  container.read(deskNavProvider.notifier).reset(DeskRoute.activity, arg);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const DeskApp()));
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

void main() {
  testWidgets('Activity lists both rows by name', (tester) async {
    await _open(tester);
    expect(find.text(_l.txSentFromOtherWallet), findsWidgets);
    expect(find.text(_l.txReceivedByOtherWallet), findsWidgets);
  });

  testWidgets('the details of a send: what it is, the fee in the amount, no method, the offer spot', (tester) async {
    await _open(tester, arg: 107);
    expect(find.text(_l.txDetailsOtherWallet), findsOneWidget);
    expect(find.text(_l.txDetailsFeeInAmount), findsOneWidget);
    expect(find.text(_l.deskTxFactMethod), findsNothing);
    expect(find.byType(DeskSentFromOtherWalletOffer), findsOneWidget);
  });

  testWidgets('the details of a receive: what it is, no fee', (tester) async {
    await _open(tester, arg: 108);
    expect(find.text(_l.txDetailsOtherWalletIn), findsOneWidget);
    expect(find.text(_l.txDetailsFeeInAmount), findsNothing);
    expect(find.byType(DeskSentFromOtherWalletOffer), findsOneWidget);
  });

  testWidgets('a device linked: a spend it did not disown offers nothing, no third device is named', (tester) async {
    await _open(tester, arg: 107, linked: true);
    expect(find.text(_l.txDetailsOtherWallet), findsOneWidget);
    expect(find.byKey(deskLinkOfferKey), findsNothing);
    expect(find.text(_l.offerLinkThird('Mobile P7')), findsNothing);
  });

  testWidgets('a device linked: a spend it disowned names a third device', (tester) async {
    await _open(tester, arg: 109, linked: true);
    final line = _l.offerLinkThird('Mobile P7');
    expect(line, contains('Mobile P7'));
    expect(find.text(line), findsOneWidget);
    expect(find.text(_l.deskSetFrameExperiment), findsOneWidget);
  });

  testWidgets('no device linked: the offer to link one, whatever the row', (tester) async {
    await _open(tester, arg: 107);
    expect(find.text(_l.offerLinkOtherWallet), findsOneWidget);
    expect(find.text(_l.deskSetFrameExperiment), findsOneWidget);
  });
}
