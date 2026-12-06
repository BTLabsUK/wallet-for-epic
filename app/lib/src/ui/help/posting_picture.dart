// SPDX-License-Identifier: Apache-2.0
/// The picture of how a payment reaches the network, for the "Post payments" setting: a switch
/// between the two ways, a small network that shows the payment leaving the wallet, and the
/// text of the way shown. "Quietly first" passes the payment from node to node and then one node
/// announces it to every node; "At once" has the wallet's node announce it right away.
///
/// Shared by the phone (the help sheet of the setting's picker) and the desktop (the dialog
/// behind the row's ⓘ), and by the Help topic on both. It explains only: its switch picks the
/// way the picture shows, never the setting.
///
/// It plays two loops when it comes on screen and stops on the finished frame; it pauses off
/// screen and while the app is in the background. With reduced motion, or with
/// [postingPictureMoves] off (widget tests), it shows that finished frame still.
library;

import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../desktop/theme/tokens.dart' show DeskColors, DeskThemeOf, DeskUnits;
import '../../l10n.dart';
import '../../models.dart' show PostWay;
import '../motion_switches.dart';
import '../theme/tokens.dart';

/// The picture's root, for tests and renders.
const Key postingPictureKey = ValueKey('posting-picture');

/// A way's button in the switch above the picture: `posting-seg-<name>`.
Key postingPictureSegmentKey(PostWay way) => ValueKey('posting-seg-${way.name}');

/// The pause and play button in the caption bar.
const Key postingPicturePauseKey = ValueKey('posting-pause');

/// The colours the host passes: the phone's tokens or the desktop's.
class PostingPalette {
  const PostingPalette({
    required this.ground,
    required this.line,
    required this.lineStrong,
    required this.text,
    required this.dim,
    required this.info,
    required this.infoSoft,
    required this.selected,
    required this.selectedLine,
  });

  /// The phone: the sheet's surface as ground.
  factory PostingPalette.phone(WalletTokens t) => PostingPalette(
    ground: t.surface,
    line: t.line,
    lineStrong: t.lineStrong,
    text: t.text,
    dim: t.dim,
    info: t.info,
    infoSoft: t.infoSoft,
    selected: t.selected,
    selectedLine: t.selectedLine,
  );

  /// The desktop: a panel's surface as ground; the raised segment of `ESegmented` as selected.
  factory PostingPalette.desk(DeskColors c) => PostingPalette(
    ground: c.s1,
    line: c.line,
    lineStrong: c.lineStrong,
    text: c.text,
    dim: c.dim,
    info: c.info,
    infoSoft: c.infoSoft,
    selected: c.s4,
    selectedLine: c.lineStrong,
  );

  /// The palette of the app [context] is in.
  factory PostingPalette.of(BuildContext context) {
    final desk = Theme.of(context).extension<DeskColors>();
    return desk != null ? PostingPalette.desk(desk) : PostingPalette.phone(context.tokens);
  }

  final Color ground, line, lineStrong, text, dim, info, infoSoft, selected, selectedLine;
}

/// The strings: the tree's, else English (a desktop dialog in a test may carry none).
AppLocalizations _strings(BuildContext context) => Localizations.of<AppLocalizations>(context, AppLocalizations) ?? englishStrings;

// ---------------------------------------------------------------------------------------------
// Geometry, in drawing units (320 × 180)

const Size _vb = Size(320, 180);
const Offset _wallet = Offset(24, 90);

/// N0 (the wallet's node) to N8.
const List<Offset> _nodes = [
  Offset(66, 90),
  Offset(108, 52),
  Offset(154, 80),
  Offset(118, 132),
  Offset(196, 36),
  Offset(212, 114),
  Offset(252, 64),
  Offset(254, 150),
  Offset(298, 106),
];

/// The links between nodes; the wallet's own link to N0 is drawn apart.
const List<(int, int)> _links = [
  (0, 1), (0, 3), (1, 2), (1, 4), (2, 3), (2, 4), (2, 5), (3, 7), (4, 6), (5, 6), (5, 7), (6, 8), (7, 8),
];

const double _nodeR = 7;

