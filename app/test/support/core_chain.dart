// SPDX-License-Identifier: Apache-2.0
// The real LEPIC core on its mock chain, through the app's own adapters, for the twins in
// test/core/: a phone wallet is a [LepicWalletSession] over a wallet the binding opened (as
// LepicWalletService._session opens one, without starting delivery), a desktop wallet is a
// [LepicDeskWallet] over a [LepicWalletService]. Each wallet is funded on [MockChain], whose hooks
// (mine, refuse a push, spend an output, a node behind or unreachable) the tests drive.
//
// Needs LEPIC's mock build of the Linux library in WFE_LEPIC_MOCK_LIB; tools/t builds it once per
// core pin and sets it for every test under test/core/:
//
//   tools/t file app/test/core/cancel_core_test.dart
//
// Without it the tests are skipped with [coreSkip].
import 'dart:io';

import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/models.dart' as dm;
import 'package:epic_wallet/src/history/wallet_history.dart' show WalletHistory;
import 'package:epic_wallet/src/lepic_wallet_service.dart';
import 'package:epic_wallet/src/models.dart';
import 'package:epic_wallet/src/network.dart';
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/settings_file/host_settings.dart' show appConfig;
import 'package:epic_wallet/src/slate_files.dart' show decodeSlateFile;
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:flutter_test/flutter_test.dart';
import 'package:lepic/lepic.dart' as lepic;
import 'package:lepic/testing.dart' as lepic_testing;

import 'settings_modes.dart';

export 'package:lepic/testing.dart' show MockChain, MockPushRefusal;

/// The mock build of the core; null outside tools/t.
final String? coreLib = Platform.environment['WFE_LEPIC_MOCK_LIB'];

/// The skip of every real-core test: false with the library, a reason without it.
final Object coreSkip = coreLib == null
    ? 'needs WFE_LEPIC_MOCK_LIB, the mock build of the LEPIC core: run it through tools/t, which builds and sets it'
    : false;

/// The tests of a twin file, in one group skipped without the library.
void coreTests(void Function() body) => group('real core', body, skip: coreSkip);

