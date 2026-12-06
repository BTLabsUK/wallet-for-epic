// SPDX-License-Identifier: Apache-2.0
import 'package:epic_wallet/src/log.dart';
import 'package:epic_wallet/src/presence/relay_log.dart';
import 'package:epic_wallet/src/providers.dart' show sessionProvider;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each relay session change is one line, a repeated state none', () async {
    final log = MemoryLogSink();
    AppLog.use(log);
    addTearDown(() => AppLog.use(MemoryLogSink()));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final session = FakeWalletSession();
    session.setPushState('relay.example:443', 'pay', PushState.attached);
    container.read(relayLogProvider);
    container.read(sessionProvider.notifier).unlocked(session);
    await Future<void>.delayed(Duration.zero);
    session.setPushState('relay.example:443', 'pay', PushState.paused);
    session.setPushState('relay.example:443', 'pay', PushState.paused);
    session.setPushState('relay.example:443', 'pay', PushState.attached);
    session.setPushState('relay.example:443', 'main', PushState.connecting);
    await Future<void>.delayed(Duration.zero);
    final lines = [for (final l in log.lines) if (l.contains('dart.relay: ')) 'relay: ${l.substring(l.indexOf('dart.relay: ') + 12)}'];
    expect(
      lines.map((l) => l.trimRight()).toList(),
      [
        'relay: sessions: relay.example:443 (pay) attached',
        'relay: relay.example:443 (pay): attached -> paused',
        'relay: relay.example:443 (pay): paused -> attached',
        'relay: relay.example:443 (main): new -> connecting',
      ],
    );
  });
}
