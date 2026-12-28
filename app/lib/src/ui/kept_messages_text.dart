// SPDX-License-Identifier: Apache-2.0
/// The words of the messages the wallet keeps unread (LEPIC's quarantine, [KeptMessage]), for
/// the phone sheet and the desktop dialog that the Needs a look row opens: what each one is,
/// why it was not read, and the facts copied for support; and what their two buttons do.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n.dart';
import '../pairing_api.dart';
import 'common.dart';

/// What [m] is, as far as its reason tells: a payment, a payment or invoice file, a contact
/// notice, or unknown (a hold covers any message).
String keptKind(AppLocalizations l, KeptMessage m) => switch (m.reason) {
  KeptReason.receiptCap || KeptReason.receiveRefused => l.msgKeptKindPayment,
  KeptReason.undecodableSlate => l.msgKeptKindSlate,
  KeptReason.unknownNotice => l.msgKeptKindNotice,
  KeptReason.holdBound || KeptReason.other => l.msgKeptKindUnknown,
};

/// Why [m] was not read, in plain words: only what LEPIC records.
String keptWhy(AppLocalizations l, KeptMessage m) => switch (m.reason) {
  KeptReason.holdBound => l.msgKeptWhyHold,
  KeptReason.undecodableSlate => l.msgKeptWhySlate,
  KeptReason.unknownNotice => l.msgKeptWhyNotice,
  KeptReason.receiptCap => l.msgKeptWhyCap,
  KeptReason.receiveRefused => l.msgKeptWhyRefused,
  KeptReason.other => l.msgKeptWhyOther,
};

/// The question before Remove; a message the wallet could not tell apart may hold a payment answer.
String keptRemoveText(AppLocalizations l, KeptMessage m) => switch (m.reason) {
  KeptReason.undecodableSlate || KeptReason.holdBound || KeptReason.other => '${l.msgKeptRemoveBody} ${l.msgKeptRemoveAnswer}',
  KeptReason.receiptCap || KeptReason.receiveRefused || KeptReason.unknownNotice => l.msgKeptRemoveBody,
};

/// "From Anna", or "From a paired contact" when the contact is no longer known ([name] empty).
String keptFrom(AppLocalizations l, String name) => name.isEmpty ? l.msgKeptFromUnknown : l.msgKeptFrom(name);

/// The facts of [kept] for support, in English and in the core's own words: no names, the
/// contact's address shortened. [addressOf] gives a contact's Epicbox address, when known.
String keptSupportText(List<KeptMessage> kept, {required String? Function(String contactId) addressOf, String? appVersion}) {
  final b = StringBuffer('Messages not read: ${kept.length}');
  if (appVersion != null && appVersion.isNotEmpty) b.write('\nApp: $appVersion');
  for (final m in kept) {
    b
      ..write('\n\nid: ${m.id}')
      ..write('\nreason: ${m.code}')
      ..write('\nfirst seen: ${m.firstSeen.toUtc().toIso8601String()}')
      ..write('\ntries: ${m.attempts}')
      ..write('\nsize: ${m.size} bytes')
      ..write('\ncontact: ${m.contactId}');
    final address = addressOf(m.contactId);
    if (address != null && address.isNotEmpty) b.write('\naddress: ${shortAddress(address)}');
  }
  return b.toString();
}

/// "Arrived 21 Sep 2026, 14:05".
String keptArrived(AppLocalizations l, KeptMessage m) => l.msgKeptArrived(formatDateTime(l, m.firstSeen.toLocal()));

/// The list behind the phone sheet and the desktop dialog, and what Try again and Remove do.
mixin KeptMessagesList<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  List<KeptMessage>? kept;
  bool loadFailed = false;

  /// The messages an action runs on, and what the last one left on each message still kept.
  final Set<String> busy = {};
  final Map<String, ({String text, bool failed})> results = {};

  /// A Try again read its message.
  bool retried = false;

  PairingApi get keptApi;

  /// Runs [action] as the platform's pairing calls run.
  Future<Object?> keptCall(Future<Object?> Function(PairingApi api) action);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await keptApi.keptMessages();
      if (!mounted) return;
      setState(() {
        kept = list;
        loadFailed = false;
      });
    } on Object {
      if (mounted) setState(() => loadFailed = true);
    }
  }

  Future<void> retry(KeptMessage m) => _act(m, (api) => api.retryKept(id: m.id), retry: true);

  Future<void> remove(KeptMessage m) => _act(m, (api) => api.removeKept(m.id), retry: false);

  /// Reads the list again after an error too: the message may have been handled before it.
  Future<void> _act(KeptMessage m, Future<Object?> Function(PairingApi api) action, {required bool retry}) async {
    final l = context.l10n;
    setState(() => busy.add(m.id));
    var failed = false;
    try {
      await keptCall(action);
    } on Object {
      failed = true;
    }
    if (mounted) await _load();
    if (!mounted) return;
    setState(() {
      busy.remove(m.id);
      results.remove(m.id);
      if (loadFailed) return;
      if (!kept!.any((k) => k.id == m.id)) {
        if (retry) retried = true;
      } else if (failed) {
        results[m.id] = (text: l.msgKeptActionFailed, failed: true);
      } else if (retry) {
        results[m.id] = (text: l.msgKeptStillKept, failed: false);
      }
    });
  }
}
