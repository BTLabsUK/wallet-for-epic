// SPDX-License-Identifier: Apache-2.0
/// The app's one way to tell the user something happened, on the phone and the desktop: one
/// engine ([noticeProvider]) and three places. A plain confirmation is a quiet line
/// ([NoticeQuietLine]); an event is a card that passes ([NoticeCard]: on the phone in the
/// screen's own layout, under its header, where it takes its room ([NoticeLane]); on the desktop
/// at the window's top right); a notice that stays until closed is a card in Home's slot.
/// `app/README.md` "Notifications" has the standard.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n.dart';
import '../wallet/wallet_notice.dart' show NoticeTone;
import '../desktop/theme/tokens.dart' show Motion;
import '../desktop/widgets/motion.dart' show ExpandFade;
import 'notice_layout.dart';
import 'kit/kit_icons.dart';
import 'kit/kit_tokens.dart';
import 'theme/tokens.dart';
import 'tip.dart';

export 'notice_layout.dart' show NoticeLayout, RenderNoticeLayout;

/// The app's strings for a notice. The desktop's host may sit outside the app's localizations
/// (its tests pump a bare `MaterialApp`): English then, as the desktop's own `context.l10n`.
AppLocalizations _strings(BuildContext context) =>
    Localizations.of<AppLocalizations>(context, AppLocalizations) ?? englishStrings;

/// How much a notice matters. Each has its own icon and token colour.
enum NoticeLevel {
  info,
  success,
  warning,
  error;

  /// Which notice goes first: the higher rank shows before the lower. Info and success both
  /// only tell, so they share the lowest.
  int get rank => switch (this) {
    info || success => 0,
    warning => 1,
    error => 2,
  };
}

/// The level for a wallet notice's [tone] (wallet_notice.dart decides the tone).
NoticeLevel noticeLevelOf(NoticeTone tone) => switch (tone) {
  NoticeTone.neutral => NoticeLevel.info,
  NoticeTone.warning => NoticeLevel.warning,
  NoticeTone.success => NoticeLevel.success,
};

/// The least a notice with an action shows, in seconds.
const int noticeActionSeconds = 5;

/// The least a notice that moves from a closed dialog to the screen still shows there.
const Duration noticeMovedLeast = Duration(seconds: 2);

/// How long a notice of [level] shows: success 3 s, info 4 s, warning 6 s, error 8 s; at least
/// 5 s with an action ([noticeActionSeconds]); twice as long for a screen reader or switch
/// access ([accessible], `MediaQuery.accessibleNavigation`).
Duration noticeDuration(
  NoticeLevel level, {
  bool action = false,
  bool accessible = false,
}) {
  var seconds = switch (level) {
    NoticeLevel.success => 3,
    NoticeLevel.info => 4,
    NoticeLevel.warning => 6,
    NoticeLevel.error => 8,
  };
  if (action && seconds < noticeActionSeconds) seconds = noticeActionSeconds;
  if (accessible) seconds *= 2;
  return Duration(seconds: seconds);
}

/// Cards waiting behind the ones on show; over that the oldest of the lowest level is dropped.
const int maxQueuedNotices = 3;

/// News that stays ([Notice.announce]: payments that arrived) at once; over that the oldest
/// leaves. The payments themselves are in the list.
const int maxStayingNews = 3;

/// The key of a notice card on show, for tests.
const Key noticeKey = ValueKey('notice');

/// The key of the quiet line, for tests.
const Key noticeQuietKey = ValueKey('notice-quiet');

/// Where a notice shows.
enum NoticeTier {
  /// A plain confirmation: one quiet line, the latest only, no close button.
  quiet,

  /// An event: a card that passes after its level's time.
  card,

  /// A notice that stays until closed: a card in Home's slot.
  slot,
}

/// A button on a notice. Pressing it also closes the notice.
/// A notice's words in the app's language now: the card asks for them as it draws, so a notice
/// on screen follows a language switch. Null fields keep the notice's own.
typedef NoticeWords = ({String text, String? title, String? action, String? secondary});

class NoticeAction {
  const NoticeAction(this.label, this.onPressed);

  final String label;
  final VoidCallback onPressed;
}

@immutable
class Notice {
  const Notice(
    this.id,
    this.text, {
    required this.level,
    this.title,
    this.amount,
    this.action,
    this.secondary,
    this.link,
    this.persistent = false,
    this.progress,
    this.progressLabel,
    this.tag,
    this.onClose,
    this.items = const [],
    this.icon,
    this.scope,
    this.announce = false,
    this.passing = false,
    this.words,
  });

  /// The words in the app's language, read as the card draws (a notice that stays across a
  /// language switch, as the tour offer). Null: [text], [title] and the labels as given.
  final NoticeWords Function(AppLocalizations l)? words;

  /// Distinct per notice, so a card animates when another one takes its place.
  final int id;
  final String text;
  final NoticeLevel level;

  /// A few bold words above [text], which then reads as the quieter detail.
  final String? title;

  /// The amount inside the first line ("12.5 EPIC"), set in the data face and, on a success,
  /// in its colour. Left out, the line is plain.
  final String? amount;
  final NoticeAction? action;

  /// A second, quieter button before [action] ("Not now").
  final NoticeAction? secondary;

  /// A link at the end of the words ("View address"), in place of a button: the card keeps to
  /// its words' lines. Pressing it also closes the notice.
  final NoticeAction? link;

  /// Stays until closed, in Home's slot ([NoticeTier.slot]), instead of passing.
  final bool persistent;

  /// Work in progress inside the card, from 0 to 1, with its screen-reader label. The card
  /// stays while it has one.
  final double? progress;
  final String? progressLabel;

  /// Notices with the same tag are one subject (the update), so a newer one updates it in
  /// place, wherever it is, instead of stacking.
  final String? tag;

  /// Runs when the user closes the notice (its close button, Esc or a swipe), not when it
  /// times out or its action is pressed.
  final VoidCallback? onClose;

  /// What [text] counts, one line each ("2 invoices", "1 invoice paid"): folded under the text,
  /// the chevron unfolds them, each a way to its own place. A digest.
  final List<NoticeAction> items;

  /// A drawn mark of the notice's own in place of its level's.
  final IconData? icon;

  /// The dialog the notice was raised in: it shows inside that dialog ([NoticeScope]).
  final Object? scope;

  /// For one that stays ([persistent]): raised while Home is not on show, it also passes once
  /// as a card where the user is, then waits in Home's slot (an arriving payment).
  final bool announce;

  /// The card that passes for a notice that stays ([announce]): the same notice, with its id.
  /// Closing it or pressing its action closes the notice; timing out leaves it in Home's slot.
  final bool passing;

  /// A plain confirmation is a success in one line with nothing to press.
  NoticeTier get tier {
    if (passing) return NoticeTier.card;
    if (persistent) return NoticeTier.slot;
    final plain = level == NoticeLevel.success &&
        title == null &&
        action == null &&
        secondary == null &&
        link == null &&
        items.isEmpty &&
        progress == null;
    return plain ? NoticeTier.quiet : NoticeTier.card;
  }

  /// Has a close button: every notice but a plain confirmation.
  bool get closable => tier != NoticeTier.quiet;

  bool get hasAction => action != null || secondary != null || link != null || items.isNotEmpty;

  /// The same level and words: the same notice said again.
  bool sameWords(Notice other) => level == other.level && text == other.text && title == other.title;

  Notice _unscoped() => Notice(
    id,
    text,
    level: level,
    title: title,
    amount: amount,
    action: action,
    secondary: secondary,
    link: link,
    persistent: persistent,
    progress: progress,
    progressLabel: progressLabel,
    tag: tag,
    onClose: onClose,
    items: items,
    icon: icon,
    announce: announce,
    words: words,
  );

  /// The card that passes for this notice, which stays.
  Notice _passing() => Notice(
    id,
    text,
    level: level,
    title: title,
    amount: amount,
    action: action,
    secondary: secondary,
    link: link,
    persistent: persistent,
    tag: tag,
    onClose: onClose,
    items: items,
    icon: icon,
    announce: announce,
    passing: true,
    words: words,
  );
}

/// Every notice up now, by place.
@immutable
class NoticeBoard {
  const NoticeBoard({
    this.cards = const [],
    this.quiet,
    this.staying = const [],
    this.scoped = const [],
    this.latest,
    this.shown = 1,
    this.blocked = false,
  });

  static const NoticeBoard empty = NoticeBoard();

  /// The passing cards in the order they show: the higher level first, the older first within
  /// a level. The first [shown] are on show, the rest wait.
  final List<Notice> cards;

  /// The quiet line's confirmation: the latest only.
  final Notice? quiet;

  /// The notices that stay until closed (Home's slot), the oldest first.
  final List<Notice> staying;

  /// The notices raised inside a dialog, shown in it ([NoticeScope]).
  final List<Notice> scoped;

  /// The notice raised or updated last that is still up; without it, the one in front.
  final Notice? latest;

  /// How many cards the host shows at once: one on the phone, three on the desktop.
  final int shown;

  /// A dialog, a sheet or a menu is open: the cards wait and their clocks stand still.
  final bool blocked;

  bool get isEmpty => cards.isEmpty && quiet == null && staying.isEmpty && scoped.isEmpty;
  bool get isNotEmpty => !isEmpty;

  /// The cards on show.
  List<Notice> get visible => cards.length <= shown ? cards : cards.sublist(0, shown);

  /// How many cards wait behind the ones on show.
  int get waiting => cards.length - visible.length;

  /// Every notice up now, wherever it shows. One that stays and also passes as a card
  /// ([Notice.passing]) is here twice, the card first.
  Iterable<Notice> get all sync* {
    yield* cards;
    if (quiet != null) yield quiet!;
    yield* staying;
    yield* scoped;
  }

  /// The notice of [tag], wherever it shows.
  Notice? tagged(String tag) {
    for (final n in all) {
      if (n.tag == tag) return n;
    }
    return null;
  }

  /// The notice shown inside the dialog of [scope].
  Notice? scopedTo(Object scope) {
    for (final n in scoped) {
      if (identical(n.scope, scope)) return n;
    }
    return null;
  }
}

/// The notices that stay, in the order Home's slot shows them on both platforms: the higher
/// level first, then the older first.
List<Notice> slotNotices(NoticeBoard board) => [...board.staying]
  ..sort((a, b) => a.level.rank != b.level.rank ? b.level.rank.compareTo(a.level.rank) : a.id.compareTo(b.id));

/// The sentence of the notice of an incoming payment, on both platforms: on the way, or received
/// once it is confirmed ([arrived]). [amount] and [from] are null when hidden or unknown.
String arrivalNotice(AppLocalizations l, {String? amount, String? from, required bool arrived}) => switch ((amount, from)) {
  (null, null) => arrived ? l.homeNoticeArrived : l.homeNoticeReceived,
  (null, final from?) => arrived ? l.homeNoticeArrivedFrom(from) : l.homeNoticeReceivedFrom(from),
  (final a?, null) => arrived ? l.homeNoticeArrivedAmount(a) : l.homeNoticeReceivedAmount(a),
  (final a?, final from?) => arrived ? l.homeNoticeArrivedAmountFrom(a, from) : l.homeNoticeReceivedAmountFrom(a, from),
};

/// The tag of the notice of a payment on its way in ("A payment is on the way."), by the
/// payment's id: its slate id, else the id the list knows it by. It stays in Home's slot until
/// closed, or until the payment is no longer on its way ([NoticeNotifier.dismissArrived]).
/// One raised for a payment confirmed already ([arrived]) says so, and only closing it takes it
/// away.
String arrivalNoticeTag(String payment, {bool arrived = false}) => '${arrived ? 'arrived-' : _arrivalPrefix}$payment';
const String _arrivalPrefix = 'payment-';

