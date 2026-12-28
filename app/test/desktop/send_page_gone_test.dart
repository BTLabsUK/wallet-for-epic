// SPDX-License-Identifier: Apache-2.0
// A payment runs and something wants its page: a notice's View waits for the payment, and when the
// app closes the page all the same (a lock, another place) the end of the payment is still told.
// Send never opens again with the form of a payment that was made or that waits in Activity.
import 'dart:async';

import 'package:epic_wallet/src/desktop/app/desk_app.dart';
import 'package:epic_wallet/src/desktop/app/system_notice.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/transfer/send_screen.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'review_password.dart';

final _l = englishStrings;
const _to = 'esXyz1234567890abcdefghijk@box.epic.invalid';

class _Notifier extends DeskSystemNotifier {
  void Function(String? payload)? tap;

  @override
  Future<bool> show({required String title, required String body, required String payload, required String openLabel}) async => true;

  @override
  set onTap(void Function(String? payload)? run) => tap = run;
}

/// Its send runs until the test ends it.
class _Wallet extends MockDeskWallet {
  _Wallet() : super(delay: Duration.zero);
  final end = Completer<SendResult?>();
  final asked = <SendRequest>[];

  /// The password check waits for it, when set.
  Completer<void>? check;

  @override
  Future<bool> checkPassword(String password) async {
    await check?.future;
    return super.checkPassword(password);
  }

  @override
  Future<SendResult> send(SendRequest request) async {
    asked.add(request);
    return await end.future ?? await super.send(request);
  }

  /// The lock waits for the send, as in the real wallet.
  @override
  Future<void> lock() async {
    if (asked.isNotEmpty) await end.future;
    await super.lock();
  }
}

