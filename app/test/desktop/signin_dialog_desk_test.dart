// SPDX-License-Identifier: Apache-2.0
// "Sign in to this site?" on the desktop: the request is checked first, then the dialog shows
// the site, whose account it shares, the site key and the line for a scanned code. Sign in
// posts the answer or opens the browser, lists the site and says "Signed in". A refusal shows
// its line, with Try again only where trying again can help. Node only shows the mode's line
// and asks the wallet nothing. Settings › Security › Sites lists the sites; Remove takes one
// off. The wallet is the mock's FakeSignIn.
import 'dart:async';

import 'package:epic_wallet/src/advanced.dart';
import 'package:epic_wallet/src/desktop/data/files.dart' show deskOpenUrlProvider;
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/signin_state.dart';
import 'package:epic_wallet/src/desktop/data/state.dart';
import 'package:epic_wallet/src/desktop/screens/signin/signin_dialog.dart';
import 'package:epic_wallet/src/desktop/screens/signin/sites_dialog.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/models.dart' show WalletError, WalletErrorKind;
import 'package:epic_wallet/src/network_gate.dart';
import 'package:epic_wallet/src/providers.dart' show secretStoreProvider;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/signin/signin.dart';
import 'package:epic_wallet/src/signin/signin_sites.dart';
import 'package:epic_wallet/src/ui/notices.dart' show Notice, noticeProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;

String _link(String origin, {String? primary, bool redirect = false}) =>
    'epic-signin:?v=1&origin=${Uri.encodeQueryComponent(origin)}&net=mainnet&nonce=abc123'
    '&exp=2026-12-10T12%3A00%3A00Z&cb=${Uri.encodeQueryComponent('$origin/signin/done')}'
    '${primary == null ? '' : '&primary=${Uri.encodeQueryComponent(primary)}'}'
    '${redirect ? '&ret=redirect' : ''}';

final _shop = _link('https://shop.example');

