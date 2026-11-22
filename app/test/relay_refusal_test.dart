// SPDX-License-Identifier: Apache-2.0
// The core's refusals as the seam reads them (lib/src/relay_refusal.dart): which mailbox refused
// a post, and the epic1 address of an older version. The texts are the ones the core's tests
// pin. Synthetic data.
import 'package:epic_wallet/src/desktop/data/desk_errors.dart';
import 'package:epic_wallet/src/errors.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/models.dart';
import 'package:epic_wallet/src/relay_refusal.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

void main() {
  group('the wait a server asked for', () {
    test('reads in seconds, then in minutes rounded up', () {
      expect(refusalWaitText(_l, 1), 'The server asked to wait 1 second before the next try.');
      expect(refusalWaitText(_l, 119), 'The server asked to wait 119 seconds before the next try.');
      expect(refusalWaitText(_l, 120), 'The server asked to wait 2 minutes before the next try.');
      expect(refusalWaitText(_l, 121), 'The server asked to wait 3 minutes before the next try.');
    });

    test('follows the error text on both platforms, whatever the kind', () {
      const refused = WalletError(
        kind: WalletErrorKind.transportFailed,
        message: 'send failed: mailbox relay.test refused the post: Rate limit exceeded; retry in 20 s',
        retryAfterSecs: 20,
        refusal: PostRefusal(mailbox: 'relay.test'),
      );
      const wait = 'The server asked to wait 20 seconds before the next try.';
      expect(describeError(_l, refused), 'relay.test refused it. $wait');
      expect(deskErrorText(refused, _l), 'relay.test refused it. $wait');
      const other = WalletError(kind: WalletErrorKind.nodeUnreachable, message: 'busy', retryAfterSecs: 300);
      expect(describeError(_l, other), endsWith(' The server asked to wait 5 minutes before the next try.'));
      expect(deskErrorText(other, _l), endsWith(' The server asked to wait 5 minutes before the next try.'));
    });

    test('no wait, no sentence; an unnamed refusal keeps the plain text', () {
      const plain = WalletError(kind: WalletErrorKind.transportFailed, message: 'the relay refused the post: 429', refusal: PostRefusal());
      expect(describeError(_l, plain), isNot(contains('asked to wait')));
      expect(describeError(_l, plain), startsWith(_l.errorTransportFailed));
      expect(deskErrorText(plain, _l), _l.deskErrEpicboxUnreachable);
    });
  });

  test('the epic1 address of an older version has its own words on both platforms', () {
    const older = WalletError(kind: WalletErrorKind.epic1OlderVersion, message: 'epic1 address of an older wallet version');
    expect(describeError(_l, older), _l.deskE1ErrOlderVersion);
    expect(deskErrorText(older, _l), _l.deskE1ErrOlderVersion);
  });

  group('postRefusalOf', () {
    test('names the mailbox the core names', () {
      expect(
        postRefusalOf('send failed: mailbox relay.test:80 refused the post: Rate limit exceeded; retry in 20 s', mailbox: 'relay.test:80'),
        const PostRefusal(mailbox: 'relay.test:80'),
      );
      expect(
        postRefusalOf('mailbox relay.test:80 refused the post: Recipient mailbox is full; retry in 45 s', mailbox: 'relay.test:80'),
        const PostRefusal(mailbox: 'relay.test:80'),
      );
    });

    test('writes the default port as addresses do', () {
      expect(postRefusalOf('mailbox Box.Example:443 refused the post', mailbox: 'Box.Example:443'), const PostRefusal(mailbox: 'box.example'));
      expect(postRefusalOf('mailbox box.example:443 refused the post; retry in 5 s', mailbox: 'box.example:443')?.mailbox, 'box.example');
    });

    test('a refusal that names no mailbox', () {
      expect(postRefusalOf('the relay refused the post: 429'), const PostRefusal());
      expect(postRefusalOf('relay refused the post with InvalidRequest: too large'), const PostRefusal());
      expect(postRefusalOf('the relay refused the post', mailbox: '')?.mailbox, isNull);
    });

    test('no refusal in other errors', () {
      expect(postRefusalOf('relay unreachable: connection refused'), isNull);
      expect(postRefusalOf(''), isNull);
    });
  });
}
