// SPDX-License-Identifier: Apache-2.0
/// "Sign in to this site?": the phone's sheet for a sign-in link a site showed, opened, scanned
/// or pasted. It checks the request, shows the site and the key it receives, and signs in on
/// the button. No PIN: nothing is paid. Node only and Kill switch show their reason and ask
/// the wallet nothing.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../address_format.dart' show shortAddress;
import '../../announcements/announcement_card.dart' show openAnnouncementUrl;
import '../../errors.dart';
import '../../l10n.dart';
import '../../network_gate.dart';
import '../../providers.dart' show signInProvider;
import '../../scan/scan_checks.dart' show CodeOrigin;
import '../../signin/signin.dart';
import '../../signin/signin_flow.dart';
import '../../signin/signin_link.dart';
import '../../signin/signin_sites.dart';
import '../kit/kit_button.dart';
import '../kit/kit_group.dart';
import '../kit/kit_icons.dart';
import '../kit/kit_row.dart';
import '../kit/kit_settings.dart' show KitTag;
import '../kit/kit_sheet.dart';
import '../kit/kit_tokens.dart';
import '../net_block.dart';
import '../notices.dart';
import '../theme/tokens.dart';

/// Keys for tests.
const Key signInSheetKey = ValueKey('signin-sheet');
const Key signInHostKey = ValueKey('signin-host');
const Key signInSubKey = ValueKey('signin-sub');
const Key signInCheckingKey = ValueKey('signin-checking');
const Key signInQrNoteKey = ValueKey('signin-qr-note');
const Key signInLocalKey = ValueKey('signin-local');
const Key signInSiteKeyKey = ValueKey('signin-site-key');
const Key signInErrorKey = ValueKey('signin-error');
const Key signInApproveKey = ValueKey('signin-approve');
const Key signInRetryKey = ValueKey('signin-retry');
const Key signInCancelKey = ValueKey('signin-cancel');

/// Opens the address a sign-in ends on in the browser; false when nothing opened. Tests
/// record the address instead.
final signInOpenUrlProvider = Provider<Future<bool> Function(String url)>((ref) => openAnnouncementUrl);

/// A sign-in link in [text] opens its sheet; true when [text] was one. A link read by the
/// camera ([CodeOrigin.qr]) came from another screen, so the sheet asks to compare the names.
Future<bool> openSignInText(BuildContext context, String text, {required CodeOrigin origin}) async {
  final link = parseSignInLink(text);
  if (link == null) return false;
  await showKitSheet<void>(
    context: context,
    builder: (_) => SignInSheet(link: link, fromQr: origin == CodeOrigin.qr),
  );
  return true;
}

class SignInSheet extends ConsumerStatefulWidget {
  const SignInSheet({super.key, required this.link, this.fromQr = false});

  /// The request in its `epic-signin:` form ([parseSignInLink]).
  final String link;

  /// Read by the camera: the site is open on another screen.
  final bool fromQr;

  @override
  ConsumerState<SignInSheet> createState() => _SignInSheetState();
}

class _SignInSheetState extends ConsumerState<SignInSheet> {
  late final SignInFlow _flow;

  /// "Signed in to (site)", read when Sign in is pressed: the notice may show after the sheet
  /// has gone.
  String _doneText = '';

  @override
  void initState() {
    super.initState();
    // Read here: a sign-in under way ends after a sheet that was swiped away.
    final container = ProviderScope.containerOf(context, listen: false);
    final sites = ref.read(phoneSignInSitesProvider.notifier);
    final notices = ref.read(noticeProvider.notifier);
    final wallet = ref.read(signInProvider);
    final list = sites.current;
    _flow = SignInFlow(
      link: widget.link,
      wallet: wallet,
      openUrl: ref.read(signInOpenUrlProvider),
      // The wallet's session: a lock or another wallet ends it.
      stillOpen: () => identical(container.read(signInProvider), wallet),
      onSignedIn: (request) async {
        await sites.record(request, into: list);
        notices.show(_doneText, level: NoticeLevel.success);
      },
    )..addListener(_changed);
  }

