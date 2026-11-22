// SPDX-License-Identifier: Apache-2.0
// The ways a link or invite reaches the app: an https link of the invite page (any host),
// a shared message with one in it, and the desktop runner's hand-off. The Android intent filters
// are checked by the debug build's manifest merge; here is what Dart does with the text.
import 'package:epic_wallet/src/invite_links.dart';
import 'package:epic_wallet/src/scan/incoming_link.dart';
import 'package:epic_wallet/src/recipient.dart' show Recipient;
import 'package:epic_wallet/src/scan/scan_router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

AddressVerdict _invalid(Recipient _) => AddressVerdict.invalid;

const _pairRest = '1/AbC_d-ef0123456789xyz';

final _payLink = 'epic:es${'a' * 50}@epicbox.example.org?amount=1.5';

/// A link of the kind a listing service handed out up to 26.11.5: the wallet no longer reads it.
const _oldPay = '1/AAECAwQFBgcICQoLDA0ODw';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('links the wallet does not read', () {
    test('a payment link of a listing service, in either form, is no payment', () {
      for (final text in ['epiccash://pay/$_oldPay', 'https://links.example/p#$_oldPay', 'Pay me here:\nhttps://links.example/p#$_oldPay\nThanks!']) {
        expect(classifyScan(text, check: _invalid), isA<UnknownCode>(), reason: text);
      }
    });

    test('any other text or https URL is a code the wallet does not read', () {
      for (final text in ['hello there', 'https://example.org/', 'https://example.org/p', 'https://example.org/other#1/abc']) {
        expect(classifyScan(text, check: _invalid), isA<UnknownCode>(), reason: text);
      }
    });
  });

  group('invites from an https link', () {
    test('/pair#… of any host is a pairing invite, /p#… is not', () {
      for (final host in ['epiccash.btlabs.uk', 'invite.example.org']) {
        expect(parseInvite('https://$host/pair#$_pairRest'), const InviteLink(InviteKind.pair, 'epiccash://pair/$_pairRest'));
      }
      expect(parseInvite('https://links.example/p#$_oldPay'), isNull);
    });
  });

  group('the link notifier', () {
    ProviderContainer container() {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      return c;
    }

    test('an https link that is no invite is held for the router, fragment intact', () {
      final c = container();
      const link = 'https://links.example/p#$_oldPay';
      c.read(incomingLinkProvider.notifier).deliver(link);
      expect(c.read(incomingLinkProvider)?.text, link);
      expect(c.read(inviteInboxProvider).held, isNull);
    });

    test('an https invite goes to the invite inbox, not the router', () {
      final c = container();
      c.read(incomingLinkProvider.notifier).deliver('https://epiccash.btlabs.uk/pair#$_pairRest');
      expect(c.read(incomingLinkProvider), isNull);
      expect(c.read(inviteInboxProvider).held?.kind, InviteKind.pair);
    });

    test('shared text goes to the router, which decides', () {
      final c = container();
      c.read(incomingLinkProvider.notifier).deliver('some words');
      expect(c.read(incomingLinkProvider)?.text, 'some words');
    });
  });

  group('desktop hand-off', () {
    const channel = MethodChannel('epic_wallet/incoming_link');
    late Object? pending;

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      pending = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'takePending') return pending;
        return null;
      });
    });
    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
    });

    test('a long payment link the runner holds (a cold start) reaches the link notifier whole', () async {
      final link = '$_payLink&message=${'m' * 600}';
      expect(link.length, greaterThan(500));
      pending = link;
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c.read(incomingLinkProvider);
      c.read(inviteInboxProvider);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(incomingLinkProvider)?.text, link);
      expect(c.read(inviteInboxProvider).held, isNull);
    });

    test('a payment link on the command line reaches the link notifier', () async {
      final link = _payLink;
      final c = ProviderContainer(overrides: [launchArgumentsProvider.overrideWithValue(['--flag', link])]);
      addTearDown(c.dispose);
      c.read(inviteInboxProvider);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(incomingLinkProvider)?.text, link);
    });

    test('a link opened while the app runs arrives over the channel', () async {
      final link = _payLink;
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c.read(inviteInboxProvider);
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(MethodCall('link', link)),
        (_) {},
      );
      expect(c.read(incomingLinkProvider)?.text, link);
    });

    test('an invite from the runner still goes to the inbox', () async {
      pending = 'epiccash://pair/$_pairRest';
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c.read(inviteInboxProvider);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(inviteInboxProvider).held?.kind, InviteKind.pair);
      expect(c.read(incomingLinkProvider), isNull);
    });
  });
}