void main() {
  late ProviderContainer container;
  late FakeSignIn fake;
  late MemorySecretStore secrets;
  late List<String> opened;

  Future<void> pump(WidgetTester tester, {NetworkMode mode = NetworkMode.standard}) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    secrets = MemorySecretStore();
    opened = [];
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        secretStoreProvider.overrideWithValue(secrets),
        deskOpenUrlProvider.overrideWithValue((url) async {
          opened.add(url);
          return true;
        }),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(() => NetGate.set(NetworkMode.standard));
    await tester.runAsync(() async {
      final n = container.read(deskProvider.notifier);
      await n.refresh();
      if (mode != NetworkMode.standard) {
        await n.saveSettings(
          container.read(deskProvider).settings.copyWith(advanced: AdvancedPrefs(networkMode: mode), tourSeen: true),
        );
      }
    });
    fake = (container.read(deskApiProvider) as MockDeskWallet).signInFake;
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

  // Never pumpAndSettle: the ring of a check or a sign-in under way never settles.
  Future<void> frames(WidgetTester tester, {int n = 10}) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> close(WidgetTester tester) async {
    container.read(noticeProvider.notifier).clear();
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }

  BuildContext page(WidgetTester tester) => tester.element(find.text('page'));

  Future<void> open(WidgetTester tester, String link, {bool fromQr = false}) async {
    unawaited(openDeskSignIn(page(tester), link, fromQr: fromQr));
    await frames(tester);
  }

  String textOf(WidgetTester tester, Key key) => tester.widget<Text>(find.byKey(key)).data!;

  /// The words inside the widget of [key].
  bool says(Key key, String text) =>
      find.descendant(of: find.byKey(key), matching: find.text(text)).evaluate().isNotEmpty;

  List<Notice> notices() => container.read(noticeProvider).all.toList();

  Future<List<SignInSite>> sites() => container.read(deskSignInSitesProvider.future);

  testWidgets('the request is checked first, then the site and its key show', (tester) async {
    await pump(tester);
    fake.checkHold = Completer<void>();
    await open(tester, _shop);
    expect(find.byKey(deskSignInCheckingKey), findsOneWidget);
    expect(find.text(_l.deskSignInTitle), findsNothing, reason: 'no question before the site is known');
    expect(find.byKey(deskSignInApproveKey), findsNothing);
    fake.checkHold!.complete();
    await frames(tester);
    expect(find.byKey(deskSignInCheckingKey), findsNothing);
    expect(find.text(_l.deskSignInTitle), findsOneWidget);
    expect(textOf(tester, deskSignInHostKey), 'shop.example');
    expect(textOf(tester, deskSignInSubKey), _l.deskSignInAsks);
    expect(says(deskSignInSiteKeyKey, _l.deskSignInKeyThisSite), isTrue);
    expect(find.text(_l.deskSignInLead), findsOneWidget);
    expect(find.byKey(deskSignInQrNoteKey), findsNothing);
    expect(find.byKey(deskSignInLocalKey), findsNothing);
    expect(fake.calls, ['check'], reason: 'nothing is signed before Sign in');
    await close(tester);
  });

  testWidgets('a site that shares another site\'s account names that site; a scanned code asks to compare', (
    tester,
  ) async {
    await pump(tester);
    await open(tester, _link('https://forum.example', primary: 'https://shop.example'), fromQr: true);
    expect(textOf(tester, deskSignInHostKey), 'forum.example');
    expect(textOf(tester, deskSignInSubKey), _l.deskSignInSameAccount('shop.example'));
    expect(says(deskSignInSiteKeyKey, _l.deskSignInKeyFor('shop.example')), isTrue);
    expect(says(deskSignInQrNoteKey, _l.deskSignInFromQr('forum.example')), isTrue);
    await close(tester);
  });

  testWidgets('a site on this computer is tagged as a local test site', (tester) async {
    await pump(tester);
    await open(tester, _link('http://localhost:8080'));
    expect(textOf(tester, deskSignInHostKey), 'localhost:8080');
    expect(says(deskSignInLocalKey, _l.deskSignInLocalDev), isTrue);
    await close(tester);
  });

  testWidgets('Sign in posts the answer, lists the site and says Signed in', (tester) async {
    await pump(tester);
    await open(tester, _shop);
    fake.approveHold = Completer<void>();
    await tester.tap(find.byKey(deskSignInApproveKey));
    await frames(tester, n: 3);
    expect(find.text(_l.deskSignInSending), findsOneWidget);
    expect(await tester.runAsync(sites), isEmpty, reason: 'listed only once the site has the answer');
    fake.approveHold!.complete();
    await frames(tester);
    expect(find.byKey(deskSignInHostKey), findsNothing);
    expect(fake.calls, ['check', 'approve']);
    expect(opened, isEmpty);
    final toast = notices().single;
    expect(toast.title, _l.deskSignInDone);
    expect(toast.text, 'shop.example');
    final listed = (await tester.runAsync(sites))!.single;
    expect(listed.host, 'shop.example');
    expect(listed.accountId, fake.accountId);
    expect(secrets.values.keys.single, 'signin.sites.mainnet.legacy-mainnet');
    await close(tester);
  });

  testWidgets('a site that takes the answer through the browser: the browser opens', (tester) async {
    await pump(tester);
    await open(tester, _link('https://shop.example', redirect: true));
    await tester.tap(find.byKey(deskSignInApproveKey));
    await frames(tester);
    expect(opened, ['https://shop.example/signin/done?epic_signin=ZmFrZQ']);
    expect(find.byKey(deskSignInHostKey), findsNothing);
    expect(notices().single.title, _l.deskSignInDone);
    await close(tester);
  });

  testWidgets('a lock while signing in closes the dialog: no browser, no site listed', (tester) async {
    await pump(tester);
    await open(tester, _link('https://shop.example', redirect: true));
    fake.approveHold = Completer<void>();
    await tester.tap(find.byKey(deskSignInApproveKey));
    await frames(tester, n: 3);
    await tester.runAsync(() => container.read(deskProvider.notifier).lock());
    await frames(tester);
    expect(find.byKey(deskSignInHostKey), findsNothing, reason: 'the dialog closed on the lock');
    expect(find.text('page'), findsOneWidget, reason: 'only the dialog was closed');
    fake.approveHold!.complete();
    await frames(tester);
    expect(find.text('page'), findsOneWidget);
    expect(opened, isEmpty);
    expect(secrets.values, isEmpty);
    expect(notices(), isEmpty);
    await close(tester);
  });

  testWidgets('a request that cannot be used: its line and Close, no Try again', (tester) async {
    await pump(tester);
    fake.failNext = const WalletError(kind: WalletErrorKind.signInExpired, message: 'expired');
    await open(tester, _shop);
    expect(says(deskSignInErrorKey, _l.deskSignInErrExpired), isTrue);
    expect(find.byKey(deskSignInApproveKey), findsNothing);
    expect(find.byKey(deskSignInRetryKey), findsNothing);
    await tester.tap(find.byKey(deskSignInCancelKey));
    await frames(tester);
    expect(find.byKey(deskSignInErrorKey), findsNothing);
    expect(notices(), isEmpty);
    await close(tester);
  });

  testWidgets('a site that is not linked to the one it names: both names, nothing sent', (tester) async {
    await pump(tester);
    fake.failNext = const WalletError(kind: WalletErrorKind.signInNotRelated, message: 'not listed');
    await open(tester, _link('https://other.example', primary: 'https://shop.example'));
    expect(says(deskSignInErrorKey, _l.deskSignInErrNotRelated('other.example', 'shop.example')), isTrue);
    expect(find.byKey(deskSignInRetryKey), findsNothing);
    expect(fake.calls, ['check']);
    await close(tester);
  });

  testWidgets('a site that did not answer: Try again signs in again', (tester) async {
    await pump(tester);
    await open(tester, _shop);
    fake.failApprove = const WalletError(kind: WalletErrorKind.signInSiteUnreachable, message: 'timeout');
    await tester.tap(find.byKey(deskSignInApproveKey));
    await frames(tester);
    expect(says(deskSignInErrorKey, _l.deskSignInErrUnreachable), isTrue);
    expect(textOf(tester, deskSignInHostKey), 'shop.example', reason: 'the site stays on the dialog');
    await tester.tap(find.byKey(deskSignInRetryKey));
    await frames(tester);
    expect(fake.calls, ['check', 'approve', 'approve']);
    expect(notices().single.title, _l.deskSignInDone);
    expect((await tester.runAsync(sites))!.single.host, 'shop.example');
    await close(tester);
  });

  testWidgets('Node only: the mode\'s line, and the wallet is not asked', (tester) async {
    await pump(tester, mode: NetworkMode.nodeOnly);
    await open(tester, _shop);
    expect(says(deskSignInBlockedKey, _l.netBlockNodeOnly), isTrue);
    expect(find.byKey(deskSignInCheckingKey), findsNothing);
    expect(find.byKey(deskSignInApproveKey), findsNothing);
    expect(fake.calls, isEmpty);
    await tester.tap(find.byKey(deskSignInCancelKey));
    await frames(tester);
    expect(find.byKey(deskSignInBlockedKey), findsNothing);
    await close(tester);
  });

  testWidgets('Sites: empty at first, then each site with Remove, which takes it off this list', (tester) async {
    await pump(tester);
    unawaited(showDeskSignInSites(page(tester)));
    await frames(tester);
    expect(find.byKey(deskSitesEmptyKey), findsOneWidget);
    await tester.tap(find.text(_l.commonClose));
    await frames(tester);

    await open(tester, _shop);
    await tester.tap(find.byKey(deskSignInApproveKey));
    await frames(tester);
    await open(tester, _link('https://forum.example', primary: 'https://shop.example'));
    await tester.tap(find.byKey(deskSignInApproveKey));
    await frames(tester);
    container.read(noticeProvider.notifier).clear();

    unawaited(showDeskSignInSites(page(tester)));
    await frames(tester);
    expect(find.byKey(deskSitesEmptyKey), findsNothing);
    expect(says(deskSiteRowKey('https://forum.example'), 'forum.example'), isTrue);
    expect(says(deskSiteRowKey('https://shop.example'), _l.deskSignInSignedToday), isTrue);
    expect(find.text(_l.deskSignInRemoveNote), findsOneWidget);
    await tester.tap(find.byKey(deskSiteRemoveKey('https://forum.example')));
    await frames(tester);
    expect(find.byKey(deskSiteRowKey('https://forum.example')), findsNothing);
    expect(find.byKey(deskSiteRowKey('https://shop.example')), findsOneWidget);
    final toast = notices().single;
    expect(toast.title, _l.deskSignInRemoved);
    expect(toast.text, 'forum.example');
    expect((await tester.runAsync(sites))!.single.host, 'shop.example');
    await close(tester);
  });
}
