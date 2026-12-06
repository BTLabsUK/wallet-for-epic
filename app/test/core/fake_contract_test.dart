// SPDX-License-Identifier: Apache-2.0
// The fakes against the real core: one scripted sequence of calls (scan, cancel, post again,
// recover) runs on the real LEPIC core with its mock node (test/support/core_chain.dart) and on
// each fake (FakeWalletSession for the phone, MockDeskWallet for the desktop), and each call
// must end the same way on both: the same outcome, or the same kind of refusal. The rules the
// fakes check live in lib/src/core_rules.dart. Only calls the stored state decides are
// scripted; nothing here asks the fakes to model the chain or the node.
import 'dart:io';

import 'package:epic_wallet/src/desktop/data/api.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/models.dart' as desk;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/core_chain.dart';

/// How a phone call ended: its outcome, or the kind of the core's refusal.
Future<String> _phoneEnd(Future<Object?> Function() call) async {
  try {
    final r = await call();
    return r is Enum ? 'ok ${r.name}' : 'ok';
  } on WalletError catch (e) {
    return 'refused ${e.kind.name}';
  }
}

/// How a desktop call ended: its outcome, or which refusal the screen shows.
Future<String> _deskEnd(Future<Object?> Function() call) async {
  try {
    final r = await call();
    return r is Enum ? 'ok ${r.name}' : 'ok';
  } on desk.DeskError catch (e) {
    return e.cancelRefused ? 'refused, Cancel refused' : e.nodeUnreachable ? 'refused, node not answering' : 'refused';
  }
}

/// The payments the script names, by role: a confirmed receive and an unanswered send.
typedef _Roles = ({TxEntry receive, TxEntry open});

/// The phone script on [session]; one line per call.
Future<List<String>> _phoneScript(WalletSession session, _Roles r) async => [
  'scan from 0 deleting unconfirmed: ${await _phoneEnd(() => session.scan(startHeight: BigInt.zero, deleteUnconfirmed: true).drain<void>())}',
  'cancel an unknown id: ${await _phoneEnd(() => session.cancelTransaction(txId: 9999))}',
  'post again an unknown key: ${await _phoneEnd(() => session.repostTransaction(key: 'l:9999'))}',
  'recover an unknown key: ${await _phoneEnd(() => session.recoverTransaction(key: 'l:9999'))}',
  'post again a receive: ${await _phoneEnd(() => session.repostTransaction(key: r.receive.key))}',
  'post again an unanswered send: ${await _phoneEnd(() => session.repostTransaction(key: r.open.key))}',
  'recover an unanswered send: ${await _phoneEnd(() => session.recoverTransaction(key: r.open.key))}',
  'recover a receive: ${await _phoneEnd(() => session.recoverTransaction(key: r.receive.key))}',
  'cancel a confirmed receive: ${await _phoneEnd(() => session.cancelTransaction(txId: r.receive.id!))}',
  'cancel the unanswered send: ${await _phoneEnd(() => session.cancelTransaction(txId: r.open.id!))}',
  'cancel it again: ${await _phoneEnd(() => session.cancelTransaction(txId: r.open.id!))}',
  'post again the cancelled send: ${await _phoneEnd(() => session.repostTransaction(key: r.open.key))}',
  'recover the cancelled send: ${await _phoneEnd(() => session.recoverTransaction(key: r.open.key))}',
];

/// The desktop script on [wallet]; one line per call.
Future<List<String>> _deskScript(DeskWalletApi wallet, ({int receive, int open}) r) async => [
  'Recheck balance from 0 deleting unconfirmed: ${await _deskEnd(() => wallet.rescan(deleteUnconfirmed: true, startHeight: BigInt.zero).drain<void>())}',
  'Cancel an unknown id: ${await _deskEnd(() => wallet.cancelTx(9999))}',
  'Post again an unknown id: ${await _deskEnd(() => wallet.repostTx(9999))}',
  'Recover coins on an unknown id: ${await _deskEnd(() => wallet.recoverTx(9999))}',
  'Post again a receive: ${await _deskEnd(() => wallet.repostTx(r.receive))}',
  'Post again an unanswered send: ${await _deskEnd(() => wallet.repostTx(r.open))}',
  'Recover coins on an unanswered send: ${await _deskEnd(() => wallet.recoverTx(r.open))}',
  'Recover coins on a receive: ${await _deskEnd(() => wallet.recoverTx(r.receive))}',
  'Cancel a confirmed receive: ${await _deskEnd(() => wallet.cancelTx(r.receive))}',
  'Cancel the unanswered send: ${await _deskEnd(() => wallet.cancelTx(r.open))}',
  'Cancel it again: ${await _deskEnd(() => wallet.cancelTx(r.open))}',
  'Post again the cancelled send: ${await _deskEnd(() => wallet.repostTx(r.open))}',
  'Recover coins on the cancelled send: ${await _deskEnd(() => wallet.recoverTx(r.open))}',
];

/// The lines where [fake] ended a call otherwise than [core].
List<String> _differences(List<String> core, List<String> fake) => [
  for (var i = 0; i < core.length; i++)
    if (core[i] != fake[i]) 'core "${core[i]}", fake "${fake[i]}"',
];

