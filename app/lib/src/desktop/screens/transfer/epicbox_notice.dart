// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../advanced.dart' show NetworkMode;
import '../../../connection_grace.dart' show connectionGraceProvider;
import '../../data/net_mode_view.dart' show deskNetMode;
import '../../data/server_lists.dart' show shownHost;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import '../settings/prefs.dart' show SettingsJump, settingsPrefsProvider;
import '../settings/settings_privacy.dart' show deskChooseNetworkMode;

/// The wallet's Epicbox server does not answer, or this network blocks it: the one sentence every
/// screen says.
String deskEpicboxDownText(AppLocalizations l, ServiceStatus s) =>
    s.epicboxBlocked ? l.epicboxBlockedBody(shownHost(s.epicbox)) : l.epicboxDownBody(shownHost(s.epicbox));

/// Turn on Tor while the network blocks the server: Tor only, the mode that takes Epicbox through
/// Tor. Null when it is not blocked, when another mode is in use, or when the app has no Tor.
VoidCallback? deskTurnOnTor(BuildContext context, WidgetRef ref, DeskState st, ServiceStatus? s) =>
    s != null && s.epicboxBlocked && DeskFeatures.tor && s.torIncluded && deskNetMode(st) == NetworkMode.standard
    ? () => unawaited(deskChooseNetworkMode(context, ref, NetworkMode.torOnly))
    : null;

/// [deskEpicboxDownText] with the link to Legacy Epicbox servers; blocked, Turn on Tor too. The
/// same on Send, Receive and Issue invoice. The server changes only in that list, by the user's
/// pick.
class EpicboxDownNotice extends ConsumerWidget {
  const EpicboxDownNotice({super.key, this.sentence = true, this.list = true, this.status});

  /// False: the screen's state line already says it (Receive, Settings), so only the buttons show.
  final bool sentence;

  /// The link to the servers; not where their list is (Settings).
  final bool list;

  /// The status to read instead of the wallet's (the tour's laid-over state).
  final ServiceStatus? status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Right after the start or a return to the front the connection is only coming back: the
    // status icon alone says so (item 11, connection_grace.dart). The tour's laid-over state
    // shows at once.
    if (status == null && ref.watch(connectionGraceProvider)) return const SizedBox.shrink();
    final st = ref.watch(deskProvider);
    final s = status ?? st.status;
    if (s == null) return const SizedBox.shrink();
    final l = context.l10n;
    final tor = deskTurnOnTor(context, ref, st, s);
    final size = sentence ? EBtnSize.inline : EBtnSize.md;
    final actions = [
      if (list)
        EButton(
          key: const ValueKey('epicbox-down-list'),
          label: l.serverEpicboxTitle,
          size: size,
          onPressed: () => ref.read(settingsPrefsProvider.notifier).jumpTo(SettingsJump.epicbox),
        ),
      if (tor != null) EButton(key: const ValueKey('epicbox-down-tor'), label: l.deskSendTurnOnTor, size: size, onPressed: tor),
    ];
    if (!sentence) return actions.isEmpty ? const SizedBox.shrink() : Wrap(spacing: Sp.x2, runSpacing: Sp.x2, children: actions);
    return ENotice(
      key: ValueKey(s.epicboxBlocked ? 'epicbox-blocked' : 'epicbox-down'),
      title: deskEpicboxDownText(l, s),
      tone: s.epicboxBlocked ? ETone.risk : ETone.warn,
      icon: EIcons.antenna,
      actions: actions,
    );
  }
}
