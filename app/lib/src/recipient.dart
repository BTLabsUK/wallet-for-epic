// SPDX-License-Identifier: Apache-2.0
/// What a typed, pasted or scanned recipient is: an Epicbox address, an onion (Tor) or a
/// wallet URL (HTTP). Pure Dart, shared by the phone and desktop screens.
library;

import 'wallet_service.dart' show onionAddressFormat, onionHost;

/// Where a payment goes. [epic1] is an epic1 link (`epic:epic1…?epicbox=…`), paid in epic1
/// mode only; the classic methods never take it.
enum RecipientKind { epicbox, tor, http, epic1 }

class Recipient {
  const Recipient(this.kind, this.address);

  final RecipientKind kind;

  /// `<address>@<relay>` for epicbox, `<56 characters>.onion` for Tor, the full URL for HTTP.
  final String address;
}

/// Reads a bare epicbox address, `epicbox://<address>`, an onion address in any of its forms,
/// or an `http(s)://` wallet URL from typed, pasted or scanned text. Removes whitespace, which
/// QR codes and chat apps sometimes add, and what a chat put around an address
/// ([unwrapAddress]). An onion (with or without `.onion`, with
/// `http://`, a port, a trailing slash, in upper case) comes back as `<56 characters>.onion`
/// in lower case, the one form the app shows. An epic1 link or bare epic1 address
/// ([epic1Shaped]) is [RecipientKind.epic1], as typed. Does not validate; see [checkRecipient].
Recipient parseRecipient(String text) {
  final clean = unwrapAddress(text.replaceAll(RegExp(r'\s'), ''));
  final lower = clean.toLowerCase();
  // Before the URL check: `http://<onion>` goes over Tor, not HTTP.
  if (onionAddressFormat(clean)) {
    return Recipient(RecipientKind.tor, onionHost(clean));
  }
  if (lower.startsWith('http://') || lower.startsWith('https://')) {
    return Recipient(RecipientKind.http, clean);
  }
  if (epic1Shaped(clean)) return Recipient(RecipientKind.epic1, clean);
  const scheme = 'epicbox://';
  final address = lower.startsWith(scheme)
      ? clean.substring(scheme.length)
      : clean;
  return Recipient(RecipientKind.epicbox, address);
}

/// Whether [text] has the shape of an epic1 link (`epic:epic1…`, `epic://epic1…`) or a bare
/// epic1 address (`epic1…`); `tepic1` on the test network. LEPIC's `readLink` is the real check.
bool epic1Shaped(String text) {
  final t = unwrapAddress(text.trim()).toLowerCase();
  return _epic1Link.hasMatch(t) || _epic1Bare.hasMatch(t);
}

final RegExp _epic1Link = RegExp(r'^epic:(//)?t?epic1');
final RegExp _epic1Bare = RegExp(r'^t?epic1[0-9a-z]{20,}');

final RegExp _webPrefix = RegExp(r'^https?://', caseSensitive: false);

/// An address that is one word, with at most a `/` after it: an Epicbox address (a key of 40
/// or more base58 characters, then `@<relay>[:port]` when it names one) or a bare epic1
/// address. It has a user part or no dot, so it is never a web address.
final RegExp _wordAddress = RegExp(
  r'^([1-9A-HJ-NP-Za-km-z]{40,}(?:@[^@/?#]+)?|t?epic1[0-9a-z]{20,}|T?EPIC1[0-9A-Z]{20,})/?$',
);

/// A link of the app's own (`epic:`, `epiccash:`, `epicbox://`); `epic:` and up to five digits
/// is a host named epic and its port.
final RegExp _ownLink = RegExp(r'^(epic|epiccash|epicbox):(?!\d{1,5}([/?#]|$))', caseSensitive: false);

/// [text] without what a chat app or a web page put around an address: a leading `http://`
/// or `https://` (any case) and the `/` after it. The one place that does this, for every
/// address form: only when what follows is an Epicbox address, a bare epic1 address
/// ([_wordAddress]) or a link of the app's own ([_ownLink]). A web address
/// (`https://host:<port>`, `https://epic1.example.com`) and anything else come back as they are.
String unwrapAddress(String text) {
  final rest = text.replaceFirst(_webPrefix, '');
  final word = _wordAddress.firstMatch(rest);
  if (word != null) return word.group(1)!;
  if (rest.length == text.length || !_ownLink.hasMatch(rest)) return text;
  return rest.endsWith('/') ? rest.substring(0, rest.length - 1) : rest;
}

