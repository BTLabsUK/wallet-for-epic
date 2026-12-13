// SPDX-License-Identifier: Apache-2.0
/// The PIN and biometrics that open a wallet, over LEPIC's PIN vault.
///
/// LEPIC generates each wallet's password, seals it under the PIN and a key it keeps in the
/// app's store, and hands Dart only the sealed text (`createWithPin`). This vault stores that
/// text per chain and passes it back to open the wallet, show its phrase or change its PIN.
/// LEPIC counts wrong PINs and makes later tries wait ([pinDelay]); [PinRejected] reports its
/// count. Biometrics keep a copy of the PIN in [BiometricStore]. Nothing here logs the
/// PIN or the sealed text.
///
/// A wallet made with one tap has no PIN yet. Until its owner sets one ([WalletVault.setPin]),
/// a long random secret takes the PIN's place: it is kept in the app's store, on this phone
/// only, and opens the wallet without asking. While it is there, the phone's screen lock stands
/// in front of payments, the recovery phrase, a new PIN and deleting the wallet (`ui/pin.dart`).
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'app_log.dart';
import 'address_notice.dart' show markNewWalletNoticesSeen;
import 'pin_wrap.dart' show PinKeyLost;
import 'secret_store.dart';
import 'wallet_service.dart';

/// Digits in a wallet PIN.
const int pinLength = 6;

/// A wrong PIN, with LEPIC's count of wrong PINs since the last right one.
class PinRejected implements Exception {
  const PinRejected(this.failures);

  final int failures;

  /// Tries left before tries start to wait.
  int get attemptsLeft => max(0, freePinAttempts - failures);

  /// How long LEPIC waits before it checks the next try.
  Duration get nextWait => pinDelay(failures);
}

/// `true` when [pin] is exactly [pinLength] ASCII digits.
bool isValidPin(String pin) =>
    pin.length == pinLength && RegExp(r'^[0-9]+$').hasMatch(pin);

/// The fewest characters of the optional passphrase that replaces the PIN (Settings).
const int minPassphraseLength = 10;

/// `true` when [passphrase] may replace the PIN: at least [minPassphraseLength] characters,
/// not only digits (a long number is a PIN by another name), and no space at either end,
/// which a keyboard adds unseen.
bool isValidPassphrase(String passphrase) =>
    passphrase.runes.length >= minPassphraseLength &&
    passphrase.trim() == passphrase &&
    !RegExp(r'^[0-9]+$').hasMatch(passphrase);

/// Whether a chain has a wallet the PIN opens.
enum VaultStage {
  /// No wallet: first run.
  empty,

  /// A wallet and its sealed text.
  ready,

  /// Wallet files this phone has no key for, as after a move to a new phone: the recovery
  /// phrase opens them again ([WalletVault.create] with the phrase). Nothing is deleted and no
  /// new wallet is made over them; only the user removes them ([WalletVault.forget] after
  /// [WalletService.deleteWallet]).
  stranded,
}

/// Whether a wallet directory holds a wallet's database, or a copy of one set aside.
typedef WalletFiles = bool Function(String dataDir);

/// The database of a wallet in [dataDir] (LEPIC's `lepic` folder), under the names
/// `lepic_wallet_service.dart` lists: the file, its encrypted successor and their set-aside
/// copies all start with one of the two. Synchronous for the same reason as
/// [setAsideLegacyWalletFiles].
bool hasWalletFiles(String dataDir) {
  final dir = Directory('$dataDir${Platform.pathSeparator}lepic');
  if (!dir.existsSync()) return false;
  return dir.listSync(followLinks: false).any((entry) {
    final name = entry.path.substring(entry.path.lastIndexOf(Platform.pathSeparator) + 1);
    return name.startsWith('wallet.sqlite3') || name.startsWith('wallet.enc.sqlite3');
  });
}

/// Sets aside what an older app left in a wallet directory that this one would read; returns
/// whether anything was there.
typedef LegacyFiles = Future<bool> Function(String dataDir);

