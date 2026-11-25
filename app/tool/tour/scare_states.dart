// SPDX-License-Identifier: Apache-2.0
// Payment fear screens: a promoter's wallet after ordinary payments, with his numbers. One epic1
// link send of 250 whose leftover (29,095.522) is on its way back with nothing else spendable;
// the race another device with the same recovery phrase leaves behind (a send of 30,345.538 with
// no change, and its leftover of 29,345.53 received a few blocks earlier), which the history
// folds into one row; a cancelled send of 250; Restored rows. Shot ids start `scare-`.
part of '../screenshot_tour_test.dart';

const String _scareEpic1 = 'a1b2c3d4-0009-4e5f-8a9b-000000000901';
const String _scareCancelled = 'a1b2c3d4-0009-4e5f-8a9b-000000000902';
const String _scareOtherSent = 'l:931';
const String _scareOtherReceived = 'l:932';

/// Swaps the tour wallet for the promoter's. [waiting]: the epic1 send waits for the
/// recipient's answer, else it is posted and waits for a block. [spendable]: what can be spent
/// besides the send's leftover.
Future<void> _scareWallet(
  _Tour t, {
  bool waiting = false,
  BigInt? spendable,
}) async {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  int at(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;
  final yesterday = today.subtract(const Duration(days: 1));
  final free = spendable ?? BigInt.zero;
  final sentDebited = _epic(29345.53);
  final change = _epic(29095.522);
  // As LEPIC counts a send that is not in a block: its inputs locked, its leftover awaiting.
  t.session.summaryValue = WalletSummary(
    lastConfirmedHeight: _tip,
    minimumConfirmations: BigInt.from(defaultMinimumConfirmations),
    total: sentDebited + free,
    spendable: free,
    awaitingConfirmation: BigInt.zero,
    awaitingFinalization: change,
    immature: BigInt.zero,
    locked: sentDebited,
    validatedWithNode: true,
  );
  final otherBlock = _tip - BigInt.from(1100);
  t.session.transactionsValue = [
    fakeTx(
      id: 901,
      slateId: _scareEpic1,
      kind: TxKind.sent,
      status: waiting ? TxStatus.awaitingRecipient : TxStatus.awaitingConfirmation,
      createdAtUnix: at(now.subtract(const Duration(minutes: 3))),
      amountDebited: sentDebited,
      amountCredited: change,
      fee: _epic(0.008),
      numInputs: 1,
      numOutputs: 1,
      epic1Via: Epic1Via.link,
      ttlCutoffHeight: _tip + BigInt.from(7 * 1440),
      finalizedAtUnix: waiting ? null : at(now.subtract(const Duration(minutes: 1))),
      cancellable: waiting,
      messages: const [SlateMessage(role: SlateRole.sender, text: 'Epic Fishing Trip')],
    ),
    fakeTx(
      id: 931,
      kind: TxKind.sent,
      status: TxStatus.confirmed,
      origin: TxOrigin.otherWallet,
      createdAtUnix: at(yesterday.add(const Duration(hours: 21))),
      amountDebited: _epic(30345.538),
      blockHeight: otherBlock,
      blockTimeUnix: at(yesterday.add(const Duration(hours: 21))),
      spentCommits: const ['08f1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2'],
    ),
    // The leftover of that send, found a few blocks before it, as LEPIC records the race.
    fakeTx(
      id: 932,
      kind: TxKind.received,
      status: TxStatus.confirmed,
      origin: TxOrigin.otherWallet,
      createdAtUnix: at(yesterday.add(const Duration(hours: 20, minutes: 55))),
      amountCredited: _epic(29345.53),
      blockHeight: otherBlock - BigInt.from(3),
      blockTimeUnix: at(yesterday.add(const Duration(hours: 20, minutes: 55))),
      outputCommits: const ['09e8b7c6d5e4f3a2b1c0d9e8f7a6b5c4d3e2f1a0b9c8d7e6f5a4b3c2d1e0f9a8b7'],
    ),
    fakeTx(
      id: 902,
      slateId: _scareCancelled,
      kind: TxKind.sentCancelled,
      status: TxStatus.cancelled,
      createdAtUnix: at(yesterday.add(const Duration(hours: 20, minutes: 49))),
      amountDebited: _epic(250.008),
      fee: _epic(0.008),
      numInputs: 1,
      counterparty: _address('scare-recipient'),
      transport: 'epicbox',
      cancelReason: CancelReason.user,
    ),
    for (final (i, day, amount) in [
      (1, today.subtract(const Duration(days: 3, hours: -9, minutes: -51)), 30345.538),
      (2, DateTime(2026, 3, 13, 15, 4), 49999.0),
      (3, DateTime(2023, 5, 15, 11, 20), 66987.984),
    ])
      fakeTx(
        key: 'c:scare-restored-$i',
        id: 940 + i,
        kind: TxKind.received,
        status: TxStatus.confirmed,
        source: TxSource.restored,
        createdAtUnix: at(now.subtract(const Duration(days: 2))),
        timeUnix: at(day),
        blockHeight: _tip - BigInt.from(now.difference(day).inMinutes),
        blockTimeUnix: at(day),
        amountCredited: _epic(amount),
      ),
  ];
  final container = ProviderScope.containerOf(t.tester.element(find.byType(Navigator).first));
  container.invalidate(homeProvider);
  await t.frames();
}

/// Opens the details of [key], shoots them as [name], and with [more] also the More details
/// sheet as `<name>-more`.
Future<void> _scareDetails(_Tour t, String key, String name, {bool more = false}) async {
  await t.push(TxDetailsScreen(txKey: key));
  await t.shot(name);
  if (more) {
    await t.tap(find.byKey(txDetailsMoreKey));
    await t.shot('$name-more');
  }
}

/// Send's amount page for Tom in the promoter's wallet, shot as [name]; with [amount] also typed,
/// shot as `<name>-typed`.
Future<void> _scareSend(_Tour t, String name, {String? amount}) async {
  await t.tapText(t.l.homeSendButton);
  await t.enterRecipient(_fTom);
  await t.tap(find.widgetWithText(FilledButton, t.l.commonContinue));
  await t.shot(name);
  if (amount != null) {
    await t.enter(t.l.sendAmountLabel('EPIC'), localDecimal(t.l, amount));
    await t.shot('$name-typed');
  }
}

final List<(String, _Start, _Visit)> _scareStates = [
  // Home: the leftover of the open epic1 send, about 7 min away, nothing else spendable; the
  // balance sheet opened from it.
  ('scare-home', _Start.home, (t) async {
    await _scareWallet(t);
    await t.shot('scare-01-home');
    await t.tap(find.byKey(homeFigureKey));
    await t.shot('scare-02-balance-sheet');
  }),
  // Home while the send waits for the recipient's answer.
  ('scare-home-waiting', _Start.home, (t) async {
    await _scareWallet(t, waiting: true);
    await t.shot('scare-03-home-waiting');
  }),
  // Home with something spendable besides the leftover, and its sheet.
  ('scare-home-spendable', _Start.home, (t) async {
    await _scareWallet(t, spendable: _epic(120.5));
    await t.shot('scare-04-home-spendable');
    await t.tap(find.byKey(homeFigureKey));
    await t.shot('scare-05-balance-sheet-spendable');
  }),
  // Activity: the epic1 link waiting, the other device's pair, the cancelled send, Restored.
  ('scare-activity', _Start.home, (t) async {
    await _scareWallet(t, waiting: true);
    final container = ProviderScope.containerOf(t.tester.element(find.byType(Navigator).first));
    container.read(shellTabProvider.notifier).go(ShellTab.activity);
    await t.frames();
    await t.shot('scare-06-activity');
  }),
  ('scare-details-cancelled', _Start.home, (t) async {
    await _scareWallet(t);
    await _scareDetails(t, 's:$_scareCancelled', 'scare-07-details-cancelled');
  }),
  ('scare-details-epic1', _Start.home, (t) async {
    await _scareWallet(t);
    await _scareDetails(t, 's:$_scareEpic1', 'scare-08-details-epic1', more: true);
  }),
  ('scare-details-other', _Start.home, (t) async {
    await _scareWallet(t);
    await _scareDetails(t, _scareOtherSent, 'scare-09-details-other-sent', more: true);
    t.tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await t.frames();
    await _scareDetails(t, _scareOtherReceived, 'scare-10-details-other-received');
  }),
  // The other device's pair as the history shows it: one row, its leftover folded in.
  ('scare-details-other-folded', _Start.home, (t) async {
    await _scareWallet(t);
    final container = ProviderScope.containerOf(t.tester.element(find.byType(Navigator).first));
    container.read(shellTabProvider.notifier).go(ShellTab.activity);
    await t.frames();
    await t.shot('scare-11-activity-folded');
    container.read(shellTabProvider.notifier).go(ShellTab.home);
    await t.frames();
    await _scareDetails(t, _scareOtherSent, 'scare-12-details-other-folded', more: true);
  }),
  // Send while the only coins are the leftover: posted, then waiting for the answer.
  ('scare-send', _Start.home, (t) async {
    await _scareWallet(t);
    await _scareSend(t, 'scare-13-send', amount: '100');
  }),
  ('scare-send-waiting', _Start.home, (t) async {
    await _scareWallet(t, waiting: true);
    await _scareSend(t, 'scare-14-send-waiting');
  }),
  ('scare-send-spendable', _Start.home, (t) async {
    await _scareWallet(t, spendable: _epic(120.5));
    await _scareSend(t, 'scare-15-send-spendable', amount: '200');
  }),
];
