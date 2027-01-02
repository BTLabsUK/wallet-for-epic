import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var hiddenAtLaunch = false

  override func awakeFromNib() {
    SecureFieldAccessibility.install()
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    IncomingLink.shared.attach(flutterViewController.engine.binaryMessenger)
    OldApp.attach(flutterViewController.engine.binaryMessenger)
    Keychain.attach(flutterViewController.engine.binaryMessenger)
    TouchId.attach(flutterViewController.registrar(forPlugin: "TouchId"))

    super.awakeFromNib()
  }

  // Hidden until the app has sized and placed it (lib/src/desktop/app/window_placement.dart
  // shows it), so the window never opens at the default size and then jumps.
  // Only the first time: the app's own show orders it front again.
  override public func order(_ place: NSWindow.OrderingMode, relativeTo otherWin: Int) {
    super.order(place, relativeTo: otherWin)
    if !hiddenAtLaunch {
      hiddenAtLaunch = true
      setIsVisible(false)
    }
  }
}
