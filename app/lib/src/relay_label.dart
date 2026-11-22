// SPDX-License-Identifier: Apache-2.0
/// A typed Epicbox server as the lists store it, and whether it is one only this device's
/// network reaches. Plain Dart: the wallet core and the settings file read these too.
library;

import 'net/local_address.dart' show isLocalIp;
import 'network.dart' show EpicboxRelay;

/// Whether the relay [value] is written as an address only this device's network reaches:
/// loopback, private or link-local. Other wallets cannot meet there.
bool isLocalRelay(String value) {
  final host = EpicboxRelay.parse(value)?.host ?? value;
  if (host == 'localhost' || host.endsWith('.localhost') || isLocalIp(host)) return true;
  // A number the system resolver reads as an address (`127.1`, `2130706433`, `0x7f000001`,
  // octal parts) or 0.0.0.0/8, which reaches this device: no server name is all numbers.
  final numeric = RegExp(r'^(0x[0-9a-f]+|[0-9]+)(\.(0x[0-9a-f]+|[0-9]+)){0,3}$').hasMatch(host);
  final dottedQuad = RegExp(r'^[1-9][0-9]{0,2}(\.(0|[1-9][0-9]{0,2})){3}$').hasMatch(host);
  return numeric && !dottedQuad;
}

/// A typed relay as the list stores it (its label: `host`, or `host:port` off 443), or null.
String? typedRelayLabel(String text) {
  var t = text.trim().replaceFirst(RegExp(r'^(wss|https)://', caseSensitive: false), '');
  if (t.endsWith('/')) t = t.substring(0, t.length - 1);
  final relay = EpicboxRelay.parse(t);
  if (relay == null) return null;
  final host = relay.host;
  if (host.startsWith('.') || host.endsWith('.') || host.contains('..')) return null;
  if (!host.contains('.') && !t.contains(':')) return null;
  return relay.label;
}
