// SPDX-License-Identifier: Apache-2.0
/// Settings › Payments for epic1: the epic1 method row.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n.dart';
import '../../providers.dart';
import '../../settings.dart' show AppSettings, appSettingsProvider;
import '../../trust_ids.dart';
import '../kit/kit_row.dart';
import '../theme/epic1_mark.dart' show Epic1Glyph;
import '../theme/tokens.dart';

/// Keys for tests and the screenshot tour.
const Key epic1SwitchKey = ValueKey('epic1-switch');

/// The epic1 row among the payment methods: its switch writes [PaymentPrefs.epic1] and applies
/// at once. It is no route of a classic payment, so it never counts for the last method that
/// stays on. Nothing on a core without epic1.
class Epic1MethodRow extends ConsumerWidget {
  const Epic1MethodRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (ref.watch(epic1Provider) == null) return const SizedBox.shrink();
    final payments = (ref.watch(appSettingsProvider).value ?? const AppSettings()).payments;
    return KitRow.toggle(
      key: epic1SwitchKey,
      leading: KitIconWell.child(Epic1Glyph(size: 20, color: context.tokens.accentText)),
      title: l.deskE1SetSwitch,
      titleMarks: true,
      size: KitRowSize.list,
      subtitle: l.deskE1PhSetLine,
      subtitleLines: 2,
      value: payments.epic1,
      onChanged: (on) => ref.read(appSettingsProvider.notifier).setPayments(payments.copyWith(epic1: on)),
      semanticsId: TrustIds.paymentsEpic1,
    );
  }
}

/// The rows of the epic1 method, for the methods group: the switch.
List<Widget> epic1MethodRows(WidgetRef ref) => [
  if (ref.watch(epic1Provider) != null) const Epic1MethodRow(),
];
