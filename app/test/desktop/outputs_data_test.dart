// SPDX-License-Identifier: Apache-2.0
// Outputs data on the desktop, no screens: LepicDeskWallet over FakeWalletSession maps outputs,
// passes send options, returns the whole estimate, runs splits and consolidates, and reads
// the per-wallet Outputs choices. The password is a throwaway test value.
import 'dart:io';

import 'package:epic_wallet/src/desktop/data/desk_store.dart';
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/errors.dart' show leftWaiting;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/smart_outputs.dart';
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart' as core;
import 'package:flutter_test/flutter_test.dart';

const _password = 'test-pass-1234';
const int _epic = 100000000;

core.WalletOutput _out(
  String c,
  int value, {
  core.WalletOutputStatus status = core.WalletOutputStatus.unspent,
  core.OutputCategory? category = core.OutputCategory.spendable,
  bool coinbase = false,
  int confirmations = 20,
  int? txId = 4,
}) => core.WalletOutput(
  commitment: c,
  value: BigInt.from(value),
  status: status,
  category: category,
  isCoinbase: coinbase,
  height: BigInt.from(2499990),
  lockHeight: BigInt.from(coinbase ? 2501430 : 0),
  mmrIndex: status == core.WalletOutputStatus.unconfirmed ? null : BigInt.from(77),
  confirmations: BigInt.from(confirmations),
  txId: txId,
);

/// Its split and consolidation end with [selfSendError], when set; [meanwhile] is what the
/// wallet stored by then.
class _Session extends core.FakeWalletSession {
  core.WalletError? selfSendError;
  List<core.TxEntry> meanwhile = const [];

  /// The read of the list after the split fails.
  bool listUnread = false;

  Never _refuse(core.WalletError error) {
    transactionsValue = [...transactionsValue, ...meanwhile];
    _failing = listUnread;
    throw error;
  }

  bool _failing = false;

  @override
  Future<List<core.TxEntry>> transactions({required bool refresh}) =>
      _failing ? Future.error(const core.WalletError(kind: core.WalletErrorKind.io, message: 'disk')) : super.transactions(refresh: refresh);

  @override
  Future<core.SelfSentTx> splitOutputs({required int outputs, required BigInt minimumConfirmations, core.Approval? approval}) async {
    if (selfSendError case final error?) _refuse(error);
    return super.splitOutputs(outputs: outputs, minimumConfirmations: minimumConfirmations, approval: approval);
  }

  @override
  Future<core.SelfSentTx> consolidateOutputs({required BigInt minimumConfirmations, core.Approval? approval}) async {
    if (selfSendError case final error?) _refuse(error);
    return super.consolidateOutputs(minimumConfirmations: minimumConfirmations, approval: approval);
  }
}

