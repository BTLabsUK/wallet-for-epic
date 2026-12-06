// SPDX-License-Identifier: Apache-2.0
// The price noted against a payment for the History CSV's fiat columns: what the archive keeps,
// how it reads back, and when a payment is given one.
import 'package:epic_wallet/src/history/meta_store.dart';
import 'package:epic_wallet/src/history/payment_rate_note.dart';
import 'package:epic_wallet/src/history/wallet_history.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _created = 1790000000;
final _now = DateTime.fromMillisecondsSinceEpoch((_created + 600) * 1000, isUtc: true);
const _rate = PaymentRate(price: 0.02, currency: 'usd', atUnix: _created + 300);

TxEntry _row(String slate, {int created = _created, TxStatus status = TxStatus.confirmed}) => fakeTx(
  key: 's:$slate',
  id: 1,
  slateId: slate,
  kind: TxKind.received,
  status: status,
  createdAtUnix: created,
  amountCredited: BigInt.from(100000000),
);

/// 0.5 a EPIC, fetched at [_created].
class _Price extends PriceNotifier {
  _Price({this.at});
  final DateTime? at;

  @override
  Future<double?> build() async => 0.5;

  @override
  DateTime? pricedAt(String currency) => at;
}

void main() {
  group('paymentRateFeedProvider', () {
    Future<PaymentRate?> fed({required bool show, DateTime? at}) async {
      final container = ProviderContainer(
        overrides: [
          priceProvider.overrideWith(() => _Price(at: at)),
          fiatChoiceProvider.overrideWith((ref) async => (show: show, currency: 'eur')),
        ],
      );
      addTearDown(() {
        container.dispose();
        expect(paymentRateNow(), isNull);
      });
      await container.read(fiatChoiceProvider.future);
      await container.read(priceProvider.future);
      container.listen(paymentRateFeedProvider, (_, _) {});
      return paymentRateNow();
    }

    test('gives the price the app shows, with the currency and the time it was fetched', () async {
      final at = DateTime.fromMillisecondsSinceEpoch(1790000123 * 1000, isUtc: true);
      expect(await fed(show: true, at: at), const PaymentRate(price: 0.5, currency: 'eur', atUnix: 1790000123));
    });

    test('gives none while fiat is hidden or the price was never fetched', () async {
      expect(await fed(show: false, at: DateTime.now()), isNull);
      expect(await fed(show: true), isNull);
    });
  });


  group('Meta', () {
    test('writes payment_rates only when there are some, and reads them back', () {
      expect(Meta().toJson(), isNot(contains('payment_rates')));
      final meta = Meta()..paymentRates['a'] = _rate;
      final json = meta.toJson();
      expect(json['payment_rates'], {
        'a': {'price': 0.02, 'currency': 'usd', 'at_unix': _created + 300},
      });
      expect(Meta.fromJson(json).paymentRates, {'a': _rate});
    });

    test('a file from before the rates opens with none', () {
      expect(Meta.fromJson(Meta().toJson()).paymentRates, isEmpty);
    });

    test('an entry that is not a price, a code and a time is left out, the rest is kept', () {
      final json = Meta().toJson();
      json['payment_rates'] = {
        'good': {'price': 1, 'currency': 'eur', 'at_unix': 5},
        'zero': {'price': 0, 'currency': 'eur', 'at_unix': 5},
        'negative': {'price': -1, 'currency': 'eur', 'at_unix': 5},
        'text': {'price': 'x', 'currency': 'eur', 'at_unix': 5},
        'nocode': {'price': 1, 'currency': '', 'at_unix': 5},
        'notime': {'price': 1, 'currency': 'eur'},
        'shape': 7,
      };
      expect(Meta.fromJson(json).paymentRates.keys, ['good']);
      json['payment_rates'] = 'nonsense';
      expect(Meta.fromJson(json).paymentRates, isEmpty);
    });
  });

  group('WalletHistory', () {
    test('keeps the first rate of a payment and puts it on the row', () async {
      final history = WalletHistory.memory();
      await history.recordRates(['a'], _rate);
      await history.recordRates(['a', 'b'], const PaymentRate(price: 0.5, currency: 'eur', atUnix: _created + 900));
      final rows = history.transactions([_row('a'), _row('b'), _row('c')]);
      expect({for (final t in rows) t.slateId: t.fiatRate?.price}, {'a': 0.02, 'b': 0.5, 'c': null});
      final csv = history.csv([_row('a'), _row('c')], null).trim().split('\n');
      expect(csv[1].split(',').sublist(13, 16), ['', '0.02', 'USD']);
      expect(csv[2].split(',').sublist(13, 16), ['', '', '']);
    });
  });

  group('paymentsToRate', () {
    test('a new, recent payment gets the rate', () {
      expect(paymentsToRate([_row('a'), _row('b')], {}, _rate, _now), {'a', 'b'});
    });

    test('nothing without a price, with a price that is not above zero, or one gone stale', () {
      expect(paymentsToRate([_row('a')], {}, null, _now), isEmpty);
      expect(paymentsToRate([_row('a')], {}, const PaymentRate(price: 0, currency: 'usd', atUnix: _created), _now), isEmpty);
      expect(paymentsToRate([_row('a')], {}, const PaymentRate(price: double.nan, currency: 'usd', atUnix: _created), _now), isEmpty);
      final late = _now.add(paymentRateWindow + const Duration(minutes: 1));
      expect(paymentsToRate([_row('a', created: _created + 3600)], {}, _rate, late), isEmpty);
    });

    test('a payment already noted, cancelled, old or with no slate id is left out', () {
      final old = _row('old', created: _created - 7200);
      final noSlate = fakeTx(key: 'c:1', id: 2, kind: TxKind.received, status: TxStatus.confirmed, createdAtUnix: _created);
      final live = [_row('a'), _row('x', status: TxStatus.cancelled), old, noSlate];
      expect(paymentsToRate(live, {'a'}, _rate, _now), isEmpty);
      expect(paymentsToRate(live, {}, _rate, _now), {'a'});
    });

    test('the default price source gives none', () {
      expect(paymentRateNow(), isNull);
    });
  });
}
