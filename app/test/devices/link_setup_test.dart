// SPDX-License-Identifier: Apache-2.0
// "Link to another device" at first setup (phone): the third card opens the intro, Continue
// opens the restore in link mode, and the link screen opened after it offers Link later (and
// its failure Close) back to Linked devices.
import 'package:epic_wallet/src/devices/device_model.dart';
import 'package:epic_wallet/src/devices/device_providers.dart';
import 'package:epic_wallet/src/devices/device_service.dart';
import 'package:epic_wallet/src/devices/phone_devices.dart' show phoneDevices;
import 'package:epic_wallet/src/first_start.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart' show mainnetPreset;
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/ui/devices/link_device_screen.dart';
import 'package:epic_wallet/src/ui/devices/link_setup_intro.dart';
import 'package:epic_wallet/src/ui/devices/linked_devices_screen.dart';
import 'package:epic_wallet/src/ui/first_run_screen.dart';
import 'package:epic_wallet/src/ui/kit/kit_headers.dart' show KitFlowHeader, KitIconButton;
import 'package:epic_wallet/src/ui/restore_screen.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart' show WalletConfig;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/tips.dart';

final _l = englishStrings;

final _config = mainnetPreset.config(dataDir: '/fake/wallets/mainnet', nodeUrl: 'https://node');

/// A wallet config is chosen, so the first step opens the restore at once (a fresh install goes
/// through the launch first).
class _Config extends WalletConfigNotifier {
  @override
  WalletConfig? build() => _config;
}

class _NotHeld extends FirstStartNotifier {
  @override
  bool build() => false;
}

class _View extends DeviceViewNotifier {
  _View(this.link) : super(phoneDevices.service);

  final LinkFlow? link;

  @override
  DeviceView? build() => DeviceView(
    book: const DeviceBook(deviceId: 'd1', deviceName: 'This phone'),
    link: link,
    supported: true,
    loaded: true,
  );
}

/// Past the route transition; some of these screens animate for as long as they show, so no pumpAndSettle.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

/// The flow header's Back (its leading button) on the top screen.
Future<void> _back(WidgetTester tester) =>
    tester.tap(find.descendant(of: find.byType(KitFlowHeader).last, matching: find.byType(KitIconButton)).first);

Future<void> _pump(WidgetTester tester, Widget home, {LinkFlow? link}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        secretStoreProvider.overrideWithValue(MemorySecretStore()),
        biometricStoreProvider.overrideWithValue(MemoryBiometricStore()),
        updatePlatformProvider.overrideWithValue(null),
        firstStartProvider.overrideWith(_NotHeld.new),
        walletConfigProvider.overrideWith(_Config.new),
        phoneDevices.view.overrideWith(() => _View(link)),
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await _settle(tester);
}

/// Linked devices with the link screen on top, as the restore leaves them.
Future<void> _pumpLinkOnTop(WidgetTester tester, {LinkFlow? link}) async {
  await _pump(tester, const LinkedDevicesScreen(), link: link);
  final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
  nav.push(MaterialPageRoute<void>(builder: (_) => const LinkDeviceScreen(firstSetup: true, openCamera: false)));
  await _settle(tester);
}

/// More options on the first screen, then its link row.
Future<void> _openLinkRow(WidgetTester tester) async {
  await tester.tap(find.byKey(firstRunMoreKey));
  await _settle(tester);
  await tester.tap(find.byKey(firstRunLinkKey));
  await _settle(tester);
}

