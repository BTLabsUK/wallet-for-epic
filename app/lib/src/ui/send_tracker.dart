// SPDX-License-Identifier: Apache-2.0
/// The progress tracker Send shows once a payment is out: round step markers that move as
/// both wallets finish, driven by the real transaction ([sendTrackerAt]).
library;

import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../wallet_service.dart';
import 'common.dart';
import 'motion_switches.dart';
import 'theme/protocol.dart'
    show TimelineState, TimelineStep, currentMarkEdge, currentMarkHalo;
import 'theme/tokens.dart';
import 'tx_details_screen.dart' show isStuck;

/// Where an epicbox send stands on the tracker's four steps: sent to them, their wallet
/// signed, sent to the network, confirmed.
enum SendTrack {
  /// Waiting for their wallet: step 2 is current.
  waitingRecipient,

  /// Signed and handed to the network; waiting for confirmations: step 4 is current.
  confirming,

  /// Every step done.
  completed,

  /// Finished, but the network has not taken it yet; the payment can be posted again.
  notPosted,

  /// Cancelled, or expired before their wallet answered.
  cancelled,
}

/// [tx]'s place on the tracker. The listener finishes the payment as soon as their reply
/// comes, so "signed" and "on the network" pass together when it leaves
/// [TxStatus.awaitingRecipient].
SendTrack sendTrackerAt(TxEntry tx, BigInt? tip, {required int target}) {
  if (isStuck(tx)) return SendTrack.notPosted;
  return switch (txPhase(tx, tip, target: target)) {
    TxPhase.cancelled => SendTrack.cancelled,
    TxPhase.completed => SendTrack.completed,
    TxPhase.waitingRecipient ||
    TxPhase.waitingPayer => SendTrack.waitingRecipient,
    TxPhase.confirming ||
    TxPhase.maturing ||
    TxPhase.waitingSender ||
    TxPhase.fromBackup => SendTrack.confirming,
  };
}

/// Breaths the current marker's ring takes before it holds still, plain: five, 16 s. A send
/// can wait on its recipient for hours, and a ring that pulses all that time redraws the screen.
@visibleForTesting
const int sendPulseBreaths = 5;

/// Steps with round markers joined by a rail: done filled, current a ring with a slow pulse
/// (still under reduced motion), later hollow. The current step's label is a live region.
class RoundSteps extends StatelessWidget {
  const RoundSteps({super.key, required this.steps, this.current});

  final List<TimelineStep> steps;

  /// The current step's marker in place of the ring, 24 square (a sent payment's hexagon).
  final Widget? current;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, step) in steps.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      if (current case final mark? when step.state == TimelineState.current)
                        SizedBox.square(dimension: 28, child: Center(child: mark))
                      else
                        _RoundMark(state: step.state),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            color: step.state == TimelineState.done
                                ? doneMarkColor(t)
                                : t.line,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3, bottom: 18),
                    child: Semantics(
                      // One node per step, read on its own.
                      container: true,
                      liveRegion: step.state == TimelineState.current,
                      // The marker's state in words: done, now, or later.
                      label: [
                        switch (step.state) {
                          TimelineState.done => l.trackStepDone(step.label),
                          TimelineState.current => l.trackStepNow(step.label),
                          TimelineState.todo => l.trackStepLater(step.label),
                        },
                        ?step.detail,
                      ].join('. '),
                      excludeSemantics: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            step.label,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: step.state == TimelineState.todo
                                  ? t.dim
                                  : t.text,
                              fontWeight: step.state == TimelineState.todo
                                  ? FontWeight.w400
                                  : FontWeight.w600,
                            ),
                          ),
                          if (step.detail case final detail?)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                detail,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: t.dim,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A done marker's fill.
Color doneMarkColor(WalletTokens t) => t.ok;

class _RoundMark extends StatefulWidget {
  const _RoundMark({required this.state});

  final TimelineState state;

  @override
  State<_RoundMark> createState() => _RoundMarkState();
}

class _RoundMarkState extends State<_RoundMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )
    // The breaths end on the plain ring: a frame that lands past the last one could leave
    // the value part way.
    ..addStatusListener((status) {
      if (!_pulse.isAnimating &&
          (status == AnimationStatus.completed || status == AnimationStatus.dismissed)) {
        _pulse.value = 0;
      }
    });

  /// The breaths ran while this mark is the current one.
  bool _played = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_RoundMark old) {
    super.didUpdateWidget(old);
    if (widget.state != TimelineState.current) _played = false;
    _sync();
  }

  void _sync() {
    final moves =
        widget.state == TimelineState.current &&
        sendPulseMoves &&
        !MediaQuery.disableAnimationsOf(context);
    if (moves && !_played) {
      _played = true;
      // Out and back is one breath: an even count ends on the plain ring.
      _pulse
        ..value = 0
        ..repeat(reverse: true, count: sendPulseBreaths * 2);
    } else if (!moves && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SizedBox.square(
      dimension: 28,
      child: Center(
        child: switch (widget.state) {
          TimelineState.done => Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: doneMarkColor(t),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, size: 16, color: t.bg),
          ),
          TimelineState.current => AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) => Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: t.bg,
                shape: BoxShape.circle,
                border: Border.all(color: currentMarkEdge(t), width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: currentMarkHalo(t),
                    spreadRadius:
                        2 + 3 * Curves.easeInOut.transform(_pulse.value),
                  ),
                ],
              ),
            ),
          ),
          TimelineState.todo => Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: t.bg,
              shape: BoxShape.circle,
              border: Border.all(color: t.lineStrong, width: 2),
            ),
          ),
        },
      ),
    );
  }
}
