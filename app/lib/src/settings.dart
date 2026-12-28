// SPDX-License-Identifier: Apache-2.0
/// Display and security preferences. Not secret, but kept in the same [SecretStore] as the
/// network choice so the app needs no preferences dependency.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'advanced.dart';
import 'payment_prefs.dart';
import 'app_log.dart';
import 'l10n.dart' show appLanguages;
import 'network_gate.dart';
import 'providers.dart';
import 'relay_directory.dart' show statusSite;
import 'settings_file/network_mode_file.dart' show networkModeIn, saveNetworkMode;
import 'settings_file/settings_providers.dart' show hostSettingsProvider;
import 'models.dart' show PostWay, SelectionStrategy;
import 'secret_store.dart';
import 'wallet_backend.dart' show hostIsPhone;
import 'wallet_service.dart' show Chain, TxEntry, TxSource, TxStatus, applyPostWay;

/// `--dart-define=WFE_WEB_FAKE=true`, the clickable web preview of the phone app: the payment
/// methods are the phone's, QR is offered although the browser has no camera, and the scan
/// screen shows a simulated camera that reads the fake wallet's payment and reply. Never set
/// in a real build. `WFE_FAKE_CAMERA`, a define or the environment, fakes the desktop camera's
/// states in debug builds (qr_camera.dart's `fakeCameraMode`).
const bool qrPreviewSimulation = bool.fromEnvironment('WFE_WEB_FAKE');

/// Whether the payment methods are the phone's (QR on, File off by default). Tests override it:
/// the app under test runs on a computer.
final phonePaymentsProvider = Provider<bool>(
  (ref) => hostIsPhone || qrPreviewSimulation,
);

/// What a history backup export held, beyond its time: the payments still pending then, and a
/// short hash of every note. The home reminder compares it with today's list to find payments
/// that settled, and notes that changed, since. (Added by uihome.)
class HistoryExportSnapshot {
  const HistoryExportSnapshot({
    this.pendingKeys = const {},
    this.noteHashes = const {},
  });

  /// Builds the snapshot of [transactions] at export time. Only this wallet's own rows count;
  /// a restore or an import brings the others back anyway.
  factory HistoryExportSnapshot.of(Iterable<TxEntry> transactions) {
    final own = transactions.where((t) => t.source == TxSource.wallet);
    return HistoryExportSnapshot(
      pendingKeys: {
        for (final t in own)
          if (t.status == TxStatus.awaitingRecipient ||
              t.status == TxStatus.awaitingConfirmation)
            t.key,
      },
      noteHashes: {for (final t in own) t.key: ?noteHash(t.note)},
    );
  }

  factory HistoryExportSnapshot.fromJson(Map<String, dynamic> json) =>
      HistoryExportSnapshot(
        pendingKeys: {
          for (final k in json['pending'] as List<dynamic>? ?? const [])
            k as String,
        },
        noteHashes: {
          for (final e
              in (json['notes'] as Map<String, dynamic>? ?? const {}).entries)
            e.key: e.value as String,
        },
      );

  /// Keys of the payments that were pending at export time.
  final Set<String> pendingKeys;

  /// [noteHash] of each note at export time, by payment key. Rows without a note are absent.
  final Map<String, String> noteHashes;

  Map<String, dynamic> toJson() => {
    'pending': pendingKeys.toList(),
    'notes': noteHashes,
  };

  /// A short, stable fingerprint of a note, or null for none. Stored instead of the note, so
  /// notes stay out of the preferences.
  static String? noteHash(String? note) {
    final text = note?.trim() ?? '';
    if (text.isEmpty) return null;
    return sha256.convert(utf8.encode(text)).toString().substring(0, 12);
  }
}

/// Auto-lock choices in minutes, the same on the phone and the desktop (1 to 60).
const List<int> autoLockChoices = [1, 2, 5, 10, 15, 30, 45, 60];

/// The auto-lock a new wallet starts with, in minutes, on both.
const int autoLockDefault = 15;

/// [minutes] as one of [autoLockChoices]: the nearest at or above it, 60 at most (an old
/// "immediately", 0, becomes 1).
int autoLockChoice(int minutes) =>
    autoLockChoices.firstWhere((m) => m >= minutes, orElse: () => autoLockChoices.last);

