// SPDX-License-Identifier: Apache-2.0
// What a failed HTTP send left behind is found again: LEPIC records the listener URL in full
// (scheme, port, `/v2/foreign`), also when the address was typed without a port.
import 'package:epic_wallet/l10n/app_localizations_en.dart';
import 'package:epic_wallet/l10n/app_localizations_th.dart';
import 'package:epic_wallet/l10n/app_localizations_zh.dart';
import 'package:epic_wallet/src/errors.dart' show leftWaiting, leftWaitingText, paymentErrorText, waitsInActivity;
import 'package:epic_wallet/src/wallet/stored_send.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _Rows extends Fake implements WalletSession {
  final rows = <TxEntry>[];
  bool unreadable = false;

  /// What a read of the rows, or of the balance, throws.
  Object? rowsError, summaryError;
  @override
  Future<List<TxEntry>> transactions({required bool refresh}) async {
    if (rowsError case final error?) throw error;
    return unreadable ? throw const WalletError(kind: WalletErrorKind.io, message: 'busy') : List.of(rows);
  }

  @override
  Future<WalletSummary> summary({required bool refresh, required BigInt minimumConfirmations}) async {
    if (summaryError case final error?) throw error;
    return WalletSummary(
      lastConfirmedHeight: BigInt.one,
      minimumConfirmations: minimumConfirmations,
      total: BigInt.from(5000000000),
      spendable: BigInt.from(5000000000),
      awaitingConfirmation: BigInt.zero,
      awaitingFinalization: BigInt.zero,
      immature: BigInt.zero,
      locked: BigInt.zero,
      validatedWithNode: true,
    );
  }
}

const _unnamed = WalletError(kind: WalletErrorKind.transportFailed, message: 'not reached');

Future<StoredSend> _failedSend(String recorded, String typed, {BigInt? amount, WalletError error = _unnamed}) async {
  final session = _Rows();
  final before = await SendBefore.take(session);
  session.rows.add(fakeTx(
    id: 7,
    slateId: 'slate-7',
    kind: TxKind.sent,
    status: TxStatus.awaitingRecipient,
    amountDebited: BigInt.from(1100000000),
    fee: BigInt.from(100000000),
    numInputs: 1,
    numOutputs: 0,
    counterparty: recorded,
    cancellable: true,
  ));
  return before.leftBehind(error: error, to: typed, amount: amount ?? BigInt.from(1000000000), match: SentToMatch.host);
}

