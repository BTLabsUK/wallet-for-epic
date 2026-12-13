// SPDX-License-Identifier: Apache-2.0
/// A domain-backed contact's relay move on the phone (`relay_moves.dart`): the sheet it shows
/// once, and the Accept and Refuse the contact page repeats.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../../contacts.dart' show contactsProvider;
import '../../l10n.dart';
import '../../models.dart';
import '../../pairing_providers.dart';
import '../../relay_moves.dart';
import '../../trust_ids.dart';
import '../kit/kit_button.dart';
import '../kit/kit_sheet.dart';
import '../kit/kit_tokens.dart';
import '../theme/tokens.dart';

const Key relayMoveSheetKey = ValueKey('relay-move-sheet');
const Key relayMoveAcceptKey = ValueKey('relay-move-accept');
const Key relayMoveRefuseKey = ValueKey('relay-move-refuse');

/// Accept: the contact moves to [relay].
Future<void> acceptPhoneRelayMove(WidgetRef ref, PairingRecord p, String relay) =>
    pairingCall(ref, (api) => api.acceptRelayMove(p.id, relay));

/// Refuse: nothing moves and the contact is not told; the same relay is not asked again.
Future<void> refusePhoneRelayMove(WidgetRef ref, PairingRecord p, String relay) =>
    pairingCall(ref, (api) => api.refuseRelayMove(p.id, relay));

/// Shows [p]'s request once: marked shown first, so a sheet closed without a choice leaves the
/// request on the contact page and never shows again.
Future<void> askPhoneRelayMove(BuildContext context, WidgetRef ref, PairingRecord p) async {
  final relay = p.requestedRelay;
  if (relay == null) return;
  final l = context.l10n;
  final name = pairingName(p, ref.read(contactsProvider).value ?? const <Contact>[], l: l);
  await pairingCall(ref, (api) => api.markRelayMoveShown(p.id, relay));
  if (!context.mounted) return;
  final accept = await showKitSheet<bool>(
    context: context,
    builder: (_) => RelayMoveGuard(
      pairingId: p.id,
      relay: relay,
      child: RelayMoveSheet(name: name, relay: relayLabelOf(relay)),
    ),
  );
  switch (accept) {
    case true:
      await acceptPhoneRelayMove(ref, p, relay);
    case false:
      await refusePhoneRelayMove(ref, p, relay);
    case null:
      break;
  }
}

/// Closes the sheet or dialog it wraps when its request is gone: the contact was unpaired, or
/// asks for another relay than [relay]. It then pops with no answer, as a swipe does, so nothing
/// is accepted or refused for a request that no longer stands. [records] is the pairings
/// provider of the app in use (phone by default).
class RelayMoveGuard extends ConsumerStatefulWidget {
  const RelayMoveGuard({super.key, required this.pairingId, required this.relay, required this.child, this.records});

  final String pairingId;
  final String relay;
  final Widget child;
  final ProviderListenable<AsyncValue<List<PairingRecord>>>? records;

  @override
  ConsumerState<RelayMoveGuard> createState() => _RelayMoveGuardState();
}

class _RelayMoveGuardState extends ConsumerState<RelayMoveGuard> {
  bool _closing = false;

  @override
  Widget build(BuildContext context) {
    final records = ref.watch(widget.records ?? pairingsProvider).value;
    if (records != null && !_closing) {
      final now = records.where((r) => r.id == widget.pairingId).firstOrNull;
      if (now == null || now.ended || now.requestedRelay != widget.relay) {
        _closing = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.of(context).pop();
        });
      }
    }
    return widget.child;
  }
}

/// The request: who moved, where to, what Refuse means; Accept pops true, Refuse false.
class RelayMoveSheet extends StatelessWidget {
  const RelayMoveSheet({super.key, required this.name, required this.relay});

  final String name;
  final String relay;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    return KitSheet(
      key: relayMoveSheetKey,
      title: l.relayMoveTitle(name),
      primary: KitButton(
        key: relayMoveAcceptKey,
        label: l.relayMoveAccept,
        semanticsId: TrustIds.pairflowRelayAccept,
        onPressed: () => Navigator.pop(context, true),
      ),
      secondary: KitButton(
        key: relayMoveRefuseKey,
        label: l.relayMoveRefuse,
        kind: KitButtonKind.quiet,
        semanticsId: TrustIds.pairflowRelayRefuse,
        onPressed: () => Navigator.pop(context, false),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(l.relayMoveBody(name, relay), style: KitType.body.copyWith(color: t.dim)),
      ),
    );
  }
}
