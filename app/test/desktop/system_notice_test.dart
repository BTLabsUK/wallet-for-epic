// SPDX-License-Identifier: Apache-2.0
// The system notification never takes the app down. On Windows the vendored plugin
// (packages/flutter_local_notifications_windows) answers false where Windows has no notification
// platform (WPN_E_PLATFORM_UNAVAILABLE) instead of ending the process; the notifier then shows
// nothing, does not ask again, and the payment goes on.
import 'package:epic_wallet/src/desktop/app/system_notice.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Windows plugin with its native calls replaced: [initResult] is what the native `init`
/// answers; [showFails] makes the native `showNotification` answer false, which the plugin turns
/// into an exception.
class _FakeWindows extends FlutterLocalNotificationsWindows {
  _FakeWindows({this.initResult = true, this.initThrows = false, this.showFails = false});

  final bool initResult;
  final bool initThrows;
  final bool showFails;
  int inits = 0;
  int shows = 0;

  @override
  Future<bool> initialize({required WindowsInitializationSettings settings, DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse}) async {
    inits++;
    if (initThrows) throw StateError('init');
    return initResult;
  }

  @override
  Future<void> show({required int id, String? title, String? body, String? payload, WindowsNotificationDetails? notificationDetails}) async {
    shows++;
    if (showFails) throw Exception('Flutter Local Notifications could not show notification');
  }
}

Future<bool> _show(PluginSystemNotifier n) => n.show(title: 'Payment received', body: '0.002 EPIC', payload: 'tx-1', openLabel: 'Open');

void main() {
  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.windows);
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('a refused Windows init shows nothing and is not retried', () async {
    final fake = _FakeWindows(initResult: false);
    FlutterLocalNotificationsPlatform.instance = fake;
    final n = PluginSystemNotifier();
    expect(await _show(n), isFalse);
    expect(await _show(n), isFalse);
    expect(fake.inits, 1);
    expect(fake.shows, 0);
  });

  test('a throwing init shows nothing', () async {
    final fake = _FakeWindows(initThrows: true);
    FlutterLocalNotificationsPlatform.instance = fake;
    expect(await _show(PluginSystemNotifier()), isFalse);
    expect(fake.shows, 0);
  });

  test('a failed toast answers false and the next payment still tries', () async {
    final fake = _FakeWindows(showFails: true);
    FlutterLocalNotificationsPlatform.instance = fake;
    final n = PluginSystemNotifier();
    expect(await _show(n), isFalse);
    expect(await _show(n), isFalse);
    expect(fake.inits, 1);
    expect(fake.shows, 2);
  });

  test('a working platform shows the toast', () async {
    final fake = _FakeWindows();
    FlutterLocalNotificationsPlatform.instance = fake;
    expect(await _show(PluginSystemNotifier()), isTrue);
    expect(fake.shows, 1);
  });
}
