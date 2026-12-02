// SPDX-License-Identifier: Apache-2.0
/// The desktop's side of the app's one notice engine (`ui/notices.dart`): the desktop look of a
/// notice ([deskNoticeSkin]), the call every desktop screen uses ([showEToast]), the host that
/// draws the passing cards at the window's top right, Home's own place for them
/// ([DeskNoticeLane]) and the status bar's quiet line ([DeskQuietLine]). A notice that stays is
/// drawn by Home's slot, not here.
/// `app/README.md` "Notifications" has the standard.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n.dart' show AppLocalizations;
import '../../ui/notices.dart';
import '../../ui/theme/tokens.dart' show jetBrainsMono;
import '../app/title_bar.dart' show deskModalWatchProvider;
import '../theme/tokens.dart';
import 'keyboard.dart' show deskOpenMenus;
import 'surfaces.dart' show ETone;
import 'tip.dart';

export '../../ui/notices.dart' show NoticeCard, noticeCloseKey, noticeItemsKey, noticeKey, noticeProvider, noticeQuietKey, noticeUnfoldKey;

/// A passing card's width, and the quiet line's widest in the status bar.
double get deskNoticeWidth => 360.u;
double get deskQuietWidth => 320.u;

/// A card's top edge in the window: under the title bar and the page's top bar, where the
/// page's content starts, so a card never covers the bar's buttons.
double get deskToastTop => Ctl.titleBar + Ctl.topbar + Sp.x2;

/// Whether a page shows the passing cards itself, in its own flow (Home's [DeskNoticeLane]):
/// the host then draws none.
final ValueNotifier<bool> deskNoticeLane = ValueNotifier<bool>(false);

/// Home's place for the passing cards: in the page's flow, right under the notices that stay,
/// with their left edge and their width. The page under it moves down while a card passes, so
/// a card covers nothing. It shows them while its top is on screen and its page is in front;
/// scrolled away, pushed out of view, covered or on another page the host shows them at the
/// window's top right.
/// While it is on show the engine knows Home is ([NoticeNotifier.home]).
class DeskNoticeLane extends ConsumerStatefulWidget {
  const DeskNoticeLane({super.key});

  @override
  ConsumerState<DeskNoticeLane> createState() => _DeskNoticeLaneState();
}

class _DeskNoticeLaneState extends ConsumerState<DeskNoticeLane> {
  /// The height a card needs to be seen: one line of words with its padding.
  static double get _room => 48.u;

  /// The one that told last: a page that leaves hands the cards back only when no other took over.
  static _DeskNoticeLaneState? _owner;

  late final NoticeNotifier _notices = ref.read(noticeProvider.notifier);
  ScrollPosition? _position;
  bool _current = true;
  bool _queued = false;
  bool _on = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (!identical(position, _position)) {
      _position?.removeListener(_queue);
      _position = position?..addListener(_queue);
    }
    // Under a pushed page or a dialog the lane is not the place to look.
    _current = ModalRoute.of(context)?.isCurrent ?? true;
    _queue();
  }

  @override
  void dispose() {
    _position?.removeListener(_queue);
    if (identical(_owner, this)) {
      _owner = null;
      final notices = _notices;
      // After this frame: the tree is locked while it is taken down.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_owner != null) return;
        deskNoticeLane.value = false;
        if (notices.alive) notices.home = false;
      });
    }
    super.dispose();
  }

  /// Measures after the frame that lays it out: a scroll or a layout has not placed it yet.
  void _queue() {
    if (_queued) return;
    _queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      _tell();
    });
  }

  void _tell() {
    if (!mounted) return;
    final box = context.findRenderObject();
    var on = false;
    if (_current && box is RenderBox && box.attached && box.hasSize) {
      // On show while a card in it is in the page's view: its top not scrolled away above, and
      // not pushed under the view's bottom by the notices that stay (a short window).
      final view = Scrollable.maybeOf(context)?.context.findRenderObject();
      final inView = view is RenderBox && view.attached && view.hasSize;
      final viewTop = inView ? view.localToGlobal(Offset.zero).dy : 0.0;
      final viewBottom = inView ? viewTop + view.size.height : MediaQuery.sizeOf(context).height;
      final top = box.localToGlobal(Offset.zero).dy;
      on = top >= viewTop - 0.5 && top + _room <= viewBottom + 0.5;
    }
    if (on != _on) setState(() => _on = on);
    // One that is not on show does not speak over the one that is.
    if (!on && _owner != null && !identical(_owner, this)) return;
    _owner = on ? this : null;
    deskNoticeLane.value = on;
    if (_notices.alive) _notices.home = on;
  }

  @override
  Widget build(BuildContext context) {
    final board = ref.watch(noticeProvider);
    final skin = deskNoticeSkin(context);
    return NoticeLaidOut(
      onLayout: _queue,
      child: NoticeStack(
        // In the page a card covers no menu, so it does not step aside for one (the page would
        // jump); a dialog takes the lane off show.
        notices: _on ? board.visible : const <Notice>[],
        // Each card brings the gap to what follows it, and takes it along as it leaves.
        gap: Sp.x4,
        builder: (context, notice, _) => NoticeCard(notice: notice, skin: skin),
      ),
    );
  }
}

