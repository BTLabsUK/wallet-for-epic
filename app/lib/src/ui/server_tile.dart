// SPDX-License-Identifier: Apache-2.0
/// A server's tile, shared by the phone's sheets and the desktop's panels: the operator's icon
/// from the status site (initials on a muted tint while there is none, or it fails), and the
/// health as a dot in the corner, in the shared state language ([serverHealthState]): healthy a
/// solid green dot, behind an amber "!", not answering a red "!", not known yet a blue ring.
/// [ServerTileView.pulse] makes that ring breathe a few times (a mailbox not tried yet). Each app passes its own colours ([ServerTileColors]).
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../relay_directory.dart' show NodeHealthState, ServerIcon;
import '../server_icons.dart';
import '../server_list.dart' show serverInitials;
import '../state_language.dart';
import 'motion_switches.dart';
import 'state_mark.dart';

/// The colours a tile is painted in, from the app's theme.
@immutable
class ServerTileColors {
  const ServerTileColors({
    required this.surface,
    required this.line,
    required this.initials,
    required this.tints,
    required this.ok,
    required this.warn,
    required this.risk,
    required this.unknown,
    required this.ring,
    this.info,
  });

  /// The tile's ground and its hairline.
  final Color surface, line;

  /// The initials' colour.
  final Color initials;

  /// Muted tints for the initials' ground, one per operator by its name.
  final List<Color> tints;

  /// The dot: healthy, degraded, down; [unknown] is the line of a hollow dot.
  final Color ok, warn, risk, unknown;

  /// The ring of a server not known yet (in progress, blue); [unknown] when not given.
  final Color? info;

  /// The ring around a filled dot: the colour behind the tile.
  final Color ring;
}

class ServerTileView extends ConsumerWidget {
  const ServerTileView({
    super.key,
    required this.operator,
    required this.host,
    required this.icon,
    required this.state,
    required this.colors,
    this.dimmed = false,
    this.dotColor,
    this.showDot = true,
    this.pulse = false,
    this.size = 36,
    this.radius = 6,
    this.fontFamily,
  });

  final String? operator;
  final String host;
  final ServerIcon? icon;

  /// The monitor's health, or null when it has nothing on the server: the dot is hollow.
  final NodeHealthState? state;
  final ServerTileColors colors;
  final bool dimmed;

  /// A colour that fills the dot whatever the health says (a switch in progress).
  final Color? dotColor;

  /// False leaves the corner dot off: the state is said beside the tile (a status header).
  final bool showDot;

  /// True makes the dot breathe [serverRingBreaths] times, then hold: a server being tried for
  /// the first time. Bounded, as a loop that lasts keeps a desktop window drawing
  /// (`warn_pulse.dart`). Still with reduced motion.
  final bool pulse;
  final double size;
  final double radius;
  final String? fontFamily;

  /// The key of a tile's image once its icon has loaded, for tests.
  static const Key imageKey = ValueKey('server-tile-image');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = colors;
    final shown = serverHealthState(state);
    final dot = dotColor ?? switch (shown.tone) {
      StateTone.ok => c.ok,
      StateTone.warn => c.warn,
      StateTone.risk => c.risk,
      StateTone.info || StateTone.faint => c.info ?? c.unknown,
    };
    // A switch in progress fills the dot whatever the health says.
    final mark = dotColor != null ? StateMark.ok : shown.mark;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final url = icon?.forPixels(size * dpr);
    final bytes = url == null ? null : ref.watch(serverIconProvider(url)).value;
    // One operator keeps its tint everywhere: picked by the name.
    final seed = (operator ?? host).toLowerCase().codeUnits.fold<int>(
      17,
      (a, ch) => (a * 31 + ch) & 0x7fffffff,
    );
    final tint = c.tints.isEmpty
        ? c.surface
        : Color.alphaBlend(c.tints[seed % c.tints.length], c.surface);
    final initials = Center(
      child: Text(
        serverInitials(operator, host),
        style: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
          fontSize: size * 0.33,
          letterSpacing: 0.5,
          color: c.initials,
          height: 1,
        ),
      ),
    );
    final inner = BorderRadius.circular((radius - 1).clamp(0, radius));
    return ExcludeSemantics(
      child: Opacity(
        opacity: dimmed ? 0.55 : 1,
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: bytes != null ? c.surface : tint,
                  border: Border.all(color: c.line),
                  borderRadius: BorderRadius.circular(radius),
                ),
                child: bytes == null
                    ? initials
                    : ClipRRect(
                        borderRadius: inner,
                        child: Image.memory(
                          bytes,
                          key: imageKey,
                          width: size,
                          height: size,
                          fit: BoxFit.cover,
                          cacheWidth: (size * dpr).round(),
                          gaplessPlayback: true,
                          filterQuality: FilterQuality.medium,
                          errorBuilder: (_, _, _) => initials,
                        ),
                      ),
              ),
              if (showDot)
                Positioned(
                  right: -3,
                  bottom: -3,
                  child: _Breath(
                    on: pulse,
                    child: StateMarkDot(mark: mark, size: 12, color: dot, ink: c.ring, ring: c.ring, ringWidth: 2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How many times a tile's ring breathes before it holds still.
const int serverRingBreaths = 6;

/// [child] fading out and back [serverRingBreaths] times while [on], then plain.
class _Breath extends StatefulWidget {
  const _Breath({required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  State<_Breath> createState() => _BreathState();
}

class _BreathState extends State<_Breath> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final _fade = Tween<double>(begin: 1, end: 0.3).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));

  /// Whether this stretch of [_Breath.on] has breathed already.
  bool _played = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Breath old) {
    super.didUpdateWidget(old);
    if (!widget.on) _played = false;
    _sync();
  }

  void _sync() {
    final moves = widget.on && mailboxRingPulses && !MediaQuery.disableAnimationsOf(context);
    if (moves && !_played) {
      _played = true;
      // Out and back is one breath: an even count ends on the full ring.
      _c
        ..value = 0
        ..repeat(reverse: true, count: serverRingBreaths * 2);
    } else if (!moves && _c.isAnimating) {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(opacity: _fade, child: widget.child);
}
