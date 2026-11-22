// SPDX-License-Identifier: Apache-2.0
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trust_ids.dart';
import '../../data/desk_errors.dart' show deskErrorText;
import '../../data/method_names.dart';
import '../../../network.dart' show EpicboxRelay;
import '../../../network_gate.dart' show NetBlock, NetBlockByMode;
import '../../../connection_grace.dart' show connectionGraceProvider;
import '../../data/net_mode_view.dart';
import '../../data/tor_view.dart';
import '../../app/tour.dart';
import '../../desk_l10n.dart';
import '../../widgets/http_addresses.dart';
import '../../widgets/http_reach.dart' show deskHttpReachClosedProvider;
import '../../data/pairing_state.dart' show deskInvoicesShownProvider, deskPairsProvider;
import '../../widgets/kit.dart';
import '../../widgets/pay_steps.dart' show DeskPaymentSteps;
import '../../widgets/tor_chip.dart';
import '../invoices/invoice_parts.dart' show InvButton, InvW;
import 'epicbox_notice.dart';
import 'tx_files_card.dart' show TxFilesCard;
import '../epic1/link_card.dart';
import '../settings/settings_mailboxes.dart' show deskMailboxListProvider;
import '../../../mailboxes.dart' show noMailboxReachable;
import '../../../ui/network_mode_text.dart' show networkModeName, statusOffByModeWord;
import '../settings/prefs.dart' show SettingsJump, settingsPrefsProvider;
import '../../../settings_file/host_settings.dart' show appConfig, hostSettings;
import '../../../settings_file/settings_providers.dart' show hostSettingsProvider;
import '../../../scan/scan_router.dart' show EpicUri;
import '../../../epic1.dart' show shortMiddle;
import '../../../l10n.dart' show LocalizedFormatException;
import '../../../models.dart' show slateMessageMaxBytes;
import '../../../utf8_limit.dart';

enum RxEpicbox { on, off, down, blocked }

enum RxHttp { off, on, starting, failed }

enum RxTor { off, on, connecting, failed }

enum RxQr { none, epicbox, http }

/// Argument of the Receive route, for the tour: which method is on, starting or
/// failed, and which QR code is revealed. The page sets the methods on or off as asked and
/// shows the starting and failed states over the real status.
class ReceiveArgs {
  const ReceiveArgs({this.epicbox = RxEpicbox.on, this.http = RxHttp.off, this.tor = RxTor.off, this.qr = RxQr.none});

  final RxEpicbox epicbox;
  final RxHttp http;
  final RxTor tor;
  final RxQr qr;
}

class ReceiveScreen extends ConsumerStatefulWidget {
  const ReceiveScreen({super.key, this.arg});

  final Object? arg;

  @override
  ConsumerState<ReceiveScreen> createState() => _ReceiveScreenState();
}

class _ReceiveScreenState extends ConsumerState<ReceiveScreen> {
  ReceiveArgs? _args;
  String? _http;
  String? _tor;
  final Set<TxMethod> _busy = {};

  /// Ask for an amount: the fields are open, and what they hold. A valid amount puts the
  /// address with it in the code, as a link to copy.
  bool _askOpen = false;

  /// Show as a code was pressed on the Epicbox address: it takes the epic1 code's place until
  /// pressed again. A reopened Receive starts on epic1.
  bool _classic = false;

  final _askAmount = TextEditingController();
  final _askNote = TextEditingController();

  @override
  void dispose() {
    _askAmount.dispose();
    _askNote.dispose();
    super.dispose();
  }

  /// The amount typed under Ask for an amount; null while it is empty, zero or refused.
  int? get _askValue {
    if (_askAmount.text.trim().isEmpty) return null;
    try {
      final v = parseEpicIn(context.l10n, _askAmount.text);
      return v > 0 ? v : null;
    } on LocalizedFormatException {
      return null;
    }
  }

  /// [addr] with the asked amount as an `epic:` link, or null when the fields are closed or hold
  /// no amount: the code then stays the plain address.
  String? _askLink(String? addr) {
    final amount = _askOpen ? _askValue : null;
    if (addr == null || addr.isEmpty || amount == null) return null;
    return EpicUri.build(addr, amount: BigInt.from(amount), note: _askNote.text.trim());
  }

