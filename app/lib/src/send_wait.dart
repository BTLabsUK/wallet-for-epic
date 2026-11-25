// SPDX-License-Identifier: Apache-2.0
/// Sends waiting for their answer (2026-11-25): an Epicbox send is finished only when the
/// recipient's wallet answers through the relay and this wallet finalizes and posts it. A
/// phone put away right after the send stopped collecting, so the answer sat on the relay
/// until the sender cancelled.
///
/// While at least one send waits ([awaitsAnswer]) the app asks the system to keep it running
/// in the background ([SendWaitPlatform.setWaiting]):
/// * Android: a foreground service of type `dataSync` with the notification "Waiting for
///   payment answer" (SendWaitService.kt), started as the app leaves the front, stopped as soon
///   as nothing waits, when the app comes back, or after [sendWaitWindow]. Without the
///   notification permission no service starts: the app runs only as long as Android lets a
///   background app run.
/// * iOS: a background task (`beginBackgroundTask`, about 30 seconds), ended when nothing
///   waits, when the app comes back, or by iOS at its expiry.
///
/// Meanwhile the collect loop keeps running: the Epicbox listener takes the answer as it comes,
/// and [SendWaitNotifier] drains the payments address every [sendWaitTick] while the listener
/// is not connected. On the return to the front, and before the details screen offers Cancel,
/// [SendWaitNotifier.collect] reads the mailbox once whatever the listener says, so an answer
/// that arrived meanwhile finishes the payment instead of being refused after a cancel.
///
/// The auto-lock in the background locks the wallet on time as always. While a send waits it
/// hands the session over ([SendWaitNotifier.hold]) instead of closing it: the lock screen is
/// up and nothing of the wallet can be seen or used, and the held session only collects and
/// finalizes the answer every [sendWaitTick]. It is closed when nothing waits, when the app
/// comes back to the front, after [sendWaitWindow], and before any unlock, wallet creation or
/// delete opens the wallet's files again ([SendWaitNotifier.release]).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState, Locale, WidgetsBinding, WidgetsBindingObserver;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_log.dart';
import 'l10n.dart';
import 'models.dart';
import 'network_gate.dart' show NetGate;
import 'providers.dart';
import 'settings.dart';
import 'wallet_service.dart' show WalletSession;

/// How long after its creation a send counts as waiting, and the longest the app is kept
/// running for one: an answer later than this is collected at the next opening.
const sendWaitWindow = Duration(minutes: 30);

/// How often the background collect runs while a send waits and the listener is down.
const sendWaitTick = Duration(seconds: 15);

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

/// What the app knows about waiting sends.
@immutable
class SendWait {
  const SendWait({this.waiting = 0, this.away = false});

  /// Sends waiting for their answer ([awaitsAnswer]).
  final int waiting;

  /// The app is in the background.
  final bool away;

  /// The app is being kept running in the background for a waiting send; the away auto-lock
  /// hands the session over then ([SendWaitNotifier.hold]).
  bool get keepsAlive => waiting > 0 && away;

  SendWait copyWith({int? waiting, bool? away}) => SendWait(waiting: waiting ?? this.waiting, away: away ?? this.away);

  @override
  bool operator ==(Object other) => other is SendWait && other.waiting == waiting && other.away == away;

  @override
  int get hashCode => Object.hash(waiting, away);
}

/// The system side: keep the app running in the background while a send waits.
class SendWaitPlatform {
  const SendWaitPlatform();

  static const _channel = MethodChannel('epic_wallet/send_wait');

  bool get _phone =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Asks for what the background needs, once, while the app is in front: on Android 13+ the
  /// notification permission. Refused, the app falls back to the short background grace.
  Future<void> prepare() => _call('prepare');

  /// Whether a send waits, with the notification's words in the app's language (Android).
  Future<void> setWaiting(bool waiting, {String? title, String? text, String? channel}) => _call('setWaiting', {
    'waiting': waiting,
    'title': ?title,
    'text': ?text,
    'channel': ?channel,
    'capMs': sendWaitWindow.inMilliseconds,
  });

  Future<void> _call(String method, [Object? args]) async {
    if (!_phone) return;
    try {
      await _channel.invokeMethod<void>(method, args);
    } on MissingPluginException {
      // An older build or a test: nothing keeps the app running.
    } on PlatformException catch (e) {
      logWarn('send-wait', '$method failed: ${e.code}');
    }
  }
}

/// The system side, replaced in tests.
final sendWaitPlatformProvider = Provider<SendWaitPlatform>((ref) => const SendWaitPlatform());

/// Waiting sends of the open wallet. Kept alive for the app's life (app.dart).
final sendWaitProvider = NotifierProvider<SendWaitNotifier, SendWait>(SendWaitNotifier.new);