final noticeProvider = NotifierProvider<NoticeNotifier, NoticeBoard>(
  NoticeNotifier.new,
);

/// The one engine behind every notice, on the phone and the desktop. [show] files a notice by
/// its [NoticeTier]; the hosts draw the board ([NoticeDock], [NoticeQuietDock], the desktop's
/// host, Home's slot) and say how many cards show at once ([slots]) and when a dialog or a menu
/// is open ([block]).
class NoticeNotifier extends Notifier<NoticeBoard> {
  static const Duration _tick = Duration(milliseconds: 100);
  static const Object _anyone = Object();

  int _nextId = 0;
  final List<Notice> _cards = [];
  final List<Notice> _staying = [];
  final List<Notice> _scoped = [];
  Notice? _quiet;
  int? _latest;

  /// The time left of each notice with a running clock: the cards on show, the quiet line and
  /// the ones inside a dialog.
  final Map<int, Duration> _left = {};
  final Set<Object> _holds = {};

  /// The dialogs and sheets open now that show their own notices ([NoticeScope]), the newest last.
  final List<Object> _scopes = [];

  /// Whether each of them still takes notices: not once it is closing.
  final Map<Object, bool Function()> _open = Map.identity();
  bool _blocked = false;
  bool _home = false;
  int _slots = 1;
  int _hosts = 0;
  Timer? _timer;

  /// A screen reader or switch access is on: notices show twice as long. The hosts set it.
  bool accessibleNavigation = false;

  @override
  NoticeBoard build() {
    _cards.clear();
    _staying.clear();
    _scoped.clear();
    _quiet = null;
    _latest = null;
    _left.clear();
    _holds.clear();
    _scopes.clear();
    _open.clear();
    _home = false;
    _hosts = 0;
    ref.onDispose(() => _timer?.cancel());
    return NoticeBoard.empty;
  }

  /// A host that said [wake] is gone. With the last one (the desktop's window closing) the
  /// clock stops: no card shows. The next host or the next notice starts it again.
  void rest() {
    if (_hosts > 0) _hosts--;
    if (_hosts > 0) return;
    _timer?.cancel();
    _timer = null;
  }

  /// A host shows the notices from now on: their clocks go on.
  void wake() {
    _hosts++;
    if (_left.isNotEmpty) _timer ??= Timer.periodic(_tick, (_) => _onTick());
  }

  /// How many cards show at once; the rest wait their turn. The host in front says it.
  int get slots => _slots;
  set slots(int value) {
    if (value == _slots || value < 1) return;
    _slots = value;
    _publish();
  }

  /// Whether the cards wait (a dialog, a sheet or a menu is open). The host in front says it.
  bool get blocked => _blocked;
  void block(bool value) {
    if (value == _blocked) return;
    _blocked = value;
    _publish();
  }

  /// Whether Home is on show, where the notices that stay are ([NoticeHome] says it). When it
  /// comes on show, the cards passing for them ([Notice.passing]) go: the slot shows them.
  bool get home => _home;
  set home(bool value) {
    if (value == _home) return;
    _home = value;
    if (!value) return;
    final before = _cards.length;
    _cards.removeWhere((n) => n.passing);
    if (_cards.length != before) _publish();
  }

  /// Shows [text] at [level] and returns the notice's id. A plain confirmation takes the quiet
  /// line; a [persistent] notice stays in Home's slot; anything else is a card that passes.
  /// Cards show the higher level first and never replace each other: over [slots] they wait
  /// (at most [maxQueuedNotices]). The same words again restart the notice's clock instead of
  /// stacking, and a notice with a [tag] updates the one with that tag in place.
  ///
  /// A notice answers what the user just did, so while a dialog or a sheet is open it shows
  /// inside it: in [scope] (a dialog's [NoticeScope]), or without one in the newest open. An
  /// [event] is the wallet's own news (a payment arrived, an update): it never shows inside a
  /// dialog and waits behind it instead.
  ///
  /// A [persistent] notice with [announce] is news the user should not miss wherever they are
  /// (a payment arrived): raised while Home is not on show it also passes once as a card, for
  /// its level's time, then waits in Home's slot. Closed as a card, it is closed for good.
  /// [passes] false leaves the card out: something else in front says it.
  int show(
    String text, {
    required NoticeLevel level,
    String? title,
    String? amount,
    NoticeAction? action,
    NoticeAction? secondary,
    NoticeAction? link,
    bool persistent = false,
    double? progress,
    String? progressLabel,
    String? tag,
    VoidCallback? onClose,
    List<NoticeAction> items = const [],
    IconData? icon,
    Object? scope,
    bool event = false,
    bool announce = false,
    bool passes = true,
    NoticeWords Function(AppLocalizations l)? words,
  }) {
    // What stays is Home's, whatever is open.
    scope = persistent ? null : scope ?? (event ? null : _openScope());
    Notice make(int id) => Notice(
      id,
      text,
      level: level,
      title: title,
      amount: amount,
      action: action,
      secondary: secondary,
      link: link,
      persistent: persistent,
      progress: progress,
      progressLabel: progressLabel,
      tag: tag,
      onClose: onClose,
      items: items,
      icon: icon,
      scope: scope,
      announce: persistent && announce,
      words: words,
    );
    final probe = make(-1);
    Notice? old;
    for (final n in state.all) {
      // The notice itself, not the card passing for it.
      if (n.passing) continue;
      final same = tag != null ? n.tag == tag : n.tag == null && identical(n.scope, scope) && n.sameWords(probe);
      if (same) {
        old = n;
        break;
      }
    }
    if (old != null && identical(old.scope, scope) && old.tier == probe.tier) {
      final next = make(old.id);
      _swap(old, next);
      // Said again, the clock starts over; an update that only moves the progress keeps its time.
      if (tag == null || !old.sameWords(next)) _left.remove(old.id);
      // News said again while Home is not on show passes again.
      if (next.announce && passes && !_home && !_cards.any((n) => n.passing && n.id == next.id)) _fileCard(next._passing());
      _latest = old.id;
      _publish();
      return old.id;
    }
    if (old != null) _take(old);
    final notice = make(++_nextId);
    _file(notice, passes: passes);
    _latest = notice.id;
    _publish();
    return notice.id;
  }

  /// Takes the notice [id] away; without one, the one in front (the first card, else the quiet
  /// line, else the newest that stays).
  void dismiss([int? id]) {
    final notice = id == null
        ? (_cards.firstOrNull ?? _quiet ?? _staying.lastOrNull ?? _scoped.lastOrNull)
        : _byId(id);
    if (notice == null) return;
    _take(notice);
    _publish();
  }

  /// The user closed the notice [id] (its close button, Esc, a swipe): its [Notice.onClose]
  /// runs and it goes.
  void close(int id) {
    final notice = _byId(id);
    if (notice == null) return;
    _take(notice);
    _publish();
    notice.onClose?.call();
  }

  /// Whether Esc would close a card ([closeNewest]).
  bool get hasClosable => !_blocked && state.visible.isNotEmpty;

  /// Esc: closes the newest card on show. False when there is none.
  bool closeNewest() {
    if (_blocked) return false;
    Notice? newest;
    for (final n in state.visible) {
      if (newest == null || n.id > newest.id) newest = n;
    }
    if (newest == null) return false;
    close(newest.id);
    return true;
  }

  /// Takes the notice of [tag] away, wherever it is.
  void dismissTag(String tag) {
    final notice = state.tagged(tag);
    if (notice == null) return;
    _take(notice);
    _publish();
  }

  /// Takes away the notices of payments on their way in ([arrivalNoticeTag]) that [done] says
  /// are in a block or cancelled: "on the way" no longer holds once the list shows it arrived.
  void dismissArrived(bool Function(String payment) done) {
    final gone = [
      for (final n in state.all)
        if (n.tag case final t? when t.startsWith(_arrivalPrefix) && done(t.substring(_arrivalPrefix.length))) n,
    ];
    if (gone.isEmpty) return;
    gone.forEach(_take);
    _publish();
  }

  /// A dialog or a sheet that shows its own notices opened ([NoticeScope]). [open] says
  /// whether it still takes new ones: a dialog on its way out does not, so a notice raised as
  /// it closes shows in the usual place.
  void enterScope(Object scope, {bool Function()? open}) {
    _scopes.add(scope);
    if (open != null) _open[scope] = open;
  }

  /// The newest dialog that still takes notices; null for none.
  Object? _openScope() {
    for (final scope in _scopes.reversed) {
      if (_open[scope]?.call() ?? true) return scope;
    }
    return null;
  }

  /// Whether the engine still runs: false once the app's providers are gone.
  bool get alive => ref.mounted;

  /// Whether [scope] is open and shows its own notices.
  bool hasScope(Object scope) => _scopes.any((s) => identical(s, scope));

  /// The dialog of [scope] went: what it still showed passes on as a notice of its own.
  void leaveScope(Object scope) {
    final at = _scopes.lastIndexWhere((s) => identical(s, scope));
    if (at >= 0) _scopes.removeAt(at);
    if (hasScope(scope)) return;
    _open.remove(scope);
    final mine = _scoped.where((n) => identical(n.scope, scope)).toList();
    if (mine.isEmpty) return;
    final moved = <int, Duration>{};
    for (final n in mine) {
      // The clock goes on where it was, so a notice does not get its time twice.
      final left = _left[n.id];
      if (left != null) moved[n.id] = left < noticeMovedLeast ? noticeMovedLeast : left;
      _take(n);
      _file(n._unscoped());
    }
    _publish();
    for (final e in moved.entries) {
      if (_left.containsKey(e.key)) _left[e.key] = e.value;
    }
  }

  /// Takes every notice away.
  void clear() {
    _cards.clear();
    _staying.clear();
    _scoped.clear();
    _quiet = null;
    _left.clear();
    _holds.clear();
    _publish();
  }

  /// Stands the clocks still while the user points at, presses or focuses a notice ([who]);
  /// [release] starts them again once nobody holds.
  void hold([Object who = _anyone]) => _holds.add(who);

  void release([Object who = _anyone]) => _holds.remove(who);

  Notice? _byId(int id) {
    for (final n in state.all) {
      if (n.id == id) return n;
    }
    return null;
  }

  List<Notice>? _listOf(Notice n) {
    if (n.scope != null) return _scoped;
    return switch (n.tier) {
      NoticeTier.card => _cards,
      NoticeTier.slot => _staying,
      NoticeTier.quiet => null,
    };
  }

  void _swap(Notice old, Notice next) {
    final list = _listOf(old);
    if (list == null) {
      _quiet = next;
      return;
    }
    final at = list.indexWhere((n) => n.id == old.id);
    if (at >= 0) list[at] = next;
    // The card passing for it says the same.
    final card = _cards.indexWhere((n) => n.passing && n.id == old.id);
    if (card >= 0) _cards[card] = next._passing();
  }

  /// Takes [notice] away from every place: one that stays goes with the card passing for it.
  void _take(Notice notice) {
    if (_quiet?.id == notice.id) _quiet = null;
    for (final list in [_cards, _staying, _scoped]) {
      list.removeWhere((n) => n.id == notice.id);
    }
    _left.remove(notice.id);
  }