  @override
  void dispose() {
    _flow
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  /// The sheet is going: nothing pops it again or signs from it.
  bool _closing = false;

  void _changed() {
    if (!mounted || _closing) return;
    if (_flow.phase == SignInPhase.done) {
      _close();
      return;
    }
    setState(() {});
  }

  void _approve() {
    final request = _flow.request;
    if (request == null || _closing) return;
    _doneText = context.l10n.deskSignInDoneAt(request.host);
    _flow.approve();
  }

  void _retry() {
    if (_closing) return;
    final request = _flow.request;
    if (request != null) _doneText = context.l10n.deskSignInDoneAt(request.host);
    _flow.retry();
  }

  void _close() {
    if (!mounted || _closing) return;
    _closing = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // The wallet locked or another opened: the request was for the one before.
    ref.listen(signInProvider, (_, _) => _close());
    final l = context.l10n;
    final block = watchNetBlock(context, ref);
    if (block == NetBlock.none && _flow.phase == SignInPhase.idle) {
      // The mode allows it (now, or since Tor came up): the request is checked once.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _flow.check();
      });
    }
    final request = _flow.request;
    final phase = _flow.phase;
    // A mode that connects to no site stops the sign-in wherever it stands.
    if (block.byMode || (block != NetBlock.none && phase == SignInPhase.idle)) {
      return KitSheet(
        key: signInSheetKey,
        title: l.deskSignInAction,
        actionsTop: 10,
        secondary: KitButton(key: signInCancelKey, label: l.commonClose, kind: KitButtonKind.quiet, onPressed: _close),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: NetBlockNote(block)),
      );
    }
    return switch (phase) {
      SignInPhase.idle || SignInPhase.checking => KitSheet(
        key: signInSheetKey,
        title: l.deskSignInAction,
        secondary: KitButton(key: signInCancelKey, label: l.commonCancel, kind: KitButtonKind.quiet, onPressed: _close),
        child: const _Checking(),
      ),
      SignInPhase.failed => KitSheet(
        key: signInSheetKey,
        title: l.deskSignInAction,
        primary: _flow.canRetry ? KitButton(key: signInRetryKey, label: l.deskSignInTryAgain, onPressed: _retry) : null,
        secondary: KitButton(key: signInCancelKey, label: l.commonClose, kind: KitButtonKind.quiet, onPressed: _close),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (request != null) ...[_Site(request: request), const SizedBox(height: 12)],
            _Line(
              key: signInErrorKey,
              text: signInErrorText(l, _flow.error!, widget.link, describe: (e) => describeError(l, e)),
              risk: true,
            ),
          ],
        ),
      ),
      SignInPhase.ready || SignInPhase.sending || SignInPhase.done => _ready(l, request!, phase),
    };
  }

  Widget _ready(AppLocalizations l, SignInRequest request, SignInPhase phase) {
    final t = context.tokens;
    final sending = phase != SignInPhase.ready;
    // The answer would go through a browser the mode keeps shut: nothing is signed.
    final browserOff = signInBrowserOff(request);
    return KitSheet(
      key: signInSheetKey,
      title: l.deskSignInTitle,
      primary: browserOff
          ? null
          : KitButton(
              key: signInApproveKey,
              label: sending ? l.deskSignInSending : l.deskSignInAction,
              busy: sending,
              onPressed: sending ? null : _approve,
            ),
      secondary: KitButton(
        key: signInCancelKey,
        label: browserOff ? l.commonClose : l.commonCancel,
        kind: KitButtonKind.quiet,
        onPressed: sending ? null : _close,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Site(request: request),
          if (widget.fromQr)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                key: signInQrNoteKey,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: ExcludeSemantics(child: Icon(KitIcons.info, size: 16, color: t.info)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(l.deskSignInFromQr(request.host), style: KitType.hint.copyWith(color: t.text)),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            child: Text(l.deskSignInLead, style: KitType.body.copyWith(color: t.dim)),
          ),
          KitGroup(
            onSheet: true,
            children: [
              KitRow(
                key: signInSiteKeyKey,
                size: KitRowSize.sheet,
                title: l.deskSignInSiteKey,
                subtitle: request.related ? l.deskSignInKeyFor(request.keyHost) : l.deskSignInKeyThisSite,
                subtitleLines: 2,
                trailing: Text(shortAddress(request.accountId), style: KitType.address.copyWith(color: t.dim)),
              ),
            ],
          ),
          if (browserOff) ...[const SizedBox(height: 12), _Line(text: l.deskSignInBrowserOff)],
        ],
      ),
    );
  }
}

/// The site asking: its name large, and under it what it asks, or whose account it shares.
class _Site extends StatelessWidget {
  const _Site({required this.request});

  final SignInRequest request;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const KitIconWell(KitIcons.network),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The whole name, on as many lines as it takes: it is what the user checks.
                Text(
                  request.host,
                  key: signInHostKey,
                  style: KitType.sectionHead.copyWith(color: t.text),
                ),
                const SizedBox(height: 2),
                Text(
                  request.related ? l.deskSignInSameAccount(request.keyHost) : l.deskSignInAsks,
                  key: signInSubKey,
                  style: KitType.rowSub.copyWith(color: t.dim),
                ),
                if (request.localDev)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: KitTag(l.deskSignInLocalDev, key: signInLocalKey),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The request being checked: a small ring and its line.
class _Checking extends StatelessWidget {
  const _Checking();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      key: signInCheckingKey,
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: ExcludeSemantics(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: t.accentText,
                  value: MediaQuery.disableAnimationsOf(context) ? 0.3 : null,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(context.l10n.deskSignInChecking, style: KitType.body.copyWith(color: t.dim)),
            ),
          ],
        ),
      ),
    );
  }
}

/// One line that says why the sign-in stopped; announced when it shows.
class _Line extends StatelessWidget {
  const _Line({super.key, required this.text, this.risk = false});

  final String text;
  final bool risk;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(text, style: KitType.body.copyWith(color: risk ? t.risk : t.dim)),
      ),
    );
  }
}
