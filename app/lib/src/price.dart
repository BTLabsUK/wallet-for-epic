// SPDX-License-Identifier: Apache-2.0
/// The EPIC price in the user's display currency, from BT Labs' signed rates ([RatesPriceSource]).
///
/// Prices are decoration: a missing price never blocks anything, it only hides the fiat line.
library;

import 'dart:async';
import 'dart:math' show Random;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_log.dart';
import 'advanced.dart' show NetworkMode;
import 'amount.dart';
import 'history/payment_rate_note.dart' show noPaymentRate, paymentRateNow;
import 'history/tx_rates.dart' show TxRates;
import 'models.dart' show PaymentRate;
import 'providers.dart';
import 'rates/money_format.dart';
import 'rates/price_state.dart';
import 'rates/rates_models.dart';
import 'rates/rates_client.dart' show jittered;
import 'rates/rates_providers.dart';
import 'settings_file/host_settings.dart' show HostSettings, appConfig;
import 'settings_file/settings_providers.dart' show hostSettingsProvider;
import 'settings.dart';
import 'wallet_service.dart' show Chain;

/// How often [priceProvider] asks for a new price while the app is on screen
/// (`rates.refresh_min`), before the jitter of plus or minus 20 % ([priceRandomProvider]).
Duration get priceRefreshInterval => appConfig.ratesRefresh;

/// The random source of the refresh timer's jitter; tests override it with a fixed one.
final priceRandomProvider = Provider<Random>((ref) => Random());

/// The price of one EPIC in a currency.
abstract interface class PriceSource {
  /// Null when the price is not available. Never throws.
  Future<double?> price(String currency);
}

/// The price from the rates snapshot ([ratesSnapshotProvider]): one request to the rates API
/// serves every currency, so the currency asked for never reaches the server.
class RatesPriceSource implements PriceSource {
  const RatesPriceSource(this._ref);

  final Ref _ref;

  @override
  Future<double?> price(String currency) async {
    try {
      final snapshot = await _ref.read(ratesSnapshotProvider.notifier).refresh();
      return snapshot == null ? null : offeredPrice(snapshot, currency);
    } on Object catch (error) {
      logInfo('price', 'no price: ${error.runtimeType}');
      return null;
    }
  }
}

final priceSourceProvider = Provider<PriceSource>((ref) => RatesPriceSource(ref));

/// Whether prices are offered at all: `[online] price` on in settings.toml and a rates API in
/// app-config.toml.
bool pricesOffered(HostSettings s) => s.priceEnabled && s.ratesLatest != null;

/// The chain whose prices are asked for: the open wallet's. The desktop overrides it with the
/// chain it runs on (`main_desktop.dart`). Null while none is known.
final priceChainProvider = Provider<Chain?>((ref) => ref.watch(walletConfigProvider.select((c) => c?.chain)));

/// Whether a price is wanted, and in which currency. The phone: Settings' fiat switch and
/// currency, and no price on floonet and usernet, whose test coins are worthless. The desktop
/// reads the same settings.
final fiatChoiceProvider = FutureProvider<({bool show, String currency})>((ref) async {
  final chain = ref.watch(priceChainProvider);
  if (chain != null && chain != Chain.mainnet) return (show: false, currency: '');
  final settings = await ref.watch(appSettingsProvider.future);
  final stored = settings.fiatCurrency;
  // A code the catalogue does not have (yet) is shown as USD; the stored one is not touched.
  final known = ref.watch(currencyCatalogProvider.select((c) {
    final catalog = c.value;
    return catalog == null || catalog.list.isEmpty || catalog.has(stored);
  }));
  return (show: settings.showFiat, currency: known ? stored : 'usd');
});

/// Gets the past prices of the display currency for a History CSV export: `history/<code>.json`
/// and `daily/<code>.json` once each (none while the client holds them), whatever the number of
/// payments. Null, and the CSV's rate columns empty, when prices are off ([pricesOffered], the
/// fiat display off, a test network) or neither file can be had. Never throws.
final csvRatesLoaderProvider = Provider<Future<TxRates?> Function()>((ref) => () async {
  try {
    if (!pricesOffered(ref.read(hostSettingsProvider))) return null;
    final choice = await ref.read(fiatChoiceProvider.future);
    final code = choice.currency;
    if (!choice.show || code.isEmpty) return null;
    final client = ref.read(ratesClientProvider);
    final (history, daily) = await (client.history(code), client.daily(code)).wait;
    if (history == null && daily == null) return null;
    return TxRates(currency: code, history: history, daily: daily);
  } on Object catch (error) {
    logInfo('price', 'no past prices: ${error.runtimeType}');
    return null;
  }
});

