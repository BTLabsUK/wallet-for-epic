// SPDX-License-Identifier: Apache-2.0
// A payment (or a receipt) by In Person code and the first post of its answer are one piece of
// work on the desktop: a lock, closing the app and a dialog that is gone wait for both, and the
// answer goes out once. Runs the dialogs over the real desktop wallet.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:epic_wallet/src/builtin_node.dart';
import 'package:epic_wallet/src/checkout_request.dart';
import 'package:epic_wallet/src/desktop/app/close_guard.dart';
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/state.dart';
import 'package:epic_wallet/src/desktop/screens/in_person/checkout_dialog.dart';
import 'package:epic_wallet/src/desktop/screens/in_person/in_person_dialogs.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/l10n.dart' show englishStrings;
import 'package:epic_wallet/src/net/http_types.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/server_list_file.dart' show useServerValues;
import 'package:epic_wallet/src/settings_file/host_settings.dart' show hostSettings;
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart' as core;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;
const _password = 'test-pass-1234';

/// The payment and the receipt wait at [gate], the post at [FakeEpic1.inPersonPostHold].
class _Slow extends FakeEpic1 {
  final gate = Completer<void>();

  @override
  Future<InPersonAnswerMade> inPersonReceive(List<int> code, {String? message}) async {
    await gate.future;
    return super.inPersonReceive(code, message: message);
  }

  @override
  Future<InPersonAnswerMade> inPersonPay(List<int> code, {required BigInt amount, required BigInt minimumConfirmations, String? message, core.SendOptions? options}) async {
    await gate.future;
    return super.inPersonPay(code, amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options);
  }
}

void main() {
  late Directory dir;
  late _Slow fake;
  late LepicDeskWallet w;
  late ProviderContainer container;
  late int quits;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('desk-answer-test-');
    hostSettings = hostSettings.withValues(useServerValues(hostSettings, node: 'https://node.example'));
    fake = _Slow()
      ..inPersonClaim = null
      ..inPersonCutoff = BigInt.from(2500100);
    w = LepicDeskWallet(
      service: core.FakeWalletService(password: _password, session: core.FakeWalletSession()..epic1Fake = fake)
        ..existingWallets.add('${dir.path}/wallets/mainnet'),
      walletDir: (chain) async => WalletRegistry.firstWalletDir(dir.path, chain),
      secrets: MemorySecretStore(),
      filesDir: () async => dir,
      nodePoll: const Duration(hours: 1),
    );
    expect(await w.unlock(_password), isTrue);
    quits = 0;
    container = ProviderContainer(
      overrides: [
        deskApiProvider.overrideWithValue(w),
        deskQuitProvider.overrideWithValue(() async => quits++),
        checkoutFetchProvider.overrideWithValue(
          (url, {required timeout, required maxBytes, required followRedirects}) async => HttpBytes(200, Uint8List.fromList(utf8.encode('{}'))),
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await w.dispose();
    await stopAllBuiltInNodes();
    await dir.delete(recursive: true);
  });

  /// Draws, and lets the wallet's file work go on.
  Future<void> frames(WidgetTester tester, [int n = 12]) async {
    for (var i = 0; i < n; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  int count(String call) => fake.calls.where((c) => c == call).length;

  /// Opens the dialog of [kind] and presses its button; the call stays under way.
  Future<void> start(WidgetTester tester, String kind) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (kind == 'checkout') fake.inPersonClaim = const InPersonClaim(domain: 'shop.example', key: 'aa11');
    final code = Uint8List.fromList([(kind == 'receive' ? InPersonStage.send : InPersonStage.request).index, ...List.filled(32, 7)]);
    final info = await fake.inPersonRead(code, minimumConfirmations: BigInt.from(10));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildDeskTheme(Brightness.dark),
          home: DeskCloseGuard(
            child: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => kind == 'checkout' ? DeskCheckoutDialog(code: code, info: info) : DeskInPersonReviewDialog(code: code, info: info),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await frames(tester);
    if (kind != 'receive') {
      await tester.enterText(find.byKey(kind == 'checkout' ? deskCheckoutPasswordKey : deskInPersonPasswordKey), _password);
      await tester.pump();
    }
    await tester.tap(switch (kind) {
      'checkout' => find.byKey(deskCheckoutApproveKey),
      'pay' => find.text(_l.deskIpPayButton),
      _ => find.text(_l.deskIpReceiveButton),
    });
    await frames(tester);
    expect(w.busy, isTrue, reason: 'the call is under way');
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final kind in ['pay', 'checkout', 'receive']) {
    testWidgets('$kind: a lock meanwhile waits for the answer to go out, once', (tester) async {
      await start(tester, kind);
      final post = fake.inPersonPostHold = Completer<void>();
      var locked = false;
      unawaited(w.lock().then((_) => locked = true));
      await frames(tester);
      expect(locked, isFalse);
      fake.gate.complete();
      await frames(tester);
      expect(count('inPersonPost'), 1);
      expect(locked, isFalse, reason: 'the answer is on its way');
      post.complete();
      await frames(tester);
      expect(locked, isTrue);
      expect(count('inPersonPost'), 1);
      await close(tester);
    });

    testWidgets('$kind: with the dialog gone meanwhile, the answer goes out once', (tester) async {
      await start(tester, kind);
      Navigator.of(tester.element(find.byType(kind == 'checkout' ? DeskCheckoutDialog : DeskInPersonReviewDialog))).pop();
      await frames(tester);
      fake.gate.complete();
      await frames(tester);
      expect(count('inPersonPost'), 1);
      await close(tester);
    });
  }

  for (final kind in ['pay', 'checkout']) {
    testWidgets('$kind: "Close when it finishes" closes the app after the answer went out, once', (tester) async {
      await start(tester, kind);
      final post = fake.inPersonPostHold = Completer<void>();
      expect(container.read(deskSendingProvider), 1);
      container.read(deskCloseAfterSendProvider.notifier).set(true);
      fake.gate.complete();
      await frames(tester);
      expect(count('inPersonPost'), 1);
      expect(quits, 0, reason: 'the answer is on its way');
      post.complete();
      await frames(tester);
      expect(quits, 1);
      expect(count('inPersonPost'), 1);
      await close(tester);
    });

    testWidgets('$kind: the app stays open when the answer did not go out', (tester) async {
      await start(tester, kind);
      fake.inPersonServerDown = true;
      container.read(deskCloseAfterSendProvider.notifier).set(true);
      fake.gate.complete();
      await frames(tester);
      expect(count('inPersonPost'), 1);
      expect(container.read(deskSendingProvider), 0);
      expect(quits, 0, reason: 'the answer still has to go out from here');
      await close(tester);
    });
  }
}
