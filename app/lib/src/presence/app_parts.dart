// SPDX-License-Identifier: Apache-2.0
/// The phone app's [PresenceParts]: what presence drives in the open wallet. `main.dart`
/// overrides [presencePartsProvider] with [appPresenceParts], so a new session is a new value
/// and no session is null.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../connection_state.dart' show nodeRecheckProvider;
import '../pairing_providers.dart' show pairingApiProvider;
import '../phone_tor.dart' show phoneTorProvider;
import '../providers.dart' show sessionProvider;
import '../wallet_service.dart' show WalletSession;
import 'presence.dart';

/// The auto-lock check on return. `WalletApp` owns the auto-lock and sets [check] while it is
/// mounted; without it nothing locks.
class PresenceLockCheck {
  Future<bool> Function(Duration away)? check;
}

final presenceLockCheckProvider = Provider<PresenceLockCheck>((ref) => PresenceLockCheck());

/// The parts for the open wallet; null while none is open.
PresenceParts? appPresenceParts(Ref ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) return null;
  return AppPresenceParts(ref, session);
}

class AppPresenceParts implements PresenceParts {
  AppPresenceParts(Ref ref, this._session) : _container = ref.container;

  /// The container, not the parts' own ref: a read through that ref would make the parts
  /// depend on Tor, which listens to presence, which reads the parts (a cycle).
  final ProviderContainer _container;
  final WalletSession _session;

  @override
  Future<void> pauseNetwork() => _session.pauseNetwork();

  @override
  Future<void> resumeNetwork() => _session.resumeNetwork();

  @override
  Future<void> reconnectNetwork() => _session.reconnectNetwork();

  /// The phone's Tor controller runs from Home on; before that there is no tor to refresh.
  @override
  Future<void> refreshTor({required bool networkChanged}) async {
    if (!_container.exists(phoneTorProvider)) return;
    await _container.read(phoneTorProvider.notifier).refresh(networkChanged: networkChanged);
  }

  @override
  Future<void> torNetworkLost() async {
    if (!_container.exists(phoneTorProvider)) return;
    await _container.read(phoneTorProvider.notifier).networkLost();
  }

  @override
  Future<void> deliveryWake({required bool open}) async {
    final mail = _container.read(pairingApiProvider);
    if (mail.supported) await mail.deliveryWake(open: open);
  }

  @override
  Future<void> dropNodeConnections() async => _session.dropNodeConnections();

  /// Started, not waited for: the recheck asks again after 3 and 10 s.
  @override
  Future<void> nodeRecheck() async => unawaited(_container.read(nodeRecheckProvider.notifier).recheck('presence'));

  @override
  Future<bool> lockCheck(Duration away) async {
    final check = _container.read(presenceLockCheckProvider).check;
    return check == null ? false : await check(away);
  }
}