  Widget _askBlock(String? addr) {
    final l = context.l10n;
    final ts = context.ts;
    if (addr == null || addr.isEmpty) return const SizedBox.shrink();
    if (!_askOpen) {
      return Align(
        alignment: Alignment.centerLeft,
        child: EButton(
          key: const ValueKey('rx-ask-open'),
          label: l.deskRecvAskOpen,
          icon: EIcons.request,
          size: EBtnSize.sm,
          onPressed: () => setState(() => _askOpen = true),
        ),
      );
    }
    final link = _askLink(addr);
    final bad = _askAmount.text.trim().isNotEmpty && _askValue == null;
    return Column(
      key: const ValueKey('rx-ask'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EField(
          label: l.deskRecvAskAmount,
          child: EInput(
            key: const ValueKey('rx-ask-amount'),
            controller: _askAmount,
            mono: true,
            invalid: bad,
            hint: '0',
            semanticLabel: l.deskRecvAskAmount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            onChanged: (_) => setState(() {}),
            trailing: Text(epicUnit, style: ts.small.copyWith(color: context.dc.dim)),
          ),
        ),
        SizedBox(height: Sp.x3),
        EField(
          label: l.deskRecvAskNote,
          optional: true,
          child: EInput(
            key: const ValueKey('rx-ask-note'),
            controller: _askNote,
            semanticLabel: l.deskRecvAskNote,
            inputFormatters: const [Utf8LengthLimiter(slateMessageMaxBytes)],
            onChanged: (_) => setState(() {}),
          ),
        ),
        SizedBox(height: Sp.x3),
        if (link != null) ...[
          Text(l.deskRecvAskHint, key: const ValueKey('rx-ask-hint'), style: ts.small),
          SizedBox(height: Sp.x3),
        ],
        Wrap(
          spacing: Sp.x3,
          runSpacing: Sp.x2,
          children: [
            ECopyButton(key: const ValueKey('rx-ask-copy'), text: link, label: l.deskRecvAskCopy, withLabel: true, kind: EBtnKind.secondary, size: EBtnSize.sm),
            EButton.ghost(
              key: const ValueKey('rx-ask-close'),
              label: l.deskRecvAskClose,
              size: EBtnSize.sm,
              onPressed: () => setState(() {
                _askOpen = false;
                _askAmount.clear();
                _askNote.clear();
              }),
            ),
          ],
        ),
      ],
    );
  }
  final Map<TxMethod, GlobalKey> _panels = {for (final m in TxMethod.values) m: GlobalKey()};

  @override
  void initState() {
    super.initState();
    final a = widget.arg;
    _args = a is ReceiveArgs ? a : null;
    final api = ref.read(deskApiProvider);
    if (DeskFeatures.tor) {
      unawaited(
        api.torAddress().then(
          (v) => mounted ? setState(() => _tor = v.isEmpty ? v : parseAddress(v, api).canonical) : null,
          onError: (Object _) => null,
        ),
      );
    }
    final args = _args;
    if (args != null) {
      final n = ref.read(deskProvider.notifier);
      // The container, not ref: the screen can be gone before these awaits finish.
      final c = ProviderScope.containerOf(context, listen: false);
      Future.microtask(() async {
        await n.setEpicboxListening(args.epicbox != RxEpicbox.off);
        await n.setHttp(args.http != RxHttp.off);
        if (DeskFeatures.tor && args.tor != RxTor.off) {
          // The Tor address shows while Link · Tor is on (Settings › Transactions) and Tor runs.
          final s = c.read(deskProvider).settings;
          if (!s.payments.linkTor) await n.saveSettings(s.copyWith(payments: s.payments.copyWith(linkTor: true)));
        }
        if (DeskFeatures.tor) await n.setTor(args.tor != RxTor.off);
      });
    }
  }

  /// The real status with the tour's starting and failed states laid over it.
  ServiceStatus? _status(ServiceStatus? s) {
    final a = _args;
    if (s == null || a == null) return s;
    final blocked = a.epicbox == RxEpicbox.blocked;
    final epicbox = a.epicbox == RxEpicbox.down || blocked ? ServiceHealth.down : s.epicboxHealth;
    final http = switch (a.http) {
      RxHttp.starting => ServiceHealth.checking,
      RxHttp.failed => ServiceHealth.down,
      _ => s.httpListener,
    };
    final tor = switch (a.tor) {
      RxTor.connecting => ServiceHealth.checking,
      RxTor.failed => ServiceHealth.down,
      _ => s.tor,
    };
    return ServiceStatus(
      node: s.node,
      nodeHealth: s.nodeHealth,
      nodeHeight: s.nodeHeight,
      epicbox: s.epicbox,
      epicboxHealth: epicbox,
      epicboxBlocked: blocked || s.epicboxBlocked,
      epicboxInstead: blocked ? EpicboxRelay(host: hostSettings.epicboxServers.last.host) : s.epicboxInstead, // l10n-ok: tour shot relay
      httpListener: http,
      tor: tor,
      httpProblem: a.http == RxHttp.failed ? HttpProblem.portInUse : s.httpProblem,
      httpProblemPort: a.http == RxHttp.failed ? appConfig.httpListenPort : s.httpProblemPort,
      torProgress: a.tor == RxTor.connecting ? 45 : s.torProgress,
      torProblem: a.tor == RxTor.failed ? 'Tor could not connect to the network.' : s.torProblem, // l10n-ok: tour shot state
      torCanSend: a.tor == RxTor.connecting ? false : s.torCanSend,
      torIncluded: s.torIncluded,
      syncProgress: s.syncProgress,
      lastUpdate: s.lastUpdate,
      notice: s.notice,
    );
  }

