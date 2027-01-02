import Cocoa
import CryptoKit
import FlutterMacOS
import LocalAuthentication
import LocalAuthenticationEmbeddedUI

/// Touch ID for `lib/src/desktop/data/desk_biometrics.dart`, on `epic_wallet/touch_id`.
///
/// The secret is sealed to a key in the Secure Enclave that works only after a finger of the set
/// enrolled at that time (`biometryCurrentSet`): the enclave checks it, not the app. The app keeps
/// the sealed text and the enclave's own encrypted form of the key; both are useless on another
/// Mac or without the finger. No keychain and no entitlement is involved.
///
/// `open` shows the system's dialog. `listen` waits for a finger without one: the system's small
/// Touch ID sign stands in the window at the place given with it (`place` moves it), and `stop` ends
/// the wait.
///
/// Errors: `cancelled` (no finger, too many tries, stopped, the lid is closed), `changed` (the
/// fingerprints are not the ones of that time), `refused` (`listen` only, where no dialog has said it:
/// wrong fingers, or too many of them), `no_sign` (nothing can be asked in the window: use
/// `open`), `failed`. No secret is ever logged.
enum TouchId {
  private static let queue = DispatchQueue(label: "uk.btlabs.btwallet.touchid")
  private static var channel: FlutterMethodChannel?

  private struct Sealed: Codable {
    let key: Data
    let sender: Data
    let box: Data
    /// The enrolled set at that time, to tell a change from a finger not given.
    let fingers: Data
  }

  private enum Problem: String, Error { case cancelled, changed, failed, refused, noSign = "no_sign" }

