// SPDX-License-Identifier: Apache-2.0
// Checkout requests (ADR 0068): the invoice link's routing and length, the verdict for each
// result and source, the domain file's fetch, the key-change warning and its confirm, the
// caution, a refused link (opened or pasted), a shop's refusal (no cancel, Recover coins offered)
// whatever the mailbox did, and an answer that reached nobody (Retry, or Tor only) with Cancel
// payment, which the core refuses plainly and which asks Recover coins.
// The wallet is FakeEpic1.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:epic_wallet/src/checkout_request.dart';
import 'package:epic_wallet/src/domain_check.dart' show DomainFetch, domainFileMaxBytes, domainFileTooLarge;
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/history/domain_check_book.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/net/http_types.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/scan/incoming_link.dart' show linkTooLong;
import 'package:epic_wallet/src/scan/scan_checks.dart' show CodeOrigin;
import 'package:epic_wallet/src/ui/cancel_dialog.dart' show cancelForSureKey, cancelKeepKey;
import 'package:epic_wallet/src/ui/in_person/checkout_words.dart';
import 'package:epic_wallet/src/ui/in_person/in_person_entry.dart';
import 'package:epic_wallet/src/ui/in_person/in_person_screens.dart';
import 'package:epic_wallet/src/ui/kit/kit_button.dart';
import 'package:epic_wallet/src/ui/scan_route.dart' show openEpic1Text;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/send_pin.dart';

final _l = englishStrings;

const _claim = InPersonClaim(domain: 'shop.example', key: 'aa11');
const _checked = InPersonDomainCheck(state: InPersonDomainState.checked, domain: 'shop.example');
const _refused = InPersonDomainCheck(state: InPersonDomainState.refused, reason: 'key_mismatch');
const _unsigned = InPersonDomainCheck(state: InPersonDomainState.unsigned);
const _link = 'epiccash://invoice/1/abc';

const _mailboxRoute = InPersonRoute(method: 'epicbox', value: 'relay.example.invalid:443');
const _httpRoute = InPersonRoute(method: 'http', value: 'https://pay.shop.example/answer');

