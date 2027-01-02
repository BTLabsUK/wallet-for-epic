import Cocoa
import FlutterMacOS
import Security

/// The login keychain for `lib/src/mac_keychain.dart`, on `epic_wallet/keychain`. An error's code
/// is the OSStatus. No value is ever logged.
///
/// `ask` false: macOS shows no dialog, and a call that would need one answers -25308. The switch
/// for that (SecKeychainSetUserInteractionAllowed) is process-wide, so every call here runs on one
/// queue; the main thread stays free while a dialog is open.
enum Keychain {
  private static let queue = DispatchQueue(label: "uk.btlabs.btwallet.keychain")
  private static var channel: FlutterMethodChannel?

  static func attach(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "epic_wallet/keychain", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let args = call.arguments as? [String: Any] ?? [:]
      queue.async {
        let answer = run(call.method, args)
        DispatchQueue.main.async { result(answer) }
      }
    }
    Keychain.channel = channel
  }

  private static func run(_ method: String, _ args: [String: Any]) -> Any? {
    if method == "team" { return team() }
    guard let service = args["service"] as? String else { return error(errSecParam) }
    if method == "accounts" { return accounts(service) }
    guard let account = args["account"] as? String else { return error(errSecParam) }
    let ask = args["ask"] as? Bool ?? false
    SecKeychainSetUserInteractionAllowed(ask)
    defer { SecKeychainSetUserInteractionAllowed(true) }
    switch method {
    case "read":
      return read(service, account)
    case "write":
      guard let value = args["value"] as? String else { return error(errSecParam) }
      return done(write(service, account, Data(value.utf8)))
    case "delete":
      let status = SecItemDelete(query(service, account) as CFDictionary)
      return done(status == errSecItemNotFound ? errSecSuccess : status)
    default:
      return FlutterMethodNotImplemented
    }
  }

  private static func query(_ service: String, _ account: String) -> [CFString: Any] {
    return [kSecClass: kSecClassGenericPassword, kSecAttrService: service, kSecAttrAccount: account]
  }

  private static func accounts(_ service: String) -> Any {
    let all: [CFString: Any] = [
      kSecClass: kSecClassGenericPassword, kSecAttrService: service,
      kSecReturnAttributes: true, kSecMatchLimit: kSecMatchLimitAll,
    ]
    var found: AnyObject?
    let status = SecItemCopyMatching(all as CFDictionary, &found)
    if status == errSecItemNotFound { return [String]() }
    guard status == errSecSuccess, let items = found as? [[CFString: Any]] else { return error(status) }
    return items.compactMap { $0[kSecAttrAccount] as? String }
  }

  private static func read(_ service: String, _ account: String) -> Any? {
    var one = query(service, account)
    one[kSecReturnData] = true
    var found: AnyObject?
    let status = SecItemCopyMatching(one as CFDictionary, &found)
    if status == errSecItemNotFound { return nil }
    guard status == errSecSuccess, let data = found as? Data else { return error(status) }
    // Not text: an error, never "no entry".
    return String(data: data, encoding: .utf8) ?? error(errSecDecode)
  }

  /// One update in place keeps the entry whole if anything stops; only a missing one is added.
  private static func write(_ service: String, _ account: String, _ value: Data) -> OSStatus {
    let one = query(service, account)
    let status = SecItemUpdate(one as CFDictionary, [kSecValueData: value] as CFDictionary)
    guard status == errSecItemNotFound else { return status }
    var added = one
    added[kSecValueData] = value
    added[kSecAttrLabel] = "BT Wallet"
    return SecItemAdd(added as CFDictionary, nil)
  }

  private static func done(_ status: OSStatus) -> Any? {
    return status == errSecSuccess ? nil : error(status)
  }

  private static func error(_ status: OSStatus) -> FlutterError {
    return FlutterError(code: "\(status)", message: SecCopyErrorMessageString(status, nil) as String?, details: nil)
  }

  /// The Team ID of the running code's signature; empty for an ad-hoc one.
  private static func team() -> String {
    var code: SecCode?
    var onDisk: SecStaticCode?
    var info: CFDictionary?
    guard SecCodeCopySelf([], &code) == errSecSuccess, let me = code,
          SecCodeCopyStaticCode(me, [], &onDisk) == errSecSuccess, let file = onDisk,
          SecCodeCopySigningInformation(file, SecCSFlags(rawValue: kSecCSSigningInformation), &info) == errSecSuccess
    else { return "" }
    return (info as? [CFString: Any])?[kSecCodeInfoTeamIdentifier] as? String ?? ""
  }
}
