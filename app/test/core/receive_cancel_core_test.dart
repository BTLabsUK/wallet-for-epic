// SPDX-License-Identifier: Apache-2.0
// Cancel of a payment this wallet received, on the real LEPIC core with its mock node
// (test/support/core_chain.dart), through the phone session and the desktop adapter: the twins
// of the fake-only receive cancel tests (receive_cancel_test.dart, desktop/receiver_cancel_test.dart).
// A receive not yet finalized by its sender is cancelled; once the sender posted it, the node's
// pool holds it and the cancel is refused.
import 'dart:io';

import 'package:epic_wallet/src/cancel_final.dart' show CancelResult;
import 'package:epic_wallet/src/desktop/data/models.dart' as desk;
import 'package:epic_wallet/src/models.dart';
import 'package:epic_wallet/src/slate_files.dart' show decodeSlateFile;
import 'package:flutter_test/flutter_test.dart';
import 'package:lepic/lepic.dart' as lepic;

import '../support/core_chain.dart';

final _ten = epic * BigInt.from(10);

Matcher _refused(WalletErrorKind kind) => throwsA(isA<WalletError>().having((e) => e.kind, 'kind', kind));

final _cancelRefused = throwsA(isA<desk.DeskError>().having((e) => e.cancelRefused, 'cancelRefused', isTrue));

void main() => coreTests(() {
  late CoreChain c;

  setUpAll(loadCore);
  setUp(() => c = CoreChain.start());
  tearDown(() => c.dispose());

  /// A sender with 10 EPIC and its send of 1 EPIC, not yet answered.
  Future<(lepic.EpicWallet, lepic.Slate)> sent() async {
    final sender = await c.raw(funded: 10, name: 'sender');
    return (sender, await sender.createSendSlate(amount: epic, minimumConfirmations: BigInt.one));
  }

  group('phone', () {
    test('a receive its sender did not finalize is cancelled; a second cancel says alreadyCancelled', () async {
      final phone = await c.phone();
      final (_, s1) = await sent();
      await phone.session.receiveSlate(slateJson: s1.json);
      final open = await phone.tx(s1.slateId);
      expect(open.kind, TxKind.received);
      expect(open.status, TxStatus.awaitingConfirmation);
      expect(open.cancellable, isTrue);
      expect(open.needsSpendBack, isFalse);

      expect(await phone.session.cancelTransaction(txId: open.id!), CancelOutcome.cancelled);
      final tx = await phone.tx(s1.slateId);
      expect(tx.kind, TxKind.receivedCancelled);
      expect(tx.status, TxStatus.cancelled);
      final b = await phone.balance();
      expect(b.total, _ten);
      expect(b.awaitingConfirmation, BigInt.zero);
      expect(b.awaitingFinalization, BigInt.zero);
      expect(await phone.session.cancelTransaction(txId: open.id!), CancelOutcome.alreadyCancelled);
    });

    test('a receive its sender posted is in the pool: the cancel is refused inPool and it confirms', () async {
      final phone = await c.phone();
      final (sender, s1) = await sent();
      final s2 = await phone.session.receiveSlate(slateJson: s1.json);
      await sender.finalizeAndPost(slateJson: s2.json);
      c.chain.poolPushed();
      final id = await phone.idOf(s1.slateId);
      await expectLater(phone.session.cancelTransaction(txId: id), _refused(WalletErrorKind.inPool));
      expect((await phone.tx(s1.slateId)).status, TxStatus.awaitingConfirmation);
      c.chain.minePushed();
      final b = await phone.balance();
      expect((await phone.tx(s1.slateId)).status, TxStatus.confirmed);
      expect(b.total, _ten + epic);
    });
  });

  group('desktop', () {
    /// [s1] as a file in [d]'s folder, received with Receive file.
    Future<desk.ReceivedFile> receive(CoreDesk d, lepic.Slate s1) async {
      final path = '${d.files}/in-${s1.slateId}.slatepack.json';
      await File(path).writeAsString(s1.json);
      return d.wallet.receiveFile(path);
    }

    test('a receive its sender did not finalize is cancelled; a second cancel says already cancelled', () async {
      final d = await c.desk();
      final (_, s1) = await sent();
      final got = await receive(d, s1);
      expect(got.tx.direction, desk.TxDirection.received);
      expect(await d.wallet.cancelTx(got.tx.id), CancelResult.cancelled);
      expect((await d.tx(s1.slateId)).state, desk.TxState.cancelled);
      expect(await d.wallet.cancelTx(got.tx.id), CancelResult.alreadyCancelled);
      await d.wallet.syncNow();
      expect((await d.wallet.balance()).total, _ten.toInt());
    });

    test('a receive its sender posted is refused as Cancel refused', () async {
      final d = await c.desk();
      final (sender, s1) = await sent();
      final got = await receive(d, s1);
      await sender.finalizeAndPost(slateJson: decodeSlateFile(await File(got.response).readAsBytes()));
      c.chain.poolPushed();
      await expectLater(d.wallet.cancelTx(got.tx.id), _cancelRefused);
      expect((await d.tx(s1.slateId)).state, isNot(desk.TxState.cancelled));
    });
  });
});