/// The wall clock. Tests override it to move time.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// How many calls hold the auto-lock up now: our own trips to another app
/// ([AutoLockHold.during]) and running payments ([AutoLockHold.payment]).
final autoLockHoldProvider = NotifierProvider<AutoLockHold, int>(
  AutoLockHold.new,
);

class AutoLockHold extends Notifier<int> {
  int _trips = 0;

  @override
  int build() => 0;

  /// Whether one of our own trips to another app (file picker, share sheet, camera) is in
  /// progress: leaving the app then does not count towards auto-lock.
  bool get onTrip => _trips > 0;

  /// Runs [action], which may open another app, without the trip counting towards auto-lock.
  Future<T> during<T>(Future<T> Function() action) => payment(() async {
    _trips++;
    try {
      return await action();
    } finally {
      _trips--;
    }
  });

  /// Runs [action], a payment or its cancel, which no lock may cut. The time away counts all
  /// the while: a lock that comes due waits for the end of [action].
  Future<T> payment<T>(Future<T> Function() action) async {
    state++;
    try {
      return await action();
    } finally {
      if (ref.mounted) state--;
    }
  }
}

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.fiatCurrency = 'usd',
    this.showFiat = true,
    this.fiatFavourites = const [],
    this.hideBalances = false,
    this.paymentAnimations = true,
    this.showCancelled = true,
    this.paymentSound = true,
    this.paymentHaptics = true,
    this.autoLockMinutes = autoLockDefault,
    this.historyExportedAt = const {},
    this.historyReminderDismissedAt = const {},
    this.historyReminderFirstSeenAt = const {},
    this.historyExportSnapshots = const {},
    this.language,
    this.helpLanguage,
    this.advanced = AdvancedPrefs.none,
    this.payments = PaymentPrefs.defaults,
    this.useStatusSite = true,
    this.sendStrategy = SelectionStrategy.smallest,
    this.splitChange = true,
    this.postWay = PostWay.stem,
    this.hiddenTips = const {},
    this.phoneTourSeen = false,
    this.receiveCode = ReceiveCode.epic1,
  });

  final ThemeMode themeMode;

  /// Server health and node lists from the status site (`statusSite`): `status.enabled` of the
  /// settings file. Off, only the servers themselves are asked.
  final bool useStatusSite;

  /// The Advanced page: which expert features show and the network mode (`advanced.dart`).
  final AdvancedPrefs advanced;

  /// Settings › Transactions: the methods Send and Receive offer and Send's first one.
  final PaymentPrefs payments;

  /// Which outputs a send spends unless Send overrides it (Outputs).
  final SelectionStrategy sendStrategy;

  /// Split the change of a send into several outputs when few would be left (Outputs).
  final bool splitChange;

  /// How the wallet's node posts a payment ("Post payments"); read each time it posts.
  final PostWay postWay;

  /// The app's language as a code from `appLanguages` (`de`), or null to follow the system.
  final String? language;

  /// [language] as a [Locale] for `MaterialApp.locale`; null follows the system.
  Locale? get locale => language == null ? null : Locale(language!);

  /// The language of the help topics as a code from `appLanguages`, or null to follow the app's
  /// language. Chosen with the switch at the top of Help; the rest of the app is not changed.
  final String? helpLanguage;

  /// Lower-case CoinGecko currency code, for example `usd`.
  final String fiatCurrency;

  /// Fetch and show prices.
  final bool showFiat;

  /// Lower-case codes the user pinned to the top of the currency list, in the order chosen
  /// (`app.fiat_favourites`, comma-separated).
  final List<String> fiatFavourites;

  /// Show amounts as dots.
  final bool hideBalances;

  /// The moving parts of "Payment received" and "Payment sent" on a phone; off, they show as under
  /// the system's reduced motion.
  final bool paymentAnimations;

  /// Cancelled payments stay in Activity's All list.
  final bool showCancelled;

  /// The sound and the tap of a payment received or sent, on a phone.
  final bool paymentSound;
  final bool paymentHaptics;

  /// Lock this long after the app goes to the background; 0 locks at once, null never.
  final int? autoLockMinutes;

  /// When a history backup was last exported, per network: [Chain.name] to Unix seconds.
  /// (Added by uihome for the history backup reminder.)
  final Map<String, int> historyExportedAt;

  /// When the history backup reminder was last dismissed, per network, in Unix seconds.
  final Map<String, int> historyReminderDismissedAt;

  /// When the history backup reminder first had something to remind of, per network, in Unix
  /// seconds. The pause of a wallet never exported nor dismissed counts from here.
  final Map<String, int> historyReminderFirstSeenAt;

  /// What the last history backup export held, per network. Absent for exports made before
  /// snapshots were kept.
  final Map<String, HistoryExportSnapshot> historyExportSnapshots;

  /// The ids of the inline guides the user closed with their X (`DismissibleTip`), for good
  /// until Show tips again clears them.
  final Set<String> hiddenTips;

  /// The first-unlock tour was shown (or skipped) once; it does not open by itself again.
  final bool phoneTourSeen;

  /// The address Receive shows as its code while both are on: the one shown last, epic1 until
  /// one is chosen.
  final ReceiveCode receiveCode;

  /// Whether any guide is hidden, so Show tips again can be off when there is nothing to show.
  bool get tipsHidden => hiddenTips.isNotEmpty;

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? fiatCurrency,
    bool? showFiat,
    List<String>? fiatFavourites,
    bool? hideBalances,
    bool? paymentAnimations,
    bool? showCancelled,
    bool? paymentSound,
    bool? paymentHaptics,
    int? Function()? autoLockMinutes,
    Map<String, int>? historyExportedAt,
    Map<String, int>? historyReminderDismissedAt,
    Map<String, int>? historyReminderFirstSeenAt,
    Map<String, HistoryExportSnapshot>? historyExportSnapshots,
    String? Function()? language,
    String? Function()? helpLanguage,
    AdvancedPrefs? advanced,
    PaymentPrefs? payments,
    bool? useStatusSite,
    SelectionStrategy? sendStrategy,
    bool? splitChange,
    PostWay? postWay,
    Set<String>? hiddenTips,
    bool? phoneTourSeen,
    ReceiveCode? receiveCode,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    fiatCurrency: fiatCurrency ?? this.fiatCurrency,
    showFiat: showFiat ?? this.showFiat,
    fiatFavourites: fiatFavourites ?? this.fiatFavourites,
    hideBalances: hideBalances ?? this.hideBalances,
    paymentAnimations: paymentAnimations ?? this.paymentAnimations,
    showCancelled: showCancelled ?? this.showCancelled,
    paymentSound: paymentSound ?? this.paymentSound,
    paymentHaptics: paymentHaptics ?? this.paymentHaptics,
    autoLockMinutes: autoLockMinutes != null
        ? autoLockMinutes()
        : this.autoLockMinutes,
    historyExportedAt: historyExportedAt ?? this.historyExportedAt,
    historyReminderDismissedAt:
        historyReminderDismissedAt ?? this.historyReminderDismissedAt,
    historyReminderFirstSeenAt:
        historyReminderFirstSeenAt ?? this.historyReminderFirstSeenAt,
    historyExportSnapshots:
        historyExportSnapshots ?? this.historyExportSnapshots,
    language: language != null ? language() : this.language,
    helpLanguage: helpLanguage != null ? helpLanguage() : this.helpLanguage,
    advanced: advanced ?? this.advanced,
    payments: payments ?? this.payments,
    useStatusSite: useStatusSite ?? this.useStatusSite,
    sendStrategy: sendStrategy ?? this.sendStrategy,
    splitChange: splitChange ?? this.splitChange,
    postWay: postWay ?? this.postWay,
    hiddenTips: hiddenTips ?? this.hiddenTips,
    phoneTourSeen: phoneTourSeen ?? this.phoneTourSeen,
    receiveCode: receiveCode ?? this.receiveCode,
  );
}

