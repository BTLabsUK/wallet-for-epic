// SPDX-License-Identifier: Apache-2.0
// Sign-in links: the `epic-signin:` form and its web form (`https://<page>/signin?<query>`),
// which is mapped to the form LEPIC reads; what is not one; and the hosts a link names.
import 'package:epic_wallet/src/scan/incoming_link.dart' show maxLinkChars;
import 'package:epic_wallet/src/signin/signin_link.dart';
import 'package:flutter_test/flutter_test.dart';

const _query =
    'v=1&origin=https%3A%2F%2Fshop.example&net=mainnet&nonce=abc123&exp=2026-12-10T12%3A00%3A00Z'
    '&cb=https%3A%2F%2Fshop.example%2Fsignin%2Fdone';

void main() {
  group('parseSignInLink', () {
    test('a bare link stays as it is, with the scheme in lower case', () {
      expect(parseSignInLink('epic-signin:?$_query'), 'epic-signin:?$_query');
      expect(parseSignInLink('  EPIC-SIGNIN:?$_query\n'), 'epic-signin:?$_query');
    });

    test('the web form becomes the epic-signin: form with the same query', () {
      expect(parseSignInLink('https://epiccash.btlabs.uk/signin?$_query'), 'epic-signin:?$_query');
      expect(parseSignInLink('https://epiccash.btlabs.uk/signin/?$_query'), 'epic-signin:?$_query');
      // The query is taken as written: nothing is decoded or put in another order.
      expect(parseSignInLink('HTTPS://epiccash.btlabs.uk/signin?$_query&ret=redirect'), 'epic-signin:?$_query&ret=redirect');
      // A fragment is not part of the request.
      expect(parseSignInLink('https://epiccash.btlabs.uk/signin?$_query#top'), 'epic-signin:?$_query');
      // Any page may carry the request: LEPIC checks its content, never the page's host.
      expect(parseSignInLink('https://pages.example/wallet/signin?$_query'), 'epic-signin:?$_query');
    });

    test('a web link without the request, or on another path, is not a sign-in link', () {
      expect(parseSignInLink('https://epiccash.btlabs.uk/signin'), isNull);
      expect(parseSignInLink('https://epiccash.btlabs.uk/signin?lang=de'), isNull);
      expect(parseSignInLink('https://epiccash.btlabs.uk/signin?origin=a&nonce=b'), isNull);
      expect(parseSignInLink('https://epiccash.btlabs.uk/pair?$_query'), isNull);
      expect(parseSignInLink('http://epiccash.btlabs.uk/signin?$_query'), isNull);
      expect(parseSignInLink('https://epiccash.btlabs.uk/pair#1/abc'), isNull);
    });

    test('other links, text with spaces in it and overlong text are not sign-in links', () {
      expect(parseSignInLink(''), isNull);
      expect(parseSignInLink('epic:esabc?amount=1'), isNull);
      expect(parseSignInLink('epiccash://pair/abc'), isNull);
      expect(parseSignInLink('see epic-signin:?$_query'), isNull);
      expect(parseSignInLink('epic-signin:?$_query and more'), isNull);
      expect(signInLinkMaxChars, maxLinkChars, reason: 'one limit for every link');
      expect(parseSignInLink('epic-signin:?${'a' * maxLinkChars}'), isNull);
      expect(looksLikeSignInLink('epic-signin:?$_query'), isTrue);
      expect(looksLikeSignInLink('epiccash://invoice/1/abc'), isFalse);
    });
  });

  group('hosts', () {
    test('the site asking, and the site whose account it shares', () {
      final own = signInLinkHosts('epic-signin:?$_query')!;
      expect(own.site, 'shop.example');
      expect(own.primary, isNull);
      final related = signInLinkHosts('epic-signin:?$_query&primary=https%3A%2F%2Fmain.example')!;
      expect(related.site, 'shop.example');
      expect(related.primary, 'main.example');
    });

    test('a link that names no site has no hosts', () {
      expect(signInLinkHosts('epic-signin:'), isNull);
      expect(signInLinkHosts('epic-signin:?v=1&nonce=abc'), isNull);
      expect(signInLinkHosts('epic-signin:?origin=shop.example'), isNull);
    });

    test('an origin reads without its scheme, with a port it names', () {
      expect(originHost('https://shop.example'), 'shop.example');
      expect(originHost('http://localhost:8080'), 'localhost:8080');
      expect(originHost('shop.example'), '');
      expect(originHost(''), '');
    });
  });
}