/// [text] as the `epic:` link LEPIC reads: a bare epic1 address (`epic1…`, any case) gets the
/// scheme and is paid as a link without an amount; anything else comes back unwrapped.
String epic1AsLink(String text) {
  final t = unwrapAddress(text.trim());
  return _epic1Bare.hasMatch(t.toLowerCase()) ? 'epic:$t' : t;
}

/// The bare epic1 address in [text] (a link or an address), for a short form beside a method
/// name: no scheme, no query.
String epic1Bare(String text) => epic1AsLink(text).replaceFirst(RegExp(r'^epic:(//)?'), '').split('?').first;

/// Whether [text] has the shape of an epic1 link a contact holds (`epic:epic1…`), with no
/// whitespace; of [network] when one is named (`tepic1` off mainnet). A contacts file and a
/// backup are read with it: the editor checked the link with LEPIC when it was saved.
bool epic1LinkShaped(String text, {String? network}) {
  final t = text.trim().toLowerCase();
  if (t.length > 2048 || t.contains(RegExp(r'\s')) || !_epic1Link.hasMatch(t)) return false;
  if (network == null) return true;
  final test = t.startsWith(RegExp(r'epic:(//)?tepic1'));
  return network == 'mainnet' ? !test : test;
}

final RegExp _epicboxShape = RegExp(
  r'^[1-9A-HJ-NP-Za-km-z]{40,}(?:@[^@\s]+)?$',
);
final RegExp _ipv4 = RegExp(r'^\d{1,3}(?:\.\d{1,3}){3}$');

/// Whether [to] has the shape of its kind at all: an Epicbox key of 40 or more base58
/// characters with an optional `@host`, a URL with a host, or an onion. Text that has none
/// (a name, a stray word) is no kind, and never moves Send's method.
bool recipientShaped(Recipient to) => switch (to.kind) {
  RecipientKind.epicbox => _epicboxShape.hasMatch(to.address),
  RecipientKind.http => Uri.tryParse(to.address)?.host.isNotEmpty ?? false,
  RecipientKind.tor => true,
  RecipientKind.epic1 => true,
};

/// Whether [url] is a whole HTTP(S) address to send to: a host that is an IPv4 address, an
/// IPv6 address in brackets, `localhost` or a name with a dot, no user part, and a port from 1 to 65535 when it has one.
/// While `http://192.168.` is still being typed it is not.
bool httpAddressComplete(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null) return false;
  final scheme = uri.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') return false;
  final host = uri.host.toLowerCase();
  if (host.isEmpty || host.endsWith('.onion') || uri.userInfo.isNotEmpty) {
    return false;
  }
  if (uri.hasPort && (uri.port < 1 || uri.port > 65535)) return false;
  // An IPv6 address (in brackets in the URL, without them in the host).
  if (host.contains(':')) {
    try {
      Uri.parseIPv6Address(host);
      return true;
    } on FormatException {
      return false;
    }
  }
  // Digits and dots are an IPv4 address only with all four parts; a name needs a dot with
  // something after it.
  if (RegExp(r'^[\d.]+$').hasMatch(host)) return _ipv4.hasMatch(host);
  return host == 'localhost' || (host.contains('.') && !host.endsWith('.'));
}

/// Plain `http` to another device: the transaction travels unencrypted, so Send asks first,
/// and LEPIC refuses it without that consent. `localhost`, 127.0.0.0/8 and ::1 are this device.
bool plainHttpToOtherDevice(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || uri.scheme.toLowerCase() != 'http' || uri.host.isEmpty) {
    return false;
  }
  final host = uri.host.toLowerCase();
  final loopback =
      host == 'localhost' ||
      host == '::1' ||
      host == '[::1]' ||
      (_ipv4.hasMatch(host) && host.startsWith('127.'));
  return !loopback;
}
