// SPDX-License-Identifier: Apache-2.0
// The "Post payments" picture: with reduced motion it shows its finished frame still, with no
// Pause; otherwise it plays, with Pause. The way switch changes the caption.
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/models.dart' show PostWay;
import 'package:epic_wallet/src/ui/help/posting_picture.dart';
import 'package:epic_wallet/src/ui/motion_switches.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

final AppLocalizations _l = lookupAppLocalizations(const Locale('en'));

Future<void> _pump(WidgetTester tester, {required bool reduce}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: reduce), child: child!),
      home: const Scaffold(body: SingleChildScrollView(child: PostingPicture())),
    ),
  );
  await tester.pump();
}

void main() {
  setUp(() => postingPictureMoves = true);
  tearDown(() => postingPictureMoves = false);

  testWidgets('reduced motion: the finished frame, still, with no Pause', (tester) async {
    await _pump(tester, reduce: true);
    expect(find.text(_l.postWayPicStemStill), findsOneWidget);
    expect(find.byKey(postingPicturePauseKey), findsNothing);
    expect(tester.binding.hasScheduledFrame, isFalse, reason: 'nothing ticks');
    await tester.tap(find.byKey(postingPictureSegmentKey(PostWay.fluff)));
    await tester.pump();
    expect(find.text(_l.postWayPicFluffSpread), findsOneWidget);
    expect(find.byKey(postingPicturePauseKey), findsNothing);
  });

  testWidgets('with motion: it plays, with Pause', (tester) async {
    await _pump(tester, reduce: false);
    expect(find.byKey(postingPicturePauseKey), findsOneWidget);
    expect(find.text(_l.postWayPicStemStill), findsNothing);
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpWidget(const SizedBox());
  });
}
