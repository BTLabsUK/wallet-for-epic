// SPDX-License-Identifier: Apache-2.0
/// The phone's linked devices: the open wallet's [DeviceService] (Linked devices is on for
/// everyone), and the runs on start, resume and unlock.
library;

import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart' show TxEntry;
import '../ui/devices/device_parts.dart' show registerPhoneDeviceInviteHandler, unregisterPhoneDeviceInviteHandler;
import '../network_gate.dart';
import '../presence/presence.dart' show Presence, presenceProvider;
import '../providers.dart';
import '../settings.dart';
import 'device_providers.dart';
import 'device_service.dart';
import 'device_store.dart';

/// Linked devices is on: always, for everyone (item 10); kept as a provider so
/// its readers stay one place to change.
final linkedDevicesOnProvider = Provider<bool>(
  (ref) => ref.watch(appSettingsProvider.select((s) => s.value?.advanced.linkedDevicesOn)) ?? true,
);

/// The phone's strings, outside a widget.
AppLocalizations _strings() {
  try {
    return lookupAppLocalizations(PlatformDispatcher.instance.locale);
  } on FlutterError {
    return lookupAppLocalizations(const Locale('en'));
  }
}

/// This device's name until the user renames it, in the phone's language.
String phoneDeviceName() => _strings().devicesThisPhone;

/// The open wallet's devices, or null while locked or with Linked devices off.
final deviceServiceProvider = Provider<DeviceService?>((ref) {
  if (!ref.watch(linkedDevicesOnProvider)) return null;
  final session = ref.watch(sessionProvider);
  final config = ref.watch(walletConfigProvider.select((c) => c == null ? null : (chain: c.chain, walletId: c.walletId)));
  if (session == null || config == null) return null;
  final service = DeviceService(
    // In Tor only the channel waits for tor, so nothing reaches a link server directly.
    host: SessionDeviceHost(session, online: () => !NetGate.mailboxesOff && NetGate.linkedDevices && !torOnlyWaiting),
    store: DeviceStore(ref.watch(secretStoreProvider), chain: config.chain, walletId: config.walletId),
    defaultName: phoneDeviceName(),
    nameWithCode: _strings().devicesNameWithCode,
  );
  ref.onDispose(service.dispose);
  // Every payment reads the channel before it chooses coins.
  session.beforeSpend = service.beforeSend;
  ref.onDispose(() => session.beforeSpend = null);
  // Coins another device starts or stops holding change Home's balance: read it again.
  var held = session.heldOutputs;
  final sub = service.changes.listen((_) {
    final now = session.heldOutputs;
    if (now.length == held.length && now.containsAll(held)) return;
    held = now;
    if (ref.exists(homeProvider)) unawaited(ref.read(homeProvider.notifier).reload());
  });
  ref.onDispose(sub.cancel);
  // Notices that reached this device only, and what the linked device passed on, go through
  // the one notice handler ([walletNoticesProvider]).
  // Opened or unlocked: one read, then every 5 s while on screen.
  unawaited(service.load().then((_) => service.sync(DeviceSyncTrigger.unlock)));
  service.setForeground(ref.read(presenceProvider).presence == Presence.front);
  return service;
});

/// The phone's device providers ([DeviceProviders.view] and the rest).
final phoneDevices = DeviceProviders(deviceServiceProvider);

/// Keeps the devices' runs in step with presence: a read on each return, the 5 s timer only
/// while in front. Holds no UI; the home shell puts it under its content.
class DeviceLifecycle extends ConsumerStatefulWidget {
  const DeviceLifecycle({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DeviceLifecycle> createState() => _DeviceLifecycleState();
}

class _DeviceLifecycleState extends ConsumerState<DeviceLifecycle> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(presenceProvider.select((p) => p.presence == Presence.front), (_, front) {
      if (!front) ref.read(deviceServiceProvider)?.setForeground(false);
    });
    ref.listenManual(presenceProvider.select((p) => p.returned), (_, _) {
      final service = ref.read(deviceServiceProvider);
      if (service == null) return;
      service.setForeground(true);
      unawaited(service.sync(DeviceSyncTrigger.resume));
    });
    // A device link opens Link a device only while Linked devices is on.
    ref.listenManual<bool>(linkedDevicesOnProvider, (_, on) => on ? registerPhoneDeviceInviteHandler() : unregisterPhoneDeviceInviteHandler(), fireImmediately: true);
  }

  @override
  void dispose() {
    unregisterPhoneDeviceInviteHandler();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the service alive while the shell is up.
    ref.watch(deviceServiceProvider);
    return widget.child;
  }
}

/// [rows] (Home's list) with the linked devices' payments merged in, watched: for the lists and
/// the details that show history.
List<TxEntry> watchHistory(WidgetRef ref, List<TxEntry> rows) => withDeviceHistory(rows, ref.watch(phoneDevices.view));
