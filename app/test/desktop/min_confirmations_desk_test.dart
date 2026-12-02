// SPDX-License-Identifier: Apache-2.0
// Settings › Advanced › Confirmations on the desktop: the wallet's minimum confirmations at the
// default 6, each step applied at once and the balance split again, the note below the default,
// the bounds, Reset, a refused count going back, and what a screen reader reads: one number field
// with its value and increase/decrease, the − and + buttons beside it, no second value on the row.
import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

late MockDeskWallet _wallet;
late ProviderContainer _container;

Future<void> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1280, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _wallet = MockDeskWallet(delay: Duration.zero);
  _container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(_wallet)], retry: (_, _) => null);
  addTearDown(_container.dispose);
  await tester.runAsync(() async {
    final n = _container.read(deskProvider.notifier);
    await n.refresh();
    await n.saveSettings(_container.read(deskProvider).settings.copyWith(tourSeen: true));
  });
  _container.read(deskNavProvider.notifier).reset(DeskRoute.settingsReceiving);
  await tester.pumpWidget(UncontrolledProviderScope(container: _container, child: const DeskApp()));
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Finder get _row => find.byKey(const ValueKey('adv-minConfirmations'));
Finder _button(String label) => find.descendant(of: _row, matching: find.byWidgetPredicate((w) => w is EIconButton && w.label == label));
EIconButton _iconButton(WidgetTester tester, String label) => tester.widget<EIconButton>(_button(label));
String _shown(WidgetTester tester) => tester.widget<EditableText>(find.descendant(of: _row, matching: find.byType(EditableText))).controller.text;

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.tap(f);
  await _settle(tester);
}

List<SemanticsNode> _below(SemanticsNode n) {
  final all = <SemanticsNode>[];
  n.visitChildren((c) {
    all..add(c)..addAll(_below(c));
    return true;
  });
  return all;
}

