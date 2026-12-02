// SPDX-License-Identifier: Apache-2.0
import 'package:material_ui/material_ui.dart';

import '../../desk_l10n.dart';
import '../../widgets/kit.dart';

/// Asks before a start over: an unlock found the wallet database damaged, and the core set it
/// aside and kept it as [setAside]. True for Start over; Cancel and a dismissal leave the
/// wallet locked, and the next unlock asks again.
Future<bool> showDamagedDatabaseDialog(BuildContext context, String? setAside) async =>
    await showEDialog<bool>(context, builder: (_) => DamagedDatabaseDialog(setAside)) ?? false;

/// [path] as the user knows it: Windows' extended-length prefix (`\\?\`, `\\?\UNC\`) taken off
/// (Windows). Explorer and the Run box take the plain path.
String damagedPathShown(String path) {
  if (path.startsWith(r'\\?\UNC\')) return '\\\\${path.substring(8)}';
  if (path.startsWith(r'\\?\')) return path.substring(4);
  return path;
}

class DamagedDatabaseDialog extends StatelessWidget {
  const DamagedDatabaseDialog(this.setAside, {super.key});

  /// The path of the kept file.
  final String? setAside;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    final l = context.l10n;
    final file = damagedPathShown(setAside ?? '');
    return EDialog(
      title: l.deskErrDbDamaged,
      description: l.dbDamagedWhat,
      icon: EIcons.alert,
      tone: ETone.warn,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (file.isNotEmpty) ...[
            Container(
              padding: EdgeInsets.symmetric(horizontal: Sp.x3, vertical: Sp.x2),
              decoration: BoxDecoration(
                border: Border.all(color: c.line),
                borderRadius: BorderRadius.circular(Rad.sm),
              ),
              child: Row(
                children: [
                  // The whole path: it wraps, and can be selected.
                  Expanded(child: EMonoText(file, color: c.dim)),
                  SizedBox(width: Sp.x2),
                  ECopyButton(text: file),
                ],
              ),
            ),
            SizedBox(height: Sp.x4),
          ],
          Text(l.dbDamagedStartOverText, style: ts.body),
          SizedBox(height: Sp.x3),
          Text(l.dbDamagedNotInNew, style: ts.body),
        ],
      ),
      actions: [
        EButton(label: l.commonCancel, onPressed: () => Navigator.pop(context, false)),
        EButton.primary(label: l.dbDamagedStartOver, onPressed: () => Navigator.pop(context, true)),
      ],
    );
  }
}