/// The network mode the phone runs in now (network_gate.dart): settings.toml's `[network]
/// mode` (`network_mode_file.dart`), so also before the app's settings load.
final networkModeProvider = Provider<NetworkMode>(
  (ref) => ref.watch(hostSettingsProvider.select(networkModeIn)),
);

final appSettingsProvider =
    AsyncNotifierProvider<AppSettingsNotifier, AppSettings>(
      AppSettingsNotifier.new,
    );

/// The Advanced switches as stored (none while the settings load).
final advancedPrefsProvider = Provider<AdvancedPrefs>(
  (ref) => ref.watch(appSettingsProvider.select((s) => s.value?.advanced)) ?? AdvancedPrefs.none,
);

/// Whether any inline guide is hidden; Show tips again is off while this is false.
final tipsHiddenProvider = Provider<bool>(
  (ref) => ref.watch(appSettingsProvider).value?.tipsHidden ?? false,
);

/// The codes of a stored `app.fiat_favourites`: lower-case, no blanks, no repeats, in order.
List<String> decodeFiatFavourites(String? stored) {
  final seen = <String>{};
  return [
    for (final part in (stored ?? '').split(','))
      if (part.trim().isNotEmpty && seen.add(part.trim().toLowerCase())) part.trim().toLowerCase(),
  ];
}

