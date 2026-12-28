// SPDX-License-Identifier: Apache-2.0
// Linked devices are asked before every payment that chooses coins, whatever the method: what
// they hold is left out of it. No native library is loaded.
import 'dart:async';
import 'dart:typed_data';

import 'package:epic_wallet/src/advanced.dart' show NetworkMode;
import 'package:epic_wallet/src/devices/phone_devices.dart' show deviceServiceProvider;
import 'package:epic_wallet/src/lepic_wallet_service.dart';
import 'package:epic_wallet/src/network_gate.dart';
import 'package:epic_wallet/src/providers.dart';
import 'package:epic_wallet/src/secret_store.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lepic/lepic.dart' as lepic;

/// Records the calls that spend and the coins each leaves out, then fails them: what LEPIC
/// answers is not what is looked at here.
class _Wallet implements lepic.EpicWallet {
  /// Call name → the coins left out, in order.
  final List<(String, List<String>)> spent = [];

  @override
  bool get isDisposed => false;

  @override
  void setHttpOverTor({required bool enabled}) {}

  @override
  void setDelivery({required lepic.ContactRelayMode mode}) {}

  @override
  Stream<lepic.WalletEvent> events() => const Stream.empty();

  @override
  Future<List<lepic.TransactionDetails>> transactions() async => const [];

  @override
  Future<lepic.WalletSummary> summary({required bool refresh}) async => lepic.WalletSummary(
    lastConfirmedHeight: BigInt.one,
    minimumConfirmations: BigInt.from(10),
    total: BigInt.zero,
    spendable: BigInt.zero,
    awaitingConfirmation: BigInt.zero,
    awaitingFinalization: BigInt.zero,
    immature: BigInt.zero,
    locked: BigInt.zero,
    validatedWithNode: true,
    skippedPayments: BigInt.zero,
  );

  @override
  Future<List<lepic.ContactInvoiceView>> contactInvoices() async => [
    lepic.ContactInvoiceView(slateId: 'invoice', contactId: 'c1', amount: BigInt.one, receivedAtMs: 0, sameAmount: const []),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final options = invocation.namedArguments[#options] as lepic.SendOptions?;
    final name = '${invocation.memberName}'.split('"')[1];
    if (_spending.contains(name)) spent.add((name, options?.excludeOutputs ?? const []));
    throw StateError('reached LEPIC: $name');
  }
}

/// The calls of LEPIC that choose coins.
const _spending = {
  'createSendSlate', 'sendToSelf', 'sendEpicbox', 'sendHttp', 'sendTor', 'payInvoiceSlate', 'contactPayInvoice', //
  'epic1Pay', 'inPersonSend', 'inPersonPay', 'sealedPay', 'contactSend',
};

final _one = BigInt.one;
final _ten = BigInt.from(10);
final _code = Uint8List(4);
const _address = 'esZ7pubuHN4Dyn8WsCRjzhe12ZtgHqmnthGoopA2iSqm8XWr6FM2@epicbox.example';
const _onion = 'abcdefghijklmnopqrstuvwxyz234567abcdefghijklmnopqrstuvwx.onion';

/// Every payment a wallet makes, by the call of LEPIC it ends in.
final _payments = <String, Future<Object?> Function(LepicWalletSession)>{
  'createSendSlate': (s) => s.createSendSlate(amount: _one, minimumConfirmations: _ten),
  'sendEpicbox': (s) => s.sendEpicbox(amount: _one, minimumConfirmations: _ten, address: _address),
  'sendHttp': (s) => s.sendHttp(amount: _one, minimumConfirmations: _ten, url: 'http://127.0.0.1:3415', allowPlainHttp: true),
  'sendTor': (s) => s.sendTor(amount: _one, minimumConfirmations: _ten, onion: _onion),
  'payInvoiceSlate': (s) => s.payRequestFile(slateJson: '{}', amount: _one),
  'contactPayInvoice': (s) => s.payInvoice(slateId: 'invoice', amount: _one),
  'epic1Pay': (s) => s.epic1Wallet.payLink(link: 'epic1abc', amount: _one, minimumConfirmations: _ten),
  'inPersonSend': (s) => s.epic1Wallet.inPersonSend(amount: _one, minimumConfirmations: _ten),
  'inPersonPay': (s) => s.epic1Wallet.inPersonPay(_code, amount: _one, minimumConfirmations: _ten),
  'sealedPay': (s) => s.pairing.paySealedRequest('sealed', amount: _one),
  'contactSend': (s) => s.pairing.sendViaMailbox(id: 'c1', amount: _one, minimumConfirmations: _ten),
};

final _selfSends = <String, Future<Object?> Function(LepicWalletSession)>{
  'Split': (s) => s.splitOutputs(outputs: 3, minimumConfirmations: _ten),
  'Combine': (s) => s.consolidateOutputs(minimumConfirmations: _ten),
};

class _Open extends SessionNotifier {
  _Open(this.wallet);

