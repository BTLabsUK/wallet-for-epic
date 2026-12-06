// SPDX-License-Identifier: Apache-2.0
import 'package:epic_wallet/src/support_clean.dart';
import 'package:flutter_test/flutter_test.dart';

const _phrase =
    'abandon ability able about above absent absorb abstract absurd abuse access accident';
const _address = 'esWn9r2zQj5eKkVh3sT4YpX7cBdF8gHmNaLuRvS6tE1iPo2wZxC9';
const _onion = 'pg6mmjiyjmcrsslvykfwnntlaru7p5svn6y2ymmju6nubxndf4pscryd';

void main() {
  // The owner's decision of 2026-12-04: a report must be enough to diagnose a session or a
  // receive, so hosts, IP addresses and reasons stay in clear, addresses and keys go as their
  // first 6 and last 4 characters, and secrets still go.
  test('a log keeps hosts and reasons, shortens addresses, and loses secrets', () {
    const log = '''
INFO restore: words $_phrase
INFO unlock: password=hunter2hunter2 accepted
INFO cli: epic-wallet --pass "s3cret pass" listen
WARN send: to $_address@box.epic.invalid failed
WARN send: to esWn9r…@box.epic.invalid again
INFO tor: listening on http://$_onion.onion/v2/foreign
INFO node: connected to 203.0.113.7:3413 and http://192.168.1.24:3413, local 127.0.0.1:3415
INFO node: tried http://mynode.example.org:3413 and https://node.epic.invalid
WARN lepic_epicbox: epicbox mux session lost, retrying loss=closed mailbox_host=my-own-relay.example.net:3420 reason="connection reset by peer"
INFO receive: payment to epic1qpzry9x8gf2tvdw0s3jn54khce6mua7lqpzry9x8gf2tvdw0s3jn54khce6mua7l
INFO files: /home/alice/.local/share/wallet and C:\\Users\\Alice Smith\\AppData
INFO user alice on alice-laptop: done
INFO kernel 08a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f9a
INFO tx 6c2e5a8f-1b2d-4c3e-9f8a-7b6c5d4e3f2a amount 1.5 at height 2500000
INFO slate {"id":"x","participant_data":[{"part_sig":"abc"}]}
INFO paste BEGINSLATEPACK. HyRvG4fXkr9TzJp ENDSLATEPACK. done
INFO next line survives
INFO mail me@example.com, PIN 123456
''';
    final out = cleanForReport(log, context: const CleanContext(home: '/home/alice', username: 'alice', hostname: 'alice-laptop'));
    for (final secret in [
      'abandon', 'hunter2', 's3cret', _address, _onion, 'alice', 'Alice Smith', '08a1b2c3', 'part_sig',
      'HyRvG4fXkr9TzJp', 'me@example.com', '123456', 'mua7lqpzry9',
    ]) {
      expect(out, isNot(contains(secret)), reason: secret);
    }
    expect(out, contains('[recovery phrase removed]'));
    // Addresses and keys: the first 6 and last 4, the relay in clear.
    expect(out, contains('to esWn9r…ZxC9@box.epic.invalid failed'));
    expect(out, contains('to esWn9r…@box.epic.invalid again'));
    expect(out, contains('http://pg6mmj…cryd.onion/v2/foreign'));
    expect(out, contains('payment to epic1qpzry9…ua7l'));
    // Every host and IP address in clear, the user's own too, and the reason whole.
    expect(out, contains('connected to 203.0.113.7:3413 and http://192.168.1.24:3413, local 127.0.0.1:3415'));
    expect(out, contains('tried http://mynode.example.org:3413 and https://node.epic.invalid'));
    expect(out, contains('loss=closed mailbox_host=my-own-relay.example.net:3420 reason="connection reset by peer"'));
    expect(out, contains('~/.local/share/wallet'));
    expect(out, contains('[slate removed]'));
    expect(out, contains('[slatepack removed] done'));
    expect(out, contains('<email-1>'));
    expect(out, contains('INFO next line survives'));
    // Kept on purpose: heights and ports; an amount as its bucket.
    expect(out, contains('amount [<10 EPIC] at height 2500000'));
    expect(out, isNot(contains('1.5')));
  });

  test('an amount never goes with an address', () {
    final out = cleanForReport('sent 2.5 EPIC to $_address@box.epic.invalid, fee 700000');
    expect(out, isNot(contains('2.5')));
    expect(out, isNot(contains(_address)));
    expect(out, contains('esWn9r…ZxC9@box.epic.invalid'));
  });

  test('an address fingerprint from the log stays as it is', () {
    const line = 'to esWn9r…ZxC9@box.epic.invalid, via pg6mmj…cryd.onion';
    expect(cleanForReport(line), line);
  });

  test('a relay check line keeps the host and the error text', () {
    const line = 'relay check relay.example.net:443: no answer: TLS handshake failed (alert 40)';
    expect(cleanForReport(line), line);
  });

  test('the same value gets the same name across the texts of one report', () {
    final ids = CleanIds();
    final a = cleanForReport('from ann@example.com and bob@example.org', ids: ids);
    final b = cleanForReport('again bob@example.org', ids: ids);
    expect(a, 'from <email-1> and <email-2>');
    expect(b, 'again <email-2>');
  });

  test('finds a phrase in any case and with numbering, one typo allowed', () {
    expect(looksLikePhrase('1. Abandon 2. ABILITY 3. able 4. about 5. above 6. absent 7. absorb 8. abstract'), isTrue);
    expect(looksLikePhrase('abandon ability able abuot above absent absorb abstract absurd'), isTrue);
    expect(looksLikePhrase('The balance looks wrong after the restore'), isFalse);
  });

  test('cleaning twice changes nothing more', () {
    const text = 'to $_address@box.epic.invalid from 203.0.113.7, password: x1y2z3';
    final once = cleanForReport(text);
    expect(cleanForReport(once), once);
  });
}
