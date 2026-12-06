// SPDX-License-Identifier: Apache-2.0
/// Sends waiting for their answer (2026-11-25): an Epicbox send is finished only when the
/// recipient's wallet answers through the relay and this wallet finalizes and posts it. A
/// phone put away right after the send stopped collecting, so the answer sat on the relay
/// until the sender cancelled.
///
/// While at least one send waits ([awaitsAnswer]) this wants the `send` hold
/// ([backgroundHoldProvider], design section 4) until [sendWaitWindow] after the latest
/// waiting send; nothing waiting drops it. The hold keeps the app running in the background,
/// so presence never pauses the relays meanwhile and the Epicbox listener takes the answer as
/// it comes. Before the details screen offers Cancel, [SendWaitNotifier.collect] reads the
/// mailbox once whatever the listener says, so an answer that arrived meanwhile finishes the
/// payment instead of being refused after a cancel.
///
/// The auto-lock in the background locks the wallet on time as always. While a hold is wanted
/// it keeps the session open past the lock ([BackgroundHoldNotifier.keep]); that session
/// closes when the hold ends, on the return to the front and before any unlock.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_log.dart';
import 'l10n.dart';
import 'models.dart';
import 'presence/background_hold.dart';
import 'providers.dart';
import 'settings.dart';
import 'settings_file/host_settings.dart' show appConfig;
import 'wallet_service.dart' show WalletSession;

/// How long after its creation a send counts as waiting, and the longest the app is kept
/// running for one: an answer later than this is collected at the next opening. The settings
/// file's `presence.send_wait_s`.
Duration get sendWaitWindow => appConfig.sendWait;

/// True for a send of this wallet that waits for the recipient's answer through the Epicbox
/// relay, created less than [sendWaitWindow] before [now]: delivered to the relay and not
/// answered, or answered and still posting. A send never delivered, made by file, Tor or HTTP,
/// or already finished does not wait here.
bool awaitsAnswer(TxEntry tx, DateTime now) {
  if (tx.kind != TxKind.sent || tx.source != TxSource.wallet || tx.transport != 'epicbox') return false;
  final open = answerMayWait(tx) || (tx.status == TxStatus.awaitingConfirmation && tx.posting);
  if (!open) return false;
  final age = now.difference(DateTime.fromMillisecondsSinceEpoch(tx.createdAtUnix * 1000, isUtc: true));
  return age < sendWaitWindow && age > const Duration(minutes: -5);
}

/// True for an Epicbox send of this wallet delivered to the relay and not answered yet, at any
/// age: the recipient's answer may be waiting on the relay, so the mailbox is read once before
/// Cancel is offered or done ([SendWaitNotifier.collect]).
bool answerMayWait(TxEntry tx) =>
    tx.kind == TxKind.sent &&
    tx.source == TxSource.wallet &&
    tx.transport == 'epicbox' &&
    tx.status == TxStatus.awaitingRecipient &&
    !tx.undelivered;

/// How many of [txs] wait for their answer at [now].
int waitingSends(Iterable<TxEntry> txs, DateTime now) => txs.where((t) => awaitsAnswer(t, now)).length;

/// When the latest of [txs] that waits at [now] stops waiting: [sendWaitWindow] after its
/// creation. Null when none waits.
DateTime? sendWaitEnds(Iterable<TxEntry> txs, DateTime now) {
  DateTime? latest;
  for (final t in txs) {
    if (!awaitsAnswer(t, now)) continue;
    final created = DateTime.fromMillisecondsSinceEpoch(t.createdAtUnix * 1000, isUtc: true);
    if (latest == null || created.isAfter(latest)) latest = created;
  }
  return latest?.add(sendWaitWindow);
}

/// What the app knows about waiting sends.
@immutable
class SendWait {
  const SendWait({this.waiting = 0, this.until});

  /// Sends waiting for their answer ([awaitsAnswer]).
  final int waiting;

  /// When the latest of them stops waiting; the `send` hold is wanted until then.
  final DateTime? until;

  @override
  bool operator ==(Object other) => other is SendWait && other.waiting == waiting && other.until == until;

  @override
  int get hashCode => Object.hash(waiting, until);
}

/// Waiting sends of the open wallet. Kept alive for the app's life (app.dart).
final sendWaitProvider = NotifierProvider<SendWaitNotifier, SendWait>(SendWaitNotifier.new);

