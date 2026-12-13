// SPDX-License-Identifier: Apache-2.0
/// Settings › Security › Sites (phone): the sites this wallet has signed in to. A row opens the
/// site's sheet: its site key, the first and the last sign-in, and Remove site. Removing takes
/// a site off this list only: the site keeps its own record.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../address_format.dart' show shortAddress;
import '../../l10n.dart';
import '../../signin/signin_flow.dart' show signInWhenText;
import '../../signin/signin_sites.dart';
import '../kit/kit_button.dart';
import '../kit/kit_group.dart';
import '../kit/kit_icons.dart';
import '../kit/kit_row.dart';
import '../kit/kit_settings.dart' show KitFootnote, KitLead;
import '../kit/kit_sheet.dart';
import '../kit/kit_tokens.dart';
import '../notices.dart';
import '../settings_phone.dart';
import '../theme/tokens.dart';

/// Keys for tests.
const Key signInSitesPageKey = ValueKey('signin-sites-page');
const Key signInSitesEmptyKey = ValueKey('signin-sites-empty');
const Key signInSiteSheetKey = ValueKey('signin-site-sheet');
const Key signInSiteRemoveKey = ValueKey('signin-site-remove');
Key signInSiteRowKey(String origin) => ValueKey('signin-site-$origin');

class SignInSitesScreen extends ConsumerWidget {
  const SignInSitesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final sites = ref.watch(phoneSignInSitesProvider);
    final list = sites.value ?? const <SignInSite>[];
    return SettingsPhonePage(
      pageKey: signInSitesPageKey,
      title: l.deskSignInSites,
      help: SettingsPageHelp(title: l.deskSignInSites, lines: [l.deskSignInSitesHelpKey, l.deskSignInRemoveNote]),
      children: [
        KitLead(l.deskSignInSitesLead),
        const SizedBox(height: 16),
        // Nothing while the list is read: an empty line would flash first.
        if (list.isEmpty && !sites.isLoading)
          Padding(
            key: signInSitesEmptyKey,
            padding: const EdgeInsets.fromLTRB(Kit.gutter + 4, 0, Kit.gutter + 4, 0),
            child: Text(l.deskSignInSitesEmpty, style: KitType.body.copyWith(color: t.faint, fontSize: 14, height: 1.45)),
          )
        else if (list.isNotEmpty)
          KitGroup(
            children: [
              for (final site in list)
                KitRow(
                  key: signInSiteRowKey(site.origin),
                  leading: const KitIconWell(KitIcons.network),
                  title: site.host,
                  subtitle: signInWhenText(l, site.last),
                  chevron: true,
                  onTap: () => showKitSheet<void>(context: context, builder: (_) => _SiteSheet(site: site)),
                ),
            ],
          ),
      ],
    );
  }
}

/// One site: what it knows of this wallet and when it was signed in to, with Remove site.
class _SiteSheet extends ConsumerWidget {
  const _SiteSheet({required this.site});

  final SignInSite site;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    String when(DateTime at) => '${localDay(l, at.toLocal())}, ${localClock(l, at.toLocal())}';
    return KitSheet(
      key: signInSiteSheetKey,
      title: site.host,
      secondary: KitButton(label: l.commonClose, kind: KitButtonKind.quiet, onPressed: () => Navigator.of(context).pop()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KitGroup(
            onSheet: true,
            children: [
              KitRow(
                size: KitRowSize.sheet,
                title: l.deskSignInSiteKey,
                subtitle: site.related ? l.deskSignInKeyFor(site.keyHost) : l.deskSignInKeyThisSite,
                subtitleLines: 2,
                trailing: Text(shortAddress(site.accountId), style: KitType.address.copyWith(color: t.dim)),
              ),
              KitRow(size: KitRowSize.sheet, title: l.deskSignInFirst, value: when(site.first), valueWraps: true),
              KitRow(size: KitRowSize.sheet, title: l.deskSignInLast, value: when(site.last), valueWraps: true),
            ],
          ),
          const SizedBox(height: 12),
          KitGroup(
            onSheet: true,
            children: [
              KitRow(
                key: signInSiteRemoveKey,
                size: KitRowSize.sheet,
                title: l.deskSignInRemove,
                titleColor: t.risk,
                onTap: () {
                  final notices = ref.read(noticeProvider.notifier);
                  ref.read(phoneSignInSitesProvider.notifier).remove(site.origin);
                  Navigator.of(context).pop();
                  notices.show(l.deskSignInRemovedSite(site.host), level: NoticeLevel.success);
                },
              ),
            ],
          ),
          KitFootnote(l.deskSignInRemoveNote),
        ],
      ),
    );
  }
}
