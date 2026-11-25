// SPDX-License-Identifier: Apache-2.0
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../advanced.dart';
import '../app_log.dart';
import '../errors.dart';
import '../help/help_content.dart' show HelpId;
import '../first_run_servers_phone.dart';
import '../first_start.dart';
import '../l10n.dart';
import '../providers.dart';
import '../settings.dart';
import '../tor_build.dart';
import '../trust_ids.dart';
import 'common.dart';
import 'devices/link_setup_intro.dart';
import 'help_screen.dart' show openHelp;
import 'kit/kit_brand_tile.dart';
import 'kit/kit_button.dart';
import 'kit/kit_headers.dart';
import 'kit/kit_help_sheet.dart';
import 'kit/kit_icons.dart';
import 'kit/kit_row.dart';
import 'kit/kit_support.dart' show kitId;
import 'kit/kit_tokens.dart';
import 'launch_screen.dart';
import 'tor_wait_screen.dart';
import 'pin.dart';
import 'restore_screen.dart';
import 'theme/brand.dart' show BrandName;
import 'theme/tokens.dart';
import 'work_status.dart';

/// The first-run screen's "Create a new wallet" button, for tests and the tour.
const Key firstRunCreateKey = ValueKey('first-run-create');

/// The first-run screen's "Restore from a phrase" button, for tests and the tour.
const Key firstRunRestoreKey = ValueKey('first-run-restore');

/// The first-run screen's "Link to another device" card, for tests and the tour.
const Key firstRunLinkKey = ValueKey('first-run-link');

/// The first-run screen's "Tor only" row, for tests and the tour.
const Key firstRunTorOnlyKey = ValueKey('first-run-tor-only');

/// First start, and the start after the last wallet was deleted (HANDOFF 7.7, Start-1): the
/// brand in the field, then one block at the foot with the title, its line, Create, Restore and,
/// in Tor builds, the Tor only switch. The choice is a step of its own, before any PIN: with the
/// restore link under the PIN field, a keyboard that covers it leads to a wallet nobody wanted.
/// Create leads to the PIN on the keypad, then the repeat, then the biometrics offer; the wallet
/// is made sealed under it.
///
/// On a fresh install nothing connects until Create or Restore ([firstStartProvider]): the
/// screen answers that first step, with the Tor only switch.

/// The room under the block at the foot, above the system's bottom inset.
const double _welcomeFoot = 14;

/// Between the title's line and the cards, and between the cards and the Tor row.
const double _titleGap = 36;
const double _torGap = 20;

/// A choice card: 72 high at the least, 13 above and below its words.
const double _cardMin = 72;
const double _cardPadV = 13;
const double _cardTile = 44;
const double _cardChevron = 20;

/// What a card's words have of the block's [width]: the tile, the chevron and the gaps taken off.
double _cardWords(double width) => math.max(0.0, width - 12 - _cardTile - 12 - 8 - _cardChevron - 10);