class AppSettingsNotifier extends AsyncNotifier<AppSettings> {
  static const String _themeKey = 'app.theme';
  static const String _currencyKey = 'app.fiat';
  static const String _showFiatKey = 'app.show_fiat';
  static const String _favouritesKey = 'app.fiat_favourites';
  static const String _hideKey = 'app.hide_balances';
  static const String _paymentAnimationsKey = 'app.payment_animations';
  static const String _showCancelledKey = 'app.show_cancelled';
  static const String _paymentSoundKey = 'app.payment_sound';
  static const String _paymentHapticsKey = 'app.payment_haptics';
  static const String _autoLockKey = 'app.auto_lock';
  static const String _languageKey = 'app.language';
  static const String _helpLanguageKey = 'app.helpLanguage';
  /// The old Advanced options switch: read only to carry it over into [_advancedPrefsKey].
  static const String _advancedKey = 'app.advanced';
  static const String _advancedPrefsKey = 'app.advanced_prefs';
  static const String _paymentsKey = 'app.payment_prefs';
  static const String _qrMethodKey = 'app.qr_method_seen';
  static const String _strategyKey = 'app.send_strategy';
  static const String _splitChangeKey = 'app.split_change';
  /// Absent means [PostWay.stem]; added in 26.12, older apps never write it.
  static const String postWayKey = 'app.post_way';
  static const String tipsHiddenKey = 'app.tips_hidden';
  static const String phoneTourSeenKey = 'app.phone_tour_seen';
  static const String receiveCodeKey = 'app.receive_code';
  static String _exportedKey(Chain chain) =>
      'app.history_exported.${chain.name}';
  static String _dismissedKey(Chain chain) =>
      'app.history_reminder_dismissed.${chain.name}';
  static String _firstSeenKey(Chain chain) =>
      'app.history_reminder_first_seen.${chain.name}';
  static String _snapshotKey(Chain chain) =>
      'app.history_export_snapshot.${chain.name}';
  static const String _never = 'never';

