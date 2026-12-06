// SPDX-License-Identifier: Apache-2.0
// "Post payments" on the real LEPIC core with its mock node (test/support/core_chain.dart): the
// core opens on stem and stores nothing, so every open hands it the stored way and every change
// of the setting reaches it. Read back from the core (pushPropagation). MockChain counts pushes
// but does not tell their way, so the push itself is not checked here.
import 'package:epic_wallet/src/lepic_wallet_service.dart' show LepicWalletSession;
import 'package:epic_wallet/src/models.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/core_chain.dart';

void main() => coreTests(() {
  late CoreChain c;

  setUpAll(loadCore);
  setUp(() => c = CoreChain.start());
  tearDown(() => c.dispose());

  test('phone: the open hands the stored way to the core, and a change of the setting reaches it', () async {
    final phone = await c.phone();
    expect(phone.session.corePostWay, PostWay.stem, reason: 'the core opens on stem');
    final store = MemorySecretStore({'app.network': 'mainnet', AppSettingsNotifier.postWayKey: 'fluff'});
    final app = ProviderContainer(retry: (_, _) => null, overrides: [secretStoreProvider.overrideWithValue(store)]);
    addTearDown(app.dispose);
    await app.read(sessionProvider.notifier).open(phone.session);
    expect(phone.session.corePostWay, PostWay.fluff, reason: 'handed over before the session is open');

    await app.read(appSettingsProvider.notifier).setPostWay(PostWay.stem);
    expect(store.values[AppSettingsNotifier.postWayKey], 'stem');
    expect(phone.session.corePostWay, PostWay.stem);
    await app.read(appSettingsProvider.notifier).setPostWay(PostWay.fluff);
    expect(phone.session.corePostWay, PostWay.fluff);
  });

  test('desktop: a change of the setting reaches the core, and the next unlock hands it again', () async {
    final d = await c.desk();
    LepicWalletSession open() => d.wallet.openSession as LepicWalletSession;
    expect(open().corePostWay, PostWay.stem);
    await d.wallet.saveOutputPrefs((await d.wallet.outputPrefs()).copyWith(postWay: PostWay.fluff));
    expect(open().corePostWay, PostWay.fluff);

    final before = open();
    await d.wallet.lock();
    expect(await d.wallet.unlock(corePassword), isTrue);
    expect(identical(open(), before), isFalse, reason: 'a new core wallet, which opens on stem');
    expect((await d.wallet.outputPrefs()).postWay, PostWay.fluff);
    expect(open().corePostWay, PostWay.fluff);

    await d.wallet.saveOutputPrefs((await d.wallet.outputPrefs()).copyWith(postWay: PostWay.stem));
    expect(open().corePostWay, PostWay.stem);
  });
});
