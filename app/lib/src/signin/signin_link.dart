// SPDX-License-Identifier: Apache-2.0
/// Sign-in links: what a site shows, as a link or a QR code, to ask this wallet to sign in.
///
/// - `epic-signin:?<query>` is the form LEPIC reads.
/// - `https://<page>/signin?<query>` is the same request as a web link (the app's page opens
///   the wallet); [parseSignInLink] maps it to the `epic-signin:` form.
///
/// Only the shape is read here, for routing what is opened, scanned or pasted. LEPIC checks
/// every rule of the link (`SignInWallet.check`).
library;

import 'package:meta/meta.dart' show immutable;

/// The longest text read as a sign-in link: the app's limit for a link (`maxLinkChars`), kept
/// here so this file stays off Flutter.
const int signInLinkMaxChars = 4096;

/// The scheme of a sign-in link, with its colon.
const String signInScheme = 'epic-signin:';

final RegExp _bare = RegExp(r'^epic-signin:', caseSensitive: false);

/// `https://<host>[/path]/signin?<query>`; a fragment is not part of the request.
final RegExp _page = RegExp(r'^https://[^\s/?#]+(?:/[^\s?#]*)?/signin/?\?([^\s#]+)(?:#\S*)?$', caseSensitive: false);

/// The parameters every sign-in request carries: a web link without them is some other page.
const List<String> _required = ['origin', 'nonce', 'cb'];

/// The sign-in link in [text] in the form LEPIC reads (`epic-signin:?<query>`), or null when
/// [text] is not one. Reads a bare `epic-signin:` link and the web form on any page, with
/// spaces around it left out.
String? parseSignInLink(String text) {
  final t = text.trim();
  if (t.isEmpty || t.length > signInLinkMaxChars || t.contains(RegExp(r'\s'))) return null;
  final bare = _bare.firstMatch(t);
  if (bare != null) return '$signInScheme${t.substring(bare.end)}';
  final page = _page.firstMatch(t);
  if (page == null) return null;
  final query = page.group(1)!;
  final names = {for (final part in query.split('&')) part.split('=').first};
  if (!_required.every(names.contains)) return null;
  return '$signInScheme?$query';
}

/// Whether [text] is a sign-in link in either form.
bool looksLikeSignInLink(String text) => parseSignInLink(text) != null;

/// The hosts a sign-in link names, for a message about a request LEPIC refused (it returns no
/// request then). Display only: nothing is decided by them.
@immutable
class SignInLinkHosts {
  const SignInLinkHosts({required this.site, this.primary});

  /// The site asking, as [originHost] writes it.
  final String site;

  /// The site whose account it asks for, when the link names one.
  final String? primary;
}

/// The hosts [link] (the `epic-signin:` form) names; null when it names no readable site.
SignInLinkHosts? signInLinkHosts(String link) {
  final at = link.indexOf('?');
  if (at < 0) return null;
  final Map<String, String> query;
  try {
    query = Uri.splitQueryString(link.substring(at + 1));
  } on FormatException {
    return null;
  } on ArgumentError {
    return null;
  }
  final site = originHost(query['origin'] ?? '');
  if (site.isEmpty) return null;
  final primary = originHost(query['primary'] ?? '');
  return SignInLinkHosts(site: site, primary: primary.isEmpty ? null : primary);
}

/// [origin] (`https://host[:port]`) without its scheme, for display: `epicdex.example`,
/// `localhost:8080`. Empty when [origin] is not an origin.
String originHost(String origin) {
  final uri = Uri.tryParse(origin.trim());
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) return '';
  return uri.hasPort ? '${uri.host}:${uri.port}' : uri.host;
}
