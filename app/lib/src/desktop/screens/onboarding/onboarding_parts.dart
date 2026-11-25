// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import '../../../l10n.dart' show appLanguages;
import '../../../models.dart' show Chain;
import '../../../network.dart' show chainShownName;
import '../../../trust_ids.dart';
import '../../../ui/language_flag.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/api.dart' show DeskWalletApi;
import '../../../wallet_registry.dart' show WalletRegistry;
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';
import '../wallet/tx_label.dart' show TxLabelField, TxPen, txLabelEditingProvider;

/// Password and confirmation: the first step of create and restore. Enter in Password goes to
/// Confirm; Enter in Confirm runs [onSubmit] (null while the two are not valid).
class AccountForm extends StatelessWidget {
  const AccountForm({
    super.key,
    required this.password,
    required this.confirm,
    required this.onChanged,
    this.onSubmit,
    this.passwordError,
    this.confirmError,
    this.passwordId = TrustIds.accountPassword,
    this.confirmId = TrustIds.accountConfirm,
  });

  final TextEditingController password, confirm;
  final VoidCallback onChanged;

  /// The step's main button; null while the form is not valid.
  final VoidCallback? onSubmit;
  final String? passwordError;
  final String? confirmError;

  /// The stable test ids for the two fields (`TrustIds`): a new wallet's unless given.
  final String passwordId, confirmId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return EForm(
      onSubmit: onSubmit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EField(
            label: l.deskOnbStepPassword,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PasswordBox(
                  controller: password,
                  invalid: passwordError != null,
                  semanticLabel: l.deskOnbStepPassword,
                  semanticsId: passwordId,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => onChanged(),
                ),
                SizedBox(height: Sp.x2),
                // Its info icon is not a Tab stop (keyboard.dart); the hint text is on screen.
                // A too-short password says so on this line, in place of the hint.
                ExcludeFocusTraversal(child: PasswordHint(controller: password, error: passwordError)),
              ],
            ),
          ),
          SizedBox(height: Sp.x4),
          EField(
            label: l.deskSetupConfirmPassword,
            error: confirmError,
            child: PasswordBox(
              controller: confirm,
              invalid: confirmError != null,
              semanticLabel: l.deskSetupConfirmPassword,
              semanticsId: confirmId,
              textInputAction: TextInputAction.done,
              onChanged: (_) => onChanged(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Validation of [AccountForm]; null when fine.
(String?, String?) accountErrors(AppLocalizations l, String password, String confirm) {
  String? p;
  String? c;
  if (password.isNotEmpty && !passwordLongEnough(password)) p = l.deskSetupPasswordShort;
  if (confirm.isNotEmpty && confirm != password) c = l.deskSetupPasswordsDiffer;
  return (p, c);
}

/// The step list for [labels]: the steps before [current] are done.
List<ERailStep> railOf(List<String> labels, int current) => [
  for (var i = 0; i < labels.length; i++) ERailStep(labels[i], done: i < current, current: i == current),
];

/// The value of [deskLanguageItems]' first option: follow the computer's language
/// (`DeskSettings.language` null).
const deskSystemLanguage = '';

/// The language options of a select (Setup › Preferences, Settings › Appearance): the system's
/// language first, then each of `appLanguages` by its flag and its own name. A value is a
/// language code, or [deskSystemLanguage].
List<ESelectItem<String>> deskLanguageItems(AppLocalizations l) => [
  ESelectItem(deskSystemLanguage, l.languageSystem, leading: Icon(EIcons.themeSystem, size: 14.u)),
  for (final a in appLanguages) ESelectItem(a.code, a.name, leading: LanguageFlag(a.code, height: 14.u)),
];

/// Unlock's argument after a flow added a wallet: [id] is chosen and "{name} added." shows.
class UnlockAdded {
  const UnlockAdded(this.name, {this.id, this.notice, this.password});

  final String name;
  final String? id;

  /// The password just typed for the new wallet: Unlock opens the wallet with it, once, instead
  /// of asking for it again. Null after a restart (Unlock asks) and in every other flow.
  final PasswordHandoff? password;

  /// Unlock's notice: "Wallet restored." / "Wallet imported." (no name); null for the default,
  /// "New wallet added." in the window's language.
  final String? notice;
}

/// A password kept in memory from Create or Restore to the Unlock that follows Setup. [take]
/// gives it once and forgets it. Never logged, never stored.
class PasswordHandoff {
  PasswordHandoff(this._value);

  String? _value;

  String? take() {
    final v = _value;
    _value = null;
    return v;
  }
}

/// The wallet a flow added: the entry the list has now and did not have in [before] (ids), as
/// Unlock's argument. [fallback] names it when the list cannot say.
Future<UnlockAdded> addedWallet(DeskWalletApi api, Set<String> before, String fallback, {String? notice, String? password}) async {
  final handoff = password == null || password.isEmpty ? null : PasswordHandoff(password);
  try {
    final added = (await api.wallets()).where((w) => !before.contains(w.id)).lastOrNull;
    if (added != null) return UnlockAdded(added.name, id: added.id, notice: notice, password: handoff);
  } on Object {
    // Unlock offers the wallet opened last.
  }
  return UnlockAdded(fallback, notice: notice, password: handoff);
}

/// The name an unnamed wallet gets, in the app's language: "Wallet", or "Wallet 2", "Wallet 3"…
/// (the lowest free number) when a listed wallet has the plain one (the list the app holds; none
/// on a first run). It is stored as typed; wallets named before keep their names.
String defaultWalletName(WidgetRef ref, AppLocalizations l) {
  final names = {for (final w in ref.read(deskProvider).wallets ?? const <WalletEntry>[]) w.name};
  if (!names.contains(l.walletDefaultName)) return l.walletDefaultName;
  var n = 2;
  while (names.contains(l.walletDefaultNameNumbered(n))) {
    n++;
  }
  return l.walletDefaultNameNumbered(n);
}

/// The wallet's name as the step's title, with a pen: [fallback] ("Wallet") until one is
/// typed. Edited in place like a transaction's label, with the same field: Enter, blur and a
/// tap outside save, Esc keeps the title, an empty field goes back to the default. Not a step
/// and never required: the name lands with the wallet ([DeskWalletApi.createWallet]'s name).
class WalletNameTitle extends ConsumerStatefulWidget {
  const WalletNameTitle({super.key, required this.place, required this.name, required this.fallback, required this.onChanged});

  /// Which flow edits it (`create`, `restore`): the inline-field site.
  final String place;

  /// The typed name, or null for [fallback].
  final String? name;
  final String fallback;
  final ValueChanged<String?> onChanged;

  @override
  ConsumerState<WalletNameTitle> createState() => _WalletNameTitleState();
}

class _WalletNameTitleState extends ConsumerState<WalletNameTitle> {
  final FocusNode _pen = FocusNode();

  @override
  void dispose() {
    _pen.dispose();
    super.dispose();
  }

  ({String key, String place}) get _site => (key: 'wallet-name', place: widget.place);

  void _close({required bool byKey}) {
    ref.read(txLabelEditingProvider.notifier).close(_site.key, _site.place);
    if (byKey) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _pen.requestFocus() : null);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final style = context.ts.h2;
    if (ref.watch(txLabelEditingProvider) == _site) {
      return TxLabelField(
        key: const ValueKey('wallet-name-field'),
        site: _site,
        initial: widget.name ?? '',
        style: style,
        hint: widget.fallback,
        semanticsLabel: l.deskOnbWalletNameField,
        maxLength: WalletRegistry.maxLabelLength,
        onSave: (text) => widget.onChanged(text.trim().isEmpty ? null : text.trim()),
        onClose: _close,
      );
    }
    final name = widget.name ?? widget.fallback;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Semantics(
            header: true,
            label: l.deskOnbWalletNameIs(name),
            excludeSemantics: true,
            child: Text(name, key: const ValueKey('wallet-name-title'), style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
        SizedBox(width: Sp.x2),
        TxPen(key: const ValueKey('wallet-name-pen'), label: l.deskOnbWalletNameEdit, focusNode: _pen, onPressed: () => ref.read(txLabelEditingProvider.notifier).open(_site.key, _site.place)),
      ],
    );
  }
}

/// Remembers that wallet [id] still has its first-run setup to do (null: the list could not
/// name it, then Unlock offers the wallet opened last and the setup is skipped).
Future<void> markSetupPending(DeskWalletApi api, String? id, {bool restored = false}) async {
  if (id == null) return;
  try {
    await api.setSetupPending(id, true);
    // A setup resumed after a restart says how the wallet came.
    if (restored) await api.setSetupRestored(id);
  } on Object {
    // The setup still runs now; only a quit halfway would skip it.
  }
}

/// What Welcome chose for the flows after it: the network (Welcome › Advanced) and the app
/// data folder. Mock state, kept for the session.
class OnbFlow {
  const OnbFlow({this.network = 'mainnet', this.dataFolder});

  final String network;

  /// Null: the default folder.
  final String? dataFolder;

  bool get testNet => network != 'mainnet';
}

class OnbFlowNotifier extends Notifier<OnbFlow> {
  @override
  OnbFlow build() => OnbFlow(network: ref.read(deskApiProvider).network);

  /// The wallet layer moves too, so Create and Restore make a wallet of [n].
  void setNetwork(String n) {
    state = OnbFlow(network: n, dataFolder: state.dataFolder);
    unawaited(ref.read(deskApiProvider).useNetwork(n));
  }

  void setFolder(String? f) => state = OnbFlow(network: state.network, dataFolder: f);
}

final onbFlowProvider = NotifierProvider<OnbFlowNotifier, OnbFlow>(OnbFlowNotifier.new);

/// A network's name on screen ([chainShownName]), from its id (`mainnet`, `floonet`, `usernet`).
String networkName(String n) => chainShownName(switch (n) {
  'floonet' => Chain.floonet,
  'usernet' => Chain.usernet,
  _ => Chain.mainnet,
});

/// A warn tag with the test network's name and a line after it.
class NetNote extends StatelessWidget {
  const NetNote(this.network, this.text, {super.key, this.center = false});

  final String network;
  final String text;
  final bool center;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: center ? WrapAlignment.center : WrapAlignment.start,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: Sp.x2,
    runSpacing: Sp.x1,
    children: [
      EBadge(networkName(network), tone: ETone.warn),
      Text(text, style: context.ts.small),
    ],
  );
}

/// "Caps Lock is on" while it is and [focus] has the focus.
class CapsLockNote extends StatefulWidget {
  const CapsLockNote({super.key, required this.focus});

  final FocusNode focus;

  @override
  State<CapsLockNote> createState() => _CapsLockNoteState();
}

class _CapsLockNoteState extends State<CapsLockNote> {
  bool _on = false;

  bool _read() => HardwareKeyboard.instance.lockModesEnabled.contains(KeyboardLockMode.capsLock);

  bool _onKey(KeyEvent _) {
    _sync();
    return false;
  }

  void _sync() {
    final on = _read() && widget.focus.hasFocus;
    if (on != _on && mounted) setState(() => _on = on);
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    widget.focus.addListener(_sync);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    widget.focus.removeListener(_sync);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_on) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: Sp.x2),
      child: Semantics(
        liveRegion: true,
        child: Row(
          children: [
            Icon(EIcons.keyboard, size: Ctl.iconSm, color: context.dc.warn),
            SizedBox(width: Sp.x2),
            Flexible(child: Text(context.l10n.deskSetupCapsLock, style: context.ts.small)),
          ],
        ),
      ),
    );
  }
}