  /// The HTTP address follows the listener: read again whenever it runs.
  Future<void> _readHttp() async {
    final a = await ref.read(deskApiProvider).httpAddress();
    if (mounted && a != _http) setState(() => _http = a);
  }

  Future<void> _toggle(TxMethod m, bool on) async {
    // Offline and Tor only without Tor: no listener starts (Epicbox, HTTP, Tor itself).
    if (on && ref.read(m == TxMethod.http ? deskNodeBlockProvider : deskNetBlockProvider) != NetBlock.none) return;
    setState(() => _busy.add(m));
    final n = ref.read(deskProvider.notifier);
    try {
      switch (m) {
        case TxMethod.epicbox:
          await n.setEpicboxListening(on);
        case TxMethod.http:
          await n.setHttp(on);
        case TxMethod.tor:
          // Tor for payments alone (Link · Tor, item 2): Retry starts that tor again and leaves
          // the Tor switch of Network & privacy as it is.
          final s = ref.read(deskProvider).settings;
          if (on && !s.tor && torPayWantedIn(s)) {
            await n.retryTorPay();
          } else {
            await n.setTor(on);
          }
        case TxMethod.file:
          break;
      }
    } on Object catch (e) {
      if (mounted) showEToast(context, on ? context.l10n.deskRecvTurnOnFailed(_name(context.l10n, m)) : context.l10n.deskRecvTurnOffFailed(_name(context.l10n, m)), text: deskErrorText(e, context.l10n), tone: ETone.risk);
    } finally {
      if (mounted) setState(() => _busy.remove(m));
    }
  }

  static String _name(AppLocalizations l, TxMethod m) => methodLabel(l, m);

  bool _switchOn(TxMethod m, ServiceStatus? s, DeskSettings settings) => switch (m) {
    TxMethod.epicbox => s != null && s.epicboxHealth != ServiceHealth.off,
    TxMethod.http => s != null && s.httpListener != ServiceHealth.off,
    TxMethod.tor => settings.tor || torPayWantedIn(settings),
    TxMethod.file => false,
  };

