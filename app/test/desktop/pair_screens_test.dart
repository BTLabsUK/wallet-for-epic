// SPDX-License-Identifier: Apache-2.0
// The desktop's Pair page (pairing v3): Your invite with Copy invite and the name they see,
// Have their invite? with the Paste field, an invite pasted and answered, the wait with the
// answer by hand and the confirmation field, an answer pasted (the confirmation box), the
// words check without Skip, and Pair on the contact pane.
import 'dart:async';

import 'package:epic_wallet/src/advanced.dart' show NetworkMode;
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/pairing_state.dart' show deskPairingsProvider, deskSeenAsProvider;
import 'package:epic_wallet/src/desktop/screens/pairing/desk_allow_row.dart' show deskMatchedAllowKey;
import 'package:epic_wallet/src/desktop/screens/pairing/pair_screens.dart';
import 'package:epic_wallet/src/desktop/screens/wallet/contacts_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/invite_links.dart' show invitePageProvider;
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/pairing_api.dart' show pairDomainHold;
import 'package:epic_wallet/src/pairing_fake.dart';
import 'package:epic_wallet/src/models.dart' show PairingInvitePreview, PairingParty;
import 'package:epic_wallet/src/pairing_text.dart' show InviteSource, pairReplyFallbackAfter, relayHostOf, unnamedPeerName;
import 'package:epic_wallet/src/ui/key_picture.dart' show KeyPictureView;
import 'package:epic_wallet/src/trust/policy.dart';
import 'package:epic_wallet/src/wallet_service.dart' show PairingEndReason, PairingState;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

final _l = englishStrings;
late ProviderContainer _c;
late MockDeskWallet _mock;
String? _clip;

FakePairing get _pairing => _mock.pairing;

/// What a service of the kind an earlier version could list at still claims: bit 5 is reserved.
const int _serviceBits = featureStatusNotices | featureListingReserved;

final String _anna = 'es${'a' * 50}@epicbox.epiccash.com';

Future<void> _real(WidgetTester tester, [int ms = 400]) async {
  await tester.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

// Real time for the wallet's futures, then the dialog's cross-fade; the fake clock moves little.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> _open(WidgetTester tester, Widget screen, {NetworkMode? mode, bool epicbox = true, List<Override> overrides = const []}) async {
  tester.view.physicalSize = const Size(1280, 1100);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') _clip = (call.arguments as Map)['text'] as String?;
    if (call.method == 'Clipboard.getData') return <String, Object?>{'text': _clip};
    return null;
  });
  _clip = null;
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  _mock = MockDeskWallet(delay: Duration.zero);
  _c = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(_mock), ...overrides]);
  addTearDown(_c.dispose);
  await tester.runAsync(() async {
    await _c.read(deskProvider.notifier).refresh();
  });
  final n = _c.read(deskProvider.notifier);
  if (mode != null) {
    await tester.runAsync(() => n.saveSettings(_c.read(deskProvider).settings.copyWith(advanced: _c.read(deskProvider).settings.advanced.withMode(mode))));
  }
  if (!epicbox) {
    final s = _c.read(deskProvider).settings;
    await tester.runAsync(() => n.saveSettings(s.copyWith(payments: s.payments.copyWith(epicbox: false))));
  }
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: _c,
      child: MaterialApp(theme: buildDeskTheme(Brightness.dark), home: Scaffold(body: screen)),
    ),
  );
  await _real(tester);
}

Future<void> _paste(WidgetTester tester, String text) async {
  await tester.enterText(find.descendant(of: find.byKey(deskPairEnterKey), matching: find.byType(EditableText)), text);
  await tester.pump();
  await tester.tap(find.byKey(deskPairGoKey));
  await _real(tester);
}

