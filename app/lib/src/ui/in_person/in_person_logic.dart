// SPDX-License-Identifier: Apache-2.0
/// The in-person payments without their widgets, for the phone and
/// the desktop: what a scanned or pasted text is, and a code on screen waiting for its answer.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../boosts.dart' show Boosts, boostMinInterval, boostRelays;
import '../../cancel_final.dart' show CancelFinal, CancelResult, cancelEnded, cancelRefusalOf;
import '../../checkout_request.dart' show isCheckout;
import '../../epic1.dart';
import '../../errors.dart' show finishMayStand;
import '../../history/domain_check_book.dart' show CheckoutMark;
import '../../log.dart' show logWarn;
import '../../models.dart';
import '../../qr_slate.dart' show qrFrameMs;
import '../../wallet_service.dart' show WalletSession;

/// Pays the request [info] with [pay]. A request this wallet paid before is not paid again: when
/// that payment still waits for the other side and the request names a way to send its answer,
/// that payment is given back ([InPersonAnswerMade.again]) for its answer to be sent. The app may
/// have ended between the payment and the post, and LEPIC repeats only an answer that was posted
/// once; posting one again is safe. [rows] reads the wallet's payments. In every other case the
/// refusal of [pay] stands.
///
/// LEPIC knows a request by its slate id alone. So a payment recorded as made to a checkout
/// ([paidTo]) is given back only to a request of that same shop ([domain], null when the open
/// request names none that was checked). An answer goes by a shop's own routes only from its
/// checkout; without a [domain] the mailbox is the one way.
Future<InPersonAnswerMade> payInPersonOnce(
  InPersonCodeInfo info, {
  required Future<InPersonAnswerMade> Function() pay,
  required Future<List<TxEntry>> Function() rows,
  required CheckoutMark? paidTo,
  required String? domain,
}) async {
  try {
    return await pay();
  } on WalletError catch (e) {
    if (e.kind != WalletErrorKind.invoiceAlreadyPaid || (info.mailbox == null && (domain == null || info.direct.isEmpty))) rethrow;
    if (paidTo != null && (domain == null || paidTo.domain != domain)) rethrow;
    TxEntry? paid;
    try {
      paid = (await rows()).where((t) => paidBefore(info, t)).firstOrNull;
    } on Object catch (error) {
      logWarn('in person', 'payment made before not read: ${error is WalletError ? error.kind.name : error.runtimeType}');
    }
    final id = paid?.id;
    if (id == null) rethrow;
    return InPersonAnswerMade.again(txId: id, slateId: info.slateId, mailbox: info.mailbox);
  }
}

/// Whether [t] is the payment of [info], still open with its coins not on the way back.
bool paidBefore(InPersonCodeInfo info, TxEntry t) =>
    t.slateId == info.slateId &&
    t.id != null &&
    t.kind == TxKind.sent &&
    t.status == TxStatus.awaitingRecipient &&
    txAmount(t).amount == info.amount &&
    (t.recovery == null || t.recovery!.state == RecoveryState.failed);

/// The payment already made to the request [info], whatever became of it; null for none. One made
/// to a shop's checkout is left out: its request is opened again to send its answer.
Future<TxEntry?> paymentOfRequest(InPersonCodeInfo info, Future<List<TxEntry>> Function() rows) async {
  if (info.stage != InPersonStage.request || isCheckout(info)) return null;
  try {
    return (await rows()).where((t) => t.slateId == info.slateId && t.kind == TxKind.sent && t.checkout == null).firstOrNull;
  } on Object catch (e) {
    logWarn('in person', 'payment made before not read: ${e is WalletError ? e.kind.name : e.runtimeType}');
    return null;
  }
}

/// The answer of [s] to ask about, leaving out those in [but]: one that shares its check code
/// first, as the question cannot tell those apart. Null for none.
InPersonTaken? _offered(InPersonStatus s, {Set<int> but = const {}}) {
  final left = s.answers.where((a) => !but.contains(a.number));
  final a = left.where((a) => a.sameCode).firstOrNull ?? left.firstOrNull;
  return a == null ? null : InPersonTaken(txId: s.txId, slateId: s.slateId, stage: s.stage, answer: a.number, checkCode: a.checkCode, sameCode: a.sameCode);
}

