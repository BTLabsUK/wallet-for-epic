// SPDX-License-Identifier: Apache-2.0
// Every payment of the desktop asks the linked devices once, inside its own running call: a lock
// waits for the answer, a payment never goes out of the wallet opened after it, closing the app
// counts the time of the question, and the other devices hear of the payment at once.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:epic_wallet/src/desktop/data/devices_state.dart';
import 'package:epic_wallet/src/desktop/data/invoice_state.dart';
import 'package:epic_wallet/src/desktop/data/lepic_desk_wallet.dart';
import 'package:epic_wallet/src/desktop/data/models.dart';
import 'package:epic_wallet/src/desktop/data/state.dart';
import 'package:epic_wallet/src/devices/device_model.dart';
import 'package:epic_wallet/src/devices/device_store.dart';
import 'package:epic_wallet/src/epic1.dart';
import 'package:epic_wallet/src/pairing_fake.dart';
import 'package:epic_wallet/src/providers.dart' show secretStoreProvider;
import 'package:epic_wallet/src/secret_store_api.dart';
import 'package:epic_wallet/src/wallet_registry.dart' show WalletRegistry;
import 'package:epic_wallet/src/wallet_service.dart' as core;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _password = 'test-pass-1234';
const _link = 'epic:epic1qtestlink0000000000000000000000000000?amount=1000';

/// The channel to the linked device: a read waits at [gate] and brings nothing.
class _Channel extends FakePairing {
  _Channel(super.session);

  Completer<void>? gate;
  int reads = 0;

  @override
  Future<void> deliveryWake({bool open = false, bool quiet = false}) async {
    reads++;
    await gate?.future;
    throw const core.WalletError(kind: core.WalletErrorKind.transportFailed, message: 'no answer');
  }
}

class _Epic1 extends FakeEpic1 {
  _Epic1(this._w);

  final _Wallet _w;

  @override
  Future<Epic1Payment> payLink({required String link, BigInt? amount, required BigInt minimumConfirmations, String? message, core.SendOptions? options}) =>
      _w._pay('link', () => super.payLink(link: link, amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options));

  @override
  Future<InPersonCodeMade> inPersonSend({required BigInt amount, required BigInt minimumConfirmations, String? message, core.SendOptions? options}) =>
      _w._pay('in person', () => super.inPersonSend(amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options));

  @override
  Future<InPersonAnswerMade> inPersonPay(List<int> code, {required BigInt amount, required BigInt minimumConfirmations, String? message, core.SendOptions? options}) =>
      _w._pay('in person request', () => super.inPersonPay(code, amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options));
}

/// Each paying call asks [beforeSpend] first, as the core's session does, then lists the
/// payment with its coin locked.
class _Wallet extends core.FakeWalletSession {
  _Wallet()
    : super(
        summary: core.WalletSummary(
          total: BigInt.from(1500000000),
          spendable: BigInt.from(1500000000),
          awaitingConfirmation: BigInt.zero,
          immature: BigInt.zero,
          awaitingFinalization: BigInt.zero,
          locked: BigInt.zero,
          lastConfirmedHeight: BigInt.from(2500000),
          minimumConfirmations: BigInt.from(10),
          validatedWithNode: true,
        ),
      ) {
    epic1Fake = _Epic1(this);
  }

  final List<String> paid = [];
  int asked = 0;

  late final _Channel _channel = _Channel(this);

  @override
  _Channel get pairing => _channel;

  @override
  set beforeSpend(Future<void> Function()? ask) => super.beforeSpend = ask == null
      ? null
      : () {
          asked++;
          return ask();
        };

  Future<T> _pay<T>(String name, Future<T> Function() call) async {
    await beforeSpend?.call();
    final result = await call();
    paid.add(name);
    final id = 900 + paid.length;
    transactionsValue.add(
      core.fakeTx(
        id: id,
        slateId: 'paid $name',
        kind: core.TxKind.sent,
        status: core.TxStatus.awaitingRecipient,
        createdAtUnix: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        amountDebited: BigInt.from(1100),
        fee: BigInt.from(100),
      ),
    );
    outputsValue = [
      ...outputsValue,
      core.WalletOutput(
        commitment: 'coin$id',
        value: BigInt.from(1100),
        status: core.WalletOutputStatus.locked,
        category: null,
        isCoinbase: false,
        height: BigInt.one,
        lockHeight: BigInt.zero,
        confirmations: BigInt.from(20),
        txId: id,
      ),
    ];
    return result;
  }

