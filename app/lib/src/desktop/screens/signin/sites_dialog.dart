// SPDX-License-Identifier: Apache-2.0
/// Settings › Security › Sites: the sites this wallet has signed in to, each with Remove.
/// Removing takes a site off this list only: the site keeps its own record.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../signin/signin_flow.dart' show signInWhenText;
import '../../../signin/signin_sites.dart';
import '../../data/signin_state.dart';
import '../../desk_l10n.dart';
import '../../widgets/kit.dart';

/// Keys for tests.
const Key deskSitesEmptyKey = ValueKey('desk-signin-sites-empty');
Key deskSiteRowKey(String origin) => ValueKey('desk-signin-site-$origin');
Key deskSiteRemoveKey(String origin) => ValueKey('desk-signin-site-remove-$origin');

Future<void> showDeskSignInSites(BuildContext context) =>
    showEDialog<void>(context, builder: (_) => const DeskSignInSitesDialog());

class DeskSignInSitesDialog extends ConsumerWidget {
  const DeskSignInSitesDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.dc;
    final sites = ref.watch(deskSignInSitesProvider).value ?? const <SignInSite>[];
    return EDialog(
      title: l.deskSignInSites,
      icon: EIcons.web,
      description: l.deskSignInSitesLead,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (sites.isEmpty)
            Text(l.deskSignInSitesEmpty, key: deskSitesEmptyKey, style: context.ts.bodyDim, textAlign: TextAlign.center)
          else ...[
            for (final (i, site) in sites.indexed) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: c.line),
              _SiteRow(
                site: site,
                onRemove: () {
                  ref.read(deskSignInSitesProvider.notifier).remove(site.origin);
                  showEToast(context, l.deskSignInRemoved, text: site.host, tone: ETone.ok);
                },
              ),
            ],
            SizedBox(height: Sp.x4),
            Text(l.deskSignInRemoveNote, style: context.ts.small),
          ],
        ],
      ),
      actions: [EButton(label: l.commonClose, onPressed: () => Navigator.of(context).pop())],
    );
  }
}

/// One site: its name, when it was last signed in to, the key it knows, and Remove.
class _SiteRow extends StatelessWidget {
  const _SiteRow({required this.site, required this.onRemove});

  final SignInSite site;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.dc;
    final ts = context.ts;
    return Padding(
      key: deskSiteRowKey(site.origin),
      padding: EdgeInsets.symmetric(vertical: Sp.x3),
      child: Row(
        children: [
          ExcludeSemantics(child: Icon(EIcons.web, size: 18.u, color: c.dim)),
          SizedBox(width: Sp.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(site.host, style: ts.label),
                SizedBox(height: 2.u),
                Text(signInWhenText(l, site.last), style: ts.small),
              ],
            ),
          ),
          SizedBox(width: Sp.x3),
          EShortAddress(site.accountId),
          SizedBox(width: Sp.x4),
          EButton(
            key: deskSiteRemoveKey(site.origin),
            label: l.deskSignInRemoveShort,
            kind: EBtnKind.danger,
            size: EBtnSize.sm,
            tooltip: l.deskSignInRemove,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
