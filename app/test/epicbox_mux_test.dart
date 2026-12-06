// SPDX-License-Identifier: Apache-2.0
// Push sessions as the app uses them (epicbox_mux.dart): the payments listener's group and its
// start. LEPIC reads the contacts on its own sessions. The fake session stands for LEPIC; no
// relay.
import 'dart:async';

import 'package:epic_wallet/src/epicbox_mux.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _on = MuxPolicy(enabled: true, waitingEveryS: 300);
const _off = MuxPolicy(enabled: false, waitingEveryS: 300);

void main() {
  group('the groups', () {
    test('through tor: the listener is in pay; direct: in main', () {
      expect(_on.groupsFor(throughTor: true).listener, 'pay');
      expect(_on.groupsFor(throughTor: false).listener, 'main');
    });

    test('the route LEPIC reports picks them, not the Tor setting', () async {
      final s = FakeWalletSession()..epicboxOverTorValue = true;
      final mux = EpicboxMux.of(s, _on)!;
      expect((await mux.groups()).listener, 'main', reason: 'setting on, tor off');
      s.epicboxThroughTorValue = true;
      expect((await mux.groups()).listener, 'pay');
    });

    test('a session that cannot say the route counts as direct', () async {
      final mux = EpicboxMux.of(_Mute(), _on)!;
      expect((await mux.groups()).listener, 'main');
    });

    test('with the setting off there is no mux, so nothing is called with a group', () {
      final s = FakeWalletSession();
      expect(EpicboxMux.of(s, _off), isNull);
      expect(EpicboxMux.of(null, _on), isNull);
      expect(s.listenerVia, isEmpty);
    });
  });

  test('the listener starts through its group, with the waiting check interval', () async {
    final s = FakeWalletSession()..epicboxThroughTorValue = true;
    final mux = EpicboxMux.of(s, _on)!;
    final sub = mux.startListener().listen((_) {});
    await Future<void>.delayed(Duration.zero);
    expect(s.listenerVia, [('pay', 300)]);
    expect(s.listenerStarts, 1);
    await sub.cancel();
  });

  group('the app\'s session', () {
    ProviderContainer container() => ProviderContainer(
      retry: (_, _) => null,
      overrides: const [],
    );

    test('the payments listener starts through the mux group', () {
      fakeAsync((async) {
        final c = container();
        final s = FakeWalletSession();
        unawaited(c.read(sessionProvider.notifier).open(s));
        async.flushMicrotasks();
        c.listen(listenerProvider, (_, _) {}, fireImmediately: true);
        async.flushMicrotasks();
        expect(s.listenerVia.map((v) => v.$1), ['main'], reason: 'tor off');
        expect(s.listenerStarts, 1);
        c.dispose();
      });
    });
  });
}

/// A session whose route cannot be read.
class _Mute extends FakeWalletSession {
  @override
  Future<bool> epicboxThroughTor() async => throw StateError('disposed');
}
