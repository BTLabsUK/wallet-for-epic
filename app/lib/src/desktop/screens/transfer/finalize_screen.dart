// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show Clipboard;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../network_gate.dart' show NetGate;
import '../../../ui/sent_move.dart';
import '../../data/api.dart' show DeskWalletApi;
import '../../data/files.dart';
import '../../data/net_mode_view.dart';
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import 'file_panels.dart';
import '../scan/desk_scan.dart' show DeskPasted, DeskScanned;
import 'finished_payment.dart' show FinishedNotPostedPanel;
import 'payment_sent.dart' show DeskSentMoveButton;
import 'qr_payment.dart';
import 'tx_files_card.dart' show postedSlateIds;

/// Argument of the Finalize route: [done] opens on the posted transaction, [error] on a
/// refused file.
class FinalizeArgs {
  const FinalizeArgs({this.done = false, this.error, this.text, this.file, this.finishedTx});

  final bool done;

  /// Opens on "Finished, not posted" for this payment (finalized under Kill switch).
  final Tx? finishedTx;
  final FinalizeError? error;

  /// An answer's text pasted into Send: finalized at once, as a chosen file is.
  final String? text;

  /// A response file chosen on the Sign screen: finalized at once, as one chosen here is.
  final String? file;
}

/// Why a response file was not finalized.
enum FinalizeError {
  wrongType,
  unreadable,
  failed,
  notPosted;

  String title(AppLocalizations l) => switch (this) {
    wrongType => l.deskFinWrongType,
    unreadable => l.deskFinUnreadable,
    failed => l.deskFinFailed,
    notPosted => l.deskFinNotPosted,
  };

  String text(AppLocalizations l) => switch (this) {
    wrongType => l.deskFinWrongTypeText,
    unreadable => l.deskFinUnreadableText,
    failed => l.deskFinFailedText,
    notPosted => l.deskFinNotPostedText,
  };
}

/// A refusal of a request's answer (DESIGN §3.4), shown in its own words.
bool _requestRefusal(DeskError e) => {
  englishStrings.reqAnswerUnknown,
  englishStrings.reqFileEnded,
  englishStrings.reqFileAlreadyPaid,
}.contains(e.message);

class FinalizeScreen extends ConsumerStatefulWidget {
  const FinalizeScreen({super.key, this.arg});

  final Object? arg;

  @override
  ConsumerState<FinalizeScreen> createState() => _FinalizeScreenState();
}

class _FinalizeScreenState extends ConsumerState<FinalizeScreen> with SingleTickerProviderStateMixin {
  bool _busy = false;
  bool _done = false;
  int _txId = 38;
  FinalizeError? _error;

  /// The wallet's own reason, under a failed finalize (an answer to a request that ended).
  DeskError? _detail;

  /// The posted transaction, when it finished one of this wallet's requests.
  Tx? _request;

  /// The payment finalized under Kill switch: finished, not posted ([FinishedNotPostedPanel]).
  Tx? _cold;

  /// The node has not accepted the finalized payment yet: the result reads Posting.
  bool _posting = false;

  /// The response was finalized before: the wallet gave back a payment posted already.
  bool _before = false;

  /// A finalize that just posted moves on to the payment under Activity, as the Payment sent
  /// modal does ([SentMove]). Not a result the page was opened on.
  late final SentMove _move = SentMove(_toActivity, vsync: this);

