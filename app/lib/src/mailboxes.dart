// SPDX-License-Identifier: Apache-2.0
/// The epic1 mailbox list (Settings › Network & privacy › Mailboxes): the default list of
/// `app-config.toml` (`[mailboxes] shipped`, the CLI's), plus the mailboxes the user added, minus
/// the ones removed. The app stores only the two edits (`settings.toml [mailboxes]`) and sets the
/// whole on the core after every open (`LepicWalletSession.opened`); the core keeps its health.
library;

import 'dart:async' show StreamSubscription, Timer, scheduleMicrotask;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'connection_state.dart' show nodeSettle, nodeSettleProvider;
import 'epic1.dart';
import 'l10n.dart';
import 'models.dart' show WalletError, WalletErrorKind;
import 'net/tor_switch.dart' show TorSwitch;
import 'relay_alias.dart' show isLegacyOnly, knownMailboxes, mailboxName, relayName, relayNews;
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

/// Removes [mailbox] from [wallet]'s list, under every name it has there, and stores the edits;
/// the edits from before, for Undo.
Future<MailboxEdit> removeMailboxAndStore(Epic1Wallet wallet, Mailbox mailbox) async {
  final before = storedMailboxEdit(hostSettings);
  for (final host in mailbox.hosts) {
    await storeMailboxEdit(await wallet.removeMailbox(host));
  }
  return before;
}

/// [list] with one row per server: a server listed under two names is one mailbox, under the
/// name it has as a mailbox ([mailboxName]), with the better health of the two. An added server
/// known not to run Epicmail ([isLegacyOnly]) is left out: the wallet does not use it. It shows
/// when the list holds nothing else.
List<Mailbox> mailboxRows(List<Mailbox> list) {
  final used = [for (final m in list) if (m.origin == MailboxOrigin.shipped || !isLegacyOnly(m.host)) m];
  if (used.isNotEmpty) list = used;
  const best = [MailboxState.ok, MailboxState.noPush, MailboxState.connecting, MailboxState.noMux, MailboxState.down];
  final groups = <String, List<Mailbox>>{};
  for (final m in list) {
    (groups[mailboxKey(relayName(m.host))] ??= []).add(m);
  }
  return [
    for (final g in groups.values)
      Mailbox(
        host: mailboxName(g.first.host),
        origin: g.any((m) => m.origin == MailboxOrigin.shipped) ? MailboxOrigin.shipped : MailboxOrigin.added,
        health: g.reduce((a, b) => best.indexOf(b.state) < best.indexOf(a.state) ? b : a).health,
        names: [for (final m in g) ...m.hosts],
      ),
  ];
}

/// How many entries [rows] take of [mailboxMax].
int mailboxEntries(List<Mailbox> rows) => rows.fold(0, (n, m) => n + m.hosts.length);

/// The rows of [rows] a filter text keeps.
List<Mailbox> mailboxesMatching(List<Mailbox> rows, String text) {
  final q = text.trim().toLowerCase();
  if (q.isEmpty) return rows;
  final typed = typedRelayLabel(text);
  return [
    for (final m in rows)
      if (mailboxKey(m.host).contains(q) ||
          mailboxKey(relayName(m.host)).contains(q) ||
          (mailboxOperator(m)?.toLowerCase().contains(q) ?? false) ||
          (typed != null && _isRow(m, typed)))
        m,
  ];
}

/// The host [text] would add to [rows], under its mailbox name; null when it is no address, a
/// row is that server or it does not run Epicmail.
String? mailboxToAdd(List<Mailbox> rows, String text) {
  final host = checkTypedMailbox(text, 0).host;
  return host == null || isLegacyOnly(host) || rows.any((m) => _isRow(m, host)) ? null : mailboxName(host);
}

bool _isRow(Mailbox m, String host) => mailboxKey(relayName(m.host)) == mailboxKey(relayName(host));

/// The mailboxes [rows] could add: the default ones and those the status site knows, under
/// their mailbox names, as far as [text] matches them.
List<String> mailboxSuggestions(List<Mailbox> rows, String text) {
  final q = text.trim().toLowerCase();
  return {
    for (final h in hostSettings.config.mailboxesShipped) mailboxName(h),
    ...knownMailboxes,
  }.where((h) => !rows.any((m) => _isRow(m, h)) && (h.contains(q) || relayName(h).contains(q))).toList();
}

