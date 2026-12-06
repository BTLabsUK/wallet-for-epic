/// The words of a scan's report (ScanResult.report), shared by the phone and the desktop
/// Recheck balance result. Money comes formatted by the caller, in its own surface.
library;

import 'l10n.dart' show AppLocalizations;
import 'models.dart' show ScanAction, ScanConflict, ScanKept, ScanReport;

/// The Delete unconfirmed outcome sentence: null when [report] lists a payment the scan kept
/// or only listed (the list says why), so no sentence contradicts a row; cancelled when it
/// unlocked or deleted something; none found only when it did neither and lists nothing. The
/// core counts outputs, not transactions (a send has locked inputs and an unconfirmed change
/// output), so a count above zero can come with every listed payment kept, and no transaction
/// count is claimed.
String? scanDeletedText(AppLocalizations l, {required int unlocked, required int deleted, ScanReport? report}) {
  final conflicts = report?.conflicts ?? const <ScanConflict>[];
  if (conflicts.any((c) => c.action == ScanAction.kept || c.action == ScanAction.listed)) return null;
  if (unlocked + deleted > 0) return l.deskSetRescanCancelled;
  if (conflicts.isNotEmpty) return null;
  return l.deskSetRescanNoneFound;
}

/// The row's status word: Open (no Delete unconfirmed), or what Delete unconfirmed did.
String scanStatusWord(AppLocalizations l, ScanConflict c) => switch (c.action) {
  ScanAction.listed => l.scanStatusOpen,
  ScanAction.cancelled => l.scanStatusCancelled,
  ScanAction.confirmed => l.scanStatusConfirmed,
  ScanAction.spendingBack => l.scanStatusSpendingBack,
  ScanAction.kept => switch (c.kept) {
    final why? => l.scanStatusKept(scanKeptText(l, why)),
    // The core names a reason with every kept payment; without one it reads as open.
    null => l.scanStatusOpen,
  },
};

/// Why a scan with Delete unconfirmed left a payment open, in plain words.
String scanKeptText(AppLocalizations l, ScanKept why) => switch (why) {
  ScanKept.inPool => l.scanKeptInPool,
  ScanKept.poolUnread => l.scanKeptPoolUnread,
  ScanKept.nodeUnread => l.scanKeptNodeUnread,
  ScanKept.recoveryOpen => l.scanKeptRecoveryOpen,
  ScanKept.spendBackRefused => l.scanKeptSpendBackRefused,
  ScanKept.spendBackFailed => l.scanKeptSpendBackFailed,
  ScanKept.changed => l.scanKeptChanged,
};

/// What the payment weighs in the balance: "counts change X", "locks Y", or both; null when
/// it holds neither.
String? scanAmountsLine(AppLocalizations l, ScanConflict c, String Function(BigInt nano) money) {
  final parts = [
    if (c.change > BigInt.zero) l.scanCountsChange(money(c.change)),
    if (c.locked > BigInt.zero) l.scanLocks(money(c.locked)),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}
