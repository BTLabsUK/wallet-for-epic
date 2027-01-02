// SPDX-License-Identifier: Apache-2.0
// Send to a contact that has only a pairing (DESIGN 1.2): the contact page's Send by the
// pairing's state, Send with the pairing as recipient (its card, the mailbox readout, no
// address), the queue while Epicbox is off, "Waiting for Anna" on the payment's row, and a
// relay move: the sheet, the contact page's lines and the moved date before Send.
import 'dart:async';

import 'package:epic_wallet/src/amount_format.dart' show formatEpic;
import 'package:epic_wallet/src/contacts.dart' show contactsProvider;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/pairing_providers.dart';
import 'package:epic_wallet/src/history/domain_check_book.dart' show DomainStatus;
import 'package:epic_wallet/src/settings_file/settings_providers.dart' show hostSettingsProvider;
import 'package:epic_wallet/src/ui/pairing/contact_pairing_block.dart';
import 'package:epic_wallet/src/ui/pairing/relay_move_sheet.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/relay_directory.dart';
import 'package:epic_wallet/src/send_preflight.dart';
import 'package:epic_wallet/src/settings.dart' show clockProvider;
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/contact_page.dart';
import 'package:epic_wallet/src/ui/pairing/send_pairing.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart';
import 'package:epic_wallet/src/ui/send_screen.dart';
import 'package:epic_wallet/src/ui/theme/advanced.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:epic_wallet/src/ui/kit/kit_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/send_finders.dart';

import 'support/send_pin.dart';
import 'support/contact_pairing.dart';
import 'support/amounts.dart';

final AppLocalizations _l = lookupAppLocalizations(const Locale('en'));

final _tip = NodeTip(height: BigInt.from(2500000), nodeVersion: '3.6.0');

class _NodeService extends FakeWalletService {
  _NodeService({super.session});

  @override
  Future<NodeTip> nodeAnswer(WalletConfig config) async => _tip;
}

/// Answers Max only once [late], when set, is over.
class _LateMax extends FakeWalletSession {
  _LateMax({super.summary});

  Future<void> Function()? late;

  @override
  Future<FeeEstimate> estimateMax({required BigInt minimumConfirmations}) async {
    await late?.call();
    return super.estimateMax(minimumConfirmations: minimumConfirmations);
  }
}

class _NoRelays implements RelayDirectory {
  @override
  Future<List<RelayStatus>> relays(String chain) async => const [];
}

class _NoPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
}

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

final WalletSummary _forty = WalletSummary(
  lastConfirmedHeight: BigInt.from(2499990),
  minimumConfirmations: BigInt.from(3),
  total: epic(50),
  spendable: epic(40),
  awaitingConfirmation: BigInt.zero,
  awaitingFinalization: BigInt.zero,
  immature: BigInt.zero,
  locked: BigInt.zero,
  validatedWithNode: true,
);

class _Harness {
  _Harness({String? address}) {
    allowPinCheck(session);
    session.contactsValue.add(Contact(id: 'c1', name: 'Anna', epicbox: address));
  }

  final session = _LateMax(summary: _forty);
  late final service = _NodeService(session: session);
  final store = sendPinStore();

  ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

  Future<void> pump(WidgetTester tester, Widget home, {PairNet? net, DateTime? now}) async {
    session.owner = service;
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          walletServiceProvider.overrideWithValue(service),
          secretStoreProvider.overrideWithValue(store),
          slateFilesProvider.overrideWithValue(FakeSlateFiles()),
          qrScannerProvider.overrideWithValue(FakeQrScanner(supported: false)),
          priceSourceProvider.overrideWithValue(_NoPrice()),
          sessionProvider.overrideWith(() => _Open(session)),
          walletConfigProvider.overrideWith(_Mainnet.new),
          relayDirectoryProvider.overrideWithValue(_NoRelays()),
          relayProbeProvider.overrideWithValue(FakeRelayProbe()),
          if (net != null) pairNetProvider.overrideWithValue(net),
          if (now != null) clockProvider.overrideWithValue(() => now),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => AdvancedOptions(prefs: AdvancedPrefs.none, child: child!),
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Send with the pairing [id] handed over, as the contact page's Send does.
  Future<void> openSend(WidgetTester tester, String id, {PairNet? net}) async {
    await pump(tester, SlotScaffold(appBar: AppBar(), body: SendView(onDone: () {})), net: net);
    container(tester).read(sendRecipientProvider.notifier).handPairing(id);
    await tester.pumpAndSettle();
  }
}

Future<void> _reach(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first,
    );
  }
  await tester.ensureVisible(finder);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _reach(tester, finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
  await answerPin(tester);
}

