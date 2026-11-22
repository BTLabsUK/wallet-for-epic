// SPDX-License-Identifier: Apache-2.0
// The phone seeds the BT Labs contact once per wallet into the shared address book.
import 'dart:io';

import 'package:epic_wallet/src/contact_store.dart';
import 'package:epic_wallet/src/history/meta_store.dart';
import 'package:epic_wallet/src/history/wallet_history.dart';
import 'package:epic_wallet/src/models.dart';
import 'package:epic_wallet/src/seed_contacts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tmp;
  setUp(() async {
    ContactStore.forgetAll();
    tmp = await Directory.systemTemp.createTemp('seed_contacts_');
  });
  tearDown(() async {
    ContactStore.forgetAll();
    await tmp.delete(recursive: true);
  });

  Future<WalletHistory> open(String wallet, ContactStore book) async {
    final dir = Directory('${tmp.path}/$wallet')..createSync();
    return WalletHistory.open(dir.path, Chain.mainnet, contacts: book);
  }

  test('a wallet gets BT Labs once; a deleted one is not added again', () async {
    final book = await ContactStore.open(tmp.path);
    var h = await open('w1', book);
    await h.seedContacts(bundledSeedContacts);
    expect(book.list().map((c) => c.name), ['BT Labs']);
    expect(book.list().single.epicbox, btLabsContact!.address);
    await h.deleteContact(book.list().single.id);
    h.close();
    h = await open('w1', book);
    await h.seedContacts(bundledSeedContacts);
    expect(book.list(), isEmpty);
    h.close();
  });

  test('an edited contact is left alone, a second wallet adds no duplicate', () async {
    final book = await ContactStore.open(tmp.path);
    final h1 = await open('w1', book);
    await h1.seedContacts(bundledSeedContacts);
    final c = book.list().single;
    await book.save(ContactFields(id: c.id, name: 'Edited', epicbox: c.epicbox, note: 'mine'));
    await h1.seedContacts(bundledSeedContacts);
    final h2 = await open('w2', book);
    await h2.seedContacts(bundledSeedContacts);
    expect(book.list().map((c) => c.name), ['Edited']);
    h1.close();
    h2.close();
  });

  test('a book that has the address already gets nothing added', () async {
    final book = await ContactStore.open(tmp.path);
    await book.save(const ContactFields(name: 'Imported', epicbox: 'esWxboBPMgL4RqufRYcGUJ7t6YVWGvyuid6xRM62UkRzSb3jUcNK@box.epic.invalid'));
    final h = await open('w1', book);
    await h.seedContacts(bundledSeedContacts);
    expect(book.list().map((c) => c.name), ['Imported']);
    h.close();
  });

  // A seeded entry whose address moves (BT Labs to epicbox.btlabs.uk, signed btlabs.json
  // serial 6) takes the new address, so Send never names a method it cannot use.
  group('the seeded entry follows a new address', () {
    SeedContact at(String address) => SeedContact(id: 'btlabs', name: 'BT Labs', address: address, note: btLabsContact!.note);
    const key = 'esWxboBPMgL4RqufRYcGUJ7t6YVWGvyuid6xRM62UkRzSb3jUcNK';

    test('untouched: it moves to the new address, also in a wallet seeded before addresses were kept', () async {
      final book = await ContactStore.open(tmp.path);
      final h = await open('w1', book);
      await h.seedContacts([at('$key@epicbox.old.invalid')]);
      await h.seedContacts([at('$key@box.epic.invalid')]);
      expect(book.list().single.epicbox, '$key@box.epic.invalid');
      // A wallet seeded before the address was recorded: only the server moved.
      final legacy = MetaStore.memory();
      await legacy.update((m) => m.seededContacts.add('btlabs'));
      final h2 = WalletHistory(legacy, chain: Chain.mainnet, contacts: book);
      await book.save(book.list().single.copyWith(epicbox: '$key@epicbox.old.invalid'));
      await h2.seedContacts([at('$key@box.epic.invalid')]);
      expect(book.list().single.epicbox, '$key@box.epic.invalid');
      h.close();
      h2.close();
    });

    test('a Link address added: the Epicbox address still moves and the Link address stays; deleted: left alone', () async {
      final book = await ContactStore.open(tmp.path);
      final h = await open('w1', book);
      await h.seedContacts([at('$key@epicbox.old.invalid')]);
      final c = book.list().single;
      await book.save(c.copyWith(http: 'https://wallet.example.org'));
      await h.seedContacts([at('$key@box.epic.invalid')]);
      expect(book.list().single.epicbox, '$key@box.epic.invalid');
      expect(book.list().single.http, 'https://wallet.example.org');
      await h.deleteContact(c.id);
      await h.seedContacts([at('$key@box.epic.invalid')]);
      expect(book.list(), isEmpty);
      h.close();
    });
  });

  // 26.11.5 and earlier seeded BT Labs with its Epicbox address only; a build with the epic1
  // address gives it to that contact when nobody edited it.
  group('an install seeded with one address', () {
    final old = SeedContact(id: 'btlabs', name: 'BT Labs', address: btLabsContact!.address, note: btLabsContact!.note);

    test('untouched: the same contact gains the epic1 link and keeps Epicbox', () async {
      final book = await ContactStore.open(tmp.path);
      var h = await open('w1', book);
      await h.seedContacts([old]);
      final was = book.list().single;
      expect(was.epic1, isNull);
      h.close();
      h = await open('w1', book);
      await h.seedContacts(bundledSeedContacts);
      final now = book.list().single;
      expect([now.id, now.epicbox, now.epic1], [was.id, btLabsContact!.address, btLabsContact!.epic1Link]);
      await h.seedContacts(bundledSeedContacts);
      expect(book.list(), hasLength(1), reason: 'no duplicate');
      h.close();
    });

    test('untouched in a wallet seeded before addresses were kept: it gains the link too', () async {
      final book = await ContactStore.open(tmp.path);
      await book.save(ContactFields(name: old.name, epicbox: old.address, note: old.note));
      final meta = MetaStore.memory();
      await meta.update((m) => m.seededContacts.add('btlabs'));
      final h = WalletHistory(meta, chain: Chain.mainnet, contacts: book);
      await h.seedContacts(bundledSeedContacts);
      expect(book.list().single.epic1, btLabsContact!.epic1Link);
      h.close();
    });

    test('name, note or Link address edited: the contact gains epic1 and keeps the edit', () async {
      final edits = <ContactFields Function(ContactFields)>[
        (c) => ContactFields(id: c.id, name: 'Mine', epicbox: c.epicbox, note: c.note),
        (c) => c.copyWith(note: 'my note'),
        (c) => c.copyWith(http: 'https://wallet.example.org'),
      ];
      for (final (i, edit) in edits.indexed) {
        ContactStore.forgetAll();
        final dir = Directory('${tmp.path}/n$i')..createSync();
        final book = await ContactStore.open(dir.path);
        final h = await WalletHistory.open(dir.path, Chain.mainnet, contacts: book);
        await h.seedContacts([old]);
        final edited = edit(book.list().single);
        await book.save(edited);
        await h.seedContacts(bundledSeedContacts);
        expect(book.list().single, edited.copyWith(epic1: btLabsContact!.epic1Link), reason: 'edit $i');
        h.close();
      }
    });

    test('an address changed by hand: left alone, no epic1', () async {
      final edits = <ContactFields Function(ContactFields)>[
        (c) => c.copyWith(epicbox: 'esWxboBPMgL4RqufRYcGUJ7t6YVWGvyuid6xRM62UkRzSb3jUcNK@mine.invalid'),
      ];
      for (final (i, edit) in edits.indexed) {
        ContactStore.forgetAll();
        final dir = Directory('${tmp.path}/e$i')..createSync();
        final book = await ContactStore.open(dir.path);
        final h = await WalletHistory.open(dir.path, Chain.mainnet, contacts: book);
        await h.seedContacts([old]);
        final edited = edit(book.list().single);
        await book.save(edited);
        await h.seedContacts(bundledSeedContacts);
        expect(book.list().single, edited, reason: 'edit $i');
        h.close();
      }
    });

    test('deleted: it stays gone', () async {
      final book = await ContactStore.open(tmp.path);
      final h = await open('w1', book);
      await h.seedContacts([old]);
      await h.deleteContact(book.list().single.id);
      await h.seedContacts(bundledSeedContacts);
      expect(book.list(), isEmpty);
      h.close();
    });
  });

  test('a new wallet gets both addresses; a new epic1 address follows an untouched contact', () async {
    const other =
        'epic1w2zaxfn8uw8mjgts6zfvfv3fegq7w9aaw2zaxfn8uw8mjgts6zfvfv3fegq7w9aaw2zaxfn8uw8mjgts6zfvfv3fegq7w9aaw2zaxfn8uw8mjgts6zfvfv3fegq7w9aawzzu2j';
    final book = await ContactStore.open(tmp.path);
    final h = await open('w1', book);
    await h.seedContacts(bundledSeedContacts);
    expect([book.list().single.epicbox, book.list().single.epic1], [btLabsContact!.address, btLabsContact!.epic1Link]);
    final s = btLabsContact!;
    await h.seedContacts([SeedContact(id: s.id, name: s.name, address: s.address, epic1: other, note: s.note)]);
    expect(book.list().single.epic1, 'epic:$other');
    h.close();
  });
}