/// Waits, in real time, until [done] holds; fails after [limit].
Future<void> until(bool Function() done, {Duration limit = const Duration(seconds: 20), String what = 'the condition'}) async {
  final end = DateTime.now().add(limit);
  while (!done()) {
    if (DateTime.now().isAfter(end)) throw StateError('timed out waiting for $what');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

/// One EPIC in its smallest unit.
final BigInt epic = BigInt.from(100000000);

const corePassword = 'core-chain-pass-1';

/// The node every wallet is given: the mock runtime answers for it, nothing listens there.
const coreNode = 'http://127.0.0.1:1';

const _relay = 'epicbox.btlabs.uk';

/// Loads the core once per file (setUpAll); nothing without the library.
Future<void> loadCore() async {
  if (coreLib == null) return;
  await initLepic(libraryPath: coreLib!);
  useChainConfig(Chain.floonet);
}

class _MemoryStore implements lepic.SecretStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// A phone wallet: the app's session and the core handle under it, for the chain hooks (its
/// outputs, its phrase, the stem window).
class CorePhone {
  CorePhone(this.core, this.session);

  final lepic.EpicWallet core;
  final LepicWalletSession session;

  /// The payment with [slateId], as the app lists it.
  Future<TxEntry> tx(String slateId, {bool refresh = false}) async =>
      (await session.transactions(refresh: refresh)).singleWhere((t) => t.slateId == slateId);

  /// The payment's core id.
  Future<int> idOf(String slateId) async => (await tx(slateId)).id!;

  /// The balance the app shows, after a refresh with the node when [refresh].
  Future<WalletSummary> balance({bool refresh = true}) =>
      session.summary(refresh: refresh, minimumConfirmations: BigInt.one);
}

/// A desktop wallet and the folder its transaction files go to.
class CoreDesk {
  CoreDesk(this.wallet, this.files);

  final LepicDeskWallet wallet;
  final String files;

  /// The payment with [slateId], as the desktop lists it.
  Future<dm.Tx> tx(String slateId) async => (await wallet.transactions()).singleWhere((t) => t.slateId == slateId);
}

/// A mock chain and the wallets on it, made in setUp and closed in tearDown.
class CoreChain {
  CoreChain._(this.root, this.chain, this.runtime);

  factory CoreChain.start() {
    final chain = lepic_testing.MockChain(height: BigInt.one);
    return CoreChain._(
      Directory.systemTemp.createTempSync('wfe-core-chain-'),
      chain,
      chain.runtimeWithRelay(logLevel: lepic.LogLevel.warn, relay: lepic_testing.MockRelay(chain: lepic.Chain.floonet)),
    );
  }

  final Directory root;
  final lepic_testing.MockChain chain;
  final lepic.LepicRuntime runtime;
  final _close = <Future<void> Function()>[];
  var _made = 0;

  String _dir(String name) => (Directory('${root.path}/$name${_made++}')..createSync(recursive: true)).path;

  /// A wallet opened by the binding on this chain, [funded] EPIC to it first (one output at
  /// height 1, the chain then at 20, scanned). [mnemonic] restores a phrase.
  Future<lepic.EpicWallet> raw({int funded = 0, String? mnemonic, String name = 'w'}) async {
    final dir = _dir(name);
    final w = await lepic.EpicWallet.create(
      runtime: runtime,
      config: lepic.WalletConfig(
        policy: LepicWalletService.hostPolicyOf(appConfig),
        torWanted: false,
        hostFeatures: 0,
        profile: 0,
        dataDir: dir,
        chain: lepic.Chain.floonet,
        nodeUrl: coreNode,
        epicboxDomain: _relay,
        epicboxPort: 443,
        onionRoutes: const [],
        tuning: LepicWalletService.netTuningOf(appConfig),
        offline: false,
      ),
      store: lepic.lepicSecretStore(_MemoryStore()),
      password: corePassword,
      mnemonic: mnemonic,
    );
    _close.add(() async {
      if (!w.isDisposed) w.dispose();
    });
    _dirs[w] = dir;
    if (funded > 0) await fund(w, funded);
    return w;
  }

  final _dirs = Expando<String>();

  /// [amount] EPIC to [w]'s first key on chain; the chain then at 20 at least, and [w] scanned.
  Future<void> fund(lepic.EpicWallet w, int amount, {int child = 0}) async {
    chain.fund(mnemonic: await w.mnemonic(password: corePassword), chain: lepic.Chain.floonet, amount: BigInt.from(amount) * epic, child: child);
    if (chain.height() < BigInt.from(20)) chain.setHeight(height: BigInt.from(20));
    final scan = await w.scan(deleteUnconfirmed: false).toList();
    if (!scan.last.finished) throw StateError('the funding scan did not finish');
  }

  /// [amount] EPIC to key [child] of [phrase] in the tip block, no scan.
  void give(String phrase, int amount, {int child = 0}) =>
      chain.fund(mnemonic: phrase, chain: lepic.Chain.floonet, amount: BigInt.from(amount) * epic, child: child);

  /// A phone wallet with [funded] EPIC: the app's session over a wallet of the core. With
  /// [history] the session keeps its records there, for a test to write what a notice records.
  Future<CorePhone> phone({int funded = 10, WalletHistory? history}) async {
    final w = await raw(funded: funded, name: 'phone');
    final s = (history == null ? await LepicWalletSession.openOn(w, _dirs[w]!, Chain.floonet) : LepicWalletSession(w, history: history))
      ..nodeUrl = coreNode;
    _close.insert(0, () async => s.dispose());
    return CorePhone(w, s);
  }

  /// The other party of a payment: a plain core wallet that answers slates.
  Future<lepic.EpicWallet> peer() => raw(name: 'peer');

  /// A desktop wallet with [funded] EPIC: the desktop adapter over the app's wallet service.
  Future<CoreDesk> desk({int funded = 10, int coins = 1}) async {
    final base = _dir('desk');
    final secrets = MemorySecretStore({'app.node.floonet': coreNode});
    final d = LepicDeskWallet(
      preset: floonetPreset,
      service: LepicWalletService(secrets: secrets, oneWalletPerChain: true, runtime: () => runtime),
      walletDir: (c) async {
        final dir = Directory(WalletRegistry.firstWalletDir(base, c));
        await dir.create(recursive: true);
        return dir.path;
      },
      secrets: secrets,
      filesDir: () async => Directory(base)..createSync(recursive: true),
      rememberDir: () async => Directory('$base/remember'),
      listProcesses: () async => const [],
      nodePoll: const Duration(hours: 1),
      paymentsEvery: const Duration(hours: 1),
    );
    _close.insert(0, () async => d.dispose());
    final phrase = await d.createWallet(name: 'Desktop', password: corePassword);
    if (!await d.unlock(corePassword)) throw StateError('the new desktop wallet did not unlock');
    if (funded > 0) {
      for (var child = 0; child < coins; child++) {
        chain.fund(mnemonic: phrase.join(' '), chain: lepic.Chain.floonet, amount: BigInt.from(funded) * epic, child: child);
      }
      // Past the confirmations a spend asks for, also when the chain stood at the coins' block.
      chain.setHeight(height: chain.height() + BigInt.from(19));
      await d.rescan(deleteUnconfirmed: false).drain<void>();
    }
    return CoreDesk(d, base);
  }

  /// [send] from the desktop, by file: Send's file, answered by [peer], finished with
  /// Finalize file when [finalize].
  Future<String> deskSend(CoreDesk d, lepic.EpicWallet peer, {int amount = 1, bool finalize = true}) async {
    final sent = await d.wallet.send(dm.SendRequest(method: dm.TxMethod.file, amount: (BigInt.from(amount) * epic).toInt()));
    if (sent is! dm.SendFileReady) throw StateError('the file send ended ${sent.runtimeType}');
    if (!finalize) return sent.tx.slateId;
    final answer = await peer.receiveSlate(slateJson: decodeSlateFile(await File(sent.fileName).readAsBytes()));
    final path = '${d.files}/answer-${_made++}.slatepack.json';
    await File(path).writeAsString(answer.json);
    await d.wallet.finalizeFile(path);
    return sent.tx.slateId;
  }

  /// A send of [amount] EPIC from [phone] answered by [peer]: Sent, waiting for its answer
  /// when not [finalize]; finalized and posted (the node takes it into its stem pool) when it is.
  Future<String> send(CorePhone phone, lepic.EpicWallet peer, {int amount = 1, bool finalize = true}) async {
    final s1 = await phone.session.createSendSlate(amount: BigInt.from(amount) * epic, minimumConfirmations: BigInt.one);
    if (!finalize) return s1.slateId;
    final s2 = await peer.receiveSlate(slateJson: s1.json);
    await phone.session.finalizeAndPost(slateJson: s2.json);
    return s1.slateId;
  }

  /// Past the stem window of every posted send of [w] (300 s and 10 blocks): 11 blocks mined,
  /// and one refresh whose re-posts the node refuses (low fee), so none restarts the window.
  Future<void> passStemWindow(lepic.EpicWallet w) async {
    chain.mine(count: BigInt.from(11));
    chain.refusePushes(refusal: lepic_testing.MockPushRefusal.lowFee);
    await w.summary(refresh: true);
    chain.refusePushes();
  }

  /// The inputs [w] holds locked by its open sends.
  Future<List<lepic.WalletOutput>> locked(lepic.EpicWallet w) async =>
      (await w.outputs()).where((o) => o.status == lepic.OutputStatus.locked).toList();

  Future<void> dispose() async {
    for (final close in _close) {
      try {
        await close();
      } on Object {
        // a wallet a test closed already
      }
    }
    _close.clear();
    try {
      root.deleteSync(recursive: true);
    } on FileSystemException {
      // a store still flushing; the temp folder goes with the machine's own sweep
    }
  }
}