  /// The reach check said the internet does not reach Link · HTTP's port.
  bool get _reachClosed => ref.watch(deskHttpReachClosedProvider);

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(deskProvider);
    final status = _status(st.status);
    if (status?.httpListener == ServiceHealth.ok) unawaited(_readHttp());
    final nav = ref.read(deskNavProvider.notifier);
    final l = context.l10n;
    // The Epicbox switch off (Settings › Transactions): no address to hand out; a notice says
    // where it is turned on and that senders' payments wait at the relay meanwhile.
    // With epic1 on, its address panel is the page's main code and the Epicbox address a
    // compact panel among the other ways; Show as a code swaps today's Epicbox panel back in.
    final e1Made = ref.watch(deskEpic1OnProvider) ? ref.watch(deskEpic1PublicProvider).value : null;
    final legacy = st.settings.payments.epicbox;
    final e1Main = e1Made != null && !(_classic && legacy);
    final epicbox = TourTarget(
      id: 'receive-epicbox',
      child: e1Main
          ? Epic1ReceivePanel(
              made: e1Made,
              line: _epic1Line(st, status),
              onMailboxes: _noMailbox ? () => ref.read(settingsPrefsProvider.notifier).jumpTo(SettingsJump.mailboxes) : null,
              onInvoice: _invoicesOn ? _issueInvoice : null,
            )
          : legacy
          ? _epicboxPanel(st, status, e1: e1Made?.address)
          : _epicboxOffNotice(nav),
    );
    // Settings › Transactions: Link · Tor's panel while its switch is on: it starts tor for payments
    // by itself (item 2), or the Tor switch runs it; Link · HTTP's while the Tor switch is off
    // (it stops the clearnet listener), or while its listener still runs. Off, Link · HTTP's
    // panel is one line with its switch, so it is turned on again here.
    final p = st.settings.payments;
    final torPanel = DeskFeatures.tor && p.linkTor && (st.settings.tor || torPayWantedIn(st.settings));
    final httpPanel = (!st.settings.tor || status?.httpListener == ServiceHealth.ok);
    final tor = netTorState(st.settings, status);
    // The tor behind the Tor address, whoever started it.
    final torRx = torProcessState(st.settings, status);
    final net = deskNetBlock(st);
    // Settings › Transactions › File; a file send waiting for its response keeps the panel (Finalize).
    final files = st.settings.payments.directFile || st.pendingFiles > 0
        ? TourTarget(id: 'receive-files', child: TxFilesCard(offlineNode: deskOfflineUsesNode(st)))
        : null;
    final others = [
      if (e1Main && legacy) _legacyPanel(st, status),
      if (e1Made != null) const Epic1OtherWays(),
      if (e1Main) ?files,
      if (torPanel) _torPanel(st, status),
      if (httpPanel) _httpPanel(st, status),
    ];
    final mainFiles = e1Main ? null : files;
    final arriving = _arriving(st);
    Widget head({required bool inBar}) => ESectionHead(
      l.deskRecvOtherWays,
      top: 0,
      bottom: inBar ? 0 : null,
      trailing: EButton.ghost(
        key: e1Made == null ? null : const ValueKey('e1-link-settings'),
        label: l.deskRecvSettings,
        icon: EIcons.settings,
        size: EBtnSize.inline,
        onPressed: () => nav.go(DeskRoute.settingsReceiving),
      ),
    );
    List<Widget> gap(List<Widget> xs) => [
      for (var i = 0; i < xs.length; i++) ...[if (i > 0) SizedBox(height: Sp.x3), xs[i]],
    ];
    // Two columns (docs/desktop-ui.md, Two-column pages): the head of the side column sits in
    // the page's top bar, so both columns' cards start on one line.
    return LayoutBuilder(
      builder: (context, outer) {
        final wide = math.min(EPage.contentWidth(context, outer.maxWidth), Max.columns) >= Lay.wide;
        final main = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gap([epicbox, ?mainFiles]));
        return EPage(
          title: l.deskRecvTitle,
          // How receiving connects while the Tor switch is on (tor_routes.dart). Nothing with it
          // off: the switch names only what goes over Tor.
          titleTrailing: DeskFeatures.tor && torWay(TorRoute.epicbox, tor) != TorWay.clearnet
              ? TorChip(torWay(TorRoute.epicbox, tor), quiet: _torBanner(st, status))
              : null,
          width: EPageWidth.full,
          sideHead: wide && others.isNotEmpty ? head(inBar: true) : null,
          child: ConstrainedBox(
            // Wide enough at large windows for the QR beside the address and room for Other
            // ways.
            constraints: BoxConstraints(maxWidth: Max.columns),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (net != NetBlock.none) ...[_netNotice(net), SizedBox(height: Sp.x4)]
                else if (torPanel && (torRx == TorState.starting || torRx == TorState.failed) && (torRx == TorState.starting || !ref.watch(connectionGraceProvider))) ...[_torNotice(torRx), SizedBox(height: Sp.x4)],
                if (arriving != null) ...[_arrivalCard(arriving, nav), SizedBox(height: Sp.x4)],
                if (wide && others.isNotEmpty)
                  PageColumns(
                    main: main,
                    side: TourTarget(
                      id: 'receive-others',
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gap(others)),
                    ),
                  )
                else if (wide)
                  main
                else ...[
                  epicbox,
                  if (others.isNotEmpty) ...[
                    SizedBox(height: Sp.x8),
                    TourTarget(
                      id: 'receive-others',
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [head(inBar: false), ...gap(others)]),
                    ),
                  ],
                  if (mainFiles != null) ...[SizedBox(height: Sp.x3), mainFiles],
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  /// Epicbox off in Settings › Transactions: in the address panel's place.
  Widget _epicboxOffNotice(DeskNav nav) {
    final l = context.l10n;
    return ENotice(
      key: const ValueKey('rx-epicbox-off'),
      icon: EIcons.epicbox,
      title: l.netBlockEpicboxOff,
      text: l.receiveEpicboxOffText,
      actions: [EButton(label: l.deskRecvSettings, icon: EIcons.settings, size: EBtnSize.inline, onPressed: () => nav.go(DeskRoute.settingsReceiving))],
    );
  }

  /// The network mode holds receiving: the address stays to hand out, the file panel works.
  Widget _netNotice(NetBlock net) {
    final l = context.l10n;
    final offline = net.byMode;
    final modeName = networkModeName(l, deskNetMode(ref.read(deskProvider)));
    return ENotice(
      key: const ValueKey('rx-net-blocked'),
      // Waiting for Tor is in progress (blue ⓘ); Node only and Kill switch are the user's choice (calm).
      tone: offline ? ETone.neutral : ETone.info,
      icon: offline ? EIcons.lanOff : null,
      title: offline ? l.receiveEpicboxOffMode(modeName) : netBlockReason(l, net)!,
      text: offline ? l.receiveEpicboxOffModeBody(modeName) : l.deskNetRecvWaitTorText,
      actions: [EButton(label: l.netChangeLink, size: EBtnSize.inline, onPressed: () => ref.read(settingsPrefsProvider.notifier).jumpTo(SettingsJump.network))],
    );
  }

  /// Whether the page's banner says Tor is not connected ([_torNotice]): then it is the one
  /// place that explains it and offers Retry; the Tor line keeps only its state, the chip its
  /// neutral look.
  bool _torBanner(DeskState st, ServiceStatus? status) {
    final p = st.settings.payments;
    final torPanel = DeskFeatures.tor && p.linkTor && (st.settings.tor || torPayWantedIn(st.settings));
    return torPanel && deskNetBlock(st) == NetBlock.none && torProcessState(st.settings, status) == TorState.failed;
  }

  /// Tor starting or not connected: what it holds up, and Retry or Settings when it failed.
  Widget _torNotice(TorState tor) {
    final failed = tor == TorState.failed;
    final busy = _busy.contains(TxMethod.tor);
    final l = context.l10n;
    return ENotice(
      key: const ValueKey('rx-tor-notice'),
      tone: failed ? ETone.risk : ETone.info,
      title: failed ? l.deskRecvTorNotConnected : l.deskRecvTorStarting,
      text: failed ? l.deskRecvTorDownText : l.deskRecvTorStartingText,
      actions: [
        if (failed) ...[
          // Retry only: turning Tor off is never the fix an error offers.
          EButton(label: l.commonRetry, icon: EIcons.refresh, size: EBtnSize.inline, busy: busy, onPressed: busy ? null : () => _toggle(TxMethod.tor, true)),
        ],
      ],
    );
  }

  Widget? _retry(TxMethod m, MethodLine line) {
    if (!line.retry) return null;
    final busy = _busy.contains(m);
    return EButton(
      label: m == TxMethod.http ? context.l10n.deskRecvTryAgain : context.l10n.commonRetry,
      icon: EIcons.refresh,
      size: EBtnSize.sm,
      busy: busy,
      onPressed: busy ? null : () => _toggle(m, true),
    );
  }

  /// The address Receive does not show as a code, in one row under the shown one: what it is,
  /// the address cut in the middle, Copy and Show QR code, which swaps the two. The label and
  /// the address share the room the buttons leave (the label at most three fifths of it, the
  /// address the rest), so the row fits at any width and text size and the buttons end at the
  /// card's right edge, as the card's switch and the other cards' buttons.
  Widget _otherCode(String other, {required bool epic1}) {
    final l = context.l10n;
    final ts = context.ts;
    return Row(
      key: const ValueKey('rx-other-code'),
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: math.max(0, box.maxWidth - Sp.x3) * 0.6),
                  child: Text(epic1 ? l.receiveEpic1Label : l.deskRecvEpicboxAddress, style: ts.small, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                SizedBox(width: math.min(Sp.x3, box.maxWidth)),
                // Read out whole; the Epicbox address keeps its test id wherever it sits.
                Expanded(
                  child: TrustId(
                    epic1 ? null : TrustIds.receiveAddress,
                    child: Semantics(
                      label: other,
                      excludeSemantics: true,
                      child: Text(shortMiddle(other, keep: 28), style: ts.mono(size: Fs.sm), maxLines: 1, overflow: TextOverflow.clip),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ECopyButton(text: other, label: epic1 ? l.deskRecvCopyEpic1 : l.deskRecvCopyEpicbox),
        SizedBox(width: Sp.x2),
        EButton(key: const ValueKey('rx-show-code'), label: l.deskKitQrShow, icon: EIcons.qr, size: EBtnSize.sm, onPressed: () => setState(() => _classic = !_classic)),
      ],
    );
  }

  /// The Epicbox listener's line: what it says, or the network mode holding it.
  MethodLine? _epicboxLine(DeskState st, ServiceStatus? status) {
    final l = context.l10n;
    if (status == null) return null;
    if (deskNetBlock(st).byMode) return MethodLine(statusOffByModeWord(l, deskNetMode(st)), EState.off, detail: l.statusOffByModeDetailNet);
    return methodStateLine(l, TxMethod.epicbox, status, st.settings, epicmail: statusRelayIsEpicmail(ref, status));
  }

  /// Whether payments to the epic1 address can arrive: "No mailbox can be reached." while every
  /// mailbox fails, "Listening for payments" while the listener is connected, its own state
  /// otherwise.
  MethodLine? _epic1Line(DeskState st, ServiceStatus? status) {
    if (_noMailbox) return MethodLine(context.l10n.deskRecvNoMailbox, EState.risk);
    final line = _epicboxLine(st, status);
    return line == null || line.state != EState.ok ? line : MethodLine(context.l10n.phoneRecvListening, EState.ok, brand: line.brand);
  }

  /// Every epic1 mailbox fails: the line says so and links to the list.
  bool get _noMailbox =>
      noMailboxReachable(ref.watch(deskMailboxListProvider), told: ref.read(deskMailboxListProvider.notifier).told);

  /// Invoices: ask a paired contact to pay.
  bool get _invoicesOn => ref.watch(deskInvoicesShownProvider) && ref.watch(deskPairsProvider);

  void _issueInvoice() => ref.read(deskNavProvider.notifier).go(DeskRoute.invoiceIssue);

  /// The Legacy Epicbox address beside the epic1 panel: its switch, the address in one row
  /// with Show as a code, and its state.
  Widget _legacyPanel(DeskState st, ServiceStatus? status) {
    const m = TxMethod.epicbox;
    final l = context.l10n;
    final addr = st.epicboxAddress;
    final net = deskNetBlock(st);
    final line = _epicboxLine(st, status);
    final noServer = ref.read(hostSettingsProvider).epicboxServers.isEmpty;
    return _MethodPanel(
      key: _panels[m],
      method: m,
      title: l.deskSlSetupEpicboxOn,
      state: line?.state ?? EState.off,
      switchOn: _switchOn(m, status, st.settings),
      busy: _busy.contains(m) || status == null,
      onSwitch: status == null || net != NetBlock.none ? null : (v) => _toggle(m, v),
      grown: true,
      small: const SizedBox.shrink(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (noServer)
            _noEpicboxNotice()
          else if (addr == null)
            const Align(alignment: Alignment.centerLeft, child: ESpinner())
          else if (addr.isEmpty)
            Text(l.deskRecvAddressUnreadable, style: context.ts.small)
          else ...[
            _otherCode(addr, epic1: false),
            SizedBox(height: Sp.x3),
            if (line == null) const Align(alignment: Alignment.centerLeft, child: ESpinner()) else EStateLine(line, key: const ValueKey('rx-state-epicbox')),
            if (status?.epicboxHealth == ServiceHealth.down && !net.byMode) ...[SizedBox(height: Sp.x3), EpicboxDownNotice(sentence: false, status: status)],
          ],
        ],
      ),
    );
  }

  Widget _noEpicboxNotice() {
    final l = context.l10n;
    return ENotice(
      key: const ValueKey('rx-no-epicbox'),
      title: l.deskSlNoEpicboxTitle,
      text: l.deskSlNoEpicboxText,
      tone: ETone.warn,
      icon: EIcons.epicbox,
      actions: [EButton(label: l.deskRecvSettings, icon: EIcons.settings, size: EBtnSize.inline, onPressed: () => ref.read(deskNavProvider.notifier).go(DeskRoute.settingsReceiving))],
    );
  }

  /// Today's Epicbox panel: epic1 off, or its address swapped in by Show as a code. [e1] is the
  /// epic1 address while epic1 is on, in one row under the code to swap back.
  Widget _epicboxPanel(DeskState st, ServiceStatus? status, {String? e1}) {
    const m = TxMethod.epicbox;
    final ts = context.ts;
    final l = context.l10n;
    final addr = st.epicboxAddress;
    final on = _switchOn(m, status, st.settings);
    final net = deskNetBlock(st);
    final line = _epicboxLine(st, status);
    final health = net.byMode ? null : status?.epicboxHealth;
    final tag = !on
        ? l.deskRecvTagPaused
        : health == ServiceHealth.checking
        ? l.deskRecvTagStarting
        : null;
    // The Epicbox list of the settings file is empty: no server, so no address and no line.
    final noServer = ref.read(hostSettingsProvider).epicboxServers.isEmpty;
    final Widget addressBox = noServer
        ? _noEpicboxNotice()
        : addr == null
        ? Padding(padding: EdgeInsets.symmetric(vertical: Sp.x4), child: ESpinner(size: 20.u))
        : addr.isEmpty
        ? Text(l.deskRecvAddressUnreadable, style: ts.small)
        : Opacity(
            opacity: on ? 1 : 0.6,
            child: EAddress(addr, large: true, copyLabel: l.deskRecvCopyEpicbox, semanticsId: TrustIds.receiveAddress),
          );
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.deskRecvEpicboxIntro, style: ts.bodyDim),
        SizedBox(height: Sp.x4),
        addressBox,
        if (e1 != null && !noServer && addr != null && addr.isNotEmpty) ...[SizedBox(height: Sp.x3), _otherCode(e1, epic1: true)],
        if (!noServer) ...[
          SizedBox(height: Sp.x2),
          Text(l.deskRecvCheckSix, style: ts.caption),
          SizedBox(height: Sp.x4),
          if (line == null) const Align(alignment: Alignment.centerLeft, child: ESpinner()) else EStateLine(line, key: const ValueKey('rx-state-epicbox')),
          if (health == ServiceHealth.down) ...[SizedBox(height: Sp.x3), EpicboxDownNotice(sentence: false, status: status)],
          // An asked amount goes in the Epicbox code; the epic1 panel asks for its own.
          SizedBox(height: Sp.x4),
          _askBlock(addr),
        ],
        if (_invoicesOn) ...[
          SizedBox(height: Sp.x5),
          Wrap(
            spacing: Sp.x3,
            runSpacing: Sp.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InvButton(
                label: context.l10n.deskInvIssueAction,
                icon: EIcons.request,
                width: InvW.lg,
                onPressed: _issueInvoice,
              ),
              Text(context.l10n.deskInvSetReceiveHint, style: ts.small),
            ],
          ),
        ],
      ],
    );
    final qr = addr == null || addr.isEmpty
        ? SizedBox(width: 184.u, height: 184.u)
        : EQrReveal(
            address: _askLink(addr) ?? addr,
            form: QrRevealForm.covered,
            title: l.deskRecvEpicboxAddress,
            tag: tag,
            method: 'epicbox',
            // Shown from the start: no blur, no Show QR (item 17).
            fixed: true,
          );
    return _MethodPanel(
      key: _panels[m],
      method: m,
      title: l.deskRecvEpicboxAddress,
      state: line?.state ?? EState.off,
      switchOn: on,
      busy: _busy.contains(m) || status == null,
      onSwitch: status == null || net != NetBlock.none ? null : (v) => _toggle(m, v),
      grown: true,
      small: const SizedBox.shrink(),
      body: LayoutBuilder(
        builder: (context, box) => box.maxWidth < Lay.lg
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [info, SizedBox(height: Sp.x5), Align(alignment: Alignment.centerLeft, child: qr)])
            : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: info), SizedBox(width: Sp.x6), qr]),
      ),
    );
  }

  /// The newest payment coming in (a receive not yet confirmed), or null. A request this wallet
  /// issued that nobody paid yet is not arriving.
  Tx? _arriving(DeskState st) {
    Tx? best;
    for (final t in st.txs ?? const <Tx>[]) {
      if (t.direction != TxDirection.received || t.coinbase || t.otherWallet) continue;
      if (t.state == TxState.confirmed || t.state == TxState.cancelled) continue;
      if (t.flow == TxFlow.invoice && t.state == TxState.waitingRecipient) continue;
      if (best == null || t.created.isAfter(best.created)) best = t;
    }
    return best;
  }

  /// "+12.5000 from Bob" and the receiving steps while a payment comes in.
  Widget _arrivalCard(Tx tx, DeskNav nav) {
    final l = context.l10n;
    final ts = context.ts;
    final name = tx.contactName;
    final amount = formatEpicL(l, tx.amount);
    return EPanel(
      key: const ValueKey('rx-arrival'),
      padding: EdgeInsets.all(Sp.panel),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(name == null ? l.statusQuietArriving(amount) : l.payArrivalFrom('+$amount', name), style: ts.strong),
                ),
              ),
              EButton.ghost(label: l.payOpen, size: EBtnSize.inline, onPressed: () => nav.go(DeskRoute.activity, tx.id)),
            ],
          ),
          SizedBox(height: Sp.x3),
          DeskPaymentSteps(tx: tx, dense: true),
        ],
      ),
    );
  }

  Widget _httpPanel(DeskState st, ServiceStatus? status) {
    const m = TxMethod.http;
    final ts = context.ts;
    final l = context.l10n;
    final on = _switchOn(m, status, st.settings);
    final line = status == null ? null : methodStateLine(context.l10n, m, status, st.settings, reachClosed: _reachClosed);
    final ok = status?.httpListener == ServiceHealth.ok;
    final failed = status?.httpListener == ServiceHealth.down;
    final addr = on && _http != null && _http!.isNotEmpty ? _http : null;
    return _MethodPanel(
      key: _panels[m],
      method: m,
      title: l.deskRecvHttpAddress,
      state: line?.state ?? EState.off,
      switchOn: on,
      busy: _busy.contains(m) || status == null,
      // On, the switches are the two addresses' (HttpAddresses): this computer and the
      // internet. Off, the panel's own switch turns it on again.
      onSwitch: status == null ? null : (v) => unawaited(_toggle(m, v)),
      showSwitch: !on,
      grown: on,
      small: line == null ? const SizedBox.shrink() : EStateLine(line, key: const ValueKey('rx-state-http')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HttpAddresses(
            local: addr,
            localBusy: _busy.contains(m) || status == null,
            onLocal: (v) => unawaited(_toggle(m, v)),
            view: (context, address, title) => EQrReveal(
              address: address,
              form: QrRevealForm.compact,
              title: title,
              copyLabel: l.deskRecvCopyHttp,
              addressOpacity: ok ? 1 : 0.6,
              tag: failed ? l.deskRecvTagNotReachable : (ok ? null : l.deskRecvTagStarting),
              method: 'http',
              initiallyShown: _args?.qr == RxQr.http,
            ),
          ),
          SizedBox(height: Sp.x4),
          if (line != null) EStateLine(line, key: const ValueKey('rx-state-http'), trailing: _retry(m, line)),
          if (DeskFeatures.tor) ...[
            SizedBox(height: Sp.x3),
            Text(l.deskRecvHttpTorHintNet, style: ts.caption),
          ],
        ],
      ),
    );
  }

  Widget _torPanel(DeskState st, ServiceStatus? status) {
    const m = TxMethod.tor;
    final ts = context.ts;
    final l = context.l10n;
    final on = _switchOn(m, status, st.settings);
    final full = status == null ? null : methodStateLine(context.l10n, m, status, st.settings);
    // The banner says why and offers Retry: the line keeps its state's dot and word.
    final line = full != null && _torBanner(st, status) ? MethodLine(full.word, full.state) : full;
    final ready = status?.tor == ServiceHealth.ok;
    final failed = status?.tor == ServiceHealth.down || status?.tor == ServiceHealth.slow;
    final addr = _tor;
    final included = status?.torIncluded ?? true;
    return _MethodPanel(
      key: _panels[m],
      method: m,
      title: l.deskRecvDirectTor,
      state: line?.state ?? EState.off,
      switchOn: on && included,
      busy: _busy.contains(m) || status == null,
      onSwitch: null,
      showSwitch: false,
      grown: on && included,
      small: line == null ? const SizedBox.shrink() : EStateLine(line, key: const ValueKey('rx-state-tor')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.deskRecvTorIntroNet, style: ts.bodyDim),
          SizedBox(height: Sp.x4),
          if (addr == null)
            Align(alignment: Alignment.centerLeft, child: ESpinner(size: 20.u))
          else if (addr.isEmpty)
            Text(l.deskRecvAddressUnreadable, style: ts.small)
          else
            EQrReveal(
              address: addr,
              form: QrRevealForm.compact,
              title: l.deskRecvTorAddress,
              copyLabel: l.deskRecvCopyTor,
              addressOpacity: ready ? 1 : 0.6,
              tag: failed ? l.deskRecvTagNotReachable : (ready ? null : l.deskRecvTagStarting),
              caption: Text(l.deskRecvTorOnion, style: ts.caption),
              method: 'tor',
            ),
          SizedBox(height: Sp.x4),
          if (line != null) EStateLine(line, key: const ValueKey('rx-state-tor'), trailing: _retry(m, line)),
        ],
      ),
    );
  }

  /// [offlineNode]: Offline on a node that is not local; the files still run, through it.
}

