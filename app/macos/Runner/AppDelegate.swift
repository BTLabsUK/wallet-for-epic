import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  // epic:, epiccash: and epic-signin: links (CFBundleURLTypes in Info.plist): a cold start's arrive
  // before the window and its channel exist, and wait in IncomingLink.shared for Dart's takePending.
  override func application(_ application: NSApplication, open urls: [URL]) {
    for url in urls where ["epic", "epiccash", "epic-signin"].contains(url.scheme?.lowercased()) {
      IncomingLink.shared.deliver(url.absoluteString)
    }
  }
}

/// Invite links another app opened, handed to Dart on `epic_wallet/incoming_link`
/// (lib/src/invite_links.dart) as the iOS runner does: `link` with the text while Dart listens,
/// else held as the one pending link for `takePending`.
final class IncomingLink: NSObject {
  static let shared = IncomingLink()
  // An epiccash://invoice/ link's cap; Dart holds other links to 4096 (incoming_link.dart).
  private static let maxLinkChars = 8192
  private var channel: FlutterMethodChannel?
  private var pending: String?

  func attach(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "epic_wallet/incoming_link", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "takePending" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(self?.pending)
      self?.pending = nil
    }
    self.channel = channel
  }

  func deliver(_ link: String) {
    guard link.count <= Self.maxLinkChars else { return }
    pending = link
    channel?.invokeMethod("link", arguments: link) { [weak self] reply in
      // Dart took it unless the call failed or nothing listens yet.
      if reply is FlutterError || (reply as? NSObject) === FlutterMethodNotImplemented {
        return
      }
      if self?.pending == link { self?.pending = nil }
    }
  }
}

/// The app from before the rename ("Epic Cash Desktop.app", one of our old bundle ids) left in
/// /Applications or ~/Applications next to this one, on `epic_wallet/old_app`
/// (lib/src/desktop/app/old_app_offer.dart). `find` gives its path or nil; `trash` checks again
/// and moves it to the Bin, never deletes it. The data folder is not touched.
enum OldApp {
  private static let bundleName = "Epic Cash Desktop.app"
  private static let oldIds: Set<String> = ["uk.btlabs.epiccash.desktop", "uk.btlabs.epiccashwallet.macos"]
  private static var channel: FlutterMethodChannel?

  static func attach(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "epic_wallet/old_app", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "find":
        result(OldApp.find()?.path)
      case "trash":
        guard let path = call.arguments as? String else {
          result("refused")
          return
        }
        result(OldApp.trash(path))
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    OldApp.channel = channel
  }

  /// /Applications and ~/Applications.
  private static func folders() -> [URL] {
    return [
      URL(fileURLWithPath: "/Applications", isDirectory: true),
      FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Applications", isDirectory: true),
    ].map { $0.resolvingSymlinksInPath().standardizedFileURL }
  }

  /// The two places the old app can be: /Applications/Epic Cash Desktop.app and
  /// ~/Applications/Epic Cash Desktop.app.
  private static func candidates() -> [URL] {
    return folders().map { $0.appendingPathComponent(bundleName, isDirectory: true).standardizedFileURL }
  }

  private static func find() -> URL? {
    return candidates().first(where: isOld)
  }

  /// True when [url] is a real folder (not a link) whose Info.plist has one of our old bundle
  /// ids, is not this running app, and is not running now; and this app is itself installed in
  /// one of the two folders (not opened from the DMG or a translocated copy), so the user is
  /// never left with no app installed.
  private static func isOld(_ url: URL) -> Bool {
    let me = Bundle.main.bundleURL.resolvingSymlinksInPath().standardizedFileURL
    let myFolder = me.deletingLastPathComponent().standardizedFileURL.path
    guard folders().contains(where: { $0.path == myFolder }) else { return false }
    guard let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
          let type = attrs[.type] as? FileAttributeType,
          type == .typeDirectory else {
      return false
    }
    guard url.resolvingSymlinksInPath().standardizedFileURL.path != me.path else { return false }
    let plist = url.appendingPathComponent("Contents/Info.plist", isDirectory: false)
    guard let info = NSDictionary(contentsOf: plist),
          let id = info["CFBundleIdentifier"] as? String,
          oldIds.contains(id) else {
      return false
    }
    return NSRunningApplication.runningApplications(withBundleIdentifier: id).isEmpty
  }

