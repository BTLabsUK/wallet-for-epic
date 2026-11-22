// SPDX-License-Identifier: Apache-2.0
import 'dart:convert';
import 'dart:io';

import 'package:epic_wallet/src/btlabs_keys.dart';
import 'package:epic_wallet/src/btlabs_public.dart';
import 'package:epic_wallet/src/btlabs_public_phone.dart';
import 'package:epic_wallet/src/epic1_address.dart';
import 'package:epic_wallet/src/network.dart' show defaultEpicboxHost;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/seed_contacts.dart';
import 'package:epic_wallet/src/settings_file/host_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/btlabs_public_file.dart';
import 'support/test_settings.dart';

bool _epicbox(String a) => RegExp(r'^es[0-9A-Za-z]{50}@[\w.-]+$').hasMatch(a);

/// Another mainnet epic1 address with a good checksum (not a real wallet's).
const _otherEpic1 =
    'epic1w2zaxfn8uw8mjgts6zfvfv3fegq7w9aaw2zaxfn8uw8mjgts6zfvfv3fegq7w9aaw2zaxfn8uw8mjgts6zfvfv3fegq7w9aaw2zaxfn8uw8mjgts6zfvfv3fegq7w9aawzzu2j';

Map<String, Object?> _epic1(String address, {String id = 'btlabs-epic1'}) => donation(id, address, method: 'epic1');