/// The app on 1.2.x or older kept epic-wallet's `wallet_data/` (with its `wallet.seed`) and its
/// own `wfe_meta.json` in [dataDir]. LEPIC never uses `wallet_data/`, so it stays as it is. The
/// old `wfe_meta.json` would be read as the new wallet's history, so it is renamed to
/// `wfe_meta.json.legacy-<ms>` beside it. Call only while no LEPIC wallet is there. Synchronous
/// calls: one `stat` at launch in the common case, and they also complete inside widget tests'
/// fake async zone.
Future<bool> setAsideLegacyWalletFiles(String dataDir) async {
  final sep = Platform.pathSeparator;
  if (!Directory('$dataDir${sep}wallet_data').existsSync()) return false;
  final meta = File('$dataDir${sep}wfe_meta.json');
  if (meta.existsSync()) {
    meta.renameSync(
      '${meta.path}.legacy-${DateTime.now().millisecondsSinceEpoch}',
    );
  }
  return true;
}

class WalletVault {
  WalletVault({
    required this.store,
    required this.biometrics,
    required this.service,
    LegacyFiles? legacyFiles,
    WalletFiles? walletFiles,
    Future<void> Function()? beforeOpen,
  }) : _legacyFiles = legacyFiles ?? setAsideLegacyWalletFiles,
       _walletFiles = walletFiles ?? hasWalletFiles,
       // A named parameter cannot be private.
       // ignore: prefer_initializing_formals
       _beforeOpen = beforeOpen;

  final SecretStore store;
  final BiometricStore biometrics;
  final WalletService service;
  final LegacyFiles _legacyFiles;
  final WalletFiles _walletFiles;

  /// Runs before any open or create: closes a session still held after the lock, so two never
  /// hold the same wallet files.
  final Future<void> Function()? _beforeOpen;

  String _key(Chain chain, String name) => 'wallet.${chain.name}.$name';

  /// Says whether [config]'s wallet opens with a PIN. It never deletes a wallet that was ever
  /// shown, its sealed text or a 1.2.x install's files and entries; the 1.2.x entries use other
  /// names and stay. Entries left without any wallet files open nothing: that is [VaultStage.empty].
  Future<VaultStage> prepare(WalletConfig config) async {
    final chain = config.chain;
    final name = chain == Chain.mainnet ? '' : '${chain.name} ';
    final found = await _find(config);
    if (found.exists && found.sealed) return VaultStage.ready;
    if (found.files) {
      logWarn('vault', 'the ${name}wallet files have no key on this device');
      return VaultStage.stranded;
    }
    if (found.exists || found.sealed) {
      logWarn('vault', found.exists ? 'a ${name}wallet entry without files' : 'a ${name}sealed text without a wallet');
    }
    if (await _legacyFiles(config.dataDir)) {
      logInfo('vault', 'left the ${name}wallet of an older app in place');
    }
    return VaultStage.empty;
  }

  /// What is there of [config]'s wallet: LEPIC's entry, the sealed text, the files. A [create]
  /// the app stopped in is undone first: its wallet was never shown and holds nothing.
  Future<({bool exists, bool sealed, bool files})> _find(WalletConfig config) async {
    final chain = config.chain;
    final sealed = await store.read(_key(chain, 'pinSealed')) != null;
    if (await store.read(_key(chain, 'creating')) != null) {
      if (!sealed) {
        logInfo('vault', 'a wallet creation was cut short; starting over');
        await service.deleteWallet(config: config);
        await store.delete(_key(chain, 'hiddenPin'));
      }
      await store.delete(_key(chain, 'creating'));
    }
    return (
      exists: await service.walletExists(config: config),
      sealed: sealed,
      files: _walletFiles(config.dataDir),
    );
  }

