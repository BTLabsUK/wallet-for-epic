// SPDX-License-Identifier: Apache-2.0
/// The page after "Create my wallet": the code for the first payment, at once.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../connection_state.dart';
import '../../errors.dart';
import '../../l10n.dart';
import '../../network_gate.dart';
import '../../payment_prefs.dart';
import '../../phone_tor.dart';
import '../../presence/receive_watch.dart' show startReceiveWatch;
import '../../providers.dart';
import '../../screen_brightness.dart';
import '../../secure_screen.dart' show keepScreenOn;
import '../../settings.dart';
import '../../settings_file/settings_providers.dart' show hostSettingsProvider;
import '../../slate_files.dart';
import '../adaptive.dart';
import '../common.dart';
import '../epic1/epic1_receive.dart';
import '../kit/kit_button.dart';
import '../kit/kit_copy.dart';
import '../kit/kit_ground.dart';
import '../kit/kit_group.dart';
import '../kit/kit_icons.dart';
import '../kit/kit_qr_glyph.dart';
import '../kit/kit_row.dart';
import '../kit/kit_sheet.dart';
import '../kit/kit_tokens.dart';
import '../net_block.dart';
import '../receive_other.dart';
import '../receive_screen.dart';
import '../scan_screen.dart' show offersQrPayment;
import '../status.dart' show EpicboxState;
import '../theme/logo_qr.dart';
import '../theme/tokens.dart';
import '../tor_ui.dart' show torShown;
import 'first_payment.dart';

/// Keys of the page's two buttons, for tests.
const Key firstReceiveGoKey = ValueKey('first-receive-go');
const Key firstReceiveMoreKey = ValueKey('first-receive-more');

/// "Your wallet is ready": the epic1 code (the Legacy Epicbox one while epic1 is off), one line
/// that says whether a payment can arrive, and the way to the wallet. Copy, Share and the other
/// ways to receive are in More options. The screen stays bright and on while the code shows.
/// The payment itself is Home's to notice: it opens the payment's page over this one.
class FirstReceiveScreen extends ConsumerStatefulWidget {
  const FirstReceiveScreen({super.key});

  @override
  ConsumerState<FirstReceiveScreen> createState() => _FirstReceiveScreenState();
}

class _FirstReceiveScreenState extends ConsumerState<FirstReceiveScreen> {
  late final AppLifecycleListener _front;
  bool _bright = false;

  @override
  void initState() {
    super.initState();
    firstReceiveScreensOpen++;
    _front = AppLifecycleListener(onResume: () => _hold(true), onHide: () => _hold(false));
    _hold(true);
  }

  @override
  void dispose() {
    firstReceiveScreensOpen--;
    _front.dispose();
    _hold(false);
    super.dispose();
  }

  void _hold(bool on) {
    if (on == _bright) return;
    _bright = on;
    unawaited(on ? QrBrightness.holdFullBrightness() : QrBrightness.releaseBrightness());
    unawaited(keepScreenOn(on));
  }

  Future<void> _more({required String address, String? qr, required OtherWays ways}) async {
    final l = context.l10n;
    final files = ref.read(slateFilesProvider);
    final logo = qr == null ? QrLogo.bt : QrLogo.epic1;
    final action = await showKitSheet<_More>(
      context: context,
      builder: (sheet) {
        final accent = sheet.tokens.accentText;
        return KitSheet(
          title: l.settingsRescanMoreOptions,
          titleGap: 8,
          actionsTop: 14,
          secondary: KitButton(label: l.commonCancel, kind: KitButtonKind.ghost, onPressed: () => Navigator.of(sheet).pop()),
          child: KitGroup(
            onSheet: true,
            children: [
              KitCopy(
                text: () => address,
                // A copied address is about to be paid: the wallet watches for it a while.
                onCopied: () => startReceiveWatch(ref, l),
                builder: (context, copied, copy) => KitRow(
                  size: KitRowSize.sheet,
                  leading: KitIconWell(KitIcons.copy, color: accent),
                  title: copied ? l.scanCopied : l.txDetailsCopyAddress,
                  trailing: KitCopiedMark(copied: copied, idle: const SizedBox(width: 16)),
                  onTap: copy,
                ),
              ),
              if (files.canShare || files.canShareText)
                KitRow(
                  size: KitRowSize.sheet,
                  leading: KitIconWell(KitIcons.share, color: accent),
                  title: l.commonShare,
                  onTap: () => Navigator.of(sheet).pop(_More.share),
                ),
              if (ways.any)
                KitRow(
                  size: KitRowSize.sheet,
                  leading: KitIconWell.child(KitQrGlyph(color: accent)),
                  title: l.phoneRecvOther,
                  chevron: true,
                  onTap: () => Navigator.of(sheet).pop(_More.ways),
                ),
            ],
          ),
        );
      },
    );
    if (!mounted) return;
    switch (action) {
      case null:
        break;
      case _More.share:
        startReceiveWatch(ref, l);
        await shareAddress(context, ref, address: address, qr: qr, chain: ref.read(walletConfigProvider)?.chain, logo: logo);
      case _More.ways:
        await showOtherWays(context, ways: ways, onCode: _otherCode);
    }
  }

