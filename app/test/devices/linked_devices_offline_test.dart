// SPDX-License-Identifier: Apache-2.0
// The phone's Linked devices screen under a linked device: Node only and Kill switch turn the
// mailboxes off, so the devices do not sync and a warning says so; the Epicbox switch does not
// reach the mailboxes, so it adds no line.
import 'package:epic_wallet/src/advanced.dart' show NetworkMode;
import 'package:epic_wallet/src/devices/device_model.dart';
import 'package:epic_wallet/src/devices/device_providers.dart';
import 'package:epic_wallet/src/devices/phone_devices.dart' show phoneDevices;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network_gate.dart';
import 'package:epic_wallet/src/settings.dart' show networkModeProvider;
import 'package:epic_wallet/src/ui/devices/linked_devices_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final AppLocalizations _l = lookupAppLocalizations(const Locale('en'));

class _OneLinked extends DeviceViewNotifier {
  _OneLinked() : super(phoneDevices.service);

  @override
  DeviceView? build() => DeviceView(
    book: DeviceBook(
      deviceId: 'd1',
      deviceName: 'This phone',
      devices: [
        LinkedDevice(deviceId: 'd2', name: 'Desktop', pairings: const {'relay.example.invalid': 'p1'}, linkedAt: DateTime(2026, 11, 1)),
      ],
    ),
    link: null,
    supported: true,
    loaded: true,
  );
}

Future<void> _pump(WidgetTester tester, NetworkMode mode) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        networkModeProvider.overrideWithValue(mode),
        phoneDevices.view.overrideWith(_OneLinked.new),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const LinkedDevicesScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Node only with a linked device says it does not see this device\'s payments', (tester) async {
    await _pump(tester, NetworkMode.nodeOnly);
    expect(find.byKey(devicesOfflineKey), findsOneWidget);
    expect(find.text(_l.devicesOffline('Desktop')), findsOneWidget);
  });

  testWidgets('Standard with the Epicbox switch off shows no such line', (tester) async {
    addTearDown(() => NetGate.setEpicbox(true));
    NetGate.setEpicbox(false);
    await _pump(tester, NetworkMode.standard);
    expect(find.byKey(devicesOfflineKey), findsNothing);
    expect(find.byKey(devicesThisKey), findsOneWidget);
  });
}