/// The answer stored for the code [slateId] and not finished yet, for its check; null for none
/// besides those in [but].
Future<InPersonTaken?> answerToCheck(Epic1Wallet wallet, String slateId, {Set<int> but = const {}}) async {
  try {
    final s = await wallet.inPersonAnswers(slateId);
    return s.finalized != null ? null : _offered(s, but: but);
  } on Object catch (e) {
    logWarn('in person', 'answers not read: ${e is WalletError ? e.kind.name : e.runtimeType}');
    return null;
  }
}

/// [answerToCheck] for a payment's page, read again while the page is open and none is stored.
final answerToCheckProvider = FutureProvider.autoDispose.family<InPersonTaken?, ({Epic1Wallet wallet, String slateId})>((ref, code) async {
  final taken = await answerToCheck(code.wallet, code.slateId);
  if (taken == null && ref.mounted) ref.onDispose(Timer(inPersonPollEvery, ref.invalidateSelf).cancel);
  return taken;
});

/// The stored answer the page of a payment offers for its check: of one sent with an In Person code
/// that still [waits] for it. After a restart the code's own screen is gone. Null for any other.
InPersonTaken? answerToSend(WidgetRef ref, Epic1Wallet? wallet, String? slateId, Epic1Via? via, {required bool waits}) =>
    wallet != null && slateId != null && via == Epic1Via.inPerson && waits
    ? ref.watch(answerToCheckProvider((wallet: wallet, slateId: slateId))).value
    : null;

/// The answer stored for the payment [slateId], to send or show again; null once the wallet gives
/// it out no more.
Future<InPersonAnswerMade?> storedAnswer(Epic1Wallet wallet, String slateId) async {
  try {
    return await wallet.inPersonAnswer(slateId);
  } on Object catch (e) {
    logWarn('in person', 'stored answer not read: ${e is WalletError ? e.kind.name : e.runtimeType}');
    return null;
  }
}

final _storedAnswerProvider = FutureProvider.autoDispose.family<InPersonAnswerMade?, ({Epic1Wallet wallet, String slateId})>(
  (ref, of) => storedAnswer(of.wallet, of.slateId),
);

/// The stored answer the page of a payment offers again: of one In Person that was received and
/// still [waits] for whoever pays. Null for any other. A paid request has its own button.
InPersonAnswerMade? answerOffered(WidgetRef ref, Epic1Wallet? wallet, String? slateId, Epic1Via? via, {required bool waits}) =>
    wallet != null && slateId != null && via == Epic1Via.inPerson && waits
    ? ref.watch(_storedAnswerProvider((wallet: wallet, slateId: slateId))).value
    : null;

/// How often a code on screen asks for its answers.
const Duration inPersonPollEvery = Duration(seconds: 3);

/// How long each part of an animated QR code shows: the payment code's rate, six a second, so
/// an answer of about 19 parts passes in about three seconds.
const Duration inPersonFrameEvery = Duration(milliseconds: qrFrameMs);

/// A block is about a minute (as the payment details count).
const int _minutesPerBlock = 1;

/// The minutes a code with [cutoff] still works at [tip]; null when unknown or past.
int? inPersonMinutesLeft(BigInt cutoff, BigInt? tip) {
  if (tip == null || tip <= BigInt.zero) return null;
  final left = (cutoff - tip).toInt();
  return left > 0 ? left * _minutesPerBlock : null;
}

/// What a scanned or pasted text holds.
sealed class InPersonInput {
  const InPersonInput();
}

/// A code or an answer as bytes: a complete QR code, or a pasted code's text decoded.
class InPersonBytes extends InPersonInput {
  const InPersonBytes(this.bytes, {this.fromQr = false});
  final Uint8List bytes;

  /// Read from a QR code: it may be an answer as well as a code.
  final bool fromQr;
}

/// One part of an animated QR code; more parts are needed.
class InPersonPart extends InPersonInput {
  const InPersonPart(this.part, this.progress);
  final String part;
  final InPersonQrProgress progress;
}

