// SPDX-License-Identifier: Apache-2.0
/// The phone's in-person screens: the form that makes a code, the code
/// waiting for its answer with the check question, the review of a scanned code, and the check
/// code shown after answering one.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../advanced.dart' show NetworkMode;
import '../../amount.dart';
import '../../cancel_final.dart' show CancelFinal, CancelResult, cancelAsked;
import '../../checkout_request.dart';
import '../../help/help_content.dart' show HelpAnchor;
import '../../epic1.dart';
import '../../errors.dart';
import '../../l10n.dart';
import '../../models.dart';
import '../../providers.dart';
import '../../settings.dart' show networkModeProvider;
import '../../qr_slate.dart' show QrFrames;
import '../../trust_ids.dart';
import '../../utf8_limit.dart';
import '../cancel_dialog.dart' show confirmRecoverCoins;
import '../common.dart';
import '../contacts_screen.dart' show LiveFieldError;
import '../fiat_amount_field.dart';
import '../first_payment/sent_moment.dart';
import '../kit/kit_corner_marks.dart';
import '../kit/kit_button.dart';
import '../kit/kit_copy.dart';
import '../kit/kit_group.dart';
import '../kit/kit_headers.dart';
import '../kit/kit_hero_amount.dart';
import '../kit/kit_icons.dart';
import '../kit/kit_kv.dart';
import '../kit/kit_step_strip.dart';
import '../kit/kit_tokens.dart';
import '../pin.dart';
import '../theme/logo_qr.dart';
import '../theme/tokens.dart';
import 'checkout_words.dart';
import 'in_person_logic.dart';
import 'in_person_online.dart';
import 'in_person_scan.dart';
import '../payment_pin.dart';
import '../pay_arrival.dart' show HoldsArrivals;

/// The keys of the in-person screens, for tests.
const Key inPersonAmountKey = ValueKey('in-person-amount');
const Key inPersonMessageKey = ValueKey('in-person-message');
const Key inPersonQrKey = ValueKey('in-person-qr');
const Key inPersonAnswerQrKey = ValueKey('in-person-answer-qr');
const Key inPersonCodeTextKey = ValueKey('in-person-code-text');
const Key inPersonCheckKey = ValueKey('in-person-check');

/// Asks the PIN of the open wallet (or its biometric copy) before [amount] is spent, unless
/// the wallet pays without the PIN ([skipsPaymentPin]). True once it checked out.
Future<bool> inPersonSpendGate(BuildContext context, WidgetRef ref, BigInt amount) async {
  final session = ref.read(sessionProvider);
  final config = ref.read(walletConfigProvider);
  if (session == null || config == null) return false;
  // Ask for PIN on payments off: the tap that made the code or paid was the confirm step.
  if (await skipsPaymentPin(ref)) return true;
  if (!context.mounted) return false;
  final vault = ref.read(vaultProvider);
  final l = context.l10n;
  final approved = await showPinSheet(
    context,
    title: l.paymentApproveTitle,
    reason: epicExact(l, amount),
    action: (pin) async {
      await vault.checkPin(session, config, pin);
      return true;
    },
  );
  return approved == true;
}

/// Makes a code of [stage] for [amount]: a send code asks the PIN first. Null when the PIN
/// was not given. Throws what the wallet refused.
Future<InPersonCodeMade?> makeInPersonCode(
  BuildContext context,
  WidgetRef ref,
  InPersonStage stage,
  BigInt amount,
  String? message,
) async {
  final wallet = ref.read(epic1Provider);
  if (wallet == null) return null;
  if (stage == InPersonStage.request) return wallet.inPersonRequest(amount: amount, message: message);
  if (!await inPersonSpendGate(context, ref, amount)) return null;
  return wallet.inPersonSend(amount: amount, minimumConfirmations: ref.read(countedConfirmationsProvider), message: message);
}

/// The page of an in-person screen: the flow header (a close mark),
/// the three-step strip when there is one, a thin progress line for [idle], and the body.
class _InPersonPage extends StatelessWidget {
  const _InPersonPage({
    required this.title,
    required this.children,
    this.bottom,
    this.idle,
    this.steps,
    this.current = 0,
  });

  final String title;
  final List<Widget> children;
  final Widget? bottom;
  final Widget? idle;
  final List<String>? steps;
  final int current;

  @override
  Widget build(BuildContext context) {
    final steps = this.steps;
    return SlotScaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KitFlowHeader(title: title, onLeading: () => Navigator.of(context).maybePop()),
            if (steps != null) KitStepStrip(labels: steps, current: current),
            ProgressSlot(idle: idle),
            Expanded(child: ScreenBody(bottom: bottom, children: children)),
          ],
        ),
      ),
    );
  }
}

/// The steps of a code this phone shows (a request, or a send code): show it, take the answer,
/// done.
List<String> _showSteps(AppLocalizations l) => [l.phoneStepPayShow, l.phoneStepPayScan, l.commonDone];

/// The steps of a code this phone scans: scan it, show the answer, done.
List<String> _answerSteps(AppLocalizations l) => [l.phoneStepRecvScan, l.phoneStepRecvShow, l.commonDone];

/// The amount of an in-person page, centred and big, as on the other payment pages.
class _InPersonAmount extends StatelessWidget {
  const _InPersonAmount(this.amount);

  final BigInt amount;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return KitHeroAmount(amount: epicFor(l, amount, surface: AmountSurface.exact, unit: false), unit: epicUnit);
  }
}

/// The one gold button at the foot of an in-person page; off while [busy] (the progress line
/// under the header shows the work).
class _GoButton extends StatelessWidget {
  const _GoButton({required this.label, required this.busy, required this.onPressed, required this.semanticsId});

  final String label;
  final bool busy;
  final VoidCallback? onPressed;
  final String semanticsId;