/// US dollars, for as long as the catalogue holds no currency of the chosen code.
const Currency _usdFallback = Currency(
  code: 'usd',
  kind: CurrencyKind.fiat,
  digits: 2,
  symbol: 'US\$',
  narrow: '\$',
  flag: 'us',
  names: {'en': 'US dollar'},
  popular: 1,
  mark: '\$',
);

/// The currency the amounts are shown in: the catalogue's entry for the chosen code (US dollars
/// while none is known).
final displayCurrencyProvider = Provider<Currency>((ref) {
  final code = ref.watch(fiatChoiceProvider.select((c) => c.value?.currency ?? ''));
  final catalog = ref.watch(currencyCatalogProvider).value;
  return catalog?.of(code.isEmpty ? 'usd' : code) ?? _usdFallback;
});

/// How current the converted figures are for the chosen currency: from the held rates and the
/// clock. It changes by itself when the held file turns old or expires.
final priceStateProvider = Provider<PriceState>((ref) {
  final code = ref.watch(fiatChoiceProvider.select((c) => c.value?.currency ?? ''));
  return ref.watch(priceStateOfProvider(code.isEmpty ? 'usd' : code));
});

/// The longest [priceStateOfProvider] waits before it reads the clock again. A timer runs on the
/// system's monotonic clock, which stops while the device sleeps and does not follow a change of
/// the wall clock, so a single timer set to the boundary can fire long after it.
const Duration priceStateRecheck = Duration(minutes: 1);

/// [priceStateProvider] for any lower-case currency code: the picker's rows and the EPIC price
/// page, whose currency may differ from the display one. Derived again at the next boundary
/// (read again at least every [priceStateRecheck]), on a new snapshot and when the app comes back
/// to the screen (`app.dart`, the desktop shell).
final priceStateOfProvider = Provider.family<PriceState, String>((ref, code) {
  final snapshot = ref.watch(ratesSnapshotProvider).value;
  final now = ref.read(clockProvider);
  final oldAfter = appConfig.ratesOld;
  final maxAge = appConfig.ratesMaxAge;
  if (snapshot != null) {
    final at = nextPriceStateChange(snapshot, now(), oldAfter: oldAfter, maxAge: maxAge);
    if (at != null) {
      final wait = at.difference(now().toUtc()) + const Duration(seconds: 1);
      final timer = Timer(wait < priceStateRecheck ? wait : priceStateRecheck, ref.invalidateSelf);
      ref.onDispose(timer.cancel);
    }
  }
  return derivePriceState(snapshot: snapshot, currency: code, now: now(), oldAfter: oldAfter, maxAge: maxAge);
});

/// The price of one EPIC in the chosen currency, or null when prices are off or none has been
/// fetched. Refreshes every [priceRefreshInterval] while the app is on screen, and at its
/// return when the last ask is older than that ([PriceNotifier.paused], [PriceNotifier.resumed]).
/// A failed refresh keeps the last price for that currency, so one dropped request does not
/// blank every fiat line.
final priceProvider = AsyncNotifierProvider<PriceNotifier, double?>(
  PriceNotifier.new,
);

class PriceNotifier extends AsyncNotifier<double?> {
  /// Last good price per currency, for the life of the app.
  final Map<String, double> _cache = {};

  /// The app is off screen: no refresh until it is back.
  bool _paused = false;

  /// The refresh timer, and the currency it asks for; null while no price is asked for.
  Timer? _timer;
  String? _currency;

  /// When a price was last asked for.
  DateTime? _askedAt;

  /// When each currency's [_cache] price was last fetched, for [pricedAt].
  final Map<String, DateTime> _pricedAt = {};

  /// When the price held for [currency] was fetched; null when none has been.
  DateTime? pricedAt(String currency) => _pricedAt[currency];