/// A `BEGINEPICTX.` answer.
class InPersonArmored extends InPersonInput {
  const InPersonArmored(this.text);
  final String text;

  Uint8List get bytes => Uint8List.fromList(utf8.encode(text));
}

final RegExp _codeText = RegExp(r'^[A-Za-z0-9_-]{16,}={0,2}$');

/// What [text] holds, or null when it is nothing in person. Reads QR parts through [wallet].
InPersonInput? readInPersonText(Epic1Wallet wallet, String text) {
  final t = text.trim();
  if (t.isEmpty) return null;
  if (looksLikeEpictx(t)) return InPersonArmored(t);
  if (t.toLowerCase().startsWith('ur:')) {
    try {
      final p = wallet.qrRead([t]);
      final bytes = p.bytes;
      if (p.complete && bytes != null) return InPersonBytes(bytes, fromQr: true);
      return InPersonPart(t, p);
    } on Object {
      return null;
    }
  }
  if (_codeText.hasMatch(t)) {
    try {
      return InPersonBytes(base64Url.decode(base64Url.normalize(t)));
    } on FormatException {
      return null;
    }
  }
  return null;
}

/// Where a code on screen stands.
enum InPersonPhase {
  /// Shown; no answer yet.
  waiting,

  /// An answer came: "Does the other phone show 4821?"
  check,

  /// Matches was pressed; finishing.
  finishing,

  /// Finished: "Sent" or "Received".
  done,

  /// Finishing failed and left the payment stored, or may have ([finishMayStand]): it is
  /// followed in Activity, and there is nothing more to ask here.
  stored,

  /// Different was pressed: nothing was posted.
  stopped,

  /// Two answers with the same check code.
  sameCode,

  /// The code expired before it was finished.
  expired,
}

/// Where an answer going through the code's Epicbox server stands.
enum InPersonOnlineStep {
  /// The answering side sends its answer.
  posting,

  /// The answering side's answer went through.
  sent,

  /// The code side waits for the answer.
  waiting,

  /// The code side got the answer.
  received,

  /// The server did not answer: the answering side shows its answer to scan; the code side
  /// keeps asking and offers paste and scan meanwhile.
  failed,

  /// "Cancel online reply": the answer goes by scan or paste.
  cancelled,
}

/// An answer coming back through an Epicbox server, for the status line and its details.
abstract interface class InPersonOnline implements Listenable {
  /// The Epicbox server, host alone.
  String get host;

  InPersonOnlineStep get step;

  /// The block height the code stops working at.
  BigInt get cutoff;

  /// Stops sending or waiting online; the answer then goes by scan or paste.
  void cancelOnline();
}

/// [mailbox] (`domain:port` or a bare host) without its port.
String inPersonHostOf(String mailbox) {
  final at = mailbox.lastIndexOf(':');
  return at > 0 && int.tryParse(mailbox.substring(at + 1)) != null ? mailbox.substring(0, at) : mailbox;
}

/// Runs a call that must not be cut short: the phone holds the auto-lock and a node move for it.
/// The desktop wallet waits for its own calls, so there it only runs.
typedef InPersonHold = Future<T> Function<T>(Future<T> Function() call);

Future<T> _noHold<T>(Future<T> Function() call) => call();

/// Polls failing in a row before the code side shows paste and scan again.
const int _failsBeforeManual = 2;

/// A code this wallet shows, waiting for its answer: asks [Epic1Wallet.inPersonAnswers] every
/// [inPersonPollEvery] while it waits, and takes answers pasted or scanned back.
class InPersonCodeWatch extends ChangeNotifier implements InPersonOnline {
  InPersonCodeWatch({required this.wallet, required this.stage, required BigInt this.amount, required InPersonCodeMade made, this.boosts, this.pollEvery = inPersonPollEvery, this.hold = _noHold})
    : _made = made,
      _slateId = made.slateId {
    _start();
  }

