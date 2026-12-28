// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../cancel_final.dart' show CancelResult, cancelAsked, neededFeeOf;
import '../../../errors.dart' show leftWaiting;
import '../../../network_gate.dart' show NetBlocked, PlainHttpOffWithTor;
import '../../../wallet/approval.dart';
import '../../app/payment_outcome.dart';
import '../../data/desk_errors.dart' show deskErrorText;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import 'cancel_note.dart' show showCancelAnswerToast;
import 'tx_detail.dart' show confirmDeskRecover;

/// Where a Split or Consolidate dialog is.
enum SelfSendPhase { choose, posting, done, notPosted, failed, unclear }

/// Why a split or a consolidation that failed with [error] may still stand, so that it is not
/// offered again; null when nothing went out. Of an error nobody knows, nothing tells.
String? _unclearText(Object error, AppLocalizations l) => switch (error) {
  DeskError() => leftWaiting(error) ? deskErrorText(error, l) : null,
  NetBlocked() || PlainHttpOffWithTor() => null,
  _ => l.deskSendNotConfirmed,
};

/// Opens a dialog at a phase with made-up figures (the screenshot tour).
class SelfSendShot {
  const SelfSendShot(this.phase, {this.outputs = 4, this.txId = 44});

  final SelfSendPhase phase;
  final int outputs;

  /// The send [SelfSendPhase.notPosted] posts again or cancels.
  final int txId;
}

/// Split outputs: asks how many, shows the fee, posts it. Returns when closed; the
/// caller reloads the outputs and the balance.
Future<void> showSplitDialog(BuildContext context, {SelfSendShot? shot}) =>
    showEDialog<void>(context, dismissible: false, builder: (_) => _SelfSendDialog(split: true, shot: shot));

/// Consolidate outputs. [spendableCount] of 1 shows why there is nothing to do.
Future<void> showConsolidateDialog(BuildContext context, {int? spendableCount, SelfSendShot? shot}) => showEDialog<void>(
  context,
  dismissible: false,
  builder: (_) => spendableCount == 1 ? const _NothingToConsolidate() : _SelfSendDialog(split: false, shot: shot),
);

/// Each split output must be at least this.
const int _minEach = nanoPerEpic ~/ 2;

/// [template] with its numbered markers (\u0001, \u0002, ...) replaced by the bold [parts]: the
/// translated sentence decides where each one goes.
List<InlineSpan> _marked(String template, List<String> parts, TextStyle bold) {
  final spans = <InlineSpan>[];
  var from = 0;
  for (final m in RegExp('[\u0001-\u0009]').allMatches(template)) {
    if (m.start > from) spans.add(TextSpan(text: template.substring(from, m.start)));
    spans.add(TextSpan(text: parts[template.codeUnitAt(m.start) - 1], style: bold));
    from = m.end;
  }
  if (from < template.length) spans.add(TextSpan(text: template.substring(from)));
  return spans;
}

class _SelfSendDialog extends ConsumerStatefulWidget {
  const _SelfSendDialog({required this.split, this.shot});

  final bool split;
  final SelfSendShot? shot;

  @override
  ConsumerState<_SelfSendDialog> createState() => _SelfSendDialogState();
}

class _SelfSendDialogState extends ConsumerState<_SelfSendDialog> {
  late int _n = widget.shot?.outputs ?? 4;
  SendEstimate? _est;
  bool _estNothing = false;
  String? _estErrorText;
  bool _notEnough = false;
  bool _estimating = true;
  late SelfSendPhase _phase = widget.shot?.phase ?? SelfSendPhase.choose;
  SelfSend? _sent;
  late int? _txId = widget.shot?.phase == SelfSendPhase.notPosted ? widget.shot!.txId : null;

  /// The node gave no answer to the latest post, so it may have taken it.
  bool _silent = false;
  bool _goNothing = false;
  String? _errorText;
  bool _busy = false;
  Timer? _debounce;
  int _asked = 0;

  /// One dialog makes one transaction, however often its button is pressed.
  final _approvals = Approvals();

  bool get _split => widget.split;

  int get _count => _split ? _n : 1;