/// One ring of the announcement starts this long after the one before.
const int _ringStep = 500;

/// An announced link grows over this; a node turns filled this far into its ring.
const int _grow = 350;

/// The announcing node's ring fades in, and an announced node pops, over this.
const int _pop = 240;

/// One link of the announcement: [ring] it is drawn in, and the node it grows from ([from];
/// null: from both ends to its middle).
typedef _Spread = ({int link, int ring, int? from});

/// A way's run: the nodes the payment stops at after the wallet, the hops (from, to) in ms,
/// when the last stop announces it, when the hold ends and how long a loop is.
class _Plan {
  _Plan({required this.path, required this.hops, required this.announce, required this.holdEnd, required this.loop}) {
    // Links from the announcing node, over every link (quiet ones count for the distance).
    final d = List<int?>.filled(_nodes.length, null);
    d[path.last] = 0;
    final queue = [path.last];
    while (queue.isNotEmpty) {
      final n = queue.removeAt(0);
      for (final (a, b) in _links) {
        final other = a == n ? b : (b == n ? a : null);
        if (other != null && d[other] == null) {
          d[other] = d[n]! + 1;
          queue.add(other);
        }
      }
    }
    dist = [for (final x in d) x!];
    final quiet = {for (var i = 0; i + 1 < path.length; i++) _linkOf(path[i], path[i + 1])};
    quietLinks = [for (var i = 0; i + 1 < path.length; i++) _linkOf(path[i], path[i + 1])];
    spread = [
      for (var i = 0; i < _links.length; i++)
        if (!quiet.contains(i))
          () {
            final (a, b) = _links[i];
            if (dist[a] == dist[b]) return (link: i, ring: dist[a] + 1, from: null);
            return (link: i, ring: math.max(dist[a], dist[b]), from: dist[a] < dist[b] ? a : b);
          }(),
    ];
    final rings = spread.fold(1, (m, s) => math.max(m, s.ring));
    // The finished frame: every ring drawn and every node popped, inside the hold.
    still = math.min(announce + (rings - 1) * _ringStep + _grow + _pop + 10, holdEnd);
  }

  final List<int> path;
  final List<(int, int)> hops;
  final int announce, holdEnd, loop;
  late final List<int> dist;
  late final List<int> quietLinks;
  late final List<_Spread> spread;

  /// The loop time of the finished frame, where the second loop stops.
  late final int still;

  int get announcer => path.last;

  static int _linkOf(int a, int b) => _links.indexWhere((l) => (l.$1 == a && l.$2 == b) || (l.$1 == b && l.$2 == a));

  static final stem = _Plan(
    path: const [0, 1, 2, 5],
    hops: const [(400, 900), (1200, 1800), (2100, 2700), (3000, 3600)],
    announce: 4000,
    holdEnd: 7500,
    loop: 7800,
  );

  static final fluff = _Plan(path: const [0], hops: const [(400, 900)], announce: 1100, holdEnd: 5100, loop: 5400);

  static _Plan of(PostWay way) => way == PostWay.stem ? stem : fluff;
}

// ---------------------------------------------------------------------------------------------
// The widget

/// The picture, at [initial] (the setting's current way). [palette] defaults to the app's.
class PostingPicture extends StatefulWidget {
  const PostingPicture({super.key = postingPictureKey, this.initial = PostWay.stem, this.palette});

  final PostWay initial;
  final PostingPalette? palette;

  @override
  State<PostingPicture> createState() => _PostingPictureState();
}

