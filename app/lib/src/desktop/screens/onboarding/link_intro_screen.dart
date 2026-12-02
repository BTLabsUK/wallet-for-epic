// SPDX-License-Identifier: Apache-2.0
/// Link to another device, the first screen (Welcome and Settings › Wallets › Add a wallet): what
/// it is, the two-device limit and the three steps. Continue opens Restore in link mode
/// ([RestoreLink]); once that wallet is open, the link dialog opens by itself
/// ([linkSetupProvider]).
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../help/help_content.dart' show HelpId;
import '../../../help/help_devices.dart' show deviceHelpTopics;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import '../settings/help_pairing.dart' show HelpAt;
import '../settings/help_topics.dart' show deskHelpLanguage;
import 'restore_screen.dart' show RestoreLink;

/// The wallet restored for linking, from the restore to its first screen: its id (empty when the
/// restore did not name it), null when nothing is waiting. The overview opens the link dialog
/// for it once and clears it.
class LinkSetupMarker extends Notifier<String?> {
  @override
  String? build() => null;

  void mark(String? walletId) => state = walletId ?? '';

  void clear() => state = null;
}

final linkSetupProvider = NotifierProvider<LinkSetupMarker, String?>(
  LinkSetupMarker.new,
);

class LinkIntroScreen extends ConsumerWidget {
  const LinkIntroScreen({super.key, this.arg});

  final Object? arg;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final nav = ref.read(deskNavProvider.notifier);
    final topics = deviceHelpTopics(deskHelpLanguage(ref));
    final help = topics.where((t) => t.id == HelpId.linkedDevices).firstOrNull;
    final steps = [
      l.linkSetupStepPhrase,
      l.deskLinkSetupStepPassword,
      l.linkSetupStepLink,
    ];
    // EOnbFrame binds Esc to Back and the Enter hint; Continue holds the focus.
    return EOnbFrame(
      sideTitle: l.linkSetupTitle,
      steps: const [],
      title: l.linkSetupTitle,
      lead: l.linkSetupLead,
      icon: EIcons.devices,
      onBack: () => nav.back(),
      enter: l.commonContinue,
      barEnd: help == null
          ? null
          : EButton.ghost(
              key: const ValueKey('link-intro-help'),
              label: help.title,
              icon: EIcons.help,
              size: EBtnSize.sm,
              onPressed: () => nav.go(
                DeskRoute.settingsHelp,
                HelpAt.topic(HelpId.linkedDevices),
              ),
            ),
      actions: [
        EButton.primary(
          key: const ValueKey('link-intro-continue'),
          label: l.commonContinue,
          autofocus: true,
          onPressed: () => nav.go(DeskRoute.restore, const RestoreLink()),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The limit, on a gold-tinted card with the info mark in gold (`.d-limit`).
          Container(
            padding: EdgeInsets.symmetric(horizontal: Sp.x3p5, vertical: Sp.x3),
            decoration: BoxDecoration(
              color: c.accentSoft,
              borderRadius: BorderRadius.circular(Rad.sm),
              border: Border.all(color: c.accent.withValues(alpha: 0.35)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 2.u),
                  child: Icon(EIcons.info, size: Ctl.iconSm, color: c.accent),
                ),
                SizedBox(width: Sp.x2p5),
                Expanded(
                  child: Text(
                    l.linkSetupLimit,
                    key: const ValueKey('link-intro-limit'),
                    style: ts.body.copyWith(color: c.text),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: Sp.x5),
          Semantics(
            header: true,
            child: Text(l.linkSetupStepsTitle, style: ts.label),
          ),
          SizedBox(height: Sp.x2p5),
          Container(
            decoration: BoxDecoration(
              color: c.s1,
              borderRadius: BorderRadius.circular(Rad.sm),
              border: Border.all(color: c.line),
            ),
            child: Column(
              children: [
                for (var i = 0; i < steps.length; i++) ...[
                  if (i > 0) Divider(height: 1, thickness: 1, color: c.line),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sp.x3p5,
                      vertical: Sp.x2p5,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 23.u,
                          height: 23.u,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.s3,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${i + 1}',
                            style: ts.caption.copyWith(
                              color: c.accentText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(width: Sp.x3),
                        Expanded(
                          child: Text(
                            steps[i],
                            key: ValueKey('link-intro-step-$i'),
                            style: ts.body,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