  @override
  void initState() {
    super.initState();
    _estimate();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _estimate() async {
    final ask = ++_asked;
    setState(() => _estimating = true);
    final api = ref.read(deskApiProvider);
    try {
      final e = await (_split ? api.estimateSplit(_n) : api.estimateConsolidate());
      if (!mounted || ask != _asked) return;
      setState(() {
        _est = e;
        _estNothing = false;
        _notEnough = false;
        _estimating = false;
      });
    } on Object catch (e) {
      if (!mounted || ask != _asked) return;
      final shown = deskErrorText(e, context.l10n);
      setState(() {
        _est = null;
        _estNothing = e is DeskError && e.nothingToMerge;
        _estErrorText = shown;
        _notEnough = e is DeskError && e.notEnoughFunds;
        _estimating = false;
      });
    }
  }

  void _setN(int n) {
    if (n == _n) return;
    // Go waits for the new count's estimate; one still on its way for the old count is dropped.
    _asked++;
    setState(() {
      _n = n;
      _errorText = null;
      _estimating = true;
    });
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 150), _estimate);
  }

  /// About each new output: what the spent ones hold less the fee, shared out.
  int? get _each => _est == null ? null : (_est!.locked - _est!.fee) ~/ _count;

  bool get _tooSmall => _notEnough || (_split && _each != null && _each! < _minEach);

  /// LEPIC found fewer than two spendable outputs: nothing to merge, not an error.
  bool get _nothing => !_split && (_estNothing || _goNothing);

  bool get _canGo => _phase == SelfSendPhase.choose && _est != null && !_tooSmall && !_estimating;

  /// Enter (the numpad's too) confirms from anywhere in the dialog but a button: the focused one takes it. A held
  /// Enter (the one that opened the dialog) sends nothing.
  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    final enter = [LogicalKeyboardKey.enter, LogicalKeyboardKey.numpadEnter].any((k) => SingleActivator(k, includeRepeats: false).accepts(e, HardwareKeyboard.instance));
    if (!enter) return KeyEventResult.ignored;
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused != null && Actions.maybeFind<ActivateIntent>(focused) != null) return KeyEventResult.ignored;
    if (_canGo) _go();
    return KeyEventResult.handled;
  }

  Future<void> _go() async {
    if (!_canGo) return;
    setState(() {
      _phase = SelfSendPhase.posting;
      _errorText = null;
      _busy = true;
    });
    final approval = _approvals.give('', maxFee: BigInt.from(_est!.fee));
    final api = ref.read(deskApiProvider);
    final outcome = ref.read(deskPaymentOutcomeProvider.notifier).begin();
    try {
      final s = await (_split ? api.splitOutputs(_n, approval: approval) : api.consolidateOutputs(approval: approval));
      if (!outcome.pageTells(mounted)) {
        outcome.tell((l) => (title: _split ? l.deskOutSplitPosted : l.deskOutConsPosted, text: null, tone: ETone.ok), txId: s.txId);
      }
      if (!mounted) return;
      setState(() {
        _sent = s;
        _phase = SelfSendPhase.done;
      });
    } on DeskError catch (e) {
      if (!outcome.pageTells(mounted)) _tellNotDone(outcome, e);
      if (!mounted) return;
      setState(() {
        if (e.notPostedTx != null) {
          _txId = e.notPostedTx;
          _silent = e.nodeUnreachable;
          _phase = SelfSendPhase.notPosted;
        } else {
          _notDone(e);
        }
      });
    } on Object catch (e) {
      if (!outcome.pageTells(mounted)) _tellNotDone(outcome, e);
      if (!mounted) return;
      setState(() => _notDone(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _notDone(Object error) {
    final l = context.l10n;
    final unclear = _unclearText(error, l);
    _goNothing = error is DeskError && error.nothingToMerge;
    _errorText = unclear ?? deskErrorText(error, l);
    if (neededFeeOf(error) case final fee?) {
      _est = _est?.atFee(fee.toInt());
      _phase = SelfSendPhase.choose;
      return;
    }
    _phase = unclear == null ? SelfSendPhase.failed : SelfSendPhase.unclear;
  }

  void _viewActivity() {
    final nav = ref.read(deskNavProvider.notifier);
    Navigator.of(context).pop();
    nav.go(DeskRoute.activity);
  }

  ({String title, String text}) _notPosted(AppLocalizations l, {required bool silent}) => silent
      ? (title: l.txStatusNodeSilent, text: l.txDetailsNodeSilentIncoming)
      : (title: l.deskOutNotPostedTitle, text: _split ? l.deskOutNotPostedSplit : l.deskOutNotPostedCons);

  /// Tells that the split or the consolidation failed with [error], this dialog gone.
  void _tellNotDone(DeskPaymentOutcome outcome, Object error) {
    if (error is DeskError && error.notPostedTx != null) {
      outcome.tell(
        (l) {
          final (:title, :text) = _notPosted(l, silent: error.nodeUnreachable);
          return (title: title, text: text, tone: ETone.warn);
        },
        txId: error.notPostedTx,
      );
    } else if (_unclearText(error, englishStrings) != null) {
      outcome.failed((l) => _unclearText(error, l)!, inActivity: true);
    } else {
      outcome.tell((l) => (title: l.deskOutNotDoneTitle, text: l.deskOutNotDoneText(deskErrorText(error, l)), tone: ETone.risk), inActivity: false);
    }
  }

  Future<void> _repost() async {
    final id = _txId;
    if (id == null) return;
    final outcome = ref.read(deskPaymentOutcomeProvider.notifier).begin();
    setState(() => _busy = true);
    try {
      await ref.read(deskApiProvider).repostTx(id);
      if (!outcome.pageTells(mounted)) {
        outcome.tell((l) => (title: _split ? l.deskOutSplitPosted : l.deskOutConsPosted, text: null, tone: ETone.ok), txId: id);
      }
      if (mounted) setState(() => _phase = SelfSendPhase.done);
    } on Object catch (e) {
      final silent = e is DeskError && e.nodeUnreachable;
      String title(AppLocalizations l) => silent ? l.txStatusNodeSilent : l.deskOutToastNotPosted;
      if (!outcome.pageTells(mounted)) {
        outcome.tell((l) => (title: title(l), text: deskErrorText(e, l), tone: ETone.risk), txId: id);
      } else if (mounted) {
        setState(() => _silent = silent);
        showEToast(context, title(context.l10n), text: deskErrorText(e, context.l10n), tone: ETone.risk);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The payment page's cancel ([cancelAsked]): a post that failed may still have reached the
  /// node, so the core can answer that only a spend back ends it, and Recover coins asks first.
  Future<void> _cancelIt() async {
    final id = _txId;
    if (id == null) return;
    setState(() => _busy = true);
    final n = ref.read(deskProvider.notifier);
    final CancelResult result;
    try {
      result = await cancelAsked(
        cancel: () => n.cancelTx(id),
        confirmSpendBack: () async {
          // No busy button under the dialog.
          setState(() => _busy = false);
          final yes = await confirmDeskRecover(context, ref, id) && mounted;
          if (mounted) setState(() => _busy = yes);
          return yes;
        },
        spendBack: () => n.recoverTx(id),
      );
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showEToast(context, context.l10n.deskOutToastNotCancelled, text: deskErrorText(e, context.l10n), tone: ETone.risk);
      return;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (result == CancelResult.keptOpen) return;
    // Cancelled closes the dialog; any other answer is said in its own words, then closes it.
    if (result != CancelResult.cancelled) showCancelAnswerToast(context, result);
    Navigator.of(context).pop();
  }

  String _e4(int nano) => formatEpicL(context.l10n, nano, decimals: 4);

  @override
  Widget build(BuildContext context) {
    final ts = context.ts;
    final c = context.dc;
    final l = context.l10n;
    final blocks = deskMinConfirmations(ref);
    final e = _est;
    final each = _each;
    final bold = TextStyle(color: c.text, fontWeight: FontWeight.w600);

    final paragraph = e == null
        ? null
        : Text.rich(
            TextSpan(
              children: _split
                  ? _marked(l.deskOutSplitDialogText('\u0001', '\u0002', blocks), [l.deskOutSplitSpentPart(e.inputCount, formatEpicL(l, e.locked)), l.deskOutSplitMadePart(_n, _e4(each!))], bold)
                  : _marked(l.deskOutConsDialogText('\u0001', '\u0002', blocks), [l.deskOutSplitSpentPart(e.inputCount, formatEpicL(l, e.locked)), l.deskOutConsMadePart(formatEpicL(l, e.locked - e.fee))], bold),
            ),
            style: ts.bodyDim,
          );

    final facts = e == null
        ? null
        : EFacts([
            (l.deskOutFactFee, Text(epicTextL(l, e.fee))),
            if (_split) (l.deskOutFactEach, Text(l.deskOutFactAbout(_e4(each!)))),
            (l.deskOutFactLocked, Text(l.deskOutFactLockedValue(formatEpicL(l, e.locked), blocks))),
          ]);

    final List<Widget> body;
    final List<Widget> actions;
    if (_nothing && (_phase == SelfSendPhase.choose || _phase == SelfSendPhase.failed)) {
      return const _NothingToConsolidate(several: true);
    }
    switch (_phase) {
      case SelfSendPhase.choose:
        body = [
          ?paragraph,
          if (_split) ...[
            SizedBox(height: Sp.x4),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text(l.deskOutMakeLabel, style: ts.strong), Text(l.deskOutMakeRange, style: ts.small)],
                  ),
                ),
                EStepper(value: _n, min: 2, max: 10, onChanged: _setN, label: l.deskOutMakeLabel),
              ],
            ),
          ],
          SizedBox(height: Sp.x3),
          if (facts != null)
            facts
          else if (_estimating)
            Row(children: [const ESpinner(), SizedBox(width: Sp.x3), Text(l.deskOutFeeWorking, style: ts.bodyDim)])
          else if (!_notEnough && !_nothing)
            ENotice(title: l.deskOutNoEstimate, text: _estErrorText, tone: ETone.risk),
          if (_errorText case final changed?) ...[SizedBox(height: Sp.x3), ENotice(tone: ETone.warn, title: changed)],
          if (_tooSmall) ...[
            SizedBox(height: Sp.x2),
            Semantics(
              liveRegion: true,
              child: Text(_split ? l.deskOutEachMin : l.deskOutNotEnoughFee, style: ts.small.copyWith(color: c.warn)),
            ),
          ],
        ];
        actions = [
          EButton(label: l.commonCancel, onPressed: () => Navigator.of(context).pop()),
          EButton.primary(
            label: _split ? l.deskOutSplitInto(_n) : l.deskOutConsolidateButton,
            icon: _split ? EIcons.split : EIcons.merge,
            onPressed: _canGo ? _go : null,
          ),
        ];
      case SelfSendPhase.posting:
        body = [
          if (paragraph != null) ...[paragraph, SizedBox(height: Sp.x3)],
          Semantics(
            liveRegion: true,
            child: Row(
              children: [
                const ESpinner(),
                SizedBox(width: Sp.x3),
                Expanded(child: Text(_split ? l.deskOutPostingSplit : l.deskOutPostingCons, style: ts.body)),
              ],
            ),
          ),
        ];
        actions = const [];
      case SelfSendPhase.done:
        final n = _sent?.outputCount ?? _count;
        // The split's outputs share what was spent less the fee; a consolidate makes one.
        final perOne = e == null ? (_sent?.amount ?? 0) : (e.locked - e.fee) ~/ n;
        body = [
          ENotice(
            tone: ETone.ok,
            icon: EIcons.okCircle,
            title: _split ? l.deskOutSplitPosted : l.deskOutConsPosted,
            text: _split ? l.deskOutSplitDoneText(n, _e4(perOne), blocks) : l.deskOutConsDoneText(formatEpicL(l, perOne), blocks),
          ),
        ];
        actions = [EButton(label: l.commonDone, onPressed: () => Navigator.of(context).pop())];
      case SelfSendPhase.notPosted:
        final (:title, :text) = _notPosted(l, silent: _silent);
        body = [ENotice(tone: ETone.risk, title: title, text: text)];
        actions = [
          EButton(label: _split ? l.deskOutCancelSplit : l.deskOutCancelCons, kind: EBtnKind.danger, onPressed: _busy ? null : _cancelIt),
          EButton.primary(label: l.deskOutPostAgain, icon: EIcons.refresh, busy: _busy, onPressed: _busy ? null : _repost),
        ];
      case SelfSendPhase.failed:
        body = [ENotice(tone: ETone.risk, title: l.deskOutNotDoneTitle, text: l.deskOutNotDoneText(_errorText ?? l.deskOutSomethingWrong))];
        actions = [
          EButton(label: l.commonClose, onPressed: () => Navigator.of(context).pop()),
          EButton.primary(
            label: l.deskOutTryAgain,
            onPressed: () {
              setState(() {
                _phase = SelfSendPhase.choose;
                _errorText = null;
              });
              _estimate();
            },
          ),
        ];
      case SelfSendPhase.unclear:
        body = [ENotice(tone: ETone.risk, title: _errorText ?? l.deskSendNotConfirmed)];
        actions = [
          EButton(label: l.commonClose, onPressed: () => Navigator.of(context).pop()),
          EButton.primary(label: l.deskFinViewActivity, onPressed: _viewActivity),
        ];
    }

    final busy = _phase == SelfSendPhase.posting || _busy;
    return PopScope(
      canPop: !busy,
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: EDialog(
          title: _split ? l.deskOutSplitDialogTitle : l.deskOutConsDialogTitle,
          icon: _split ? EIcons.split : EIcons.merge,
          description: switch (_phase) {
            SelfSendPhase.posting => l.deskOutPostingDesc,
            SelfSendPhase.done => l.deskOutDoneDesc,
            _ => _split ? l.deskOutSplitDesc : l.deskOutConsDesc,
          },
          dismissible: !busy,
          size: DialogWidth.standard,
          body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: body),
          actions: actions,
        ),
      ),
    );
  }
}