class SendWaitNotifier extends Notifier<SendWait> {
  Future<bool>? _collecting;

  /// The state was applied to the hold since the build: the first count of a build always
  /// is, as the `send` want may have gone while the wallet was locked.
  bool _applied = false;

  @override
  SendWait build() {
    _applied = false;
    final session = ref.watch(sessionProvider);
    if (session == null) {
      // Locked: a session kept for the hold goes on, and its listener's answers count the
      // waiting sends again; otherwise nothing collects any more and the hold goes. After the
      // build: no provider changes another while it builds.
      final hold = ref.read(backgroundHoldProvider.notifier);
      final answers = hold.heldEvents.listen((event) {
        if (event.kind case ListenerEventKind.finalized || ListenerEventKind.expired || ListenerEventKind.error) {
          final held = hold.heldSession;
          if (held != null) unawaited(_recount(held, locked: true));
        }
      });
      ref.onDispose(answers.cancel);
      scheduleMicrotask(() {
        if (!hold.holding) unawaited(hold.drop(HoldReason.send, 'wallet closed'));
      });
      return const SendWait();
    }
    ref.listen(homeProvider, (_, next) {
      final data = next.value;
      if (data != null && data.session == session) _count(data.transactions);
    });
    return const SendWait();
  }

  DateTime _now() => ref.read(clockProvider)();

  void _set(SendWait next) {
    if (!ref.mounted || (_applied && next == state)) return;
    _applied = true;
    state = next;
    _apply(next);
  }

  void _count(Iterable<TxEntry> txs) {
    if (!ref.mounted) return;
    final now = _now();
    _set(SendWait(waiting: waitingSends(txs, now), until: sendWaitEnds(txs, now)));
  }

  /// The send screen's payment, the moment it is out: counted before Home reads it again, so
  /// the app going away right after the send already keeps it running.
  void sent(TxEntry tx) {
    if (!ref.mounted || state.waiting > 0) return;
    final until = sendWaitEnds([tx], _now());
    if (until != null) _set(SendWait(waiting: 1, until: until));
  }

  /// Wants the `send` hold while a send waits, and drops it when none does.
  void _apply(SendWait s) {
    final hold = ref.read(backgroundHoldProvider.notifier);
    final until = s.until;
    if (s.waiting == 0 || until == null) {
      unawaited(hold.drop(HoldReason.send, 'nothing waiting'));
      return;
    }
    logInfo('send-wait', 'waiting for ${s.waiting} answer(s)');
    final l = _strings();
    unawaited(
      hold.want(
        HoldWant(
          reason: HoldReason.send,
          until: until,
          words: HoldWords(
            title: l.sendWaitNotificationTitle,
            text: l.sendWaitNotificationText,
            stop: l.holdNotificationStop,
            channel: l.sendWaitNotificationChannel,
          ),
        ),
      ),
    );
  }

  /// Reads the mailbox once, whatever the listener's state, and waits for it: an answer that
  /// is there finishes its payment. Then counts again. Used before Cancel is offered on a
  /// waiting send.
  Future<bool> collect(String why) => _collecting ??= _collect(why).whenComplete(() => _collecting = null);

  Future<bool> _collect(String why) async {
    final session = ref.read(sessionProvider);
    if (session == null) return true;
    logInfo('send-wait', 'collect ($why)');
    final read = await ref.read(paymentsDrainProvider.notifier).drain();
    await _recount(session);
    return read;
  }

  /// Counts the sends of [session] again, while it is the open one, or, [locked], the one
  /// kept for the hold.
  Future<void> _recount(WalletSession session, {bool locked = false}) async {
    try {
      final txs = await session.transactions(refresh: false);
      if (!ref.mounted) return;
      final current = locked ? ref.read(backgroundHoldProvider.notifier).heldSession : ref.read(sessionProvider);
      if (!identical(current, session)) return;
      _count(txs);
    } catch (_) {
      // The home refresh counts again.
    }
  }

  AppLocalizations _strings() {
    final locale = ref.read(appSettingsProvider).value?.locale;
    try {
      return lookupAppLocalizations(locale ?? PlatformDispatcher.instance.locale);
    } on FlutterError {
      return lookupAppLocalizations(const Locale('en'));
    }
  }
}