  @override
  Widget build(BuildContext context) =>
      KitButton(label: label, onPressed: busy ? null : onPressed, semanticsId: semanticsId);
}

/// The amount and message of a code to show: "Request in person" or "Pay in person".
class InPersonFormScreen extends ConsumerStatefulWidget {
  const InPersonFormScreen({super.key, required this.stage});

  final InPersonStage stage;

  @override
  ConsumerState<InPersonFormScreen> createState() => _InPersonFormScreenState();
}

class _InPersonFormScreenState extends ConsumerState<InPersonFormScreen> with FiatAmountField<InPersonFormScreen> {
  final _amount = TextEditingController();
  final _message = TextEditingController();
  String? _amountError;
  Object? _error;
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    _message.dispose();
    super.dispose();
  }

  /// The field's amount in atomic EPIC (the exact one kept over a unit switch); throws a
  /// [FormatException] for one that cannot be read.
  BigInt _read() =>
      keptAmount ??
      (fiatEntry
          ? fiatTextToAtomic(_amount.text)
          : parseEpic(
              normalizeAmountText(
                _amount.text,
                unit: 'epic',
                groupSeparator: NumberFormat.decimalPattern(context.l10n.localeName).symbols.GROUP_SEP,
              ),
            ));

  @override
  TextEditingController get amountController => _amount;

  @override
  BigInt? get typedAmount {
    if (_amount.text.trim().isEmpty) return null;
    try {
      final amount = _read();
      return amount == BigInt.zero ? null : amount;
    } on FormatException {
      return null;
    }
  }

  @override
  void fiatEntryChanged() => setState(() => _amountError = null);

  BigInt? _parse() {
    final l = context.l10n;
    try {
      final amount = _read();
      if (amount <= BigInt.zero) {
        setState(() => _amountError = l.sendAmountZero);
        return null;
      }
      return amount;
    } on FormatException catch (e) {
      setState(() => _amountError = describeError(l, e));
      return null;
    }
  }

  Future<void> _make() async {
    final amount = _parse();
    if (amount == null) return;
    final text = _message.text.trim();
    final message = text.isEmpty ? null : text;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final made = await makeInPersonCode(context, ref, widget.stage, amount, message);
      if (!mounted || made == null) return;
      final wallet = ref.read(epic1Provider);
      if (wallet == null) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => InPersonCodeScreen(
            watch: InPersonCodeWatch(wallet: wallet, stage: widget.stage, amount: amount, made: made, boosts: ref.read(sessionProvider)?.boosts),
            message: message,
          ),
        ),
      );
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final request = widget.stage == InPersonStage.request;
    final error = _error;
    final amountError = _amountError;
    return _InPersonPage(
      title: request ? l.deskIpRequestTitle : l.deskIpPayTitle,
      idle: _busy ? SlotProgress(label: l.deskIpMakeCode) : null,
      bottom: _GoButton(label: l.deskIpMakeCode, busy: _busy, onPressed: _make, semanticsId: TrustIds.txIpMake),
      children: [
        TextField(
          key: inPersonAmountKey,
          controller: _amount,
          autofocus: true,
          keyboardType: watchAmountKeyboard(),
          inputFormatters: watchAmountFormatters(),
          textInputAction: TextInputAction.next,
          // The fiat line follows every keystroke.
          onChanged: (_) => setState(() {
            keptAmount = null;
            _amountError = null;
          }),
          decoration: InputDecoration(
            labelText: l.sendAmountLabel(watchAmountUnit()),
            error: amountError == null ? null : LiveFieldError(amountError),
          ),
        ),
        // "≈ $12.40 [⇅ USD]": the amount in the other unit, and the switch, as on Send's keypad.
        ?watchFiatLine(context),
        const SizedBox(height: 16),
        TextField(
          key: inPersonMessageKey,
          controller: _message,
          inputFormatters: const [Utf8LengthLimiter(slateMessageMaxBytes)],
          buildCounter: (context, {required currentLength, required isFocused, maxLength}) => Text(
            l.sendMessageCounter(utf8Length(_message.text), slateMessageMaxBytes),
            style: KitType.rowSub.copyWith(color: context.tokens.dim),
          ),
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _busy ? null : _make(),
          decoration: InputDecoration(labelText: request ? l.requestMessageLabel : l.sendNoteLabel),
        ),
        if (error != null) ...[
          const SizedBox(height: 16),
          InlineNotice(level: NoticeLevel.error, text: describeError(l, error), liveRegion: true),
        ],
      ],
    );
  }
}

/// A code on screen: covered QR, its text with Copy and its expiry, then the check question
/// once the other phone answered, and how it ended.
class InPersonCodeScreen extends ConsumerStatefulWidget {
  const InPersonCodeScreen({super.key, required this.watch, this.message});

  /// The code and its answers; the screen disposes it.
  final InPersonCodeWatch watch;

  /// The message signed into the code, as typed.
  final String? message;

  @override
  ConsumerState<InPersonCodeScreen> createState() => _InPersonCodeScreenState();
}

class _InPersonCodeScreenState extends ConsumerState<InPersonCodeScreen> with HoldsArrivals<InPersonCodeScreen> {
  InPersonCodeWatch get _watch => widget.watch;

  String? _takeError;
  Object? _renewError;
  bool _renewing = false;

  @override
  void dispose() {
    _watch.dispose();
    super.dispose();
  }

