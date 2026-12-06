// SPDX-License-Identifier: Apache-2.0
// The price's state turns "Not updated" by itself: at the boundary, within a minute of a clock
// that moved on while the timer stood still (a sleeping device), at once when the app comes back
// (the state is invalidated), and back to current on a new snapshot.
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/rates/price_state.dart';
import 'package:epic_wallet/src/rates/rates_models.dart';
import 'package:epic_wallet/src/rates/rates_providers.dart';
import 'package:epic_wallet/src/settings.dart' show clockProvider;
import 'package:epic_wallet/src/settings_file/host_settings.dart' show appConfig;
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _asOf = DateTime.utc(2026, 12, 3, 10);

RatesSnapshot _snapshot(DateTime asOf) => RatesSnapshot(
  asOf: asOf,
  expiresAt: asOf.add(const Duration(hours: 48)),
  epicUsd: 1.03,
  epicAsOf: asOf,
  change24h: 3.1,
  volumeUsd24h: 12000,
  markets: 3,
  status: EpicStatus.ok,
  fxDate: '2026-12-03',
  rates: const {'usd': 1.03},
  fxAgeDays: const {},
  serial: 7,
);

class _Rates extends RatesNotifier {
  @override
  Future<RatesSnapshot?> build() async => _snapshot(_asOf);

  void hold(RatesSnapshot s) => state = AsyncData(s);
}

/// A container whose wall clock is the fake time plus [jump]: the part a sleeping device's
/// timers never see.
({ProviderContainer container, List<PriceFreshness> seen}) _start(FakeAsync async, Duration Function() jump) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => _asOf.add(jump() + async.elapsed)),
      ratesSnapshotProvider.overrideWith(_Rates.new),
    ],
  );
  final seen = <PriceFreshness>[];
  container.listen(priceStateOfProvider('usd'), (_, next) => seen.add(next.freshness), fireImmediately: true);
  async.elapse(Duration.zero);
  return (container: container, seen: seen);
}

void main() {
  final old = appConfig.ratesOld;

  test('the state turns not updated a moment after the boundary', () {
    fakeAsync((async) {
      final (:container, :seen) = _start(async, () => Duration.zero);
      expect(seen.last, PriceFreshness.current);
      async.elapse(old - const Duration(seconds: 5));
      expect(seen.last, PriceFreshness.current);
      async.elapse(const Duration(seconds: 7));
      expect(seen.last, PriceFreshness.notUpdated);
      container.dispose();
    });
  });

  test('a clock that moved on while the timer stood still is read within a minute', () {
    fakeAsync((async) {
      var jump = Duration.zero;
      final (:container, :seen) = _start(async, () => jump);
      expect(seen.last, PriceFreshness.current);
      // The device slept past the boundary: the wall clock moved, the timers did not.
      jump = old + const Duration(minutes: 33);
      async.elapse(priceStateRecheck);
      expect(seen.last, PriceFreshness.notUpdated);
      container.dispose();
    });
  });

  test('back on screen the state is read again at once; a new snapshot makes it current', () {
    fakeAsync((async) {
      var jump = Duration.zero;
      final (:container, :seen) = _start(async, () => jump);
      jump = old + const Duration(minutes: 33);
      // What app.dart and the desktop shell do on resume.
      container.invalidate(priceStateOfProvider);
      async.elapse(Duration.zero);
      expect(seen.last, PriceFreshness.notUpdated);
      (container.read(ratesSnapshotProvider.notifier) as _Rates).hold(_snapshot(_asOf.add(jump)));
      async.elapse(Duration.zero);
      expect(seen.last, PriceFreshness.current);
      container.dispose();
    });
  });
}