  void _file(Notice notice, {bool passes = true}) {
    if (notice.scope != null) {
      // One at a time inside a dialog: the newest.
      _scoped.removeWhere((n) => identical(n.scope, notice.scope));
      _scoped.add(notice);
      return;
    }
    switch (notice.tier) {
      case NoticeTier.quiet:
        _quiet = notice;
      case NoticeTier.slot:
        _staying.add(notice);
        if (notice.announce) {
          // News does not pile up: the oldest leaves, with the card passing for it.
          final news = [for (final n in _staying) if (n.announce) n];
          for (var i = 0; i < news.length - maxStayingNews; i++) {
            _take(news[i]);
          }
          // Not on Home: it also passes once where the user is.
          if (passes && !_home) _fileCard(notice._passing());
        }
      case NoticeTier.card:
        _fileCard(notice);
    }
  }

  void _fileCard(Notice notice) {
    final rank = notice.level.rank;
    final at = _cards.indexWhere((n) => n.level.rank < rank);
    _cards.insert(at < 0 ? _cards.length : at, notice);
    while (_cards.length > _slots + maxQueuedNotices) {
      final waiting = _cards.sublist(_slots);
      final lowest = waiting.map((n) => n.level.rank).reduce((a, b) => a < b ? a : b);
      _cards.remove(waiting.firstWhere((n) => n.level.rank == lowest));
    }
  }

  /// The notices with a clock: the cards on show, the quiet line, the ones inside a dialog. One
  /// with work in progress has none.
  Iterable<Notice> get _timed sync* {
    for (final n in _cards.take(_slots)) {
      if (n.progress == null) yield n;
    }
    if (_quiet != null) yield _quiet!;
    for (final n in _scoped) {
      if (n.progress == null) yield n;
    }
  }

  void _publish() {
    final timed = _timed.toList();
    final ids = {for (final n in timed) n.id};
    // A card that goes back to waiting starts over when its turn comes.
    _left.removeWhere((id, _) => !ids.contains(id));
    for (final n in timed) {
      _left.putIfAbsent(n.id, () => _duration(n));
    }
    final all = [..._cards, ?_quiet, ..._staying, ..._scoped];
    Notice? latest;
    for (final n in all) {
      if (n.id == _latest) latest = n;
    }
    state = NoticeBoard(
      cards: List.unmodifiable(_cards),
      quiet: _quiet,
      staying: List.unmodifiable(_staying),
      scoped: List.unmodifiable(_scoped),
      latest: latest ?? _cards.firstOrNull ?? _quiet ?? _staying.lastOrNull ?? _scoped.lastOrNull,
      shown: _slots,
      blocked: _blocked,
    );
    if (_left.isEmpty) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(_tick, (_) => _onTick());
    }
  }

  void _onTick() {
    final gone = <Notice>[];
    for (final n in _timed.toList()) {
      final left = _left[n.id];
      if (left == null) continue;
      final card = n.scope == null && n.tier == NoticeTier.card;
      // The quiet line has nothing to point at: only cards and a dialog's notice are held.
      if (card && _blocked) continue;
      if (n.tier != NoticeTier.quiet && _holds.isNotEmpty) continue;
      final next = left - _tick;
      if (next > Duration.zero) {
        _left[n.id] = next;
      } else {
        gone.add(n);
      }
    }
    if (gone.isEmpty) return;
    for (final n in gone) {
      if (n.passing) {
        // It passed; the notice itself waits in Home's slot.
        _cards.removeWhere((c) => c.passing && c.id == n.id);
        _left.remove(n.id);
      } else {
        _take(n);
      }
    }
    _publish();
  }

  Duration _duration(Notice notice) => noticeDuration(
    notice.level,
    action: notice.hasAction,
    accessible: accessibleNavigation,
  );
}

/// How long a notice takes to come in, and to leave: the same both ways.
const Duration noticeMotion = Motion.expand;

/// How a card in a lane of the phone takes its room and gives it back ([NoticeLane]): one
/// eased move, the same both ways, so the content it pushes starts and stops softly.
const Duration noticeLaneMotion = Duration(milliseconds: 280);
const Curve noticeLaneCurve = Curves.easeInOut;

/// How far a card drops in from, and the quiet chip rises from.
const double noticeCardTravel = 12;
const double noticeQuietTravel = 8;

/// The colours, type and shape of a notice on one platform: the phone's tokens
/// ([NoticeSkin.phone]) or the desktop's (`deskNoticeSkin`). Everything else about a notice is
/// the same on both.
@immutable
class NoticeSkin {
  const NoticeSkin({
    required this.surface,
    required this.border,
    required this.text,
    required this.dim,
    required this.info,
    required this.ok,
    required this.warn,
    required this.risk,
    required this.title,
    required this.detail,
    required this.button,
    required this.mono,
    required this.radius,
    this.touch = false,
    this.scale = 1,
    this.tip,
  });

  factory NoticeSkin.phone(BuildContext context) {
    final t = context.tokens;
    // From the theme's body style, so the fallback fonts (Thai, Chinese) stay.
    final base = Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
    return NoticeSkin(
      surface: t.raised,
      border: t.hair2,
      text: t.text,
      dim: t.dim,
      info: t.info,
      ok: t.ok,
      warn: t.warn,
      risk: t.risk,
      title: base.copyWith(fontSize: 14, height: 18 / 14, fontWeight: FontWeight.w600, letterSpacing: 0, color: t.text),
      detail: base.copyWith(fontSize: 12.5, height: 16 / 12.5, fontWeight: FontWeight.w400, letterSpacing: 0, color: t.dim),
      button: base.copyWith(fontSize: 13, height: 16 / 13, fontWeight: FontWeight.w500, letterSpacing: 0, color: t.text),
      mono: const TextStyle(fontFamily: jetBrainsMono),
      radius: 12,
      touch: true,
      tip: (message, child) => Tip(message, child: child),
    );
  }

  /// The card's ground and its hairline.
  final Color surface;
  final Color border;
  final Color text;
  final Color dim;
  final Color info;
  final Color ok;
  final Color warn;
  final Color risk;

  /// A title (600; words alone show in it at 400), the detail under it (dim) and a button's
  /// label (500).
  final TextStyle title;
  final TextStyle detail;
  final TextStyle button;

  /// The data face, merged into the amount.
  final TextStyle mono;
  final double radius;

  /// A finger presses it (the phone): what can be pressed takes 48 dp, drawn no larger.
  final bool touch;

  /// The desktop's interface scale: the card's sizes grow with it.
  final double scale;

  /// Wraps an icon-only button in the platform's tooltip.
  final Widget Function(String message, Widget child)? tip;

  Color of(NoticeLevel level) => switch (level) {
    NoticeLevel.info => info,
    NoticeLevel.success => ok,
    NoticeLevel.warning => warn,
    NoticeLevel.error => risk,
  };
}

/// The one icon of each level, on the phone and the desktop (Lucide, `KitIcons`).
IconData noticeIcon(NoticeLevel level) => switch (level) {
  NoticeLevel.info => KitIcons.info,
  NoticeLevel.success => KitIcons.success,
  NoticeLevel.warning => KitIcons.warning,
  NoticeLevel.error => KitIcons.error,
};

/// The icon and token colour of [level].
(IconData, Color) noticeLook(WalletTokens t, NoticeLevel level) => (
  noticeIcon(level),
  switch (level) {
    NoticeLevel.info => t.info,
    NoticeLevel.success => t.ok,
    NoticeLevel.warning => t.warn,
    NoticeLevel.error => t.risk,
  },
);

/// What a screen reader says before the text.
String noticeLevelLabel(AppLocalizations l, NoticeLevel level) =>
    switch (level) {
      NoticeLevel.info => l.noticeLevelInfo,
      NoticeLevel.success => l.noticeLevelSuccess,
      NoticeLevel.warning => l.noticeLevelWarning,
      NoticeLevel.error => l.noticeLevelError,
    };

/// The chevron that unfolds a digest, and its items once unfolded: for tests.
const Key noticeUnfoldKey = ValueKey('notice-unfold');
const Key noticeItemsKey = ValueKey('notice-items');

/// The close button of a notice card, for tests.
const Key noticeCloseKey = ValueKey('notice-close');

/// The link at the end of a notice's words ([Notice.link]), for tests.
const Key noticeLinkKey = ValueKey('notice-link');

/// How long a digest takes to unfold its items, and to fold them.
const Duration noticeUnfoldDuration = Motion.expand;

/// The most lines of a passing card's title; a card that stays shows four. The text under it,
/// and words alone, say what happened and what to do next, so they get six.
/// The screen reader always hears all of it.
const int noticeMaxLines = 2;
const int noticeStayMaxLines = 4;
const int noticeWordsMaxLines = 6;

/// Under this width a card that stays puts its action on a row of its own under the words.
const double noticeStayNarrow = 480;

/// The one notice card, on the phone and the desktop: flat, the float surface with a strong
/// hairline, the level's bare icon in its colour, a 600 title over a dim detail (words alone
/// are regular), the action as an outlined button and a close button. No shadow, no blur, no
/// clock line. Pointing
/// at it, pressing it or focusing it holds the clocks; a swipe closes it where [swipe] is on
/// (the phone). [count] and [of] say "1 of 3" when more cards wait behind the one on show.
class NoticeCard extends ConsumerStatefulWidget {
  const NoticeCard({super.key, required this.notice, this.skin, this.count, this.of, this.swipe = false, this.live = true, this.closable = true, this.onClose});

  final Notice notice;

  /// The platform's look; the phone's when left out.
  final NoticeSkin? skin;
  final int? count;
  final int? of;
  final bool swipe;

  /// Whether a screen reader hears it arrive.
  final bool live;

  /// Whether the card has the close button its notice has.
  final bool closable;

  /// The close button's own doing, for a card a screen draws from its own state (a warning in
  /// Home's slot that is not in the engine); left out, the engine closes the notice.
  final VoidCallback? onClose;

  @override
  ConsumerState<NoticeCard> createState() => _NoticeCardState();
}

class _NoticeCardState extends ConsumerState<NoticeCard> {
  /// Read once at the start: `dispose` releases the hold and may not use `ref` any more.
  late final NoticeNotifier _notices;
  bool _open = false;
  bool _hovering = false;
  bool _pressed = false;
  bool _focused = false;
  double _drag = 0;

  void _holding() {
    // A card in Home's slot has no clock of its own: pointing at it holds nobody else's.
    final stays = widget.notice.tier == NoticeTier.slot;
    if (!stays && (_hovering || _pressed || _focused || _open)) {
      _notices.hold(this);
    } else {
      _notices.release(this);
    }
  }

  @override
  void initState() {
    super.initState();
    _notices = ref.read(noticeProvider.notifier);
  }

  @override
  void dispose() {
    _notices.release(this);
    super.dispose();
  }

  void _close() {
    final own = widget.onClose;
    own == null ? _notices.close(widget.notice.id) : own();
  }