  void _toActivity() {
    if (!mounted || !_done || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final nav = ref.read(deskNavProvider.notifier);
    if (ref.read(deskNavProvider).route == DeskRoute.finalize) nav.go(DeskRoute.activity, _txId);
  }

  /// Finalize another: back to the card.
  void _another() {
    _move.posted = false;
    setState(() => _done = false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A screen reader reads the result at its own pace: the page stays.
    _move.enabled = !MediaQuery.accessibleNavigationOf(context);
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final a = widget.arg;
    _done = a is FinalizeArgs && a.done;
    if (a is FinalizeArgs) _error = a.error;
    if (a is FinalizeArgs && a.finishedTx != null) {
      _done = true;
      _cold = a.finishedTx;
    }
    final text = a is FinalizeArgs ? a.text : null;
    final file = a is FinalizeArgs ? a.file : null;
    if (file != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_finalize((api) => api.finalizeFile(file)));
      });
    } else if (text != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_finalize((api) => api.finalizeText(text)));
      });
    }
  }

  Future<void> _retry() async {
    final last = _last;
    if (last == null) return _pick();
    await _finalize(last);
  }

  Future<void> _pick() async {
    final files = ref.read(deskFilesProvider);
    final path = files == null ? '26-11-30-f0e1d2c3-payment.tx.response' : await files.pickSlate(title: context.l10n.deskFinPickTitle);
    if (path == null || !mounted) return;
    await _finalize((api) => api.finalizeFile(path));
  }

  /// Scan QR: the reply to this wallet's payment or invoice as an animated code, or the text
  /// pasted in its place; both are finalized as pasted text.
  Future<void> _scan() async {
    final l = context.l10n;
    final got = await deskScanSlate(context, ref, title: l.qrScanReply, hint: l.deskQrAimReply, notSlate: (l) => l.qrScanNotReply);
    if (got == null || !mounted) return;
    final text = switch (got) {
      DeskScanned(:final value) => value,
      DeskPasted(:final text) => text,
    };
    await _finalize((api) => api.finalizeText(text));
  }

  /// Paste it as text: the reply's text from the clipboard, finalized as a scanned one is.
  Future<void> _paste() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim() ?? '';
    if (!mounted) return;
    if (text.isEmpty) {
      showEToast(context, context.l10n.deskFinPasteEmpty, tone: ETone.warn);
      return;
    }
    await _finalize((api) => api.finalizeText(text));
  }

  /// The last finalize, which Try again runs once more (a file picked again, or the same text).
  Future<Tx> Function(DeskWalletApi api)? _last;

  Future<void> _finalize(Future<Tx> Function(DeskWalletApi api) run) async {
    _last = run;
    _move.posted = false;
    setState(() {
      _busy = true;
      _error = null;
      _detail = null;
      _request = null;
      _cold = null;
      _before = false;
      _posting = false;
    });
    final api = ref.read(deskApiProvider);
    // The payments posted already, read before this finalize: a response finalized before comes
    // back as one of them, and the panel says so instead of announcing a new post.
    final posted = postedSlateIds(await api.transactions().then<List<Tx>?>((t) => t, onError: (_) => null));
    if (!mounted) return;
    try {
      final tx = await run(api);
      if (!mounted) return;
      // Kill switch finalizes without a node: the payment is finished, a device that is online
      // posts it.
      final cold = NetGate.killSwitch && tx.notPosted;
      setState(() {
        _txId = tx.id;
        _done = true;
        _request = tx.isInvoice && tx.direction == TxDirection.received ? tx : null;
        _cold = cold ? tx : null;
        _before = posted.contains(tx.slateId);
        // "Posted" only once this wallet saw the node accept; until then the Posting words.
        _posting = !cold && !tx.onNetwork;
      });
      final l = context.l10n;
      if (_posting) {
        showEToast(context, l.deskFinPosting, tone: ETone.info);
      } else if (!cold) {
        showEToast(context, _before ? l.deskTfAlreadyPosted : l.deskFinPosted, tone: ETone.ok);
      }
      // Posted: the page has nothing left to do. A new result counts afresh.
      _move
        ..again()
        ..posted = !cold && tx.onNetwork;
    } on DeskError catch (e) {
      if (mounted) {
        _detail = e;
        setState(() => _error = e.unreadable
            ? FinalizeError.unreadable
            : e.wrongType
            ? FinalizeError.wrongType
            : e.nodeUnreachable
            ? FinalizeError.notPosted
            : FinalizeError.failed);
      }
    } catch (_) {
      if (mounted) setState(() => _error = FinalizeError.unreadable);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = ref.read(deskNavProvider.notifier);
    final ts = context.ts;
    final l = context.l10n;
    // Offline on a node that is not local: the file still runs, through that node.
    final offlineNode = ref.watch(deskOfflineUsesNodeProvider);
    final notices = [
      if (offlineNode)
        ENotice(
          key: const ValueKey('file-offline-node'),
          title: l.advModeNodeOnly,
          text: l.netOfflineNodeHint,
          tone: ETone.info,
          icon: EIcons.info,
        ),
      if (_error != null)
        ENotice(
          title: _error!.title(l),
          // A refused answer to a request says why in the request's words (DESIGN §3.4), and
          // so does a file the wallet refused for a reason it names.
          text: _error == FinalizeError.failed && _detail != null && (_detail!.fileRefusalNamed || _requestRefusal(_detail!)) ? _detail!.text(l) : _error!.text(l),
          tone: ETone.risk,
          icon: EIcons.error,
          actions: [if (_error == FinalizeError.notPosted) EButton(label: l.deskFinTryAgain, icon: EIcons.refresh, size: EBtnSize.inline, onPressed: _busy ? null : _retry)],
        ),
    ];
    final doneText = _posting
        ? l.deskFinPostingText
        : _before
        ? l.deskFinPostedBeforeText
        : l.deskFinPostedText;
    void leave() => nav.canBack ? nav.back() : nav.go(DeskRoute.receive);
    return EPage(
      title: l.deskFinTitle,
      width: EPageWidth.narrow,
      onBack: leave,
      child: _done && _cold != null
          ? FinishedNotPostedPanel(
              tx: _cold!,
              actions: [
                EButton(label: l.deskFinAnother, icon: EIcons.fileUp, onPressed: () => setState(() => _done = false)),
                EButton(label: l.deskFinViewActivity, onPressed: () => nav.go(DeskRoute.activity, _txId)),
              ],
            )
          : _done
          ? SentMoveScope(
              move: _move,
              child: ResultPanel(
                title: _posting
                    ? l.deskFinPosting
                    : _before
                    ? l.deskTfAlreadyPosted
                    : l.deskFinPosted,
                text: _request == null ? doneText : '${l.slateIncomingRequestAnswer(formatEpicL(l, _request!.amount))} $doneText',
                actions: [
                  EButton.primary(label: l.deskFinAnother, icon: EIcons.fileUp, onPressed: _another),
                  DeskSentMoveButton(key: const ValueKey('finalize-activity'), move: _move, label: l.deskFinViewActivity, onPressed: () => nav.go(DeskRoute.activity, _txId)),
                ],
              ),
            )
          // Dlg-Finish-file: the card the canvas draws, standing on the page.
          : Align(
              alignment: AlignmentDirectional.topStart,
              child: EModalCard(
                width: 560.u,
                icon: EIcons.file,
                title: l.deskFinCardTitle,
                lead: l.deskFinCardLead,
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final n in notices) ...[n, SizedBox(height: Sp.x4)],
                    if (_busy)
                      SizedBox(
                        height: 120.u,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ESpinner(size: 20.u),
                            SizedBox(width: Sp.x3),
                            Text(l.deskFinBusy, style: ts.bodyDim),
                          ],
                        ),
                      )
                    else
                      EDropZone(title: l.deskFinChoose, onPick: _pick, button: false),
                    SizedBox(height: Sp.x3),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: Sp.x5,
                      runSpacing: Sp.x2,
                      children: [
                        ELink(key: const ValueKey('fin-scan'), label: l.deskFinScanLink, onPressed: _busy ? null : _scan),
                        ELink(key: const ValueKey('fin-paste'), label: l.deskFinPasteLink, onPressed: _busy ? null : _paste),
                      ],
                    ),
                  ],
                ),
                actions: [
                  EButton(label: l.commonCancel, onPressed: leave),
                  EButton.primary(label: l.deskFinChooseFile, onPressed: _busy ? null : _pick),
                ],
              ),
            ),
    );
  }
}