class _Open extends SessionNotifier {
  _Open(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

class _Mainnet extends WalletConfigNotifier {
  @override
  WalletConfig? build() => mainnetPreset.config(dataDir: '/fake/wallets/mainnet', nodeUrl: mainnetPreset.nodeUrl);
}

/// A fetch that answers [status] with [body], or throws [error].
DomainFetch _fetch({int status = 200, String body = '{}', Object? error, List<Uri>? asked}) =>
    (url, {required timeout, required maxBytes, required followRedirects}) async {
      asked?.add(url);
      expect(followRedirects, isFalse);
      expect(maxBytes, domainFileMaxBytes);
      if (error != null) throw error;
      return HttpBytes(status, Uint8List.fromList(utf8.encode(body)));
    };

void main() {
  group('links', () {
    test('an invoice link is told apart by its scheme, in any case', () {
      expect(looksLikeInvoiceLink('epiccash://invoice/1/abc'), isTrue);
      expect(looksLikeInvoiceLink('  EPICCASH://Invoice/1/abc'), isTrue);
      expect(looksLikeInvoiceLink('epiccash://pair/abc'), isFalse);
      expect(looksLikeInvoiceLink('epiccash://device-link/abc'), isFalse);
      expect(looksLikeInvoiceLink('epic:esabc'), isFalse);
    });

    test('a request for the other network is told apart by its network byte', () {
      Uint8List code(int network) => Uint8List.fromList([0x89, 0x45, 0x53, 0x4c, 1, network, 4, 0x12]);
      expect(invoiceCodeForOtherNetwork(code(1), Chain.mainnet), isTrue);
      expect(invoiceCodeForOtherNetwork(code(0), Chain.floonet), isTrue);
      expect(invoiceCodeForOtherNetwork(code(0), Chain.mainnet), isFalse);
      expect(invoiceCodeForOtherNetwork(code(1), Chain.floonet), isFalse);
      expect(invoiceCodeForOtherNetwork(code(1), null), isFalse);
      expect(invoiceCodeForOtherNetwork(Uint8List.fromList([1, 2, 3, 4, 5, 1]), Chain.mainnet), isFalse);
      expect(invoiceCodeForOtherNetwork(null, Chain.mainnet), isFalse);
    });

    test('an invoice link may be 8 KiB; any other link 4096 characters', () {
      final invoice = 'epiccash://invoice/1/${'a' * 6000}';
      expect(linkTooLong(invoice), isFalse);
      expect(linkTooLong('epiccash://invoice/1/${'a' * 8200}'), isTrue);
      expect(linkTooLong('epic:${'a' * 6000}'), isTrue);
      expect(linkTooLong('epic:${'a' * 4000}'), isFalse);
    });
  });

  group('verdict', () {
    CheckoutVerdict v(CheckoutSource s, InPersonClaim? claim, InPersonDomainCheck? check, {String? known}) =>
        checkoutVerdict(source: s, claim: claim, check: check, knownKey: known);

    test('checked: reviewed with the domain from a link and from a scan', () {
      for (final s in CheckoutSource.values) {
        final open = v(s, _claim, _checked) as CheckoutOpen;
        expect(open.domain, 'shop.example');
        expect(open.key, 'aa11');
        expect(open.caution, isFalse);
        expect(open.keyChanged, isFalse);
      }
    });

    test('no claim: a link is refused, a scan shows the caution', () {
      expect((v(CheckoutSource.link, null, null) as CheckoutRefused).why, CheckoutRefusal.noClaim);
      expect((v(CheckoutSource.link, _claim, _unsigned) as CheckoutRefused).why, CheckoutRefusal.noClaim);
      expect((v(CheckoutSource.scan, null, null) as CheckoutOpen).caution, isTrue);
      expect((v(CheckoutSource.scan, _claim, _unsigned) as CheckoutOpen).caution, isTrue);
    });

    test('the file not fetched: a link is refused naming the domain, a scan shows the caution', () {
      final refused = v(CheckoutSource.link, _claim, null) as CheckoutRefused;
      expect(refused.why, CheckoutRefusal.notChecked);
      expect(refused.domain, 'shop.example');
      expect((v(CheckoutSource.scan, _claim, null) as CheckoutOpen).caution, isTrue);
    });

    test('a false claim is refused from a link and from a scan', () {
      for (final s in CheckoutSource.values) {
        final refused = v(s, _claim, _refused) as CheckoutRefused;
        expect(refused.why, CheckoutRefusal.falseClaim);
        expect(refused.reason, 'key_mismatch');
      }
    });

    test('a domain that signed with another key: the warning; the same key in any case is none', () {
      expect((v(CheckoutSource.link, _claim, _checked, known: 'bb22') as CheckoutOpen).keyChanged, isTrue);
      expect((v(CheckoutSource.link, _claim, _checked, known: 'AA11') as CheckoutOpen).keyChanged, isFalse);
    });

    test('the refusal words name the domain', () {
      expect(checkoutRefusalWords(_l, const CheckoutRefused(CheckoutRefusal.noClaim)), _l.deskCoWhyNoClaim);
      expect(
        checkoutRefusalWords(_l, const CheckoutRefused(CheckoutRefusal.notChecked, domain: 'shop.example')),
        _l.deskCoWhyNotChecked('shop.example'),
      );
      expect(
        checkoutRefusalWords(_l, const CheckoutRefused(CheckoutRefusal.falseClaim, domain: 'shop.example')),
        _l.deskCoWhyFalseClaim('shop.example'),
      );
    });

    test("a shop's refusal reason in plain words; an unknown one has its own", () {
      expect(checkoutRouteRefusalWords(_l, 'already_finalized'), _l.deskCoRefusedFinalized);
      expect(checkoutRouteRefusalWords(_l, 'expired'), _l.deskCoRefusedExpired);
      expect(checkoutRouteRefusalWords(_l, 'inputs_spent'), _l.deskCoRefusedSpent);
      expect(checkoutRouteRefusalWords(_l, 'bad_answer'), _l.deskCoRefusedBad);
      expect(checkoutRouteRefusalWords(_l, 'cancelled'), _l.deskCoRefusedCancelled);
      expect(_l.deskCoRefusedCancelled, isNot(_l.deskCoRefusedOther));
      expect(checkoutRouteRefusalWords(_l, 'something_new'), _l.deskCoRefusedOther);
      expect(checkoutRouteRefusalWords(_l, null), _l.deskCoRefusedOther);
    });

    test('an expiry cancel is told apart', () {
      expect(isExpiryCancel(CancelReason.expiry), isTrue);
      expect(isExpiryCancel(CancelReason.expiryNotMined), isTrue);
      expect(isExpiryCancel(CancelReason.expiryRefused), isTrue);
      expect(isExpiryCancel(CancelReason.expiryReorged), isTrue);
      expect(isExpiryCancel(null), isFalse);
    });
  });

  group('domain file', () {
    late FakeEpic1 wallet;
    final code = [1, 2, 3];

    setUp(() => wallet = FakeEpic1());

    test('fetched over https from the well-known path, then judged by the core', () async {
      final asked = <Uri>[];
      final check = await checkRequestDomain(wallet, code, _claim, fetch: _fetch(asked: asked));
      expect(asked.single.toString(), 'https://shop.example/.well-known/epic-wallet.json');
      expect(check?.state, InPersonDomainState.checked);
      expect(wallet.calls, contains('inPersonRequestVerify'));
    });

    test('a redirect, a missing file or no answer: not checked, nothing judged', () async {
      expect(await checkRequestDomain(wallet, code, _claim, fetch: _fetch(status: 302)), isNull);
      expect(await checkRequestDomain(wallet, code, _claim, fetch: _fetch(status: 404)), isNull);
      expect(await checkRequestDomain(wallet, code, _claim, fetch: _fetch(error: const NetError('down'))), isNull);
      expect(wallet.calls, isNot(contains('inPersonRequestVerify')));
    });

    test('a file over 4 KiB is refused as the core refuses one', () async {
      final big = await checkRequestDomain(wallet, code, _claim, fetch: _fetch(error: const NetTooLarge(domainFileMaxBytes)));
      expect(big?.state, InPersonDomainState.refused);
      expect(big?.reason, domainFileTooLarge);
      final long = await checkRequestDomain(wallet, code, _claim, fetch: _fetch(body: 'x' * (domainFileMaxBytes + 1)));
      expect(long?.state, InPersonDomainState.refused);
    });

    test("the key kept on approval; the next request with another key is warned", () async {
      final info = InPersonCodeInfo(
        slateId: 's',
        stage: InPersonStage.request,
        amount: BigInt.one,
        ttlCutoff: BigInt.from(100),
        claim: _claim,
      );
      final first = await verifyCheckout(wallet, code, info, CheckoutSource.link, fetch: _fetch()) as CheckoutOpen;
      expect(first.keyChanged, isFalse);
      await markCheckoutPaid(wallet, 'slate-1', first);
      expect(wallet.checkoutLog.book.requesters['shop.example'], 'aa11');
      expect(wallet.checkoutLog.book.checkouts['slate-1']?.domain, 'shop.example');
      final other = InPersonCodeInfo(
        slateId: 's2',
        stage: InPersonStage.request,
        amount: BigInt.one,
        ttlCutoff: BigInt.from(100),
        claim: const InPersonClaim(domain: 'shop.example', key: 'bb22'),
      );
      final second = await verifyCheckout(wallet, code, other, CheckoutSource.link, fetch: _fetch()) as CheckoutOpen;
      expect(second.keyChanged, isTrue);
      await markCheckoutRefused(wallet, 'slate-1', 'expired');
      expect(wallet.checkoutLog.book.checkouts['slate-1']?.refused, isTrue);
      expect(wallet.checkoutLog.book.checkouts['slate-1']?.domain, 'shop.example');
    });

    test('the answer goes to the first direct route; in Tor only to its first tor route', () {
      final info = InPersonCodeInfo(
        slateId: 's',
        stage: InPersonStage.request,
        amount: BigInt.one,
        ttlCutoff: BigInt.from(100),
        mailbox: const Epic1Host(host: 'relay.example.invalid', port: 443),
        direct: const [
          InPersonRoute(method: 'http', value: 'https://pay.shop.example/answer'),
          InPersonRoute(method: 'tor', value: 'http://abc.onion/answer'),
        ],
      );
      expect(isCheckout(info), isTrue);
      expect(checkoutAnswerHost(info), 'pay.shop.example');
      expect(checkoutAnswerHost(info, torOnly: true), 'abc.onion');
      final plain = InPersonCodeInfo(
        slateId: 's',
        stage: InPersonStage.request,
        amount: BigInt.one,
        ttlCutoff: BigInt.from(100),
        mailbox: const Epic1Host(host: 'relay.example.invalid', port: 443),
      );
      expect(isCheckout(plain), isFalse);
      expect(checkoutAnswerHost(plain), 'relay.example.invalid');
    });
  });

  group('phone review', () {
    late _StaleList session;
    late FakeEpic1 fake;
    late DomainFetch fetch;

    setUp(() {
      session = _StaleList();
      fake = session.epic1Fake;
      fake.inPersonClaim = _claim;
      // The fake node's tip is 2500000: the request has ten blocks left.
      fake.inPersonCutoff = BigInt.from(2500010);
      // The wallet stores the payment, as LEPIC does, so Cancel payment finds it. The answer is
      // signed: the core refuses its plain cancel and only a recovery ends it.
      fake.onPaid = (slateId, amount) {
        session.transactionsValue.add(fakeTx(
          id: 900,
          slateId: slateId,
          kind: TxKind.sent,
          status: TxStatus.awaitingRecipient,
          amountDebited: amount,
          cancellable: true,
          flow: TxFlow.invoice,
          needsSpendBack: true,
          recoverable: true,
        ));
        return 900;
      };
      fetch = _fetch();
    });

    Future<void> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 4800);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      allowPinCheck(session);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            secretStoreProvider.overrideWithValue(sendPinStore()),
            sessionProvider.overrideWith(() => _Open(session)),
            walletConfigProvider.overrideWith(_Mainnet.new),
            countedConfirmationsProvider.overrideWithValue(BigInt.from(10)),
            checkoutFetchProvider.overrideWithValue((url, {required timeout, required maxBytes, required followRedirects}) =>
                fetch(url, timeout: timeout, maxBytes: maxBytes, followRedirects: followRedirects)),
          ],
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: Consumer(builder: (_, _, _) => const Text('home'))),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> frames(WidgetTester tester, {int n = 6}) async {
      for (var i = 0; i < n; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    }

    BuildContext home(WidgetTester tester) => tester.element(find.text('home'));
    WidgetRef homeRef(WidgetTester tester) => tester.element(find.byType(Consumer)) as WidgetRef;

    /// Recover coins? is up: it is the details' confirmation; recover.
    Future<void> confirmRecover(WidgetTester tester) async {
      expect(find.text(_l.txDetailsRecoverTitle), findsOneWidget);
      await tester.tap(find.byKey(cancelForSureKey));
      await frames(tester);
    }

    /// Opens the link, approves it and answers the PIN.
    Future<void> approve(WidgetTester tester) async {
      openInvoiceLink(home(tester), _link);
      await frames(tester);
      await tester.tap(find.byKey(checkoutApproveKey));
      await frames(tester);
      await answerPin(tester, settle: false);
      await frames(tester);
    }

    testWidgets('a link of a checked domain: the review, Approve, the shop took it, Reference', (tester) async {
      await pump(tester);
      openInvoiceLink(home(tester), _link);
      await frames(tester);
      expect(find.text(_l.deskCoTitle), findsOneWidget);
      expect(find.text(_l.deskCoRequestedBy('shop.example')), findsOneWidget);
      expect(find.text(_l.deskCoDomainChecked), findsOneWidget);
      expect(find.text(_l.deskCoApproveOnlyAt('shop.example')), findsOneWidget);
      // Said once the shop took the answer, not before.
      expect(find.text(_l.deskCoShopCompletes), findsNothing);
      expect(find.text(_l.deskCoExpiresIn(10)), findsOneWidget);
      expect(find.byKey(checkoutCautionKey), findsNothing);
      expect(find.byKey(checkoutKeyChangedKey), findsNothing);
      await tester.tap(find.byKey(checkoutApproveKey));
      await frames(tester);
      await answerPin(tester, settle: false);
      await frames(tester);
      expect(fake.calls, containsAllInOrder(['inPersonLinkParse', 'inPersonRead', 'inPersonRequestVerify', 'inPersonPay', 'inPersonPost']));
      expect(find.text(_l.deskCoApproved('shop.example')), findsOneWidget);
      expect(find.text(_l.deskCoReference('4821')), findsOneWidget);
      expect(find.text(_l.deskCoShopCompletes), findsOneWidget);
      expect(fake.checkoutLog.book.requesters['shop.example'], 'aa11');
      await close(tester);
    });

    testWidgets('while the link is read: the busy dialog, no second read, gone with the review', (tester) async {
      await pump(tester);
      final hold = fake.inPersonReadHold = Completer<void>();
      openInvoiceLink(home(tester), _link);
      // A quick read shows nothing.
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(inPersonReadBusyKey), findsNothing);
      await frames(tester, n: 3);
      expect(find.byKey(inPersonReadBusyKey), findsOneWidget);
      expect(find.text(_l.workChecking), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      // A second link, and Back, while the first is read: neither does anything.
      openInvoiceLink(home(tester), _link);
      await tester.binding.handlePopRoute();
      await frames(tester, n: 4);
      expect(find.byKey(inPersonReadBusyKey), findsOneWidget);
      expect(fake.calls.where((c) => c == 'inPersonRead'), hasLength(1));
      expect(fake.calls.where((c) => c == 'inPersonLinkParse'), hasLength(1));
      hold.complete();
      await frames(tester);
      expect(find.byKey(inPersonReadBusyKey), findsNothing);
      expect(find.text(_l.deskCoRequestedBy('shop.example')), findsOneWidget);
      expect(find.byKey(checkoutApproveKey), findsOneWidget);
      // The read is over: the next link is read.
      fake.inPersonReadHold = null;
      Navigator.of(tester.element(find.byKey(checkoutApproveKey))).pop();
      await frames(tester);
      openInvoiceLink(home(tester), _link);
      await frames(tester);
      expect(fake.calls.where((c) => c == 'inPersonRead'), hasLength(2));
      await close(tester);
    });

    testWidgets('a pasted link whose domain cannot be checked is not opened: a paste is a link', (tester) async {
      fetch = _fetch(status: 404);
      await pump(tester);
      unawaited(openEpic1Text(home(tester), homeRef(tester), _link));
      await frames(tester);
      expect(find.text(_l.deskCoNotOpened), findsOneWidget);
      expect(find.text(_l.deskCoWhyNotChecked('shop.example')), findsOneWidget);
      expect(find.byKey(checkoutCautionKey), findsNothing);
      await close(tester);
    });

    testWidgets('the same link read by the camera opens with the caution', (tester) async {
      fetch = _fetch(status: 404);
      await pump(tester);
      unawaited(openEpic1Text(home(tester), homeRef(tester), _link, origin: CodeOrigin.qr));
      await frames(tester);
      expect(find.byKey(checkoutCautionKey), findsOneWidget);
      expect(find.text(_l.deskCoNotOpened), findsNothing);
      await close(tester);
    });

    testWidgets('an expired request: said so, nothing to approve', (tester) async {
      fake.inPersonCutoff = BigInt.from(1030);
      await pump(tester);
      openInvoiceLink(home(tester), _link);
      await frames(tester);
      expect(find.text(_l.deskCoExpired), findsOneWidget);
      expect(tester.widget<KitButton>(find.byKey(checkoutApproveKey)).onPressed, isNull);
      await close(tester);
    });

    testWidgets('an expired link whose domain cannot be checked: said expired, not "try again"', (tester) async {
      fake.inPersonCutoff = BigInt.from(1030);
      fetch = _fetch(status: 404);
      await pump(tester);
      openInvoiceLink(home(tester), _link);
      await frames(tester);
      expect(find.text(_l.deskCoExpired), findsOneWidget);
      expect(find.text(_l.deskCoNotOpened), findsNothing);
      expect(fake.calls, isNot(contains('inPersonPay')));
      await close(tester);
    });

    testWidgets('a new key: the warning, and Approve asks once more; Decline there pays nothing', (tester) async {
      await fake.checkoutLog.markCheckout('earlier', const CheckoutMark(domain: 'shop.example'), key: 'bb22');
      await pump(tester);
      openInvoiceLink(home(tester), _link);
      await frames(tester);
      expect(find.byKey(checkoutKeyChangedKey), findsOneWidget);
      expect(find.text(_l.deskCoKeyChanged('shop.example')), findsOneWidget);
      await tester.tap(find.byKey(checkoutApproveKey));
      await frames(tester);
      expect(find.text(_l.deskCoKeyChangedConfirm), findsOneWidget);
      await tester.tap(find.text(_l.deskCoDecline).last);
      await frames(tester);
      expect(fake.calls, isNot(contains('inPersonPay')));
      // Asked again, confirmed: the payment goes and the new key is kept.
      await tester.tap(find.byKey(checkoutApproveKey));
      await frames(tester);
      await tester.tap(find.byKey(checkoutKeyChangedConfirmKey));
      await frames(tester);
      await answerPin(tester, settle: false);
      await frames(tester);
      expect(fake.calls, contains('inPersonPay'));
      expect(fake.checkoutLog.book.requesters['shop.example'], 'aa11');
      await close(tester);
    });

    testWidgets('a pasted request whose domain cannot be checked: the caution, no domain shown', (tester) async {
      fetch = _fetch(error: const NetError('down'));
      await pump(tester);
      openInvoiceLink(home(tester), _link, source: CheckoutSource.scan);
      await frames(tester);
      expect(find.byKey(checkoutCautionKey), findsOneWidget);
      expect(find.text(_l.deskCoUnknownRequester), findsOneWidget);
      expect(find.text(_l.deskCoRequestedBy('shop.example')), findsNothing);
      await close(tester);
    });

    testWidgets('a link whose domain cannot be checked is not opened, and says why', (tester) async {
      fetch = _fetch(status: 404);
      await pump(tester);
      openInvoiceLink(home(tester), _link);
      await frames(tester);
      expect(find.text(_l.deskCoNotOpened), findsOneWidget);
      expect(find.text(_l.deskCoWhyNotChecked('shop.example')), findsOneWidget);
      expect(fake.calls, isNot(contains('inPersonPay')));
      await close(tester);
    });

    testWidgets('a false claim is not opened, even from a scan', (tester) async {
      fake.inPersonVerdict = _refused;
      await pump(tester);
      openInvoiceLink(home(tester), _link, source: CheckoutSource.scan);
      await frames(tester);
      expect(find.text(_l.deskCoNotOpened), findsOneWidget);
      expect(find.text(_l.deskCoWhyFalseClaim('shop.example')), findsOneWidget);
      await close(tester);
    });

    testWidgets('a test network request on a mainnet wallet says it is for another network', (tester) async {
      // LEPIC reads it as an unreadable code; its network byte (1, floonet) says why.
      fake.inPersonLinkCode = Uint8List.fromList([0x89, 0x45, 0x53, 0x4c, 1, 1, 4, 0x12]);
      await pump(tester);
      openInvoiceLink(home(tester), _link);
      await frames(tester);
      expect(find.text(_l.deskCoNotOpened), findsOneWidget);
      expect(find.text(_l.deskE1ErrCodeWrongNetwork), findsOneWidget);
      expect(find.text(_l.deskCoWhyBadLink), findsNothing);
      await close(tester);
    });

    testWidgets('a damaged link is not opened', (tester) async {
      await pump(tester);
      openInvoiceLink(home(tester), 'epiccash://invoice/2/zz');
      await frames(tester);
      expect(find.text(_l.deskCoNotOpened), findsOneWidget);
      expect(find.text(_l.deskCoWhyBadLink), findsOneWidget);
      await close(tester);
    });

    testWidgets('the shop refused the answer: no cancel, the refusal said plainly, Recover coins offered', (tester) async {
      fake.inPersonRoutes = const [
        InPersonRoutePost(
          route: InPersonRoute(method: 'http', value: 'https://pay.shop.example/answer'),
          outcome: InPersonRouteOutcome.refused,
          reason: 'already_finalized',
        ),
      ];
      await pump(tester);
      openInvoiceLink(home(tester), _link);
      await frames(tester);
      await tester.tap(find.byKey(checkoutApproveKey));
      await frames(tester);
      await answerPin(tester, settle: false);
      await frames(tester);
      expect(find.text(_l.deskCoRefusedTitle), findsOneWidget);
      expect(find.text(_l.deskCoRefusedFinalized), findsOneWidget);
      expect(find.text(_l.deskCoCoinsBackAtExpiry), findsOneWidget);
      expect(session.cancelledTxIds, isEmpty);
      final marks = fake.checkoutLog.book.checkouts.values;
      expect(marks.single.refused, isTrue);
      expect(marks.single.why, 'already_finalized');
      await tester.tap(find.byKey(checkoutRecoverKey));
      await frames(tester);
      await confirmRecover(tester);
      expect(session.recoveredKeys, hasLength(1));
      expect(session.cancelledTxIds, isEmpty);
      expect(find.text(_l.txDetailsRecoverStarted), findsOneWidget);
      await close(tester);
    });

    testWidgets('the mailbox took the answer and the shop refused it: still refused, no cancel', (tester) async {
      fake.inPersonRoutes = const [
        InPersonRoutePost(route: _mailboxRoute, outcome: InPersonRouteOutcome.accepted),
        InPersonRoutePost(route: _httpRoute, outcome: InPersonRouteOutcome.refused, reason: 'already_finalized'),
      ];
      await pump(tester);
      await approve(tester);
      expect(find.text(_l.deskCoRefusedTitle), findsOneWidget);
      expect(find.text(_l.deskCoRefusedFinalized), findsOneWidget);
      expect(find.text(_l.deskCoReference('4821')), findsNothing);
      expect(find.byKey(checkoutRecoverKey), findsOneWidget);
      expect(session.cancelledTxIds, isEmpty);
      expect(fake.checkoutLog.book.checkouts.values.single.refused, isTrue);
      await close(tester);
    });

    testWidgets('an answer that reached nobody: Retry, and Cancel payment asks Recover coins, then recovers', (tester) async {
      fake.inPersonRoutes = const [
        InPersonRoutePost(route: _mailboxRoute, outcome: InPersonRouteOutcome.failed),
        InPersonRoutePost(route: _httpRoute, outcome: InPersonRouteOutcome.failed, reason: 'unreachable'),
      ];
      await pump(tester);
      await approve(tester);
      expect(find.text(_l.deskIpPostFailed), findsOneWidget);
      expect(find.text(_l.commonRetry), findsOneWidget);
      expect(find.text(_l.commonClose), findsOneWidget);
      expect(session.cancelledTxIds, isEmpty);
      // The core refuses the plain cancel of a signed answer.
      final paid = session.transactionsValue.singleWhere((t) => t.id == 900);
      await expectLater(session.cancelTransaction(txId: paid.id!), throwsA(isA<WalletError>().having((e) => e.kind, 'kind', WalletErrorKind.needsSpendBack)));
      session.cancelledTxIds.clear();
      // Keep waiting leaves the payment as it was.
      await tester.tap(find.byKey(checkoutCancelPaymentKey));
      await frames(tester);
      expect(find.text(_l.txDetailsRecoverTitle), findsOneWidget);
      await tester.tap(find.byKey(cancelKeepKey));
      await frames(tester);
      expect(session.recoveredKeys, isEmpty);
      expect(find.text(_l.deskIpPostFailed), findsOneWidget);
      await tester.tap(find.byKey(checkoutCancelPaymentKey));
      await frames(tester);
      await confirmRecover(tester);
      expect(session.cancelledTxIds, isEmpty);
      expect(session.recoveredKeys, [paid.key]);
      expect(find.text(_l.txDetailsRecoverStarted), findsOneWidget);
      // A cancel by the payer is no refusal.
      expect(fake.checkoutLog.book.checkouts.values.single.refused, isFalse);
      await close(tester);
    });

    testWidgets('a payment the list does not hold yet: Cancel payment still asks Recover coins, then recovers', (tester) async {
      fake.inPersonRoutes = const [
        InPersonRoutePost(route: _mailboxRoute, outcome: InPersonRouteOutcome.failed),
        InPersonRoutePost(route: _httpRoute, outcome: InPersonRouteOutcome.failed, reason: 'unreachable'),
      ];
      await pump(tester);
      await approve(tester);
      expect(find.text(_l.deskIpPostFailed), findsOneWidget);
      // The wallet's list has not caught up with the payment; the core holds it and refuses
      // its plain cancel, and the list holds it from then on.
      session.hiddenUntilCancel = 900;
      await tester.tap(find.byKey(checkoutCancelPaymentKey));
      await frames(tester);
      expect(session.cancelledTxIds, [900]);
      expect(find.text(_l.deskCoCancelFailed), findsNothing);
      await confirmRecover(tester);
      expect(session.recoveredKeys, [session.transactionsValue.singleWhere((t) => t.id == 900).key]);
      expect(find.text(_l.txDetailsRecoverStarted), findsOneWidget);
      await close(tester);
    });

    testWidgets('Tor only and a shop with no Tor route: said plainly, no Retry, Cancel payment', (tester) async {
      fake.inPersonRoutes = const [
        InPersonRoutePost(route: _mailboxRoute, outcome: InPersonRouteOutcome.failed),
        InPersonRoutePost(route: _httpRoute, outcome: InPersonRouteOutcome.failed, reason: inPersonTorExpected),
      ];
      await pump(tester);
      await approve(tester);
      expect(find.text(_l.deskCoTorOnly), findsOneWidget);
      expect(find.text(_l.deskIpPostFailed), findsNothing);
      expect(find.text(_l.commonRetry), findsNothing);
      await tester.tap(find.byKey(checkoutCancelPaymentKey));
      await frames(tester);
      await confirmRecover(tester);
      expect(session.recoveredKeys, hasLength(1));
      expect(find.text(_l.txDetailsRecoverStarted), findsOneWidget);
      await close(tester);
    });
  });