/// What outlives a rebuild of [SendWaitNotifier] (Riverpod makes a new notifier each time
/// the wallet opens or locks).
class _Kept {
  /// The system is told a send waits.
  bool told = false;

  /// The notification permission was asked for.
  bool prepared = false;

  /// The app is in the background.
  bool away = false;

  /// The session the lock handed over ([SendWaitNotifier.hold]).
  _HeldSend? held;
}

final _keptProvider = Provider<_Kept>((ref) => _Kept());

class SendWaitNotifier extends Notifier<SendWait> {
  _Life? _life;
  Timer? _tick;
  Future<void>? _collecting;
  late _Kept _kept;

  @override
  SendWait build() {
    final session = ref.watch(sessionProvider);
    final platform = _platform;
    final kept = _kept = ref.read(_keptProvider);
    ref.onDispose(() {
      _tick?.cancel();
      _tick = null;
      _life?.dispose();
      _life = null;
      if (kept.told) {
        kept.told = false;
        // After the build that follows: a session held by the lock keeps the system told.
        scheduleMicrotask(() {
          if (kept.held == null && !kept.told) unawaited(platform.setWaiting(false));
        });
      }
    });
    _life = _Life.start(_lifecycle);
    if (session == null) return SendWait(away: kept.away);
    ref.listen(homeProvider, (_, next) {
      final data = next.value;
      if (data != null && data.session == session) _count(data.transactions);
    });
    return SendWait(away: kept.away);
  }

  SendWaitPlatform get _platform => ref.read(sendWaitPlatformProvider);

  DateTime _now() => ref.read(clockProvider)();

  void _set(SendWait next) {
    if (!ref.mounted || next == state) return;
    state = next;
    _apply(next);
  }

  void _count(Iterable<TxEntry> txs) {
    if (!ref.mounted) return;
    _set(state.copyWith(waiting: waitingSends(txs, _now())));
  }

  /// The send screen's payment, the moment it is out: counted before Home reads it again, so
  /// the app going away right after the send already keeps it running.
  void sent(TxEntry tx) {
    if (!ref.mounted || !awaitsAnswer(tx, _now())) return;
    if (state.waiting == 0) _set(state.copyWith(waiting: 1));
  }

  void _lifecycle(AppLifecycleState s) {
    switch (s) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _kept.away = true;
        _set(state.copyWith(away: true));
      case AppLifecycleState.resumed when state.away:
        _kept.away = false;
        _set(state.copyWith(away: false));
        if (state.waiting > 0) unawaited(collect('resume'));
      default:
    }
  }

  /// Tells the system, and runs the background collect while away.
  void _apply(SendWait s) {
    if (s.waiting > 0 && !s.away && !_kept.prepared) {
      _kept.prepared = true;
      unawaited(_platform.prepare());
    }
    final waiting = s.waiting > 0;
    if (waiting != _kept.told) {
      _kept.told = waiting;
      final l = _strings();
      logInfo('send-wait', waiting ? 'waiting for ${s.waiting} answer(s)' : 'nothing waiting');
      unawaited(
        _platform.setWaiting(
          waiting,
          title: l.sendWaitNotificationTitle,
          text: l.sendWaitNotificationText,
          channel: l.sendWaitNotificationChannel,
        ),
      );
    }
    if (s.keepsAlive) {
      _tick ??= Timer.periodic(sendWaitTick, (_) => unawaited(_background()));
    } else {
      _tick?.cancel();
      _tick = null;
    }
  }

  /// One background round: drains while the listener is not connected (it takes answers as
  /// they come otherwise), then counts again from the stored rows.
  Future<void> _background() async {
    final session = ref.read(sessionProvider);
    if (session == null) return;
    final listening = ref.exists(listenerProvider) && ref.read(listenerProvider).connected;
    if (!listening) await ref.read(paymentsDrainProvider.notifier).drain();
    await _recount(session);
  }

  Future<void> _recount(WalletSession session) async {
    try {
      final txs = await session.transactions(refresh: false);
      if (!ref.mounted || ref.read(sessionProvider) != session) return;
      _count(txs);
    } catch (_) {
      // The next round or the home refresh counts again.
    }
  }

  /// Reads the mailbox once, whatever the listener's state, and waits for it: an answer that
  /// is there finishes its payment. Then counts again. Used on the return to the front and
  /// before Cancel is offered on a waiting send.
  Future<void> collect(String why) => _collecting ??= _collect(why).whenComplete(() => _collecting = null);

  Future<void> _collect(String why) async {
    final session = ref.read(sessionProvider);
    if (session == null) return;
    logInfo('send-wait', 'collect ($why)');
    await ref.read(paymentsDrainProvider.notifier).drain();
    await _recount(session);
  }

  /// The auto-lock in the background ([SessionNotifier.lock]'s handOff): while a send waits
  /// and the app is away, takes [session] over and answers true. The held session collects
  /// and finalizes the answer every [sendWaitTick] and nothing else; it is disposed when
  /// nothing waits, on the return to the front, after [sendWaitWindow], or by [release]. The
  /// system stays told until then.
  bool hold(WalletSession session) {
    if (!ref.mounted || !state.keepsAlive) return false;
    final kept = _kept;
    final previous = kept.held;
    if (previous != null) unawaited(previous.end('replaced'));
    logInfo('send-wait', 'wallet locked: the waiting send goes on collecting');
    final platform = _platform;
    late final _HeldSend held;
    held = _HeldSend(
      session,
      // The clock itself: this notifier is gone after the lock's rebuild.
      now: ref.read(clockProvider),
      onEnded: () {
        if (!identical(kept.held, held)) return;
        kept.held = null;
        // A wallet opened meanwhile tells the system itself.
        if (!kept.told) unawaited(platform.setWaiting(false));
      },
    );
    kept.held = held;
    return true;
  }

  /// Closes a session [hold] took over, and waits until it is closed: before any unlock,
  /// creation or delete opens the wallet's files again.
  Future<void> release(String why) async {
    final held = _kept.held;
    if (held == null) return;
    await held.end(why);
  }

  /// A session is held after the lock ([hold]).
  @visibleForTesting
  bool get holding => _kept.held != null;

  AppLocalizations _strings() {
    final locale = ref.read(appSettingsProvider).value?.locale;
    try {
      return lookupAppLocalizations(locale ?? PlatformDispatcher.instance.locale);
    } on FlutterError {
      return lookupAppLocalizations(const Locale('en'));
    }
  }
}

