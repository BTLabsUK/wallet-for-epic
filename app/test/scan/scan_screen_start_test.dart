// SPDX-License-Identifier: Apache-2.0
// The phone's QR scanner starts its camera after the first frame: the start holds auto-lock,
// a provider, which a build must not change (a debug build threw there, and the camera never
// opened).
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart';
import 'package:epic_wallet/src/ui/scanner_backend.dart' show CameraTurns;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the scanner starts its camera after the first frame, without a build error', (tester) async {
    final asked = <String>[];
    // No camera here: the start ends in the scanner's own error view.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/camera'), (call) async {
      asked.add(call.method);
      return call.method == 'availableCameras' ? <Object?>[] : null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/camera'), null));
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ScanScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(asked, contains('availableCameras'));
  });

  testWidgets('a camera that does not start: its words wrap inside the frame on a small phone', (tester) async {
    // The test before left its camera's release in its own zone.
    CameraTurns.reset();
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/camera'),
      (call) async => call.method == 'availableCameras' ? <Object?>[] : null,
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/camera'), null));
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ScanScreen(),
        ),
      ),
    );
    // Before the camera answers, the frame over the picture is a square.
    final aiming = tester.getSize(find.byKey(scanFrameKey));
    expect(aiming.width, aiming.height);
    await tester.pumpAndSettle();
    final frame = tester.getRect(find.byKey(scanFrameKey));
    final words = find.text(englishStrings.scanQrCameraFailed);
    expect(words, findsOneWidget);
    for (final part in [words, find.text(englishStrings.scanQrTryAgain), find.text(englishStrings.scanQrBack)]) {
      final r = tester.getRect(part);
      expect(r.left >= frame.left && r.right <= frame.right && r.top >= frame.top && r.bottom <= frame.bottom, isTrue,
          reason: '$r is not inside the frame $frame');
    }
    // One frame: the one drawn over the camera picture is not drawn as well.
    expect(find.byKey(scanFrameKey), findsOneWidget);
  });
}
