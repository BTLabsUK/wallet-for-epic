// SPDX-License-Identifier: Apache-2.0
/// The phone side of presence: one method channel and one event channel (design section 5),
/// the values they carry, and a platform that does nothing for desktop, web and tests.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_log.dart';

/// Whether the system lets the app reach the network: `lost` has no network, `blocked` has one
/// the system keeps the app off (Android's background data rules).
enum Link { up, lost, blocked }

/// Which platform the bridge runs on; desktop and web have none.
enum PresenceSystem { desktop, android, ios }

/// Why the app wants to keep running in the background.
enum HoldReason { send, receive }

/// What a running hold says in its notification, in the app's language. Callers pass them in.
@immutable
class HoldWords {
  const HoldWords({required this.title, required this.text, required this.stop, required this.channel});

  final String title;
  final String text;

  /// The notification's Stop action.
  final String stop;

  /// The notification channel's name.
  final String channel;

  @override
  bool operator ==(Object other) =>
      other is HoldWords &&
      other.title == title &&
      other.text == text &&
      other.stop == stop &&
      other.channel == channel;

  @override
  int get hashCode => Object.hash(title, text, stop, channel);
}

/// One reason to keep running in the background, until [until].
@immutable
class HoldWant {
  const HoldWant({required this.reason, required this.until, required this.words});

  final HoldReason reason;
  final DateTime until;
  final HoldWords words;

  String get title => words.title;
  String get text => words.text;
  String get stop => words.stop;
  String get channel => words.channel;

  @override
  bool operator ==(Object other) =>
      other is HoldWant && other.reason == reason && other.until == until && other.words == words;

  @override
  int get hashCode => Object.hash(reason, until, words);

  @override
  String toString() => 'HoldWant(${reason.name} until $until)';
}

/// What keeps the app running in the background right now, as the platform says.
enum PlatformHold { none, linger, hold }

/// The platform's current values (`state`).
@immutable
class PlatformSnapshot {
  const PlatformSnapshot({
    this.link = Link.up,
    this.kind = 'unknown',
    this.network = '',
    this.hold = PlatformHold.none,
  });

  final Link link;

  /// wifi, cellular, ethernet, vpn, other or unknown.
  final String kind;

  /// An opaque id of the network in use; another id is another network.
  final String network;
  final PlatformHold hold;

  /// The `state` answer; a missing or unknown value reads as the default.
  factory PlatformSnapshot.fromMap(Object? raw) {
    final map = raw is Map ? raw : const {};
    return PlatformSnapshot(
      link: _link(map['link']) ?? Link.up,
      kind: _text(map['kind'], 'unknown'),
      network: _text(map['network'], ''),
      hold: PlatformHold.values.asNameMap()[map['hold']] ?? PlatformHold.none,
    );
  }
}

/// One event from the platform: [LinkEvent], [HoldEvent] or [LogEvent].
@immutable
sealed class PlatformEvent {
  const PlatformEvent();

  /// An event map of the contract; null for a map it does not know.
  static PlatformEvent? fromMap(Object? raw) {
    if (raw is! Map) return null;
    return switch (raw['event']) {
      'link' => LinkEvent._fromMap(raw),
      'hold' => HoldEvent._fromMap(raw),
      'log' => LogEvent._fromMap(raw),
      _ => null,
    };
  }
}

/// The network changed (`{event: link, state, kind, network}`).
final class LinkEvent extends PlatformEvent {
  const LinkEvent(this.link, {this.kind = 'unknown', this.network = ''});

  final Link link;
  final String kind;
  final String network;

  static LinkEvent? _fromMap(Map<Object?, Object?> map) {
    final link = _link(map['state']);
    if (link == null) return null;
    return LinkEvent(link, kind: _text(map['kind'], 'unknown'), network: _text(map['network'], ''));
  }

  @override
  bool operator ==(Object other) =>
      other is LinkEvent && other.link == link && other.kind == kind && other.network == network;

  @override
  int get hashCode => Object.hash(link, kind, network);

  @override
  String toString() => 'LinkEvent(${link.name}, $kind, $network)';
}

/// What happened to a hold.
enum HoldState { started, refused, ended }

/// A hold started, was refused or ended (`{event: hold, state, reason, why}`). [why] is cap,
/// limit, user, front or error.
final class HoldEvent extends PlatformEvent {
  const HoldEvent(this.state, {this.reason, this.why = ''});

  final HoldState state;
  final HoldReason? reason;
  final String why;

  static HoldEvent? _fromMap(Map<Object?, Object?> map) {
    final state = HoldState.values.asNameMap()[map['state']];
    if (state == null) return null;
    return HoldEvent(state, reason: HoldReason.values.asNameMap()[map['reason']], why: _text(map['why'], ''));
  }

  @override
  bool operator ==(Object other) =>
      other is HoldEvent && other.state == state && other.reason == reason && other.why == why;

  @override
  int get hashCode => Object.hash(state, reason, why);

  @override
  String toString() => 'HoldEvent(${state.name}, ${reason?.name}, $why)';
}

/// A line the native side wants in the app's log (`{event: log, text, atMs}`): the service and
/// background task lines, which would otherwise go to logcat or os_log alone. [at] is when the
/// native side wrote it; events queued while the app was frozen arrive late.
final class LogEvent extends PlatformEvent {
  const LogEvent(this.text, {this.at});

  final String text;
  final DateTime? at;