/// A session the auto-lock handed over while a send waits ([SendWaitNotifier.hold]).
class _HeldSend {
  _HeldSend(this.session, {required this.now, required this.onEnded}) {
    _life = _Life.start((s) {
      if (s == AppLifecycleState.resumed) unawaited(end('resume'));
    });
    _cap = Timer(sendWaitWindow, () => unawaited(end('time limit')));
    _tick = Timer.periodic(sendWaitTick, (_) => unawaited(_round()));
    unawaited(_round());
  }

  final WalletSession session;
  final DateTime Function() now;
  final void Function() onEnded;
  late final Timer _cap;
  late final Timer _tick;
  _Life? _life;
  Future<void>? _running;
  Future<void>? _ending;
  bool _ended = false;

  Future<void> _round() {
    if (_ended) return Future.value();
    return _running ??= _collect().whenComplete(() => _running = null);
  }

  Future<void> _collect() async {
    if (!NetGate.restricted) {
      try {
        await session.drainPayments();
      } catch (e) {
        logWarn('send-wait', 'collect while locked failed: ${e.runtimeType}');
      }
    }
    if (_ended) return;
    try {
      final txs = await session.transactions(refresh: false);
      if (waitingSends(txs, now()) == 0) unawaited(end('nothing waits'));
    } catch (_) {
      // The next round reads again.
    }
  }

  /// Stops the rounds, lets the one under way finish, and disposes the session.
  Future<void> end(String why) => _ending ??= _end(why);

  Future<void> _end(String why) async {
    _ended = true;
    _tick.cancel();
    _cap.cancel();
    _life?.dispose();
    _life = null;
    final running = _running;
    if (running != null) await running;
    logInfo('send-wait', 'locked session closed ($why)');
    session.dispose();
    onEnded();
  }
}

/// The app's lifecycle for [SendWaitNotifier]. A plain observer rather than an
/// AppLifecycleListener: the notifier rebuilds when the wallet locks, which can happen while
/// the binding dispatches a lifecycle change, and the binding still calls an observer removed
/// during that dispatch.
class _Life with WidgetsBindingObserver {
  _Life(this._onChange);

  final void Function(AppLifecycleState) _onChange;
  bool _gone = false;

  /// Null without a widgets binding (a plain unit test): no lifecycle.
  static _Life? start(void Function(AppLifecycleState) onChange) {
    final WidgetsBinding binding;
    try {
      binding = WidgetsBinding.instance;
    } on Object {
      return null;
    }
    return _Life(onChange).._add(binding);
  }

  void _add(WidgetsBinding binding) => binding.addObserver(this);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_gone) _onChange(state);
  }

  void dispose() {
    _gone = true;
    WidgetsBinding.instance.removeObserver(this);
  }
}