class _PostingPictureState extends State<PostingPicture> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late PostWay _way = widget.initial;

  /// Milliseconds of the current run: two loops, the second ending on the finished frame.
  final ValueNotifier<double> _clock = ValueNotifier(0);
  double _clockBase = 0;
  late final Ticker _ticker = createTicker(_tick);

  bool _visible = true;
  bool _paused = false;
  bool _foreground = true;
  double _lastVisibilityCheck = 0;
  final List<ScrollPosition> _scrolls = [];

  /// Whether the caption shows the announcement (Quietly first, from the announcement on).
  bool _spreading = false;

  _Plan get _plan => _Plan.of(_way);

  /// The end of a run: one loop and the second up to its finished frame.
  double get _runEnd => (_plan.loop + _plan.still).toDouble();

  bool get _done => _clock.value >= _runEnd;

  bool get _still => !postingPictureMoves || (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  /// The loop time the drawing shows.
  double get _time {
    if (_still) return _plan.still.toDouble();
    final c = math.min(_clock.value, _runEnd);
    return c < _plan.loop ? c : c - _plan.loop;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisible());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _watchScrolls();
    _syncTicker();
  }

  @override
  void didUpdateWidget(PostingPicture old) {
    super.didUpdateWidget(old);
    if (old.initial != widget.initial) _show(widget.initial);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final s in _scrolls) {
      s.removeListener(_checkVisible);
    }
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Inactive is a desktop window without the focus, still on screen: it keeps running.
    _foreground = state == AppLifecycleState.resumed || state == AppLifecycleState.inactive;
    _syncTicker();
  }

  void _watchScrolls() {
    for (final s in _scrolls) {
      s.removeListener(_checkVisible);
    }
    _scrolls.clear();
    var ctx = context;
    for (var depth = 0; depth < 6; depth++) {
      final scrollable = Scrollable.maybeOf(ctx);
      if (scrollable == null) break;
      _scrolls.add(scrollable.position..addListener(_checkVisible));
      ctx = scrollable.context;
    }
  }

  /// Whether any of the picture is inside every scroll view around it and the window.
  void _checkVisible() {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    var shown = rect.overlaps(Offset.zero & MediaQuery.sizeOf(context));
    for (final s in _scrolls) {
      final vp = s.context.notificationContext?.findRenderObject();
      if (vp is RenderBox && vp.hasSize && vp.attached) {
        shown = shown && rect.overlaps(vp.localToGlobal(Offset.zero) & vp.size);
      }
    }
    if (shown != _visible) {
      _visible = shown;
      _syncTicker();
    }
  }

  void _syncTicker() {
    if (!mounted) return;
    final run = !_still && !_paused && !_done && _visible && _foreground;
    if (run && !_ticker.isActive) {
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
      _clockBase = _clock.value;
    }
  }

  void _tick(Duration elapsed) {
    _clock.value = math.min(_clockBase + elapsed.inMicroseconds / 1000, _runEnd);
    final spreading = _time >= _plan.announce;
    if (spreading != _spreading) setState(() => _spreading = spreading);
    if (_done) {
      // The finished frame stays; the button turns to play.
      setState(() {});
      _syncTicker();
      return;
    }
    if (_clock.value - _lastVisibilityCheck > 500) {
      _lastVisibilityCheck = _clock.value;
      _checkVisible();
    }
  }

  /// Plays two loops from the start.
  void _restart() {
    if (_ticker.isActive) _ticker.stop();
    _clock.value = 0;
    _clockBase = 0;
    _lastVisibilityCheck = 0;
    _paused = false;
    _spreading = false;
    _syncTicker();
  }

  void _show(PostWay way) {
    if (way == _way) return;
    setState(() => _way = way);
    _restart();
  }

  void _pauseOrPlay() {
    setState(() {
      if (_done) {
        _restart();
      } else {
        _paused = !_paused;
      }
    });
    _syncTicker();
  }

  @override
  Widget build(BuildContext context) {
    final l = _strings(context);
    final pal = widget.palette ?? PostingPalette.of(context);
    final desk = Theme.of(context).extension<DeskColors>() != null;
    double u(double v) => desk ? v.u : v;
    final still = _still;
    final stem = _way == PostWay.stem;
    final caption = switch ((stem, still)) {
      (true, true) => l.postWayPicStemStill,
      (true, false) => _spreading ? l.postWayPicStemSpread : l.postWayPicStemHops,
      (false, _) => l.postWayPicFluffSpread,
    };
    final base = DefaultTextStyle.of(context).style;
    final body = desk ? context.ts.body : base.copyWith(fontSize: 15, height: 1.4);
    final running = !still && !_paused && !_done;

    Widget wayText(PostWay way) => Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '${way == PostWay.stem ? l.postWayStem : l.postWayFluff}. ', style: TextStyle(color: pal.text, fontWeight: FontWeight.w600)),
          TextSpan(text: way == PostWay.stem ? l.postWayStemText : l.postWayFluffText),
        ],
      ),
      style: body.copyWith(color: pal.dim),
    );

    final picture = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _WaySwitch(
          selected: _way,
          pal: pal,
          height: desk ? 40.u : 44,
          radius: u(10),
          style: body.copyWith(fontSize: u(14), fontWeight: FontWeight.w500, height: 1.2),
          label: l.postWayPicShow,
          name: (w) => w == PostWay.stem ? l.postWayStem : l.postWayFluff,
          onSelect: _show,
        ),
        SizedBox(height: u(12)),
        DecoratedBox(
          decoration: BoxDecoration(
            color: pal.ground,
            borderRadius: BorderRadius.circular(u(12)),
            border: Border.all(color: pal.line),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(u(12) - 1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  image: true,
                  label: stem ? l.postWayPicStemA11y : l.postWayPicFluffA11y,
                  excludeSemantics: true,
                  child: AspectRatio(
                    aspectRatio: _vb.width / _vb.height,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _PostingPainter(
                          plan: _plan,
                          time: () => _time,
                          pal: pal,
                          label: l.postWayPicWallet,
                          labelStyle: base.copyWith(fontSize: 10, color: pal.dim, height: 1.2),
                          textDirection: Directionality.of(context),
                          repaint: _clock,
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  constraints: BoxConstraints(minHeight: u(44)),
                  decoration: BoxDecoration(border: Border(top: BorderSide(color: pal.line))),
                  padding: EdgeInsetsDirectional.only(start: u(14)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: u(6)),
                          child: Text(caption, style: base.copyWith(fontSize: u(13), height: 1.3, color: pal.dim)),
                        ),
                      ),
                      if (!still)
                        SizedBox.square(
                          dimension: u(44),
                          child: IconButton(
                            key: postingPicturePauseKey,
                            onPressed: _pauseOrPlay,
                            tooltip: running ? l.fileHelpPause : l.fileHelpPlay,
                            padding: EdgeInsets.zero,
                            iconSize: u(18),
                            color: pal.dim,
                            hoverColor: pal.line,
                            focusColor: pal.lineStrong,
                            style: IconButton.styleFrom(minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                            icon: Icon(running ? Icons.pause : Icons.play_arrow),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: u(14)),
        // The longer text holds the height, so the sheet does not jump when the switch moves.
        Stack(
          children: [
            for (final w in PostWay.values)
              if (w == _way)
                wayText(w)
              else
                ExcludeSemantics(child: Visibility.maintain(visible: false, child: wayText(w))),
          ],
        ),
      ],
    );
    if (!desk) return picture;
    return Center(
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: 520.u), child: picture),
    );
  }
}