/// The desktop's look of a notice: the float surface, the strong hairline, radius 8, the
/// interface scale.
NoticeSkin deskNoticeSkin(BuildContext context) {
  final c = context.dc;
  // The theme's face and its fallbacks (Thai, Chinese), named here: the button sets its own text
  // style and inherits none.
  final face = Theme.of(context).textTheme.bodyMedium;
  final base = context.ts.body.copyWith(fontFamily: face?.fontFamily, fontFamilyFallback: face?.fontFamilyFallback);
  return NoticeSkin(
    surface: c.s4,
    border: c.lineStrong,
    text: c.text,
    dim: c.dim,
    info: c.info,
    ok: c.ok,
    warn: c.warn,
    risk: c.risk,
    title: base.copyWith(fontSize: 14.u, height: 18 / 14, fontWeight: FontWeight.w600, color: c.text),
    detail: base.copyWith(fontSize: 12.5.u, height: 16 / 12.5, fontWeight: FontWeight.w400, color: c.dim),
    button: base.copyWith(fontSize: 13.u, height: 16 / 13, fontWeight: FontWeight.w500, color: c.text),
    mono: const TextStyle(fontFamily: jetBrainsMono, fontFeatures: [FontFeature.tabularFigures(), FontFeature.slashedZero()]),
    radius: Rad.sm,
    scale: 1.u,
    tip: (message, child) => ETip(message, child: child),
  );
}

/// The notice level of a desktop [tone]: [ETone.risk] an error, [ETone.warn] a warning,
/// [ETone.ok] and [ETone.gold] a success, the rest a note.
NoticeLevel deskNoticeLevel(ETone tone) => switch (tone) {
  ETone.ok || ETone.gold => NoticeLevel.success,
  ETone.risk => NoticeLevel.error,
  ETone.warn => NoticeLevel.warning,
  ETone.info || ETone.neutral => NoticeLevel.info,
};

