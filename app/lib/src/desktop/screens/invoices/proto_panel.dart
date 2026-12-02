// SPDX-License-Identifier: Apache-2.0
/// The clickable prototype's control panel (mock wallet only): plays the other side of every
/// invoice, the network, the chain and the clock, so each state of the invoice flow can be
/// reached by hand. Not product UI: its words stay English and it never ships with LEPIC.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/invoice_state.dart';
import '../../data/mock_hosts.dart' show mockBox;
import '../../data/mock_wallet.dart';
import '../../../pairing_fake.dart' show FakeDomainProof;
import '../../widgets/kit.dart';
import 'invoice_parts.dart';

/// The floating "Prototype" button, bottom right, when the wallet is the mock.
class ProtoButton extends ConsumerWidget {
  const ProtoButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A real wallet: nothing shows. It stays a (zero-size) Positioned child: a plain child of the shell's
    // Stack would size the Stack to nothing and take the whole page with it.
    if (ref.watch(deskApiProvider) is! MockDeskWallet) return const Positioned(left: 0, top: 0, width: 0, height: 0, child: SizedBox.shrink());
    return Positioned(
      right: Sp.x5,
      bottom: Sp.x5,
      child: ETip(
        'Demo. Play the other side: payer, service, Epicbox, node, chain, clock',
        child: InvButton(
          // The mock wallet's demo: the button says so (real wallets never show it).
          label: 'Demo',
          icon: EIcons.prototype,
          kind: EBtnKind.secondary,
          width: InvW.sm,
          onPressed: () => showEDrawer<void>(context, builder: (_) => const _ProtoPanel()),
        ),
      ),
    );
  }
}

class _ProtoPanel extends ConsumerStatefulWidget {
  const _ProtoPanel();

  @override
  ConsumerState<_ProtoPanel> createState() => _ProtoPanelState();
}

/// Where the mock says the damaged database was set aside.
const String _damagedCopy = '/home/user/.epic/main/wallet_data/wallet.db.damaged-1790000000';

class _ProtoPanelState extends ConsumerState<_ProtoPanel> {
  InvoiceProto get _p => _mock.proto;

  MockDeskWallet get _mock => ref.read(deskApiProvider) as MockDeskWallet;

  /// Set by an action that found nothing to act on: the toast says that instead.
  String? _nothing;

  void _do(String done, void Function(InvoiceProto p) act) {
    _nothing = null;
    act(_p);
    setState(() {});
    ref.read(deskProvider.notifier).refresh();
    ref.read(deskInvoicesProvider.notifier).load();
    showEToast(context, _nothing ?? done, tone: ETone.neutral);
  }

