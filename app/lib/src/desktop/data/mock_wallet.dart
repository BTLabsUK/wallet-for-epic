// SPDX-License-Identifier: Apache-2.0
/// Canned answers for the desktop design run: a funded mainnet wallet with a varied history,
/// contacts, nodes and relays. Delays are short but real, so busy states show. The password
/// is anything but "wrong"; "wrong" fails the unlock.
library;

import '../../mock_fixtures.dart';
import '../../settings_file/host_settings.dart' show hostSettings, shippedHostSettings;
import 'mock_hosts.dart';
import '../../cancel_final.dart' show CancelFinal, CancelResult;
import '../../core_rules.dart';
import 'desk_errors.dart' show deskErrorText;
import '../../l10n.dart' show nodeAnswerWord;
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;


import '../../address_format.dart' show shortAddress;
import '../../advanced.dart' show NetworkMode;
import '../../devices/device_model.dart' show DeviceBook, HoldState;
import '../../devices/device_service.dart' show DeviceHost, ForwardedNotice;
import '../../wallet_service.dart' show OutputCategory, WalletOutput, WalletOutputStatus, fakeAddressSignature;
import '../../message_checks.dart' show MessageChecks;
import '../../models.dart' show Approval, NodePostAnswer, NodePostResult, CancelOutcome, RecoverOutcome, ScanAction, ScanReport, WalletError, PostRefusal, TxDelivery, Epic1Via, RecoveryState, TxRecovery, KernelLocation, StoreMigrationProgress, DeviceEnding, FinishedPayment, QrSlateProgress, TxEntry, PairingCaps, PairingParty, PairingSlate, PairingState, SealMode, SlatePurpose, maxMinimumConfirmations, minMinimumConfirmations;
import '../../ui/network_mode_text.dart' show networkModeName;
import '../../network_gate.dart';
import '../../boosts.dart' show Boosts, MemoryBoosts;
import '../../epic1.dart';
import '../../signin/signin.dart';
import '../../epicbox_mux.dart' show EpicboxMux;
import '../../history/tx_rates.dart' show TxRates;
import '../../pairing_fake.dart';
import '../../relay_refusal.dart' show withRefusalWait;
import '../../known_relays.dart' show recipientRelay;
import '../../providers.dart' show defaultMinimumConfirmations;
import '../../seed_contacts.dart';
import '../../slate_files.dart' show FileWhat, fileFormatOf, isSealedText, replyFileName, sealedFileName, sendFileName;
import '../../pairing_text.dart' show pairingName;
import '../../finished_payment.dart' show readFinishedPayment;
import '../../wallet_service.dart' show FakeWalletService, FakeWalletSession, qrFragmentLen, qrSingleCodeMaxLen, WalletError, WalletErrorKind, WalletSession, onionAddressFormat;
import '../app/routes.dart' show deskNoLock;
import 'api.dart';
import 'backup_settings_desk.dart';
import 'features.dart';
import 'http_address.dart';
import 'invoices.dart';
import 'phrase_check.dart';
import 'models.dart';
import 'payments_out.dart';

export 'invoices.dart' show InvoiceError, InvoiceProblem;

part 'mock_invoices.dart';

/// The mock wallet's canned output [i] (1 to 24), for a linked device's hold on it.
String mockCommitment(int i) => '08${List.generate(64, (k) => '0123456789abcdef'[(i * 7 + (i ~/ 16) * (k + 1) + k * 13 + k * k) % 16]).join()}';

/// The mock wallet's payments key, which a [MockPhone] of the same wallet shares.
const String mockEpicboxKey = _epicboxKey;

const _epicboxKey = 'esWnT8kBf3yXqPZ2r9cLhVd7JmK4uA6gYsN1pQeRtC5vD8xHwF2b';

/// The prototype's pairings, by id: who is paired and how (the states of a pairing).
const mockAnnaPairing = 'p-anna';
const mockNorthwindPairing = 'p-northwind';
const mockCoffeePairing = 'p-coffee';
const mockTomPairing = 'p-tom';
const mockMartaPairing = 'p-marta';

DateTime _ago({int days = 0, int hours = 0, int minutes = 0}) =>
    DateTime(2026, 10, 21, 14, 30).subtract(Duration(days: days, hours: hours, minutes: minutes));

int _epic(num v) => (v * nanoPerEpic).round();

/// An operator icon as the status site serves it, by its hash (the tour and the tests hold
/// the 128 px PNGs in test/fixtures/icons/).
ServerIcon mockServerIcon(String hash) => ServerIcon(
  hash: hash,
  urls: {for (final px in const [128, 256]) px: Uri.parse(mockIconUrl(hash, px))},
);

/// What the mock shows for the first servers of the node list: health, latency, height, version
/// (the fourth does not answer).
const _mockNodeLook = [
  (ServiceHealth.ok, 18, mockTip, '4.1.1'),
  (ServiceHealth.ok, 132, mockTip, '4.1.1'),
  (ServiceHealth.slow, 940, 3764974, '4.1.1'),
  (ServiceHealth.down, null, null, '4.1.0'),
];

/// The same for the first servers of the Epicbox list.
const _mockBoxLook = [
  (ServiceHealth.ok, 96),
  (ServiceHealth.ok, 141),
  (ServiceHealth.slow, 1210),
];

/// The icon the status site serves for an operator, when it has one.
ServerIcon? _operatorIcon(String operator) {
  final o = operator.toLowerCase();
  if (o.contains('bt labs') || o == 'btlabs') return mockServerIcon('7f31acd64c95a28ca70a');
  if (o.contains('epic cash')) return mockServerIcon('41bec7e038f3b806b2db');
  if (o.contains('cypher')) return mockServerIcon('9a573fcde155e6753f68');
  return null;
}

/// A test double that delegates to a [MockDeskWallet] (a recorder): the tour's prepare steps
/// reach the mock behind it.
abstract interface class MockBacked {
  MockDeskWallet get mock;
}

/// The mock wallet behind [api], when there is one.
MockDeskWallet? mockBehind(DeskWalletApi api) => api is MockDeskWallet ? api : (api is MockBacked ? (api as MockBacked).mock : null);

class MockDeskWallet implements DeskWalletApi {
  MockDeskWallet({this.delay = const Duration(milliseconds: 350), this.seedInvoices = true, this.otherWalletRows = false});

  /// Whether the history lists a send from another wallet and a receive by one (the chain check:
  /// another wallet on this recovery phrase). The tour turns it on; most tests leave it off.
  final bool otherWalletRows;

  /// Whether the history lists the invoices prototype's rows. A new install, with Invoices off,
  /// has none, so the screenshot tours leave them out of the shots that run with it off.
  final bool seedInvoices;

  final Duration delay;
  final _rng = Random(7);

  Future<void> _wait([double factor = 1]) => Future<void>.delayed(delay * factor);

  DeskSettings _settings = const DeskSettings();
  String _node = hostSettings.nodeUse;
  String _epicbox = mockBox;
  bool _listening = true;

  /// The tour and the tests: the network blocks the relay in use.
  bool epicboxBlocked = false;
  bool _http = false;
  int _nextId = 40;

  final List<Contact> _contacts = [
    Contact(id: 'c1', name: 'Anna Kowalska', address: _annaAddr, http: 'https://pay.example.net:3415', favourite: true, lastUsed: _ago(days: 1), hasPicture: true),
    Contact(id: 'c2', name: 'Mining pool payouts', address: 'esZr8mQ2pVtW5kNcY7uLfB3hJd9gA4sXeR6oTnC1vK8xHwP2b@${mockBoxAt(2)}', note: 'Weekly payouts', lastUsed: _ago(days: 3)),
    Contact(id: 'c3', name: 'Exchange deposit', address: 'esQa1nB7cVxZ3mL9kJ5hG2fD8sA6pP4iU1yT7rE3wQ9eR5tY@$mockBox', lastUsed: _ago(days: 12)),
    Contact(id: 'c4', name: 'Tom', address: 'http://192.168.1.24:3415', epicbox: _tomAddr, note: 'Home server'),
    Contact(id: 'c5', name: 'Merchant: Coffee', address: _coffeeAddr),
    Contact(id: 'c6', name: 'Piotr Nowak', address: 'esPn4Wq8TzWmR8uPfVc2LdN6hJx4gA7sKeQ1oBnC5vD9rHtK2s@${mockBoxAt(2)}', tor: mockOnion('mbkzvq3uyx7nqk2ahtr4oewl6jx5fdcpsy3givn2rw7bmkhq5ufk7uyd'), note: 'Design work'),
    Contact(id: 'c7', name: 'Ola Wiśniewska', note: 'Stock wallet', address: _olaAddr),
    Contact(id: 'c8', name: 'Northwind Exchange', address: _northwindAddr),
    Contact(id: 'c9', name: 'Marta W.', address: 'esQka2Wq8TzWmR8uPfVc2LdN6hJx4gA7sKeQ1oBnC5vD9rHtF3x@$mockBox'),
    // Seeded into every new wallet.
    if (btLabsContact case final b?) Contact(id: 'btlabs', name: b.name, epicbox: b.address, epic1: b.epic1Link, note: b.note),
  ];