/// One receiving method: the title row with its switch, then the state line alone
/// ([small]) or the whole [body] when [grown]; the change runs through [ExpandFade].
class _MethodPanel extends StatelessWidget {
  const _MethodPanel({
    super.key,
    required this.method,
    required this.title,
    required this.state,
    required this.switchOn,
    required this.busy,
    required this.onSwitch,
    required this.grown,
    required this.small,
    required this.body,
    this.showSwitch = true,
  });

  /// False for Direct over Tor: the one Tor switch is in Settings › Privacy.
  final bool showSwitch;

  final TxMethod method;
  final String title;
  final EState state;
  final bool switchOn;
  final bool busy;
  final ValueChanged<bool>? onSwitch;
  final bool grown;
  final Widget small;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final ts = context.ts;
    return EPanel(
      key: ValueKey('rx-panel-${method.name}'),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(Sp.panel, Sp.panel, Sp.panel, 0),
            child: Row(
              children: [
                EMethodIcon(method, state, size: 20.u),
                SizedBox(width: Sp.x2p5),
                Expanded(
                  child: Semantics(header: true, child: Text(title, style: ts.h3, maxLines: 1, overflow: TextOverflow.ellipsis)),
                ),
                if (showSwitch) ...[
                  ExcludeSemantics(child: Text(context.l10n.deskRecvReceiving, style: ts.body)),
                  SizedBox(width: Sp.x3),
                  SizedBox(
                    width: 40.u,
                    height: 24.u,
                    child: busy
                        ? Center(child: ESpinner(size: 18.u))
                        : ESwitch(
                            key: ValueKey('rx-switch-${method.name}'),
                            value: switchOn,
                            onChanged: onSwitch,
                            semanticLabel: context.l10n.deskRecvSwitchLabel(title),
                          ),
                  ),
                ],
              ],
            ),
          ),
          if (method != TxMethod.epicbox)
            ExpandFade(
              open: !grown,
              child: Padding(padding: EdgeInsets.fromLTRB(Sp.panel, Sp.x1p5, Sp.panel, Sp.x4), child: small),
            ),
          ExpandFade(
            open: grown,
            child: Padding(padding: EdgeInsets.fromLTRB(Sp.panel, Sp.x3, Sp.panel, Sp.panel), child: body),
          ),
        ],
      ),
    );
  }
}
