// SPDX-License-Identifier: Apache-2.0
// Unlock with Touch ID or Windows Hello on the desktop (desk_biometrics.dart, hello_seal.dart):
// off by default, offered and skipped after Create, on, a changed set of fingerprints, a check
// that failed or was cancelled, and the password that always works.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:epic_wallet/src/desktop/data/desk_biometrics.dart';
import 'package:epic_wallet/src/desktop/data/hello_seal.dart';
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/mock_wallet.dart';
import 'package:epic_wallet/src/desktop/data/remember.dart';
import 'package:epic_wallet/src/desktop/data/settings_registry.dart';
import 'package:epic_wallet/src/desktop/screens/settings/search/search_slot.dart';
import 'package:epic_wallet/src/desktop/screens/onboarding/create_screen.dart';
import 'package:epic_wallet/src/desktop/screens/onboarding/unlock_screen.dart';
import 'package:epic_wallet/src/desktop/screens/settings/settings_security.dart';
import 'package:epic_wallet/src/desktop/theme/theme.dart';
import 'package:epic_wallet/src/desktop/widgets/kit.dart';
import 'package:epic_wallet/src/l10n.dart' show AppLocalizations, appLocalizationsDelegates, englishStrings;
import 'package:epic_wallet/src/secret_store.dart' show BiometricCancelled;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart' as core;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l = englishStrings;
const _password = 'test-pass-1234';
const _main = 'legacy-mainnet';

class Seal implements BiometricSeal {
  Seal({this.kind = DeskBiometricKind.touchId});

  @override
  final DeskBiometricKind kind;
  bool ready = true;
  bool cancels = false;
  bool changed = false;
  int prompts = 0;

  void _prompt() {
    if (changed) throw const BiometricsChanged();
    prompts++;
    if (cancels) throw const BiometricCancelled('user');
  }

  @override
  Future<bool> available() async => ready;

  @override
  Future<String> seal(String id, String secret, {required String reason, String? like}) async {
    if (like == null || changed) _prompt();
    return base64.encode(utf8.encode('$id|$secret'));
  }

  @override
  Future<String> open(String id, String sealed, {required String reason}) async {
    _prompt();
    return utf8.decode(base64.decode(sealed)).split('|')[1];
  }

  @override
  Future<void> drop(String id) async {}
}

/// Touch ID as the Mac has it: it waits for [touch] with no dialog.
class Listening extends Seal implements BiometricListener {
  Completer<String>? _wait;
  String? _sealed;
  int listens = 0;
  bool noSign = false;

  bool get waiting => _wait != null;

  @override
  Future<String> listen(String sealed, {required String reason, required Rect sign}) {
    if (changed) throw const BiometricsChanged();
    if (noSign) throw const BiometricNoSign();
    listens++;
    _sealed = sealed;
    return (_wait = Completer<String>()).future;
  }

  @override
  Future<void> place(Rect sign) async {}

  void touch({bool wrong = false}) {
    final wait = _wait!;
    _wait = null;
    wrong ? wait.completeError(const BiometricRefused()) : wait.complete(utf8.decode(base64.decode(_sealed!)).split('|')[1]);
  }

  @override
  Future<void> stop() async {
    _wait?.completeError(const BiometricCancelled('cancelled'));
    _wait = null;
  }
}

/// Its reads wait for [gate], as the Mac's keychain can.
class _SlowStore extends MemorySecretStore {
  Completer<void>? gate;

  @override
  Future<String?> read(String key) async {
    await gate?.future;
    return super.read(key);
  }
}

/// Windows Hello keys: a signature follows from the key and the challenge.
class Keys implements HelloKeys {
  final Map<String, int> keys = {};
  int made = 0;
  int signed = 0;
  bool random = false;
  bool cancels = false;

  /// Signs under a name nobody created a key for.
  bool anyName = false;

  @override
  Future<bool> available() async => true;

  @override
  Future<void> create(String name) async => keys[name] = ++made;

  @override
  Future<Uint8List> sign(String name, Uint8List challenge) async {
    final key = keys[name] ?? (anyName ? 0 : throw const BiometricsChanged());
    if (cancels) throw const BiometricCancelled('3');
    signed++;
    return Uint8List.fromList([key, ...challenge, if (random) signed]);
  }

  @override
  Future<void> delete(String name) async => keys.remove(name);
}

