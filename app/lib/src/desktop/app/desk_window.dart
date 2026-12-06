// SPDX-License-Identifier: Apache-2.0
/// The app's own window: no system title bar, so the title bar (title_bar.dart) moves, sizes and
/// closes it through this. The OS keeps what it can: Windows the frame, shadow, rounding and
/// snapping; Linux has no frame at all once the title is hidden, so the app draws a border and
/// resize edges ([DeskWindowFrame]).
library;

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nativeapi/nativeapi.dart' show Application;
import 'package:screen_retriever/screen_retriever.dart' show DisplayManager;
import 'package:window_manager/window_manager.dart';

/// Which window controls the bar draws: Windows' three on the right, round GNOME-style ones,
/// or room for the macOS traffic lights on the left (the system draws those).
enum DeskWindowStyle { windows, linux, mac }

/// The style of this computer; the tests and the tour shots run as Linux.
DeskWindowStyle get deskWindowStyle => switch (defaultTargetPlatform) {
  TargetPlatform.windows => DeskWindowStyle.windows,
  TargetPlatform.macOS => DeskWindowStyle.mac,
  _ => DeskWindowStyle.linux,
};

/// What the bar shows of the window.
@immutable
class DeskWindowState {
  const DeskWindowState({this.maximized = false, this.focused = true});

  final bool maximized;

  /// False while another window has the focus: the bar and the page dim.
  final bool focused;

  DeskWindowState copyWith({bool? maximized, bool? focused}) =>
      DeskWindowState(maximized: maximized ?? this.maximized, focused: focused ?? this.focused);

  @override
  bool operator ==(Object other) => other is DeskWindowState && other.maximized == maximized && other.focused == focused;

  @override
  int get hashCode => Object.hash(maximized, focused);
}

/// The window behind the bar. [DeskWindow.none] does nothing: tests, the tour, the web build.
class DeskWindow {
  const DeskWindow();

  static const DeskWindow none = DeskWindow();

  /// The app draws the controls (the system title bar is hidden).
  bool get frameless => false;

  /// The app draws the border and the resize edges too (Linux: no frame from the system).
  bool get drawsFrame => false;

  ValueListenable<DeskWindowState> get state => _still;
  static final _still = ValueNotifier(const DeskWindowState());

  Future<void> minimize() async {}
  Future<void> toggleMaximize() async {}

  /// Moves the window with the pointer that is down now (the system does the rest: snapping,
  /// Wayland's compositor-driven move).
  Future<void> startDragging() async {}
  Future<void> startResizing(ResizeEdge edge) async {}

  /// The system's window menu (Windows: Alt+Space's menu) where the bar was right-clicked.
  Future<void> systemMenu() async {}

  /// Where the maximise button is, for Windows 11's snap layouts flyout (logical pixels of the
  /// window's client area). The system then sends the button's hover and click on to Flutter.
  void maximizeButtonAt(Rect logical) {}

  /// Called when the system asks the window to close (✕ of the taskbar, Alt+F4, the window
  /// menu); the app decides (close_guard.dart).
  set onCloseRequested(Future<void> Function()? run) {}

  /// Ends the process's window for good, after the app said yes.
  Future<void> destroy() async {}

  /// Hides the window, the process going on: the node syncs on in the tray (desk_tray.dart).
  Future<void> hide() async {}

  /// Shows the window again, in front.
  Future<void> show() async {}

  /// False while the window is hidden; a second start of the app shows it too.
  ValueListenable<bool> get visible => _shown;
  static final _shown = ValueNotifier(true);
}

/// The screenshot tour's window: the bar draws the window controls as on a real window, and
/// nothing moves.
class PictureDeskWindow extends DeskWindow {
  const PictureDeskWindow();

  @override
  bool get frameless => true;
}

/// The window the bar drives; main_desktop.dart puts in the real one.
final deskWindowProvider = Provider<DeskWindow>((ref) => DeskWindow.none);

/// The app's window, looked up once: later lookups could find a dialog or the tray's menu in
/// front. Null on the web, in tests and when the system has none.
Window? deskAppWindow() {
  if (kIsWeb) return null;
  try {
    return _appWindow ??= WindowManager.instance.getCurrent();
  } catch (_) {
    return null;
  }
}

Window? _appWindow;

/// macOS: the system keeps its title bar and closing; the app follows the focus, so a payment
/// that arrives while another app is in front gets the system's notification, and a click on it
/// brings the window forward.
class MacDeskWindow extends DeskWindow {
  MacDeskWindow._(this._window);

  /// One not tied to a window: the tests call its event methods.
  @visibleForTesting
  factory MacDeskWindow.detached() => MacDeskWindow._(null);