/// What stands in for the rows when [text] matches none.
String mailboxNoneText(AppLocalizations l, String text) {
  final typed = typedRelayLabel(text);
  return typed != null && isLegacyOnly(typed) ? l.deskMbNotEpicmail : l.deskMbNoMatch;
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
enum MailboxRefusal { notAnAddress, local, notEpicmail, full, torWait }

/// The line a [MailboxRefusal] shows.
String mailboxRefusalText(AppLocalizations l, MailboxRefusal r) => switch (r) {
  MailboxRefusal.notAnAddress => l.deskMbNotAnAddress,
  MailboxRefusal.local => l.deskMbRefusedLocal,
  MailboxRefusal.notEpicmail => l.deskMbNotEpicmail,
  MailboxRefusal.full => l.deskMbFull,
  MailboxRefusal.torWait => l.deskSlTorWait,
};

/// [text] as the list stores it (`host`, or `host:port` off 443), or why it is not tried against
/// a list of [count]. A default mailbox goes by the name the default list has, any other by its
/// mailbox name.
({String? host, MailboxRefusal? refusal}) checkTypedMailbox(String text, int count) {
  final typed = typedRelayLabel(text);
  if (typed == null) return (host: null, refusal: MailboxRefusal.notAnAddress);
  final first = relayName(typed);
  final shipped = hostSettings.config.mailboxesShipped.any((h) => mailboxKey(h) == mailboxKey(first));
  final host = shipped ? first : mailboxName(typed);
  if (isLocalRelay(host)) return (host: host, refusal: MailboxRefusal.local);
  if (isLegacyOnly(host)) return (host: host, refusal: MailboxRefusal.notEpicmail);
  if (count >= mailboxMax) return (host: host, refusal: MailboxRefusal.full);
  if (TorSwitch.on && !TorSwitch.carried) return (host: host, refusal: MailboxRefusal.torWait);
  return (host: host, refusal: null);
}

/// Whether [list] differs from the default list, or leaves out a stored server ([mailboxRows]):
/// the footer then offers Reset to defaults.
bool mailboxesEdited(List<Mailbox> list, List<String> shipped) {
  if (hostSettings.mailboxesAdded.any(isLegacyOnly)) return true;
  final keys = {for (final m in list) for (final h in m.hosts) mailboxKey(h)};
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
  final key = mailboxKey(relayName(m.host));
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

/// A wallet's mailboxes ([mailboxRows]), read again on each change. Without epic1, the stored list with no
/// health: shown, not edited.
class MailboxListNotifier extends Notifier<List<Mailbox>> {
  MailboxListNotifier(this._walletOf);

  /// The wallet whose list this is, watched so a new wallet reads its own.
  final Epic1Wallet? Function(Ref ref) _walletOf;
  Epic1Wallet? _wallet;
  StreamSubscription<void>? _sub;

  /// Runs while no mailbox answers and [noneReachable] is not yet true.
  Timer? _down;

  /// No mailbox of the list has answered for [nodeSettle]. The first failure alone is a blip:
  /// until then the list reads connecting.
  bool get noneReachable => _noneReachable;
  bool _noneReachable = false;

  @override
  List<Mailbox> build() {
    final wallet = _wallet = _walletOf(ref);
    _noneReachable = false;
    ref.onDispose(() {
      _down?.cancel();
      _down = null;
    });
    _sub?.cancel();
    _sub = null;
    ref.onDispose(() => _sub?.cancel());
    // The status site named a server anew: the rows follow. Later, as it may say so mid-build.
    void news() => scheduleMicrotask(() {
      if (!ref.mounted) return;
      wallet == null ? ref.invalidateSelf() : state = _read(wallet);
    });
    relayNews.addListener(news);
    ref.onDispose(() => relayNews.removeListener(news));
    if (wallet == null) {
      final s = ref.watch(hostSettingsProvider);
      return mailboxRows([
        for (final m in mergeMailboxes(s.config.mailboxesShipped, s.mailboxesAdded, s.mailboxesRemoved))
          Mailbox(host: m.host, origin: m.origin),
      ]);
    }
    _sub = wallet.mailboxesChanged().listen((_) => state = _read(wallet));
    return _read(wallet);
  }

  /// Reads the list again now (after an add or a remove).
  void refresh() {
    final wallet = _wallet;
    if (wallet != null) state = _read(wallet);
  }

  List<Mailbox> _read(Epic1Wallet wallet) {
    var rows = const <Mailbox>[];
    try {
      rows = mailboxRows(wallet.mailboxes());
      // A connected mailbox outranks the wallet's word, which can predate it.
      _settle(
        rows.isNotEmpty &&
            !rows.any(_answers) &&
            (wallet.noneReachable() || rows.every((m) => m.state == MailboxState.down)),
      );
    } on Exception {
      // Read again on the next change; until then a known outage stands.
    }
    return rows;
  }

  void _settle(bool down) {
    final window = ref.read(nodeSettleProvider);
    if (!down || window <= Duration.zero) {
      _down?.cancel();
      _down = null;
      _noneReachable = down;
    } else if (!_noneReachable) {
      _down ??= Timer(window, () {
        _down = null;
        if (!ref.mounted) return;
        _noneReachable = true;
        state = [...state];
      });
    }
  }
}

/// It carries payments; without push they arrive a little later.
bool _answers(Mailbox m) => m.state == MailboxState.ok || m.state == MailboxState.noPush;

/// Whether the epic1 address can be paid, for its line on Receive. It goes by the mailboxes: the
/// Legacy Epicbox address has its own server and switch.
enum MailboxReach { listening, connecting, none }

MailboxReach mailboxReach(List<Mailbox> list, {bool noneReachable = false}) => list.isEmpty || noneReachable
    ? MailboxReach.none
    : list.any(_answers)
    ? MailboxReach.listening
    : MailboxReach.connecting;
