// SPDX-License-Identifier: Apache-2.0
// A send LEPIC has finalized but is still posting reads "Posting…", never "Not on the network":
// LEPIC stores the finalize, and tells the app, before it asks the node, so a list read in
// between finds the row finalized. Only a post that really failed (the app's own post ended,
// or the row is still finalized `postingFor` later) reads not posted. Against a stand-in
// `EpicWallet`; no native library is loaded.
import 'dart:async';

import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/errors.dart';
import 'package:epic_wallet/src/lepic_wallet_service.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:epic_wallet/src/watch_mode.dart' show postingFor, postingNow;
import 'package:flutter_test/flutter_test.dart';
import 'package:lepic/lepic.dart' as lepic;

/// LEPIC's store of one send in memory; any call not written here fails the test.
class _PostingWallet implements lepic.EpicWallet {
  final Map<int, lepic.TransactionDetails> stored = {};
  final eventSink = StreamController<lepic.WalletEvent>.broadcast();

  /// What the next repost does: null posts it, an error kind refuses it.
  lepic.WalletErrorKind? repostError;
  final List<int> reposts = [];

  @override
  bool get isDisposed => false;

  @override
  void lock() {}

  @override
  void dispose() {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('reached LEPIC: ${invocation.memberName}');

  @override
  Stream<lepic.WalletEvent> events() => eventSink.stream;

  @override
  Future<List<lepic.TransactionDetails>> transactions() async => [...stored.values];

  @override
  Future<String?> contactOfTransaction({required int txId}) async => null;

  @override
  Future<void> repostTransaction({required int txId}) async {
    reposts.add(txId);
    final kind = repostError;
    if (kind != null) throw lepic.WalletError(kind: kind, code: 0, message: kind.name);
    status(txId, lepic.TxStatus.posted);
  }

  /// How a finish ends once it stored the payment: null leaves it not posted, a kind throws it.
  lepic.WalletErrorKind? finishError;

  lepic.FinalizedTx _finish() {
    status(20, lepic.TxStatus.finalized);
    final kind = finishError;
    if (kind != null) throw lepic.WalletError(kind: kind, code: 0, message: kind.name);
    return lepic.FinalizedTx(txId: 20, slateId: 'send-20', posted: false);
  }

  @override
  Future<lepic.FinalizedTx> finalizeAndPost({required String slateJson}) async => _finish();

  @override
  Future<lepic.FinalizedTx> sealedFinalize({required String text}) async => _finish();

  /// Whether the slate id of a sealed text can be read.
  bool opens = true;

  @override
  Future<lepic.SealedSlateView> sealedOpen({required String text}) async => !opens
      ? throw const lepic.WalletError(kind: lepic.WalletErrorKind.invalidSlate, code: 0, message: 'unreadable')
      : lepic.SealedSlateView(stage: lepic.SlateStage.s2, slateId: 'send-20', amount: BigInt.from(100), fee: BigInt.one, messages: const []);

  @override
  Future<lepic.FinalizedTx> inPersonFinalize({required String slateId, required int answer}) async => _finish();

  void status(int txId, lepic.TxStatus status, {bool coinbase = false}) => stored[txId] = lepic.TransactionDetails(
    receivedAtEpic1: false,
    relayCancellable: false,
    txId: txId,
    direction: lepic.TxDirection.outgoing,
    status: status,
    // LEPIC records the post before it calls the row posted.
    post: status == lepic.TxStatus.posted
        ? const lepic.NodePostView(attempts: 1, lastAttemptAtMs: 1790000000000, lastOutcome: lepic.NodePostOutcome.accepted, answer: lepic.NodePostAnswer.accepted, acceptedOnce: true)
        : null,
    slateId: coinbase ? null : 'send-$txId',
    counterparty: 'bob@epicbox.example',
    transport: 'epicbox',
    amountCredited: BigInt.zero,
    amountDebited: BigInt.from(150000000),
    fee: BigInt.from(800000),
    kernelExcess: status == lepic.TxStatus.sent ? null : '08abc$txId',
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
    coinbase: coinbase,
  );
}

void main() {
  late _PostingWallet wallet;
  late LepicWalletSession session;
  var now = DateTime(2026, 11, 1, 12);

  Future<TxEntry> row(int txId) async =>
      (await session.transactions(refresh: false)).singleWhere((t) => t.id == txId);

  setUp(() {
    now = DateTime(2026, 11, 1, 12);
    LepicWalletSession.postingClock = () => now;
    wallet = _PostingWallet();
    session = LepicWalletSession(wallet);
  });

  tearDown(() => LepicWalletSession.postingClock = DateTime.now);

  test('finalized while its post runs: posting, and posted once the node takes it', () async {
    wallet.status(7, lepic.TxStatus.sent);
    expect((await row(7)).posting, isFalse);
    // The listener finalized the reply; LEPIC is asking the node.
    wallet.status(7, lepic.TxStatus.finalized);
    final during = await row(7);
    expect(during.posting, isTrue);
    expect(during.repostable, isFalse, reason: 'no "Not on the network" while the post may still succeed');
    expect(postingNow(during, now, null), isTrue, reason: 'the list is read again until it settles');
    now = now.add(const Duration(seconds: 1));
    wallet.status(7, lepic.TxStatus.posted);
    final after = await row(7);
    expect(after.posting, isFalse);
    expect(after.repostable, isFalse);
  });

  test('a first post that fails and a retry that succeeds never read not posted', () async {
    wallet.status(8, lepic.TxStatus.sent);
    await row(8);
    // LEPIC's own post failed: the row stays finalized for the app's repost.
    wallet.status(8, lepic.TxStatus.finalized);
    expect((await row(8)).repostable, isFalse);
    now = now.add(const Duration(seconds: 1));
    await session.repostTransaction(key: 'l:8');
    final after = await row(8);
    expect(wallet.reposts, [8]);
    expect(after.repostable, isFalse);
    expect(after.posting, isFalse);
  });

  test('still finalized after postingFor: not posted', () async {
    wallet.status(9, lepic.TxStatus.sent);
    await row(9);
    wallet.status(9, lepic.TxStatus.finalized);
    expect((await row(9)).posting, isTrue);
    now = now.add(postingFor);
    final late = await row(9);
    expect(late.posting, isFalse);
    expect(late.repostable, isTrue);
  });

  for (final (name, finish) in [
    ('a pasted answer', (LepicWalletSession s) => s.finalizeAndPost(slateJson: '{"id":"send-20"}')),
    ('a sealed file', (LepicWalletSession s) => s.pairing.finalizeSealed('sealed')),
    ('an in-person answer', (LepicWalletSession s) => s.epic1Wallet.inPersonFinalize(slateId: 'send-20', answer: 1)),
  ]) {
    for (final kind in [null, lepic.WalletErrorKind.notPosted]) {
      test('$name finished and not posted (${kind?.name ?? 'said in the row'}), first seen finalized now: not posted at once', () async {
        wallet.status(20, lepic.TxStatus.sent);
        await row(20);
        wallet.finishError = kind;
        // The payment is stored however its post ended: the finish gives its row.
        final made = await finish(session);
        expect(made.id, 20);
        expect(made.posting, isFalse);
        expect(made.repostable, isTrue);
        final listed = await row(20);
        expect(listed.posting, isFalse);
        expect(listed.repostable, isTrue);
      });
    }
  }

  test('a slate id that cannot be read is no row without one', () async {
    wallet
      ..status(3, lepic.TxStatus.confirmed, coinbase: true)
      ..opens = false
      ..finishError = lepic.WalletErrorKind.notPosted;
    await expectLater(session.pairing.finalizeSealed('sealed'), throwsA(isA<WalletError>().having((e) => e.kind, 'kind', WalletErrorKind.notPosted)));
  });

  // Report 3: which payment the late answer belongs to is not known, so neither is its end.
  test('an answer too late whose payment cannot be read: nothing says that nothing was sent', () async {
    wallet
      ..status(3, lepic.TxStatus.confirmed, coinbase: true)
      ..opens = false
      ..finishError = lepic.WalletErrorKind.paymentExpired;
    late WalletError error;
    await expectLater(session.pairing.finalizeSealed('sealed'), throwsA(isA<WalletError>().having((e) => error = e, 'error', anything)));
    final l = englishStrings;
    expect(describeError(l, error), l.errorAnswerLateUnknown);
    expect(describeError(l, error), isNot(contains('Nothing was sent')));
  });

  test("the app's own post refused: not posted at once", () async {
    wallet.status(10, lepic.TxStatus.sent);
    await row(10);
    wallet.status(10, lepic.TxStatus.finalized);
    expect((await row(10)).posting, isTrue);
    wallet.repostError = lepic.WalletErrorKind.notPosted;
    await expectLater(session.repostTransaction(key: 'l:10'), throwsA(anything));
    final refused = await row(10);
    expect(refused.posting, isFalse);
    expect(refused.repostable, isTrue);
  });

  test('already finalized when the wallet opens: not posted at once', () async {
    wallet.status(11, lepic.TxStatus.finalized);
    final first = await row(11);
    expect(first.posting, isFalse);
    expect(first.repostable, isTrue);
  });
}
