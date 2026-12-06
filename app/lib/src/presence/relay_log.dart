/// The state of each Epicbox relay's push session in the app's log: which relay (and group,
/// `pay` through tor or `main` direct) paused, attached again, is reconnecting or stopped, and
/// when. LEPIC logs the same at info only as one summary line (`network paused sockets=N`); this
/// is the per-relay view, so a report shows which relay did not come back after a return.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_log.dart';
import '../providers.dart' show sessionProvider;
import '../wallet_service.dart';

/// Keeps the log of the open wallet's relay sessions: read once at start (presence does), it
/// follows each session that has push sessions until the wallet locks.
final relayLogProvider = Provider<void>((ref) {
  StreamSubscription<PushEvent>? events;
  final last = <String, PushState>{};

  void attach(WalletSession? session) {
    unawaited(events?.cancel());
    events = null;
    last.clear();
    final push = session?.push;
    if (push == null) return;
    final now = push.pushSessions();
    for (final s in now) {
      last['${s.relay} ${s.group}'] = s.state;
    }
    if (now.isNotEmpty) {
      logInfo('relay', 'sessions: ${now.map((s) => '${s.relay} (${s.group}) ${s.state.name}').join(', ')}');
    }
    events = push.watchPushSessions().listen((event) {
      final state = event.state;
      if (event.kind != PushEventKind.state || state == null) return;
      final key = '${event.relay} ${event.group}';
      final before = last[key];
      // LEPIC repeats a state on a retry: only a change is a line.
      if (before == state) return;
      last[key] = state;
      logInfo('relay', '${event.relay} (${event.group}): ${before?.name ?? 'new'} -> ${state.name}');
    });
  }

  ref.listen(sessionProvider, (_, next) => attach(next), fireImmediately: true);
  ref.onDispose(() => unawaited(events?.cancel()));
});
