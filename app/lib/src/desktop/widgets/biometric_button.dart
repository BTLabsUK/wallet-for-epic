// SPDX-License-Identifier: Apache-2.0
/// Touch ID or Windows Hello beside a payment's password field.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../secret_store.dart' show BiometricCancelled;
import '../../secret_store_api.dart' show BiometricsChanged;
import '../data/desk_biometrics.dart';
import '../desk_l10n.dart';
import 'kit.dart';

/// What a check that did not give the password says; null for one the user just closed.
String? biometricProblem(AppLocalizations l, DeskBiometricKind kind, Object error) => switch (error) {
  BiometricsChanged() => kind == DeskBiometricKind.touchId ? l.deskBioChangedTouch : l.deskBioChangedHello,
  BiometricCancelled() => null,
  _ => l.deskBioNotRead(kind.label(l)),
};

/// One line on what it does; for Windows Hello that the Windows PIN is part of it.
String biometricHint(AppLocalizations l, DeskBiometricKind kind) =>
    kind == DeskBiometricKind.touchId ? l.deskBioHintTouch : l.deskBioHintHello;

/// Hands [onPassword] the open wallet's password after the system's check. Nothing while it is
/// off for this wallet or this computer has none.
class BiometricPayButton extends ConsumerStatefulWidget {
  const BiometricPayButton({super.key, required this.onPassword});

  final ValueChanged<String> onPassword;

  @override
  ConsumerState<BiometricPayButton> createState() => _BiometricPayButtonState();
}

class _BiometricPayButtonState extends ConsumerState<BiometricPayButton> {
  bool _asking = false;

  Future<void> _ask(String id, DeskBiometricKind kind) async {
    final l = context.l10n;
    setState(() => _asking = true);
    String? password;
    try {
      password = await ref.read(deskBiometricsProvider).password(id, reason: l.deskBioReasonPay);
    } on Object catch (e) {
      if (!mounted) return;
      final text = biometricProblem(l, kind, e);
      if (text != null) showEToast(context, text, tone: ETone.warn);
      ref.invalidate(deskBiometricProvider(id));
    }
    if (!mounted) return;
    setState(() => _asking = false);
    if (password != null) widget.onPassword(password);
  }

  @override
  Widget build(BuildContext context) {
    final id = ref.watch(deskProvider.select((d) => d.account?.id));
    if (id == null) return const SizedBox.shrink();
    final state = ref.watch(deskBiometricProvider(id)).value;
    final kind = state?.kind;
    if (kind == null || !state!.on) return const SizedBox.shrink();
    return EIconButton(
      key: const ValueKey('biometric-pay'),
      icon: EIcons.biometric,
      label: context.l10n.deskBioUse(kind.label(context.l10n)),
      onPressed: _asking ? null : () => _ask(id, kind),
    );
  }
}
