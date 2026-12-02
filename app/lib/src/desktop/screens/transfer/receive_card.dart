// SPDX-License-Identifier: Apache-2.0
/// Receive's main card: one shape for whichever address the page shows as its code, the epic1
/// address or the Epicbox one, and the switch between the two in its head.
library;

import 'package:material_ui/material_ui.dart';

import '../../../payment_prefs.dart' show ReceiveCode;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';

/// The address card that leads Receive's main column, the page's object: [icon], [title] and
/// the "Share it to get paid." line, [switcher] at the head's right, then the code ([qr]) left
/// of what belongs to it ([info]). A narrow card puts the switch under the head and the code
/// above the words.
class ReceiveCodeCard extends StatelessWidget {
  const ReceiveCodeCard({super.key, required this.panelKey, required this.icon, required this.title, required this.qr, required this.info, this.switcher});

  /// The panel's test key: `e1-receive-panel`, `rx-panel-epicbox`.
  final Key panelKey;
  final Widget icon;
  final String title;
  final Widget qr;
  final Widget info;

  /// [ReceiveCodeSwitch] while both addresses are on; null with one of them off.
  final Widget? switcher;

  @override
  Widget build(BuildContext context) {
    final ts = context.ts;
    final switcher = this.switcher;
    return EPageObject(
      child: EPanel(
        key: panelKey,
        padding: EdgeInsets.all(Sp.x6),
        child: LayoutBuilder(
          // The code beside the words from a width that leaves them a column of their own.
          builder: (context, box) {
            final narrow = box.maxWidth < 560.u;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    icon,
                    SizedBox(width: Sp.x2p5),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(header: true, child: Text(title, style: ts.h3)),
                          SizedBox(height: Sp.x1),
                          Text(context.l10n.deskRecvEpicboxIntro, style: ts.small),
                        ],
                      ),
                    ),
                    if (switcher != null && !narrow) ...[SizedBox(width: Sp.x3), switcher],
                  ],
                ),
                if (switcher != null && narrow) ...[SizedBox(height: Sp.x4), Align(alignment: Alignment.centerLeft, child: switcher)],
                SizedBox(height: Sp.x5),
                if (narrow) ...[
                  Align(alignment: Alignment.centerLeft, child: qr),
                  SizedBox(height: Sp.x5),
                  info,
                ] else
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [qr, SizedBox(width: Sp.x6), Expanded(child: info)]),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Which address the card shows: epic1 or Epicbox. Pressing the other one swaps the card and
/// keeps the choice.
class ReceiveCodeSwitch extends StatelessWidget {
  const ReceiveCodeSwitch({super.key, required this.value, required this.onChanged});

  final ReceiveCode value;
  final ValueChanged<ReceiveCode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Semantics(
      container: true,
      label: l.deskRecvCodeSwitch,
      child: ESegmented<ReceiveCode>(
        key: const ValueKey('rx-code-switch'),
        segments: [
          ESegment(ReceiveCode.epic1, l.deskE1SetSwitch, tooltip: l.receiveEpic1Label),
          ESegment(ReceiveCode.epicbox, l.methodEpicbox, tooltip: l.deskSlSetupEpicboxOn),
        ],
        value: value,
        onChanged: (v) {
          if (v != value) onChanged(v);
        },
      ),
    );
  }
}
