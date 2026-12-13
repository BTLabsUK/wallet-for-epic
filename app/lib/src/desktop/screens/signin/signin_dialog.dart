// SPDX-License-Identifier: Apache-2.0
/// "Sign in to this site?": the desktop's dialog for a sign-in link a site showed, opened,
/// scanned or pasted. It checks the request, shows the site and the key it receives, and signs
/// in on the button. No password: nothing is paid. Node only and Kill switch show their reason
/// and ask the wallet nothing.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../network_gate.dart';
import '../../../signin/signin.dart';
import '../../../signin/signin_flow.dart';
import '../../data/desk_errors.dart' show deskErrorText;
import '../../data/files.dart' show deskOpenUrlProvider;
import '../../data/net_mode_view.dart' show deskNetBlockProvider, netBlockReason;
import '../../data/signin_state.dart';
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';

/// Keys for tests.
const Key deskSignInHostKey = ValueKey('desk-signin-host');
const Key deskSignInSubKey = ValueKey('desk-signin-sub');
const Key deskSignInCheckingKey = ValueKey('desk-signin-checking');
const Key deskSignInQrNoteKey = ValueKey('desk-signin-qr-note');
const Key deskSignInLocalKey = ValueKey('desk-signin-local');
const Key deskSignInSiteKeyKey = ValueKey('desk-signin-site-key');
const Key deskSignInErrorKey = ValueKey('desk-signin-error');
const Key deskSignInBlockedKey = ValueKey('desk-signin-blocked');
const Key deskSignInApproveKey = ValueKey('desk-signin-approve');
const Key deskSignInRetryKey = ValueKey('desk-signin-retry');
const Key deskSignInCancelKey = ValueKey('desk-signin-cancel');

/// Opens the dialog for [link] (the `epic-signin:` form, `parseSignInLink`). [fromQr]: the
/// camera read it, so the site is open on another screen and the dialog asks to compare the
/// names. Says "Signed in" once the dialog has closed.
Future<void> openDeskSignIn(BuildContext context, String link, {bool fromQr = false}) async {
  final l = context.l10n;
  final done = await showEDialog<SignInRequest>(
    context,
    builder: (_) => DeskSignInDialog(link: link, fromQr: fromQr),
  );
  if (done == null || !context.mounted) return;
  showEToast(context, l.deskSignInDone, text: done.host, tone: ETone.ok);
}

class DeskSignInDialog extends ConsumerStatefulWidget {
  const DeskSignInDialog({super.key, required this.link, this.fromQr = false});

  /// The request in its `epic-signin:` form.
  final String link;

  /// Read by the camera: the site is open on another screen.
  final bool fromQr;

  @override
  ConsumerState<DeskSignInDialog> createState() => _DeskSignInDialogState();
}

class _DeskSignInDialogState extends ConsumerState<DeskSignInDialog> {
  late final SignInFlow _flow;

  @override
  void initState() {
    super.initState();
    // Read here: the sign-in under way ends after the dialog has gone.
    final container = ProviderScope.containerOf(context, listen: false);
    final sites = ref.read(deskSignInSitesProvider.notifier);
    final wallet = ref.read(deskApiProvider).signIn;
    final account = ref.read(deskProvider.select(_account));
    final list = sites.current;
    _flow = SignInFlow(
      link: widget.link,
      wallet: wallet,
      openUrl: ref.read(deskOpenUrlProvider),
      // The wallet's session: a lock or another wallet ends it.
      stillOpen: () =>
          identical(container.read(deskApiProvider).signIn, wallet) &&
          container.read(deskProvider.select(_account)) == account,
      onSignedIn: (request) => sites.record(request, into: list),
    )..addListener(_changed);
  }