  /// An answer pasted or scanned outside its code's screen ([Epic1Wallet.inPersonTake]): the
  /// check question at once, no code to show.
  InPersonCodeWatch.answered({required this.wallet, required InPersonTaken taken, this.hold = _noHold})
    : stage = taken.stage,
      amount = null,
      boosts = null,
      pollEvery = inPersonPollEvery,
      _made = null,
      _slateId = taken.slateId {
    _use(taken);
  }

  final Epic1Wallet wallet;
  final InPersonStage stage;

  /// Held while the payment is finished; not while the code waits for its answer.
  final InPersonHold hold;

  /// The code's amount; null for [InPersonCodeWatch.answered].
  final BigInt? amount;
  final Duration pollEvery;

  /// The wallet's boosts: the relays are checked more often while the code waits online.
  final Boosts? boosts;

  InPersonCodeMade? _made;

  /// The code on screen; null for [InPersonCodeWatch.answered].
  InPersonCodeMade? get made => _made;
  String _slateId;

  /// The payment the code or the answer belongs to.
  String get slateId => _slateId;

  InPersonPhase _phase = InPersonPhase.waiting;
  InPersonPhase get phase => _phase;

  /// "Show a new code" may replace the code: it expired, or two phones answered it with the
  /// same check code. Not while the new one waits, so one press makes one code.
  bool get renewable => amount != null && (_phase == InPersonPhase.sameCode || _phase == InPersonPhase.expired);

  /// The answer to finish on Matches, and its check code.
  int? _answer;
  String? _checkCode;
  String? get checkCode => _checkCode;

  /// The answers "Different" was pressed for.
  final Set<int> _refused = {};

  /// The finished payment, once [InPersonPhase.done].
  TxEntry? tx;

  /// The last refusal, while the screen can still go on (Matches again).
  Object? error;

  Timer? _poll;
  void Function()? _unboost;
  bool _asking = false;
  bool _disposed = false;

  /// "Cancel online reply" was pressed: no more asking the server.
  bool _manual = false;

  /// Asks that failed in a row.
  int _fails = 0;

  /// The code names an Epicbox server for its answer.
  bool get hasMailbox => _made?.mailbox != null;

  @override
  String get host => inPersonHostOf(_made?.mailbox ?? '');

  @override
  BigInt get cutoff => _made?.ttlCutoff ?? BigInt.zero;

  @override
  InPersonOnlineStep get step {
    if (_manual) return InPersonOnlineStep.cancelled;
    if (_phase != InPersonPhase.waiting) return InPersonOnlineStep.received;
    return _fails >= _failsBeforeManual ? InPersonOnlineStep.failed : InPersonOnlineStep.waiting;
  }

  /// The answer comes back through the server: the screen shows the status line, and paste
  /// and scan only once the server failed.
  bool get online => hasMailbox && !_manual && _phase == InPersonPhase.waiting;

  /// Paste and scan are offered: no server, the server failed, or the online reply was cancelled.
  bool get manual => !online || step == InPersonOnlineStep.failed;

  @override
  void cancelOnline() {
    if (!online) return;
    _manual = true;
    _stop();
    if (!_disposed) notifyListeners();
  }

  /// The QR parts of the code.
  late List<String> parts = switch (_made) {
    final made? => wallet.qrParts(made.bytes),
    null => const [],
  };

  void _start() {
    _stop();
    _poll = Timer.periodic(pollEvery, (_) => unawaited(poll()));
    if (hasMailbox) _unboost = boostRelays(boosts, boostMinInterval);
  }

  void _stop() {
    _poll?.cancel();
    _unboost?.call();
    _unboost = null;
  }

  void _set(InPersonPhase phase) {
    _phase = phase;
    if (phase != InPersonPhase.waiting) _stop();
    if (!_disposed) notifyListeners();
  }