/// Tells the user something happened: [title], and under it [text] when there is more to say.
/// [tone] has no default, so a failure never borrows the success tick: [ETone.risk] for errors,
/// [ETone.warn] for refusals and cautions, [ETone.ok] for done, [ETone.info] for notes.
///
/// Where it shows follows from what it is (`ui/notices.dart`): a plain "done" with nothing to
/// press is a line of the status bar; anything else is a card that passes by itself (at the
/// window's top right; on Home in the page, under the slot); a [persistent] one stays in Home's
/// slot until it is closed, and with [announce] it also passes once as a card when Home is not
/// on show. [action] is the
/// next step (a button that closes the notice first); [secondary] the quieter answer beside it
/// (Not now). [items] fold under the title (a digest's
/// kinds), each a way somewhere. [amount] is the part of [title] that is an amount: it shows in
/// the data face. A notice with a [tag] updates the one with that tag in place.
///
/// Raised while a dialog is open, it shows inside that dialog. An [event] is the wallet's own
/// news (a payment arrived), not an answer to what the user did: it waits behind the dialog.
void showEToast(
  BuildContext context,
  String title, {
  String? text,
  required ETone tone,
  ({String label, VoidCallback run})? action,
  ({String label, VoidCallback run})? secondary,
  List<({String label, VoidCallback run})> items = const [],
  bool persistent = false,
  bool announce = false,
  String? amount,
  String? tag,
  bool event = false,
  VoidCallback? onClose,
  NoticeWords Function(AppLocalizations l)? words,
}) {
  final NoticeNotifier notices;
  try {
    notices = ProviderScope.containerOf(context, listen: false).read(noticeProvider.notifier);
  } on Object {
    // Outside the app (a bare widget in a test): nowhere to show it.
    return;
  }
  ensureDeskNoticeHost(context);
  notices.show(
    text ?? title,
    title: text == null ? null : title,
    level: deskNoticeLevel(tone),
    amount: amount,
    action: action == null ? null : NoticeAction(action.label, action.run),
    secondary: secondary == null ? null : NoticeAction(secondary.label, secondary.run),
    items: [for (final item in items) NoticeAction(item.label, item.run)],
    persistent: persistent,
    announce: announce,
    tag: tag,
    onClose: onClose,
    scope: event ? null : NoticeScope.of(context, notices),
    event: event,
    words: words,
  );
}

final _hostOf = Expando<bool>();

/// Places the host of the passing cards in the root overlay of [context]'s window, once. The
/// shell and [showEToast] call it; nothing happens outside an app (no overlay).
void ensureDeskNoticeHost(BuildContext context) {
  if (!context.mounted) return;
  // A Navigator's own context sits above its overlay: then that navigator's.
  final overlay = Overlay.maybeOf(context, rootOverlay: true) ?? Navigator.maybeOf(context, rootNavigator: true)?.overlay;
  if (overlay == null || _hostOf[overlay] == true) return;
  _hostOf[overlay] = true;
  final entry = OverlayEntry(builder: (_) => const _DeskNoticeHost());
  // Not while a frame is being built (a notice from a build or a layout callback): right after it.
  if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (overlay.mounted) overlay.insert(entry);
    });
  } else {
    overlay.insert(entry);
  }
}

/// The status bars showing the quiet line now. With none (a window without a status bar), the
/// host shows the line itself, as a chip at the window's foot.
class _QuietLines {
  static final List<Object> live = [];
  static final ValueNotifier<int> changed = ValueNotifier(0);

  /// After this frame, never during a build.
  static void change() {
    WidgetsBinding.instance.addPostFrameCallback((_) => changed.value++);
  }
}

/// Where the desktop shows passing cards: the window's top right, under the page's top bar,
/// 360 wide, up to three at once, the higher level first. It sits in the window's root overlay,
/// so a card stays up across pages. Home shows them itself, in the page ([DeskNoticeLane]):
/// the host then draws none. While a dialog, a drawer or a menu is open the cards wait
/// and their clocks stand still; what the user does inside a dialog shows inside it
/// ([NoticeScope]). Esc closes the newest card when nothing else takes the key.
class _DeskNoticeHost extends ConsumerStatefulWidget {
  const _DeskNoticeHost();

  @override
  ConsumerState<_DeskNoticeHost> createState() => _DeskNoticeHostState();
}

class _DeskNoticeHostState extends ConsumerState<_DeskNoticeHost> {
  late final NoticeNotifier _notices = ref.read(noticeProvider.notifier);
  late final ValueNotifier<int> _modals = ref.read(deskModalWatchProvider).open;

  @override
  void initState() {
    super.initState();
    _modals.addListener(_tell);
    deskOpenMenus.addListener(_tell);
    deskNoticeLane.addListener(_relane);
    FocusManager.instance.addLateKeyEventHandler(_onKey);
    if (_notices.alive) _notices.wake();
    WidgetsBinding.instance.addPostFrameCallback((_) => _say());
  }