  @override
  void dispose() {
    _flow
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  /// The open wallet, unlocked; null while locked.
  static (String?, String)? _account(DeskState s) {
    final a = s.account;
    return a == null ? null : (a.id, a.network);
  }

  /// The dialog is going: nothing pops it again or signs from it.
  bool _closing = false;

  void _changed() {
    if (!mounted || _closing) return;
    if (_flow.phase == SignInPhase.done) {
      _close(_flow.request);
      return;
    }
    setState(() {});
  }

  void _close([SignInRequest? done]) {
    if (!mounted || _closing) return;
    _closing = true;
    Navigator.of(context).pop(done);
  }

  void _approve() {
    if (!_closing) _flow.approve();
  }

  void _retry() {
    if (!_closing) _flow.retry();
  }

  @override
  Widget build(BuildContext context) {
    // The wallet locked or another opened: the request was for the one before.
    ref.listen(deskProvider.select(_account), (_, _) => _close());
    final l = context.l10n;
    final block = ref.watch(deskNetBlockProvider);
    if (block == NetBlock.none && _flow.phase == SignInPhase.idle) {
      // The mode allows it (now, or since Tor came up): the request is checked once.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _flow.check();
      });
    }
    final request = _flow.request;
    final phase = _flow.phase;
    final close = EButton(key: deskSignInCancelKey, label: l.commonClose, onPressed: _close);
    // A mode that connects to no site stops the sign-in wherever it stands.
    if (block.byMode || (block != NetBlock.none && phase == SignInPhase.idle)) {
      return EDialog(
        title: l.deskSignInAction,
        icon: EIcons.web,
        body: ENotice(key: deskSignInBlockedKey, title: netBlockReason(l, block) ?? l.deskSignInUnavailable),
        actions: [close],
      );
    }
    switch (phase) {
      case SignInPhase.idle || SignInPhase.checking:
        return EDialog(
          title: l.deskSignInAction,
          icon: EIcons.web,
          body: const _Checking(),
          actions: [EButton(key: deskSignInCancelKey, label: l.commonCancel, onPressed: _close)],
        );
      case SignInPhase.failed:
        return EDialog(
          title: l.deskSignInAction,
          icon: EIcons.web,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (request != null) ...[_Site(request: request), SizedBox(height: Sp.x4)],
              ENotice(
                key: deskSignInErrorKey,
                tone: ETone.warn,
                title: signInErrorText(l, _flow.error!, widget.link, describe: (e) => deskErrorText(e, l)),
              ),
            ],
          ),
          actions: [
            close,
            if (_flow.canRetry)
              EButton.primary(key: deskSignInRetryKey, label: l.deskSignInTryAgain, autofocus: true, onPressed: _retry),
          ],
        );
      case SignInPhase.ready || SignInPhase.sending || SignInPhase.done:
        return _ready(l, request!, phase);
    }
  }

  Widget _ready(AppLocalizations l, SignInRequest request, SignInPhase phase) {
    final c = context.dc;
    final ts = context.ts;
    final sending = phase != SignInPhase.ready;
    // The answer would go through a browser the mode keeps shut: nothing is signed.
    final browserOff = signInBrowserOff(request);
    return EDialog(
      title: l.deskSignInTitle,
      icon: EIcons.web,
      dismissible: !sending,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Site(request: request),
          SizedBox(height: Sp.x3),
          Text(l.deskSignInLead, style: ts.bodyDim, textAlign: TextAlign.center),
          if (widget.fromQr) ...[
            SizedBox(height: Sp.x4),
            ENotice(key: deskSignInQrNoteKey, tone: ETone.info, title: l.deskSignInFromQr(request.host)),
          ],
          SizedBox(height: Sp.x4),
          EFacts([
            (
              l.deskSignInSiteKey,
              Column(
                key: deskSignInSiteKeyKey,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EShortAddress(
                    request.accountId,
                    style: ts.mono(size: Fs.md, color: c.text),
                  ),
                  Text(
                    request.related ? l.deskSignInKeyFor(request.keyHost) : l.deskSignInKeyThisSite,
                    style: ts.small,
                  ),
                ],
              ),
            ),
          ]),
          if (browserOff) ...[SizedBox(height: Sp.x3), ENotice(title: l.deskSignInBrowserOff)],
        ],
      ),
      actions: [
        EButton(
          key: deskSignInCancelKey,
          label: browserOff ? l.commonClose : l.commonCancel,
          onPressed: sending ? null : _close,
        ),
        if (!browserOff)
          EButton.primary(
            key: deskSignInApproveKey,
            label: sending ? l.deskSignInSending : l.deskSignInAction,
            busy: sending,
            // No autofocus: a key pressed as the dialog opens must not sign in unread.
            onPressed: sending ? null : _approve,
          ),
      ],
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
    final ts = context.ts;
    return Column(
      children: [
        // The whole name, on as many lines as it takes: it is what the user checks.
        Text(request.host, key: deskSignInHostKey, style: ts.h3, textAlign: TextAlign.center),
        SizedBox(height: Sp.x1),
        Text(
          request.related ? l.deskSignInSameAccount(request.keyHost) : l.deskSignInAsks,
          key: deskSignInSubKey,
          style: ts.small,
          textAlign: TextAlign.center,
        ),
        if (request.localDev) ...[SizedBox(height: Sp.x2), EReasonTag(l.deskSignInLocalDev, key: deskSignInLocalKey)],
      ],
    );
  }
}

/// The request being checked: a small ring and its line.
class _Checking extends StatelessWidget {
  const _Checking();

  @override
  Widget build(BuildContext context) => Semantics(
    key: deskSignInCheckingKey,
    container: true,
    liveRegion: true,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const ExcludeSemantics(child: ESpinner()),
        SizedBox(width: Sp.x3),
        Flexible(child: Text(context.l10n.deskSignInChecking, style: context.ts.bodyDim)),
      ],
    ),
  );
}
