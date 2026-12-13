// SPDX-License-Identifier: Apache-2.0
import 'dart:io' show Platform;

import 'package:material_ui/material_ui.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../desk_l10n.dart';
import '../../data/desk_errors.dart' show deskErrorText;
import '../../../data_folder_io.dart' show desktopDataFolder, desktopDataFolderName;
import '../../../log.dart';
import '../../../network.dart' show EpicboxRelay;
import '../../../secret_store_api.dart' show SecretProtectError;
import '../../../settings_file/host_settings.dart' show hostSettings;
import '../../../trust_ids.dart';
import '../../../ui/scan_start.dart';
import '../../data/server_lists.dart';
import '../../widgets/kit.dart';
import '../../widgets/server_list_panel.dart';
import '../../widgets/server_question.dart';
import '../scan/desk_scan.dart';

import 'onboarding_parts.dart';
import '../../../phrase_problem.dart';
import 'phrase_grid.dart';
import 'link_intro_screen.dart' show linkSetupProvider;
import 'reset_password_screen.dart' show ResetPasswordArg;
import 'same_wallet_dialog.dart';
import 'setup_screen.dart' show afterWalletAdded;
import 'unlock_screen.dart' show UnlockPick;

enum RestoreStep { words, wordsFilled, account, restoring, failed }

/// A phrase step for the screenshot tour: [text] pasted into the grid, or, with [typing], its
/// words typed up to a half-finished last one (the dim completion shows).
class RestoreSample {
  const RestoreSample(this.text, {this.typing = false});

  final String text;
  final bool typing;
}

/// Restore as the first part of linking to another device: the same steps, worded for it (a
/// three-step rail ending in Link, a lead on the phrase), and the wallet it restores opens the
/// link dialog once it is open. [step] starts the tour at a step.
class RestoreLink {
  const RestoreLink({this.step = RestoreStep.words});

  final RestoreStep step;
}

/// Restore: the phrase, then name and password, then the wallet is restored and Unlock opens
/// with it. [arg] is a [RestoreStep] (`wordsFilled` starts with a pasted phrase that has one
/// word out of the list), a [RestoreSample] or a [RestoreLink].
class RestoreScreen extends ConsumerStatefulWidget {
  const RestoreScreen({super.key, this.arg});

  final Object? arg;

  @override
  ConsumerState<RestoreScreen> createState() => _RestoreScreenState();
}

class _RestoreScreenState extends ConsumerState<RestoreScreen> with PhrasePaste<RestoreScreen> {
  @override
  PhraseEntry get phraseEntry => _entry;
  static const _sample =
      'orbit hazard velvet cabin sudden meadow brick gesture lunar invest pledge saddle timber crisp wonder echo faculty notable ripple garlic stamp dwarf enjoy harbo'; // l10n-ok: sample recovery words

  /// The name typed into the title; null keeps the default "Wallet N".
  String? _name;
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  /// Where the scan starts: offered to everyone (a restore happens once), the phone's block.
  /// Made in initState: the network comes from the flow, and dispose must not read it.
  late final ScanStartController _scanStart;
  late final PhraseEntry _entry;
  late RestoreStep _step = switch (widget.arg) {
    final RestoreStep s => s,
    final RestoreLink l => l.step,
    _ => RestoreStep.words,
  };

  /// Restoring for linking to another device (from the link intro).
  bool get _link => widget.arg is RestoreLink;
  RestoreSample? get _sampleArg => widget.arg is RestoreSample ? widget.arg as RestoreSample : null;
  bool _locking = false;
  String? _failure;

  /// The Legacy Epicbox server in use ('' with none set), and the one the restored wallet gets:
  /// the same until the user picks another. Written once the wallet is made.
  late final String _startServer = EpicboxRelay.parse(hostSettings.epicboxUse)?.label ?? hostSettings.epicboxUse;
  late String _server = _startServer;
  List<EpicboxServer>? _boxes;

  /// The pick the question about the other wallets was answered for: Try again does not repeat it.
  String? _agreed;
  bool _asking = false;

  /// Another server was picked and Keep answered: the wallet's address is not on the one kept.
  bool _kept = false;

  bool get _otherServer => !_link && !sameChoice(ServerKind.relay, _server, _startServer);

  /// The shots' failed step: the permission failure, worded in build (initState has no l10n).
  bool _permissionDenied = false;