class _NothingToConsolidate extends StatelessWidget {
  const _NothingToConsolidate({this.several = false});

  /// Said by the wallet core (fewer than two spendable), not counted here (one).
  final bool several;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final l = context.l10n;
    return EDialog(
      title: l.deskOutConsDialogTitle,
      icon: EIcons.merge,
      size: DialogWidth.standard,
      body: Text.rich(
        TextSpan(
          children: _marked(l.deskOutNothingText('\u0001'), [several ? l.deskOutWhatFewer : l.deskOutWhatOne], TextStyle(color: c.text, fontWeight: FontWeight.w600)),
        ),
        style: context.ts.bodyDim,
      ),
      actions: [EButton(label: l.commonDone, onPressed: () => Navigator.of(context).pop())],
    );
  }
}

/// A whole number from [min] to [max]: − and + buttons around an editable value. Arrow keys
/// step, Home and End jump to the ends. Screen readers get a group of its own (nothing merges into
/// the row around it) holding the − button, the number field (label, value, increase and decrease)
/// and the + button side by side: the value is the field's own text, readable through UI Automation.
class EStepper extends StatefulWidget {
  const EStepper({super.key, required this.value, required this.min, required this.max, required this.onChanged, required this.label, this.fewerLabel, this.moreLabel, this.fewerId, this.moreId, this.valueId});

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final String label;