  final WalletSession wallet;

  @override
  WalletSession? build() => wallet;
}

class _Config extends WalletConfigNotifier {
  @override
  WalletConfig? build() => const WalletConfig(
    dataDir: '/wallets/one',
    chain: Chain.mainnet,
    nodeUrl: 'https://node.example',
    epicboxDomain: 'epicbox.example',
    epicboxPort: 443,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => NetGate.set(NetworkMode.standard));

  late _Wallet wallet;
  late LepicWalletSession session;
  setUp(() {
    wallet = _Wallet();
    session = LepicWalletSession(wallet);
  });

  for (final MapEntry(key: call, value: pay) in _payments.entries) {
    test('$call asks the linked devices first and leaves out what they hold', () async {
      session.beforeSpend = () async {
        await Future<void>.delayed(Duration.zero);
        session.heldOutputs = {'taken'};
      };
      await expectLater(pay(session), throwsA(anything));
      expect(wallet.spent.single.$1, call);
      expect(wallet.spent.single.$2, ['taken']);
    });

    test('$call goes on when asking them fails', () async {
      session.beforeSpend = () async => throw StateError('no answer');
      await expectLater(pay(session), throwsA(anything));
      expect(wallet.spent.single.$1, call);
      expect(wallet.spent.single.$2, isEmpty);
    });
  }

  for (final MapEntry(key: name, value: make) in _selfSends.entries) {
    test('$name asks the linked devices first and waits while they hold coins', () async {
      session.beforeSpend = () async => session.heldOutputs = {'taken'};
      await expectLater(make(session), throwsA(isA<WalletError>().having((e) => e.kind, 'kind', WalletErrorKind.walletBusy)));
      expect(wallet.spent, isEmpty);
    });

    test('$name goes on when asking them fails', () async {
      session.beforeSpend = () async => throw StateError('no answer');
      await expectLater(make(session), throwsA(anything));
      expect(wallet.spent.single.$1, 'sendToSelf');
    });
  }

  test('the phone asks through the open wallet\'s linked devices, until it closes', () {
    final open = FakeWalletSession(summary: null);
    final container = ProviderContainer(
      overrides: [
        secretStoreProvider.overrideWithValue(MemorySecretStore()),
        walletConfigProvider.overrideWith(_Config.new),
        sessionProvider.overrideWith(() => _Open(open)),
      ],
    );
    final service = container.read(deviceServiceProvider)!;
    expect(open.beforeSpend, service.beforeSend);
    container.dispose();
    expect(open.beforeSpend, isNull);
  });

  test('an estimate asks nobody', () async {
    var asked = 0;
    session.beforeSpend = () async => asked++;
    for (final estimate in [
      () => session.estimateFee(amount: _one, minimumConfirmations: _ten),
      () => session.estimateMax(minimumConfirmations: _ten),
      () => session.estimateSplit(outputs: 3, minimumConfirmations: _ten),
      () => session.estimateConsolidate(minimumConfirmations: _ten),
    ]) {
      await expectLater(estimate(), throwsA(anything));
    }
    expect(asked, 0);
  });
}