  late final List<Tx> _txs = [
    if (otherWalletRows) ...[
      Tx(id: 107, slateId: '', direction: TxDirection.sent, state: TxState.confirmed, method: TxMethod.epicbox, amount: _epic(35.4), fee: 0, created: _ago(hours: 20), confirmations: 14, height: 3767681, otherWallet: true, confirmedAt: _ago(hours: 20)),
      Tx(id: 108, slateId: '', direction: TxDirection.received, state: TxState.confirmed, method: TxMethod.epicbox, amount: _epic(6.2), fee: 0, created: _ago(days: 2, hours: 3), confirmations: 410, height: 3767141, otherWallet: true, confirmedAt: _ago(days: 2, hours: 3)),
      // A spend the linked device said is none of its own: a third install made it.
      Tx(id: 109, slateId: '', direction: TxDirection.sent, state: TxState.confirmed, method: TxMethod.epicbox, amount: _epic(2.5), fee: 0, created: _ago(days: 3), confirmations: 900, height: 3766600, otherWallet: true, thirdInstall: true, confirmedAt: _ago(days: 3)),
      // Another device's spend with its leftover folded in (foldOtherWalletChange): the amount is
      // what left, fee included; More details shows the coins used and what came back.
      Tx(id: 110, slateId: '', direction: TxDirection.sent, state: TxState.confirmed, method: TxMethod.epicbox, amount: _epic(1000.008), credited: _epic(29345.53), fee: 0, created: _ago(hours: 5), confirmations: 300, height: 3764676, otherWallet: true, confirmedAt: _ago(hours: 5)),
    ],
    Tx(id: 39, slateId: 'b7e2c1d4-8f3a-4e21-9c7b-5a1d2e3f4a5b', direction: TxDirection.received, state: TxState.confirming, method: TxMethod.epicbox, amount: _epic(25), fee: 0, created: _ago(minutes: 18), confirmations: _lunchConfirmations, counterparty: _contacts[0].address, contactName: 'Anna Kowalska', message: 'Lunch, thanks', height: 3764971, sealed: _previewEpic1),
    Tx(id: 38, slateId: 'a1f9e8d7-6c5b-4a39-8271-605f4e3d2c1b', direction: TxDirection.sent, state: TxState.waitingRecipient, method: TxMethod.file, amount: _epic(12.5), fee: _epic(0.007), cancellable: true, created: _ago(hours: 3), counterparty: '26-11-30-a1f9e8d7-payment.tx'),
    Tx(id: 37, slateId: 'c3d4e5f6-0718-4293-a4b5-c6d7e8f90a1b', direction: TxDirection.sent, state: TxState.waitingRecipient, method: TxMethod.epicbox, amount: _epic(3.2), fee: _epic(0.006), cancellable: true, created: _ago(hours: 5), counterparty: _contacts[4].address, contactName: 'Merchant: Coffee'),
    Tx(id: 36, slateId: 'd4e5f607-1829-43a4-b5c6-d7e8f90a1b2c', direction: TxDirection.received, state: TxState.confirmed, method: TxMethod.epicbox, amount: _epic(148.73215), fee: 0, created: _ago(days: 1, hours: 2), confirmations: 1440, counterparty: _contacts[1].address, contactName: 'Mining pool payouts', height: 3763581, kernel: '09a1c3e5f7b9d1f3a5c7e9b1d3f5a7c9e1b3d5f7a9c1e3b5d7f9a1c3e5b7d9f1a3', outputCommits: const ['08c7e1a4b2d9f3e6a0c5b8d1f4e7a2c9b6d3f0e8a5c1b7d4f2e9a6c3b0d8f5e1a7'], hasProof: true, proofSender: 'esMockSender1KeyForTestProofOnly0123456789abcdefghijklmn', proofSignature: '304402200011c2d3e4f5061728394a5b6c7d8e9f00112233445566778899aabbccddeeff0011'),
    Tx(id: 35, slateId: 'e5f60718-2a3b-44c5-d6e7-f8091a2b3c4d', direction: TxDirection.sent, state: TxState.confirmed, method: TxMethod.http, amount: _epic(40), fee: _epic(0.008), created: _ago(days: 2, hours: 6), confirmations: 2810, counterparty: 'http://192.168.1.24:3415', contactName: 'Tom', height: 3762161, kernel: '08b2d4f6a8c0e2b4d6f8a0c2e4b6d8f0a2c4e6b8d0f2a4c6e8b0d2f4a6c8e0b2d4', hasProof: true, proofSender: 'esMockSender2KeyForTestProofOnly0123456789abcdefghijklmn', proofSignature: '304402200021c2d3e4f5061728394a5b6c7d8e9f00112233445566778899aabbccddeeff0011', label: 'Rent, October', manualFields: {ManualField.label}, manualEditedAt: _ago(days: 2)),
    Tx(id: 34, slateId: 'f6071829-3b4c-45d6-e7f8-091a2b3c4d5e', direction: TxDirection.sent, state: TxState.cancelled, method: TxMethod.epicbox, amount: _epic(5), fee: _epic(0.006), created: _ago(days: 3), counterparty: _contacts[2].address, contactName: 'Exchange deposit'),
    Tx(id: 101, slateId: '', direction: TxDirection.received, state: TxState.confirmed, method: TxMethod.epicbox, amount: _epic(2), fee: 0, created: _ago(days: 4), confirmations: 620, height: 3764355, coinbase: true, lockHeight: 3765795, confirmedAt: _ago(days: 4)),
    Tx(id: 102, slateId: '', direction: TxDirection.received, state: TxState.confirmed, method: TxMethod.epicbox, amount: _epic(7.5), fee: 0, created: _ago(days: 4, hours: 6), confirmations: 900, height: 3764061, foundByScan: true, foundDuring: FoundDuring.restore, confirmedAt: _ago(days: 4, hours: 6)),
    Tx(id: 33, slateId: '0718293a-4c5d-46e7-f809-1a2b3c4d5e6f', direction: TxDirection.received, state: TxState.confirmed, method: TxMethod.tor, amount: _epic(0.5), fee: 0, created: _ago(days: 5), confirmations: 5700, counterparty: 'http://${mockOnion('3fz7k2mq9xr4tbv6')}', height: 3759261, kernel: '07c3e5a7b9d1f3e5a7c9b1d3f5e7a9c1b3d5e7f9a1c3b5d7e9f1a3c5b7d9e1f3a5'),
    Tx(id: 103, slateId: '', direction: TxDirection.received, state: TxState.confirmed, method: TxMethod.epicbox, amount: _epic(4.25), fee: 0, created: _ago(days: 6), confirmations: 8600, height: 3756361, foundByScan: true, foundDuring: FoundDuring.rescan, confirmedAt: _ago(days: 6), counterparty: _contacts[1].address, transport: 'epicbox', note: 'Weekly payout from the pool.', label: 'Pool payout, March', manualFields: {ManualField.label, ManualField.counterparty, ManualField.transport, ManualField.note}, manualEditedAt: _ago(days: 1)),
    Tx(id: 104, slateId: '', direction: TxDirection.received, state: TxState.confirmed, method: TxMethod.epicbox, amount: _epic(1.1), fee: 0, created: _ago(days: 7), confirmations: 10000, height: 3754961, foundByScan: true, foundDuring: FoundDuring.rescan, datedByBlock: false),
    Tx(id: 105, slateId: '', direction: TxDirection.received, state: TxState.confirmed, method: TxMethod.epicbox, amount: _epic(0.8), fee: 0, created: _ago(days: 8), confirmations: 11400, height: 3753561, foundByScan: true, confirmedAt: _ago(days: 8)),
    Tx(id: 32, slateId: '18293a4b-5d6e-47f8-091a-2b3c4d5e6f70', direction: TxDirection.received, state: TxState.confirmed, method: TxMethod.file, amount: _epic(1000), fee: 0, created: _ago(days: 9), confirmations: 11500, counterparty: 'receive_1000.slate.json', height: 3753461, kernel: '06d4f6b8a0c2e4f6b8d0a2c4e6f8b0d2a4c6e8f0b2d4a6c8e0f2b4d6a8c0e2f4b6'),
    Tx(id: 31, slateId: '293a4b5c-6e7f-4809-1a2b-3c4d5e6f7081', direction: TxDirection.sent, state: TxState.confirmed, method: TxMethod.epicbox, amount: _epic(250), fee: _epic(0.012), created: _ago(days: 14), confirmations: 18700, counterparty: _contacts[2].address, contactName: 'Exchange deposit', height: 3746261, hasProof: true, proofSender: 'esMockSender3KeyForTestProofOnly0123456789abcdefghijklmn', proofSignature: '304402200031c2d3e4f5061728394a5b6c7d8e9f00112233445566778899aabbccddeeff0011', kernel: '05e5a7c9b1d3f5a7e9c1b3d5f7a9e1c3b5d7f9a1e3c5b7d9f1a3e5c7b9d1f3a5e7', label: 'Exchange top-up', manualFields: {ManualField.label}, manualEditedAt: _ago(days: 9)),
    Tx(id: 30, slateId: '3a4b5c6d-7f80-491a-2b3c-4d5e6f708192', direction: TxDirection.received, state: TxState.confirmed, method: TxMethod.epicbox, amount: _epic(132.1), fee: 0, created: _ago(days: 21), confirmations: 28800, counterparty: _contacts[1].address, contactName: 'Mining pool payouts', height: 3736161, kernel: '04f6b8d0a2c4e6f8b0d2a4c6e8f0b2d4a6c8e0f2b4d6a8c0e2f4b6d8a0c2e4f6b8'),
    Tx(id: -106, slateId: '', direction: TxDirection.received, state: TxState.confirmed, method: TxMethod.epicbox, amount: _epic(12.5), fee: 0, created: _ago(days: 22), fromBackup: true),
    for (var i = 0; i < 18; i++)
      Tx(
        id: 29 - i,
        slateId: '4b5c6d7e-80${(10 + i).toString()}-4a2b-3c4d-5e6f708192a3',
        direction: i.isEven ? TxDirection.received : TxDirection.sent,
        state: TxState.confirmed,
        method: i % 3 == 0 ? TxMethod.file : TxMethod.epicbox,
        amount: _epic(10 + i * 7.25),
        fee: i.isEven ? 0 : _epic(0.006),
        created: _ago(days: 25 + i * 4),
        confirmations: 30000 + i * 5760,
        counterparty: i.isEven ? _contacts[1].address : _contacts[0].address,
        contactName: i.isEven ? 'Mining pool payouts' : 'Anna Kowalska',
        height: 3730561 - i * 5760,
      ),
  ];

  // The list in the settings' order, each with the health the mock shows; the icons follow the operator.
  final List<NodeServer> _nodes = [
    for (var i = 0; i < _mockNodeLook.length; i++)
      NodeServer(
        url: mockNodeAt(i),
        label: mockNodeOp(i),
        operator: mockNodeOp(i),
        health: _mockNodeLook[i].$1,
        latencyMs: _mockNodeLook[i].$2,
        height: _mockNodeLook[i].$3,
        version: _mockNodeLook[i].$4,
        icon: _operatorIcon(mockNodeOp(i)),
        listedAs: mockNodeOp(i),
      ),
    NodeServer(url: 'http://192.168.1.24:3413', label: 'Home node', health: ServiceHealth.ok, latencyMs: 6, height: mockTip, version: mockNodeVersion, own: true),
  ];

  // As the status site lists them: the icons and operator names it serves.
  final List<EpicboxServer> _epicboxes = [
    for (var i = 0; i < _mockBoxLook.length; i++)
      EpicboxServer(
        domain: mockBoxAt(i),
        operator: mockBoxOp(i),
        health: _mockBoxLook[i].$1,
        latencyMs: _mockBoxLook[i].$2,
        icon: _operatorIcon(mockBoxOp(i)),
        listedAs: mockBoxOp(i),
      ),
  ];

  final List<WalletEntry> _wallets = [
    WalletEntry(id: 'legacy-mainnet', name: 'Main wallet', folder: '~/.epic_cash_desktop/wallet', network: 'mainnet', lastOpened: _ago(minutes: 20)),
    WalletEntry(id: '5a1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f', name: 'Savings', folder: '~/.epic_cash_desktop/wallets/5a1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f', network: 'mainnet', lastOpened: _ago(days: 3)),
    WalletEntry(id: '0a1b2c3d4e5f60718293a4b5c6d7e8f9', name: 'Test', folder: '~/.epic_cash_desktop/dev/floonet/wallets/0a1b2c3d4e5f60718293a4b5c6d7e8f9', network: 'floonet', lastOpened: _ago(days: 60)),
  ];
  String _current = 'legacy-mainnet';

  /// The first wallet's phrase in the mock (the BIP-39 vector of 23 "zoo" and "vote"):
  /// restoring it shows "This wallet is already here".
  static const String samePhrase =
      'zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo vote';

  /// Phrase fingerprint → wallet id, for the wallets this session made and [samePhrase].
  final Map<String, String> _phrases = {phraseFingerprint(samePhrase): 'legacy-mainnet'};

  WalletEntry _with(WalletEntry w, {String? name}) =>
      WalletEntry(id: w.id, name: name ?? w.name, folder: w.folder, network: w.network, current: w.id == _current, lastOpened: w.lastOpened, missing: w.missing);

  @override
  Future<List<WalletEntry>> wallets() async {
    await _wait(0.5);
    return [for (final w in _wallets) _with(w)];
  }

  final Set<String> _setupPending = {};

  @override
  Future<bool> setupPending(String id) async => _setupPending.contains(id);

  @override
  Future<void> setSetupPending(String id, bool pending) async => pending ? _setupPending.add(id) : _setupPending.remove(id);

  final Set<String> _setupRestored = {};

  @override
  Future<bool> setupRestored(String id) async => _setupRestored.contains(id);

  @override
  Future<void> setSetupRestored(String id) async => _setupRestored.add(id);

  @override
  Future<void> selectWallet(String id) async => _current = id;

  @override
  Future<void> renameWallet(String id, String label) async {
    await _wait(0.5);
    final i = _wallets.indexWhere((w) => w.id == id);
    if (i >= 0) _wallets[i] = _with(_wallets[i], name: label.trim());
  }

  @override
  Future<bool?> phraseIsOf(String id, List<String> phrase) async => phrase.firstOrNull != 'legal';

  /// The mock knows no phrase: one starting with "legal" is another wallet's.
  @override
  Future<void> dismissHistoryImportOffer() async {}

  @override
  Future<void> resetPassword(String id, {required List<String> phrase, required String newPassword}) async {
    await _wait(3);
    if (phrase.firstOrNull == 'legal') throw const DeskError('This phrase belongs to another wallet. Nothing was changed.', wrongPhrase: true);
    _remembered.remove(id);
    _current = id;
  }

  @override
  Future<void> removeWallet(String id, WalletRemoval mode, {String? password}) async {
    await _wait(2);
    if (password == 'wrong') throw const DeskError('Wrong password', wrongPassword: true);
    _wallets.removeWhere((w) => w.id == id);
    _remembered.remove(id);
    if (_current == id && _wallets.isNotEmpty) _current = _wallets.first.id;
  }

  @override
  Future<List<WalletEntry>> findRemoved() async => const [];

  @override
  Future<void> addBack(String id) async {}

  // Import: three old wallets (four in a development build); the epic program's is in use until checked again. An old
  // password starting with "wrong" is wrong.
  static final List<OldWallet> _oldWallets = [
    OldWallet(id: 'sav', name: 'Savings', folder: '~/.epic/main/Savings', group: OldWalletGroup.gui, lastUsed: _ago(days: 39), sizeBytes: 38 << 20),
    OldWallet(id: 'eve', name: 'Everyday', folder: '~/.epic/Everyday/main', group: OldWalletGroup.gui, lastUsed: _ago(days: 19), sizeBytes: 112 << 20),
    // A test network's old wallet shows in development builds only.
    if (DeskFeatures.testNetworks) OldWallet(
      id: 'tst',
      name: 'Testing',
      folder: '~/.epic/floo',
      group: OldWalletGroup.gui,
      network: 'floonet',
      lastUsed: _ago(days: 21),
      sizeBytes: 3 << 20,
      blocked: 'Test network wallet. It can\'t be imported.',
    ),
    OldWallet(id: 'cli', name: 'Wallet (epic program)', folder: '~/.epic/main', group: OldWalletGroup.cli, lastUsed: _ago(days: 54), sizeBytes: 21 << 20, sameAs: 'Same wallet as Everyday'),
  ];
  final Set<String> _checked = {};
  final List<String> _imported = [];

  @override
  Future<List<OldWallet>> findOldWallets() async {
    await _wait(3);
    _imported.clear();
    return _oldWallets;
  }

  @override
  Future<FolderFind?> pickFolder() async {
    await _wait();
    return FolderFind(
      folder: '~/Documents/old-wallet-backup',
      wallets: [OldWallet(id: 'bak', name: 'Backup 2024', folder: '~/Documents/old-wallet-backup', group: OldWalletGroup.picked, lastUsed: _ago(days: 232), sizeBytes: 19 << 20)],
    );
  }

  @override
  Future<OldWalletUse> checkOldWallet(String id) async {
    await _wait(2);
    return id == 'cli' && _checked.add(id) ? OldWalletUse.inUse : OldWalletUse.free;
  }

  @override
  Future<ImportedWallet> importOldWallet(String id, {required String oldPassword, String? newPassword}) async {
    await _wait(3);
    if (oldPassword.startsWith('wrong')) throw const DeskError('Wrong old password', wrongPassword: true);
    if ((newPassword ?? oldPassword).length < minPasswordLength) {
      throw const DeskError('The old password is short. Choose a new one of at least $minPasswordLength characters.', newPasswordNeeded: true);
    }
    final name = _oldWallets.where((w) => w.id == id).firstOrNull?.name ?? 'Backup 2024';
    final entry = WalletEntry(id: 'imp-$id', name: name, folder: '~/.epic_cash_desktop/wallets/imp-$id', network: 'mainnet');
    final others = _wallets.isNotEmpty;
    _wallets.add(entry);
    _current = entry.id;
    _imported.add(entry.id);
    return ImportedWallet(
      id: entry.id,
      name: name,
      proof: const [ImportProof('Seed read'), ImportProof('Wallet created'), ImportProof('Old folder unchanged')],
      // Savings used another Epicbox server in the older app.
      oldRelay: id == 'sav' ? 'epicbox.example.org' : null, // l10n-ok: a host
      appRelay: _epicbox,
      asksRelay: id == 'sav' && others,
      newPassword: newPassword != null,
    );
  }

