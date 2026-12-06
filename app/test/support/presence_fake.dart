// SPDX-License-Identifier: Apache-2.0
/// A phone's presence platform for tests: presence follows the app's lifecycle as on a phone,
/// and the test sends link and hold events itself.
library;

import 'dart:async';

import 'package:epic_wallet/src/presence/app_parts.dart';
import 'package:epic_wallet/src/presence/presence.dart';
import 'package:epic_wallet/src/presence/presence_platform.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

/// The overrides `main.dart` makes on a phone: [platform] (a new fake by default) and the
/// app's presence parts. Without them presence reads a desktop and the app never leaves the
/// front.
List<Override> phonePresence([FakePresencePlatform? platform]) => [
  presencePlatformProvider.overrideWithValue(platform ?? FakePresencePlatform()),
  presencePartsProvider.overrideWith(appPresenceParts),
];

class FakePresencePlatform implements PresencePlatform {
  FakePresencePlatform({this.system = PresenceSystem.android});

  @override
  final PresenceSystem system;

  /// What `state` answers.
  PlatformSnapshot snapshot = const PlatformSnapshot(kind: 'wifi', network: 'wifi-1');

  /// What presence asked of the platform, in order.
  final calls = <String>[];

  /// The hold presence asks for now; null for none.
  HoldWant? hold;
  bool linger = false;

  final _events = StreamController<PlatformEvent>.broadcast(sync: true);

  void emit(PlatformEvent e) => _events.add(e);

  /// The network changed to [network] (link up).
  void network(String network, {String kind = 'wifi'}) {
    snapshot = PlatformSnapshot(kind: kind, network: network);
    emit(LinkEvent(Link.up, kind: kind, network: network));
  }

  @override
  Stream<PlatformEvent> get events => _events.stream;

  @override
  Future<void> setLinger({required bool wanted, required Duration cap}) async {
    linger = wanted;
    calls.add('setLinger($wanted)');
  }

  @override
  Future<void> setHold(HoldWant? want) async {
    hold = want;
    calls.add('setHold(${want?.reason.name ?? 'none'})');
  }

  @override
  Future<void> release() async => calls.add('release');

  @override
  Future<PlatformSnapshot> state() async {
    calls.add('state');
    return snapshot;
  }
}
