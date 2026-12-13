// SPDX-License-Identifier: Apache-2.0
/// The question before the Legacy Epicbox server changes while other wallets are on this
/// computer: the server is the first of `epicbox.servers`, one per install, so a change moves
/// every wallet's Legacy Epicbox address. Nothing is written before the answer.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../trust_ids.dart';
import '../desk_l10n.dart';
import 'kit.dart';

/// Whether more than [than] wallets are in the list: 1 for a change made for a wallet already in
/// it, 0 for one about to be added. A list that cannot be read counts as yes: the user is asked.
Future<bool> moreWallets(WidgetRef ref, {int than = 1}) async {
  try {
    return (await ref.read(deskApiProvider).wallets()).length > than;
  } on Object {
    return true;
  }
}

/// "All wallets on this computer will use [server]." and that the address changes. True for Use;
/// Keep and closing the dialog are false. [lead] comes first. [picked]: the user just chose
/// [server], so Enter is Use; otherwise Enter is Keep.
Future<bool> askMoveAll(
  BuildContext context, {
  required String server,
  required String current,
  String? lead,
  bool picked = false,
}) async {
  final l = context.l10n;
  final use = await showEDialog<bool>(
    context,
    builder: (context) => EDialog(
      title: l.slSwitchTitle(server),
      description: sentences(l, [?lead, l.deskSlMovesAll(server), l.slSwitchBody]),
      icon: EIcons.epicbox,
      actions: [
        EButton(
          key: const ValueKey('server-list-cancel'),
          label: current.isEmpty ? l.commonCancel : l.deskOnbImportRelayKeep(current),
          autofocus: !picked,
          onPressed: () => Navigator.pop(context, false),
        ),
        EButton.primary(
          key: const ValueKey('server-list-switch'),
          semanticsId: TrustIds.serverEpicboxSwitch,
          label: l.deskOnbImportRelayApp(server),
          autofocus: picked,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    ),
  );
  return use == true;
}

/// Whole sentences one after another; Chinese puts no space between them.
String sentences(AppLocalizations l, List<String> parts) => parts.join(l.localeName.startsWith('zh') ? '' : ' ');