void main() => coreTests(() {
  late CoreChain c;

  setUpAll(loadCore);
  setUp(() => c = CoreChain.start());
  tearDown(() => c.dispose());

  test('FakeWalletSession ends each call of the script as the core does', () async {
    final phone = await c.phone();
    final peer = await c.peer();
    final slate = await c.send(phone, peer, finalize: false);
    final rows = await phone.session.transactions(refresh: false);
    final roles = (receive: rows.singleWhere((t) => t.status == TxStatus.confirmed), open: await phone.tx(slate));
    // The fake starts from the very rows the core stored.
    final fake = FakeWalletSession(transactions: [...rows]);
    final core = await _phoneScript(phone.session, roles);
    final faked = await _phoneScript(fake, roles);
    expect(_differences(core, faked), isEmpty, reason: core.join('\n'));
  });

  test('MockDeskWallet ends each call of the script as the core does', () async {
    final d = await c.desk();
    final peer = await c.peer();
    final slate = await c.deskSend(d, peer, finalize: false);
    final rows = await d.wallet.transactions();
    final roles = (receive: rows.firstWhere((t) => t.direction == desk.TxDirection.received && t.state == desk.TxState.confirmed).id, open: (await d.tx(slate)).id);
    final mock = MockDeskWallet(delay: Duration.zero);
    final mockRows = await mock.transactions();
    final mockRoles = (
      receive: mockRows.firstWhere((t) => t.direction == desk.TxDirection.received && t.state == desk.TxState.confirmed).id,
      open: mockRows.firstWhere((t) => t.direction == desk.TxDirection.sent && t.state == desk.TxState.waitingRecipient).id,
    );
    final core = await _deskScript(d.wallet, roles);
    final faked = await _deskScript(mock, mockRoles);
    expect(_differences(core, faked), isEmpty, reason: core.join('\n'));
  });

  test('FakeWalletSession cancels a posted send and an unfinalized receive as the core does', () async {
    final phone = await c.phone();
    final peer = await c.peer();
    final posted = await phone.tx(await c.send(phone, peer));
    final sender = await c.raw(funded: 10, name: 'sender');
    final s1 = await sender.createSendSlate(amount: epic, minimumConfirmations: BigInt.one);
    await phone.session.receiveSlate(slateJson: s1.json);
    final receive = await phone.tx(s1.slateId);
    // The node's stem pool holds the posted send, as the mock node does after a post.
    final fake = FakeWalletSession(transactions: [...await phone.session.transactions(refresh: false)])..poolHolds = true;
    Future<List<String>> script(WalletSession s) async => [
      'cancel a posted send: ${await _phoneEnd(() => s.cancelTransaction(txId: posted.id!))}',
      'cancel an unfinalized receive: ${await _phoneEnd(() => s.cancelTransaction(txId: receive.id!))}',
      'cancel it again: ${await _phoneEnd(() => s.cancelTransaction(txId: receive.id!))}',
    ];
    final core = await script(phone.session);
    expect(core, ['cancel a posted send: refused inPool', 'cancel an unfinalized receive: ok cancelled', 'cancel it again: ok alreadyCancelled']);
    expect(_differences(core, await script(fake)), isEmpty, reason: core.join('\n'));
  });

  // A posted send the pool no longer holds: the core refuses it whatever the row's flag says
  // (left_the_wallet, cancel.rs); the fake's row carries no needsSpendBack.
  test('FakeWalletSession refuses a posted send the pool dropped as the core does: needsSpendBack', () async {
    final phone = await c.phone();
    final peer = await c.peer();
    final posted = await phone.tx(await c.send(phone, peer));
    await c.passStemWindow(phone.core);
    final now = await phone.tx(posted.slateId!);
    expect(now.status, TxStatus.awaitingConfirmation);
    final fake = FakeWalletSession(transactions: [fakeTx(id: now.id, slateId: now.slateId, kind: TxKind.sent, status: TxStatus.awaitingConfirmation)]);
    Future<List<String>> script(WalletSession s) async => ['cancel: ${await _phoneEnd(() => s.cancelTransaction(txId: now.id!))}'];
    final core = await script(phone.session);
    expect(core, ['cancel: refused needsSpendBack']);
    expect(_differences(core, await script(fake)), isEmpty, reason: core.join('\n'));
  });

  test('MockDeskWallet cancels a posted send and an unfinalized receive as the core does', () async {
    final d = await c.desk();
    final peer = await c.peer();
    final posted = await d.tx(await c.deskSend(d, peer));
    final sender = await c.raw(funded: 10, name: 'sender');
    final s1 = await sender.createSendSlate(amount: epic, minimumConfirmations: BigInt.one);
    final file = '${d.files}/in-${s1.slateId}.slatepack.json';
    await File(file).writeAsString(s1.json);
    final receive = (await d.wallet.receiveFile(file)).tx;
    // The mock holds the very rows the core's adapter returned.
    final mock = MockDeskWallet(delay: Duration.zero)
      ..addTx(posted)
      ..addTx(receive);
    Future<List<String>> script(DeskWalletApi w) async => [
      'Cancel a posted send: ${await _deskEnd(() => w.cancelTx(posted.id))}',
      'Cancel an unfinalized receive: ${await _deskEnd(() => w.cancelTx(receive.id))}',
      'Cancel it again: ${await _deskEnd(() => w.cancelTx(receive.id))}',
    ];
    final core = await script(d.wallet);
    expect(core, ['Cancel a posted send: refused, Cancel refused', 'Cancel an unfinalized receive: ok cancelled', 'Cancel it again: ok alreadyCancelled']);
    expect(_differences(core, await script(mock)), isEmpty, reason: core.join('\n'));
  });
});
