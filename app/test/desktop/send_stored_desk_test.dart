// SPDX-License-Identifier: Apache-2.0
// A failed send whose error names a stored payment (WalletError.txId): the core sends it later by
// itself, so the desktop says it waits in Activity and offers no second review.
import 'dart:io';

import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/models.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/pairing_fake.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart' as core;
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;
const _password = 'test-pass-1234';
final _to = '${'c' * 52}@epicbox.stackwalle';

/// The id FakeWalletSession gives the first send it stores.
const _stored = 101;

/// Fails a send before anything is stored, where the plain fake stores first.
class _RefusesFirst extends core.FakeWalletSession {
  _RefusesFirst() : super(transactions: []);

  core.WalletError? refuses;

  @override
  Future<core.TxEntry> sendEpicbox({
    required BigInt amount,
    required BigInt minimumConfirmations,
    required String address,
    String? message,
    core.SendOptions? options,
  }) => refuses == null
      ? super.sendEpicbox(amount: amount, minimumConfirmations: minimumConfirmations, address: address, message: message, options: options)
      : Future.error(refuses!);
}

void main() {
  late Directory dir;
  late _RefusesFirst session;
  late LepicDeskWallet wallet;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('send-stored-');
    session = _RefusesFirst();
    final service = core.FakeWalletService(password: _password, session: session)..existingWallets.add('${dir.path}/wallets/mainnet');
    wallet = LepicDeskWallet(
      service: service,
      walletDir: (chain) async => WalletRegistry.firstWalletDir(dir.path, chain),
      secrets: MemorySecretStore(),
      filesDir: () async => dir,
      nodePoll: const Duration(hours: 1),
    );
    expect(await wallet.unlock(_password), isTrue);
    session.summaryValue = core.WalletSummary(
      lastConfirmedHeight: BigInt.from(2500000),
      minimumConfirmations: BigInt.from(3),
      total: BigInt.from(100000000),
      spendable: BigInt.from(100000000),
      awaitingConfirmation: BigInt.zero,
      awaitingFinalization: BigInt.zero,
      immature: BigInt.zero,
      locked: BigInt.zero,
      validatedWithNode: true,
    );
  });

  tearDown(() async {
    await wallet.dispose();
    dir.deleteSync(recursive: true);
  });

  Future<SendFailed> failed(SendRequest r) async => await wallet.send(r) as SendFailed;
  SendRequest epicbox() => SendRequest(method: TxMethod.epicbox, amount: 1000, to: _to);

  /// Anna, paired: her mailbox takes payments and files are sealed for her.
  FakePairing paired() {
    final pairing = session.pairing;
    pairing.seedPaired(id: 'pa', name: 'Anna', contactId: 'c1', relay: 'epicbox.epiccash.com');
    return pairing;
  }

  group('Epicbox', () {
    for (final mailbox in [null, 'epicbox.epiccash.com']) {
      test('a post refused by ${mailbox ?? 'the recipient\'s server'}: the stored payment waits in Activity', () async {
        session.sendError = core.WalletError(
          kind: core.WalletErrorKind.transportFailed,
          message: 'refused the post',
          txId: _stored,
          retryAfterSecs: 20,
          refusal: core.PostRefusal(mailbox: mailbox),
        );
        final r = await failed(epicbox());
        expect(r.message, startsWith(_l.deskErrNotDeliveredRefused(mailbox ?? 'epicbox.stackwalle')));
        expect(r.message, isNot(contains('Nothing was sent')));
        expect(r.inActivity, isTrue);
      });
    }

    test('a refusal that names no stored payment left nothing', () async {
      session.refuses = const core.WalletError(
        kind: core.WalletErrorKind.transportFailed,
        message: 'refused the post',
        refusal: core.PostRefusal(mailbox: 'epicbox.epiccash.com'),
      );
      final r = await failed(epicbox());
      expect(r.message, _l.sendMailboxRefusedNothing('epicbox.epiccash.com'));
      expect(r.inActivity, isFalse);
    });

    test('any other error that names a stored payment says it waits', () async {
      session.sendError = const core.WalletError(kind: core.WalletErrorKind.io, message: 'disk full', txId: _stored);
      final r = await failed(epicbox());
      expect(r.message, contains('The payment waits in Activity'));
      expect(r.inActivity, isTrue);
    });

    test('a payment the other side cancelled on the relay is still open here: its text alone, and Activity', () async {
      session.sendError = const core.WalletError(kind: core.WalletErrorKind.cancelledOnRelay, message: 'cancelled', txId: _stored);
      final r = await failed(epicbox());
      expect(r.message, _l.errorCancelledOnRelay);
      expect(r.message, contains('Cancel it in Activity'));
      expect(r.inActivity, isTrue);
    });

    test('a payment a replaced block held back goes out later: its text alone, and Activity', () async {
      for (final id in [_stored, null]) {
        session.sendError = core.WalletError(kind: core.WalletErrorKind.inputsReorged, message: 'x', txId: id);
        final r = await failed(epicbox());
        expect(r.message, _l.errorInputsReorged);
        expect(r.inActivity, isTrue);
      }
    });
  });

  group('through a pairing', () {
    SendRequest toAnna() => const SendRequest(method: TxMethod.epicbox, amount: 1000, pairingId: 'pa');

    test('a payment its own cancel left behind waits in Activity', () async {
      paired();
      session.sendError = const core.WalletError(kind: core.WalletErrorKind.transportFailed, message: 'no answer', txId: _stored);
      final r = await failed(toAnna());
      expect(r.message, contains('The payment waits in Activity'));
      expect(r.inActivity, isTrue);
    });

    test('a payment the core cancelled leaves nothing: Review again', () async {
      paired();
      session.sendError = const core.WalletError(kind: core.WalletErrorKind.transportFailed, message: 'no answer');
      final r = await failed(toAnna());
      expect(r.message, _l.deskErrEpicboxUnreachable);
      expect(r.inActivity, isFalse);
    });

    test('a send the lock ended may have gone out', () async {
      paired();
      session.sendError = const core.WalletError(kind: core.WalletErrorKind.cancelled, message: 'cancelled');
      final r = await failed(toAnna());
      expect(r.message, _l.deskErrInterruptedLock);
      expect(r.inActivity, isTrue);
    });
  });

  test('a sealed file that cannot be made cancels its payment', () async {
    paired().sealError = const core.WalletError(kind: core.WalletErrorKind.io, message: 'disk full');
    session.transactionsValue.add(
      core.fakeTx(id: 5, slateId: session.sendSlate.slateId, kind: core.TxKind.sent, status: core.TxStatus.awaitingRecipient, cancellable: true),
    );
    final r = await failed(const SendRequest(method: TxMethod.file, amount: 1000, sealFor: 'pa'));
    expect(r.message, _l.deskErrDiskDetail('disk full'));
    expect(session.cancelledTxIds, [5]);
    expect(r.inActivity, isFalse);
  });

  test('a sealed file that cannot be made, and whose cancel fails, points to Activity', () async {
    paired().sealError = const core.WalletError(kind: core.WalletErrorKind.io, message: 'disk full');
    session.transactionsValue.add(
      core.fakeTx(id: 5, slateId: session.sendSlate.slateId, kind: core.TxKind.sent, status: core.TxStatus.awaitingRecipient, cancellable: true),
    );
    session.cancelError = const core.WalletError(kind: core.WalletErrorKind.nodeUnreachable, message: 'no node');
    final r = await failed(const SendRequest(method: TxMethod.file, amount: 1000, sealFor: 'pa'));
    expect(r.message, _l.deskErrFileNotSaved);
    expect(r.inActivity, isTrue);
  });

  test('the mock tells a refused Epicbox send as the wallet does, and lists it', () async {
    final mock = MockDeskWallet(delay: Duration.zero)..refuseNextSend = (mailbox: null, waitSecs: 300);
    final before = (await mock.transactions()).length;
    final r = await mock.send(epicbox()) as SendFailed;
    expect(r.message, startsWith(_l.deskErrNotDeliveredRefused('epicbox.stackwalle')));
    expect(r.inActivity, isTrue);
    expect((await mock.transactions()).length, before + 1);
  });
}
