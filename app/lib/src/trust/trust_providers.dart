// SPDX-License-Identifier: Apache-2.0
/// The phone's view of the trust policy: the line a contact page shows, and where Send stands
/// on the pairing route.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../contacts.dart';
import '../models.dart';
import '../pairing_providers.dart';
import '../providers.dart';
import '../settings.dart' show clockProvider;
import 'contact_trust.dart';
import 'policy.dart';

/// The relationship with the contact [contactId], from the address book and its pairing.
Relationship contactRelationship(Ref ref, Contact? contact, PairingRecord? pairing) =>
    relationshipOf(inContacts: contact != null, epicboxAddress: contact?.epicbox, pairing: pairing);

/// The contact page's line for [contactId]: none while nothing is known, or the contact is gone.
final contactLineProvider = Provider.autoDispose.family<ContactLine, String>((ref, contactId) {
  final contact = (ref.watch(contactsProvider).value ?? const <Contact>[]).where((c) => c.id == contactId).firstOrNull;
  if (contact == null) return const ContactLine.none();
  final pairing = ref.watch(pairingSupportedProvider) ? ref.watch(contactPairingProvider(contactId)) : null;
  return contactLine(
    contactRelationship(ref, contact, pairing),
    ref.watch(clockProvider)(),
    lastSealedIn: pairing?.lastSealedIn,
  );
});

/// Where Send stands on the pairing route for [contact] (paired through [pairing]): hidden,
/// on, or off with the reason (`trust/policy.dart`). [watch] false reads once, for a handler
/// outside build; the screen that shows the switch watches, so the sources stay alive.
MailboxDefault mailboxDefaultFor(WidgetRef ref, Contact contact, PairingRecord pairing, {bool watch = true}) {
  T get<T>(ProviderListenable<T> p) => watch ? ref.watch(p) : ref.read(p);
  final now = get(clockProvider)();
  final txs = get(homeProvider).value?.transactions ?? const <TxEntry>[];
  return mailboxDefault(
    r: relationshipOf(inContacts: true, epicboxAddress: contact.epicbox, pairing: pairing),
    opensSealed: pairing.caps.opensSealed,
    online: get(pairNetProvider) == PairNet.online,
    now: now,
    lastSealedIn: pairing.lastSealedIn,
    unansweredSince: mailboxUnansweredSince(txs, pairing.id, pairing.lastSealedIn, now),
    notAnswering: pairing.notAnswering,
    relayDown: pairing.relayDown,
    relayShared: sameEpicboxServer(contact.epicbox, pairing.homeRelay),
  );
}