  /// Asks for the answers once.
  Future<void> poll() async {
    if (_phase != InPersonPhase.waiting || _asking || _manual) return;
    _asking = true;
    final slateId = _slateId;
    try {
      final status = await wallet.inPersonAnswers(slateId);
      // An answer that comes after "Cancel online reply" is left: the one pasted or scanned
      // is the same answer to LEPIC (it keeps one record per answer).
      if (_disposed || _phase != InPersonPhase.waiting || slateId != _slateId || _manual) return;
      if (_fails > 0) {
        _fails = 0;
        notifyListeners();
      }
      if (_offered(status) case final t?) _use(t);
    } on WalletError catch (e) {
      if (_disposed || _phase != InPersonPhase.waiting || slateId != _slateId) return;
      if (e.kind == WalletErrorKind.codeExpired) {
        _set(InPersonPhase.expired);
      } else if (!_manual && ++_fails == _failsBeforeManual) {
        // The server did not answer: the next ask tries again, and paste and scan show.
        notifyListeners();
      }
    } finally {
      _asking = false;
    }
  }

  /// Takes the answer [text] pasted or scanned back. False when it is no answer to this code.
  Future<bool> take(String text) async {
    final input = readInPersonText(wallet, text);
    final bytes = switch (input) {
      InPersonArmored(:final bytes) => bytes,
      InPersonBytes(:final bytes) => bytes,
      _ => null,
    };
    return bytes != null && await takeBytes(bytes);
  }

  /// Takes the answer [bytes] scanned back. False when it is no answer to this code.
  Future<bool> takeBytes(List<int> bytes) async {
    try {
      return taken(await wallet.inPersonTake(bytes));
    } on WalletError catch (e) {
      if (e.kind == WalletErrorKind.codeExpired) {
        // An answer that was taken meanwhile went on: the end of that one stands.
        if (_phase == InPersonPhase.waiting) _set(InPersonPhase.expired);
        return true;
      }
      return false;
    }
  }

  /// Uses [t], an answer taken for some code. False when it is for another code.
  bool taken(InPersonTaken t) {
    if (t.slateId != _slateId) return false;
    if (_phase != InPersonPhase.waiting) return true;
    _use(t);
    return true;
  }

  void _use(InPersonTaken t) {
    if (t.sameCode) {
      _set(InPersonPhase.sameCode);
    } else {
      _answer = t.answer;
      _checkCode = t.checkCode;
      _set(InPersonPhase.check);
    }
  }

  /// "Matches": finishes the answer and posts it. An error asks again only when the payment
  /// surely stands as it did before. LEPIC finishes nothing when another answer has the same code.
  Future<void> matches() async {
    final answer = _answer;
    if (_phase != InPersonPhase.check || answer == null) return;
    error = null;
    _set(InPersonPhase.finishing);
    try {
      tx = await hold(() => wallet.inPersonFinalize(slateId: _slateId, answer: answer));
      _set(InPersonPhase.done);
    } on Object catch (e) {
      if (e is WalletError && e.kind == WalletErrorKind.inPersonSameCode) return _set(InPersonPhase.sameCode);
      error = e;
      _set(finishMayStand(e) ? InPersonPhase.stored : InPersonPhase.check);
    }
  }

  /// "Different": nothing is posted, and the next answer stored for the code is asked about.
  /// After the last one the exchange stops: true then, and a send's payment can be cancelled.
  Future<bool> different() async {
    final answer = _answer;
    if (_phase != InPersonPhase.check || answer == null) return false;
    _refused.add(answer);
    final next = await answerToCheck(wallet, _slateId, but: _refused);
    if (_phase != InPersonPhase.check || _answer != answer) return false;
    next == null ? _set(InPersonPhase.stopped) : _use(next);
    return next == null;
  }

  /// "Show a new code": [code] replaces the one shown, waiting again.
  void renew(InPersonCodeMade code) {
    _made = code;
    _slateId = code.slateId;
    parts = wallet.qrParts(code.bytes);
    _answer = null;
    _checkCode = null;
    _refused.clear();
    error = null;
    tx = null;
    _manual = false;
    _fails = 0;
    _set(InPersonPhase.waiting);
    _start();
  }

  @override
  void dispose() {
    _disposed = true;
    _stop();
    super.dispose();
  }
}

/// This wallet's side of the payment of a code of [stage] among [rows]. A payment to the wallet
/// itself lists both sides under one [slateId].
T? codeRow<T>(Iterable<T>? rows, InPersonStage stage, String slateId, ({String? slateId, bool incoming}) Function(T row) of) => rows?.where((t) {
  final row = of(t);
  return row.slateId == slateId && row.incoming == (stage == InPersonStage.request);
}).firstOrNull;

