// SPDX-License-Identifier: Apache-2.0
// The one PIN pad ([PinPad]) has a fixed geometry: the keys stand at the foot and nothing
// moves or changes size between the steps of a PIN (choose, repeat, current), on a wrong PIN
// or a mismatch, while a check runs, or as digits come and go. On small and large phones, at
// large text sizes, in both themes and in a long language; nothing overflows anywhere.
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/ui/kit/kit_button.dart';
import 'package:epic_wallet/src/ui/kit/kit_keypad.dart';
import 'package:epic_wallet/src/ui/kit/kit_tokens.dart';
import 'package:epic_wallet/src/ui/pin.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:epic_wallet/src/vault.dart' show pinLength;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pin_pad.dart';

const _small = Size(360, 640);
const _medium = Size(360, 800);
const _large = Size(412, 915);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = _medium,
  double textScale = 1,
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.dark,
  bool still = false,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [biometricStoreProvider.overrideWithValue(MemoryBiometricStore(available: false))],
      child: MaterialApp(
        locale: locale,
        theme: buildWalletTheme(brightness == Brightness.dark ? protocolDark : protocolLight, brightness),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale), disableAnimations: still),
          child: app!,
        ),
        home: Scaffold(body: SafeArea(child: child)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

AppLocalizations _l(WidgetTester tester) => AppLocalizations.of(tester.element(pinPad));

/// Where the parts stand: the keys, the dots and the foot of the title's room.
({Rect keys, Rect dots}) _frame(WidgetTester tester) => (keys: tester.getRect(pinPad), dots: tester.getRect(find.byType(KitPinDots)));

/// A page that takes a PIN like the unlock page: Forgot PIN over the keys, a wrong PIN said
/// under the dots, a check that takes its time.
class _Unlock extends StatefulWidget {
  const _Unlock({this.sheet = false, this.hint});

  final bool sheet;
  final String? hint;

  @override
  State<_Unlock> createState() => _UnlockState();
}

class _UnlockState extends State<_Unlock> {
  String digits = '';
  String? message;
  bool busy = false;
  final completed = <String>[];

  void refuse(String text) => setState(() {
    busy = false;
    digits = '';
    message = text;
  });

  @override
  Widget build(BuildContext context) {
    final pad = PinPad(
      sheet: widget.sheet,
      brand: !widget.sheet,
      title: 'Unlock your wallet',
      hint: widget.hint,
      digits: digits,
      enabled: !busy,
      message: message,
      messageChild: busy ? const PinCheckBar() : null,
      onChanged: (v) => setState(() {
        digits = v;
        if (v.isNotEmpty) message = null;
      }),
      onCompleted: (pin) => setState(() {
        completed.add(pin);
        busy = true;
      }),
      biometrics: true,
      onBiometrics: busy ? null : () {},
      above: widget.sheet ? const [] : [KitButton(label: 'Forgot PIN?', kind: KitButtonKind.ghost, tall: true, onPressed: () {})],
      below: widget.sheet ? TextButton(onPressed: () {}, child: const Text('Cancel')) : null,
    );
    return widget.sheet ? Align(alignment: Alignment.bottomCenter, child: pad) : pad;
  }
}

_UnlockState _unlock(WidgetTester tester) => tester.state(find.byType(_Unlock));

void main() {
  group('a new PIN and its repeat', () {
    for (final (name, size) in [('360x640', _small), ('360x800', _medium), ('412x915', _large)]) {
      for (final locale in const [Locale('en'), Locale('de'), Locale('ru')]) {
        for (final scale in [1.0, 1.3, 2.0]) {
          testWidgets('nothing moves between the steps ($name, $locale, text x$scale)', (tester) async {
            await _pump(tester, PinSetupView(onDone: (_, _) {}, askBiometrics: false), size: size, locale: locale, textScale: scale);
            final l = _l(tester);
            final at = _frame(tester);
            expect(find.text(l.pinChooseTitle(pinLength)), findsOneWidget);

            // Digits come and go.
            await typePin(tester, '123');
            await tester.pumpAndSettle();
            expect(_frame(tester), at);
            final hold = await tester.startGesture(tester.getCenter(find.descendant(of: pinPad, matching: find.bySemanticsLabel(l.phoneKitDeleteDigit))));
            await tester.pump(KitKeypad.holdDelay);
            await hold.up();
            await tester.pumpAndSettle();
            expect(tester.widget<KitPinDots>(find.byType(KitPinDots)).filled, 0);
            expect(_frame(tester), at);

            // The repeat step: another title, the hint gone, a button in the message's room.
            await typePin(tester, '123456');
            expect(_frame(tester), at, reason: 'the beat on the full dots');
            expect(tester.widget<KitPinDots>(find.byType(KitPinDots)).drawn, pinLength, reason: 'the beat on the full dots');
            await tester.pump(const Duration(milliseconds: 200));
            await tester.pumpAndSettle();
            expect(find.text(l.pinConfirmTitle), findsOneWidget);
            expect(find.text(l.phonePinChooseHint), findsNothing);
            expect(find.text(l.pinChooseDifferent), findsOneWidget);
            expect(_frame(tester), at);

            // A mismatch: back to the first step with the message.
            await typePin(tester, '654321');
            await tester.pump();
            expect(find.text(l.pinMismatch), findsOneWidget);
            expect(_frame(tester).keys, at.keys, reason: 'the dots shake, the keys stand');
            await tester.pumpAndSettle();
            expect(find.text(l.pinChooseTitle(pinLength)), findsOneWidget);
            expect(_frame(tester), at);
          });
        }
      }
    }

    testWidgets('the keys stand at the foot and spread with the screen', (tester) async {
      for (final (size, pitch) in [(_small, 64.0), (_medium, 72.0), (_large, 82.0), (const Size(430, 932), 84.0), (const Size(480, 1040), 84.0)]) {
        await _pump(tester, PinSetupView(onDone: (_, _) {}, askBiometrics: false), size: size);
        final keys = tester.getRect(pinPad);
        expect(keys.bottom, size.height - PinPad.foot, reason: '$size');
        expect(keys.height, 4 * pitch - KitKeypad.tileGap, reason: '$size');
        final one = tester.getRect(find.descendant(of: pinPad, matching: find.bySemanticsLabel('1')));
        final four = tester.getRect(find.descendant(of: pinPad, matching: find.bySemanticsLabel('4')));
        expect(four.top - one.top, pitch, reason: '$size');
        // At most [KitKeypad.tilesMaxWidth] wide, centred beyond.
        final block = size.width.clamp(0.0, KitKeypad.tilesMaxWidth);
        expect(one.left, (size.width - block) / 2 + KitKeypad.tileInset, reason: '$size');
        expect(one.width, (block - 2 * KitKeypad.tileInset - 2 * KitKeypad.tileGap) / 3, reason: '$size');
      }
    });

    testWidgets('the same frame in the light theme, and the largest text changes no place', (tester) async {
      await _pump(tester, PinSetupView(onDone: (_, _) {}, askBiometrics: false), size: _small);
      final dark = _frame(tester);
      await _pump(tester, PinSetupView(onDone: (_, _) {}, askBiometrics: false), size: _small, brightness: Brightness.light);
      expect(_frame(tester), dark);
      // Three times the text on the smallest phone: the keys stay, nothing overflows.
      await _pump(tester, PinSetupView(onDone: (_, _) {}, askBiometrics: false), size: _small, textScale: 3, locale: const Locale('de'));
      final big = _frame(tester);
      expect(big.keys, dark.keys);
      // The words step down to fit; the dots keep their size and stand clear of the keys.
      expect(big.dots.height, Kit.pinDot);
      expect(big.dots.bottom, lessThan(big.keys.top));
      await typePin(tester, '123456');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(_frame(tester), big);
    });

    testWidgets('a phone on its side: the keys shrink, nothing overflows', (tester) async {
      await _pump(tester, PinSetupView(onDone: (_, _) {}, askBiometrics: false), size: const Size(640, 360));
      final at = _frame(tester);
      expect(at.keys.bottom, 360 - PinPad.foot);
      await typePin(tester, '123456');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(_frame(tester), at);
    });
  });

  group('a PIN change', () {
    testWidgets('current, new and repeat are one pad that stays put; a wrong PIN and a failed save too', (tester) async {
      final asked = <String>[];
      var saves = 0;
      await _pump(
        tester,
        PinSetupView(
          askBiometrics: false,
          currentTitle: 'Enter the current PIN',
          checkCurrent: (pin) async {
            asked.add(pin);
            return pin == '111111' ? null : 'Wrong PIN';
          },
          chooseTitle: 'Choose a new 6-digit PIN',
          save: (pin) async => ++saves == 1 ? 'Could not save' : null,
        ),
        size: _small,
      );
      final l = _l(tester);
      final at = _frame(tester);
      expect(find.text('Enter the current PIN'), findsOneWidget);

      await typePin(tester, '000000');
      await tester.pumpAndSettle();
      expect(find.text('Wrong PIN'), findsOneWidget);
      expect(find.text('Enter the current PIN'), findsOneWidget);
      expect(_frame(tester), at);

      await typePin(tester, '111111');
      await tester.pumpAndSettle();
      expect(find.text('Choose a new 6-digit PIN'), findsOneWidget);
      expect(find.text('Wrong PIN'), findsNothing);
      expect(_frame(tester), at);

      await typePin(tester, '222222');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.text(l.pinConfirmTitle), findsOneWidget);
      expect(_frame(tester), at);

      // The save fails: its sentence, and the first step again.
      await typePin(tester, '222222');
      await tester.pumpAndSettle();
      expect(find.text('Could not save'), findsOneWidget);
      expect(find.text('Enter the current PIN'), findsOneWidget);
      expect(_frame(tester), at);
      expect(asked, ['000000', '111111']);
    });
  });

  group('unlock', () {
    for (final (name, size) in [('360x640', _small), ('360x800', _medium), ('412x915', _large)]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('a check and a wrong PIN move nothing ($name, text x$scale)', (tester) async {
          await _pump(tester, const _Unlock(), size: size, textScale: scale);
          final at = _frame(tester);
          final forgot = tester.getRect(find.text('Forgot PIN?'));
          final title = tester.getRect(find.text('Unlock your wallet'));
          expect(at.keys.bottom, size.height - PinPad.foot);
          // Forgot PIN is right above the keys.
          expect(forgot.bottom, lessThanOrEqualTo(at.keys.top));
          expect(at.keys.top - forgot.bottom, lessThan(24));

          void same(String when) {
            expect(_frame(tester), at, reason: when);
            expect(tester.getRect(find.text('Forgot PIN?')), forgot, reason: when);
            expect(tester.getRect(find.text('Unlock your wallet')), title, reason: when);
            expect(pinBiometricsKey, findsOneWidget, reason: when);
          }

          await typePin(tester, '123456');
          expect(_unlock(tester).completed, ['123456']);
          same('the check starts');
          await tester.pump(const Duration(seconds: 2));
          same('the check takes its time');

          _unlock(tester).refuse('Wrong PIN. 4 tries left.');
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          expect(_frame(tester).keys, at.keys, reason: 'the dots shake, the keys stand');
          expect(tester.getRect(find.byType(KitPinDots)).top, at.dots.top);
          await tester.pumpAndSettle();
          expect(find.text('Wrong PIN. 4 tries left.'), findsOneWidget);
          same('a wrong PIN');

          await typePin(tester, '1');
          await tester.pumpAndSettle();
          expect(find.text('Wrong PIN. 4 tries left.'), findsNothing);
          same('a new try');

          // A long message has its room too.
          _unlock(tester).refuse('Too many wrong tries. Wait 5 minutes, then try again. The wallet stays locked until then, and each further wrong PIN makes the wait longer.');
          await tester.pumpAndSettle();
          same('a long message');
        });
      }
    }

    testWidgets('the keys take nothing at once while a check runs, and dim only when it lasts', (tester) async {
      await _pump(tester, const _Unlock());
      double dim() => tester.widget<AnimatedOpacity>(find.ancestor(of: pinPad, matching: find.byType(AnimatedOpacity)).first).opacity;
      await typePin(tester, '123456');
      expect(dim(), 1);
      await tester.tap(find.descendant(of: pinPad, matching: find.text('7')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(_unlock(tester).digits, '123456', reason: 'a key pressed while the check runs');
      expect(dim(), 1, reason: 'a quick check shows no change');
      await tester.pump(const Duration(milliseconds: 200));
      expect(dim(), 0.4);
      _unlock(tester).refuse('Wrong PIN');
      await tester.pump();
      expect(dim(), 1);
      await tester.pumpAndSettle();
    });

    testWidgets('a refused PIN shows its six dots while they shake, then none; still under reduced motion', (tester) async {
      await _pump(tester, const _Unlock());
      KitPinDots dots() => tester.widget(find.byType(KitPinDots));
      await typePin(tester, '123456');
      _unlock(tester).refuse('Wrong PIN');
      await tester.pump();
      expect((dots().filled, dots().drawn, dots().error), (0, pinLength, true));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getRect(find.byType(KitPinDots)).left, isNot(closeTo((360 - tester.getSize(find.byType(KitPinDots)).width) / 2, 0.01)));
      await tester.pumpAndSettle();
      expect((dots().filled, dots().drawn, dots().error), (0, null, true));

      await _pump(tester, const _Unlock(), still: true);
      await typePin(tester, '123456');
      final at = tester.getRect(find.byType(KitPinDots));
      _unlock(tester).refuse('Wrong PIN');
      await tester.pump();
      expect((dots().filled, dots().drawn), (0, null));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getRect(find.byType(KitPinDots)), at);
    });

    testWidgets('a keyboard types the PIN', (tester) async {
      await _pump(tester, const _Unlock());
      for (final key in [LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3]) {
        await tester.sendKeyEvent(key, character: key.keyLabel);
        await tester.pump();
      }
      expect(_unlock(tester).digits, '123');
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pumpAndSettle();
      expect(_unlock(tester).digits, '12');
    });
  });

  group('the PIN sheet', () {
    for (final hint in [null, 'To show the recovery phrase']) {
      testWidgets('is as high with a wrong PIN or a check as without (reason: ${hint != null})', (tester) async {
        await _pump(tester, _Unlock(sheet: true, hint: hint), size: _small);
        final at = _frame(tester);
        final sheet = tester.getRect(find.byType(PinPad));
        expect(sheet.bottom, _small.height);
        expect(sheet.height, lessThan(_small.height - 100));

        await typePin(tester, '123456');
        await tester.pump(const Duration(seconds: 1));
        expect(_frame(tester), at);
        expect(tester.getRect(find.byType(PinPad)), sheet);

        _unlock(tester).refuse('Wrong PIN. 4 tries left.');
        await tester.pumpAndSettle();
        expect(find.text('Wrong PIN. 4 tries left.'), findsOneWidget);
        expect(_frame(tester), at);
        expect(tester.getRect(find.byType(PinPad)), sheet);
      });
    }
  });
}