  /// "ok" when moved to the Bin, "refused" when [path] is not one of the candidates or no longer
  /// passes [isOld], "failed" when the move failed (the app stays where it is).
  private static func trash(_ path: String) -> String {
    let url = URL(fileURLWithPath: path, isDirectory: true).standardizedFileURL
    guard candidates().contains(where: { $0.path == url.path }), isOld(url) else {
      return "refused"
    }
    do {
      try FileManager.default.trashItem(at: url, resultingItemURL: nil)
      return "ok"
    } catch {
      NSLog("old app not moved to the Bin: %@", error.localizedDescription)
      return "failed"
    }
  }
}

/// Password fields read as AXSecureTextField and never give their text to accessibility, as
/// NSSecureTextField does.
///
/// Engine gap (Flutter 3.47.5, shell/platform/darwin/macos/framework/Source/): an obscured
/// TextField is edited through FlutterTextInputPlugin, an NSTextView that `setClient` marks
/// `contentType = NSTextContentTypePassword` (FlutterTextInputPlugin.mm ~l.106-125, l.432).
/// `updateTextAndSelection` (l.623) copies the real text into that NSTextView's string or, with
/// accessibility on, into FlutterTextField's stringValue through `updateString:withSelection:`
/// (FlutterTextInputSemanticsObject.mm l.80). Neither is marked secure (the common bridge never
/// sets ax State kProtected), so any app with Accessibility permission reads the password as
/// AXValue. With accessibility on, FlutterTextField's `startEditing` (l.111) makes the plugin its
/// field editor, and AppKit then gives the plugin the field's contentType, which is nil.
///
/// This copies the plugin's contentType to FlutterTextField before `startEditing`, so the mark
/// survives, and while it is .password hands both views bullets of the same UTF-16 length
/// instead of the text; both report subrole AXSecureTextField. Editing is unaffected: the
/// engine edits its own text model, and neither view is drawn (Flutter draws the field;
/// FlutterTextField sits below the FlutterView). The macOS engine ignores TextInput.updateConfig,
/// so after Show the field stays masked until it is focused again. A missing class or method
/// leaves things as they are. Never log a field's text here.
enum SecureFieldAccessibility {
  private static var installed = false
  private static var pluginClass: AnyClass?

  static func install() {
    guard !installed else { return }
    installed = true
    guard let plugin = NSClassFromString("FlutterTextInputPlugin"),
          plugin.isSubclass(of: NSTextView.self),
          let field = NSClassFromString("FlutterTextField"),
          field.isSubclass(of: NSTextField.self) else {
      NSLog("secure field accessibility: Flutter text input classes not found, not installed")
      return
    }
    pluginClass = plugin
    keepContentType(field)
    maskPluginString(plugin)
    maskFieldString(field)
    secureSubrole(plugin)
  }

  /// True for the Flutter plugin while it edits an obscured field.
  private static func isSecurePlugin(_ object: AnyObject?) -> Bool {
    guard let view = object as? NSTextView, let cls = pluginClass, view.isKind(of: cls) else {
      return false
    }
    return view.contentType == .password
  }

  private static func bullets(_ text: NSString) -> NSString {
    return String(repeating: "\u{2022}", count: text.length) as NSString
  }

  /// Replaces [name] on [cls] with [make]'s block, which gets the original implementation (the
  /// class's own, or the inherited one when the class has none). Skips a missing selector or one
  /// whose type encoding is not [types], so a changed signature cannot crash.
  private static func replace(_ cls: AnyClass, _ name: String, types: String, _ make: (IMP) -> AnyObject) {
    let selector = NSSelectorFromString(name)
    guard let method = class_getInstanceMethod(cls, selector),
          let encoding = method_getTypeEncoding(method),
          String(cString: encoding).filter({ !$0.isNumber }) == types else { return }
    let original = method_getImplementation(method)
    class_replaceMethod(cls, selector, imp_implementationWithBlock(make(original)), encoding)
  }