/// [codeRow] of the wallet's own list.
TxEntry? codePayment(Iterable<TxEntry>? rows, InPersonStage stage, String slateId) =>
    codeRow(rows, stage, slateId, (t) => (slateId: t.slateId, incoming: t.kind == TxKind.received || t.kind == TxKind.receivedCancelled));

/// Cancels the payment of a send code nobody will finish (its answer was not the payee's, or a
/// new code takes its place), so its coins are free again: the ordinary cancel, and the core
/// decides. Its result, a refusal too ([cancelEnded] tells whether the payment ended); any
/// other failure is thrown. [txId] is the payment when the list does not hold it yet.
Future<CancelResult> cancelCodePayment(CancelFinal cancels, WalletSession session, {required String slateId, int? txId}) async {
  try {
    final rows = await session.transactions(refresh: false);
    final row = codePayment(rows, InPersonStage.send, slateId);
    if (row != null) return await cancels.cancel(session, row);
    if (txId == null) throw const WalletError(kind: WalletErrorKind.other, message: 'the payment is not listed');
    return CancelFinal.endedBy(await session.cancelTransaction(txId: txId)) ?? CancelResult.cancelled;
  } on Object catch (e) {
    final refusal = cancelRefusalOf(e);
    if (refusal == null) rethrow;
    return refusal;
  }
}

/// What became of a payment whose answer LEPIC posts no more.
enum InPersonEnd {
  /// It was cancelled, or its coins are on their way back by [InPersonAnswerPost.cancelPayment].
  cancelled,

  /// It is on the chain.
  paid,

  /// Still open: past its time limit, or being recovered.
  open,

  /// The wallet's list did not say.
  unknown,
}

/// An answer sent through the code's Epicbox server [mailbox] and the shop's direct routes
/// ([Epic1Wallet.inPersonPost]), after the user agreed to the server. [post] starts it; Retry
/// calls it again.
///
/// A route that refused the answer while none took it ends the post: [onRefused] keeps the
/// refusal, [refusal] keeps why, and the answer is not shown. The payment stays open: the core
/// ends a signed answer only by a recovery ([cancelPayment]).
class InPersonAnswerPost extends ChangeNotifier implements InPersonOnline {
  InPersonAnswerPost({
    required this.wallet,
    required this.slateId,
    required this.txId,
    required this.rows,
    this.mailbox,
    required this.cutoff,
    String? host,
    this.onRefused,
    this.onSent,
    this.onUnsent,
    this.onCancelPayment,
    this.hold = _noHold,
    this.isOpen = _open,
  }) : _host = host ?? mailbox?.host ?? '';

  final Epic1Wallet wallet;
  final String slateId;

  /// The payment, and how to read the wallet's payments to see what became of it.
  final int txId;
  final Future<List<TxEntry>> Function() rows;
  final Epic1Host? mailbox;
  final String _host;

  /// Held while the answer is sent.
  final InPersonHold hold;

  /// Whether [wallet] is still open: a lock cuts the post off, and LEPIC says "cancelled" then too.
  final bool Function() isOpen;

  static bool _open() => true;

  /// Keeps the refusal with the checkout; null leaves it.
  final Future<void> Function()? onRefused;

  /// Told once a route took the answer and none refused it; null for none.
  final Future<void> Function()? onSent;

  /// Told when the answer reached nobody and no page shows it; null for none.
  final void Function()? onUnsent;

  /// Ends the payment when the user gives up on it ([cancelPayment]): Recover coins, asked
  /// first with its fee. Returns how it ended, or null when the user kept it or it cannot end
  /// now (the screen said why). Null offers no cancel. Set later by a screen that shows a post
  /// begun before it.
  Future<CancelResult?> Function()? onCancelPayment;

  @override
  final BigInt cutoff;

  @override
  String get host => _host;

  /// The route that refused the answer, once a refusal ended the post.
  InPersonRoutePost? refusal;

  /// Why the last post failed; null when no route took the answer, or it did not fail.
  Object? error;

