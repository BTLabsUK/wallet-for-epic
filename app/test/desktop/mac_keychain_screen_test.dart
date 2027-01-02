// SPDX-License-Identifier: Apache-2.0
// macOS: the one line before the system's keychain dialogs. Continue asks once, and the app
// starts whatever was answered.
import 'package:epic_wallet/src/desktop/mac_keychain_screen.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Continue asks once and the app starts', (tester) async {
    var asked = 0;
    var started = 0;
    await tester.pumpWidget(MacKeychainApp(
      ask: () async {
        asked++;
        await Future<void>.delayed(const Duration(seconds: 1));
      },
      onDone: () => started++,
    ));
    expect(find.text(englishStrings.deskMacKeychainText), findsOneWidget);
    expect(asked, 0, reason: 'no dialog before the line was read');
    await tester.tap(find.text(englishStrings.commonContinue));
    await tester.pump();
    await tester.tap(find.text(englishStrings.commonContinue), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 2));
    expect((asked, started), (1, 1));
  });
}
