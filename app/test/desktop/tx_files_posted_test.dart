// SPDX-License-Identifier: Apache-2.0
// Receive's transaction files: a response finished here reads "Payment posted" only once the node
// took the payment.
import 'dart:convert' show utf8;

import 'package:epic_wallet/src/desktop/app/shell.dart' show deskLockingProvider;
import 'package:epic_wallet/src/desktop/data/files.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/tx_files_card.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/network_gate.dart' show NetGate;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;

const _response = '{"ver":"4:3","id":"0436430c-2b02-624c-2032-570501212b00","sta":"S2"}';

class _Wallet extends MockDeskWallet {
  _Wallet({required this.notPosted, required this.posting}) : super(delay: Duration.zero);

  final bool notPosted, posting;

  Tx get _finished => Tx(
    id: 38,
    slateId: '0436430c-2b02-624c-2032-570501212b00',
    direction: TxDirection.sent,
    state: TxState.posted,
    method: TxMethod.file,
    amount: 100000000,
    fee: 600000,
    created: DateTime(2026, 11, 20),
    counterparty: '',
    notPosted: notPosted,
    posting: posting,
  );

  @override
  Future<Tx> finalizeFile(String fileName) async => _finished;

  @override
  Future<Tx> finalizeText(String text) async => _finished;
}

class _Pick implements DeskFiles {
  _Pick(this.file);

  final String file;

  @override
  Future<String?> pickSlate({required String title}) async => null;

  @override
  Future<List<PickedSlate>> pickSlates({required String title}) async => [(name: 'payment.tx.response', path: 'payment.tx.response', bytes: utf8.encode(file))];
}

/// A result line: the file's name and [text] in one rich text.
Finder _line(String text) => find.textContaining(text);

void main() {
  Future<void> finish(WidgetTester tester, {bool notPosted = false, bool posting = false, String file = _response, bool locking = false}) async {
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = ProviderContainer(
      overrides: [
        deskApiProvider.overrideWithValue(_Wallet(notPosted: notPosted, posting: posting)),
        deskFilesProvider.overrideWithValue(_Pick(file)),
      ],
    );
    addTearDown(c.dispose);
    if (locking) c.read(deskLockingProvider.notifier).set(true);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: const Scaffold(body: TxFilesCard(offlineNode: false))),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('rx-files-open')));
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('a payment the node did not take reads not posted, with the way to Activity', (tester) async {
    expect(NetGate.killSwitch, isFalse);
    await finish(tester, notPosted: true);
    expect(_line(_l.deskFinPosted), findsNothing);
    expect(_line(_l.finalizeNotPostedTitle), findsOneWidget);
    expect(find.text(_l.deskFinViewActivity), findsOneWidget);
  });

  testWidgets('one still on its way to the node reads Posting', (tester) async {
    await finish(tester, posting: true);
    expect(_line(_l.deskFinPosted), findsNothing);
    expect(_line(_l.deskFinPosting), findsOneWidget);
  });

  testWidgets('one the node took reads Payment posted', (tester) async {
    await finish(tester);
    expect(_line(_l.deskFinPosted), findsOneWidget);
  });

  testWidgets('a request read while the wallet is being locked asks for nothing: it was not opened', (tester) async {
    await finish(tester, file: '{"ver":"4:3","id":"${MockDeskWallet.mockRequestSlate}","sta":"I1"}', locking: true);
    expect(_line(_l.deskTfNotOpened), findsOneWidget);
  });
}
