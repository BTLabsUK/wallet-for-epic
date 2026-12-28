// SPDX-License-Identifier: Apache-2.0
// "Sign a payment file" on the desktop with a response file: the answer to a payment is not
// signed, Finalize takes it, as Send, the Receive card and in-person entry do. The response of
// a payment this wallet did not send then gets its own reason on the Finalize screen.
import 'dart:io';

import 'package:epic_wallet/src/desktop/data/desk_errors.dart' show deskErrorText;
import 'package:epic_wallet/src/desktop/data/files.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/finalize_screen.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/import_tx_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart' as core;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

const _response = '{"ver":"4:3","id":"0436430c-2b02-624c-2032-570501212b00","sta":"S2"}';
const _payment = '{"ver":"4:3","id":"0436430c-2b02-624c-2032-570501212b00","sta":"S1"}';

/// Records what the screens ask of the wallet; [notSent] refuses a response as LEPIC does one
/// that answers no payment this wallet sent.
class _Wallet extends MockDeskWallet {
  _Wallet() : super(delay: Duration.zero);

  final received = <String>[];
  final finalized = <String>[];
  bool notSent = false;
  bool repeated = false;

  /// What the next finalize gives back in place of the mock's payment (a send still posting).
  Tx? finalizedTx;

  /// What signing the next file ends with.
  DeskError? signFails;

  /// What the next finalize ends with in the core.
  core.WalletErrorKind? ends;

  @override
  Future<ReceivedFile> receiveFile(String fileName) async {
    received.add(fileName);
    if (signFails case final e?) throw e;
    final r = await super.receiveFile(fileName);
    return ReceivedFile(r.tx, r.response, repeated: repeated);
  }

  @override
  Future<ReceivedFile> receiveText(String text) {
    received.add(text);
    return super.receiveText(text);
  }

  @override
  Future<Tx> finalizeFile(String fileName) {
    finalized.add(fileName);
    if (notSent) throw DeskError.l10n((l) => l.slateRefusedNotSent, fileRefusalNamed: true);
    if (ends case final kind?) {
      final error = core.WalletError(kind: kind, message: 'x');
      throw DeskError.l10n((l) => deskErrorText(error, l), nodeUnreachable: kind == core.WalletErrorKind.nodeUnreachable, walletError: error);
    }
    if (finalizedTx case final tx?) return Future.value(tx);
    return super.finalizeFile(fileName);
  }

  @override
  Future<Tx> finalizeText(String text) {
    finalized.add(text);
    if (notSent) throw DeskError.l10n((l) => l.slateRefusedNotSent, fileRefusalNamed: true);
    return super.finalizeText(text);
  }
}

class _Pick implements DeskFiles {
  _Pick(this.path);

  final String path;

  @override
  Future<String?> pickSlate({required String title}) async => path;

  @override
  Future<List<PickedSlate>> pickSlates({required String title}) async => const [];
}

late _Wallet _wallet;
late ProviderContainer _c;

/// Lets real file reads finish: each one ends on the real event loop and goes on at the next pump.
/// A test that reads the Finalize page after a post stays under sentMoveDwell (9 rounds): the
/// page moves on to Activity after it.
Future<void> _real(WidgetTester tester, [int rounds = 8]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// The Sign screen, with Finalize in its place once the route says so (as the shell does).
Future<void> _open(WidgetTester tester, {String? file, Object? arg}) async {
  tester.view.physicalSize = const Size(1280, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _wallet = _Wallet();
  _c = ProviderContainer(
    overrides: [
      deskApiProvider.overrideWithValue(_wallet),
      if (file != null) deskFilesProvider.overrideWithValue(_Pick(file)),
    ],
  );
  addTearDown(_c.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: _c,
      child: MaterialApp(
        theme: buildDeskTheme(Brightness.dark),
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              final at = ref.watch(deskNavProvider);
              return at.route == DeskRoute.finalize ? FinalizeScreen(arg: at.arg) : ImportTxScreen(arg: arg);
            },
          ),
        ),
      ),
    ),
  );
  await _real(tester);
}

