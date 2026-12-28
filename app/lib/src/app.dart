// SPDX-License-Identifier: Apache-2.0
import 'scan/incoming_link.dart' show incomingLinkProvider;
import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_log.dart';
import 'announcements/announcements_service.dart' show announcementsProvider;
import 'connection_state.dart';
import 'l10n.dart';
import 'node_failover_phone.dart';
import 'price.dart' show paymentRateFeedProvider, priceProvider, priceStateOfProvider;
import 'providers.dart';
import 'restore_scan.dart';
import 'secret_store.dart' show PlatformBiometricStore;
import 'presence/app_parts.dart' show PresenceLockCheck, presenceLockCheckProvider;
import 'presence/background_hold.dart' show backgroundHoldProvider;
import 'presence/presence.dart' show Presence, presenceProvider;
import 'presence/receive_watch.dart' show receiveWatchProvider;
import 'send_wait.dart' show sendWaitProvider;
import 'settings.dart';
import 'ui/settings_file_notices.dart';
import 'ui/common.dart';
import 'ui/kit/kit_tokens.dart' show Kit;
import 'ui/more_below.dart';
import 'ui/launch_screen.dart';
import 'ui/phone_frame.dart';
import 'ui/theme/advanced.dart';
import 'ui/theme/tokens.dart';
import 'updater.dart';

/// The web preview build (tool/build_preview.sh): shows the Demo label.
const bool _demoLabel = bool.fromEnvironment('WFE_WEB_FAKE');

/// Root widget. Expects a `ProviderScope` above it.
class WalletApp extends ConsumerStatefulWidget {
  const WalletApp({super.key});

  @override
  ConsumerState<WalletApp> createState() => _WalletAppState();
}

class _WalletAppState extends ConsumerState<WalletApp> {
  final _navigator = GlobalKey<NavigatorState>();

  /// When the app last left the front with a wallet open, until it locks or returns.
  DateTime? _leftAt;

  /// The timeout passed while a scan or a payment was running; lock once it ends.
  bool _lockDue = false;

  /// Runs while the app is away with a wallet open: Android keeps the process, and with it the
  /// session and its listener, so the wallet closes when the auto-lock time passes there. iOS
  /// suspends it, and the check on return locks instead.
  Timer? _awayTimer;

  late final PresenceLockCheck _lockHook = ref.read(presenceLockCheckProvider);

  @override
  void initState() {
    super.initState();
    // Presence is the one lifecycle observer for locking, network and timers (presence.dart):
    // it tells this when the app leaves the front, asks it for the auto-lock check on return,
    // and counts finished returns.
    ref.listenManual(presenceProvider, (_, _) {});
    ref.listenManual(presenceProvider.select((p) => p.presence == Presence.front), (_, front) {
      if (!front) _left();
    });
    ref.listenManual(presenceProvider.select((p) => p.returned), (_, _) => _returned());
    _lockHook.check = _lockCheck;
    // Alive for the app's life: it drains the payments address whenever a wallet opens.
    ref.listenManual(paymentsDrainProvider, (_, _) {});
    // Alive for the app's life: a link another app opened is taken from the start, so an invite
    // waits in the invite inbox until a wallet is open (invite_links.dart), and a payment link's
    // wait for the unlock counts from its arrival (linkMaxAge).
    ref.listenManual(incomingLinkProvider, (_, _) {});
    // Alive for the app's life: a node that read offline is asked again when presence says so.
    ref.listenManual(nodeRecheckProvider, (_, _) {});
    // Alive for the app's life: a node that stops answering is left for the best working one
    // of the list for this session; the status card names the node in use.
    ref.listenManual(nodeFailoverWatchProvider, (_, _) {});
    // A wallet rebuilt from its phrase finishes its scan from block 0 by itself, after every
    // unlock (restore_scan.dart); Home shows where it stands.
    ref.listenManual(restoreScanProvider, (_, _) {});
    // Alive for the app's life: BT Labs' signed announcements, fetched on schedule while the
    // switch in Settings › Advanced is on (announcements/announcements_service.dart).
    ref.listenManual(announcementsProvider, (_, _) {});
    // Alive for the app's life: gives the shown price to the History CSV's fiat columns (price.dart).
    ref.listenManual(paymentRateFeedProvider, (_, _) {});
    // Alive for the app's life: a send waiting for its answer wants the send hold, which keeps
    // the app running in the background (send_wait.dart).
    ref.listenManual(sendWaitProvider, (_, _) {});
    // Alive for the app's life: a copied or shared receive address wants the receive hold.
    ref.listenManual(receiveWatchProvider, (_, _) {});
  }

