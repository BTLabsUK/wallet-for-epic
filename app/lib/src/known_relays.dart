// SPDX-License-Identifier: Apache-2.0
/// The relay an Epicbox address names. Any relay may be paid; Send keeps no list of allowed ones.
library;

import 'network.dart';

/// The relay of an `<key>@<relay>[:port]` address, or null when it has none.
EpicboxRelay? recipientRelay(String address) {
  final at = address.lastIndexOf('@');
  return at < 0 ? null : EpicboxRelay.parse(address.substring(at + 1));
}