/// A password field with the Caps Lock note under it.
class PasswordBox extends StatefulWidget {
  const PasswordBox({
    super.key,
    required this.controller,
    this.invalid = false,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.focusNode,
    this.semanticLabel,
    this.semanticsId,
    this.textInputAction,
  });

  final TextEditingController controller;
  final bool invalid;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final FocusNode? focusNode;
  final String? semanticLabel;
  /// The stable test id for this control (`TrustIds`, lib/src/trust_ids.dart).
  final String? semanticsId;
  final TextInputAction? textInputAction;

  @override
  State<PasswordBox> createState() => _PasswordBoxState();
}

class _PasswordBoxState extends State<PasswordBox> {
  FocusNode? _own;

  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      EPasswordInput(
        controller: widget.controller,
        invalid: widget.invalid,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        autofocus: widget.autofocus,
        focusNode: _focus,
        semanticLabel: widget.semanticLabel,
        semanticsId: widget.semanticsId,
        textInputAction: widget.textInputAction,
      ),
      CapsLockNote(focus: _focus),
    ],
  );
}

/// One step of a long action: open, create or restore a wallet.
class Stage {
  const Stage(this.key, this.label);

  final String key;
  final String label;
}

/// The steps of a long action: done, running now, failed, still to come. [current] is the key
/// running now (those before it are done), [failed] the key that failed, '' for neither.
class StageList extends StatelessWidget {
  const StageList({super.key, required this.stages, this.current = '', this.failed = '', this.complete = false});

