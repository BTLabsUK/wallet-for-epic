// SPDX-License-Identifier: Apache-2.0
import AVFoundation
import Flutter

/// The payment sounds (`epic_wallet/moment_sound`,
/// lib/src/ui/first_payment/moment_feedback.dart). The ambient category lets the silent switch
/// mute it and music go on under it; the app's own category comes back when it has ended.
final class MomentSound: NSObject, FlutterPlugin, AVAudioPlayerDelegate {
  /// The channel's methods: the first payment's sound, the shorter one of later ones, the sent one.
  private let assetKeys: [String: String]
  private var player: AVAudioPlayer?
  private var before: (category: AVAudioSession.Category, mode: AVAudioSession.Mode, options: AVAudioSession.CategoryOptions)?

  private init(assetKeys: [String: String]) {
    self.assetKeys = assetKeys
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "epic_wallet/moment_sound", binaryMessenger: registrar.messenger())
    let keys = [
      "play": registrar.lookupKey(forAsset: "assets/sounds/payment_received.wav"),
      "playLater": registrar.lookupKey(forAsset: "assets/sounds/payment_later.wav"),
      "playSent": registrar.lookupKey(forAsset: "assets/sounds/payment_sent.wav"),
    ]
    registrar.addMethodCallDelegate(MomentSound(assetKeys: keys), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let assetKey = assetKeys[call.method] else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard let url = Bundle.main.url(forResource: assetKey, withExtension: nil) else {
      result(FlutterError(code: "no_asset", message: nil, details: nil))
      return
    }
    let session = AVAudioSession.sharedInstance()
    // A sound still playing has already saved the app's own category.
    if before == nil { before = (session.category, session.mode, session.categoryOptions) }
    do {
      try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
      let next = try AVAudioPlayer(contentsOf: url)
      next.delegate = self
      player?.stop()
      player = next
      if next.play() {
        result(nil)
      } else {
        finish()
        result(FlutterError(code: "not_played", message: nil, details: nil))
      }
    } catch {
      finish()
      result(FlutterError(code: "audio_\((error as NSError).code)", message: nil, details: nil))
    }
  }

  func audioPlayerDidFinishPlaying(_ ended: AVAudioPlayer, successfully flag: Bool) {
    if ended === player { finish() }
  }

  /// Closes the session before the category goes back: the default one would stop music if it
  /// were set on an open session.
  private func finish() {
    player?.stop()
    player = nil
    let session = AVAudioSession.sharedInstance()
    try? session.setActive(false)
    if let was = before {
      try? session.setCategory(was.category, mode: was.mode, options: was.options)
    }
    before = nil
  }
}
