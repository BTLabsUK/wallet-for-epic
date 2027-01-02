// SPDX-License-Identifier: Apache-2.0
/// macOS: the screen before the app while entries of an earlier version need the system's dialog
/// (`mac_secret_store.dart`). It says so in one line, Continue asks for all of them in one go,
/// and the app starts whatever was answered.
library;

import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../ui/more_below.dart';
import 'theme/theme.dart';

class MacKeychainApp extends StatelessWidget {
  const MacKeychainApp({super.key, required this.ask, required this.onDone});

  final Future<void> Function() ask;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => MaterialApp(
    scrollBehavior: const MoreBelowScrollBehavior(),
    debugShowCheckedModeBanner: false,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildDeskTheme(Brightness.dark),
    home: _Screen(ask: ask, onDone: onDone),
  );
}

class _Screen extends StatefulWidget {
  const _Screen({required this.ask, required this.onDone});

  final Future<void> Function() ask;
  final VoidCallback onDone;

  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> {
  bool _busy = false;

  Future<void> _continue() async {
    setState(() => _busy = true);
    try {
      await widget.ask();
    } finally {
      widget.onDone();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.key_outlined, size: 40, color: theme.colorScheme.primary),
                const SizedBox(height: 16),
                Text(l.deskMacKeychainTitle, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 12),
                Text(l.deskMacKeychainText, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 24),
                FilledButton(autofocus: true, onPressed: _busy ? null : _continue, child: Text(l.commonContinue)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
