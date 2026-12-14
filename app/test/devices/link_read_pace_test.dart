// SPDX-License-Identifier: Apache-2.0
// A link under way reads the channel every 5 s through the device tick alone: boosting the
// core's own delivery loop as well doubled the mailbox reads, past the relays' budget, and
// the showing device then saw the other's hello about a minute late.
import 'package:epic_wallet/src/boosts.dart';
import 'package:epic_wallet/src/pairing_fake.dart';
import 'package:flutter_test/flutter_test.dart';

import 'two_devices.dart';

void main() {
  test('linking on a desktop at a 15 s pace reads every 5 s and boosts no other loop', () async {
    final clock = Clock();
    final a = Side('Desktop', clock: clock, net: FakePrivateNet());
    await a.service.load();
    a.service.setForeground(true);
    a.service.setPace(const Duration(seconds: 15));
    await a.service.startShowing(['epicbox.epiccash.com']);
    expect(a.service.link, isNotNull);

    const idle = Duration(minutes: 1);
    expect(a.session.boosts.interval(Poller.relays, idle), idle, reason: 'the core loop is not boosted by a link');
    expect(a.service.readEvery, boostMinInterval);

    await a.service.cancelLink();
    a.service.dispose();
  });
}