  /// Paste answer: reads the clipboard on the press only.
  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    final ok = text.trim().isNotEmpty && await _watch.take(text);
    if (mounted) setState(() => _takeError = ok ? null : context.l10n.deskIpNotAnswer);
  }

  Future<void> _scan() async {
    final got = await Navigator.of(context).push<InPersonScanned>(
      MaterialPageRoute<InPersonScanned>(builder: (_) => const InPersonScanScreen(answer: true)),
    );
    if (got == null || !mounted) return;
    final ok = switch (got) {
      InPersonScanned(:final bytes?) => await _watch.takeBytes(bytes),
      InPersonScanned(:final text?) => await _watch.take(text),
      _ => false,
    };
    if (mounted) setState(() => _takeError = ok ? null : context.l10n.deskIpNotAnswer);
  }

  /// "Matches": a payment we posted gets its "Payment sent" moment over the end page.
  Future<void> _matches() async {
    await _watch.matches();
    final amount = _watch.amount;
    if (!mounted || _watch.phase != InPersonPhase.done || _watch.stage != InPersonStage.send || amount == null) return;
    final tx = _watch.tx;
    if (tx != null && (tx.repostable || tx.posting)) return;
    await showPaymentSent(context, amount: amount);
  }

  Future<void> _renew() async {
    final amount = _watch.amount;
    if (amount == null) return;
    setState(() {
      _renewing = true;
      _renewError = null;
    });
    try {
      final made = await makeInPersonCode(context, ref, _watch.stage, amount, widget.message);
      if (made != null) _watch.renew(made);
    } on Object catch (e) {
      if (mounted) setState(() => _renewError = e);
    } finally {
      if (mounted) setState(() => _renewing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(listenable: _watch, builder: (context, _) => _build(context));
  }

  Widget _build(BuildContext context) {
    final l = context.l10n;
    final request = _watch.stage == InPersonStage.request;
    final title = request ? l.deskIpRequestTitle : l.deskIpPayTitle;
    final done = KitButton(
      kind: KitButtonKind.quiet,
      label: l.commonClose,
      onPressed: () => Navigator.pop(context),
    );
    switch (_watch.phase) {
      case InPersonPhase.waiting:
        return _waiting(context, title);
      case InPersonPhase.check:
      case InPersonPhase.finishing:
        return _check(context, title);
      case InPersonPhase.done:
        return InPersonEndScreen(
          title: title,
          headline: _watch.stage == InPersonStage.send ? l.deskIpSent : l.deskIpReceived,
          amount: _watch.amount,
          ok: true,
        );
      case InPersonPhase.stopped:
        return InPersonEndScreen(title: title, headline: l.deskE1PaymentStopped);
      case InPersonPhase.sameCode:
      case InPersonPhase.expired:
        final renewError = _renewError;
        return InPersonEndScreen(
          title: title,
          headline: _watch.phase == InPersonPhase.sameCode ? l.deskE1SameCodeTwice : l.deskE1ErrCodeExpired,
          busy: _renewing,
          below: renewError == null
              ? null
              : InlineNotice(level: NoticeLevel.error, text: describeError(l, renewError), liveRegion: true),
          actions: [
            if (_watch.amount != null) ...[
              _GoButton(label: l.deskE1ShowNewCode, busy: _renewing, onPressed: _renew, semanticsId: TrustIds.txIpNewcode),
              const SizedBox(height: 8),
            ],
            done,
          ],
        );
    }
  }

  Widget _waiting(BuildContext context, String title) {
    final l = context.l10n;
    final t = context.tokens;
    final made = _watch.made!;
    final amount = _watch.amount;
    final message = widget.message;
    final left = inPersonMinutesLeft(made.ttlCutoff, tipHeight(ref));
    final takeError = _takeError;
    return _InPersonPage(
      title: title,
      steps: _showSteps(l),
      current: 0,
      // No progress bar: the wait can last minutes and the status line already says it.
      //
      // While the answer comes back online, no paste or scan: they show again once the
      // server failed or the online reply was cancelled.
      bottom: !_watch.manual
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KitButton(icon: KitIcons.scan, label: l.deskIpScanAnswer, onPressed: _scan, semanticsId: TrustIds.txIpScan),
                const SizedBox(height: 8),
                KitButton(
                  kind: KitButtonKind.quiet,
                  icon: KitIcons.paste,
                  label: l.deskIpPasteAnswer,
                  onPressed: _paste,
                  semanticsId: TrustIds.txIpPaste,
                ),
              ],
            ),
      children: [
        if (amount != null) ...[const SizedBox(height: 4), _InPersonAmount(amount)],
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              message,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: KitType.body.copyWith(color: t.text),
            ),
          ),
        const SizedBox(height: 10),
        Text(
          _watch.stage == InPersonStage.request ? l.deskIpCodeLeadRequest : l.deskIpCodeLeadPay,
          textAlign: TextAlign.center,
          style: KitType.body.copyWith(color: t.dim),
        ),
        const SizedBox(height: 16),
        InPersonQr(key: inPersonQrKey, open: _watch.stage == InPersonStage.request, parts: _watch.parts, label: l.deskKitQrOf(l.deskIpCodeOf)),
        const SizedBox(height: 16),
        InPersonCodeText(label: l.deskIpCodeText, text: made.text),
        if (left != null) ...[
          const SizedBox(height: 10),
          Text(l.deskIpExpiresIn(left), textAlign: TextAlign.center, style: KitType.rowSub.copyWith(color: t.dim)),
        ],
        const SizedBox(height: 12),
        if (_watch.online)
          InPersonOnlineLine(online: _watch)
        else
          Semantics(
            liveRegion: true,
            child: Text(l.deskIpWaiting, textAlign: TextAlign.center, style: KitType.body.copyWith(color: t.info)),
          ),
        if (takeError != null) ...[
          const SizedBox(height: 12),
          InlineNotice(level: NoticeLevel.error, text: takeError, liveRegion: true),
        ],
      ],
    );
  }

  Widget _check(BuildContext context, String title) {
    final l = context.l10n;
    final code = _watch.checkCode ?? '';
    final finishing = _watch.phase == InPersonPhase.finishing;
    final error = _watch.error;
    final question = _watch.stage == InPersonStage.request ? l.deskIpCheckPayer(code) : l.deskIpCheckOther(code);
    return _InPersonPage(
      title: title,
      steps: _showSteps(l),
      current: 1,
      idle: finishing ? SlotProgress(label: l.deskIpMatches) : null,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _GoButton(label: l.deskIpMatches, busy: finishing, onPressed: _matches, semanticsId: TrustIds.txIpMatches),
          const SizedBox(height: 8),
          KitButton(
            kind: KitButtonKind.quiet,
            label: l.deskIpDifferent,
            onPressed: finishing ? null : _watch.different,
            semanticsId: TrustIds.txIpDifferent,
          ),
        ],
      ),
      children: [
        const SizedBox(height: 12),
        InPersonCheck(key: inPersonCheckKey, question: question, code: code),
        if (error != null) ...[
          const SizedBox(height: 16),
          InlineNotice(level: NoticeLevel.error, text: describeError(l, error), liveRegion: true),
        ],
      ],
    );
  }
}

