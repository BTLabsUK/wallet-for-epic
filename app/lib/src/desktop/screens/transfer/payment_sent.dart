// SPDX-License-Identifier: Apache-2.0
/// The Payment sent modal, the same after every send: whom the payment went to and how, the
/// amount as sent, and one line that follows the payment's row in the wallet's list. A post
/// the node refused turns it to Payment not posted, as the row reads Not on the network. The full
/// progress is under Activity, and once the payment is posted the modal goes there by itself
/// ([SentMove]).
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n.dart' show notPostedText, notPostedTitle;
import '../../../trust_ids.dart';
import '../../../ui/epic1/epic1_sealed.dart' show epic1SealedKey;
import '../../../ui/sent_move.dart';
import '../../../ui/theme/brand.dart' show GlyphTile;
import '../../../ui/theme/epic1_mark.dart' show Epic1Text;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import '../../widgets/pay_steps.dart' show PayFacts;
import '../wallet/tx_display.dart' show deskShowsNotPosted, deskShowsSealed, statusOf;

/// Opens the Payment sent modal over the page.
///
/// [txId] finds the payment's row in the wallet's list (its slate does when [sent], the row as
/// the send returned it, has one); [sent] stands in until the list has the row. [amount] is
/// the amount as sent. [name] is the contact it went to; without one [address] is shown short.
/// [method] and [methodIcon] say how it travelled. The mark is the epic1 mark on a plain tile
/// for an [epic1Link], else [mark] (the method's own glyph), else the tone's tick.
///
/// Posted to the network, the modal has nothing left to do: after [sentMoveDwell] it fades and
/// Activity opens on the payment, as View in Activity does. A key or a press on the modal keeps
/// it until it is closed; the pointer moving over it makes it wait.
Future<void> showPaymentSent(
  BuildContext context, {
  required int txId,
  required int amount,
  required String method,
  Tx? sent,
  String? name,
  String? address,
  IconData? methodIcon,
  IconData? mark,
  bool epic1Link = false,
  bool delivered = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  return navigator.push<void>(
    _SentRoute(
      context: context,
      barrierColor: context.dc.scrim,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      builder: (_) => _PaymentSent(
        txId: txId,
        amount: amount,
        method: method,
        sent: sent,
        name: name,
        address: address,
        methodIcon: methodIcon,
        mark: mark,
        epic1Link: epic1Link,
        delivered: delivered,
      ),
    ),
  );
}

/// The modal's route, as [showEDialog] opens one; it can leave slower than it closes.
class _SentRoute extends DialogRoute<void> {
  _SentRoute({required super.context, required super.builder, super.barrierColor, super.themes});

  /// The fade out takes [time] from now on.
  void leaveIn(Duration time) => controller?.reverseDuration = time;
}

class _PaymentSent extends ConsumerStatefulWidget {
  const _PaymentSent({
    required this.txId,
    required this.amount,
    required this.method,
    required this.sent,
    required this.name,
    required this.address,
    required this.methodIcon,
    required this.mark,
    required this.epic1Link,
    required this.delivered,
  });

  final int txId;
  final int amount;
  final String method;
  final Tx? sent;
  final String? name;
  final String? address;
  final IconData? methodIcon;
  final IconData? mark;
  final bool epic1Link;

  /// False when the call said that no server took it; its row, once listed, says how it stands.
  final bool delivered;

  @override
  ConsumerState<_PaymentSent> createState() => _PaymentSentState();
}

class _PaymentSentState extends ConsumerState<_PaymentSent> with SingleTickerProviderStateMixin {
  late final SentMove _move = SentMove(_leave, vsync: this);

  int get txId => widget.txId;
  int get amount => widget.amount;
  String get method => widget.method;
  Tx? get sent => widget.sent;
  String? get name => widget.name;
  String? get address => widget.address;
  IconData? get methodIcon => widget.methodIcon;
  IconData? get mark => widget.mark;
  bool get epic1Link => widget.epic1Link;

  /// The payment as the wallet lists it now; [sent] until the list has it.
  Tx? _row(List<Tx>? txs) {
    final slate = sent?.slateId ?? '';
    return txs?.where((t) => slate.isNotEmpty ? t.slateId == slate : t.id == txId).firstOrNull ?? sent;
  }

  static bool _posted(Tx? tx) => tx != null && PayFacts.of(tx).posted;

  @override
  void initState() {
    super.initState();
    _move.posted = _posted(_row(ref.read(deskProvider).txs));
    ref.listenManual(deskProvider.select((s) => s.txs), (_, txs) => _move.posted = _posted(_row(txs)));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A screen reader reads the modal at its own pace: it stays.
    _move.enabled = !MediaQuery.accessibleNavigationOf(context);
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  /// The move: the modal fades, slower than it closes, over Activity open on the payment.
  void _leave() {
    if (!mounted) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) return;
    if (route is _SentRoute) route.leaveIn(MediaQuery.disableAnimationsOf(context) ? Duration.zero : Dur.slow);
    final nav = ref.read(deskNavProvider.notifier);
    Navigator.of(context).pop();
    nav.go(DeskRoute.activity, txId);
  }

  /// The tile beside an address: the epic1 mark or the method's glyph.
  Widget _tile(DeskColors c) => epic1Link
      ? Epic1Face(size: 36.u)
      : GlyphTile(
          size: 36.u,
          child: Icon(methodIcon, size: Ctl.icon, color: c.accentText),
        );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    final nav = ref.read(deskNavProvider.notifier);
    // The payment as the wallet lists it now, so the line moves on its own.
    final live = _row(ref.watch(deskProvider.select((s) => s.txs)));
    // The node refused the post: the modal says so, as the row does.
    final refused = live != null && deskShowsNotPosted(live);
    // Not delivered, or not known to be: the row's word, never Payment sent.
    final unsent = live == null ? !widget.delivered : live.state == TxState.waitingRecipient && live.canSendAgain;
    final cancelled = live?.state == TxState.cancelled;
    // Pressed again while the modal closes: the page under it stays.
    bool close() {
      if (ModalRoute.of(context)?.isCurrent != true) return false;
      Navigator.of(context).pop();
      return true;
    }

    final dialog = EDialog(
      key: const ValueKey('payment-sent'),
      tone: refused || unsent ? ETone.warn : (cancelled ? ETone.neutral : ETone.ok),
      icon: mark,
      epic1Mark: epic1Link,
      title: refused
          ? notPostedTitle(l, live.nodePost, other: l.deskSlotNotPosted)
          : unsent
          ? (live == null ? l.deskTxSendUnconfirmed : statusOf(l, live).$1)
          : cancelled
          ? l.deskE1Cancelled
          : l.deskPaySentTitle,
      description: refused
          ? notPostedText(l, live.nodePost, pays: true)
          : unsent
          ? l.txDetailsNotDeliveredBody
          : cancelled
          ? null
          : l.deskPaySentBody,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(Sp.x4),
            decoration: panelBox(c),
            child: Row(
              children: [
                if (name != null) EAvatar(name!, size: 36.u) else _tile(c),
                SizedBox(width: Sp.x3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (name != null)
                        Text(name!, style: ts.strong, maxLines: 1, overflow: TextOverflow.ellipsis)
                      else if (address != null)
                        epic1Link ? Epic1ShortAddress(address!, compact: true) : EShortAddress(address!, style: ts.mono(size: Fs.sm, color: c.text)),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (methodIcon != null) ...[Icon(methodIcon, size: Ctl.iconSm, color: c.dim), SizedBox(width: Sp.x1)],
                          Flexible(child: Text(method, style: ts.small, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: Sp.x3),
                EMoney(-amount, sign: true, color: c.txSent, size: Fs.lg),
              ],
            ),
          ),
          SizedBox(height: Sp.x4),
          if (live != null || !unsent) _Now(tx: live, name: name),
          if (live != null && deskShowsSealed(ref, live)) ...[
            SizedBox(height: Sp.x3),
            Center(
              child: Container(
                key: epic1SealedKey,
                padding: EdgeInsets.symmetric(horizontal: Sp.x3, vertical: Sp.x1),
                decoration: BoxDecoration(color: c.okSoft, borderRadius: BorderRadius.circular(Rad.sm)),
                child: const SealedWithEpic1(),
              ),
            ),
          ],
        ],
      ),
      actions: [
        DeskSentMoveButton(
          key: const ValueKey('payment-sent-activity'),
          semanticsId: TrustIds.sendSentActivity,
          move: _move,
          label: l.deskSendViewTx,
          onPressed: () {
            if (close()) nav.go(DeskRoute.activity, txId);
          },
        ),
        EButton.primary(key: const ValueKey('payment-sent-done'), semanticsId: TrustIds.sendSentDone, label: l.commonDone, autofocus: true, onPressed: close),
      ],
    );
    return SentMoveScope(move: _move, child: dialog);
  }
}