  /// Tests: the [keepOldRelay] calls, as `id:keep`.
  final List<String> relayChoices = [];

  @override
  Future<void> keepOldRelay(String id, {required bool keep}) async => relayChoices.add('$id:$keep');

  @override
  Future<void> cancelImport() async {
    await _wait();
    _wallets.removeWhere((w) => _imported.contains(w.id));
    _imported.clear();
  }

  /// Wallets remembered on this computer, and the wrong passwords counted against them.
  final Set<String> _remembered = {};
  int _fails = 0;
  String get _selected => _current;

  /// Tests: the OS store refuses to keep a password ([notRemembered]).
  bool storeRefuses = false;

  @override
  bool notRemembered = false;

  @override
  bool openedRemembered = false;

  /// What the status popover shows of the message checks; a tour or test sets it.
  @override
  MessageChecks? messageChecks;

  /// Copy-step events each unlock emits on [storeMigration] before it opens, as the first
  /// unlock after the update does; empty: nothing to copy.
  List<StoreMigrationProgress> migrationSteps = const [];

  /// When set, an unlock that emits [migrationSteps] waits for it after the first one.
  Completer<void>? migrationGate;

  /// The session runs on the unencrypted records ([ServiceStatus.recordsPlain]).
  bool recordsPlain = false;

  /// The shared address book is closed to this wallet ([ServiceStatus.contactsClosed]).
  bool contactsClosed = false;

  /// When set, unlocks refuse with the store's wrong-key error.
  bool wrongKey = false;

  /// When set, the wallet's database is damaged and the core set it aside as this file: the
  /// first unlock refuses with [WalletErrorKind.damagedDatabase], every one after with
  /// [WalletErrorKind.damagedKept], until [startOver].
  String? damagedDatabase;
  bool _damageFound = false;

  /// How often [startOver] or [startOverRemembered] opened the wallet.
  int startedOver = 0;

  final StreamController<StoreMigrationProgress> _migration = StreamController<StoreMigrationProgress>.broadcast();

  @override
  Stream<StoreMigrationProgress> get storeMigration => _migration.stream;

  Future<void> _copyStore() async {
    if (wrongKey) throw const WalletError(kind: WalletErrorKind.wrongKey, message: 'the store key check does not match');
    if (damagedDatabase case final file?) {
      final kind = _damageFound ? WalletErrorKind.damagedKept : WalletErrorKind.damagedDatabase;
      _damageFound = true;
      throw WalletError(kind: kind, message: 'the wallet database is damaged', setAside: file);
    }
    for (final (i, step) in migrationSteps.indexed) {
      _migration.add(step);
      if (i == 0) await migrationGate?.future;
    }
  }

  @override
  Future<bool> unlock(String password, {bool remember = false}) async {
    await _wait(2);
    final ok = password.isNotEmpty && password != 'wrong';
    if (ok) await _copyStore();
    if (!ok && ++_fails >= 5) _remembered.remove(_selected);
    notRemembered = false;
    if (ok) {
      _fails = 0;
      openedRemembered = false;
      notRemembered = remember && storeRefuses;
      remember && !storeRefuses ? _remembered.add(_selected) : _remembered.remove(_selected);
    }
    return ok;
  }

  @override
  Future<bool> unlockRemembered() async {
    if (!_remembered.contains(_selected)) return false;
    await _wait(2);
    await _copyStore();
    openedRemembered = true;
    return true;
  }

  @override
  Future<bool> startOver(String password, {bool remember = false}) async {
    if (password.isEmpty || password == 'wrong') return unlock(password, remember: remember);
    _startOver();
    return unlock(password, remember: remember);
  }

  @override
  Future<bool> startOverRemembered() async {
    if (_remembered.contains(_selected)) _startOver();
    return unlockRemembered();
  }

  void _startOver() {
    if (damagedDatabase == null) return;
    damagedDatabase = null;
    _damageFound = false;
    startedOver++;
  }

  @override
  Future<bool> checkPassword(String password) async {
    await _wait(1);
    return password.isNotEmpty && password != 'wrong';
  }

  @override
  Future<bool> joinContactsBook(String walletId, String password) async {
    await _wait(1);
    if (password.isEmpty || password == 'wrong') return false;
    contactsClosed = false;
    _changes.add(null);
    return true;
  }

  @override
  Future<bool> isRemembered(String id) async => _remembered.contains(id.isEmpty ? _current : id);

  @override
  Future<void> forgetRemembered(String id) async => _remembered.remove(id.isEmpty ? _current : id);

  @override
  Future<void> lock() async {
    // A send or split under way finishes first, as in the real wallet.
    while (_busy > 0) {
      await (_idle ??= Completer<void>()).future;
    }
    await _wait(0.5);
  }

  int _busy = 0;
  Completer<void>? _idle;

  @override
  bool get busy => _busy > 0;

  Future<T> _running<T>(Future<T> Function() call) async {
    _busy++;
    try {
      return await call();
    } finally {
      if (--_busy == 0) {
        _idle?.complete();
        _idle = null;
      }
    }
  }

  /// As `LepicDeskWallet._paying`.
  Future<T> _paying<T>(Future<T> Function() call, {bool cancels = false, bool Function(T result)? failed}) =>
      payingOut.during(() => _running(call), cancels: cancels, failed: failed);

  static const _demoWords = [
    'demo', 'only', 'not', 'real', 'fake', 'words', 'demo', 'only', 'not', 'real', 'fake', 'words',
    'demo', 'only', 'not', 'real', 'fake', 'words', 'demo', 'only', 'not', 'real', 'fake', 'words',
  ];

  static const _words = [
    'orbit', 'hazard', 'velvet', 'cabin', 'sudden', 'meadow', 'brick', 'gesture', 'lunar', 'invest', 'pledge', 'saddle',
    'timber', 'crisp', 'wonder', 'echo', 'faculty', 'notable', 'ripple', 'garlic', 'stamp', 'dwarf', 'enjoy', 'harbor',
  ];

  @override
  Future<List<String>> newPhrase({int words = 24}) async {
    await _wait();
    return _words.take(words).toList();
  }

  @override
  Future<List<String>> createWallet({String name = '', required String password}) async {
    await _wait(3);
    _addWallet(name);
    return _words;
  }

  @override
  Future<WalletEntry?> walletWithPhrase(List<String> words) async {
    // Instant, as the list lookup is.
    if (!checkPhrase(words)) return null;
    final id = _phrases[phraseFingerprint(words.join(' '))];
    final w = _wallets.where((w) => w.id == id).firstOrNull;
    return w == null ? null : _with(w);
  }

  @override
  bool checkPhrase(List<String> words) => bip39PhraseValid(words);

  @override
  Future<void> restoreWallet({String name = '', required String password, required List<String> phrase, BigInt? startHeight, String? epicbox}) async {
    restoreStartHeight = startHeight;
    restoreEpicbox = epicbox;
    final same = await walletWithPhrase(phrase);
    if (same != null) throw DeskError('This wallet is already here: ${same.name}', sameWallet: same);
    await _wait(3);
    _phrases[phraseFingerprint(phrase.join(' '))] = _addWallet(name);
  }

  /// The start height the last restore asked for (null: the whole chain).
  BigInt? restoreStartHeight;

  /// The Epicbox server the last restore moves to (null: the one in use stays).
  String? restoreEpicbox;

  /// The new wallet is listed as "Wallet", else the lowest free "Wallet N" from 2 (or [name]),
  /// and is the selected one. Returns its id.
  String _addWallet(String name) {
    var n = 2;
    while (_wallets.any((w) => w.name == 'Wallet $n')) {
      n++;
    }
    final label = name.trim().isNotEmpty
        ? name.trim()
        : (_wallets.any((w) => w.name == 'Wallet') ? 'Wallet $n' : 'Wallet');
    final id = 'new-${_wallets.length}-${DateTime.now().microsecondsSinceEpoch}';
    _wallets.add(WalletEntry(id: id, name: label, folder: '~/.epic_cash_desktop/wallets/$id', network: 'mainnet'));
    _current = id;
    return id;
  }

  @override
  Future<WalletAccount> account() async =>
      WalletAccount(id: 'legacy-mainnet', name: _wallets.where((w) => w.id == 'legacy-mainnet').firstOrNull?.name ?? 'Main wallet', network: 'mainnet', folder: '~/.epic_cash_desktop/wallet', created: DateTime(2024, 3, 14));

  @override
  Future<Balance> balance() async {
    await _wait(0.3);
    final p = proto;
    final held = _heldValue();
    final lunch = _lunchCounted ? _epic(25) : 0;
    return Balance(
      spendable: _epic(1156.73215) + lunch + p.spendDelta - held,
      awaitingConfirmation: _epic(25) - lunch + p.confirmingDelta,
      locked: _epic(15.713) + p.lockDelta + held,
      awaitingFinalization: _epic(12.5),
      immature: _epic(2),
      minConfirmations: _minConf,
      held: held,
    );
  }

  @override
  Future<List<Tx>> transactions() async {
    await _wait(0.5);
    proto;
    final rows = [for (final t in seedInvoices ? _txs : _txs.where((t) => t.flow != TxFlow.invoice)) t.withConfirmationsNeeded(_minConf), ..._deviceTxs()];
    return List.unmodifiable(rows..sort((a, b) => b.created.compareTo(a.created)));
  }

  @override
  Future<List<Output>> outputs() async {
    await _wait(0.5);
    final held = _heldBy();
    if (held.isEmpty) return _counted;
    return [
      for (final o in _counted)
        if (o.spendable && held.containsKey(o.commitment))
          Output(commitment: o.commitment, value: o.value, status: OutputStatus.locked, height: o.height, confirmations: o.confirmations, heldBy: held[o.commitment])
        else
          o,
    ];
  }

  // Linked devices: the book the screens keep, read here as the real adapter reads it.
  DeviceBook? Function()? _deviceBook;

  @override
  DeviceHost? deviceHost({required bool Function() online}) => _MockDeviceHost(pairing, online, walletOutputs);

  @override
  WalletSession? Function()? listingSession() => null;

  /// The canned outputs as the core lists them, for linked devices.
  Future<List<WalletOutput>> walletOutputs() async => [
    for (final o in _outputs)
      if (o.status == OutputStatus.unspent || o.status == OutputStatus.locked || o.status == OutputStatus.spent)
        WalletOutput(
          commitment: o.commitment,
          value: BigInt.from(o.value),
          status: switch (o.status) {
            OutputStatus.locked => WalletOutputStatus.locked,
            OutputStatus.spent => WalletOutputStatus.spent,
            _ => WalletOutputStatus.unspent,
          },
          category: o.status == OutputStatus.unspent ? OutputCategory.spendable : null,
          isCoinbase: false,
          height: BigInt.from(o.height ?? 0),
          lockHeight: BigInt.zero,
          confirmations: BigInt.from(o.confirmations),
          txId: o.txId,
        ),
  ];

  @override
  void useDevices(DeviceBook? Function()? book) => _deviceBook = book;

  @override
  set noticeForwarder(NoticeForwarder? forward) {}

  Future<void> Function()? _beforeSpend;

  @override
  set beforeSpend(Future<void> Function()? ask) => _beforeSpend = ask;

  @override
  Future<void> applyForwarded(ForwardedNotice notice) async {}

  Map<String, String> _heldBy() {
    final book = _deviceBook?.call();
    if (book == null) return const {};
    return {
      for (final h in book.holds)
        if (h.state.holds)
          for (final c in h.commitments) c: book.device(h.deviceId)?.name ?? h.deviceName ?? '',
    };
  }

  int _heldValue() {
    final held = _heldBy();
    return _outputs.where((o) => o.spendable && held.containsKey(o.commitment)).fold(0, (sum, o) => sum + o.value);
  }

  /// The other devices' payments as history rows (pending, or spent and in a block).
  List<Tx> _deviceTxs() {
    final book = _deviceBook?.call();
    if (book == null) return const [];
    return [
      for (final (i, h) in book.holds.where((h) => h.state.holds || h.state == HoldState.spent || h.state.freed).indexed)
        Tx(
          id: -100 - i,
          slateId: h.slateId,
          direction: TxDirection.sent,
          state: h.state == HoldState.spent
              ? TxState.confirmed
              : h.state.freed
              ? TxState.cancelled
              : (h.state == HoldState.posted ? TxState.posted : TxState.waitingRecipient),
          method: TxMethod.epicbox,
          amount: h.amount.toInt(),
          fee: h.fee?.toInt() ?? 0,
          created: h.createdAt ?? h.lockedAt,
          counterparty: h.counterparty,
          message: h.message,
          deviceName: book.device(h.deviceId)?.name ?? h.deviceName,
          deviceEnding: h.ending,
          deviceWhy: h.ending == DeviceEnding.failed ? h.why : null,
          key: 'd:${h.deviceId}:${h.slateId}',
        ),
    ];
  }

  /// [_outputs] counted with the wallet's minimum confirmations.
  List<Output> get _counted => [for (final o in _outputs) o.withConfirmationsNeeded(_minConf)];

  late List<Output> _outputs = _cannedOutputs();