/// The check question with its code large: "Does the payer's phone show 4821?"
class InPersonCheck extends StatelessWidget {
  const InPersonCheck({super.key, this.question, required this.code});

  final String? question;
  final String code;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final question = this.question;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (question != null) ...[
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(question, textAlign: TextAlign.center, style: KitType.sheetTitle.copyWith(color: t.text)),
          ),
          const SizedBox(height: 24),
        ],
        // The question reads the code out; the large copy is for the eyes.
        ExcludeSemantics(
          excluding: question != null,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              color: t.group,
              borderRadius: BorderRadius.circular(Kit.rGroup),
              border: Border.all(color: t.hair),
            ),
            child: Center(
              child: Text(
                code,
                style: TextStyle(
                  fontFamily: t.monoFamily,
                  fontSize: 48,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 8,
                  color: t.accentText,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// How a code ended: a glyph, one headline, the amount when it went through, and [actions]
/// (Close when none).
class InPersonEndScreen extends StatelessWidget {
  const InPersonEndScreen({
    super.key,
    required this.title,
    required this.headline,
    this.amount,
    this.ok = false,
    this.busy = false,
    this.below,
    this.actions,
  });

  final String title;
  final String headline;
  final BigInt? amount;
  final bool ok;
  final bool busy;
  final Widget? below;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final amount = this.amount;
    final below = this.below;
    return _InPersonPage(
      title: title,
      idle: busy ? SlotProgress(label: headline) : null,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children:
            actions ??
            [
              KitButton(
                kind: ok ? KitButtonKind.gold : KitButtonKind.quiet,
                label: ok ? l.commonDone : l.commonClose,
                onPressed: () => Navigator.pop(context),
                semanticsId: TrustIds.txIpDone,
              ),
            ],
      ),
      children: [
        const SizedBox(height: 24),
        Center(
          child: Container(
            width: Kit.emptyWell,
            height: Kit.emptyWell,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.raised, borderRadius: BorderRadius.circular(Kit.rGroup)),
            child: ExcludeSemantics(
              child: Icon(ok ? KitIcons.success : Icons.block, size: 34, color: ok ? t.ok : t.risk),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(headline, textAlign: TextAlign.center, style: KitType.sheetTitle.copyWith(color: t.text)),
        ),
        if (amount != null) ...[const SizedBox(height: 16), _InPersonAmount(amount)],
        if (below != null) ...[const SizedBox(height: 16), below],
      ],
    );
  }
}

/// A code's QR, covered until tapped (UI rule); several parts show in turn, one every
/// [inPersonFrameEvery].
class InPersonQr extends StatefulWidget {
  const InPersonQr({super.key, required this.parts, required this.label, this.size = 240, this.open = false});

  /// A receiver's code (a request, or the answer to a send code) is shown at once, never covered.
  final bool open;
  final List<String> parts;
  final String label;
  final double size;

  @override
  State<InPersonQr> createState() => _InPersonQrState();
}

class _InPersonQrState extends State<InPersonQr> {
  late bool _shown = widget.open;
  int _frame = 0;
  Timer? _timer;
  QrFrames? _frames;

  @override
  void initState() {
    super.initState();
    if (widget.open) _startTimer();
  }

  /// The parts drawn once, in one version and mask.
  QrFrames _framesOf(List<String> parts) {
    final drawn = _frames;
    if (drawn != null && identical(drawn.texts, parts)) return drawn;
    return _frames = QrFrames.of(parts);
  }

  @override
  void didUpdateWidget(InPersonQr old) {
    super.didUpdateWidget(old);
    // A new code covers again.
    if (old.parts.firstOrNull != widget.parts.firstOrNull) _set(widget.open);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _set(bool shown) {
    _startTimer(shown);
    setState(() => _shown = shown);
  }

  void _startTimer([bool shown = true]) {
    _timer?.cancel();
    _timer = null;
    _frame = 0;
    if (shown && widget.parts.length > 1) {
      _timer = Timer.periodic(inPersonFrameEvery, (_) {
        if (mounted) setState(() => _frame = (_frame + 1) % widget.parts.length);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final parts = widget.parts;
    final side = widget.size;
    final Widget inner;
    if (!_shown || parts.isEmpty) {
      inner = TrustId(
        TrustIds.txIpReveal,
        child: Semantics(
          button: true,
          label: l.qrShow,
          excludeSemantics: true,
          child: Material(
            color: t.group,
            borderRadius: BorderRadius.circular(Kit.rQr),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _set(true),
              child: Container(
                width: side,
                height: side,
                decoration: BoxDecoration(
                  border: Border.all(color: t.hair),
                  borderRadius: BorderRadius.circular(Kit.rQr),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(KitIcons.qr, size: 48, color: t.accentText),
                    const SizedBox(height: 8),
                    Text(l.qrShow, style: KitType.rowTitle.copyWith(color: t.text)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      final frames = _framesOf(parts);
      inner = GestureDetector(
        onTap: widget.open ? null : () => _set(false),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            // Dark modules on white scan reliably in either theme.
            color: protocolLight.surface,
            borderRadius: BorderRadius.circular(Kit.rQr),
            boxShadow: [BoxShadow(color: t.accent.withValues(alpha: dark ? 0.22 : 0.12), blurRadius: 40)],
          ),
          child: Semantics(
            label: widget.label,
            image: true,
            child: LogoQrImage(image: frames.images[_frame % frames.length], size: side - 32, logo: QrLogo.epic1),
          ),
        ),
      );
    }
    return Center(
      heightFactor: 1,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: KitCornerMarks(inset: 14, arm: 22, child: inner),
      ),
    );
  }
}

/// A code's or answer's text, a few lines in mono, with Copy (on press), in a card.
class InPersonCodeText extends StatelessWidget {
  const InPersonCodeText({super.key, required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: t.group,
        borderRadius: BorderRadius.circular(Kit.rGroup),
        border: Border.all(color: t.hair),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: KitType.groupLabel.copyWith(color: t.dim)),
                const SizedBox(height: 4),
                Text(
                  text,
                  key: inPersonCodeTextKey,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: t.monoFamily, fontSize: 13, color: t.text),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          KitCopyButton(
            text: () => text,
            secret: true,
            small: true,
            expand: false,
            label: l.commonCopy,
            semanticsId: TrustIds.txIpCopy,
          ),
        ],
      ),
    );
  }
}

/// A scanned or pasted code read ([Epic1Wallet.inPersonRead]): its amount, fee and message,
/// and Receive or Pay. Then the answer, its post, and the check code.
///
/// A checkout request (a link, or a code that names a domain or a shop's route: ADR 0068) is
/// checked first ([verifyCheckout]) and reviewed as a payment request: Approve or Decline, and
/// the shop completes the payment.
class InPersonReviewScreen extends ConsumerStatefulWidget {
  const InPersonReviewScreen({super.key, required this.code, required this.info, this.source = CheckoutSource.scan});

  final Uint8List code;
  final InPersonCodeInfo info;

  /// Where the code came from: a link opens only with a checked domain.
  final CheckoutSource source;

  @override
  ConsumerState<InPersonReviewScreen> createState() => _InPersonReviewScreenState();
}

/// The keys of the checkout review, for tests.
const Key checkoutApproveKey = ValueKey('checkout-approve');
const Key checkoutKeyChangedKey = ValueKey('checkout-key-changed');
const Key checkoutKeyChangedConfirmKey = ValueKey('checkout-key-changed-confirm');
const Key checkoutCautionKey = ValueKey('checkout-caution');
const Key checkoutCancelPaymentKey = ValueKey('checkout-cancel-payment');
const Key checkoutRecoverKey = ValueKey('checkout-recover');

class _InPersonReviewScreenState extends ConsumerState<InPersonReviewScreen> with HoldsArrivals<InPersonReviewScreen> {
  bool _busy = false;
  Object? _error;

  bool get _receive => widget.info.stage == InPersonStage.send;

  /// A checkout request: checked, then Approve or Decline.
  late final bool _checkout =
      widget.info.stage == InPersonStage.request && (widget.source == CheckoutSource.link || isCheckout(widget.info));

  /// The verdict once the domain is checked; null meanwhile.
  CheckoutOpen? _open;

  /// Why the request is not opened, when it is not.
  CheckoutRefused? _refused;

  @override
  void initState() {
    super.initState();
    if (_checkout) unawaited(_verify());
  }

  Future<void> _verify() async {
    final wallet = ref.read(epic1Provider);
    if (wallet == null) return;
    final verdict = await verifyCheckout(wallet, widget.code, widget.info, widget.source, fetch: ref.read(checkoutFetchProvider));
    if (!mounted) return;
    switch (verdict) {
      case CheckoutOpen():
        setState(() => _open = verdict);
      case CheckoutRefused():
        setState(() => _refused = verdict);
    }
  }

  /// The one more confirm of a request signed with a new key.
  Future<bool> _confirmNewKey(String domain) async {
    final l = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deskCoKeyChangedConfirm),
        content: Text(l.deskCoKeyChangedConfirmBody(domain)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.deskCoDecline)),
          FilledButton(
            key: checkoutKeyChangedConfirmKey,
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.deskCoApprove),
          ),
        ],
      ),
    );
    return sure ?? false;
  }

  Future<void> _go() async {
    final wallet = ref.read(epic1Provider);
    if (wallet == null) return;
    final info = widget.info;
    final open = _open;
    if (_checkout) {
      final domain = open?.domain;
      if (open == null) return;
      if (open.keyChanged && domain != null && !await _confirmNewKey(domain)) return;
      if (!mounted) return;
    }
    if (!_receive && !await inPersonSpendGate(context, ref, info.amount)) return;
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final made = _receive
          ? await wallet.inPersonReceive(widget.code)
          : await wallet.inPersonPay(
              widget.code,
              amount: info.amount,
              minimumConfirmations: ref.read(countedConfirmationsProvider),
            );
      if (open != null) await markCheckoutPaid(wallet, made.slateId, open);
      // The payment is in the wallet now: Activity lists it at once, not at the next refresh.
      unawaited(ref.read(homeProvider.notifier).relist());
      if (!mounted) return;
      final mailbox = made.mailbox ?? info.mailbox;
      final torOnly = ref.read(networkModeProvider) == NetworkMode.torOnly;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (context) => InPersonAnsweredScreen(
            title: _checkout ? context.l10n.deskCoTitle : inPersonReviewTitle(context, info.stage),
            answer: made,
            mailbox: mailbox,
            cutoff: info.ttlCutoff,
            receive: _receive,
            checkout: open == null ? null : InPersonCheckout(amount: info.amount, domain: open.domain, host: checkoutAnswerHost(info, torOnly: torOnly)),
          ),
        ),
      );
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checkout) return _buildCheckout(context);
    final l = context.l10n;
    final t = context.tokens;
    final info = widget.info;
    final fee = info.fee;
    final message = info.message;
    final error = _error;
    final label = _receive ? l.deskIpReceiveButton : l.deskIpPayButton;
    return _InPersonPage(
      title: inPersonReviewTitle(context, info.stage),
      steps: _answerSteps(l),
      current: 1,
      idle: _busy ? SlotProgress(label: label) : null,
      bottom: _GoButton(
        label: label,
        busy: _busy,
        onPressed: _go,
        semanticsId: _receive ? TrustIds.txIpReceive : TrustIds.txIpPay,
      ),
      children: [
        const SizedBox(height: 12),
        _InPersonAmount(info.amount),
        if (!_receive && fee != null) ...[
          const SizedBox(height: 12),
          Text(
            '${l.txDetailsFee}: ${epicExact(l, fee)}',
            textAlign: TextAlign.center,
            style: KitType.body.copyWith(color: t.dim),
          ),
        ],
        // A payment to us carries the sender's words as the classic sheet does (InPerson-3).
        if (message != null && message.isNotEmpty && _receive) ...[
          const SizedBox(height: 18),
          KitGroup(margin: EdgeInsets.zero, children: [KitKvRow(label: l.phoneAcceptNote, value: message)]),
        ] else if (message != null && message.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            message,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: KitType.body.copyWith(color: t.text),
          ),
        ],
        if (error != null) ...[
          const SizedBox(height: 16),
          InlineNotice(level: NoticeLevel.error, text: describeError(l, error), liveRegion: true),
        ],
      ],
    );
  }

  /// The review of a checkout request: who asks, the facts, Approve or Decline.
  Widget _buildCheckout(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final info = widget.info;
    final open = _open;
    final fee = info.fee;
    final message = info.message;
    final error = _error;
    final claimed = info.claim?.domain;
    final tip = tipHeight(ref);
    final expired = tip != null && tip > BigInt.zero && tip >= info.ttlCutoff;
    // Expiry first: an expired request says so, whatever its domain check said.
    final refused = _refused;
    if (refused != null && !expired) {
      return InPersonEndScreen(
        title: l.deskCoTitle,
        headline: l.deskCoNotOpened,
        below: _CheckoutLine(checkoutRefusalWords(l, refused)),
      );
    }
    final minutes = inPersonMinutesLeft(info.ttlCutoff, tip);
    final torOnly = ref.watch(networkModeProvider) == NetworkMode.torOnly;
    final host = checkoutAnswerHost(info, torOnly: torOnly);
    final domain = open?.domain;
    final facts = [
      if (fee != null) KitKvRow(label: l.deskCoNetworkFee, value: epicExact(l, fee)),
      if (message != null && message.isNotEmpty) KitKvRow(label: l.invoiceOrderIdLabel, value: message),
      if (minutes != null && !expired) KitKvRow(label: l.deskCoExpiresIn(minutes)),
      if (host != null) KitKvRow(label: l.deskCoAnswerGoesTo(host)),
    ];
    final Widget? idle = _busy
        ? SlotProgress(label: l.deskCoApprove)
        : open == null && claimed != null
        ? SlotProgress(label: l.deskCoChecking(claimed))
        : null;
    return _InPersonPage(
      title: l.deskCoTitle,
      idle: idle,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KitButton(
            key: checkoutApproveKey,
            label: l.deskCoApprove,
            onPressed: _busy || open == null || expired ? null : _go,
            semanticsId: TrustIds.txIpPay,
          ),
          const SizedBox(height: 8),
          KitButton(
            kind: KitButtonKind.quiet,
            label: expired ? l.commonClose : l.deskCoDecline,
            onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
            semanticsId: TrustIds.txIpDone,
          ),
        ],
      ),
      children: [
        const SizedBox(height: 12),
        _InPersonAmount(info.amount),
        const SizedBox(height: 16),
        if (open != null && domain != null) ...[
          Semantics(
            header: true,
            child: Text(l.deskCoRequestedBy(domain), textAlign: TextAlign.center, style: KitType.sheetTitle.copyWith(color: t.text)),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExcludeSemantics(child: Icon(KitIcons.success, size: 16, color: t.ok)),
              const SizedBox(width: 6),
              Flexible(child: Text(l.deskCoDomainChecked, style: KitType.body.copyWith(color: t.ok))),
            ],
          ),
        ] else if (open != null)
          Semantics(
            header: true,
            child: Text(l.deskCoUnknownRequester, textAlign: TextAlign.center, style: KitType.sheetTitle.copyWith(color: t.text)),
          )
        else if (claimed != null)
          Text(l.deskCoChecking(claimed), textAlign: TextAlign.center, style: KitType.body.copyWith(color: t.dim)),
        if (expired) ...[
          const SizedBox(height: 16),
          InlineNotice(level: NoticeLevel.warning, text: l.deskCoExpired, liveRegion: true),
        ] else if (open != null) ...[
          if (open.keyChanged && domain != null) ...[
            const SizedBox(height: 16),
            InlineNotice(key: checkoutKeyChangedKey, level: NoticeLevel.warning, text: l.deskCoKeyChanged(domain), liveRegion: true),
          ],
          if (open.caution) ...[
            const SizedBox(height: 16),
            InlineNotice(key: checkoutCautionKey, level: NoticeLevel.warning, text: l.deskCoCaution, liveRegion: true),
          ] else if (domain != null) ...[
            const SizedBox(height: 12),
            _CheckoutLine(l.deskCoApproveOnlyAt(domain), strong: true),
          ],
        ],
        if (facts.isNotEmpty) ...[const SizedBox(height: 18), KitGroup(margin: EdgeInsets.zero, children: facts)],
        if (error != null) ...[
          const SizedBox(height: 16),
          InlineNotice(level: NoticeLevel.error, text: describeError(l, error), liveRegion: true),
        ],
      ],
    );
  }
}

