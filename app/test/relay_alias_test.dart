// SPDX-License-Identifier: Apache-2.0
// A relay with two names (`epicmail.<domain>` beside `epicbox.<domain>`) is one server in every
// list, under its first name; what is stored keeps the name it has.
import 'dart:convert';

import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/mailboxes.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/relay_alias.dart';
import 'package:epic_wallet/src/relay_directory.dart';
import 'package:epic_wallet/src/server_list.dart';
import 'package:epic_wallet/src/settings_file/host_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_settings.dart';

const _relay = ServerKind.relay;

void main() {
  useShippedSettings();
  setUp(() => learnRelayNames({'epicmail.op.example': 'epicbox.op.example'}));
  tearDown(forgetRelayNames);

  test('the monitor lists a relay twice: one entry, under the name same_as gives', () {
    forgetRelayNames();
    final relays = parseRelayStatus(jsonEncode({
      'epicbox': [
        {'endpoint': 'wss://epicmail.two.example:443/', 'software': 'epicmail', 'same_as': 'epicbox.two.example'},
        {'endpoint': 'wss://epicbox.two.example:443/', 'software': 'epicmail', 'same_as': null},
        {'endpoint': 'wss://epicbox.alone.example:443/'},
      ],
    }));
    expect(relays.map((r) => r.relay.host), ['epicbox.two.example', 'epicbox.alone.example']);
    expect(relayName('epicmail.two.example'), 'epicbox.two.example');
  });

  test('the shipped pairs work without the monitor, and each leads to another host', () {
    forgetRelayNames();
    final pairs = hostSettings.config.epicboxSameRelay;
    expect(pairs, isNotEmpty);
    for (final MapEntry(:key, :value) in pairs.entries) {
      expect(relayName(key), value);
      expect(relayName(value), value);
    }
  });

  test('only epicmail.<domain> to epicbox.<domain> pairs; another port is another server', () {
    expect(relayName('epicmail.op.example:8443'), 'epicmail.op.example:8443');
    expect(sameRelay(const EpicboxRelay(host: 'EPICMAIL.op.example'), const EpicboxRelay(host: 'epicbox.op.example')), isTrue);
    // `my.id` is a public suffix: its names belong to strangers.
    const refused = {
      'epicbox.op.example': 'epicbox.evil.example',
      'epicmail.op.example': 'epicbox.evil.example',
      'victim.my.id': 'evil.my.id',
      'epicmail.my.id': 'evil.my.id',
      'epicbox.my.id': 'epicmail.my.id',
    };
    learnRelayNames({...refused, 'epicmail.iniaku.my.id': 'epicbox.iniaku.my.id'});
    for (final host in refused.keys) {
      expect(relayName(host), host);
    }
    expect(relayName('epicmail.iniaku.my.id'), 'epicbox.iniaku.my.id');
  });

  test('a first name the monitor does not list is no pair', () {
    forgetRelayNames();
    parseRelayStatus(jsonEncode({
      'epicbox': [
        {'endpoint': 'wss://epicmail.two.example:443/', 'same_as': 'epicbox.two.example'},
      ],
    }));
    expect(relayName('epicmail.two.example'), 'epicmail.two.example');
  });

  test('a saved second name is one row with the first; remove takes both and Undo puts both back', () {
    const l = ServerList(entries: ['epicmail.op.example', 'x.example', 'epicbox.op.example']);
    expect(rowsOfServers(_relay, l.entries), ['epicbox.op.example', 'x.example']);
    expect(l.hasRow(_relay, 'epicmail.op.example'), isTrue);
    final r = l.removeRow(_relay, 'epicbox.op.example');
    expect(r.list.entries, ['x.example']);
    expect(r.list.restoreRow(_relay, r.was), l);
  });

  test('mailboxes: one row per server with the better health, and both names counted as entries', () {
    final ok = MailboxHealth(push: true, lastSuccess: DateTime(2026));
    final rows = mailboxRows([
      const Mailbox(host: 'epicbox.op.example', origin: MailboxOrigin.shipped, health: MailboxHealth(failures: 2)),
      Mailbox(host: 'epicmail.op.example', origin: MailboxOrigin.added, health: ok),
      const Mailbox(host: 'x.example', origin: MailboxOrigin.added),
    ]);
    expect(rows.map((m) => m.host), ['epicmail.op.example', 'x.example']);
    expect(rows.first.origin, MailboxOrigin.shipped);
    expect(rows.first.state, MailboxState.ok);
    expect(rows.first.hosts, ['epicbox.op.example', 'epicmail.op.example']);
    expect(mailboxEntries(rows), 3);
    expect(mailboxToAdd(rows, 'epicmail.op.example'), isNull);
    expect(mailboxesMatching(rows, 'epicmail.op.example').single.host, 'epicmail.op.example');
    expect(mailboxesMatching(rows, 'epicbox.op').single.host, 'epicmail.op.example');
    expect(mailboxToAdd(const [], 'epicbox.op.example'), 'epicmail.op.example');
  });

  test('mailboxes: a relay the monitor reaches without the Epicmail mark is no mailbox', () {
    parseRelayStatus(jsonEncode({
      'epicbox': [
        {'endpoint': 'wss://epicmail.two.example:443/', 'software': 'epicmail', 'same_as': 'epicbox.two.example', 'state': 'healthy'},
        {'endpoint': 'wss://epicbox.two.example:443/', 'software': 'epicmail', 'state': 'healthy'},
        {'endpoint': 'wss://epicbox.old.example:443/', 'software': null, 'state': 'healthy'},
        {'endpoint': 'wss://epicbox.down.example:443/', 'software': null, 'state': 'down'},
      ],
    }));
    expect(knownMailboxes, ['epicmail.two.example']);
    expect(mailboxSuggestions(const [], 'two'), ['epicmail.two.example']);
    expect(mailboxSuggestions(const [], 'old'), isEmpty);
    expect(checkTypedMailbox('epicbox.old.example', 0).refusal, MailboxRefusal.notEpicmail);
    // What a server that is down runs is not known: the test on adding decides.
    expect(checkTypedMailbox('epicbox.down.example', 0).refusal, isNull);
    final rows = mailboxRows(const [
      Mailbox(host: 'epicbox.two.example', origin: MailboxOrigin.added),
      Mailbox(host: 'epicbox.old.example', origin: MailboxOrigin.added),
    ]);
    expect(rows.map((m) => m.host), ['epicmail.two.example']);
  });

  test('mailboxes: a relay listed with suggest false is never offered, and still a mailbox when typed', () {
    parseRelayStatus(jsonEncode({
      'epicbox': [
        {'endpoint': 'wss://epicmail.two.example:443/', 'software': 'epicmail', 'state': 'healthy'},
        {'endpoint': 'wss://icpepicbox.quiet.example:443/', 'software': 'epicmail', 'state': 'healthy', 'suggest': false},
      ],
    }));
    expect(knownMailboxes, ['epicmail.two.example']);
    expect(mailboxSuggestions(const [], 'quiet'), isEmpty);
    expect(mailboxSuggestions(const [], 'two'), ['epicmail.two.example']);
    expect(checkTypedMailbox('icpepicbox.quiet.example', 0).refusal, isNull);
  });

  test('mailboxes: suggest false on either name of a relay listed twice hides it', () {
    for (final hidden in ['epicmail.pair.example', 'epicbox.pair.example']) {
      parseRelayStatus(jsonEncode({
        'epicbox': [
          {
            'endpoint': 'wss://epicmail.pair.example:443/',
            'software': 'epicmail',
            'same_as': 'epicbox.pair.example',
            'state': 'healthy',
            if (hidden.startsWith('epicmail')) 'suggest': false,
          },
          {
            'endpoint': 'wss://epicbox.pair.example:443/',
            'software': 'epicmail',
            'state': 'healthy',
            if (hidden.startsWith('epicbox')) 'suggest': false,
          },
        ],
      }));
      expect(knownMailboxes, isEmpty, reason: hidden);
      expect(mailboxSuggestions(const [], 'pair'), isEmpty, reason: hidden);
      expect(checkTypedMailbox('epicbox.pair.example', 0).refusal, isNull, reason: hidden);
      expect(checkTypedMailbox('epicmail.pair.example', 0).refusal, isNull, reason: hidden);
    }
  });

  test('a pick of the other name of the relay in use is a switch: the legacy address changes', () {
    expect(sameChoice(_relay, 'epicbox.op.example', 'epicmail.op.example'), isFalse);
    expect(sameChoice(_relay, 'epicbox.op.example', 'epicbox.op.example'), isTrue);
  });
}
