// SPDX-License-Identifier: Apache-2.0
/// Settings › Payments for epic1: the epic1 row among the payment methods.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ui/theme/epic1_mark.dart' show Epic1Glyph;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import '../settings/setting_ids.dart';

/// The "epic1" row of Settings › Payments › Payment methods, right after Epicbox: the epic1
/// glyph, the name, its hint and the switch ([PaymentPrefs.epic1]). It is built like the
/// method rows and applies at once. Nothing shows when the wallet has no epic1 payments.
class Epic1MethodRow extends ConsumerWidget {
  const Epic1MethodRow({super.key, required this.on, required this.onChanged});

  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.dc;
    if (ref.watch(deskApiProvider).epic1 == null) return const SizedBox.shrink();
    return ESetRow(
      key: const ValueKey('st-method-epic1'),
      anchor: SetId.epic1Payments,
      leadingWidget: Epic1Glyph(size: 18.u, columns: 5, color: c.dim),
      title: l.deskE1SetSwitch,
      hint: l.deskE1SetInfo,
      hintTitle: l.deskE1SetSwitch,
      control: SizedBox(
        width: 40.u,
        height: 24.u,
        child: ESwitch(
          key: const ValueKey('st-offer-epic1'),
          value: on,
          semanticLabel: l.deskE1SetSwitch,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