  /// Creates the wallet of [config] under [pin], restoring [mnemonic] if given, and stores its
  /// sealed text before anything can show the phrase. Without [pin] the wallet is new and opens
  /// with a hidden secret until [setPin]. With [useBiometrics] it also stores the
  /// biometric copy of the PIN, which prompts. A wallet that already opens with a PIN is never
  /// replaced: that throws [WalletErrorKind.walletAlreadyExists], and so does a new wallet over
  /// wallet files ([VaultStage.stranded]); those take only their own [mnemonic].
  /// [restoreFromHeight] is where the restore's scan starts ([WalletService.createWithPin]).
  /// [serverPicked]: the user picked or kept the restored wallet's Legacy Epicbox server, so no
  /// notice says its address changed.
  Future<({WalletSession session, bool biometrics})> create(
    WalletConfig config, {
    required String? pin,
    String? mnemonic,
    BigInt? restoreFromHeight,
    bool useBiometrics = false,
    bool serverPicked = false,
  }) async {
    final chain = config.chain;
    if (pin == null ? mnemonic != null || useBiometrics : !isValidPin(pin)) {
      throw ArgumentError('PIN must be $pinLength digits');
    }
    final found = await _find(config);
    if ((found.exists && found.sealed) || (found.files && mnemonic == null)) {
      throw const WalletError(
        kind: WalletErrorKind.walletAlreadyExists,
        message: 'a wallet or its files exist',
      );
    }
    await _legacyFiles(config.dataDir);
    await _beforeOpen?.call();
    if (found.files) {
      // LEPIC takes the phrase only if it is these files' own; they stay whatever it answers.
      if (found.exists) await service.forgetVault(config: config);
    } else if (found.exists || found.sealed) {
      // Entries that open nothing.
      await service.deleteWallet(config: config);
      await store.delete(_key(chain, 'pinSealed'));
    }
    // Flags of an earlier wallet on this chain would describe the new one.
    await _clearFlags(chain);
    final String secret;
    if (pin != null) {
      secret = pin;
    } else {
      // Stored before the wallet exists, so no wallet is ever sealed under a secret that is lost.
      secret = _newHiddenSecret();
      await store.write(_key(chain, 'hiddenPin'), secret);
      await store.write(_key(chain, 'firstReceive'), 'wait');
    }
    if (!found.files) await store.write(_key(chain, 'creating'), '1');
    final PinWallet created;
    try {
      created = await service.createWithPin(
        config: config,
        mnemonic: mnemonic,
        pin: secret,
        restoreFromHeight: restoreFromHeight,
      );
    } on WalletError catch (error) {
      // LEPIC's answer when the files belong to another phrase's wallet.
      if (!found.files || error.kind != WalletErrorKind.invalidArgument) rethrow;
      throw WalletError(kind: WalletErrorKind.phraseMismatch, message: error.message);
    }
    try {
      await store.write(_key(chain, 'pinSealed'), created.sealedPassword);
      if (!found.files) await store.delete(_key(chain, 'creating'));
    } catch (_) {
      // Without the text the wallet never opens again; it holds nothing yet. Files that were
      // there before stay for the next try.
      created.session.dispose();
      if (found.files) {
        await service.forgetVault(config: config);
      } else {
        await service.deleteWallet(config: config);
        await store.delete(_key(chain, 'pinSealed'));
      }
      rethrow;
    }
    // Made on this version: the notices about changed addresses are not for it. Restored from
    // the phrase: its Legacy Epicbox address is shown once.
    try {
      await markNewWalletNoticesSeen(store, chain: chain.name, walletId: config.walletId, restored: mnemonic != null && !serverPicked);
    } on Object catch (e) {
      logWarn('vault', 'address notice markers not saved: ${e.runtimeType}');
    }
    final bio = useBiometrics && await _storeBiometricPin(chain, secret);
    return (session: created.session, biometrics: bio);
  }

  static String _newHiddenSecret() {
    final random = Random.secure();
    return base64Url.encode([for (var i = 0; i < 32; i++) random.nextInt(256)]).replaceAll('=', '');
  }

  /// The secret that opens [chain]'s wallet while its owner has set no PIN; null once there is
  /// one, and always for a wallet made or restored with a PIN. Never shown, never logged.
  Future<String?> hiddenSecret(Chain chain) => store.read(_key(chain, 'hiddenPin'));

  /// Opens a wallet without a PIN ([hiddenSecret]). Throws [PinRejected] when a PIN is in force
  /// after all ([hiddenSecretRejected]); the keypad asks for it then.
  Future<WalletSession> openWithoutPin(WalletConfig config) => _withHidden(config, (s) => unlock(config, s));

