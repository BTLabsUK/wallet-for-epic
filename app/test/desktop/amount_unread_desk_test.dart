// SPDX-License-Identifier: Apache-2.0
// A payment signed or finished from its file, whose row the wallet could not read afterwards:
// the amount shown is the file's, never 0. A file that
// does not say its amount shows none.
import 'dart:io';

import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/finalize_screen.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/import_tx_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/pairing_fake.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart' as core;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _password = 'test-pass-1234';
const _slate = '00000000-0000-4000-8000-000000000009';
const _plain = '{"id":"$_slate","sta":"S2"}';
const _sealed = 'BEGINEPICSEALED. x. ENDEPICSEALED.';
final _amount = BigInt.from(150000000);

/// A sealed file as LEPIC opens it: what the slate holds, not the slate.
class _Pairing extends FakePairing {
  _Pairing(_Session super.session);

  @override
  Future<core.OpenedSlate> openSlate(String text) async =>
      core.OpenedSlate(sealed: true, slateId: _slate, amount: _amount, stage: core.SlateStage.response);

  @override
  Future<core.SealedReply> receiveSealed(String text, {String? message}) async => const core.SealedReply(slateId: _slate, answer: _sealed, sealed: true);

  @override
  Future<core.TxEntry> finalizeSealed(String text) => session!.finalizeAndPost(slateJson: text);
}

/// Its rows are never read, so a payment it finished has neither amount nor fee.
class _Session extends core.FakeWalletSession {
  late final _pairing = _Pairing(this);

  @override
  FakePairing get pairing => _pairing;

  @override
  Future<core.TxEntry> finalizeAndPost({required String slateJson}) async => core.fakeTx(
    id: 9,
    slateId: _slate,
    kind: core.TxKind.sent,
    status: core.TxStatus.awaitingConfirmation,
    amountCredited: BigInt.zero,
    amountDebited: BigInt.zero,
    repostable: true,
  );

  @override
  Future<core.ReceivedSlate> receiveSlate({required String slateJson, String? message}) async => const core.ReceivedSlate(slateId: _slate, json: _plain);
}

/// A signed file whose amount the wallet could read nowhere.
class _Unread extends MockDeskWallet {
  _Unread(this.amount) : super(delay: Duration.zero);

  final int amount;

  @override
  Future<ReceivedFile> receiveText(String text) async => ReceivedFile(_tx(amount), '/home/alex/mail/payment.response.tx');

  @override
  Future<Tx> finalizeText(String text) async => _tx(amount, flow: TxFlow.invoice, notPosted: false);
}

Tx _tx(int amount, {TxFlow flow = TxFlow.payment, bool notPosted = true}) => Tx(
  id: 9,
  slateId: _slate,
  direction: TxDirection.received,
  state: TxState.posted,
  method: TxMethod.file,
  amount: amount,
  fee: 0,
  created: DateTime(2026, 12),
  flow: flow,
  notPosted: notPosted,
);

Future<void> _show(WidgetTester tester, Widget screen, {int amount = 0}) async {
  tester.view.physicalSize = const Size(1280, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(_Unread(amount))]);
  addTearDown(c.dispose);
  await tester.runAsync(() => c.read(deskProvider.notifier).refresh());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: Scaffold(body: screen)),
    ),
  );
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  final l = englishStrings;

  for (final amount in [0, 150000000]) {
    final known = amount > 0;
    testWidgets('a signed file ${known ? 'shows its amount' : 'without an amount shows none, not 0'}', (tester) async {
      await _show(tester, const ImportTxScreen(arg: ImportArgs(text: '{"sta":"S1"}')), amount: amount);
      expect(find.text(l.deskImpSaved), findsOneWidget);
      expect(find.byKey(const ValueKey('imp-sender')), findsOneWidget);
      expect(find.text(l.deskImpAmount), known ? findsOneWidget : findsNothing);
      expect(find.byType(EMoney), known ? findsOneWidget : findsNothing);
    });

    testWidgets('a finished file ${known ? 'shows its amount' : 'without an amount shows none, not 0'}', (tester) async {
      await _show(tester, FinalizeScreen(arg: FinalizeArgs(done: true, finishedTx: _tx(amount))));
      expect(find.text(l.finalizeNotPostedTitle), findsOneWidget);
      expect(find.text(known ? l.deskFinNotPostedKillBody(epicTextL(l, amount)) : l.deskInvIssuerNotPostedText), findsOneWidget);
    });

    testWidgets("an invoice's answer ${known ? 'shows its amount' : 'without an amount shows none, not 0'}", (tester) async {
      await _show(tester, const FinalizeScreen(arg: FinalizeArgs(text: _plain)), amount: amount);
      expect(find.text(known ? '${l.slateIncomingRequestAnswer(formatEpicL(l, amount))} ${l.deskFinPostedText}' : l.deskFinPostedText), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });
  }

  late Directory dir;
  late LepicDeskWallet w;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('amount-unread-');
    final service = core.FakeWalletService(password: _password, session: _Session())
      ..existingWallets.add('${dir.path}/wallets/mainnet')
      ..slateInfos[_plain] = core.SlateInfo(slateId: _slate, amount: _amount, fee: BigInt.zero, stage: core.SlateStage.response);
    w = LepicDeskWallet(
      service: service,
      walletDir: (chain) async => WalletRegistry.firstWalletDir(dir.path, chain),
      secrets: MemorySecretStore(),
      filesDir: () async => dir,
      nodePoll: const Duration(hours: 1),
    );
    expect(await w.unlock(_password), isTrue);
  });

  tearDown(() async {
    await w.dispose();
    dir.deleteSync(recursive: true);
  });

  for (final (kind, text) in [('plain', _plain), ('sealed', _sealed)]) {
    test('a $kind answer finished keeps its amount', () async {
      final tx = await w.finalizeText(text);
      expect(tx.id, 9);
      expect(tx.notPosted, isTrue);
      expect(tx.amount, _amount.toInt());
    });

    test('a $kind payment signed keeps its amount', () async {
      final signed = await w.receiveText(text);
      expect(signed.tx.slateId, _slate);
      expect(signed.tx.amount, _amount.toInt());
    });
  }
}
