// SPDX-License-Identifier: Apache-2.0
// How a payment ended, when the page it was made on is no longer there to say it: the app closed
// the page meanwhile (a lock, a wallet that closed by itself, another place opened over it).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n.dart' show notPostedTitle;
import '../desk_l10n.dart';
import '../screens/wallet/tx_display.dart' show deskShowsNotPosted, statusOf;
import '../widgets/kit.dart';
import 'desk_app.dart' show deskNavigatorKey;
import 'shell.dart' show deskLockingProvider;

/// What a notice about a payment that ended says.
typedef PaymentEndWords = ({String title, String? text, ETone tone});

/// One payment's end, kept until its notice is gone.
class _End {
  _End(this.words, {required this.activity, required this.txId, required this.wallet, required this.tag});

  final PaymentEndWords Function(AppLocalizations l) words;

  /// The payment is, or may be, in the Activity of [wallet]; [txId] opens it there.
  final bool activity;
  final int? txId;
  final String? wallet;
  final String tag;

  /// Its notice has View in Activity now.
  bool linked = false;
}

/// The payments whose page is gone, told as notices over whatever is on show. During a lock they
/// wait for it: Unlock opens with them, without amounts.
class DeskPaymentOutcomes extends Notifier<void> {
  /// The ends that wait for the lock.
  final _held = <_End>[];

  /// The ends told, as long as their notice is up.
  final _told = <_End>[];
  int _count = 0;

  @override
  void build() {}

  /// For a payment about to start in the wallet open now. Taken before it starts: the page's ref
  /// ends with the page.
  DeskPaymentOutcome begin() => DeskPaymentOutcome._(this, _wallet);

  String? get _wallet => ref.read(deskProvider).account?.id;

  bool get _onPage => !ref.read(deskLockingProvider) && !ref.read(deskNavProvider).route.bare;

  // Activity is there only while the wallet is open, and has only that wallet's payments.
  bool _links(_End end) => end.activity && !ref.read(deskNavProvider).route.bare && _wallet == end.wallet;

  void _tell(_End end) => ref.read(deskLockingProvider) ? _held.add(end) : _show(end);

  void _show(_End end) {
    final on = deskNavigatorKey.currentContext;
    if (on == null || !on.mounted) return;
    _forget();
    final l = on.l10n;
    final (:title, :text, :tone) = end.words(l);
    // The quiet line has room for one: next to another end, a success is a card of its own.
    final alone = _told.every((e) => e == end);
    end.linked = _links(end);
    if (!_told.contains(end)) _told.add(end);
    final nav = ref.read(deskNavProvider.notifier);
    showEToast(
      on,
      title,
      text: text ?? (tone == ETone.ok && !end.linked && !alone ? l.deskPaySentBody : null),
      tone: tone,
      event: true,
      tag: end.tag,
      action: end.linked ? (label: l.deskFinViewActivity, run: () => nav.go(DeskRoute.activity, end.txId)) : null,
    );
  }

  /// Drops the ends whose notice was closed or ran out.
  void _forget() {
    final board = ref.read(noticeProvider);
    _told.removeWhere((e) => board.tagged(e.tag) == null);
  }

  /// The lock failed: what waited for it is told where the user still is.
  void lockFailed() => _showHeld();

  /// The wallet is locked. [clear] takes away the pages and the notices and opens Unlock; the
  /// ends that waited for the lock, and those whose notice was still up, are told there.
  void locked(void Function() clear) {
    _forget();
    _held.insertAll(0, _told);
    _told.clear();
    clear();
    _showHeld();
  }

  void _showHeld() {
    final ends = [..._held];
    _held.clear();
    ends.forEach(_show);
  }

  /// Another wallet is open, or none: a notice still up stays, without the way to a payment that
  /// is not in this wallet.
  void walletChanged() {
    _forget();
    for (final end in [..._told]) {
      if (end.linked && !_links(end)) _show(end);
    }
  }
}

final deskPaymentOutcomeProvider = NotifierProvider<DeskPaymentOutcomes, void>(DeskPaymentOutcomes.new);

/// How one payment ended ([DeskPaymentOutcomes.begin]).
class DeskPaymentOutcome {
  DeskPaymentOutcome._(this._outcomes, this._wallet);

  final DeskPaymentOutcomes _outcomes;
  final String? _wallet;

  /// Whether a page that is [mounted] still shows the outcome itself.
  bool pageTells(bool mounted) => mounted && _outcomes._onPage;

  /// [txId] opens it in Activity, where the call returns no [tx]; [delivered] is false when no
  /// server took it.
  void sent({Tx? tx, int? txId, bool delivered = true}) => tell(
    (l) => tx != null && deskShowsNotPosted(tx)
        ? (title: notPostedTitle(l, tx.nodePost, other: l.deskSlotNotPosted), text: null, tone: ETone.warn)
        : tx != null && tx.state == TxState.waitingRecipient && tx.canSendAgain
        ? (title: statusOf(l, tx).$1, text: null, tone: ETone.warn)
        : !delivered
        ? (title: l.deskTxSendUnconfirmed, text: null, tone: ETone.warn)
        : (title: l.deskPaySentTitle, text: null, tone: ETone.ok),
    txId: tx?.id ?? txId,
  );

  /// [inActivity] as [SendFailed.inActivity]: the payment may be stored, and [why] says so.
  void failed(String Function(AppLocalizations l) why, {required bool inActivity}) => tell(
    (l) => inActivity ? (title: why(l), text: null, tone: ETone.risk) : (title: l.deskSendFailedTitle, text: why(l), tone: ETone.risk),
    inActivity: inActivity,
  );

  void ended(SendResult result) => switch (result) {
    SendDone(:final tx) => sent(tx: tx),
    SendFileReady(:final fileName, :final tx) => tell((l) => (title: l.deskSendFileReadyTitle, text: fileName, tone: ETone.ok), txId: tx.id),
    SendFailed() => failed(result.text, inActivity: result.inActivity),
  };

  /// [inActivity]: the payment is, or may be, in Activity; [txId] opens it there.
  void tell(PaymentEndWords Function(AppLocalizations l) words, {bool inActivity = true, int? txId}) =>
      _outcomes._tell(_End(words, activity: inActivity, txId: txId, wallet: _wallet, tag: 'ended-${_outcomes._count++}'));
}
