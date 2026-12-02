// SPDX-License-Identifier: Apache-2.0
/// What the phone's epic1 screens share: the stop for an epic1 thing while epic1 is off.
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../models.dart' show Contact, PairingRecord;
import '../app_dialog.dart';
import '../phone_sheet.dart';
import '../settings_sections.dart';

/// Opens Settings › Transactions, where the epic1 switch is.
Future<void> openEpic1Settings(BuildContext context) => openSettingsSection(context, SettingsSection.transactions);

/// An epic1 link, code or file while epic1 is off: "epic1 is off" in a sheet with Settings and
/// Close.
Future<void> showEpic1OffSheet(BuildContext context) async {
  final settings = await showPhoneSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final l = context.l10n;
      final line = l.netBlockMethodOff(l.deskE1SetSwitch);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(line, key: epic1ModeLineKey, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  DialogButton.secondary(label: l.commonClose, onPressed: () => Navigator.pop(context, false)),
                  DialogButton.primary(
                    key: epic1ModeSettingsKey,
                    label: l.deskE1PhSettings,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  if (settings == true && context.mounted) await openEpic1Settings(context);
}

/// The keys of the stop's sheet, for tests.
const Key epic1ModeLineKey = ValueKey('epic1-mode-line');
const Key epic1ModeSettingsKey = ValueKey('epic1-mode-settings');

/// Whether [contact] can be paid the classic way: an address of a method, or a pairing that
/// pays through its mailbox. A contact with only an epic1 link has none: it is paid by the link
/// while epic1 is on, and cannot be paid while it is off.
bool contactHasClassicWay(Contact contact, PairingRecord? pairing) =>
    contact.methodKinds.isNotEmpty || (pairing?.paysByMailbox ?? false);
