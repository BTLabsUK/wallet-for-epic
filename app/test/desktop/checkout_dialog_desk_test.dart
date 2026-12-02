// SPDX-License-Identifier: Apache-2.0
// Checkout requests on the desktop (ADR 0068): Approve leads to the wait and the reference, a
// link whose domain cannot be checked is refused (opened or pasted), a new key asks once more,
// the shop's refusal cancels the payment whatever the mailbox did, and an answer that reached
// nobody offers Cancel payment (with no Retry while Tor only cannot reach the shop).
// The wallet is the mock's FakeEpic1.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:epic_wallet/src/checkout_request.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/state.dart';
import 'package:epic_wallet/src/desktop/screens/in_person/checkout_dialog.dart';
import 'package:epic_wallet/src/desktop/screens/in_person/in_person_entry.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/domain_check.dart' show DomainFetch;
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/history/domain_check_book.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/mock_fixtures.dart' show mockTip;
import 'package:epic_wallet/src/net/http_types.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

const _claim = InPersonClaim(domain: 'shop.example', key: 'aa11');
const _link = 'epiccash://invoice/1/abc';
const _mailbox = InPersonRoute(method: 'epicbox', value: 'relay.example.invalid:443');
const _http = InPersonRoute(method: 'http', value: 'https://pay.shop.example/answer');

/// A fetch that answers [status] with an empty file.
DomainFetch _fetch({int status = 200}) =>
    (url, {required timeout, required maxBytes, required followRedirects}) async =>
        HttpBytes(status, Uint8List.fromList(utf8.encode('{}')));

