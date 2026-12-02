// SPDX-License-Identifier: Apache-2.0
// Home by the window's width (docs/design/adaptive-layout.md): a phone keeps its header and
// the two buttons under the balance; a wider window gets the action grid beside the balance
// and no header; a split body gets two pages, the balance in the first and the grid in the
// second.

import 'dart:async';

import 'package:epic_wallet/src/address_notice.dart' show newWalletNoticesSeen;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/pairing_providers.dart' show invoicesShownProvider;
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/recent_activity.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/ui/adaptive.dart';
import 'package:epic_wallet/src/ui/home_tab.dart';
import 'package:epic_wallet/src/ui/invoice_request_screen.dart' show InvoiceRequestScreen;
import 'package:epic_wallet/src/ui/phone_tx_row.dart';
import 'package:epic_wallet/src/ui/scan_screen.dart';
import 'package:epic_wallet/src/ui/settings_history.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/amounts.dart';
import 'support/fake_history_files.dart';

final AppLocalizations l = englishStrings;

class _NoPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
}

class _OpenSession extends SessionNotifier {
  _OpenSession(this.session);

  final WalletSession session;

  @override
  WalletSession? build() => session;
}

class _Config extends WalletConfigNotifier {
  _Config(this.config);

  final WalletConfig config;

  @override
  WalletConfig? build() => config;
}

int _scans = 0;

