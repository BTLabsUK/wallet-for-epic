// SPDX-License-Identifier: Apache-2.0
// The app's providers after the presence rewire (design section 7): presence alone runs the
// return, the front-gated timers stop while the app is out of front, and paused relays stay
// closed until presence resumes them.
import 'dart:async';

import 'package:epic_wallet/src/connection_state.dart';
import 'package:epic_wallet/src/phone_tor.dart';
import 'package:epic_wallet/src/presence/presence.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/relay_switch_providers.dart';
import 'package:epic_wallet/src/send_wait.dart';
import 'package:epic_wallet/src/settings.dart' show clockProvider;
import 'package:epic_wallet/src/ui/status.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';

import '../support/presence_fake.dart';

const _linger = Duration(seconds: 50);

/// The real Tor controller, counting presence's refreshes.
class _CountingTor extends PhoneTor {
  int refreshes = 0;

  @override
  Future<void> refresh({required bool networkChanged}) {
    refreshes++;
    return super.refresh(networkChanged: networkChanged);
  }
}

/// The real node recheck, counting its calls by reason.
class _CountingRecheck extends NodeRecheckNotifier {
  final whys = <String>[];

  @override
  Future<void> recheck(String why, {bool evenOnline = false}) {
    whys.add(why);
    return super.recheck(why, evenOnline: evenOnline);
  }
}

/// An open wallet on a phone, with the providers the app keeps alive, under fake time.
class _Rig {
  _Rig(this.async) {
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        ...phonePresence(platform),
        clockProvider.overrideWithValue(() => now),
        phoneTorProvider.overrideWith(() => tor),
        nodeRecheckProvider.overrideWith(() => recheck),
      ],
    );
    container.listen(presenceProvider, (_, _) {});
    unawaited(container.read(sessionProvider.notifier).open(session));
    async.flushMicrotasks();
    for (final p in <ProviderListenable<Object?>>[
      listenerProvider,
      walletStatusProvider,
      phoneTorProvider,
      nodeRecheckProvider,
      relaySwitchProvider,
      relayDrainWatchProvider,
      sendWaitProvider,
    ]) {
      container.listen(p, (_, _) {}, fireImmediately: true);
    }
    async.flushMicrotasks();
    event(ListenerEventKind.connected);
    elapse(statusSettle * 2);
  }

  final FakeAsync async;
  final platform = FakePresencePlatform();
  final session = FakeWalletSession();
  final tor = _CountingTor();
  final recheck = _CountingRecheck();
  late final ProviderContainer container;
  DateTime now = DateTime.utc(2026, 12, 4, 12);

  PresenceState get presence => container.read(presenceProvider);
  ListenerState get listener => container.read(listenerProvider);
  WalletStatus get shown => container.read(walletStatusProvider);
  WalletStatus get raw => container.read(rawWalletStatusProvider);

  void elapse(Duration d) {
    now = now.add(d);
    async.elapse(d);
  }

  void event(ListenerEventKind kind) {
    session.listenerEvents.add(ListenerEvent(kind: kind, message: 'x'));
    async.flushMicrotasks();
  }

  void life(AppLifecycleState s) {
    unawaited(container.read(presenceProvider.notifier).lifecycle(s));
    async.flushMicrotasks();
  }

  /// Out of front past the grace: presence pauses the relays, and LEPIC's listener says so.
  void goAway() {
    life(AppLifecycleState.hidden);
    life(AppLifecycleState.paused);
    elapse(_linger + const Duration(seconds: 1));
    expect(presence.presence, Presence.away);
    expect(presence.paused, isTrue);
    expect(session.networkCalls, ['pause']);
    event(ListenerEventKind.paused);
  }

  void dispose() => container.dispose();
}