  /// [startOver] of a wallet without a PIN.
  Future<WalletSession> startOverWithoutPin(WalletConfig config) => _withHidden(config, (s) => startOver(config, s));

  Future<T> _withHidden<T>(WalletConfig config, Future<T> Function(String secret) call) async {
    final secret = await hiddenSecret(config.chain);
    if (secret == null) throw const PinRejected(0);
    try {
      return await call(secret);
    } on PinRejected {
      await hiddenSecretRejected(config.chain);
      rethrow;
    }
  }

  /// The wallet did not open with its hidden secret. If [setPin] was cut short after the new PIN
  /// took over, the secret is done with and goes. Otherwise it stays: it may be the only key.
  Future<void> hiddenSecretRejected(Chain chain) async {
    if (await store.read(_key(chain, 'pinSetting')) == null) return;
    await store.delete(_key(chain, 'hiddenPin'));
    await store.delete(_key(chain, 'pinSetting'));
  }

  /// The first PIN of a wallet that had none. Until the recovery phrase is saved a copy stays in
  /// the app's store ([pinResetCopy]).
  Future<void> setPin(WalletSession session, WalletConfig config, String pin) async {
    if (!isValidPin(pin)) throw ArgumentError('PIN must be $pinLength digits');
    final chain = config.chain;
    await _withHidden(config, (secret) async {
      // First, so a PIN already in force (a change the app stopped in) keeps its copy.
      await checkPin(session, config, secret);
      if (!await isBackedUp(chain)) await store.write(_key(chain, 'pinReset'), pin);
      // From here the typed PIN may be the one in force, even if the app stops midway.
      await store.write(_key(chain, 'pinSetting'), '1');
      await _reseal(session, config, currentPin: secret, newPin: pin);
    });
    try {
      await hiddenSecretRejected(chain);
    } on Object catch (e) {
      // The PIN is in force; the next open finds the old secret refused and removes it.
      logWarn('vault', 'the replaced secret not removed yet: ${e.runtimeType}');
    }
  }

  /// The PIN of a wallet whose recovery phrase is not saved yet, for a forgotten PIN: the unlock
  /// screen uses it behind the phone's screen lock. Null once the phrase is saved, and for every
  /// wallet that started with a PIN.
  Future<String?> pinResetCopy(Chain chain) async =>
      await isBackedUp(chain) ? null : await store.read(_key(chain, 'pinReset'));

  /// Opens the wallet of a forgotten PIN with its copy ([pinResetCopy]) and puts [newPin] in its
  /// place; the caller has asked for the phone's screen lock. Throws [PinRejected] without a copy
  /// that opens the wallet. [startOver] opens it with an empty database
  /// ([WalletService.startOverWithPin]).
  Future<WalletSession> resetPin(WalletConfig config, String newPin, {bool startOver = false}) async {
    var copy = await pinResetCopy(config.chain);
    if (copy == null) throw const PinRejected(0);
    Future<WalletSession> open(String pin) => startOver ? this.startOver(config, pin) : unlock(config, pin);
    WalletSession session;
    try {
      session = await open(copy);
    } on PinRejected {
      // A change the app stopped in: its new PIN may be the one in force.
      final next = await store.read(_key(config.chain, 'pinResetNext'));
      try {
        if (next == null) rethrow;
        session = await open(next);
      } on PinRejected {
        await dropPinResetCopy(config.chain);
        rethrow;
      }
      copy = next;
    }
    try {
      await store.write(_key(config.chain, 'pinReset'), copy);
      await changePin(session, config, currentPin: copy, newPin: newPin);
    } catch (_) {
      session.dispose();
      rethrow;
    }
    return session;
  }

  /// Removes the copy ([pinResetCopy]), as when it no longer opens the wallet.
  Future<void> dropPinResetCopy(Chain chain) async {
    // In this order: [_dropSpentCopy] looks for the second.
    await store.delete(_key(chain, 'pinResetNext'));
    await store.delete(_key(chain, 'pinReset'));
  }

  /// Removes a copy that outlived [markBackedUp], when the app stopped in it.
  Future<void> _dropSpentCopy(Chain chain) async {
    try {
      if (await isBackedUp(chain) && await store.read(_key(chain, 'pinReset')) != null) await dropPinResetCopy(chain);
    } on Object catch (e) {
      logWarn('vault', 'the copy for a forgotten PIN not removed yet: ${e.runtimeType}');
    }
  }