void main() {
  setUpAll(initializeDateFormatting);
  setUp(deskForgetOpenChecks);

  testWidgets('the page: Your invite as a QR, Copy invite, the footnote, the name they see, Have their invite?', (tester) async {
    await _open(tester, const DeskPairScreen());
    for (final t in [_l.pairYourCode, _l.pairCodeCaption, _l.pairStandingFootnote, _l.pairHaveTheirCode, _l.pairPasteField]) {
      expect(find.text(t), findsWidgets, reason: t);
    }
    expect(find.byType(EQr), findsOneWidget);
    expect(_pairing.standing, isNotNull);
    final standing = _pairing.standing!.id;
    expect((await tester.runAsync(_pairing.pairings))!.where((r) => r.id == standing), isEmpty, reason: 'an unused invite is no row');
    await tester.tap(find.byKey(deskPairCopyInviteKey));
    await _real(tester);
    // The invite page from the settings: Copy invite carries its https link.
    final page = ProviderScope.containerOf(tester.element(find.byType(DeskPairScreen))).read(invitePageProvider);
    expect(_clip, _l.pairInviteMessage(deskPairingInviteText(_pairing.standing!, invitePage: page)));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Your invite answered: Waiting for them with Check the words; heard: Paired with them, no spinner', (tester) async {
    await _open(tester, const DeskPairScreen());
    final id = _pairing.standing!.id;
    _pairing.answerInvite(id, name: 'Lol', features: featureStatusNotices);
    await _real(tester);
    expect(find.text(_l.pairWaitingFor('Lol')), findsOneWidget);
    expect(find.byKey(deskPairCheckWordsKey), findsOneWidget);
    _pairing.hear(id);
    await _real(tester);
    expect(find.text(_l.pairPairedWith('Lol')), findsOneWidget);
    expect(find.text(_l.pairAnsweredFinishing('Lol')), findsNothing);
    expect(find.byType(ESpinner), findsNothing);
    expect(find.byKey(deskPairCheckWordsKey), findsOneWidget, reason: 'the words are still to check');
  });

  testWidgets('Change: the name they see is kept in the settings and the invite is made anew', (tester) async {
    await _open(tester, const DeskPairScreen());
    final before = _pairing.standing!.id;
    await tester.tap(find.byKey(deskPairChangeNameKey));
    await _real(tester);
    await tester.enterText(find.descendant(of: find.byKey(deskPairNameKey), matching: find.byType(EditableText)), 'Alexander');
    await tester.tap(find.byKey(deskPairNameSaveKey));
    await _real(tester);
    expect(_c.read(deskSeenAsProvider), 'Alexander');
    expect(_c.read(deskProvider).settings.pairingSeenAs, 'Alexander');
    expect(_pairing.standing!.id, isNot(before));
    expect(find.text(_l.pairSeenAsLine('Alexander')), findsOneWidget);
  });

  testWidgets('no name by default, even when the wallet has one; an empty name clears it', (tester) async {
    await _open(tester, const DeskPairScreen());
    expect(_c.read(deskSeenAsProvider), isEmpty, reason: 'the wallet name is no default');
    expect(_pairing.standingName, unnamedPeerName);
    expect(find.text(_l.pairSeenAsNone), findsOneWidget);
    await _c.read(deskSeenAsProvider.notifier).set('Alexander');
    await _c.read(deskSeenAsProvider.notifier).set('');
    expect(_c.read(deskProvider).settings.pairingSeenAs, isEmpty);
  });

  testWidgets('framed for a contact: the title, captions and section name it', (tester) async {
    final anna = _c0Contact();
    await _open(tester, DeskPairScreen(arg: anna));
    expect(find.text(_l.pairWithName(anna.name)), findsOneWidget);
    expect(find.text(_l.pairCodeCaptionFor(anna.name)), findsOneWidget);
    expect(find.text(_l.pairHaveNamesCode(anna.name)), findsOneWidget);
  });

  testWidgets('Paste: not an invite says so; an invite opens Pair with …? by invite; Pair opens the wait, the confirm the words', (tester) async {
    await _open(tester, const DeskPairScreen());
    await _paste(tester, 'hello');
    expect(find.text(_l.pairNotACode), findsWidgets);
    await _paste(tester, _l.pairInviteMessage(_pairing.inviteLinkFrom(name: 'Anna')));
    expect(find.text(_l.pairIncomingTitle('Anna')), findsOneWidget);
    expect(find.byKey(deskPairNameKey), findsNothing, reason: 'no name field on the dialog');
    await tester.tap(find.byKey(deskIncomingPairKey));
    await _real(tester);
    expect(find.text(_l.pairPairingWith('Anna')), findsOneWidget);
    expect(find.byKey(deskWaitingAnswerKey), findsNothing);
    final answered = (await tester.runAsync(_pairing.pairings))!.where((r) => r.state == PairingState.pendingReply).single;
    _pairing.confirmAnswer(answered.id);
    await _real(tester);
    expect(find.text(_l.sasDialogTitle('Anna')), findsOneWidget);
    expect(find.byKey(deskCheckMatchKey), findsOneWidget);
    expect(find.byKey(deskCheckNoMatchKey), findsOneWidget);
    expect(find.text(_l.sasSkip), findsNothing);
    await tester.tap(find.byKey(deskCheckMatchKey));
    await _real(tester);
    expect((await tester.runAsync(() => _pairing.pairing(answered.id)))!.state, PairingState.verified);
    // The result is where Allow invoices is: off, with its line, until the payer turns it on.
    expect(find.byKey(deskMatchedAllowKey), findsOneWidget);
    expect(tester.widget<ESwitch>(find.byKey(deskMatchedAllowKey)).value, isFalse);
    expect(find.text(_l.sasAllowOffLine('Anna')), findsOneWidget);
    await tester.tap(find.byKey(deskMatchedAllowKey));
    await _real(tester);
    expect((await tester.runAsync(() => _pairing.pairing(answered.id)))!.allowInvoices, isTrue);
    expect(find.text(_l.sasAllowInvoicesHintDesktop('Anna')), findsOneWidget);
  });

  testWidgets('the wait, relay slow: Your answer with Copy and the confirmation field; the confirmation pasted opens the words', (tester) async {
    await _open(tester, const DeskPairScreen());
    await _paste(tester, _pairing.inviteLinkFrom(name: 'Anna'));
    await tester.tap(find.byKey(deskIncomingPairKey));
    await _real(tester);
    await tester.pump(pairReplyFallbackAfter + const Duration(seconds: 1));
    await _real(tester);
    expect(find.byKey(deskWaitingAnswerKey), findsOneWidget);
    expect(find.text(_l.pairYourAnswerBody), findsOneWidget);
    await tester.tap(find.byKey(deskWaitingCopyKey));
    await _real(tester);
    expect(_clip, contains('epiccash://pair-reply/'));
    final answered = (await tester.runAsync(_pairing.pairings))!.where((r) => r.state == PairingState.pendingReply).single;
    await tester.enterText(find.descendant(of: find.byKey(deskWaitingFinishKey), matching: find.byType(EditableText)), fakePairingLink('pair-confirm', {'t': answered.id}));
    await tester.tap(find.byKey(deskWaitingFinishGoKey));
    await _real(tester);
    expect(find.text(_l.sasDialogTitle('Anna')), findsOneWidget);
  });

  testWidgets('the wait: Close leaves the pairing pending', (tester) async {
    await _open(tester, const DeskPairScreen());
    await _paste(tester, _pairing.inviteLinkFrom(name: 'Anna'));
    await tester.tap(find.byKey(deskIncomingPairKey));
    await _real(tester);
    await tester.tap(find.byKey(deskWaitingCloseKey));
    await _real(tester);
    expect(find.byKey(deskWaitingCloseKey), findsNothing);
    expect((await tester.runAsync(_pairing.pairings))!.where((r) => r.state == PairingState.pendingReply), hasLength(1));
  });

  testWidgets('the wait: Cancel asks, then forgets the answer', (tester) async {
    await _open(tester, const DeskPairScreen());
    await _paste(tester, _pairing.inviteLinkFrom(name: 'Anna'));
    await tester.tap(find.byKey(deskIncomingPairKey));
    await _real(tester);
    await tester.tap(find.byKey(deskWaitingCancelKey));
    await _real(tester);
    expect(find.text(_l.pairCancelPairingTitle), findsOneWidget);
    await tester.tap(find.text(_l.pairCancelPairing));
    await _real(tester);
    expect((await tester.runAsync(_pairing.pairings))!.where((r) => r.state.isPending), isEmpty);
  });

  testWidgets('an answer pasted: the confirmation box with Copy, then the words', (tester) async {
    await _open(tester, const DeskPairScreen());
    final invite = _pairing.standing!;
    await _paste(tester, fakePairingLink('pair-reply', {'t': invite.id, 'n': 'Ola'}));
    expect(find.byKey(deskPairConfirmationKey), findsOneWidget);
    expect(find.text(_l.pairFinishCodeBody('Ola')), findsOneWidget);
    expect(_pairing.standing!.id, isNot(invite.id), reason: 'the used invite was replaced');
    await tester.tap(find.byKey(deskConfirmCopyKey));
    await _real(tester);
    expect(_clip, contains('epiccash://pair-confirm/'));
    await tester.tap(find.byKey(deskConfirmCheckKey));
    await _real(tester);
    expect(find.text(_l.sasDialogTitle('Ola')), findsOneWidget);
    Navigator.of(tester.element(find.byKey(deskCheckMatchKey))).pop();
    await _real(tester);
  });

  testWidgets('an automated peer: the check leads with the service wording', (tester) async {
    await _open(tester, const DeskPairScreen());
    _pairing.seedPaired(id: 'p-bot', name: 'Tipbot', state: PairingState.paired, peerProfile: 3);
    _c.invalidate(deskPairingsProvider);
    await _real(tester);
    unawaited(showDeskCheckWordsFor(tester.element(find.byKey(deskPairEnterKey)), 'p-bot'));
    await _real(tester);
    expect(find.text(_l.sasLeadExchange('Tipbot')), findsOneWidget);
    expect(find.text(_l.sasLead('Tipbot')), findsNothing);
    Navigator.of(tester.element(find.byKey(deskCheckMatchKey))).pop();
    await _real(tester);
  });

  testWidgets('They do not match ends the pairing, kept, with the notice', (tester) async {
    await _open(tester, const DeskPairScreen());
    _pairing.seedPaired(id: 'p-ola', name: 'Ola', state: PairingState.paired);
    _c.invalidate(deskPairingsProvider);
    await _real(tester);
    unawaited(showDeskCheckWordsFor(tester.element(find.byKey(deskPairEnterKey)), 'p-ola'));
    await _real(tester);
    await tester.tap(find.byKey(deskCheckNoMatchKey));
    await _real(tester);
    await tester.tap(find.widgetWithText(EButton, _l.sasNoMatch).last);
    await _real(tester);
    final r = (await tester.runAsync(() => _pairing.pairing('p-ola')))!;
    expect((r.state, r.endedReason), (PairingState.ended, PairingEndReason.mismatch));
    expect(find.text(_l.pairEndedNotice), findsOneWidget);
  });

  // The wait is open with the provider's records read before the confirm; the confirm's event
  // only marks them for a new read, so the dialog must ask the wallet, not the provider.
  Future<String> openWaitAfterAnswer(WidgetTester tester) async {
    await _open(
      tester,
      Builder(builder: (context) => TextButton(onPressed: () {}, child: const Text('host'))),
    );
    final preview = await tester.runAsync(() => _pairing.openInvite(_pairing.inviteLinkFrom(name: 'Anna')));
    final id = (await tester.runAsync(() => _pairing.acceptInvite(token: preview!.token, name: 'Alex')))!.id;
    _c.invalidate(deskPairingsProvider);
    await tester.runAsync(() => _c.read(deskPairingsProvider.future));
    unawaited(showEDialog<void>(tester.element(find.text('host')), dismissible: false, builder: (_) => DeskPairWaitingDialog(pairingId: id, name: 'Anna')));
    await _real(tester);
    expect(find.byKey(deskWaitingCloseKey), findsOneWidget);
    expect(_c.read(deskPairingsProvider).value!.singleWhere((r) => r.id == id).state, PairingState.pendingReply);
    return id;
  }

  testWidgets('the wait, a code confirmed: not Verified, so the words open and no toast', (tester) async {
    final id = await openWaitAfterAnswer(tester);
    _pairing.confirmAnswer(id);
    await _real(tester);
    expect((await tester.runAsync(() => _pairing.pairing(id)))!.state, PairingState.paired);
    expect(find.text(_l.sasDialogTitle('Anna')), findsOneWidget);
    expect(find.byKey(deskCheckMatchKey), findsOneWidget);
    expect(find.text(_l.pairPairedWith('Anna')), findsNothing);
  });

  // One window for every code: incoming, waiting, then the words AT ONCE after the confirm (a
  // domain is asked under them), then the result, in the
  // same route.
  Future<String> answerCode(WidgetTester tester, {FakeDomain? domain, List<Override> overrides = const []}) async {
    await _open(
      tester,
      overrides: overrides,
      Consumer(
        builder: (context, ref, _) => Center(
          child: TextButton(
            onPressed: () async {
              final preview = await _pairing.openInvite(_pairing.inviteLinkFrom(name: 'Anna', domain: domain, confirmAfter: const Duration(hours: 1)));
              if (context.mounted) unawaited(showDeskIncoming(context, ref, preview));
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await _real(tester);
    await tester.tap(find.byKey(deskIncomingPairKey));
    await _real(tester);
    expect(find.byKey(deskWaitingCloseKey), findsOneWidget);
    final id = _pairing.records.singleWhere((r) => r.state == PairingState.pendingReply).id;
    _c.invalidate(deskPairingsProvider);
    await tester.runAsync(() => _c.read(deskPairingsProvider.future));
    return id;
  }

  Future<String> answerDomainCode(WidgetTester tester, FakeDomainProof proof, Duration after) =>
      answerCode(tester, domain: (domain: 'anna.example', proof: proof, after: after));

  testWidgets('a code with no domain: the words at once, no waiting view, also from a peer that claims the reserved bit', (tester) async {
    final id = await answerCode(tester);
    _pairing.confirmAnswer(id, features: _serviceBits);
    await _settle(tester);
    expect(find.byKey(deskCheckMatchKey), findsOneWidget, reason: 'the words, not a wait');
    expect(find.text(_l.sasDialogTitle('Anna')), findsOneWidget);
    expect(find.byKey(deskDomainCheckingKey), findsNothing);
    expect(find.byType(EDialog), findsOneWidget);
    await tester.tap(find.byKey(deskCheckMatchKey));
    await _real(tester);
    expect((await tester.runAsync(() => _pairing.pairing(id)))!.state, PairingState.verified);
    await tester.pump(const Duration(hours: 2));
  });

  testWidgets('a code with a proven domain: the wait holds while it is checked, then Verified, no words', (tester) async {
    final id = await answerDomainCode(tester, FakeDomainProof.proven, const Duration(seconds: 2));
    expect(find.byType(EDialog), findsOneWidget);
    final waitFrame = tester.getRect(find.byType(Dialog));
    _pairing.confirmAnswer(id);
    await _settle(tester);
    expect(find.byKey(deskCheckMatchKey), findsNothing, reason: 'the words do not flash while the domain is checked');
    expect(find.byKey(deskWaitingCloseKey), findsOneWidget, reason: 'the wait holds');
    expect(tester.widget<Text>(find.byKey(deskWaitingStatusKey)).data, _l.deskPairDomainChecking('anna.example'));
    expect(tester.widget<EButton>(find.byKey(deskWaitingCancelKey)).onPressed, isNull, reason: 'the pairing is made: nothing to cancel');
    await tester.pump(const Duration(seconds: 3));
    await _real(tester);
    expect(find.byKey(deskCheckMatchKey), findsNothing);
    expect(find.byKey(deskDomainCheckingKey), findsNothing);
    expect(tester.widget<Text>(find.byKey(deskVerifiedByDomainKey)).data, _l.deskPairVerifiedByDomain('anna.example'));
    expect(find.text(_l.deskPairDomainVerifiedBody('Anna', 'anna.example')), findsOneWidget);
    expect(find.byType(EDialog), findsOneWidget, reason: 'one window to the end');
    expect(tester.getRect(find.byType(Dialog)), waitFrame, reason: 'and to the result');
    expect((await tester.runAsync(() => _pairing.pairing(id)))!.state, PairingState.verified);
    await tester.pump(const Duration(hours: 2));
  });

  testWidgets('a code whose domain does not answer: the wait holds up to the cap, then the words', (tester) async {
    final id = await answerDomainCode(tester, FakeDomainProof.unreachable, const Duration(seconds: 5));
    _pairing.confirmAnswer(id);
    await _settle(tester);
    expect(find.byKey(deskCheckMatchKey), findsNothing, reason: 'held while the domain is asked');
    await tester.pump(pairDomainHold + const Duration(seconds: 1));
    await _real(tester);
    expect(find.byKey(deskCheckMatchKey), findsOneWidget);
    expect(find.byType(EDialog), findsOneWidget, reason: 'the same window, not a new one');
    await tester.pump(const Duration(hours: 2));
  });

  testWidgets('a refused domain: the words show after the verdict, no Verified', (tester) async {
    final id = await answerDomainCode(tester, FakeDomainProof.refused, const Duration(seconds: 2));
    _pairing.confirmAnswer(id);
    await _settle(tester);
    await tester.pump(const Duration(seconds: 3));
    await _real(tester);
    expect(find.byKey(deskCheckMatchKey), findsOneWidget);
    expect(find.text(_l.deskPairDomainVerifiedBody('Anna', 'anna.example')), findsNothing);
    expect(find.byKey(deskDomainRefusedKey), findsOneWidget, reason: 'why the words are asked after all');
    expect(find.text(_l.deskPairDomainRefused('anna.example')), findsOneWidget);
    await tester.pump(const Duration(hours: 2));
  });

  testWidgets('the contact pane: Pair goes to the Pair page framed for the contact', (tester) async {
    await _open(tester, const ContactsScreen(arg: ContactsArgs(selectedId: 'c6')));
    await tester.tap(find.byKey(deskContactPairKey));
    await _real(tester);
    expect(_c.read(deskNavProvider).route, DeskRoute.pair);
    expect(_c.read(deskNavProvider).arg, isA<Contact>().having((c) => c.id, 'id', 'c6'));
  });

  group('Pair with …? body', () {
    Widget opener(PairingInvitePreview preview, InviteSource? source) => Consumer(
      builder: (context, ref, _) => Center(child: TextButton(onPressed: () => showDeskIncoming(context, ref, preview, source: source), child: const Text('open'))),
    );
    String? value(WidgetTester tester, Key key) {
      final at = find.byKey(key);
      if (at.evaluate().isEmpty) return null;
      return tester.widgetList<Text>(find.descendant(of: at, matching: find.byType(Text), matchRoot: true)).map((t) => t.data).join();
    }

    testWidgets('a pasted invite: the sealed line, Server, Source and the time left; no key, the initials', (tester) async {
      await _open(tester, const DeskPairScreen());
      _pairing.clock = DateTime.now;
      await _paste(tester, _l.pairInviteMessage(_pairing.inviteLinkFrom(name: 'Anna')));
      expect(find.text(_l.pairIncomingBody('Anna')), findsOneWidget);
      for (final label in [_l.pairIncomingServer, _l.pairIncomingSource, _l.pairExpiresIn]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(value(tester, deskIncomingServerKey), relayHostOf(_pairing.homeRelay));
      expect(value(tester, deskIncomingSourceKey), _l.pairIncomingSourcePasted);
      expect(value(tester, deskIncomingExpiresKey), _l.pairDurDays(6, 22));
      expect(find.byType(KeyPictureView), findsNothing);
      expect(find.byType(DeskPairAvatar), findsOneWidget);
      expect(find.byKey(deskIncomingPairKey), findsOneWidget);
      expect(find.byKey(deskIncomingNotNowKey), findsOneWidget);
    });

    testWidgets('a scanned shop invite with a key: the key picture, the server without its port', (tester) async {
      final preview = PairingInvitePreview(
        token: 't1',
        name: 'Pairing Demo Shop',
        expiresAt: DateTime.now().add(const Duration(hours: 2, minutes: 30, seconds: 20)),
        kind: PairingParty.shop,
        homeRelay: 'relay.example.com:443',
        inviteKey: Uint8List.fromList(List.generate(32, (i) => i * 7)),
      );
      await _open(tester, opener(preview, InviteSource.scanned));
      await tester.tap(find.text('open'));
      await _real(tester);
      expect(find.byType(KeyPictureView), findsOneWidget);
      expect(find.byType(DeskPairAvatar), findsNothing);
      expect(value(tester, deskIncomingServerKey), 'relay.example.com');
      expect(value(tester, deskIncomingSourceKey), _l.pairIncomingSourceScanned);
      expect(value(tester, deskIncomingExpiresKey), _l.pairDurHours(2, 30));
    });

    testWidgets('no server in the invite and no known source: those rows are left out', (tester) async {
      final preview = PairingInvitePreview(token: 't3', name: 'Bob', expiresAt: DateTime.now().add(const Duration(minutes: 30, seconds: 30)));
      await _open(tester, opener(preview, null));
      await tester.tap(find.text('open'));
      await _real(tester);
      expect(find.byKey(deskIncomingServerKey), findsNothing);
      expect(find.byKey(deskIncomingSourceKey), findsNothing);
      expect(find.text(_l.pairIncomingServer), findsNothing);
      expect(value(tester, deskIncomingExpiresKey), _l.pairDurMinutes(30));
    });
  });
}

Contact _c0Contact() => Contact(id: 'c1', name: 'Anna Kowalska', address: _anna);

