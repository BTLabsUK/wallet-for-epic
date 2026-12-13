// SPDX-License-Identifier: Apache-2.0
import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../advanced.dart';
import '../app_log.dart';
import '../errors.dart';
import '../first_run_servers_phone.dart';
import '../first_start.dart';
import '../l10n.dart';
import '../providers.dart';
import '../settings.dart';
import '../tor_build.dart';
import '../trust_ids.dart';
import 'common.dart';
import 'devices/link_setup_intro.dart';
import 'kit/kit_brand_tile.dart';
import 'home_screen.dart' show openNewWallet;
import 'kit/kit_button.dart';
import 'kit/kit_group.dart';
import 'kit/kit_icons.dart';
import 'kit/kit_row.dart';
import 'kit/kit_sheet.dart';
import 'kit/kit_tokens.dart';
import 'launch_screen.dart';
import 'tor_wait_screen.dart';
import 'restore_screen.dart';
import 'theme/brand.dart' show BrandName;
import 'theme/tokens.dart';
import 'work_status.dart';

/// The first-run screen's "Create my wallet" button, for tests and the tour.
const Key firstRunCreateKey = ValueKey('first-run-create');

/// The first-run screen's More options button, for tests and the tour.
const Key firstRunMoreKey = ValueKey('first-run-more');

/// The "Restore from a phrase" row of More options, for tests and the tour.
const Key firstRunRestoreKey = ValueKey('first-run-restore');

/// The "Link to another device" row of More options, for tests and the tour.
const Key firstRunLinkKey = ValueKey('first-run-link');

/// The "Tor only" row of More options, for tests and the tour.
const Key firstRunTorOnlyKey = ValueKey('first-run-tor-only');

/// The room under the block at the foot, above the system's bottom inset.
const double _welcomeFoot = 14;

/// Between the title's line and the button, and between the two buttons.
const double _titleGap = 36;
const double _buttonGap = 8;

/// What Welcome's sheet of other ways was closed with.
enum _Other { restore, link }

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

/// First start, and the start after the last wallet was deleted: the brand in the field, then one
/// block at the foot with the name, its line, "Create my wallet" and More options (restore, link,
/// and in Tor builds the Tor only switch). Create makes the wallet at once, with no PIN: the phone's
/// screen lock stands in until one is set ([WalletVault.create]). The page of the first payment
/// follows.
///
/// On a fresh install nothing connects until Create, Restore or Link ([firstStartProvider]): the
/// screen answers that first step, with the Tor only switch.
class FirstRunScreen extends ConsumerStatefulWidget {
  const FirstRunScreen({super.key, this.startCreating = false, this.openLinkIntro = false});

  /// The first step is answered already: the wallet is made at once.
  final bool startCreating;

  /// Back from the restore in link mode: the intro of "Link to another device" over the
  /// choice.
  final bool openLinkIntro;

  @override
  ConsumerState<FirstRunScreen> createState() => _FirstRunScreenState();
}

class _FirstRunScreenState extends ConsumerState<FirstRunScreen> {
  String? _error;

  /// The wallet is being made, or that failed ([_error]).
  late bool _creating = widget.startCreating;

  /// Tor only from the first connection.
  late bool _tor = torBuilt && ref.read(networkModeProvider) == NetworkMode.torOnly;

