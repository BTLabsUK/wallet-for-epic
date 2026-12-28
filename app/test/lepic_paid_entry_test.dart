// SPDX-License-Identifier: Apache-2.0
// A payment LEPIC has made whose row cannot be read after it: the call that made it answers
// with the payment, never with an error. No native library is loaded.
import 'package:epic_wallet/src/lepic_wallet_service.dart';
import 'package:epic_wallet/src/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lepic/lepic.dart' as lepic;

/// Makes and finishes payments; once one is made, its rows cannot be read.
class _UnreadableWallet implements lepic.EpicWallet {
  bool made = false;

  /// Whether the rows cannot be read before the payment either.
  bool neverReads = false;

  /// Whether a finished payment reached the network.
  bool posted = true;

  lepic.TransactionDetails get _sent => lepic.TransactionDetails(
    receivedAtEpic1: false,
    relayCancellable: false,
    txId: 5,
    direction: lepic.TxDirection.outgoing,
    status: lepic.TxStatus.sent,
    slateId: 'sent-1',
    amountCredited: BigInt.zero,
    amountDebited: BigInt.from(11),
    fee: BigInt.one,
    createdAtMs: 1790000000000,
    recoverable: false,
    needsSpendBack: false,
    undelivered: false,
    flow: lepic.TxFlow.payment,
    messages: const [],
    origin: lepic.TxOrigin.wallet,
    outputCommits: const [],
    spentCommits: const [],
    unverified: false,
    coinbase: false,
  );

  @override
  bool get isDisposed => false;

  @override
  Stream<lepic.WalletEvent> events() => const Stream.empty();

  @override
  Future<List<lepic.TransactionDetails>> transactions() async {
    if (made || neverReads) throw StateError('the store is busy');
    return [_sent];
  }

  lepic.SentTx _send(BigInt amount) {
    made = true;
    return lepic.SentTx(txId: 5, slateId: 'sent-1', amount: amount, fee: BigInt.one, format: lepic.SlateWire.legacy);
  }

  lepic.FinalizedTx _finish() {
    made = true;
    return lepic.FinalizedTx(txId: 5, slateId: 'sent-1', posted: posted);
  }

  @override
  Future<lepic.SentTx> sendEpicbox({
    required BigInt amount,
    required BigInt minimumConfirmations,
    required String address,
    String? message,
    lepic.SendOptions? options,
  }) async => _send(amount);

  @override
  Future<lepic.SentTx> contactSend({
    required String contactId,
    required BigInt amount,
    required BigInt minimumConfirmations,
    String? message,
    lepic.SendOptions? options,
    lepic.SlatePurpose? purpose,
    required lepic.ContactRelayMode relayMode,
  }) async => _send(amount);

  @override
  Future<lepic.FinalizedTx> finalizeAndPost({required String slateJson}) async => _finish();

  @override
  Future<lepic.FinalizedTx> sealedFinalize({required String text}) async => _finish();

  @override
  Future<lepic.FinalizedTx> inPersonFinalize({required String slateId, required int answer}) async => _finish();

  @override
  BigInt boost({required lepic.Poller poller, required int durationSecs, required int intervalSecs}) => BigInt.one;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError('reached LEPIC: ${invocation.memberName}');
}

void main() {
  final ten = BigInt.from(10);

  void isTheSend(TxEntry tx) {
    expect((tx.id, tx.slateId, tx.key), (5, 'sent-1', 's:sent-1'));
    expect((tx.kind, tx.status), (TxKind.sent, TxStatus.awaitingRecipient));
    expect((tx.amountDebited, tx.fee), (BigInt.from(11), BigInt.one));
    expect(tx.cancellable, isTrue);
  }

  test('an Epicbox send whose row is not read back is still a send', () async {
    final session = LepicWalletSession(_UnreadableWallet());
    final tx = await session.sendEpicbox(amount: ten, minimumConfirmations: BigInt.one, address: 'es4@example.org');
    isTheSend(tx);
    expect(tx.counterparty, 'es4@example.org');
  });

  test('a send to a contact whose row is not read back is still a send', () async {
    final session = LepicWalletSession(_UnreadableWallet());
    final tx = await session.pairing.sendViaMailbox(id: 'c1', amount: ten, minimumConfirmations: BigInt.one);
    isTheSend(tx);
    expect(tx.pairingId, 'c1');
  });

  final finishes = <String, Future<TxEntry> Function(LepicWalletSession)>{
    'an answer file': (s) => s.finalizeAndPost(slateJson: '{}'),
    'a sealed answer': (s) => s.pairing.finalizeSealed('sealed'),
    'an In Person answer': (s) => s.epic1Wallet.inPersonFinalize(slateId: 'sent-1', answer: 1),
  };
  for (final MapEntry(key: name, value: finish) in finishes.entries) {
    test('$name that finished a payment whose row is not read back is no error', () async {
      final tx = await finish(LepicWalletSession(_UnreadableWallet()));
      expect((tx.id, tx.status, tx.repostable), (5, TxStatus.awaitingConfirmation, false));
      expect((tx.amountDebited, tx.fee), (BigInt.from(11), BigInt.one));
    });

    test('$name whose post failed says so without its row', () async {
      final tx = await finish(LepicWalletSession(_UnreadableWallet()..posted = false));
      expect((tx.id, tx.repostable), (5, true));
    });

    test('$name with no row before or after is no error; its amount is not known', () async {
      for (final posted in [true, false]) {
        final wallet = _UnreadableWallet()
          ..neverReads = true
          ..posted = posted;
        final tx = await finish(LepicWalletSession(wallet));
        expect((tx.id, tx.slateId, tx.kind, tx.status), (5, 'sent-1', TxKind.sent, TxStatus.awaitingConfirmation));
        expect(tx.repostable, !posted);
      }
    });
  }

  test('an answered invoice whose row cannot be read is a received payment', () async {
    final wallet = _UnreadableWallet()
      ..neverReads = true
      ..posted = false;
    final tx = await LepicWalletSession(wallet).finalizeAndPost(slateJson: '{"id":"sent-1","sta":"I2"}');
    expect((tx.slateId, tx.kind, tx.repostable), ('sent-1', TxKind.received, true));
  });
}