  /// Whether [chain]'s wallet, made with one tap, has not shown its first payment yet.
  Future<bool> waitsForFirstPayment(Chain chain) async => await store.read(_key(chain, 'firstReceive')) != null;

  Future<void> firstPaymentShown(Chain chain) => store.delete(_key(chain, 'firstReceive'));

  Future<String> _sealed(Chain chain) async {
    final sealed = await store.read(_key(chain, 'pinSealed'));
    if (sealed == null) {
      throw const WalletError(
        kind: WalletErrorKind.walletNotFound,
        message: 'no PIN is set for this wallet',
      );
    }
    return sealed;
  }

  /// Runs a PIN call, turning LEPIC's wrong-PIN answer into [PinRejected], and a store whose
  /// Keystore key is gone into [PinKeyLost].
  Future<T> _pinCall<T>(WalletConfig config, Future<T> Function() call) async {
    try {
      return await call();
    } on WalletError catch (error) {
      // LEPIC says only that the store failed; reading the count here says whether its key is
      // gone for good (PinKeyLost) or the store failed this once.
      if (error.kind == WalletErrorKind.io) {
        try {
          await service.pinFailures(config: config);
        } on PinKeyLost {
          logWarn('unlock', 'the Keystore key of the PIN is gone');
          rethrow;
        } catch (_) {}
        rethrow;
      }
      if (error.kind != WalletErrorKind.wrongPassword) rethrow;
      final failures = await service.pinFailures(config: config);
      logInfo('unlock', 'wrong PIN, $failures in a row');
      throw PinRejected(failures);
    }
  }

  /// How long LEPIC will wait before it checks the next PIN.
  Future<Duration> nextPinWait(WalletConfig config) async =>
      pinDelay(await service.pinFailures(config: config));

  /// Opens the wallet with [pin]. Throws [PinRejected] for a wrong PIN.
  Future<WalletSession> unlock(WalletConfig config, String pin) async {
    final sealed = await _sealed(config.chain);
    await _beforeOpen?.call();
    final session = await _pinCall(
      config,
      () => service.openWithPin(config: config, pin: pin, sealedPassword: sealed),
    );
    await _dropSpentCopy(config.chain);
    return session;
  }

  /// Opens the wallet with a new, empty database after an [unlock] found its database
  /// damaged ([WalletService.startOverWithPin]); only on the user's yes. [PinRejected] and
  /// the counting are [unlock]'s.
  Future<WalletSession> startOver(WalletConfig config, String pin) async {
    final sealed = await _sealed(config.chain);
    await _beforeOpen?.call();
    return _pinCall(
      config,
      () => service.startOverWithPin(config: config, pin: pin, sealedPassword: sealed),
    );
  }

  /// The recovery phrase of the open wallet, for the backup screen only.
  Future<String> mnemonic(
    WalletSession session,
    WalletConfig config,
    String pin,
  ) async {
    final sealed = await _sealed(config.chain);
    return _pinCall(
      config,
      () => session.mnemonicWithPin(pin: pin, sealedPassword: sealed),
    );
  }

  /// Seals the password under [newPin], stores the new text, then lets LEPIC drop the old one.
  /// If the app stops in between, the text it holds still opens.
  Future<void> _reseal(
    WalletSession session,
    WalletConfig config, {
    required String currentPin,
    required String newPin,
  }) async {
    if (!isValidPin(newPin) && !isValidPassphrase(newPin)) {
      throw ArgumentError('PIN must be $pinLength digits or a passphrase');
    }
    final sealed = await _sealed(config.chain);
    // Before the change, so a passphrase whose mode was never recorded (the app stopped between
    // the two writes below) still finds the unlock screen's "Use passphrase instead".
    if (!isValidPin(newPin)) {
      await store.write(_key(config.chain, 'pinPassphraseEver'), '1');
    }
    final next = await _pinCall(
      config,
      () => session.changePin(
        sealedPassword: sealed,
        oldPin: currentPin,
        newPin: newPin,
      ),
    );
    await store.write(_key(config.chain, 'pinSealed'), next);
    // Right after the text, so the unlock screen asks for what the text was sealed under.
    if (isValidPin(newPin)) {
      await store.delete(_key(config.chain, 'pinPassphrase'));
    } else {
      await store.write(_key(config.chain, 'pinPassphrase'), '1');
    }
    await session.confirmPinChange(sealedPassword: next);
  }