/// View in Activity, with the sign that the page is about to go there ([SentMoveCue]): the
/// Payment sent modal's and the Finalize page's.
class DeskSentMoveButton extends StatelessWidget implements EButtonOf {
  const DeskSentMoveButton({super.key, required this.move, required this.label, required this.onPressed, this.semanticsId});

  final SentMove move;
  final String label;
  final VoidCallback onPressed;
  final String? semanticsId;

  @override
  EButton button(BuildContext context) => EButton(semanticsId: semanticsId, label: label, onPressed: onPressed);

  @override
  Widget build(BuildContext context) => SentMoveCue(move: move, color: deskSentMoveWash(context), radius: Rad.sm, child: button(context));
}

/// The wash of a [SentMoveCue] on a desktop button: the text colour, thin.
Color deskSentMoveWash(BuildContext context) => context.dc.text.withValues(alpha: 0.1);

/// Where the payment stands, in one line that follows its row: a spinner while it is under
/// way, a tick once it completed, the row's own status word when it ended or went wrong.
class _Now extends StatelessWidget {
  const _Now({required this.tx, required this.name});

  /// The payment's row; null until the list has it.
  final Tx? tx;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.dc;
    final t = tx;
    final waiting = name == null ? l.deskPaySentWaiting : l.sendTrackWaitingFor(name!);
    final done = t?.state == TxState.confirmed;
    final (String words, bool busy) = switch (t) {
      null => (waiting, true),
      _ when done => (l.deskTxStepSpendable, false),
      Tx(state: TxState.waitingRecipient, canSendAgain: false) => (waiting, true),
      // No block has it yet: posted, never "Confirming 0".
      final Tx p when (p.state == TxState.posted || p.state == TxState.confirming) && p.confirmations <= 0 && PayFacts.of(p).posted => (l.deskPaySentPosted, true),
      // The row's word; under way when the row counts it so.
      final Tx p => switch (statusOf(l, p)) {
        (final word, final tone) => (word, tone == ETone.info),
      },
    };
    return Semantics(
      liveRegion: true,
      child: Row(
        key: const ValueKey('payment-sent-now'),
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (busy) ...[ESpinner(size: 14.u, color: c.info), SizedBox(width: Sp.x2)],
          if (done) ...[Icon(EIcons.check, size: Ctl.iconSm, color: c.ok), SizedBox(width: Sp.x2)],
          Flexible(child: Text(words, style: context.ts.body, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

/// The seal glyph, then "Sealed with" and the epic1 logo, in the ok colour: the line on a
/// link's Send form and the pill of the Payment sent modal.
class SealedWithEpic1 extends StatelessWidget {
  const SealedWithEpic1({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(EIcons.sealed, size: Ctl.iconSm, color: c.ok),
        SizedBox(width: Sp.x2),
        Epic1Text(context.l10n.deskE1Sealed, style: context.ts.body.copyWith(color: c.ok, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