  final List<Stage> stages;
  final String current;
  final String failed;
  final bool complete;

  int get _active => stages.indexWhere((s) => s.key == (failed.isNotEmpty ? failed : current));

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    final a = _active;
    String stateOf(int i) {
      if (complete) return 'done';
      if (a < 0 || i > a) return 'todo';
      if (i < a) return 'done';
      return failed.isNotEmpty ? 'fail' : 'now';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < stages.length; i++)
          Padding(
            padding: EdgeInsets.symmetric(vertical: Sp.x2),
            child: Row(
              children: [
                Container(
                  width: Ctl.iconLg,
                  height: Ctl.iconLg,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: switch (stateOf(i)) {
                      'done' => c.okSoft,
                      'fail' => c.riskSoft,
                      _ => c.s3,
                    },
                  ),
                  child: switch (stateOf(i)) {
                    'done' => Icon(EIcons.check, size: Ctl.iconSm, color: c.ok),
                    'fail' => Icon(EIcons.close, size: Ctl.iconSm, color: c.risk),
                    'now' => ESpinner(size: Ctl.iconSm),
                    _ => Text('${i + 1}', style: ts.caption),
                  },
                ),
                SizedBox(width: Sp.x3),
                Expanded(
                  child: Text(
                    stateOf(i) == 'now' ? '${stages[i].label}…' : stages[i].label,
                    style: switch (stateOf(i)) {
                      'todo' => ts.bodyDim,
                      'fail' => ts.strong.copyWith(color: c.risk),
                      _ => ts.strong,
                    },
                  ),
                ),
              ],
            ),
          ),
        if (a >= 0)
          Semantics(
            liveRegion: true,
            label: context.l10n.deskSetupStepSem(a + 1, stages.length, stages[a].label),
            child: const SizedBox.shrink(),
          ),
      ],
    );
  }
}