/// One centred line of a checkout screen; [strong] in the text colour, else dim.
class _CheckoutLine extends StatelessWidget {
  const _CheckoutLine(this.text, {this.strong = false});

  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Text(text, textAlign: TextAlign.center, style: KitType.body.copyWith(color: strong ? t.text : t.dim));
  }
}

/// The title of the review of a code of [stage]: a send code is received, a request is paid.
String inPersonReviewTitle(BuildContext context, InPersonStage stage) =>
    stage == InPersonStage.send ? context.l10n.deskIpReceiveTitle : context.l10n.deskIpPayRequestTitle;

/// What the answer screen of an approved checkout request shows.
class InPersonCheckout {
  const InPersonCheckout({required this.amount, this.domain, this.host});

  final BigInt amount;

  /// The checked domain; null when the requester is unknown.
  final String? domain;

  /// The host the answer goes to.
  final String? host;
}

/// After answering a code: the answer goes to the code's Epicbox server [mailbox] (the line
/// "Sending the answer online…" meanwhile, no QR code), then the check code for the other phone
/// to compare. Without a server, after a failed post or "Cancel online reply", the answer as a
/// QR code and text for the other phone to scan or paste.
///
/// For a [checkout] the answer goes to the shop's routes too, and the shop completes the payment:
/// "Approved" and the reference once a route took it; a refusal cancels the payment, and an
/// answer that reached nobody offers to.
class InPersonAnsweredScreen extends ConsumerStatefulWidget {
  const InPersonAnsweredScreen({
    super.key,
    required this.title,
    required this.answer,
    this.mailbox,
    required this.cutoff,
    this.receive = false,
    this.checkout,
  });

