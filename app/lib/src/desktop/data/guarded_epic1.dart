// SPDX-License-Identifier: Apache-2.0
/// The epic1 and In Person calls of one wallet as the desktop screens get them
/// (`DeskWalletApi.epic1`): every call that makes, answers or finishes a payment counts as under
/// way like a send. The core ends a running call when its session closes, maybe after storing the
/// payment, so a lock and a node move wait for these, and none starts during a move.
library;

import 'dart:async';
import 'dart:typed_data';

import '../../epic1.dart';
import '../../history/domain_check_book.dart' show DomainCheckLog;
import '../../log.dart';
import '../../models.dart';
import '../../network_gate.dart' show NetBlocked;
import '../../errors.dart' show refusedByApproval;
import '../../wallet/stored_send.dart' show newSentRows;
import '../../wallet_service.dart' show SendOptions, WalletSession;
import 'models.dart' show DeskError;
import 'payments_out.dart';

/// Runs [call] with [wallet] as one piece of work: an answer made in it goes out in it too,
/// whatever locks the wallet, closes the app or takes the dialog away meanwhile. [failed] says
/// which results leave something to do here: the app then stays open.
Future<T> asOneCall<T>(Epic1Wallet wallet, Future<T> Function(Epic1Wallet wallet) call, {required bool pays, bool Function(T result)? failed}) =>
    wallet is GuardedEpic1 ? wallet._together(call, pays: pays, failed: failed) : call(wallet);

/// The payments of the open wallet behind [wallet], as the core lists them; none while it is
/// closed, or behind calls that have no wallet (the mock's).
Future<List<TxEntry>> paymentRowsOf(Epic1Wallet wallet) async =>
    wallet is GuardedEpic1 ? await wallet._session()?.transactions(refresh: false) ?? const [] : const [];