/// The "Tor only" row under the two cards: the title, its line, and the switch ([_torGap] above, 4 in,
/// 52 high at the least).
class _TorOnlyRow extends StatelessWidget {
  const _TorOnlyRow({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    return Semantics(
      container: true,
      toggled: value,
      label: l.undercoverTitle,
      hint: l.phoneWelcomeTorLine,
      excludeSemantics: true,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: kitId(
        TrustIds.welcomeToronly,
        InkWell(
          key: firstRunTorOnlyKey,
          onTap: onChanged == null ? null : () => onChanged!(!value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 0, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l.undercoverTitle, style: KitType.rowTitle.copyWith(color: t.text)),
                        const SizedBox(height: 3),
                        Text(l.phoneWelcomeTorLine, style: KitType.rowSub.copyWith(color: t.dim)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  IgnorePointer(child: ExcludeSemantics(child: KitSwitch(value: value, onChanged: onChanged))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One choice on the first step: an icon tile, the name, its line and a chevron, on a card. The
/// [primary] one carries the gold: a gold tile, a gold tint and a gold edge.
class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    super.key,
    required this.icon,
    required this.iconSize,
    required this.title,
    required this.sub,
    required this.onTap,
    this.id,
    this.primary = false,
  });

  final IconData icon;
  final double iconSize;
  final String title;
  final String sub;
  final VoidCallback? onTap;
  /// The card's stable test id; none for a card that has none yet.
  final String? id;
  final bool primary;

  static TextStyle get titleStyle => KitType.button.copyWith(height: 1.25);
  static TextStyle get subStyle => KitType.rowSub.copyWith(height: 1.35);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return kitId(
      id,
      Semantics(
        button: true,
        enabled: onTap != null,
        excludeSemantics: true,
        label: title,
        hint: sub,
        onTap: onTap,
        child: Material(
          color: primary ? Color.alphaBlend(t.goldSoft, t.group) : t.group,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Kit.rGroup),
            side: BorderSide(color: primary ? t.goldLine : t.hair2),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _cardMin),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, _cardPadV, 10, _cardPadV),
                child: Row(
                  children: [
                    Container(
                      width: _cardTile,
                      height: _cardTile,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: primary ? t.accent : t.fill,
                        borderRadius: BorderRadius.circular(Kit.rAvatar),
                      ),
                      child: Icon(icon, size: iconSize, color: primary ? t.accentInk : t.text),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(title, style: titleStyle.copyWith(color: t.text)),
                          const SizedBox(height: 3),
                          Text(sub, style: subStyle.copyWith(color: t.dim)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(KitIcons.chevron, size: _cardChevron, color: t.faint),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The brand in the field above the block: the brand tile with its gold corner marks over
/// "BT WALLET", both centred in the field. Both grow with the field ([field] high), so a tall
/// phone gets a larger brand in place of an empty band. A short field (large text, a small
/// window) takes the name alone; a shorter one, nothing.
class _WelcomeBrand extends StatelessWidget {
  const _WelcomeBrand({required this.field, required this.width});

  /// The field's height and the block's width.
  final double field;
  final double width;

  /// The field at which the brand is at its smallest and at its largest.
  static const double _small = 180, _large = 420;

  /// The name alone: its width, and the room it asks for.
  static const double _alone = 150, _aloneRoom = 44;

  /// The corner marks' room around the tile.
  static const double _marks = 9;

  @override
  Widget build(BuildContext context) {
    if (field < _aloneRoom) return const SizedBox.shrink();
    final grow = ((field - _small) / (_large - _small)).clamp(0.0, 1.0);
    final tile = 72 + 24 * grow;
    final gap = 14 + 8 * grow;
    final wordWidth = math.min(150 + 40 * grow, width - 8);
    if (field < tile + 2 * _marks + gap + BrandName.heightAt(wordWidth) + 32) {
      return Center(child: BrandName(width: math.min(_alone, width - 8)));
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          KitBrandTile(size: tile, inset: _marks),
          SizedBox(height: gap),
          BrandName(width: wordWidth),
        ],
      ),
    );
  }
}

class FirstRunScreen extends ConsumerStatefulWidget {
  const FirstRunScreen({super.key, this.startCreating = false, this.openLinkIntro = false});

  /// From a screen that stands in for the choice: the PIN step at once, and its Back returns
  /// there.
  final bool startCreating;

  /// Back from the restore in link mode: the intro of "Link to another device" over the
  /// choice, whose Back shows the three cards.
  final bool openLinkIntro;

  @override
  ConsumerState<FirstRunScreen> createState() => _FirstRunScreenState();
}

class _FirstRunScreenState extends ConsumerState<FirstRunScreen> {
  ({String pin, bool biometrics})? _answer;
  String? _error;

  /// "Create a new wallet" was chosen: the PIN step shows.
  bool _creating = false;

  /// Tor only from the first connection.
  late bool _tor = torBuilt && ref.read(networkModeProvider) == NetworkMode.torOnly;

  /// Create or Restore is saving the first step.
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _creating = widget.startCreating;
    if (widget.openLinkIntro) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_openLinkIntro());
      });
    }
  }

  @override
  void dispose() {
    _answer = null;
    super.dispose();
  }

  /// The first step answered, before the PIN or the phrase: Tor only stored (or taken back
  /// after a Back from a later step) and, on a fresh install, the hold on connections ends.
  Future<void> _answerFirstStep() async {
    if (torBuilt && !_tor && ref.read(networkModeProvider) == NetworkMode.torOnly) {
      final settings = await ref.read(appSettingsProvider.future);
      await ref.read(appSettingsProvider.notifier).setAdvanced(settings.advanced.withMode(NetworkMode.standard));
    }
    if (ref.read(firstStartProvider)) {
      await ref.read(firstStartProvider.notifier).complete(undercover: _tor);
    }
  }

  /// "Link to another device": the intro first; its Continue goes on as Restore does, to the
  /// phrase in link mode.
  Future<void> _openLinkIntro() async {
    if (_busy) return;
    final go = await Navigator.of(context).push<bool>(MaterialPageRoute<bool>(builder: (_) => const LinkSetupIntro()));
    if (go == true && mounted) await _go(restore: true, link: true);
  }

  Future<void> _go({required bool restore, bool link = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _answerFirstStep();
      if (!mounted) return;
      // A fresh install comes here from the launch before a wallet config is chosen (nothing
      // connects until the first step is answered): the launch chooses it, then opens the step.
      if (ref.read(walletConfigProvider) == null) {
        _leave(LaunchScreen(start: link ? FirstRunStart.link : (restore ? FirstRunStart.restore : FirstRunStart.create)));
      } else if (restore) {
        _leave(RestoreScreen(link: link));
      } else {
        setState(() => _creating = true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finish(String pin, bool useBiometrics) async {
    if (ref.read(walletConfigProvider) == null) return;
    final l = context.l10n;
    setState(() {
      _answer = (pin: pin, biometrics: useBiometrics);
      _error = null;
    });
    try {
      // On the servers first run picked: the new wallet's address names a relay that answers.
      final config = await configAfterFirstRunServers(ref);
      if (config == null || !mounted) return;
      final vault = ref.read(vaultProvider);
      final result = await vault.create(
        config,
        pin: pin,
        useBiometrics: useBiometrics,
      );
      await ref.read(sessionProvider.notifier).open(result.session);
      _answer = null;
      if (!mounted) return;
      if (useBiometrics && !result.biometrics) {
        ref
            .read(noticeProvider.notifier)
            .show(
              l.firstRunBiometricsNotSetUp,
              level: NoticeLevel.warning,
              // Stays until closed: the first-run tour opens over Home and a timed notice
              // ran out under it unseen.
              persistent: true,
            );
      }
      // Undercover from the start: Home once Tor carries the wallet's requests.
      if (shouldWaitForTor(ref)) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const TorWaitScreen()),
          (_) => false,
        );
      } else {
        goHome(context);
      }
    } catch (error) {
      logWarn(
        'setup',
        'creating the wallet failed: ${describeError(englishStrings, error)}',
      );
      if (mounted) setState(() => _error = describeError(l, error));
    }
  }

  void _retry() {
    final answer = _answer;
    if (answer != null) _finish(answer.pin, answer.biometrics);
  }

  /// Back on the PIN step: to the choice, or to the screen that stood in for it.
  void _backFromPin() {
    if (widget.startCreating) {
      _leave(const LaunchScreen());
    } else {
      setState(() => _creating = false);
    }
  }

  void _leave(Widget screen) =>
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute<void>(builder: (_) => screen));

  void _pinHelp() {
    final l = context.l10n;
    showKitHelp(
      context,
      title: l.phoneStartPinHelpTitle,
      lines: [l.phoneStartPinHelpUnlock, l.phoneStartPinHelpLost],
      onMore: () => openHelp(context, HelpId.phrase),
    );
  }

  /// The first step in its room: the brand in the field, and one block at the foot with the
  /// title, its line, the two cards and the Tor row. The field takes what the block leaves, and
  /// the brand its size from the field. Text larger than the room steps down until the block is
  /// on the first screen and no word of the title is broken, to the plain size at the least; the
  /// brand gives its room first. What is still taller scrolls.
  Widget _choice(BuildContext context, BoxConstraints c, {required bool torOffered}) {
    final l = context.l10n;
    final t = context.tokens;
    final direction = Directionality.of(context);
    // A keyboard-sized inset (a small window) gives the field's room back.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final titleStyle = KitType.pageTitle.copyWith(color: t.text, fontSize: 32, letterSpacing: -0.8, height: 1.25);
    // A sentence without figures: the body's tabular figures would set its hyphen at a digit's
    // width ("sign - up").
    final bodyStyle = KitType.body.copyWith(color: t.dim, height: 1.45, fontFeatures: const [FontFeature('cv11')]);
    final width = math.max(0.0, c.maxWidth - 2 * Kit.gutter);

    // The block's height, from what the step can show: the title, the line under it, the two
    // cards, the Tor row and the gaps between them.
    final painter = TextPainter(textDirection: direction);
    var block = 0.0;
    var broken = false;
    void measure(TextScaler scaler) {
      painter.textScaler = scaler;
      double high(String text, TextStyle style, double width) {
        painter
          ..text = TextSpan(text: text, style: style)
          ..layout(maxWidth: math.max(0.0, width));
        return painter.height;
      }

      double card(String title, String sub) {
        final words = _cardWords(width);
        final text = high(title, _ChoiceCard.titleStyle, words) + 3 + high(sub, _ChoiceCard.subStyle, words);
        return math.max(_cardMin, 2 * _cardPadV + math.max(_cardTile, text));
      }

      // A word wider than the line is cut in two. Each word is measured on its own: laid out in
      // the line's width, the painter reports the cut pieces.
      broken = l.firstRunTitle.split(' ').any((word) {
        painter
          ..text = TextSpan(text: word, style: titleStyle)
          ..layout();
        return painter.width > width - 8 + 0.5;
      });
      block = high(l.firstRunTitle, titleStyle, width - 8);
      block += 6 + high(l.phoneWelcomeBody, bodyStyle, width - 8) + _titleGap;
      block += card(l.firstRunCreate, l.deskOnbWelcomeCreateSub) + 10 + card(l.firstRunRestore, l.deskOnbWelcomeRestoreSub);
      block += 10 + card(l.linkSetupTitle, l.linkSetupSub);
      if (torOffered) {
        // The row: [_torGap] above, the two lines 3 apart beside the switch, 52 at the least.
        final lines = width - 4 - 14 - Kit.switchWidth;
        final text = high(l.undercoverTitle, KitType.rowTitle, lines) + 3 + high(l.phoneWelcomeTorLine, KitType.rowSub, lines);
        block += _torGap + math.max(52.0, 8 + math.max(text, Kit.switchHeight));
      }
      block += _welcomeFoot;
    }

    final asked = MediaQuery.textScalerOf(context);
    var textMax = asked.scale(KitType.body.fontSize!) / KitType.body.fontSize!;
    var scaler = asked;
    // The least above the title: the screen's gutter.
    final least = keyboard ? 0.0 : Kit.gutter;
    var field = 0.0;
    measure(scaler);
    if (c.hasBoundedHeight) {
      final room = c.maxHeight;
      while ((least + block > room || broken) && textMax > 1) {
        textMax = math.max(1.0, textMax * 0.92);
        scaler = asked.clamp(maxScaleFactor: textMax);
        measure(scaler);
      }
      field = keyboard ? 0.0 : math.max(0.0, room - block);
    }
    painter.dispose();

    final Widget out = CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Kit.gutter, 0, Kit.gutter, _welcomeFoot),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: least),
                    child: ExcludeSemantics(child: _WelcomeBrand(field: field, width: width)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(header: true, child: Text(l.firstRunTitle, style: titleStyle)),
                      const SizedBox(height: 6),
                      Text(l.phoneWelcomeBody, style: bodyStyle),
                    ],
                  ),
                ),
                const SizedBox(height: _titleGap),
                _ChoiceCard(
                  key: firstRunCreateKey,
                  icon: KitIcons.add,
                  iconSize: 22,
                  title: l.firstRunCreate,
                  sub: l.deskOnbWelcomeCreateSub,
                  primary: true,
                  onTap: _busy ? null : () => _go(restore: false),
                  id: TrustIds.welcomeCreate,
                ),
                const SizedBox(height: 10),
                _ChoiceCard(
                  key: firstRunRestoreKey,
                  icon: KitIcons.refresh,
                  iconSize: 20,
                  title: l.firstRunRestore,
                  sub: l.deskOnbWelcomeRestoreSub,
                  onTap: _busy ? null : () => _go(restore: true),
                  id: TrustIds.welcomeRestore,
                ),
                const SizedBox(height: 10),
                _ChoiceCard(
                  key: firstRunLinkKey,
                  icon: KitIcons.devices,
                  iconSize: 20,
                  title: l.linkSetupTitle,
                  sub: l.linkSetupSub,
                  onTap: _busy ? null : _openLinkIntro,
                ),
                if (torOffered) ...[
                  const SizedBox(height: _torGap),
                  _TorOnlyRow(value: _tor, onChanged: _busy ? null : (v) => setState(() => _tor = v)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
    return identical(scaler, asked) ? out : MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: scaler), child: out);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final waiting = _answer != null && _error == null;
    final choosing = !_creating;
    final onPinStep = _creating && _answer == null;
    // Tor only is a promise about the first connection: once connections were made (a Back
    // from a later step with it off) the row stays away, and with it on it stays, to turn it
    // off again.
    final torOffered = torBuilt && (ref.watch(firstStartProvider) || _tor);

    final Widget body;
    if (onPinStep) {
      // The system's Back and the header's arrow return to the choice.
      body = Column(
        children: [
          KitFlowHeader(title: '', back: true, onLeading: _backFromPin, onHelp: _pinHelp, leadingId: TrustIds.welcomePinBack, helpId: TrustIds.welcomePinHelp),
          Expanded(child: PinSetupView(onDone: _finish)),
        ],
      );
    } else if (_answer == null && choosing) {
      body = LayoutBuilder(builder: (context, c) => _choice(context, c, torOffered: torOffered));
    } else {
      body = Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Kit.gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: ExcludeSemantics(child: KitBrandTile())),
              const SizedBox(height: 28),
              if (waiting) ...[
                const Center(child: CircularProgressIndicator()),
                const SizedBox(height: 16),
                WorkStatus(
                  lines: [l.workCreating, l.firstRunSecuring, l.workOpening],
                  // The body text the plain line had. Not DefaultTextStyle.of(context): this
                  // context is above the Scaffold, so it gave the no-Material fallback (red,
                  // yellow underline).
                  style: KitType.body.copyWith(color: t.dim),
                ),
              ] else ...[
                ErrorText(_error!),
                const SizedBox(height: 12),
                KitButton(label: l.firstRunTryAgain, onPressed: _retry, semanticsId: TrustIds.welcomeRetry),
              ],
            ],
          ),
        ),
      );
    }

    return PopScope(
      canPop: !onPinStep,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backFromPin();
      },
      child: SlotScaffold(
        mesh: true,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: body),
          ),
        ),
      ),
    );
  }
}
