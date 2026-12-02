import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if #available(iOS 26.0, *) { WindowControlsProbe.install() }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SecureScreen") {
      SecureScreen.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "IncomingLink") {
      IncomingLink.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "OpenBrowser") {
      OpenBrowser.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SendWait") {
      SendWait.register(with: registrar)
    }
  }
}

/// A sent payment waits for the recipient's answer (`epic_wallet/send_wait`,
/// lib/src/send_wait.dart): while it does, going to the background asks iOS for a background
/// task (`beginBackgroundTask`, about 30 seconds), so the wallet's collect loop keeps running
/// and an answer that comes meanwhile finishes the payment. The task ends when Dart says
/// nothing waits, when the app comes back, or when iOS's time runs out.
final class SendWait: NSObject, FlutterPlugin {
  private var waiting = false
  private var task: UIBackgroundTaskIdentifier = .invalid
  private var startedAt: Date?

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "epic_wallet/send_wait", binaryMessenger: registrar.messenger())
    let plugin = SendWait()
    registrar.addMethodCallDelegate(plugin, channel: channel)
    let center = NotificationCenter.default
    center.addObserver(
      plugin, selector: #selector(didEnterBackground),
      name: UIApplication.didEnterBackgroundNotification, object: nil)
    center.addObserver(
      plugin, selector: #selector(willEnterForeground),
      name: UIApplication.willEnterForegroundNotification, object: nil)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "prepare":
      // Nothing to ask for on iOS.
      result(nil)
    case "setWaiting":
      let args = call.arguments as? [String: Any]
      waiting = args?["waiting"] as? Bool ?? false
      if !waiting {
        end("nothing waits")
      } else if UIApplication.shared.applicationState == .background {
        begin()
      }
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  @objc private func didEnterBackground() {
    if waiting { begin() }
  }

  @objc private func willEnterForeground() {
    end("in front")
  }

  private func begin() {
    guard task == .invalid else { return }
    startedAt = Date()
    task = UIApplication.shared.beginBackgroundTask(withName: "SendWait") { [weak self] in
      self?.end("expired")
    }
    let left = UIApplication.shared.backgroundTimeRemaining
    NSLog("SendWait: background task started, %.0f s left", left > 1e6 ? -1 : left)
  }

  private func end(_ why: String) {
    guard task != .invalid else { return }
    let held = startedAt.map { Date().timeIntervalSince($0) } ?? 0
    NSLog("SendWait: background task ended (%@) after %.1f s", why, held)
    UIApplication.shared.endBackgroundTask(task)
    task = .invalid
    startedAt = nil
  }
}

/// An announcement's link (`epic_wallet/browser`, method `open`): https only, opened in the
/// system browser on a tap in the app.
final class OpenBrowser: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "epic_wallet/browser", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(OpenBrowser(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "open" else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard let text = call.arguments as? String, let url = URL(string: text),
      url.scheme == "https", let host = url.host, !host.isEmpty
    else {
      result(false)
      return
    }
    UIApplication.shared.open(url, options: [:]) { opened in result(opened) }
  }
}

/// Covers the app's windows while the app is inactive, so the app switcher's snapshot never
/// shows a recovery phrase or a payment QR. Dart turns it on with `setSecure` (the payment QR)
/// or `hidePreview` (the phrase screens, which allow screenshots); iOS cannot block a
/// screenshot either way (`epic_wallet/secure_screen`, lib/src/secure_screen.dart).
final class SecureScreen: NSObject, FlutterPlugin {
  private var secure = false
  private var covers: [UIView] = []

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = SecureScreen()
    let channel = FlutterMethodChannel(
      name: "epic_wallet/secure_screen", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(instance, channel: channel)
    let center = NotificationCenter.default
    center.addObserver(
      instance, selector: #selector(cover), name: UIScene.willDeactivateNotification, object: nil)
    center.addObserver(
      instance, selector: #selector(uncover), name: UIScene.didActivateNotification, object: nil)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    if call.method == "openAppSettings" {
      guard let url = URL(string: UIApplication.openSettingsURLString) else {
        result(false)
        return
      }
      UIApplication.shared.open(url, options: [:]) { opened in result(opened) }
      return
    }
    if call.method == "keepScreenOn" {
      UIApplication.shared.isIdleTimerDisabled = (call.arguments as? Bool) == true
      result(nil)
      return
    }
    guard call.method == "setSecure" || call.method == "hidePreview" else {
      result(FlutterMethodNotImplemented)
      return
    }
    secure = (call.arguments as? Bool) == true
    if !secure { uncover() }
    result(nil)
  }

  @objc private func cover() {
    guard secure, covers.isEmpty else { return }
    for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
      for window in scene.windows where !window.isHidden {
        let view = UIView(frame: window.bounds)
        view.backgroundColor = .systemBackground
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        window.addSubview(view)
        covers.append(view)
      }
    }
  }

  @objc private func uncover() {
    covers.forEach { $0.removeFromSuperview() }
    covers.removeAll()
  }
}

/// Payment links (epic:, epiccash:; CFBundleURLTypes in Info.plist) another app opened, handed to
/// Dart on `epic_wallet/incoming_link` (lib/src/scan/incoming_link.dart) as MainActivity.kt does:
/// `link` with the text while Dart listens, else held as the one pending link for `takePending`.
final class IncomingLink: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate {
  private var channel: FlutterMethodChannel?
  private var pending: String?

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = IncomingLink()
    let channel = FlutterMethodChannel(
      name: "epic_wallet/incoming_link", binaryMessenger: registrar.messenger())
    instance.channel = channel
    registrar.addMethodCallDelegate(instance, channel: channel)
    registrar.addSceneDelegate(instance)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "takePending" else {
      result(FlutterMethodNotImplemented)
      return
    }
    result(pending)
    pending = nil
  }

  func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    // A cold start from a link: Dart asks with takePending once it listens.
    for context in connectionOptions?.urlContexts ?? [] where Self.isPaymentLink(context.url) {
      pending = context.url.absoluteString
    }
    return false
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    var handled = false
    for context in URLContexts where Self.isPaymentLink(context.url) {
      deliver(context.url.absoluteString)
      handled = true
    }
    return handled
  }

  private func deliver(_ link: String) {
    pending = link
    channel?.invokeMethod("link", arguments: link) { [weak self] reply in
      // Dart took it unless the call failed or nothing listens yet.
      if reply is FlutterError || (reply as? NSObject) === FlutterMethodNotImplemented {
        return
      }
      if self?.pending == link { self?.pending = nil }
    }
  }

  private static func isPaymentLink(_ url: URL) -> Bool {
    let scheme = url.scheme?.lowercased()
    return scheme == "epic" || scheme == "epiccash"
  }
}