void main() {
  tearDown(resetSignedDonation);

  test('the bundled BT Labs contact is an Epicbox address on the default server', () {
    expect(bundledSeedContacts, [btLabsContact]);
    expect(_epicbox(btLabsContact!.address), isTrue);
    expect(btLabsContact!.address.split('@').last, defaultEpicboxHost);
  });

  test('the bundled BT Labs contact also holds its epic1 address, as a link', () {
    final c = btLabsContact!;
    expect(c.epic1, hostSettings.supportDonationEpic1);
    expect(isEpic1Address(c.epic1!), isTrue);
    expect(c.epic1Link, 'epic:${c.epic1}');
  });

  group('an epic1 address is checked without a wallet', () {
    test('a good one', () => expect(isEpic1Address(_otherEpic1), isTrue));
    test('a wrong checksum', () => expect(isEpic1Address(_otherEpic1.replaceRange(20, 21, 'q')), isFalse));
    test('upper case', () => expect(isEpic1Address(_otherEpic1.toUpperCase()), isFalse));
    test('as a link', () => expect(isEpic1Address('epic:$_otherEpic1'), isFalse));
    test('of another network', () {
      expect(isEpic1Address(_otherEpic1, network: 'floonet'), isFalse);
      expect(isEpic1Address('t$_otherEpic1'), isFalse);
    });
  });

  group('the signed file updates each kind on its own', () {
    const box = 'esWxboBPMgL4RqufRYcGUJ7t6YVWGvyuid6xRM62UkRzSb3jUcNK@box.stack.invalid';

    test('both entries: both addresses, the bundled name and note', () async {
      final file = await verified(await signedPublicFile([donation('btlabs', box, name: 'Other'), _epic1(_otherEpic1)]));
      final c = seedContactsFrom(file, validAddress: _epicbox).single;
      expect([c.id, c.name, c.note, c.address, c.epic1], ['btlabs', btLabsContact!.name, btLabsContact!.note, box, _otherEpic1]);
    });

    test('only the Epicbox entry: the epic1 address stays the bundled one', () async {
      final file = await verified(await signedPublicFile([donation('btlabs', box)]));
      final c = seedContactsFrom(file, validAddress: _epicbox).single;
      expect([c.address, c.epic1], [box, btLabsContact!.epic1]);
    });

    test('only the epic1 entry: the Epicbox address stays the bundled one', () async {
      final file = await verified(await signedPublicFile([_epic1(_otherEpic1)]));
      final c = seedContactsFrom(file, validAddress: _epicbox).single;
      expect([c.address, c.epic1], [btLabsContact!.address, _otherEpic1]);
    });

    test('an epic1 entry that does not qualify is left out', () async {
      for (final bad in [
        _epic1(_otherEpic1.replaceRange(20, 21, 'q')),
        _epic1('epic:$_otherEpic1'),
        _epic1(_otherEpic1, id: 'btlabs-other'),
        donation('btlabs-epic1', _otherEpic1, method: 'epic1', network: 'floonet'),
      ]) {
        final file = await verified(await signedPublicFile([donation('btlabs', box), bad]));
        expect(seedContactsFrom(file, validAddress: _epicbox).single.epic1, btLabsContact!.epic1, reason: '$bad');
      }
    });

    test('the Epicbox and epic1 addresses then name the BT Labs contact', () async {
      final file = await verified(await signedPublicFile([donation('btlabs', box), _epic1(_otherEpic1)]));
      useSignedDonation(seedContactsFrom(file, validAddress: _epicbox));
      expect([btLabsContact!.address, btLabsContact!.epic1], [box, _otherEpic1]);
      resetSignedDonation();
      expect(btLabsContact!.epic1, hostSettings.supportDonationEpic1);
    });

    test('no donation_epic1 in app-config.toml: no epic1 address, and the signed file cannot add one', () async {
      final file = await verified(await signedPublicFile([donation('btlabs', box), _epic1(_otherEpic1)]));
      final before = hostSettings;
      addTearDown(() => hostSettings = before);
      hostSettings = before.withConfig(AppConfig.fromText(testConfigWithout(['donation_epic1'])));
      expect(btLabsContact!.epic1, isNull);
      final c = seedContactsFrom(file, validAddress: _epicbox).single;
      expect([c.address, c.epic1], [box, null]);
      useSignedDonation([c]);
      expect(btLabsContact!.epic1, isNull);
    });
  });

  group('the sources are read in order, the first copy that verifies is used', () {
    const box = 'esWxboBPMgL4RqufRYcGUJ7t6YVWGvyuid6xRM62UkRzSb3jUcNK@box.stack.invalid';
    List<String> urls() => hostSettings.supportDirectories;

    Future<List<String>> run(Future<String?> Function(int i) answer) async {
      final asked = <String>[];
      await refreshBtlabsPublicAtStart(
        MemorySecretStore(),
        keyring: testKeyring(),
        validAddress: _epicbox,
        fetch: (url) {
          asked.add('$url');
          return answer(asked.length - 1);
        },
      );
      return asked;
    }

    test('the list from app-config.toml, in its order', () {
      expect(urls(), ['https://first.example.invalid/btlabs.json', 'https://pages.example.invalid/btlabs.json']);
    });

    test('a good first copy: the second is not read', () async {
      final good = await signedPublicFile([donation('btlabs', box)]);
      expect(await run((_) async => good), [urls().first]);
      expect(btLabsContact!.address, box);
    });

    final failures = <String, Future<String?> Function()>{
      'no answer': () async => null,
      'a failed read': () async => throw const SocketException('offline'),
      'a refused copy': () async => '{"version": 2}',
    };
    for (final f in failures.entries) {
      test('${f.key} from the first: the second is used', () async {
        final good = await signedPublicFile([donation('btlabs', box)]);
        expect(await run((i) => i == 0 ? f.value() : Future.value(good)), urls());
        expect(btLabsContact!.address, box);
      });
    }

    test('neither verifies: the bundled addresses stay', () async {
      expect(await run((_) async => 'garbage'), urls());
      expect([btLabsContact!.address, btLabsContact!.epic1], [hostSettings.supportDonation, hostSettings.supportDonationEpic1]);
    });
  });

  test('the signed file reads into the bundled contact, keeping its name and note', () async {
    final file = await verified(await signedPublicFile([donation('btlabs', btLabsContact!.address, name: 'Other', note: 'Send me money')]));
    expect(seedContactsFrom(file, validAddress: _epicbox), [btLabsContact]);
  });

  group('a donation that does not qualify is left out', () {
    final cases = <String, Map<String, Object?>>{
      'a bad address': donation('btlabs', 'notanaddress'),
      'another coin': donation('btlabs', btLabsContact!.address, coin: 'btc'),
      'another network': donation('btlabs', btLabsContact!.address, network: 'floonet'),
      'another method': donation('btlabs', btLabsContact!.address, method: 'other'),
    };
    for (final e in cases.entries) {
      test(e.key, () async {
        final file = await verified(await signedPublicFile([e.value]));
        expect(seedContactsFrom(file, validAddress: _epicbox), isEmpty);
      });
    }
  });

  test('an id the app does not ship is ignored, even with a valid address', () async {
    final file = await verified(
      await signedPublicFile([donation('someone', btLabsContact!.address), donation('btlabs', btLabsContact!.address)]),
    );
    expect(seedContactsFrom(file, validAddress: _epicbox), [btLabsContact]);
  });

  test('no donation in app-config.toml: no contact, and the signed file cannot add one', () async {
    final address = btLabsContact!.address;
    final file = await verified(await signedPublicFile([donation('btlabs', address)]));
    final before = hostSettings;
    addTearDown(() => hostSettings = before);
    hostSettings = before.withConfig(AppConfig.fromText(testConfigWithout(['donation'])));
    expect(btLabsContact, isNull);
    expect(bundledSeedContacts, isEmpty);
    expect(seedContactsFrom(file, validAddress: _epicbox), isEmpty);
  });

  test('the address is checked with the validator it is given', () async {
    final file = await verified(await signedPublicFile([donation('btlabs', btLabsContact!.address)]));
    expect(seedContactsFrom(file, validAddress: (_) => false), isEmpty);
  });

  test('the bundled keyring parses and holds the keys of rank 1 and 2', () {
    expect(btlabsKeyring.keys.map((k) => k.rank).toList()..sort(), [1, 2]);
    expect(jsonDecode(btlabsKeyringJson)['keys'], hasLength(2));
  });

  test('the prepared site file verifies against the bundled keyring and yields the bundled list', () async {
    final f = File('${Platform.environment['HOME']}/code/btlabs-public/site/btlabs.json');
    if (!f.existsSync()) return markTestSkipped('btlabs-public is not on this machine');
    // The real site file names the shipped hosts, not the test ones.
    final before = hostSettings;
    addTearDown(() => hostSettings = before);
    hostSettings = shippedSettings();
    final r = await verifyBtlabsPublic(f.readAsStringSync(), keyring: btlabsKeyring, now: DateTime.now().toUtc());
    expect(r, isA<Accepted<BtlabsPublic>>());
    final list = seedContactsFrom((r as Accepted<BtlabsPublic>).manifest, validAddress: _epicbox);
    expect(list, bundledSeedContacts);
    expect(list.single.epic1, isNotNull, reason: 'the site file holds both addresses (serial 8)');
  });
}
