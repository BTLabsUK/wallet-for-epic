// SPDX-License-Identifier: Apache-2.0
// Every send asks the wallet's password at Review, whether the wallet was opened with a typed
// password or with the one remembered on this computer; there is no amount below which it does
// not ask.
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/settings/prefs.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/send_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'review_password.dart';

final _l = englishStrings;

class _Wallet extends MockDeskWallet {
  _Wallet() : super(delay: Duration.zero);

  int sends = 0;
  final List<String> checked = [];

  @override
  Future<SendResult> send(SendRequest request) {
    sends++;
    return super.send(request);
  }

  @override
  Future<bool> checkPassword(String password) {
    checked.add(password);
    return super.checkPassword(password);
  }
}

void main() {
  late _Wallet wallet;
  late ProviderContainer container;

  setUp(() {
    wallet = _Wallet();
    container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(wallet)]);
  });

  tearDown(() => container.dispose());

  Future<void> review(WidgetTester tester, {String amount = '1'}) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          home: Scaffold(
            body: SendScreen(
              arg: SendArgs(step: SendStep.review, recipient: 'esXyz1234567890abcdefghijk@epicbox.epiccash.com', amount: amount, epicboxHealth: ServiceHealth.ok),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(_l.deskSendReviewTitle), findsOneWidget);
  }

  Finder sendButton() => find.widgetWithText(EButton, 'Send 1.0\u00a0EPIC');
  Finder password() => find.descendant(of: find.widgetWithText(EField, 'Password'), matching: find.byType(TextField));

  testWidgets('a typed unlock: the send asks the password too', (tester) async {
    await review(tester);
    expect(password(), findsOneWidget);
    // this wallet was not opened with the remembered password.
    expect(find.textContaining('remembered'), findsNothing);
    expect(tester.widget<EButton>(sendButton()).onPressed, isNull);
    await tester.enterText(password(), 'secret-pass');
    await tester.pump();
    await tester.tap(sendButton());
    await pumpSent(tester);
    expect(wallet.checked, ['secret-pass']);
    expect(wallet.sends, 1);
  });

  testWidgets('Touch ID or Windows Hello: its password sends, once', (tester) async {
    await review(tester);
    payByBiometric(tester, 'wrong');
    await pumpSent(tester);
    expect(wallet.sends, 0);
    expect(tester.widget<EButton>(sendButton()).onPressed, isNull, reason: 'the field is empty');
    payByBiometric(tester);
    payByBiometric(tester);
    await pumpSent(tester);
    expect(wallet.checked, ['wrong', 'secret-pass']);
    expect(wallet.sends, 1);
  });

  testWidgets('Send on the review pressed twice in one frame sends once', (tester) async {
    await review(tester);
    await tester.enterText(password(), 'secret-pass');
    await tester.pump();
    final send = tester.widget<EButton>(sendButton()).onPressed!;
    send();
    // Counted and busy from the first press on, before anything is awaited.
    expect(container.read(deskSendingProvider), 1);
    send();
    expect(container.read(deskSendingProvider), 1);
    await pumpSent(tester);
    expect(wallet.checked, ['secret-pass']);
    expect(wallet.sends, 1);
  });

  testWidgets('opened with the remembered password: every send asks; Enter sends only when filled', (tester) async {
    wallet.openedRemembered = true;
    await review(tester);
    expect(password(), findsOneWidget);
    expect(tester.widget<EButton>(sendButton()).onPressed, isNull);
    // Enter in the empty field sends nothing.
    await tester.showKeyboard(password());
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(wallet.checked, isEmpty);
    expect(wallet.sends, 0);

    await tester.enterText(password(), 'wrong');
    await tester.pump();
    await tester.tap(sendButton());
    await tester.pumpAndSettle();
    expect(find.text('Wrong password.'), findsOneWidget);
    expect(find.text('Check and send'), findsOneWidget);
    expect(wallet.sends, 0);

    await tester.enterText(password(), 'secret-pass');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpSent(tester);
    expect(wallet.checked, ['wrong', 'secret-pass']);
    expect(wallet.sends, 1);
    expect(find.text('Check and send'), findsNothing);
  });

  testWidgets('remembered on this computer, a small send still asks the password', (tester) async {
    wallet.openedRemembered = true;
    // Saved by an earlier build: "Ask password above" 5\u00a0EPIC for this wallet.
    container.read(settingsPrefsProvider.notifier).set(SettingsPrefs.fromJson({'askAbove': {'legacy-mainnet': 5 * nanoPerEpic}}));
    await review(tester, amount: '1');
    expect(password(), findsOneWidget);
    await tester.tap(sendButton());
    await tester.pumpAndSettle();
    expect(wallet.sends, 0);
    expect(find.text(_l.deskSendReviewTitle), findsOneWidget);
    await tester.enterText(password(), 'secret-pass');
    await tester.pump();
    await tester.tap(sendButton());
    await pumpSent(tester);
    expect(wallet.checked, ['secret-pass']);
    expect(wallet.sends, 1);
  });

  // a payment file locks the coins it pays, so it asks the password as every
  // other send does.
  testWidgets('a payment file asks the password before it is made', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          home: const Scaffold(body: SendScreen(arg: SendArgs(step: SendStep.review, method: TxMethod.file, amount: '1'))),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(_l.deskSendReviewTitle), findsOneWidget);
    expect(password(), findsOneWidget);
    expect(tester.widget<EButton>(sendButton()).onPressed, isNull);
    final submit = tester.widget<EditableText>(find.byWidgetPredicate((w) => w is EditableText && w.controller.text == '1')).onSubmitted!;
    await tester.enterText(password(), 'secret-pass');
    await tester.pump();
    await tester.tap(sendButton());
    await tester.pumpAndSettle();
    expect(wallet.checked, ['secret-pass']);
    expect(wallet.sends, 1);
    // Enter that lands on the old form once the file is made reviews nothing.
    await tester.runAsync(() async {
      submit('');
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text(_l.deskSendReviewTitle), findsNothing);
  });

  test("an older 'askAbove' amount is ignored and dropped at the next save", () {
    final p = SettingsPrefs.fromJson({'askAbove': {'w1': 5 * nanoPerEpic}, 'walletLabel': 'Main'});
    expect(p.walletLabel, 'Main');
    expect(p.toJson().containsKey('askAbove'), isFalse);
  });
}