  List<Output> _cannedOutputs() {
    final cmt = mockCommitment;
    return [
      Output(commitment: cmt(1), value: _epic(25), status: OutputStatus.confirming, height: 3764971, confirmations: _lunchConfirmations),
      Output(commitment: cmt(2), value: _epic(12.5), status: OutputStatus.unconfirmed, awaitingFinalization: true),
      Output(commitment: cmt(3), value: _epic(15.713), status: OutputStatus.locked, height: 3762161, confirmations: 2810),
      Output(commitment: cmt(4), value: _epic(2), status: OutputStatus.immature, height: 3764355, confirmations: 620, lockHeight: 3765795),
      Output(commitment: cmt(5), value: _epic(148.73215), status: OutputStatus.unspent, height: 3763581, confirmations: 1394),
      Output(commitment: cmt(6), value: _epic(7.5), status: OutputStatus.unspent, height: 3764061, confirmations: 914),
      Output(commitment: cmt(7), value: _epic(0.5), status: OutputStatus.unspent, height: 3759261, confirmations: 5714),
      Output(commitment: cmt(8), value: _epic(1000), status: OutputStatus.unspent, height: 3753461, confirmations: 11514),
      Output(commitment: cmt(9), value: _epic(40.008), status: OutputStatus.spent, height: 3750661, confirmations: 14314),
    ];
  }

  /// Epic's fee: 0.001 EPIC × (4 × outputs + inputs − 1).
  static int _fee(int inputs, int outputs) => _epic(0.001) * max(1, 4 * outputs + inputs - 1);

  List<Output> get _spendable => _counted.where((o) => o.spendable).toList()..sort((a, b) => a.value.compareTo(b.value));

  @override
  Future<SendEstimate> estimateSend(int amount, {SendOptions? options}) async {
    await _wait(0.4);
    final o = options ?? const SendOptions();
    final n = o.changeOutputs;
    if (n < 1 || n > 10) throw const DeskError('Not accepted: change outputs 1 to 10');
    var sum = 0;
    var count = 0;
    for (final out in _spendable) {
      if (o.strategy == SelectionStrategy.smallest && sum >= amount + _fee(count, 1 + n)) break;
      sum += out.value;
      count++;
    }
    // Inputs that cover amount and fee exactly make no change output.
    final exact = _fee(count, 1);
    if (sum == amount + exact) return SendEstimate(amount: amount, fee: exact, inputCount: count, locked: sum);
    final fee = _fee(count, 1 + n);
    if (sum < amount + fee) throw const DeskError('Not enough funds', notEnoughFunds: true);
    final change = sum - amount - fee;
    if (change > 0 && change < n) throw const DeskError('This send cannot be built from the coins available.', unbuildable: true);
    return SendEstimate(amount: amount, fee: fee, inputCount: count, change: change, locked: sum, changeOutputs: change == 0 ? 0 : n);
  }

  @override
  Future<OutputPrefs> outputPrefs() async => _prefs;

  OutputPrefs _prefs = const OutputPrefs();

  @override
  Future<void> saveOutputPrefs(OutputPrefs prefs) async => _prefs = prefs;

  /// The wallet's minimum confirmations ([setMinimumConfirmations]).
  int _minConf = defaultMinimumConfirmations;

  /// Tests: [setMinimumConfirmations] fails, as a core error would.
  bool refuseMinConfirmations = false;

  /// The 25 EPIC lunch payment (transaction 39, the first output): in a block, a few
  /// confirmations in, so a count at or below this makes it spendable.
  static const _lunchConfirmations = 4;
  bool get _lunchCounted => _lunchConfirmations >= _minConf;

  @override
  Future<int> minimumConfirmations() async => _minConf;

  @override
  Future<void> setMinimumConfirmations(int count) async {
    await _wait(0.2);
    if (refuseMinConfirmations) throw DeskError('Could not save the setting');
    if (count < minMinimumConfirmations || count > maxMinimumConfirmations) throw DeskError('Minimum confirmations must be $minMinimumConfirmations–$maxMinimumConfirmations');
    _minConf = count;
    _changes.add(null);
  }

  /// Throws what LepicDeskWallet makes of a core rule's refusal ([check], core_rules.dart).
  static void _rule(void Function() check, DeskError Function(WalletError e) refused) {
    try {
      check();
    } on WalletError catch (e) {
      throw refused(e);
    }
  }

  @override
  Future<void> repostTx(int id) => _paying(() async {
    await _wait();
    final t = _txs.where((t) => t.id == id).firstOrNull;
    // As LepicDeskWallet: a payment it does not have, the core's refusal, or the node's answer.
    _rule(() => checkKnownTx(known: t != null, id: id), (_) => DeskError.l10n((l) => l.deskErrTxNotFound));
    _rule(() => checkPostable(postable: t!.state == TxState.posted), (e) => DeskError.l10n((l) => deskErrorText(e, l)));
    final answer = repostAnswer;
    if (answer == null || answer == NodePostAnswer.accepted) return;
    repostAnswer = null;
    final post = (
      attempts: (t!.nodePost?.attempts ?? 0) + 1,
      last: switch (answer) {
        NodePostAnswer.unreachable => NodePostResult.unreachable,
        NodePostAnswer.dropped => NodePostResult.dropped,
        _ => NodePostResult.refused,
      },
      answer: answer,
      reason: null,
      lastAtUnix: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      accepted: t.nodePost?.accepted ?? false,
    );
    throw DeskError.l10n((l) => l.deskErrNodeAnswered(nodeAnswerWord(l, post)), nodeUnreachable: answer == NodePostAnswer.unreachable);
  });

  /// When set, the next Post again is refused with this answer of the node.
  NodePostAnswer? repostAnswer;

  @override
  Future<bool> resendTx(int id) => _paying(() async {
    await _wait();
    return true;
  });

  @override
  Future<String> finishedPayment(int id) async {
    await _wait(0.2);
    // As the core: once given out, only a spend back ends it.
    final i = _txs.indexWhere((t) => t.id == id);
    if (i >= 0) {
      final t = _txs[i];
      _txs[i] = Tx(id: t.id, slateId: t.slateId, direction: t.direction, state: t.state, method: t.method, amount: t.amount, fee: t.fee, created: t.created, counterparty: t.counterparty, contactName: t.contactName, message: t.message, cancellable: t.cancellable, notPosted: t.notPosted, recoverable: true, needsSpendBack: true);
      _changes.add(null);
    }
    return FakeWalletSession.fakeFinishedText(id);
  }

  /// The fake core's animated code: `UR:EPIC-SLATE/<part>-<count>/<digest>/<hex>`.
  final FakeWalletService _qr = FakeWalletService();

  @override
  Future<List<String>> encodeQrSlate(String json) async {
    try {
      return await _qr.encodeQrSlate(json: json, maxFragmentLen: qrFragmentLen, singleCodeMaxLen: qrSingleCodeMaxLen);
    } on WalletError {
      throw DeskError.l10n((l) => l.deskErrNotTxFile2, wrongType: true);
    }
  }

  @override
  Future<QrSlateProgress> decodeQrSlate(List<String> parts) => _qr.decodeQrSlate(parts: parts);

  /// A file a send kept ([fileTexts]), else a canned slate of its kind: a response by its name,
  /// a payment otherwise.
  @override
  Future<String> slateFileText(String path) async {
    await _wait(0.1);
    final kept = fileTexts[path];
    if (kept != null) return kept;
    final reply = path.contains('response');
    return '{"version_info":{"version":3,"block_header_version":2},"id":"${reply ? '9a8b7c6d-5e4f-4321-8765-0fedcba98765' : 'f0e1d2c3-b4a5-4697-8879-6a5b4c3d2e1f'}","sta":"${reply ? 'S2' : 'S1'}","amt":"42000000000","fee":"700000"}';
  }

  @override
  Future<FinishedPayment> inspectFinished(String text) async {
    await _wait(0.2);
    try {
      return readFinishedPayment(text).payment;
    } on WalletError {
      throw DeskError.l10n((l) => l.deskErrSomethingWrong);
    }
  }

  @override
  Future<void> postFinished(String text) => _paying(() async {
    // As the adapter: Kill switch posts nothing.
    if (NetGate.killSwitch) throw DeskError.l10n((l) => l.statusOffByMode(networkModeName(l, NetGate.mode)));
    await inspectFinished(text);
  });

  Future<SendEstimate> _selfEstimate(int outputs) async {
    await _wait(0.4);
    final all = _spendable;
    final sum = all.fold(0, (a, o) => a + o.value);
    final fee = _fee(all.length, outputs);
    if (sum < fee + outputs) throw const DeskError('Not enough funds', notEnoughFunds: true);
    final part = (sum - fee) ~/ outputs;
    return SendEstimate(amount: part, fee: fee, inputCount: all.length, change: sum - fee - part, locked: sum, changeOutputs: outputs - 1);
  }

  @override
  Future<SendEstimate> estimateSplit(int outputs) {
    if (outputs < 2 || outputs > 10) throw const DeskError('Not accepted: 2 to 10 outputs');
    return _selfEstimate(outputs);
  }

  @override
  Future<SelfSend> splitOutputs(int outputs, {Approval? approval}) => _paying(() => _split(outputs));

  Future<SelfSend> _split(int outputs) async {
    final e = await estimateSplit(outputs);
    await _wait(3);
    return _selfSent(e, outputs);
  }

  /// Locks the spendable outputs and adds [count] unconfirmed ones sharing their value less
  /// the fee, as a posted split or consolidate leaves the wallet.
  SelfSend _selfSent(SendEstimate e, int count) {
    final txId = _nextId++;
    final receivedTxId = _nextId++;
    final total = e.locked - e.fee;
    final part = total ~/ count;
    _outputs = [
      for (final o in _outputs)
        o.withConfirmationsNeeded(_minConf).spendable
            ? Output(commitment: o.commitment, value: o.value, status: OutputStatus.locked, height: o.height, confirmations: o.confirmations, txId: txId)
            : o,
      for (var i = 0; i < count; i++)
        Output(
          commitment: '09${(txId * 31 + i).toRadixString(16).padLeft(64, '0')}',
          value: i == count - 1 ? total - part * (count - 1) : part,
          status: OutputStatus.unconfirmed,
          awaitingFinalization: true,
          txId: i == 0 ? receivedTxId : txId,
        ),
    ];
    return SelfSend(txId: txId, receivedTxId: receivedTxId, amount: e.amount, fee: e.fee, inputCount: e.inputCount, outputCount: count);
  }

  @override
  Future<SendEstimate> estimateConsolidate() => _selfEstimate(1);

  @override
  Future<SelfSend> consolidateOutputs({Approval? approval}) => _paying(_consolidate);

  Future<SelfSend> _consolidate() async {
    final e = await estimateConsolidate();
    await _wait(3);
    return _selfSent(e, 1);
  }

  @override
  Future<List<Contact>> contacts() async => List.unmodifiable(_contacts);

  @override
  Future<ServiceStatus> status() async {
    final node = _nodes.firstWhere((n) => n.url == _node, orElse: () => _nodes.first);
    // A relay added by hand is in no list: it is still the one in use.
    final box = _epicboxes.firstWhere((e) => e.domain == _epicbox, orElse: () => EpicboxServer(domain: _epicbox, health: ServiceHealth.checking));
    return ServiceStatus(
      node: node,
      nodeHealth: node.health,
      nodeHeight: mockTip,
      epicbox: box,
      epicboxHealth: _listening ? (epicboxBlocked ? ServiceHealth.down : box.health) : ServiceHealth.off,
      epicboxBlocked: _listening && epicboxBlocked,
      httpListener: _http ? ServiceHealth.ok : ServiceHealth.off,
      // As the adapter: Link · Tor runs tor for payments alone, outside Node only and Kill switch.
      tor: _torRuns ? ServiceHealth.ok : ServiceHealth.off,
      torCanSend: _torRuns,
      lastUpdate: _ago(minutes: 1),
      recordsPlain: recordsPlain,
      contactsClosed: contactsClosed,
    );
  }

  @override
  Future<List<NodeServer>> nodes() async => List.unmodifiable(_nodes);

  @override
  Future<List<EpicboxServer>> epicboxes() async => List.unmodifiable(_epicboxes);

  @override
  Future<DeskSettings> settings() async => _settings;

  @override
  Future<String> epicboxAddress() async => '$_epicboxKey@$_epicbox';

  /// This computer's address, as the real wallet's: the public one is [httpReach]'s.
  @override
  Future<String> httpAddress() async => !_http ? '' : 'http://127.0.0.1:${_settings.httpPort}';

  /// A router that does not forward the port yet: the warning shows.
  @override
  Future<HttpReach?> httpReach({bool recheck = false}) async => !_http || !_settings.publicMode || _settings.tor
      ? null
      : HttpReach(port: _settings.httpPort, publicIp: '203.0.113.24', lan: '192.168.1.24', reachable: false, checkedAt: DateTime.now());

  @override
  Future<String> torAddress() async => 'http://$fakeWalletOnion';

  @override
  bool isOnionAddress(String to) => onionAddressFormat(to);

  @override
  bool isEpicboxAddress(String to) => RegExp(r'^es[0-9A-Za-z]{38,58}(@[\w.-]+(:\d+)?)?$').hasMatch(to.trim());

  @override
  bool epicboxAddressOtherChain(String to) => false;

  @override
  Future<int> estimateFee(int amount) async {
    await _wait(0.4);
    return amount > _epic(500) ? _epic(0.012) : _epic(0.006);
  }

  @override
  Future<SendEstimate> estimateMax() async {
    final spendable = (await balance()).spendable;
    final fee = await estimateFee(spendable);
    return SendEstimate(amount: spendable - fee, fee: fee, inputCount: _spendable.length, locked: spendable);
  }

