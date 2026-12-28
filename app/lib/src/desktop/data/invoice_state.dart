// SPDX-License-Identifier: Apache-2.0
/// Riverpod state for invoices on desktop: the
/// open wallet's [InvoiceBook], reloaded on the wallet's change events, checked when the wallet
/// opens and when the Invoices page opens (between, the shell's collect of the contacts'
/// mailboxes brings invoices as events, and the wallet drains the payments address on its
/// own timer, `invoice_scheduler.dart`), and the calls the screens make. Null while locked,
/// loading, or when the wallet has no invoices.
library;

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../log.dart';
import 'api.dart';
import 'invoices.dart';
import 'models.dart' show ReceivedFile;
import 'state.dart';
import 'pairing_state.dart' show deskInvoicesShownProvider;

export 'invoices.dart';

/// Timers run in the app, not under `flutter test` (a pending timer fails a widget test).
final bool _timers = kIsWeb || !Platform.environment.containsKey('FLUTTER_TEST');

class DeskInvoices extends Notifier<InvoiceBook?> {
  DeskWalletApi get _api => ref.read(deskApiProvider);

  StreamSubscription<void>? _changes;
  Timer? _clock;

  /// Time since the book was read: a tick moves its clock by this, the wallet's or the
  /// prototype's alike, without reading it again.
  final Stopwatch _sinceLoad = Stopwatch();
  DateTime? _loadedAt;

  /// The book as last read; [state] is it with the wallet's rows ([_show]).
  InvoiceBook? _read;

  @override
  InvoiceBook? build() {
    final api = ref.watch(deskApiProvider);
    final open = ref.watch(deskProvider.select((s) => s.account != null));
    ref.onDispose(_stop);
    _read = null;
    if (!api.supportsInvoices || !open) return null;
    _changes = api.changes().listen((_) => unawaited(load()));
    // A relay switch moves the payments address: read again.
    ref.listen(deskProvider.select((s) => s.epicboxAddress), (before, now) {
      if (before != null && before != now) unawaited(load());
    });
    ref.listen(deskProvider.select((s) => s.txs), (_, _) {
      if (_read case final book?) _show(book);
    });
    if (_timers) {
      // Countdowns read the book's clock; a fresh book every 20 s keeps them moving.
      _clock = Timer.periodic(const Duration(seconds: 20), (_) => _tick());
    }
    // The wallet just opened: what waits is read, then the relay is asked.
    unawaited(load().then((_) => _timers ? check(quiet: true) : null));
    return null;
  }

  void _stop() {
    _changes?.cancel();
    _changes = null;
    _clock?.cancel();
    _clock = null;
  }

  bool get supported => _api.supportsInvoices;

  void _show(InvoiceBook book) {
    _read = book;
    state = book.withRecoveries(ref.read(deskProvider).txs ?? const []);
  }

  /// Countdowns read the book's clock: a new one every tick, with nothing read again.
  void _tick() {
    final at = _loadedAt;
    final book = _read;
    if (at == null || book == null) return;
    _show(book.at(at.add(_sinceLoad.elapsed)));
  }

  Future<void> load() async {
    if (!supported) return;
    try {
      final book = await _api.invoices();
      _loadedAt = book.now;
      _sinceLoad
        ..reset()
        ..start();
      _show(book);
    } on Object {
      // Locked meanwhile; the next unlock reads again.
    }
  }

  /// Collects the contacts' mailboxes and drains the payments address. A failure keeps the lists and marks the check
  /// failed (the screens show the relay status); [quiet] swallows it for the timers.
  Future<void> check({bool quiet = false}) async {
    if (!supported) return;
    final before = _read;
    if (before != null) _show(before.withCheck(InvoiceCheck.checking));
    try {
      _show(await _api.checkInvoices());
    } on Object catch (e) {
      logWarn('invoices', 'check failed: $e');
      final now = _read ?? await _api.invoices();
      _show(now.withCheck(InvoiceCheck.failed, problem: now.checkProblem ?? 'relay'));
      if (!quiet) rethrow;
    }
  }

  Future<IssuedRequest> request(PaymentRequestDraft draft) => _then('request', () => _api.requestPayment(draft));
  Future<RequestFileMade> requestFile(int amount, String? message) => _then('requestFile', () => _api.requestFile(amount: amount, message: message));
  Future<ReceivedFile> payFile(RequestFile file, String? password, {BigInt? maxFee}) =>
      _then('payRequestFile', () => _api.payRequestFile(file, password: password, maxFee: maxFee));
  Future<void> withdraw(String slateId) => _then('withdraw', () => _api.withdrawRequest(slateId));
  Future<void> repost(String slateId) => _then('repost', () => _api.repostRequest(slateId));
  Future<void> cancelRequestPayment(String slateId) => _then('cancelRequestPayment', () => _api.cancelRequestPayment(slateId));
  Future<IncomingInvoice> pay(String slateId, {required int amount, required String? password, BigInt? maxFee}) =>
      _then(
        'pay',
        () => ref
            .read(deskSendingProvider.notifier)
            .during(() => _api.payInvoice(slateId, amount: amount, password: password, maxFee: maxFee), failed: (paid) => paid.state == PayState.notDelivered),
      );
  Future<IncomingInvoice> retry(String slateId) => _then('retry', () => _api.retryInvoiceReply(slateId));
  Future<void> decline(String slateId) => _then('decline', () => _api.declineInvoice(slateId));
  Future<void> setExpiry(Duration expiry) => _then('setExpiry', () => _api.setInvoiceExpiry(expiry));

  /// Runs [call], then reads the book again (and the wallet, for balance and Activity) whether
  /// it worked or not. A failure is logged by its kind; the screens word it.
  Future<T> _then<T>(String what, Future<T> Function() call) async {
    try {
      return await call();
    } on Object catch (e) {
      logWarn('invoices', '$what failed: ${deskFailureKind(e)}');
      rethrow;
    } finally {
      await load();
      unawaited(ref.read(deskProvider.notifier).refresh());
    }
  }
}

final deskInvoicesProvider = NotifierProvider<DeskInvoices, InvoiceBook?>(DeskInvoices.new);

/// Payment requests work as files, both ways: the core handles them (DESIGN §3). Off,
/// "Save as a file for anyone" is absent.
bool deskRequestFilesOn(WidgetRef ref) => ref.watch(deskInvoicesShownProvider) && ref.watch(deskApiProvider).supportsRequestFiles;

/// The open wallet's invoice notices (paid, declined, expired, sent back, withdrawn); the shell
/// shows each as a toast.
final deskInvoiceNoticesProvider = StreamProvider<InvoiceNotice>((ref) {
  final api = ref.watch(deskApiProvider);
  return api.supportsInvoices ? api.invoiceNotices() : const Stream.empty();
});

/// What the Invoices tab's badge counts: invoices to answer and payments to settle.
final deskInvoiceBadgeProvider = Provider<int>((ref) => ref.watch(deskInvoicesProvider)?.attention ?? 0);
