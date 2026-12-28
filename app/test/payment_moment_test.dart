// SPDX-License-Identifier: Apache-2.0
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/ui/first_payment/moment_feedback.dart';
import 'package:epic_wallet/src/ui/first_payment/payment_moment.dart';
import 'package:epic_wallet/src/ui/first_payment/sent_moment.dart';
import 'package:epic_wallet/src/ui/kit/kit_button.dart';
import 'package:epic_wallet/src/ui/kit/kit_hexagon.dart';
import 'package:epic_wallet/src/ui/phone_tx_row.dart' show SentRowLine;
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:epic_wallet/src/wallet_service.dart' show fakeTx;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late int felt;
  late int viewed;
  late int closed;
  setUp(() => felt = viewed = closed = 0);

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    bool reduced = false,
    double scale = 1,
    Size size = const Size(360, 640),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          momentFeedbackProvider.overrideWithValue(() => felt++),
          sentFeedbackProvider.overrideWithValue(() => felt++),
        ],
        child: MaterialApp(
          theme: buildWalletTheme(protocolLight, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: reduced,
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
          home: home,
        ),
      ),
    );
  }

  PaymentMomentPage page({String amount = '+5', String title = 'Payment received', String? from, String? message}) =>
      PaymentMomentPage(
        amount: amount,
        title: title,
        from: from,
        message: message,
        onView: () => viewed++,
        onClose: () => closed++,
      );

  testWidgets('not confirmed yet, it says Receiving payment, shown and spoken', (tester) async {
    await show(tester, page(title: 'Receiving payment'));
    expect(find.text('Receiving payment'), findsOneWidget);
    expect(find.text('Payment received'), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r'^Receiving payment, \+5 EPIC')), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('the amount, the sender, the message and the buttons are there at once; one press counts', (tester) async {
    await show(tester, page(from: 'Max', message: 'For lunch'));
    expect(find.text('Payment received'), findsOneWidget);
    expect(find.text('+5'), findsOneWidget);
    expect(find.text('EPIC from Max'), findsOneWidget);
    expect(find.text('For lunch'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 50));
    // View payment is the gold one, over Close.
    final view = find.widgetWithText(KitButton, 'View payment');
    final close = find.widgetWithText(KitButton, 'Close');
    expect(tester.widget<KitButton>(view).kind, KitButtonKind.gold);
    expect(tester.getRect(view).bottom, lessThanOrEqualTo(tester.getRect(close).top));
    await tester.tap(view);
    await tester.tap(close);
    expect((viewed, closed), (1, 0));
    await tester.pumpAndSettle();
  });

  testWidgets('the feedback comes once, at 240 ms', (tester) async {
    await show(tester, page());
    await tester.pump(const Duration(milliseconds: 230));
    expect(felt, 0);
    await tester.pump(const Duration(milliseconds: 10));
    expect(felt, 1);
    await tester.pumpAndSettle();
    expect(felt, 1);
  });

  testWidgets('under reduced motion the feedback comes once, at the start', (tester) async {
    await show(tester, page(), reduced: true);
    expect(felt, 1);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(felt, 1);
  });

  testWidgets("the system's back is Close", (tester) async {
    await show(tester, page());
    await tester.binding.handlePopRoute();
    expect((viewed, closed), (0, 1));
    await tester.pumpAndSettle();
  });

  testWidgets('it is read out as one sentence, and View payment has the focus', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, page(message: 'For lunch'));
    await tester.pump();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Payment received, +5 EPIC. For lunch')),
      isSemantics(isLiveRegion: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('View payment')),
      isSemantics(isButton: true, isFocused: true, hasTapAction: true),
    );
    final focus = FocusManager.instance.primaryFocus!.context!;
    expect(focus.findAncestorWidgetOfExactType<KitButton>(), isNotNull);
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  testWidgets('a long amount and message fit 360x640 at text scale 1.3', (tester) async {
    await show(
      tester,
      page(amount: '+12,345.6789', from: 'M' * 80, message: 'https://example.com/${'x' * 400}'),
      scale: 1.3,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final amount = tester.getRect(find.text('+12,345.6789'));
    expect(amount.left, greaterThanOrEqualTo(24));
    expect(amount.right, lessThanOrEqualTo(336));
    // All of it stands above the buttons, without a scroll.
    final message = tester.getRect(find.textContaining('https://'));
    expect(message.bottom, lessThanOrEqualTo(tester.getRect(find.byType(KitButton).first).top));
  });

  testWidgets('a foreign sender\'s server stands under its short address', (tester) async {
    await show(tester, page(from: 'esVeVU…3es6TA@epicbox.example.com'));
    expect(find.text('EPIC from esVeVU…3es6TA\n@epicbox.example.com'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  final five = BigInt.from(500000000);
  Widget sender() => Builder(
    builder: (context) => TextButton(
      onPressed: () async {
        await showPaymentSent(context, amount: five, name: 'Sam');
        closed++;
      },
      child: const Text('send'),
    ),
  );

  for (final reduced in [false, true]) {
    testWidgets('sent: 1600 ms, then it leaves; one feedback, reduced motion $reduced', (tester) async {
      await show(tester, sender(), reduced: reduced);
      await tester.tap(find.text('send'));
      await tester.pump();
      await tester.pump();
      expect(felt, reduced ? 1 : 0);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Payment sent'), findsOneWidget);
      expect(find.text('EPIC to Sam'), findsOneWidget);
      expect(felt, 1);
      await tester.pump(const Duration(milliseconds: 1050));
      expect((find.byType(SentMomentPage).evaluate().length, closed), (1, 0));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pump();
      expect((find.byType(SentMomentPage).evaluate().length, closed, felt), (0, 1, 1));
    });
  }

  testWidgets('sent: a tap ends it at once and does not reach the page under it', (tester) async {
    await show(tester, sender());
    await tester.tap(find.text('send'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tapAt(const Offset(180, 320));
    await tester.pump();
    await tester.pump();
    expect((find.byType(SentMomentPage).evaluate().length, closed), (0, 1));
  });

  testWidgets('sent: a long amount and name fit 360x640 at text scale 1.3', (tester) async {
    await show(tester, SentMomentPage(amount: BigInt.parse('1234567890123456'), name: 'M' * 80), scale: 1.3);
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a sent row that confirms on screen says Confirmed with six green sides, then its day', (tester) async {
    Widget row({required bool open, String slate = 'a'}) => SentRowLine(
      tx: fakeTx(slateId: slate),
      sides: open ? 5 : 6,
      open: open,
      status: 'Confirming 5 of 6',
      finished: const Text('Yesterday'),
    );
    await show(tester, row(open: true));
    expect(tester.widget<KitHexagon>(find.byType(KitHexagon)).sides, 5);
    await show(tester, row(open: false));
    expect(find.text('Confirmed'), findsOneWidget);
    expect(tester.widget<KitHexagon>(find.byType(KitHexagon)).color, protocolLight.ok);
    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.text('Yesterday'), findsOneWidget);
    // Another finished payment in the same place says nothing.
    await show(tester, row(open: true));
    await show(tester, row(open: false, slate: 'b'));
    expect(find.text('Confirmed'), findsNothing);
  });
}
