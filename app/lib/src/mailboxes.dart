// SPDX-License-Identifier: Apache-2.0
/// The epic1 mailbox list (Settings › Network & privacy › Mailboxes): the default list of
/// `app-config.toml` (`[mailboxes] shipped`, the CLI's), plus the mailboxes the user added, minus
/// the ones removed. The app stores only the two edits (`settings.toml [mailboxes]`) and sets the
/// whole on the core after every open (`LepicWalletSession.opened`); the core keeps its health.
library;

import 'dart:async' show StreamSubscription;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'epic1.dart';
import 'l10n.dart';
import 'models.dart' show WalletError, WalletErrorKind;
import 'net/tor_switch.dart' show TorSwitch;
import 'relay_directory.dart' show NodeHealthState;
import 'providers.dart' show epic1Provider;
import 'relay_label.dart' show isLocalRelay, typedRelayLabel;
import 'settings_file/host_settings.dart';
import 'settings_file/settings_providers.dart' show hostSettingsProvider, writeHostSettings;

export 'mailbox_apply.dart';

/// The `settings.toml` keys of the user's edits.
const String mailboxesAddedKey = 'mailboxes.added';
const String mailboxesRemovedKey = 'mailboxes.removed';

/// The edits [s] holds.
MailboxEdit storedMailboxEdit(HostSettings s) => MailboxEdit(added: s.mailboxesAdded, removed: s.mailboxesRemoved);

/// Stores [edit] in `settings.toml`; an empty edit leaves its key out.
Future<void> storeMailboxEdit(MailboxEdit edit) =>
    writeHostSettings({mailboxesAddedKey: edit.added, mailboxesRemovedKey: edit.removed});

/// Puts [edit] back on [wallet] and in `settings.toml`: Undo after a remove, Reset to defaults
/// with an empty one.
Future<void> restoreMailboxEdit(Epic1Wallet wallet, MailboxEdit edit) {
  wallet.setMailboxes(shipped: hostSettings.config.mailboxesShipped, added: edit.added, removed: edit.removed);
  return storeMailboxEdit(edit);
}

/// Tests [host], adds it to [wallet]'s list and stores the edits. Throws as
/// [Epic1Wallet.addMailbox] does; [mailboxRefusalOf] reads the refusals.
Future<MailboxAdded> addMailboxAndStore(Epic1Wallet wallet, String host, {bool anyway = false}) async {
  final added = await wallet.addMailbox(host, anyway: anyway);
  await storeMailboxEdit(added.edit);
  return added;
}

/// Removes [host] from [wallet]'s list and stores the edits; the edits from before, for Undo.
Future<MailboxEdit> removeMailboxAndStore(Epic1Wallet wallet, String host) async {
  final before = storedMailboxEdit(hostSettings);
  final edit = await wallet.removeMailbox(host);
  await storeMailboxEdit(edit);
  return before;
}

/// The red line an add's error shows under the field, or null for an error shown otherwise.
MailboxRefusal? mailboxRefusalOf(Object error) => error is WalletError
    ? switch (error.kind) {
        WalletErrorKind.mailboxLocal => MailboxRefusal.local,
        WalletErrorKind.mailboxFull => MailboxRefusal.full,
        WalletErrorKind.invalidArgument => MailboxRefusal.notAnAddress,
        _ => null,
      }
    : null;

/// Why a typed mailbox is not tried: each its own red line under the field.
enum MailboxRefusal { notAnAddress, local, full, torWait }

/// The line a [MailboxRefusal] shows.
String mailboxRefusalText(AppLocalizations l, MailboxRefusal r) => switch (r) {
  MailboxRefusal.notAnAddress => l.deskMbNotAnAddress,
  MailboxRefusal.local => l.deskMbRefusedLocal,
  MailboxRefusal.full => l.deskMbFull,
  MailboxRefusal.torWait => l.deskSlTorWait,
};

/// [text] as a mailbox (`host`, or `host:port` off 443), or why it is not tried against a list
/// of [count].
({String? host, MailboxRefusal? refusal}) checkTypedMailbox(String text, int count) {
  final host = typedRelayLabel(text);
  if (host == null) return (host: null, refusal: MailboxRefusal.notAnAddress);
  if (isLocalRelay(host)) return (host: host, refusal: MailboxRefusal.local);
  if (count >= mailboxMax) return (host: host, refusal: MailboxRefusal.full);
  if (TorSwitch.on && !TorSwitch.carried) return (host: host, refusal: MailboxRefusal.torWait);
  return (host: host, refusal: null);
}

/// Whether [list] differs from the default list: the footer then offers Reset to defaults.
bool mailboxesEdited(List<Mailbox> list, List<String> shipped) {
  final keys = {for (final m in list) mailboxKey(m.host)};
  final defaults = {for (final h in shipped) mailboxKey(h)};
  return keys.length != defaults.length || !keys.containsAll(defaults);
}

/// Whether removing [host] from [list] takes out its last default mailbox while added ones
/// remain: Remove then asks first.
bool removesLastDefault(List<Mailbox> list, String host) {
  final shipped = list.where((m) => m.origin == MailboxOrigin.shipped).toList();
  return shipped.length == 1 &&
      mailboxKey(shipped.single.host) == mailboxKey(host) &&
      list.any((m) => m.origin == MailboxOrigin.added);
}

/// The tile's dot for [state]: green, amber without push (used or not), red, a ring while not
/// tried yet (it breathes: `pulse` on the tile).
NodeHealthState? mailboxTileState(MailboxState state) => switch (state) {
  MailboxState.ok => NodeHealthState.healthy,
  MailboxState.noPush || MailboxState.noMux => NodeHealthState.degraded,
  MailboxState.down => NodeHealthState.down,
  MailboxState.connecting => null,
};

