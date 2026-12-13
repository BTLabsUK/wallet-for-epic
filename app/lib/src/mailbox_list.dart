// SPDX-License-Identifier: Apache-2.0
/// The mailbox list as hosts: how two are compared and how the list is put together. No app
/// imports, so the settings file can read it; `epic1.dart` exports it.
library;

/// Where a mailbox of the list comes from: the default list or the user.
enum MailboxOrigin { shipped, added }

/// The form two hosts of a mailbox list are compared in: lower case, without `:443`.
String mailboxKey(String host) {
  final h = host.trim().toLowerCase();
  return h.endsWith(':443') ? h.substring(0, h.length - 4) : h;
}

/// The list [shipped] plus [added] minus [removed], in that order, each host once.
List<({String host, MailboxOrigin origin})> mergeMailboxes(List<String> shipped, List<String> added, List<String> removed) {
  final gone = {for (final h in removed) mailboxKey(h)};
  final seen = <String>{};
  return [
    for (final h in shipped)
      if (!gone.contains(mailboxKey(h)) && seen.add(mailboxKey(h))) (host: h, origin: MailboxOrigin.shipped),
    for (final h in added)
      if (seen.add(mailboxKey(h))) (host: h, origin: MailboxOrigin.added),
  ];
}
