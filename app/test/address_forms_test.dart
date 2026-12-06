// SPDX-License-Identifier: Apache-2.0
// Every address form the app takes, in every way a chat or a web page hands it over: bare,
// behind `http://` or `https://`, with a `/` after it, with whitespace around it and in
// another case. One step reads them all ([unwrapAddress]), so the three readers agree: the
// address parser (contacts, a handed-over address), Send's field (typed or pasted) and the
// scan router (camera, Paste, a link another app opened).

import 'package:epic_wallet/src/recipient.dart';
import 'package:epic_wallet/src/scan/scan_router.dart';
import 'package:epic_wallet/src/send_route.dart';
import 'package:epic_wallet/src/wallet_service.dart' show fakeEpicboxAddress, onionAddressFormat;
import 'package:flutter_test/flutter_test.dart';

const _key = 'esWxboBPMgL4RqufRYcGUJ7t6YVWGvyuid6xRM62UkRzSb3jUcNK';
const _epicbox = '$_key@epicbox.btlabs.uk';
const _epicboxPort = '$_key@epicbox.btlabs.uk:3420';
const _epic1 = 'epic1qw508d6qejxtdg4y5r3zarvary0c5xw7kxw5r4tm8q9';
const _epic1Link = 'epic:$_epic1?epicbox=epicbox.example.org';
const _contact = 'epiccash://contact/1/AbCdEf';
const _onion = 'wfe7q3k2mz5xr4tbv6ld5yhnpjc7sgo2a3ue6iwq4fk7tr3mxzabcdid.onion';

/// What a chat or a web page does to [address]: each form's name and text.
Map<String, String> _forms(String address) => {
  'bare': address,
  'http://': 'http://$address',
  'https://': 'https://$address',
  'HTTPS://': 'HTTPS://$address',
  'trailing slash': 'https://$address/',
  'whitespace': '  https://$address/ \n',
};

AddressVerdict _check(Recipient to) => switch (to.kind) {
  RecipientKind.epic1 => AddressVerdict.invalid,
  RecipientKind.epicbox => fakeEpicboxAddress(to.address) ? AddressVerdict.valid : AddressVerdict.invalid,
  RecipientKind.tor => onionAddressFormat(to.address) ? AddressVerdict.valid : AddressVerdict.invalid,
  RecipientKind.http => httpAddressComplete(to.address) ? AddressVerdict.valid : AddressVerdict.invalid,
};

ScannedCode _scan(String text) => classifyScan(text, check: _check);

RecipientInput _send(String text) => readRecipient(text, defaultRelay: 'epicbox.example.org', listenPort: 3415);

