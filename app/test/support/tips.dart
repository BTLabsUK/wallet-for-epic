/// Finders for the app's tooltips and back button.
///
/// Flutter 3.50's `find.byTooltip` and `tester.pageBack` know only the `Tooltip` and
/// `CupertinoNavigationBarBackButton` of `package:flutter/material.dart` and
/// `package:flutter/cupertino.dart`. The app builds from `material_ui` and `cupertino_ui`, so a
/// tip with `excludeFromSemantics` (every `KitIconButton`, the back arrow included) is not found.
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// `find.byTooltip` for the app's `Tooltip`.
Finder byTip(Pattern message, {bool skipOffstage = true}) => find.byWidgetPredicate((w) {
  if (w is! Tooltip) return false;
  final m = w.message ?? w.richMessage?.toPlainText() ?? '';
  return message is RegExp ? message.hasMatch(m) : m == message;
}, skipOffstage: skipOffstage);

/// `tester.pageBack` for the app's back button.
Future<void> pageBack(WidgetTester tester) async {
  var back = byTip('Back');
  if (back.evaluate().isEmpty) back = find.byType(CupertinoNavigationBarBackButton);
  expect(back, findsOneWidget, reason: 'One back button expected on screen');
  await tester.tap(back);
}