  /// The answer is the receiver's (to a send code): its QR shows at once.
  final bool receive;

  final String title;
  final InPersonAnswerMade answer;

  /// The server the answer goes to, agreed; null: shown to scan only.
  final Epic1Host? mailbox;

  /// The block height the code stops working at.
  final BigInt cutoff;

  /// The approved checkout request this answers; null for a code between two phones.
  final InPersonCheckout? checkout;

  @override
  ConsumerState<InPersonAnsweredScreen> createState() => _InPersonAnsweredScreenState();
}

class _InPersonAnsweredScreenState extends ConsumerState<InPersonAnsweredScreen> with HoldsArrivals<InPersonAnsweredScreen> {
  late final List<String> _parts = ref.read(epic1Provider)?.qrParts(widget.answer.envelope) ?? const [];
  InPersonAnswerPost? _post;

  @override
  void initState() {
    super.initState();
    final wallet = ref.read(epic1Provider);
    final mailbox = widget.mailbox;
    final checkout = widget.checkout;
    if (wallet != null && (mailbox != null || checkout != null)) {
      _post = InPersonAnswerPost(
        wallet: wallet,
        slateId: widget.answer.slateId,
        mailbox: mailbox,
        cutoff: widget.cutoff,
        host: checkout?.host,
        onRefused: checkout == null ? null : () => markCheckoutRefused(wallet, widget.answer.slateId, _post?.refusal?.reason),
        onCancelPayment: checkout == null ? null : _cancelPayment,
      );
      unawaited(_post!.post());
    }
  }