  /// The phrase is being looked up in the wallet list (Use N words pressed).
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _scanStart = ScanStartController(dates: _datesOk);
    final api = ref.read(deskApiProvider);
    _entry = PhraseEntry(check: api.checkPhrase)..addListener(_onEntry);
    if (!_link) {
      api.epicboxes().then((b) {
        if (mounted) setState(() => _boxes = b);
      }, onError: (Object _) {});
    }
    final sample = _sampleArg;
    if (sample != null) {
      if (sample.typing) {
        final ws = PhraseEntry.split(sample.text);
        for (var i = 0; i < ws.length; i++) {
          _entry.controllers[i].text = ws[i];
        }
        WidgetsBinding.instance.addPostFrameCallback((_) => _entry.focusField(ws.length - 1));
      } else {
        _entry.paste(sample.text);
      }
    }
    switch (_step) {
      case RestoreStep.wordsFilled:
        _entry.paste(_sample);
      case RestoreStep.failed:
        _permissionDenied = true;
      case RestoreStep.words || RestoreStep.account || RestoreStep.restoring:
        break;
    }
  }

  void _onEntry() {
    nothingToPaste = false;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    _scanStart.dispose();
    _entry.removeListener(_onEntry);
    _entry.dispose();
    super.dispose();
  }

  bool get _accountOk => passwordLongEnough(_password.text) && _password.text == _confirm.text;

  /// Dates map to heights only on mainnet; a test network starts by height.
  bool get _datesOk => !ref.read(onbFlowProvider).testNet;
  /// Use N words: the phrase of a wallet already in the list opens that wallet instead;
  /// any other goes on to the password step. A list that cannot be read goes on too: restore
  /// checks again before it makes anything.
  Future<void> _toAccount() async {
    if (_checking) return;
    setState(() => _checking = true);
    WalletEntry? same;
    try {
      same = await ref.read(deskApiProvider).walletWithPhrase(_entry.phrase);
    } on Object {
      same = null;
    }
    if (!mounted) return;
    setState(() => _checking = false);
    if (same == null) {
      setState(() => _step = RestoreStep.account);
      return;
    }
    await _offerExisting(same);
  }

  /// "This wallet is already here": Open it goes to Unlock with [wallet] selected (the open
  /// wallet, if any, is locked first); a new password goes to Forgot password with the phrase
  /// typed here; Cancel leaves the phrase on the grid.
  Future<void> _offerExisting(WalletEntry wallet) async {
    setState(() => _step = RestoreStep.words);
    final choice = await showSameWalletDialog(context, wallet);
    if (choice == SameWalletChoice.cancel || !mounted) return;
    if (choice == SameWalletChoice.newPassword) {
      ref.read(deskNavProvider.notifier).go(DeskRoute.resetPassword, ResetPasswordArg(wallet.id, phrase: _entry.phrase));
      return;
    }
    if (ref.read(deskProvider).account != null) {
      await ref.read(deskProvider.notifier).lock();
      if (!mounted) return;
    }
    ref.read(deskNavProvider.notifier).reset(DeskRoute.unlock, UnlockPick(wallet.id));
  }

  /// With other wallets here a picked server moves them too, so the user is asked first. Keep,
  /// or closing the dialog, restores on the server in use. False when the screen went meanwhile.
  Future<bool> _serverAgreed() async {
    if (!_otherServer || _agreed == _server) return true;
    if (await moreWallets(ref, than: 0)) {
      if (!mounted) return false;
      final use = await askMoveAll(context, server: _server, current: _startServer, picked: true);
      if (!mounted) return false;
      if (!use) {
        setState(() {
          _server = _startServer;
          _kept = true;
        });
      }
    }
    _agreed = _server;
    return mounted;
  }

  Future<void> _restore() async {
    if (_asking) return;
    _asking = true;
    try {
      if (!await _serverAgreed()) return;
    } finally {
      _asking = false;
    }
    if (!mounted) return;
    final open = ref.read(deskProvider).account != null;
    setState(() {
      _step = RestoreStep.restoring;
      _failure = null;
      _locking = open;
    });
    final name = _name ?? defaultWalletName(ref, context.l10n);
    try {
      final api = ref.read(deskApiProvider);
      final before = {for (final w in await api.wallets()) w.id};
      await api.restoreWallet(
        name: name,
        password: _password.text,
        phrase: _entry.phrase,
        startHeight: _scanStart.start,
        // The server shown, or picked and used: the restored address is on it.
        epicbox: _link || _kept ? null : _server,
      );
      if (!mounted) return;
      if (_otherServer) ref.invalidate(deskServerListProvider(ServerKind.relay));
      if (open) {
        setState(() => _locking = true);
        await ref.read(deskProvider.notifier).lock();
        if (!mounted) return;
      }
      final added = await addedWallet(api, before, name, notice: context.l10n.deskOnbRestoreDone, password: _password.text);
      if (!mounted) return;
      if (_link) ref.read(linkSetupProvider.notifier).mark(added.id);
      await afterWalletAdded(ref, added, second: before.isNotEmpty, restored: true);
    } catch (e) {
      // The type, and for a refused DPAPI its code; never the password or the phrase.
      logWarn('desk', 'wallet not restored: ${e is SecretProtectError ? e : e.runtimeType}');
      if (!mounted) return;
      if (e is DeskError && e.sameWallet != null) {
        await _offerExisting(e.sameWallet!);
        return;
      }
      setState(() {
        _step = RestoreStep.failed;
        _failure = deskErrorText(e, context.l10n);
        _permissionDenied = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = ref.read(deskNavProvider.notifier);
    final flow = ref.watch(onbFlowProvider);
    final l = context.l10n;
    switch (_step) {
      case RestoreStep.restoring || RestoreStep.failed:
        // Back (mouse, Alt+Left) never leaves a restore that is running or has failed.
        return DeskStepBack(
          onBack: () {},
          child: ProgressView(
            title: _failure != null || _permissionDenied ? l.deskOnbRestoreNotRestored : l.deskOnbRestoreRestoring,
            stages: [
              Stage('restore', l.deskOnbRestoreRestoring),
              if (_locking) Stage('lock', l.deskOnbCreateLocking),
            ],
            current: 'restore',
            failed: 'restore',
            failure: _permissionDenied ? l.deskOnbRestorePermission(desktopDataFolder(Platform.environment, windows: Platform.isWindows) ?? desktopDataFolderName) : _failure,
            wait: l.deskOnbRestoreWait,
            onBack: () => setState(() {
              _step = RestoreStep.account;
              _failure = null;
            }),
            onRetry: _restore,
          ),
        );
      case RestoreStep.account:
        final (pe, ce) = accountErrors(context.l10n, _password.text, _confirm.text);
        // Back goes to the phrase, which stays filled in.
        return DeskStepBack(
          onBack: () => setState(() => _step = RestoreStep.words),
          child: EOnbFrame(
            sideTitle: l.deskOnbRestoreSide,
            steps: _rail(l, 1),
            title: _name ?? defaultWalletName(ref, context.l10n),
            heading: WalletNameTitle(place: 'restore', name: _name, fallback: defaultWalletName(ref, context.l10n), onChanged: (v) => setState(() => _name = v)),
            lead: _link ? l.deskLinkSetupPasswordLead : l.deskOnbRestorePasswordLead,
            onBack: () => setState(() => _step = RestoreStep.words),
            icon: EIcons.lock,
            enter: l.deskOnbKeyNextRestore,
            actions: [
              EButton.primary(label: l.deskOnbRestoreSide, onPressed: _accountOk ? _restore : null, semanticsId: TrustIds.restoreContinue),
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
                  onSubmit: _accountOk ? _restore : null,
                  passwordId: TrustIds.restorePassword,
                  confirmId: TrustIds.restorePasswordConfirm,
                ),
                SizedBox(height: Sp.x4),
                ScanStart(controller: _scanStart, ids: ScanStartIds.restore),
                // A linked device takes its servers from the other one.
                if (!_link) ...[SizedBox(height: Sp.x4), _serverChoice(context)],
              ],
            ),
          ),
        );
      case RestoreStep.words || RestoreStep.wordsFilled:
        // Typed words hold Back, so a thumb button never throws them away.
        return DeskStepBack(onBack: _entry.filled > 0 ? () {} : null, child: _wordsStep(context, nav));
    }
  }

  /// The Legacy Epicbox server of the restored wallet, with the list Setup and Settings use.
  Widget _serverChoice(BuildContext context) {
    final l = context.l10n;
    final boxes = _boxes ?? const <EpicboxServer>[];
    final rows = relayPanelRows(boxes, defaultHost: _startServer);
    final row = rows.where((r) => r.value == _server).firstOrNull;
    return EField(
      label: l.slRelayField,
      help: l.slRestoreHint,
      child: ServerListPanel(
        kind: ServerKind.relay,
        label: l.slRelayField,
        value: _server,
        fieldText: _server.isEmpty ? l.deskSlNoEpicboxTitle : _server,
        fieldSub: row?.operator,
        tone: ETone.neutral,
        servers: [...rows, if (row == null && _server.isNotEmpty) PanelServer.bare(ServerKind.relay, _server)],
        source: relaySource(boxes, inUse: _startServer),
        chooseOnly: true,
        restorePick: true,
        keepBelow: Ctl.md + Sp.x8,
        onChoose: (v) async => setState(() {
          _server = v;
          _kept = false;
        }),
        onTest: (_) async => null,
      ),
    );
  }

  /// The track: two steps, three when linking (the third is the link dialog that follows).
  List<ERailStep> _rail(AppLocalizations l, int at) => railOf([
    l.deskOnbStepPhrase,
    l.deskOnbStepPassword,
    if (_link) l.deskLinkSetupStepLink,
  ], at);

  Widget _wordsStep(BuildContext context, DeskNav nav) {
    final ts = context.ts;
    final c = context.dc;
    final l = context.l10n;
    final e = _entry;
    final filled = e.filled;
    final length = e.length;
    final bad = e.firstInvalid;
    final complete = e.complete;
    final (String? status, Color? tone) = switch (e) {
      _ when nothingToPaste => (l.deskOnbRestoreNothingToPaste, c.warn),
      _ when e.pasteError != null => (l.deskOnbRestorePasteCount(e.pasteError!), c.risk),
      _ when e.invalid.length > 1 => (l.deskOnbRestoreBadWords(wordNumbersText(e.unknownPositions)), c.risk),
      _ when bad != null => (l.deskOnbRestoreBadWord(bad + 1), c.risk),
      _ when complete => (l.deskOnbRestoreAllOk(length), c.ok),
      _ when e.checksumOk == false && e.typingLast => (null, null),
      _ when e.checksumOk == false && e.checksumFirm => (l.deskOnbRestoreChecksumFirm, c.risk),
      _ when e.checksumOk == false => (l.deskOnbRestoreChecksumSoFar(e.span), c.warn),
      _ => (null, null),
    };
    return EOnbFrame(
      sideTitle: l.deskOnbRestoreSide,
      steps: _rail(l, 0),
      title: l.deskOnbStepPhrase,
      lead: _link ? l.linkSetupPhraseLead : l.deskOnbRestoreWordsLead,
      onBack: () => nav.back(),
      width: EOnbFrame.wide,
      actions: [
        // Names the length, so a typed 12-word phrase is never taken for 24 by mistake.
        EButton.primary(
          label: l.commonContinue,
          busy: _checking,
          onPressed: complete && !_checking ? _toAccount : null,
          semanticsId: TrustIds.restoreNext,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The link's lead says why the phrase; how to fill the boxes is this line.
          if (_link) ...[
            Text(l.deskOnbRestoreWordsLead, key: const ValueKey('restore-link-sub'), style: ts.small),
            SizedBox(height: Sp.x3),
          ],
          // How many words are in, and the ways to fill the boxes other than typing.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Sp.x3,
            runSpacing: Sp.x2,
            children: [
              Wrap(
                spacing: Sp.x3,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(header: true, child: Text(l.deskOnbRestoreWords, style: ts.label)),
                  Text(l.deskOnbRestoreFilledOf(filled, length), style: ts.caption.copyWith(color: complete ? c.ok : null)),
                ],
              ),
              Wrap(
                spacing: Sp.x2,
                runSpacing: Sp.x2,
                children: [
                  EButton(label: l.commonPaste, icon: EIcons.paste, size: EBtnSize.sm, onPressed: pasteClipboard),
                  DeskScanButton(key: const ValueKey('restore-scan'), size: EBtnSize.sm, onScan: scanPhrase),
                  EButton(label: l.deskOnbRestoreClear, size: EBtnSize.sm, onPressed: filled == 0 ? null : e.clear),
                ],
              ),
            ],
          ),
          SizedBox(height: Sp.x3),
          PhraseGrid(entry: e, autofocus: true, onSubmit: _toAccount, firstId: TrustIds.restorePhrase),
          SizedBox(height: Sp.x3),
          const DeskNoCameraLine(),
          // One line, always there, so the grid never moves when the verdict changes.
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: 20.u),
            child: status == null ? null : Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 2.u),
                    child: Icon(
                      tone == c.risk
                          ? EIcons.error
                          : tone == c.ok
                          ? EIcons.check
                          : EIcons.info,
                      size: Ctl.iconSm,
                      color: tone ?? c.faint,
                    ),
                  ),
                  SizedBox(width: Sp.x2),
                  Expanded(child: Text(status, style: ts.small.copyWith(color: tone))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
