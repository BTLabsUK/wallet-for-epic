// SPDX-License-Identifier: Apache-2.0
// The LEPIC adapter's pure parts: error mapping, history keys and rows. No native library is
// loaded.
import 'package:epic_wallet/l10n/app_localizations.dart' show AppLocalizations, lookupAppLocalizations;
import 'package:epic_wallet/src/epic1.dart' show MailboxProbe, MailboxProbeFailed;
import 'package:epic_wallet/src/lepic_wallet_service.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:epic_wallet/src/trust/policy.dart';
import 'package:lepic/lepic.dart' as lepic;
import 'package:epic_wallet/src/desktop/data/desk_errors.dart' show deskErrorText;
import 'package:epic_wallet/src/errors.dart' show describeError, slateRefusalText;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/mailboxes.dart' show MailboxRefusal, mailboxRefusalOf;
import 'package:epic_wallet/src/ui/common.dart' show txTitle;
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart' show deskTx;
import 'package:epic_wallet/src/desktop/data/models.dart' show Balance, Tx, TxState;
import 'package:epic_wallet/src/desktop/data/models.dart' as desk_models show ownChangeOffChain;
import 'package:epic_wallet/src/desktop/widgets/pay_steps.dart' show payInFlight;
import 'package:epic_wallet/src/ui/home_parts.dart' show ownChangeOffChain;
import 'package:epic_wallet/src/ui/shell_header.dart' show walletFigure;

/// Fails any native call, so a test proves the adapter refused before reaching LEPIC.
class _NoNativeWallet implements lepic.EpicWallet {
  @override
  bool get isDisposed => false;

  /// The session listens from its open on; no event comes.
  @override
  Stream<lepic.WalletEvent> events() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('reached LEPIC: ${invocation.memberName}');
}

/// Answers `storeAtRest` with [state] and counts `retirePlainStore`, which throws [failure] when set.
class _RetiringWallet extends _NoNativeWallet {
  _RetiringWallet(this.state, {this.failure});
  final lepic.StoreAtRestState state;
  final Object? failure;
  final List<int> retired = [];

  @override
  Future<lepic.StoreAtRest> storeAtRest() async => lepic.StoreAtRest(state: state, reason: '', rollbackSetAside: false);

  @override
  Future<lepic.RetiredPlainStore> retirePlainStore({required int olderThanDays}) async {
    retired.add(olderThanDays);
    if (failure != null) throw failure!;
    return const lepic.RetiredPlainStore(deleted: [], kept: []);
  }
}

/// Records the message of each send and answers with one stored transaction.
class _SendingWallet extends _NoNativeWallet {
  final List<String?> messages = [];
  final List<lepic.SendOptions?> options = [];

  /// What [estimateMax] answers; a test raises it to stand for a balance that grew.
  BigInt maxAmount = BigInt.from(90);

  /// No send here went through a pairing.
  @override
  Future<String?> contactOfTransaction({required int txId}) async => null;

  lepic.TransactionDetails get _stored => lepic.TransactionDetails(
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
    messages: [
      for (final m in messages)
        if (m != null)
          lepic.SlateMessage(role: lepic.SlateRole.sender, text: m),
    ],
    origin: lepic.TxOrigin.wallet,
    outputCommits: const [],
    spentCommits: const [],
    unverified: false,
    coinbase: false,
  );

  @override
  Future<lepic.Slate> createSendSlate({
    required BigInt amount,
    required BigInt minimumConfirmations,
    String? message,
    lepic.SendOptions? options,
  }) async {
    messages.add(message);
    this.options.add(options);
    return const lepic.Slate(txId: 5, slateId: 'sent-1', json: '{}');
  }

  @override
  Future<lepic.SentTx> sendEpicbox({
    required BigInt amount,
    required BigInt minimumConfirmations,
    required String address,
    String? message,
    lepic.SendOptions? options,
  }) async {
    messages.add(message);
    return lepic.SentTx(
      txId: 5,
      slateId: 'sent-1',
      amount: amount,
      fee: BigInt.one,
      format: lepic.SlateWire.legacy,
    );
  }

  @override
  Future<lepic.FeeEstimate> estimateMax({
    required BigInt minimumConfirmations,
    lepic.SendOptions? options,
  }) async {
    this.options.add(options);
    return lepic.FeeEstimate(
      amount: maxAmount,
      fee: BigInt.from(10),
      locked: BigInt.from(100),
      changeOutputs: 0,
      change: BigInt.zero,
      inputCount: 1,
    );
  }

  @override
  Future<lepic.FeeEstimate> estimateFee({
    required BigInt amount,
    required BigInt minimumConfirmations,
    lepic.SendOptions? options,
  }) async {
    this.options.add(options);
    return lepic.FeeEstimate(
      amount: amount,
      fee: BigInt.from(3),
      locked: BigInt.from(100),
      changeOutputs: 4,
      change: BigInt.from(100) - amount - BigInt.from(3),
      inputCount: 2,
    );
  }

  @override
  Future<List<lepic.WalletOutput>> outputs() async => [
    lepic.WalletOutput(
      commitment: '08ab',
      value: BigInt.from(7),
      status: lepic.OutputStatus.locked,
      category: lepic.OutputCategory.locked,
      isCoinbase: false,
      height: BigInt.from(12),
      lockHeight: BigInt.zero,
      confirmations: BigInt.from(4),
      txId: 9,
    ),
    lepic.WalletOutput(
      commitment: '09cd',
      value: BigInt.from(8),
      status: lepic.OutputStatus.unconfirmed,
      isCoinbase: true,
      height: BigInt.from(13),
      lockHeight: BigInt.from(1453),
      mmrIndex: BigInt.from(77),
      confirmations: BigInt.zero,
    ),
  ];

  @override
  Future<List<lepic.TransactionDetails>> transactions() async => [_stored];

  @override
  Future<lepic.TransactionDetails> transaction({required int txId}) async =>
      _stored;
}

