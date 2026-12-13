import Flutter
import Network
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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PresenceBridge") {
      PresenceBridge.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "MomentSound") {
      MomentSound.register(with: registrar)
    }
  }
}

/// The platform side of lib/src/presence/ (`epic_wallet/presence`, events on
/// `epic_wallet/presence/events`): network state and the background grace.
///
/// iOS suspends an app about 5 s after it leaves the screen; `beginBackgroundTask` stretches
/// that to about 30 s, not guaranteed. While a wallet is open (`setLinger`), leaving takes that
/// task so Dart can pause the relays cleanly; `release` or the expiry ends it. There is no
/// mechanism for a longer hold, so `setHold` is accepted and ignored.
///
/// `NWPathMonitor` gives the link state; it is a reconnect hint, iOS has no blocked state.
final class PresenceBridge: NSObject, FlutterPlugin, FlutterStreamHandler {
  private let monitor = NWPathMonitor()
  private let queue = DispatchQueue(label: "uk.btlabs.btwallet.presence", qos: .utility)
  private var sink: FlutterEventSink?
  /// The last link values sent; nil until the monitor's first path.
  private var last: Link?
  private var lingerWanted = false
  /// The reason of the hold Dart wants now (`setHold`), nil for none. iOS has no hold of its
  /// own; the reason goes with the grace's end so Dart can tell which want it cut short.
  private var holdReason: String?
  private var task: UIBackgroundTaskIdentifier = .invalid
  private var startedAt: Date?
  /// Lines written while Dart did not listen; the oldest go past 20.
  private var backlog: [[String: Any]] = []

  private struct Link: Equatable {
    let state: String
    let kind: String
    let network: String
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = PresenceBridge()
    let methods = FlutterMethodChannel(
      name: "epic_wallet/presence", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(instance, channel: methods)
    let events = FlutterEventChannel(
      name: "epic_wallet/presence/events", binaryMessenger: registrar.messenger())
    events.setStreamHandler(instance)
    let center = NotificationCenter.default
    center.addObserver(
      instance, selector: #selector(didEnterBackground),
      name: UIApplication.didEnterBackgroundNotification, object: nil)
    center.addObserver(
      instance, selector: #selector(willEnterForeground),
      name: UIApplication.willEnterForegroundNotification, object: nil)
    instance.watch()
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "setLinger":
      let args = call.arguments as? [String: Any]
      lingerWanted = args?["wanted"] as? Bool ?? false
      if !lingerWanted { end("not wanted") }
      result(nil)
    case "setHold":
      // No background mechanism longer than the grace exists without a push service: only the
      // reason is kept, for the event when the grace expires.
      holdReason = (call.arguments as? [String: Any])?["reason"] as? String
      result(nil)
    case "release":
      end("released")
      result(nil)
    case "state":
      let link = last ?? Self.link(of: monitor.currentPath)
      result([
        "link": link.state, "kind": link.kind, "network": link.network,
        "hold": task == .invalid ? "none" : "linger",
      ])
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    sink = events
    let waiting = backlog
    backlog = []
    for line in waiting { events(line) }
    return nil
  }

  /// A line for os_log and, as the event `log`, for the app's log (the support report). Main
  /// thread only, like every channel call.
  private func note(_ text: String) {
    NSLog("Presence: %@", text)
    let line: [String: Any] = [
      "event": "log", "text": text, "atMs": Int(Date().timeIntervalSince1970 * 1000),
    ]
    if let sink = sink {
      sink(line)
    } else {
      backlog.append(line)
      if backlog.count > 20 { backlog.removeFirst() }
    }
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    return nil
  }

  // MARK: network

  private func watch() {
    monitor.pathUpdateHandler = { [weak self] path in
      let link = PresenceBridge.link(of: path)
      // Flutter channels are main-thread only.
      DispatchQueue.main.async { self?.update(link) }
    }
    monitor.start(queue: queue)
  }

  private func update(_ link: Link) {
    guard link != last else { return }
    last = link
    sink?([
      "event": "link", "state": link.state, "kind": link.kind, "network": link.network,
    ])
  }

  private static func link(of path: NWPath) -> Link {
    guard path.status == .satisfied else {
      return Link(state: "lost", kind: "unknown", network: "")
    }
    let kind: String
    if path.usesInterfaceType(.wifi) {
      kind = "wifi"
    } else if path.usesInterfaceType(.cellular) {
      kind = "cellular"
    } else if path.usesInterfaceType(.wiredEthernet) {
      kind = "ethernet"
    } else if path.usesInterfaceType(.other) {
      kind = "other"
    } else {
      kind = "unknown"
    }
    // The list is in order of preference; only the first names the network in use, so a second
    // interface coming up (mobile data while on Wi-Fi) does not change the id.
    let network = path.availableInterfaces.first?.name ?? ""
    return Link(state: "up", kind: kind, network: network)
  }

  // MARK: background grace

  @objc private func didEnterBackground() {
    if lingerWanted {
      begin()
    } else {
      note("entered background: no grace wanted")
    }
  }

  @objc private func willEnterForeground() {
    end("in front")
  }

  private func begin() {
    guard task == .invalid else { return }
    startedAt = Date()
    task = UIApplication.shared.beginBackgroundTask(withName: "Presence") { [weak self] in
      self?.expire()
    }
    note("background task begin (grace about 30 s, not guaranteed)")
  }

  /// iOS is about to suspend the app. The task ends here at once, as Apple requires: iOS kills
  /// an app that still holds an expired task. Dart gets no time to pause the relays before
  /// the suspension; it may read the event only when the app runs again, and the return
  /// reconnects them. The event names the hold Dart wanted, if any.
  private func expire() {
    guard task != .invalid else { return }
    note("background task expiry: iOS is about to suspend the app")
    var event: [String: Any] = ["event": "hold", "state": "ended", "why": "limit"]
    if let reason = holdReason { event["reason"] = reason }
    sink?(event)
    end("expired")
  }

  private func end(_ why: String) {
    guard task != .invalid else { return }
    let held = startedAt.map { Date().timeIntervalSince($0) } ?? 0
    note(String(format: "background task end (%@) after %.1f s", why, held))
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

/// Payment and sign-in links (epic:, epiccash:, epic-signin:; CFBundleURLTypes in Info.plist)
/// another app opened, handed to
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
    return scheme == "epic" || scheme == "epiccash" || scheme == "epic-signin"
  }
}