void main() {
  testWidgets('More options opens the intro, and Continue opens the restore in link mode', (tester) async {
    await _pump(tester, const FirstRunScreen());
    expect(find.byKey(firstRunLinkKey), findsNothing);
    await tester.tap(find.byKey(firstRunMoreKey));
    await _settle(tester);
    expect(find.descendant(of: find.byKey(firstRunLinkKey), matching: find.text(_l.linkSetupTitle)), findsOneWidget);
    await tester.tap(find.byKey(firstRunLinkKey));
    await _settle(tester);
    expect(find.byType(LinkSetupIntro), findsOneWidget);
    expect(find.text(_l.linkSetupLimit), findsOneWidget);
    expect(find.text(_l.linkSetupStepPhrase), findsOneWidget);
    await tester.tap(find.byKey(linkSetupContinueKey));
    await _settle(tester);
    expect(find.byType(RestoreScreen), findsOneWidget);
    expect(find.text(_l.linkSetupPhraseLead), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Back from the phrase in link mode shows the intro, and Back on the intro shows the first screen', (tester) async {
    await _pump(tester, const FirstRunScreen());
    await _openLinkRow(tester);
    await tester.tap(find.byKey(linkSetupContinueKey));
    await _settle(tester);
    expect(find.byType(RestoreScreen), findsOneWidget);
    await _back(tester);
    await _settle(tester);
    expect(find.byType(RestoreScreen), findsNothing);
    expect(find.byType(LinkSetupIntro), findsOneWidget);
    await tester.tap(find.byKey(linkSetupContinueKey));
    await _settle(tester);
    expect(find.byType(RestoreScreen), findsOneWidget);
    await _back(tester);
    await _settle(tester);
    expect(find.byType(LinkSetupIntro), findsOneWidget);
    await _back(tester);
    await _settle(tester);
    expect(find.byType(LinkSetupIntro), findsNothing);
    for (final k in [firstRunCreateKey, firstRunMoreKey]) {
      expect(find.byKey(k), findsOneWidget);
    }
  });

  testWidgets('Back on the intro stays on the first step', (tester) async {
    await _pump(tester, const FirstRunScreen());
    await _openLinkRow(tester);
    await pageBack(tester);
    await _settle(tester);
    expect(find.byType(LinkSetupIntro), findsNothing);
    expect(find.byType(RestoreScreen), findsNothing);
    expect(find.byKey(firstRunMoreKey), findsOneWidget);
  });

  testWidgets('the plain restore has no link lead', (tester) async {
    await _pump(tester, const RestoreScreen());
    expect(find.text(_l.linkSetupPhraseLead), findsNothing);
  });

  testWidgets('first setup: the start step offers Link later, which returns to Linked devices', (tester) async {
    await _pumpLinkOnTop(tester);
    expect(find.byType(LinkDeviceScreen), findsOneWidget);
    expect(find.byKey(linkLaterKey), findsOneWidget);
    expect(find.text(_l.linkSetupLater), findsOneWidget);
    await tester.tap(find.byKey(linkLaterKey));
    await _settle(tester);
    expect(find.byType(LinkDeviceScreen), findsNothing);
    expect(find.byType(LinkedDevicesScreen), findsOneWidget);
  });

  testWidgets('the plain link screen has no Link later', (tester) async {
    await _pump(tester, const LinkDeviceScreen(openCamera: false));
    expect(find.byKey(linkLaterKey), findsNothing);
    expect(find.text(_l.linkSetupLater), findsNothing);
  });

  testWidgets('a failure keeps Close, and Close returns to Linked devices', (tester) async {
    await _pumpLinkOnTop(tester, link: const LinkFlow(role: LinkRole.scans, phase: LinkPhase.failed, failure: LinkFailure.full));
    expect(find.byKey(linkLaterKey), findsNothing);
    expect(find.text(_l.commonClose), findsOneWidget);
    await tester.tap(find.text(_l.commonClose));
    await _settle(tester);
    expect(find.byType(LinkDeviceScreen), findsNothing);
    expect(find.byType(LinkedDevicesScreen), findsOneWidget);
  });

  testWidgets('waiting for the other device keeps Cancel, not Link later', (tester) async {
    await _pumpLinkOnTop(tester, link: const LinkFlow(role: LinkRole.shows, phase: LinkPhase.waiting, code: 'epic-link-test'));
    expect(find.byKey(linkLaterKey), findsNothing);
    expect(find.text(_l.commonCancel), findsWidgets);
  });
}
