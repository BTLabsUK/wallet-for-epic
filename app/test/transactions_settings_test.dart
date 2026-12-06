// SPDX-License-Identifier: Apache-2.0
// Settings › Transactions on the phone: the payment methods, one switch each, grouped by
// family (Epicbox; Link › HTTP, Tor; Direct › QR Payment, File Transfer), the last one on
// staying on; the method Send starts on (only among the methods offered, Link once); and, with
// Advanced › Send options, the send defaults. The Advanced page holds no Link switch; a stored
// one is taken over.
import 'dart:io';

import 'package:epic_wallet/src/help/help_content.dart' show HelpId;
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/network_gate.dart' show NetGate;
import 'package:epic_wallet/src/payment_prefs.dart';
import 'package:epic_wallet/src/phone_tor.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/relay_directory.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:epic_wallet/src/ui/backup_screen.dart' show backedUpProvider;
import 'package:epic_wallet/src/ui/help/posting_picture.dart' show postingPictureKey;
import 'package:epic_wallet/src/ui/help_screen.dart' show HelpTopicScreen;
import 'package:epic_wallet/src/ui/kit/kit_row.dart' show KitSwitch;
import 'package:epic_wallet/src/ui/method_icons.dart' show MethodIcons;
import 'package:epic_wallet/src/ui/notices.dart';
import 'package:epic_wallet/src/ui/settings_screen.dart';
import 'package:epic_wallet/src/ui/theme/advanced.dart';
import 'package:epic_wallet/src/updater.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:epic_wallet/src/tor_build.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/rendering.dart' show RenderParagraph, TextPainter;
import 'package:flutter_test/flutter_test.dart';

import 'pair_shot_fonts.dart';

final AppLocalizations _l = lookupAppLocalizations(const Locale('en'));

/// Tor as [initial] says: by default off, with the onion read (the app has Tor).
class _Tor extends PhoneTor {
  _Tor([this.initial = _torOff]);

  final PhoneTorState initial;

  @override
  PhoneTorState build() => initial;
}

const _onion = 'abcdefghijklmnopqrstuvwxyz234567abcdefghijklmnopqrstuvwx';
const _torOff = PhoneTorState(phase: PhoneTorPhase.off, onion: _onion);
const _torOn = PhoneTorState(phase: PhoneTorPhase.ready, onion: _onion, receiving: true);
const _noTor = PhoneTorState(phase: PhoneTorPhase.unavailable);

class _OpenSession extends SessionNotifier {
  _OpenSession([this.transactions = const []]);

  final List<TxEntry> transactions;

  @override
  WalletSession? build() => FakeWalletSession(transactions: transactions);
}

/// A send over Epicbox still waiting for the recipient's reply.
final TxEntry _waitingEpicboxSend = fakeTx(
  id: 7,
  slateId: 'waiting-epicbox',
  kind: TxKind.sent,
  status: TxStatus.awaitingRecipient,
  transport: 'epicbox',
  amountDebited: BigInt.from(100000000),
  numInputs: 1,
  numOutputs: 0,
);

class _NoRelays implements RelayDirectory {
  @override
  Future<List<RelayStatus>> relays(String chain) async => const [];
}

const _sendOptions = AdvancedPrefs(features: {AdvancedFeature.sendOptions});