  @override
  Future<SendResult> send(SendRequest r) => _running(() async {
    await _beforeSpend?.call();
    return _send(r);
  });

  Future<SendResult> _send(SendRequest r) async {
    await _wait(4);
    if (r.to != null && r.to!.contains('offline')) {
      return const SendFailed('The recipient did not answer. Nothing was sent.');
    }
    if (r.method == TxMethod.http) {
      final problem = httpAddressProblem(r.to ?? '');
      if (problem != null) return SendFailed(problem);
      if (plainHttpNeedsConsent(r.to!) && !r.allowPlainHttp) return const SendFailed('Plain HTTP not confirmed');
    }
    final tx = Tx(
      id: _nextId++,
      slateId: 'f0e1d2c3-b4a5-4697-8879-${_rng.nextInt(999999).toString().padLeft(6, '0')}a0b1c2',
      direction: TxDirection.sent,
      state: r.method == TxMethod.file || r.method == TxMethod.epicbox ? TxState.waitingRecipient : TxState.posted,
      // As the core: a send is cancellable until it confirms; the core's answer says how.
      cancellable: true,
      method: r.method,
      amount: r.amount,
      fee: _epic(0.006),
      created: DateTime.now(),
      counterparty: r.to,
      message: r.message,
      // As the core: a send cancels itself 10,080 blocks on.
      expiryHeight: mockTip + 10080,
    );
    _txs.insert(0, tx);
    if (refuseNextSend case final refusal? when r.method == TxMethod.epicbox) {
      refuseNextSend = null;
      // As the core: the payment is stored before its post and waits. The recipient's own server
      // is named when the core names none, as the adapter does.
      final mailbox = refusal.mailbox ?? recipientRelay((r.to ?? '').trim())?.label ?? mockBox;
      final e = WalletError(
        kind: WalletErrorKind.transportFailed,
        message: 'the mailbox refused the message',
        txId: tx.id,
        retryAfterSecs: refusal.waitSecs,
        refusal: PostRefusal(mailbox: refusal.mailbox),
      );
      return SendFailed.l10n((l) => withRefusalWait(l, e, l.deskErrNotDeliveredRefused(mailbox)), inActivity: true);
    }
    if (r.method == TxMethod.file && r.sealFor != null) {
      // Sealed as the phone seals it (RFC 9.2); the text is kept by file name for the tour and tests.
      final name = sealedFileName(tx.slateId);
      fileTexts[name] = await pairing.sealSlate(id: r.sealFor!, slateJson: jsonEncode({'id': tx.slateId, 'amt': r.amount}));
      return SendFileReady(tx, name, sealedFor: r.sealFor);
    }
    if (r.method == TxMethod.file) return SendFileReady(tx, sendFileName(tx.slateId));
    // Through a pairing's mailbox: the prototype's pairing engine knows whom it went to.
    if (r.pairingId case final id?) pairing.slates[tx.slateId] = PairingSlate(pairingId: id, purpose: SlatePurpose.payment);
    return SendDone(tx);
  }

  @override
  Future<ReceivedFile> receiveFile(String fileName) async {
    await _wait(2);
    const slateId = '9a8b7c6d-5e4f-4321-8765-0fedcba98765';
    final tx = Tx(id: _nextId++, slateId: slateId, direction: TxDirection.received, state: TxState.waitingRecipient, method: TxMethod.file, amount: _epic(42), fee: 0, cancellable: true, created: DateTime.now(), counterparty: fileName);
    return ReceivedFile(tx, replyFileName(slateId, loaded: fileName == 'pasted' ? null : fileName));
  }

  @override
  Future<ReceivedFile> receiveText(String text) async {
    if (!isSealedText(text.trim())) return receiveFile('pasted');
    await _wait(2);
    // Only a sealed file names its sender: the pairing it opens with.
    final opened = await pairing.openSlate(text);
    final record = (await pairing.pairings()).where((p) => p.id == opened.pairingId).firstOrNull;
    final name = record == null ? null : (_contacts.where((c) => c.id == record.contactId).firstOrNull?.name ?? pairingName(record, const []));
    const slateId = '9a8b7c6d-5e4f-4321-8765-0fedcba98765';
    final tx = Tx(id: _nextId++, slateId: slateId, direction: TxDirection.received, state: TxState.waitingRecipient, method: TxMethod.file, amount: _epic(42), fee: 0, cancellable: true, created: DateTime.now(), pairingId: opened.pairingId, contactName: name);
    return ReceivedFile(tx, replyFileName(slateId, format: fileFormatOf(text)), sender: name);
  }

  /// The text of each file a send wrote, by file name (only sealed sends keep theirs).
  final Map<String, String> fileTexts = {};

  @override
  String network = 'mainnet';

  @override
  Future<void> useNetwork(String network) async {
    if (network == this.network) return;
    this.network = network;
    _changes.add(null);
  }

  @override
  Future<Tx> finalizeFile(String fileName) => _paying(failed: (tx) => tx.notPosted, () => _finalize(fileName));

  /// The tour's and tests' answer text names its stage as a slate does (`"sta":"S2"`).
  @override
  Future<bool> isResponseText(String text) async => RegExp(r'"sta"\s*:\s*"S[23]"').hasMatch(text);

  @override
  Future<Tx> finalizeText(String text) => _paying(failed: (tx) => tx.notPosted, () => _finalize('pasted'));

  /// The finalized payment as the core returns it once the node took it: posted.
  Future<Tx> _finalize(String fileName) async {
    await _wait(2);
    final t = _txs.firstWhere((t) => t.id == 38);
    return Tx(
      id: t.id,
      slateId: t.slateId,
      direction: t.direction,
      state: TxState.posted,
      method: t.method,
      amount: t.amount,
      fee: t.fee,
      created: t.created,
      counterparty: t.counterparty,
      contactName: t.contactName,
    );
  }

  /// The ids [cancelTx] was called with, for tests.
  final List<int> cancelledTxIds = [];

  /// The core's answer to the next [cancelTx], once, as the core gives it: a refusal kind
  /// (onChain, inPool, needsSpendBack, poolUnread, nodeUnreachable) throws and changes nothing;
  /// null uses [nextCancelOutcome]. A send posted to the network refuses with inPool by itself,
  /// as the core does while the node holds it.
  WalletErrorKind? nextCancelRefusal;

  /// Whether the node's pool holds this wallet's posted sends. False (it dropped them): the
  /// core cancels a posted send as any other.
  bool poolHolds = true;

  /// How the next [cancelTx] the core takes ends, once: alreadyCancelled and spentElsewhere end
  /// the payment without a spend back.
  CancelOutcome nextCancelOutcome = CancelOutcome.cancelled;

  /// The core's refusal of the next [recoverTx], once; null lets it run.
  WalletErrorKind? nextRecoverRefusal;

  /// How the next [recoverTx] ends, once.
  RecoverOutcome nextRecoverOutcome = RecoverOutcome.recovering;

  @override
  Future<CancelResult> cancelTx(int id) => _paying(cancels: true, failed: cancelNotDone, () async {
    cancelledTxIds.add(id);
    await _wait();
    final i = _txs.indexWhere((t) => t.id == id);
    // LepicDeskWallet shows the core's refusal of a cancel as it reads.
    DeskError refused(WalletError e) => DeskError.l10n((l) => deskErrorText(e, l));
    _rule(() => checkKnownTx(known: i >= 0, id: id), refused);
    final t = _txs[i];
    if (t.state == TxState.cancelled) return CancelResult.alreadyCancelled;
    _rule(() => checkCancellable(confirmed: t.state == TxState.confirmed, cancelled: false), refused);
    // In a block: the core answers onChain, as it does for any payment the node has mined. A
    // payment that left the wallet, a paid invoice among them, only a spend back ends.
    final refusal = nextCancelRefusal ??
        (t.state == TxState.confirming
            ? WalletErrorKind.onChain
            : poolHolds && !t.incoming && t.state == TxState.posted && !t.notPosted
            ? WalletErrorKind.inPool
            : t.needsSpendBack
            ? WalletErrorKind.needsSpendBack
            : null);
    nextCancelRefusal = null;
    if (refusal != null) {
      final e = WalletError(kind: refusal, message: refusal.name);
      throw refusal == WalletErrorKind.onChain || refusal == WalletErrorKind.inPool
          ? DeskError.l10n((l) => l.deskErrCancelRefused, cancelRefused: true, walletError: e)
          : DeskError.l10n((l) => deskErrorText(e, l), nodeUnreachable: refusal == WalletErrorKind.nodeUnreachable, walletError: e);
    }
    final outcome = nextCancelOutcome;
    nextCancelOutcome = CancelOutcome.cancelled;
    if (outcome != CancelOutcome.cancelled) {
      _txs[i] = Tx(id: t.id, slateId: t.slateId, direction: t.direction, state: TxState.cancelled, method: t.method, amount: t.amount, fee: t.fee, created: t.created, counterparty: t.counterparty, contactName: t.contactName, message: t.message, cancelFinal: true);
      return CancelFinal.endedBy(outcome)!;
    }
    // A paid invoice's book follows its payment, as LepicDeskWallet reads it back.
    if (t.isInvoice && !t.incoming) proto._setInv(t.slateId, (x) => x.copyWith(state: PayState.cancelled));
    _txs[i] = Tx(id: t.id, slateId: t.slateId, direction: t.direction, state: TxState.cancelled, method: t.method, amount: t.amount, fee: t.fee, created: t.created, counterparty: t.counterparty, contactName: t.contactName, message: t.message);
    return CancelResult.cancelled;
  });

  @override
  Future<int?> recoveryFee(int id) async => _epic(0.004);

  @override
  Future<RecoverOutcome> recoverTx(int id) => _paying(cancels: true, failed: (o) => o == RecoverOutcome.refused, () async {
    await _wait();
    final i = _txs.indexWhere((t) => t.id == id);
    _rule(() => checkKnownTx(known: i >= 0, id: id), (_) => DeskError.l10n((l) => l.deskErrTxNotFound));
    final t = _txs[i];
    // As the core: only a payment it marks recoverable can be recovered.
    if (!t.recoverable) throw DeskError.l10n((l) => deskErrorText(const WalletError(kind: WalletErrorKind.notRecoverable, message: 'not recoverable'), l));
    final refusal = nextRecoverRefusal;
    nextRecoverRefusal = null;
    if (refusal != null) {
      final e = WalletError(kind: refusal, message: refusal.name);
      throw DeskError.l10n((l) => deskErrorText(e, l), nodeUnreachable: refusal == WalletErrorKind.nodeUnreachable, walletError: e);
    }
    final outcome = nextRecoverOutcome;
    nextRecoverOutcome = RecoverOutcome.recovering;
    if (outcome == RecoverOutcome.spentElsewhere) {
      _txs[i] = Tx(id: t.id, slateId: t.slateId, direction: t.direction, state: TxState.cancelled, method: t.method, amount: t.amount, fee: t.fee, created: t.created, counterparty: t.counterparty, contactName: t.contactName, message: t.message, cancelFinal: true);
      return outcome;
    }
    // The invoice's book follows its payment, as in [cancelTx].
    if (t.isInvoice && !t.incoming && outcome != RecoverOutcome.refused) proto._setInv(t.slateId, (x) => x.copyWith(state: PayState.recovering));
    _txs[i] = Tx(id: t.id, slateId: t.slateId, direction: t.direction, state: t.state, method: t.method, flow: t.flow, amount: t.amount, fee: t.fee, created: t.created, counterparty: t.counterparty, contactName: t.contactName, message: t.message, needsSpendBack: t.needsSpendBack, recoverable: outcome != RecoverOutcome.recovering, recovery: TxRecovery(state: switch (outcome) { RecoverOutcome.uncertain => RecoveryState.uncertain, RecoverOutcome.refused => RecoveryState.failed, _ => RecoveryState.posted }, needed: 10));
    if (t.isInvoice) proto._changed();
    return outcome;
  });

  /// Replaces row [key] with the user's entries; null when no row has that key.
  Tx? _typed(String key, Tx Function(Tx t) change) {
    final i = _txs.indexWhere((t) => t.key == key);
    if (i < 0) return null;
    return _txs[i] = change(_txs[i]);
  }

  @override
  Future<void> setTxLabel(String key, String? label) async {
    await _wait(0.3);
    final text = (label ?? '').trim();
    if (text.length > txLabelMaxLength) throw const DeskError('The label is too long');
    if (_typed(key, (t) => t.withManual(label: text, editedAtUnix: _nowUnix)) == null) throw const DeskError('No such payment');
  }

  @override
  Future<void> setTxDetails(String key, {String? counterparty, String? transport, String? note}) async {
    await _wait(0.3);
    final row = _txs.where((t) => t.key == key).firstOrNull;
    if (row == null || !row.restored) throw const DeskError('Only a payment found by a scan takes details');
    if (transport != null && transport.isNotEmpty && !txTransports.contains(transport)) throw DeskError('Unknown method $transport');
    _typed(key, (t) => t.withManual(counterparty: (counterparty ?? '').trim(), transport: (transport ?? '').trim(), note: (note ?? '').trim(), editedAtUnix: _nowUnix));
  }

  int get _nowUnix => DateTime(2026, 10, 21, 14, 30).millisecondsSinceEpoch ~/ 1000;