  void _run(NoticeAction a) {
    _notices.dismiss(widget.notice.id);
    a.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final notice = widget.notice;
    final skin = widget.skin ?? NoticeSkin.phone(context);
    final l = _strings(context);
    final color = skin.of(notice.level);
    final u = skin.scale;
    // Under a finger the buttons are 48 dp tall, so the card's own padding is the rest of its 54.
    final inner = skin.touch ? 7.0 : 0.0;
    final stays = notice.tier == NoticeTier.slot;
    final w = notice.words?.call(l);
    final text = w?.text ?? notice.text, title0 = w == null ? notice.title : w.title;
    final title = title0 ?? text;
    final detail = title0 == null ? null : text;
    final lines = detail == null ? noticeWordsMaxLines : (stays ? noticeStayMaxLines : noticeMaxLines);
    final progress = notice.progress;
    final items = notice.items;
    final action = notice.action;
    final secondary = notice.secondary;
    final link = notice.link;
    final count = widget.count, of = widget.of;

    // Words alone are a text, not a title: regular.
    final firstStyle = detail == null ? skin.title.copyWith(fontWeight: FontWeight.w400) : skin.title;
    final words = link == null
        ? Semantics(
            container: true,
            liveRegion: widget.live,
            label: '${noticeLevelLabel(l, notice.level)}: ${[title, ?detail].join('. ')}',
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    _firstLine(title, notice.amount, skin, color, notice.level),
                    maxLines: lines,
                    overflow: TextOverflow.ellipsis,
                    style: firstStyle,
                  ),
                  if (detail != null) Text(detail, maxLines: noticeWordsMaxLines, overflow: TextOverflow.ellipsis, style: skin.detail),
                ],
              ),
            ),
          )
        // The link ends the last line of words, a stop of its own for the keyboard and the
        // screen reader; the words before it are read with the level.
        : Semantics(
            container: true,
            liveRegion: widget.live,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (detail != null)
                  Semantics(
                    label: '${noticeLevelLabel(l, notice.level)}: $title',
                    child: ExcludeSemantics(child: Text(title, maxLines: lines, overflow: TextOverflow.ellipsis, style: skin.title)),
                  ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${detail ?? title} ',
                        semanticsLabel: detail == null ? '${noticeLevelLabel(l, notice.level)}: $title' : null,
                      ),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: _NoticeLink(
                          key: noticeLinkKey,
                          label: link.label,
                          style: (detail == null ? firstStyle : skin.detail).copyWith(color: color),
                          onPressed: () => _run(link),
                        ),
                      ),
                    ],
                  ),
                  style: detail == null ? firstStyle : skin.detail,
                ),
              ],
            ),
          );
    final body = Padding(
      padding: EdgeInsets.symmetric(vertical: inner),
      child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        words,
        if (progress != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(1),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 2,
                color: color,
                backgroundColor: skin.border,
                semanticsLabel: notice.progressLabel,
              ),
            ),
          ),
        if (items.isNotEmpty)
          ExpandFade(
            open: _open,
            child: Padding(
              key: noticeItemsKey,
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final item in items) _NoticeItem(label: item.label, skin: skin, onPressed: () => _run(item))],
              ),
            ),
          ),
      ],
      ),
    );
    final buttons = <Widget>[
      if (count != null && of != null && of > 1)
        _NoticeCount(label: l.tourPhoneCounter(count, of), skin: skin),
      if (items.isNotEmpty)
        _NoticeIconButton(
          key: noticeUnfoldKey,
          icon: _open ? KitIcons.chevronUp : KitIcons.chevronDown,
          label: _open ? l.msgCheckHideDetails : l.msgCheckShowDetails,
          skin: skin,
          onPressed: () {
            setState(() => _open = !_open);
            _holding();
          },
        ),
      if (secondary != null) _NoticeButton(label: w?.secondary ?? secondary.label, skin: skin, quiet: true, onPressed: () => _run(secondary)),
      if (action != null) _NoticeButton(label: w?.action ?? action.label, skin: skin, onPressed: () => _run(action)),
    ];
    final actions = buttons.isEmpty
        ? null
        : Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: buttons);
    final close = notice.closable && widget.closable
        ? _NoticeIconButton(key: noticeCloseKey, icon: KitIcons.close, label: l.commonClose, skin: skin, onPressed: _close)
        : null;

    Widget card = LayoutBuilder(
      builder: (context, box) {
        // A card that stays, at a phone's width: the action on its own row under the words, at
        // their start, and the close button level with the first line.
        final under = stays && box.maxWidth < noticeStayNarrow;
        // The close button's own room stands in for most of the end padding.
        final end = close == null ? 14 * u : (skin.touch ? 0.0 : 6 * u);
        return Container(
          key: noticeKey,
          constraints: BoxConstraints(minHeight: 54 * u),
          padding: EdgeInsetsDirectional.only(start: 14 * u, top: (10 - inner) * u, bottom: (10 - inner) * u, end: end),
          decoration: BoxDecoration(
            color: skin.surface,
            borderRadius: BorderRadius.circular(skin.radius),
            border: Border.all(color: skin.border),
          ),
          child: NoticeLayout(
            icon: ExcludeSemantics(child: Icon(notice.icon ?? noticeIcon(notice.level), size: 20 * u, color: color)),
            words: body,
            actions: actions,
            close: close,
            iconGap: 10 * u,
            actionGap: 10 * u,
            runGap: skin.touch ? 0 : 8 * u,
            firstLine: (18 + 2 * inner) * u,
            minHeight: skin.touch ? 48 : 34 * u,
            actionsBelow: under,
            actionsStart: under,
            belowEnd: 14 * u - end,
            centered: !under,
          ),
        );
      },
    );

    card = FocusScope(
      canRequestFocus: true,
      skipTraversal: false,
      onFocusChange: (on) {
        _focused = on;
        _holding();
      },
      child: MouseRegion(
        onEnter: (_) {
          _hovering = true;
          _holding();
        },
        onExit: (_) {
          _hovering = false;
          _holding();
        },
        child: Listener(
          onPointerDown: (_) {
            _pressed = true;
            _holding();
          },
          onPointerUp: (_) {
            _pressed = false;
            _holding();
          },
          onPointerCancel: (_) {
            _pressed = false;
            _holding();
          },
          child: card,
        ),
      ),
    );
    if (!widget.swipe || !notice.closable) return card;
    // A swipe to either side closes it; it follows the finger and springs back when let go early.
    return GestureDetector(
      onHorizontalDragUpdate: (d) => setState(() => _drag += d.delta.dx),
      onHorizontalDragEnd: (d) {
        final far = _drag.abs() > 96 || (d.primaryVelocity ?? 0).abs() > 600;
        if (far) {
          _close();
        } else {
          setState(() => _drag = 0);
        }
      },
      onHorizontalDragCancel: () => setState(() => _drag = 0),
      child: Transform.translate(
        offset: Offset(_drag, 0),
        child: Opacity(opacity: (1 - _drag.abs() / 240).clamp(0.3, 1.0), child: card),
      ),
    );
  }
}

/// The first line's span: [amount] inside [title] in the data face, in a success's colour.
TextSpan _firstLine(String title, String? amount, NoticeSkin skin, Color color, NoticeLevel level) {
  final at = amount == null || amount.isEmpty ? -1 : title.indexOf(amount);
  if (at < 0) return TextSpan(text: title);
  final end = at + amount!.length;
  return TextSpan(
    children: [
      if (at > 0) TextSpan(text: title.substring(0, at)),
      TextSpan(
        text: amount,
        style: skin.mono.copyWith(color: level == NoticeLevel.success ? color : null),
      ),
      if (end < title.length) TextSpan(text: title.substring(end)),
    ],
  );
}

/// The link at the end of a notice's words: underlined in the level's colour, a keyboard stop
/// with a focus ring, a link to the screen reader.
class _NoticeLink extends StatelessWidget {
  const _NoticeLink({super.key, required this.label, required this.style, required this.onPressed});

  final String label;
  final TextStyle style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(4),
      focusColor: style.color?.withValues(alpha: 0.12),
      hoverColor: style.color?.withValues(alpha: 0.08),
      child: Text(
        label,
        softWrap: false,
        style: style.copyWith(
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.underline,
          decorationColor: style.color,
        ),
      ),
      ),
    ),
  );
}

/// A notice's button: the action in an outline, a quiet one ("Not now") without. 32 tall to the
/// eye (36 under a finger, in a 48 dp target).
class _NoticeButton extends StatelessWidget {
  const _NoticeButton({required this.label, required this.skin, required this.onPressed, this.quiet = false});

  final String label;
  final NoticeSkin skin;
  final VoidCallback onPressed;
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final u = skin.scale;
    final color = quiet ? skin.dim : skin.text;
    final style = ButtonStyle(
      textStyle: WidgetStatePropertyAll(skin.button),
      foregroundColor: WidgetStatePropertyAll(color),
      backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) return color.withValues(alpha: 0.12);
        if (states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)) return color.withValues(alpha: 0.08);
        return null;
      }),
      side: WidgetStatePropertyAll(quiet ? BorderSide.none : BorderSide(color: skin.border)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(8 * u))),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12 * u)),
      minimumSize: WidgetStatePropertyAll(Size(44 * u, (skin.touch ? 36 : 32) * u)),
      elevation: const WidgetStatePropertyAll(0),
      tapTargetSize: skin.touch ? MaterialTapTargetSize.padded : MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
    );
    final text = Text(label, maxLines: 1, softWrap: false);
    return quiet
        ? TextButton(style: style, onPressed: onPressed, child: text)
        : OutlinedButton(style: style, onPressed: onPressed, child: text);
  }
}

/// One line of a digest: its words and a chevron, a way to its own place.
class _NoticeItem extends StatelessWidget {
  const _NoticeItem({required this.label, required this.skin, required this.onPressed});

  final String label;
  final NoticeSkin skin;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: skin.touch ? 44 : 28 * skin.scale),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: skin.detail.copyWith(color: skin.text))),
                const SizedBox(width: 4),
                Icon(KitIcons.chevron, size: 14 * skin.scale, color: skin.dim),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A notice's icon-only button (close, unfold): a 16 px glyph in a 34 px square, 48 dp under a
/// finger.
class _NoticeIconButton extends StatelessWidget {
  const _NoticeIconButton({super.key, required this.icon, required this.label, required this.skin, required this.onPressed});

  final IconData icon;
  final String label;
  final NoticeSkin skin;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final size = skin.touch ? 48.0 : 34 * skin.scale;
    final button = Semantics(
      container: true,
      button: true,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkResponse(
          onTap: onPressed,
          radius: 18 * skin.scale,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(child: Icon(icon, size: 16 * skin.scale, color: skin.dim)),
          ),
        ),
      ),
    );
    final tip = skin.tip;
    return tip == null ? button : tip(label, button);
  }
}

/// The close of a notice that sits in a page ([InlineNotice], the desktop's `ENotice`): the
/// card's close ([NoticeCard]), its icon, size, colour and tooltip from [skin].
class NoticeCloseButton extends StatelessWidget {
  const NoticeCloseButton({super.key, required this.label, required this.skin, required this.onPressed});

  final String label;
  final NoticeSkin skin;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => _NoticeIconButton(icon: KitIcons.close, label: label, skin: skin, onPressed: onPressed);
}

/// "1 of 3": how many cards there are, on the one the phone shows.
class _NoticeCount extends StatelessWidget {
  const _NoticeCount({required this.label, required this.skin});

  final String label;
  final NoticeSkin skin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: skin.border),
      ),
      child: Text(label, maxLines: 1, style: skin.detail.merge(skin.mono).copyWith(fontSize: 11 * skin.scale, height: 14 / 11)),
    );
  }
}

/// The quiet line: a tick in the level's colour and the words, 500. On the phone a chip above
/// the bottom bar ([chip]); on the desktop a line of the status bar. It has no close button and
/// takes no presses.
class NoticeQuietLine extends StatelessWidget {
  const NoticeQuietLine({super.key, required this.notice, this.skin, this.chip = true, this.size = 13, this.glyph = 16});

  final Notice notice;
  final NoticeSkin? skin;
  final bool chip;
  final double size;
  final double glyph;