  @override
  void dispose() {
    _awayTimer?.cancel();
    if (_lockHook.check == _lockCheck) _lockHook.check = null;
    super.dispose();
  }

  /// The app left the front (presence `leaving` or `held`).
  void _left() {
    logInfo('app', 'left the front');
    // A download Android's network cut stops meanwhile carries on at the return, and so
    // does a scan.
    ref.read(updateProvider.notifier).paused();
    ref.read(scanProvider.notifier).pause();
    ref.read(nodeFailoverWatchProvider.notifier).paused();
    if (ref.exists(priceProvider)) ref.read(priceProvider.notifier).paused();
    if (_leftAt == null &&
        ref.read(sessionProvider) != null &&
        !ref.read(autoLockHoldProvider.notifier).onTrip) {
      _leftAt = ref.read(clockProvider)();
      _armAwayTimer();
    }
  }

  /// Presence asks on return, after closing a kept session and before it touches the network:
  /// true when the wallet locked. [away] is presence's count; the auto-lock counts from
  /// [_leftAt], which a picker or the scanner ([AutoLockHold.onTrip]) never sets. A running
  /// payment is not cut: the lock follows its end ([_onHoldEnded]).
  Future<bool> _lockCheck(Duration away) async {
    _awayTimer?.cancel();
    _awayTimer = null;
    if (!mounted) return false;
    if (ref.read(autoLockHoldProvider.notifier).onTrip) {
      _leftAt = null;
      return false;
    }
    if (!_timedOut()) return false;
    if (ref.read(autoLockHoldProvider) > 0 || ref.read(scanProvider.notifier).holdsLock) {
      _lockDue = true;
      return false;
    }
    // The unlock that follows checks for an update.
    return _lock();
  }

  /// Presence finished a return (lock check, network, delivery wake, node recheck).
  void _returned() {
    if (!mounted) return;
    logInfo('app', 'back in front');
    // An update that waited for the install permission carries on, lock or no lock.
    unawaited(ref.read(updateProvider.notifier).resumed());
    ref.read(nodeFailoverWatchProvider.notifier).resumed();
    ref.read(scanProvider.notifier).resume();
    if (ref.exists(priceProvider)) ref.read(priceProvider.notifier).resumed();
    // The price's state is read off the clock again: its timer stood still while away.
    ref.invalidate(priceStateOfProvider);
    // Only after the app was away with a wallet open: a picker is not an opening.
    if (_leftAt != null) _checkForUpdate();
    _leftAt = null;
  }

  /// Opening the app again without an unlock looks for an update, as start and unlock do
  /// (home). Coming back from a picker or the scanner is not an opening.
  void _checkForUpdate() {
    if (ref.read(sessionProvider) == null) return;
    unawaited(ref.read(updateProvider.notifier).checkOnOpening());
  }

  /// Whether the time away reached the auto-lock setting.
  bool _timedOut() {
    final leftAt = _leftAt;
    final settings = ref.read(appSettingsProvider).value ?? const AppSettings();
    final minutes = settings.autoLockMinutes;
    if (leftAt == null || minutes == null) return false;
    final away = ref.read(clockProvider)().difference(leftAt);
    return away >= Duration(minutes: minutes);
  }

  /// The setting as it is now; a change while away counts from the next time away.
  void _armAwayTimer() {
    _awayTimer?.cancel();
    _awayTimer = null;
    final settings = ref.read(appSettingsProvider).value ?? const AppSettings();
    final minutes = settings.autoLockMinutes;
    if (minutes == null) return;
    _awayTimer = Timer(Duration(minutes: minutes), _lockAway);
  }

  /// The auto-lock time passed in the background. A payment or a scan is not cut: it locks
  /// once that ends ([_onHoldEnded], [_onScanEnded], and the check on return). A recheck the app
  /// started by itself does not hold it ([ScanNotifier.recheckByItself]).
  void _lockAway() {
    _awayTimer = null;
    if (_leftAt == null || ref.read(autoLockHoldProvider) > 0) return;
    if (ref.read(scanProvider.notifier).holdsLock) return;
    _lock(away: true);
  }

  void _onScanEnded() {
    if (!_due) return;
    // A payment is under way: the lock follows its end ([_onHoldEnded]).
    if (ref.read(autoLockHoldProvider) > 0) {
      _lockDue = true;
      return;
    }
    _lock();
  }

