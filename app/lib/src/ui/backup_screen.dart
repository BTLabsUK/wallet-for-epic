// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n.dart';
import '../providers.dart';
import 'app_dialog.dart';
import 'common.dart';
import 'kit/kit_button.dart';
import 'kit/kit_check_row.dart';
import 'kit/kit_headers.dart';
import 'kit/kit_tokens.dart';
import 'theme/tokens.dart';
import 'phone_frame.dart' show phoneFrameBreakpoint;
import 'pay_arrival.dart' show HoldsArrivals;
import 'pin.dart';
import 'set_pin.dart';
import '../phrase_clipboard.dart';
import '../secure_screen.dart' show hidePreview;
import '../trust_ids.dart';

/// Whether the open wallet's recovery phrase has been written down.
final backedUpProvider = FutureProvider.autoDispose<bool>((ref) {
  final config = ref.watch(walletConfigProvider);
  // Read again for each session: a wallet deleted and made again on this chain has the same
  // config, and Home's reminder keeps this provider alive in between.
  ref.watch(sessionProvider);
  if (config == null) return true;
  return ref.watch(vaultProvider).isBackedUp(config.chain);
});

/// Shows the recovery phrase once the user has agreed to keep any copy private and entered the
/// PIN. Screenshots and Copy are allowed, since a phrase people cannot copy is a phrase they do
/// not back up; Copy warns first and clears the clipboard after 60 s and on lock ([copyRecoveryPhrase]).
/// "Done" marks it backed up and pops true.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> with HoldsArrivals<BackupScreen> {
  List<String> _words = const [];
  bool _agreed = false;
  bool _asked = false;

  @override
  void dispose() {
    _words = const [];
    if (_previewHidden) unawaited(hidePreview(false));
    super.dispose();
  }

  /// The app switcher shows no preview while the words are on screen; screenshots stay allowed.
  bool _previewHidden = false;

  Future<void> _load() async {
    setState(() => _asked = true);
    final l = context.l10n;
    final session = ref.read(sessionProvider);
    final config = ref.read(walletConfigProvider);
    if (session == null || config == null) return;
    final vault = ref.read(vaultProvider);
    final phrase = await askPin(
      context,
      reason: usesPassphrase(ref) ? l.backupPassphraseReason : l.backupPinReason,
      gate: PinGate.phrase,
      action: (pin) => vault.mnemonic(session, config, pin),
    );
    if (!mounted) return;
    if (phrase == null) {
      Navigator.pop(context, false);
      return;
    }
    _previewHidden = true;
    unawaited(hidePreview(true));
    setState(() => _words = phrase.split(' '));
  }

  Future<void> _done() async {
    final config = ref.read(walletConfigProvider);
    if (config != null) {
      await ref.read(vaultProvider).markBackedUp(config.chain);
    }
    ref.invalidate(backedUpProvider);
    if (mounted) Navigator.pop(context, true);
  }

  /// Asks before copying (anyone with the words can take the funds), then copies and says that
  /// the clipboard is cleared soon.
  Future<void> _copy() async {
    final l = context.l10n;
    final sure = await confirmAppDialog(
      context,
      title: l.backupCopyTitle,
      icon: Icons.content_copy_outlined,
      tone: DialogTone.warn,
      description: l.backupCopyBody,
      cancelLabel: l.commonCancel,
      confirmLabel: l.commonCopy,
    );
    if (!sure || !mounted) return;
    final copied = await copyRecoveryPhrase(_words.join(' '));
    if (!mounted) return;
    ref
        .read(noticeProvider.notifier)
        .show(
          copied ? l.backupCopied : l.backupNotCopied,
          level: copied ? NoticeLevel.success : NoticeLevel.error,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SlotScaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: phoneFrameBreakpoint),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KitPageHeader(
                  backLabel: l.phoneKitBack,
                  onBack: () => Navigator.of(context).maybePop(),
                  title: l.backupTitle,
                ),
                Expanded(
                  child: _asked && _words.isNotEmpty
                      ? _phrase(context)
                      : ScreenBody(
                          // The PIN dialog is the whole state: no progress line behind it.
                          children: _asked ? const [] : _consent(context),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// What a copy of the phrase means, agreed to before the PIN.
  List<Widget> _consent(BuildContext context) {
    final l = context.l10n;
    return [
      InlineNotice(
        level: NoticeLevel.warning,
        title: l.backupConsentTitle,
        text: '${l.backupConsentWhat} ${l.backupConsentReady}\n\n${l.backupCopyWarning}',
      ),
      const SizedBox(height: 12),
      KitCheckRow(label: l.backupCopyAgree, value: _agreed, onChanged: (value) => setState(() => _agreed = value), semanticsId: TrustIds.backupAgree),
      const SizedBox(height: 16),
      KitButton(label: l.backupShowPhrase, onPressed: _agreed ? _load : null, semanticsId: TrustIds.backupShow),
    ];
  }

  /// The words as on the desktop: the warning and Copy above them, Done pinned under them, and
  /// only the words scroll when the screen is short ([ScreenBody.scrolling]).
  Widget _phrase(BuildContext context) {
    final l = context.l10n;
    final top = [
      InlineNotice(level: NoticeLevel.warning, text: l.backupWriteDown(_words.length)),
      const SizedBox(height: 8),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: KitButton(label: l.commonCopy, icon: Icons.copy, kind: KitButtonKind.quiet, small: true, expand: false, onPressed: _copy),
      ),
      const SizedBox(height: 8),
    ];
    return ScreenBody(
      bottom: KitButton(label: l.commonDone, onPressed: _done, semanticsId: TrustIds.backupDone),
      scrolling: _grid(context),
      children: top,
    );
  }

  Widget _grid(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Three columns on a phone, two on narrow screens; the words fill the width.
        final columns = constraints.maxWidth >= 330 ? 3 : 2;
        final width = (constraints.maxWidth - 8 * (columns - 1)) / columns;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            // The words are BIP39 English in every language: never translated.
            for (var i = 0; i < _words.length; i++)
              Semantics(
                label: l.backupWordSpoken(i + 1, _words[i]),
                excludeSemantics: true,
                child: Container(
                  width: width,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: t.fill,
                    borderRadius: BorderRadius.circular(Kit.rButtonSmall),
                  ),
                  // Long words shrink instead of being cut off.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text('${i + 1}. ${_words[i]}', style: KitType.body.copyWith(color: t.text)),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Copies the recovery phrase, cleared after [phraseClipboardLifetime] and on lock, as on the
/// desktop. False when the clipboard refused the text.
Future<bool> copyRecoveryPhrase(String phrase) => copyPhraseToClipboard(phrase);