void main() {
  group('core wave binding', () {
    test('a call that left a transaction behind keeps its id', () {
      final mapped = mapLepicError(lepic.WalletError(kind: lepic.WalletErrorKind.notPosted, code: 1, message: 'm', txId: 42));
      expect(mapped.kind, WalletErrorKind.notPosted);
      expect(mapped.txId, 42);
      expect(mapLepicError(lepic.WalletError(kind: lepic.WalletErrorKind.other, code: 1, message: 'm')).txId, isNull);
      final tooNew = mapLepicError(lepic.WalletError(kind: lepic.WalletErrorKind.walletTooNew, code: 113, message: 'newer'));
      expect(tooNew.kind, WalletErrorKind.walletTooNew);
      expect(tooNew.message, 'newer');
    });

    test('an invoice to a contact whose words were not checked offers the check', () {
      final e = mapLepicError(lepic.WalletError(kind: lepic.WalletErrorKind.contactNotVerified, code: 64, message: 'm'));
      expect(pairingFailureOf(e), PairingFailure.notVerified);
      expect(describeError(englishStrings, e), englishStrings.pairNotVerified);
    });

    test('a request paid already says so', () {
      final e = mapLepicError(lepic.WalletError(kind: lepic.WalletErrorKind.invoiceAlreadyPaid, code: 65, message: 'm'));
      expect(e.kind, WalletErrorKind.invoiceAlreadyPaid);
      expect(describeError(englishStrings, e), englishStrings.deskInvPayerAlreadyAnswered);
      expect(deskErrorText(e, englishStrings), englishStrings.deskInvPayerAlreadyAnswered);
    });

    test('a transaction too large to send points to Consolidate on Outputs', () {
      final e = mapLepicError(lepic.WalletError(kind: lepic.WalletErrorKind.slateTooLarge, code: 118, message: 'm'));
      expect(e.kind, WalletErrorKind.slateTooLarge);
      final l = englishStrings;
      expect(describeError(l, e), l.errorSlateTooLarge);
      expect(deskErrorText(e, l), l.errorSlateTooLarge);
      expect(l.errorSlateTooLarge, contains(l.outputsConsolidateButton.replaceAll('…', '')));
      expect(l.errorSlateTooLarge, contains(l.outputsTitle));
    });

    test('a recovery refused says why on both platforms, in the user\'s language', () {
      final open = mapLepicError(lepic.WalletError(kind: lepic.WalletErrorKind.recoveryOpen, code: 116, message: 'm'));
      final gone = mapLepicError(lepic.WalletError(kind: lepic.WalletErrorKind.notRecoverable, code: 117, message: 'm'));
      expect(open.kind, WalletErrorKind.recoveryOpen);
      expect(gone.kind, WalletErrorKind.notRecoverable);
      for (final l in [englishStrings, lookupAppLocalizations(const Locale('de'))]) {
        expect(describeError(l, open), l.errorRecoveryOpen);
        expect(deskErrorText(open, l), l.errorRecoveryOpen);
        expect(describeError(l, gone), l.errorNotRecoverable);
        expect(deskErrorText(gone, l), l.errorNotRecoverable);
      }
      expect(englishStrings.errorRecoveryOpen, 'A recovery of this payment is already under way.');
      expect(lookupAppLocalizations(const Locale('de')).errorNotRecoverable, isNot(englishStrings.errorNotRecoverable));
    });
  });

  group('one-address binding', () {
    test('the mailbox list refusals read as the add field words them', () {
      WalletError e(lepic.WalletErrorKind k, int code) => mapLepicError(lepic.WalletError(kind: k, code: code, message: 'm'));
      expect(mailboxRefusalOf(e(lepic.WalletErrorKind.mailboxInvalid, 120)), MailboxRefusal.notAnAddress);
      expect(mailboxRefusalOf(e(lepic.WalletErrorKind.mailboxNotPublic, 121)), MailboxRefusal.local);
      expect(mailboxRefusalOf(e(lepic.WalletErrorKind.mailboxListFull, 122)), MailboxRefusal.full);
      expect(e(lepic.WalletErrorKind.lastMailbox, 123).kind, WalletErrorKind.mailboxLast);
      // A pay the payee's mailbox could take once added; a link with every entry tried is a
      // delivery that failed.
      expect(e(lepic.WalletErrorKind.noSharedMailbox, 119).kind, WalletErrorKind.noSharedMailbox);
      expect(e(lepic.WalletErrorKind.epic1NoMoreRelays, 111).kind, WalletErrorKind.transportFailed);
    });
  });

  group('sign in with Epic Cash', () {
    test('each refusal of a sign-in keeps its kind and reads the same on phone and desktop', () {
      final l = englishStrings;
      WalletError e(lepic.WalletErrorKind k, int code) => mapLepicError(lepic.WalletError(kind: k, code: code, message: 'm'));
      final cases = [
        (lepic.WalletErrorKind.signInBadLink, 129, WalletErrorKind.signInBadLink, l.deskSignInErrBadLink),
        (lepic.WalletErrorKind.signInExpired, 130, WalletErrorKind.signInExpired, l.deskSignInErrExpired),
        (lepic.WalletErrorKind.signInWrongNetwork, 131, WalletErrorKind.signInWrongNetwork, l.deskSignInErrWrongNetwork),
        (lepic.WalletErrorKind.signInNotRelated, 132, WalletErrorKind.signInNotRelated, l.deskSignInErrNotRelatedPlain),
        (
          lepic.WalletErrorKind.signInRelatedUnavailable,
          133,
          WalletErrorKind.signInRelatedUnavailable,
          l.deskSignInErrRelatedDownPlain,
        ),
        (lepic.WalletErrorKind.signInSiteRefused, 134, WalletErrorKind.signInSiteRefused, l.deskSignInErrRefused),
        (lepic.WalletErrorKind.signInSiteUnreachable, 135, WalletErrorKind.signInSiteUnreachable, l.deskSignInErrUnreachable),
      ];
      for (final (from, code, kind, text) in cases) {
        final err = e(from, code);
        expect(err.kind, kind);
        expect(describeError(l, err), text);
        expect(deskErrorText(err, l), text);
        // The chain's name is never part of a line a user reads.
        expect(text.toLowerCase(), isNot(contains('floo')));
        expect(text.toLowerCase(), isNot(contains('mainnet')));
      }
      // A session that is offline refuses a sign-in that needs the network with the kind every
      // other call gets.
      expect(e(lepic.WalletErrorKind.offline, 0).kind, WalletErrorKind.networkOff);
    });
  });

  group('0.6.0 binding', () {
    test('an epic1 address or link of 0.5 has the older version line, with or without its mailbox', () {
      for (final mailbox in [null, 'box.example:8443']) {
        final e = mapLepicError(lepic.WalletError(kind: lepic.WalletErrorKind.earlierEpic1Address, code: 125, message: 'm', mailbox: mailbox));
        expect(e.kind, WalletErrorKind.epic1OlderVersion);
        expect(e.refusal, isNull);
        expect(describeError(englishStrings, e), englishStrings.deskE1ErrOlderVersion);
        expect(deskErrorText(e, englishStrings), englishStrings.deskE1ErrOlderVersion);
      }
    });

    test('a refused post names the mailbox the core gives', () {
      WalletError e(String message, String? mailbox) =>
          mapLepicError(lepic.WalletError(kind: lepic.WalletErrorKind.transportFailed, code: 0, message: message, mailbox: mailbox));
      final named = e('send failed: mailbox relay.test:80 refused the post: Rate limit exceeded; retry in 20 s', 'relay.test:80');
      expect(named.refusal, const PostRefusal(mailbox: 'relay.test:80'));
      expect(describeError(englishStrings, named), englishStrings.deskErrRelayRefused('relay.test:80'));
      expect(e('mailbox box.example:443 refused the post', 'box.example:443').refusal, const PostRefusal(mailbox: 'box.example'));
      expect(e('the relay refused the post: 429', null).refusal, const PostRefusal());
      expect(e('relay unreachable', null).refusal, isNull);
    });
  });

  group('26.10.25 binding', () {
    test('the pairing v3 kinds say which, and an attach refusal is about the contact', () {
      lepic.WalletError e(lepic.WalletErrorKind k, int code) => lepic.WalletError(kind: k, code: code, message: 'm');
      expect(pairingFailureOf(mapLepicError(e(lepic.WalletErrorKind.otherAddress, 81))), PairingFailure.otherWallet);
      expect(lepicPairingFailure(lepic.WalletErrorKind.otherAddress, '', true), PairingFailure.otherAddress);
      expect(pairingFailureOf(mapLepicError(e(lepic.WalletErrorKind.addressProofMissing, 82))), PairingFailure.addressProofMissing);
      expect(pairingFailureOf(mapLepicError(e(lepic.WalletErrorKind.pairingInProgress, 84))), PairingFailure.inProgress);
      expect(pairingFailureOf(mapLepicError(e(lepic.WalletErrorKind.pairingCrossed, 85))), PairingFailure.crossed);
      expect(pairingFailureOf(mapLepicError(e(lepic.WalletErrorKind.pairingKindDiffers, 91))), PairingFailure.kindDiffers);
      expect(mapLepicError(e(lepic.WalletErrorKind.relayMoveNotRequested, 92)).kind, WalletErrorKind.invalidArgument);
      expect(pairingFailureOf(mapLepicError(e(lepic.WalletErrorKind.pairingEnded, 87))), PairingFailure.ended);
      expect(pairingFailureOf(mapLepicError(e(lepic.WalletErrorKind.pairingWaiting, 88))), PairingFailure.waiting);
      expect(
        pairingFailureOf(mapLepicError(e(lepic.WalletErrorKind.contactRefusesInvoices, 93))),
        PairingFailure.refusesInvoices,
      );
      expect(mapLepicError(e(lepic.WalletErrorKind.foreignProofAddress, 89)).kind, WalletErrorKind.invalidArgument);
      expect(mapLepicError(e(lepic.WalletErrorKind.wrongKey, 90)).kind, WalletErrorKind.wrongKey);
    });

    test('the derived pairing status and the end reasons', () {
      expect([for (final s in lepic.PairingStatus.values) lepicPairingStatus(s)], [
        PairingState.waiting,
        PairingState.paired,
        PairingState.verified,
        PairingState.keysChanged,
        PairingState.ended,
      ]);
      expect([for (final r in lepic.PairingEndReason.values) lepicPairingEndReason(r)], PairingEndReason.values);
    });

    test("the store copy's progress: pages while copying, full while checking, then finished", () {
      expect(lepicStoreMigrationProgress(const lepic.StoreMigrationProgress(stage: lepic.StoreMigrationStage.copying, done: 3, total: 10)),
          const StoreMigrationProgress(done: 3, total: 10));
      expect(lepicStoreMigrationProgress(const lepic.StoreMigrationProgress(stage: lepic.StoreMigrationStage.checking, done: 9, total: 10)),
          const StoreMigrationProgress(done: 10, total: 10));
      expect(lepicStoreMigrationProgress(const lepic.StoreMigrationProgress(stage: lepic.StoreMigrationStage.finished, done: 10, total: 10)),
          const StoreMigrationProgress(done: 10, total: 10, finished: true));
    });

    test('how the records were found at the unlock', () {
      expect(lepicStoreOpen(const lepic.StoreAtRest(state: lepic.StoreAtRestState.encrypted, reason: '', rollbackSetAside: false)), StoreOpenOutcome.encrypted);
      expect(lepicStoreOpen(const lepic.StoreAtRest(state: lepic.StoreAtRestState.migratedNow, reason: '', rollbackSetAside: true)), StoreOpenOutcome.migratedNow);
      expect(lepicStoreOpen(const lepic.StoreAtRest(state: lepic.StoreAtRestState.fellBackToPlain, reason: 'disk full', rollbackSetAside: false)), StoreOpenOutcome.plainFallback);
    });

    test('the build claims no host bit', () async {
      expect(appHostFeatures, 0);
    });
  });

  group('error mapping', () {
    lepic.WalletError error(lepic.WalletErrorKind kind) =>
        lepic.WalletError(kind: kind, code: 0, message: 'm');

    test('a pairing text for the other network or a newer wallet says so, not "not a pairing link"', () {
      lepic.WalletError refused(String why) =>
          lepic.WalletError(kind: lepic.WalletErrorKind.invalidPairingText, code: 58, message: 'pairing text was refused: $why');
      expect(pairingFailureOf(mapLepicError(refused('made for the other network'))), PairingFailure.wrongNetwork);
      expect(pairingFailureOf(mapLepicError(refused('made by a newer wallet: version 3'))), PairingFailure.newerVersion);
      expect(pairingFailureOf(mapLepicError(refused('the text was damaged on the way'))), PairingFailure.invalid);
    });

    test('kinds both cores have keep their name and the message', () {
      final shared = {for (final k in WalletErrorKind.values) k.name: k};
      for (final kind in lepic.WalletErrorKind.values) {
        final mapped = mapLepicError(error(kind));
        // A pairing failure carries which one it is, for the screens (pairingFailureOf).
        if (lepicPairingFailure(kind) case final failure?) {
          expect(mapped.kind, WalletErrorKind.pairingFailed, reason: kind.name);
          expect(pairingFailureOf(mapped), failure, reason: kind.name);
          continue;
        }
        // The split errors carry the app's own sentence (tested below).
        if (kind != lepic.WalletErrorKind.changeTooSmall &&
            kind != lepic.WalletErrorKind.tooHeavy &&
            kind != lepic.WalletErrorKind.nothingToConsolidate) {
          expect(mapped.message, 'm');
        }
        if (shared.containsKey(kind.name)) {
          expect(mapped.kind, shared[kind.name], reason: kind.name);
        }
      }
    });

    test('a fee above the approved one names the fee, an approval used before names its payment', () {
      final fee = mapLepicError(lepic.WalletError(kind: lepic.WalletErrorKind.feeAboveMaximum, code: 136, message: 'm', neededFee: BigInt.from(1200000)));
      expect((fee.kind, fee.neededFee, fee.txId), (WalletErrorKind.feeAboveMaximum, BigInt.from(1200000), null));
      final taken = mapLepicError(const lepic.WalletError(kind: lepic.WalletErrorKind.slateIdTaken, code: 137, message: 'm', txId: 7));
      expect((taken.kind, taken.txId), (WalletErrorKind.slateIdTaken, 7));
      expect(taken.waitingTxId, isNull, reason: 'the refused call stored nothing');
      expect(mapLepicError(error(lepic.WalletErrorKind.slateIdTaken)).txId, isNull);
    });

    test('LEPIC-only kinds land on the nearest app kind', () {
      expect(
        mapLepicError(error(lepic.WalletErrorKind.foreignWallet)).kind,
        WalletErrorKind.invalidArgument,
      );
      expect(
        mapLepicError(error(lepic.WalletErrorKind.secretStore)).kind,
        WalletErrorKind.io,
      );
      for (final kind in [
        lepic.WalletErrorKind.foreignAppData,
        lepic.WalletErrorKind.damagedAppData,
      ]) {
        expect(
          mapLepicError(error(kind)).kind,
          WalletErrorKind.invalidArgument,
          reason: kind.name,
        );
      }
      // A cancel or recover the node's view refuses: each has its own app kind.
      for (final (from, to) in [
        (lepic.WalletErrorKind.onChain, WalletErrorKind.onChain),
        (lepic.WalletErrorKind.inPool, WalletErrorKind.inPool),
        (lepic.WalletErrorKind.needsSpendBack, WalletErrorKind.needsSpendBack),
        (lepic.WalletErrorKind.poolUnread, WalletErrorKind.poolUnread),
        (lepic.WalletErrorKind.notPosted, WalletErrorKind.notPosted),
      ]) {
        expect(mapLepicError(error(from)).kind, to, reason: from.name);
      }
      expect(
        mapLepicError(error(lepic.WalletErrorKind.invoiceNotFound)).kind,
        WalletErrorKind.invoiceNotFound,
      );
      expect(
        mapLepicError(error(lepic.WalletErrorKind.amountMismatch)).kind,
        WalletErrorKind.amountMismatch,
      );
      // Wave 19: what came as invalidSlate has its own kinds.
      expect(
        mapLepicError(error(lepic.WalletErrorKind.invoiceAlreadyPaid)).kind,
        WalletErrorKind.invoiceAlreadyPaid,
      );
      expect(
        mapLepicError(error(lepic.WalletErrorKind.invoiceLockedAboveTip)).kind,
        WalletErrorKind.invoiceLockedAboveTip,
      );
      expect(
        mapLepicError(error(lepic.WalletErrorKind.invoiceChanged)).kind,
        WalletErrorKind.invoiceChanged,
      );
      expect(
        mapLepicError(error(lepic.WalletErrorKind.notDelivered)).kind,
        WalletErrorKind.transportFailed,
      );
      expect(
        mapLepicError(error(lepic.WalletErrorKind.restoreScanRequired)).kind,
        WalletErrorKind.restoreScanRequired,
      );
      expect(
        mapLepicError(error(lepic.WalletErrorKind.unsupported)).kind,
        WalletErrorKind.unsupported,
      );
      expect(
        mapLepicError(error(lepic.WalletErrorKind.cancelled)).kind,
        WalletErrorKind.cancelled,
      );
      for (final kind in [
        lepic.WalletErrorKind.changedDuringCancel,
        lepic.WalletErrorKind.locked,
        lepic.WalletErrorKind.panic,
      ]) {
        expect(mapLepicError(error(kind)).kind, WalletErrorKind.other);
      }
    });
  });

  test('an undelivered epicbox, http or tor send is offered again, but not while it is being sent', () {
    lepic.TransactionDetails send({
      String transport = 'epicbox',
      bool undelivered = true,
      lepic.TxStatus status = lepic.TxStatus.sent,
      lepic.DeliveryState? delivery,
      lepic.TxFlow flow = lepic.TxFlow.payment,
      int? unansweredAtMs,
    }) => lepic.TransactionDetails(
      receivedAtEpic1: false,
      relayCancellable: false,
      txId: 7,
      direction: lepic.TxDirection.outgoing,
      status: status,
      slateId: 'undelivered-1',
      delivery: delivery == null ? null : lepic.DeliveryView(state: delivery, updatedAtMs: 1790000000500),
      transport: transport,
      unansweredAtMs: unansweredAtMs,
      amountCredited: BigInt.zero,
      amountDebited: BigInt.from(11),
      fee: BigInt.one,
      createdAtMs: 1790000000000,
      recoverable: false,
      needsSpendBack: false,
      undelivered: undelivered,
      flow: flow,
      messages: const [],
      origin: lepic.TxOrigin.wallet,
      outputCommits: const [],
      spentCommits: const [],
      unverified: false,
      coinbase: false,
    );
    expect(lepicTxEntry(send()).undelivered, isTrue);
    // The first attempt of a send still running is undelivered for LEPIC too.
    expect(lepicTxEntry(send(), sending: true).undelivered, isFalse);
    expect(lepicTxEntry(send(undelivered: false)).undelivered, isFalse);
    // A Link send that failed is not delivered either.
    expect(lepicTxEntry(send(transport: 'http')).undelivered, isTrue);
    expect(lepicTxEntry(send(transport: 'tor')).undelivered, isTrue);
    expect(lepicTxEntry(send(transport: 'http'), sending: true).undelivered, isFalse);
    // A file send has no delivery to redo.
    expect(lepicTxEntry(send(transport: 'file')).canSendAgain, isFalse);
    expect(lepicTxEntry(send(status: lepic.TxStatus.cancelled)).undelivered, isFalse);

    // Answered: a Send again that fails later says nothing about the payment.
    for (final status in [lepic.TxStatus.finalized, lepic.TxStatus.posted, lepic.TxStatus.confirmed]) {
      expect(lepicTxEntry(send(undelivered: false, status: status, delivery: lepic.DeliveryState.uncertain)).delivery, TxDelivery.sent);
    }

    // To a contact or an epic1 address: its message says how far it came.
    // LEPIC files a contact's payment under epicbox, an epic1 one as a file.
    TxEntry message(lepic.DeliveryState? state, {bool sending = false, String? pairing = 'bob', lepic.TxFlow flow = lepic.TxFlow.payment}) =>
        lepicTxEntry(send(transport: pairing == null ? 'file' : 'epicbox', undelivered: false, delivery: state, flow: flow), sending: sending, pairingId: pairing);
    for (final state in [lepic.DeliveryState.queued, lepic.DeliveryState.failed]) {
      expect(message(state).undelivered, isTrue);
      expect(message(state, pairing: null).undelivered, isTrue, reason: 'an epic1 payment names no pairing');
      expect(message(state, sending: true).canSendAgain, isFalse);
      expect(message(state, flow: lepic.TxFlow.invoice).canSendAgain, isFalse, reason: 'a paid request has its own Send again');
    }
    final uncertain = message(lepic.DeliveryState.uncertain);
    expect((uncertain.undelivered, uncertain.deliveryUnknown), (false, true));
    expect(message(lepic.DeliveryState.uncertain, pairing: null).deliveryUnknown, isTrue);
    // LEPIC's mark on an Epicbox address no wallet answered yet: the server took that payment.
    expect(lepicTxEntry(send(undelivered: false, delivery: lepic.DeliveryState.uncertain, unansweredAtMs: 1790000000900)).canSendAgain, isFalse);
    expect(message(lepic.DeliveryState.sent).canSendAgain, isFalse);
    expect(lepicTxEntry(send(transport: 'file', undelivered: false), pairingId: 'bob').canSendAgain, isFalse, reason: 'a payment file made by hand');
  });

  test('a posted send that only a spend back ends, and one whose coins went from another device', () {
    lepic.TransactionDetails send({bool needsSpendBack = false, lepic.CancelledReason? reason}) => lepic.TransactionDetails(
      receivedAtEpic1: false,
      relayCancellable: false,
      txId: 8,
      direction: lepic.TxDirection.outgoing,
      status: reason == null ? lepic.TxStatus.sent : lepic.TxStatus.cancelled,
      slateId: 'spent-1',
      transport: 'epicbox',
      amountCredited: BigInt.zero,
      amountDebited: BigInt.from(11),
      fee: BigInt.one,
      createdAtMs: 1790000000000,
      recoverable: needsSpendBack,
      needsSpendBack: needsSpendBack,
      cancelledReason: reason,
      undelivered: false,
      flow: lepic.TxFlow.payment,
      messages: const [],
      origin: lepic.TxOrigin.wallet,
      outputCommits: const [],
      spentCommits: const [],
      unverified: false,
      coinbase: false,
    );
    expect(lepicTxEntry(send(needsSpendBack: true)).needsSpendBack, isTrue);
    expect(lepicTxEntry(send()).needsSpendBack, isFalse);
    // The core gives the same reason whether a cancel or a refresh closed it.
    expect(lepicTxEntry(send(reason: lepic.CancelledReason.spentElsewhere)).cancelReason, CancelReason.spentElsewhere);
    expect(lepicTxEntry(send(reason: lepic.CancelledReason.recovered)).cancelReason, CancelReason.recovered);
  });

  test('history keys carry the LEPIC transaction id', () {
    expect(lepicTxId('l:42'), 42);
    for (final key in ['s:slate-1', 'l:', 'l:x', '42']) {
      expect(
        () => lepicTxId(key),
        throwsA(
          isA<WalletError>().having(
            (e) => e.kind,
            'kind',
            WalletErrorKind.invalidArgument,
          ),
        ),
      );
    }
  });

  test('slate steps read as the old core tells them', () {
    SlateStage stage(lepic.SlateStage s) => lepicSlateInfo(
      lepic.SlateInfo(
        slateId: 'id',
        version: 3,
        stage: s,
        amount: BigInt.from(5),
        fee: BigInt.two,
        messages: const [],
      ),
    ).stage;
    expect(stage(lepic.SlateStage.s1), SlateStage.send);
    expect(stage(lepic.SlateStage.s2), SlateStage.response);
    expect(stage(lepic.SlateStage.s3), SlateStage.response);
    expect(stage(lepic.SlateStage.i1), SlateStage.request);
    expect(stage(lepic.SlateStage.i2), SlateStage.requestAnswer);
    expect(stage(lepic.SlateStage.i3), SlateStage.requestAnswer);
    final info = lepicSlateInfo(
      lepic.SlateInfo(
        slateId: 'abc',
        version: 2,
        stage: lepic.SlateStage.s1,
        amount: BigInt.from(7),
        fee: BigInt.one,
        messages: const [],
      ),
    );
    expect(
      info,
      SlateInfo(
        slateId: 'abc',
        amount: BigInt.from(7),
        fee: BigInt.one,
        stage: SlateStage.send,
      ),
    );
  });

  test('a slate\'s messages keep their role and text', () {
    final info = lepicSlateInfo(
      lepic.SlateInfo(
        slateId: 'abc',
        version: 3,
        stage: lepic.SlateStage.s2,
        amount: BigInt.from(7),
        fee: BigInt.one,
        messages: const [
          lepic.SlateMessage(role: lepic.SlateRole.sender, text: 'for lunch'),
          lepic.SlateMessage(role: lepic.SlateRole.receiver, text: 'thanks'),
        ],
      ),
    );
    expect(info.messages, const [
      SlateMessage(role: SlateRole.sender, text: 'for lunch'),
      SlateMessage(role: SlateRole.receiver, text: 'thanks'),
    ]);
    expect(messageBy(info.messages, SlateRole.receiver), 'thanks');
  });

  group('send options', () {
    test('strategy All always reaches LEPIC with one change output', () {
      final all = lepicSendOptions(
        const SendOptions(strategy: SelectionStrategy.all, changeOutputs: 4),
      );
      expect(all.strategy, lepic.SelectionStrategy.all);
      expect(all.changeOutputs, 1);
      final smallest = lepicSendOptions(const SendOptions(changeOutputs: 4));
      expect(smallest.strategy, lepic.SelectionStrategy.smallest);
      expect(smallest.changeOutputs, 4);
    });

    test('send all uses every coin and one change output, others none', () async {
      final wallet = _SendingWallet();
      final session = LepicWalletSession(wallet);
      final max = await session.estimateMax(minimumConfirmations: BigInt.from(3));
      await session.createSendSlate(
        amount: max.amount,
        minimumConfirmations: BigInt.from(3),
      );
      await session.createSendSlate(
        amount: BigInt.from(5),
        minimumConfirmations: BigInt.from(3),
      );
      const all = lepic.SendOptions(
        strategy: lepic.SelectionStrategy.all,
        changeOutputs: 1, excludeOutputs: [],
      );
      // estimateMax, its re-check before the send, the send; the small send has none.
      expect(wallet.options, [all, all, all, null]);
    });

    test('a max remembered from before the balance grew does not make a typed amount a send-all', () async {
      final wallet = _SendingWallet();
      final session = LepicWalletSession(wallet);
      final max = await session.estimateMax(minimumConfirmations: BigInt.from(3));
      wallet.maxAmount = BigInt.from(150);
      await session.createSendSlate(
        amount: max.amount,
        minimumConfirmations: BigInt.from(3),
      );
      expect(wallet.options.last, isNull);
    });

    test('after another amount was estimated, the old max is still not a send-all once the balance grew', () async {
      final wallet = _SendingWallet();
      final session = LepicWalletSession(wallet);
      final max = await session.estimateMax(minimumConfirmations: BigInt.from(3));
      await session.estimateFee(amount: BigInt.from(5), minimumConfirmations: BigInt.from(3));
      wallet.maxAmount = BigInt.from(150);
      await session.createSendSlate(amount: max.amount, minimumConfirmations: BigInt.from(3));
      expect(wallet.options.last, isNull);
      // A caller that knows it is a send-all says so, and is not second-guessed.
      await session.createSendSlate(
        amount: max.amount,
        minimumConfirmations: BigInt.from(3),
        options: const SendOptions(strategy: SelectionStrategy.all),
      );
      expect(wallet.options.last, const lepic.SendOptions(strategy: lepic.SelectionStrategy.all, changeOutputs: 1, excludeOutputs: []));
    });

    test('given options reach LEPIC, and the whole estimate comes back', () async {
      final wallet = _SendingWallet();
      final session = LepicWalletSession(wallet);
      final e = await session.estimateFee(
        amount: BigInt.from(10),
        minimumConfirmations: BigInt.from(3),
        options: const SendOptions(changeOutputs: 4),
      );
      // Given options win over the send-all default.
      final max = await session.estimateMax(minimumConfirmations: BigInt.from(3));
      await session.createSendSlate(
        amount: max.amount,
        minimumConfirmations: BigInt.from(3),
        options: const SendOptions(),
      );
      expect(wallet.options, [
        const lepic.SendOptions(
          strategy: lepic.SelectionStrategy.smallest,
          changeOutputs: 4, excludeOutputs: [],
        ),
        const lepic.SendOptions(
          strategy: lepic.SelectionStrategy.all,
          changeOutputs: 1, excludeOutputs: [],
        ),
        const lepic.SendOptions(
          strategy: lepic.SelectionStrategy.smallest,
          changeOutputs: 1, excludeOutputs: [],
        ),
      ]);
      expect(
        e,
        FeeEstimate(
          amount: BigInt.from(10),
          fee: BigInt.from(3),
          inputCount: 2,
          change: BigInt.from(87),
          locked: BigInt.from(100),
          changeOutputs: 4,
        ),
      );
    });

    test('outputs map field by field', () async {
      final list = await LepicWalletSession(_SendingWallet()).outputs();
      expect(list, [
        WalletOutput(
          commitment: '08ab',
          value: BigInt.from(7),
          status: WalletOutputStatus.locked,
          category: OutputCategory.locked,
          isCoinbase: false,
          height: BigInt.from(12),
          lockHeight: BigInt.zero,
          confirmations: BigInt.from(4),
          txId: 9,
        ),
        WalletOutput(
          commitment: '09cd',
          value: BigInt.from(8),
          status: WalletOutputStatus.unconfirmed,
          isCoinbase: true,
          height: BigInt.from(13),
          lockHeight: BigInt.from(1453),
          mmrIndex: BigInt.from(77),
          confirmations: BigInt.zero,
        ),
      ]);
    });

    test('a split LEPIC cannot build reads as one short error', () {
      for (final kind in [
        lepic.WalletErrorKind.changeTooSmall,
        lepic.WalletErrorKind.tooHeavy,
      ]) {
        final e = mapLepicError(lepic.WalletError(kind: kind, code: 45, message: 'x'));
        expect(e.message, sendUnbuildable);
      }
    });

    test('nothing to consolidate (code 47) reads as its own sentence', () {
      final e = mapLepicError(lepic.WalletError(kind: lepic.WalletErrorKind.nothingToConsolidate, code: 47, message: 'x'));
      expect(e.kind, WalletErrorKind.invalidArgument);
      expect(e.message, nothingToConsolidate);
    });

    test('a self-send event is neither an invoice nor an issuer event', () {
      final e = lepic.WalletEvent(kind: lepic.WalletEventKind.selfSend, txId: 7, slateId: 's');
      expect(lepicInvoiceEvent(e), isNull);
      expect(lepicIssuerEvent(e), isNull);
    });
  });

  group('send messages reach LEPIC', () {
    test('trimmed, and none when blank or missing', () async {
      final wallet = _SendingWallet();
      final session = LepicWalletSession(wallet);
      await session.createSendSlate(
        amount: BigInt.from(10),
        minimumConfirmations: BigInt.from(3),
        message: '  for lunch ',
      );
      await session.createSendSlate(
        amount: BigInt.from(10),
        minimumConfirmations: BigInt.from(3),
        message: '   ',
      );
      await session.createSendSlate(
        amount: BigInt.from(10),
        minimumConfirmations: BigInt.from(3),
      );
      expect(wallet.messages, ['for lunch', null, null]);
    });

    test('an epicbox send returns its row with the message', () async {
      final wallet = _SendingWallet();
      final session = LepicWalletSession(wallet);
      final row = await session.sendEpicbox(
        amount: BigInt.from(10),
        minimumConfirmations: BigInt.from(3),
        address: 'key@relay',
        message: 'rent',
      );
      expect(wallet.messages, ['rent']);
      expect(row.messages, const [
        SlateMessage(role: SlateRole.sender, text: 'rent'),
      ]);
    });
  });

  test('a repeated receive keeps its flag and the first answer', () {
    lepic.ReceivedSlate received({required bool repeated}) =>
        lepic.ReceivedSlate(
          txId: 4,
          slateId: 'abc',
          json: '{"r":1}',
          repeated: repeated,
          format: lepic.SlateWire.legacy,
        );
    expect(
      lepicReceivedSlate(received(repeated: true)),
      const ReceivedSlate(slateId: 'abc', json: '{"r":1}', repeated: true),
    );
    expect(
      lepicReceivedSlate(
        lepic.ReceivedSlate(txId: 4, slateId: 'abc', json: '{}', repeated: false, format: lepic.SlateWire.native),
      ).format,
      SlateFormat.native,
    );
    expect(
      lepicReceivedSlate(received(repeated: false)),
      const ReceivedSlate(slateId: 'abc', json: '{"r":1}'),
    );
  });

  test('listener kinds map one to one, a repeat apart from a receive', () {
    for (final kind in lepic.ListenerEventKind.values) {
      final event = lepicListenerEvent(
        lepic.ListenerEvent(kind: kind, txId: 7, message: 'm'),
      );
      expect(event.kind.name, kind.name);
      expect(event.txId, 7);
      expect(event.message, 'm');
    }
    expect(
      lepicListenerEvent(
        const lepic.ListenerEvent(
          kind: lepic.ListenerEventKind.repeated,
          txId: 3,
          message: 'answered again',
        ),
      ),
      const ListenerEvent(
        kind: ListenerEventKind.repeated,
        txId: 3,
        message: 'answered again',
      ),
    );
  });

  test('a disconnect carries its reason and retry wait', () {
    expect(
      lepicListenerEvent(
        lepic.ListenerEvent(
          kind: lepic.ListenerEventKind.disconnected,
          message: '',
          reason: 'relay closed the connection',
          retryInMs: BigInt.from(1500),
        ),
      ),
      const ListenerEvent(
        kind: ListenerEventKind.disconnected,
        message: '',
        reason: 'relay closed the connection',
        retryInMs: 1500,
      ),
    );
  });

  test('contacts and enrichment answer without reaching LEPIC', () async {
    final session = LepicWalletSession(_NoNativeWallet());
    expect(await session.contacts(), isEmpty);
    expect(await session.enrichHistory(), 0);
  });

  group('plain copies after the move to encryption', () {
    Future<_RetiringWallet> unlock(lepic.StoreAtRestState state, {Object? failure}) async {
      final wallet = _RetiringWallet(state, failure: failure);
      await LepicWalletSession(wallet).readStoreOpen();
      return wallet;
    }

    test('are retired once per unlock when the records are encrypted or just migrated', () async {
      expect((await unlock(lepic.StoreAtRestState.encrypted)).retired, [30]);
      expect((await unlock(lepic.StoreAtRestState.migratedNow)).retired, [30]);
    });

    test('are left alone on a plain fallback', () async {
      expect((await unlock(lepic.StoreAtRestState.fellBackToPlain)).retired, isEmpty);
    });

    test('a failed retirement does not break the open', () async {
      final session = LepicWalletSession(_RetiringWallet(lepic.StoreAtRestState.encrypted, failure: StateError('x')));
      await session.readStoreOpen();
      expect(session.storeOpen, StoreOpenOutcome.encrypted);
    });
  });

  group('history rows', () {
    lepic.TransactionDetails details({
      lepic.TxDirection direction = lepic.TxDirection.outgoing,
      required lepic.TxStatus status,
      String? slateId = 'slate-1',
      int? confirmedAtMs,
      BigInt? confirmedHeight,
      bool recoverable = false,
      List<lepic.SlateMessage> messages = const [],
      lepic.TxFlow flow = lepic.TxFlow.payment,
      lepic.TxOrigin origin = lepic.TxOrigin.wallet,
      lepic.ImportedTx? imported,
      lepic.ScanFound? found,
      List<String> outputCommits = const [],
      bool coinbase = false,
      lepic.ExpiredReason? expiredReason,
      lepic.DeliveryView? delivery,
      lepic.NodePostView? post,
      lepic.ChainReplaced? chainReplaced,
      int credited = 3,
      int? slateCutoff = 99,
      BigInt? postCutoff,
    }) => lepic.TransactionDetails(
      receivedAtEpic1: false,
      relayCancellable: false,
      expiredReason: expiredReason,
      chainReplaced: chainReplaced,
      delivery: delivery,
      post: post,
      txId: 7,
      direction: direction,
      status: status,
      slateId: slateId,
      amountCredited: BigInt.from(credited),
      amountDebited: BigInt.from(10),
      fee: BigInt.from(1),
      createdAtMs: 1790000000500,
      confirmedAtMs: confirmedAtMs,
      confirmedHeight: confirmedHeight,
      kernelExcess: 'ab',
      counterparty: 'key@relay',
      ttlCutoffHeight: slateCutoff == null ? null : BigInt.from(slateCutoff),
      postCutoffHeight: postCutoff,
      recoverable: recoverable,
      needsSpendBack: false,
      undelivered: false,
      messages: messages,
      flow: flow,
      origin: origin,
      imported: imported,
      found: found,
      outputCommits: outputCommits,
      spentCommits: const [],
      unverified: false,
      coinbase: coinbase,
    );

    test('a send waiting for its answer can be cancelled', () {
      final row = lepicTxEntry(details(status: lepic.TxStatus.sent));
      expect(row.key, 'l:7');
      expect(lepicTxId(row.key), 7);
      expect(row.kind, TxKind.sent);
      expect(row.status, TxStatus.awaitingRecipient);
      expect(row.cancellable, isTrue);
      expect(row.repostable, isFalse);
      expect(row.timeUnix, 1790000000);
      expect(row.counterparty, 'key@relay');
      expect(row.ttlCutoffHeight, BigInt.from(99));
    });

    test('a finalized send the node refused can be posted again', () {
      final row = lepicTxEntry(details(status: lepic.TxStatus.finalized));
      expect(row.status, TxStatus.awaitingConfirmation);
      expect(row.repostable, isTrue);
      expect(row.cancellable, isFalse);
      expect(row.recoverable, isFalse);
    });

    const taken = lepic.NodePostView(
      attempts: 1,
      lastOutcome: lepic.NodePostOutcome.accepted,
      lastAttemptAtMs: 1790000600000,
      acceptedOnce: true,
      answer: lepic.NodePostAnswer.accepted,
    );

    // Audit n12-G: a payment of an older version, dropped by the node, read as posted.
    test('a posted send with no record of its post is being checked, not on the network', () {
      final row = lepicTxEntry(details(status: lepic.TxStatus.posted));
      expect(paidStanding(row), PaidStanding.unchecked);
      expect((row.onNetwork, row.repostable, row.posting), (false, false, true));
      final known = lepicTxEntry(details(status: lepic.TxStatus.posted, post: taken));
      expect(paidStanding(known), PaidStanding.onNetwork);
      expect((known.onNetwork, known.posting), (true, false));
      // The check itself leaves a record without an attempt: its answer counts.
      TxEntry checked(lepic.NodePostAnswer answer) => lepicTxEntry(
        details(
          status: lepic.TxStatus.posted,
          post: lepic.NodePostView(attempts: 0, lastOutcome: lepic.NodePostOutcome.accepted, lastAttemptAtMs: 1790000600000, acceptedOnce: true, answer: answer),
        ),
      );
      final held = checked(lepic.NodePostAnswer.accepted);
      expect((paidStanding(held), nodeUnchecked(held.nodePost)), (PaidStanding.onNetwork, false));
      final dropped = checked(lepic.NodePostAnswer.dropped);
      expect((paidStanding(dropped), nodeUnchecked(dropped.nodePost), dropped.repostable), (PaidStanding.notPosted, false, true));
    });

    test('a send LEPIC can recover is recoverable', () {
      final row = lepicTxEntry(
        details(status: lepic.TxStatus.posted, recoverable: true),
      );
      expect(row.recoverable, isTrue);
    });

    test('a confirmed send carries its block and the confirmation time', () {
      final row = lepicTxEntry(
        details(
          status: lepic.TxStatus.confirmed,
          confirmedAtMs: 1790000600000,
          confirmedHeight: BigInt.from(42),
        ),
      );
      expect(row.status, TxStatus.confirmed);
      expect(row.confirmed, isTrue);
      expect(row.blockHeight, BigInt.from(42));
      // It keeps its place in the list; the block's time is its own field.
      expect(row.timeUnix, 1790000000);
      expect(row.blockTimeUnix, 1790000600);
      expect(row.settledUnix, 1790000600);
      expect(row.kernelExcess, 'ab');
    });

    test('a payment sent before another one arrived stays below it once confirmed', () {
      final sent = lepicTxEntry(details(status: lepic.TxStatus.confirmed, confirmedAtMs: 1790000600000, confirmedHeight: BigInt.from(42)));
      expect(sent.timeUnix, lessThan(1790000300), reason: 'one received five minutes later is newer');
    });

    // What expiry, recovery, cancel and retry read: LEPIC gives a time of the block to a confirmed
    // payment only, so an open one has the time it always had.
    test('a payment no block holds is dated by its start', () {
      for (final s in lepic.TxStatus.values.where((s) => s != lepic.TxStatus.confirmed)) {
        final row = lepicTxEntry(details(status: s));
        expect((row.timeUnix, row.settledUnix, row.createdAtUnix), (1790000000, 1790000000, 1790000000), reason: s.name);
      }
    });

    test('a row only the chain told of is dated by its block', () {
      for (final row in [
        lepicTxEntry(details(status: lepic.TxStatus.confirmed, confirmedAtMs: 1790000600000, origin: lepic.TxOrigin.foundByScan)),
        lepicTxEntry(details(status: lepic.TxStatus.confirmed, confirmedAtMs: 1790000600000, origin: lepic.TxOrigin.otherWallet)),
        lepicTxEntry(details(status: lepic.TxStatus.confirmed, confirmedAtMs: 1790000600000, coinbase: true)),
      ]) {
        expect(row.timeUnix, 1790000600);
      }
    });

    test('an expired receive is a cancelled one, by expiry', () {
      final row = lepicTxEntry(
        details(
          direction: lepic.TxDirection.incoming,
          status: lepic.TxStatus.expired,
        ),
      );
      expect(row.kind, TxKind.receivedCancelled);
      expect(row.status, TxStatus.cancelled);
      expect(row.cancelReason, CancelReason.expiry);
    });

    test('an expired send keeps which of the three ways it expired', () {
      CancelReason? reason(lepic.ExpiredReason? why) =>
          lepicTxEntry(details(status: lepic.TxStatus.expired, expiredReason: why)).cancelReason;
      expect(reason(lepic.ExpiredReason.noAnswer), CancelReason.expiry);
      expect(reason(lepic.ExpiredReason.notMined), CancelReason.expiryNotMined);
      expect(reason(lepic.ExpiredReason.rejectedByNode), CancelReason.expiryRefused);
      expect(reason(lepic.ExpiredReason.inputsReorged), CancelReason.expiryReorged);
      expect(reason(null), CancelReason.expiry);
    });

    test('a chain reorganisation that touched a payment is carried over', () {
      TxChainReplaced? replaced(lepic.ChainReplaced? why) =>
          lepicTxEntry(details(status: lepic.TxStatus.posted, chainReplaced: why)).chainReplaced;
      expect(replaced(lepic.ChainReplaced.inputsReplaced), TxChainReplaced.inputsReplaced);
      expect(replaced(lepic.ChainReplaced.reopened), TxChainReplaced.reopened);
      expect(replaced(lepic.ChainReplaced.recent), TxChainReplaced.recent);
      expect(replaced(null), isNull);
    });

    test('the delivery of a send\'s message', () {
      TxDelivery? of(lepic.DeliveryState? state) => lepicTxEntry(
        details(
          status: lepic.TxStatus.sent,
          delivery: state == null ? null : lepic.DeliveryView(state: state, updatedAtMs: 1790000000500),
        ),
      ).delivery;
      expect(of(lepic.DeliveryState.queued), TxDelivery.waiting);
      expect(of(lepic.DeliveryState.sent), TxDelivery.sent);
      expect(of(lepic.DeliveryState.uncertain), TxDelivery.uncertain);
      expect(of(lepic.DeliveryState.failed), TxDelivery.failed);
      expect(of(null), isNull);
    });

    test('the limit of a signed payment is the block the core stops posting it at', () {
      TxEntry signed({int? slate, BigInt? post}) => lepicTxEntry(details(status: lepic.TxStatus.finalized, slateCutoff: slate, postCutoff: post));
      // An Epicbox send: its slate names no limit, the wallet keeps its own.
      final own = signed(post: BigInt.from(120));
      expect(own.ttlCutoffHeight, BigInt.from(120));
      expect(own.signedPastLimit(BigInt.from(119)), isFalse);
      expect(own.signedPastLimit(BigInt.from(120)), isTrue);
      expect(signed(slate: 150, post: BigInt.from(120)).ttlCutoffHeight, BigInt.from(120));
      expect(signed(slate: 150).ttlCutoffHeight, BigInt.from(150));
    });

    test('the posts of a finished send: the node\'s reply and the count', () {
      final row = lepicTxEntry(
        details(
          status: lepic.TxStatus.finalized,
          post: lepic.NodePostView(
            attempts: 2,
            lastOutcome: lepic.NodePostOutcome.refused,
            lastError: 'Transaction pool full',
            lastAttemptAtMs: 1790000600000,
            acceptedOnce: false,
            answer: lepic.NodePostAnswer.refused,
          ),
        ),
      );
      expect(row.nodePost, (
        attempts: 2,
        last: NodePostResult.refused,
        answer: NodePostAnswer.refused,
        reason: 'Transaction pool full',
        lastAtUnix: 1790000600,
        accepted: false,
      ));
      expect(lepicTxEntry(details(status: lepic.TxStatus.finalized)).nodePost, isNull);
    });

    test('a posted payment the node no longer has, or did not take again, can be posted again', () {
      TxEntry posted(lepic.NodePostAnswer? answer) => lepicTxEntry(
        details(
          status: lepic.TxStatus.posted,
          post: answer == null
              ? null
              : lepic.NodePostView(
                  attempts: 1,
                  lastOutcome: lepic.NodePostOutcome.accepted,
                  lastAttemptAtMs: 1790000600000,
                  acceptedOnce: true,
                  answer: answer,
                ),
        ),
      );
      for (final answer in lepic.NodePostAnswer.values) {
        final has = answer == lepic.NodePostAnswer.accepted || answer == lepic.NodePostAnswer.alreadyOnChain;
        expect(posted(answer).repostable, !has, reason: answer.name);
        expect(posted(answer).posting, isFalse);
      }
      // Stored before posts were recorded.
      expect(posted(null).repostable, isFalse);
    });

    test('deliveryChanged is the session notice of the same name', () {
      expect(
        lepicInvoiceEvent(const lepic.WalletEvent(kind: lepic.WalletEventKind.deliveryChanged, slateId: 'sent-7')),
        const InvoiceEvent(kind: InvoiceEventKind.deliveryChanged, slateId: 'sent-7'),
      );
    });

    test('an output a scan restored has no slate', () {
      final row = lepicTxEntry(
        details(
          direction: lepic.TxDirection.incoming,
          status: lepic.TxStatus.confirmed,
          slateId: null,
          origin: lepic.TxOrigin.foundByScan,
          outputCommits: const ['08cafe'],
        ),
      );
      // The commitment is what the row is known by after a restore changes its id.
      expect(row.outputCommits, ['08cafe']);
      expect(row.kind, TxKind.received);
      expect(row.source, TxSource.restored);
      expect(row.messages, isEmpty);
      expect(row.foundDuring, isNull);
      expect(row.datedByBlock, isTrue);
    });

    test('which scan found an output, and whether its time is the block\'s', () {
      TxEntry found(lepic.FoundDuring during, bool byBlock) => lepicTxEntry(
        details(
          direction: lepic.TxDirection.incoming,
          status: lepic.TxStatus.confirmed,
          slateId: null,
          origin: lepic.TxOrigin.foundByScan,
          found: lepic.ScanFound(during: during, datedByBlock: byBlock),
        ),
      );
      final restored = found(lepic.FoundDuring.restore, true);
      expect((restored.foundDuring, restored.datedByBlock), (TxFoundDuring.restore, true));
      final rescan = found(lepic.FoundDuring.rescan, false);
      expect((rescan.foundDuring, rescan.datedByBlock), (TxFoundDuring.rescan, false));
    });

    lepic.ImportedTx imported(lepic.ImportedTxKind kind, lepic.ChainCheck check) =>
        lepic.ImportedTx(sourceId: 31, kind: kind, inputCount: 2, outputCount: 1, check: check);

    test('an imported send keeps its counts and says where it came from', () {
      final row = lepicTxEntry(
        details(
          status: lepic.TxStatus.confirmed,
          origin: lepic.TxOrigin.imported,
          imported: imported(lepic.ImportedTxKind.sent, lepic.ChainCheck.onChain),
        ),
      );
      expect(row.source, TxSource.wallet);
      expect(row.kind, TxKind.sent);
      expect((row.numInputs, row.numOutputs), (2, 1));
      expect(row.statusDetail, contains('transaction 31'));
    });

    test('an imported receipt the old wallet restored shows as found by a scan', () {
      final row = lepicTxEntry(
        details(
          direction: lepic.TxDirection.incoming,
          status: lepic.TxStatus.confirmed,
          slateId: null,
          origin: lepic.TxOrigin.imported,
          imported: imported(lepic.ImportedTxKind.received, lepic.ChainCheck.onChain),
        ),
      );
      expect(row.source, TxSource.restored);
    });

    test('a block reward is a mining reward, whether built here or found by a scan', () {
      final built = lepicTxEntry(
        details(direction: lepic.TxDirection.incoming, status: lepic.TxStatus.confirmed, slateId: null, coinbase: true),
      );
      expect(built.kind, TxKind.coinbase);
      expect(built.source, TxSource.wallet);
      // A linked phone finds the desktop's reward on the chain: a reward all the same, not a
      // row the user explains.
      final found = lepicTxEntry(
        details(direction: lepic.TxDirection.incoming, status: lepic.TxStatus.confirmed, slateId: null, origin: lepic.TxOrigin.foundByScan, coinbase: true),
      );
      expect(found.kind, TxKind.coinbase);
      expect(found.source, TxSource.wallet);
      expect(txTitle(englishStrings, found), englishStrings.txMiningReward);
      // Not a reward: a scan's find stays a restored row.
      final plain = lepicTxEntry(
        details(direction: lepic.TxDirection.incoming, status: lepic.TxStatus.confirmed, slateId: null, origin: lepic.TxOrigin.foundByScan),
      );
      expect(plain.kind, TxKind.received);
      expect(plain.source, TxSource.restored);
    });

    test('imported coinbase is a mining reward, and chain checks are explained', () {
      final coinbase = lepicTxEntry(
        details(
          direction: lepic.TxDirection.incoming,
          status: lepic.TxStatus.confirmed,
          slateId: null,
          origin: lepic.TxOrigin.imported,
          imported: imported(lepic.ImportedTxKind.coinbase, lepic.ChainCheck.unspentNotOnChain),
        ),
      );
      expect(coinbase.kind, TxKind.coinbase);
      expect(coinbase.statusDetail, contains('not in the balance'));
      final cancelled = lepicTxEntry(
        details(
          status: lepic.TxStatus.confirmed,
          origin: lepic.TxOrigin.imported,
          imported: imported(lepic.ImportedTxKind.sentCancelled, lepic.ChainCheck.cancelledButOnChain),
        ),
      );
      expect(cancelled.statusDetail, contains('had cancelled'));
      final open = lepicTxEntry(
        details(
          status: lepic.TxStatus.sent,
          origin: lepic.TxOrigin.imported,
          imported: imported(lepic.ImportedTxKind.sent, lepic.ChainCheck.unchecked),
        ),
      );
      expect(open.statusDetail, contains('Finish or cancel it in the older wallet'));
    });

    test('an output a scan restored is told by its origin', () {
      final row = lepicTxEntry(
        details(
          direction: lepic.TxDirection.incoming,
          status: lepic.TxStatus.confirmed,
          slateId: null,
          origin: lepic.TxOrigin.foundByScan,
        ),
      );
      expect(row.source, TxSource.restored);
      expect(row.statusDetail, isNull);
    });

    test('flow tells a request and a paid invoice from payments', () {
      TxEntry row(lepic.TxDirection direction, lepic.TxFlow flow) =>
          lepicTxEntry(
            details(
              direction: direction,
              status: lepic.TxStatus.received,
              flow: flow,
            ),
          );
      final request = row(lepic.TxDirection.incoming, lepic.TxFlow.invoice);
      expect(request.flow, TxFlow.invoice);
      expect(request.isRequest, isTrue);
      expect(request.awaitingPayer, isTrue);
      final paid = row(lepic.TxDirection.outgoing, lepic.TxFlow.invoice);
      expect(paid.flow, TxFlow.invoice);
      expect(paid.isRequest, isFalse);
      final received = row(lepic.TxDirection.incoming, lepic.TxFlow.payment);
      expect(received.flow, TxFlow.payment);
      expect(received.isRequest, isFalse);
      final sent = row(lepic.TxDirection.outgoing, lepic.TxFlow.payment);
      expect(sent.flow, TxFlow.payment);
      // LEPIC finalized the request's payment: it is paid, not waiting.
      final finalized = lepicTxEntry(
        details(
          direction: lepic.TxDirection.incoming,
          status: lepic.TxStatus.posted,
          flow: lepic.TxFlow.invoice,
        ),
      );
      expect(finalized.isRequest, isTrue);
      expect(finalized.awaitingPayer, isFalse);
    });

    test('a request and a paid invoice read from their transactions', () {
      final request = issuedInvoiceOf(
        lepicTxEntry(
          details(
            direction: lepic.TxDirection.incoming,
            status: lepic.TxStatus.received,
            flow: lepic.TxFlow.invoice,
            messages: const [
              lepic.SlateMessage(role: lepic.SlateRole.receiver, text: 'rent'),
            ],
          ),
        ),
      )!;
      expect(request.slateId, 'slate-1');
      expect(request.txId, 7);
      expect(request.payerAddress, 'key@relay');
      expect(request.amount, BigInt.from(3));
      expect(request.message, 'rent');
      expect(request.state, IssuedInvoiceState.waiting);
      expect(
        request.issuedAt,
        DateTime.fromMillisecondsSinceEpoch(1790000000000),
      );
      expect(request.expiresAt, request.issuedAt.add(invoiceExpiry));
      expect(request.standing, PaidStanding.onNetwork);
      // Finalized and not posted: said by the request too, also once its contact is known.
      final unposted = issuedInvoiceOf(
        lepicTxEntry(details(direction: lepic.TxDirection.incoming, status: lepic.TxStatus.finalized, flow: lepic.TxFlow.invoice)),
      )!.withPairing('contact');
      expect(unposted.state, IssuedInvoiceState.paid);
      expect(unposted.standing, PaidStanding.notPosted);
      // Its post may still be under way: the list says what Activity says.
      expect(paidStanding(lepicTxEntry(details(direction: lepic.TxDirection.incoming, status: lepic.TxStatus.finalized, flow: lepic.TxFlow.invoice), posting: true)), PaidStanding.posting);
      // What the app recorded wins over LEPIC's plain cancelled.
      final cancelled = lepicTxEntry(
        details(
          direction: lepic.TxDirection.incoming,
          status: lepic.TxStatus.cancelled,
          flow: lepic.TxFlow.invoice,
        ),
      );
      expect(issuedInvoiceOf(cancelled)!.state, IssuedInvoiceState.expired);
      expect(
        issuedInvoiceOf(cancelled, recorded: IssuedInvoiceState.withdrawn)!.state,
        IssuedInvoiceState.withdrawn,
      );
      // Recorded as paid and then ended: still recorded so, and known as cancelled.
      final ended = issuedInvoiceOf(cancelled, recorded: IssuedInvoiceState.paid)!.withPairing('contact');
      expect(ended.state, IssuedInvoiceState.paid);
      expect(ended.standing, PaidStanding.cancelled);
      // A received payment is no request; a paid invoice is the payer's side.
      final payment = lepicTxEntry(
        details(
          direction: lepic.TxDirection.incoming,
          status: lepic.TxStatus.received,
        ),
      );
      expect(issuedInvoiceOf(payment), isNull);
      final paidTx = lepicTxEntry(
        details(status: lepic.TxStatus.posted, flow: lepic.TxFlow.invoice),
      );
      expect(issuedInvoiceOf(paidTx), isNull);
      final paid = paidInvoiceOf(paidTx, kernelExcess: 'k')!;
      expect(paid.senderAddress, 'key@relay');
      expect(paid.amount, BigInt.from(6), reason: '10 in, 3 change, 1 fee');
      expect(paid.status, InvoiceStatus.replied);
      expect(paid.txId, 7);
      expect(paid.kernelExcess, 'k');
      expect(
        paidInvoiceOf(lepicTxEntry(details(status: lepic.TxStatus.posted))),
        isNull,
      );
    });

    test('a paid invoice is delivered only once the mailbox has it (p7k)', () {
      InvoiceStatus of(lepic.DeliveryState? state, {InvoiceStatus? recorded, lepic.TxStatus status = lepic.TxStatus.sent}) => paidInvoiceOf(
        lepicTxEntry(
          details(
            status: status,
            flow: lepic.TxFlow.invoice,
            delivery: state == null ? null : lepic.DeliveryView(state: state, updatedAtMs: 1790000000500),
          ),
        ),
        status: recorded,
      )!.status;
      for (final recorded in [null, InvoiceStatus.replied]) {
        for (final state in [lepic.DeliveryState.queued, lepic.DeliveryState.uncertain, lepic.DeliveryState.failed]) {
          expect(of(state, recorded: recorded), InvoiceStatus.replyFailed, reason: '${state.name}, recorded ${recorded?.name}');
        }
        expect(of(lepic.DeliveryState.sent, recorded: recorded), InvoiceStatus.replied);
        expect(of(null, recorded: recorded), InvoiceStatus.replied, reason: 'a payment by file has no delivery');
      }
      // What the issuer or the node said since stands.
      expect(of(lepic.DeliveryState.uncertain, recorded: InvoiceStatus.posted), InvoiceStatus.posted);
      expect(of(lepic.DeliveryState.queued, recorded: InvoiceStatus.withdrawn), InvoiceStatus.withdrawn);
      expect(of(lepic.DeliveryState.uncertain, status: lepic.TxStatus.posted), InvoiceStatus.replied);
    });

    test('a receive carries the sender\'s verified message', () {
      final row = lepicTxEntry(
        details(
          direction: lepic.TxDirection.incoming,
          status: lepic.TxStatus.received,
          messages: const [
            lepic.SlateMessage(role: lepic.SlateRole.sender, text: 'hi'),
          ],
        ),
      );
      expect(row.messages, const [
        SlateMessage(role: SlateRole.sender, text: 'hi'),
      ]);
    });

    // A-04: one phrase on two devices; the other device spent the inputs of a send, and the core
    // closed it Cancelled (at LEPIC 866e5c4c the record names no reason; the cancel outcome
    // does). Its change leaves the headline on both platforms: spendable plus what is truly
    // pending, here the change of the send still open. The summary still carries 2 of a
    // payment waiting for its sender, so a closed send counted as own change would show.
    test('A-04: a send closed because its inputs were spent elsewhere leaves the headline', () {
      final closed = lepicTxEntry(details(status: lepic.TxStatus.cancelled, credited: 2));
      final open = lepicTxEntry(details(status: lepic.TxStatus.finalized, credited: 3));
      expect(closed.kind, TxKind.sentCancelled);
      final summary = WalletSummary(
        lastConfirmedHeight: BigInt.from(100),
        minimumConfirmations: BigInt.from(3),
        total: BigInt.from(12),
        spendable: BigInt.from(12),
        awaitingConfirmation: BigInt.zero,
        awaitingFinalization: BigInt.from(5),
        immature: BigInt.zero,
        locked: BigInt.from(10),
        validatedWithNode: true,
      );
      expect(walletFigure(summary, ownChangeOffChain([closed, open])), summary.spendable + BigInt.from(3));
      expect(walletFigure(summary, ownChangeOffChain([closed])), summary.spendable);

      Tx desk(TxEntry e) => deskTx(e, tip: 100, minConf: 3, fallbackId: 1);
      const balance = Balance(spendable: 12, awaitingConfirmation: 0, locked: 10, awaitingFinalization: 5);
      // Coins this wallet moves to itself wait for a block, never for a sender.
      final own = desk(fakeTx(id: 9, kind: TxKind.received, status: TxStatus.awaitingConfirmation, amountCredited: BigInt.one, transport: 'self'));
      expect((own.state, own.toSelf, payInFlight(own)), (TxState.posted, true, false));
      expect(desk(closed).state, TxState.cancelled);
      expect(balance.figure(desk_models.ownChangeOffChain([desk(closed), desk(open)])), 12 + 3);
      expect(balance.figure(desk_models.ownChangeOffChain([desk(closed)])), 12);
    });
  });

  test("a contact's invoice keeps the issuer's message LEPIC verified", () {
    final view = lepic.ContactInvoiceView(
      slateId: 's1',
      contactId: 'c1',
      amount: BigInt.from(5),
      message: 'for order 1',
      receivedAtMs: 0,
      sameAmount: const [],
    );
    expect(lepicContactInvoice(view).message, 'for order 1');
    expect(lepicContactInvoice(lepic.ContactInvoiceView(slateId: 's2', contactId: 'c1', amount: BigInt.one, receivedAtMs: 0, sameAmount: const [])).message, isNull);
  });

  // The reasons LEPIC gave for stock epic-wallet files (a pool's withdrawal) that the desktop
  // shows as "Not a payment file for this wallet": the log keeps which one it was.
  test('a refused slate logs LEPIC\'s reason; other refusals log the kind alone', () {
    WalletError slate(String message) => mapLepicError(lepic.WalletError(kind: lepic.WalletErrorKind.invalidSlate, code: 1, message: message));
    expect(
      refusalLogLine('finalize', slate('slate 0436430c-2b02-624c-2032-570501212b00 answers no transaction this wallet sent')),
      'finalize refused: invalidSlate: slate 0436430c-2b02-624c-2032-570501212b00 answers no transaction this wallet sent',
    );
    expect(
      refusalLogLine('receive file', slate('slate 0436430c-2b02-624c-2032-570501212b03 was already received as transaction 12')),
      'receive file refused: invalidSlate: slate 0436430c-2b02-624c-2032-570501212b03 was already received as transaction 12',
    );
    expect(
      refusalLogLine('receive file', slate('slate could not be decoded: field version_info is missing\nmore')),
      'receive file refused: invalidSlate: slate could not be decoded: field version_info is missing',
    );
    expect(refusalLogLine('receive file', slate('')), 'receive file refused: invalidSlate');
    final busy = mapLepicError(lepic.WalletError(kind: lepic.WalletErrorKind.walletBusy, code: 1, message: 'held by tx 3'));
    expect(refusalLogLine('send file', busy), 'send file refused: ${busy.kind.name}');
  });

  // The same two reasons on the screen. The sentences are LEPIC's (lepic-wallet finalize.rs
  // UnknownSlate, receive.rs AlreadyReceived): a change of their words has to fail here.
  group('a refused payment file', () {
    WalletError refused(String message, {lepic.WalletErrorKind kind = lepic.WalletErrorKind.invalidSlate}) =>
        mapLepicError(lepic.WalletError(kind: kind, code: 1, message: message));
    const notSent = 'slate 0436430c-2b02-624c-2032-570501212b00 answers no transaction this wallet sent';
    const already = 'slate 0436430c-2b02-624c-2032-570501212b03 was already received as transaction 12';

    test('is read as one of the two named reasons, or none', () {
      expect(refused(notSent).slateRefusal, SlateRefusal.notSent);
      expect(refused(already).slateRefusal, SlateRefusal.alreadyReceived);
      expect(refused('$already\nsource').slateRefusal, SlateRefusal.alreadyReceived);
      expect(refused(notSent).kind, WalletErrorKind.invalidSlate);
      expect(refused('slate could not be decoded: field version_info is missing').slateRefusal, isNull);
      expect(refused('slate at stage S2 is not a payment to receive').slateRefusal, isNull);
      expect(refused('').slateRefusal, isNull);
      // Only the reason itself counts, not a source line under another one.
      expect(refused('slate could not be decoded\n$notSent').slateRefusal, isNull);
      // Another kind with the same words is not a refused file.
      expect(refused(already, kind: lepic.WalletErrorKind.invalidArgument).slateRefusal, isNull);
    });

    test('names the response file of a payment this wallet did not send, desktop and phone', () {
      const text = 'This response file is for a payment this wallet did not send. Send it back to the sender of the payment file.';
      expect(deskErrorText(refused(notSent), englishStrings), text);
      expect(slateRefusalText(englishStrings, refused(notSent)), text);
    });

    test('names a payment already received or cancelled, desktop and phone', () {
      const text = 'This payment was already received or cancelled in this wallet. Ask the sender for a new payment file.';
      expect(deskErrorText(refused(already), englishStrings), text);
      expect(slateRefusalText(englishStrings, refused(already)), text);
    });

    // lepic-wallet finalize.rs NotFinalizable: the response to a send cancelled here, an
    // invalid argument in the bridge. Phone and desktop name it and show no transaction number.
    test('names the response to a send cancelled here, desktop and phone', () {
      const text = 'This payment was cancelled in this wallet, so the response cannot finish it. To pay, send it again.';
      for (final state in const ['cancelled', 'expired']) {
        final error = refused('transaction 8 is $state and cannot be finalized', kind: lepic.WalletErrorKind.invalidArgument);
        expect(error.slateRefusal, SlateRefusal.sendCancelled, reason: state);
        expect(deskErrorText(error, englishStrings), text, reason: state);
        expect(slateRefusalText(englishStrings, error), text, reason: state);
        expect(describeError(englishStrings, error), text, reason: state);
      }
      // A payment received here is another matter, and so is a source line.
      final received = refused('transaction 8 is received and cannot be finalized', kind: lepic.WalletErrorKind.invalidArgument);
      expect(received.slateRefusal, isNull);
      final source = refused('amount is zero\ntransaction 8 is cancelled and cannot be finalized', kind: lepic.WalletErrorKind.invalidArgument);
      expect(source.slateRefusal, isNull);
    });

    test('keeps the one text for every other reason', () {
      final other = refused('slate could not be decoded: field version_info is missing');
      expect(deskErrorText(other, englishStrings), 'Not a payment file for this wallet');
      expect(slateRefusalText(englishStrings, other), isNull);
      expect(describeError(englishStrings, other), englishStrings.errorInvalidSlate);
      // A scanned code keeps the usual text for the two reasons too: describeError does not name them.
      expect(describeError(englishStrings, refused(notSent)), englishStrings.errorInvalidSlate);
    });

    test('is translated in every language', () {
      for (final code in const ['de', 'pl', 'ru', 'zh', 'th']) {
        final l = lookupAppLocalizations(Locale(code));
        expect(l.slateRefusedNotSent, isNot(englishStrings.slateRefusedNotSent), reason: code);
        expect(l.slateRefusedAlready, isNot(englishStrings.slateRefusedAlready), reason: code);
        expect(deskErrorText(refused(notSent), l), l.slateRefusedNotSent, reason: code);
        expect(deskErrorText(refused(already), l), l.slateRefusedAlready, reason: code);
      }
    });
  });

  test('the desktop says these errors in the phone\'s words, in every language', () {
    const kinds = [
      WalletErrorKind.damagedDatabase, WalletErrorKind.damagedKept, WalletErrorKind.invoiceNotForThisChain, WalletErrorKind.pairingFailed, //
      WalletErrorKind.wrongKey, WalletErrorKind.inputsSpentByOwnPayment, WalletErrorKind.peerInputsSpent, WalletErrorKind.cancelledOnRelay,
      WalletErrorKind.epic1CannotPay, WalletErrorKind.mailboxLocal, WalletErrorKind.mailboxFull, WalletErrorKind.mailboxProbeFailed,
      WalletErrorKind.mailboxLast, WalletErrorKind.noSharedMailbox, WalletErrorKind.epic1MessageInvalid, WalletErrorKind.epic1Finalized, WalletErrorKind.inPersonSameCode,
      WalletErrorKind.epic1WrongNetwork, WalletErrorKind.codeExpired, WalletErrorKind.notAnEpic1Link, WalletErrorKind.epic1RelayInvalid,
      WalletErrorKind.savedTransaction, WalletErrorKind.walletTooNew, WalletErrorKind.resendRecovered, WalletErrorKind.onChain,
      WalletErrorKind.inPool, WalletErrorKind.needsSpendBack, WalletErrorKind.poolUnread,
    ];
    final errors = [
      for (final kind in kinds)
        for (final message in ['', 'a detail'])
          for (final wait in [null, 0, 30, 300])
            WalletError(kind: kind, message: message, retryAfterSecs: wait, txId: 7, setAside: 'aside.db'),
      for (final failure in PairingFailure.values) pairingError(failure),
      const MailboxProbeFailed('box.example', MailboxProbe(tls: true, greeting: true, push: false)),
    ];
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      for (final error in errors) {
        expect(deskErrorText(error, l), describeError(l, error), reason: '$locale ${error.kind.name} "${error.message}" ${error.retryAfterSecs}');
      }
    }
  });
}