void main() {
  group('Legacy Epicbox', () {
    for (final address in [_epicbox, _epicboxPort]) {
      for (final MapEntry(key: form, value: text) in _forms(address).entries) {
        test('$form: ${text.trim()}', () {
          final parsed = parseRecipient(text);
          expect(parsed.kind, RecipientKind.epicbox);
          expect(parsed.address, address);

          final sent = _send(text);
          expect(sent.kind, RecipientInputKind.epicbox);
          expect(sent.address, address);

          final scanned = _scan(text);
          expect(scanned, isA<ScannedAddress>());
          expect((scanned as ScannedAddress).recipient.address, address);
        });
      }
    }

    test('a key alone behind the prefix gets the relay in use', () {
      expect(_send('https://$_key/').address, '$_key@epicbox.example.org');
    });

    test('a relay in upper case is read in lower case by Send', () {
      expect(_send('HTTPS://$_key@EPICBOX.BTLABS.UK/').address, _epicbox);
    });

    test('in a payment code', () {
      final code = _scan('epic:https://$_epicboxPort/?amount=1');
      expect(code, isA<PaymentRequest>());
      expect((code as PaymentRequest).recipient.address, _epicboxPort);
    });
  });

  group('epic1 address', () {
    for (final address in [_epic1, 't$_epic1', _epic1.toUpperCase()]) {
      for (final MapEntry(key: form, value: text) in _forms(address).entries) {
        test('$form: ${text.trim()}', () {
          final parsed = parseRecipient(text);
          expect(parsed.kind, RecipientKind.epic1);
          expect(parsed.address, address);
          expect(epic1Shaped(text), isTrue);
          expect(epic1AsLink(text), 'epic:$address');
          expect(epic1Bare(text), address);
          // Send hands it to the epic1 flow, never to a method as a web address.
          expect(_send(text).isAddress, isFalse);
        });
      }
    }
  });

  group('epic1 link', () {
    for (final link in [_epic1Link, 'epic://$_epic1?epicbox=epicbox.example.org', _epic1Link.toUpperCase()]) {
      for (final MapEntry(key: form, value: text) in _forms(link).entries) {
        test('$form: ${text.trim()}', () {
          final parsed = parseRecipient(text);
          expect(parsed.kind, RecipientKind.epic1);
          expect(parsed.address, link);
          expect(epic1Shaped(text), isTrue);
          expect(epic1AsLink(text), link);
          expect(_send(text).isAddress, isFalse);
        });
      }
    }
  });

  group('HTTP address', () {
    // A stock wallet's listener: the scheme is part of the address and stays.
    const cases = <(String, String, RecipientInputKind, String, int)>[
      ('http://', 'http://192.168.1.5:3415', RecipientInputKind.http, '192.168.1.5', 3415),
      ('https://', 'https://wallet.example.org:3415', RecipientInputKind.https, 'wallet.example.org', 3415),
      ('https://, no port', 'https://wallet.example.org', RecipientInputKind.https, 'wallet.example.org', 443),
      ('HTTPS://', 'HTTPS://wallet.example.org:3415', RecipientInputKind.https, 'wallet.example.org', 3415),
      ('upper-case host', 'https://Wallet.Example.ORG:3415', RecipientInputKind.https, 'wallet.example.org', 3415),
      ('trailing slash', 'https://wallet.example.org:3415/', RecipientInputKind.https, 'wallet.example.org', 3415),
      ('whitespace', '  https://wallet.example.org:3415/ \n', RecipientInputKind.https, 'wallet.example.org', 3415),
      ('a path', 'https://wallet.example.org:3415/v2/foreign', RecipientInputKind.https, 'wallet.example.org', 3415),
      ('a host that starts like epic1', 'https://epic1.example.com:3415/', RecipientInputKind.https, 'epic1.example.com', 3415),
      ('a host that starts like a scheme', 'https://epic.example.com', RecipientInputKind.https, 'epic.example.com', 443),
    ];
    for (final (form, text, kind, host, port) in cases) {
      test('$form: ${text.trim()}', () {
        final parsed = parseRecipient(text);
        expect(parsed.kind, RecipientKind.http);
        expect(parsed.address, text.trim());
        expect(httpAddressComplete(parsed.address), isTrue);
        expect(unwrapAddress(text.trim()), text.trim());

        final sent = _send(text);
        expect(sent.kind, kind);
        expect(sent.host, host);
        expect(sent.port, port);

        final scanned = _scan(text);
        expect(scanned, isA<ScannedAddress>());
        expect((scanned as ScannedAddress).recipient.kind, RecipientKind.http);
      });
    }

    for (final text in [
      'https://$_epic1.example.com',
      'https://$_epic1:3415',
      'https://$_epic1/v2/foreign',
      'http://epic:3415',
      'http://epic:3415/',
      'https://$_epicbox/path',
      'https://$_epicbox?x=1',
      'https://${_key}0@epicbox.btlabs.uk',
      'https://short@epicbox.btlabs.uk',
      'http://http://$_epicbox',
    ]) {
      test('left as it is: $text', () {
        expect(unwrapAddress(text), text);
        expect(parseRecipient(text).kind, RecipientKind.http);
      });
    }
  });

  group('onion', () {
    // An onion's own forms are read by the onion check, as before.
    for (final text in [_onion, 'http://$_onion', 'http://$_onion/', '  ${_onion.toUpperCase()} \n']) {
      test(text.trim(), () {
        final parsed = parseRecipient(text);
        expect(parsed.kind, RecipientKind.tor);
        expect(parsed.address, _onion);
        expect(_send(text).kind, RecipientInputKind.onion);
      });
    }
  });

  group('contact link', () {
    for (final MapEntry(key: form, value: text) in _forms(_contact).entries) {
      test('$form: ${text.trim()}', () {
        final scanned = _scan(text);
        expect(scanned, isA<PairingLink>());
        expect((scanned as PairingLink).kind, PairingKind.contact);
        expect(scanned.text, startsWith(_contact));
      });
    }
  });

  group('payment code', () {
    for (final MapEntry(key: form, value: text) in _forms('epic:$_epicbox?amount=1.5').entries) {
      test('$form: ${text.trim()}', () {
        final scanned = _scan(text);
        expect(scanned, isA<PaymentRequest>());
        expect((scanned as PaymentRequest).recipient.address, _epicbox);
        expect(scanned.amount, BigInt.from(150000000));
      });
    }
  });
}