  static LogEvent? _fromMap(Map<Object?, Object?> map) {
    final text = map['text'];
    if (text is! String || text.isEmpty) return null;
    final ms = map['atMs'];
    return LogEvent(
      text.length > 160 ? text.substring(0, 160) : text,
      at: ms is num ? DateTime.fromMillisecondsSinceEpoch(ms.toInt(), isUtc: true) : null,
    );
  }

  @override
  bool operator ==(Object other) => other is LogEvent && other.text == text && other.at == at;

  @override
  int get hashCode => Object.hash(text, at);

  @override
  String toString() => 'LogEvent($text)';
}

Link? _link(Object? v) => Link.values.asNameMap()[v];

String _text(Object? v, String otherwise) => v is String ? v : otherwise;

/// What presence asks of the system. One instance for the app's life.
abstract class PresencePlatform {
  PresenceSystem get system;

  /// A wallet is open ([wanted]): take the platform's short grace when the app leaves, for at
  /// most [cap].
  Future<void> setLinger({required bool wanted, required Duration cap});

  /// The hold to run in the background, or none.
  Future<void> setHold(HoldWant? want);

  /// The relays are paused: the platform's grace may end.
  Future<void> release();

  /// The current values. Read on return: events queued while the app was frozen are stale.
  Future<PlatformSnapshot> state();

  /// Link and hold events; a broadcast stream.
  Stream<PlatformEvent> get events;
}

/// Desktop, web and tests: always in front, the network always up.
class NoPresencePlatform implements PresencePlatform {
  const NoPresencePlatform();

  @override
  PresenceSystem get system => PresenceSystem.desktop;

  @override
  Future<void> setLinger({required bool wanted, required Duration cap}) async {}

  @override
  Future<void> setHold(HoldWant? want) async {}

  @override
  Future<void> release() async {}

  @override
  Future<PlatformSnapshot> state() async => const PlatformSnapshot();

  @override
  Stream<PlatformEvent> get events => const Stream.empty();
}

/// The Android and iOS bridge (`PresenceBridge`).
class ChannelPresencePlatform implements PresencePlatform {
  ChannelPresencePlatform(this.system, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// The bridge for the device the app runs on; [NoPresencePlatform] off the phones.
  static PresencePlatform forThisDevice({DateTime Function()? now}) {
    if (kIsWeb) return const NoPresencePlatform();
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => ChannelPresencePlatform(PresenceSystem.android, now: now),
      TargetPlatform.iOS => ChannelPresencePlatform(PresenceSystem.ios, now: now),
      _ => const NoPresencePlatform(),
    };
  }

  static const methods = MethodChannel('epic_wallet/presence');
  static const eventChannel = EventChannel('epic_wallet/presence/events');

  @override
  final PresenceSystem system;
  final DateTime Function() _now;

  @override
  late final Stream<PlatformEvent> events = eventChannel
      .receiveBroadcastStream()
      .handleError((Object e) => logWarn('presence', 'event stream failed: ${e.runtimeType}'))
      .map(PlatformEvent.fromMap)
      .where((e) => e != null)
      .cast<PlatformEvent>();

  @override
  Future<void> setLinger({required bool wanted, required Duration cap}) =>
      _call<void>('setLinger', {'wanted': wanted, 'capMs': cap.inMilliseconds});

  @override
  Future<void> setHold(HoldWant? want) {
    if (want == null) return _call<void>('setHold', {'reason': null});
    final left = want.until.difference(_now());
    return _call<void>('setHold', {
      'reason': want.reason.name,
      'title': want.title,
      'text': want.text,
      'stop': want.stop,
      'channel': want.channel,
      'capMs': left.isNegative ? 0 : left.inMilliseconds,
    });
  }

  @override
  Future<void> release() => _call<void>('release');

  @override
  Future<PlatformSnapshot> state() async => PlatformSnapshot.fromMap(await _call<Object?>('state'));

  Future<T?> _call<T>(String method, [Object? args]) async {
    try {
      return await methods.invokeMethod<T>(method, args);
    } on MissingPluginException {
      // An older build without the bridge: nothing keeps the app running.
      return null;
    } on PlatformException catch (e) {
      logWarn('presence', '$method failed: ${e.code}');
      return null;
    }
  }
}

/// The bridge, replaced in main.dart on Android and iOS, and in tests.
final presencePlatformProvider = Provider<PresencePlatform>((ref) => const NoPresencePlatform());

/// The app's lifecycle for one owner. A plain observer rather than an AppLifecycleListener:
/// a wallet lock rebuilds providers, which can happen while the binding dispatches a
/// lifecycle change, and the binding still calls an observer removed during that dispatch.
class LifecycleWatch with WidgetsBindingObserver {
  LifecycleWatch._(this._onChange);

  final void Function(AppLifecycleState) _onChange;
  bool _gone = false;

  /// Null without a widgets binding (a plain unit test): no lifecycle.
  static LifecycleWatch? start(void Function(AppLifecycleState) onChange) {
    final WidgetsBinding binding;
    try {
      binding = WidgetsBinding.instance;
    } on Object {
      return null;
    }
    final watch = LifecycleWatch._(onChange);
    binding.addObserver(watch);
    return watch;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_gone) _onChange(state);
  }

  void dispose() {
    if (_gone) return;
    _gone = true;
    WidgetsBinding.instance.removeObserver(this);
  }
}