void main() {
  late _Wallet wallet;
  late _Notifier notifier;
  late ProviderContainer c;

  Future<void> settle(WidgetTester t) async {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    for (var i = 0; i < 15; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  /// The app on Send, its review confirmed, the payment running.
  /// With [check]: its password still being checked, nothing sent yet.
  Future<void> paying(WidgetTester t, {Completer<void>? check}) async {
    t.view.physicalSize = const Size(1280, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    wallet = _Wallet()..check = check;
    notifier = _Notifier();
    c = ProviderContainer(
      overrides: [deskApiProvider.overrideWithValue(wallet), deskSystemNotifierProvider.overrideWithValue(notifier)],
      retry: (_, _) => null,
    );
    addTearDown(c.dispose);
    await t.runAsync(() async {
      final n = c.read(deskProvider.notifier);
      await n.refresh();
      await n.saveSettings(c.read(deskProvider).settings.copyWith(tourSeen: true));
    });
    c.read(deskNavProvider.notifier).reset(DeskRoute.send, const SendArgs(step: SendStep.review, recipient: _to, amount: '1', epicboxHealth: ServiceHealth.ok));
    await t.pumpWidget(UncontrolledProviderScope(container: c, child: const DeskApp()));
    await settle(t);
    await enterReviewPassword(t);
    await t.tap(find.text('Send 1.0\u00a0EPIC'));
    await settle(t);
    expect(wallet.asked, hasLength(check == null ? 1 : 0));
  }

  List<String> fields(WidgetTester t) => [for (final f in t.widgetList<EditableText>(find.byType(EditableText))) f.controller.text];

  Future<List<String>> formAgain(WidgetTester t) async {
    c.read(deskNavProvider.notifier).go(DeskRoute.overview);
    await settle(t);
    c.read(deskNavProvider.notifier).go(DeskRoute.send);
    await settle(t);
    return fields(t);
  }

  /// The notice stands over an emptied form, and Review sends nothing more.
  Future<void> notOfferedAgain(WidgetTester t) async {
    expect(find.text(_l.deskSendNotConfirmed), findsOneWidget);
    expect(fields(t), isNot(contains(_to)));
    expect(fields(t), isNot(contains('1')));
    await t.tap(find.text(_l.deskSendReview).last, warnIfMissed: false);
    await settle(t);
    expect(find.text(_l.deskSendReviewTitle), findsNothing);
    expect(find.text(_l.deskSendNotConfirmed), findsOneWidget);
    expect(wallet.asked, hasLength(1));
    expect(await formAgain(t), isNot(contains(_to)));
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
    expect(t.takeException(), isNull);
  }

  testWidgets("a payment arrives and its notice is opened during a send: the send's page stays until the send ended", (t) async {
    await paying(t);
    final payment = c.read(deskProvider).txs!.first.id;
    notifier.tap!('$payment');
    await settle(t);
    expect(c.read(deskNavProvider).route, DeskRoute.send);

    wallet.end.complete(null);
    await settle(t);
    expect(find.byKey(const ValueKey('payment-sent')), findsOneWidget);
    // The modal is a dialog too: the notice's place opens once it is closed.
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump(const Duration(seconds: 3));
    await settle(t);
    expect(c.read(deskNavProvider).route, DeskRoute.activity);
    expect(c.read(deskNavProvider).arg, payment);
    await end(t);
  });

  testWidgets('the page went during the send: Payment sent is told, and Send opens empty', (t) async {
    await paying(t);
    c.read(deskNavProvider.notifier).go(DeskRoute.activity);
    await settle(t);
    wallet.end.complete(null);
    await settle(t);
    expect(find.descendant(of: find.byType(NoticeCard), matching: find.text(_l.deskPaySentTitle)), findsOneWidget);
    expect(await formAgain(t), isNot(contains(_to)));
    await end(t);
  });

  testWidgets('the page went during a send that failed: the reason is told, and Send has the form', (t) async {
    await paying(t);
    c.read(deskNavProvider.notifier).go(DeskRoute.activity);
    await settle(t);
    wallet.end.complete(const SendFailed('No answer from the recipient.'));
    await settle(t);
    expect(find.textContaining('No answer from the recipient.'), findsOneWidget);
    expect(await formAgain(t), contains(_to));
    await end(t);
  });

  testWidgets('a send that may wait in Activity: Send does not open with its form again', (t) async {
    await paying(t);
    wallet.end.complete(SendFailed.l10n((l) => l.deskSendNotConfirmed, inActivity: true));
    await settle(t);
    await notOfferedAgain(t);
    await end(t);
  });

  testWidgets('the review went and the send ended with an error: the same payment is not offered again', (t) async {
    await paying(t);
    deskNavigatorKey.currentState!.pop();
    await settle(t);
    wallet.end.completeError(StateError('x'));
    await settle(t);
    await notOfferedAgain(t);
    await end(t);
  });

  testWidgets('the page went while the password was checked: a send that went through leaves no form', (t) async {
    final check = Completer<void>();
    await paying(t, check: check);
    c.read(deskNavProvider.notifier).go(DeskRoute.activity);
    await settle(t);
    check.complete();
    await settle(t);
    expect(wallet.asked, hasLength(1));
    wallet.end.complete(null);
    await settle(t);
    expect(await formAgain(t), isNot(contains(_to)));
    await end(t);
  });

  testWidgets('the page went while the password was checked: a send that failed keeps the form', (t) async {
    final check = Completer<void>();
    await paying(t, check: check);
    c.read(deskNavProvider.notifier).go(DeskRoute.activity);
    await settle(t);
    check.complete();
    await settle(t);
    wallet.end.complete(const SendFailed('No answer from the recipient.'));
    await settle(t);
    expect(await formAgain(t), contains(_to));
    await end(t);
  });

  testWidgets('a lock waits for the send, then Unlock says how it ended', (t) async {
    await paying(t);
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyL);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(t);
    expect(c.read(deskNavProvider).route, DeskRoute.send);
    wallet.end.complete(const SendFailed('No answer from the recipient.'));
    await settle(t);
    await settle(t);
    expect(c.read(deskNavProvider).route, DeskRoute.unlock);
    expect(find.textContaining('No answer from the recipient.'), findsOneWidget);
    await end(t);
  });
}