  @override
  Future<core.TxEntry> sendEpicbox({
    required BigInt amount,
    required BigInt minimumConfirmations,
    required String address,
    String? message,
    core.SendOptions? options,
  }) => _pay('send', () => super.sendEpicbox(amount: amount, minimumConfirmations: minimumConfirmations, address: address, message: message, options: options));

  @override
  Future<core.PaidInvoice> payInvoice({required String slateId, required BigInt amount, BigInt? maxFee}) =>
      _pay('invoice', () => super.payInvoice(slateId: slateId, amount: amount, maxFee: maxFee));

  @override
  Future<core.PaidRequestFile> payRequestFile({required String slateJson, required BigInt amount, BigInt? maxFee}) =>
      _pay('request file', () => super.payRequestFile(slateJson: slateJson, amount: amount, maxFee: maxFee));

  @override
  Future<core.SelfSentTx> splitOutputs({required int outputs, required BigInt minimumConfirmations, core.Approval? approval}) =>
      _pay('split', () => super.splitOutputs(outputs: outputs, minimumConfirmations: minimumConfirmations, approval: approval));

  @override
  Future<core.SelfSentTx> consolidateOutputs({required BigInt minimumConfirmations, core.Approval? approval}) =>
      _pay('consolidate', () => super.consolidateOutputs(minimumConfirmations: minimumConfirmations, approval: approval));
}

/// Opens [first], and [second] for the wallet made second or a node move.
class _Service extends core.FakeWalletService {
  _Service(this.first, this.second) : super(password: _password, session: first);

  final _Wallet first, second;
  bool useSecond = false;

  @override
  Future<core.NodeTip> nodeAnswer(core.WalletConfig config) async => core.NodeTip(height: BigInt.from(2500000), nodeVersion: '3.6.0');

  @override
  bool validateEpicboxAddress({required String address}) => true;

  @override
  Future<core.WalletSession> open({required core.WalletConfig config, required String password}) async {
    final opened = await super.open(config: config, password: password);
    return useSecond ? second : opened;
  }
}

