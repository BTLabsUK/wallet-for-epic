// SPDX-License-Identifier: Apache-2.0
/// Sign in with Epic Cash: a website asks, by a link or a QR code, and the wallet answers with
/// a signature made by a key of its own for that site. No coins move.
///
/// [SignInWallet] is what the UI calls (LEPIC's `signInCheck` and `signInApprove` behind it);
/// [FakeSignIn] stands in for tests, the tour and the mock wallets. The link's shape is in
/// `signin_link.dart`, the list of sites signed in to in `signin_sites.dart`.
library;

import 'dart:async';

import 'package:meta/meta.dart' show immutable;

import '../models.dart' show WalletError, WalletErrorKind;
import '../wallet_service.dart' show WalletSession;
import 'signin_link.dart';

/// How the answer reaches the site.
enum SignInReturn {
  /// The wallet posts it to the site.
  post,

  /// The wallet opens the site in the browser with the answer in the address.
  redirect,
}

/// A sign-in request the wallet has checked: what the approve screen shows.
@immutable
class SignInRequest {
  const SignInRequest({
    required this.origin,
    required this.host,
    required this.keyOrigin,
    required this.related,
    required this.accountId,
    required this.expiresAtMs,
    required this.returnMode,
    required this.localDev,
  });

  /// The site asking, `https://host[:port]`.
  final String origin;

  /// [origin] without its scheme, for display.
  final String host;

  /// The site whose account is asked for: [origin] unless [related].
  final String keyOrigin;

  /// The site shares the account of [keyOrigin], which lists it.
  final bool related;

  /// The public key the site sees for this wallet, 66 hex characters.
  final String accountId;

  /// When the request expires, in milliseconds since the epoch.
  final int expiresAtMs;
  final SignInReturn returnMode;

  /// A site on this computer, for testing.
  final bool localDev;

  /// [keyOrigin] without its scheme, for display.
  String get keyHost {
    final h = originHost(keyOrigin);
    return h.isEmpty ? keyOrigin : h;
  }
}

/// A sign-in the wallet signed and handed over.
@immutable
class SignInDone {
  const SignInDone({this.redirectUrl});

  /// The address to open in the browser, which carries the answer to the site; null when the
  /// wallet posted the answer and the site accepted it.
  final String? redirectUrl;
}

/// Sign-in calls of an open wallet. Both take the link in its `epic-signin:` form
/// ([parseSignInLink]) and throw [WalletError] with a `signIn…` kind.
abstract interface class SignInWallet {
  /// Reads and checks the request; asks the other site when the link names one. Signs and
  /// sends nothing.
  Future<SignInRequest> check(String link);

  /// Checks again, signs, and delivers the answer.
  Future<SignInDone> approve(String link);
}

/// A session that holds sign-in calls: the LEPIC session and the fake one.
abstract interface class SignInCapable {
  SignInWallet? get signInWallet;
}

extension SignInOf on WalletSession {
  /// This session's sign-in calls, or null for one without them.
  SignInWallet? get signIn {
    // A pattern, not `is`, as in PushOf (wallet_service.dart).
    if (this case final SignInCapable c) return c.signInWallet;
    return null;
  }
}

/// Scripted sign-in for tests, the tour and the mock wallets: reads the link's own fields.
class FakeSignIn implements SignInWallet {
  /// The next call throws this, once.
  WalletError? failNext;

  /// [approve] throws this, once (after a [check] that passed).
  WalletError? failApprove;

  /// Holds [check] or [approve] until a test completes it.
  Completer<void>? checkHold;
  Completer<void>? approveHold;

  /// The calls made, in order: `check` and `approve`.
  final List<String> calls = [];

  /// The key every site sees, unless [accountIds] names one for its key origin.
  String accountId = '02${'a1b2c3d4e5f60718' * 4}';
  final Map<String, String> accountIds = {};

  @override
  Future<SignInRequest> check(String link) async {
    calls.add('check');
    await checkHold?.future;
    _fail();
    return _read(link);
  }

  @override
  Future<SignInDone> approve(String link) async {
    calls.add('approve');
    await approveHold?.future;
    _fail();
    final failed = failApprove;
    if (failed != null) {
      failApprove = null;
      throw failed;
    }
    final request = _read(link);
    if (request.returnMode == SignInReturn.post) return const SignInDone();
    final cb = Uri.splitQueryString(link.substring(link.indexOf('?') + 1))['cb']!;
    return SignInDone(redirectUrl: '$cb${cb.contains('?') ? '&' : '?'}epic_signin=ZmFrZQ');
  }

  void _fail() {
    final failed = failNext;
    if (failed == null) return;
    failNext = null;
    throw failed;
  }

  SignInRequest _read(String link) {
    const bad = WalletError(kind: WalletErrorKind.signInBadLink, message: 'not a sign-in link');
    final at = link.indexOf('?');
    if (!link.startsWith(signInScheme) || at < 0) throw bad;
    final Map<String, String> q;
    try {
      q = Uri.splitQueryString(link.substring(at + 1));
    } on Object {
      throw bad;
    }
    final origin = q['origin'] ?? '';
    final host = originHost(origin);
    final expires = DateTime.tryParse(q['exp'] ?? '');
    if (host.isEmpty || q['nonce'] == null || q['cb'] == null || expires == null) throw bad;
    final primary = q['primary'];
    final keyOrigin = primary == null || primary == origin ? origin : primary;
    return SignInRequest(
      origin: origin,
      host: host,
      keyOrigin: keyOrigin,
      related: keyOrigin != origin,
      accountId: accountIds[keyOrigin] ?? accountId,
      expiresAtMs: expires.millisecondsSinceEpoch,
      returnMode: q['ret'] == 'redirect' ? SignInReturn.redirect : SignInReturn.post,
      localDev: origin.startsWith('http://'),
    );
  }
}