  /// The − and + buttons' names; "Fewer" and "More" when null.
  final String? fewerLabel;
  final String? moreLabel;

  /// The stable test id for the − and + buttons (`TrustIds`, lib/src/trust_ids.dart).
  final String? fewerId;
  final String? moreId;

  /// The same for the number field.
  final String? valueId;

  @override
  State<EStepper> createState() => _EStepperState();
}

class _EStepperState extends State<EStepper> {
  late final _text = TextEditingController(text: '${widget.value}');

  @override
  void didUpdateWidget(EStepper old) {
    super.didUpdateWidget(old);
    if (int.tryParse(_text.text) != widget.value) _text.text = '${widget.value}';
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _set(int v) => widget.onChanged(v.clamp(widget.min, widget.max));

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    final v = widget.value;
    if (k == LogicalKeyboardKey.arrowUp || k == LogicalKeyboardKey.arrowRight) {
      _set(v + 1);
    } else if (k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.arrowLeft) {
      _set(v - 1);
    } else if (k == LogicalKeyboardKey.home) {
      _set(widget.min);
    } else if (k == LogicalKeyboardKey.end) {
      _set(widget.max);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.value;
    final l = context.l10n;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _key,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            EIconButton(semanticsId: widget.fewerId, icon: Icons.remove, label: widget.fewerLabel ?? l.deskOutStepperFewer, tabStop: false, onPressed: v > widget.min ? () => _set(v - 1) : null),
            SizedBox(width: Sp.x1),
            SizedBox(
              width: 52.u,
              child: Semantics(
                container: true,
                increasedValue: '${(v + 1).clamp(widget.min, widget.max)}',
                decreasedValue: '${(v - 1).clamp(widget.min, widget.max)}',
                onIncrease: v < widget.max ? () => _set(v + 1) : null,
                onDecrease: v > widget.min ? () => _set(v - 1) : null,
                child: EInput(
                  semanticsId: widget.valueId,
                  controller: _text,
                  mono: true,
                  semanticLabel: widget.label,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
                  onChanged: (t) {
                    final n = int.tryParse(t);
                    if (n != null && n >= widget.min && n <= widget.max) widget.onChanged(n);
                  },
                ),
              ),
            ),
            SizedBox(width: Sp.x1),
            EIconButton(semanticsId: widget.moreId, icon: Icons.add, label: widget.moreLabel ?? l.deskOutStepperMore, tabStop: false, onPressed: v < widget.max ? () => _set(v + 1) : null),
          ],
        ),
      ),
    );
  }
}