  group('routes', () {
    InPersonPosted posted(List<InPersonRoutePost> routes) => InPersonPosted(checkCode: '1', routes: routes);
    const tor = InPersonRoute(method: 'tor', value: 'http://abc.onion/answer');

    test("a direct refusal counts whatever the mailbox did; a direct acceptance outweighs it", () {
      const refused = InPersonRoutePost(route: _httpRoute, outcome: InPersonRouteOutcome.refused, reason: 'expired');
      const mailboxOk = InPersonRoutePost(route: _mailboxRoute, outcome: InPersonRouteOutcome.accepted);
      expect(posted(const [mailboxOk, refused]).refusal, refused);
      expect(posted(const [refused]).refusal, refused);
      expect(posted(const [refused, InPersonRoutePost(route: tor, outcome: InPersonRouteOutcome.accepted)]).refusal, isNull);
      expect(posted(const [mailboxOk]).refusal, isNull);
    });

    test('Tor only: every direct route untried for Tor and nothing took the answer', () {
      const untried = InPersonRoutePost(route: _httpRoute, outcome: InPersonRouteOutcome.failed, reason: inPersonTorExpected);
      const mailboxDown = InPersonRoutePost(route: _mailboxRoute, outcome: InPersonRouteOutcome.failed);
      expect(posted(const [mailboxDown, untried]).torOnlyUnreachable, isTrue);
      expect(posted(const [InPersonRoutePost(route: _mailboxRoute, outcome: InPersonRouteOutcome.accepted), untried]).torOnlyUnreachable, isFalse);
      expect(posted(const [mailboxDown, untried, InPersonRoutePost(route: tor, outcome: InPersonRouteOutcome.failed)]).torOnlyUnreachable, isFalse);
      expect(posted(const [mailboxDown]).torOnlyUnreachable, isFalse);
    });
  });
}

/// A wallet whose list misses the payment [hiddenUntilCancel] until the core is asked to cancel it.
class _StaleList extends FakeWalletSession {
  int? hiddenUntilCancel;

  @override
  Future<List<TxEntry>> transactions({required bool refresh}) async =>
      [for (final tx in await super.transactions(refresh: refresh)) if (tx.id != hiddenUntilCancel) tx];

  @override
  Future<CancelOutcome> cancelTransaction({required int txId}) {
    if (txId == hiddenUntilCancel) hiddenUntilCancel = null;
    return super.cancelTransaction(txId: txId);
  }
}
