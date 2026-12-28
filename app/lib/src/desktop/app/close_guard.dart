// SPDX-License-Identifier: Apache-2.0
/// The one close rule. The title bar's ✕, Alt+F4, the taskbar's and the window menu's Close,
/// Ctrl+Q and the app menu's Quit all come here: with no payment being sent, posted or cancelled
/// the wallet locks, the built-in node stops and the app ends; the window's own close first hides
/// it to the tray instead while the node syncs in the background (desk_tray.dart). While one is
/// ([deskSendingProvider]) the app stays open and asks (Keep open, or Close when it finishes,
/// which one that fails takes back).
/// There is no "close now anyway": closing then would leave the payment's outcome unknown.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../desk_l10n.dart';
import '../widgets/kit.dart';
import 'desk_app.dart' show deskNavigatorKey;
import 'desk_window.dart';
import 'shell.dart' show deskTellFailed, lockWallet;

/// "Close when it finishes" was chosen: the app closes when the last send is done. The ✕ carries
/// a dot meanwhile.
class DeskCloseAfterSend extends Notifier<bool> {
  /// [DeskSending.failures] when it was chosen.
  int _since = 0;

  @override
  bool build() => false;

  void set(bool v) {
    _since = ref.read(deskSendingProvider.notifier).failures;
    state = v;
  }

  /// One failed after the choice. One before it was there to see.
  bool get failed => ref.read(deskSendingProvider.notifier).failures != _since;
}

final deskCloseAfterSendProvider = NotifierProvider<DeskCloseAfterSend, bool>(DeskCloseAfterSend.new);

/// True from the moment the app closes: the window shows Closing over everything while the
/// wallet locks and the local node stops (deskCloseDown, up to about a minute).
class DeskClosing extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool v) => state = v;
}

final deskClosingProvider = NotifierProvider<DeskClosing, bool>(DeskClosing.new);

/// For main_desktop.dart's exit listener (the paths that do not pass the window): true while a
/// send runs, after asking. Set by [DeskCloseGuard].
bool Function() deskHoldExit = () => false;

/// For the window's close: true when the window went to the tray instead (desk_tray.dart's rule,
/// `hidesOnClose`). Set by DeskTray.
Future<bool> Function() deskHideToTray = () async => false;

bool _asking = false;

/// The window's close (the bar's ✕ and the system's: Alt+F4, the taskbar): to the tray when
/// Sync in background keeps the node running, else [deskClose]. Quit in a menu calls
/// [deskClose] itself.
Future<void> deskCloseWindow(WidgetRef ref) async {
  if (await deskHideToTray()) return;
  if (ref.context.mounted) await deskClose(ref);
}

/// Close the app, by the rule above. A lock or an end that failed is told, and the app stays open
/// for another try.
Future<void> deskClose(WidgetRef ref) async {
  if (ref.read(deskSendingProvider) > 0) {
    await _askAboutSend(ref);
    return;
  }
  final quit = ref.read(deskQuitProvider);
  final window = ref.read(deskWindowProvider);
  final shown = deskNavigatorKey.currentContext;
  // The mock in a test or the web build: only locks.
  if (quit == null && !window.frameless && shown != null && shown.mounted) {
    showEToast(shown, shown.l10n.deskShellLockedTitle, text: shown.l10n.deskShellLockedBody, tone: ETone.neutral);
  }
  if (ref.read(deskClosingProvider)) return;
  final closing = ref.read(deskClosingProvider.notifier);
  if (quit != null || window.frameless) closing.set(true);
  var locked = false;
  try {
    // On the unlock screen there is nothing to lock.
    if (!ref.read(deskNavProvider).route.bare) await lockWallet(ref);
    locked = true;
    if (quit != null) {
      await quit();
    } else if (window.frameless) {
      await window.destroy();
    }
  } on Object catch (e, st) {
    closing.set(false);
    deskTellFailed((l) => locked ? l.deskBarQuit : l.deskBarLock, e, st);
  }
}