  /// Checks [pin] without showing anything: one counted attempt, with the sealed text and the
  /// PIN key left as they are. Throws [PinRejected].
  Future<void> checkPin(
    WalletSession session,
    WalletConfig config,
    String pin,
  ) async {
    final sealed = await _sealed(config.chain);
    await _pinCall(
      config,
      () => session.checkPin(pin: pin, sealedPassword: sealed),
    );
  }

  /// Whether [chain]'s wallet opens with a passphrase ([isValidPassphrase]) instead of a PIN.
  Future<bool> usesPassphrase(Chain chain) async =>
      await store.read(_key(chain, 'pinPassphrase')) == '1';

  /// Whether [chain]'s wallet ever had a passphrase set, even if a PIN replaced it since. The
  /// unlock screen offers a switch between the two only then; an older install, without the
  /// flag, reads as never. Cleared with the wallet.
  Future<bool> passphraseEverUsed(Chain chain) async =>
      await store.read(_key(chain, 'pinPassphraseEver')) == '1';

  /// Replaces the PIN, or the passphrase, with [newPin]: a PIN of [pinLength] digits or a
  /// passphrase ([isValidPassphrase]), which the unlock screen then asks for instead. A
  /// wrong [currentPin] throws [PinRejected] and changes nothing. The
  /// biometric copy is rewritten, which prompts. Returns false when biometric unlock was on
  /// and is now off, because that prompt was dismissed.
  Future<bool> changePin(
    WalletSession session,
    WalletConfig config, {
    required String currentPin,
    required String newPin,
  }) async {
    // The copy for a forgotten PIN follows, where there is one. The new PIN is stored next to it
    // first: if the app stops midway, one of the two opens the wallet ([resetPin]).
    final copied = await pinResetCopy(config.chain) != null;
    if (copied) {
      // Left by an earlier change the app stopped in: it may be the copy of the PIN in force, so
      // that one is made sure of before it is replaced.
      if (await store.read(_key(config.chain, 'pinResetNext')) != null) {
        await checkPin(session, config, currentPin);
        await store.write(_key(config.chain, 'pinReset'), currentPin);
      }
      await store.write(_key(config.chain, 'pinResetNext'), newPin);
    }
    await _reseal(session, config, currentPin: currentPin, newPin: newPin);
    if (copied) {
      try {
        await store.write(_key(config.chain, 'pinReset'), newPin);
        await store.delete(_key(config.chain, 'pinResetNext'));
      } on Object catch (e) {
        logWarn('vault', 'the copy for a forgotten PIN not moved yet: ${e.runtimeType}');
      }
    }
    if (!await biometricsEnabled(config.chain)) return true;
    if (await _storeBiometricPin(config.chain, newPin)) return true;
    await disableBiometrics(config.chain);
    return false;
  }

  Future<bool> biometricsEnabled(Chain chain) async =>
      await store.read(_key(chain, 'pinBiometrics')) == '1';

  /// Checks [pin] ([checkPin]), then stores the biometric copy of it. Returns false if the
  /// prompt was dismissed.
  Future<bool> enableBiometrics(
    WalletSession session,
    WalletConfig config,
    String pin,
  ) async {
    await checkPin(session, config, pin);
    return _storeBiometricPin(config.chain, pin);
  }

  Future<bool> _storeBiometricPin(Chain chain, String pin) async {
    try {
      await biometrics.write(_key(chain, 'pin'), pin);
    } on BiometricCancelled {
      return false;
    }
    await store.write(_key(chain, 'pinBiometrics'), '1');
    return true;
  }