void main() {
  group('a failed HTTP send is found among the wallet rows', () {
    test('typed with its port, recorded with the endpoint', () async {
      final s = await _failedSend('https://onetime.us:443/7s626632/v2/foreign', 'https://onetime.us:443/7s626632');
      expect(s.payment?.id, 7);
    });

    test('recorded without the scheme\'s own port', () async {
      final s = await _failedSend('https://onetime.us/7s626632/v2/foreign', 'https://onetime.us:443/7s626632');
      expect(s.payment?.id, 7);
    });

    test('a listener on its own port, no path', () async {
      final s = await _failedSend('http://192.168.1.24:3415/v2/foreign', 'http://192.168.1.24:3415');
      expect(s.payment?.id, 7);
    });

    test('another path, port or amount is not the same payment', () async {
      expect((await _failedSend('https://onetime.us:443/other/v2/foreign', 'https://onetime.us:443/7s626632')).payment, isNull);
      expect((await _failedSend('https://onetime.us:8443/7s626632/v2/foreign', 'https://onetime.us:443/7s626632')).payment, isNull);
      expect((await _failedSend('https://onetime.us:443/7s626632/v2/foreign', 'https://onetime.us:443/7s626632', amount: BigInt.from(5))).payment, isNull);
    });
  });

  test('why it did not go out and "Not confirmed" are two sentences', () {
    const silent = WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'x', mayBeStored: true);
    final en = AppLocalizationsEn(), zh = AppLocalizationsZh(), th = AppLocalizationsTh();
    expect(leftWaitingText(en, silent, 'Node not answering'), 'Node not answering. ${en.deskSendNotConfirmed}');
    expect(leftWaitingText(en, silent, 'The node did not answer.'), 'The node did not answer. ${en.deskSendNotConfirmed}');
    expect(leftWaitingText(zh, silent, '节点无响应'), '节点无响应。 ${zh.deskSendNotConfirmed}');
    expect(leftWaitingText(zh, silent, '节点无响应。'), '节点无响应。 ${zh.deskSendNotConfirmed}');
    // Thai writes no full stop.
    expect(leftWaitingText(th, silent, 'โหนดไม่ตอบ'), 'โหนดไม่ตอบ ${th.deskSendNotConfirmed}');
  });

  test('why it waits in Activity ends in one full stop, in every language', () {
    final en = AppLocalizationsEn(), zh = AppLocalizationsZh(), th = AppLocalizationsTh();
    expect(waitsInActivity(en, en.deskE1ErrCodeExpired), startsWith('This code has expired. The payment'));
    expect(waitsInActivity(zh, zh.deskE1ErrCodeExpired), startsWith('此代码已过期。这笔'));
    expect(waitsInActivity(zh, '此代码已过期'), waitsInActivity(zh, '此代码已过期。'));
    expect(waitsInActivity(th, th.deskE1ErrCodeExpired), startsWith('${th.deskE1ErrCodeExpired} '));
  });

  test('two new payments of the same amount and recipient: stored, and none is named', () async {
    final session = _Rows();
    final before = await SendBefore.take(session);
    for (final id in [7, 8]) {
      session.rows.add(fakeTx(
        id: id,
        slateId: 'slate-$id',
        kind: TxKind.sent,
        status: TxStatus.awaitingRecipient,
        amountDebited: BigInt.from(1100000000),
        fee: BigInt.from(100000000),
        counterparty: 'https://onetime.us:443/a/v2/foreign',
        cancellable: true,
      ));
    }
    final s = await before.leftBehind(error: _unnamed, to: 'https://onetime.us/a', amount: BigInt.from(1000000000), match: SentToMatch.host);
    expect((s.payment?.id, s.stored, s.nothingStored), (null, true, false));
  });

  group('an error that names its stored payment', () {
    const recorded = 'https://other.example/v2/foreign', typed = 'https://onetime.us:443/7s626632';

    test('that payment is the one, whatever address the row shows', () async {
      final s = await _failedSend(recorded, typed, error: const WalletError(kind: WalletErrorKind.io, message: 'disk full', txId: 7));
      expect((s.payment?.id, s.stored, s.nothingStored), (7, true, false));
    });

    test('stored also when its row is not listed', () async {
      final s = await _failedSend(recorded, typed, error: const WalletError(kind: WalletErrorKind.io, message: 'disk full', txId: 8));
      expect((s.payment, s.stored, s.nothingStored), (null, true, false));
    });

    test('one the other side cancelled on the relay is still open here', () async {
      final s = await _failedSend(recorded, typed, error: const WalletError(kind: WalletErrorKind.cancelledOnRelay, message: 'cancelled', txId: 7));
      expect((s.payment?.id, s.stored, s.nothingStored), (7, true, false));
    });
  });

  group('the wallet cannot be read after a failed send', () {
    final amount = BigInt.from(1000000000);
    Future<StoredSend> failed({Object? rows, Object? summary, bool stored = true}) async {
      final session = _Rows();
      final before = await SendBefore.take(session, minimumConfirmations: BigInt.from(10));
      if (stored) {
        session.rows.add(fakeTx(id: 7, slateId: 'slate-7', kind: TxKind.sent, status: TxStatus.awaitingRecipient, amountDebited: amount, fee: BigInt.zero));
      }
      session
        ..rowsError = rows
        ..summaryError = summary;
      return before.leftBehind(error: _unnamed, to: 'es1@relay.example', amount: amount, match: SentToMatch.exact, minimumConfirmations: BigInt.from(10));
    }

    test('any error of the rows: the payment may be stored', () async {
      expect((await failed(rows: StateError('closed'))).stored, isTrue);
    });

    test('the balance fails: a new sent row still counts, and nothing is said to be unchanged', () async {
      for (final error in [StateError('closed'), const WalletError(kind: WalletErrorKind.io, message: 'busy')]) {
        final s = await failed(summary: error);
        expect((s.payment, s.stored, s.nothingStored), (null, true, false));
        expect((await failed(summary: error, stored: false)).nothingStored, isFalse);
      }
    });
  });

  group('a paying call whose error names no payment', () {
    TxEntry sent(int id, {int amount = 1000000000, TxStatus status = TxStatus.awaitingRecipient}) => fakeTx(
      id: id,
      slateId: 'slate-$id',
      kind: TxKind.sent,
      status: status,
      amountDebited: BigInt.from(amount + 100000000),
      fee: BigInt.from(100000000),
      numInputs: 1,
      numOutputs: 0,
    );
    final amount = BigInt.from(1000000000);

    Future<Object> failed(List<TxEntry> stored, {Object error = _unnamed, _Rows? rows, bool unreadable = false}) async {
      final session = rows ?? _Rows();
      session.rows.add(sent(1));
      try {
        await namingStored<void>(session, amount, () async {
          session.rows.addAll(stored);
          session.unreadable = unreadable;
          throw error;
        });
      } on Object catch (e) {
        return e;
      }
      return 'no error';
    }

    test('one new payment of the amount is named', () async {
      final e = await failed([sent(2), sent(3, amount: 5)]) as WalletError;
      expect((e.kind, e.message, e.waitingTxId, e.mayBeStored), (_unnamed.kind, _unnamed.message, 2, false));
    });

    test('also when it is no wallet error', () async {
      final e = await failed([sent(2)], error: StateError('gone')) as WalletError;
      expect((e.kind, e.waitingTxId), (WalletErrorKind.other, 2));
    });

    test('two of them: it may be stored, neither is named', () async {
      final e = await failed([sent(2), sent(3)]) as WalletError;
      expect((e.waitingTxId, e.mayBeStored), (null, true));
    });

    test('rows that cannot be read after it: it may be stored', () async {
      final e = await failed([sent(2)], unreadable: true) as WalletError;
      expect((e.waitingTxId, e.mayBeStored), (null, true));
    });

    test('rows that cannot be read before it do not stop it', () async {
      expect(await namingStored(_Rows()..unreadable = true, amount, () async => 'paid'), 'paid');
    });

    test('one the other side cancelled on the relay is still open here', () async {
      const cancelled = WalletError(kind: WalletErrorKind.cancelledOnRelay, message: 'cancelled', txId: 2);
      final e = await failed([sent(2)], error: cancelled) as WalletError;
      expect((e.kind, e.txId, e.waitingTxId), (WalletErrorKind.cancelledOnRelay, 2, null));
      expect(leftWaiting(e), isTrue, reason: 'as SendBefore.leftBehind says');
      final l = AppLocalizationsEn();
      expect(paymentErrorText(l, e), l.errorCancelledOnRelay, reason: 'says by itself where it waits');
    });

    test('one a replaced block held back stays stored, and its text says all', () async {
      const reorged = WalletError(kind: WalletErrorKind.inputsReorged, message: 'x');
      for (final rows in [[sent(2)], <TxEntry>[]]) {
        final e = await failed(rows, error: reorged);
        expect(leftWaiting(e), isTrue);
        for (final l in [AppLocalizationsEn(), AppLocalizationsZh(), AppLocalizationsTh()]) {
          expect(paymentErrorText(l, e), l.errorInputsReorged);
        }
      }
    });

    test('one the wallet ended itself waits nowhere, also when the rows cannot be read', () async {
      const spent = WalletError(kind: WalletErrorKind.inputsSpentElsewhere, message: 'x');
      expect(await failed([sent(2, status: TxStatus.cancelled)], error: spent, unreadable: true), same(spent));
    });

    test('nothing new, or a cancelled one: the error stays as it was', () async {
      expect(await failed([]), same(_unnamed));
      expect(await failed([sent(2, status: TxStatus.cancelled)]), same(_unnamed));
    });
  });
}
