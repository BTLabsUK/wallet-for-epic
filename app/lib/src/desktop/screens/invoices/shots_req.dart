// SPDX-License-Identifier: Apache-2.0
import '../../data/mock_hosts.dart';
import 'package:flutter/foundation.dart' show ValueKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/shots.dart';
import '../../data/invoice_state.dart';
import '../../data/mock_wallet.dart';
import '../../widgets/kit.dart';
import '../settings/shots.dart' show tapShotKey;
import 'issue_invoice_screen.dart';

InvoiceProto _proto(ProviderContainer c) => (c.read(deskApiProvider) as MockDeskWallet).proto;

Contact _contact(ProviderContainer c, String id) => c.read(deskProvider).contacts!.firstWhere((x) => x.id == id);

/// The form filled in for an invoice anyone can pay.
const RequestArgs _anyone = RequestArgs(anyone: true, amount: '42.5', message: 'Invoice 2026-118, two bags of beans');

/// A shot of Requests › Sent after [act] moved the other side.
DeskShot _sent(String id, String title, void Function(InvoiceProto p) act, {double width = 1280, double height = 800}) => DeskShot(
  id: id,
  title: title,
  route: DeskRoute.invoices,
  arg: InvoicesTab.issue,
  width: width,
  height: height,
  prepare: (c, _) async => act(_proto(c)),
);

/// Invoices › Issue on a waiting invoice for anyone: Save as file and Show QR code beside
/// Withdraw; [qr] presses Show QR code.
DeskShot _again(String id, String title, {bool qr = false, double width = 1280, double height = 800}) => DeskShot(
  id: id,
  title: title,
  route: DeskRoute.invoices,
  arg: InvoicesTab.issue,
  width: width,
  height: height,
  prepare: (c, _) async {
    final made = await c.read(deskApiProvider).requestFile(amount: 4250000000, message: _anyone.message);
    await c.read(deskInvoicesProvider.notifier).load();
    c.read(deskNavProvider.notifier).reset(DeskRoute.invoices, made.slateId);
    // The kept file is read as the details open.
    await Future<void>.delayed(const Duration(milliseconds: 600));
  },
  after: qr ? (_, ctx) async => tapShotKey(ctx, const ValueKey('request-again-qr')) : null,
  opensDialog: qr,
);

/// Screenshot tour entries of the issuer part (see shots.dart).
final List<DeskShot> invoiceReqShots = [
  const DeskShot(id: 'inv-req-01-form', title: 'Issue an invoice: the form, empty', route: DeskRoute.invoiceIssue),
  const DeskShot(id: 'inv-req-01b-form-1920', title: 'Issue an invoice at 1920', route: DeskRoute.invoiceIssue, width: 1920, height: 1080),
  const DeskShot(id: 'inv-req-01c-form-900', title: 'Issue an invoice at 900 (rail)', route: DeskRoute.invoiceIssue, width: 900, height: 900),
  DeskShot(
    id: 'inv-req-02-form-contact',
    title: 'Issue to a contact (LEPIC wallet: no hint)',
    route: DeskRoute.invoiceIssue,
    prepare: (c, _) async => c.read(deskNavProvider.notifier).reset(DeskRoute.invoiceIssue, _contact(c, 'c6')),
  ),
  DeskShot(
    id: 'inv-req-03-form-unknown',
    title: 'Issue to an address nothing is known of',
    route: DeskRoute.invoiceIssue,
    prepare: (c, _) async =>
        c.read(deskNavProvider.notifier).reset(DeskRoute.invoiceIssue, 'esTk7uLfB3hJd9gA4sXeR6pTnC1vK8xHwP2bZr8mQ2pVtW5kNcY@$mockBox'),
  ),
  DeskShot(
    id: 'inv-req-04-form-no-invoices',
    title: 'Issue to a wallet that sent one back before',
    route: DeskRoute.invoiceIssue,
    prepare: (c, _) async => c.read(deskNavProvider.notifier).reset(DeskRoute.invoiceIssue, _contact(c, 'c7')),
  ),
  const DeskShot(
    id: 'inv-req-06-form-http',
    title: 'Issue form: HTTP address refused on Epicbox',
    route: DeskRoute.invoiceIssue,
    arg: 'http://192.168.1.24:3415',
  ),
  DeskShot(
    id: 'inv-req-07-form-relay-down',
    title: 'Issue form: Epicbox down, Issue disabled',
    route: DeskRoute.invoiceIssue,
    prepare: (c, _) async {
      _proto(c).setNet(ProtoNet.relayDown);
      await c.read(deskInvoicesProvider.notifier).load();
    },
  ),
  const DeskShot(id: 'inv-req-07-form-anyone', title: 'Issue an invoice for anyone: the form, filled', route: DeskRoute.invoiceIssue, arg: _anyone),
  DeskShot(
    id: 'inv-req-08-created',
    title: 'Issue an invoice for anyone: created',
    route: DeskRoute.invoiceIssue,
    arg: _anyone,
    prepare: (_, ctx) async => tapShotKey(ctx, deskRequestCreateKey),
  ),
  DeskShot(
    id: 'inv-req-08b-created-saved',
    title: 'Issue an invoice for anyone: created, the file saved',
    route: DeskRoute.invoiceIssue,
    arg: _anyone,
    prepare: (_, ctx) async => tapShotKey(ctx, deskRequestCreateKey),
    after: (_, ctx) async => tapShotKey(ctx, deskRequestSaveFileKey),
  ),
  DeskShot(
    id: 'inv-req-08c-created-qr',
    title: 'Issue an invoice for anyone: created, the QR code shown',
    route: DeskRoute.invoiceIssue,
    arg: _anyone,
    prepare: (_, ctx) async => tapShotKey(ctx, deskRequestCreateKey),
    after: (_, ctx) async => tapShotKey(ctx, deskRequestQrKey),
    opensDialog: true,
  ),
  _again('inv-req-09-sent-file', 'Invoices › Issue: an invoice for anyone, waiting: Save as file, Show QR code', height: 1000),
  _again('inv-req-09c-sent-file-qr', 'Invoices › Issue: an invoice for anyone, its QR code again', qr: true, height: 1000),
  _sent('inv-req-10-sent', 'Invoices › Issue: waiting, confirming, expired', (_) {}),
  _sent('inv-req-10b-sent-1920', 'Invoices › Issue at 1920', (_) {}, width: 1920, height: 1080),
  _sent('inv-req-10c-sent-900', 'Invoices › Issue at 900 (rail)', (_) {}, width: 900, height: 900),
  _sent('inv-req-11-paid', 'Invoices › Issue: the payer paid, finalizing', (p) => p.payerPays()),
  _sent('inv-req-12-not-posted', 'Invoices › Issue: paid, not posted (node down): Repost', (p) {
    p.setNet(ProtoNet.nodeDown);
    p.payerPays();
  }),
  _sent('inv-req-13-completed', 'Invoices › Issue: completed after 6 confirmations', (p) {
    p.payerPays();
    p.blocks(6);
  }),
  _sent('inv-req-14-declined', 'Invoices › Issue: the payer declined', (p) => p.payerDeclines()),
  _sent('inv-req-17-cancelled', 'Invoices › Issue: paid, never posted, cancelled (Advanced)', (p) {
    p.setNet(ProtoNet.nodeDown);
    p.payerPays();
    p.withdraw(p.sent.first.slateId);
  }),
  _sent('inv-req-16-withdrawn-late', 'Invoices › Issue: withdrawn, a late payment refused', (p) {
    p.withdraw(p.sent.first.slateId);
    p.lateReply();
  }),
];