  Widget _group(String title, List<(String, String, void Function(InvoiceProto))> actions) {
    final ts = context.ts;
    return Padding(
      padding: EdgeInsets.only(bottom: Sp.x5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: ts.label),
          SizedBox(height: Sp.x2),
          Wrap(
            spacing: Sp.x2,
            runSpacing: Sp.x2,
            children: [for (final (label, done, act) in actions) InvButton(label: label, width: InvW.md, onPressed: () => _do(done, act))],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ts = context.ts;
    final p = _p;
    final s = ref.watch(deskProvider.select((s) => s.settings));
    final n = ref.read(deskProvider.notifier);
    return EDrawer(
      title: 'Prototype',
      body: SingleChildScrollView(
        padding: EdgeInsets.all(Sp.x6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Plays the other side of each invoice. Mock data only; any password but "wrong" unlocks and pays.', style: ts.bodyDim),
            SizedBox(height: Sp.x5),
            Text('Network', style: ts.label),
            SizedBox(height: Sp.x2),
            ESegmented<ProtoNet>(
              value: p.net,
              onChanged: (v) => _do('Network: ${v.name}', (p) => p.setNet(v)),
              segments: const [ESegment(ProtoNet.online, 'Online'), ESegment(ProtoNet.relayDown, 'Epicbox down'), ESegment(ProtoNet.nodeDown, 'Node down')],
            ),
            SizedBox(height: Sp.x5),
            _group('Invoices you issued: the payer', [
              ('Payer pays', 'The payer paid the oldest waiting invoice.', (p) => p.payerPays()),
              ('Payer declines', 'The payer declined the oldest waiting invoice.', (p) => p.payerDeclines()),
              ('Late payment', 'A payment for an ended invoice arrived and was refused.', (p) => p.lateReply()),
            ]),
            _group('Invoices to pay: a service', [
              ('New invoice', 'Coffee Roasters billed you.', (p) => p.billArrives()),
              ('Same bill again', 'The last paid bill arrived again.', (p) => p.billArrives(same: true)),
              ('Service withdraws', 'The service withdrew an invoice.', (p) => p.serviceWithdraws()),
              ('Service posts', 'The service posted your payment.', (p) => p.servicePosts()),
            ]),
            _group('Incoming payments', [
              ('A payment arrives', 'A payment arrived.', (p) => unawaited((ref.read(deskApiProvider) as MockDeskWallet).simulateIncoming())),
              ('Payment confirms', 'The payment that arrived is confirmed.', (p) => _mock.confirmIncoming()),
              ('Refused: sender limit', 'A payment was refused at the limit for one sender.', (p) => _mock.refuseIncoming(perSender: true)),
              ('Refused: wallet limit', 'A payment was refused at the limit for the wallet.', (p) => _mock.refuseIncoming(perSender: false)),
            ]),
            _group('Pairing codes (copied: paste on Pair)', [
              for (final (label, proof, after) in [
                ('Domain proven', FakeDomainProof.proven, const Duration(seconds: 2)),
                ('Proof after 12 s', FakeDomainProof.proven, const Duration(seconds: 12)),
                ('Wrong domain file', FakeDomainProof.refused, const Duration(seconds: 2)),
                ('Domain unreachable', FakeDomainProof.unreachable, const Duration(seconds: 15)),
                ('No domain', null, Duration.zero),
              ])
                (label, 'A code from Harbor Books is copied: $label.', (p) => unawaited(Clipboard.setData(ClipboardData(text: _mock.demoPairCode(proof: proof, after: after))))),
            ]),
            _group('Outgoing payments', [
              ('Next step', 'The newest send moved one step.', (p) => (ref.read(deskApiProvider) as MockDeskWallet).advanceSend()),
              ('Recipient declines', 'The recipient declined a waiting send.', (p) {
                if (!_mock.declineSend()) _nothing = 'No send waits for its recipient.';
              }),
              ('Left unanswered', 'A waiting Epicbox send is a day old, with no answer.', (p) {
                if (!_mock.leaveSendUnanswered()) _nothing = 'No Epicbox send waits for its recipient.';
              }),
              ('Delivery uncertain', 'The post of a waiting Epicbox send may not have arrived.', (p) {
                if (!_mock.markDeliveryUncertain()) _nothing = 'No Epicbox send waits for its recipient.';
              }),
              ('Mailbox refuses', 'The mailbox refuses the next Epicbox send and asks for a 90 s wait.', (p) => _mock.refuseNextSend = (mailbox: mockBox, waitSecs: 90)),
              ('Recipient’s server refuses', 'The recipient’s server refuses the next Epicbox send and asks for a 5 min wait.', (p) => _mock.refuseNextSend = (mailbox: null, waitSecs: 300)),
              ('Reorg reopens', 'The newest confirmed payment counts its confirmations again.', (p) {
                if (!_mock.reopenConfirmed()) _nothing = 'No confirmed payment.';
              }),
            ]),
            _group('Wallet', [
              ('Damaged database', 'The next unlock finds the database damaged: lock the wallet.', (p) => _mock.damagedDatabase = _damagedCopy),
              ('Older epic1 address', 'An epic1 address of an older version is copied: paste it in Send.', (p) => unawaited(Clipboard.setData(ClipboardData(text: _mock.demoOlderEpic1())))),
              ('Mailbox without push', 'The first mailbox offers no push: see Settings, Mailboxes.', (p) {
                if (!_mock.mailboxWithoutPush()) _nothing = 'No mailbox in the list.';
              }),
            ]),
            _group('Chain and clock', [
              ('Mine 1 block', 'One block mined.', (p) => p.blocks(1)),
              ('Mine 3 blocks', 'Three blocks mined.', (p) => p.blocks(3)),
              ('+1 hour', 'The clock moved 1 hour.', (p) => p.advance(const Duration(hours: 1))),
              ('+25 hours', 'The clock moved 25 hours: expiries run.', (p) => p.advance(const Duration(hours: 25))),
            ]),
            _group('Restart mid-flow', [
              ('Closed after Approve', 'The app closed after Approve: the oldest invoice is signed, not delivered.', (p) => p.closedAfterApprove()),
              ('Reset everything', 'Back to the start.', (p) => p.reset()),
            ]),
            Text('Look', style: ts.label),
            SizedBox(height: Sp.x2),
            Wrap(
              spacing: Sp.x2,
              runSpacing: Sp.x2,
              children: [
                SizedBox(
                  width: InvW.md,
                  child: ESelect<ThemeChoice>(
                    semanticLabel: 'Theme',
                    value: s.theme == ThemeChoice.light ? ThemeChoice.light : ThemeChoice.dark,
                    items: const [ESelectItem(ThemeChoice.dark, 'Dark'), ESelectItem(ThemeChoice.light, 'Light')],
                    onChanged: (v) => n.saveSettings(s.copyWith(theme: v)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