  /// Create or Restore is saving the first step.
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.startCreating) {
        unawaited(_create());
      } else if (widget.openLinkIntro) {
        unawaited(_openLinkIntro());
      }
    });
  }

  /// The first step answered, before the wallet or the phrase: Tor only stored (or taken back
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
        unawaited(_create());
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() async {
    if (ref.read(walletConfigProvider) == null) return;
    final l = context.l10n;
    setState(() {
      _creating = true;
      _error = null;
    });
    try {
      // On the servers first run picked: the new wallet's address names a relay that answers.
      final config = await configAfterFirstRunServers(ref);
      if (config == null || !mounted) return;
      final result = await ref.read(vaultProvider).create(config, pin: null);
      await ref.read(sessionProvider.notifier).open(result.session);
      if (!mounted) return;
      // Undercover from the start: on once Tor carries the wallet's requests.
      if (shouldWaitForTor(ref)) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const TorWaitScreen(firstReceive: true)),
          (_) => false,
        );
      } else {
        openNewWallet(context);
      }
    } catch (error) {
      logWarn(
        'setup',
        'creating the wallet failed: ${describeError(englishStrings, error)}',
      );
      if (mounted) setState(() => _error = describeError(l, error));
    }
  }

  /// Back where the wallet could not be made: to the choice.
  void _backToChoice() => setState(() {
    _creating = false;
    _error = null;
  });

  /// More options: restore, link, and the Tor only switch, which stays set when the sheet closes.
  Future<void> _more() async {
    final l = context.l10n;
    // Tor only is a promise about the first connection: once connections were made (a Back
    // from a later step with it off) the row stays away, and with it on it stays, to turn it
    // off again.
    final torOffered = torBuilt && (ref.read(firstStartProvider) || _tor);
    final other = await showKitSheet<_Other>(
      context: context,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setSheet) => KitSheet(
          title: l.settingsRescanMoreOptions,
          titleGap: 8,
          actionsTop: 14,
          secondary: KitButton(
            label: l.commonCancel,
            kind: KitButtonKind.ghost,
            onPressed: () => Navigator.of(sheet).pop(),
          ),
          child: KitGroup(
            onSheet: true,
            children: [
              KitRow(
                key: firstRunRestoreKey,
                size: KitRowSize.sheet,
                minHeight: 72,
                leading: KitIconWell(KitIcons.refresh, color: sheet.tokens.accentText),
                title: l.firstRunRestore,
                subtitle: l.deskOnbWelcomeRestoreSub,
                subtitleLines: 2,
                chevron: true,
                semanticsId: TrustIds.welcomeRestore,
                onTap: () => Navigator.of(sheet).pop(_Other.restore),
              ),
              KitRow(
                key: firstRunLinkKey,
                size: KitRowSize.sheet,
                minHeight: 72,
                leading: KitIconWell(KitIcons.devices, color: sheet.tokens.accentText),
                title: l.linkSetupTitle,
                subtitle: l.linkSetupSub,
                subtitleLines: 2,
                chevron: true,
                onTap: () => Navigator.of(sheet).pop(_Other.link),
              ),
              if (torOffered)
                KitRow.toggle(
                  key: firstRunTorOnlyKey,
                  size: KitRowSize.sheet,
                  leading: KitIconWell(KitIcons.link),
                  title: l.undercoverTitle,
                  subtitle: l.phoneWelcomeTorLine,
                  subtitleLines: 2,
                  value: _tor,
                  onChanged: (v) {
                    setState(() => _tor = v);
                    setSheet(() {});
                  },
                  semanticsId: TrustIds.welcomeToronly,
                ),
            ],
          ),
        ),
      ),
    );
    if (other == null || !mounted) return;
    await switch (other) {
      _Other.restore => _go(restore: true),
      _Other.link => _openLinkIntro(),
    };
  }

  void _leave(Widget screen) =>
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute<void>(builder: (_) => screen));

  /// The first step in its room: the brand in the field, and one block at the foot with the
  /// name, its line and the two buttons. The field takes what the block leaves, and
  /// the brand its size from the field. Text larger than the room steps down until the block is
  /// on the first screen and no word of the title is broken, to the plain size at the least; the
  /// brand gives its room first. What is still taller scrolls.
  Widget _choice(BuildContext context, BoxConstraints c) {
    final l = context.l10n;
    final t = context.tokens;
    final direction = Directionality.of(context);
    // A keyboard-sized inset (a small window) gives the field's room back.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final titleStyle = KitType.pageTitle.copyWith(color: t.text, fontSize: 32, letterSpacing: -0.8, height: 1.25);
    final bodyStyle = KitType.body.copyWith(color: t.dim, height: 1.45, fontFeatures: const [FontFeature('cv11')]);
    final width = math.max(0.0, c.maxWidth - 2 * Kit.gutter);

    // The block's height, from what the step can show: the name, the line under it, the two
    // buttons and the gaps between them.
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

      // A word wider than the line is cut in two. Each word is measured on its own: laid out in
      // the line's width, the painter reports the cut pieces.
      broken = l.welcomeName.split(' ').any((word) {
        painter
          ..text = TextSpan(text: word, style: titleStyle)
          ..layout();
        return painter.width > width - 8 + 0.5;
      });
      block = high(l.welcomeName, titleStyle, width - 8);
      block += 6 + high(l.welcomeLine, bodyStyle, width - 8) + _titleGap;
      // A label that takes a second line makes its button taller by that line.
      double button(String label, double least) =>
          math.max(least, high(label, KitType.button, width - 32) + (least - painter.preferredLineHeight));
      block += button(l.welcomeCreate, Kit.button) + _buttonGap + button(l.settingsRescanMoreOptions, 48);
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
                      Semantics(header: true, child: Text(l.welcomeName, style: titleStyle)),
                      const SizedBox(height: 6),
                      Text(l.welcomeLine, style: bodyStyle),
                    ],
                  ),
                ),
                const SizedBox(height: _titleGap),
                KitButton(
                  key: firstRunCreateKey,
                  label: l.welcomeCreate,
                  onPressed: _busy ? null : () => _go(restore: false),
                  semanticsId: TrustIds.welcomeCreate,
                ),
                const SizedBox(height: _buttonGap),
                KitButton(
                  key: firstRunMoreKey,
                  label: l.settingsRescanMoreOptions,
                  kind: KitButtonKind.ghost,
                  tall: true,
                  onPressed: _busy ? null : _more,
                ),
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
    final waiting = _error == null;

    final Widget body;
    if (!_creating) {
      body = LayoutBuilder(builder: _choice);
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
                  lines: [l.welcomeCreating, l.workOpening],
                  // The body text the plain line had. Not DefaultTextStyle.of(context): this
                  // context is above the Scaffold, so it gave the no-Material fallback (red,
                  // yellow underline).
                  style: KitType.body.copyWith(color: t.dim),
                ),
              ] else ...[
                ErrorText(_error!),
                const SizedBox(height: 12),
                KitButton(label: l.firstRunTryAgain, onPressed: _create, semanticsId: TrustIds.welcomeRetry),
              ],
            ],
          ),
        ),
      );
    }

    return PopScope(
      canPop: !_creating,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _error != null) _backToChoice();
      },
      child: SlotScaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: body),
          ),
        ),
      ),
    );
  }
}