  /// The other address as the code: Receive shows it, and keeps the choice.
  void _otherCode(ReceiveCode code) {
    ref.read(appSettingsProvider.notifier).setReceiveCode(code);
    unawaited(
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const KitGround(child: ReceiveScreen())),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final payments =
        ref.watch(appSettingsProvider.select((s) => s.value?.payments)) ??
        (ref.watch(phonePaymentsProvider) ? PaymentPrefs.phoneDefaults : PaymentPrefs.defaults);
    final address = ref.watch(addressProvider);
    final noServer = ref.watch(hostSettingsProvider.select((h) => h.epicboxServers.isEmpty));
    final legacy = payments.epicbox && !noServer ? address.value : null;
    final epic1 = ref.watch(epic1OnProvider);
    final made = epic1 ? ref.watch(epic1PublicProvider).value : null;
    final shown = made?.address ?? (epic1 ? null : legacy);
    final ways = OtherWays(
      code: made == null || legacy == null ? null : ReceiveCode.epicbox,
      inPerson: payments.directQr && offersQrPayment(ref),
      file: true,
      tor: ref.watch(phoneTorProvider.select(torShown)),
    );
    final Widget code;
    if (made != null) {
      code = ReceiveQr(address: made.qr, semanticsLabel: l.receiveEpic1QrLabel, logo: QrLogo.epic1);
    } else if (shown != null) {
      code = ReceiveQr(address: shown);
    } else if (address.hasError) {
      code = ErrorText(describeError(l, address.error!));
    } else {
      // The code's room, so nothing moves when it comes.
      code = const SizedBox(
        height: Kit.qr + 28,
        child: Center(child: SizedBox(width: Kit.qr, child: LinearProgressIndicator())),
      );
    }
    final text = KitType.body.copyWith(color: t.dim);
    // The code in the middle of a phone, its buttons at the bottom as on Welcome. A wide window
    // keeps them together in its middle.
    final compact = WidthClass.of(context) == WidthClass.compact;
    final top = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l.firstReceiveTitle, textAlign: TextAlign.center, style: KitType.pageTitle.copyWith(color: t.text)),
        ),
        const SizedBox(height: 6),
        Text(l.firstReceiveBody, textAlign: TextAlign.center, style: text),
        const SizedBox(height: 22),
        code,
        const SizedBox(height: 18),
        if (shown != null) Text(l.firstReceiveHint, textAlign: TextAlign.center, style: KitType.body.copyWith(color: t.text)),
        const SizedBox(height: 16),
        const _ArrivalLine(),
        const SizedBox(height: 28),
      ],
    );
    final buttons = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KitButton(
          key: firstReceiveGoKey,
          label: l.firstReceiveGo,
          kind: KitButtonKind.quiet,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(height: 8),
        KitButton(
          key: firstReceiveMoreKey,
          label: l.settingsRescanMoreOptions,
          kind: KitButtonKind.ghost,
          tall: true,
          onPressed: shown == null ? null : () => _more(address: shown, qr: made?.qr, ways: ways),
        ),
      ],
    );
    return SlotScaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, room) => SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: room.maxHeight, maxWidth: 600),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(Kit.gutter, 28, Kit.gutter, compact ? 14 : 24),
                  child: Column(
                    mainAxisAlignment: compact ? MainAxisAlignment.spaceBetween : MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [if (compact) const SizedBox.shrink(), top, buttons],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _More { share, ways }

/// "Waiting for the payment" while one can arrive, "Payment coming in" once it is in the list,
/// "Connecting" until the server answered. A connection that is off says what Receive says.
class _ArrivalLine extends ConsumerWidget {
  const _ArrivalLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final coming = ref.watch(homeProvider.select((h) => firstPaymentOf(h.value?.transactions ?? const []) != null));
    if (!coming && watchNetBlock(context, ref).byMode) return EpicboxOffByMode(mode: ref.watch(networkModeProvider));
    final epicbox = ref.watch(walletStatusProvider.select((s) => s.epicbox));
    final (String word, Color dot) = switch (epicbox) {
      _ when coming => (l.firstReceiveComing, t.info),
      EpicboxState.online => (l.firstReceiveWaiting, t.ok),
      EpicboxState.connecting || null => (l.netStatusConnecting, t.dim),
      EpicboxState.offline || EpicboxState.blocked => ('', t.dim),
    };
    if (word.isEmpty) return const Epic1ListeningLine();
    return Semantics(
      container: true,
      liveRegion: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dot,
                boxShadow: [BoxShadow(color: dot.withValues(alpha: .16), spreadRadius: 3)],
              ),
            ),
          ),
          const SizedBox(width: 9),
          Flexible(child: Text(word, style: KitType.rowSub.copyWith(color: coming ? t.info : t.dim))),
        ],
      ),
    );
  }
}
