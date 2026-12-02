// SPDX-License-Identifier: Apache-2.0
// An epic1 payment in the desktop's lists: the lock of a sealed payment on its row, the epic1 mark
// as the icon of a payment through a link, the row naming the link once, and a link payment that
// waits for the recipient not passing for a file send (no Finalize, no answer file on Home).
import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/tx_display.dart' show TxIcon, TxRow;
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/models.dart' show Epic1Via;
import 'package:epic_wallet/src/ui/epic1/epic1_sealed.dart' show epic1SealedKey;
import 'package:epic_wallet/src/ui/theme/epic1_mark.dart' show Epic1Glyph;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The mock wallet with one sent payment (tx 1) first in its list.
class _Wallet extends MockDeskWallet {
  _Wallet({required this.state, required this.method, required this.sealed, this.via}) : super(delay: Duration.zero);

  final TxState state;

  /// How LEPIC lists the payment: an epic1 exchange is a file send to it.
  final TxMethod method;

  /// The payment was sealed ([Tx.sealed]).
  final bool sealed;

  /// The payment went through an epic1 link ([Tx.epic1Via]).
  final Epic1Via? via;

  @override
  Future<List<Tx>> transactions() async => [
    Tx(id: 1, slateId: '00000000-0000-4000-8000-000000000002', direction: TxDirection.sent, state: state, method: method, amount: 150000000, fee: 7000000, cancellable: state == TxState.waitingRecipient, created: DateTime(2026, 11, 9), sealed: sealed, epic1Via: via),
    ...await super.transactions(),
  ];
}

late ProviderContainer _container;

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// Activity with the payment on its first row; [epic1] is the method's switch in the payment
/// settings.
Future<void> _activity(WidgetTester tester, {required bool epic1, required bool sealed, Epic1Via? via, TxState state = TxState.confirmed, TxMethod method = TxMethod.epicbox}) async {
  tester.view.physicalSize = const Size(1280, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final wallet = _Wallet(state: state, method: method, sealed: sealed, via: via);
  _container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(wallet)], retry: (_, _) => null);
  addTearDown(_container.dispose);
  await tester.runAsync(() async {
    final n = _container.read(deskProvider.notifier);
    await n.refresh();
    final st = _container.read(deskProvider).settings;
    await n.saveSettings(st.copyWith(tourSeen: true, payments: st.payments.copyWith(epic1: epic1)));
  });
  _container.read(deskNavProvider.notifier).reset(DeskRoute.activity);
  await tester.pumpWidget(UncontrolledProviderScope(container: _container, child: const DeskApp()));
  await _settle(tester);
}

void main() {
  group('Sealed with epic1', () {
    testWidgets('a sealed payment shows the lock on its row', (tester) async {
      await _activity(tester, epic1: true, sealed: true);
      expect(find.byKey(epic1SealedKey), findsWidgets);
    });

    testWidgets('an unsealed payment shows none', (tester) async {
      await _activity(tester, epic1: true, sealed: false);
      expect(find.byKey(epic1SealedKey), findsNothing);
    });

    testWidgets('epic1 off: a sealed payment still shows the lock', (tester) async {
      await _activity(tester, epic1: false, sealed: true);
      expect(find.byKey(epic1SealedKey), findsWidgets);
    });
  });

  group('A payment through an epic1 link', () {
    final mark = find.descendant(of: find.byType(TxIcon), matching: find.byType(Epic1Glyph));

    testWidgets('shows the epic1 mark as its icon', (tester) async {
      await _activity(tester, epic1: true, sealed: true, via: Epic1Via.link);
      expect(mark, findsOneWidget);
    });

    testWidgets('a payment by another method keeps its own icon', (tester) async {
      await _activity(tester, epic1: true, sealed: true);
      expect(mark, findsNothing);
    });

    testWidgets('that names no one says "epic1 link" once on its row', (tester) async {
      await _activity(tester, epic1: true, sealed: true, via: Epic1Via.link);
      final row = find.byType(TxRow).first;
      expect(find.descendant(of: row, matching: find.text('epic1 link')), findsOneWidget);
      expect(find.descendant(of: row, matching: find.textContaining('Sealed with epic1', findRichText: true)), findsOneWidget);
    });

    testWidgets('waiting for the recipient offers no Finalize', (tester) async {
      await _activity(tester, epic1: true, sealed: true, via: Epic1Via.link, state: TxState.waitingRecipient, method: TxMethod.file);
      await tester.tap(find.byType(TxRow).first);
      await _settle(tester);
      expect(find.text('Cancel payment'), findsOneWidget);
      expect(find.text('Finalize'), findsNothing);
    });

    testWidgets('waiting for the recipient is no file send on Home', (tester) async {
      await _activity(tester, epic1: true, sealed: true, via: Epic1Via.link, state: TxState.waitingRecipient, method: TxMethod.file);
      final st = _container.read(deskProvider);
      expect(st.pendingFiles, st.txs!.where((t) => t.id != 1 && t.method == TxMethod.file && t.state == TxState.waitingRecipient && !t.incoming).length);
      _container.read(deskNavProvider.notifier).reset(DeskRoute.overview);
      await _settle(tester);
      expect(find.text('Sending via epic1 link'), findsOneWidget);
      expect(find.byKey(const ValueKey('home-open-reply')), findsNothing);
    });

    testWidgets('a file send waiting for its answer keeps Finalize', (tester) async {
      await _activity(tester, epic1: true, sealed: false, state: TxState.waitingRecipient, method: TxMethod.file);
      await tester.tap(find.byType(TxRow).first);
      await _settle(tester);
      expect(find.text('Finalize'), findsWidgets);
    });
  });
}
