import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {

}

/// Keeps the app's content clear of the window's buttons on an iPad.
///
/// iPadOS 26 and later draw the close, minimise and full-screen buttons over the top left corner
/// of an app that runs in a window. The safe area does not cover them, so a page's title or its
/// Back button ends up under them. UIKit says how far down content must start to clear that
/// corner; the difference to the safe area goes to the Flutter view as an additional safe area
/// inset, which Flutter reports as padding like the status bar. Full screen, the difference is
/// zero.
///
/// The probe fills the window and is measured in place of the Flutter view: the inset set on the
/// view controller never feeds back into the measurement.
@available(iOS 26.0, *)
final class WindowControlsProbe: UIView {
  /// Puts a probe in each window of an iPad as it becomes the key window. FlutterSceneDelegate
  /// owns the scene's callbacks, so the window is taken from the notification.
  static func install() {
    guard UIDevice.current.userInterfaceIdiom == .pad else { return }
    NotificationCenter.default.addObserver(
      forName: UIWindow.didBecomeKeyNotification, object: nil, queue: .main
    ) { note in
      guard let window = note.object as? UIWindow, window.rootViewController is FlutterViewController,
        !window.subviews.contains(where: { $0 is WindowControlsProbe })
      else { return }
      let probe = WindowControlsProbe(frame: window.bounds)
      probe.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      probe.isUserInteractionEnabled = false
      window.insertSubview(probe, at: 0)
    }
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    update()
  }

  override func safeAreaInsetsDidChange() {
    super.safeAreaInsetsDidChange()
    setNeedsLayout()
  }

  private func update() {
    guard let root = window?.rootViewController else { return }
    let clear = layoutGuide(for: .safeArea(cornerAdaptation: .vertical)).layoutFrame.minY
    let extra = max(0, clear - safeAreaInsets.top)
    if abs(root.additionalSafeAreaInsets.top - extra) > 0.5 {
      root.additionalSafeAreaInsets.top = extra
    }
  }
}