  @override
  Future<double?> build() async {
    // settings.toml's `[online] price` off, or no source in app-config.toml: no price.
    final online = ref.watch(hostSettingsProvider.select(pricesOffered));
    if (!online) return null;
    final choice = await ref.watch(fiatChoiceProvider.future);
    if (!choice.show) return null;
    final currency = choice.currency;
    // The state flips when the held rates expire: ask again at once.
    ref.watch(priceStateProvider.select((s) => s.usable));
    // Node only and Kill switch ask for no price: the last one seen stays; leaving them
    // fetches again.
    if (ref.watch(networkModeProvider.select((m) => m == NetworkMode.nodeOnly || m == NetworkMode.killSwitch))) return _cache[currency];
    _currency = currency;
    if (!_paused) _startTimer(currency);
    ref.onDispose(() {
      _timer?.cancel();
      _timer = null;
      _currency = null;
    });
    return _fetch(currency);
  }

  /// One timer at a time, chained: the next is set when the refresh is done, with a new jitter of
  /// plus or minus 20 %, so clients do not ask the server in step.
  void _startTimer(String currency) {
    _timer?.cancel();
    final random = ref.read(priceRandomProvider);
    _timer = Timer(jittered(priceRefreshInterval, random), () async {
      _timer = null;
      await _refresh(currency);
      if (ref.mounted && !_paused && _timer == null && _currency == currency) _startTimer(currency);
    });
  }

  /// The app left the screen (`app.dart`): the timer stops.
  void paused() {
    _paused = true;
    _timer?.cancel();
    _timer = null;
  }

  /// Back on screen: a price older than [priceRefreshInterval] is asked for at once, and the
  /// timer runs again.
  void resumed() {
    if (!_paused) return;
    _paused = false;
    final currency = _currency;
    if (currency == null || !ref.mounted) return;
    _startTimer(currency);
    final at = _askedAt;
    if (at == null || ref.read(clockProvider)().difference(at) >= priceRefreshInterval) {
      unawaited(_refresh(currency));
    }
  }

  Future<double?> _fetch(String currency) async {
    _askedAt = ref.read(clockProvider)();
    final fresh = await ref.read(priceSourceProvider).price(currency);
    if (fresh != null) {
      _cache[currency] = fresh;
      // The time of the rates themselves when they come from the snapshot (a kept copy is older
      // than this ask); otherwise now.
      _pricedAt[currency] = (ref.exists(ratesSnapshotProvider) ? ref.read(ratesSnapshotProvider).value?.asOf : null) ?? ref.read(clockProvider)();
    }
    // An expired price is not shown (PriceState.usable); the next ask may bring a new one. With
    // no rates held at all the source's own answer stands (it has none of its own to give).
    final value = fresh ?? _cache[currency];
    if (!ref.mounted) return value;
    final held = ref.read(priceStateProvider);
    return held.freshness != PriceFreshness.none && !held.usable ? null : value;
  }

  Future<void> _refresh(String currency) async {
    final value = await _fetch(currency);
    if (ref.mounted) state = AsyncData(value);
  }
}

/// Gives [paymentRateNow] the price the app shows: the one it has, in the currency it shows, and
/// only when the app already asks for prices (nothing is fetched on its account). Watched by
/// the app's root.
final paymentRateFeedProvider = Provider<void>((ref) {
  paymentRateNow = () {
    if (!ref.exists(priceProvider)) return null;
    final price = ref.read(priceProvider);
    final choice = ref.read(fiatChoiceProvider).value;
    // A price still loading after a currency change is the old currency's.
    if (price.isLoading || choice == null || !choice.show) return null;
    final value = price.value;
    final at = ref.read(priceProvider.notifier).pricedAt(choice.currency);
    if (value == null || at == null) return null;
    return PaymentRate(price: value, currency: choice.currency, atUnix: at.millisecondsSinceEpoch ~/ 1000);
  };
  ref.onDispose(() => paymentRateNow = noPaymentRate);
});

/// `$12.34` for [amount] atomic units at [price] per EPIC in [currency]: its sign before the
/// figure, or its code after a no-break space ([MoneyFormat.amount]); the decimals are the
/// currency's.
String fiatText(BigInt amount, double price, Currency currency, {bool short = false}) =>
    MoneyFormat.amount(currency, amount / atomicPerEpic * price, short: short);
