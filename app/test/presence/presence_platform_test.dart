// SPDX-License-Identifier: Apache-2.0
import 'dart:io';

import 'package:epic_wallet/src/presence/presence_platform.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The channel contract of design section 5, as the bridge sees it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final now = DateTime.utc(2026, 12, 4, 12);
  final calls = <MethodCall>[];

  void answer(Object? Function(MethodCall call) reply) {
    messenger.setMockMethodCallHandler(ChannelPresencePlatform.methods, (call) async {
      calls.add(call);
      return reply(call);
    });
  }

  setUp(calls.clear);
  tearDown(() {
    messenger.setMockMethodCallHandler(ChannelPresencePlatform.methods, null);
    messenger.setMockStreamHandler(ChannelPresencePlatform.eventChannel, null);
  });

  PresencePlatform platform() => ChannelPresencePlatform(PresenceSystem.android, now: () => now);

  test('the Android and iOS bridges open the channels this side calls', () {
    for (final path in [
      'android/app/src/main/kotlin/uk/btlabs/btwallet/PresenceBridge.kt',
      'ios/Runner/AppDelegate.swift',
    ]) {
      final source = File(path).readAsStringSync();
      expect(source, contains('"${ChannelPresencePlatform.methods.name}"'), reason: path);
      expect(source, contains('"${ChannelPresencePlatform.eventChannel.name}"'), reason: path);
    }
  });

  test('methods and their argument maps', () async {
    answer((_) => null);
    final p = platform();
    await p.setLinger(wanted: true, cap: const Duration(seconds: 50));
    await p.setHold(HoldWant(
      reason: HoldReason.receive,
      until: now.add(const Duration(minutes: 15)),
      words: const HoldWords(title: 'T', text: 'X', stop: 'S', channel: 'C'),
    ));
    await p.setHold(null);
    await p.release();
    expect([for (final c in calls) c.method], ['setLinger', 'setHold', 'setHold', 'release']);
    expect(calls[0].arguments, {'wanted': true, 'capMs': 50000});
    expect(calls[1].arguments, {
      'reason': 'receive',
      'title': 'T',
      'text': 'X',
      'stop': 'S',
      'channel': 'C',
      'capMs': 900000,
    });
    expect(calls[2].arguments, {'reason': null});
    expect(calls[3].arguments, isNull);
  });

  // Beyond the plan: a want whose deadline has passed asks for no time.
  test('a hold past its deadline is sent with capMs 0', () async {
    answer((_) => null);
    await platform().setHold(HoldWant(
      reason: HoldReason.send,
      until: now.subtract(const Duration(seconds: 1)),
      words: const HoldWords(title: '', text: '', stop: '', channel: ''),
    ));
    expect((calls.single.arguments as Map)['capMs'], 0);
  });

  test('state reads the answer map', () async {
    answer((_) => {'link': 'blocked', 'kind': 'cellular', 'network': 'n2', 'hold': 'linger'});
    final snap = await platform().state();
    expect(calls.single.method, 'state');
    expect(
      [snap.link, snap.kind, snap.network, snap.hold],
      [Link.blocked, 'cellular', 'n2', PlatformHold.linger],
    );
  });

  // Beyond the plan: unknown or missing values read as the defaults.
  test('state with unknown values falls back to the defaults', () async {
    answer((_) => {'link': 'sideways', 'kind': 3, 'hold': 'forever'});
    final snap = await platform().state();
    expect([snap.link, snap.kind, snap.network, snap.hold], [Link.up, 'unknown', '', PlatformHold.none]);
  });

  // Beyond the plan: an older build without the bridge, and a bridge that fails.
  test('a missing or failing bridge leaves the defaults', () async {
    final p = platform();
    final snap = await p.state();
    expect(snap.link, Link.up);
    await p.release();
    answer((_) => throw PlatformException(code: 'boom'));
    expect((await p.state()).hold, PlatformHold.none);
    await p.setLinger(wanted: false, cap: Duration.zero);
  });

  test('event maps', () async {
    messenger.setMockStreamHandler(
      ChannelPresencePlatform.eventChannel,
      MockStreamHandler.inline(onListen: (_, sink) {
        sink.success({'event': 'link', 'state': 'up', 'kind': 'wifi', 'network': 'n1'});
        sink.success({'event': 'link', 'state': 'lost', 'kind': 'unknown', 'network': ''});
        sink.success({'event': 'link', 'state': 'blocked', 'kind': 'cellular', 'network': 'n2'});
        sink.success({'event': 'hold', 'state': 'started', 'reason': 'send'});
        sink.success({'event': 'hold', 'state': 'refused', 'reason': 'receive', 'why': 'error'});
        sink.success({'event': 'hold', 'state': 'ended', 'reason': 'send', 'why': 'limit'});
        // iOS: the grace expired while no hold was wanted.
        sink.success({'event': 'hold', 'state': 'ended', 'why': 'limit'});
        sink.success({'event': 'log', 'text': 'service: linger started', 'atMs': 1000});
        sink.success({'event': 'log', 'text': ''});
        sink.success({'event': 'other'});
        sink.success({'event': 'link', 'state': 'sideways'});
        sink.success('not a map');
        sink.endOfStream();
      }),
    );
    expect(await platform().events.toList(), [
      LinkEvent(Link.up, kind: 'wifi', network: 'n1'),
      LinkEvent(Link.lost),
      LinkEvent(Link.blocked, kind: 'cellular', network: 'n2'),
      HoldEvent(HoldState.started, reason: HoldReason.send),
      HoldEvent(HoldState.refused, reason: HoldReason.receive, why: 'error'),
      HoldEvent(HoldState.ended, reason: HoldReason.send, why: 'limit'),
      HoldEvent(HoldState.ended, why: 'limit'),
      LogEvent('service: linger started', at: DateTime.fromMillisecondsSinceEpoch(1000, isUtc: true)),
    ]);
  });
}
