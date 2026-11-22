// SPDX-License-Identifier: Apache-2.0
/// Sets the settings' mailbox list on the wallet. Plain Dart: the wallet core calls it when a
/// wallet opens.
library;

import 'epic1.dart' show Epic1Wallet;
import 'settings_file/host_settings.dart' show HostSettings;

/// Sets [s]'s list on [wallet]: the one place the app does.
void applyMailboxes(Epic1Wallet wallet, HostSettings s) =>
    wallet.setMailboxes(shipped: s.config.mailboxesShipped, added: s.mailboxesAdded, removed: s.mailboxesRemoved);