/// The full-window screen of a long action: tile, title, the stage list, then either the wait
/// line or the failure with Back and Try again.
class ProgressView extends StatelessWidget {
  const ProgressView({
    super.key,
    required this.title,
    this.lead,
    required this.stages,
    this.current = '',
    this.failed = '',
    this.failure,
    this.wait,
    this.note,
    this.onBack,
    this.onRetry,
    this.retryLabel,
    this.progress,
    this.progressText,
    this.topAnchored = false,
    this.mesh = true,
  });

  final String title;
  final String? lead;

  /// The tile at the height of the form it follows ([EHeroScreen.topAnchored]): Unlock's.
  final bool topAnchored;

  /// The first-run ground ([EBackdrop.mesh]), as the form this follows has; off after Unlock.
  final bool mesh;

  /// A bar under the running stage, 0..1, with [progressText] under it; null for none.
  final double? progress;
  final String? progressText;
  final List<Stage> stages;
  final String current;
  final String failed;

  /// The message of a failure; null while running.
  final String? failure;

  /// The notice's heading; [title] when null.
  final String? wait;
  final String? note;
  final VoidCallback? onBack;
  final VoidCallback? onRetry;

  /// The primary button's label in place of Try again, for a failure whose way out is elsewhere.
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    final ts = context.ts;
    final failure = this.failure;
    // Back goes to [onBack] after a failure; while the action runs it is held.
    return DeskStepBack(
      onBack: (failure != null ? onBack : null) ?? () {},
      child: EHeroScreen(
        topAnchored: topAnchored,
        mesh: mesh,
        // The card a form became: blue while it works, red when it failed.
        child: EModalCard(
          width: Max.auth,
          tone: failure != null ? ETone.risk : ETone.info,
          icon: failure != null ? EIcons.close : null,
          mark: failure != null ? null : ESpinner(size: 22.u),
          title: title,
          liveTitle: true,
          lead: lead,
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StageList(stages: stages, current: current, failed: failure != null ? failed : ''),
              if (progress != null && failure == null)
                Padding(
                  padding: EdgeInsets.only(top: Sp.x2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      EProgress(value: progress),
                      if (progressText != null) ...[
                        SizedBox(height: Sp.x1),
                        Text(progressText!, style: ts.caption),
                      ],
                    ],
                  ),
                ),
              if (note != null && failure == null) ...[
                SizedBox(height: Sp.x3),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(EIcons.info, size: Ctl.iconSm, color: context.dc.faint),
                    SizedBox(width: Sp.x2),
                    Expanded(child: Text(note!, style: ts.small)),
                  ],
                ),
              ],
              if (failure != null) ...[
                SizedBox(height: Sp.x3),
                // A short bold heading; the sentence under it, regular (#39).
                ENotice(title: context.l10n.deskOnbFailedTitle, text: failure, tone: ETone.risk, icon: EIcons.alert),
              ] else if (wait != null) ...[
                SizedBox(height: Sp.x3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(EIcons.clock, size: Ctl.iconSm, color: context.dc.faint),
                    SizedBox(width: Sp.x2),
                    Flexible(child: Text(wait!, style: ts.small)),
                  ],
                ),
              ],
            ],
          ),
          actions: failure == null
              ? const []
              : [
                  if (onBack != null) EButton(label: context.l10n.deskSetupBack, onPressed: onBack),
                  if (onRetry != null)
                    retryLabel != null
                        ? EButton.primary(label: retryLabel!, onPressed: onRetry)
                        : EButton.primary(label: context.l10n.deskSetupTryAgain, icon: EIcons.refresh, onPressed: onRetry),
                ],
        ),
      ),
    );
  }
}
