// SPDX-License-Identifier: Apache-2.0
// Welcome's first start on the desktop: the brand, the greeting and the facts in one column,
// the ways in beside it; one column in a narrow window; nothing overflows in either theme.
import 'package:epic_wallet/src/desktop/data/desk_node.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/screens/onboarding/undercover_row.dart';
import 'package:epic_wallet/src/desktop/screens/onboarding/welcome_screen.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/network_gate.dart';
import 'package:epic_wallet/src/providers.dart' show secretStoreProvider;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/ui/kit/kit_brand_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

const _create = ValueKey('door-create'), _restore = ValueKey('door-restore'), _import = ValueKey('door-import');

void main() {
  late ProviderContainer container;

  tearDown(() {
    NetGate.releaseFirstStart();
    container.dispose();
  });

  /// Welcome in a [size] window; [held] is a fresh install (the Tor only row shows), [arg] the
  /// route's argument.
  Future<void> pump(WidgetTester tester, Size size, {bool held = true, bool light = false, Object? arg}) async {
    if (held) NetGate.holdFirstStart();
    container = ProviderContainer(
      overrides: [
        deskApiProvider.overrideWithValue(MockDeskWallet(delay: Duration.zero)),
        deskNodeProvider.overrideWithValue(MockDeskNode()),
        secretStoreProvider.overrideWithValue(MemorySecretStore()),
      ],
    );
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildDeskTheme(light ? Brightness.light : Brightness.dark),
          home: Scaffold(body: WelcomeScreen(arg: arg)),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> end(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  }

  Rect rect(WidgetTester tester, Finder f) => tester.getRect(f);

  for (final light in [false, true]) {
    testWidgets('1280x800, ${light ? 'Day' : 'Night'}: two columns, the ways in stacked on the right', (tester) async {
      await pump(tester, const Size(1280, 800), light: light);
      final brand = rect(tester, find.byType(KitBrandTile));
      final title = rect(tester, find.text(_l.firstRunTitle));
      final fact = rect(tester, find.text(_l.deskOnbWelcomeFactAccount));
      final create = rect(tester, find.byKey(_create));
      final restore = rect(tester, find.byKey(_restore));
      final import = rect(tester, find.byKey(_import));
      final tor = rect(tester, find.byKey(deskUndercoverKey));
      // The left column reads down from one edge: brand, greeting, facts.
      expect(title.left, brand.left);
      expect(title.top, greaterThan(brand.bottom));
      expect(fact.top, greaterThan(title.bottom));
      expect(fact.right, lessThan(create.left));
      // The right column: three cards of one width, one under another, then Tor only at their edge.
      expect(create.left, greaterThan(title.right));
      expect(restore.left, create.left);
      expect(import.left, create.left);
      expect(restore.width, create.width);
      expect(import.width, create.width);
      expect(restore.top, greaterThan(create.bottom));
      expect(import.top, greaterThan(restore.bottom));
      expect(tor.top, greaterThan(import.bottom));
      expect(tor.left, inInclusiveRange(create.left, create.left + 24));
      // Both columns sit across the window's middle.
      expect(create.top, lessThan(400));
      expect(import.bottom, greaterThan(400));
      expect(brand.top, lessThan(400));
      expect(fact.top, greaterThan(400));
      expect(tester.takeException(), isNull);
      await end(tester);
    });
  }

  testWidgets('the facts say what the wallet needs, without the old repeat', (tester) async {
    await pump(tester, const Size(1280, 800));
    expect(find.text(_l.deskOnbWelcomeFactAccount), findsOneWidget);
    expect(find.text(_l.deskOnbWelcomeFactAccountText), findsOneWidget);
    expect(_l.deskOnbWelcomeFactAccountText, isNot(contains(_l.deskOnbWelcomeFactAccount)));
    expect(tester.takeException(), isNull);
    await end(tester);
  });

  testWidgets('a narrow window: one column, the greeting, the ways in, then the facts', (tester) async {
    await pump(tester, const Size(760, 900));
    final title = rect(tester, find.text(_l.firstRunTitle));
    final create = rect(tester, find.byKey(_create));
    final import = rect(tester, find.byKey(_import));
    final fact = rect(tester, find.text(_l.deskOnbWelcomeFactAccount));
    expect(create.top, greaterThan(title.bottom));
    expect(create.left, title.left);
    expect(fact.top, greaterThan(import.bottom));
    expect(tester.takeException(), isNull);
    await end(tester);
  });

  testWidgets('a short window and a small one lay out without an overflow', (tester) async {
    await pump(tester, const Size(1280, 620));
    expect(find.byKey(_create), findsOneWidget);
    expect(tester.takeException(), isNull);
    await end(tester);
    container.dispose();
    await pump(tester, const Size(640, 480));
    expect(find.byKey(_create), findsOneWidget);
    expect(tester.takeException(), isNull);
    await end(tester);
  });

  testWidgets('Add a wallet keeps one centred column, without the greeting or the facts', (tester) async {
    await pump(tester, const Size(1280, 800), held: false, arg: 'add');
    expect(find.text(_l.deskOnbWelcomeAdd), findsOneWidget);
    expect(find.text(_l.firstRunTitle), findsNothing);
    expect(find.text(_l.deskOnbWelcomeFactAccount), findsNothing);
    final create = rect(tester, find.byKey(_create));
    final import = rect(tester, find.byKey(_import));
    expect(create.center.dx, 640);
    expect(import.left, create.left);
    expect(import.top, greaterThan(create.bottom));
    expect(tester.takeException(), isNull);
    await end(tester);
  });
}
