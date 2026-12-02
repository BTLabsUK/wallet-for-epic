// SPDX-License-Identifier: Apache-2.0
// Send and Receive on mid-size and short windows (docs/design/adaptive-layout.md, part 4): the
// step strip follows the content column, a flow keeps to one side of a reported hinge, and the
// amount stays whole under the header on the iPhone Duo's short displays. With the real fonts,
// as the tour renders: they decide how many lines the amount step's content takes.
import 'dart:io';
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/relay_directory.dart';
import 'package:epic_wallet/src/send_preflight.dart';
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/adaptive.dart';
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/kit/kit_amount.dart' show KitAmountDisplay;
import 'package:epic_wallet/src/ui/kit/kit_headers.dart' show KitFlowHeader;
import 'package:epic_wallet/src/ui/kit/kit_keypad.dart' show KitKeypad;
import 'package:epic_wallet/src/ui/kit/kit_step_strip.dart';
import 'package:epic_wallet/src/ui/phone_motion.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart';
import 'package:epic_wallet/src/ui/send_screen.dart';
import 'package:epic_wallet/src/ui/theme/tokens.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/amounts.dart';
import 'support/send_finders.dart';
import 'support/send_pin.dart';

final _l = englishStrings;

/// A valid address for [FakeWalletService.validateEpicboxAddress].
final String _bob = '${'b' * 52}@epicbox.epiccash.com';

class _OpenSession extends SessionNotifier {
  _OpenSession(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

class _MainnetConfig extends WalletConfigNotifier {
  @override
  WalletConfig? build() => mainnetPreset.config(dataDir: '/fake/wallets/mainnet', nodeUrl: mainnetPreset.nodeUrl);
}

/// A price, so the amount has its line in money under it.
class _FixedPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => 0.42;
}

class _NoRelays implements RelayDirectory {
  @override
  Future<List<RelayStatus>> relays(String chain) async => const [];
}

/// The phone's own faces and icons, as the tour loads them.
Future<void> _loadFonts() async {
  Future<ByteData> read(String file) async =>
      ByteData.sublistView(Uint8List.fromList(await File('assets/fonts/$file').readAsBytes()));
  for (final (family, files) in [
    ('Inter', ['Inter-Regular.ttf', 'Inter-Medium.ttf', 'Inter-SemiBold.ttf']),
    ('Montserrat', ['Montserrat-SemiBold.ttf']),
    ('JetBrainsMonoNL', ['JetBrainsMonoNL-Regular.ttf']),
    ('Lucide', ['Lucide.ttf']),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(read(file));
    }
    await loader.load();
  }
}

/// A window of [size] dp, with [right] dp taken by a bar on its right (the Duo's camera bar).
void _window(
  WidgetTester tester,
  Size size, {
  double top = 0,
  double right = 0,
  List<DisplayFeature> features = const [],
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(top: top, right: right);
  tester.view.viewPadding = FakeViewPadding(top: top, right: right);
  tester.view.displayFeatures = features;
  addTearDown(tester.view.reset);
}

Widget _app(Widget home) => MaterialApp(
  theme: buildWalletTheme(protocolLight, Brightness.light),
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

/// Send on a funded wallet with change still on its way back, at the amount step with 12.5
/// entered; with [note], the note written and the page scrolled to its end, the furthest the
/// amount can go under the header.
Future<void> _pumpAmount(WidgetTester tester, {bool note = true, bool route = false}) async {
  final session = FakeWalletSession(
    summary: WalletSummary(
      lastConfirmedHeight: BigInt.from(2499990),
      minimumConfirmations: BigInt.from(3),
      total: epic(50),
      spendable: epic(40),
      awaitingConfirmation: BigInt.zero,
      awaitingFinalization: BigInt.zero,
      immature: BigInt.zero,
      locked: BigInt.zero,
      validatedWithNode: true,
    ),
    // An earlier send whose change is not back yet: the amount step says when it is.
    transactions: [
      fakeTx(
        id: 1,
        kind: TxKind.sent,
        status: TxStatus.awaitingConfirmation,
        amountDebited: epic(40),
        amountCredited: epic(9.992),
        fee: epic(0.008),
        numInputs: 1,
      ),
    ],
  );
  final service = FakeWalletService();
  allowPinCheck(session, service);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        walletServiceProvider.overrideWithValue(service),
        secretStoreProvider.overrideWithValue(sendPinStore()),
        slateFilesProvider.overrideWithValue(FakeSlateFiles()),
        qrScannerProvider.overrideWithValue(FakeQrScanner()),
        priceSourceProvider.overrideWithValue(_FixedPrice()),
        sessionProvider.overrideWith(() => _OpenSession(session)),
        walletConfigProvider.overrideWith(_MainnetConfig.new),
        relayDirectoryProvider.overrideWithValue(_NoRelays()),
        relayProbeProvider.overrideWithValue(FakeRelayProbe()),
      ],
      child: _app(route ? const SizedBox.expand() : SlotScaffold(body: SendView(onDone: () {}))),
    ),
  );
  if (route) {
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(PhoneModalRoute<void>(builder: (_) => SlotScaffold(body: SendView(onDone: () {}))));
  }
  await tester.pumpAndSettle();
  await tester.enterText(sendTo(), _bob);
  await tester.pumpAndSettle();
  await tester.tap(continueButton());
  await tester.pumpAndSettle();
  await tester.enterText(sendAmount(), '12.5');
  // Past the fee estimate's debounce.
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
  if (!note) return;
  await buildInPage(tester, find.text(_l.sendAddNote));
  await tester.ensureVisible(find.text(_l.sendAddNote));
  await tester.pumpAndSettle();
  await tester.tap(find.text(_l.sendAddNote));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(sendNoteFieldKey), 'Concert tickets');
  await tester.pumpAndSettle();
  final page = Scrollable.of(tester.element(find.byType(KitAmountDisplay))).position;
  page.jumpTo(page.maxScrollExtent);
  await tester.pumpAndSettle();
}