void main() {
  late ProviderContainer container;
  late FakeEpic1 fake;
  late MockDeskWallet mock;
  late DomainFetch fetch;

  setUp(() => fetch = _fetch());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    container = ProviderContainer(
      overrides: [
        checkoutFetchProvider.overrideWithValue((url, {required timeout, required maxBytes, required followRedirects}) =>
            fetch(url, timeout: timeout, maxBytes: maxBytes, followRedirects: followRedirects)),
      ],
    );
    addTearDown(container.dispose);
    await tester.runAsync(() => container.read(deskProvider.notifier).refresh());
    mock = container.read(deskApiProvider) as MockDeskWallet;
    fake = mock.epic1Fake
      ..inPersonClaim = _claim
      // Ten blocks left before the request's cutoff.
      ..inPersonCutoff = BigInt.from(mockTip + 10);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          home: const Scaffold(body: Text('page')),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> frames(WidgetTester tester, {int n = 10}) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }

  BuildContext page(WidgetTester tester) => tester.element(find.text('page'));

  Future<void> open(WidgetTester tester) async {
    unawaited(openDeskInvoiceLink(page(tester), _link));
    await frames(tester);
  }

  /// Types the password and approves.
  Future<void> approve(WidgetTester tester) async {
    await tester.enterText(find.byKey(deskCheckoutPasswordKey), 'secret');
    await tester.pump();
    await tester.tap(find.byKey(deskCheckoutApproveKey));
    await frames(tester, n: 20);
  }

  testWidgets('a checked domain: the review, Approve, the wait, then the reference', (tester) async {
    await pump(tester);
    final hold = fake.inPersonPostHold = Completer<void>();
    await open(tester);
    expect(find.text(_l.deskCoRequestedBy('shop.example')), findsOneWidget);
    expect(find.text(_l.deskCoDomainChecked), findsOneWidget);
    expect(find.text(_l.deskCoExpiresIn(10)), findsOneWidget);
    expect(find.text(_l.deskCoShopCompletes), findsNothing);
    await approve(tester);
    expect(fake.calls, contains('inPersonPay'));
    // The answer is on its way: no reference yet.
    expect(find.text(_l.deskCoReference('4821')), findsNothing);
    expect(find.byKey(deskCheckoutCancelPaymentKey), findsNothing);
    hold.complete();
    await frames(tester);
    expect(find.text(_l.deskCoApproved('shop.example')), findsOneWidget);
    expect(find.text(_l.deskCoReference('4821')), findsOneWidget);
    expect(find.text(_l.deskCoShopCompletes), findsOneWidget);
    expect(fake.checkoutLog.book.requesters['shop.example'], 'aa11');
    await close(tester);
  });

  testWidgets('while the link is read: the busy dialog, no second read, gone with the review', (tester) async {
    await pump(tester);
    final hold = fake.inPersonReadHold = Completer<void>();
    unawaited(openDeskInvoiceLink(page(tester), _link));
    // A quick read shows nothing.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(deskInPersonReadBusyKey), findsNothing);
    await frames(tester, n: 3);
    expect(find.byKey(deskInPersonReadBusyKey), findsOneWidget);
    expect(find.text(_l.workChecking), findsOneWidget);
    // A second link, a pasted one and Esc while the first is read: none does anything.
    unawaited(openDeskInvoiceLink(page(tester), _link));
    unawaited(openDeskInPersonText(page(tester), _link));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await frames(tester, n: 4);
    expect(find.byKey(deskInPersonReadBusyKey), findsOneWidget);
    expect(fake.calls.where((c) => c == 'inPersonRead'), hasLength(1));
    hold.complete();
    await frames(tester);
    expect(find.byKey(deskInPersonReadBusyKey), findsNothing);
    expect(find.text(_l.deskCoRequestedBy('shop.example')), findsOneWidget);
    expect(find.byKey(deskCheckoutApproveKey), findsOneWidget);
    await close(tester);
  });

  testWidgets('a link whose domain cannot be checked is not opened, and says why', (tester) async {
    fetch = _fetch(status: 404);
    await pump(tester);
    await open(tester);
    expect(find.text(_l.deskCoNotOpened), findsOneWidget);
    expect(find.text(_l.deskCoWhyNotChecked('shop.example')), findsOneWidget);
    expect(find.byKey(deskCheckoutApproveKey), findsNothing);
    await close(tester);
  });

  testWidgets('a test network request on a mainnet wallet says it is for another network', (tester) async {
    await pump(tester);
    // LEPIC reads it as an unreadable code; its network byte (1, floonet) says why.
    fake.inPersonLinkCode = Uint8List.fromList([0x89, 0x45, 0x53, 0x4c, 1, 1, 4, 0x12]);
    await open(tester);
    expect(find.text(_l.deskCoNotOpened), findsOneWidget);
    expect(find.text(_l.deskE1ErrCodeWrongNetwork), findsOneWidget);
    expect(find.text(_l.deskCoWhyBadLink), findsNothing);
    await close(tester);
  });

  testWidgets('a pasted link is a link: not opened without a checked domain', (tester) async {
    fetch = _fetch(status: 404);
    await pump(tester);
    unawaited(openDeskInPersonText(page(tester), _link));
    await frames(tester);
    expect(find.text(_l.deskCoNotOpened), findsOneWidget);
    expect(find.byKey(deskCheckoutCautionKey), findsNothing);
    await close(tester);
  });

  testWidgets('a new key: the warning, and Approve asks once more; Decline there pays nothing', (tester) async {
    await pump(tester);
    await fake.checkoutLog.markCheckout('earlier', const CheckoutMark(domain: 'shop.example'), key: 'bb22');
    await open(tester);
    expect(find.byKey(deskCheckoutKeyChangedKey), findsOneWidget);
    await tester.enterText(find.byKey(deskCheckoutPasswordKey), 'secret');
    await tester.tap(find.byKey(deskCheckoutApproveKey));
    await frames(tester);
    expect(find.text(_l.deskCoKeyChangedConfirm), findsOneWidget);
    await tester.tap(find.text(_l.deskCoDecline).last);
    await frames(tester);
    expect(fake.calls, isNot(contains('inPersonPay')));
    await tester.tap(find.byKey(deskCheckoutApproveKey));
    await frames(tester);
    await tester.tap(find.byKey(deskCheckoutKeyChangedConfirmKey));
    await frames(tester, n: 20);
    expect(fake.calls, contains('inPersonPay'));
    expect(fake.checkoutLog.book.requesters['shop.example'], 'aa11');
    await close(tester);
  });

  testWidgets('the mailbox took the answer and the shop refused it: Refused, and the payment cancelled', (tester) async {
    await pump(tester);
    fake.inPersonRoutes = const [
      InPersonRoutePost(route: _mailbox, outcome: InPersonRouteOutcome.accepted),
      InPersonRoutePost(route: _http, outcome: InPersonRouteOutcome.refused, reason: 'expired'),
    ];
    await open(tester);
    await approve(tester);
    expect(find.text(_l.deskCoRefusedTitle), findsOneWidget);
    expect(find.text(_l.deskCoRefusedExpired), findsOneWidget);
    expect(find.text(_l.deskCoReference('4821')), findsNothing);
    expect(mock.cancelledTxIds, isNotEmpty);
    expect(fake.checkoutLog.book.checkouts.values.single.why, 'expired');
    await close(tester);
  });

  testWidgets('an answer that reached nobody: Retry, Close and Cancel payment', (tester) async {
    await pump(tester);
    fake.inPersonRoutes = const [
      InPersonRoutePost(route: _mailbox, outcome: InPersonRouteOutcome.failed),
      InPersonRoutePost(route: _http, outcome: InPersonRouteOutcome.failed, reason: 'unreachable'),
    ];
    await open(tester);
    await approve(tester);
    expect(find.text(_l.deskIpPostFailed), findsOneWidget);
    expect(find.text(_l.commonRetry), findsOneWidget);
    expect(find.text(_l.commonClose), findsOneWidget);
    expect(mock.cancelledTxIds, isEmpty);
    await tester.tap(find.byKey(deskCheckoutCancelPaymentKey));
    await frames(tester, n: 20);
    expect(mock.cancelledTxIds, isNotEmpty);
    expect(find.text(_l.deskCoCancelled), findsOneWidget);
    await close(tester);
  });

  testWidgets('Tor only and a shop with no Tor route: said plainly, no Retry, Cancel payment', (tester) async {
    await pump(tester);
    fake.inPersonRoutes = const [
      InPersonRoutePost(route: _mailbox, outcome: InPersonRouteOutcome.failed),
      InPersonRoutePost(route: _http, outcome: InPersonRouteOutcome.failed, reason: inPersonTorExpected),
    ];
    await open(tester);
    await approve(tester);
    expect(find.text(_l.deskCoTorOnly), findsOneWidget);
    expect(find.text(_l.commonRetry), findsNothing);
    await tester.tap(find.byKey(deskCheckoutCancelPaymentKey));
    await frames(tester, n: 20);
    expect(mock.cancelledTxIds, isNotEmpty);
    expect(find.text(_l.deskCoCancelled), findsOneWidget);
    await close(tester);
  });
}