/// Opens [section] over a hub that reads [store]; returns the container.
Future<ProviderContainer> _pump(
  WidgetTester tester,
  MemorySecretStore store, {
  SettingsSection section = SettingsSection.transactions,
  bool phone = false,
  List<TxEntry> transactions = const [],
  PhoneTorState tor = _torOff,
  Locale? locale,
  Size size = const Size(1080, 4800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        walletServiceProvider.overrideWithValue(FakeWalletService()),
        secretStoreProvider.overrideWithValue(store),
        phonePaymentsProvider.overrideWithValue(phone),
        updatePlatformProvider.overrideWithValue(null),
        relayDirectoryProvider.overrideWithValue(_NoRelays()),
        sessionProvider.overrideWith(() => _OpenSession(transactions)),
        phoneTorProvider.overrideWith(() => _Tor(tor)),
        backedUpProvider.overrideWith((ref) async => true),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          final advanced =
              ref.watch(appSettingsProvider).value?.advanced ?? AdvancedPrefs.none;
          return MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            builder: (context, child) =>
                AdvancedOptions(prefs: advanced, child: child!),
            home: SettingsSectionScreen(section: section),

          );
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

MemorySecretStore _store([Map<String, String> values = const {}]) =>
    MemorySecretStore({'app.network': 'mainnet', ...values});

Finder _row(String key) => find.byKey(ValueKey(key));

Finder _switchOf(String key) =>
    find.descendant(of: _row(key), matching: find.byType(KitSwitch));

/// The page's rows from the Payment methods header down, as keys: family heads and switches.
List<String> _methodRows(WidgetTester tester) => [
  for (final e in find.byWidgetPredicate((w) {
    final k = w.key;
    return k is ValueKey<String> &&
        const {'tx-epicbox', 'tx-http', 'tx-tor', 'tx-qr', 'tx-file'}.contains(k.value);
  }).evaluate())
    (e.widget.key! as ValueKey<String>).value,
];

/// The title a method's row shows.
bool _hasTitle(String key, String title) =>
    find.descendant(of: _row(key), matching: find.text(title)).evaluate().isNotEmpty;

PaymentPrefs _payments(ProviderContainer c) =>
    c.read(appSettingsProvider).value!.payments;

void main() {
  testWidgets('methods: one switch each, Epicbox on by default', (tester) async {
    await _pump(tester, _store());
    expect(find.text(_l.phoneSettingsPayWays), findsOneWidget);
    // Epicbox, then File, Tor and HTTP in the page's order (QR is the phone's).
    expect(_methodRows(tester), ['tx-epicbox', 'tx-file', 'tx-tor', 'tx-http']);
    expect(_hasTitle('tx-epicbox', _l.settingsLegacyEpicbox), isTrue);
    expect(_hasTitle('tx-file', _l.phoneSettingsWithFile), isTrue);
    expect(_hasTitle('tx-tor', _l.phoneSettingsTorAddress), isTrue);
    expect(_hasTitle('tx-http', MethodIcons.fullName(_l, MethodKind.linkHttp)), isTrue);
    expect(tester.widget<KitSwitch>(_switchOf('tx-epicbox')).value, isTrue);
    // Link is off by default, File Transfer on.
    expect(tester.widget<KitSwitch>(_switchOf('tx-http')).value, isFalse);
    expect(tester.widget<KitSwitch>(_switchOf('tx-tor')).value, isFalse);
    expect(tester.widget<KitSwitch>(_switchOf('tx-file')).value, isTrue);
    // Off, Link · Tor says nothing about Tor.
    expect(find.byKey(txTorPayLineKey), findsNothing);
  }, skip: !torBuilt);

  testWidgets('where the app has no Tor, HTTP stays and Tor goes', (tester) async {
    await _pump(tester, _store(), tor: _noTor);
    expect(_row('tx-http'), findsOneWidget);
    expect(_row('tx-tor'), findsNothing);
  });

  testWidgets('a phone has no Tor: Link · Tor on keeps its row, so it can be turned off', (tester) async {
    final c = await _pump(tester, _store({'app.payment_prefs': 'v2,tor,file|epicbox'}), tor: _noTor);
    expect(tester.widget<KitSwitch>(_switchOf('tx-tor')).value, isTrue);
    await tester.tap(_row('tx-tor'));
    await tester.pumpAndSettle();
    expect(_payments(c).linkTor, isFalse);
    expect(_row('tx-tor'), findsOneWidget, reason: 'a row shown stays while the page is open');
  }, skip: !torBuilt);

  testWidgets('Link · Tor on with Tor off: a state line, no "turn Tor on" card (item 2)', (tester) async {
    final c = await _pump(tester, _store());
    await tester.tap(_row('tx-tor'));
    await tester.pumpAndSettle();
    expect(_payments(c).linkTor, isTrue);
    expect(find.byKey(txTorPayLineKey), findsOneWidget);
    expect(find.text(_l.txLinkTorNeedsTorNet), findsNothing);
  }, skip: !torBuilt);

  testWidgets('Link · Tor on with Tor on: the state line, no "turn Tor on" card', (tester) async {
    await _pump(tester, _store({'app.payment_prefs': 'v2,tor,file|epicbox'}), tor: _torOn);
    expect(tester.widget<KitSwitch>(_switchOf('tx-tor')).value, isTrue);
    expect(find.byKey(txTorPayLineKey), findsOneWidget);
    expect(find.text(_l.txLinkTorNeedsTorNet), findsNothing);
  }, skip: !torBuilt);

  testWidgets('the last method on stays on: the switch holds and a notice says why', (tester) async {
    addTearDown(() => NetGate.setEpicbox(true));
    // Epicbox alone (File Transfer and QR Payment off).
    final store = _store({'app.payment_prefs': 'v2,noqr|epicbox'});
    final c = await _pump(tester, store);
    await tester.tap(_row('tx-epicbox'));
    await tester.pumpAndSettle();
    expect(_payments(c).epicbox, isTrue);
    expect(tester.widget<KitSwitch>(_switchOf('tx-epicbox')).value, isTrue);
    expect(c.read(noticeProvider).latest?.text, _l.txLastMethodNotice);
    expect(c.read(noticeProvider).latest?.level, NoticeLevel.warning);
    expect(store.values['app.payment_prefs'], 'v2,noqr|epicbox');
    c.read(noticeProvider.notifier).clear();
    // Another one on: now Epicbox can go, and that one is the last.
    await tester.tap(_row('tx-http'));
    await tester.pumpAndSettle();
    await tester.tap(_row('tx-epicbox'));
    await tester.pumpAndSettle();
    expect(_payments(c).epicbox, isFalse);
    expect(c.read(noticeProvider).latest, isNull);
    await tester.tap(_row('tx-http'));
    await tester.pumpAndSettle();
    expect(_payments(c).linkHttp, isTrue);
    expect(c.read(noticeProvider).latest?.text, _l.txLastMethodNotice);
    c.read(noticeProvider.notifier).clear();
    await tester.pumpAndSettle();
  });

  testWidgets('the Epicbox switch saves, reaches the gate, and comes back on', (tester) async {
    addTearDown(() => NetGate.setEpicbox(true));
    final store = _store();
    final c = await _pump(tester, store);
    await tester.tap(_row('tx-epicbox'));
    await tester.pumpAndSettle();
    expect(_payments(c).epicbox, isFalse);
    expect(store.values['app.payment_prefs'], 'v2,file,noqr,noepicbox|epicbox');
    expect(NetGate.epicbox, isFalse);
    // Nothing waited for a reply: no confirm.
    expect(find.text(_l.txEpicboxOffTitle), findsNothing);
    await tester.tap(_row('tx-epicbox'));
    await tester.pumpAndSettle();
    expect(_payments(c).epicbox, isTrue);
    expect(NetGate.epicbox, isTrue);
  });

  testWidgets('Epicbox off while a send waits for its reply over Epicbox asks first', (tester) async {
    addTearDown(() => NetGate.setEpicbox(true));
    final store = _store();
    final c = await _pump(tester, store, transactions: [_waitingEpicboxSend]);
    await tester.tap(_row('tx-epicbox'));
    await tester.pumpAndSettle();
    expect(find.text(_l.txEpicboxOffTitle), findsOneWidget);
    expect(find.text(_l.txEpicboxOffPending(1)), findsOneWidget);
    await tester.tap(find.text(_l.commonCancel));
    await tester.pumpAndSettle();
    expect(_payments(c).epicbox, isTrue, reason: 'Cancel keeps it on');
    await tester.tap(_row('tx-epicbox'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l.txEpicboxOffAction));
    await tester.pumpAndSettle();
    expect(_payments(c).epicbox, isFalse);
  });

  testWidgets('the switches save', (tester) async {
    final store = _store();
    final c = await _pump(tester, store);
    await tester.tap(_row('tx-http'));
    await tester.pumpAndSettle();
    expect(_payments(c), const PaymentPrefs(linkHttp: true, directQr: false));
    expect(store.values['app.payment_prefs'], 'v2,http,file,noqr|epicbox');
    await tester.tap(_row('tx-tor'));
    await tester.pumpAndSettle();
    expect(_payments(c), const PaymentPrefs(linkHttp: true, linkTor: true, directQr: false));
    expect(store.values['app.payment_prefs'], 'v2,http,tor,file,noqr|epicbox');
    await tester.tap(_row('tx-file'));
    await tester.pumpAndSettle();
    expect(_payments(c), const PaymentPrefs(linkHttp: true, linkTor: true, directFile: false, directQr: false));
    expect(tester.widget<KitSwitch>(_switchOf('tx-file')).value, isFalse);
  }, skip: !torBuilt);

  testWidgets('Send defaults: nothing about them without Send options', (tester) async {
    await _pump(tester, _store());
    expect(find.text(_l.txDefaultsHeader), findsNothing);
    expect(find.text(_l.outputsStrategy), findsNothing);
    expect(find.text(_l.outputsSplitChange), findsNothing);
  });

  testWidgets('Send defaults: with Send options, Strategy and Split change save', (tester) async {
    final store = _store({'app.advanced_prefs': _sendOptions.encode()});
    final c = await _pump(tester, store);
    expect(find.text(_l.txDefaultsHeader), findsOneWidget);
    expect(find.descendant(of: _row('tx-strategy'), matching: find.text(_l.outputsSmallest)), findsOneWidget);
    await tester.tap(_row('tx-strategy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l.outputsAll));
    await tester.pumpAndSettle();
    expect(c.read(appSettingsProvider).value?.sendStrategy, SelectionStrategy.all);
    expect(store.values['app.send_strategy'], 'all');
    expect(tester.widget<KitSwitch>(_switchOf('tx-split')).value, isTrue);
    await tester.tap(_row('tx-split'));
    await tester.pumpAndSettle();
    expect(c.read(appSettingsProvider).value?.splitChange, isFalse);
  });

  testWidgets('Send defaults stay while one is not at its default (never hide a choice in use)', (
    tester,
  ) async {
    await _pump(tester, _store({'app.send_strategy': 'all'}));
    expect(find.text(_l.txDefaultsHeader), findsOneWidget);
  });

  testWidgets('a setting never disappears because it was changed: back at the defaults, both rows stay', (
    tester,
  ) async {
    // Send options off: the defaults show only because they are changed.
    final store = _store({'app.send_strategy': 'all', 'app.split_change': 'false'});
    final c = await _pump(tester, store);
    expect(tester.widget<KitSwitch>(_switchOf('tx-split')).value, isFalse);
    await tester.tap(_row('tx-split'));
    await tester.pumpAndSettle();
    expect(c.read(appSettingsProvider).value?.splitChange, isTrue);
    expect(_row('tx-split'), findsOneWidget, reason: 'the row stays, with its new value');
    expect(tester.widget<KitSwitch>(_switchOf('tx-split')).value, isTrue);
    await tester.tap(_row('tx-strategy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l.outputsSmallest).last);
    await tester.pumpAndSettle();
    expect(c.read(appSettingsProvider).value?.sendStrategy, SelectionStrategy.smallest);
    expect(find.descendant(of: _row('tx-strategy'), matching: find.text(_l.outputsSmallest)), findsOneWidget);
    expect(_row('tx-split'), findsOneWidget);
    // Every switch on the page toggles in place.
    for (final key in ['tx-http', 'tx-tor', 'tx-file', 'tx-split']) {
      await tester.tap(_row(key));
      await tester.pumpAndSettle();
      expect(_row(key), findsOneWidget, reason: key);
    }
  }, skip: !torBuilt);

  testWidgets('every Advanced switch stays in place when toggled', (tester) async {
    await _pump(tester, _store(), section: SettingsSection.advanced);
    for (final f in AdvancedFeature.values) {
      final row = _row('adv-${f.name}');
      if (row.evaluate().isEmpty) continue;
      final before = tester.widget<KitSwitch>(find.descendant(of: row, matching: find.byType(KitSwitch))).value;
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: row, matching: find.byType(KitSwitch)));
      await tester.pumpAndSettle();
      expect(row, findsOneWidget, reason: f.name);
      expect(tester.widget<KitSwitch>(find.descendant(of: row, matching: find.byType(KitSwitch))).value, !before, reason: f.name);
    }
  });

  testWidgets('Advanced no longer holds a Link switch', (tester) async {
    await _pump(tester, _store(), section: SettingsSection.advanced);
    expect(find.byKey(const ValueKey('adv-sendOptions')), findsOneWidget);
    expect(find.byKey(const ValueKey('adv-directReceiving')), findsNothing);
    expect(find.text('Link receiving'), findsNothing);
  });

  testWidgets('the old Link receiving switch is taken over as Link · Tor on', (tester) async {
    final store = _store({'app.advanced_prefs': 'directReceiving|standard'});
    final c = await _pump(tester, store, phone: true);
    expect(_payments(c).linkTor, isTrue);
    expect(tester.widget<KitSwitch>(_switchOf('tx-tor')).value, isTrue);
  }, skip: !torBuilt);

  group('Post payments', () {
    Finder post() => _row('tx-post');

    testWidgets('a row with the send defaults: Quietly first while nothing is stored', (tester) async {
      final store = _store({'app.advanced_prefs': _sendOptions.encode()});
      final c = await _pump(tester, store);
      expect(store.values.containsKey(AppSettingsNotifier.postWayKey), isFalse);
      expect(c.read(appSettingsProvider).value?.postWay, PostWay.stem);
      expect(find.descendant(of: post(), matching: find.text(_l.postWayTitle)), findsOneWidget);
      expect(find.descendant(of: post(), matching: find.text(_l.postWayStem)), findsOneWidget);
    });

    testWidgets('the picker saves At once and hands it to the open wallet', (tester) async {
      final store = _store({'app.advanced_prefs': _sendOptions.encode()});
      final c = await _pump(tester, store);
      await tester.tap(post());
      await tester.pumpAndSettle();
      expect(find.text(_l.postWayLine), findsOneWidget);
      expect(find.text(_l.postWayStemText), findsOneWidget);
      expect(find.text(_l.postWayFluffText), findsOneWidget);
      await tester.tap(find.text(_l.postWayFluff));
      await tester.pumpAndSettle();
      expect(store.values[AppSettingsNotifier.postWayKey], 'fluff');
      expect(c.read(appSettingsProvider).value?.postWay, PostWay.fluff);
      expect((c.read(sessionProvider)! as FakeWalletSession).postWay, PostWay.fluff);
      expect(find.descendant(of: post(), matching: find.text(_l.postWayFluff)), findsOneWidget);
    });

    testWidgets('a stored At once reads back, and keeps the row without Send options', (tester) async {
      final c = await _pump(tester, _store({AppSettingsNotifier.postWayKey: 'fluff'}));
      expect(c.read(appSettingsProvider).value?.postWay, PostWay.fluff);
      expect(find.descendant(of: post(), matching: find.text(_l.postWayFluff)), findsOneWidget);
    });

    testWidgets('the picker\'s help opens the picture; More in Help opens the topic', (tester) async {
      await _pump(tester, _store({'app.advanced_prefs': _sendOptions.encode()}));
      await tester.tap(post());
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l.postWayHelpOpen));
      await tester.pumpAndSettle();
      expect(find.text(_l.postWayHelpTitle), findsOneWidget);
      expect(find.byKey(postingPictureKey), findsOneWidget);
      await tester.tap(find.text(_l.deskKitMoreInHelp));
      await tester.pumpAndSettle();
      // Help opened at a topic shows the topic's page over the index.
      expect(find.byType(HelpTopicScreen), findsOneWidget);
      expect(tester.widget<HelpTopicScreen>(find.byType(HelpTopicScreen)).topic.id, HelpId.posting);
      expect(find.byKey(postingPictureKey), findsOneWidget);
    });
  });

  group('Post payments picker at 360 wide', () {
    Finder post() => _row('tx-post');

    // Each choice's line wraps in full: no ellipsis, nothing past the sheet's edge. The test
    // font draws every glyph 1 em wide, wider than the app's fonts, so a fit here is a fit there.
    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('each choice\'s line wraps in full (${locale.languageCode})', (tester) async {
        final l = lookupAppLocalizations(locale);
        await _pump(tester, _store({'app.advanced_prefs': _sendOptions.encode()}), locale: locale);
        expect(tester.view.physicalSize.width / tester.view.devicePixelRatio, 360);
        await tester.tap(post());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (final line in [l.postWayStemText, l.postWayFluffText]) {
          final p = tester.renderObject<RenderParagraph>(find.text(line));
          expect(p.maxLines, isNull, reason: line);
          expect(p.overflow, isNot(TextOverflow.ellipsis), reason: line);
          expect(p.didExceedMaxLines, isFalse, reason: line);
          // The whole text at the paragraph's width needs exactly the height it was given.
          final full = TextPainter(text: p.text, textDirection: p.textDirection, textScaler: p.textScaler)
            ..layout(maxWidth: p.size.width);
          expect(p.size.height, closeTo(full.height, 0.5), reason: line);
          expect(full.computeLineMetrics().length, greaterThan(1), reason: line);
          full.dispose();
          expect(tester.getRect(find.text(line)).right, lessThanOrEqualTo(360));
        }
      });
    }

    testWidgets('the render with the app fonts', (tester) async {
      final out = Platform.environment['POST_WAY_SHOT'];
      await tester.runAsync(loadShotFonts);
      await _pump(tester, _store({'app.advanced_prefs': _sendOptions.encode()}), size: const Size(1080, 2400));
      await tester.tap(post());
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile(out ?? 'phone-picker-wrapped.png'));
    }, skip: Platform.environment['POST_WAY_SHOT'] == null);
  });

  group('on a phone: QR for everyone, File behind Advanced', () {
    const files = AdvancedPrefs(features: {AdvancedFeature.transactionFiles});

    testWidgets('a new phone: QR is on, there is no File row', (tester) async {
      await _pump(tester, _store(), phone: true);
      // The phone only sends over Link · HTTP: no switch for it.
      expect(_methodRows(tester), ['tx-epicbox', 'tx-qr', 'tx-tor']);
      expect(_hasTitle('tx-qr', _l.phoneSettingsInPerson), isTrue);
      expect(tester.widget<KitSwitch>(_switchOf('tx-qr')).value, isTrue);
      expect(_row('tx-file'), findsNothing);
    }, skip: !torBuilt);

    testWidgets('Advanced › Transaction files brings the File switch, off', (tester) async {
      final store = _store({'app.advanced_prefs': files.encode()});
      final c = await _pump(tester, store, phone: true);
      expect(tester.widget<KitSwitch>(_switchOf('tx-file')).value, isFalse);
      await tester.tap(_row('tx-file'));
      await tester.pumpAndSettle();
      expect(_payments(c).directFile, isTrue);
    });

    testWidgets('a phone that has File on keeps the row, so it can switch it off', (
      tester,
    ) async {
      final c = await _pump(
        tester,
        _store({'app.payment_prefs': 'v2,file|epicbox'}),
        phone: true,
      );
      expect(tester.widget<KitSwitch>(_switchOf('tx-file')).value, isTrue);
      await tester.tap(_row('tx-file'));
      await tester.pumpAndSettle();
      expect(_payments(c).directFile, isFalse);
      // It stays on the page, so a changed setting does not vanish under the finger.
      expect(_row('tx-file'), findsOneWidget);
    });

    testWidgets('the QR switch saves', (tester) async {
      final store = _store();
      final c = await _pump(tester, store, phone: true);
      await tester.tap(_row('tx-qr'));
      await tester.pumpAndSettle();
      expect(_payments(c).directQr, isFalse);
      expect(store.values['app.payment_prefs'], contains('noqr'));
      expect(_payments(c).startMethod, MethodKind.epicbox);
    });

    testWidgets('the Advanced page has the Transaction files switch', (tester) async {
      final c = await _pump(
        tester,
        _store(),
        section: SettingsSection.advanced,
        phone: true,
      );
      expect(_row('adv-transactionFiles'), findsOneWidget);
      await tester.tap(_row('adv-transactionFiles'));
      await tester.pumpAndSettle();
      expect(
        c.read(appSettingsProvider).value!.advanced.has(AdvancedFeature.transactionFiles),
        isTrue,
      );
    });
  });
}
