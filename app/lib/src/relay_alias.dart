// SPDX-License-Identifier: Apache-2.0
/// One relay, several host names: an operator may run `epicmail.<domain>` as a second name of
/// `epicbox.<domain>`. The app shows such a relay once per list: the Legacy Epicbox servers under
/// the name the pairs lead to ([relayName]), the mailboxes under the second one ([mailboxName]).
/// What is stored or connected to is never rewritten.
///
/// The pairs come from `epicbox.same_relay` of `app-config.toml` and from the status site's
/// `same_as` ([learnRelayNames]). A second name counts on port 443 only.
library;

import 'package:flutter/foundation.dart' show ValueListenable, ValueNotifier, mapEquals, setEquals, visibleForTesting;

import 'network.dart' show EpicboxRelay;
import 'settings_file/host_settings.dart';

final Map<String, String> _learned = {};
Set<String> _mailboxes = const {};
Set<String> _legacy = const {};
final ValueNotifier<int> _news = ValueNotifier(0);

/// Counts what the status site changed here: a list built from these names is read again.
ValueListenable<int> get relayNews => _news;

/// Takes the status site's pairs (second name to first name) in place of the last ones. Only
/// `epicmail.<domain>` to `epicbox.<domain>` counts, so the site cannot pass one operator's
/// server off as another's, also where strangers share a suffix (`my.id`).
void learnRelayNames(Map<String, String> pairs) {
  final before = {..._learned};
  _learned.clear();
  for (final MapEntry(:key, :value) in pairs.entries) {
    final from = key.toLowerCase();
    final to = value.toLowerCase();
    if (!from.startsWith(_second) || to != '$_first${from.substring(_second.length)}') continue;
    _learned[from] = to;
  }
  if (!mapEquals(before, _learned)) _news.value++;
}

/// Takes the relays the status site reaches in place of the last ones, as [relayName]s: the ones
/// it marks as Epicmail ([mailboxes]) and the others ([legacy]).
void learnRelaySoftware({required Set<String> mailboxes, required Set<String> legacy}) {
  if (setEquals(mailboxes, _mailboxes) && setEquals(legacy, _legacy)) return;
  _mailboxes = mailboxes;
  _legacy = legacy;
  _news.value++;
}

/// The relays the status site marks as Epicmail and reaches, under their mailbox names.
List<String> get knownMailboxes => [for (final label in _mailboxes) mailboxName(label)];

/// Whether the status site reaches [label] and does not mark it as Epicmail: it is no mailbox.
bool isLegacyOnly(String label) => _legacy.contains(relayName(label));

const _second = 'epicmail.';
const _first = 'epicbox.';

@visibleForTesting
void forgetRelayNames() {
  _learned.clear();
  _mailboxes = const {};
  _legacy = const {};
}

/// [relay] under the name the app shows it by; itself when it has no other.
EpicboxRelay shownRelay(EpicboxRelay relay) {
  final host = relay.host.toLowerCase();
  final to = relay.port != 443
      ? null
      : (hostSettingsLoaded ? hostSettings.config.epicboxSameRelay[host] : null) ?? _learned[host];
  return EpicboxRelay(host: to ?? host, port: relay.port);
}

/// [label] (`host` or `host:port`) under the name the app shows; junk comes back as it is.
String relayName(String label) {
  final r = EpicboxRelay.parse(label);
  return r == null ? label : shownRelay(r).label;
}

/// [label] under the name its server has as a mailbox (`epicmail.<domain>`); itself when the
/// pairs hold none.
String mailboxName(String label) {
  final shown = relayName(label);
  final pairs = {..._learned, if (hostSettingsLoaded) ...hostSettings.config.epicboxSameRelay};
  for (final MapEntry(:key, :value) in pairs.entries) {
    if (value == shown) return key;
  }
  return shown;
}

/// Whether [a] and [b] are the same relay, whichever of its names each goes by.
bool sameRelay(EpicboxRelay a, EpicboxRelay b) => shownRelay(a) == shownRelay(b);

/// [values] grouped by relay, in order: the name shown, and every value that stands for it.
Map<String, List<String>> groupByRelay(Iterable<String> values) {
  final out = <String, List<String>>{};
  for (final v in values) {
    (out[relayName(v)] ??= []).add(v);
  }
  return out;
}