  /// Null on any other platform.
  static Future<MacDeskWindow?> init() async {
    if (kIsWeb || !Platform.isMacOS) return null;
    final window = deskAppWindow();
    if (window == null) return null;
    final w = MacDeskWindow._(window);
    window.addListener((e) {
      if (e is WindowFocusedEvent) w.onWindowFocus();
      if (e is WindowBlurredEvent) w.onWindowBlur();
    });
    w._state.value = DeskWindowState(focused: window.isFocused);
    return w;
  }

  final Window? _window;
  final _state = ValueNotifier(const DeskWindowState());

  @override
  ValueListenable<DeskWindowState> get state => _state;

  @override
  Future<void> show() async {
    _window?.show();
    _window?.focus();
  }

  void onWindowFocus() => _state.value = _state.value.copyWith(focused: true);

  void onWindowBlur() => _state.value = _state.value.copyWith(focused: false);
}

/// The real window, through window_manager. Call [init] before the first frame.
class SystemDeskWindow extends DeskWindow {
  SystemDeskWindow._(this._window);

  static SystemDeskWindow? _instance;

  /// Hides the system title bar and takes over closing. Null where the app keeps the system's
  /// title bar (macOS for now, any other platform) or there is no window.
  static Future<SystemDeskWindow?> init() async {
    if (kIsWeb || !(Platform.isWindows || Platform.isLinux)) return null;
    if (_instance case final w?) return w;
    final window = deskAppWindow();
    if (window == null) return null;
    final w = _instance = SystemDeskWindow._(window);
    window
      ..titleBarStyle = TitleBarStyle.hidden
      ..isWindowControlButtonsVisible = false;
    // Every close the system asks for comes to _closeRequested, so a send is never cut off.
    window.addListener(w._event);
    w._state.value = DeskWindowState(maximized: window.isMaximized, focused: window.isFocused);
    return w;
  }

  final Window _window;
  final _state = ValueNotifier(const DeskWindowState());
  final _visible = ValueNotifier(true);
  Future<void> Function()? _onClose;
  bool _destroying = false;

  @override
  bool get frameless => true;

  @override
  bool get drawsFrame => Platform.isLinux;

  @override
  ValueListenable<DeskWindowState> get state => _state;

  @override
  set onCloseRequested(Future<void> Function()? run) => _onClose = run;

  @override
  Future<void> minimize() async => _window.minimize();

  @override
  Future<void> toggleMaximize() async {
    if (_window.isMaximized) {
      _window.unmaximize();
    } else {
      _window.maximize();
    }
  }

  @override
  Future<void> startDragging() async => _window.startDragging();

  @override
  Future<void> startResizing(ResizeEdge edge) async => _window.startResizing(edge);

  @override
  Future<void> systemMenu() async {
    if (!Platform.isWindows || !Window.isSystemMenuSupported()) return;
    final cursor = DisplayManager.instance.getCursorPosition().toOffset();
    final content = _window.contentBounds.toRect();
    _window.showSystemMenu((cursor - content.topLeft).toNative());
  }

  Rect? _maxButton;

  @override
  void maximizeButtonAt(Rect logical) {
    if (!Platform.isWindows || logical == _maxButton) return;
    if (_window.setMaximizeButtonBounds(logical.toNative())) _maxButton = logical;
  }

  @override
  Future<void> destroy() async {
    _destroying = true;
    if (!Window.isCloseSupported() || !_window.close()) Application.instance.quit(0);
  }

  @override
  ValueListenable<bool> get visible => _visible;

  @override
  Future<void> hide() async {
    _window.hide();
    _visible.value = false;
  }

  @override
  Future<void> show() async {
    _window.show();
    _window.focus();
    _visible.value = true;
  }

  void _event(WindowEvent e) {
    switch (e) {
      case WindowCloseRequestedEvent(:final request):
        if (_destroying) return;
        request.cancel();
        final run = _onClose;
        unawaited(run == null ? destroy() : run());
      case WindowFocusedEvent():
        // The runner shows the window for a second start: no event says so, the focus follows.
        _visible.value = _window.isVisible;
        _state.value = _state.value.copyWith(focused: true);
      case WindowBlurredEvent():
        _state.value = _state.value.copyWith(focused: false);
      case WindowMaximizedEvent():
        _state.value = _state.value.copyWith(maximized: true);
      // An unmaximise, a restore from the taskbar, a snap from the flyout or an edge: read it back.
      case WindowRestoredEvent() || WindowResizedEvent():
        _visible.value = _window.isVisible;
        _state.value = _state.value.copyWith(maximized: _window.isMaximized);
      default:
    }
  }
}