void main() {
  group('deskOutput', () {
    test('status from LEPIC status and category', () {
      OutputStatus st(core.WalletOutputStatus s, core.OutputCategory? c) => deskOutput(_out('c', 1, status: s, category: c), minConf: 3).status;
      expect(st(core.WalletOutputStatus.unspent, core.OutputCategory.spendable), OutputStatus.unspent);
      expect(st(core.WalletOutputStatus.unspent, core.OutputCategory.awaitingConfirmation), OutputStatus.confirming);
      expect(st(core.WalletOutputStatus.unspent, core.OutputCategory.immature), OutputStatus.immature);
      expect(st(core.WalletOutputStatus.unspent, core.OutputCategory.locked), OutputStatus.locked);
      expect(st(core.WalletOutputStatus.locked, core.OutputCategory.locked), OutputStatus.locked);
      expect(st(core.WalletOutputStatus.unconfirmed, core.OutputCategory.awaitingConfirmation), OutputStatus.unconfirmed);
      expect(st(core.WalletOutputStatus.unconfirmed, null), OutputStatus.unconfirmed);
      expect(st(core.WalletOutputStatus.spent, null), OutputStatus.spent);
    });

    test('fields: height only on chain, lock height only for rewards', () {
      final o = deskOutput(_out('08ab', 5 * _epic, coinbase: true, category: core.OutputCategory.immature), minConf: 3);
      expect(o.commitment, '08ab');
      expect(o.value, 5 * _epic);
      expect(o.height, 2499990);
      expect(o.lockHeight, 2501430);
      expect(o.isCoinbase, true);
      expect(o.mmrIndex, 77);
      expect(o.confirmations, 20);
      expect(o.confirmationsNeeded, 3);
      expect(o.txId, 4);
      expect(o.spendable, false);
      final pending = deskOutput(_out('09', 1, status: core.WalletOutputStatus.unconfirmed, confirmations: 0), minConf: 3);
      expect(pending.height, isNull);
      expect(pending.lockHeight, isNull);
      expect(pending.mmrIndex, isNull);
    });

    test('the word each output shows', () {
      OutputWord w(core.WalletOutputStatus s, core.OutputCategory? c, {bool coinbase = false}) =>
          deskOutput(_out('c', 1, status: s, category: c, coinbase: coinbase), minConf: 3).word;
      expect(w(core.WalletOutputStatus.unspent, core.OutputCategory.spendable), OutputWord.spendable);
      expect(w(core.WalletOutputStatus.unspent, core.OutputCategory.awaitingConfirmation), OutputWord.confirming);
      expect(w(core.WalletOutputStatus.unconfirmed, core.OutputCategory.awaitingFinalization), OutputWord.finalizing);
      expect(w(core.WalletOutputStatus.unconfirmed, null, coinbase: true), OutputWord.mining);
      // Unconfirmed in any other category, a reward included, is confirming.
      expect(w(core.WalletOutputStatus.unconfirmed, core.OutputCategory.awaitingConfirmation), OutputWord.confirming);
      expect(w(core.WalletOutputStatus.unconfirmed, null), OutputWord.confirming);
      expect(w(core.WalletOutputStatus.unconfirmed, core.OutputCategory.awaitingConfirmation, coinbase: true), OutputWord.confirming);
      expect(w(core.WalletOutputStatus.unspent, core.OutputCategory.immature, coinbase: true), OutputWord.immature);
      expect(w(core.WalletOutputStatus.locked, core.OutputCategory.locked), OutputWord.locked);
      expect(w(core.WalletOutputStatus.spent, null), OutputWord.spent);
    });
  });

  group('LepicDeskWallet', () {
    late Directory support;
    late core.FakeWalletService service;
    late MemorySecretStore secrets;
    late LepicDeskWallet wallet;
    core.FakeWalletSession session() => service.session;

    setUp(() async {
      support = await Directory.systemTemp.createTemp('desk-outputs-test-');
      service = core.FakeWalletService(password: _password, session: _Session());
      secrets = MemorySecretStore();
      wallet = LepicDeskWallet(
        service: service,
        walletDir: (chain) async {
          final dir = Directory(WalletRegistry.firstWalletDir(support.path, chain));
          await dir.create(recursive: true);
          return dir.path;
        },
        secrets: secrets,
        filesDir: () async => support,
        nodePoll: const Duration(hours: 1),
      );
      await wallet.createWallet(name: 'Main', password: _password);
      expect(await wallet.unlock(_password), isTrue);
      session()
        ..summaryValue = core.WalletSummary(
          lastConfirmedHeight: BigInt.from(2500000),
          minimumConfirmations: BigInt.from(3),
          total: BigInt.from(100 * _epic),
          spendable: BigInt.from(100 * _epic),
          awaitingConfirmation: BigInt.zero,
          awaitingFinalization: BigInt.zero,
          immature: BigInt.zero,
          locked: BigInt.zero,
          validatedWithNode: true,
        )
        ..outputsValue = [_out('c1', 100 * _epic)];
    });

    tearDown(() async {
      await wallet.dispose();
      await support.delete(recursive: true);
    });

    test('outputs come from the wallet', () async {
      session().outputsValue = [_out('c1', 100 * _epic), _out('c2', _epic, status: core.WalletOutputStatus.spent, category: null)];
      final list = await wallet.outputs();
      expect([for (final o in list) (o.commitment, o.status)], [('c1', OutputStatus.unspent), ('c2', OutputStatus.spent)]);
    });

    test('the whole estimate, with the options given', () async {
      const options = SendOptions(changeOutputs: 4);
      final e = await wallet.estimateSend(_epic, options: options);
      expect(session().estimateOptions.last, options);
      expect(e.inputCount, 1);
      expect(e.locked, 100 * _epic);
      expect(e.changeOutputs, 4);
      expect(e.change, 100 * _epic - _epic - e.fee);
      // Without options: the wallet's default.
      await wallet.estimateSend(_epic);
      expect(session().estimateOptions.last, isNull);
    });

    test('SmartOutputs plans the split through the adapter', () async {
      final plan = await planSend(
        estimate: (o) => wallet.estimateSend(_epic, options: o),
        strategy: SelectionStrategy.smallest,
        smartOutputsOn: true,
        spendableOutputs: (await wallet.outputs()).where((o) => o.spendable).length,
        splitRefused: deskSplitRefused,
      );
      expect(plan.options.changeOutputs, 4);
      expect(plan.extraFee, 3 * session().changeOutputFee.toInt());
    });

    test('a split the coins cannot build is marked, and the plan falls back', () async {
      // Change of 3 base units after the split's fee: too small for 4 outputs.
      session().outputsValue = [_out('c1', _epic + session().fee.toInt() + 3 * session().changeOutputFee.toInt() + 3)];
      await expectLater(
        wallet.estimateSend(_epic, options: const SendOptions(changeOutputs: 4)),
        throwsA(isA<DeskError>().having((e) => e.unbuildable, 'unbuildable', isTrue)),
      );
      final plan = await planSend(
        estimate: (o) => wallet.estimateSend(_epic, options: o),
        strategy: SelectionStrategy.smallest,
        smartOutputsOn: true,
        spendableOutputs: 1,
        splitRefused: deskSplitRefused,
      );
      expect(plan.splits, isFalse);
      expect(plan.estimate.changeOutputs, 1);
    });

    test('the send carries its options', () async {
      const options = SendOptions(strategy: SelectionStrategy.all, changeOutputs: 3);
      final r = await wallet.send(SendRequest(method: TxMethod.epicbox, amount: 1000, to: '${'1' * 52}@epicbox.epiccash.com', options: options));
      expect(r, isA<SendDone>());
      await wallet.send(const SendRequest(method: TxMethod.file, amount: 1000));
      expect(session().sentOptions, [options, null]);
    });

    test('split and consolidate: estimate, run, and the balance reloads', () async {
      final e = await wallet.estimateSplit(4);
      expect(e.inputCount, 1);
      expect(e.changeOutputs, 3);
      var changed = 0;
      final sub = wallet.changes().listen((_) => changed++);
      final s = await wallet.splitOutputs(4);
      await Future<void>.delayed(Duration.zero);
      expect(s.outputCount, 4);
      expect(session().splits, [4]);
      expect(changed, greaterThan(0));
      final locked = await wallet.outputs();
      expect(locked.where((o) => o.status == OutputStatus.locked).length, 1);
      expect(locked.where((o) => o.status == OutputStatus.confirming || o.status == OutputStatus.unconfirmed).length, 4);
      await sub.cancel();

      session().outputsValue = [_out('a', _epic), _out('b', 2 * _epic)];
      final c = await wallet.estimateConsolidate();
      expect(c.inputCount, 2);
      final done = await wallet.consolidateOutputs();
      expect(done.outputCount, 1);
      expect(session().consolidations, 1);
      await expectLater(wallet.estimateSplit(11), throwsA(isA<DeskError>()));
    });

    group('a split or consolidation that may stand says so', () {
      final l = englishStrings;
      Future<void> ends(core.WalletError error, String words, {bool stands = true}) async {
        (session() as _Session).selfSendError = error;
        for (final run in [() => wallet.splitOutputs(4), wallet.consolidateOutputs]) {
          final e = await run().then<Object?>((_) => null, onError: (Object e) => e);
          expect(e, isA<DeskError>());
          expect(deskErrorText(e!, l), words);
          expect(leftWaiting(e), stands);
        }
      }

      test('the node went silent', () => ends(
        const core.WalletError(kind: core.WalletErrorKind.nodeUnreachable, message: 'x', mayBeStored: true),
        '${deskErrorText(const core.WalletError(kind: core.WalletErrorKind.nodeUnreachable, message: 'x'), l)}. ${l.deskSendNotConfirmed}',
      ));

      test('a lock ended it', () => ends(const core.WalletError(kind: core.WalletErrorKind.cancelled, message: 'closed'), l.deskErrInterruptedLock));

      test('refused before anything was stored: only why', () => ends(
        const core.WalletError(kind: core.WalletErrorKind.nodeUnreachable, message: 'x'),
        deskErrorText(const core.WalletError(kind: core.WalletErrorKind.nodeUnreachable, message: 'x'), l),
        stands: false,
      ));
    });

    group('a split the node did not take names its own payment only', () {
      final l = englishStrings;
      const refused = core.WalletError(kind: core.WalletErrorKind.notPosted, message: 'refused');
      core.TxEntry arrived(int id) => core.fakeTx(id: id, slateId: 'in-$id', status: core.TxStatus.awaitingConfirmation, amountCredited: BigInt.from(_epic));
      core.TxEntry own(int id, {core.TxKind kind = core.TxKind.sent, bool posting = false, bool taken = false}) => core.fakeTx(
        id: id,
        slateId: 'self-$id',
        kind: kind,
        transport: 'self',
        status: core.TxStatus.awaitingConfirmation,
        repostable: kind == core.TxKind.sent && !posting && !taken,
        posting: posting,
      );

      Future<DeskError> ends(core.WalletError error, List<core.TxEntry> rows, {bool listUnread = false}) async {
        (session() as _Session)
          ..selfSendError = error
          ..meanwhile = rows
          ..listUnread = listUnread
          .._failing = false;
        final e = await wallet.splitOutputs(4).then<Object?>((_) => null, onError: (Object e) => e);
        expect(e, isA<DeskError>());
        return e! as DeskError;
      }

      void unclear(DeskError e) {
        expect(e.notPostedTx, isNull);
        expect(deskErrorText(e, l), l.deskSendNotConfirmed);
        expect(leftWaiting(e), isTrue);
      }

      test('a payment arrived first: the split is named', () async {
        final e = await ends(refused, [arrived(900), own(901), own(902, kind: core.TxKind.received)]);
        expect(e.notPostedTx, 901);
        expect(deskErrorText(e, l), l.deskErrNotPosted);
        expect(e.nodeUnreachable, isFalse);
      });

      test('the node gave no answer: the split is named and that is said', () async {
        final silent = core.fakeTx(
          id: 901,
          slateId: 'self-901',
          kind: core.TxKind.sent,
          transport: 'self',
          status: core.TxStatus.awaitingConfirmation,
          repostable: true,
          nodePost: (
            attempts: 1,
            last: core.NodePostResult.unreachable,
            answer: core.NodePostAnswer.unreachable,
            reason: null,
            lastAtUnix: 1790000000,
            accepted: false,
          ),
        );
        final e = await ends(refused, [silent]);
        expect((e.notPostedTx, e.nodeUnreachable), (901, true));
      });

      test('its row still reads as being posted: the split is named', () async {
        expect((await ends(refused, [arrived(900), own(901, posting: true)])).notPostedTx, 901);
      });

      test('a payment arrived and the split is not in the list: none is named', () async => unclear(await ends(refused, [arrived(900)])));

      test('two payments to itself: none is named', () async => unclear(await ends(refused, [own(900), own(901)])));

      test('the node has it by now: none is named', () async => unclear(await ends(refused, [own(901, taken: true)])));

      test('the list cannot be read: none is named', () async => unclear(await ends(refused, [own(901)], listUnread: true)));

      test('stopped before it was stored while a payment arrived: only why', () async {
        const silent = core.WalletError(kind: core.WalletErrorKind.nodeUnreachable, message: 'x');
        final e = await ends(silent, [arrived(900)]);
        expect(e.notPostedTx, isNull);
        expect(deskErrorText(e, l), deskErrorText(silent, l));
        expect(leftWaiting(e), isFalse);
      });

      test('a replaced block: it is kept and goes out later, and only that is said', () async {
        const reorged = core.WalletError(kind: core.WalletErrorKind.inputsReorged, message: 'x');
        for (final unread in [false, true]) {
          final e = await ends(reorged, [own(901)], listUnread: unread);
          expect(deskErrorText(e, l), l.errorInputsReorged);
          expect(leftWaiting(e), isTrue);
        }
      });

      const disk = core.WalletError(kind: core.WalletErrorKind.io, message: 'disk');

      test('a store error with the split in the list: it may stand', () async {
        for (final unread in [false, true]) {
          final e = await ends(disk, [arrived(900), own(901)], listUnread: unread);
          expect(deskErrorText(e, l), endsWith(l.deskSendNotConfirmed));
          expect(leftWaiting(e), isTrue);
        }
      });

      test('a store error with no split in the list: only why', () async {
        for (final rows in [<core.TxEntry>[], [arrived(900)], [own(901, kind: core.TxKind.received)]]) {
          final e = await ends(disk, rows);
          expect(deskErrorText(e, l), deskErrorText(disk, l));
          expect(leftWaiting(e), isFalse);
        }
      });

      test('its coins were spent elsewhere: the wallet ended it, whatever the list says', () async {
        for (final kind in [core.WalletErrorKind.inputsSpentElsewhere, core.WalletErrorKind.inputsSpentByOwnPayment]) {
          for (final unread in [false, true]) {
            final error = core.WalletError(kind: kind, message: 'x');
            final e = await ends(error, [own(901, taken: true)], listUnread: unread);
            expect(deskErrorText(e, l), deskErrorText(error, l));
            expect(leftWaiting(e), isFalse);
          }
        }
      });
    });

    test('Outputs choices: Smallest and SmartOutputs on unless saved', () async {
      expect(await wallet.outputPrefs(), const OutputPrefs());
      expect(const OutputPrefs().strategy, SelectionStrategy.smallest);
      expect(const OutputPrefs().smartOutputs, isTrue);
      final store = DeskStore(secrets);
      const all = OutputPrefs(strategy: SelectionStrategy.all, smartOutputs: false);
      // The first wallet keeps its choices under the plain key.
      await store.saveOutputPrefs(null, all);
      expect(await wallet.outputPrefs(), all);
    });

    test('Post payments: Quietly first on open, a saved way goes to the wallet and stays', () async {
      expect(session().postWay, PostWay.stem, reason: 'handed on open, absent means Quietly first');
      final before = session().postWayCalls.length;
      await wallet.saveOutputPrefs(const OutputPrefs(postWay: PostWay.fluff));
      expect(session().postWay, PostWay.fluff);
      expect(await wallet.outputPrefs(), const OutputPrefs(postWay: PostWay.fluff));
      await wallet.saveOutputPrefs(const OutputPrefs());
      expect(session().postWayCalls.skip(before), [PostWay.fluff, PostWay.stem]);
    });
  });

  group('DeskStore Outputs choices', () {
    test('per wallet, defaults on missing or damaged values', () async {
      final secrets = MemorySecretStore();
      final store = DeskStore(secrets);
      expect(await store.outputPrefs(null), const OutputPrefs());
      await store.saveOutputPrefs('w2', const OutputPrefs(strategy: SelectionStrategy.all));
      expect(await store.outputPrefs('w2'), const OutputPrefs(strategy: SelectionStrategy.all));
      expect(await store.outputPrefs(null), const OutputPrefs());
      await secrets.write(DeskStore.outputsKeyOf(null), '{"strategy":"biggest","smartOutputs":"yes"}');
      expect(await store.outputPrefs(null), const OutputPrefs());
      await secrets.write(DeskStore.outputsKeyOf(null), 'not json');
      expect(await store.outputPrefs(null), const OutputPrefs());
    });

    test('Post payments: absent or unknown is Quietly first; a saved way comes back', () async {
      final secrets = MemorySecretStore();
      final store = DeskStore(secrets);
      await secrets.write(DeskStore.outputsKeyOf(null), '{"strategy":"all","smartOutputs":false}');
      expect((await store.outputPrefs(null)).postWay, PostWay.stem, reason: 'saved before the setting existed');
      await store.saveOutputPrefs(null, const OutputPrefs(postWay: PostWay.fluff));
      expect((await store.outputPrefs(null)).postWay, PostWay.fluff);
      await secrets.write(DeskStore.outputsKeyOf(null), '{"postWay":"loud"}');
      expect((await store.outputPrefs(null)).postWay, PostWay.stem);
    });
  });

  group('mock', () {
    test('estimates, plans and splits like the wallet', () async {
      final m = MockDeskWallet(delay: Duration.zero);
      final e = await m.estimateSend(_epic);
      expect(e.inputCount, greaterThan(0));
      expect(e.locked, e.amount + e.fee + e.change);
      final all = await m.estimateSend(_epic, options: const SendOptions(strategy: SelectionStrategy.all));
      expect(all.inputCount, (await m.outputs()).where((o) => o.spendable).length);
      final split = await m.estimateSplit(4);
      expect(split.changeOutputs, 3);
      final spendable = (await m.outputs()).where((o) => o.spendable).length;
      expect((await m.splitOutputs(4)).outputCount, 4);
      final after = await m.outputs();
      expect(after.where((o) => o.spendable), isEmpty);
      expect(after.where((o) => o.status == OutputStatus.locked).length, spendable + 1);
      expect(after.where((o) => o.word == OutputWord.finalizing).length, 4 + (await MockDeskWallet(delay: Duration.zero).outputs()).where((o) => o.word == OutputWord.finalizing).length);
      // Nothing spendable until the split confirms.
      await expectLater(m.consolidateOutputs(), throwsA(isA<DeskError>()));
      expect(await m.outputPrefs(), const OutputPrefs());
    });
  });
}
