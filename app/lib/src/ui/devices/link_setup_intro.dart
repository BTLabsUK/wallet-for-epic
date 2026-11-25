// SPDX-License-Identifier: Apache-2.0
/// "Link to another device" at first setup (phone): what linking gives, the two-device limit and
/// the three steps, before anything is asked. Continue answers `true` to the screen that opened
/// it (the first-run choice), which carries on to the recovery phrase.
library;

import 'package:flutter/material.dart';

import '../../help/help_content.dart' show HelpId;
import '../../l10n.dart';
import '../common.dart';
import '../help_screen.dart' show openHelp;
import '../kit/kit_button.dart';
import '../kit/kit_group.dart';
import '../kit/kit_headers.dart';
import '../kit/kit_icons.dart';
import '../kit/kit_tokens.dart';
import '../theme/tokens.dart';

/// The Continue button, for tests and the tour.
const Key linkSetupContinueKey = ValueKey('link-setup-continue');

class LinkSetupIntro extends StatelessWidget {
  const LinkSetupIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final steps = [l.linkSetupStepPhrase, l.phoneLinkSetupStepPin, l.linkSetupStepLink];
    return SlotScaffold(
      mesh: true,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KitFlowHeader(
                  title: '',
                  back: true,
                  onLeading: () => Navigator.of(context).maybePop(),
                  onHelp: () => openHelp(context, HelpId.linkedDevices),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(Kit.gutter, 8, Kit.gutter, Kit.gutter),
                    children: [
                      const SizedBox(height: 8),
                      Center(
                        child: Container(
                          width: 60,
                          height: 60,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: t.fill, borderRadius: BorderRadius.circular(Kit.rGroup)),
                          child: ExcludeSemantics(child: Icon(KitIcons.devices, size: 28, color: t.accent)),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Semantics(
                        header: true,
                        child: Text(
                          l.linkSetupTitle,
                          textAlign: TextAlign.center,
                          style: KitType.doneTitle.copyWith(color: t.text, fontSize: 26),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l.linkSetupLead,
                        textAlign: TextAlign.center,
                        style: KitType.body.copyWith(color: t.dim, fontSize: 16, height: 1.5),
                      ),
                      const SizedBox(height: 16),
                      _Limit(text: l.linkSetupLimit),
                      const SizedBox(height: 18),
                      KitGroupLabel(l.linkSetupStepsTitle, top: 0),
                      KitGroup(
                        margin: EdgeInsets.zero,
                        dividerInset: 0,
                        children: [for (var i = 0; i < steps.length; i++) _Step(number: i + 1, text: steps[i])],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Kit.gutter, 8, Kit.gutter, Kit.gutter),
                  child: KitButton(
                    key: linkSetupContinueKey,
                    label: l.commonContinue,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The two-device limit, on a gold-tinted card with an info mark (`.p-limit`).
class _Limit extends StatelessWidget {
  const _Limit({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(t.goldSoft, t.group),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.goldLine),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: ExcludeSemantics(child: Icon(KitIcons.info, size: 20, color: t.accent)),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: KitType.body.copyWith(color: t.text, height: 1.4))),
          ],
        ),
      ),
    );
  }
}

/// One numbered step: the number in a round chip, then its words.
class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.fill, shape: BoxShape.circle),
              child: Text('$number', style: KitType.stepperValue.copyWith(color: t.accent, fontSize: 13)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: KitType.body.copyWith(color: t.text))),
        ],
      ),
    );
  }
}
