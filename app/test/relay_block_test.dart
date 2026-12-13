// SPDX-License-Identifier: Apache-2.0
// An Epicbox relay this network blocks (report gwuouzfy): only refused TLS handshakes count,
// twice in a row.
import 'package:flutter_test/flutter_test.dart';
import 'package:epic_wallet/src/relay_block.dart';

/// Word for word from the phone's log (an internet provider's filter proxy).
const filtered = 'could not connect to the relay: received fatal alert: CloseNotify';

void main() {
  test('a TLS alert during the handshake is a refused handshake', () {
    expect(refusedHandshake(filtered), isTrue);
    expect(
      refusedHandshake('could not connect to the relay: received fatal alert: InternalError'),
      isTrue,
    );
  });

  test('ordinary outages are not', () {
    for (final reason in [
      null,
      '',
      'could not connect to the relay: Connection refused (os error 111)',
      'could not connect to the relay: Connection reset by peer (os error 104)',
      'could not connect to the relay: failed to lookup address information: Name or service not known',
      'could not connect to the relay: invalid peer certificate: Expired',
      'timed out awaiting the connection',
      'websocket error: HTTP error: 502 Bad Gateway',
      'websocket error: Connection reset without closing handshake',
      'the relay closed the connection: code 1006',
      // An alert later, on a connection that was up, is a drop, not a refusal.
      'websocket error: IO error: received fatal alert: DecodeError',
    ]) {
      expect(refusedHandshake(reason), isFalse, reason: '$reason');
    }
  });

  test('blocked after two refused handshakes in a row, not one', () {
    final watch = RelayBlockWatch();
    expect(watch.failed(filtered), isFalse);
    expect(watch.failed(filtered), isTrue);
    expect(watch.failed(filtered), isTrue);
    // Another failure starts the count again.
    expect(watch.failed('timed out awaiting the connection'), isFalse);
    expect(watch.failed(filtered), isFalse);
    watch.reset();
    expect(watch.blocked, isFalse);
  });
}
