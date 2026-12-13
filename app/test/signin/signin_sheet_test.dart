// SPDX-License-Identifier: Apache-2.0
// "Sign in to this site?" on the phone: the request is checked first (a ring while it runs),
// then the sheet shows the site, whose account it shares, the site key, the line for a scanned
// code and the tag of a local test site. Sign in posts the answer or opens the browser, lists
// the site and says "Signed in to <site>". A refusal shows its line, with Try again only where
// trying again can help. Node only and Kill switch show the mode's line and ask the wallet
// nothing. The wallet is FakeSignIn.
import 'dart:async';

import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/network_gate.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/scan/scan_checks.dart' show CodeOrigin;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/signin/signin.dart';
import 'package:epic_wallet/src/signin/signin_sites.dart';
import 'package:epic_wallet/src/ui/net_block.dart' show netBlockNoteKey;
import 'package:epic_wallet/src/ui/notices.dart' show noticeProvider;
import 'package:epic_wallet/src/ui/signin/signin_sheet.dart';
import 'package:epic_wallet/src/ui/theme/advanced.dart';
import 'package:epic_wallet/src/wallet_service.dart';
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

class _Open extends SessionNotifier {
  _Open(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;

  @override
  void lock({bool Function(WalletSession session)? handOff}) => state = null;
}

class _Mainnet extends WalletConfigNotifier {
  @override
  WalletConfig? build() => mainnetPreset.config(dataDir: '/fake/wallets/mainnet', nodeUrl: mainnetPreset.nodeUrl);
}

void main() {
  late FakeWalletSession session;
  late FakeSignIn fake;
  late MemorySecretStore secrets;
  late List<String> opened;
  late bool browserOpens;

  setUp(() {
    session = FakeWalletSession();
    fake = session.signInFake;
    secrets = MemorySecretStore();
    opened = [];
    browserOpens = true;
  });

  Future<void> pump(WidgetTester tester, {NetworkMode mode = NetworkMode.standard}) async {
    tester.view.physicalSize = const Size(1080, 4800);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          secretStoreProvider.overrideWithValue(secrets),
          sessionProvider.overrideWith(() => _Open(session)),
          walletConfigProvider.overrideWith(_Mainnet.new),
          signInOpenUrlProvider.overrideWithValue((url) async {
            opened.add(url);
            return browserOpens;
          }),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => AdvancedOptions(prefs: AdvancedPrefs(networkMode: mode), child: child!),
          home: Scaffold(body: Consumer(builder: (_, _, _) => const Text('home'))),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  // Never pumpAndSettle: the ring of a check or a sign-in under way never settles.
  Future<void> frames(WidgetTester tester, {int n = 8}) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }

  BuildContext home(WidgetTester tester) => tester.element(find.text('home'));
  ProviderContainer scope(WidgetTester tester) => ProviderScope.containerOf(home(tester));

  Future<void> open(WidgetTester tester, String text, {CodeOrigin origin = CodeOrigin.link}) async {
    unawaited(openSignInText(home(tester), text, origin: origin));
    await frames(tester);
  }

  String textOf(WidgetTester tester, Key key) => tester.widget<Text>(find.byKey(key)).data!;

  /// The words inside the widget of [key].
  bool says(Key key, String text) =>
      find.descendant(of: find.byKey(key), matching: find.text(text)).evaluate().isNotEmpty;

  List<String> notices(WidgetTester tester) => [for (final n in scope(tester).read(noticeProvider).all) n.text];

  Future<List<SignInSite>> sites(WidgetTester tester) => scope(tester).read(phoneSignInSitesProvider.future);

  testWidgets('the request is checked first, then the site and its key show', (tester) async {
    await pump(tester);
    fake.checkHold = Completer<void>();
    await open(tester, _shop);
    expect(find.byKey(signInCheckingKey), findsOneWidget);
    expect(find.text(_l.deskSignInChecking), findsOneWidget);
    expect(find.text(_l.deskSignInTitle), findsNothing, reason: 'no question before the site is known');
    expect(find.byKey(signInApproveKey), findsNothing);
    fake.checkHold!.complete();
    await frames(tester);
    expect(find.byKey(signInCheckingKey), findsNothing);
    expect(find.text(_l.deskSignInTitle), findsOneWidget);
    expect(textOf(tester, signInHostKey), 'shop.example');
    expect(textOf(tester, signInSubKey), _l.deskSignInAsks);
    expect(says(signInSiteKeyKey, _l.deskSignInSiteKey), isTrue);
    expect(says(signInSiteKeyKey, _l.deskSignInKeyThisSite), isTrue);
    expect(find.text(_l.deskSignInLead), findsOneWidget);
    expect(find.byKey(signInQrNoteKey), findsNothing);
    expect(find.byKey(signInLocalKey), findsNothing);
    expect(find.byKey(signInApproveKey), findsOneWidget);
    expect(fake.calls, ['check'], reason: 'nothing is signed before Sign in');
    await close(tester);
  });

  testWidgets('the web form of the link opens the same sheet', (tester) async {
    await pump(tester);
    await open(tester, 'https://epiccash.btlabs.uk/signin?${_shop.substring('epic-signin:?'.length)}');
    expect(textOf(tester, signInHostKey), 'shop.example');
    await close(tester);
  });

  testWidgets('a site that shares another site\'s account names that site', (tester) async {
    await pump(tester);
    await open(tester, _link('https://forum.example', primary: 'https://shop.example'));
    expect(textOf(tester, signInHostKey), 'forum.example');
    expect(textOf(tester, signInSubKey), _l.deskSignInSameAccount('shop.example'));
    expect(says(signInSiteKeyKey, _l.deskSignInKeyFor('shop.example')), isTrue);
    expect(says(signInSiteKeyKey, _l.deskSignInKeyThisSite), isFalse);
    await close(tester);
  });

  testWidgets('a scanned code asks to compare the site name; a link does not', (tester) async {
    await pump(tester);
    await open(tester, _shop, origin: CodeOrigin.qr);
    expect(says(signInQrNoteKey, _l.deskSignInFromQr('shop.example')), isTrue);
    await close(tester);
  });

  testWidgets('a site on this device is tagged as a local test site', (tester) async {
    await pump(tester);
    await open(tester, _link('http://localhost:8080'));
    expect(textOf(tester, signInHostKey), 'localhost:8080');
    expect(says(signInLocalKey, _l.deskSignInLocalDev), isTrue);
    await close(tester);
  });

  testWidgets('Sign in posts the answer, lists the site and says so', (tester) async {
    await pump(tester);
    await open(tester, _shop);
    fake.approveHold = Completer<void>();
    await tester.tap(find.byKey(signInApproveKey));
    await frames(tester, n: 3);
    expect(find.text(_l.deskSignInSending), findsOneWidget);
    expect(await sites(tester), isEmpty, reason: 'listed only once the site has the answer');
    fake.approveHold!.complete();
    await frames(tester);
    expect(find.byKey(signInSheetKey), findsNothing);
    expect(fake.calls, ['check', 'approve']);
    expect(opened, isEmpty);
    expect(notices(tester), contains(_l.deskSignInDoneAt('shop.example')));
    final listed = (await sites(tester)).single;
    expect(listed.host, 'shop.example');
    expect(listed.origin, 'https://shop.example');
    expect(listed.accountId, fake.accountId);
    expect(secrets.values.keys.single, startsWith('signin.sites.mainnet.'));
    await close(tester);
  });

  testWidgets('a site that takes the answer through the browser: the browser opens', (tester) async {
    await pump(tester);
    await open(tester, _link('https://shop.example', redirect: true));
    await tester.tap(find.byKey(signInApproveKey));
    await frames(tester);
    expect(opened, ['https://shop.example/signin/done?epic_signin=ZmFrZQ']);
    expect(find.byKey(signInSheetKey), findsNothing);
    expect(notices(tester), contains(_l.deskSignInDoneAt('shop.example')));
    expect((await sites(tester)).single.host, 'shop.example');
    await close(tester);
  });

  testWidgets('a browser that did not open: the sheet stays and says so, nothing is listed', (tester) async {
    await pump(tester);
    browserOpens = false;
    await open(tester, _link('https://shop.example', redirect: true));
    await tester.tap(find.byKey(signInApproveKey));
    await frames(tester);
    expect(says(signInErrorKey, _l.deskSignInBrowserFailed), isTrue);
    expect(find.byKey(signInRetryKey), findsNothing);
    expect(await sites(tester), isEmpty);
    expect(notices(tester), isEmpty);
    await close(tester);
  });

  testWidgets('a request that cannot be used: its line and Close, no Sign in, no Try again', (tester) async {
    await pump(tester);
    fake.failNext = const WalletError(kind: WalletErrorKind.signInExpired, message: 'expired');
    await open(tester, _shop);
    expect(says(signInErrorKey, _l.deskSignInErrExpired), isTrue);
    expect(find.byKey(signInApproveKey), findsNothing);
    expect(find.byKey(signInRetryKey), findsNothing);
    expect(find.text(_l.commonClose), findsOneWidget);
    await tester.tap(find.byKey(signInCancelKey));
    await frames(tester);
    expect(find.byKey(signInSheetKey), findsNothing);
    expect(fake.calls, ['check']);
    await close(tester);
  });

  testWidgets('a site that is not linked to the one it names: both names, nothing sent', (tester) async {
    await pump(tester);
    fake.failNext = const WalletError(kind: WalletErrorKind.signInNotRelated, message: 'not listed');
    await open(tester, _link('https://other.example', primary: 'https://shop.example'));
    expect(says(signInErrorKey, _l.deskSignInErrNotRelated('other.example', 'shop.example')), isTrue);
    expect(find.byKey(signInRetryKey), findsNothing);
    await close(tester);
  });

  testWidgets('a site that did not answer: Try again signs in again', (tester) async {
    await pump(tester);
    await open(tester, _shop);
    fake.failApprove = const WalletError(kind: WalletErrorKind.signInSiteUnreachable, message: 'timeout');
    await tester.tap(find.byKey(signInApproveKey));
    await frames(tester);
    expect(says(signInErrorKey, _l.deskSignInErrUnreachable), isTrue);
    expect(textOf(tester, signInHostKey), 'shop.example', reason: 'the site stays on the sheet');
    expect(await sites(tester), isEmpty);
    await tester.tap(find.byKey(signInRetryKey));
    await frames(tester);
    expect(fake.calls, ['check', 'approve', 'approve']);
    expect(find.byKey(signInSheetKey), findsNothing);
    expect(notices(tester), contains(_l.deskSignInDoneAt('shop.example')));
    expect((await sites(tester)).single.host, 'shop.example');
    await close(tester);
  });

  testWidgets('the other site could not be asked: Try again checks again', (tester) async {
    await pump(tester);
    fake.failNext = const WalletError(kind: WalletErrorKind.signInRelatedUnavailable, message: 'timeout');
    await open(tester, _link('https://forum.example', primary: 'https://shop.example'));
    expect(says(signInErrorKey, _l.deskSignInErrRelatedDown('forum.example', 'shop.example')), isTrue);
    await tester.tap(find.byKey(signInRetryKey));
    await frames(tester);
    expect(fake.calls, ['check', 'check']);
    expect(textOf(tester, signInHostKey), 'forum.example');
    expect(find.byKey(signInApproveKey), findsOneWidget);
    await close(tester);
  });

  testWidgets('the wallet locks while the sheet is open: it closes and signs nothing', (tester) async {
    await pump(tester);
    await open(tester, _shop);
    expect(find.byKey(signInSheetKey), findsOneWidget);
    (scope(tester).read(sessionProvider.notifier) as _Open).lock();
    await frames(tester);
    expect(find.byKey(signInSheetKey), findsNothing);
    expect(fake.calls, ['check']);
    await close(tester);
  });

  testWidgets('Cancel closes the sheet and signs nothing', (tester) async {
    await pump(tester);
    await open(tester, _shop);
    await tester.tap(find.byKey(signInCancelKey));
    await frames(tester);
    expect(find.byKey(signInSheetKey), findsNothing);
    expect(fake.calls, ['check']);
    expect(await sites(tester), isEmpty);
    await close(tester);
  });

  for (final mode in [NetworkMode.nodeOnly, NetworkMode.killSwitch]) {
    testWidgets('${mode.name}: the mode\'s line, and the wallet is not asked', (tester) async {
      await pump(tester, mode: mode);
      await open(tester, _shop);
      expect(find.byKey(signInSheetKey), findsOneWidget);
      expect(find.byKey(netBlockNoteKey), findsOneWidget);
      expect(find.byKey(signInCheckingKey), findsNothing);
      expect(find.byKey(signInApproveKey), findsNothing);
      expect(fake.calls, isEmpty);
      await tester.tap(find.byKey(signInCancelKey));
      await frames(tester);
      expect(find.byKey(signInSheetKey), findsNothing);
      await close(tester);
    });
  }

  testWidgets('Tor only keeps the browser shut: a sign-in through the browser is not offered', (tester) async {
    addTearDown(() => NetGate.set(NetworkMode.standard));
    await pump(tester);
    // The settings set the mode as they load, so Tor only (with Tor up) is set once the
    // sheet is checking.
    fake.checkHold = Completer<void>();
    await open(tester, _link('https://shop.example', redirect: true));
    NetGate.set(NetworkMode.torOnly);
    fake.checkHold!.complete();
    await frames(tester);
    expect(find.text(_l.deskSignInBrowserOff), findsOneWidget);
    expect(find.byKey(signInApproveKey), findsNothing);
    expect(fake.calls, ['check']);
    await close(tester);
  });

  testWidgets('text that is no sign-in link opens nothing', (tester) async {
    await pump(tester);
    expect(await openSignInText(home(tester), 'epiccash://invoice/1/abc', origin: CodeOrigin.paste), isFalse);
    await frames(tester, n: 2);
    expect(find.byKey(signInSheetKey), findsNothing);
    expect(fake.calls, isEmpty);
    await close(tester);
  });
}
