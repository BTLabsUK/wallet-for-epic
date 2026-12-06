// SPDX-License-Identifier: Apache-2.0
/// The restore notice on a 360 dp phone, with the real fonts: its words and link keep to two
/// lines in every language. The test font draws every glyph a full em wide, so this file
/// loads the bundled ones for itself.
library;

import 'dart:io';

import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/ui/kit/kit_tokens.dart';
import 'package:epic_wallet/src/ui/notices.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'pair_shot_fonts.dart';

void main() {
  setUpAll(() async {
    await loadShotFonts();
    Future<ByteData> read(String path) async => ByteData.sublistView(Uint8List.fromList(await File(path).readAsBytes()));
    final thai = FontLoader('NotoSansThai');
    for (final face in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      thai.addFont(read('assets/fonts/NotoSansThai-$face.ttf'));
    }
    await thai.load();
    await (FontLoader('NotoSansSCSubset')..addFont(read('assets/fonts/NotoSansSCSubset.otf'))).load();
  });

  for (final lang in ['en', 'de', 'pl', 'ru', 'th', 'zh']) {
    for (final width in [360.0, 412.0]) {
      testWidgets('$lang at $width dp: words and link in two lines', (tester) async {
        tester.view.physicalSize = Size(width, 800) * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        final l = lookupAppLocalizations(Locale(lang));
        final notice = Notice(
          1,
          l.deskRestoreAddrText,
          level: NoticeLevel.info,
          persistent: true,
          tag: 'restore-fit',
          link: NoticeAction(l.deskRestoreAddrLink, () {}),
        );
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              locale: Locale(lang),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: buildWalletTheme(protocolLight, Brightness.light),
              home: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
                  child: Align(alignment: Alignment.topCenter, child: NoticeCard(notice: notice)),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final words = find.byWidgetPredicate((w) => w is RichText && w.text.toPlainText(includeSemanticsLabels: false).startsWith(l.deskRestoreAddrText));
        expect(words, findsOneWidget);
        final paragraph = tester.renderObject<RenderParagraph>(words);
        // Every line is 18 dp (14 with height 18/14); a third line would add 18 more.
        expect(paragraph.size.height, lessThanOrEqualTo(2 * 18 + 3), reason: '$lang: ${paragraph.size.height} dp tall, ${paragraph.size.width} wide');
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(find.text(l.deskRestoreAddrLink), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
