// SPDX-License-Identifier: Apache-2.0
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trust_ids.dart';
import '../../desk_l10n.dart';
import '../../data/desk_biometrics.dart';
import '../../data/desk_errors.dart' show deskErrorText;
import '../../../log.dart';
import '../../../secret_store_api.dart' show SecretProtectError;
import '../../widgets/biometric_button.dart' show biometricHint;
import '../../widgets/kit.dart';
import '../settings/settings_phrase.dart' show copyPhrase;
import 'onboarding_parts.dart';
import 'setup_screen.dart' show afterWalletAdded;

enum CreateStep { account, creating, failed, phrase, locking, biometrics }

/// The shots' phrase step with the words shown and the checkbox ticked.
enum CreateShot { phraseShown }

/// New wallet: password, the wallet is made, its phrase, then
/// Unlock with the new wallet. [arg] is a [CreateStep] to start on.
class CreateScreen extends ConsumerStatefulWidget {
  const CreateScreen({super.key, this.arg});

  final Object? arg;

  @override
  ConsumerState<CreateScreen> createState() => _CreateScreenState();
}

List<Stage> _createStages(AppLocalizations l) => [Stage('create', l.deskOnbCreateStageCreate), Stage('save', l.deskOnbCreateStageSave)];

class _CreateScreenState extends ConsumerState<CreateScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late CreateStep _step = widget.arg is CreateStep
      ? widget.arg as CreateStep
      : widget.arg == CreateShot.phraseShown
      ? CreateStep.phrase
      : CreateStep.account;
  List<String>? _phrase;

  /// The name typed into the title; null keeps the default "Wallet N".
  String? _name;

  /// The name the wallet was created with: the typed one, else the default in the app's language.
  String _created = '';
  String _stage = 'create';
  String? _failure;

  /// The shots' failed step: the disk-full failure, worded in build (initState has no l10n).
  bool _diskFull = false;
  late bool _revealed = widget.arg == CreateShot.phraseShown;
  late bool _written = widget.arg == CreateShot.phraseShown;
  bool _busy = false;
  Set<String> _before = {};

  /// Touch ID or Windows Hello, when this computer has it set up: offered after the phrase.
  DeskBiometricKind? _biometric;
  UnlockAdded? _added;
  String? _biometricError;

  @override
  void initState() {
    super.initState();
    ref.read(deskBiometricsProvider).kind().then((k) => mounted ? setState(() => _biometric = k) : null);
    switch (_step) {
      case CreateStep.phrase:
        // Opened on this step (the tour), it starts as the flow does: words hidden until Reveal.
        ref.read(deskApiProvider).newPhrase().then((p) => mounted ? setState(() => _phrase = p) : null);
      case CreateStep.failed:
        _stage = 'save';
        _diskFull = true;
      case CreateStep.creating || CreateStep.locking || CreateStep.account || CreateStep.biometrics:
        break;
    }
  }

  @override
  void dispose() {
    for (final c in [_password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _accountOk {
    final (p, c) = accountErrors(context.l10n, _password.text, _confirm.text);
    return passwordLongEnough(_password.text) && _confirm.text == _password.text && p == null && c == null;
  }

  void _to(CreateStep s) => setState(() => _step = s);

  /// Makes the wallet and its phrase (Electron does this before showing the phrase).
  Future<void> _create() async {
    final api = ref.read(deskApiProvider);
    setState(() {
      _step = CreateStep.creating;
      _stage = 'create';
      _failure = null;
      _diskFull = false;
    });
    _created = _name ?? defaultWalletName(ref, context.l10n);
    try {
      _before = {for (final w in await api.wallets()) w.id};
      final phrase = await api.createWallet(name: _created, password: _password.text);
      if (!mounted) return;
      setState(() => _stage = 'save');
      setState(() {
        _phrase = phrase;
        _step = CreateStep.phrase;
      });
    } catch (e) {
      // The type, and for a refused DPAPI its code; never the password or the phrase.
      logWarn('desk', 'wallet not created: ${e is SecretProtectError ? e : e.runtimeType}');
      if (mounted) {
        setState(() {
          _step = CreateStep.failed;
          _failure = deskErrorText(e, context.l10n);
        });
      }
    }
  }

  /// The phrase is written down: a wallet open now is locked, then Unlock with the new one.
  Future<void> _finish() async {
    setState(() => _busy = true);
    if (ref.read(deskProvider).account != null) {
      _to(CreateStep.locking);
      await ref.read(deskProvider.notifier).lock();
      if (!mounted) return;
    }
    final added = await addedWallet(ref.read(deskApiProvider), _before, _created, password: _password.text);
    if (!mounted) return;
    if (_biometric != null && added.id != null) {
      setState(() {
        _added = added;
        _busy = false;
        _step = CreateStep.biometrics;
      });
      return;
    }
    await afterWalletAdded(ref, added, second: _before.isNotEmpty);
  }

  Future<void> _leaveBiometrics() => afterWalletAdded(ref, _added!, second: _before.isNotEmpty);

  Future<void> _skipBiometrics() async {
    if (_busy) return;
    setState(() => _busy = true);
    await _leaveBiometrics();
  }

  Future<void> _turnOnBiometrics() async {
    if (_busy) return;
    final l = context.l10n;
    final kind = _biometric!;
    setState(() {
      _busy = true;
      _biometricError = null;
    });
    try {
      await ref.read(deskBiometricsProvider).turnOn(_added!.id!, _password.text, reason: l.deskBioReasonTurnOn);
    } on Object catch (e) {
      logInfo('biometrics', 'not turned on: ${e.runtimeType}');
      if (mounted) {
        setState(() {
          _busy = false;
          _biometricError = l.deskBioNotSetUp(kind.label(l));
        });
      }
      return;
    }
    if (mounted) await _leaveBiometrics();
  }

  @override
  Widget build(BuildContext context) {
    final nav = ref.read(deskNavProvider.notifier);
    final flow = ref.watch(onbFlowProvider);
    final l = context.l10n;
    final rail = railOf([l.deskOnbStepPassword, l.deskOnbStepPhrase, if (_biometric != null) _biometric!.label(l)], switch (_step) {
      CreateStep.phrase || CreateStep.locking => 1,
      CreateStep.biometrics => 2,
      _ => 0,
    });
    switch (_step) {
      case CreateStep.creating || CreateStep.failed:
        return ProgressView(
          title: _failure != null || _diskFull ? l.deskOnbCreateNotCreated : l.deskOnbCreateCreating,
          lead: flow.testNet ? l.deskOnbCreateTestLead(networkName(flow.network)) : null,
          stages: _createStages(l),
          current: _stage,
          failed: _stage,
          failure: _diskFull ? l.deskOnbCreateDiskFull : _failure,
          wait: l.deskOnbCreateWait,
          onBack: () => _to(CreateStep.account),
          onRetry: _create,
        );
      case CreateStep.locking:
        return ProgressView(
          title: l.deskOnbCreateLocking,
          stages: [Stage('lock', l.deskOnbCreateLocking)],
          current: 'lock',
        );
      case CreateStep.account:
        final (pe, ce) = accountErrors(context.l10n, _password.text, _confirm.text);
        // Typed passwords hold Back (mouse, Alt+Left).
        return DeskStepBack(
          onBack: _password.text.isNotEmpty || _confirm.text.isNotEmpty ? () {} : null,
          child: EOnbFrame(
            sideTitle: l.deskOnbCreateSide,
            steps: rail,
            title: _name ?? defaultWalletName(ref, context.l10n),
            heading: WalletNameTitle(place: 'create', name: _name, fallback: defaultWalletName(ref, context.l10n), onChanged: (v) => setState(() => _name = v)),
            lead: l.deskOnbCreateLead,
            onBack: () => nav.back(),
            icon: EIcons.lock,
            enter: l.deskOnbKeyNextCreate,
            actions: [
              EButton.primary(semanticsId: TrustIds.createSubmit, label: l.deskOnbCreateTitle, onPressed: _accountOk ? _create : null),
            ],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (flow.testNet) ...[
                  NetNote(flow.network, l.deskOnbCreateTestNote),
                  SizedBox(height: Sp.x5),
                ],
                AccountForm(
                  password: _password,
                  confirm: _confirm,
                  passwordError: pe,
                  confirmError: ce,
                  onChanged: () => setState(() {}),
                  onSubmit: _accountOk ? _create : null,
                ),
              ],
            ),
          ),
        );
      case CreateStep.phrase:
        return _phraseStep(context, rail);
      case CreateStep.biometrics:
        final kind = _biometric!;
        // The wallet is made: Back must not lead to it again.
        return DeskStepBack(
          onBack: () {},
          child: EOnbFrame(
            sideTitle: l.deskOnbCreateSide,
            steps: rail,
            title: l.deskBioOffer(kind.label(l)),
            lead: biometricHint(l, kind),
            icon: EIcons.biometric,
            actions: [
              EButton(key: const ValueKey('create-biometric-skip'), label: l.pinBiometricsNotNow, onPressed: _busy ? null : _skipBiometrics),
              EButton.primary(key: const ValueKey('create-biometric-on'), label: l.deskBioTurnOn(kind.label(l)), busy: _busy, onPressed: _busy ? null : _turnOnBiometrics),
            ],
            child: _biometricError == null ? const SizedBox.shrink() : Semantics(liveRegion: true, child: ENotice(title: _biometricError!, tone: ETone.warn)),
          ),
        );
    }
  }

  Widget _phraseStep(BuildContext context, List<ERailStep> rail) {
    final phrase = _phrase;
    final ts = context.ts;
    final l = context.l10n;
    final warn = Padding(
      padding: EdgeInsets.only(bottom: Sp.x5),
      child: ENotice(title: l.deskOnbCreateWarn, tone: ETone.warn, icon: EIcons.shield),
    );
    // The wallet exists now: Back (mouse, Alt+Left) must not leave its phrase unseen.
    return DeskStepBack(
      onBack: () {},
      child: EOnbFrame(
        sideTitle: l.deskOnbCreateSide,
        steps: rail,
        title: l.deskOnbStepPhrase,
        lead: l.deskOnbCreatePhraseLead,
        width: EOnbFrame.wide,
        status: _revealed ? null : l.deskOnbCreateRevealFirst,
        actions: [
          EButton.primary(semanticsId: TrustIds.createContinue, label: l.commonContinue, busy: _busy, onPressed: _revealed && _written ? _finish : null),
        ],
        // The words scroll on their own: the warning, the actions and the checkbox stay in view.
        fill: true,
        child: phrase == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  warn,
                  Padding(padding: EdgeInsets.all(Sp.x8), child: Center(child: ESpinner(size: 24.u))),
                ],
              )
            : EPhraseLayout(
                header: [warn],
                // Bare buttons: Show QR's label ends at the grid's edge, not its padding.
                edgeInset: EButton.labelInset(EBtnSize.sm),
                // Hidden words hold the room of the actions and the checkbox: nothing moves on Reveal.
                actions: [
                  if (!_revealed)
                    ReservedSlot.like(model: EButton.ghost(label: l.deskOnbCreateHide, icon: EIcons.eyeOff, onPressed: null))
                  else ...[
                    EButton.ghost(
                      label: l.deskOnbCreateHide,
                      icon: EIcons.eyeOff,
                      onPressed: () => setState(() {
                        _revealed = false;
                        _written = false;
                      }),
                    ),
                    EButton.ghost(
                      label: l.commonCopy,
                      icon: EIcons.copy,
                      onPressed: () => copyPhrase(context, phrase.join(' ')),
                    ),
                    // A centred dialog, never under the scrolling words (item 18).
                    EButton.ghost(
                      label: l.deskOnbCreateShowQr,
                      icon: EIcons.qr,
                      onPressed: () => showPhraseQrDialog(context, phrase.join(' ')),
                    ),
                  ],
                ],
                grid: ESeedGrid(words: phrase, revealed: _revealed, columns: 4),
                // On a backdrop of its own: in a small window the caption sits over the word boxes.
                cover: _revealed
                    ? null
                    : Container(
                        padding: EdgeInsets.symmetric(horizontal: Sp.x4, vertical: Sp.x3),
                        decoration: BoxDecoration(
                          color: context.dc.s1,
                          borderRadius: BorderRadius.circular(Rad.sm),
                          border: Border.all(color: context.dc.line),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            EButton.primary(semanticsId: TrustIds.createReveal, label: l.deskOnbCreateReveal, icon: EIcons.eye, onPressed: () => setState(() => _revealed = true)),
                            SizedBox(height: Sp.x2),
                            Text(l.deskOnbCreateCheckScreen, style: ts.small, textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                footer: _revealed
                    ? ECheckbox(
                        semanticsId: TrustIds.createWritten,
                        value: _written,
                        onChanged: (v) => setState(() => _written = v),
                        label: l.deskOnbCreateWritten(phrase.length),
                      )
                    : ReservedSlot.like(model: ECheckbox(value: false, onChanged: (_) {}, label: l.deskOnbCreateWritten(phrase.length))),
              ),
      ),
    );
  }
}
