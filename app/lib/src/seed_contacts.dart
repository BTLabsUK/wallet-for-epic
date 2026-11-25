// SPDX-License-Identifier: Apache-2.0
/// Contacts every new wallet starts with: the bundled list, and BT Labs' signed
/// `btlabs.json` that may update its address later. Pure Dart, shared by the phone and the
/// desktop; the seeding rule (insert once, never re-add a deleted one, leave an edited one
/// alone) lives with each app's contacts store.
library;

import 'btlabs_public.dart';
import 'epic1_address.dart';
import 'recipient.dart' show epic1AsLink;
import 'settings_file/host_settings.dart' show hostSettings;

/// One contact a new wallet starts with. [id] stays the same when the website changes an
/// address, so an update can find the contact it seeded.
class SeedContact {
  const SeedContact({required this.id, required this.name, required this.address, this.epic1, required this.note});

  final String id;
  final String name;

  /// The Epicbox address (`key@relay`).
  final String address;

  /// The bare epic1 address (`epic1…`), or null: the contact has Epicbox only.
  final String? epic1;
  final String note;

  /// [epic1] as the `epic:` link a contact stores; null without one.
  String? get epic1Link => switch (epic1) {
    final a? => epic1AsLink(a),
    null => null,
  };

  @override
  bool operator ==(Object other) =>
      other is SeedContact &&
      other.id == id &&
      other.name == name &&
      other.address == address &&
      other.epic1 == epic1 &&
      other.note == note;

  @override
  int get hashCode => Object.hash(id, name, address, epic1, note);

  @override
  String toString() => 'SeedContact($id, $name, $address, $epic1)';
}

/// The id of a seed's epic1 entry in the signed file's `donations`: `btlabs-epic1` for `btlabs`.
String seedEpic1Id(String seedId) => '$seedId-epic1';

/// BT Labs' contact. Each address is the signed btlabs.json's when one was verified this run
/// ([useSignedDonation]), else the bundled one: `[support] donation` (Epicbox) and
/// `donation_epic1` of `app-config.toml`. Null when `donation` is left out: then the contact
/// shows nowhere, and the signed file cannot add one. Without `donation_epic1` the contact
/// has no epic1 address, and the signed file cannot add one either.
/// The note the BT Labs contact is seeded with, stored in English as contact data (the seed
/// edit check compares against it). Shown through `contactNoteText` (contact_note_text.dart) in the app's language.
const btLabsSeedNote = 'BT Labs, the makers of this wallet.';

SeedContact? get btLabsContact {
  final bundled = hostSettings.supportDonation;
  if (bundled == null) return null;
  final bundledEpic1 = hostSettings.supportDonationEpic1;
  return SeedContact(
    id: 'btlabs',
    name: 'BT Labs',
    address: _signedDonation ?? bundled,
    epic1: bundledEpic1 == null ? null : _signedEpic1 ?? bundledEpic1,
    note: btLabsSeedNote,
  );
}

/// The BT Labs addresses of the signed file in use (the copy read at start, or the last good
/// one kept), one per kind; null until one verified with that kind.
String? _signedDonation;
String? _signedEpic1;

/// Takes BT Labs' addresses from the seed contacts of a verified file
/// ([seedContactsFrom]) for [btLabsContact]; a file without one changes nothing. A screen
/// that shows the address reads it once when it opens, so what it copies is what it showed.
void useSignedDonation(List<SeedContact> fromFile) {
  for (final c in fromFile) {
    if (c.id != 'btlabs') continue;
    _signedDonation = c.address;
    if (c.epic1 case final e?) _signedEpic1 = e;
  }
}

/// Forgets the signed donation addresses (tests).
void resetSignedDonation() {
  _signedDonation = null;
  _signedEpic1 = null;
}

/// The id of the wallet's source code in the signed file's `links` (kind `github`).
const String signedSourceLinkId = 'wallet-source';

/// The source code link of the signed file in use; null until one verified with that link.
String? _signedSource;

/// The wallet's source code: the signed btlabs.json's `wallet-source` link when one was verified
/// this run ([useSignedLinks]), else `[links] source` of `app-config.toml`. Null when that line
/// is left out: then no Source code row shows, and the signed file cannot add one.
String? get projectRepoUrl {
  final bundled = hostSettings.linkSource;
  if (bundled == null) return null;
  return _signedSource ?? bundled;
}

/// Takes the source code link from a verified file for [projectRepoUrl]; a file without one
/// changes nothing. Only a link on the bundled link's host is taken (FORMAT.md: clients open
/// only hosts they already know).
void useSignedLinks(BtlabsPublic file) {
  final bundled = hostSettings.linkSource;
  if (bundled == null) return;
  for (final link in file.links) {
    if (link.id == signedSourceLinkId && link.kind == 'github' && Uri.parse(link.url).host == Uri.parse(bundled).host) {
      _signedSource = link.url;
    }
  }
}

/// What the app ships with; used whenever the website cannot be read.
List<SeedContact> get bundledSeedContacts => [?btLabsContact];

/// Where BT Labs' signed public file (btlabs-public FORMAT.md) is read, in the order tried:
/// `[support] signed_files` of `app-config.toml`. The first copy that verifies is used and
/// the rest are not read; one that fails, times out or is refused moves on to the next. The
/// contact's addresses may change there. The desktop also takes its onions; the phone reads
/// only the addresses. The keys that may sign it are in `btlabs_keys.dart`. Empty when
/// `app-config.toml` names none: it is not read.
List<String> get btlabsPublicUrls => hostSettings.supportDirectories;

/// The seed contacts in a verified file: for each bundled seed id, the address of its Epic
/// mainnet Epicbox entry (`donations` id `btlabs`, method `epicbox`) when [validAddress]
/// accepts it (the wallet core's checksum), and of its epic1 entry (id `btlabs-epic1`, method
/// `epic1`, a bare address) when [validEpic1] does (bech32m, mainnet). A kind the file lacks
/// or gets wrong keeps the bundled address; a seed the file has neither for is left out, and
/// a seed shipped without epic1 takes none. Only the addresses come from the file; name and
/// note stay the bundled ones, so even a stolen signing key cannot put text of its choosing
/// into users' contact lists.
List<SeedContact> seedContactsFrom(
  BtlabsPublic file, {
  required bool Function(String address) validAddress,
  bool Function(String address) validEpic1 = isEpic1Address,
}) {
  String? first(String id, String method, bool Function(String) valid) {
    for (final d in file.donationsFor(coin: 'epic', network: 'mainnet', method: method)) {
      final a = d.address.trim();
      if (d.id == id && valid(a)) return a;
    }
    return null;
  }

  final out = <SeedContact>[];
  for (final b in bundledSeedContacts) {
    final box = first(b.id, 'epicbox', validAddress);
    final e1 = b.epic1 == null ? null : first(seedEpic1Id(b.id), 'epic1', validEpic1);
    if (box == null && e1 == null) continue;
    out.add(SeedContact(id: b.id, name: b.name, address: box ?? b.address, epic1: e1 ?? b.epic1, note: b.note));
  }
  return out;
}