void main() {
  test('resume runs each of tor refresh, delivery wake and node recheck once', () {
    fakeAsync((async) {
      final r = _Rig(async);
      final wakes = r.session.pairing.wakes.length;
      final drops = r.session.nodeConnectionDrops;
      final rechecks = r.recheck.whys.length;
      r.goAway();

      r.life(AppLifecycleState.resumed);
      r.elapse(const Duration(minutes: 1));
      expect(r.presence.presence, Presence.front);
      expect(r.presence.returned, 1);
      expect(r.session.networkCalls, ['pause', 'resume'], reason: 'resumed once, no reconnect after a pause');
      expect(r.tor.refreshes, 1);
      expect(r.session.pairing.wakes.skip(wakes).toList(), [(open: true, quiet: false)]);
      expect(r.session.nodeConnectionDrops - drops, 1);
      expect(r.recheck.whys.skip(rechecks).toList(), ['presence']);
      r.dispose();
    });
  });

  test('foreground timers stop when the app leaves and start on return', () {
    fakeAsync((async) {
      final r = _Rig(async);
      expect(r.shown.epicbox, EpicboxState.online);

      r.life(AppLifecycleState.hidden);
      expect(r.presence.presence, Presence.leaving);
      r.event(ListenerEventKind.disconnected);
      expect(r.raw.epicbox, EpicboxState.offline);
      // The settled status follows the raw one a microtask later.
      async.flushMicrotasks();
      expect(r.shown.epicbox, EpicboxState.connecting, reason: 'offline must first last');
      r.elapse(statusSettle * 4);
      expect(r.shown.epicbox, EpicboxState.connecting, reason: 'no settle timer runs out of front');

      r.life(AppLifecycleState.resumed);
      expect(r.presence.returned, 1);
      expect(r.shown.epicbox, EpicboxState.connecting, reason: 'the return settles again from now');
      r.elapse(statusSettle - const Duration(seconds: 1));
      expect(r.shown.epicbox, EpicboxState.connecting);
      r.elapse(const Duration(seconds: 2));
      expect(r.shown.epicbox, EpicboxState.offline);
      r.dispose();
    });
  });

  test('the listener shows paused, not lost, and does not heal while paused', () {
    fakeAsync((async) {
      final r = _Rig(async);
      r.goAway();
      expect(r.listener.paused, isTrue);
      expect(r.listener.lost, isFalse);
      expect(r.raw.epicbox, EpicboxState.online, reason: 'paused while connected reads as before the pause');

      r.elapse(const Duration(minutes: 30));
      expect(r.session.listenerStops, 0);
      expect(r.session.listenerStarts, 1);

      // A socket that drops while paused is not healed either.
      r.event(ListenerEventKind.disconnected);
      r.elapse(const Duration(minutes: 30));
      expect(r.session.listenerStops, 0);
      expect(r.session.listenerStarts, 1);
      expect(r.session.networkCalls, ['pause']);
      r.dispose();
    });
  });

  test('a paused listener reads as it did before the pause until the resume answers', () {
    fakeAsync((async) {
      final r = _Rig(async);
      r.goAway();
      r.event(ListenerEventKind.paused);
      expect(r.listener.shownConnected, isTrue, reason: 'a second paused event keeps it');

      r.life(AppLifecycleState.resumed);
      r.elapse(statusSettle * 2);
      expect(r.session.networkCalls, ['pause', 'resume']);
      expect(r.shown.epicbox, EpicboxState.online, reason: 'no connected event yet: still as before');

      r.event(ListenerEventKind.disconnected);
      r.elapse(statusSettle * 2);
      expect(r.shown.epicbox, EpicboxState.offline, reason: 'a failed resume reads as a loss');
      r.event(ListenerEventKind.connected);
      r.elapse(const Duration(minutes: 2));
      expect(r.shown.epicbox, EpicboxState.online, reason: 'the connection after the resume');
      r.dispose();
    });
  });

  test('a listener paused before it connected reads as connecting, not offline', () {
    fakeAsync((async) {
      final r = _Rig(async);
      r.event(ListenerEventKind.disconnected);
      r.elapse(statusSettle * 2);
      expect(r.shown.epicbox, EpicboxState.offline);
      r.goAway();
      expect(r.listener.shownConnected, isFalse);
      expect(r.raw.epicbox, EpicboxState.connecting);
      r.dispose();
    });
  });

  test('a relay switch while paused does not resume', () {
    fakeAsync((async) {
      final r = _Rig(async);
      r.goAway();
      // A live relay switch restarts a stopped listener (server_switch.dart).
      r.event(ListenerEventKind.stopped);
      unawaited(r.container.read(listenerProvider.notifier).restart());
      r.elapse(const Duration(minutes: 1));
      expect(r.session.listenerStops, 0);
      expect(r.session.listenerStarts, 1);
      expect(r.session.networkCalls, ['pause'], reason: 'only presence resumes the relays');

      r.life(AppLifecycleState.resumed);
      r.elapse(const Duration(seconds: 1));
      expect(r.session.networkCalls, ['pause', 'resume']);
      r.dispose();
    });
  });
}