  @override
  Widget build(BuildContext context) {
    final skin = this.skin ?? NoticeSkin.phone(context);
    final line = Semantics(
      container: true,
      liveRegion: true,
      label: '${noticeLevelLabel(_strings(context), notice.level)}: ${notice.text}',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(notice.icon ?? KitIcons.check, size: glyph, color: skin.of(notice.level)),
            SizedBox(width: chip ? 8 : 6),
            Flexible(
              child: Text(
                notice.text,
                maxLines: chip ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                style: skin.button.copyWith(fontSize: size, height: chip ? 16 / 13 : null),
              ),
            ),
          ],
        ),
      ),
    );
    if (!chip) return KeyedSubtree(key: noticeQuietKey, child: line);
    return Container(
      key: noticeQuietKey,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: skin.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: skin.border),
      ),
      child: line,
    );
  }
}

/// Draws [notices] one under the other and moves each in and out: a card drops in from
/// [travel] above (or rises, with a negative one) while it fades in, and leaves the same way,
/// 240 ms both ways, at once with reduced motion. With [overlap] the ones coming and going
/// share one place (the quiet line); otherwise the column closes up behind a card that leaves.
///
/// With [ride] (the phone's lanes) a card takes its room in one eased move and gives it back
/// the same way: its lower edge stays on what follows it, so the card comes out from under what
/// is above while it fades in, in step with the content it pushes.
class NoticeStack extends StatefulWidget {
  const NoticeStack({
    super.key,
    required this.notices,
    required this.builder,
    this.gap = 8,
    this.lead = 0,
    this.travel = noticeCardTravel,
    this.overlap = false,
    this.ride = false,
    this.instant = false,
    this.alignment = AlignmentDirectional.topCenter,
  });

  final List<Notice> notices;
  final Widget Function(BuildContext context, Notice notice, bool leaving) builder;

  /// Under each card, and [lead] above it; both come and go with the card.
  final double gap;
  final double lead;
  final double travel;
  final bool overlap;
  final bool ride;

  /// This change of [notices] shows at once, with no motion (the cards moved here from
  /// another place).
  final bool instant;
  final AlignmentGeometry alignment;

  @override
  State<NoticeStack> createState() => _NoticeStackState();
}

class _StackEntry {
  _StackEntry(this.notice, this.motion);

  Notice notice;
  final AnimationController motion;
  bool leaving = false;
}

class _NoticeStackState extends State<NoticeStack> with TickerProviderStateMixin {
  final List<_StackEntry> _entries = [];
  bool _still = false;

  Duration get _duration => widget.ride ? noticeLaneMotion : noticeMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context) || !TickerMode.valuesOf(context).enabled;
    if (_entries.isEmpty && widget.notices.isNotEmpty) {
      // What is up when the host appears is in place at once.
      for (final n in widget.notices) {
        _entries.add(_StackEntry(n, AnimationController(vsync: this, duration: _duration, value: 1)));
      }
    }
  }

  @override
  void didUpdateWidget(NoticeStack old) {
    super.didUpdateWidget(old);
    final still = _still || widget.instant;
    final now = {for (final n in widget.notices) n.id: n};
    for (final e in _entries) {
      final n = now[e.notice.id];
      if (n != null) {
        e.notice = n;
        if (e.leaving) {
          e.leaving = false;
          still ? e.motion.value = 1 : e.motion.forward();
        }
      } else if (!e.leaving || still) {
        e.leaving = true;
        if (still) {
          e.motion.value = 0;
        } else {
          e.motion.reverse().whenCompleteOrCancel(() => _gone(e));
        }
      }
    }
    if (still) {
      for (final e in _entries.where((e) => e.leaving).toList()) {
        _entries.remove(e);
        e.motion.dispose();
      }
    }
    final known = {for (final e in _entries) e.notice.id};
    for (final n in widget.notices) {
      if (known.contains(n.id)) continue;
      final e = _StackEntry(n, AnimationController(vsync: this, duration: _duration, value: still ? 1 : 0));
      _entries.add(e);
      if (!still) e.motion.forward();
    }
    // The order the board says; one that leaves keeps its place among them.
    final order = {for (var i = 0; i < widget.notices.length; i++) widget.notices[i].id: i};
    var last = -1.0;
    final keys = <_StackEntry, double>{};
    for (final e in _entries) {
      final at = order[e.notice.id];
      last = at == null ? last + 0.001 : at.toDouble();
      keys[e] = last;
    }
    _entries.sort((a, b) => keys[a]!.compareTo(keys[b]!));
  }

  void _gone(_StackEntry e) {
    if (!mounted || !_entries.contains(e) || !e.leaving || e.motion.value > 0) return;
    setState(() => _entries.remove(e));
    e.motion.dispose();
  }

  @override
  void dispose() {
    for (final e in _entries) {
      e.motion.dispose();
    }
    super.dispose();
  }

  Widget _moving(BuildContext context, _StackEntry e) {
    final curve = widget.ride
        ? CurvedAnimation(parent: e.motion, curve: noticeLaneCurve, reverseCurve: noticeLaneCurve)
        : CurvedAnimation(parent: e.motion, curve: Motion.easeOut, reverseCurve: Motion.easeIn);
    final card = IgnorePointer(ignoring: e.leaving, child: widget.builder(context, e.notice, e.leaving));
    return AnimatedBuilder(
      key: ValueKey(e.notice.id),
      animation: curve,
      builder: (context, child) {
        final v = curve.value.clamp(0.0, 1.0);
        final room = EdgeInsets.only(top: widget.lead, bottom: widget.gap);
        if (widget.ride) {
          // Only the room changes from frame to frame: the card is laid out once and rides on
          // the edge of what it pushes.
          return ClipRect(
            child: Align(
              alignment: AlignmentDirectional.bottomStart,
              heightFactor: v,
              widthFactor: 1,
              child: Padding(padding: room, child: Opacity(opacity: v, child: child)),
            ),
          );
        }
        final moved = Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, -(1 - v) * widget.travel), child: child),
        );
        if (widget.overlap) return moved;
        return ClipRect(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: v,
            widthFactor: 1,
            child: Padding(padding: room, child: moved),
          ),
        );
      },
      child: card,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_entries.isEmpty) return const SizedBox.shrink();
    final children = [for (final e in _entries) _moving(context, e)];
    if (widget.overlap) return Stack(alignment: widget.alignment, children: children);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }
}

/// Marks Home, where the notices that stay are: while [child] is on show ([active], and its
/// route in front, nothing open over it) the engine knows Home is on show
/// ([NoticeNotifier.home]), so a notice that stays and would also pass as a card
/// ([Notice.announce]) shows in the slot only. The phone's Home tab holds one; the desktop's
/// Overview says it through its lane of passing cards (`DeskNoticeLane`).
///
/// It is also the [NoticeLanes] of Home's tab: the lanes under it show cards only while Home
/// is the tab on show.
class NoticeHome extends ConsumerStatefulWidget {
  const NoticeHome({super.key, this.active = true, required this.child});

  /// False while Home is built but not the page on show (another tab of the phone's shell).
  final bool active;
  final Widget child;

  @override
  ConsumerState<NoticeHome> createState() => _NoticeHomeState();
}

class _NoticeHomeState extends ConsumerState<NoticeHome> {
  /// The one that told last: a Home that leaves says so only when no other took over.
  static _NoticeHomeState? _owner;

  late final NoticeNotifier _notices = ref.read(noticeProvider.notifier);
  bool _current = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _current = ModalRoute.of(context)?.isCurrent ?? true;
    _queue();
  }

  @override
  void didUpdateWidget(NoticeHome old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) _queue();
  }

  @override
  void dispose() {
    if (identical(_owner, this)) {
      _owner = null;
      final notices = _notices;
      // After this frame: no provider changes while the tree is taken down.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_owner != null) return;
        if (notices.alive) notices.home = false;
      });
    }
    super.dispose();
  }

  /// After this frame, never during a build.
  void _queue() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_notices.alive) return;
      final on = widget.active && _current;
      // One that is not on show does not speak over the one that is.
      if (!on && _owner != null && !identical(_owner, this)) return;
      _owner = on ? this : null;
      _notices.home = on;
    });
  }

  @override
  Widget build(BuildContext context) => NoticeLanes(active: widget.active, child: widget.child);
}

/// A part of the phone's screen that holds lanes for the passing cards ([NoticeLane]): a
/// screen's body (`SlotScaffold` puts one around it) or one tab of the shell. The lanes under
/// it show cards only while it is [active] (the tab on show).
///
/// It also keeps what the finger rule needs: the list of this part (its outermost vertical
/// scrollable) and when the part was last pressed. A card that comes within [touchWindow] of a
/// press takes its room from the list's scroll offset, so the row under the finger stays where
/// it is.
class NoticeLanes extends StatefulWidget {
  const NoticeLanes({super.key, this.active = true, required this.child});

  final bool active;
  final Widget child;

  /// How long after a press the content under the finger is kept still.
  static const Duration touchWindow = Duration(seconds: 3);

  /// The time a press is stamped with and compared against; tests set it.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  /// The room a list keeps under its last row while a card that a finger led passes, so a
  /// list too short to scroll (or at its end) can still give the card's room from its scroll
  /// offset and keep its rows where they are. Nothing at any other time. A list takes it by
  /// ending with a [NoticeSlack].
  static double slackOf(BuildContext context) {
    final slack = context.dependOnInheritedWidgetOfExactType<_NoticeSlackScope>();
    if (slack == null) return 0;
    slack.scope._padded.add(context as Element);
    return slack.extent;
  }

  @override
  State<NoticeLanes> createState() => _NoticeLanesState();
}

class _NoticeLanesState extends State<NoticeLanes> {
  _NoticeLanesState? _parent;
  final List<_NoticeLanesState> _children = [];

  /// The dock of the screen this is the body of.
  _NoticeDockState? _dock;

  BuildContext? _listContext;
  ScrollPosition? _list;
  DateTime? _pressed;

  /// The most a card with its lead and gap takes: what the slack makes room for.
  static const double _slackRoom = 160;

  /// The lists under this part that take the slack ([NoticeLanes.slackOf]).
  final Set<Element> _padded = {};

  /// The slack on now, and how much of it is scroll room the list does not have on its own.
  double _slack = 0;
  double _spare = 0;

  bool get active => widget.active && (_parent?.active ?? true);

  /// The screen these lanes are on: its dock.
  _NoticeDockState? get host => _dock ?? _parent?.host;

  bool get led {
    final at = _pressed;
    return at != null && NoticeLanes.clock().difference(at) <= NoticeLanes.touchWindow;
  }

  /// The list a card here takes its room from: this part's own, or the one of the tab on show.
  ScrollPosition? get position {
    final list = _list;
    if (list != null && (_listContext?.mounted ?? false) && list.hasPixels && list.hasContentDimensions) return list;
    for (final child in _children.reversed) {
      if (!child.widget.active) continue;
      final found = child.position;
      if (found != null) return found;
    }
    return null;
  }

  /// The part whose own list [list] is: this one or one under it.
  _NoticeLanesState? _ownerOf(ScrollPosition list) {
    if (identical(list, _list)) return this;
    for (final child in _children) {
      final found = child._ownerOf(list);
      if (found != null) return found;
    }
    return null;
  }

  /// Whether [list] can give a card's whole room from its scroll offset: it has that much
  /// left to scroll, or it takes the slack, which is then on until [release].
  bool lend(ScrollPosition list) {
    final owner = _ownerOf(list);
    if (owner == null) return false;
    if (owner._slack > 0) return true;
    final after = math.max(0.0, list.maxScrollExtent - list.pixels);
    if (after >= _slackRoom) return true;
    owner._padded.removeWhere((e) => !e.mounted);
    if (owner._padded.isEmpty || !owner.mounted) return false;
    // A list shorter than its view first needs the empty part of the view filled.
    final spare = _slackRoom - after;
    final empty = list.maxScrollExtent - list.minScrollExtent > 0.5 ? 0.0 : owner._empty(list);
    owner.setState(() {
      owner._spare = spare;
      owner._slack = empty + spare;
    });
    return true;
  }