void main() {
  testWidgets('starts at the default 6: Default tag, no Reset, no note', (tester) async {
    await _open(tester);
    expect(_row, findsOneWidget);
    expect(_shown(tester), '6');
    expect(find.descendant(of: _row, matching: find.text(_l.deskSetAdvConfirmationsDefault)), findsOneWidget);
    expect(find.byKey(const ValueKey('adv-minConfirmations-reset')), findsNothing);
    expect(find.byKey(const ValueKey('adv-minConfirmations-note')), findsNothing);
    expect(_container.read(deskProvider).balance!.minConfirmations, 6);
  });

  testWidgets('+ stores 7 at once and the balance counts with it; Reset brings back 6', (tester) async {
    await _open(tester);
    await _tap(tester, _button(_l.deskSetAdvConfirmationsMore));
    expect(_shown(tester), '7');
    expect(await tester.runAsync(_wallet.minimumConfirmations), 7);
    expect(_container.read(deskProvider).balance!.minConfirmations, 7);
    expect(find.byKey(const ValueKey('adv-minConfirmations-note')), findsNothing, reason: 'above the default: no note');
    expect(find.text('Reset to 6'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('adv-minConfirmations-reset')));
    expect(_shown(tester), '6');
    expect(await tester.runAsync(_wallet.minimumConfirmations), 6);
    expect(find.text('Reset to 6'), findsNothing);
  });

  testWidgets('below 6 the note shows and the Overview split moves: the 4-block payment is spendable at 3', (tester) async {
    await _open(tester);
    final before = _container.read(deskProvider).balance!;
    for (var i = 0; i < 3; i++) {
      await _tap(tester, _button(_l.deskSetAdvConfirmationsFewer));
    }
    expect(_shown(tester), '3');
    expect(find.byKey(const ValueKey('adv-minConfirmations-note')), findsOneWidget);
    expect(find.text('Fewer confirmations are faster but less safe.'), findsOneWidget);
    final after = _container.read(deskProvider).balance!;
    expect(after.minConfirmations, 3);
    expect(before.awaitingConfirmation, greaterThan(0));
    expect(after.awaitingConfirmation, 0, reason: 'the 4-block payment no longer confirming');
    expect(after.spendable - before.spendable, before.awaitingConfirmation, reason: 'it moved to spendable');
    expect(after.total, before.total);
    final lunch = _container.read(deskProvider).txs!.firstWhere((t) => t.id == 39);
    expect(lunch.state, TxState.confirmed);
    expect(lunch.confirmationsNeeded, 3);
  });

  testWidgets('bounds: − stops at 1, + stops at 30', (tester) async {
    await _open(tester);
    await tester.runAsync(() => _container.read(deskMinConfirmationsSettingProvider.notifier).set(1));
    await _settle(tester);
    expect(_shown(tester), '1');
    expect(_iconButton(tester, _l.deskSetAdvConfirmationsFewer).onPressed, isNull);
    expect(_iconButton(tester, _l.deskSetAdvConfirmationsMore).onPressed, isNotNull);
    await tester.runAsync(() => _container.read(deskMinConfirmationsSettingProvider.notifier).set(30));
    await _settle(tester);
    expect(_shown(tester), '30');
    expect(_iconButton(tester, _l.deskSetAdvConfirmationsMore).onPressed, isNull);
    final refused = await tester.runAsync(() async {
      try {
        await _wallet.setMinimumConfirmations(31);
        return null;
      } on DeskError catch (e) {
        return e;
      }
    });
    expect(refused, isA<DeskError>());
    expect(await tester.runAsync(_wallet.minimumConfirmations), 30);
  });

  testWidgets('a refused count goes back and says so', (tester) async {
    await _open(tester);
    _wallet.refuseMinConfirmations = true;
    await _tap(tester, _button(_l.deskSetAdvConfirmationsMore));
    expect(_shown(tester), '6');
    expect(_container.read(deskMinConfirmationsSettingProvider).value, 6);
    expect(find.text(_l.deskSetAdvConfirmationsNotSaved), findsOneWidget);
    expect(find.descendant(of: _row, matching: find.text(_l.deskSetAdvConfirmationsDefault)), findsOneWidget);
  });

  testWidgets('a screen reader reads one number field with increase/decrease; − and + sit beside it, the row carries no value', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester);
    final row = tester.getSemantics(_row);
    expect(row.getSemanticsData().flagsCollection.isSlider, isFalse, reason: 'the row is not a second slider');
    expect(row.value, isEmpty, reason: 'the count is read once, on its field');
    final fields = _below(row).where((n) => n.getSemanticsData().flagsCollection.isTextField).toList();
    expect(fields, hasLength(1));
    final field = fields.single;
    final data = field.getSemanticsData();
    expect(data.label, _l.deskSetAdvConfirmations);
    expect(data.value, '6');
    expect(data.increasedValue, '7');
    expect(data.decreasedValue, '5');
    expect(data.hasAction(SemanticsAction.increase), isTrue);
    expect(data.hasAction(SemanticsAction.decrease), isTrue);
    expect(_below(field).where((n) => n.getSemanticsData().flagsCollection.isButton), isEmpty, reason: 'the buttons are not inside the field');
    for (final label in [_l.deskSetAdvConfirmationsFewer, _l.deskSetAdvConfirmationsMore]) {
      final button = _below(row).where((n) => n.label == label && n.getSemanticsData().flagsCollection.isButton).toList();
      expect(button, hasLength(1), reason: label);
      expect(_below(field.parent!).contains(button.single), isTrue, reason: '$label in the same group as the field');
    }
    tester.binding.performSemanticsAction(SemanticsActionEvent(type: SemanticsAction.increase, nodeId: field.id, viewId: tester.view.viewId));
    await _settle(tester);
    expect(_shown(tester), '7');
    expect(await tester.runAsync(_wallet.minimumConfirmations), 7);
    expect(tester.getSemantics(_row).value, isEmpty);
    semantics.dispose();
  });
}