  /// Whether a Retry can go anywhere: the code of a payment opened again may name no server.
  bool get canRetry => error is! WalletError || (error! as WalletError).kind != WalletErrorKind.inPersonNoMailbox;

  /// [cancelPayment] failed: the payment is still open.
  bool cancelFailed = false;

  /// The node's refusal of that cancel ([cancelRefusalOf]), said in its own words; null for any
  /// other failure.
  CancelResult? cancelRefusal;

  /// The last post reached nobody, and the shop's routes could not be tried in Tor-only mode:
  /// Retry cannot help while that mode holds.
  bool torOnlyUnreachable = false;

  /// [cancelPayment] is running.
  bool cancelling = false;

  /// Set once the exchange is over: the user cancelled the payment ([cancelPayment]), LEPIC
  /// refused to post the answer and the payment was read, or [reread] found it so.
  InPersonEnd? ended;

  /// How [cancelPayment] ended it; null when it had ended before.
  CancelResult? cancelResult;

  /// The payment as last read for [ended]; null while no list held it.
  TxEntry? payment;

  /// LEPIC refused to post the answer: the payment, if still open, is past its time limit.
  bool pastLimit = false;

  InPersonOnlineStep _step = InPersonOnlineStep.posting;
  @override
  InPersonOnlineStep get step => _step;

  /// From the post, once [InPersonOnlineStep.sent].
  String? checkCode;

  /// Counts posts, so a post that ends after Cancel or a newer post is left.
  int _round = 0;
  bool _disposed = false;

  /// Recover coins can end the payment that is [ended] and still open, by the payment page's rule.
  bool get canRecover => switch (payment) {
    final p? when ended == InPersonEnd.open && onCancelPayment != null => showsRecover(
      recoverable: p.recoverable,
      onNetwork: p.onNetwork,
      issuerPosted: p.issuerPosted,
      givenOut: true,
      nodePost: p.nodePost,
      pastLimit: pastLimit,
      recovering: p.recovering,
    ),
    _ => false,
  };

  /// The answer goes to the other phone as a QR code and text.
  bool get showAnswer => refusal == null && ended == null && (_step == InPersonOnlineStep.failed || _step == InPersonOnlineStep.cancelled);

  /// Sends the answer.
  Future<void> post() async {
    if (_step == InPersonOnlineStep.sent || _step == InPersonOnlineStep.cancelled) return;
    final round = ++_round;
    error = null;
    _set(InPersonOnlineStep.posting);
    final InPersonPosted posted;
    try {
      posted = await hold(() => wallet.inPersonPost(slateId: slateId));
    } on Object catch (e) {
      if (round != _round) return;
      if (e is WalletError && (e.kind == WalletErrorKind.cancelled || e.kind == WalletErrorKind.codeExpired) && isOpen()) {
        // LEPIC posts it no more, whether the payment was cancelled, went through (the answer had
        // arrived) or passed its time limit, and later holds no answer for it: only the payment
        // itself says which.
        final end = await _readEnd();
        if (round != _round) return;
        ended = end;
        pastLimit = true;
        _set(InPersonOnlineStep.cancelled);
        return;
      }
      error = e;
      _failed();
      return;
    }
    if (round != _round) {
      // It went through after Cancel: the other phone may ask about its check code.
      if (_step == InPersonOnlineStep.cancelled && checkCode == null && ended == null && posted.anyAccepted && posted.refusal == null) {
        checkCode = posted.checkCode;
        if (!_disposed) notifyListeners();
      }
      return;
    }
    if (posted.refusal case final refused?) {
      refusal = refused;
      _round++;
      try {
        await onRefused?.call();
      } on Object catch (e) {
        logWarn('checkout', 'refusal not kept: ${e is WalletError ? e.kind.name : e.runtimeType}');
      }
      _set(InPersonOnlineStep.cancelled);
      return;
    }
    // Every route failed: nothing took the answer, so Retry or show it back.
    if (!posted.anyAccepted) {
      torOnlyUnreachable = posted.torOnlyUnreachable;
      _failed();
      return;
    }
    checkCode = posted.checkCode;
    _set(InPersonOnlineStep.sent);
    await onSent?.call();
  }