  /// The slack goes: the card it was for has left. A list scrolled into it comes back first.
  void release(ScrollPosition? list) {
    final owner = list == null ? this : (_ownerOf(list) ?? this);
    if (!owner.mounted || owner._slack == 0) return;
    final own = owner._list;
    void drop() {
      if (owner.mounted && owner._slack != 0) {
        owner.setState(() {
          owner._slack = 0;
          owner._spare = 0;
        });
      }
    }

    if (own == null || !(owner._listContext?.mounted ?? false) || !own.hasPixels || !own.hasContentDimensions) return drop();
    final end = math.max(own.minScrollExtent, own.maxScrollExtent - owner._spare);
    if (own.pixels - end < 0.5) return drop();
    if (MediaQuery.disableAnimationsOf(owner.context)) {
      own.jumpTo(end);
      return drop();
    }
    own.animateTo(end, duration: noticeLaneMotion, curve: noticeLaneCurve).whenComplete(drop);
  }

  /// The part of the list's view its content does not fill.
  double _empty(ScrollPosition list) {
    RenderViewportBase? view;
    void find(RenderObject node) {
      if (view != null) return;
      if (node is RenderViewportBase) {
        view = node;
        return;
      }
      node.visitChildren(find);
    }

    final at = _listContext;
    final root = at != null && at.mounted ? at.findRenderObject() : null;
    if (root != null) find(root);
    final found = view;
    if (found == null) return list.viewportDimension;
    var extent = 0.0;
    found.visitChildren((child) {
      if (child is RenderSliver) extent += child.geometry?.scrollExtent ?? 0;
    });
    return math.max(0.0, list.viewportDimension - extent);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final parent = context.findAncestorStateOfType<_NoticeLanesState>();
    if (identical(parent, _parent)) return;
    _parent?._children.remove(this);
    _parent = parent?.._children.add(this);
  }

  @override
  void didUpdateWidget(NoticeLanes old) {
    super.didUpdateWidget(old);
    if (old.active == widget.active) return;
    _Lanes.changed();
    _NoticeDockState._hosts.change();
  }

  @override
  void dispose() {
    _parent?._children.remove(this);
    super.dispose();
  }

  bool _onMetrics(ScrollMetricsNotification n) {
    final at = n.context;
    if (n.depth != 0 || n.metrics.axis != Axis.vertical || !at.mounted) return false;
    // A list in a part under this one is that part's.
    if (!identical(at.findAncestorStateOfType<_NoticeLanesState>(), this)) return false;
    final found = Scrollable.maybeOf(at)?.position;
    if (found == null || identical(found, _list)) return false;
    // The page's list, not a small scrolling box beside it (a field of several lines).
    final list = _list;
    final known = list != null && (_listContext?.mounted ?? false) && list.hasViewportDimension;
    if (known && n.metrics.viewportDimension < list.viewportDimension) return false;
    _listContext = at;
    _list = found;
    return false;
  }

  @override
  Widget build(BuildContext context) => _NoticeSlackScope(
    scope: this,
    extent: _slack,
    child: NotificationListener<ScrollMetricsNotification>(
      onNotification: _onMetrics,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _pressed = NoticeLanes.clock(),
        child: widget.child,
      ),
    ),
  );
}

/// The last child of a screen's list: the slack of its [NoticeLanes] part
/// ([NoticeLanes.slackOf]), nothing while no card that a finger led passes.
class NoticeSlack extends StatelessWidget {
  const NoticeSlack({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(height: NoticeLanes.slackOf(context));
}

/// Carries the slack of a [NoticeLanes] part to the lists under it.
class _NoticeSlackScope extends InheritedWidget {
  const _NoticeSlackScope({required this.scope, required this.extent, required super.child});

  final _NoticeLanesState scope;
  final double extent;

  @override
  bool updateShouldNotify(_NoticeSlackScope old) => old.extent != extent;
}

/// Which lane wins when more than one could show the cards: a place in the page before the
/// one under the header, and that before the screen's dock.
enum _LaneRank { dock, header, page }

/// The lanes alive now, and the one that shows the cards. One board, one place: only the
/// chosen lane draws.
abstract final class _Lanes {
  static final List<_NoticeLaneState> live = [];
  static _NoticeLaneState? chosen;

  /// The board the lanes draw.
  static NoticeBoard? current;

  static bool _queued = false;
  static bool _viewOnly = true;

  static bool _shows(NoticeBoard? board) => board != null && !board.blocked && board.visible.isNotEmpty;

  /// Something that decides the choice changed: after this frame, never during a build. A
  /// change of [view] alone (a lane scrolled in or out of view) moves the cards with their
  /// motion; any other (another screen, another tab) moves them at once.
  static void changed({bool view = false}) {
    if (!view) _viewOnly = false;
    if (_queued) return;
    _queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      final cut = !_viewOnly;
      _viewOnly = true;
      _choose(cut: cut);
    });
  }

  /// The board changed. When the first card comes, the choice is made at once: a lane in a
  /// list sits out a showing that a finger led, so the card goes above the list and the list
  /// keeps its rows where they are.
  static void board(NoticeBoard next) {
    if (identical(next, current)) return;
    final was = _shows(current);
    current = next;
    final now = _shows(next);
    if (now && !was) {
      for (final lane in live) {
        lane._out = lane._inList && lane._led;
      }
      _choose(cut: false, arrival: true);
    } else if (was && !now) {
      var any = false;
      for (final lane in live) {
        any = any || lane._out;
        lane._out = false;
      }
      if (any) changed(view: true);
    }
  }

  static void _choose({required bool cut, bool arrival = false}) {
    final top = _NoticeDockState._top;
    _NoticeLaneState? best;
    for (final lane in live) {
      if (!lane.mounted || !lane._eligible(top)) continue;
      if (best == null || lane.widget._rank.index >= best.widget._rank.index) best = lane;
    }
    if (identical(best, chosen)) return;
    final old = chosen;
    chosen = best;
    old?._choice(false, cut: cut, arrival: arrival);
    best?._choice(true, cut: cut, arrival: arrival);
  }
}

/// A place for the phone's passing cards in the screen's own layout: a card there takes its
/// room, what follows it moves down while it passes, and it covers nothing. A screen can hold
/// several; the cards show in one, the best that is on show:
///
/// - [NoticeLane] at a place the screen picks (Home's page under the slot's notices; above the
///   keypad of Send's amount step).
/// - [NoticeLane.header] under the screen's header. The kit's headers hold one, so every
///   screen with a header has it.
/// - the screen's [NoticeDock], at the top of the body, where neither of the above is.
///
/// A lane inside a list shows the cards only while it is in the list's view; scrolled out, the
/// next lane takes them. The lane has the content's margins ([Kit.gutter]) and width.
///
/// The move is one eased push and release ([noticeLaneMotion]); with reduced motion the card
/// and its room come at once. The finger rule ([NoticeLanes]): a card that comes soon after a
/// press takes its room from the list's scroll offset when the list can give it ([hold]), so
/// the rows stay where they are. A list too short to scroll gives it too when it takes the
/// slack ([NoticeSlack]); one that does not is pushed like any content.
class NoticeLane extends StatefulWidget {
  const NoticeLane({super.key, this.gap = 12, this.lead = 0, this.hold = true}) : _rank = _LaneRank.page, _host = null;
  const NoticeLane.header({super.key, this.gap = 12, this.lead = 0, this.hold = true}) : _rank = _LaneRank.header, _host = null;
  const NoticeLane._dock(_NoticeDockState host) : _rank = _LaneRank.dock, _host = host, gap = 8, lead = Kit.toastTop, hold = true;

  /// Between a card and what follows it, and [lead] above the card; both come and go with it.
  final double gap;
  final double lead;

  /// False where what follows the lane must never scroll on its own (Send's keypad step).
  final bool hold;

  final _LaneRank _rank;
  final _NoticeDockState? _host;

  @override
  State<NoticeLane> createState() => _NoticeLaneState();
}

class _NoticeLaneState extends State<NoticeLane> {
  /// The height a card needs to be seen: one line of words with its padding.
  static const double _room = 48;

  ProviderSubscription<NoticeBoard>? _board;
  _NoticeLanesState? _scope;

  /// The list this lane is in, when it is in one.
  ScrollPosition? _around;
  bool _measuring = false;
  bool _inView = false;

  /// Sits this showing out: a finger led it and the lane is in the list.
  bool _out = false;

  bool _on = false;
  bool _cut = false;
  List<Notice> _notices = const <Notice>[];

  /// The lane's room is taken from the list's scroll offset, not from the content's place.
  bool _held = false;
  double _height = 0;

  /// The list that keeps slack for this lane's card, until the card's room is gone.
  ScrollPosition? _lent;
  bool _releasing = false;

  bool get _inList => _around != null;
  bool get _led => _scope?.led ?? false;

  @override
  void initState() {
    super.initState();
    _Lanes.live.add(this);
    // A header may stand where no board is (a widget shown on its own): no cards then.
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      _Lanes.current = container.read(noticeProvider);
      _board = container.listen<NoticeBoard>(noticeProvider, (_, next) {
        _Lanes.board(next);
        _apply();
      });
    } on StateError {
      _board = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope = context.findAncestorStateOfType<_NoticeLanesState>();
    final around = widget._host != null ? null : Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (!identical(around, _around)) {
      _around?.removeListener(_measureSoon);
      _around = around?..addListener(_measureSoon);
    }
    if (_inList) _measureSoon();
    _Lanes.changed();
  }

  @override
  void dispose() {
    _board?.close();
    _around?.removeListener(_measureSoon);
    if (_lent != null) _releaseSoon();
    _Lanes.live.remove(this);
    if (identical(_Lanes.chosen, this)) _Lanes.chosen = null;
    if (_Lanes.live.isEmpty) _Lanes.current = null;
    _Lanes.changed();
    super.dispose();
  }

  bool _eligible(_NoticeDockState? top) {
    if (_board == null) return false;
    final host = widget._host ?? _scope?.host;
    if (host == null || !identical(host, top)) return false;
    if (!(_scope?.active ?? true)) return false;
    return !_inList || (_inView && !_out);
  }

