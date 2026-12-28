// SPDX-License-Identifier: Apache-2.0
// The payment progress model: steps for a send, a receive and a request; the network step; the
// steps going back; no steps where a status line says it all.
import 'package:epic_wallet/src/advanced.dart' show NetworkMode;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network_gate.dart';
import 'package:epic_wallet/src/ui/common.dart' show txStatusLabel, txTimeline;
import 'package:epic_wallet/src/ui/kit/kit_steps.dart';
import 'package:epic_wallet/src/ui/payment_progress.dart';
import 'package:epic_wallet/src/ui/payment_steps.dart' show paymentStepWord;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:epic_wallet/src/watch_mode.dart' show BlockWait;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

final _l = englishStrings;
final _now = DateTime(2026, 11, 3, 12);
int _at(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;
final _tip = BigInt.from(2500000);

List<String> _labels(PaymentProgress p) => [for (final s in p.steps) s.title];
List<KitStepState> _states(PaymentProgress p) => [for (final s in p.steps) s.state];

PaymentProgress? _go(TxEntry tx, {String? who = 'Tom', BlockWait wait = BlockWait.none, bool kill = false}) =>
    paymentProgress(_l, tx, _tip, now: _now, who: who, target: 3, wait: wait, killSwitch: kill);

TxNodePost _post(NodePostResult last, NodePostAnswer answer) =>
    (attempts: 1, last: last, answer: answer, reason: null, lastAtUnix: 1790000600, accepted: false);

TxEntry _sent(TxStatus status, {BigInt? height, String transport = 'epicbox', bool repostable = false, bool undelivered = false, int? finalized, int? blockTime, Epic1Via? epic1Via, String? pairingId, TxDelivery? delivery, TxNodePost? nodePost, BigInt? debited}) =>
    fakeTx(
      slateId: 'a',
      amountDebited: debited,
      kind: TxKind.sent,
      status: status,
      transport: transport,
      blockHeight: height,
      repostable: repostable,
      undelivered: undelivered,
      createdAtUnix: _at(_now.subtract(const Duration(hours: 2))),
      finalizedAtUnix: finalized,
      blockTimeUnix: blockTime,
      epic1Via: epic1Via,
      pairingId: pairingId,
      delivery: delivery,
      nodePost: nodePost,
    );

TxEntry _received(TxStatus status, {BigInt? height, int? reported}) => fakeTx(
  slateId: 'b',
  kind: TxKind.received,
  status: status,
  transport: 'epicbox',
  blockHeight: height,
  senderReportedPostedAtUnix: reported,
  createdAtUnix: _at(_now.subtract(const Duration(hours: 2))),
);

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  group('sending', () {
    test('waits for the other wallet, with the reason by transport', () {
      final p = _go(_sent(TxStatus.awaitingRecipient, debited: BigInt.from(1250800000)))!;
      // The network step only shows once the payment is there (the frame's three steps).
      expect(_labels(p), ['Sent', 'Waiting for Tom’s wallet to answer', 'Confirmed']);
      expect(_states(p), [KitStepState.done, KitStepState.now, KitStepState.later]);
      expect(p.current, 1);
      expect(p.network, isFalse);
      expect(p.reason, 'Tom’s wallet answers when it is next opened. 12.508\u00a0EPIC is set aside until then.');
      expect(p.steps[1].detail, p.reason);
      expect(p.steps[0].detail, isNotNull, reason: 'a done step shows its time');
      expect(_go(_sent(TxStatus.awaitingRecipient, transport: 'file'), who: null)!.reason, 'It continues when the response file comes back.');
      // A paid epic1 link waits on a server: no response file, whatever its transport is called.
      expect(
        _go(_sent(TxStatus.awaitingRecipient, transport: 'file', epic1Via: Epic1Via.link), who: null)!.reason,
        'The recipient’s wallet answers when it is next opened.',
      );
      // Through a paired contact's mailbox: LEPIC keeps it with no address.
      expect(
        _go(_sent(TxStatus.awaitingRecipient, transport: 'epicbox', pairingId: 'p', delivery: TxDelivery.sent), who: 'Tom')!.reason,
        'Tom’s wallet answers when it is next opened.',
      );
    });

    test('stays at the first step while no server confirmed it', () {
      final p = _go(_sent(TxStatus.awaitingRecipient, transport: 'epicbox', pairingId: 'p', delivery: TxDelivery.uncertain), who: 'Tom')!;
      expect((p.current, p.reason), (0, 'Delivery not confirmed'));
    });

    test('goes back to the first step when it was not delivered', () {
      final p = _go(_sent(TxStatus.awaitingRecipient, undelivered: true))!;
      expect(p.current, 0);
      expect(p.reason, isNotEmpty);
    });

    test('is in the network, with the animated mark, until a block holds it', () {
      final p = _go(_sent(TxStatus.awaitingConfirmation))!;
      expect(p.current, 2);
      expect(p.network, isTrue);
      expect(p.reason, 'On the network. A block will include it soon.');
      expect(_go(_sent(TxStatus.awaitingConfirmation), wait: BlockWait.noNewBlock)!.reason, startsWith('No new block yet'));
      expect(_go(_sent(TxStatus.awaitingConfirmation), wait: BlockWait.notInBlock)!.reason, startsWith('On the network, but no block'));
    });

    test('Kill switch, the last post unanswered: not known, never "not posted"', () {
      NetGate.set(NetworkMode.killSwitch);
      addTearDown(() => NetGate.set(null));
      final p = _go(_sent(TxStatus.awaitingConfirmation, repostable: true, nodePost: _post(NodePostResult.unreachable, NodePostAnswer.unreachable)), kill: true)!;
      expect(_labels(p)[2], _l.txStatusNodeSilent);
      expect(p.reason, _l.txDetailsNodeSilentOffline);
      expect(p.network, isFalse);
    });

    // The requester is paid: they have nothing to pay again.
    for (final (kill, text) in [(false, 'Checking the network.'), (true, 'Checked once you are online.')]) {
      test('a request this wallet posts, no answer from the node${kill ? ', Kill switch' : ''}: nothing said of paying again', () {
        if (kill) NetGate.set(NetworkMode.killSwitch);
        addTearDown(() => NetGate.set(null));
        final silent = _post(NodePostResult.unreachable, NodePostAnswer.unreachable);
        TxEntry paid({bool posting = false, required TxNodePost post}) => fakeTx(slateId: 'c', kind: TxKind.received, flow: TxFlow.invoice, status: TxStatus.awaitingConfirmation, repostable: !posting, posting: posting, nodePost: post);
        expect(_go(paid(post: silent), kill: kill)!.reason, text);
        expect(_go(paid(posting: true, post: uncheckedPost), kill: kill)!.reason, text);
      });
    }

    test('a post never recorded is checked first, with no claim', () {
      final p = _go(fakeTx(slateId: 'a', kind: TxKind.sent, status: TxStatus.awaitingConfirmation, transport: 'epicbox', posting: true, nodePost: uncheckedPost))!;
      expect(_labels(p)[2], _l.workChecking);
      expect(p.reason, _l.txDetailsNodeSilent);
      expect(p.network, isFalse);
    });

    test('goes back to the network step, still, when it is not posted', () {
      final p = _go(_sent(TxStatus.awaitingConfirmation, repostable: true))!;
      expect(p.current, 2);
      expect(p.network, isFalse);
      expect(p.reason, 'Not posted yet. Post it again.');
      expect(_labels(p)[2], _l.txStatusNotPosted, reason: 'the step claims no network the node did not confirm');
      final held = _go(_sent(TxStatus.awaitingConfirmation, repostable: true), kill: true)!;
      expect(held.network, isFalse);
      expect(held.reason, startsWith('Finished but not posted'));
    });

    // Kill switch holds what is not posted yet; it takes nothing back from the network.
    for (final (name, tx) in [
      ('send', _sent(TxStatus.awaitingConfirmation)),
      ('request', fakeTx(slateId: 'c', kind: TxKind.received, flow: TxFlow.invoice, status: TxStatus.awaitingConfirmation)),
    ]) {
      test('a $name the node took stays in the network under Kill switch', () {
        final p = _go(tx, kill: true)!;
        expect(p.current, 2);
        expect(_labels(p)[2], isNot(_l.txStatusNotPosted));
        expect(p.network, isTrue);
        expect(p.reason, _l.phoneProgInNetwork);
      });
    }

    test('a node with a full pool did not take the payment: not on the network, Post it again', () {
      const full = (attempts: 1, last: NodePostResult.refused, answer: NodePostAnswer.overCapacity, reason: null, lastAtUnix: 1790000600, accepted: false);
      final tx = _sent(TxStatus.awaitingConfirmation, repostable: true, nodePost: full);
      final p = _go(tx)!;
      expect(p.current, 2);
      expect(p.network, isFalse);
      expect(_labels(p)[2], _l.txStatusNotPosted);
      expect(p.reason, _l.phoneProgNotPosted);
      expect(txStatusLabel(_l, tx, _tip, target: 3), _l.txStatusNotPosted);
      expect(_labels(_go(tx, kill: true)!)[2], _l.txStatusNotPosted, reason: 'Kill switch holds every post');
    });

    for (final (name, node, title, text) in [
      ('refused it', _post(NodePostResult.refused, NodePostAnswer.refused), _l.txStatusNotPosted, _l.phoneProgNotPosted),
      ('gave no answer', _post(NodePostResult.unreachable, NodePostAnswer.unreachable), _l.txStatusNodeSilent, _l.txDetailsNodeSilent),
      ('was never asked', null, _l.txStatusNotPosted, _l.phoneProgNotPosted),
    ]) {
      test('a node that $name: the step, the status and the explanation say that much', () {
        final tx = _sent(TxStatus.awaitingConfirmation, repostable: true, nodePost: node);
        final p = _go(tx)!;
        expect(p.current, 2);
        expect(p.network, isFalse);
        expect(_labels(p)[2], title);
        expect(p.reason, text);
        expect(txStatusLabel(_l, tx, _tip, target: 3), title);
        expect(notPostedTitle(_l, node), title);
        expect(notPostedText(_l, node, pays: true), switch (node?.last) {
          NodePostResult.refused => _l.txDetailsNodeMissing,
          NodePostResult.unreachable => _l.txDetailsNodeSilent,
          _ => _l.phoneProgNotPosted,
        }, reason: 'only a refusal says the node did not take it');
      });
    }

    // The next look at the node finds no payment after a post without an answer: the node was
    // never seen to take it (LEPIC gives one answer, Dropped, for both).
    for (final accepted in [false, true]) {
      test('a node without the payment, ${accepted ? 'which had taken it' : 'which never said it took it'}: the words say which', () {
        final node = (attempts: 1, last: NodePostResult.dropped, answer: NodePostAnswer.dropped, reason: null, lastAtUnix: 1790000600, accepted: accepted);
        final reason = _go(_sent(TxStatus.awaitingConfirmation, repostable: true, nodePost: node))!.reason!;
        expect(reason, notPostedText(_l, node, pays: true));
        expect(reason, 'This payment is not on the network. Post it again; it cannot go through twice.');
      });
    }

    test('counts blocks once one holds it', () {
      final p = _go(_sent(TxStatus.confirmed, height: _tip))!;
      expect(p.current, 3);
      expect(p.reason, _l.payConfirmingOf(1, 3));
      expect(p.network, isFalse);
      expect(_states(p), [KitStepState.done, KitStepState.done, KitStepState.done, KitStepState.now]);
    });

    test('is done at the target, with the times it knows', () {
      final p = _go(_sent(TxStatus.confirmed, height: _tip - BigInt.from(5), finalized: _at(_now.subtract(const Duration(hours: 1))), blockTime: _at(_now.subtract(const Duration(minutes: 30)))))!;
      expect(p.completed, isTrue);
      expect(p.reason, isNull);
      expect(_states(p), everyElement(KitStepState.done));
      expect(p.steps[2].detail, isNotNull);
      expect(p.steps[3].detail, isNotNull);
    });
  });

  group('receiving', () {
    test('arrives, then the sender finishes', () {
      final p = _go(_received(TxStatus.awaitingConfirmation), who: 'Anna')!;
      expect(_labels(p), ['Arriving', _l.payConfirmingOf(0, 3), 'Ready to spend']);
      expect(p.current, 0);
      expect(p.reason, 'Waiting for Anna to finish the payment');
    });

    test('the sender saying it posted moves no step: the chain does', () {
      final p = _go(_received(TxStatus.awaitingConfirmation, reported: _at(_now.subtract(const Duration(minutes: 5)))), who: 'Anna')!;
      expect(_labels(p), ['Arriving', _l.payConfirmingOf(0, 3), 'Ready to spend']);
      expect(p.current, 0);
      expect(p.network, isFalse);
      expect(p.reason, 'Anna says it is on the network');
    });

    test('counts blocks and completes', () {
      final counting = _go(_received(TxStatus.confirmed, height: _tip - BigInt.one))!;
      expect(counting.steps[counting.current].title, _l.payConfirmingOf(2, 3));
      expect(counting.reason, 'It finishes by itself. You can leave this screen.');
      final done = _go(_received(TxStatus.confirmed, height: _tip - BigInt.from(9)))!;
      expect(done.completed, isTrue);
      expect(_labels(done).last, 'Ready to spend');
      expect(_states(done), everyElement(KitStepState.done));
    });
  });

  group('invoice payments', () {
    // A paid invoice's answer is already sent: the wallet waits for the requester to post it.
    test('wait for the requester to post, not for an answer', () {
      TxEntry paid() => fakeTx(
        slateId: 'i',
        kind: TxKind.sent,
        status: TxStatus.awaitingRecipient,
        transport: 'file',
        flow: TxFlow.invoice,
        amountDebited: BigInt.from(300800000),
        createdAtUnix: _at(_now.subtract(const Duration(minutes: 5))),
      );
      final unnamed = _go(paid(), who: null)!;
      expect(_labels(unnamed), ['Sent', 'Waiting for the requester to post the payment', 'Confirmed']);
      expect(unnamed.current, 1);
      expect(unnamed.reason, _l.phoneProgSetAside('3.008\u00a0EPIC'));
      expect(_labels(_go(paid(), who: 'Tom')!)[1], 'Waiting for Tom to post the payment');
    });

    // The requester's mailbox does not have the payment: nothing is sent, and the requester has nothing to post.
    test('are not sent, and wait for no one, while the mailbox does not have them', () {
      TxEntry paid(TxDelivery? delivery, {bool issuerPosted = false}) => fakeTx(
        slateId: 'i',
        kind: TxKind.sent,
        status: TxStatus.awaitingRecipient,
        transport: 'epicbox',
        flow: TxFlow.invoice,
        delivery: delivery,
        issuerPosted: issuerPosted,
        createdAtUnix: _at(_now.subtract(const Duration(minutes: 5))),
      );
      for (final (delivery, word) in [
        (TxDelivery.sending, 'Sending…'),
        (TxDelivery.waiting, 'Not delivered yet'),
        (TxDelivery.uncertain, 'Delivery not confirmed'),
        (TxDelivery.failed, 'Not delivered'),
      ]) {
        final tx = paid(delivery);
        expect(paymentStepWord(_l, tx, _tip, now: _now, who: 'Tom'), word);
        expect(txStatusLabel(_l, tx, _tip, now: _now), word);
        expect(txStatusLabel(_l, tx, _tip, now: _now, pairedWith: 'Tom'), word);
        final p = _go(tx)!;
        expect((p.current, p.reason), (0, word));
        // The step is the status, with no "Sent" above it.
        expect((_labels(p).first, p.steps.first.detail), (word, null));
      }
      for (final delivery in [TxDelivery.sent, null]) {
        expect(paymentStepWord(_l, paid(delivery), _tip, now: _now, who: 'Tom'), 'Waiting for Tom');
        expect(_go(paid(delivery))!.current, 1);
      }
      // The requester says it posted the payment, so it has it.
      expect(txStatusLabel(_l, paid(TxDelivery.waiting, issuerPosted: true), _tip, now: _now), _l.txStatusRequesterPosted);
      expect(_go(paid(TxDelivery.waiting, issuerPosted: true))!.current, 1);
    });
  });

  group('requests', () {
    test('wait for the payer, then for the chain', () {
      TxEntry request(TxStatus s, {BigInt? height}) =>
          fakeTx(slateId: 'c', kind: TxKind.received, flow: TxFlow.invoice, status: s, blockHeight: height, createdAtUnix: _at(_now.subtract(const Duration(hours: 1))));
      final waiting = _go(request(TxStatus.awaitingConfirmation), who: 'Tom');
      expect(waiting, isNotNull);
      expect(_labels(waiting!), ['Requested', 'Paid', 'In the network, waiting for a block', 'Confirmed']);
    });

    // The payer's answer is here and finished, but no node is known to have the payment.
    test('are not paid while the payment is not posted', () {
      TxEntry request({bool repostable = false, bool posting = false}) =>
          fakeTx(slateId: 'c', kind: TxKind.received, flow: TxFlow.invoice, status: TxStatus.awaitingConfirmation, repostable: repostable, posting: posting, createdAtUnix: _at(_now.subtract(const Duration(hours: 1))));
      for (final (name, tx, kill, step) in [
        ('refused', request(repostable: true), false, 'Not on the network'),
        ('Kill switch', request(repostable: true), true, 'Not on the network'),
        ('posting', request(posting: true), false, 'Posting the payment'),
      ]) {
        final p = _go(tx, kill: kill)!;
        expect(_labels(p), ['Requested', 'Answer received', step, 'Confirmed'], reason: name);
        expect(_states(p)[2], KitStepState.now, reason: name);
        expect(p.network, isFalse, reason: name);
        final steps = txTimeline(_l, tx, _tip, target: 3, now: _now)!;
        expect([for (final s in steps) s.label], isNot(contains('Paid')), reason: name);
        expect(steps[2].label, isNot(contains('onfirming')), reason: name);
      }
    });
  });

  // Its current step read "Posted to the network" under the status "Not on the network".
  test('the timeline names its Posted step by where the payment is', () {
    TxEntry send({bool repostable = false, bool posting = false}) =>
        fakeTx(slateId: 'a', kind: TxKind.sent, status: TxStatus.awaitingConfirmation, repostable: repostable, posting: posting, createdAtUnix: _at(_now));
    String step(TxEntry tx) => txTimeline(_l, tx, _tip, target: 3, now: _now)![2].label;
    expect(step(send(repostable: true)), _l.txStatusNotPosted);
    expect(step(send(posting: true)), _l.postFinishedPosting);
    expect(step(send()), isNot(_l.txStatusNotPosted));
  });

  test('a send still posting is not in the network yet', () {
    final p = _go(fakeTx(slateId: 'a', kind: TxKind.sent, status: TxStatus.awaitingConfirmation, posting: true, createdAtUnix: _at(_now)))!;
    expect(p.steps[2].title, 'Posting the payment');
    expect(p.network, isFalse);
  });

  group('no steps', () {
    test('for a cancelled payment, another wallet, a reward and a restored row', () {
      expect(_go(_sent(TxStatus.cancelled)), isNull);
      expect(_go(fakeTx(slateId: 'd', kind: TxKind.sent, status: TxStatus.confirmed, origin: TxOrigin.otherWallet)), isNull);
      expect(_go(fakeTx(slateId: 'e', kind: TxKind.coinbase, status: TxStatus.confirmed)), isNull);
      expect(_go(fakeTx(slateId: 'f', kind: TxKind.received, status: TxStatus.confirmed, source: TxSource.restored)), isNull);
    });

    test('an answer that did not reach the sender: Not delivered, until the payment moves on', () {
      TxEntry answered({TxDelivery? delivery = TxDelivery.failed, int? reported}) => fakeTx(
        slateId: 'b',
        kind: TxKind.received,
        status: TxStatus.awaitingConfirmation,
        transport: 'epicbox',
        delivery: delivery,
        senderReportedPostedAtUnix: reported,
        createdAtUnix: _at(_now),
      );
      expect(txStatusLabel(_l, answered(), _tip, now: _now), _l.txStatusNotDelivered);
      expect(_go(answered())!.reason, _l.txDetailsAnswerNotDelivered);
      expect(txStatusLabel(_l, answered(delivery: TxDelivery.sent), _tip, now: _now), isNot(_l.txStatusNotDelivered));
      expect(txStatusLabel(_l, answered(reported: _at(_now)), _tip, now: _now), isNot(_l.txStatusNotDelivered));
    });

    test('a paid invoice: its delivery is said before Stalled, and the requester\'s post after it', () {
      TxEntry paid({TxDelivery? delivery, bool posted = false}) => fakeTx(
        slateId: 'i',
        kind: TxKind.sent,
        status: TxStatus.awaitingRecipient,
        transport: 'epicbox',
        flow: TxFlow.invoice,
        counterparty: 'esTom@epicbox.epiccash.com',
        delivery: delivery,
        issuerPosted: posted,
        createdAtUnix: _at(_now.subtract(const Duration(hours: 1))),
      );
      expect(txStatusLabel(_l, paid(delivery: TxDelivery.failed), _tip, now: _now), _l.txStatusNotDelivered);
      expect(_labels(_go(paid(delivery: TxDelivery.sent, posted: true))!)[1], _l.txStatusRequesterPosted);
      expect(txStatusLabel(_l, paid(delivery: TxDelivery.failed, posted: true), _tip, now: _now), _l.txStatusRequesterPosted);
    });

    test('no network dot on a payment that is not on the network', () {
      final p = _go(_sent(TxStatus.awaitingConfirmation, repostable: true))!;
      expect(p.network, isFalse);
      expect([for (final s in p.steps) s.network], everyElement(isFalse));
    });

    test('own coins the node gives no answer to: nothing about paying again', () {
      TxEntry move(String transport) => fakeTx(
        slateId: 'm',
        kind: TxKind.sent,
        status: TxStatus.awaitingConfirmation,
        transport: transport,
        repostable: true,
        nodePost: _post(NodePostResult.unreachable, NodePostAnswer.unreachable),
        createdAtUnix: _at(_now),
      );
      expect(_go(move('epicbox'))!.reason, contains('Do not pay again'));
      expect(_go(move('self'))!.reason, isNot(contains('Do not pay again')));
    });

    test('a sealed file made for a contact waits for its file, not for a server', () {
      expect(_go(_sent(TxStatus.awaitingRecipient, transport: 'file', pairingId: 'c1'))!.reason, 'It continues when the response file from Tom comes back.');
    });
  });
}
