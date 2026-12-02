// SPDX-License-Identifier: Apache-2.0
/// A sent page that leaves by itself. Once the payment is posted to the network the page has
/// nothing left to do, so after [sentMoveDwell] it moves on to the payment under Activity,
/// unless the user has a hand on the page. The desktop's Payment sent modal and Finalize page
/// and the phone's sent pages share the rule ([SentMove]), the user's hand on the page
/// ([SentMoveScope]) and the sign of the count ([SentMoveCue]).
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show KeyDownEvent;

import 'notices.dart' show NoticeLevel, noticeDuration;

/// How long a sent page stays once its payment is posted: as long as a success notice shows.
final Duration sentMoveDwell = noticeDuration(NoticeLevel.success);

/// How fast the sign of the count draws back when the count stops.
const Duration sentMoveBack = Duration(milliseconds: 200);

/// Counts a sent page down to its move to Activity.
///
/// The count runs while the payment is [posted], the page may leave ([enabled]), the app is in
/// front and nothing holds it ([held]: the pointer moving over the page). It starts in full each
/// time it starts again. [take] stops it for good: the user pressed a key or the page, and the
/// page stays until they close it. At the end [leave] runs, once.
///
/// Set [posted], [enabled] and [held] outside a build (a listener, a callback): they notify.
class SentMove extends ChangeNotifier {
  SentMove(this.leave, {required TickerProvider vsync})
    // The dwell is reading time: it keeps its length with animations off.
    : _count = AnimationController(vsync: vsync, duration: sentMoveDwell, animationBehavior: AnimationBehavior.preserve) {
    _count.addStatusListener(_reached);
    _front = AppLifecycleListener(onStateChange: (_) => _sync());
  }

  /// Leaves the page for the payment under Activity.
  final VoidCallback leave;

  final AnimationController _count;
  late final AppLifecycleListener _front;
  bool _counting = false;
  bool _posted = false;
  bool _enabled = true;
  bool _held = false;
  bool _over = false;

  /// Counting down now.
  bool get counting => _counting;

  /// How far the count is, 0 to 1; it runs back to 0 when the count stops ([SentMoveCue]).
  Animation<double> get count => _count;

  /// The payment is posted to the network: handed over, not waiting for its recipient, not
  /// refused, not failed.
  set posted(bool value) {
    if (_posted == value) return;
    _posted = value;
    _sync();
  }

  /// False where the page never leaves by itself (a screen reader is reading it).
  set enabled(bool value) {
    if (_enabled == value) return;
    _enabled = value;
    _sync();
  }

  /// The pointer is moving over the page: the count waits, and starts again when it left.
  set held(bool value) {
    if (_held == value) return;
    _held = value;
    _sync();
  }

  /// The user pressed a key or the page: it stays until they close it.
  void take() {
    if (_over) return;
    _over = true;
    _sync();
  }

  /// A new payment on the same page: what the user did about the last one is forgotten.
  void again() {
    _over = false;
    _sync();
  }

  void _sync() {
    final state = WidgetsBinding.instance.lifecycleState;
    final front = state == null || state == AppLifecycleState.resumed;
    final run = _posted && _enabled && !_held && !_over && front;
    if (run == _counting) return;
    _counting = run;
    if (run) {
      // The whole dwell, wherever the sign had drawn back to.
      unawaited(_count.animateTo(1, duration: sentMoveDwell));
    } else {
      unawaited(_count.animateBack(0, duration: sentMoveBack));
    }
    notifyListeners();
  }

  void _reached(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_counting) return;
    _counting = false;
    _over = true;
    notifyListeners();
    leave();
  }

  @override
  void dispose() {
    _count.dispose();
    _front.dispose();
    super.dispose();
  }
}

/// The user's hand on a sent page, told to [move]: a key or a press on [child] keeps the page
/// ([SentMove.take]); the pointer moving over it makes the count wait ([SentMove.held]). A
/// pointer that rests where the page appeared holds nothing. Only [child] itself counts, not
/// the room around it (a modal's scrim). While not [active] it tells nothing: the steps before
/// the sent page.
class SentMoveScope extends StatelessWidget {
  const SentMoveScope({super.key, required this.move, this.active = true, required this.child});

  final SentMove move;
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (_, event) {
      if (active && event is KeyDownEvent) move.take();
      return KeyEventResult.ignored;
    },
    child: Listener(
      onPointerDown: (_) {
        if (active) move.take();
      },
      child: MouseRegion(
        hitTestBehavior: HitTestBehavior.deferToChild,
        onHover: (_) {
          if (active) move.held = true;
        },
        onExit: (_) => move.held = false,
        child: child,
      ),
    ),
  );
}

/// The sign that a sent page is about to leave, on the button that goes where it goes: a quiet
/// wash that fills [child] from its start edge over the count, as if the button pressed itself.
/// It draws back when the count stops. With animations off it shows whole, without moving.
class SentMoveCue extends StatelessWidget {
  const SentMoveCue({super.key, required this.move, required this.color, required this.radius, required this.child});

  final SentMove move;

  /// The wash at its full width: a tint light enough to keep the label's contrast.
  final Color color;

  /// The corner radius of [child].
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: ListenableBuilder(
                  listenable: Listenable.merge([move, move.count]),
                  builder: (context, _) {
                    final at = still ? (move.counting ? 1.0 : 0.0) : move.count.value;
                    if (at == 0) return const SizedBox.shrink();
                    return Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(widthFactor: at, heightFactor: 1, child: ColoredBox(color: color)),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