  /// Measures after the frame that lays it out: a scroll or a layout has not placed it yet.
  void _measureSoon() {
    if (_measuring) return;
    _measuring = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measuring = false;
      _measure();
    });
  }

  void _measure() {
    if (!mounted || !_inList) return;
    final box = context.findRenderObject();
    var inView = false;
    if (box is RenderBox && box.attached && box.hasSize) {
      // In view while a card in it would be: its top not scrolled away above, and not under
      // the view's bottom.
      final view = Scrollable.maybeOf(context, axis: Axis.vertical)?.context.findRenderObject();
      final known = view is RenderBox && view.attached && view.hasSize;
      final viewTop = known ? view.localToGlobal(Offset.zero).dy : 0.0;
      final viewBottom = known ? viewTop + view.size.height : MediaQuery.sizeOf(context).height;
      final top = box.localToGlobal(Offset.zero).dy;
      inView = top >= viewTop - 0.5 && top + _room <= viewBottom + 0.5;
    }
    if (inView == _inView) return;
    _inView = inView;
    _Lanes.changed(view: true);
  }

  void _choice(bool on, {required bool cut, required bool arrival}) {
    _on = on;
    _apply(cut: cut, moved: !arrival);
  }

  /// Takes what the board and the choice say. [moved]: the cards came from, or went to,
  /// another lane; nothing is held then, the two lanes' rooms change hands.
  void _apply({bool cut = false, bool moved = false}) {
    if (!mounted) return;
    final board = _Lanes.current;
    final next = _on && board != null && !board.blocked ? board.visible : const <Notice>[];
    final had = _notices.isNotEmpty;
    final has = next.isNotEmpty;
    if (!had && !has) return;
    if (has != had) {
      final can = !moved && widget.hold && !_inList;
      final list = _scope?.position;
      if (has) {
        // The list gives the room from its offset: all of it when it has that much to scroll
        // or takes the slack, what it has when it scrolls at all. One that cannot is pushed.
        final lent = can && _led && list != null && (_scope?.lend(list) ?? false);
        if (lent) _lent = list;
        _held = lent || (can && _led && list != null && list.maxScrollExtent - list.minScrollExtent > 0.5);
      } else {
        _held = can && (_held || _led) && list != null && list.pixels - list.minScrollExtent >= _height - 0.5;
      }
    }
    _cut = cut;
    setState(() => _notices = next);
  }

  /// During layout, before what follows the lane is laid out: while the room is held, the
  /// list's offset changes by what the lane's height changed, so its rows stay on the screen
  /// where they were.
  void _laidOut(double height) {
    final delta = height - _height;
    _height = height;
    if (height < 0.01 && _lent != null && _notices.isEmpty) _releaseSoon();
    if (!_held || delta.abs() < 0.01) return;
    final list = _scope?.position;
    if (list == null) return;
    final to = delta > 0 ? list.pixels + delta : math.max(list.pixels + delta, list.minScrollExtent);
    if (to != list.pixels) list.correctBy(to - list.pixels);
  }

  /// After this frame (never during a layout): the list's slack goes when the room has.
  void _releaseSoon() {
    if (_releasing) return;
    _releasing = true;
    final scope = _scope;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _releasing = false;
      if (mounted && (_notices.isNotEmpty || _height >= 0.01)) return;
      final list = _lent;
      _lent = null;
      if (list != null) scope?.release(list);
    });
  }

  @override
  Widget build(BuildContext context) {
    final waiting = _Lanes.current?.cards.length;
    final still = _cut || MediaQuery.disableAnimationsOf(context);
    // The content's width, and its margins (`NoticeSlotItem`).
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: _LaneBox(
          onLayout: _laidOut,
          onMoved: _inList ? _measureSoon : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
            child: NoticeStack(
              notices: _notices,
              gap: widget.gap,
              lead: widget.lead,
              ride: true,
              instant: _cut,
              // A card whose words wrap anew (its count came or went) changes height the same
              // eased way, so what is under it never jumps.
              builder: (context, notice, leaving) => _EasedSize(
                still: still,
                child: NoticeCard(notice: notice, swipe: true, count: 1, of: leaving ? null : waiting),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A card's own size, eased like the lane's room ([noticeLaneMotion]); [still] takes the new
/// size at once. (An `AnimatedSize` of no duration marks itself for layout during its layout.)
class _EasedSize extends StatefulWidget {
  const _EasedSize({required this.still, required this.child});

  final bool still;
  final Widget child;

  @override
  State<_EasedSize> createState() => _EasedSizeState();
}

class _EasedSizeState extends State<_EasedSize> with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) => _EasedSizeBox(vsync: this, still: widget.still, child: widget.child);
}

class _EasedSizeBox extends SingleChildRenderObjectWidget {
  const _EasedSizeBox({required this.vsync, required this.still, super.child});

  final TickerProvider vsync;
  final bool still;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEasedSize(vsync: vsync, still: still, textDirection: Directionality.maybeOf(context));

  @override
  void updateRenderObject(BuildContext context, covariant RenderObject renderObject) => (renderObject as _RenderEasedSize)
    ..vsync = vsync
    ..still = still
    ..textDirection = Directionality.maybeOf(context);
}

class _RenderEasedSize extends RenderAnimatedSize {
  _RenderEasedSize({required super.vsync, required this._still, super.textDirection})
    : super(duration: noticeLaneMotion, curve: noticeLaneCurve, alignment: Alignment.topCenter);

  bool _still;
  set still(bool value) {
    if (value == _still) return;
    _still = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    if (!_still) return super.performLayout();
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(child.size);
    alignChild();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // The base class reads state that only its own layout sets.
    if (!_still) return super.paint(context, offset);
    final child = this.child;
    if (child != null) context.paintChild(child, (child.parentData! as BoxParentData).offset + offset);
  }
}

/// Tells its height each time it is laid out, during the layout, and that it moved in the
/// page when it is painted somewhere else.
class _LaneBox extends SingleChildRenderObjectWidget {
  const _LaneBox({required this.onLayout, required this.onMoved, super.child});

  final ValueChanged<double> onLayout;
  final VoidCallback? onMoved;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLaneBox(onLayout, onMoved);

  @override
  void updateRenderObject(BuildContext context, covariant RenderObject renderObject) => (renderObject as _RenderLaneBox)
    ..onLayout = onLayout
    ..onMoved = onMoved;
}

class _RenderLaneBox extends RenderProxyBox {
  _RenderLaneBox(this.onLayout, this.onMoved);

  ValueChanged<double> onLayout;
  VoidCallback? onMoved;

  Offset? _at;

  @override
  void performLayout() {
    super.performLayout();
    onLayout(size.height);
    onMoved?.call();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (offset == _at) return;
    _at = offset;
    onMoved?.call();
  }
}

/// Calls [onLayout] each time its child is laid out (a card came, left or unfolded; the
/// width changed) or moved in the page (a notice above it came or left).
class NoticeLaidOut extends SingleChildRenderObjectWidget {
  const NoticeLaidOut({super.key, required this.onLayout, super.child});

  final VoidCallback onLayout;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLaidOut(onLayout);

  @override
  void updateRenderObject(BuildContext context, covariant RenderObject renderObject) =>
      (renderObject as _RenderLaidOut).onLayout = onLayout;
}

class _RenderLaidOut extends RenderProxyBox {
  _RenderLaidOut(this.onLayout);

  VoidCallback onLayout;

  Offset? _at;

  @override
  void performLayout() {
    super.performLayout();
    onLayout();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (offset == _at) return;
    _at = offset;
    onLayout();
  }
}

/// The hosts of one kind alive now, oldest first. Only the newest draws: a flow pushed over a
/// screen has its own, and the screen under it is still built.
class _Hosts {
  final List<Object> live = [];
  final ValueNotifier<int> changed = ValueNotifier(0);

  bool top(Object host) => live.isNotEmpty && identical(live.last, host);

  /// After this frame, never during a build: the hosts redraw (another one may be the newest).
  void change() {
    WidgetsBinding.instance.addPostFrameCallback((_) => changed.value++);
  }
}

/// The phone screen's own place for a passing card, where the screen has no lane on show
/// ([NoticeLane]): no kit header, or a header scrolled out of view. `SlotScaffold` puts one on
/// every screen, at the top of the body under the status bar, and lays the body out under it:
/// the card takes its room and the body moves down while it passes, as in any lane. Every
/// screen shows the same board, so a card survives a push and a pop. One card shows at a time,
/// with "1 of 3" when more wait.
///
/// The newest dock on show stands for its screen: only the lanes of that screen draw. While a
/// dialog, a sheet or a menu is open over the screen the cards wait ([NoticeNotifier.block]).
class NoticeDock extends ConsumerStatefulWidget {
  const NoticeDock({super.key});

  @override
  ConsumerState<NoticeDock> createState() => _NoticeDockState();
}

class _NoticeDockState extends ConsumerState<NoticeDock> {
  static final _Hosts _hosts = _Hosts();

  /// The screen on show: the newest dock that is not in a tab off show.
  static _NoticeDockState? get _top {
    for (final host in _hosts.live.reversed) {
      final dock = host as _NoticeDockState;
      if (dock._scope?.active ?? true) return dock;
    }
    return null;
  }

  late final NoticeNotifier _notices = ref.read(noticeProvider.notifier);
  _NoticeLanesState? _scope;

  /// The route this dock is on is the one in front: nothing is open over it.
  bool _current = true;

  @override
  void initState() {
    super.initState();
    _hosts.live.add(this);
    _hosts.changed.addListener(_tell);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _current = ModalRoute.of(context)?.isCurrent ?? true;
    final scope = context.findAncestorStateOfType<_NoticeLanesState>();
    if (!identical(scope, _scope)) {
      if (identical(_scope?._dock, this)) _scope!._dock = null;
      _scope = scope?.._dock = this;
    }
    _hosts.change();
    _Lanes.changed();
  }

  /// The dock on show says how the phone shows cards: one at a time, waiting while its screen
  /// is covered.
  void _tell() {
    if (!mounted || !identical(_top, this)) return;
    _notices
      ..slots = 1
      ..block(!_current);
  }

  @override
  void dispose() {
    if (identical(_scope?._dock, this)) _scope!._dock = null;
    _hosts.live.remove(this);
    _hosts.changed.removeListener(_tell);
    _hosts.change();
    _Lanes.changed();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _notices.accessibleNavigation = MediaQuery.accessibleNavigationOf(context);
    return NoticeLane._dock(this);
  }
}

/// Lays a screen's [body] out under its [dock]: the dock's card takes its room at the top,
/// under the status bar, and the body has the rest. The body keeps its own top inset, so its
/// content starts right under the card.
class NoticeDockLayout extends StatelessWidget {
  const NoticeDockLayout({super.key, required this.body, this.dock = const NoticeDock()});

  final Widget body;
  final Widget dock;

  @override
  Widget build(BuildContext context) => CustomMultiChildLayout(
    delegate: _DockLayout(MediaQuery.paddingOf(context).top),
    children: [
      LayoutId(id: _DockSlot.body, child: body),
      LayoutId(id: _DockSlot.dock, child: dock),
    ],
  );
}

enum _DockSlot { dock, body }

class _DockLayout extends MultiChildLayoutDelegate {
  _DockLayout(this.inset);

  /// The status bar's height where the body starts under it.
  final double inset;

  @override
  void performLayout(Size size) {
    // The dock first: a held card moves the list's offset before the list is laid out.
    final dock = layoutChild(_DockSlot.dock, BoxConstraints(minWidth: size.width, maxWidth: size.width, maxHeight: size.height));
    final room = math.min(dock.height, size.height);
    positionChild(_DockSlot.dock, Offset(0, inset));
    layoutChild(_DockSlot.body, BoxConstraints.tight(Size(size.width, size.height - room)));
    positionChild(_DockSlot.body, Offset(0, room));
  }

  @override
  bool shouldRelayout(_DockLayout old) => old.inset != inset;
}

/// Where the phone shows the quiet line: a chip at the bottom of the screen's body, centred,
/// so above the bottom bar where there is one. `SlotScaffold` puts one on every screen; only
/// the newest draws. It takes no presses, so what is under it stays in reach.
class NoticeQuietDock extends ConsumerStatefulWidget {
  const NoticeQuietDock({super.key});

  @override
  ConsumerState<NoticeQuietDock> createState() => _NoticeQuietDockState();
}

class _NoticeQuietDockState extends ConsumerState<NoticeQuietDock> {
  static final _Hosts _hosts = _Hosts();

  @override
  void initState() {
    super.initState();
    _hosts.live.add(this);
    _hosts.change();
  }

  @override
  void dispose() {
    _hosts.live.remove(this);
    _hosts.change();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quiet = ref.watch(noticeProvider.select((b) => b.quiet));
    return ListenableBuilder(
      listenable: _hosts.changed,
      builder: (context, _) {
        if (!_hosts.top(this)) return const SizedBox.shrink();
        return IgnorePointer(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Kit.toastSide, 0, Kit.toastSide, 12),
              child: NoticeStack(
                notices: [?quiet],
                overlap: true,
                travel: -noticeQuietTravel,
                alignment: Alignment.bottomCenter,
                builder: (context, notice, _) => NoticeQuietLine(notice: notice),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A dialog's or a sheet's own place for notices: one raised while it is open, by what the
/// user did in it, shows inside it instead of waiting behind it. The frame of every dialog and
/// sheet puts one around its content. On the desktop the frame also places a [NoticeScopeLine]
/// where the notice goes; on the phone ([floating]) the scope draws it itself, a card at the
/// top of the screen and the quiet line at the bottom, over the sheet. When the dialog closes,
/// what it still showed passes on as a notice of its own.
class NoticeScope extends StatefulWidget {
  const NoticeScope({super.key, required this.child, this.floating = false});

  final Widget child;
  final bool floating;

  /// The scope a notice raised from [context] belongs to: the dialog around it while that
  /// dialog is open; null anywhere else, and once the dialog is closing.
  static Object? of(BuildContext context, NoticeNotifier notices) {
    if (!context.mounted) return null;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return null;
    return notices.hasScope(route) ? route : null;
  }

  @override
  State<NoticeScope> createState() => _NoticeScopeState();
}

class _NoticeScopeState extends State<NoticeScope> {
  NoticeNotifier? _notices;
  Object? _scope;
  bool _looked = false;

  /// The floating scope's card and quiet line, an entry of the overlay right above the route.
  /// Not an [OverlayPortal]: its child is a traversal child of the portal's semantics node,
  /// and while a sheet slides in or out that node is clipped away, so the framework sends the
  /// child under no parent. iOS drops it, and the next update naming it empties the whole
  /// accessibility tree until the app restarts (VoiceOver finds nothing).
  OverlayEntry? _entry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_looked) return;
    _looked = true;
    final NoticeNotifier notices;
    try {
      notices = ProviderScope.containerOf(context, listen: false).read(noticeProvider.notifier);
    } on Object {
      // A dialog shown outside the app (a bare test): it has no notices to show.
      return;
    }
    _notices = notices;
    // The route, so a notice raised from anywhere in the dialog finds it.
    final route = ModalRoute.of(context);
    final scope = _scope = route ?? this;
    notices.enterScope(scope, open: route == null ? null : () => route.isActive);
    // The overlay is built above this widget: the entry goes in after this frame.
    if (widget.floating) WidgetsBinding.instance.addPostFrameCallback((_) => _float(scope, route));
  }

  void _float(Object scope, ModalRoute<Object?>? route) {
    if (!mounted) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    final entry = _entry = OverlayEntry(builder: (context) => _FloatingLines(scope: scope));
    final routeEntries = route?.overlayEntries ?? const <OverlayEntry>[];
    final above = routeEntries.isNotEmpty && routeEntries.last.mounted ? routeEntries.last : null;
    overlay.insert(entry, above: above);
  }

  @override
  void dispose() {
    _entry
      ?..remove()
      ..dispose();
    final notices = _notices, scope = _scope;
    // Not while the tree is being taken down.
    if (notices != null && scope != null) {
      scheduleMicrotask(() {
        if (notices.alive) notices.leaveScope(scope);
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = _scope;
    if (scope == null) return widget.child;
    return _NoticeScopeMarker(scope: scope, child: widget.child);
  }
}

/// A floating [NoticeScope]'s notices: a card at the top of the screen and the quiet line at
/// the bottom, over the sheet.
class _FloatingLines extends StatelessWidget {
  const _FloatingLines({required this.scope});

  final Object scope;

  @override
  Widget build(BuildContext context) {
    final view = MediaQueryData.fromView(View.of(context));
    final top = view.padding.top + Kit.toastTop;
    return Stack(
      children: [
        Positioned(
          top: top,
          left: Kit.toastSide,
          right: Kit.toastSide,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Material(
                type: MaterialType.transparency,
                child: NoticeScopeLine(scope: scope, quiet: false, swipe: true),
              ),
            ),
          ),
        ),
        Positioned(
          left: Kit.toastSide,
          right: Kit.toastSide,
          bottom: view.viewInsets.bottom + view.padding.bottom + 12,
          child: IgnorePointer(
            child: Material(
              type: MaterialType.transparency,
              child: Center(child: NoticeScopeLine(scope: scope, quiet: true)),
            ),
          ),
        ),
      ],
    );
  }
}

class _NoticeScopeMarker extends InheritedWidget {
  const _NoticeScopeMarker({required this.scope, required super.child});

  final Object scope;

  @override
  bool updateShouldNotify(_NoticeScopeMarker old) => !identical(old.scope, scope);
}

/// The notice of the [NoticeScope] around it, in the dialog's flow: a card, or the quiet line
/// for a plain confirmation; nothing while there is none. [quiet] narrows it to the quiet line
/// (true) or to cards (false).
class NoticeScopeLine extends StatelessWidget {
  const NoticeScopeLine({super.key, this.scope, this.skin, this.quiet, this.swipe = false, this.padding = EdgeInsets.zero});

  /// The scope to show; the one around this widget when left out.
  final Object? scope;
  final NoticeSkin? skin;
  final bool? quiet;
  final bool swipe;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scope = this.scope ?? context.dependOnInheritedWidgetOfExactType<_NoticeScopeMarker>()?.scope;
    // No scope (a dialog outside the app): nothing to show, and no providers to read.
    if (scope == null) return const SizedBox.shrink();
    return Consumer(
      builder: (context, ref, _) {
        var notice = ref.watch(noticeProvider.select((b) => b.scopedTo(scope)));
        final plain = notice?.tier == NoticeTier.quiet;
        if (quiet != null && quiet != plain) notice = null;
        return NoticeStack(
          notices: [?notice],
          gap: 0,
          overlap: quiet != null,
          travel: quiet == true ? -noticeQuietTravel : noticeCardTravel,
          alignment: quiet == true ? Alignment.bottomCenter : AlignmentDirectional.topCenter,
          builder: (context, notice, _) => Padding(
            padding: padding,
            child: notice.tier == NoticeTier.quiet
                ? Center(child: NoticeQuietLine(notice: notice, skin: skin, chip: quiet == true))
                : NoticeCard(notice: notice, skin: skin, swipe: swipe),
          ),
        );
      },
    );
  }
}

/// The surface of every phone notice, docked or in the flow: the panel's surface and hairline,
/// with [color] (the level's) as a 3 dp leading edge. No corner brackets: those are brand art.
class NoticeSurface extends StatelessWidget {
  const NoticeSurface({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(t.radiusSmall),
        side: BorderSide(color: t.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(start: BorderSide(color: color, width: 3)),
        ),
        child: child,
      ),
    );
  }
}

/// A phone notice's parts in [NoticeLayout]: the level's icon, a bold [title] and/or a regular
/// [text] (dim under a title), [below] (a progress bar), the [actions] beside the words while
/// they fit on one line and on their own row under them otherwise, and [close] at the end. A
/// screen reader hears the level and the words as one.
class NoticeParts extends StatelessWidget {
  const NoticeParts({
    super.key,
    required this.level,
    this.title,
    this.text,
    this.maxLines,
    required this.icon,
    required this.color,
    this.below,
    this.onWords,
    this.actions = const [],
    this.actionsBelow = false,
    this.close,
    this.liveRegion = false,
  }) : assert(title != null || text != null);

  final NoticeLevel level;
  final String? title;
  final String? text;
  final int? maxLines;
  final IconData icon;
  final Color color;
  final Widget? below;

  /// A tap on the words (a digest unfolds); the chevron in [actions] says what it does.
  final VoidCallback? onWords;
  final List<Widget> actions;
  final bool actionsBelow;
  final Widget? close;
  final bool liveRegion;

  /// Space above and below the words, inside the card's 4 dp.
  static const double wordsPad = 8;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = _strings(context);
    final base = Theme.of(context).textTheme.bodyMedium ?? const TextStyle(fontSize: 14, height: 1.43);
    final line = MediaQuery.textScalerOf(context).scale(base.fontSize ?? 14) * (base.height ?? 1.43);
    final title = this.title, text = this.text;
    final cut = maxLines == null ? null : TextOverflow.ellipsis;
    final words = Semantics(
      container: true,
      liveRegion: liveRegion,
      label: '${noticeLevelLabel(l, level)}: ${[?title, ?text].join('. ')}',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null)
              Text(title, maxLines: maxLines, overflow: cut, style: base.copyWith(color: t.text, fontWeight: FontWeight.w600)),
            if (text != null)
              Text(text, maxLines: maxLines, overflow: cut, style: base.copyWith(color: title == null ? t.text : t.dim)),
          ],
        ),
      ),
    );
    final wordsRow = onWords == null
        ? words
        : GestureDetector(behavior: HitTestBehavior.opaque, onTap: onWords, child: words);
    return NoticeLayout(
      icon: ExcludeSemantics(child: Icon(icon, color: color)),
      words: Padding(
        padding: const EdgeInsets.symmetric(vertical: wordsPad),
        child: below == null
            ? wordsRow
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [wordsRow, below!],
              ),
      ),
      actions: actions.isEmpty
          ? null
          : Wrap(alignment: WrapAlignment.end, spacing: 4, children: actions),
      actionsBelow: actionsBelow,
      close: close,
      iconGap: 12,
      actionGap: 4,
      firstLine: line + 2 * wordsPad,
      textEnd: 12,
      minHeight: 48,
      // Words with something under them (buttons, a bar): the icon sits on the first line, not mid-card.
      centered: below == null,
    );
  }
}