  /// `self.string = text`, used when accessibility is off.
  private static func maskPluginString(_ plugin: AnyClass) {
    typealias SetString = @convention(c) (AnyObject, Selector, NSString) -> Void
    let name = "setString:"
    replace(plugin, name, types: "v@:@") { imp in
      let original = unsafeBitCast(imp, to: SetString.self)
      let selector = NSSelectorFromString(name)
      let block: @convention(block) (AnyObject, NSString) -> Void = { obj, text in
        original(obj, selector, isSecurePlugin(obj) ? bullets(text) : text)
      }
      return unsafeBitCast(block, to: AnyObject.self)
    }
  }

  /// `[_client updateString:text withSelection:selection]`, used when accessibility is on.
  private static func maskFieldString(_ field: AnyClass) {
    typealias Update = @convention(c) (AnyObject, Selector, NSString, NSRange) -> Void
    let name = "updateString:withSelection:"
    replace(field, name, types: "v@:@{_NSRange=QQ}") { imp in
      let original = unsafeBitCast(imp, to: Update.self)
      let selector = NSSelectorFromString(name)
      let block: @convention(block) (AnyObject, NSString, NSRange) -> Void = { obj, text, selection in
        let secure = (obj as? NSTextField)?.contentType == .password
        original(obj, selector, secure ? bullets(text) : text, selection)
      }
      return unsafeBitCast(block, to: AnyObject.self)
    }
  }

  /// Before `startEditing`, gives FlutterTextField the plugin's contentType (set by `setClient`
  /// for the field now focused), so AppKit hands it back to the plugin as its field editor, and
  /// the matching subrole. The field's editor is always the plugin (FlutterTextFieldCell's
  /// `fieldEditorForView:`).
  private static func keepContentType(_ field: AnyClass) {
    typealias Start = @convention(c) (AnyObject, Selector) -> Void
    let name = "startEditing"
    replace(field, name, types: "v@:") { imp in
      let original = unsafeBitCast(imp, to: Start.self)
      let selector = NSSelectorFromString(name)
      let block: @convention(block) (AnyObject) -> Void = { obj in
        if let f = obj as? NSTextField,
           let editor = (f.cell as? NSTextFieldCell)?.fieldEditor(for: f),
           let cls = pluginClass, editor.isKind(of: cls) {
          f.contentType = editor.contentType
          f.setAccessibilitySubrole(editor.contentType == .password ? .secureTextField : nil)
        }
        original(obj, selector)
      }
      return unsafeBitCast(block, to: AnyObject.self)
    }
  }

  /// The plugin's subrole and role description, in the protocol and the older attribute API.
  private static func secureSubrole(_ plugin: AnyClass) {
    typealias Getter = @convention(c) (AnyObject, Selector) -> AnyObject?
    typealias AttributeGetter = @convention(c) (AnyObject, Selector, NSString) -> AnyObject?
    let subrole = NSAccessibility.Subrole.secureTextField.rawValue as NSString
    let description = NSAccessibility.Role.textField.description(with: .secureTextField) as NSString?
    for (name, secure) in [("accessibilitySubrole", subrole), ("accessibilityRoleDescription", description)] {
      replace(plugin, name, types: "@@:") { imp in
        let original = unsafeBitCast(imp, to: Getter.self)
        let selector = NSSelectorFromString(name)
        let block: @convention(block) (AnyObject) -> AnyObject? = { obj in
          let value = original(obj, selector)
          return isSecurePlugin(obj) ? ((secure as AnyObject?) ?? value) : value
        }
        return unsafeBitCast(block, to: AnyObject.self)
      }
    }
    let name = "accessibilityAttributeValue:"
    replace(plugin, name, types: "@@:@") { imp in
      let original = unsafeBitCast(imp, to: AttributeGetter.self)
      let selector = NSSelectorFromString(name)
      let block: @convention(block) (AnyObject, NSString) -> AnyObject? = { obj, attribute in
        let value = original(obj, selector, attribute)
        guard isSecurePlugin(obj) else { return value }
        switch attribute as String {
        case NSAccessibility.Attribute.subrole.rawValue: return subrole
        case NSAccessibility.Attribute.roleDescription.rawValue: return (description as AnyObject?) ?? value
        default: return value
        }
      }
      return unsafeBitCast(block, to: AnyObject.self)
    }
  }
}