  static func attach(_ registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "epic_wallet/touch_id", binaryMessenger: registrar.messenger)
    channel.setMethodCallHandler { call, result in
      let args = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "listen":
        return listen(args, over: registrar.view?.window?.contentView, result)
      case "place":
        sign.place(args)
        return result(nil)
      case "stop":
        stop()
        return result(nil)
      default:
        break
      }
      queue.async {
        let answer = run(call.method, args)
        DispatchQueue.main.async { result(answer) }
      }
    }
    TouchId.channel = channel
  }

  private static func run(_ method: String, _ args: [String: Any]) -> Any? {
    return answer {
      switch method {
      case "available":
        return SecureEnclave.isAvailable && (try? fingers(LAContext())) != nil
      case "seal":
        guard let secret = args["secret"] as? String else { throw Problem.failed }
        return try seal(Data(secret.utf8), like: try (args["like"] as? String).map(decode)).base64EncodedString()
      case "open":
        guard let sealed = args["sealed"] as? String, let reason = args["reason"] as? String else { throw Problem.failed }
        let context = LAContext()
        let box = try decode(sealed)
        try check(box, context)
        name(context, reason)
        return try open(box, context)
      default:
        return FlutterMethodNotImplemented
      }
    }
  }

  /// What [body] gives, or its error as the app reads it.
  private static func answer(_ body: () throws -> Any?) -> Any? {
    do {
      return try body()
    } catch let problem as Problem {
      return FlutterError(code: problem.rawValue, message: nil, details: nil)
    } catch let error as LAError {
      return FlutterError(code: problemOf(error).rawValue, message: "LAError \(error.code.rawValue)", details: nil)
    } catch {
      let ns = error as NSError
      return FlutterError(code: Problem.failed.rawValue, message: "\(ns.domain) \(ns.code)", details: nil)
    }
  }

  private static func problemOf(_ error: LAError) -> Problem {
    // No finger enrolled any more is a change of the set.
    return error.code == .biometryNotEnrolled ? .changed : .cancelled
  }

  private static func decode(_ text: String) throws -> Sealed {
    guard let data = Data(base64Encoded: text) else { throw Problem.failed }
    return try JSONDecoder().decode(Sealed.self, from: data)
  }

  /// The enrolled set, as an opaque value that changes with it.
  private static func fingers(_ context: LAContext) throws -> Data {
    var error: NSError?
    guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
      throw error.map { LAError(_nsError: $0) } ?? LAError(.biometryNotAvailable)
    }
    guard let state = context.evaluatedPolicyDomainState else { throw LAError(.biometryNotAvailable) }
    return state
  }

  private static func shared(_ secret: SharedSecret) -> SymmetricKey {
    return secret.hkdfDerivedSymmetricKey(
      using: SHA256.self, salt: Data(), sharedInfo: Data("wfe-touch-id-v1".utf8), outputByteCount: 32)
  }

  /// What the key asks for each time it is used.
  private static func access() throws -> SecAccessControl {
    guard let access = SecAccessControlCreateWithFlags(
      nil, kSecAttrAccessibleWhenUnlockedThisDeviceOnly, [.privateKeyUsage, .biometryCurrentSet], nil)
    else { throw Problem.failed }
    return access
  }

  /// Seals to a new enclave key; needs no finger. With [like], only while the enrolled set is
  /// still the one of that seal.
  private static func seal(_ secret: Data, like: Sealed?) throws -> Data {
    let now = try fingers(LAContext())
    if let like = like, like.fingers != now { throw Problem.changed }
    let key = try SecureEnclave.P256.KeyAgreement.PrivateKey(accessControl: access())
    let sender = P256.KeyAgreement.PrivateKey()
    let secretKey = shared(try sender.sharedSecretFromKeyAgreement(with: key.publicKey))
    guard let box = try AES.GCM.seal(secret, using: secretKey).combined else { throw Problem.failed }
    return try JSONEncoder().encode(
      Sealed(key: key.dataRepresentation, sender: sender.publicKey.rawRepresentation, box: box, fingers: now))
  }

  private static func check(_ sealed: Sealed, _ context: LAContext) throws {
    guard try fingers(context) == sealed.fingers else { throw Problem.changed }
  }

  private static func name(_ context: LAContext, _ reason: String) {
    // No "Enter password" button: the wallet's own password is on the screen behind.
    context.localizedFallbackTitle = ""
    context.localizedReason = reason
  }

  /// Opens with the enclave's key, which asks for the finger unless [context] has had it.
  private static func open(_ sealed: Sealed, _ context: LAContext) throws -> String {
    let key = try SecureEnclave.P256.KeyAgreement.PrivateKey(
      dataRepresentation: sealed.key, authenticationContext: context)
    let sender = try P256.KeyAgreement.PublicKey(rawRepresentation: sealed.sender)
    let secretKey = shared(try key.sharedSecretFromKeyAgreement(with: sender))
    let secret = try AES.GCM.open(AES.GCM.SealedBox(combined: sealed.box), using: secretKey)
    guard let text = String(data: secret, encoding: .utf8) else { throw Problem.failed }
    return text
  }

  // MARK: Listening, on the main thread only

  /// Raised by each `listen` and `stop`: a wait with another number is over.
  private static var turn = 0

  /// The wait for a finger now running; nil once the finger was taken, so a late `stop` (the
  /// window going to the back) does not undo it.
  private static var listening: LAContext?
  private static let sign = Sign()

  /// The sign's views from the finger until the key was used.
  private static var taken: [NSView] = []

  private static func stop() {
    turn += 1
    listening?.invalidate()
    listening = nil
    sign.clear()
  }

  private static func listen(_ args: [String: Any], over view: NSView?, _ result: @escaping FlutterResult) {
    stop()
    let mine = turn
    queue.async {
      var ready: (Sealed, SecAccessControl, String)?
      let problem = answer {
        guard let text = args["sealed"] as? String, let reason = args["reason"] as? String, !reason.isEmpty
        else { throw Problem.failed }
        let sealed = try decode(text)
        do {
          try check(sealed, LAContext())
        } catch let error as LAError where error.code == .biometryLockout {
          throw Problem.refused
        }
        ready = (sealed, try access(), reason)
        return nil
      }
      DispatchQueue.main.async {
        guard turn == mine else { return result(answer { throw Problem.cancelled }) }
        guard let (sealed, access, reason) = ready else { return result(problem) }
        let context = LAContext()
        name(context, reason)
        guard let view = view, sign.show(context, args, over: view) else {
          stop()
          return result(answer { throw Problem.noSign })
        }
        listening = context
        // The same rule as the key's own: after it, the context opens the key without asking.
        context.evaluateAccessControl(access, operation: .useKeyKeyExchange, localizedReason: reason) { ok, error in
          DispatchQueue.main.async {
            guard turn == mine else { return result(answer { throw Problem.cancelled }) }
            listening = nil
            // Freed only after the key was used: the system ends the check of a sign that goes away.
            taken = sign.subviews
            sign.clear()
            guard ok else {
              taken = []
              return result(answer { throw refusal(error) })
            }
            queue.async {
              let secret = answer { try open(sealed, context) }
              DispatchQueue.main.async {
                taken = []
                result(secret)
              }
            }
          }
        }
      }
    }
  }

  /// A finger refused or not given stays that; anything else means the sign cannot ask.
  private static func refusal(_ error: Error?) -> Error {
    guard let error = error as? LAError else { return Problem.noSign }
    switch error.code {
    case .authenticationFailed, .biometryLockout:
      return Problem.refused
    case .userCancel, .userFallback, .systemCancel, .appCancel,
      .biometryNotAvailable, .biometryNotEnrolled, .passcodeNotSet:
      return error
    default:
      return Problem.noSign
    }
  }

  /// Holds the system's sign above Flutter's view, not in it: Flutter covers a view of its own for a
  /// moment with each frame (the cursor blinks), and the system stops listening each time. Takes no
  /// click and no focus.
  private final class Sign: NSView {
    override func hitTest(_ point: NSPoint) -> NSView? { return nil }

    /// Shows a new sign paired with [context]: a check of [context] then asks there, with no dialog.
    /// False without a place to stand.
    func show(_ context: LAContext, _ at: [String: Any], over view: NSView) -> Bool {
      clear()
      autoresizingMask = view.isFlipped ? [.maxYMargin] : [.minYMargin]
      view.addSubview(self, positioned: .above, relativeTo: nil)
      guard place(at) else { return false }
      let icon = LAAuthenticationView(context: context, controlSize: .small)
      icon.translatesAutoresizingMaskIntoConstraints = false
      addSubview(icon)
      NSLayoutConstraint.activate([
        icon.centerXAnchor.constraint(equalTo: centerXAnchor),
        icon.centerYAnchor.constraint(equalTo: centerYAnchor),
      ])
      return true
    }

    func clear() {
      subviews.forEach { $0.removeFromSuperview() }
      removeFromSuperview()
    }

    /// [at] counts from the top left of the window's content.
    @discardableResult
    func place(_ at: [String: Any]) -> Bool {
      guard let x = at["x"] as? Double, let y = at["y"] as? Double, let side = at["side"] as? Double, side > 0,
        let view = superview
      else { return false }
      frame = NSRect(x: x, y: view.isFlipped ? y : view.bounds.height - y - side, width: side, height: side)
      return true
    }
  }
}
