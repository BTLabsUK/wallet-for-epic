// SPDX-License-Identifier: Apache-2.0
// The one notice handler both platforms call (wallet_notice.dart): tone from certainty, what a
// notice runs, the sender-cancel release only when one is owed.

import 'package:epic_wallet/src/devices/device_service.dart' show ForwardKind, ForwardedNotice;
import 'package:epic_wallet/src/sender_cancel.dart';
import 'package:epic_wallet/src/wallet/wallet_notice.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

final _at = DateTime(2026, 11, 19, 12);
final _session = FakeWalletSession(transactions: const []);

WalletNoticeHandler _handler(_Host host, [SenderCancelRelease? release, WalletSession? session]) =>
    WalletNoticeHandler(host, session: session ?? _session, senderCancel: release ?? SenderCancelRelease());

/// A platform that records what the handler asked of it.
class _Host implements WalletNoticeHost {
  _Host([this.rows = const []]);

  final calls = <String>[];
  final shown = <WalletNotice>[];

  @override
  final List<TxEntry> rows;

  @override
  Future<void> relist() async => calls.add('relist');

  @override
  void checkChain() => calls.add('chain');

  @override
  Future<void> releaseSenderCancelled() async => calls.add('release');

  @override
  void forward(ForwardKind kind, String slateId, String? kernel) => calls.add('forward ${kind.name} $slateId');

  @override
  Future<void> present(WalletNotice notice) async {
    calls.add('present');
    shown.add(notice);
  }
}

WalletNotice _event(InvoiceEventKind kind) =>
    WalletNotice.fromInvoiceEvent(InvoiceEvent(kind: kind, slateId: 's1'), at: _at);

void main() {
  test('only a confirmed notice may be success; reports are neutral, problems warn', () {
    for (final kind in WalletNoticeKind.values) {
      expect(noticeTone(kind, NoticeCertainty.reported), isNot(NoticeTone.success), reason: kind.name);
    }
    expect(noticeTone(WalletNoticeKind.paymentPosted, NoticeCertainty.reported), NoticeTone.neutral);
    expect(noticeTone(WalletNoticeKind.paymentPosted, NoticeCertainty.confirmed), NoticeTone.success);
    expect(noticeTone(WalletNoticeKind.contactRequest, NoticeCertainty.reported), NoticeTone.neutral);
    expect(noticeTone(WalletNoticeKind.issuerPaid, NoticeCertainty.reported), NoticeTone.neutral);
    expect(noticeTone(WalletNoticeKind.unknownSendAnswer, NoticeCertainty.reported), NoticeTone.warning);
    expect(_event(InvoiceEventKind.unknownAnswerRefused).tone, NoticeTone.warning);
    expect(_event(InvoiceEventKind.posted).tone, NoticeTone.neutral);
    // The wallet erases a declined send and stores nothing of a refused payment: no row says it.
    expect(_event(InvoiceEventKind.paymentDeclined).tone, NoticeTone.warning);
    expect(_event(InvoiceEventKind.paymentRefused).tone, NoticeTone.warning);
  });

  test('an invoice payment this wallet has no row of is not known to be posted', () async {
    expect(await paidNotPosted(_session, 's1'), isTrue);
  });

  test('a refused payment keeps the limit that was full and is only shown', () async {
    final notice = WalletNotice.fromInvoiceEvent(
      const InvoiceEvent(kind: InvoiceEventKind.paymentRefused, slateId: 's1', receiptCap: ReceiptCap.perSender, sender: 'someone@relay.test'),
      at: _at,
    );
    expect(notice.kind, WalletNoticeKind.paymentRefused);
    expect(notice.receiptCap, ReceiptCap.perSender);
    final host = _Host();
    await _handler(host).handle(notice);
    expect(host.calls, ['present']);
    expect(_event(InvoiceEventKind.paymentRefused).receiptCap, isNull);
  });

  test("a counterparty's posted report is passed on, read and checked once against the chain", () async {
    final host = _Host();
    final handler = _handler(host);
    await handler.handle(_event(InvoiceEventKind.paymentPosted));
    expect(host.calls, ['forward posted s1', 'relist', 'chain', 'present']);
  });

  test("the linked device's report runs the same steps and is not passed back", () async {
    final host = _Host();
    final handler = _handler(host);
    await handler.handle(
      WalletNotice.fromForwarded(const ForwardedNotice(kind: ForwardKind.posted, slateId: 's1', device: 'Laptop'), at: _at),
    );
    expect(host.calls, ['relist', 'chain', 'present']);
    expect(host.shown.single.source, NoticeSource.linkedDevice);
    expect(host.shown.single.name, 'Laptop');
  });

  test('the sender-cancel release runs once per cancelled report, not on every list read', () async {
    final session = FakeWalletSession(transactions: const []);
    final release = SenderCancelRelease();
    // At open one is owed; after it, list reads find nothing to do.
    await release.run(session, const []);
    expect(release.owed, isFalse);
    final host = _Host();
    await _handler(host, release).handle(_event(InvoiceEventKind.paymentCancelled));
    expect(host.calls, ['forward cancelled s1', 'relist', 'release', 'present']);
    expect(release.owed, isTrue);
    await release.run(session, const []);
    expect(release.owed, isFalse);
  });

  test("a payee's post of a payment this wallet answered reads the list again", () async {
    final host = _Host();
    await _handler(host).handle(_event(InvoiceEventKind.posted));
    expect(host.calls, ['relist', 'present']);
  });

  test('a notice the handler has nothing to run for is only shown', () async {
    final host = _Host();
    await _handler(host).handle(_event(InvoiceEventKind.receiveSuperseded));
    expect(host.calls, ['present']);
  });

  group("a receiver's declined cancels this wallet's own send through the normal cancel", () {
    TxEntry send(TxKind kind, TxStatus status) =>
        fakeTx(id: 7, slateId: 's1', kind: kind, status: status, amountDebited: BigInt.from(100));

    test('an open send is cancelled once and the list read again', () async {
      // The wallet stores the send, as LEPIC must for the cancel.
      final session = FakeWalletSession(transactions: [send(TxKind.sent, TxStatus.awaitingRecipient)]);
      final host = _Host([send(TxKind.sent, TxStatus.awaitingRecipient), fakeTx(id: 8, slateId: 's2', kind: TxKind.sent, status: TxStatus.awaitingRecipient)]);
      await _handler(host, null, session).handle(_event(InvoiceEventKind.paymentDeclined));
      expect(session.cancelledTxIds, [7]);
      expect(host.calls, ['forward declined s1', 'relist', 'relist', 'present']);
    });

    test('a send LEPIC already cancelled is left alone', () async {
      final session = FakeWalletSession(transactions: const []);
      final host = _Host([send(TxKind.sentCancelled, TxStatus.cancelled)]);
      await _handler(host, null, session).handle(_event(InvoiceEventKind.paymentDeclined));
      expect(session.cancelledTxIds, isEmpty);
      expect(host.calls, ['forward declined s1', 'relist', 'present']);
    });

    test('a cancel refused as already done is fine and the notice still shows', () async {
      final session = FakeWalletSession(transactions: const [])
        ..cancelError = const WalletError(kind: WalletErrorKind.invalidArgument, message: 'already cancelled');
      final host = _Host([send(TxKind.sent, TxStatus.awaitingRecipient)]);
      await _handler(host, null, session).handle(_event(InvoiceEventKind.paymentDeclined));
      expect(session.cancelledTxIds, [7]);
      expect(host.calls, ['forward declined s1', 'relist', 'present']);
    });
  });
}