// ---------------------------------------------------------------------------------------------
// The switch above the picture

class _MoveIntent extends Intent {
  const _MoveIntent(this.by);
  final int by;
}

/// Two equal segments: which way the picture shows. Arrow keys move between them.
class _WaySwitch extends StatefulWidget {
  const _WaySwitch({
    required this.selected,
    required this.pal,
    required this.height,
    required this.radius,
    required this.style,
    required this.label,
    required this.name,
    required this.onSelect,
  });

  final PostWay selected;
  final PostingPalette pal;
  final double height, radius;
  final TextStyle style;
  final String label;
  final String Function(PostWay) name;
  final ValueChanged<PostWay> onSelect;

  @override
  State<_WaySwitch> createState() => _WaySwitchState();
}

class _WaySwitchState extends State<_WaySwitch> {
  final Map<PostWay, FocusNode> _nodes = {};
  PostWay? _focused;

  FocusNode _node(PostWay w) => _nodes.putIfAbsent(w, () => FocusNode(debugLabel: 'posting ${w.name}'));

  @override
  void dispose() {
    for (final n in _nodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  void _go(PostWay w) {
    _node(w).requestFocus();
    widget.onSelect(w);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final pal = w.pal;
    const ways = PostWay.values;
    Widget seg(PostWay way) {
      final selected = way == w.selected;
      final focused = _focused == way;
      return Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        label: w.name(way),
        excludeSemantics: true,
        onTap: () => _go(way),
        child: FocusableActionDetector(
          focusNode: _node(way)..skipTraversal = !selected,
          mouseCursor: SystemMouseCursors.click,
          onShowFocusHighlight: (v) => setState(() => _focused = v ? way : (_focused == way ? null : _focused)),
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.arrowRight): _MoveIntent(1),
            SingleActivator(LogicalKeyboardKey.arrowDown): _MoveIntent(1),
            SingleActivator(LogicalKeyboardKey.arrowLeft): _MoveIntent(-1),
            SingleActivator(LogicalKeyboardKey.arrowUp): _MoveIntent(-1),
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _go(way)),
            _MoveIntent: CallbackAction<_MoveIntent>(
              onInvoke: (i) => _go(ways[((ways.indexOf(way) + i.by) % ways.length + ways.length) % ways.length]),
            ),
          },
          child: GestureDetector(
            key: postingPictureSegmentKey(way),
            behavior: HitTestBehavior.opaque,
            onTap: () => _go(way),
            child: Container(
              constraints: BoxConstraints(minHeight: w.height - 8),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? pal.selected : null,
                borderRadius: BorderRadius.circular(w.radius - 3),
                // The selected segment's outline; the keyboard's focus ring in blue.
                border: Border.all(
                  color: focused ? pal.info : (selected ? pal.selectedLine : const Color(0x00000000)),
                  width: focused ? 1.5 : 1,
                ),
              ),
              child: Text(
                w.name(way),
                maxLines: 2,
                textAlign: TextAlign.center,
                style: w.style.copyWith(color: selected ? pal.text : pal.dim),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      role: SemanticsRole.radioGroup,
      label: w.label,
      container: true,
      explicitChildNodes: true,
      child: Container(
        constraints: BoxConstraints(minHeight: w.height),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(w.radius),
          border: Border.all(color: pal.line),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: seg(ways[0])),
              const SizedBox(width: 2),
              Expanded(child: seg(ways[1])),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------
// The drawing

double _clamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

class _PostingPainter extends CustomPainter {
  _PostingPainter({
    required this.plan,
    required this.time,
    required this.pal,
    required this.label,
    required this.labelStyle,
    required this.textDirection,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final _Plan plan;
  final double Function() time;
  final PostingPalette pal;
  final String label;
  final TextStyle labelStyle;
  final TextDirection textDirection;

  /// The stop [i] of the path: 0 the wallet, then the nodes.
  Offset _stop(int i) => i == 0 ? _wallet : _nodes[plan.path[i - 1]];

  @override
  void paint(Canvas canvas, Size size) {
    final t = time();
    final k = size.width / _vb.width;
    canvas.save();
    canvas.scale(k);

    // Everything fades back to rest at the end of a loop.
    final fade = t <= plan.holdEnd ? 1.0 : 1 - _clamp01((t - plan.holdEnd) / (plan.loop - plan.holdEnd));
    Color live(Color c, [double a = 1]) => c.withValues(alpha: c.a * a * fade);

    // Hop progress, eased.
    double hop(int i) {
      final (a, b) = plan.hops[i];
      return Curves.easeInOut.transform(_clamp01((t - a) / (b - a)));
    }
    final hopsDone = plan.hops.where((h) => t >= h.$2).length;
    final announced = t >= plan.announce;

    final rest = Paint()
      ..color = pal.lineStrong
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Links at rest.
    canvas.drawLine(_wallet, _nodes[0], rest);
    for (final (a, b) in _links) {
      canvas.drawLine(_nodes[a], _nodes[b], rest);
    }

    // Quiet links: a band with a dashed line, growing from the sending end.
    final band = Paint()
      ..color = live(pal.infoSoft)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final dash = Paint()
      ..color = live(pal.info)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < plan.hops.length; i++) {
      final p = hop(i);
      if (p <= 0 || fade <= 0) continue;
      final a = _stop(i), b = _stop(i + 1);
      final end = Offset.lerp(a, b, p)!;
      canvas.drawLine(a, end, band);
      _dashed(canvas, a, end, dash);
    }

    // Announced links: solid, growing from the nearer end (or from both ends to the middle).
    final solid = Paint()
      ..color = live(pal.info)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    if (announced && fade > 0) {
      for (final s in plan.spread) {
        final start = plan.announce + (s.ring - 1) * _ringStep;
        final p = Curves.easeOut.transform(_clamp01((t - start) / _grow));
        if (p <= 0) continue;
        final (a, b) = _links[s.link];
        final pa = _nodes[a], pb = _nodes[b];
        if (s.from == null) {
          final mid = Offset.lerp(pa, pb, 0.5)!;
          canvas.drawLine(pa, Offset.lerp(pa, mid, p)!, solid);
          canvas.drawLine(pb, Offset.lerp(pb, mid, p)!, solid);
        } else {
          final from = s.from == a ? pa : pb, to = s.from == a ? pb : pa;
          canvas.drawLine(from, Offset.lerp(from, to, p)!, solid);
        }
      }
    }

    // Which stop holds the payment at rest: the one the last hop reached, until the announcement.
    final moving = !announced && hopsDone < plan.hops.length && t >= plan.hops[hopsDone].$1;
    final holding = announced || moving ? null : hopsDone;

    // The wallet.
    final walletRect = RRect.fromRectAndRadius(Rect.fromCenter(center: _wallet, width: 18, height: 18), const Radius.circular(5));
    canvas.drawRRect(walletRect, Paint()..color = pal.ground);
    canvas.drawRRect(
      walletRect,
      Paint()
        ..color = pal.dim
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
    if (holding == 0) canvas.drawCircle(_wallet, 3, Paint()..color = live(pal.info));
    final tp = TextPainter(text: TextSpan(text: label, style: labelStyle), textDirection: textDirection, maxLines: 1)..layout();
    tp.paint(canvas, Offset(math.max(2.0, _wallet.dx - tp.width / 2), 115 - tp.height / 2));
    tp.dispose();

    // The nodes.
    for (var n = 0; n < _nodes.length; n++) {
      final c = _nodes[n];
      final stop = plan.path.indexOf(n) + 1; // 0: not on the path
      final reached = stop > 0 && hopsDone >= stop;
      var r = _nodeR;
      var filled = 0.0;
      if (announced) {
        if (n == plan.announcer) {
          filled = 1;
        } else {
          final at = plan.announce + (plan.dist[n] - 1) * _ringStep + _grow;
          if (t >= at) {
            filled = 1;
            r = _nodeR + 2.1 * math.sin(math.pi * _clamp01((t - at) / _pop));
          }
        }
      }
      final fill = Color.lerp(pal.ground, pal.info, filled * fade)!;
      final stroke = filled > 0 || reached ? Color.lerp(pal.lineStrong, pal.info, fade)! : pal.lineStrong;
      canvas.drawCircle(c, r, Paint()..color = fill);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = stroke
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke,
      );
      if (holding != null && holding == stop) canvas.drawCircle(c, 3, Paint()..color = live(pal.info));
    }

    // The announcing node's ring.
    if (announced && fade > 0) {
      final a = _clamp01((t - plan.announce) / _pop);
      canvas.drawCircle(
        _nodes[plan.announcer],
        12,
        Paint()
          ..color = live(pal.info, a)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke,
      );
    }

    // The payment on its way.
    if (moving) {
      final at = Offset.lerp(_stop(hopsDone), _stop(hopsDone + 1), hop(hopsDone))!;
      canvas.drawCircle(at, 8, Paint()..color = pal.infoSoft);
      canvas.drawCircle(at, 4, Paint()..color = pal.info);
    }
    canvas.restore();
  }

  /// A dashed line from [a] to [b], 3 on and 4 off, starting at [a].
  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    final len = (b - a).distance;
    if (len == 0) return;
    final dir = (b - a) / len;
    for (var s = 0.0; s < len; s += 7) {
      canvas.drawLine(a + dir * s, a + dir * math.min(s + 3, len), paint);
    }
  }

  @override
  bool shouldRepaint(_PostingPainter old) =>
      old.plan != plan || old.pal != pal || old.label != label || old.labelStyle != labelStyle || old.textDirection != textDirection;
}
