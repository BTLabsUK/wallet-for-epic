// SPDX-License-Identifier: Apache-2.0
/// The steps of one sign-in, shared by the phone's sheet and the desktop's dialog: check the
/// request, wait for the user, sign and deliver, open the browser when the site asks for it.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../l10n.dart' show AppLocalizations, localDay, localDayMonth;
import '../log.dart';
import '../models.dart' show WalletError, WalletErrorKind;
import '../network_gate.dart';
import 'signin.dart';
import 'signin_link.dart';

enum SignInPhase {
  /// Nothing asked yet: the network mode holds it, or the screen has not started it.
  idle,

  /// The request is being checked.
  checking,

  /// Checked: the user decides.
  ready,

  /// Signing and delivering.
  sending,

  /// Signed in.
  done,

  /// A step failed: [SignInFlow.error].
  failed,
}

/// One sign-in from a link. The screen calls [check] once the network mode allows it, shows
/// [phase], and calls [approve] on Sign in.
class SignInFlow extends ChangeNotifier {
  SignInFlow({
    required this.link,
    required this.wallet,
    required this.openUrl,
    required this.onSignedIn,
    this.stillOpen = _open,
  });

  static bool _open() => true;

  /// The request in its `epic-signin:` form ([parseSignInLink]).
  final String link;

  /// The open wallet's sign-in calls; null when it has none.
  final SignInWallet? wallet;

  /// Opens an address in the browser; false when nothing opened.
  final Future<bool> Function(String url) openUrl;

  /// Told once the site has the answer (or the browser carrying it opened).
  final Future<void> Function(SignInRequest request) onSignedIn;

  /// Whether [wallet] is still the open one, unlocked. A sign-in that ends after a lock or
  /// another wallet opened neither opens the browser nor notes the site.
  final bool Function() stillOpen;

  SignInPhase phase = SignInPhase.idle;
  SignInRequest? request;

  /// What failed; a [SignInBrowserClosed] when the browser did not open.
  Object? error;

  /// The failed step was [approve]: Try again signs again instead of checking again.
  bool _failedSending = false;
  bool _disposed = false;

  /// Whether Try again can help: the failure was a connection's, not the request's.
  bool get canRetry => phase == SignInPhase.failed && signInRetryable(error);

  /// Reads and checks the request. Nothing is signed or sent to the asking site.
  Future<void> check() async {
    if (phase != SignInPhase.idle && phase != SignInPhase.failed) return;
    final w = wallet;
    if (w == null) return _fail(const SignInUnavailable(), sending: false);
    _set(SignInPhase.checking);
    try {
      request = await w.check(link);
      _set(SignInPhase.ready);
    } catch (e) {
      _fail(e, sending: false);
    }
  }

  /// Signs and delivers the answer; opens the browser when the site takes it that way.
  Future<void> approve() async {
    final w = wallet, r = request;
    if (w == null || r == null) return;
    if (phase != SignInPhase.ready && phase != SignInPhase.failed) return;
    _set(SignInPhase.sending);
    try {
      final done = await w.approve(link);
      if (!stillOpen()) return _fail(const SignInUnavailable(), sending: false);
      final url = done.redirectUrl;
      if (url != null && !await openUrl(url)) return _fail(const SignInBrowserClosed(), sending: true);
    } catch (e) {
      return _fail(e, sending: true);
    }
    if (!stillOpen()) return _fail(const SignInUnavailable(), sending: false);
    // The site has its answer: a list that cannot be updated does not undo the sign-in.
    try {
      await onSignedIn(r);
    } catch (e) {
      logWarn('signin', 'the sign-in could not be noted: ${e.runtimeType}');
    }
    _set(SignInPhase.done);
  }

  /// Try again: the step that failed.
  Future<void> retry() => _failedSending && request != null ? approve() : check();

  void _fail(Object e, {required bool sending}) {
    error = e;
    _failedSending = sending;
    _set(SignInPhase.failed);
  }

  void _set(SignInPhase next) {
    phase = next;
    if (next != SignInPhase.failed) error = null;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// The open wallet has no sign-in calls.
class SignInUnavailable implements Exception {
  const SignInUnavailable();
}

/// The answer was signed, and the browser that carries it to the site did not open.
class SignInBrowserClosed implements Exception {
  const SignInBrowserClosed();
}

/// Whether [request]'s answer goes back through the browser while the network mode keeps the
/// browser shut (Tor only: the system browser can't go through the app's tor). Nothing is
/// signed then: the answer could not reach the site.
bool signInBrowserOff(SignInRequest request) =>
    request.returnMode == SignInReturn.redirect &&
    !NetGate.allows(NetDial.browser, Uri.tryParse(request.origin)?.host ?? '');

/// Whether trying [error]'s step again can help.
bool signInRetryable(Object? error) => switch (error) {
  WalletError(:final kind) => switch (kind) {
    WalletErrorKind.signInRelatedUnavailable ||
    WalletErrorKind.signInSiteUnreachable ||
    WalletErrorKind.transportFailed => true,
    _ => false,
  },
  _ => false,
};

/// The line for a failed sign-in. The two errors about a second site name both sites when
/// [link] gives them; every other error reads as [describe] has it (the phone's
/// `describeError`, the desktop's `deskErrorText`).
String signInErrorText(
  AppLocalizations l,
  Object error,
  String link, {
  required String Function(Object error) describe,
}) {
  if (error is SignInUnavailable) return l.deskSignInUnavailable;
  if (error is SignInBrowserClosed) return l.deskSignInBrowserFailed;
  if (error is WalletError) {
    final hosts = signInLinkHosts(link);
    final primary = hosts?.primary;
    if (hosts != null && primary != null) {
      if (error.kind == WalletErrorKind.signInNotRelated) return l.deskSignInErrNotRelated(hosts.site, primary);
      if (error.kind == WalletErrorKind.signInRelatedUnavailable) {
        return l.deskSignInErrRelatedDown(hosts.site, primary);
      }
    }
  }
  return describe(error);
}

/// "Signed in today" or "Signed in 12 Nov" (with the year when it is another one), for a
/// site's row in the list.
String signInWhenText(AppLocalizations l, DateTime last, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final t = last.toLocal();
  if (t.year == today.year && t.month == today.month && t.day == today.day) return l.deskSignInSignedToday;
  return l.deskSignInSignedOn(t.year == today.year ? localDayMonth(l, t) : localDay(l, t));
}