  @override
  Future<String> saveContact(Contact contact) async {
    final id = contact.id.isEmpty ? 'c${DateTime.now().microsecondsSinceEpoch}' : contact.id;
    _contacts.removeWhere((c) => c.id == id);
    _contacts.add(
      Contact(id: id, name: contact.name, epicbox: contact.epicbox, http: contact.http, tor: contact.tor, epic1: contact.epic1, note: contact.note, label: contact.label, favourite: contact.favourite, lastUsed: contact.lastUsed, hasPicture: contact.hasPicture),
    );
    // A payment to one of its addresses takes its name, as the real wallet's rows do.
    for (final (i, t) in _txs.indexed) {
      if (t.pairingId == null && !t.toSelf && t.counterparty != null && contact.addresses.contains(t.counterparty)) _txs[i] = t.withManual(contactName: contact.name);
    }
    return id;
  }

  @override
  Future<void> deleteContact(String id) async {
    final gone = _contacts.where((c) => c.id == id).expand((c) => c.addresses).toSet();
    // The rows first: they are seeded from the book as it was.
    final txs = _txs;
    _contacts.removeWhere((c) => c.id == id);
    // Its payments lose the name, as the real wallet's rows do (a pairing's keep theirs there).
    for (final (i, t) in txs.indexed) {
      if (t.contactName != null && t.pairingId == null && gone.contains(t.counterparty)) txs[i] = t.withManual(contactName: null);
    }
  }

  @override
  Future<void> saveSettings(DeskSettings settings) async {
    // The network mode as the real wallet takes it: Tor only keeps the Tor switch on.
    final mode = netModeOf(settings.advanced.networkMode);
    NetGate.set(mode);
    NetGate.setPayments(settings.payments);
    NetGate.setExperimental(settings.advanced);
    if (!settings.payments.epicbox) _listening = false;
    // Link · HTTP is the one HTTP switch (the adapter): the listener follows it, on while
    // Tor is off, off at once.
    settings = settings.copyWith(directHttp: settings.payments.linkHttp, httpAutostart: settings.payments.linkHttp);
    if (!settings.payments.linkHttp) {
      _http = false;
    } else if (!_settings.payments.linkHttp && !settings.tor) {
      _http = true;
    }
    _settings = mode == NetworkMode.torOnly ? settings.copyWith(torAutostart: true) : settings;
  }

  @override
  Future<void> useNode(String url) async {
    await _wait();
    _node = url;
    // The real wallet reopens on the new node: a new session.
    _sessionRevision++;
  }

  /// Every [useNodeForSession] call, in order, for tests.
  final List<String> sessionNodes = [];

  @override
  Future<void> useNodeForSession(String url) async {
    await _wait();
    sessionNodes.add(url);
    _node = url;
  }

  @override
  Future<void> useBuiltInNode(bool on) async {
    await _wait();
    _node = on ? 'http://127.0.0.1:${hostSettings.localNodeApiPort}' : hostSettings.nodeUse;
  }

  @override
  Future<void> followBuiltInNode() async {
    await _wait();
    if (_node.startsWith('http://127.0.0.1:')) _node = 'http://127.0.0.1:${hostSettings.localNodeApiPort}';
  }

  /// Every [dropNodeConnections] call.
  int nodeConnectionDrops = 0;

  @override
  void dropNodeConnections() => nodeConnectionDrops++;

  @override
  Future<NodeServer> checkNode(String url) async {
    await _wait(3);
    final known = _nodes.where((n) => n.url == url);
    if (known.isNotEmpty) return known.first;
    if (url.contains('bad')) return NodeServer(url: url, label: url, health: ServiceHealth.down);
    return NodeServer(url: url, label: Uri.tryParse(url)?.host ?? url, health: ServiceHealth.ok, latencyMs: 48, height: mockTip, version: mockNodeVersion, own: true);
  }

  @override
  Future<void> addNode(NodeServer node) async => _nodes.add(node);

  @override
  Future<void> useEpicbox(String domain) async {
    await _wait();
    _epicbox = domain;
    epicboxBlocked = false;
  }

  @override
  Future<void> setListening(bool on) async {
    await _wait(2);
    _listening = on;
    _http = on && _settings.directHttp;
  }

  @override
  Future<void> setEpicboxListening(bool on) async {
    await _wait(2);
    if (on && !_settings.payments.epicbox) throw DeskError.l10n((l) => l.netBlockEpicboxOff);
    _listening = on;
  }

  @override
  Future<void> startAutostart() async {
    if (_settings.epicboxAutostart && _settings.payments.epicbox) await setEpicboxListening(true);
    if (_settings.payments.linkHttp && !_settings.torAutostart) await setHttpListening(true);
    if (_settings.torAutostart) await setTor(true);
  }

  @override
  Future<void> setHttpListening(bool on) async {
    await _wait();
    // As the adapter: Node only and Kill switch refuse it.
    if (on && NetGate.restricted) throw DeskError.l10n((l) => l.statusOffByMode(networkModeName(l, NetGate.mode)));
    // As the adapter: the clearnet listener stays off while Tor is on.
    _http = on && !_settings.tor;
  }

  @override
  Future<void> setTor(bool on) async {
    await _wait();
    _settings = _settings.copyWith(tor: on);
    _http = !on && _settings.directHttp;
  }

  @override
  Future<void> setEpicboxOverTor(bool on) async {}

  bool get _torRuns => _settings.tor || (DeskFeatures.tor && _settings.payments.linkTor && !NetGate.restricted);

  @override
  Future<void> retryTorPay() async {}

  static const _scanLog = [
    'Starting UTXO scan',
    'Checking 1000 outputs, up to index 1000 (highest index: $mockTip)',
    'Identified 4 wallet outputs as belonging to this wallet',
    'Checking 1000 outputs, up to index 2000 (highest index: $mockTip)',
    'Identified 2 wallet outputs as belonging to this wallet',
    'Checking 1000 outputs, up to index 3000 (highest index: $mockTip)',
    'Scanning for outputs, 41% complete',
  ];

  bool _scanStop = false;
  bool _scanning = false;

  /// What the next scan from the start of the chain reports; null: nothing open, every
  /// payment read. A scan from a height reports nothing, as the core.
  ScanReport? scanReport;

  @override
  Stream<ScanStep> rescan({bool deleteUnconfirmed = false, BigInt? startHeight}) async* {
    _rule(() => checkScanStart(startHeight: startHeight, deleteUnconfirmed: deleteUnconfirmed), (e) => DeskError.l10n((l) => deskErrorText(e, l)));
    _rule(() => checkScanFree(running: _scanning), (_) => DeskError.l10n((l) => l.deskErrScanRunning));
    _scanStop = false;
    _scanning = true;
    try {
      for (final (i, line) in _scanLog.indexed) {
        await _wait(2.5);
        if (_scanStop) return;
        yield ScanStep(line, percent: (i + 1) * 100 ~/ (_scanLog.length + 1));
      }
      await _wait(2);
      final report = (startHeight ?? BigInt.zero) > BigInt.zero ? null : scanReport ?? ScanReport(decided: true, onChain: BigInt.from(_epic(1156.73215)));
      // Delete unconfirmed frees what its report says it cancelled; one of each with no report set.
      final freed = !deleteUnconfirmed ? 0 : scanReport?.conflicts.where((c) => c.action == ScanAction.cancelled).length ?? 1;
      yield ScanStep(
        'Scan complete',
        percent: 100,
        finished: true,
        counts: ScanCounts(found: 6, restored: 1, unlocked: freed, deleted: freed, report: report),
      );
    } finally {
      _scanning = false;
    }
  }

  @override
  Future<void> stopRescan() async => _scanStop = true;

  @override
  Future<void> syncNow() => _wait(3);

  @override
  Stream<void> changes() => _changes.stream;

  /// Background events: the prototype's other side (invoices) pings it.
  final StreamController<void> _changes = StreamController<void>.broadcast();

  // ---- Invoices (mock_invoices.dart): both sides, a movable clock and the other party.

  /// The invoices prototype. The Prototype panel drives its other side.
  late final InvoiceProto proto = InvoiceProto._(this);

  @override
  bool get supportsInvoices => true;

  /// Tests turn it off for a core like LEPIC's, which saves no request files.
  @override
  bool supportsRequestFiles = true;

  @override
  int get sessionRevision => _sessionRevision;
  int _sessionRevision = 0;

  final _incoming = StreamController<IncomingPayment>.broadcast();

  @override
  Stream<IncomingPayment> incomingPayments() => _incoming.stream;

  /// The Demo panel's "A payment arrives": a payment from the first contact lands in the list
  /// and the listener's event follows, as the core's does.
  Future<void> simulateIncoming({double epic = 12.5}) async {
    final tx = Tx(
      id: _nextId++,
      slateId: 'aa${_rng.nextInt(99999999).toString().padLeft(8, '0')}-1b2c-4d3e-8f4a-5b6c7d8e9f0a',
      direction: TxDirection.received,
      state: TxState.confirming,
      method: TxMethod.epicbox,
      amount: _epic(epic),
      fee: 0,
      created: DateTime.now(),
      counterparty: _contacts[0].address,
      contactName: _contacts[0].name,
    );
    _txs.insert(0, tx);
    _changes.add(null);
    _incoming.add(IncomingPayment(txId: tx.id, slateId: tx.slateId, amount: tx.amount));
  }

  /// The Demo panel's "Next step": the newest send still under way moves one step on, as the
  /// recipient's answer, the network and its blocks move a real one. False with none under way.
  bool advanceSend() {
    final i = _txs.indexWhere((t) => !t.incoming && !t.coinbase && t.flow != TxFlow.invoice && (t.state == TxState.waitingRecipient || t.state == TxState.posted || t.state == TxState.confirming));
    if (i < 0) return false;
    final t = _txs[i];
    final next = switch (t.state) {
      TxState.waitingRecipient => TxState.posted,
      TxState.posted => TxState.confirming,
      _ => TxState.confirmed,
    };
    _txs[i] = Tx(
      id: t.id,
      slateId: t.slateId,
      direction: t.direction,
      state: next,
      method: t.method,
      amount: t.amount,
      fee: t.fee,
      created: t.created,
      confirmations: switch (next) {
        TxState.confirming => 1,
        TxState.confirmed => _minConf,
        _ => 0,
      },
      counterparty: t.counterparty,
      contactName: t.contactName,
      message: t.message,
    );
    _changes.add(null);
    return true;
  }

  /// The newest payment that arrived ([simulateIncoming]) reaches its confirmations, as the
  /// network's blocks would. False with none still on its way.
  bool confirmIncoming() {
    final i = _txs.indexWhere((t) => t.incoming && !t.coinbase && t.state == TxState.confirming);
    if (i < 0) return false;
    final t = _txs[i];
    _txs[i] = Tx(
      id: t.id,
      slateId: t.slateId,
      direction: t.direction,
      state: TxState.confirmed,
      method: t.method,
      amount: t.amount,
      fee: t.fee,
      created: t.created,
      confirmations: _minConf,
      counterparty: t.counterparty,
      contactName: t.contactName,
      message: t.message,
    );
    _changes.add(null);
    return true;
  }

  /// When set, the next Epicbox send is refused by this mailbox (null: the server of the
  /// recipient's address), with the wait it asks for, as the core reports it
  /// ([WalletError.refusal], [WalletError.retryAfterSecs]). One send only.
  ({String? mailbox, int waitSecs})? refuseNextSend;

  /// The Demo panel's "Recipient declines": the newest send still waiting for its recipient
  /// goes, as the core erases a declined one, and the notice says so, with the recipient's
  /// [note] when given. False with none waiting.
  bool declineSend({String? note}) {
    final i = _txs.indexWhere((t) => !t.incoming && !t.coinbase && t.flow != TxFlow.invoice && t.state == TxState.waitingRecipient);
    if (i < 0) return false;
    final t = _txs.removeAt(i);
    _changes.add(null);
    _notices.add(InvoiceNotice(InvoiceNoticeKind.sendDeclined, slateId: t.slateId, note: note));
    return true;
  }

  /// Tests: the send [id] is posted, as a finalize leaves it in LEPIC.
  void markPosted(int id) {
    final i = _txs.indexWhere((t) => t.id == id);
    final t = _txs[i];
    _txs[i] = Tx(id: t.id, slateId: t.slateId, direction: t.direction, state: TxState.posted, method: t.method, amount: t.amount, fee: t.fee, created: t.created, counterparty: t.counterparty, contactName: t.contactName, message: t.message);
    _changes.add(null);
  }

  /// The Demo panel's "Left unanswered": the newest Epicbox send still waiting for its
  /// recipient gets the core's mark of a send no wallet answered. False with none waiting.
  bool leaveSendUnanswered() {
    final i = _txs.indexWhere((t) => !t.incoming && !t.coinbase && t.flow != TxFlow.invoice && t.method == TxMethod.epicbox && t.state == TxState.waitingRecipient);
    if (i < 0) return false;
    final t = _txs[i];
    _txs[i] = Tx(id: t.id, slateId: t.slateId, direction: t.direction, state: t.state, method: t.method, amount: t.amount, fee: t.fee, created: t.created.subtract(const Duration(days: 1, hours: 2)), cancellable: t.cancellable, counterparty: t.counterparty, contactName: t.contactName, message: t.message, unanswered: true);
    _changes.add(null);
    return true;
  }

  /// The Demo panel's "Delivery uncertain": the newest Epicbox send still waiting for its
  /// recipient gets the core's mark of a post that may not have arrived. False with none waiting.
  bool markDeliveryUncertain() {
    final i = _txs.indexWhere((t) => !t.incoming && !t.coinbase && t.flow != TxFlow.invoice && t.method == TxMethod.epicbox && t.state == TxState.waitingRecipient);
    if (i < 0) return false;
    final t = _txs[i];
    _txs[i] = Tx(id: t.id, slateId: t.slateId, direction: t.direction, state: t.state, method: t.method, amount: t.amount, fee: t.fee, created: t.created, cancellable: t.cancellable, counterparty: t.counterparty, contactName: t.contactName, message: t.message, unanswered: t.unanswered, delivery: TxDelivery.uncertain);
    _changes.add(null);
    return true;
  }