/// From the recipient step with a pairing: Continue, 1.5\u00a0EPIC, Continue to the review.
Future<void> _enter(WidgetTester tester, String label, String text) async {
  final field = sendField(label);
  await _reach(tester, field);
  await tester.enterText(field, text);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
}

Future<void> _toReview(WidgetTester tester) async {
  await _tap(tester, continueButton());
  final amount = sendAmount();
  await _reach(tester, amount);
  await tester.enterText(amount, '1.5');
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
  await _tap(tester, continueButton());
}

bool _enabled(WidgetTester tester, Finder button) {
  final w = tester.widget(button);
  return w is KitButton ? w.onPressed != null : (w as ButtonStyleButton).onPressed != null;
}

/// The "…" menu, then Addresses: the sheet that holds them.
Future<void> _openAddresses(WidgetTester tester) async {
  await tester.tap(find.byKey(contactPageMoreKey));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(contactPageAddressesKey));
  await tester.pumpAndSettle();
}

void main() {
  group('contact page of a contact with only a pairing', () {
    for (final (name, state, caps, net, on, reason) in [
      ('verified', PairingState.verified, const PairingCaps(), null, true, null),
      ('paired, not verified', PairingState.paired, const PairingCaps(), null, true, null),
      ('Offline', PairingState.verified, const PairingCaps(), PairNet.offline, true, null),
      ('keys changed', PairingState.keysChanged, const PairingCaps(), null, false, _l.contactSendKeysChanged),
      ('wallet does not open sealed messages', PairingState.verified, const PairingCaps(opensSealed: false), null, false, _l.contactSendNoSealed('Anna')),
    ]) {
      testWidgets('$name: Send ${on ? 'on' : 'off'}', (tester) async {
        final h = _Harness();
        h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1', state: state, caps: caps);
        await h.pump(tester, const ContactPage(contactId: 'c1'), net: net);
        expect(_enabled(tester, find.byKey(contactPageSendKey)), on);
        expect(find.byKey(contactPageViaPairingKey), findsNothing);
        await _openAddresses(tester);
        expect(find.byKey(contactPageViaPairingKey), findsOneWidget);
        expect(find.text(_l.contactNoAddressPaired), findsOneWidget);
        expect(find.text(_l.contactNoAddresses), findsNothing);
        if (reason == null) {
          expect(find.byKey(contactPageSendReasonKey), findsNothing);
        } else {
          expect(tester.widget<Text>(find.byKey(contactPageSendReasonKey)).data, reason);
        }
      });
    }

    testWidgets('not paired and no address: Send off, "No addresses saved."', (tester) async {
      final h = _Harness();
      await h.pump(tester, const ContactPage(contactId: 'c1'));
      expect(_enabled(tester, find.byKey(contactPageSendKey)), isFalse);
      expect(find.text(_l.contactNoAddresses), findsNothing);
      await _openAddresses(tester);
      expect(find.text(_l.contactNoAddresses), findsOneWidget);
      expect(find.byKey(contactPageViaPairingKey), findsNothing);
    });
  });

  group('Send to a pairing', () {
    testWidgets('the card and the mailbox readout take the To field; no address shows', (tester) async {
      final h = _Harness();
      h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1', relay: 'epicbox.epiccash.com');
      await h.openSend(tester, 'p1');
      expect(find.byKey(sendPairingCardKey), findsOneWidget);
      expect(sendTo(), findsNothing);
      expect(find.text(_l.sendRecipientPairing('Anna', _l.sendRoutePairedInline)), findsOneWidget);
      expect(find.text(_l.sendRoutePaired), findsOneWidget);
      expect(find.text(_l.sendRoutePairedLine('epicbox.epiccash.com')), findsOneWidget);
      // No address, and no Link segment.
      expect(find.textContaining('@'), findsNothing);
      expect(find.text(MethodIcons.familyName(_l, MethodFamily.link)), findsNothing);
      expect(_enabled(tester, continueButton()), isTrue);
      // The review names the contact through the pairing; Send goes through the mailbox.
      await _toReview(tester);
      expect(find.textContaining('Anna'), findsWidgets);
      expect(find.textContaining('@'), findsNothing);
      await _tap(tester, find.widgetWithText(FilledButton, 'Send 1.5\u00a0EPIC'));
      expect(h.session.pairing.calls, contains('sendViaMailbox'));
      expect(h.session.epicboxSends.single.amount, epic(1.5));
      expect(find.text(_l.phoneProgSent), findsOneWidget);
    });

    for (final kind in [WalletErrorKind.transportFailed, WalletErrorKind.io]) {
      testWidgets('a failed send that is still stored is named and can be cancelled (${kind.name})', (tester) async {
        final h = _Harness();
        h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1');
        // LEPIC could not cancel the payment it made: the error names it (the fake's first id).
        h.session.sendError = WalletError(kind: kind, message: 'not queued', txId: 101);
        await h.openSend(tester, 'p1');
        await _toReview(tester);
        await _tap(tester, find.widgetWithText(FilledButton, 'Send 1.5\u00a0EPIC'));
        expect(find.widgetWithText(FilledButton, 'Send 1.5\u00a0EPIC'), findsNothing);
        expect(find.textContaining(kind == WalletErrorKind.io ? 'The payment waits in Activity' : 'Cancel the payment in Activity'), findsOneWidget);
        await _tap(tester, find.text(_l.sendCancelAndFile));
        expect(h.session.cancelledTxIds, [101]);
      });
    }

    testWidgets('× goes back to the empty To field', (tester) async {
      final h = _Harness();
      h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1');
      await h.openSend(tester, 'p1');
      await tester.tap(find.byKey(sendPairingClearKey));
      await tester.pumpAndSettle();
      expect(find.byKey(sendPairingCardKey), findsNothing);
      expect(find.byKey(sendRecipientFieldKey), findsOneWidget);
    });

    testWidgets('keys changed meanwhile: the warn notice with Check the words, Continue off', (tester) async {
      final h = _Harness();
      final r = h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1');
      await h.openSend(tester, 'p1');
      // As LEPIC: the same pairing, its keys changed (a collect found them).
      h.session.pairing.seed(r.copyWith(state: PairingState.keysChanged));
      h.container(tester).invalidate(pairingsProvider);
      await tester.pumpAndSettle();
      expect(find.text(_l.contactKeysChangedTitle('Anna')), findsOneWidget);
      expect(find.byKey(sendPairingCheckKey), findsOneWidget);
      expect(_enabled(tester, continueButton()), isFalse);
    });
  });

  group('the payment\'s row', () {
    // Made an hour ago: a send unanswered for a day reads "Not answered yet" instead.
    TxEntry waiting(String slateId) => fakeTx(
      id: 7,
      slateId: slateId,
      kind: TxKind.sent,
      status: TxStatus.awaitingRecipient,
      createdAtUnix: DateTime.now().subtract(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000,
      amountDebited: epic(1.5),
      fee: BigInt.from(700000),
      transport: 'file',
    );

    Widget line(TxEntry tx) => Material(child: TxStatusLine(tx: tx, tip: BigInt.from(2500000), date: 'Today'));

    testWidgets('a pairing\'s payment reads "Waiting for Anna"', (tester) async {
      final h = _Harness();
      h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1');
      h.session.pairing.slates['s-anna'] = const PairingSlate(pairingId: 'p1', purpose: SlatePurpose.payment);
      await h.pump(tester, line(waiting('s-anna')));
      expect(find.textContaining(_l.txStatusWaitingFor('Anna'), findRichText: true), findsOneWidget);
      expect(find.textContaining(_l.txStatusWaitingRecipient, findRichText: true), findsNothing);
    });

    testWidgets('any other reads "Waiting for recipient"', (tester) async {
      final h = _Harness();
      h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1');
      await h.pump(tester, line(waiting('s-other')));
      expect(find.textContaining(_l.txStatusWaitingRecipient, findRichText: true), findsOneWidget);
    });
  });

  group('a contact moves to another relay', () {
    const old = 'epicbox.epiccash.com';
    const moved = 'box.example.org';

    testWidgets('a domain-backed contact asks once; Accept moves it and adds no server', (tester) async {
      final h = _Harness();
      h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1', relay: old, peerDomain: 'anna.example', domainStatus: DomainStatus.proven, requestedRelay: moved);
      final p = (await h.session.pairing.pairings()).single;
      expect(p.relayMove, RelayMoveState.ask);
      await h.pump(tester, _Ask(p));
      await tester.tap(find.byKey(_askKey));
      await tester.pumpAndSettle();
      expect(find.byKey(relayMoveSheetKey), findsOneWidget);
      expect(find.text(_l.relayMoveTitle('Anna')), findsOneWidget);
      expect(find.text(_l.relayMoveBody('Anna', moved)), findsOneWidget);
      await tester.tap(find.byKey(relayMoveAcceptKey));
      await tester.pumpAndSettle();
      expect(h.session.pairing.calls, contains('acceptMove:p1'));
      expect((await h.session.pairing.pairings()).single.homeRelay, moved);
      final hosts = h.container(tester).read(hostSettingsProvider);
      expect(hosts.epicboxLabels, isNot(contains(moved)), reason: 'the list is the user’s');
    });

    testWidgets('Refuse moves nothing and adds no server', (tester) async {
      final h = _Harness();
      h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1', relay: old, peerDomain: 'anna.example', domainStatus: DomainStatus.proven, requestedRelay: moved);
      final p = (await h.session.pairing.pairings()).single;
      await h.pump(tester, _Ask(p));
      await tester.tap(find.byKey(_askKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(relayMoveRefuseKey));
      await tester.pumpAndSettle();
      expect(h.session.pairing.calls, contains('refuseMove:p1'));
      final after = (await h.session.pairing.pairings()).single;
      expect((after.homeRelay, after.relayMove), (old, RelayMoveState.refused));
      expect(h.container(tester).read(hostSettingsProvider).epicboxLabels, isNot(contains(moved)));
    });

    testWidgets('a newer move closes the open sheet', (tester) async {
      final h = _Harness();
      h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1', relay: old, peerDomain: 'anna.example', domainStatus: DomainStatus.proven, requestedRelay: moved);
      final p = (await h.session.pairing.pairings()).single;
      await h.pump(tester, _Ask(p));
      await tester.tap(find.byKey(_askKey));
      await tester.pumpAndSettle();
      expect(find.byKey(relayMoveSheetKey), findsOneWidget);
      await h.session.pairing.askRelayMove('p1', 'other.example.org');
      await tester.pumpAndSettle();
      expect(find.byKey(relayMoveSheetKey), findsNothing);
      expect(h.session.pairing.calls, isNot(contains('acceptMove:p1')));
    });

    testWidgets('an unpairing closes the open sheet', (tester) async {
      final h = _Harness();
      h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1', relay: old, peerDomain: 'anna.example', domainStatus: DomainStatus.proven, requestedRelay: moved);
      final p = (await h.session.pairing.pairings()).single;
      await h.pump(tester, _Ask(p));
      await tester.tap(find.byKey(_askKey));
      await tester.pumpAndSettle();
      expect(find.byKey(relayMoveSheetKey), findsOneWidget);
      h.session.pairing.removedByPeer('p1');
      await tester.pumpAndSettle();
      expect(find.byKey(relayMoveSheetKey), findsNothing);
    });

    testWidgets('closed without a choice: the request stays on the contact page and Accept there moves it', (tester) async {
      final h = _Harness();
      h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1', relay: old, peerDomain: 'anna.example', domainStatus: DomainStatus.proven, requestedRelay: moved);
      final p = (await h.session.pairing.pairings()).single;
      await h.pump(tester, _Ask(p));
      await tester.tap(find.byKey(_askKey));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byKey(relayMoveSheetKey))).pop();
      await tester.pumpAndSettle();
      expect((await h.session.pairing.pairings()).single.relayMove, RelayMoveState.open);

      await h.pump(tester, const ContactPage(contactId: 'c1'));
      await _reach(tester, find.byKey(contactPageMoveAskedKey));
      expect(find.text(_l.contactMoveAsked(moved)), findsOneWidget);
      expect(find.byKey(contactPageMoveRefuseKey), findsOneWidget);
      await _tap(tester, find.byKey(contactPageMoveAcceptKey));
      expect(h.session.pairing.calls, contains('acceptMove:p1'));
      expect(find.byKey(contactPageMoveAskedKey), findsNothing);
    });

    testWidgets('a refused move is a quiet line with Accept', (tester) async {
      final h = _Harness();
      h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1', relay: old, peerDomain: 'anna.example', domainStatus: DomainStatus.proven, requestedRelay: moved);
      await h.session.pairing.refuseRelayMove('p1', moved);
      await h.pump(tester, const ContactPage(contactId: 'c1'));
      await openContactPairing(tester);
      await _reach(tester, find.byKey(contactPageMoveLineKey));
      expect(find.text(_l.contactMoveRefused(moved)), findsOneWidget);
      expect(find.byKey(contactPageMoveAskedKey), findsNothing);
      await _tap(tester, find.byKey(contactPageMoveAcceptKey));
      expect(h.session.pairing.calls, contains('acceptMove:p1'));
    });

    testWidgets('a relay that is not public is not followed, and says so', (tester) async {
      final h = _Harness();
      h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1', relay: old, requestedRelay: '192.168.1.20');
      await h.pump(tester, const ContactPage(contactId: 'c1'));
      await openContactPairing(tester);
      await _reach(tester, find.byKey(contactPageMoveLineKey));
      expect(find.text(_l.contactMoveNotPublic('192.168.1.20')), findsOneWidget);
      expect(find.byKey(contactPageMoveAcceptKey), findsNothing);
    });

    testWidgets('any other contact is moved without a word; the page and pre-send give the date', (tester) async {
      final h = _Harness();
      h.session.pairing.seedPaired(id: 'p1', name: 'Anna', contactId: 'c1', relay: old, requestedRelay: moved);
      final p = (await h.session.pairing.pairings()).single;
      expect(p.homeRelay, moved);
      final date = localDayMonth(_l, p.movedAt!);
      await h.pump(tester, const ContactPage(contactId: 'c1'));
      await openContactPairing(tester);
      await _reach(tester, find.byKey(contactPageMoveLineKey));
      expect(find.text(_l.contactMovedOn(date)), findsOneWidget);
      expect(find.byKey(contactPageMoveAskedKey), findsNothing);

      await h.openSend(tester, 'p1');
      expect(find.text(_l.sendRoutePairedMovedLine(moved, date)), findsOneWidget);
      expect(find.text(_l.sendRoutePairedLine(moved)), findsNothing);
    });
  });

  group('mailbox first', () {
    final now = DateTime(2026, 11, 1, 12);
    final anna = 'es${'a' * 50}@epicbox.epiccash.com';
    // Not Anna's own server: the paired address and the public one differ (two rows).
    const relay = 'relay.example.org';
    DateTime ago(Duration d) => now.subtract(d);

    /// Anna with her Epicbox address, paired with her card naming it.
    _Harness paired({SealMode seal = SealMode.on, DateTime? lastSealedIn, String homeRelay = relay, bool relayDown = false}) {
      final h = _Harness(address: anna);
      h.session.pairing.clock = () => now;
      h.session.pairing.seedPaired(
        id: 'p1',
        name: 'Anna',
        contactId: 'c1',
        paymentsAddress: anna,
        relay: homeRelay,
        seal: seal,
        lastSealedIn: lastSealedIn,
        relayDown: relayDown,
      );
      return h;
    }

    /// Send with [to] typed into To, on the recipient step.
    Future<void> open(WidgetTester tester, _Harness h, String to) async {
      await h.pump(tester, SlotScaffold(appBar: AppBar(), body: SendView(onDone: () {})), now: now);
      await _enter(tester, _l.sendToLabel, to);
    }

    /// Whether the address selector has Paired address selected.
    bool pairedOn(WidgetTester tester) => tester.widget<SegmentedButton<bool>>(find.byKey(sendRouteKey)).selected.single;

    /// Taps the option the selector does not have selected.
    Future<void> flip(WidgetTester tester) async {
      await _reach(tester, find.byKey(sendRouteKey));
      await tester.tap(find.text(pairedOn(tester) ? _l.sendRoutePublic : _l.sendRoutePaired));
      await tester.pumpAndSettle();
    }

    final sendButton = find.widgetWithText(FilledButton, 'Send 1.5\u00a0EPIC');

    testWidgets('paired contact with an address starts on the paired address', (tester) async {
      final h = paired();
      await open(tester, h, anna);
      expect(pairedOn(tester), isTrue);
      expect(find.text(_l.sendRoutePairedLine(relay)), findsOneWidget);
      await _toReview(tester);
      await _tap(tester, sendButton);
      expect(h.session.pairing.calls, contains('sendViaMailbox'));
      expect(h.session.epicboxSends.single.amount, epic(1.5));
      expect(find.text(_l.phoneProgSent), findsOneWidget);
    });

    testWidgets('an open payment through the pairing of a contact with an address: the second review names it', (tester) async {
      final h = paired();
      h.session.transactionsValue = [
        fakeTx(id: 41, slateId: 'open', kind: TxKind.sent, status: TxStatus.awaitingRecipient, amountDebited: epic(1.508), fee: epic(0.008), pairingId: 'p1'),
      ];
      await open(tester, h, anna);
      expect(pairedOn(tester), isTrue);
      await _toReview(tester);
      expect(find.text(_l.sendRepeatOpen), findsOneWidget);
    });

    testWidgets('an open payment through a pairing removed since then: the review names it', (tester) async {
      final h = paired();
      h.session.transactionsValue = [
        fakeTx(id: 41, slateId: 'open', kind: TxKind.sent, status: TxStatus.awaitingRecipient, amountDebited: epic(1.508), fee: epic(0.008), pairingId: 'gone'),
      ];
      await open(tester, h, anna);
      await _toReview(tester);
      expect(find.text(_l.sendRepeatOpenRemoved), findsOneWidget);
      expect(find.text(_l.sendRepeatOpen), findsNothing);
    });

    testWidgets('an open payment through the pairing, then the public address of the contact: the review names it', (tester) async {
      final h = paired();
      h.session.transactionsValue = [
        fakeTx(id: 41, slateId: 'open', kind: TxKind.sent, status: TxStatus.awaitingRecipient, amountDebited: epic(1.508), fee: epic(0.008), pairingId: 'p1'),
      ];
      await open(tester, h, anna);
      await flip(tester);
      expect(pairedOn(tester), isFalse);
      await _toReview(tester);
      expect(find.text(_l.sendRepeatOpen), findsOneWidget);
    });

    testWidgets('Seal off does not hide the selector', (tester) async {
      final h = paired(seal: SealMode.off);
      await open(tester, h, anna);
      expect(find.byKey(sendRouteKey), findsOneWidget);
      expect(pairedOn(tester), isTrue);
    });

    testWidgets('Public address sends to the address', (tester) async {
      final h = paired();
      await open(tester, h, anna);
      await flip(tester);
      expect(pairedOn(tester), isFalse);
      expect(find.text(_l.sendRoutePublicLine('Anna')), findsOneWidget);
      await _toReview(tester);
      await _tap(tester, sendButton);
      expect(h.session.pairing.calls, isNot(contains('sendViaMailbox')));
      expect(h.session.epicboxSends.single, (amount: epic(1.5), to: anna));
    });

    testWidgets('an unanswered send starts on the public address, with the reason', (tester) async {
      // Nothing sealed from Anna since the send went out.
      final h = paired(lastSealedIn: ago(const Duration(days: 2)));
      final sentAt = ago(const Duration(hours: 30));
      h.session.transactionsValue.add(
        fakeTx(
          id: 9,
          slateId: 'pay-1',
          kind: TxKind.sent,
          status: TxStatus.awaitingRecipient,
          createdAtUnix: sentAt.millisecondsSinceEpoch ~/ 1000,
          amountDebited: epic(3.007),
          fee: epic(0.007),
          numInputs: 1,
          transport: 'epicbox',
          cancellable: true,
          pairingId: 'p1',
        ),
      );
      await open(tester, h, anna);
      expect(pairedOn(tester), isFalse);
      expect(find.text(_l.sendRouteReasonUnanswered('Anna', _l.sendRoutePairedInline, localDayMonth(_l, sentAt))), findsOneWidget);
    });

    testWidgets('not heard from for 90 days starts on the public address', (tester) async {
      final sealedAt = ago(const Duration(days: 95));
      final h = paired(lastSealedIn: sealedAt);
      await open(tester, h, anna);
      final reason = _l.sendRouteReasonNotHeard('Anna', localDayMonth(_l, sealedAt));
      expect(pairedOn(tester), isFalse);
      expect(find.text(reason), findsOneWidget);
      // The user's tap wins: the paired address, its line, and the reason goes.
      await flip(tester);
      expect(pairedOn(tester), isTrue);
      expect(find.text(_l.sendRoutePairedLine(relay)), findsOneWidget);
      expect(find.text(reason), findsNothing);
    });

    testWidgets('relay down on a shared server keeps the paired address, with the server line', (tester) async {
      // The paired address and the public one are the same: one row, the line on it.
      final h = paired(relayDown: true, homeRelay: 'epicbox.epiccash.com');
      await open(tester, h, anna);
      expect(find.byKey(sendRouteKey), findsNothing);
      expect(find.text(_l.sendRouteServerDown('epicbox.epiccash.com')), findsOneWidget);
      expect(find.text(_l.sendRoutePairedLine('epicbox.epiccash.com')), findsOneWidget);
    });

    testWidgets('the same paired and public address: one row, no selector, no "New to you"', (tester) async {
      final h = paired(homeRelay: 'epicbox.epiccash.com');
      await open(tester, h, anna);
      expect(find.byKey(sendRouteKey), findsNothing);
      expect(find.text(_l.sendRoutePaired), findsNothing);
      expect(find.text(_l.sendRoutePublic), findsNothing);
      expect(find.text(_l.sendRoutePairedLine('epicbox.epiccash.com')), findsOneWidget);
      expect(find.textContaining(_l.phoneSendNewToYou, findRichText: true), findsNothing);
      // The payment still goes through the paired address.
      await _toReview(tester);
      await _tap(tester, sendButton);
      expect(h.session.pairing.calls, contains('sendViaMailbox'));
    });

    testWidgets('different paired and public addresses: two rows', (tester) async {
      final h = paired();
      await open(tester, h, anna);
      expect(find.byKey(sendRouteKey), findsOneWidget);
      expect(find.text(_l.sendRoutePaired), findsOneWidget);
      expect(find.text(_l.sendRoutePublic), findsOneWidget);
      expect(find.textContaining(_l.phoneSendNewToYou, findRichText: true), findsNothing);
    });

    testWidgets('Send from the contact (handed over) and the contact\'s face land on the same state', (tester) async {
      final h = paired(homeRelay: 'epicbox.epiccash.com');
      await h.pump(tester, SlotScaffold(appBar: AppBar(), body: SendView(onDone: () {})), now: now);
      // The contact page's Send: the address, handed over to Send already open.
      h.container(tester).read(sendRecipientProvider.notifier).hand(anna);
      await tester.pumpAndSettle();
      // The amount step with Anna's name, no raw address, no "New to you".
      expect(sendTo(), findsNothing);
      expect(find.text('Max'), findsOneWidget);
      expect(find.text('To Anna'), findsOneWidget);
      expect(find.textContaining(_l.phoneSendNewToYou, findRichText: true), findsNothing);
      expect(find.textContaining('aaaaaaaaaa', findRichText: true), findsNothing);
    });

    testWidgets('Send from the contact, opening Send fresh: the contact\'s name, the amount', (tester) async {
      final h = paired(homeRelay: 'epicbox.epiccash.com');
      await h.pump(tester, SlotScaffold(appBar: AppBar(), body: const SizedBox()), now: now);
      // Contacts › Send runs with the contacts already loaded.
      await h.container(tester).read(contactsProvider.future);
      h.container(tester).read(sendRecipientProvider.notifier).hand(anna);
      unawaited(Navigator.of(tester.element(find.byType(SlotScaffold))).push(
        MaterialPageRoute<void>(builder: (_) => SlotScaffold(appBar: AppBar(), body: SendView(onDone: () {}))),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Max'), findsOneWidget);
      expect(find.text('To Anna'), findsOneWidget);
      expect(find.textContaining(_l.phoneSendNewToYou, findRichText: true), findsNothing);
    });

    testWidgets('relay down on its own server picks the public address, with the reason', (tester) async {
      final h = paired(homeRelay: 'box.example.org', relayDown: true);
      await open(tester, h, anna);
      expect(pairedOn(tester), isFalse);
      expect(find.text(_l.sendRouteReasonRelayDown('box.example.org', _l.sendRoutePairedInline)), findsOneWidget);
      expect(find.text(_l.sendRouteServerDown('box.example.org')), findsNothing);
      await flip(tester);
      expect(pairedOn(tester), isTrue);
      expect(find.text(_l.sendRoutePairedLine('box.example.org')), findsOneWidget);
      expect(find.text(_l.sendRouteReasonRelayDown('box.example.org', _l.sendRoutePairedInline)), findsNothing);
    });

    testWidgets('a failed pairing send offers Send to their public Epicbox address', (tester) async {
      final h = paired();
      h.session.sendError = const WalletError(kind: WalletErrorKind.transportFailed, message: 'relay sent nothing in time');
      await open(tester, h, anna);
      await _toReview(tester);
      await _tap(tester, sendButton);
      expect(h.session.pairing.calls, contains('sendViaMailbox'));
      expect(h.session.epicboxSends, isEmpty);
      final fallback = find.byKey(sendPublicFallbackKey);
      await _reach(tester, fallback);
      expect(find.widgetWithText(FilledButton, _l.sendPublicFallback), findsOneWidget);
      // The relay answers this time.
      h.session.sendError = null;
      await _tap(tester, fallback);
      expect(h.session.pairing.calls.where((c) => c == 'sendViaMailbox').length, 1);
      expect(h.session.epicboxSends.single, (amount: epic(1.5), to: anna));
      expect(find.byKey(sendPublicFallbackKey), findsNothing);
    });

    testWidgets('a failed pairing send that is still stored says so; the public address cancels it first', (tester) async {
      final h = paired();
      // LEPIC could not cancel the payment it made: the error names it (the fake's first id).
      h.session.sendError = const WalletError(kind: WalletErrorKind.io, message: 'disk full', txId: 101);
      await open(tester, h, anna);
      await _toReview(tester);
      await _tap(tester, sendButton);
      final fallback = find.byKey(sendPublicFallbackKey);
      await _reach(tester, fallback);
      expect(find.textContaining('The payment waits in Activity'), findsOneWidget);
      expect(sendButton, findsNothing);
      h.session.sendError = null;
      await _tap(tester, fallback);
      expect(h.session.cancelledTxIds, [101]);
      // The amount and the fee are the ones on the review: the press was for them.
      expect(h.session.epicboxSends.skip(1).single, (amount: epic(1.5), to: anna));
    });

    group('the cancel before Send to their public address changed the payment', () {
      Finder send(BigInt amount) => find.widgetWithText(FilledButton, 'Send ${formatEpic(amount)}\u00a0EPIC');

      /// Anna's payment failed over the pairing and is still stored; the review offers the
      /// public address.
      Future<_Harness> failed(WidgetTester tester, {bool max = false}) async {
        final h = paired();
        h.session.sendError = const WalletError(kind: WalletErrorKind.io, message: 'disk full', txId: 101);
        await open(tester, h, anna);
        if (max) {
          await _tap(tester, continueButton());
          await _tap(tester, find.text('Max'));
          await _tap(tester, continueButton());
        } else {
          await _toReview(tester);
        }
        await _tap(tester, max ? send(epic(40) - h.session.fee) : sendButton);
        await _reach(tester, find.byKey(sendPublicFallbackKey));
        h.session.sendError = null;
        return h;
      }

      /// The press only cancelled: the review waits on the public address for a press of Send.
      Future<void> waits(WidgetTester tester, _Harness h, BigInt amount) async {
        await _tap(tester, find.byKey(sendPublicFallbackKey));
        expect(h.session.cancelledTxIds, [101]);
        // The fake lists the stored pairing send here too.
        expect(h.session.epicboxSends, hasLength(1));
        expect(find.byKey(sendPublicFallbackKey), findsNothing);
        await _tap(tester, send(amount));
        expect(h.session.epicboxSends.skip(1).single, (amount: amount, to: anna));
        expect(h.session.pairing.calls.where((c) => c == 'sendViaMailbox').length, 1);
      }

      /// 50 came in after the review; the cancel frees the 40 of the payment as well.
      Future<_Harness> maxGrew(WidgetTester tester) async {
        final h = await failed(tester, max: true);
        final before = h.session.summaryValue;
        h.session.summaryValue = WalletSummary(
          lastConfirmedHeight: before.lastConfirmedHeight,
          minimumConfirmations: before.minimumConfirmations,
          total: epic(50),
          spendable: epic(50),
          awaitingConfirmation: BigInt.zero,
          awaitingFinalization: BigInt.zero,
          immature: BigInt.zero,
          locked: BigInt.zero,
          validatedWithNode: true,
        );
        return h;
      }

      testWidgets('Max is more now', (tester) async {
        final h = await maxGrew(tester);
        await waits(tester, h, epic(90) - h.session.fee);
      });

      // The balance check at Send stopped the larger Max only while the balance on screen was
      // still the one from before the cancel.
      testWidgets('Max is more now, and the new balance is there before it', (tester) async {
        final h = await maxGrew(tester);
        final container = h.container(tester);
        h.session.late = () async {
          while (container.read(homeProvider).value?.summary.spendable != epic(90)) {
            await Future<void>.delayed(const Duration(milliseconds: 10));
          }
        };
        await waits(tester, h, epic(90) - h.session.fee);
      });

      testWidgets('the fee is another one', (tester) async {
        final h = await failed(tester);
        h.session.fee += BigInt.one;
        await waits(tester, h, epic(1.5));
      });

      testWidgets('the fee did not come', (tester) async {
        final h = await failed(tester);
        h.session.feeError = const WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'no node');
        await waits(tester, h, epic(1.5));
      });
    });

    testWidgets('changing recipient recomputes the default', (tester) async {
      final h = paired();
      await open(tester, h, anna);
      await flip(tester);
      expect(pairedOn(tester), isFalse);
      // Another address: no selector. Anna again: the default, not the earlier tap.
      await tester.tap(find.byKey(sendRecipientClearKey));
      await tester.pumpAndSettle();
      await _enter(tester, _l.sendToLabel, 'es${'b' * 50}@epicbox.epiccash.com');
      expect(find.byKey(sendRouteKey), findsNothing);
      await tester.tap(find.byKey(sendRecipientClearKey));
      await tester.pumpAndSettle();
      await _enter(tester, _l.sendToLabel, anna);
      expect(pairedOn(tester), isTrue);
    });
  });
}

const Key _askKey = ValueKey('test-ask-move');

/// A button that shows [p]'s relay move the way the pairing notices do.
class _Ask extends ConsumerWidget {
  const _Ask(this.p);

  final PairingRecord p;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: Center(
      child: TextButton(key: _askKey, onPressed: () => askPhoneRelayMove(context, ref, p), child: const Text('Ask')),
    ),
  );
}
