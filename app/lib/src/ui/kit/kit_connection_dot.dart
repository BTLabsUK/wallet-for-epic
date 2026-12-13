// SPDX-License-Identifier: Apache-2.0
library;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// The dot of the connection state (HANDOFF 7.1): 7 px, green when [ready], blue while [connecting], amber when not,
/// with a soft halo of its own colour. [KitStatusPill] uses it; Home and unlock can place it on
/// its own. Decorative: the state is named by the part that holds it.
class KitConnectionDot extends StatelessWidget {
  const KitConnectionDot({super.key, required this.ready, this.connecting = false, this.size = 7, this.halo = true});

  final bool ready;

  /// The first connection is on its way.
  final bool connecting;
  final double size;

  /// The soft ring; Settings' network line draws the plain dot (`box-shadow: none`).
  final bool halo;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = ready ? t.ok : connecting ? t.info : t.warn;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: halo ? [BoxShadow(color: color.withValues(alpha: 0.18), spreadRadius: 3)] : null,
        ),
      ),
    );
  }
}