  /// The Demo panel's "Reorg reopens": the newest confirmed payment is in a block the chain
  /// dropped, so it counts its confirmations again, as the core reopens it. False with none.
  bool reopenConfirmed() {
    final i = _txs.indexWhere((t) => !t.coinbase && t.flow != TxFlow.invoice && t.state == TxState.confirmed);
    if (i < 0) return false;
    final t = _txs[i];
    _txs[i] = Tx(id: t.id, slateId: t.slateId, direction: t.direction, state: TxState.confirming, method: t.method, amount: t.amount, fee: t.fee, created: t.created, confirmations: 1, counterparty: t.counterparty, contactName: t.contactName, message: t.message, height: t.height, kernel: t.kernel, epic1Via: t.epic1Via, checkout: t.checkout, sealed: t.sealed);
    _changes.add(null);
    return true;
  }

  /// The Demo panel's "Mailbox without push": the first mailbox of the list answers but offers
  /// no push, so the wallet does not use it ([MailboxHealth.noMux]). False with no mailbox.
  bool mailboxWithoutPush() {
    final all = epic1Fake.mailboxes();
    if (all.isEmpty) return false;
    epic1Fake.mailboxHealth[mailboxKey(all.first.host)] = const MailboxHealth(noMux: true);
    epic1Fake.mailboxChanges.add(null);
    return true;
  }

  /// The Demo panel's refused payments: this wallet took no more unfinished payments
  /// ([perSender]: from one sender). Nothing is stored; the notice says it, naming the sender:
  /// a contact for the sender's limit, a short address for the wallet's.
  void refuseIncoming({required bool perSender}) => _notices.add(
    InvoiceNotice(
      perSender ? InvoiceNoticeKind.paymentRefusedSender : InvoiceNoticeKind.paymentRefused,
      slateId: 'bb${_rng.nextInt(99999999).toString().padLeft(8, '0')}-2c3d-4e4f-8a5b-6c7d8e9f0a1b',
      who: perSender ? 'Anna Kowalska' : shortAddress('esHk2nB7cVxZ3mL9kJ5hG2fD8sA6pP4iU1yT7rE3wQ9eR5tU4m@$mockBox', compact: true),
    ),
  );

  /// The Demo panel's "Older epic1 address": an address this wallet refuses as made by an
  /// older version, for pasting into Send or a contact.
  String demoOlderEpic1() {
    final address = 'epic1q0lder${'q' * 51}';
    epic1Fake.olderAddresses.add(address);
    return address;
  }

  final StreamController<InvoiceNotice> _notices = StreamController<InvoiceNotice>.broadcast();

  /// The prototype shows its other side's invoice moves on the page itself; the notices here
  /// are the ones no row is left to say.
  @override
  Stream<InvoiceNotice> invoiceNotices() => _notices.stream;

  @override
  Future<InvoiceBook> invoices() async {
    await _wait(0.2);
    return proto.book();
  }

  @override
  Future<InvoiceBook> checkInvoices() async {
    await _wait(1.2);
    final book = proto.drain();
    proto._changed();
    return book;
  }

  @override
  Future<IssuedRequest> requestPayment(PaymentRequestDraft draft) async {
    await _wait(1.6);
    final r = proto.request(draft);
    proto._changed();
    return r;
  }

  @override
  Future<RequestFileMade> requestFile({required int amount, String? message}) async {
    await _wait(0.8);
    final r = proto.requestFile(amount, message);
    proto._changed();
    return RequestFileMade(slateId: r.slateId, json: '{"id":"${r.slateId}","sta":"I1","amt":"$amount"}'); // l10n-ok: a slate
  }

  /// The prototype's request file to pay: a file whose name or text says it is one
  /// (`request` in the name, or `"sta":"I1"` in the text), from someone unnamed.
  static const String mockRequestSlate = '9c8d7e6f-1a2b-4c3d-8e9f-0a1b2c3d4e5f'; // l10n-ok

  /// What [readRequestFile] reads, for tests; null keeps the prototype's.
  RequestFile? requestFileValue;

  RequestFile _mockRequest(String source) =>
      requestFileValue ??
      RequestFile(
        slateId: mockRequestSlate,
        amount: _epic(12.5),
        fee: _epic(0.007),
        feeKnown: true,
        message: 'Invoice 2026-118, two bags of beans', // l10n-ok: the other side's text
        json: '{"id":"$mockRequestSlate","sta":"I1"}', // l10n-ok: a slate
        source: source,
        alreadyPaid: _paidRequests.contains(mockRequestSlate),
      );

  final Set<String> _paidRequests = {};

  @override
  Future<RequestFile?> readRequestFile(String path) async {
    await _wait(0.4);
    return path.contains('request') ? _mockRequest(path) : null; // l10n-ok
  }

  @override
  Future<RequestFile?> readRequestText(String text) async =>
      RegExp(r'"sta"\s*:\s*"I1"').hasMatch(text) ? _mockRequest('pasted') : null; // l10n-ok

  @override
  Future<ReceivedFile> payRequestFile(RequestFile file, {required String? password, BigInt? maxFee}) => _paying(() async {
    await _wait(1.5);
    if (password == 'wrong' || password == null && _settings.askPayPassword) throw const InvoiceError(InvoiceProblem.wrongPassword, 'Wrong password'); // l10n-ok
    if (!_paidRequests.add(file.slateId)) throw const InvoiceError(InvoiceProblem.alreadyAnswered, 'This request is already paid.'); // l10n-ok
    final tx = Tx(id: _nextId++, slateId: file.slateId, direction: TxDirection.sent, state: TxState.waitingRecipient, method: TxMethod.file, amount: file.amount, fee: file.fee, cancellable: true, created: DateTime.now(), flow: TxFlow.invoice, recoverable: true, needsSpendBack: true);
    _txs.insert(0, tx);
    return ReceivedFile(tx, replyFileName(file.slateId, loaded: file.source == 'pasted' ? null : file.source, what: FileWhat.invoice));
  });

  @override
  Future<String?> requestFileText(String slateId) async {
    await _wait(0.2);
    final r = proto.sent.where((r) => r.slateId == slateId).firstOrNull;
    if (r == null || !r.byFile || r.state != RequestState.waiting) return null;
    return '{"id":"$slateId","sta":"I1","amt":"${r.amount}"}'; // l10n-ok: a slate
  }

  @override
  Future<void> withdrawRequest(String slateId) async {
    await _wait(0.8);
    proto.withdraw(slateId);
    proto._changed();
  }

  @override
  Future<void> cancelRequestPayment(String slateId) => _paying(cancels: true, () async {
    await _wait(1.2);
    proto.cancelRequestPayment(slateId);
    proto._changed();
  });

  @override
  Future<void> repostRequest(String slateId) => _paying(() async {
    await _wait(1.2);
    proto.repost(slateId);
    proto._changed();
  });

  @override
  Future<IncomingInvoice> payInvoice(String slateId, {required int amount, required String? password, BigInt? maxFee}) async {
    await _wait(2);
    if (password == null && _settings.askPayPassword) throw const InvoiceError(InvoiceProblem.wrongPassword, 'Wrong password'); // l10n-ok
    final paid = proto.pay(slateId, amount, password);
    proto._changed();
    return paid;
  }

  @override
  Future<IncomingInvoice> retryInvoiceReply(String slateId) => _paying(() async {
    await _wait(1.2);
    final i = proto.retry(slateId);
    proto._changed();
    return i;
  });

  @override
  Future<void> declineInvoice(String slateId) async {
    await _wait(0.8);
    proto.decline(slateId);
    proto._changed();
  }

  /// The epic1 payments of the selected wallet. A paid link or in-person request joins the list
  /// as LEPIC keeps it: a file send that names no one, waiting for the recipient.
  late final FakeEpic1 epic1Fake = _MockEpic1(
    // The payment of a code this wallet shows: open until its answer is finished or it is cancelled.
    onCode: (slateId, amount) {
      final id = _nextId++;
      _txs.insert(
        0,
        Tx(
          id: id,
          slateId: slateId,
          direction: TxDirection.sent,
          state: TxState.waitingRecipient,
          cancellable: true,
          method: TxMethod.file,
          amount: amount.toInt(),
          fee: _epic(0.006),
          created: DateTime.now(),
        ),
      );
      return id;
    },
    onFinished: (slateId) {
      final i = _txs.indexWhere((t) => t.slateId == slateId && t.state == TxState.waitingRecipient);
      if (i < 0) return;
      final t = _txs[i];
      _txs[i] = Tx(id: t.id, slateId: slateId, direction: t.direction, state: TxState.posted, method: t.method, amount: t.amount, fee: t.fee, created: t.created);
    },
  )
    ..onPaid = (slateId, amount) {
      final id = _nextId++;
      _txs.insert(
        0,
        Tx(
          id: id,
          slateId: slateId,
          direction: TxDirection.sent,
          state: TxState.waitingRecipient,
          cancellable: true,
          method: TxMethod.file,
          amount: amount?.toInt() ?? 0,
          fee: _epic(0.006),
          created: DateTime.now(),
          epic1Via: Epic1Via.link,
          sealed: true,
        ),
      );
      return id;
    }
    // An in-person payment is a paid invoice to the core: only Recover coins ends it.
    ..onInPersonPaid = (slateId, amount) {
      final id = _nextId++;
      _txs.insert(
        0,
        Tx(
          id: id,
          slateId: slateId,
          direction: TxDirection.sent,
          state: TxState.waitingRecipient,
          cancellable: true,
          method: TxMethod.file,
          amount: amount?.toInt() ?? 0,
          fee: _epic(0.006),
          created: DateTime.now(),
          flow: TxFlow.invoice,
          recoverable: true,
          needsSpendBack: true,
        ),
      );
      return id;
    };

  @override
  Epic1Wallet? get epic1 => epic1Fake;

  @override
  final PaymentsOut payingOut = PaymentsOut();

  /// Sign in with Epic Cash, scripted.
  final FakeSignIn signInFake = FakeSignIn();

  @override
  SignInWallet? get signIn => signInFake;

  @override
  final MemoryBoosts boosts = MemoryBoosts();

  /// The prototype has no relay to push from.
  @override
  EpicboxMux? get mux => null;

  /// The prototype's pairing engine: the fake that plays both sides, seeded with the contacts'
  /// pairings. The Prototype panel and the tour drive its other side.
  @override
  late final FakePairing pairing = _seedPairing(FakePairing());

  /// A code of a shop for the Demo panel: its sender confirms 2 s after the answer. With
  /// [proof] the shop claims harbor-books.example, whose check takes [after] and ends as
  /// [proof] says; without, it claims no domain.
  String demoPairCode({FakeDomainProof? proof, Duration after = const Duration(seconds: 2)}) => pairing.inviteLinkFrom(
    name: 'Harbor Books',
    kind: PairingParty.shop,
    domain: proof == null ? null : (domain: 'harbor-books.example', proof: proof, after: after),
    confirmAfter: const Duration(seconds: 2),
  );

  FakePairing _seedPairing(FakePairing p) {
    p.clock = () => proto.now;
    p.homeRelay = _epicbox;
    p.seedPaired(id: mockAnnaPairing, name: 'Anna', contactId: 'c1', paymentsAddress: _annaAddr, verifiedAt: DateTime(2026, 10, 20));
    p.seedPaired(
      id: mockNorthwindPairing,
      name: 'Northwind Exchange',
      contactId: 'c8',
      peerProfile: 2,
      caps: const PairingCaps(issuesInvoices: true, sharedInbox: true),
      allowInvoices: true,
      paymentsAddress: _northwindAddr,
      relay: 'relay.northwind.example',
      verifiedAt: DateTime(2026, 10, 20),
    );
    p.seedPaired(
      id: mockCoffeePairing,
      name: 'Coffee Roasters',
      contactId: 'c5',
      peerProfile: 2,
      caps: const PairingCaps(issuesInvoices: true),
      allowInvoices: true,
      paymentsAddress: _coffeeAddr,
      relay: mockBoxAt(1),
      verifiedAt: DateTime(2026, 9, 2),
    );
    p.seedPaired(id: mockTomPairing, name: 'Tom', contactId: 'c4', state: PairingState.paired, paymentsAddress: _tomAddr, seal: SealMode.degraded);
    p.seedPaired(id: mockMartaPairing, name: 'Marta', contactId: 'c9', state: PairingState.keysChanged, verifiedAt: DateTime(2026, 8, 30));
    return p;
  }

  @override
  Future<void> setInvoiceExpiry(Duration expiry) async {
    await _wait(0.2);
    proto.expiry = expiry > maxInvoiceExpiry ? maxInvoiceExpiry : expiry;
    proto._changed();
  }

  @override
  Future<List<String>> revealPhrase(String password) async {
    await _wait(2);
    if (password == 'wrong') throw StateError('Wrong password');
    // The web demo shows obviously fake words, never a phrase that looks real.
    if (deskNoLock) return _demoWords;
    return _words;
  }

  /// The id of [addSenderPostedShot]'s payment.
  static const senderPostedShotId = 140;

  /// For the tour: only the [n] newest settled payments (no invoices, nothing in flight), a
  /// wallet with a short history.
  void keepNewest(int n) {
    final keep = (_txs.where((t) => t.flow != TxFlow.invoice && t.state == TxState.confirmed).toList()..sort((a, b) => b.created.compareTo(a.created))).take(n).toList();
    _txs
      ..clear()
      ..addAll(keep);
  }