void main() {
  late Directory tmp;

  setUp(() async => tmp = await Directory.systemTemp.createTemp('desk-sign-response-test-'));
  tearDown(() async {
    if (tmp.existsSync()) await tmp.delete(recursive: true);
  });

  String write(String name, String text) {
    final path = '${tmp.path}${Platform.pathSeparator}$name';
    File(path).writeAsStringSync(text);
    return path;
  }

  testWidgets('a chosen response file goes to Finalize as that file, not to signing', (tester) async {
    final path = write('payment.tx.response', _response);
    await _open(tester, file: path);
    await tester.tap(find.text(_l.deskFinChooseFile));
    await _real(tester, 9);
    final at = _c.read(deskNavProvider);
    expect(at.route, DeskRoute.finalize);
    expect((at.arg as FinalizeArgs?)?.file, path);
    expect(_wallet.received, isEmpty);
    expect(_wallet.finalized, [path]);
    expect(find.text(_l.deskFinPosted), findsWidgets);
  });

  testWidgets('macOS: the response of a payment posted before says Already posted, not Payment posted', (tester) async {
    final path = write('payment.tx.response', _response);
    await _open(tester, file: path);
    _wallet.markPosted(38);
    await _real(tester);
    await tester.tap(find.text(_l.deskFinChooseFile));
    await _real(tester, 9);
    expect(_wallet.finalized, [path]);
    expect(find.text(_l.deskTfAlreadyPosted), findsWidgets);
    expect(find.text(_l.deskFinPosted), findsNothing);
    expect(find.text(_l.deskFinPostedBeforeText), findsOneWidget);
    expect(find.text(_l.deskFinPostedText), findsNothing);
  });

  testWidgets('a finalized send the node has not accepted yet reads Posting, never Payment posted', (tester) async {
    final path = write('payment.tx.response', _response);
    await _open(tester, file: path);
    _wallet.finalizedTx = Tx(
      id: 38,
      slateId: '0436430c-2b02-624c-2032-570501212b00',
      direction: TxDirection.sent,
      state: TxState.posted,
      method: TxMethod.file,
      amount: 100000000,
      fee: 600000,
      created: DateTime(2026, 11, 20),
      counterparty: '',
      posting: true,
    );
    await tester.tap(find.text(_l.deskFinChooseFile));
    await _real(tester, 9);
    expect(_wallet.finalized, [path]);
    expect(find.text(_l.deskFinPosting), findsWidgets, reason: 'the toast and the result title');
    expect(find.text(_l.deskFinPostingText), findsOneWidget);
    expect(find.text(_l.deskFinPosted), findsNothing);
    expect(find.text(_l.deskFinPostedText), findsNothing);
  });

  for (final (kind, says) in [
    (core.WalletErrorKind.notPosted, _l.deskFinPostingText),
    (core.WalletErrorKind.inputsReorged, _l.errorInputsReorged),
  ]) {
    testWidgets('a finalize that ends as ${kind.name} is stored: Not posted, and the wallet posts it itself', (tester) async {
      final path = write('payment.tx.response', _response);
      await _open(tester, file: path);
      _wallet.ends = kind;
      await tester.tap(find.text(_l.deskFinChooseFile));
      await _real(tester, 12);
      expect(_wallet.finalized, [path]);
      expect(find.text(_l.deskFinNotPosted), findsOneWidget);
      expect(find.text(says), findsOneWidget);
      expect(find.textContaining('do not pay again'), findsNothing, reason: 'the one paid finishes here too');
      expect(find.text(_l.deskFinFailed), findsNothing);
      expect(find.text(_l.deskFinTryAgain), findsNothing);
    });
  }

  testWidgets('a finalize that found no node says so, not that the payment is stored', (tester) async {
    final path = write('payment.tx.response', _response);
    await _open(tester, file: path);
    _wallet.ends = core.WalletErrorKind.nodeUnreachable;
    await tester.tap(find.text(_l.deskFinChooseFile));
    await _real(tester, 12);
    expect(find.text(_l.deskErrNodeNotAnswering), findsOneWidget);
    expect(find.text(_l.deskFinNotPosted), findsNothing);
    expect(find.text(_l.deskFinTryAgain), findsOneWidget);
  });

  testWidgets('the response of a payment this wallet did not send: Finalize names the reason', (tester) async {
    final path = write('payment.tx.response', _response);
    await _open(tester, file: path);
    _wallet.notSent = true;
    await tester.tap(find.text(_l.deskFinChooseFile));
    await _real(tester, 12);
    expect(_wallet.received, isEmpty);
    expect(find.text(_l.deskFinFailed), findsOneWidget);
    expect(find.text(_l.slateRefusedNotSent), findsOneWidget);
    expect(find.text(_l.deskErrNotTxFile), findsNothing);
  });

  testWidgets('a chosen payment file is signed here as before', (tester) async {
    final path = write('payment.tx', _payment);
    await _open(tester, file: path);
    await tester.tap(find.text(_l.deskFinChooseFile));
    await _real(tester, 12);
    expect(_c.read(deskNavProvider).route, isNot(DeskRoute.finalize));
    expect(_wallet.received, [path]);
    expect(_wallet.finalized, isEmpty);
    expect(find.text(_l.deskImpSaved), findsOneWidget);
  });

  testWidgets('a payment signed without its response file does not read as a failed signing', (tester) async {
    final path = write('payment.tx', _payment);
    await _open(tester, file: path);
    _wallet.signFails = const DeskError('Signed, not saved', signedNotSaved: true);
    await tester.tap(find.text(_l.deskFinChooseFile));
    await _real(tester, 12);
    expect(_wallet.received, [path]);
    expect(find.text(_l.deskImpFailed), findsNothing);
    expect(find.text(_l.deskErrResponseNotSaved), findsOneWidget);
  });

  testWidgets('a response as pasted text goes to Finalize as text', (tester) async {
    // The text is finalized while the page opens: read at once, under sentMoveDwell.
    await _open(tester, arg: const ImportArgs(text: _response));
    await _real(tester, 1);
    final at = _c.read(deskNavProvider);
    expect(at.route, DeskRoute.finalize);
    expect((at.arg as FinalizeArgs?)?.text, _response);
    expect(_wallet.received, isEmpty);
    expect(_wallet.finalized, [_response]);
  });

  testWidgets('a payment file signed before: the text says so and names the response file', (tester) async {
    final path = write('payment.tx', _payment);
    await _open(tester, file: path);
    _wallet.repeated = true;
    await tester.tap(find.text(_l.deskFinChooseFile));
    await _real(tester, 12);
    expect(find.text(_l.deskImpSaved), findsOneWidget);
    expect(find.textContaining('This payment file was signed before.'), findsOneWidget);
    expect(find.text(_l.deskImpSavedText), findsNothing);
  });
}
