// SPDX-License-Identifier: Apache-2.0
/// Notes, contacts, imported records and history files of one open wallet, over the archive in
/// `meta_store.dart`. The core-neutral half of the old core's `Session` history calls: the
/// session hands in the live rows and does the sealing.
library;

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../contact_label.dart';
import '../contact_store.dart';
import '../legacy/gui_contacts.dart';
import '../recipient.dart';
import '../sealed_file.dart';
import '../seed_contacts.dart';
import '../wallet_service.dart';
import 'domain_check_book.dart';
import 'export.dart';
import 'merge.dart';
import 'meta_store.dart';
import 'relay_move_book.dart';
import 'tx_rates.dart';

/// Public fingerprint of a wallet's seed, as the old core writes it in a history file: SHA-256
/// of the text of its Epicbox key (the part of [epicboxAddress] before `@`), first 16 bytes.
String walletFingerprint(String epicboxAddress) {
  final key = epicboxAddress.split('@').first;
  final digest = sha256.convert(utf8.encode(key)).bytes;
  return [for (final b in digest.take(16)) b.toRadixString(16).padLeft(2, '0')]
      .join();
}

String _randomHex(int bytes) {
  final r = Random.secure();
  return [
    for (var i = 0; i < bytes; i++)
      r.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}

WalletError _invalid(String message) =>
    WalletError(kind: WalletErrorKind.invalidArgument, message: message);

Contact _contact(ContactRec c) => Contact(
  id: c.id,
  name: c.name,
  epicbox: c.epicbox,
  http: c.http,
  tor: c.tor,
  epic1: c.epic1,
  note: c.note,
  label: ContactLabel.fromStored(c.label),
);

Contact _fromShared(ContactFields c) => Contact(
  id: c.id,
  name: c.name,
  epicbox: c.epicbox,
  http: c.http,
  tor: c.tor,
  epic1: c.epic1,
  note: c.note,
  label: c.label,
);

ContactRec _recOf(ContactFields c) => ContactRec(
  id: c.id,
  name: c.name,
  epicbox: c.epicbox,
  http: c.http,
  tor: c.tor,
  epic1: c.epic1,
  note: c.note,
  label: c.label.stored,
);

bool _sameLink(String a, String b) => a.trim().toLowerCase() == b.trim().toLowerCase();

String? _trimmed(String? s) {
  final t = s?.trim();
  return t == null || t.isEmpty ? null : t;
}

/// Address checks by the address's shape only, for a backup imported without the wallet's
/// own ([WalletHistory.importPayload]): its contacts were checked when they were saved.
final AddressChecks shapeAddressChecks = AddressChecks(
  epicbox: (a) => parseRecipient(a).kind == RecipientKind.epicbox && a.contains('@'),
  onion: (a) => parseRecipient(a).kind == RecipientKind.tor,
);

/// [c]'s addresses, trimmed.
List<String> _addressesOf(String? epicbox, String? http, String? tor, [String? epic1]) => [
  for (final a in [epicbox, http, tor, epic1]) ?_trimmed(a),
];

/// The same wallet's address: an Epicbox key at any relay, anything else in any case.
String _addressKey(String a) => a.trim().toLowerCase().split('@').first;

bool _sharesAddress(ContactRec c, ContactFields e) {
  final theirs = {for (final a in _addressesOf(c.epicbox, c.http, c.tor, c.epic1)) _addressKey(a)};
  return _addressesOf(e.epicbox, e.http, e.tor, e.epic1).any((a) => theirs.contains(_addressKey(a)));
}

/// Brings a backup's [theirs] into [book] by the contacts file's rules ([planGuiContacts]):
/// nothing saved is changed, a contact holding one of the addresses gains the kinds and the
/// note it lacks, a new one keeps the backup's id when it is free. A contact without an address
/// (a pairing's) comes in by its id, which the pairing names; one with an epic1 link gives it
/// to the contact of that id when that one has none, and otherwise comes in as the contacts
/// file's rows do, so a different link is kept beside the saved one. An entry the app put in from
/// [stock] and the user never edited holds nothing of theirs: the backup's copy of that
/// contact (its name, note and label) replaces it. Returns the contacts added or given something.
int mergeBackupContacts(
  List<ContactFields> book,
  Iterable<ContactRec> theirs,
  AddressChecks checks, {
  Iterable<SeedContact> stock = const [],
}) {
  var n = 0;
  for (var i = 0; i < book.length; i++) {
    final e = book[i];
    final box = e.epicbox;
    if (box == null || e.http != null || e.tor != null) continue;
    // The seed's epic1 link, or none (a seed written before epic1), is still the app's.
    bool stockOf(SeedContact s) =>
        s.name == e.name && s.note == e.note && _addressKey(s.address) == _addressKey(box) && (e.epic1 == null || e.epic1 == s.epic1Link);
    if (!stock.any(stockOf)) continue;
    final from = theirs.where((c) => c.name.trim().isNotEmpty && _sharesAddress(c, e)).firstOrNull;
    if (from == null) continue;
    final next = ContactFields(
      id: e.id,
      name: from.name.trim(),
      epicbox: box,
      epic1: e.epic1,
      note: _trimmed(from.note),
      label: ContactLabel.fromStored(from.label),
    );
    if (next == e) continue;
    book[i] = next;
    n++;
  }
  final withAddress = <ContactRec>[];
  for (final c in theirs) {
    if (c.name.trim().isEmpty) continue;
    if (_addressesOf(c.epicbox, c.http, c.tor).isNotEmpty) {
      withAddress.add(c);
      continue;
    }
    final link = _trimmed(c.epic1);
    final i = c.id.isEmpty ? -1 : book.indexWhere((e) => e.id == c.id);
    if (link != null && checks.epic1(link)) {
      // A pairing's contact that gained a link: the link joins it, or, for another link, comes
      // in beside it.
      final have = i < 0 ? null : book[i].epic1;
      if (i >= 0 && have == null) {
        book[i] = book[i].copyWith(epic1: link);
        n++;
      } else if (have == null || !_sameLink(have, link)) {
        withAddress.add(c);
      }
      continue;
    }
    if (c.id.isEmpty || i >= 0) continue;
    book.add(ContactFields(id: c.id, name: c.name.trim(), note: _trimmed(c.note), label: ContactLabel.fromStored(c.label)));
    n++;
  }
  final plan = planGuiContacts(
    [
      for (final c in withAddress)
        GuiContactRow(name: c.name, externalOne: c.epicbox, externalTwo: c.http, onion: c.tor, epic1: c.epic1, note: c.note, label: ContactLabel.fromStored(c.label)),
    ],
    book,
    checks,
  );
  for (final u in plan.update) {
    final i = book.indexWhere((e) => e.id == u.id);
    if (i < 0) continue;
    book[i] = u;
    n++;
  }
  for (final a in plan.add) {
    final from = withAddress.where((c) => _sharesAddress(c, a)).firstOrNull;
    final id = from == null || from.id.isEmpty || book.any((e) => e.id == from.id) ? _randomHex(16) : from.id;
    book.add(a.copyWith(id: id));
    n++;
  }
  return n;
}

/// The ids in [book] of the contacts [payload] starred: the same id holding the same
/// addresses, else the contact holding one of them.
Set<String> _favouritesIn(HistoryPayload payload, List<ContactFields> book) => {
  for (final id in payload.favourites)
    if (payload.contacts.where((c) => c.id == id).firstOrNull case final c?)
      if ((book.where((e) => e.id == c.id && (_addressesOf(c.epicbox, c.http, c.tor).isEmpty || _sharesAddress(c, e))).firstOrNull ??
              book.where((e) => _sharesAddress(c, e)).firstOrNull)
          case final local?)
        local.id,
};

ContactFields _fieldsOfRec(ContactRec c) =>
    ContactFields(id: c.id, name: c.name, epicbox: c.epicbox, http: c.http, tor: c.tor, epic1: c.epic1, note: c.note, label: ContactLabel.fromStored(c.label));

class WalletHistory {
  /// With [contacts], the address book is that store, shared by every wallet on the device
  /// (`contact_store.dart`), and this wallet's archive no longer holds it; without, the
  /// archive's own list (tests, and what older builds wrote).
  WalletHistory(this._store, {required this.chain, ContactStore? contacts})
    : _shared = contacts;

  /// History kept in memory only, for a session with no data directory (tests).
  WalletHistory.memory({this.chain = Chain.mainnet, ContactStore? contacts})
    : _store = MetaStore.memory(),
      _shared = contacts;

  /// Opens the archive in [dataDir]: sealed by [sealer] for the wallet [walletId] when given
  /// (`MetaStore.open`).
  static Future<WalletHistory> open(
    String dataDir,
    Chain chain, {
    ContactStore? contacts,
    AppDataSealer? sealer,
    String? walletId,
  }) async => WalletHistory(
    await MetaStore.open(dataDir, sealer: sealer, walletId: walletId),
    chain: chain,
    contacts: contacts,
  );

  final ContactStore? _shared;

  /// False while the shared book is closed to this wallet (no key to it yet): [contacts] is
  /// then empty because nothing could be read, not because there are none.
  bool get contactsAvailable => _shared?.available ?? true;

  final MetaStore _store;

  /// The wallet's chain, named in exports and checked on import.
  final Chain chain;

  Meta get meta => _store.snapshot;

  void close() => _store.close();

  /// [live] merged with the archive, newest first.
  List<MergedTx> merged(List<TxEntry> live) => mergeHistory(live, meta);

  List<TxEntry> transactions(List<TxEntry> live) => [
    for (final m in merged(live)) m.tx,
  ];

  /// Sets or clears the note of the transaction with [key]. The note replaces any note the
  /// transaction had under another of its keys, but never one the other side of a self-send
  /// carries.
  Future<void> setNote(List<TxEntry> live, String key, String? note) {
    final text = note?.trim();
    final rows = merged(live);
    final shared = sharedAliases(rows);
    final aliases = [
      for (final a
          in rows.where((m) => m.key == key).firstOrNull?.aliases ?? [key])
        if (a == key || !shared.contains(a)) a,
    ];
    return _store.update((m) {
      aliases.forEach(m.notes.remove);
      if (text != null && text.isNotEmpty) m.notes[key] = text;
    });
  }

  /// The keys [key]'s data may sit under: the key and every alias of its row no other row
  /// carries.
  List<String> _ownAliases(List<MergedTx> rows, String key) {
    final shared = sharedAliases(rows);
    return [
      for (final a
          in rows.where((m) => m.key == key).firstOrNull?.aliases ?? [key])
        if (a == key || !shared.contains(a)) a,
    ];
  }

  /// Takes [key]'s manual record out of [m], from under the key or an alias, so a change
  /// stores it under the key alone. A new one when there is none.
  static ManualRec _takeManual(Meta m, List<String> aliases) {
    ManualRec? found;
    for (final a in aliases) {
      final r = m.manual.remove(a);
      found ??= r;
    }
    return found ?? ManualRec();
  }

  static void _putManual(Meta m, String key, ManualRec rec) {
    if (!rec.isEmpty) m.manual[key] = rec;
  }

  int _nowUnix(DateTime? now) =>
      (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;

  /// Sets or removes (null or blank) the label of the transaction with [key]. At most
  /// [txLabelMaxLength] characters are kept.
  Future<void> setLabel(
    List<TxEntry> live,
    String key,
    String? label, {
    DateTime? now,
  }) {
    var text = label?.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (text != null && text.runes.length > txLabelMaxLength) {
      text = String.fromCharCodes(text.runes.take(txLabelMaxLength));
    }
    final aliases = _ownAliases(merged(live), key);
    return _store.update((m) {
      final rec = _takeManual(m, aliases);
      final value = text == null || text.isEmpty ? null : text;
      if (rec.label != value) rec.editedAtUnix = _nowUnix(now);
      rec.label = value;
      _putManual(m, key, rec);
    });
  }

  /// Sets who paid, how and the note of the restored row [key]; each null or blank clears
  /// its field. Refused for any other row: what the wallet recorded is never overwritten.
  Future<void> setDetails(
    List<TxEntry> live,
    String key, {
    String? counterparty,
    String? transport,
    String? note,
    DateTime? now,
  }) {
    final rows = merged(live);
    final row = rows.where((m) => m.key == key).firstOrNull;
    if (row == null || row.source != TxSource.restored) {
      throw _invalid('only a payment found by a scan takes details');
    }
    String? some(String? s) {
      final t = s?.trim();
      return t == null || t.isEmpty ? null : t;
    }

    final via = some(transport);
    if (via != null && !txTransports.contains(via)) {
      throw _invalid('unknown method $via');
    }
    final from = some(counterparty), text = some(note);
    final aliases = _ownAliases(rows, key);
    return _store.update((m) {
      final rec = _takeManual(m, aliases);
      final notes = [for (final a in aliases) m.notes.remove(a)];
      final before = (rec.counterparty, rec.transport, notes.nonNulls.firstOrNull);
      rec
        ..counterparty = from
        ..transport = via;
      if (before != (from, via, text)) rec.editedAtUnix = _nowUnix(now);
      if (text != null) m.notes[key] = text;
      _putManual(m, key, rec);
    });
  }

  /// Address book, sorted by name.
  List<Contact> contacts() {
    final shared = _shared;
    if (shared != null) return [for (final c in shared.list()) _fromShared(c)];
    return [for (final c in meta.contacts) _contact(c)]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  /// Adds (empty `id`) or replaces a contact. It needs a name and at least one address; each
  /// address is kept in its kind's field ([Contact.epicbox], [Contact.http], [Contact.tor],
  /// [Contact.epic1]).
  Future<Contact> saveContact(Contact contact) async {
    final name = contact.name.trim();
    final epicbox = _trimmed(contact.epicbox);
    final http = _trimmed(contact.http);
    final tor = _trimmed(contact.tor);
    final epic1 = _trimmed(contact.epic1);
    if (name.isEmpty) throw _invalid('the contact needs a name');
    // No address: a contact a pairing pays (RFC 0002, the mailbox is never an address).
    // Whether an address is valid is each screen's check, with the core's validators. Nothing
    // here reaches out.
    final isNew = contact.id.trim().isEmpty;
    final shared = _shared;
    if (shared != null) {
      return _fromShared(
        await shared.save(
          ContactFields(
            id: contact.id.trim(),
            name: name,
            epicbox: epicbox,
            http: http,
            tor: tor,
            epic1: epic1,
            note: _trimmed(contact.note),
            label: contact.label,
          ),
        ),
      );
    }
    final rec = ContactRec(
      id: isNew ? _randomHex(16) : contact.id.trim(),
      name: name,
      epicbox: epicbox,
      http: http,
      tor: tor,
      epic1: epic1,
      note: _trimmed(contact.note),
      label: contact.label.stored,
    );
    await _store.update((m) {
      final i = m.contacts.indexWhere((c) => c.id == rec.id);
      if (i >= 0) {
        m.contacts[i] = rec;
      } else if (isNew) {
        m.contacts.add(rec);
      } else {
        throw _invalid('no contact with id ${rec.id}');
      }
    });
    return _contact(rec);
  }

  Future<void> deleteContact(String id) async {
    await (_shared?.delete(id) ?? _store.update((m) => m.contacts.removeWhere((c) => c.id == id)));
    if (meta.favourites.contains(id)) await setFavourite(id, false);
  }

  /// Gives this wallet each of [seeds] once, in the shared book: a seed the wallet already
  /// had is not added again (a deleted one never comes back), and a contact with one of the
  /// seed's addresses already in the book becomes the seed (nothing added). A seed's entry
  /// the user left untouched follows new addresses (the signed btlabs.json's, or an epic1
  /// address a newer app ships), as on the desktop; an edited one is left alone. Does nothing
  /// without the shared book.
  Future<void> seedContacts(List<SeedContact> seeds) async {
    final shared = _shared;
    // A closed book is not written; the seeds come with the next wallet that opens it.
    if (shared == null || !shared.available) return;
    for (final s in seeds) {
      if (meta.seededContacts.contains(s.id)) {
        await _followSeed(shared, s);
        continue;
      }
      final link = s.epic1Link;
      final same = shared.list().where((c) => c.epicbox == s.address || (link != null && c.epic1 == link)).firstOrNull;
      if (same == null) await shared.save(ContactFields(name: s.name, epicbox: s.address, epic1: link, note: s.note));
      // An entry already there is recorded with the epic1 link it has: one without the seed's
      // gains it on the next open when it is untouched.
      final wrote = same == null ? link : same.epic1;
      await _store.update((m) {
        m.seededContacts.add(s.id);
        m.seededAddresses[s.id] = s.address;
        if (wrote != null) m.seededEpic1[s.id] = wrote;
      });
    }
  }

  /// Moves the book entry of the seed [s] to its addresses now. Its addresses untouched: its
  /// Epicbox address the one this wallet last wrote (or the seed's), and its epic1 link the one
  /// this wallet last wrote (none for a seed written before epic1) or the seed's. A name, note,
  /// HTTP or Tor address the user set stays as it is; an address the user changed by hand is no
  /// longer the seed's, so the entry is left alone. A wallet seeded before the Epicbox address was
  /// recorded knows none: there the entry follows when only the server moved (same key). A
  /// seed without epic1 leaves the entry's as it is.
  Future<void> _followSeed(ContactStore shared, SeedContact s) async {
    final was = meta.seededAddresses[s.id];
    final wasLink = meta.seededEpic1[s.id];
    final link = s.epic1Link;
    if (was == s.address && (link == null || wasLink == link)) return;
    String key(String a) => a.split('@').first;
    bool boxUntouched(String box) {
      if (box == s.address) return true;
      return was != null ? box == was : key(box) == key(s.address);
    }

    final entry = shared.list().where((c) {
      final box = c.epicbox;
      if (box == null) return false;
      return boxUntouched(box) && (c.epic1 == wasLink || (link != null && c.epic1 == link));
    }).firstOrNull;
    if (entry != null && (entry.epicbox != s.address || (link != null && entry.epic1 != link))) {
      await shared.save(entry.copyWith(epicbox: s.address, epic1: link)); // name and note stay the user's
    }
    final book = shared.list();
    final boxThere = entry != null || book.any((c) => c.epicbox == s.address);
    final linkThere = link != null && (entry != null || book.any((c) => c.epic1 == link));
    if (boxThere || linkThere) {
      await _store.update((m) {
        if (boxThere) m.seededAddresses[s.id] = s.address;
        if (linkThere) m.seededEpic1[s.id] = link;
      });
    }
  }

  /// The last sync's record ([Meta.lastActivity]).
  LastActivity? get lastActivity => meta.lastActivity;

  /// Saves that the wallet synced to [height] at [at].
  Future<void> recordActivity(DateTime at, BigInt height) =>
      _store.update((m) => m.lastActivity = LastActivity(atUnix: at.toUtc().millisecondsSinceEpoch ~/ 1000, height: height));

  /// Saves how the epic1 exchanges of [slateIds] went ([Meta.epic1Payments]); keeps a mark
  /// already there.
  Future<void> recordEpic1(Iterable<String> slateIds, Epic1Via via) async {
    final add = {for (final id in slateIds) if (!meta.epic1Payments.containsKey(id)) id};
    if (add.isEmpty) return;
    await _store.update((m) {
      for (final id in add) {
        m.epic1Payments.putIfAbsent(id, () => via.stored);
      }
    });
  }

  /// The stored answer to the request for anyone paid under [slateId] ([Meta.requestAnswers]).
  String? requestAnswer(String slateId) => meta.requestAnswers[slateId];

  /// Saves [json], the answer to the request paid under [slateId], and drops the answers of
  /// payments not in [waiting], which no longer wait for whoever asked.
  Future<void> putRequestAnswer(String slateId, String json, {required Set<String> waiting}) =>
      _store.update((m) {
        m.requestAnswers.removeWhere((id, _) => id != slateId && !waiting.contains(id));
        m.requestAnswers[slateId] = json;
      });

  /// Saves [rate] against the payments [slateIds] ([Meta.paymentRates]); keeps a rate already
  /// there.
  Future<void> recordRates(Iterable<String> slateIds, PaymentRate rate) async {
    final add = {for (final id in slateIds) if (!meta.paymentRates.containsKey(id)) id};
    if (add.isEmpty) return;
    await _store.update((m) {
      for (final id in add) {
        m.paymentRates.putIfAbsent(id, () => rate);
      }
    });
  }

  /// The contacts' relay moves, over this wallet's meta file ([Meta.relayMoves]).
  MoveLog relayMoveLog() => MetaMoveLog(_store);

  /// The contacts' domain checks, over this wallet's meta file ([Meta.domainChecks]).
  DomainCheckLog domainCheckLog() => MetaDomainCheckLog(_store);

  /// Ids of the contacts this wallet starred ([Meta.favourites]).
  Set<String> favourites() => {...meta.favourites};

  /// Stars or unstars the contact [id] in this wallet only.
  Future<void> setFavourite(String id, bool favourite) => _store.update((m) {
    favourite ? m.favourites.add(id) : m.favourites.remove(id);
  });

  /// What this install recorded of the invoice it approved under [slateId], or null.
  PaidInvoiceRec? paidInvoiceRecord(String slateId) =>
      meta.paidInvoices[slateId];

  /// Records how the reply of the invoice [slateId] went, replacing what was kept.
  Future<void> putPaidInvoice(
    String slateId,
    InvoiceStatus status, {
    String? kernelExcess,
  }) => _store.update(
    (m) => m.paidInvoices[slateId] = PaidInvoiceRec(
      status: status,
      kernelExcess: kernelExcess,
    ),
  );

  /// Moves the paid invoice [slateId] to [status], keeping [kernelExcess] once known. Returns
  /// false when this install paid no invoice under that id.
  Future<bool> setPaidInvoiceStatus(
    String slateId,
    InvoiceStatus status, {
    String? kernelExcess,
  }) => _store.update((m) {
    final r = m.paidInvoices[slateId];
    if (r == null) return false;
    r.status = status;
    r.kernelExcess = kernelExcess ?? r.kernelExcess;
    return true;
  });

  /// The state recorded for the invoice this wallet issued under [slateId], or null when
  /// none was: LEPIC's transaction then says what it can.
  IssuedInvoiceState? issuedInvoiceState(String? slateId) =>
      slateId == null ? null : meta.issuedInvoices[slateId]?.state;

  /// Records a newly issued invoice as waiting, with how it was [shared] when that is known,
  /// and its text [json] ([Meta.requestFiles]) to save or show again while it waits. Drops
  /// the texts of invoices that no longer wait.
  Future<void> putIssuedInvoice(String slateId, {RequestShared? shared, String? json}) => _store.update((m) {
    m.issuedInvoices[slateId] = IssuedInvoiceRec(state: IssuedInvoiceState.waiting);
    if (shared != null) m.requestShared[slateId] = shared.name;
    m.requestFiles.removeWhere((id, _) => m.issuedInvoices[id]?.state != IssuedInvoiceState.waiting);
    if (json != null) m.requestFiles[slateId] = json;
  });

  /// The invoice text of the request for anyone [slateId] while it waits to be paid
  /// ([Meta.requestFiles]); null once settled or when it was not kept.
  String? requestFile(String slateId) =>
      issuedInvoiceState(slateId) == IssuedInvoiceState.waiting ? meta.requestFiles[slateId] : null;

  /// How the request for anyone [slateId] was shared ([Meta.requestShared]); null when not
  /// recorded.
  RequestShared? requestShared(String? slateId) =>
      slateId == null ? null : RequestShared.fromStored(meta.requestShared[slateId]);

  /// Moves the issued invoice [slateId] from waiting, or from no record, to [state]. Every
  /// other state is final, so a late event never turns a paid invoice into an expired one
  /// and a repeated one changes nothing. Returns whether it moved.
  Future<bool> settleIssuedInvoice(String slateId, IssuedInvoiceState state) =>
      _store.update((m) {
        final r = m.issuedInvoices[slateId];
        if (state == IssuedInvoiceState.waiting ||
            (r != null && r.state != IssuedInvoiceState.waiting)) {
          return false;
        }
        m.issuedInvoices[slateId] = IssuedInvoiceRec(state: state);
        m.requestFiles.remove(slateId);
        return true;
      });

  /// What an export of this wallet carries. A row a scan rebuilt with nothing added by the
  /// user comes back by itself after a restore, so it is left out.
  HistoryPayload exportPayload(
    List<TxEntry> live, {
    required String walletFp,
    required String appVersion,
    BigInt? lastConfirmedHeight,
    DateTime? now,
  }) => HistoryPayload(
    chain: chainName(chain),
    walletFp: walletFp,
    exportedAtUnix: (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000,
    appVersion: appVersion,
    lastConfirmedHeight: lastConfirmedHeight,
    txs: [
      for (final m in merged(live))
        if (!(m.source == TxSource.restored &&
            m.note == null &&
            m.manualFields.isEmpty))
          toRecord(m),
    ],
    contacts: switch (_shared) {
      final shared? => [for (final c in shared.list()) _recOf(c)],
      null => [for (final c in meta.contacts) ContactRec.fromJson(c.toJson())],
    },
    // Stars of contacts the file carries; the book is shared, the star is this wallet's.
    favourites: [
      for (final id in meta.favourites)
        if ((_shared?.list().map((c) => c.id) ?? meta.contacts.map((c) => c.id)).contains(id)) id,
    ],
    issuedInvoices: {
      for (final e in meta.issuedInvoices.entries) e.key: IssuedInvoiceRec.fromJson(e.value.toJson()),
    },
    paidInvoices: {
      for (final e in meta.paidInvoices.entries) e.key: PaidInvoiceRec.fromJson(e.value.toJson()),
    },
  );

  /// Merges an opened history file of this wallet into the archive. A record known from an
  /// earlier import takes only what this file adds, so a second import changes nothing.
  ///
  /// What the user entered here (labels, notes, a restored row's sender and method) wins per
  /// field: the file fills only empty ones. Where it has another value, the field is a
  /// conflict. With [useBackup] null and any conflict, nothing is written and the report says
  /// `applied: false`; with [useBackup] (by [ImportConflict.id]) true takes the file's value,
  /// anything else keeps the user's and remembers the file's, so it never asks again.
  ///
  /// Its contacts come in by the contacts file's rules ([mergeBackupContacts]) with [checks]
  /// (by shape when none are given), and its stars go to the contacts they became.
  Future<ImportReport> importPayload(
    HistoryPayload payload,
    List<TxEntry> live, {
    required String walletFp,
    Map<String, bool>? useBackup,
    DateTime? now,
    AddressChecks? checks,
  }) async {
    final addressChecks = checks ?? shapeAddressChecks;
    if (payload.chain != chainName(chain)) {
      throw _invalid(historyOtherChain);
    }
    if (payload.walletFp != walletFp) throw _invalid(historyOtherWallet);
    final shown = merged(live);
    final at = _nowUnix(now);
    if (useBackup == null) {
      final trial = _importInto(meta.copy(), payload, live, shown, null, at, addressChecks);
      if (trial.conflicts.isNotEmpty) return trial;
    }
    final report = await _store.update(
      (m) => _importInto(m, payload, live, shown, useBackup ?? const {}, at, addressChecks),
    );
    final shared = _shared;
    if (shared == null || !report.applied) return report;
    // The file's contacts go to the shared address book, by the same rule.
    final added = await shared.update((list) => mergeBackupContacts(list, payload.contacts, addressChecks, stock: bundledSeedContacts));
    final stars = _favouritesIn(payload, shared.list());
    final starred = stars.isEmpty
        ? 0
        : await _store.update((m) {
            final before = m.favourites.length;
            m.favourites.addAll(stars);
            return m.favourites.length - before;
          });
    return report.copyWith(contactsAdded: added, starsAdded: starred);
  }

  /// The import itself, on [m]. With [useBackup] null it only finds conflicts: the report
  /// has them, `applied: false`, and [m] is a copy to throw away.
  ImportReport _importInto(
    Meta m,
    HistoryPayload payload,
    List<TxEntry> live,
    List<MergedTx> shown,
    Map<String, bool>? useBackup,
    int now,
    AddressChecks checks,
  ) {
    var merged = 0, added = 0, skipped = 0, contactsAdded = 0;
    var details = 0, starsAdded = 0;
    // Records whose user fields are applied once the rows are merged with the new records,
    // with the key of the row a record not kept in the archive goes to.
    final userData = <(Record, String?, {bool userOnly})>[];
    for (final r in payload.txs) {
      final identified =
          r.slateId != null ||
          r.kernelExcess != null ||
          r.outputCommits.isNotEmpty;
      if (!identified) {
        // A row a scan rebuilt, from a file with no commitments: it goes to the one scan row
        // of the same kind, block and amounts.
        userData.add((r, _scanRowFor(r, shown), userOnly: true));
        continue;
      }
      // A row a scan rebuilt, found again here by its commitments: only what the user added
      // travels; a record would turn the row into history from a backup.
      if (r.slateId == null && r.kernelExcess == null) {
        final row = shown
            .where(
              (t) =>
                  t.source == TxSource.restored &&
                  t.outputCommits.any(r.outputCommits.contains),
            )
            .firstOrNull;
        if (row != null) {
          userData.add((r, row.key, userOnly: true));
          continue;
        }
      }
      r.exportedAtUnix = payload.exportedAtUnix;
      userData.add((r, null, userOnly: false));
      final existing = m.records.where((e) => e.sameTx(r)).firstOrNull;
      if (existing != null) {
        // Known from an earlier import: take what this file adds.
        if (existing.mergeFrom(r)) {
          merged++;
        } else {
          skipped++;
        }
        continue;
      }
      final isLive = shown.any((t) => t.id != null && recordMatches(r, t));
      if (isLive) {
        merged++;
      } else {
        added++;
      }
      m.records.add(r.withoutUserFields());
    }

    // The rows as they will show, so a record's user data lands on the row it now describes.
    final rows = mergeHistory(live, m);
    final shared = sharedAliases(rows);
    final conflicts = <ImportConflict>[];
    var replaced = 0;
    for (final (r, key, :userOnly) in userData) {
      final row = !userOnly
          ? _rowOf(r, rows)
          : key == null
          ? null
          : rows.where((t) => t.key == key || t.aliases.contains(key)).firstOrNull;
      if (row == null) {
        if (userOnly) skipped++;
        continue;
      }
      final aliases = [
        for (final a in row.aliases)
          if (a == row.key || !shared.contains(a)) a,
      ];
      final rec = _takeManual(m, aliases);
      final userNote = [for (final a in aliases) m.notes[a]].nonNulls.firstOrNull;
      final theirsManual = {
        for (final f in r.userFields) ?userFieldFrom(f),
        // A label is the user's by definition.
        ManualField.label,
      };
      final restored = row.source == TxSource.restored;
      var filled = false;

      String? clean(String? s) {
        final t = s?.trim();
        return t == null || t.isEmpty ? null : t;
      }

      final hash = declinedHash;

      /// One field: fill when empty, else a conflict unless equal or declined before.
      void field(
        ManualField f,
        String? mine,
        String? theirs,
        void Function(String value) write,
      ) {
        if (theirs == null || mine == theirs) return;
        if (mine == null) {
          write(theirs);
          filled = true;
          if (f == ManualField.counterparty || f == ManualField.transport) details++;
          return;
        }
        if (rec.declined[f.name] == hash(theirs)) return;
        final c = ImportConflict(
          key: row.key,
          field: f,
          mine: mine,
          theirs: theirs,
          timeUnix: row.timeUnix,
          amount: netAmount(row.tx),
        );
        if (useBackup == null) {
          conflicts.add(c);
        } else if (useBackup[c.id] == true) {
          write(theirs);
          rec.declined.remove(f.name);
          replaced++;
        } else {
          rec.declined[f.name] = hash(theirs);
        }
      }

      final editedAt = r.userEditedAtUnix ?? now;
      field(ManualField.label, clean(rec.label), clean(r.label), (v) {
        rec.label = v;
        rec.editedAtUnix = editedAt;
      });
      if (restored && theirsManual.contains(ManualField.counterparty)) {
        field(
          ManualField.counterparty,
          clean(rec.counterparty),
          clean(r.counterparty),
          (v) {
            rec.counterparty = v;
            rec.editedAtUnix = editedAt;
          },
        );
      }
      if (restored && theirsManual.contains(ManualField.transport)) {
        final via = clean(r.transport);
        field(
          ManualField.transport,
          clean(rec.transport),
          via != null && txTransports.contains(via) ? via : null,
          (v) {
            rec.transport = v;
            rec.editedAtUnix = editedAt;
          },
        );
      }
      // A note the user typed here against the file's; with none here, the record's note
      // shows by itself, unless no record is kept for the row.
      final theirNote = clean(r.note);
      if (userNote != null || userOnly) {
        field(ManualField.note, userNote, theirNote, (v) {
          for (final a in aliases) {
            m.notes.remove(a);
          }
          m.notes[row.key] = v;
        });
      }
      _putManual(m, row.key, rec);
      if (userOnly) {
        if (filled) {
          merged++;
        } else {
          skipped++;
        }
      }
    }

    // The file's contacts by the contacts file's rules; with the shared address book,
    // [importPayload] adds them there.
    if (_shared == null) {
      final book = [for (final c in m.contacts) _fieldsOfRec(c)];
      contactsAdded = mergeBackupContacts(book, payload.contacts, checks, stock: bundledSeedContacts);
      m.contacts
        ..clear()
        ..addAll([for (final c in book) _recOf(c)]);
      final before = m.favourites.length;
      m.favourites.addAll(_favouritesIn(payload, book));
      starsAdded = m.favourites.length - before;
    }
    // Notes and labels the rows show now and had nowhere before, whether the file's record
    // carries them or they landed on a row from its user fields.
    final after = mergeHistory(live, m);
    int gained(String? Function(MergedTx t) field) {
      final had = {
        for (final t in shown)
          if (field(t) != null) ...{t.key, ...t.aliases},
      };
      return after.where((t) => field(t) != null && !{t.key, ...t.aliases}.any(had.contains)).length;
    }

    final notes = gained((t) => t.note);
    final labels = gained((t) => t.label);
    // What became of the invoices: what this install recorded wins, the file fills the rest.
    var invoices = 0;
    for (final e in payload.issuedInvoices.entries) {
      if (m.issuedInvoices.containsKey(e.key)) continue;
      m.issuedInvoices[e.key] = IssuedInvoiceRec.fromJson(e.value.toJson());
      invoices++;
    }
    for (final e in payload.paidInvoices.entries) {
      if (m.paidInvoices.containsKey(e.key)) continue;
      m.paidInvoices[e.key] = PaidInvoiceRec.fromJson(e.value.toJson());
      invoices++;
    }
    return ImportReport(
      merged: merged,
      added: added,
      skipped: skipped,
      contactsAdded: contactsAdded,
      conflicts: useBackup == null ? conflicts : const [],
      applied: useBackup != null || conflicts.isEmpty,
      replaced: replaced,
      notesAdded: notes,
      labelsAdded: labels,
      detailsAdded: details,
      invoicesAdded: invoices,
      starsAdded: starsAdded,
      walletName: payload.walletName,
      settings: payload.settings,
    );
  }

  /// Fields where the old wallet's history, now imported, records another sender or method
  /// than the user typed for the payment while it was a scan-found one. The recorded value
  /// shows until the user chooses; [ImportConflict.theirs] is the old wallet's. Labels and
  /// notes never conflict: the old wallet has none.
  List<ImportConflict> legacyConflicts(List<TxEntry> live) {
    final rows = merged(live);
    final shared = sharedAliases(rows);
    final bare = meta.copy()..manual.clear();
    final recorded = {for (final t in mergeHistory(live, bare)) t.key: t};
    final out = <ImportConflict>[];
    String? clean(String? s) {
      final t = s?.trim();
      return t == null || t.isEmpty ? null : t;
    }

    for (final row in rows) {
      final rec = manualOf(meta, row, shared);
      final own = recorded[row.key];
      if (rec == null || own == null || row.source == TxSource.restored) {
        continue;
      }
      void field(ManualField f, String? mine, String? theirs) {
        if (mine == null || theirs == null || mine == theirs) return;
        if (rec.declined[f.name] == declinedHash(theirs)) return;
        out.add(
          ImportConflict(
            key: row.key,
            field: f,
            mine: mine,
            theirs: theirs,
            timeUnix: row.timeUnix,
            amount: netAmount(row.tx),
          ),
        );
      }

      field(
        ManualField.counterparty,
        clean(rec.counterparty),
        clean(own.counterparty),
      );
      field(ManualField.transport, clean(rec.transport), clean(own.transport));
    }
    return out;
  }

  /// Applies the user's choices for [legacyConflicts] ([ImportConflict.id]; true takes the old
  /// wallet's value and drops the typed one, anything else keeps the typed one over exactly
  /// that value). Returns how many fields took the old wallet's value.
  Future<int> resolveLegacyConflicts(
    List<TxEntry> live,
    Map<String, bool> useOldWallet,
  ) async {
    final conflicts = legacyConflicts(live);
    if (conflicts.isEmpty) return 0;
    final rows = merged(live);
    final shared = sharedAliases(rows);
    var replaced = 0;
    await _store.update((m) {
      for (final c in conflicts) {
        final row = rows.firstWhere((t) => t.key == c.key);
        final aliases = [
          for (final a in row.aliases)
            if (a == row.key || !shared.contains(a)) a,
        ];
        final rec = _takeManual(m, aliases);
        if (useOldWallet[c.id] == true) {
          switch (c.field) {
            case ManualField.counterparty:
              rec.counterparty = null;
            case ManualField.transport:
              rec.transport = null;
            case ManualField.label || ManualField.note:
              break;
          }
          rec.declined.remove(c.field.name);
          replaced++;
        } else {
          rec.declined[c.field.name] = declinedHash(c.theirs);
        }
        _putManual(m, row.key, rec);
      }
    });
    return replaced;
  }

  /// The row [r] describes once merged: by slate id, kernel or commitment, of its own kind
  /// when both sides of a self-send match.
  MergedTx? _rowOf(Record r, List<MergedTx> rows) {
    final hits = [for (final t in rows) if (recordMatches(r, t)) t];
    final kind = kindFrom(r.kind);
    return hits.where((t) => t.kind == kind).firstOrNull ?? hits.firstOrNull;
  }

  /// The key of the only scan-rebuilt row [r] describes, by kind, block and amounts; null when
  /// there is none or more than one.
  String? _scanRowFor(Record r, List<MergedTx> shown) {
    final height = r.blockHeight;
    if (height == null) return null;
    final rows = [
      for (final t in shown)
        if (t.source == TxSource.restored &&
            t.kind == kindFrom(r.kind) &&
            t.blockHeight == height &&
            t.amountCredited == r.amountCredited &&
            t.amountDebited == r.amountDebited)
          t,
    ];
    return rows.length == 1 ? rows.single.key : null;
  }

  /// The transaction list as CSV, with [tip] the wallet's last confirmed height, [target]
  /// the confirmations its balance counts with and [rates] the past prices for the rate columns.
  String csv(List<TxEntry> live, BigInt? tip, {int target = confirmationsTarget, TxRates? rates}) =>
      historyCsv(transactions(live), tip, target: target, rates: rates);
}

/// [DomainCheckLog] over the meta file of the open wallet.
class MetaDomainCheckLog implements DomainCheckLog {
  MetaDomainCheckLog(this.store);

  final MetaStore store;

  @override
  DomainCheckBook get book => store.snapshot.domainChecks;

  @override
  Future<void> record(String id, DomainCheckRec rec) => store.update((m) => m.domainChecks.checks[id] = rec);

  @override
  Future<void> markVerified(String id, int? at) => store.update((m) => at == null ? m.domainChecks.verified.remove(id) : m.domainChecks.verified[id] = at);

  @override
  Future<void> markCheckout(String slateId, CheckoutMark mark, {String? key}) => store.update((m) => m.domainChecks.markCheckout(slateId, mark, key: key));
}

/// [MoveLog] over the meta file of the open wallet.
class MetaMoveLog implements MoveLog {
  MetaMoveLog(this.store);

  final MetaStore store;

  @override
  RelayMoveBook get book => store.snapshot.relayMoves;

  @override
  Future<void> recordMove(String id, String from, String to, DateTime at) =>
      store.update((m) => m.relayMoves.recordMove(id, from, to, at.millisecondsSinceEpoch));

  @override
  Future<void> markShown(String id, String relay) => store.update((m) => m.relayMoves.shown.add(relayMoveKey(id, relay)));

  @override
  Future<void> refuse(String id, String relay) => store.update((m) => m.relayMoves.refused.add(relayMoveKey(id, relay)));
}