  /// For tests: [t] joins the list, so cancel and recover find it as the core finds a stored payment.
  void addTx(Tx t) => _txs.insert(0, t);

  /// For the tour: Anna's Epicbox payment, answered here, whose sender reports it posted
  ///. Only its own shots add it, so the other shots keep their rows.
  void addSenderPostedShot() {
    if (_txs.any((t) => t.id == senderPostedShotId)) return;
    _txs.insert(
      0,
      Tx(id: senderPostedShotId, slateId: 'c1d2e3f4-a5b6-4c7d-8e9f-0a1b2c3d4e5f', direction: TxDirection.received, state: TxState.waitingRecipient, method: TxMethod.epicbox, amount: _epic(7.25), fee: 0, created: _ago(minutes: 4), counterparty: _contacts[0].address, contactName: 'Anna Kowalska', cancellable: true, transport: 'epicbox', senderPosted: true),
    );
  }

  /// For the tour: four more payments under way, newer than the mock's, so Overview shows
  /// a card, three rows and a "more" line. Only its own shot adds them.
  void addInflightMany() {
    if (_txs.any((t) => t.id == 9151)) return;
    _txs.insertAll(0, [
      Tx(id: 9154, slateId: 'f1a2b3c4-d5e6-4f70-8192-a3b4c5d6e7f8', direction: TxDirection.sent, state: TxState.waitingRecipient, method: TxMethod.epicbox, amount: _epic(0.1), fee: _epic(0.006), cancellable: true, created: _ago(minutes: 1), counterparty: _contacts[0].address, contactName: _contacts[0].name),
      Tx(id: 9153, slateId: 'e2b3c4d5-e6f7-4081-93a4-b4c5d6e7f809', direction: TxDirection.sent, state: TxState.waitingRecipient, method: TxMethod.epicbox, amount: _epic(1), fee: _epic(0.006), cancellable: true, created: _ago(minutes: 4), counterparty: _contacts[1].address, contactName: _contacts[1].name),
      Tx(id: 9152, slateId: 'd3c4d5e6-f708-4192-a4b5-c5d6e7f8091a', direction: TxDirection.received, state: TxState.waitingRecipient, method: TxMethod.epicbox, amount: _epic(2.5), fee: 0, cancellable: true, created: _ago(minutes: 7), counterparty: _contacts[2].address, contactName: _contacts[2].name, senderPosted: true),
      Tx(id: 9151, slateId: 'c4d5e6f7-0819-42a3-b5c6-d6e7f8091a2b', direction: TxDirection.sent, state: TxState.waitingRecipient, method: TxMethod.file, amount: _epic(3.25), fee: _epic(0.007), cancellable: true, created: _ago(minutes: 11), counterparty: '26-11-30-c4d5e6f7-payment.tx'),
    ]);
  }

  static const receiveHoldShotId = 9141;
  static const receiveOfferedShotId = 9142;
  static const signedCancelShotId = 9143;
  static const cancelFinalShotId = 9144;
  static const epic1SentShotId = 9145;
  static const epic1DeclinedShotId = 9146;

  /// For the tour: Anna's Epicbox payment, answered here [ago] (5 minutes: inside the Cancel
  /// hold; 40: Cancel offered), waiting for its sender. Only its own shots add it.
  void addReceiveCancelShot({required int id, required Duration ago}) {
    if (_txs.any((t) => t.id == id)) return;
    _txs.insert(
      0,
      Tx(id: id, slateId: 'd2e3f4a5-b6c7-4d8e-9f0a-1b2c3d4e5f6a', direction: TxDirection.received, state: TxState.waitingRecipient, method: TxMethod.epicbox, amount: _epic(7.25), fee: 0, created: DateTime.now().subtract(ago), counterparty: _contacts[0].address, contactName: 'Anna Kowalska', cancellable: true, transport: 'epicbox'),
    );
  }

  /// For the tour: a send to Anna both wallets signed that the node did not take ([id]
  /// [signedCancelShotId]: one Cancel; the core's answer says what follows), or the same send
  /// cancelled with its coins spent back ([cancelFinalShotId]). Only its own shots add it.
  void addSignedCancelShot({required int id}) {
    if (_txs.any((t) => t.id == id)) return;
    final cancelled = id == cancelFinalShotId;
    _txs.insert(
      0,
      Tx(id: id, slateId: 'e3f4a5b6-c7d8-4e9f-8a1b-2c3d4e5f6a7b', direction: TxDirection.sent, state: cancelled ? TxState.cancelled : TxState.posted, method: TxMethod.epicbox, amount: _epic(12.5), fee: 800000, created: DateTime.now().subtract(const Duration(hours: 3)), counterparty: _contacts[0].address, contactName: 'Anna Kowalska', cancellable: !cancelled, notPosted: !cancelled, cancelFinal: cancelled ? true : null, transport: 'epicbox'),
    );
  }

  /// For the tour: a send to an epic1 link, confirmed ([id] [epic1SentShotId]), or one its
  /// recipient declined with a note ([epic1DeclinedShotId]). Only its own shots add it.
  void addEpic1Shot({required int id}) {
    if (_txs.any((t) => t.id == id)) return;
    final declined = id == epic1DeclinedShotId;
    _txs.insert(
      0,
      Tx(id: id, slateId: declined ? 'f4a5b6c7-d8e9-4f0a-9b1c-3d4e5f6a7b8c' : 'a5b6c7d8-e9f0-4a1b-8c2d-4e5f6a7b8c9d', direction: TxDirection.sent, state: declined ? TxState.cancelled : TxState.confirmed, method: TxMethod.file, amount: _epic(1.5), fee: _epic(0.006), created: DateTime.now().subtract(const Duration(hours: 2)), confirmations: declined ? 0 : 120, height: declined ? null : mockTip - 119, message: declined ? null : 'Epic Fishing Trip', epic1Via: Epic1Via.link, sealed: true, receiverDeclined: declined, receiverDeclinedNote: declined ? 'Order expired' : null),
    );
  }

  /// The history backup record the Backup rows and the reminder show; tours and tests set it.
  HistoryBackupState backup = HistoryBackupState(lastExport: DateTime(2026, 10, 3, 14, 2), unbacked: 12, payments: 48, contacts: 6);

  /// What the next [importHistory] answers: a [HistoryImport] or a [HistoryFileError]. After a
  /// good import the same file again adds nothing.
  Object? nextImport;
  bool _historyImported = false;

  /// Fields the next [importHistory] without choices reports as differing from what the user
  /// typed (then nothing is written until it is called again with [lastUseBackup]'s choices).
  List<ImportConflict> importConflicts = const [];

  /// The choices of the last [importHistory] call.
  Map<String, bool>? lastUseBackup;

  @override
  Future<HistoryBackupState> historyBackupState() async {
    await _wait(0.5);
    return backup;
  }

  @override
  Future<Uint8List> exportHistory() async {
    await _wait(2);
    return Uint8List.fromList(utf8.encode('WFEH mock history backup'));
  }

  @override
  Future<String> exportHistoryCsv({DateTime? from, DateTime? to, TxRates? rates}) async {
    await _wait();
    final rows = [
      for (final t in _txs)
        if ((from == null || !t.created.isBefore(DateTime(from.year, from.month, from.day))) &&
            (to == null || t.created.isBefore(DateTime(to.year, to.month, to.day + 1))))
          '${t.created.toUtc().toIso8601String()},${t.incoming ? 'Received' : 'Sent'},${t.state.name},'
              '${t.incoming ? '' : '-'}${t.amount / nanoPerEpic},${t.fee / nanoPerEpic},${t.counterparty ?? ''},,${t.slateId},${t.kernel ?? ''},${t.height ?? ''}',
    ];
    return ['date,type,status,amount_epic,fee_epic,counterparty,note,slate_id,kernel,block_height', ...rows].join('\n');
  }

  /// What the old wallet's history waits for; set by a test or a preview.
  List<ImportConflict> oldHistory = const [];

  /// The choices of the last [resolveOldHistory] call, `null` for a postponed one.
  Map<String, bool>? lastUseOldWallet;

  @override
  List<ImportConflict> get oldHistoryConflicts => oldHistory;

  @override
  Future<void> relist() async => _changes.add(null);

  @override
  Future<void> resolveOldHistory(Map<String, bool>? useOldWallet) async {
    lastUseOldWallet = useOldWallet;
    oldHistory = const [];
  }

  @override
  Future<HistoryImport> importHistory(Uint8List data, {Map<String, bool>? useBackup}) async {
    await _wait(2);
    lastUseBackup = useBackup;
    if (importConflicts.isNotEmpty) {
      // Nothing is written until the user has chosen.
      if (useBackup == null) return HistoryImport(conflicts: importConflicts, applied: false);
      var replaced = 0;
      for (final c in importConflicts) {
        if (useBackup[c.id] != true) continue;
        replaced++;
        _typed(
          c.key,
          (t) => t.withManual(
            label: c.field == ManualField.label ? c.theirs : null,
            counterparty: c.field == ManualField.counterparty ? c.theirs : null,
            transport: c.field == ManualField.transport ? c.theirs : null,
            note: c.field == ManualField.note ? c.theirs : null,
            editedAtUnix: _nowUnix,
          ),
        );
      }
      importConflicts = const [];
      return HistoryImport(merged: 1, skipped: 40, replaced: replaced);
    }
    final next = nextImport;
    if (next is HistoryFileError) throw next;
    if (next is HistoryImport) return next;
    if (_historyImported) return const HistoryImport(skipped: 46);
    _historyImported = true;
    return const HistoryImport(merged: 3, added: 2, skipped: 41, contactsAdded: 1);
  }

  /// This wallet's deleted seed contacts as a backup restores them ([restoreBackupItems]);
  /// tests read and set them.
  final Set<String> seedsDeleted = {};

  @override
  Future<DeskBackupSettings> backupSettings() async => DeskBackupSettings(
    chain: 'mainnet',
    mine: deskBackupMap(_settings, hosts: hostSettings, outputs: _prefs, invoiceExpiry: proto.expiry, seedsDeleted: seedsDeleted),
    defaults: deskBackupMap(
      const DeskSettings(),
      hosts: shippedHostSettings,
      outputs: const OutputPrefs(),
      invoiceExpiry: defaultInvoiceExpiry,
      seedsDeleted: const [],
    ),
  );

  @override
  Future<void> restoreBackupItems({List<String>? seedsDeleted}) async {
    for (final id in seedsDeleted ?? const <String>[]) {
      if (this.seedsDeleted.add(id) && id == 'btlabs') _contacts.removeWhere((c) => c.id == 'btlabs');
    }
  }

  @override
  Future<void> markHistoryExported(DateTime when) async {
    backup = HistoryBackupState(lastExport: when, payments: backup.payments, contacts: backup.contacts, network: backup.network);
  }

  @override
  Future<void> dismissHistoryReminder(DateTime when) async {
    backup = HistoryBackupState(lastExport: backup.lastExport, unbacked: backup.unbacked, payments: backup.payments, contacts: backup.contacts, network: backup.network);
  }

  @override
  Future<void> changePassword(String current, String next) async {
    await _wait(2);
    if (current == 'wrong') throw const DeskError('Wrong password', wrongPassword: true);
    if (next.length < 8) throw const DeskError('Use at least 8 characters');
    _remembered.remove(_current);
  }
}

/// The mock's linked-devices host: the prototype's pairing engine, no coins of its own.
/// [FakeEpic1] whose send codes are payments in the mock's list, as LEPIC stores them.
class _MockEpic1 extends FakeEpic1 {
  _MockEpic1({required this.onCode, required this.onFinished});

  final int Function(String slateId, BigInt amount) onCode;
  final void Function(String slateId) onFinished;

  @override
  Future<InPersonCodeMade> inPersonSend({required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) async {
    final made = await super.inPersonSend(amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options);
    return InPersonCodeMade(txId: onCode(made.slateId, amount), slateId: made.slateId, bytes: made.bytes, ttlCutoff: made.ttlCutoff, mailbox: made.mailbox);
  }

  @override
  Future<TxEntry> inPersonFinalize({required String slateId, required int answer}) async {
    final tx = await super.inPersonFinalize(slateId: slateId, answer: answer);
    onFinished(slateId);
    return tx;
  }
}

class _MockDeviceHost implements DeviceHost {
  _MockDeviceHost(this.pairing, this._online, this._outputs);

  @override
  final FakePairing pairing;
  @override
  final Boosts boosts = MemoryBoosts();
  final bool Function() _online;
  final Future<List<WalletOutput>> Function() _outputs;

  @override
  bool get online => _online();

  @override
  Future<String> walletKey() async => _epicboxKey;

  @override
  Future<void> cancelTransaction(int txId) async {}

  @override
  Future<String> signProof(List<int> message) async => fakeAddressSignature(_epicboxKey, message);

  @override
  Future<bool> verifyProof(List<int> message, String signature) async => signature == fakeAddressSignature(_epicboxKey, message);

  @override
  Future<List<WalletOutput>> outputs() => _outputs();

  @override
  Future<List<TxEntry>> transactions() async => const [];

  @override
  Future<int?> tipHeight() async => null;

  @override
  Future<KernelLocation?> kernelOnChain(String excess, {int? minHeight}) => Future.error(UnsupportedError('no chain in the mock'));

  @override
  set heldOutputs(Set<String> commitments) {}
}

/// `?epic1` on the web prototype's URL: Anna's payment went sealed, for reviews of the sealed
/// mark. Tests and release builds never see it.
bool get _previewEpic1 => kIsWeb && Uri.base.queryParameters.containsKey('epic1');
