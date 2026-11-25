// SPDX-License-Identifier: Apache-2.0
/// A contact note in the app's language. Kept apart from `seed_contacts.dart`, which the
/// wallet core imports and must stay free of Flutter.
library;

import '../l10n/app_localizations.dart' show AppLocalizations;
import 'seed_contacts.dart' show btLabsSeedNote;

/// A contact note as shown: the stock BT Labs note in the app's language, any other note as
/// the user wrote it.
String contactNoteText(AppLocalizations l, String note) => note.trim() == btLabsSeedNote ? l.deskConBtLabsNote : note;