void main() {
  late Directory dir;
  late _Service service;
  late LepicDeskWallet w;
  late MemorySecretStore secrets;
  late ProviderContainer container;

  _Wallet newWallet() => _Wallet()
    ..outputsValue = [
      for (var i = 0; i < 3; i++)
        core.WalletOutput(
          commitment: 'free$i',
          value: BigInt.from(500000000),
          status: core.WalletOutputStatus.unspent,
          category: core.OutputCategory.spendable,
          isCoinbase: false,
          height: BigInt.one,
          lockHeight: BigInt.zero,
          confirmations: BigInt.from(20),
          txId: null,
        ),
    ];

  /// The open wallet has one linked device.
  Future<void> openDevices() async {
    await container.read(deskProvider.notifier).refresh();
    final account = container.read(deskProvider).account!;
    final book = DeviceBook(
      deviceId: randomHexId(),
      deviceName: 'This computer',
      devices: [LinkedDevice(deviceId: randomHexId(), name: 'Phone', pairings: const {'relay.example.invalid': 'p1'}, linkedAt: DateTime.now())],
    );
    await secrets.write(DeviceStore.keyFor(core.Chain.mainnet, account.id), jsonEncode(book.toJson()));
    container.listen(deskDeviceServiceProvider, (_, _) {});
    final devices = container.read(deskDeviceServiceProvider)!;
    await devices.load();
    // The read at the unlock is over.
    await pumpEventQueue();
    expect(devices.book.devices, hasLength(1));
  }

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('devices-asked-');
    service = _Service(newWallet(), newWallet());
    secrets = MemorySecretStore();
    w = LepicDeskWallet(
      service: service,
      walletDir: (chain) async => WalletRegistry.firstWalletDir(dir.path, chain),
      secrets: secrets,
      filesDir: () async => dir,
      nodePoll: const Duration(hours: 1),
    );
    container = ProviderContainer(overrides: [deskApiProvider.overrideWithValue(w), secretStoreProvider.overrideWithValue(secrets)]);
  });

  tearDown(() async {
    service.first.pairing.gate = null;
    container.dispose();
    await w.dispose();
    dir.deleteSync(recursive: true);
  });

  const send = SendRequest(method: TxMethod.epicbox, amount: 1000, to: 'esTest@relay.example.invalid');

  test('a lock during the question waits for the payment, and the next wallet pays nothing', () async {
    await w.createWallet(name: 'Main', password: _password);
    service.useSecond = true;
    await w.createWallet(name: 'Savings', password: _password);
    final savings = (await w.wallets()).singleWhere((e) => e.name == 'Savings').id;
    service.useSecond = false;
    await w.selectWallet('legacy-mainnet');
    expect(await w.unlock(_password), isTrue);
    await openDevices();

    final gate = service.first.pairing.gate = Completer<void>();
    final sent = container.read(deskProvider.notifier).send(send).then<Object?>((r) => r, onError: (Object e) => e);
    await pumpEventQueue();
    final next = () async {
      await w.lock();
      service.useSecond = true;
      await w.selectWallet(savings);
      expect(await w.unlock(_password), isTrue);
    }();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    gate.complete();
    await next;
    await sent;
    expect(service.second.epicboxSends, isEmpty, reason: 'paid from the wallet opened meanwhile');
    expect(service.first.epicboxSends, hasLength(1));
  });

  group('one wallet', () {
    setUp(() async {
      service.existingWallets.add('${dir.path}/wallets/mainnet');
      expect(await w.unlock(_password), isTrue);
      service.first.pendingInvoicesValue['i1'] = core.PendingInvoice(
        slateId: 'i1',
        senderAddress: 'esShop@relay.example.invalid',
        amount: BigInt.from(1000),
        receivedAt: DateTime.now(),
        expiresAt: DateTime.now().add(const Duration(days: 1)),
      );
      service.slateInfos['{}'] = core.SlateInfo(slateId: 'r1', amount: BigInt.from(1000), fee: BigInt.from(100), stage: core.SlateStage.request);
      await openDevices();
    });

    final pays = <String, Future<Object?> Function()>{
      'send': () => container.read(deskProvider.notifier).send(send),
      'invoice': () => container.read(deskInvoicesProvider.notifier).pay('i1', amount: 1000, password: _password),
      'request file': () => container
          .read(deskInvoicesProvider.notifier)
          .payFile(RequestFile(slateId: 'r1', amount: 1000, fee: 100, feeKnown: true, json: '{}', source: '${dir.path}/r1.json'), _password),
      'link': () => w.epic1!.payLink(link: _link, amount: BigInt.from(1000), minimumConfirmations: BigInt.from(10)),
      'in person': () => w.epic1!.inPersonSend(amount: BigInt.from(1000), minimumConfirmations: BigInt.from(10)),
      'in person request': () => w.epic1!.inPersonPay([0], amount: BigInt.from(1000), minimumConfirmations: BigInt.from(10)),
      'split': () => w.splitOutputs(2),
      'consolidate': () => w.consolidateOutputs(),
    };
    for (final name in pays.keys) {
      test('$name: asks once, counts the question for a close, and the others hear at once', () async {
        final wallet = service.first;
        final gate = wallet.pairing.gate = Completer<void>();
        final reads = wallet.pairing.reads;
        final done = pays[name]!();
        await Future<void>.delayed(const Duration(milliseconds: 60));
        expect(wallet.pairing.reads, reads + 1, reason: 'the linked device is asked');
        expect(wallet.paid, isEmpty, reason: 'paid before the answer');
        expect(container.read(deskSendingProvider.notifier).payments, greaterThan(0));
        wallet.pairing.gate = null;
        gate.complete();
        await done;
        await pumpEventQueue();
        expect(wallet.paid, [name]);
        expect((wallet.asked, wallet.pairing.reads), (1, reads + 1));
        expect(container.read(deskSendingProvider), 0);
        expect(container.read(deskDeviceServiceProvider)!.book.announced, contains('paid $name'));
      });
    }

    test('after a node move the new session asks too', () async {
      service.useSecond = true;
      await w.useNode('https://other.example');
      await pays['split']!();
      expect(service.second.paid, ['split']);
      expect(service.second.asked, 1);
    });
  });
}