/// A row's second line: its state in words.
String mailboxStateText(AppLocalizations l, Mailbox m) => switch (m.state) {
  MailboxState.ok => l.deskMbStateOk,
  MailboxState.noPush => l.deskMbStateNoPush,
  MailboxState.noMux => l.deskMbStateNoMux,
  MailboxState.down => l.deskMbStateDown(m.health.failures),
  MailboxState.connecting => l.deskMbStateConnecting,
};

/// "2 min ago", "40 s ago", "3 h ago".
String mailboxAgo(AppLocalizations l, Duration d) {
  if (d.isNegative) d = Duration.zero;
  if (d.inSeconds < 60) return l.deskKitAgeSeconds(d.inSeconds);
  if (d.inMinutes < 90) return l.deskKitAgeMinutes(d.inMinutes);
  if (d.inHours < 48) return l.deskKitAgeHours(d.inHours);
  return l.deskKitAgeDays(d.inDays);
}

/// The operator of a default mailbox, from `app-config.toml`; null for an added one.
String? mailboxOperator(Mailbox m) {
  if (m.origin != MailboxOrigin.shipped) return null;
  final key = mailboxKey(m.host);
  final colon = key.lastIndexOf(':');
  return appConfig.operatorOf(colon < 0 ? key : key.substring(0, colon));
}

/// A row's third line: the operator of a default mailbox and the last success, or that none
/// came yet.
String mailboxSeenText(AppLocalizations l, Mailbox m, DateTime now) {
  final last = m.health.lastSuccess;
  if (last == null) return l.deskMbNoSuccessYet;
  final when = mailboxAgo(l, now.difference(last));
  final op = mailboxOperator(m);
  return op == null || op.isEmpty ? l.deskMbLastSuccess(when) : l.deskMbLastSuccessBy(op, when);
}

/// One line of the add test: the step, its result in words, and whether it passed (null while
/// it runs or when it was not reached).
typedef MailboxProbeLine = ({String step, String? result, bool? ok, bool running});

/// The three lines of the test of a mailbox: running while [probe] is null.
List<MailboxProbeLine> mailboxProbeLines(AppLocalizations l, MailboxProbe? probe) {
  if (probe == null) {
    return [
      for (final step in [l.deskMbProbeTls, l.deskMbProbeGreeting, l.deskMbProbePush]) (step: step, result: null, ok: null, running: true),
    ];
  }
  String word(bool? v, String no) => v == null ? l.deskMbProbeNotChecked : (v ? l.deskMbProbeOk : no);
  final greeting = probe.tls ? probe.greeting : null;
  final push = greeting == true ? probe.push : null;
  return [
    (step: l.deskMbProbeTls, result: word(probe.tls, l.deskMbProbeNoAnswer), ok: probe.tls, running: false),
    (step: l.deskMbProbeGreeting, result: word(greeting, l.deskMbProbeNoAnswer), ok: greeting, running: false),
    (step: l.deskMbProbePush, result: word(push, l.deskMbProbeNotOffered), ok: push, running: false),
  ];
}

/// The phone's open wallet's mailboxes ([epic1Provider]); the desktop's is
/// `deskMailboxListProvider`.
final mailboxListProvider = NotifierProvider.autoDispose<MailboxListNotifier, List<Mailbox>>(
  () => MailboxListNotifier((ref) => ref.watch(epic1Provider)),
);

/// A wallet's mailboxes, read again on each change. Without epic1, the stored list with no
/// health: shown, not edited.
class MailboxListNotifier extends Notifier<List<Mailbox>> {
  MailboxListNotifier(this._walletOf);

  /// The wallet whose list this is, watched so a new wallet reads its own.
  final Epic1Wallet? Function(Ref ref) _walletOf;
  Epic1Wallet? _wallet;
  StreamSubscription<void>? _sub;

  @override
  List<Mailbox> build() {
    final wallet = _wallet = _walletOf(ref);
    _sub?.cancel();
    _sub = null;
    ref.onDispose(() => _sub?.cancel());
    if (wallet == null) {
      final s = ref.watch(hostSettingsProvider);
      return [
        for (final m in mergeMailboxes(s.config.mailboxesShipped, s.mailboxesAdded, s.mailboxesRemoved))
          Mailbox(host: m.host, origin: m.origin),
      ];
    }
    _sub = wallet.mailboxesChanged().listen((_) => state = _read(wallet));
    return _read(wallet);
  }

  /// The wallet said no mailbox of the list answers, as of the last read
  /// ([Epic1Wallet.noneReachable]).
  bool get told => _told;
  bool _told = false;

  /// Reads the list again now (after an add or a remove).
  void refresh() {
    final wallet = _wallet;
    if (wallet != null) state = _read(wallet);
  }

  List<Mailbox> _read(Epic1Wallet wallet) {
    try {
      _told = wallet.noneReachable();
      return wallet.mailboxes();
    } on Exception {
      return const [];
    }
  }
}

/// No mailbox of [list] answers: the wallet [told] so, or every one is failing. Home warns and
/// Receive says so; it clears by itself when one answers. A connected mailbox outranks [told]:
/// the wallet's word can predate mailboxes that connected later without a mailboxBack.
bool noMailboxReachable(List<Mailbox> list, {bool told = false}) =>
    list.isNotEmpty &&
    !list.any((m) => m.state == MailboxState.ok) &&
    (told || list.every((m) => m.state == MailboxState.down));