  void _failed() {
    _set(InPersonOnlineStep.failed);
    if (_disposed) onUnsent?.call();
  }

  /// Reads the payment again. [payment] stays as it was until a list holds it: the page shows it.
  Future<InPersonEnd> _readEnd() async {
    final TxEntry? row;
    try {
      row = (await rows()).where((t) => t.id == txId).firstOrNull;
    } on Object catch (e) {
      logWarn('in person', 'payment not read: ${e is WalletError ? e.kind.name : e.runtimeType}');
      return InPersonEnd.unknown;
    }
    payment = row ?? payment;
    return switch (row) {
      null => InPersonEnd.unknown,
      TxEntry(status: TxStatus.cancelled) => InPersonEnd.cancelled,
      TxEntry(status: TxStatus.confirmed) || TxEntry(blockHeight: _?) => InPersonEnd.paid,
      _ => InPersonEnd.open,
    };
  }

  /// Reads the payment again as the wallet's list changes. Once the answer is sent: on the chain,
  /// cancelled or its coins being recovered, the exchange is over and the check code goes. One
  /// [ended] and still open shows how its recovery goes, until it is over.
  Future<void> reread() async {
    bool open() => ended == InPersonEnd.open || ended == InPersonEnd.unknown;
    bool waits() => !_disposed && !cancelling && (open() || (_step == InPersonOnlineStep.sent && ended == null));
    if (!waits()) return;
    final end = await _readEnd();
    if (!waits() || end == InPersonEnd.unknown) return;
    final over = end == InPersonEnd.paid || end == InPersonEnd.cancelled;
    if (!over && !open() && !(payment?.recovering ?? false)) return;
    ended = end;
    // How an earlier press went no longer holds.
    if (over) cancelResult = null;
    notifyListeners();
  }

  /// Ends a payment whose answer reached nobody, was refused or is posted no more, so its funds
  /// come back. One that ended meanwhile is only shown so.
  Future<void> cancelPayment() async {
    final cancel = onCancelPayment;
    final refused = refusal != null;
    if (cancel == null || cancelling) return;
    if (ended == null ? !refused && _step != InPersonOnlineStep.failed : ended != InPersonEnd.open) return;
    _round++;
    cancelling = true;
    cancelFailed = false;
    cancelRefusal = null;
    if (!_disposed) notifyListeners();
    try {
      final now = await _readEnd();
      final result = now == InPersonEnd.cancelled || now == InPersonEnd.paid ? null : await cancel();
      if (now == InPersonEnd.cancelled || now == InPersonEnd.paid) {
        ended = now;
        // An earlier press's "not confirmed" no longer holds.
        cancelResult = null;
      } else if (result == null) {
        // Kept, or it cannot end now: nothing changed.
      } else if (result == CancelResult.spendBackUncertain || result == CancelResult.spendBackRefused) {
        // The recovery may not be on the network, or was refused: the payment stays open, with
        // Recover coins.
        final end = await _readEnd();
        ended = end == InPersonEnd.unknown ? InPersonEnd.open : end;
        cancelResult = ended == InPersonEnd.open ? result : null;
      } else if (cancelEnded(result) || result == CancelResult.spendingBack) {
        cancelResult = result;
        ended = InPersonEnd.cancelled;
      } else {
        // The node holds it, or did not answer: said in its own words.
        cancelFailed = true;
        cancelRefusal = result;
      }
    } on Object catch (e) {
      cancelFailed = true;
      cancelRefusal = cancelRefusalOf(e);
    }
    cancelling = false;
    _set(ended != null || refused ? InPersonOnlineStep.cancelled : InPersonOnlineStep.failed);
  }

  @override
  void cancelOnline() {
    if (_step != InPersonOnlineStep.posting && _step != InPersonOnlineStep.failed) return;
    // A post on its way cannot be stopped: its answer is the one shown, and the other phone
    // takes it once whichever way it comes.
    _round++;
    _set(InPersonOnlineStep.cancelled);
  }

  void _set(InPersonOnlineStep step) {
    _step = step;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
