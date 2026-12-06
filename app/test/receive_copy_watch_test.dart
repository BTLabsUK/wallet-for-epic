// SPDX-License-Identifier: Apache-2.0
// Each copy or share of a receive address, link or request code starts the receive watch once
// (receive_watch.dart): the app keeps listening for the payment while the payer is told.
import 'package:epic_wallet/src/epic1.dart' show Epic1LinkMade;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/presence/background_hold.dart' show HoldWords;
import 'package:epic_wallet/src/presence/receive_watch.dart';
import 'package:epic_wallet/src/price.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/slate_files.dart';
import 'package:epic_wallet/src/ui/common.dart';
import 'package:epic_wallet/src/ui/epic1/epic1_receive.dart' show epic1CopyLinkKey, epic1ShareLinkKey;
import 'package:epic_wallet/src/ui/kit/kit_copy.dart' show KitCopyIconButton;
import 'package:epic_wallet/src/ui/receive_code.dart';
import 'package:epic_wallet/src/ui/receive_screen.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;

const String _address = 'esVeVUhWwJT4HcFNwCw8wxqauG3SoQ3aKABLyaXWq6HUZ83es6TA@box.epic.invalid';

const _made = Epic1LinkMade(link: 'epic:epic1qexample', qr: 'EPIC1QEXAMPLE', address: 'epic1qexample');

class _OpenSession extends SessionNotifier {
  _OpenSession(this.session);
  final WalletSession session;
  @override
  WalletSession? build() => session;
}

/// Counts the starts; holds nothing.
class _Watch extends ReceiveWatchNotifier {
  int starts = 0;

  @override
  DateTime? build() => null;

  @override
  void start(HoldWords words) => starts++;
}

/// Shares text only: Share hands the link over without rendering the address card.
class _TextShare extends FakeSlateFiles {
  _TextShare() {
    canShare = false;
  }
}

class _NoPrice implements PriceSource {
  @override
  Future<double?> price(String currency) async => null;
}

late _Watch _watch;

Future<void> _pump(WidgetTester tester, Widget home) async {
  _watch = _Watch();
  tester.view.physicalSize = const Size(1080, 3300);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  final session = FakeWalletSession()..address = _address;
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        epic1OnProvider.overrideWithValue(true),
        epic1PublicProvider.overrideWith((ref) async => _made),
        walletServiceProvider.overrideWithValue(FakeWalletService()),
        secretStoreProvider.overrideWithValue(MemorySecretStore()),
        slateFilesProvider.overrideWithValue(_TextShare()),
        priceSourceProvider.overrideWithValue(_NoPrice()),
        sessionProvider.overrideWith(() => _OpenSession(session)),
        receiveWatchProvider.overrideWith(() => _watch),
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Receive: Copy link, Share, the address and Copy on the Legacy address each start the watch once', (
    tester,
  ) async {
    await _pump(tester, const SlotScaffold(body: ReceiveView()));
    expect(_watch.starts, 0, reason: 'opening Receive alone does not watch');

    await _tap(tester, find.byKey(epic1CopyLinkKey));
    expect(_watch.starts, 1);

    await _tap(tester, find.byKey(epic1ShareLinkKey));
    expect(_watch.starts, 2);

    await _tap(tester, find.byKey(receiveEpic1AddressKey));
    expect(_watch.starts, 3);

    final legacyCopy = find.descendant(of: find.byKey(receiveOtherCodeKey), matching: find.byType(KitCopyIconButton));
    await _tap(tester, legacyCopy);
    expect(_watch.starts, 4);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('the request code: Copy and Share each start the watch once', (tester) async {
    await _pump(
      tester,
      RequestCodePage(
        amount: BigInt.from(100000000),
        json: 'epic:epic1qexample?amount=1',
        fileName: 'request.txt',
        card: const SizedBox(height: 100),
        status: const SizedBox.shrink(),
        onDone: () {},
        asText: true,
      ),
    );
    expect(_watch.starts, 0);

    await _tap(tester, find.text(_l.commonCopy));
    expect(_watch.starts, 1);

    await _tap(tester, find.text(_l.commonShare));
    expect(_watch.starts, 2);
    await tester.pump(const Duration(seconds: 3));
  });
}
