// SPDX-License-Identifier: Apache-2.0
// Every settings file notice shows on the phone, at the desktop's level: the file not used or
// not written is an error, the rest warn.
import 'package:epic_wallet/src/settings_file/settings_notice.dart';
import 'package:epic_wallet/src/ui/notices.dart';
import 'package:epic_wallet/src/ui/settings_file_notices.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a file not read, not written or not parsed is an error', () {
    for (final k in [SettingsNoticeKind.syntaxError, SettingsNoticeKind.readFailed, SettingsNoticeKind.writeFailed]) {
      expect(settingsNoticeLevel(SettingsNotice(k, file: 'settings.toml')), NoticeLevel.error, reason: k.name);
    }
  });

  test('a line skipped or a value kept is a warning', () {
    for (final k in [
      SettingsNoticeKind.badValue,
      SettingsNoticeKind.unknownKey,
      SettingsNoticeKind.recreated,
      SettingsNoticeKind.brokenSaved,
      SettingsNoticeKind.conflict,
    ]) {
      expect(settingsNoticeLevel(SettingsNotice(k, file: 'settings.toml')), NoticeLevel.warning, reason: k.name);
    }
  });
}