/// A notice in the flow of a screen, where it stays while its reason does (a refused amount,
/// a warning before the recovery phrase): the docked card's look and anatomy ([NoticeSurface],
/// [NoticeParts]), never cut, with no timer. A screen's passing messages go through
/// [NoticeNotifier.show] instead. [icon] replaces the level's own; [onClose] adds a close
/// button named [closeLabel] (Close by default).
class InlineNotice extends StatelessWidget {
  const InlineNotice({
    super.key,
    required this.level,
    this.title,
    this.text,
    this.icon,
    this.actions = const [],
    this.actionsBelow = false,
    this.below,
    this.onClose,
    this.closeKey,
    this.closeLabel,
    this.liveRegion = false,
  }) : assert(title != null || text != null);

  final NoticeLevel level;
  final String? title;
  final String? text;
  final IconData? icon;
  final Key? closeKey;
  final List<Widget> actions;
  final bool actionsBelow;
  final Widget? below;
  final VoidCallback? onClose;
  final String? closeLabel;

  /// Announced when it appears or changes (an error after a tap).
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final (glyph, color) = noticeLook(context.tokens, level);
    final onClose = this.onClose;
    return NoticeSurface(
      color: color,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 4, 4),
        child: NoticeParts(
          level: level,
          title: title,
          text: text,
          icon: icon ?? glyph,
          color: color,
          below: below,
          actions: actions,
          actionsBelow: actionsBelow,
          liveRegion: liveRegion,
          close: onClose == null
              ? null
              : NoticeCloseButton(key: closeKey, label: closeLabel ?? _strings(context).commonClose, skin: NoticeSkin.phone(context), onPressed: onClose),
        ),
      ),
    );
  }
}
