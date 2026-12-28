// SPDX-License-Identifier: Apache-2.0
// The wallet cannot read its payments again after one was finished or posted: the result says
// what the wallet answered, not what the older list said.
import 'dart:io';

import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/models.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart' as core;
import 'package:flutter_test/flutter_test.dart';

const _password = 'test-pass-1234';
const _slate = '00000000-0000-4000-8000-000000000009';
const _answer = '{"id":"$_slate","sta":"S2"}';

core.TxEntry _row({required core.TxStatus status, bool repostable = false, core.TxNodePost? nodePost}) => core.fakeTx(
  id: 9,
  slateId: _slate,
  kind: core.TxKind.sent,
  status: status,
  amountDebited: BigInt.from(250000000),
  repostable: repostable,
  nodePost: nodePost,
);

class _Session extends core.FakeWalletSession {
  /// The list cannot be read from the next finish or post on.
  bool breaks = true;
  bool _broken = false;

  /// What Post again meets; null when the node takes it.
  core.WalletError? refused;

  @override
  Future<List<core.TxEntry>> transactions({required bool refresh}) async {
    if (_broken) throw const core.WalletError(kind: core.WalletErrorKind.nodeUnreachable, message: 'x');
    return super.transactions(refresh: refresh);
  }

  @override
  Future<core.TxEntry> finalizeAndPost({required String slateJson}) async {
    _broken = breaks;
    final e = _row(status: core.TxStatus.awaitingConfirmation, repostable: true);
    transactionsValue = [e];
    return e;
  }

  @override
  Future<core.HttpSent> sendHttp({
    required BigInt amount,
    required BigInt minimumConfirmations,
    required String url,
    required bool allowPlainHttp,
    String? message,
    core.SendOptions? options,
  }) async {
    transactionsValue = [_row(status: core.TxStatus.awaitingConfirmation, repostable: true)];
    return const core.HttpSent(txId: 9, slateId: _slate, posted: false);
  }

  @override
  Future<void> repostTransaction({required String key}) async {
    _broken = breaks;
    if (refused case final e?) throw e;
    transactionsValue = [_row(status: core.TxStatus.awaitingConfirmation)];
  }
}

void main() {
  late Directory dir;
  late LepicDeskWallet w;
  late _Session session;

  Future<void> open(List<core.TxEntry> rows, {required bool breaks}) async {
    session = _Session()
      ..transactionsValue = rows
      ..breaks = breaks;
    final service = core.FakeWalletService(password: _password, session: session)
      ..existingWallets.add('${dir.path}/wallets/mainnet')
      ..slateInfos[_answer] = core.SlateInfo(slateId: _slate, amount: BigInt.from(250000000), fee: BigInt.zero, stage: core.SlateStage.response);
    w = LepicDeskWallet(
      service: service,
      walletDir: (chain) async => WalletRegistry.firstWalletDir(dir.path, chain),
      secrets: MemorySecretStore(),
      filesDir: () async => dir,
      nodePoll: const Duration(hours: 1),
    );
    expect(await w.unlock(_password), isTrue);
    await w.relist();
  }

  setUp(() => dir = Directory.systemTemp.createTempSync('rows-unread-'));

  tearDown(() async {
    await w.dispose();
    dir.deleteSync(recursive: true);
  });

  for (final breaks in [false, true]) {
    final when = breaks ? 'the list not read again' : 'the list read again';

    test('a finished payment the node did not take is not posted, $when', () async {
      await open([_row(status: core.TxStatus.awaitingRecipient)], breaks: breaks);
      final tx = await w.finalizeText(_answer);
      expect(tx.id, 9);
      expect(tx.notPosted, isTrue);
    });
  }

  test('a direct send the node did not take is posted by one press', () async {
    await open([], breaks: false);
    final r = await w.send(const SendRequest(method: TxMethod.http, amount: 250000000, to: 'https://wallet.example.org'));
    expect((r as SendFailed).inActivity, isTrue);
    await w.repostTx(9);
    final tx = (await w.transactions()).firstWhere((t) => t.id == 9);
    expect(tx.notPosted, isFalse);
    expect(tx.onNetwork, isTrue);
  });

  test("Post again names this try's error, not the node's answer to an older one", () async {
    await open([
      _row(
        status: core.TxStatus.awaitingConfirmation,
        repostable: true,
        nodePost: (attempts: 1, last: core.NodePostResult.refused, answer: core.NodePostAnswer.overCapacity, reason: null, lastAtUnix: 1764000000, accepted: false),
      ),
    ], breaks: true);
    session.refused = const core.WalletError(kind: core.WalletErrorKind.nodeUnreachable, message: 'x');
    await expectLater(w.repostTx(9), throwsA(isA<DeskError>().having((e) => e.text(englishStrings), 'text', englishStrings.deskErrNodeNotAnswering)));
  });
}
