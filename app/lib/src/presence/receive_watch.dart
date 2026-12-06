// SPDX-License-Identifier: Apache-2.0
/// The watch for an incoming payment after the user copied or shared a receive address or
/// link (design section 4, reason `receive`).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_log.dart';
import '../l10n.dart' show AppLocalizations;
import '../models.dart' show ListenerEvent, ListenerEventKind;
import '../settings.dart' show clockProvider;
import '../settings_file/host_settings.dart' show appConfig;
import 'background_hold.dart';

/// The receive hold's notification, in the app's language.
HoldWords receiveWatchWords(AppLocalizations l) => HoldWords(
  title: l.receiveWatchNotificationTitle,
  text: l.receiveWatchNotificationText,
  stop: l.holdNotificationStop,
  channel: l.sendWaitNotificationChannel,
);

/// A receive address or link was copied or shared: the watch (re)starts.
void startReceiveWatch(WidgetRef ref, AppLocalizations l) =>
    ref.read(receiveWatchProvider.notifier).start(receiveWatchWords(l));

/// The watch's deadline; null when no watch runs.
final receiveWatchProvider = NotifierProvider<ReceiveWatchNotifier, DateTime?>(ReceiveWatchNotifier.new);

/// Owns the receive watch: it wants the `receive` hold for `presence.receive_watch_s` from the
/// last copy or share, and ends at the first received payment or at the deadline.
class ReceiveWatchNotifier extends Notifier<DateTime?> {
  Timer? _deadline;

  @override
  DateTime? build() {
    // After the auto-lock, the session kept for the hold still listens: its payments end the
    // watch too.
    final held = _hold.heldEvents.listen(heard);
    ref.onDispose(() {
      _deadline?.cancel();
      unawaited(held.cancel());
    });
    return null;
  }

  /// A copy or share of a receive address or link: (re)starts the window. [words] are the
  /// hold notification's, in the app's language.
  void start(HoldWords words) {
    final window = appConfig.receiveWatch;
    final until = ref.read(clockProvider)().add(window);
    _deadline?.cancel();
    _deadline = Timer(window, () => end('deadline'));
    state = until;
    logInfo('presence', 'receive watch for ${window.inSeconds} s');
    unawaited(_hold.want(HoldWant(reason: HoldReason.receive, until: until, words: words)));
  }

  /// A listener event: the first received payment ends the watch. Events about our own sends
  /// do not.
  void heard(ListenerEvent event) {
    if (event.kind == ListenerEventKind.received) end('payment received');
  }

  /// Ends the watch and drops its hold.
  void end(String why) {
    if (state == null) return;
    _deadline?.cancel();
    _deadline = null;
    state = null;
    logInfo('presence', 'receive watch ended ($why)');
    unawaited(_hold.drop(HoldReason.receive, why));
  }

  BackgroundHoldNotifier get _hold => ref.read(backgroundHoldProvider.notifier);
}