  /// Cancel payment and Recover coins: the core ends a signed answer only by a recovery, so the
  /// same Recover coins? as the details asks first, with its fee (cancelAsked). Null when the
  /// user kept the payment or it cannot be recovered now (a notice says why). A payment the
  /// list does not hold yet is cancelled by its id, as on the desktop: the core's refusal then
  /// asks Recover coins, and the recovery reads the row again.
  Future<CancelResult?> _cancelPayment() async {
    final session = ref.read(sessionProvider);
    if (session == null) throw StateError('no wallet open');
    final id = widget.answer.txId;
    Future<TxEntry?> listed() async => (await session.transactions(refresh: false)).where((t) => t.id == id).firstOrNull;
    var tx = await listed();
    if (!mounted) return null;
    final notNow = tx == null
        ? null
        : recoverNotNowText(
            context.l10n,
            needsSpendBack: tx.needsSpendBack,
            recoverable: tx.recoverable,
            recovery: tx.recovery,
            paidRequest: true,
          );
    if (notNow != null) {
      ref.read(noticeProvider.notifier).show(notNow, level: NoticeLevel.info);
      return null;
    }
    final cancels = ref.read(cancelFinalProvider);
    final result = await cancelAsked(
      cancel: () async {
        final row = tx;
        if (row != null) return cancels.cancel(session, row);
        return CancelFinal.endedBy(await session.cancelTransaction(txId: id)) ?? CancelResult.cancelled;
      },
      confirmSpendBack: () async {
        tx ??= await listed();
        if (!mounted) return false;
        return confirmRecoverCoins(context, session, tx, anchor: HelpAnchor.requests);
      },
      spendBack: () async {
        final row = tx ?? await listed();
        if (row == null) throw StateError('payment not listed');
        return cancels.recover(session, row);
      },
      needsSpendBack: tx?.needsSpendBack ?? false,
    );
    return result == CancelResult.keptOpen ? null : result;
  }

  @override
  void dispose() {
    _post?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final post = _post;
    return post == null ? _build(context) : ListenableBuilder(listenable: post, builder: (context, _) => _build(context));
  }

