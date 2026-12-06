// SPDX-License-Identifier: Apache-2.0
/// The payments listener on push sessions to the Epicbox relays (mux/1), as the app uses them.
/// LEPIC only offers the abilities (`EpicboxPush`) and reads the contacts on its own sessions;
/// the policy for the listener is here: which group.
///
/// With `epicbox.mux` on and a relay that offers mux/1, the listener shares one socket per
/// relay and group. A relay without mux/1 falls back by itself (the listener keeps its own
/// socket) and its session says `notOffered`. With `epicbox.mux` off none of this is called.
///
/// Groups: while the relays are reached through tor the listener is in group `pay`, apart from
/// the contacts (so a relay cannot tell the payments address from the contacts by what shares a
/// connection); otherwise it is in `main`. LEPIC says the route
/// ([WalletSession.epicboxThroughTor]) and picks the contacts' group by the same flag, so both
/// agree from the first connection.
library;

import 'dart:async';

import 'log.dart';
import 'settings_file/host_settings.dart' show AppConfig;
import 'wallet_service.dart';

/// The group of the payments listener.
class MuxGroups {
  const MuxGroups({required this.listener});

  final String listener;
}

/// The app's settings for push sessions, from `[epicbox]` of `app-config.toml`.
class MuxPolicy {
  const MuxPolicy({required this.enabled, required this.waitingEveryS});

  factory MuxPolicy.of(AppConfig c) => MuxPolicy(enabled: c.epicboxMux, waitingEveryS: c.epicboxMuxWaitingCheckS);

  final bool enabled;

  /// How often a session asks the relay whether mail waits, in seconds.
  final int waitingEveryS;

  static const String payGroup = 'pay';
  static const String mainGroup = 'main';

  /// Through tor: a socket of its own. Direct: the shared one.
  MuxGroups groupsFor({required bool throughTor}) => MuxGroups(listener: throughTor ? payGroup : mainGroup);
}

/// One open wallet's push sessions: starts the listener through them. Made by [EpicboxMux.of],
/// null when the setting is off or the session cannot.
class EpicboxMux {
  EpicboxMux._(this.session, this._push, this.policy);

  /// The mux of [session], or null when [policy] is off or the session has no push sessions.
  static EpicboxMux? of(WalletSession? session, MuxPolicy policy) {
    final push = session?.push;
    if (session == null || push == null || !policy.enabled) return null;
    return EpicboxMux._(session, push, policy);
  }

  final WalletSession session;
  final EpicboxPush _push;
  final MuxPolicy policy;

  /// The groups for the relays' route now. A session that cannot say counts as direct.
  Future<MuxGroups> groups() async {
    var throughTor = false;
    try {
      throughTor = await session.epicboxThroughTor();
    } on Object catch (error) {
      logWarn('mux', 'tor route unread: ${error.runtimeType}');
    }
    return policy.groupsFor(throughTor: throughTor);
  }

  /// The payments listener through the push session of its group; the stream of
  /// [WalletSession.startListener] when a relay does not offer mux/1 (LEPIC falls back itself).
  Stream<ListenerEvent> startListener() async* {
    final g = await groups();
    logInfo('mux', 'listener via ${g.listener} (${g.listener == 'pay' ? 'through tor' : 'direct'})');
    yield* _push.startListenerVia(group: g.listener, waitingEveryS: policy.waitingEveryS);
  }

  /// The sessions in use now.
  List<PushSession> sessions() {
    try {
      return _push.pushSessions();
    } on Object {
      return const [];
    }
  }
}