Future<void> _askAboutSend(WidgetRef ref) async {
  final context = deskNavigatorKey.currentContext;
  if (context == null || _asking) return;
  _asking = true;
  final failures = ref.read(deskSendingProvider.notifier).failures;
  final bool? after;
  try {
    after = await showEDialog<bool>(context, builder: (_) => const _SendRunningDialog());
  } finally {
    _asking = false;
  }
  if (after == null || !ref.context.mounted) return;
  // One failed while the question was open: it keeps the app open, also with another running.
  if (after && ref.read(deskSendingProvider.notifier).failures != failures) {
    ref.read(deskCloseAfterSendProvider.notifier).set(false);
    return _saysStaysOpen();
  }
  // The last one ended as the choice was made: nothing is left to wait for.
  if (after && ref.read(deskSendingProvider) == 0) return deskClose(ref);
  ref.read(deskCloseAfterSendProvider.notifier).set(after);
  final shown = deskNavigatorKey.currentContext;
  if (after && shown != null && shown.mounted) showEToast(shown, shown.l10n.deskBarClosesAfterSend, tone: ETone.neutral);
}

/// "Close when it finishes" no longer holds.
void _saysStaysOpen() {
  final shown = deskNavigatorKey.currentContext;
  if (shown != null && shown.mounted) showEToast(shown, shown.l10n.deskBarStaysOpen, tone: ETone.warn);
}

/// Nothing is being sent or posted: what runs only cancels a payment.
bool _onlyCancels(WidgetRef ref) => ref.read(deskSendingProvider) > 0 && ref.read(deskSendingProvider.notifier).payments == 0;

class _SendRunningDialog extends ConsumerStatefulWidget {
  const _SendRunningDialog();

  @override
  ConsumerState<_SendRunningDialog> createState() => _SendRunningDialogState();
}

class _SendRunningDialogState extends ConsumerState<_SendRunningDialog> {
  // What it asks about stays as it opened, also while it closes.
  late final bool _cancel = _onlyCancels(ref);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // The send ended while this was open: nothing to ask any more. Only this route goes, also
    // when another dialog is over it.
    ref.listen(deskSendingProvider, (_, now) {
      if (now > 0 || !context.mounted) return;
      final route = ModalRoute.of(context);
      if (route == null) return;
      final nav = Navigator.of(context);
      route.isCurrent ? nav.pop() : nav.removeRoute(route);
    });
    return EDialog(
      icon: EIcons.alert,
      tone: ETone.warn,
      title: _cancel ? l.deskBarCancelRunningTitle : l.deskBarSendRunningTitle,
      description: l.deskBarSendRunningBody,
      actions: [
        EButton(label: l.deskBarCloseAfterSend, onPressed: () => Navigator.of(context).pop(true)),
        EButton.primary(label: l.deskBarKeepOpen, autofocus: true, onPressed: () => Navigator.of(context).pop(false)),
      ],
    );
  }
}

/// Takes the system's close requests for the app ([DeskWindow.onCloseRequested]) and closes it
/// after the send when that was chosen, unless one failed.
class DeskCloseGuard extends ConsumerStatefulWidget {
  const DeskCloseGuard({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DeskCloseGuard> createState() => _DeskCloseGuardState();
}

class _DeskCloseGuardState extends ConsumerState<DeskCloseGuard> {
  late final DeskWindow _window = ref.read(deskWindowProvider);

  @override
  void initState() {
    super.initState();
    _window.onCloseRequested = () => deskCloseWindow(ref);
    deskHoldExit = () {
      if (!mounted || ref.read(deskSendingProvider) == 0) return false;
      unawaited(_askAboutSend(ref));
      return true;
    };
  }

  @override
  void dispose() {
    _window.onCloseRequested = null;
    deskHoldExit = () => false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(deskSendingProvider, (_, now) {
      final after = ref.read(deskCloseAfterSendProvider.notifier);
      final failed = after.failed;
      if (!ref.read(deskCloseAfterSendProvider) || now > 0 && !failed) return;
      after.set(false);
      // One that failed keeps the app open: its result is read here, and may need a step.
      failed ? _saysStaysOpen() : unawaited(deskClose(ref));
    });
    return widget.child;
  }
}