void main() {
  late MemorySecretStore secrets;
  late Seal seal;
  setUp(() {
    secrets = MemorySecretStore();
    seal = Seal();
  });

  group('the copy of the password', () {
    test('off until turned on; then the check gives the password', () async {
      final b = DeskBiometrics(store: secrets, seal: seal);
      expect(await b.isOn('w'), isFalse);
      expect(await b.password('w', reason: ''), isNull);
      expect(seal.prompts, 0);
      await b.turnOn('w', _password, reason: '');
      expect(await b.password('w', reason: ''), _password);
      expect(await b.isOn('other'), isFalse);
    });

    test('a cancelled check turns nothing on, and later keeps it on', () async {
      final b = DeskBiometrics(store: secrets, seal: seal..cancels = true);
      await expectLater(b.turnOn('w', _password, reason: ''), throwsA(isA<BiometricCancelled>()));
      expect(secrets.values, isEmpty);
      seal.cancels = false;
      await b.turnOn('w', _password, reason: '');
      seal.cancels = true;
      await expectLater(b.password('w', reason: ''), throwsA(isA<BiometricCancelled>()));
      expect(await b.isOn('w'), isTrue);
    });

    test('other fingerprints end it, also at a password change', () async {
      final b = DeskBiometrics(store: secrets, seal: seal);
      await b.turnOn('w', _password, reason: '');
      seal.changed = true;
      await expectLater(b.password('w', reason: ''), throwsA(isA<BiometricsChanged>()));
      expect(await b.isOn('w'), isFalse);
      seal.changed = false;
      await b.turnOn('w', _password, reason: '');
      seal.changed = true;
      await b.passwordChanged('w', 'next-pass-1234');
      expect(await b.isOn('w'), isFalse);
    });

    test('no such check on this system: nothing is offered', () async {
      final b = DeskBiometrics(store: secrets);
      expect(await b.kind(), isNull);
      expect(await b.isOn('w'), isFalse);
      expect(await DeskBiometrics(store: secrets, seal: seal..ready = false).kind(), isNull);
      if (Platform.isLinux) expect(platformBiometricSeal(), isNull);
    });
  });

  group('Windows Hello', () {
    late Keys keys;
    late HelloSeal hello;
    setUp(() {
      keys = Keys();
      hello = HelloSeal(keys);
    });

    test('the password opens only with the signature; the sealed text does not hold it', () async {
      final sealed = await hello.seal('w', _password, reason: '');
      expect(keys.signed, 2, reason: 'the same challenge signed twice');
      expect(sealed, isNot(contains(_password)));
      expect(await hello.open('w', sealed, reason: ''), _password);
      keys.cancels = true;
      await expectLater(hello.open('w', sealed, reason: ''), throwsA(isA<BiometricCancelled>()));
    });

    test('a signature that does not repeat: not turned on', () async {
      keys.random = true;
      final b = DeskBiometrics(store: secrets, seal: hello);
      await expectLater(b.turnOn('w', _password, reason: ''), throwsA(isA<BiometricCancelled>()));
      expect(secrets.values, isEmpty);
      expect(keys.keys, isEmpty);
    });

    test('a key that is gone or another one ends it', () async {
      final b = DeskBiometrics(store: secrets, seal: hello);
      await b.turnOn('w', _password, reason: '');
      keys.keys.updateAll((_, _) => 99);
      await expectLater(b.password('w', reason: ''), throwsA(isA<BiometricsChanged>()));
      await b.turnOn('w', _password, reason: '');
      keys.keys.clear();
      await expectLater(b.password('w', reason: ''), throwsA(isA<BiometricsChanged>()));
      expect(await b.isOn('w'), isFalse);
    });

    test('a password change signs once and keeps the key', () async {
      final b = DeskBiometrics(store: secrets, seal: hello);
      await b.turnOn('w', _password, reason: '');
      await b.passwordChanged('w', 'next-pass-1234');
      expect(keys.signed, 3);
      expect(await b.password('w', reason: ''), 'next-pass-1234');
    });
  });

  group('the wallet', () {
    late Directory support;
    late LepicDeskWallet wallet;
    late DeskBiometrics b;
    late String id;
    setUp(() async {
      support = await Directory.systemTemp.createTemp('desk-bio-test-');
      b = DeskBiometrics(store: secrets, seal: seal);
      wallet = LepicDeskWallet(
        service: core.FakeWalletService(password: _password),
        walletDir: (chain) async => (await Directory(WalletRegistry.firstWalletDir(support.path, chain)).create(recursive: true)).path,
        secrets: secrets,
        filesDir: () async => support,
        nodePoll: const Duration(hours: 1),
        rememberDir: () async => Directory('${support.path}/remember'),
        biometrics: b,
      );
      await wallet.createWallet(name: 'Main', password: _password);
      id = (await wallet.wallets()).single.id;
      await wallet.unlock(_password);
      await b.turnOn(id, _password, reason: '');
    });
    tearDown(() async {
      wallet.dispose();
      await support.delete(recursive: true);
    });

    test('Change password renews it', () async {
      await wallet.changePassword(_password, 'next-pass-1234');
      expect(await b.password(id, reason: ''), 'next-pass-1234');
    });

    test('Delete wallet and Remove from list drop it', () async {
      await wallet.removeWallet(id, WalletRemoval.delete, password: _password);
      expect(secrets.values.keys.where((k) => k.startsWith('desk.biometrics')), isEmpty);
    });
  });

  final containers = <ProviderContainer>[];
  Future<ProviderContainer> pump(WidgetTester tester, Widget screen, {MockDeskWallet? api, List<SetEntry>? rows, DeskBiometrics? biometrics}) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: [
      deskApiProvider.overrideWithValue(api ?? MockDeskWallet(delay: const Duration(milliseconds: 5))),
      deskBiometricsProvider.overrideWithValue(biometrics ?? DeskBiometrics(store: secrets, seal: seal)),
      if (rows != null) settingsBuiltRowsProvider.overrideWithValue(rows),
    ]);
    containers.add(container);
    container.read(deskNavProvider.notifier).reset(DeskRoute.unlock);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildDeskTheme(Brightness.dark),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: screen),
      ),
    ));
    return container;
  }

  Future<void> run(WidgetTester tester, [int steps = 100]) async {
    for (var i = 0; i < steps; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  Future<void> done(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    for (final c in containers) {
      c.dispose();
    }
    containers.clear();
    await tester.pump(const Duration(minutes: 5));
  }

  Future<void> on([String password = _password]) => DeskBiometrics(store: secrets, seal: seal).turnOn(_main, password, reason: '');
  final unlockButton = find.byKey(const ValueKey('unlock-biometric'));
  DeskRoute place(ProviderContainer c) => c.read(deskNavProvider).route;

  group('Settings search', () {
    for (final ready in [false, true]) {
      testWidgets(ready ? 'set up: the row is found' : 'not set up: no row, as on the Security page', (tester) async {
        seal.ready = ready;
        final row = SetEntry(SetId.biometrics, DeskRoute.settingsSecurity, label: (l) => l.deskBioUse(l.deskBioWindowsHello), synonyms: (l) => l.deskBioSynonyms);
        final c = await pump(
          tester,
          const SingleChildScrollView(child: SettingsSearchResults()),
          rows: [...settingsRegistry.where((e) => e.id != SetId.biometrics), row],
        );
        // No wallet open: the Security page has no such row.
        c.read(settingsQueryProvider.notifier).set('hello');
        await run(tester);
        expect(find.textContaining('Windows Hello', findRichText: true), findsNothing);
        await tester.runAsync(() => c.read(deskProvider.notifier).refresh());
        c.read(settingsQueryProvider.notifier).set('hello');
        await run(tester);
        expect(find.textContaining('Windows Hello', findRichText: true), ready ? findsWidgets : findsNothing);
        await done(tester);
      });
    }

    testWidgets('it holds no old state: a finger enrolled while Settings is open shows next time', (tester) async {
      seal.ready = false;
      final row = SetEntry(SetId.biometrics, DeskRoute.settingsSecurity, label: (l) => l.deskBioUse(l.deskBioWindowsHello), synonyms: (l) => l.deskBioSynonyms);
      // The Settings column, on every Settings page.
      final c = await pump(
        tester,
        Column(children: [
          const SizedBox(width: 260, child: SettingsSearchSlot()),
          Consumer(builder: (_, ref, _) => Text('${ref.watch(settingsSearchRoutesProvider)}')),
        ]),
        rows: [...settingsRegistry.where((e) => e.id != SetId.biometrics), row],
      );
      Future<DeskBiometricKind?> securityPage() async {
        final id = c.read(deskProvider).account!.id ?? '';
        final page = c.listen(deskBiometricProvider(id), (_, _) {});
        await run(tester);
        final kind = page.read().value?.kind;
        // Arrow and Enter in the empty search field look nothing up.
        await tester.tap(find.descendant(of: find.byKey(SettingsSearchSlot.fieldKey), matching: find.byType(EditableText)));
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        page.close();
        await run(tester);
        return kind;
      }

      await tester.runAsync(() => c.read(deskProvider.notifier).refresh());
      expect(await securityPage(), isNull);
      seal.ready = true;
      expect(await securityPage(), DeskBiometricKind.touchId);
      // After a search too.
      c.read(settingsQueryProvider.notifier).set('hello');
      await run(tester);
      c.read(settingsQueryProvider.notifier).set('');
      await run(tester);
      seal.ready = false;
      expect(await securityPage(), isNull);
      await done(tester);
    });
  });

  group('a damaged sealed entry', () {
    for (final (name, damaged) in [
      ('not JSON', 'garbage'),
      ('not a map', '[1]'),
      ('not base64', '{"v":1,"challenge":"*","box":"*"}'),
      ('a cut box', '{"v":1,"challenge":"AAAA","box":"AAAA"}'),
    ]) {
      testWidgets('Windows Hello, $name: the password opens the wallet', (tester) async {
        rememberAutoTried = false;
        secrets.values['desk.biometrics.$_main'] = damaged;
        final hello = DeskBiometrics(store: secrets, seal: HelloSeal(Keys()..anyName = true));
        final c = await pump(tester, const UnlockScreen(), biometrics: hello);
        await run(tester);
        expect(place(c), DeskRoute.unlock);
        await tester.enterText(find.byType(EditableText).first, _password);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await run(tester);
        expect(place(c), DeskRoute.overview);
        await done(tester);
      });
    }
  });

  group('Unlock', () {
    setUp(() => rememberAutoTried = false);

    testWidgets('off: no button, no prompt', (tester) async {
      await pump(tester, const UnlockScreen());
      await run(tester);
      expect(unlockButton, findsNothing);
      expect(seal.prompts, 0);
      await done(tester);
    });

    testWidgets('on: asked by itself at start, and the wallet opens', (tester) async {
      await on();
      seal.prompts = 0;
      final c = await pump(tester, const UnlockScreen());
      await run(tester);
      expect(seal.prompts, 1);
      expect(place(c), DeskRoute.overview);
      await done(tester);
    });

    testWidgets('Windows Hello: after Lock wallet the user presses the button; after the auto-lock it asks', (tester) async {
      seal = Seal(kind: DeskBiometricKind.windowsHello);
      await on();
      seal
        ..prompts = 0
        ..cancels = true;
      rememberAutoTried = true;
      await pump(tester, const UnlockScreen());
      await run(tester);
      expect(seal.prompts, 0);
      await tester.tap(unlockButton);
      await run(tester);
      expect(seal.prompts, 1);
      await done(tester);
      await pump(tester, const UnlockScreen(arg: UnlockLocked()));
      await run(tester);
      expect(seal.prompts, 2);
      await done(tester);
    });

    testWidgets('never over another app: asked once the window is in front', (tester) async {
      await on();
      seal.prompts = 0;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await pump(tester, const UnlockScreen(arg: UnlockLocked()));
      await run(tester);
      expect(seal.prompts, 0);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await run(tester);
      expect(seal.prompts, 1);
      await done(tester);
    });

    testWidgets('cancelled: no error, it stays on, the password opens the wallet', (tester) async {
      await on();
      seal.cancels = true;
      final c = await pump(tester, const UnlockScreen());
      await run(tester);
      expect(place(c), DeskRoute.unlock);
      expect(unlockButton, findsOneWidget);
      await tester.enterText(find.byType(EditableText).first, 'secret');
      await tester.tap(find.text(_l.deskOnbUnlockButton));
      await run(tester);
      expect(place(c), DeskRoute.overview);
      await done(tester);
    });

    testWidgets('other fingerprints: off, said once, the password is asked', (tester) async {
      await on();
      seal.changed = true;
      await pump(tester, const UnlockScreen());
      await run(tester);
      expect(find.text(_l.deskBioChangedTouch), findsOneWidget);
      expect(unlockButton, findsNothing);
      expect(secrets.values, isEmpty);
      await done(tester);
    });

    testWidgets('a password the wallet refuses: off, the password is asked', (tester) async {
      await on('wrong');
      await pump(tester, const UnlockScreen());
      await run(tester);
      expect(find.text(_l.deskBioRefused), findsOneWidget);
      expect(unlockButton, findsNothing);
      expect(secrets.values, isEmpty);
      await done(tester);
    });
  });

  group('Unlock, Touch ID listens', () {
    late Listening touchId;
    setUp(() async {
      seal = touchId = Listening();
      await on();
      seal.prompts = 0;
      // Lock wallet pressed: not the first screen of this run.
      rememberAutoTried = true;
    });
    final sign = find.byKey(const ValueKey('unlock-listening'));
    void window(WidgetTester tester, AppLifecycleState s) => tester.binding.handleAppLifecycleStateChanged(s);

    testWidgets('also after Lock wallet: a finger opens the wallet, with no click and no dialog', (tester) async {
      final c = await pump(tester, const UnlockScreen());
      await run(tester);
      expect(touchId.waiting, isTrue);
      expect(sign, findsOneWidget);
      expect(find.text(_l.deskBioListening('Touch ID')), findsOneWidget);
      expect(unlockButton, findsNothing);
      touchId.touch();
      await run(tester);
      expect(place(c), DeskRoute.overview);
      expect((touchId.listens, seal.prompts), (1, 0));
      await done(tester);
    });

    testWidgets('the password opens it while Touch ID waits, and ends the wait', (tester) async {
      final c = await pump(tester, const UnlockScreen());
      await run(tester);
      await tester.enterText(find.byType(EditableText).first, 'secret');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.pump();
      expect(touchId.waiting, isFalse);
      await run(tester);
      expect(place(c), DeskRoute.overview);
      expect(touchId.listens, 1);
      await done(tester);
    });

    testWidgets('a wrong password: it waits again', (tester) async {
      final c = await pump(tester, const UnlockScreen());
      await run(tester);
      await tester.enterText(find.byType(EditableText).first, 'wrong');
      await tester.tap(find.text(_l.deskOnbUnlockButton));
      await run(tester);
      expect(find.text(_l.deskOnbUnlockWrong), findsOneWidget);
      expect((touchId.waiting, touchId.listens), (true, 2));
      touchId.touch();
      await run(tester);
      expect(place(c), DeskRoute.overview);
      await done(tester);
    });

    testWidgets('it waits only while the window is in front and the screen is shown', (tester) async {
      window(tester, AppLifecycleState.inactive);
      await pump(tester, const UnlockScreen());
      await run(tester);
      expect(touchId.listens, 0);
      window(tester, AppLifecycleState.resumed);
      await run(tester);
      expect(touchId.waiting, isTrue);
      window(tester, AppLifecycleState.inactive);
      await run(tester);
      expect(touchId.waiting, isFalse);
      window(tester, AppLifecycleState.resumed);
      await run(tester);
      expect((touchId.waiting, touchId.listens), (true, 2));
      expect(sign, findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      expect(touchId.waiting, isFalse);
      await done(tester);
    });

    testWidgets('covered by a dialog it does not wait', (tester) async {
      await pump(tester, const UnlockScreen());
      await run(tester);
      expect(touchId.waiting, isTrue);
      unawaited(showDialog<void>(context: tester.element(sign), builder: (_) => const Center(child: Text('over'))));
      await run(tester);
      expect(touchId.waiting, isFalse);
      await tester.tapAt(const Offset(2, 2));
      await run(tester);
      expect((touchId.waiting, touchId.listens), (true, 2));
      await done(tester);
    });

    testWidgets('fingers refused: nothing repeats; the button or the window in front waits again', (tester) async {
      final c = await pump(tester, const UnlockScreen());
      await run(tester);
      touchId.touch(wrong: true);
      await run(tester, 300);
      expect((touchId.waiting, touchId.listens, seal.prompts), (false, 1, 0));
      expect(find.text(_l.deskBioNotRead('Touch ID')), findsOneWidget);
      expect(place(c), DeskRoute.unlock);
      await tester.tap(unlockButton);
      await run(tester);
      expect(touchId.waiting, isTrue);
      touchId.touch(wrong: true);
      await run(tester);
      window(tester, AppLifecycleState.inactive);
      window(tester, AppLifecycleState.resumed);
      await run(tester);
      expect((touchId.waiting, touchId.listens), (true, 3));
      touchId.touch();
      await run(tester);
      expect(place(c), DeskRoute.overview);
      await done(tester);
    });

    testWidgets('other fingerprints: off, said once, the password is asked', (tester) async {
      seal.changed = true;
      await pump(tester, const UnlockScreen());
      await run(tester);
      expect(find.text(_l.deskBioChangedTouch), findsOneWidget);
      expect(sign, findsNothing);
      expect(unlockButton, findsNothing);
      expect(secrets.values, isEmpty);
      await done(tester);
    });

    testWidgets('no sign in the window: the dialog opens by itself once, then from the button', (tester) async {
      touchId.noSign = true;
      seal.cancels = true;
      final c = await pump(tester, const UnlockScreen());
      await run(tester);
      expect(seal.prompts, 1);
      // The dialog took the front and gave it back.
      window(tester, AppLifecycleState.inactive);
      window(tester, AppLifecycleState.resumed);
      await run(tester);
      expect(seal.prompts, 1);
      seal.cancels = false;
      await tester.tap(unlockButton);
      await run(tester);
      expect(seal.prompts, 2);
      expect(place(c), DeskRoute.overview);
      await done(tester);
    });

    testWidgets('another wallet chosen: the wait of the first one ends', (tester) async {
      await pump(tester, const UnlockScreen());
      await run(tester);
      await tester.tap(find.byType(ESelect<String>));
      await run(tester, 20);
      await tester.tap(find.text('Savings').last);
      await run(tester);
      expect((touchId.waiting, touchId.listens), (false, 1));
      expect(sign, findsNothing);
      await done(tester);
    });
  });

  test('stopped while the store is still read: it never starts to wait', () async {
    final touchId = Listening();
    final store = _SlowStore();
    final b = DeskBiometrics(store: store, seal: touchId);
    await b.turnOn('w', 'secret', reason: 'r');
    store.gate = Completer<void>();
    final first = b.listen('w', reason: 'r', sign: Rect.zero);
    final ended = expectLater(first, throwsA(isA<BiometricCancelled>()));
    await b.stopListening();
    store.gate!.complete();
    await ended;
    expect((touchId.waiting, touchId.listens), (false, 0));

    // The next wait is its own.
    final next = b.listen('w', reason: 'r', sign: Rect.zero);
    await pumpEventQueue();
    touchId.touch();
    expect(await next, 'secret');
  });

  testWidgets('a wallet chosen right after the finger: the one of the finger opens', (tester) async {
    final touchId = seal = Listening();
    await on();
    final c = await pump(tester, const UnlockScreen());
    await run(tester);
    final choose = tester.widget<ESelect<String>>(find.byType(ESelect<String>)).onChanged;
    final picked = c.read(deskApiProvider) as MockDeskWallet;
    touchId.touch();
    await tester.idle();
    choose('5a1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f');
    await run(tester);
    expect(place(c), DeskRoute.overview);
    final wallets = await tester.runAsync(picked.wallets);
    expect(wallets!.singleWhere((w) => w.current).id, _main);
    await done(tester);
  });

  group('after Create', () {
    Future<void> create(WidgetTester tester) async {
      await tester.enterText(find.byType(EditableText).at(0), 'longpassword');
      await tester.enterText(find.byType(EditableText).at(1), 'longpassword');
      await tester.pump();
      await tester.tap(find.text(_l.deskOnbCreateTitle).last);
      await run(tester, 200);
      await tester.tap(find.text(_l.deskOnbCreateReveal));
      await run(tester, 10);
      await tester.tap(find.byType(ECheckbox));
      await run(tester, 10);
      await tester.tap(find.text(_l.commonContinue));
      await run(tester);
    }

    testWidgets('offered; Not now leaves it off', (tester) async {
      final c = await pump(tester, const CreateScreen());
      await run(tester, 10);
      seal.prompts = 0;
      await create(tester);
      expect(find.text(_l.deskBioOffer('Touch ID')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('create-biometric-skip')));
      await run(tester, 20);
      expect(seal.prompts, 0);
      expect(secrets.values.keys.where((k) => k.startsWith('desk.biometrics')), isEmpty);
      expect(c.read(deskNavProvider).arg, isA<Object>());
      await done(tester);
    });

    testWidgets('a cancelled check says so and can be skipped; Turn on keeps the new password', (tester) async {
      await pump(tester, const CreateScreen());
      await run(tester, 10);
      await create(tester);
      seal.cancels = true;
      await tester.tap(find.byKey(const ValueKey('create-biometric-on')));
      await run(tester, 20);
      expect(find.text(_l.deskBioNotSetUp('Touch ID')), findsOneWidget);
      expect(find.byKey(const ValueKey('create-biometric-skip')), findsOneWidget);
      seal.cancels = false;
      await tester.tap(find.byKey(const ValueKey('create-biometric-on')));
      await run(tester, 20);
      final key = secrets.values.keys.singleWhere((k) => k.startsWith('desk.biometrics'));
      expect(utf8.decode(base64.decode(secrets.values[key]!)), endsWith('|longpassword'));
      await done(tester);
    });

    testWidgets('not offered where there is none', (tester) async {
      seal.ready = false;
      await pump(tester, const CreateScreen());
      await run(tester, 10);
      await create(tester);
      expect(find.byKey(const ValueKey('create-biometric-on')), findsNothing);
      await done(tester);
    });
  });

  group('Settings', () {
    Future<ProviderContainer> open(WidgetTester tester) async {
      final api = MockDeskWallet(delay: const Duration(milliseconds: 5));
      await tester.runAsync(() => api.unlock('secret-pass'));
      final c = await pump(tester, const SettingsSecurityScreen(), api: api);
      await tester.runAsync(() => c.read(deskProvider.notifier).refresh());
      await run(tester);
      return c;
    }

    testWidgets('Windows Hello: its name and the Windows PIN, never "fingerprint"; on asks the password', (tester) async {
      seal = Seal(kind: DeskBiometricKind.windowsHello);
      await open(tester);
      expect(find.text('Unlock with Windows Hello'), findsOneWidget);
      expect(find.textContaining('ingerprint'), findsNothing);
      final toggle = find.bySemanticsLabel('Unlock with Windows Hello').last;
      await tester.tap(toggle);
      await run(tester, 20);
      expect(find.text(_l.deskBioHintHello), findsWidgets);
      await tester.enterText(find.byType(EditableText).last, 'wrong');
      await tester.tap(find.text(_l.deskBioTurnOn('Windows Hello')).last);
      await run(tester, 50);
      expect(find.text(_l.deskSetDlgPwWrong), findsOneWidget);
      expect(secrets.values, isEmpty);
      await tester.enterText(find.byType(EditableText).last, 'secret-pass');
      await tester.tap(find.text(_l.deskBioTurnOn('Windows Hello')).last);
      await run(tester, 50);
      expect(secrets.values, hasLength(1));
      await tester.tap(toggle);
      await run(tester, 50);
      expect(secrets.values, isEmpty);
      await done(tester);
    });
  });

  group('payments', () {
    testWidgets('the button hands the password over and pays; it never enters the field', (tester) async {
      final api = MockDeskWallet(delay: const Duration(milliseconds: 5));
      await tester.runAsync(() => api.unlock('secret-pass'));
      await on();
      final password = TextEditingController();
      addTearDown(password.dispose);
      final paid = <String>[];
      final c = await pump(tester, EPasswordInput(controller: password, biometricPay: paid.add), api: api);
      await tester.runAsync(() => c.read(deskProvider.notifier).refresh());
      await run(tester);
      seal.cancels = true;
      await tester.tap(find.byKey(const ValueKey('biometric-pay')));
      await run(tester, 10);
      expect(paid, isEmpty);
      seal.cancels = false;
      await tester.tap(find.byKey(const ValueKey('biometric-pay')));
      await run(tester, 10);
      expect(paid, [_password]);
      expect(password.text, isEmpty);
      await done(tester);
    });

    testWidgets('off: no button', (tester) async {
      final c = await pump(tester, EPasswordInput(controller: TextEditingController(), biometricPay: (_) {}));
      await tester.runAsync(() => c.read(deskProvider.notifier).refresh());
      await run(tester);
      expect(find.byKey(const ValueKey('biometric-pay')), findsNothing);
      await done(tester);
    });
  });
}
