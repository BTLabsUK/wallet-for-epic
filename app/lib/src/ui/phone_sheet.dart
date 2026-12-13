// SPDX-License-Identifier: Apache-2.0
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import 'phone_motion.dart';
import 'kit/kit_sheet.dart' show KitGrabber;
import 'kit/kit_tokens.dart' show Kit;
import 'notices.dart' show NoticeScope;

/// `showModalBottomSheet` for the phone screens: the sheet's content stays clear of the bottom
/// system inset (the navigation bar on an edge-to-edge Android), so its last button is never
/// half under it. The sheet also stays below the top inset (the status bar) and beside a side
/// inset, as [useSafeArea] does by default: a tall sheet, or one in the top half of a folded
/// window, would otherwise run under the status bar. With the keyboard open the bottom inset is
/// already zero, and a sheet that pads for the keyboard itself keeps doing so. [showDragHandle]
/// draws the redesign's [KitGrabber] (`.sheet` 10 + `.grab` 5 + 16) instead of Material's 48 band.
/// A notice raised by what the user does in the sheet shows over it ([NoticeScope]). A screen
/// reader names the dimmed background Close. [motion] replaces the sheets' own.
Future<T?> showPhoneSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool useSafeArea = true,
  bool showDragHandle = false,
  bool isDismissible = true,
  bool enableDrag = true,
  Color? backgroundColor,
  ShapeBorder? shape,
  BoxConstraints? constraints,
  AnimationStyle? motion,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: isScrollControlled,
  useSafeArea: useSafeArea,
  showDragHandle: false,
  sheetAnimationStyle: motion ?? phoneSheetAnimation(),
  isDismissible: isDismissible,
  // What a screen reader says on the dimmed background, which closes the sheet: Close, as on
  // the desktop's dialogs (Material's own is the English "Scrim").
  barrierLabel: context.l10n.commonClose,
  enableDrag: enableDrag,
  backgroundColor: backgroundColor,
  shape: shape,
  constraints: constraints,
  builder: (context) => NoticeScope(
    floating: true,
    child: SafeArea(
    top: false,
    // The sheet's own bottom padding is the inset alone (34 on the frames); without an inset,
    // the last button keeps [Kit.groupGap] from the screen's edge.
    minimum: const EdgeInsets.only(bottom: Kit.groupGap),
    child: showDragHandle
      ? Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [const KitGrabber(), Flexible(child: builder(context))],
        )
      : builder(context),
    ),
  ),
);
