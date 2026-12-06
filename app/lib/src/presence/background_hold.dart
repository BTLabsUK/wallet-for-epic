// SPDX-License-Identifier: Apache-2.0
/// Holds: reasons to keep the app running in the background (design section 4), and the
/// wallet session the auto-lock hands over while one is wanted.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_log.dart';
import '../settings.dart' show clockProvider;
import '../wallet_service.dart';
import 'presence_platform.dart';

export 'presence_platform.dart' show HoldReason, HoldWant, HoldWords;

/// The wanted holds, by reason. Kept for the app's life.
final backgroundHoldProvider = NotifierProvider<BackgroundHoldNotifier, Map<HoldReason, HoldWant>>(
  BackgroundHoldNotifier.new,
);

/// Owns the set of wanted holds and tells the platform the one with the latest deadline. Owns
/// the [HeldSession] too: a hold ends, so does the session kept for it.
class BackgroundHoldNotifier extends Notifier<Map<HoldReason, HoldWant>> {
  HoldWant? _told;
  Timer? _deadline;
  HeldSession? _held;

  /// The platform said its hold started, and has not said it ended or refused it since.
  bool _running = false;

  /// The listener events of the kept session ([adopt]), for the wants that end on them.
  final StreamController<ListenerEvent> _heldEvents = StreamController<ListenerEvent>.broadcast(sync: true);

  PresencePlatform get _platform => ref.read(presencePlatformProvider);

  @override
  Map<HoldReason, HoldWant> build() {
    final events = _platform.events.listen(_onEvent);
    ref.onDispose(() {
      unawaited(events.cancel());
      _deadline?.cancel();
      unawaited(_heldEvents.close());
    });
    return const {};
  }

  /// Wants [want], replacing a want of the same reason, and tells the platform at once.
  Future<void> want(HoldWant want) async {
    if (!want.until.isAfter(_now())) {
      logInfo('presence', 'hold ${want.reason.name} dropped: past its deadline');
      return;
    }
    state = {...state, want.reason: want};
    logInfo('presence', 'hold ${want.reason.name} wanted');
    await _changed();
  }

  /// Drops the want of [reason]; the others stay.
  Future<void> drop(HoldReason reason, String why) async {
    if (!state.containsKey(reason)) return;
    state = {...state}..remove(reason);
    logInfo('presence', 'hold ${reason.name} dropped ($why)');
    await _changed();
    if (state.isEmpty) await closeHeld('no hold');
  }

  /// The auto-lock in the background (`lockWallet`'s handOff): while a hold is wanted and the
  /// platform runs it, keeps [session] open past the lock and answers true. A hold refused or
  /// not started keeps nothing: the app is not held, so the session closes with the lock. The
  /// kept session closes when the hold ends, or by [closeHeld] (presence calls it on return to
  /// the front); the `send` want goes with it, and the next opening counts the sends again.
  bool keep(WalletSession session) {
    if (state.isEmpty || !_running) return false;
    final previous = _held;
    _held = null;
    if (previous != null) unawaited(previous.end('replaced'));
    logInfo('presence', 'wallet locked: its session stays open for the hold');
    late final HeldSession held;
    held = HeldSession(session, onEnded: () {
      if (!identical(_held, held)) return;
      _held = null;
      unawaited(drop(HoldReason.send, 'locked session closed'));
    });
    _held = held;
    return true;
  }

  /// The listener of the session just locked hands over its event [subscription]: when that
  /// session is the kept one, its events go on to [heldEvents] until it closes, and this
  /// answers true. Otherwise the caller cancels it.
  bool adopt(WalletSession session, StreamSubscription<ListenerEvent> subscription) {
    final held = _held;
    if (held == null || !identical(held.session, session)) return false;
    held.adopt(subscription, _heldEvents.add);
    return true;
  }

  /// The kept session's listener events ([adopt]).
  Stream<ListenerEvent> get heldEvents => _heldEvents.stream;

  /// The session kept past the lock ([keep]), while it is open.
  WalletSession? get heldSession => _held?.session;

  /// Closes the session [keep] kept, and waits until it is closed: before any unlock,
  /// creation or delete opens the wallet's files again.
  Future<void> closeHeld(String why) async => _held?.end(why);

  /// A session is kept past the lock ([keep]).
  bool get holding => _held != null;

  Future<void> _changed() async {
    _arm();
    final latest = _latest();
    if (latest == _told) return;
    _told = latest;
    await _platform.setHold(latest);
  }

  HoldWant? _latest() {
    HoldWant? latest;
    for (final w in state.values) {
      if (latest == null || w.until.isAfter(latest.until)) latest = w;
    }
    return latest;
  }

  /// One timer, for the nearest deadline.
  void _arm() {
    _deadline?.cancel();
    _deadline = null;
    if (state.isEmpty) return;
    final nearest = state.values.map((w) => w.until).reduce((a, b) => a.isBefore(b) ? a : b);
    _deadline = Timer(nearest.difference(_now()), _dropPast);
  }

  void _dropPast() {
    _deadline = null;
    final now = _now();
    final past = [for (final w in state.values) if (!w.until.isAfter(now)) w.reason];
    if (past.isEmpty) return _arm();
    for (final reason in past) {
      unawaited(drop(reason, 'deadline'));
    }
  }

  /// A hold the platform refused or ended takes the kept session with it, and is logged here:
  /// presence skips it in the front. The user's Stop drops every want: the platform has
  /// already stopped.
  void _onEvent(PlatformEvent event) {
    if (event is! HoldEvent) return;
    _running = event.state == HoldState.started;
    if (_running) {
      final reason = event.reason == null ? '' : ' ${event.reason!.name}';
      logInfo('presence', 'hold$reason started by the platform (${event.why})');
      return;
    }
    if (event.why != 'front') {
      final reason = event.reason == null ? '' : ' ${event.reason!.name}';
      logInfo('presence', 'hold$reason ${event.state.name} by the platform (${event.why})');
    }
    unawaited(closeHeld('hold ${event.state.name}: ${event.why}'));
    if (event.state == HoldState.ended && event.why == 'user') {
      for (final reason in [...state.keys]) {
        unawaited(drop(reason, 'stopped by the user'));
      }
    }
  }

  DateTime _now() => ref.read(clockProvider)();
}

/// A wallet session the auto-lock handed over while a hold is wanted
/// ([BackgroundHoldNotifier.keep]). It ends when told to.
class HeldSession {
  HeldSession(this.session, {required this.onEnded});

  final WalletSession session;
  final void Function() onEnded;
  Future<void>? _ending;
  StreamSubscription<ListenerEvent>? _events;

  /// Sends the events of the session's listener to [onEvent] until the session ends.
  void adopt(StreamSubscription<ListenerEvent> events, void Function(ListenerEvent) onEvent) {
    if (_ending != null) {
      unawaited(events.cancel());
      return;
    }
    _events = events..onData(onEvent);
  }

  /// Disposes the session, once.
  Future<void> end(String why) => _ending ??= _end(why);

  Future<void> _end(String why) async {
    logInfo('presence', 'locked session closed ($why)');
    final events = _events;
    _events = null;
    if (events != null) unawaited(events.cancel());
    session.dispose();
    onEnded();
  }
}