Rect _rect(WidgetTester tester, Type type) => tester.getRect(find.byType(type));

void main() {
  setUpAll(_loadFonts);

  group('the step strip', () {
    Future<double> width(WidgetTester tester, Size size) async {
      _window(tester, size);
      await tester.pumpWidget(
        _app(
          const Scaffold(
            body: KitStepStrip(labels: ['Show your code', 'Scan their answer', 'Done'], current: 1),
          ),
        ),
      );
      final strip = find.descendant(of: find.byType(KitStepStrip), matching: find.byType(Row));
      // Its bars, with the strip's 16 on each side.
      return tester.getSize(strip).width + 2 * 16;
    }

    testWidgets('is as wide as the content column on a wide window', (tester) async {
      expect(await width(tester, const Size(1280, 800)), contentMaxWidth);
      final strip = tester.getRect(find.descendant(of: find.byType(KitStepStrip), matching: find.byType(Row)));
      expect(strip.center.dx, 640);
    });

    testWidgets('runs edge to edge on a phone', (tester) async {
      expect(await width(tester, const Size(412, 915)), 412);
    });
  });

  group('a flow route', () {
    const page = Key('page');

    Future<Rect> open(WidgetTester tester, {List<DisplayFeature> features = const [], TextDirection? direction}) async {
      _window(tester, const Size(951, 669), features: features);
      late BuildContext home;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildWalletTheme(protocolLight, Brightness.light),
          builder: direction == null ? null : (context, child) => Directionality(textDirection: direction, child: child!),
          home: Builder(
            builder: (context) {
              home = context;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      Navigator.of(home).push(PhoneModalRoute<void>(builder: (_) => const SizedBox.expand(key: page)));
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.byKey(page));
      // The page reads the size of its own side as its window.
      expect(MediaQuery.sizeOf(tester.element(find.byKey(page))), rect.size);
      return rect;
    }

    const hinge = DisplayFeature(
      bounds: Rect.fromLTRB(465, 0, 485, 669),
      type: DisplayFeatureType.hinge,
      state: DisplayFeatureState.unknown,
    );

    testWidgets('fills the window where no hinge or fold is reported', (tester) async {
      expect(await open(tester), const Rect.fromLTRB(0, 0, 951, 669));
    });

    testWidgets('keeps to the start side of an upright hinge', (tester) async {
      expect(await open(tester, features: const [hinge]), const Rect.fromLTRB(0, 0, 465, 669));
    });

    testWidgets('keeps to the right of the hinge when the text runs right to left', (tester) async {
      expect(
        await open(tester, features: const [hinge], direction: TextDirection.rtl),
        const Rect.fromLTRB(485, 0, 951, 669),
      );
    });
  });

  group('the Send amount step', () {
    // The figure is whole between the header and the keypad, and the note over the keys.
    void expectAmountClear(WidgetTester tester) {
      final figure = _rect(tester, KitAmountDisplay);
      expect(figure.top, greaterThanOrEqualTo(_rect(tester, KitFlowHeader).bottom));
      expect(figure.bottom, lessThanOrEqualTo(_rect(tester, KitKeypad).top));
      expect(tester.getRect(find.byKey(sendNoteFieldKey)).bottom, lessThanOrEqualTo(_rect(tester, KitKeypad).top));
    }

    testWidgets('keeps the amount under the header on the Duo outer display', (tester) async {
      _window(tester, const Size(466, 678), right: 84);
      await _pumpAmount(tester);
      expectAmountClear(tester);
    });

    testWidgets('keeps the amount under the header on the Duo inner display on its side', (tester) async {
      _window(tester, const Size(951, 669), right: 84);
      await _pumpAmount(tester);
      expectAmountClear(tester);
      // The keys and the button stay at the window's foot when the step does not fit.
      expect(tester.getRect(continueButton()).bottom, greaterThan(669 - 40));
    });

    testWidgets('fits the upper half of a level fold as a window that size', (tester) async {
      _window(
        tester,
        const Size(669, 951),
        top: 82,
        features: const [
          DisplayFeature(
            bounds: Rect.fromLTRB(0, 475.5, 669, 475.5),
            type: DisplayFeatureType.fold,
            state: DisplayFeatureState.postureHalfOpened,
          ),
        ],
      );
      await _pumpAmount(tester, note: false, route: true);
      // The short keys of a 475 high window, over the fold.
      expect(_rect(tester, KitKeypad).height, 4 * 46 + 3 * 2);
      expect(tester.getRect(continueButton()).bottom, lessThanOrEqualTo(475.5));
      expect(_rect(tester, KitAmountDisplay).top, greaterThanOrEqualTo(_rect(tester, KitFlowHeader).bottom));
    });

    testWidgets('stands together in the middle of a tall tablet', (tester) async {
      _window(tester, const Size(800, 1280));
      await _pumpAmount(tester, note: false);
      final top = _rect(tester, KitAmountDisplay).top - _rect(tester, KitFlowHeader).bottom;
      final bottom = 1280 - tester.getRect(continueButton()).bottom;
      // As much room over the amount as under the button, give or take the paddings.
      expect((top - bottom).abs(), lessThan(48));
      expect(_rect(tester, KitKeypad).width, lessThanOrEqualTo(600));
      // The keys at their full height.
      expect(_rect(tester, KitKeypad).height, 4 * 56 + 3 * 2);
    });

    testWidgets('keeps the keys at the foot of a phone, at full height', (tester) async {
      _window(tester, const Size(412, 915));
      await _pumpAmount(tester, note: false);
      expect(_rect(tester, KitKeypad).height, 4 * 56 + 3 * 2);
      expect(tester.getRect(continueButton()).bottom, greaterThan(915 - 40));
    });
  });
}