  /// The last auto-lock hold ended: a lock it held up comes now, once the code that waited for
  /// the held call has run.
  void _onHoldEnded() {
    if (!_due) return;
    Timer.run(() {
      if (!mounted || !_due) return;
      if (ref.read(autoLockHoldProvider) > 0 || ref.read(scanProvider.notifier).holdsLock) return;
      _lock(away: ref.read(presenceProvider).presence != Presence.front);
    });
  }

  /// A lock waits for a scan or a payment to end, or the time away has passed by now.
  bool get _due => _lockDue || (_leftAt != null && _timedOut());

  /// Locks the wallet; true when it did.
  bool _lock({bool away = false}) {
    _lockDue = false;
    _leftAt = null;
    _awayTimer?.cancel();
    _awayTimer = null;
    final context = _navigator.currentContext;
    if (context == null || ref.read(sessionProvider) == null) return false;
    // Nothing to ask for on the way back in.
    if (ref.read(hasPinProvider).value == false) return false;
    logInfo('session', away ? 'auto-lock in background' : 'auto-lock');
    // Locked in the background while a hold is wanted: the wallet locks as always, and its
    // session stays open for the hold (background_hold.dart).
    final hold = ref.read(backgroundHoldProvider.notifier);
    lockWallet(context, ref, reason: LockReason.timeout, handOff: away ? hold.keep : null);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(scanProvider.select((s) => s.running), (was, running) {
      if (was == true && !running) _onScanEnded();
    });
    ref.listen(autoLockHoldProvider, (_, holds) {
      if (holds == 0) _onHoldEnded();
    });
    ref.listen(sessionProvider, (_, session) {
      if (session == null) {
        _leftAt = null;
        _lockDue = false;
        _awayTimer?.cancel();
        _awayTimer = null;
      }
    });
    final settings = ref.watch(appSettingsProvider).value;
    final themeMode = settings?.themeMode ?? ThemeMode.system;
    return MaterialApp(
      scrollBehavior: const MoreBelowScrollBehavior(),
      onGenerateTitle: (context) => context.l10n.appTitle,
      navigatorKey: _navigator,
      debugShowCheckedModeBanner: false,
      // Null follows the system's languages; Flutter picks the first one we translate, else
      // English (the first supported locale).
      locale: settings?.locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        // The system biometric prompt is not a widget, so it gets the current words here.
        final biometrics = ref.read(biometricStoreProvider);
        if (biometrics is PlatformBiometricStore) {
          final l = context.l10n;
          biometrics.prompt = (
            title: l.biometricPromptTitle,
            subtitle: l.biometricPromptSubtitle,
            usePin: l.biometricPromptUsePin,
          );
        }
        final framed = PhoneFrame(
          child: _BottomGap(
          child: SettingsFileNotices(
            child: AdvancedOptions(
              prefs: ref.watch(advancedPrefsProvider),
              child: child!,
            ),
          ),
          ),
        );
        // The web preview is a demo and says so on every screen (WFE_WEB_FAKE is never set in
        // a real build, so this branch is removed from it).
        if (!_demoLabel) return framed;
        return Stack(
          children: [
            framed,
            Positioned(
              top: 4,
              right: 6,
              child: SafeArea(
                child: IgnorePointer(
                  child: Material(
                    type: MaterialType.transparency,
                    child: Semantics(
                      label: 'Demo',
                      child: ExcludeSemantics(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xCC000000),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            child: Text(
                              'Demo',
                              style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      themeMode: themeMode,
      theme: buildWalletTheme(protocolLight, Brightness.light),
      darkTheme: buildWalletTheme(protocolDark, Brightness.dark),
      home: const LaunchScreen(),
    );
  }
}

/// Keeps [Kit.gutter] between the screen's bottom edge and whatever a page stands on it (a
/// button, a sheet's last row, the tab bar) where the system gives no bottom inset (a phone
/// with no gesture bar, the web preview, a desktop window): the frames' `.foot` never sits on
/// the edge. A real inset larger than that is kept as it is; the keyboard's inset is not touched.
class _BottomGap extends StatelessWidget {
  const _BottomGap({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.viewPadding.bottom >= Kit.gutter) return child;
    return MediaQuery(
      data: media.copyWith(
        padding: media.viewInsets.bottom > 0 ? media.padding : media.padding.copyWith(bottom: math.max(media.padding.bottom, Kit.gutter)),
        viewPadding: media.viewPadding.copyWith(bottom: Kit.gutter),
      ),
      child: child,
    );
  }
}