  @override
  Future<AppSettings> build() async {
    final store = ref.watch(secretStoreProvider);
    final site = ref.watch(hostSettingsProvider.select((s) => s.statusEnabled));
    statusSite.on = site;
    // The network mode is settings.toml's, a restored backup's and a hand edit's too; the
    // store keeps none. A change updates these settings in place: a rebuild still reading the
    // store would put back what a setter wrote meanwhile.
    final fileMode = ref.read(hostSettingsProvider.select(networkModeIn));
    ref.listen(hostSettingsProvider.select(networkModeIn), (_, mode) {
      final now = state.value;
      if (now != null && now.advanced.networkMode != mode) {
        NetGate.set(mode);
        state = AsyncData(now.copyWith(advanced: now.advanced.withMode(mode)));
      }
    });
    const defaults = AppSettings();
    final theme = await store.read(_themeKey);
    final currency = await store.read(_currencyKey);
    final showFiat = await store.read(_showFiatKey);
    final favourites = await store.read(_favouritesKey);
    final hide = await store.read(_hideKey);
    final paymentAnimations = await store.read(_paymentAnimationsKey);
    final showCancelled = await store.read(_showCancelledKey);
    final paymentSound = await store.read(_paymentSoundKey);
    final paymentHaptics = await store.read(_paymentHapticsKey);
    final autoLock = await store.read(_autoLockKey);
    final language = await store.read(_languageKey);
    final helpLanguage = await store.read(_helpLanguageKey);
    final advanced = await store.read(_advancedKey);
    final advancedPrefs = await store.read(_advancedPrefsKey);
    final legacyDirect = (advancedPrefs ?? '').split('|').first.split(',').contains('directReceiving');
    final phone = ref.watch(phonePaymentsProvider);
    var payments = await store.read(_paymentsKey);
    if (phone) payments = await _migrateQrMethod(store, payments, legacyDirect);
    final strategy = await store.read(_strategyKey);
    final splitChange = await store.read(_splitChangeKey);
    final postWay = await store.read(postWayKey);
    final tips = await store.read(tipsHiddenKey);
    final tourSeen = await store.read(phoneTourSeenKey);
    final receiveCode = await store.read(receiveCodeKey);
    Future<Map<String, int>> perChain(String Function(Chain) key) async => {
      for (final chain in Chain.values)
        chain.name: ?int.tryParse(await store.read(key(chain)) ?? ''),
    };
    final exported = await perChain(_exportedKey);
    final dismissed = await perChain(_dismissedKey);
    final firstSeen = await perChain(_firstSeenKey);
    final snapshots = <String, HistoryExportSnapshot>{};
    for (final chain in Chain.values) {
      final raw = await store.read(_snapshotKey(chain));
      if (raw == null) continue;
      try {
        snapshots[chain.name] = HistoryExportSnapshot.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      } catch (error) {
        // A damaged snapshot only makes the reminder count less; the next export rewrites it.
        logWarn(
          'settings',
          'damaged history snapshot for ${chain.name}: $error',
        );
      }
    }
    final settings = AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == theme,
        orElse: () => defaults.themeMode,
      ),
      fiatCurrency: (currency == null || currency.isEmpty)
          ? defaults.fiatCurrency
          : currency,
      showFiat: showFiat == null ? defaults.showFiat : showFiat == 'true',
      fiatFavourites: decodeFiatFavourites(favourites),
      hideBalances: hide == null ? defaults.hideBalances : hide == 'true',
      paymentAnimations: paymentAnimations != 'false',
      showCancelled: showCancelled != 'false',
      paymentSound: paymentSound != 'false',
      paymentHaptics: paymentHaptics != 'false',
      autoLockMinutes: switch (autoLock) {
        null => defaults.autoLockMinutes,
        _never => null,
        final m => int.tryParse(m) == null ? defaults.autoLockMinutes : autoLockChoice(int.parse(m)),
      },
      historyExportedAt: exported,
      historyReminderDismissedAt: dismissed,
      historyReminderFirstSeenAt: firstSeen,
      historyExportSnapshots: snapshots,
      // A code no translation has any more (a language removed) falls back to the system.
      language: appLanguages.any((a) => a.code == language) ? language : null,
      helpLanguage: appLanguages.any((a) => a.code == helpLanguage)
          ? helpLanguage
          : null,
      // A wallet that had the old Advanced options switch on keeps what it showed.
      advanced: (advancedPrefs != null
              ? AdvancedPrefs.decode(advancedPrefs)
              : advanced == 'true'
              ? const AdvancedPrefs(
                  features: {
                    AdvancedFeature.technicalDetails,
                    AdvancedFeature.serverDetails,
                    AdvancedFeature.recheckFromHeight,
                  },
                )
              : defaults.advanced)
          .withMode(fileMode),
      // Direct was the Advanced page's "Direct receiving" switch before 26.10.13.
      payments: PaymentPrefs.decode(payments, legacyDirect: legacyDirect, phone: phone),
      useStatusSite: site,
      sendStrategy: SelectionStrategy.values.firstWhere(
        (v) => v.name == strategy,
        orElse: () => defaults.sendStrategy,
      ),
      splitChange: splitChange == null
          ? defaults.splitChange
          : splitChange == 'true',
      postWay: postWay == null ? defaults.postWay : PostWay.parse(postWay),
      hiddenTips: _tipIds(tips),
      phoneTourSeen: tourSeen == 'true',
      receiveCode: ReceiveCode.parse(receiveCode),
    );
    // The network mode and the Epicbox switch reach the runtime here (network_gate.dart);
    // main.dart set the mode at launch.
    NetGate.set(settings.advanced.networkMode);
    NetGate.setPayments(settings.payments);
    NetGate.setExperimental(settings.advanced);
    return settings;
  }

  /// The first start of the version that made QR a phone method and File an Advanced one: a
  /// phone that already has a wallet keeps File (saved on explicitly when it was on or never
  /// chosen), a new install does not get it. Runs once; returns the stored payments value.
  static Future<String?> _migrateQrMethod(
    SecretStore store,
    String? payments,
    bool legacyDirect,
  ) async {
    if (await store.read(_qrMethodKey) != null) return payments;
    var hadWallet = false;
    for (final chain in Chain.values) {
      final sealed = await store.read('wallet.${chain.name}.pinSealed');
      final backedUp = await store.read('wallet.${chain.name}.backedUp');
      if (sealed != null || backedUp != null) hadWallet = true;
    }
    if (hadWallet) {
      // As the version before read it: nothing stored means File on (QR on as well, the
      // phone's defaults otherwise).
      final decoded = PaymentPrefs.decode(payments, legacyDirect: legacyDirect, phone: true);
      final before = payments == null || payments.isEmpty ? decoded.copyWith(directFile: true) : decoded;
      if (before.directFile) {
        payments = before.encode();
        await store.write(_paymentsKey, payments);
      }
    }
    await store.write(_qrMethodKey, '1');
    return payments;
  }

  /// The ids saved under [tipsHiddenKey], a JSON list; anything else counts as none hidden.
  static Set<String> _tipIds(String? raw) {
    if (raw == null) return const {};
    try {
      return {...(jsonDecode(raw) as List).whereType<String>()};
    } catch (_) {
      return const {};
    }
  }

  Future<AppSettings> _current() async => state.value ?? await future;

  Future<void> _put(String key, String value, AppSettings next) async {
    await ref.read(secretStoreProvider).write(key, value);
    state = AsyncData(next);
  }

  Future<void> setThemeMode(ThemeMode mode) async =>
      _put(_themeKey, mode.name, (await _current()).copyWith(themeMode: mode));

  Future<void> setFiatCurrency(String currency) async {
    final code = currency.trim().toLowerCase();
    await _put(
      _currencyKey,
      code,
      (await _current()).copyWith(fiatCurrency: code),
    );
  }

  /// Pins [codes] (lower-cased, no repeats, no blanks) to the top of the currency list.
  Future<void> setFiatFavourites(List<String> codes) async {
    final list = decodeFiatFavourites(codes.join(','));
    await _put(_favouritesKey, list.join(','), (await _current()).copyWith(fiatFavourites: list));
  }

  Future<void> setShowFiat(bool show) async =>
      _put(_showFiatKey, '$show', (await _current()).copyWith(showFiat: show));

  Future<void> setHideBalances(bool hide) async =>
      _put(_hideKey, '$hide', (await _current()).copyWith(hideBalances: hide));

  Future<void> setPaymentAnimations(bool on) async =>
      _put(_paymentAnimationsKey, '$on', (await _current()).copyWith(paymentAnimations: on));

  Future<void> setShowCancelled(bool on) async =>
      _put(_showCancelledKey, '$on', (await _current()).copyWith(showCancelled: on));

  Future<void> setPaymentSound(bool on) async =>
      _put(_paymentSoundKey, '$on', (await _current()).copyWith(paymentSound: on));

  Future<void> setPaymentHaptics(bool on) async =>
      _put(_paymentHapticsKey, '$on', (await _current()).copyWith(paymentHaptics: on));

  Future<void> setSendStrategy(SelectionStrategy strategy) async => _put(
    _strategyKey,
    strategy.name,
    (await _current()).copyWith(sendStrategy: strategy),
  );

  Future<void> setSplitChange(bool on) async => _put(
    _splitChangeKey,
    '$on',
    (await _current()).copyWith(splitChange: on),
  );

  /// "Post payments" changed: stored, then handed to the open wallet session, which posts the
  /// next payment that way ([SessionNotifier] hands it over when a session opens).
  Future<void> setPostWay(PostWay way) async {
    await _put(postWayKey, way.name, (await _current()).copyWith(postWay: way));
    await applyPostWay(ref.read(sessionProvider), way);
  }

  /// The Advanced page: one feature switch or the network mode changed.
  /// A new network mode applies at once ([NetGate], [networkModeProvider]) and goes to
  /// settings.toml (`network_mode_file.dart`); the store keeps the features only.
  Future<void> setAdvanced(AdvancedPrefs prefs) async {
    // The store first: a new mode rebuilds these settings, and the rebuild reads the store.
    await ref.read(secretStoreProvider).write(_advancedPrefsKey, prefs.encode(mode: false));
    if (networkModeIn(ref.read(hostSettingsProvider)) != prefs.networkMode) {
      NetGate.set(prefs.networkMode);
      await saveNetworkMode(prefs.networkMode, ref.read(hostSettingsProvider.notifier).setAll);
    }
    state = AsyncData((await _current()).copyWith(advanced: prefs));
    NetGate.set(prefs.networkMode);
    NetGate.setExperimental(prefs);
  }

  /// Settings › Transactions changed. The Epicbox switch reaches the gate before anything
  /// reads the new settings (network_gate.dart).
  Future<void> setPayments(PaymentPrefs prefs) async {
    NetGate.setPayments(prefs);
    await _put(_paymentsKey, prefs.encode(), (await _current()).copyWith(payments: prefs));
  }

  Future<void> setFeature(AdvancedFeature f, bool on) async =>
      setAdvanced((await _current()).advanced.withFeature(f, on));

  /// One mode change at a time, in the order of the taps: each reads the settings as the one
  /// before left them, so the last mode chosen is the one that stays.
  Future<void> _modeChain = Future.value();

  Future<void> setNetworkMode(NetworkMode mode) {
    final run = _modeChain.then((_) async => setAdvanced((await _current()).advanced.withMode(mode)));
    _modeChain = run.catchError((Object _) {});
    return run;
  }

  /// The first-unlock tour was shown: written first, and the state copied after the write from
  /// what the settings are then, so a setting saved meanwhile is not undone.
  Future<void> markPhoneTourSeen() async {
    final store = ref.read(secretStoreProvider);
    await store.write(phoneTourSeenKey, 'true');
    state = AsyncData((await _current()).copyWith(phoneTourSeen: true));
  }

  /// Receive's code was switched to [code]: kept, so the next Receive opens on it. Written
  /// first, like [markPhoneTourSeen].
  Future<void> setReceiveCode(ReceiveCode code) async {
    final store = ref.read(secretStoreProvider);
    await store.write(receiveCodeKey, code.name);
    state = AsyncData((await _current()).copyWith(receiveCode: code));
  }

  /// Advanced › Node failover (`node_failover.dart`).
  Future<void> setNodeFailover(bool on) async =>
      setAdvanced((await _current()).advanced.withNodeFailover(on));

  /// Settings › Privacy › Use the status site: `status.enabled` in the settings file; applies
  /// at once ([statusSite]).
  Future<void> setUseStatusSite(bool on) async {
    statusSite.on = on;
    final next = (await _current()).copyWith(useStatusSite: on);
    await ref.read(hostSettingsProvider.notifier).set('online.status_site', on);
    state = AsyncData(next);
  }

  Future<void> setAutoLockMinutes(int? minutes) async => _put(
    _autoLockKey,
    minutes?.toString() ?? _never,
    (await _current()).copyWith(autoLockMinutes: () => minutes),
  );

  /// Sets the app's language to [code] from `appLanguages`, or back to the system's for null.
  Future<void> setLanguage(String? code) async {
    assert(code == null || appLanguages.any((a) => a.code == code));
    final store = ref.read(secretStoreProvider);
    if (code == null) {
      await store.delete(_languageKey);
    } else {
      await store.write(_languageKey, code);
    }
    state = AsyncData((await _current()).copyWith(language: () => code));
  }

  /// Sets the language of the help topics to [code] from `appLanguages`, or back to following
  /// the app's language for null.
  Future<void> setHelpLanguage(String? code) async {
    assert(code == null || appLanguages.any((a) => a.code == code));
    final store = ref.read(secretStoreProvider);
    if (code == null) {
      await store.delete(_helpLanguageKey);
    } else {
      await store.write(_helpLanguageKey, code);
    }
    state = AsyncData((await _current()).copyWith(helpLanguage: () => code));
  }

  /// Records a successful history backup export on [chain] at [when], with what it held.
  Future<void> setHistoryExported(
    Chain chain,
    DateTime when, {
    HistoryExportSnapshot snapshot = const HistoryExportSnapshot(),
  }) async {
    final current = await _current();
    final seconds = when.millisecondsSinceEpoch ~/ 1000;
    await ref
        .read(secretStoreProvider)
        .write(_snapshotKey(chain), jsonEncode(snapshot.toJson()));
    await _put(
      _exportedKey(chain),
      '$seconds',
      current.copyWith(
        historyExportedAt: {...current.historyExportedAt, chain.name: seconds},
        historyExportSnapshots: {
          ...current.historyExportSnapshots,
          chain.name: snapshot,
        },
      ),
    );
  }

  /// Drops [chain]'s history backup export and reminder records, so a new wallet on that
  /// network does not inherit the deleted wallet's dates. Called by the delete flow; any key
  /// added for the reminder belongs here too.
  Future<void> forgetHistoryBackup(Chain chain) async {
    final current = await _current();
    final store = ref.read(secretStoreProvider);
    await store.delete(_exportedKey(chain));
    await store.delete(_dismissedKey(chain));
    await store.delete(_firstSeenKey(chain));
    await store.delete(_snapshotKey(chain));
    state = AsyncData(
      current.copyWith(
        historyExportedAt: {...current.historyExportedAt}..remove(chain.name),
        historyReminderDismissedAt: {...current.historyReminderDismissedAt}
          ..remove(chain.name),
        historyReminderFirstSeenAt: {...current.historyReminderFirstSeenAt}
          ..remove(chain.name),
        historyExportSnapshots: {...current.historyExportSnapshots}
          ..remove(chain.name),
      ),
    );
  }

  /// Records that the history backup reminder on [chain] was dismissed at [when].
  Future<void> dismissHistoryReminder(Chain chain, DateTime when) async {
    final current = await _current();
    final seconds = when.millisecondsSinceEpoch ~/ 1000;
    await _put(
      _dismissedKey(chain),
      '$seconds',
      current.copyWith(
        historyReminderDismissedAt: {
          ...current.historyReminderDismissedAt,
          chain.name: seconds,
        },
      ),
    );
  }

  /// Records at [when] that the history backup reminder on [chain] first had something to
  /// remind of. Keeps the first time: later calls change nothing.
  Future<void> markHistoryReminderSeen(Chain chain, DateTime when) async {
    final current = await _current();
    if (current.historyReminderFirstSeenAt.containsKey(chain.name)) return;
    final seconds = when.millisecondsSinceEpoch ~/ 1000;
    await _put(
      _firstSeenKey(chain),
      '$seconds',
      current.copyWith(
        historyReminderFirstSeenAt: {
          ...current.historyReminderFirstSeenAt,
          chain.name: seconds,
        },
      ),
    );
  }

  /// Hides the inline guide [id] for good (its X).
  Future<void> hideTip(String id) async {
    final current = await _current();
    if (current.hiddenTips.contains(id)) return;
    final next = {...current.hiddenTips, id};
    await _put(
      tipsHiddenKey,
      jsonEncode(next.toList()..sort()),
      current.copyWith(hiddenTips: next),
    );
  }

  /// Shows every hidden guide again (Settings, Show tips again).
  Future<void> showTipsAgain() async {
    final current = await _current();
    await ref.read(secretStoreProvider).delete(tipsHiddenKey);
    state = AsyncData(current.copyWith(hiddenTips: const {}));
  }
}
