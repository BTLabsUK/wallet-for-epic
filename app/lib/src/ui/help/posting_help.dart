// SPDX-License-Identifier: Apache-2.0
/// The phone's help sheet of the "Post payments" setting: the posting picture and a way into
/// the Help topic.
library;

import 'package:material_ui/material_ui.dart';

import '../../help/help_content.dart' show HelpId;
import '../../l10n.dart';
import '../../models.dart' show PostWay;
import '../../trust_ids.dart';
import '../help_screen.dart' show openHelp;
import '../kit/kit_help_sheet.dart';
import '../theme/tokens.dart';
import 'posting_picture.dart';

/// Opens the help sheet, its picture on [shown] (the setting's current way).
Future<void> showPostingHelp(BuildContext context, {required PostWay shown}) {
  final l = context.l10n;
  return showKitHelp(
    context,
    title: l.postWayHelpTitle,
    body: PostingPicture(initial: shown, palette: PostingPalette.phone(context.tokens)),
    onMore: () => openHelp(context, HelpId.posting),
    sheetId: TrustIds.settingsHelpSheet,
    moreId: TrustIds.settingsHelpMore,
  );
}
