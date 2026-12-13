// SPDX-License-Identifier: Apache-2.0
// Settings › Security › Sites on the phone: empty at first, then one row per site, latest
// first. A row opens the site's sheet (its site key, first and last sign-in); Remove site takes
// it off this list, says so, and the note tells that the site keeps its own record.
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/signin/signin.dart';
import 'package:epic_wallet/src/signin/signin_sites.dart';
import 'package:epic_wallet/src/ui/notices.dart' show noticeProvider;
import 'package:epic_wallet/src/ui/signin/signin_sites_screen.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;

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

SignInRequest _request(String origin, {String? keyOrigin}) => SignInRequest(
  origin: origin,
  host: Uri.parse(origin).host,
  keyOrigin: keyOrigin ?? origin,
  related: keyOrigin != null && keyOrigin != origin,
  accountId: '02${'a1b2c3d4e5f60718' * 4}',
  expiresAtMs: 0,
  returnMode: SignInReturn.post,
  localDev: false,
);

void main() {
  Future<ProviderContainer> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          secretStoreProvider.overrideWithValue(MemorySecretStore()),
          sessionProvider.overrideWith(() => _Open(FakeWalletSession())),
          walletConfigProvider.overrideWith(_Mainnet.new),
        ],
        child: const MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SignInSitesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(SignInSitesScreen)));
  }

  testWidgets('no site yet: the empty line', (tester) async {
    await pump(tester);
    expect(find.byKey(signInSitesPageKey), findsOneWidget);
    expect(find.text(_l.deskSignInSitesLead), findsOneWidget);
    expect(find.byKey(signInSitesEmptyKey), findsOneWidget);
    expect(find.text(_l.deskSignInSitesEmpty), findsOneWidget);
  });

  testWidgets('a row per site; its sheet shows the key and the times; Remove site takes it off', (tester) async {
    final container = await pump(tester);
    final sites = container.read(phoneSignInSitesProvider.notifier);
    await sites.record(_request('https://shop.example'), into: sites.current);
    await sites.record(_request('https://forum.example', keyOrigin: 'https://shop.example'), into: sites.current);
    await tester.pumpAndSettle();
    expect(find.byKey(signInSitesEmptyKey), findsNothing);
    final forum = find.byKey(signInSiteRowKey('https://forum.example'));
    final shop = find.byKey(signInSiteRowKey('https://shop.example'));
    expect(tester.getTopLeft(forum).dy, lessThan(tester.getTopLeft(shop).dy), reason: 'latest first');
    expect(find.descendant(of: shop, matching: find.text(_l.deskSignInSignedToday)), findsOneWidget);

    await tester.tap(forum);
    await tester.pumpAndSettle();
    final sheet = find.byKey(signInSiteSheetKey);
    expect(find.descendant(of: sheet, matching: find.text('forum.example')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text(_l.deskSignInKeyFor('shop.example'))), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text(_l.deskSignInFirst)), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text(_l.deskSignInLast)), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text(_l.deskSignInRemoveNote)), findsOneWidget);

    await tester.tap(find.byKey(signInSiteRemoveKey));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(forum, findsNothing);
    expect(shop, findsOneWidget);
    expect([for (final n in container.read(noticeProvider).all) n.text], [_l.deskSignInRemovedSite('forum.example')]);
    expect((await container.read(phoneSignInSitesProvider.future)).single.host, 'shop.example');
    container.read(noticeProvider.notifier).clear();
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