/// Pumps the Home tab alone in a [size] window. [split]: under a shell that splits its body
/// as [PaneSplit.forBody] says for that window. [request] false: a wallet where Receive has no
/// row that opens a new invoice.
/// [payments]: how many payments the wallet has.
Future<void> _pump(
  WidgetTester tester,
  Size size, {
  bool split = false,
  bool scan = true,
  bool request = true,
  int payments = 0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _scans = 0;
  final session = FakeWalletSession(
    summary: WalletSummary(
      lastConfirmedHeight: BigInt.from(2500000),
      minimumConfirmations: BigInt.from(3),
      total: epic(12.5),
      spendable: epic(12.5),
      awaitingConfirmation: BigInt.zero,
      awaitingFinalization: BigInt.zero,
      immature: BigInt.zero,
      locked: BigInt.zero,
      validatedWithNode: true,
    ),
    transactions: [
      for (var i = 0; i < payments; i++)
        fakeTx(id: i, slateId: 'p-$i', status: TxStatus.confirmed, createdAtUnix: 1790000000 - i * 3600, amountCredited: epic(i + 1)),
    ],
  );
  final store = MemorySecretStore()
    ..values['wallet.mainnet.backedUp'] = '1'
    ..values.addAll(newWalletNoticesSeen('mainnet', null));
  final body = Offset.zero & size;
  final tab = HomeTab(onRefresh: () async {}, onScan: scan ? () => _scans++ : null);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        walletServiceProvider.overrideWithValue(FakeWalletService(session: session)),
        secretStoreProvider.overrideWithValue(store),
        biometricStoreProvider.overrideWithValue(MemoryBiometricStore()),
        updatePlatformProvider.overrideWithValue(null),
        priceSourceProvider.overrideWithValue(_NoPrice()),
        qrScannerProvider.overrideWithValue(FakeQrScanner()),
        historyFilesProvider.overrideWithValue(FakeHistoryFiles()),
        sessionProvider.overrideWith(() => _OpenSession(session)),
        walletConfigProvider.overrideWith(
          () => _Config(mainnetPreset.config(dataDir: '/fake/wallets/mainnet', nodeUrl: 'https://node')),
        ),
        if (!request) ...[
          invoicesShownProvider.overrideWithValue(false),
          // No address yet: the Epicbox way to ask is not there either.
          addressProvider.overrideWith((ref) => Completer<String>().future),
        ],
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Material(
          child: PaneSplitScope(
            body: body,
            split: split
                ? PaneSplit.forBody(body: body, window: size, features: const [], direction: TextDirection.ltr)
                : null,
            child: tab,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(() => tester.pumpWidget(const SizedBox()));
}

Finder _in(Key key, String label) => find.descendant(of: find.byKey(key), matching: find.text(label));

void main() {
  testWidgets('a phone keeps the header and the two buttons, with no grid', (tester) async {
    await _pump(tester, const Size(412, 915));
    expect(find.byKey(homePillKey), findsOneWidget);
    expect(find.byKey(homeActionsKey), findsNothing);
    expect(find.text(l.homeSendButton), findsOneWidget);
    expect(find.text(l.homeReceiveButton), findsOneWidget);
    expect(find.byKey(homeScanKey), findsNothing);
  });

  testWidgets('a medium window: no header, the grid at the end of the balance, the lists below', (tester) async {
    await _pump(tester, const Size(800, 1280));
    expect(find.byKey(homePillKey), findsNothing);
    for (final label in [l.homeSendButton, l.homeReceiveButton, l.deskOvRequest, l.phoneTabScan]) {
      expect(_in(homeActionsKey, label), findsOneWidget, reason: label);
      // Once on the page: the balance has left its own two buttons out.
      expect(find.text(label), findsOneWidget, reason: label);
    }
    final grid = tester.getRect(find.byKey(homeActionsKey));
    final figure = tester.getRect(find.byKey(homeFigureKey));
    expect(grid.left, greaterThan(figure.right));
    expect(grid.top, lessThan(figure.bottom));
    expect(tester.getTopLeft(find.text(l.phoneHomeRecent)).dy, greaterThan(grid.bottom));
    expect(find.byType(CustomScrollView), findsOneWidget);

    await tester.tap(find.byKey(homeScanKey));
    expect(_scans, 1);
    await tester.tap(find.byKey(homeRequestKey));
    await tester.pumpAndSettle();
    expect(find.byType(InvoiceRequestScreen), findsOneWidget);
  });

  testWidgets('a window too narrow for the balance beside the grid puts the grid under it', (tester) async {
    await _pump(tester, const Size(600, 960));
    expect(find.byKey(homePillKey), findsNothing);
    final grid = tester.getRect(find.byKey(homeActionsKey));
    expect(grid.top, greaterThan(tester.getRect(find.byKey(homeFigureKey)).bottom));
    expect(grid.width, 600 - 2 * 16);
    expect(find.byKey(homeRequestKey), findsOneWidget);
    expect(find.byKey(homeScanKey), findsOneWidget);
    expect(tester.getTopLeft(find.text(l.phoneHomeRecent)).dy, greaterThan(grid.bottom));
  });

  testWidgets('an expanded window with no split shows the band', (tester) async {
    await _pump(tester, const Size(1280, 800));
    expect(find.byKey(homePillKey), findsNothing);
    expect(find.byKey(homeActionsKey), findsOneWidget);
    expect(find.byType(CustomScrollView), findsOneWidget);
  });

  testWidgets('a split body: the balance in the first pane, the grid and Recent in the second', (tester) async {
    await _pump(tester, const Size(1280, 800), split: true);
    expect(find.byKey(homePillKey), findsNothing);
    expect(find.byType(CustomScrollView), findsNWidgets(2));
    expect(find.byType(RefreshIndicator), findsNWidgets(2));
    expect(tester.getRect(find.byKey(homeFigureKey)).right, lessThan(640 - paneGutter / 2));
    expect(tester.getRect(find.byKey(homeActionsKey)).left, greaterThan(640 + paneGutter / 2));
    expect(tester.getTopLeft(find.text(l.phoneHomeRecent)).dx, greaterThan(640));
    expect(find.text(l.homeSendButton), findsOneWidget);
  });

  // In two panes Recent has a pane of its own: it shows the rows that fit, with no scrolling.
  testWidgets('a split body: Recent fills its pane and never shows fewer than five', (tester) async {
    await _pump(tester, const Size(1032, 1376), split: true, payments: 40);
    final rows = find.byType(PhoneTxRow);
    expect(rows.evaluate().length, greaterThan(recentActivityCount));
    expect(tester.getRect(rows.last).bottom, lessThanOrEqualTo(1376));
    // One more row would not fit.
    expect(tester.getRect(rows.last).bottom + tester.getSize(rows.last).height, greaterThan(1376));

    // A pane too short for five shows five and scrolls.
    await _pump(tester, const Size(1280, 420), split: true, payments: 40);
    expect(find.byType(PhoneTxRow, skipOffstage: false), findsNWidgets(recentActivityCount));

    // One pane keeps five.
    await _pump(tester, const Size(800, 1280), payments: 40);
    expect(find.byType(PhoneTxRow), findsNWidgets(recentActivityCount));
  });

  testWidgets('without a way to ask, Request goes and Scan takes the row', (tester) async {
    await _pump(tester, const Size(800, 1280), request: false);
    expect(find.byKey(homeRequestKey), findsNothing);
    expect(tester.getSize(find.byKey(homeScanKey)).width, tester.getSize(find.byKey(homeActionsKey)).width);
  });

  testWidgets('without a scanner the grid has no Scan', (tester) async {
    await _pump(tester, const Size(800, 1280), scan: false);
    expect(find.byKey(homeScanKey), findsNothing);
    expect(tester.getSize(find.byKey(homeRequestKey)).width, tester.getSize(find.byKey(homeActionsKey)).width);
  });
}