  Widget _build(BuildContext context) {
    final checkout = widget.checkout;
    final post = _post;
    if (checkout != null && post != null) return _buildCheckout(context, checkout, post);
    final l = context.l10n;
    final t = context.tokens;
    final answer = widget.answer;
    final step = post?.step;
    final failed = step == InPersonOnlineStep.failed;
    final checkCode = post?.checkCode;
    return _InPersonPage(
      title: widget.title,
      steps: _answerSteps(l),
      current: 1,
      bottom: KitButton(label: l.commonDone, onPressed: () => Navigator.pop(context), semanticsId: TrustIds.txIpDone),
      children: [
        if (checkCode != null) ...[
          Semantics(
            header: true,
            child: Text(l.deskIpCheckTitle, textAlign: TextAlign.center, style: KitType.sheetTitle.copyWith(color: t.text)),
          ),
          const SizedBox(height: 8),
          Text(l.deskIpCheckLead, textAlign: TextAlign.center, style: KitType.body.copyWith(color: t.dim)),
          const SizedBox(height: 16),
          InPersonCheck(key: inPersonCheckKey, code: checkCode),
        ],
        if (post != null && step == InPersonOnlineStep.posting) InPersonOnlineLine(online: post),
        if (failed) ...[
          const SizedBox(height: 16),
          InlineNotice(
            level: NoticeLevel.warning,
            text: l.deskIpPostFailed,
            liveRegion: true,
            actions: [TextButton(onPressed: post?.post, child: Text(l.commonRetry))],
          ),
        ],
        if (post == null || post.showAnswer) ...[
          const SizedBox(height: 24),
          Text(l.deskIpAnswerLead, textAlign: TextAlign.center, style: KitType.body.copyWith(color: t.dim)),
          const SizedBox(height: 12),
          InPersonQr(key: inPersonAnswerQrKey, open: widget.receive, parts: _parts, label: l.deskKitQrOf(l.deskIpAnswerOf)),
          const SizedBox(height: 16),
          InPersonCodeText(label: l.deskIpAnswerLabel, text: answer.armored),
        ],
      ],
    );
  }

  /// A checkout's answer: sending, then approved with the reference, refused, or not sent with
  /// Retry and Cancel payment (in Tor-only mode with a shop that cannot be reached, Cancel
  /// payment alone). The shop cannot scan an answer, so none shows.
  Widget _buildCheckout(BuildContext context, InPersonCheckout checkout, InPersonAnswerPost post) {
    final l = context.l10n;
    final domain = checkout.domain;
    final refusal = post.refusal;
    final checkCode = post.checkCode;
    // Refused: the signed answer stays open until it expires, unless the user recovers its coins.
    if (refusal != null && !post.paymentCancelled) {
      return InPersonEndScreen(
        title: widget.title,
        headline: l.deskCoRefusedTitle,
        below: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CheckoutLine(checkoutRouteRefusalWords(l, refusal.reason), strong: true),
            const SizedBox(height: 12),
            _CheckoutLine(l.deskCoCoinsBackAtExpiry),
            if (post.cancelFailed) ...[
              const SizedBox(height: 16),
              InlineNotice(level: NoticeLevel.error, text: cancelFailedText(l, post.cancelRefusal, l.deskCoCancelFailed), liveRegion: true),
            ],
          ],
        ),
        actions: [
          KitButton(
            key: checkoutRecoverKey,
            label: l.txDetailsRecoverCoins,
            busy: post.cancelling,
            onPressed: post.cancelling ? null : post.cancelPayment,
            semanticsId: TrustIds.payCancel,
          ),
          const SizedBox(height: 8),
          KitButton(
            kind: KitButtonKind.quiet,
            label: l.commonClose,
            onPressed: post.cancelling ? null : () => Navigator.pop(context),
            semanticsId: TrustIds.txIpDone,
          ),
        ],
      );
    }
    if (checkCode != null) {
      return InPersonEndScreen(
        title: widget.title,
        ok: true,
        headline: domain == null ? l.deskCoApprovedUnknown : l.deskCoApproved(domain),
        amount: checkout.amount,
        below: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CheckoutLine(l.deskCoReference(checkCode), strong: true),
            const SizedBox(height: 12),
            _CheckoutLine(l.deskCoShopCompletes),
          ],
        ),
      );
    }
    if (post.paymentCancelled) {
      final ended = post.cancelResult;
      return InPersonEndScreen(
        title: widget.title,
        headline: ended == null || ended == CancelResult.cancelled ? l.deskCoCancelled : cancelAnswerText(l, ended)!,
        amount: checkout.amount,
      );
    }
    final failed = post.step == InPersonOnlineStep.failed;
    final torOnly = failed && post.torOnlyUnreachable;
    final close = KitButton(
      kind: KitButtonKind.quiet,
      label: l.commonClose,
      onPressed: post.cancelling ? null : () => Navigator.pop(context),
      semanticsId: TrustIds.txIpDone,
    );
    return _InPersonPage(
      title: widget.title,
      idle: failed ? null : SlotProgress(label: inPersonOnlineLineText(l, post)),
      bottom: failed
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KitButton(
                  key: checkoutCancelPaymentKey,
                  label: l.deskCoCancelPayment,
                  kind: KitButtonKind.danger,
                  busy: post.cancelling,
                  onPressed: post.cancelling ? null : post.cancelPayment,
                  semanticsId: TrustIds.payCancel,
                ),
                const SizedBox(height: 8),
                close,
              ],
            )
          : close,
      children: [
        const SizedBox(height: 12),
        _InPersonAmount(checkout.amount),
        const SizedBox(height: 16),
        if (!failed) _CheckoutLine(inPersonOnlineLineText(l, post), strong: true),
        if (failed) ...[
          const SizedBox(height: 16),
          InlineNotice(
            level: NoticeLevel.warning,
            text: torOnly ? l.deskCoTorOnly : l.deskIpPostFailed,
            liveRegion: true,
            actions: torOnly || post.cancelling ? const [] : [TextButton(onPressed: post.post, child: Text(l.commonRetry))],
          ),
        ],
        if (post.cancelFailed) ...[
          const SizedBox(height: 16),
          InlineNotice(level: NoticeLevel.error, text: cancelFailedText(l, post.cancelRefusal, l.deskCoCancelFailed), liveRegion: true),
        ],
      ],
    );
  }
}
