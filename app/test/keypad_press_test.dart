// SPDX-License-Identifier: Apache-2.0
// Every key press counts once, as Android gives it to the app. Android hands Flutter its view
// slop (8 logical pixels), and a tap recogniser gave up any press whose finger moved more than
// that before it lifted: the key showed the press, nothing was typed, and a PIN came out short
// or wrong. These tests run with that slop.
import 'dart:ui' show GestureSettings;

import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/ui/kit/kit_keypad.dart';
import 'package:epic_wallet/src/ui/pin.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:epic_wallet/src/vault.dart' show pinLength;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pin_pad.dart';

const _dpr = 2.625;

/// Android's view slop: 8 logical pixels, given as physical ones.
void _androidSlop(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = _dpr;
  tester.view.gestureSettings = const GestureSettings(physicalTouchSlop: 8 * _dpr);
  addTearDown(tester.view.reset);
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  _androidSlop(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [biometricStoreProvider.overrideWithValue(MemoryBiometricStore(available: false))],
      child: MaterialApp(
        theme: buildWalletTheme(protocolDark, Brightness.dark),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SafeArea(child: child)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// A press on [key] whose finger moves by [drift] before it lifts.
Future<void> _press(WidgetTester tester, Finder key, Offset drift) async {
  final g = await tester.startGesture(tester.getCenter(key));
  await tester.pump(const Duration(milliseconds: 40));
  await g.moveBy(drift / 2);
  await tester.pump(const Duration(milliseconds: 40));
  await g.moveBy(drift / 2);
  await tester.pump(const Duration(milliseconds: 40));
  await g.up();
  await tester.pump();
}

/// A PIN page as the unlock page holds it: the digits with the caller.
class _Pin extends StatefulWidget {
  const _Pin();

  @override
  State<_Pin> createState() => _PinState();
}

class _PinState extends State<_Pin> {
  String digits = '';
  final completed = <String>[];

  @override
  Widget build(BuildContext context) => PinPad(title: 'Unlock', digits: digits, onChanged: (v) => setState(() => digits = v), onCompleted: completed.add);
}

/// An amount keypad that keeps what it is given, as Send and Request do.
class _Amount extends StatefulWidget {
  const _Amount({this.inset = 23});

  final double inset;

  @override
  State<_Amount> createState() => _AmountState();
}

class _AmountState extends State<_Amount> {
  String typed = '';

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomCenter,
    child: KitKeypad(
      inset: widget.inset,
      onDigit: (d) => setState(() => typed += d),
      onPoint: () => setState(() => typed += '.'),
      onDelete: () => setState(() => typed = typed.isEmpty ? '' : typed.substring(0, typed.length - 1)),
      onDeleteLong: () => setState(() => typed = ''),
    ),
  );
}

Finder _key(String d) => find.descendant(of: pinPad, matching: find.text(d));

void main() {
  // The finger moves, in every direction, by up to a third of a key; it lifts on the key.
  const drifts = [Offset(10, 0), Offset(0, 12), Offset(-15, 0), Offset(0, -18), Offset(14, 14)];

  group('the PIN pad', () {
    testWidgets('a press whose finger moves on the key counts once', (tester) async {
      await _pump(tester, const _Pin());
      final state = tester.state<_PinState>(find.byType(_Pin));
      for (final (i, drift) in drifts.indexed) {
        await _press(tester, _key('${i + 1}'), drift);
      }
      expect(state.digits, '12345');
      expect(tester.widget<KitPinDots>(find.byType(KitPinDots)).filled, 5, reason: 'the dots show every digit in');
    });

    testWidgets('a finger that slides well off the key before it lifts types nothing', (tester) async {
      await _pump(tester, const _Pin());
      final state = tester.state<_PinState>(find.byType(_Pin));
      final size = tester.getSize(find.ancestor(of: _key('5'), matching: find.byType(RawGestureDetector)).first);
      await _press(tester, _key('5'), Offset(size.width + 30, 0));
      expect(state.digits, '');
    });

    testWidgets('two presses before the page builds again both count, in order', (tester) async {
      await _pump(tester, const _Pin());
      final state = tester.state<_PinState>(find.byType(_Pin));
      // No frame between them: a busy frame, two fingers.
      await tester.tap(_key('4'));
      await tester.tap(_key('7'));
      await tester.pump();
      expect(state.digits, '47');
      await typePin(tester, '9999');
      await tester.tap(_key('1'));
      await tester.pump();
      expect(state.completed.single.length, pinLength, reason: 'no seventh digit');
    });

    testWidgets('a finger resting on the page or on another key does not stop a press', (tester) async {
      await _pump(tester, const _Pin());
      final state = tester.state<_PinState>(find.byType(_Pin));
      // A thumb resting on the page, on the title.
      final rest = await tester.startGesture(tester.getCenter(find.text('Unlock')), pointer: 7);
      await tester.pump();
      await _press(tester, _key('1'), const Offset(6, 6));
      await tester.tap(_key('2'));
      await tester.pump();
      expect(state.digits, '12');
      // A finger resting on 5 while 3 is pressed: 3 counts now, 5 when it lifts.
      final five = await tester.startGesture(tester.getCenter(_key('5')), pointer: 8);
      await tester.pump();
      await tester.tap(_key('3'));
      await tester.pump();
      expect(state.digits, '123');
      await five.up();
      await rest.up();
      await tester.pump();
      expect(state.digits, '1235');
    });

    testWidgets('a slow press on delete deletes one digit; held a second, it clears them', (tester) async {
      await _pump(tester, const _Pin());
      final state = tester.state<_PinState>(find.byType(_Pin));
      final delete = find.descendant(of: pinPad, matching: find.bySemanticsLabel(AppLocalizations.of(tester.element(pinPad)).phoneKitDeleteDigit));
      await typePin(tester, '123');
      var g = await tester.startGesture(tester.getCenter(delete));
      await tester.pump(const Duration(milliseconds: 700));
      await g.up();
      await tester.pump();
      expect(state.digits, '12');
      g = await tester.startGesture(tester.getCenter(delete));
      await tester.pump(KitKeypad.holdDelay);
      await g.up();
      await tester.pump();
      expect(state.digits, '');
    });

    testWidgets('the first digit of the repeat counts when it comes straight after the sixth', (tester) async {
      String? chosen;
      await _pump(tester, PinSetupView(onDone: (pin, _) => chosen = pin, askBiometrics: false));
      await typePin(tester, '246802');
      expect(tester.widget<KitPinDots>(find.byType(KitPinDots)).drawn, pinLength, reason: 'the sixth digit is seen');
      await typePin(tester, '246802');
      await tester.pumpAndSettle();
      expect(chosen, '246802');
    });
  });

  group('with gesture navigation', () {
    // Android's back strips, 30 wide at each side (78 physical pixels at 2.625).
    Future<void> strips(WidgetTester tester, Widget child) async {
      tester.view.systemGestureInsets = const FakeViewPadding(left: 78, right: 78);
      await _pump(tester, child);
    }

    void clear(WidgetTester tester, Finder keys) {
      final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
      for (final key in keys.evaluate()) {
        final r = tester.getRect(find.byWidget(key.widget));
        expect(r.left, greaterThanOrEqualTo(78 / _dpr), reason: 'a key in the left strip');
        expect(r.right, lessThanOrEqualTo(width - 78 / _dpr), reason: 'a key in the right strip');
      }
    }

    testWidgets('the PIN keys stand clear of the back strips', (tester) async {
      await strips(tester, const _Pin());
      clear(tester, find.descendant(of: pinPad, matching: find.byType(RawGestureDetector)));
    });

    testWidgets('the amount keys stand clear of the back strips', (tester) async {
      // As Send has it: 16 in, then the keypad's 7.
      await strips(tester, const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: _Amount(inset: 7)));
      clear(tester, find.descendant(of: find.byType(KitKeypad), matching: find.byType(RawGestureDetector)));
    });
  });

  testWidgets('an amount key counts once when the finger moves on it', (tester) async {
    await _pump(tester, const _Amount());
    final state = tester.state<_AmountState>(find.byType(_Amount));
    for (final (i, drift) in drifts.indexed) {
      await _press(tester, find.text('${i + 1}'), drift);
    }
    expect(state.typed, '12345');
    final g = await tester.startGesture(tester.getCenter(find.text('9')));
    await tester.pump(const Duration(milliseconds: 700));
    await g.up();
    await tester.pump();
    expect(state.typed, '123459', reason: 'a slow press is a press');
  });
}