  Future<void> disableBiometrics(Chain chain) async {
    final was = await biometricsEnabled(chain);
    await store.delete(_key(chain, 'pinBiometrics'));
    // Only a copy that was stored is deleted: opening the biometric store can show the
    // system prompt, and a new wallet whose owner said "Not now" must never see one.
    if (was) await biometrics.delete(_key(chain, 'pin'));
  }

  /// The biometric copy of the PIN. Null if biometrics are off, the prompt was dismissed, or
  /// the copy is gone (that turns them off). After a new fingerprint or face was enrolled it
  /// turns them off and throws [BiometricsChanged], so the user is told once.
  Future<String?> readBiometricPin(Chain chain) async {
    if (!await biometricsEnabled(chain)) return null;
    final String? pin;
    try {
      pin = await biometrics.read(_key(chain, 'pin'));
    } on BiometricCancelled {
      return null;
    } on BiometricsChanged {
      // The store has moved past the dead copy; deleting it would only fail.
      await store.delete(_key(chain, 'pinBiometrics'));
      rethrow;
    }
    if (pin == null) await disableBiometrics(chain);
    return pin;
  }

  /// Opens the wallet with the biometric copy of the PIN, or null as [readBiometricPin]. A
  /// copy that no longer opens turns biometrics off and throws [PinRejected].
  Future<WalletSession?> unlockWithBiometrics(WalletConfig config) async {
    final pin = await readBiometricPin(config.chain);
    if (pin == null) return null;
    return unlockWithBiometricPin(config, pin);
  }

  /// Opens the wallet with [pin], read by [readBiometricPin]. A copy that no longer opens
  /// turns biometrics off and throws [PinRejected].
  Future<WalletSession> unlockWithBiometricPin(WalletConfig config, String pin) async {
    try {
      return await unlock(config, pin);
    } on PinRejected {
      await disableBiometrics(config.chain);
      rethrow;
    }
  }

  /// [startOver] with the [pin] read by [readBiometricPin]; a copy that no longer opens turns
  /// biometrics off as in [unlockWithBiometricPin].
  Future<WalletSession> startOverWithBiometricPin(WalletConfig config, String pin) async {
    try {
      return await startOver(config, pin);
    } on PinRejected {
      await disableBiometrics(config.chain);
      rethrow;
    }
  }

  /// Whether payments of [chain]'s wallet ask the PIN (Settings › Security). On unless the
  /// user turned it off: the warning and one PIN check come first ([setPaymentsAskPin]).
  Future<bool> paymentsAskPin(Chain chain) async =>
      await store.read(_key(chain, 'payNoPin')) != '1';

  /// Turns the PIN on payments of [chain]'s wallet on or off. Unlocking, the recovery phrase,
  /// a new PIN and deleting the wallet ask it either way.
  Future<void> setPaymentsAskPin(Chain chain, bool ask) => ask
      ? store.delete(_key(chain, 'payNoPin'))
      : store.write(_key(chain, 'payNoPin'), '1');

  Future<bool> isBackedUp(Chain chain) async =>
      await store.read(_key(chain, 'backedUp')) == '1';

  /// The recovery phrase is saved: from now on only it replaces a forgotten PIN.
  Future<void> markBackedUp(Chain chain) async {
    await store.write(_key(chain, 'backedUp'), '1');
    await dropPinResetCopy(chain);
  }

  /// Deletes everything the app stored for [chain]. The wallet itself, with LEPIC's PIN key
  /// and count, goes with [WalletService.deleteWallet]. Only on the user's request.
  Future<void> forget(Chain chain) async {
    await store.delete(_key(chain, 'pinSealed'));
    await _clearFlags(chain);
  }

  Future<void> _clearFlags(Chain chain) async {
    await disableBiometrics(chain);
    for (final name in [
      'backedUp',
      'pinPassphrase',
      'pinPassphraseEver',
      'payNoPin',
      'backupCardDismissed', // home's former recovery phrase card, still on older installs
      'backupNoticeAt', // when "Finish setting up" was closed (home_slot.dart)
      'setupClosedAtLimit',
      'hiddenPin',
      'pinSetting',
      'pinReset',
      'pinResetNext',
      'firstReceive',
      'creating',
    ]) {
      await store.delete(_key(chain, name));
    }
  }
}