/// Whether this code runs inside an [asOneCall] still under way. A lock and a node move wait for
/// all of that call, so what it calls on the wallet itself (a cancel) must not wait for them.
bool get inOneCall => (Zone.current[#deskOneCall] as _OneCall?)?.open ?? false;

class _OneCall {
  bool open = true;
}

/// One running call that stores a payment of [amount], null when only the link says it.
class _Storing {
  _Storing(this.amount);

  final BigInt? amount;

  /// Another call that may store the same amount ran at the same time.
  bool beside = false;

  bool mayEqual(_Storing other) => amount == null || other.amount == null || amount == other.amount;
}

class GuardedEpic1 implements Epic1Wallet {
  GuardedEpic1(this._last, {required this._session, required this._running, required PaymentsOut paying}) : _paying = (() => paying), _storing = [];

  /// The calls of [outer] inside its one call ([_together]).
  GuardedEpic1._within(GuardedEpic1 outer, {required this._running, required this._paying}) : _last = outer._reads, _session = outer._session, _storing = outer._storing;

  /// The open session of this wallet, or null while it is closed: a node move reopens it, and a
  /// screen that stayed open goes on with the new one.
  final WalletSession? Function() _session;

  /// Runs a call counted as under way (`LepicDeskWallet._running`).
  final Future<T> Function<T>(Future<T> Function() call) _running;

  /// Where a call that starts now counts as a payment on its way out, for closing the app.
  final PaymentsOut Function() _paying;

  /// The [_store] calls running now.
  final List<_Storing> _storing;

  /// The last open calls: reads after the wallet closed fail there as they did.
  Epic1Wallet _last;

  Epic1Wallet get _reads => _last = _session()?.epic1 ?? _last;

  /// Runs [call] on the session open once it may start; never on one that closed.
  Future<T> _run<T>(Future<T> Function(WalletSession session, Epic1Wallet epic1) call) => _running(() async {
    final session = _session();
    final epic1 = session?.epic1;
    if (session == null || epic1 == null) throw DeskError.l10n((l) => l.deskErrWalletLocked);
    try {
      return await call(session, epic1);
    } on WalletError catch (e) {
      // Ended by a lock that did not wait (the app closing): whether it was stored shows only
      // after unlocking.
      if (e.kind == WalletErrorKind.cancelled && !identical(session, _session())) {
        throw DeskError.l10n((l) => l.deskErrInterruptedLock, walletError: e);
      }
      rethrow;
    }
  });

  /// [_run] for a call that stores a payment of [amount] and locks its coins. The core names that
  /// payment in some of its errors only; for the others the rows before and after tell, and the
  /// error then carries it ([WalletError.waitingTxId]), so no second payment is made beside it.
  /// Beside another payment of that amount the rows do not tell which is whose, and a wallet that
  /// closed meanwhile shows none: the error then says only that the payment may be stored.
  Future<T> _store<T>(BigInt? amount, Future<T> Function(Epic1Wallet epic1) call) => _run((session, epic1) async {
    final mine = _Storing(amount);
    for (final other in _storing.where((o) => o.mayEqual(mine))) {
      other.beside = mine.beside = true;
    }
    _storing.add(mine);
    try {
      return await _named(session, mine, () => call(epic1));
    } finally {
      _storing.remove(mine);
    }
  });

  /// [call], its error naming the payment of [mine] when the rows of [session] show it. An end
  /// that is not the wallet's own refusal tells nothing: the payment may be stored.
  Future<T> _named<T>(WalletSession session, _Storing mine, Future<T> Function() call) async {
    final before = {for (final t in await session.transactions(refresh: false)) t.key};
    try {
      return await call();
    } on WalletError catch (e) {
      // This call stored nothing.
      if (refusedByApproval(e)) rethrow;
      // The other side is told it was cancelled; here it stays open, its coins locked.
      final open = e.kind == WalletErrorKind.cancelledOnRelay;
      if (e.txId != null) throw open ? _with(e, txId: e.txId, mayBeStored: true) : e;
      // This one says that nothing of it is left.
      final storable = e is! NoSharedMailbox;
      if (!identical(session, _session())) throw _with(e, mayBeStored: storable);
      final stored = await newSentRows(session, before, amount: mine.amount);
      if (stored != null && stored.isEmpty) throw _with(e, mayBeStored: open);
      if (stored == null || stored.length > 1 || mine.beside) throw _with(e, mayBeStored: storable);
      throw _with(e, txId: stored.single.id, mayBeStored: open);
    } on NetBlocked {
      // The network mode refused it before the wallet was asked.
      rethrow;
    } on Object catch (e) {
      logWarn('desk', 'a payment ended with ${e.runtimeType}');
      throw DeskError.l10n((l) => l.deskSendNotConfirmed, walletError: WalletError(kind: WalletErrorKind.other, message: 'unknown end', mayBeStored: true)); // l10n-ok
    }
  }

  static WalletError _with(WalletError e, {int? txId, bool mayBeStored = false}) => txId == null && !mayBeStored
      ? e
      : WalletError(kind: e.kind, message: e.message, txId: txId, mayBeStored: mayBeStored, setAside: e.setAside, retryAfterSecs: e.retryAfterSecs, refusal: e.refusal, slateRefusal: e.slateRefusal);

  /// [_store] for a payment, counted for closing the app.
  Future<T> _pay<T>(BigInt? amount, Future<T> Function(Epic1Wallet epic1) call) => _paying().during(() => _store(amount, call));

  /// Runs [call] as one piece of work under way: no lock or node move comes between the calls it
  /// makes on the wallet it gets, and a lock, a move and closing the app wait for all of it.
  /// [pays] says a payment goes out in it.
  Future<T> _together<T>(Future<T> Function(Epic1Wallet wallet) call, {required bool pays, bool Function(T result)? failed}) {
    Future<T> run() => _running(() async {
      final one = _OneCall();
      // Under way here once: its own calls count only after the end, as a Retry does. The same
      // for closing the app when [pays]; else each call that pays or posts counts by itself.
      final inner = GuardedEpic1._within(this, running: <R>(c) => one.open ? c() : _running(c), paying: () => one.open && pays ? PaymentsOut() : _paying());
      try {
        return await runZoned(() => call(inner), zoneValues: {#deskOneCall: one});
      } finally {
        one.open = false;
      }
    });
    return pays ? _paying().during(run, failed: failed) : run();
  }

  @override
  Future<Epic1Payment> payLink({required String link, BigInt? amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) =>
      _pay(amount, (e) => e.payLink(link: link, amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options));

  @override
  Future<InPersonAnswerMade> inPersonPay(List<int> code, {required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) =>
      _pay(amount, (e) => e.inPersonPay(code, amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options));

  @override
  Future<InPersonCodeMade> inPersonSend({required BigInt amount, required BigInt minimumConfirmations, String? message, SendOptions? options}) =>
      _pay(amount, (e) => e.inPersonSend(amount: amount, minimumConfirmations: minimumConfirmations, message: message, options: options));

  @override
  Future<InPersonCodeMade> inPersonRequest({required BigInt amount, String? message, int? ttlBlocks}) =>
      _run((_, e) => e.inPersonRequest(amount: amount, message: message, ttlBlocks: ttlBlocks));

  @override
  Future<InPersonAnswerMade> inPersonReceive(List<int> code, {String? message}) => _run((_, e) => e.inPersonReceive(code, message: message));

  @override
  Future<InPersonPosted> inPersonPost({required String slateId}) =>
      _paying().during(() => _run((_, e) => e.inPersonPost(slateId: slateId)), failed: (posted) => !posted.anyAccepted || posted.refusal != null);

  @override
  Future<TxEntry> inPersonFinalize({required String slateId, required int answer}) =>
      _paying().during(() => _run((_, e) => e.inPersonFinalize(slateId: slateId, answer: answer)), failed: (tx) => tx.repostable);

  // The rest makes no payment and moves no coins: it holds nothing up. An answer waited for is
  // asked for again and again, for as long as the other person takes.

  @override
  Future<InPersonStatus> inPersonAnswers(String slateId) => _reads.inPersonAnswers(slateId);

  @override
  Future<InPersonAnswerMade> inPersonAnswer(String slateId) => _reads.inPersonAnswer(slateId);

  @override
  Future<InPersonTaken> inPersonTake(List<int> answer) => _reads.inPersonTake(answer);

  @override
  Future<InPersonCodeInfo> inPersonRead(List<int> code, {required BigInt minimumConfirmations, SendOptions? options}) =>
      _reads.inPersonRead(code, minimumConfirmations: minimumConfirmations, options: options);

  @override
  Uint8List inPersonLinkParse(String text) => _reads.inPersonLinkParse(text);

  @override
  InPersonDomainCheck inPersonRequestVerify(List<int> code, List<int> file) => _reads.inPersonRequestVerify(code, file);

  @override
  DomainCheckLog get checkoutLog => _reads.checkoutLog;

  @override
  Future<Epic1LinkMade> publicLink() => _reads.publicLink();

  @override
  Future<Epic1LinkMade> makeLink({BigInt? amount, String? message}) => _reads.makeLink(amount: amount, message: message);

  @override
  Future<Epic1LinkInfo> readLink(String link) => _reads.readLink(link);

  @override
  Future<List<Epic1Answer>> answers() => _reads.answers();

  @override
  Future<int> restore() => _reads.restore();

  @override
  Future<EpictxOpened> openEpictx(String text) => _reads.openEpictx(text);

  @override
  void setMailboxes({required List<String> shipped, required List<String> added, required List<String> removed}) =>
      _reads.setMailboxes(shipped: shipped, added: added, removed: removed);

  @override
  List<Mailbox> mailboxes() => _reads.mailboxes();

  @override
  Stream<void> mailboxesChanged() => _reads.mailboxesChanged();

  @override
  bool noneReachable() => _reads.noneReachable();

  @override
  Future<MailboxAdded> addMailbox(String host, {bool anyway = false}) => _reads.addMailbox(host, anyway: anyway);

  @override
  Future<MailboxEdit> removeMailbox(String host) => _reads.removeMailbox(host);

  @override
  List<String> qrParts(List<int> bytes) => _reads.qrParts(bytes);

  @override
  InPersonQrProgress qrRead(List<String> parts) => _reads.qrRead(parts);
}