  @override
  void dispose() {
    _modals.removeListener(_tell);
    deskOpenMenus.removeListener(_tell);
    deskNoticeLane.removeListener(_relane);
    FocusManager.instance.removeLateKeyEventHandler(_onKey);
    // The window is gone: no card shows, so no clock runs.
    if (_notices.alive) _notices.rest();
    super.dispose();
  }

  bool get _covered => _modals.value > 0 || deskOpenMenus.value > 0;

  void _relane() {
    if (mounted) setState(() {});
  }

  /// A dialog or a menu opened or closed. Never while a frame is being built.
  void _tell() {
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _say());
    } else {
      _say();
    }
  }

  void _say() {
    if (!mounted || !_notices.alive) return;
    _notices
      ..slots = 3
      ..block(_covered);
  }

  /// Esc that nothing in the focus tree took: the newest card closes.
  KeyEventResult _onKey(KeyEvent e) {
    if (e is! KeyDownEvent || e.logicalKey != LogicalKeyboardKey.escape) return KeyEventResult.ignored;
    final hw = HardwareKeyboard.instance;
    if (hw.isShiftPressed || hw.isControlPressed || hw.isMetaPressed || hw.isAltPressed) return KeyEventResult.ignored;
    if (!mounted || !_notices.alive || _covered) return KeyEventResult.ignored;
    return _notices.closeNewest() ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final board = ref.watch(noticeProvider);
    _notices.accessibleNavigation = MediaQuery.accessibleNavigationOf(context);
    final skin = deskNoticeSkin(context);
    final shown = board.blocked || deskNoticeLane.value ? const <Notice>[] : board.visible;
    return Stack(
      children: [
        Positioned(
          top: deskToastTop,
          left: Sp.x4,
          right: Sp.x4,
          child: Align(
            alignment: AlignmentDirectional.topEnd,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: deskNoticeWidth),
              child: Material(
                type: MaterialType.transparency,
                child: NoticeStack(
                  notices: shown,
                  builder: (context, notice, _) => NoticeCard(notice: notice, skin: skin),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: Sp.x4,
          right: Sp.x4,
          bottom: Sp.x4,
          child: IgnorePointer(
            child: ListenableBuilder(
              listenable: _QuietLines.changed,
              builder: (context, _) => Material(
                type: MaterialType.transparency,
                child: Center(
                  child: NoticeStack(
                    notices: [if (_QuietLines.live.isEmpty) ?board.quiet],
                    overlap: true,
                    travel: -noticeQuietTravel,
                    alignment: Alignment.bottomCenter,
                    builder: (context, notice, _) => NoticeQuietLine(notice: notice, skin: skin),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The status bar's quiet line: the latest plain confirmation ("Saved"), a tick and its words,
/// at the bar's right before the price and the mode. It fades in and out, takes no room while
/// there is nothing to say, and takes no presses.
class DeskQuietLine extends ConsumerStatefulWidget {
  const DeskQuietLine({super.key});

  @override
  ConsumerState<DeskQuietLine> createState() => _DeskQuietLineState();
}

class _DeskQuietLineState extends ConsumerState<DeskQuietLine> {
  @override
  void initState() {
    super.initState();
    _QuietLines.live.add(this);
    _QuietLines.change();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ensureDeskNoticeHost(context);
    });
  }

  @override
  void dispose() {
    _QuietLines.live.remove(this);
    _QuietLines.change();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quiet = ref.watch(noticeProvider.select((b) => b.quiet));
    final skin = deskNoticeSkin(context);
    return IgnorePointer(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: deskQuietWidth),
        child: Center(
          widthFactor: 1,
          child: NoticeStack(
            notices: [?quiet],
            overlap: true,
            travel: 0,
            alignment: AlignmentDirectional.centerEnd,
            builder: (context, notice, _) => Padding(
              padding: EdgeInsets.symmetric(horizontal: Sp.x3p5),
              child: NoticeQuietLine(notice: notice, skin: skin, chip: false, size: 11.5.u, glyph: 13.u),
            ),
          ),
        ),
      ),
    );
  }
}
