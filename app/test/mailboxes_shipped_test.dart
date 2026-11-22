// SPDX-License-Identifier: Apache-2.0
// The default epic1 mailboxes the app ships (app-config.toml `[mailboxes] shipped`) are the
// ones the pinned LEPIC ships (crates/lepic-cli/lepic-config.toml): a wallet opened by the app
// and one opened by the CLI read the same list.
import 'dart:io';

import 'package:epic_wallet/src/settings_file/host_settings.dart' show AppConfig;
import 'package:flutter_test/flutter_test.dart';
import 'package:toml/toml.dart';

void main() {
  final cli = File('third_party/lepic/crates/lepic-cli/lepic-config.toml');

  test('app-config.toml ships the mailboxes of the pinned LEPIC, in its order', () {
    final app = AppConfig.fromText(File('assets/config/app-config.toml').readAsStringSync()).mailboxesShipped;
    final table = TomlDocument.parse(cli.readAsStringSync()).toMap()['mailboxes'];
    expect(table, isA<Map>(), reason: "the pinned LEPIC's lepic-config.toml has no [mailboxes]");
    expect(app, [for (final h in (table as Map)['shipped'] as List) h as String]);
  }, skip: cli.existsSync() ? false : 'no LEPIC clone in third_party/ (tools/lepic.sh sync)');
}
