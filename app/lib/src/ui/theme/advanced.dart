// SPDX-License-Identifier: Apache-2.0
import 'package:material_ui/material_ui.dart';

import '../../advanced.dart';
import 'tokens.dart';

export '../../advanced.dart';

/// The Advanced page's choices, above the navigator (`MaterialApp.builder`), fed from
/// `AppSettings.advanced`.
class AdvancedOptions extends InheritedWidget {
  const AdvancedOptions({
    super.key,
    required this.prefs,
    required super.child,
  });

  final AdvancedPrefs prefs;

  static AdvancedPrefs of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AdvancedOptions>()?.prefs ??
      AdvancedPrefs.none;

  /// Whether [feature] is switched on.
  static bool has(BuildContext context, AdvancedFeature feature) =>
      of(context).has(feature);

  @override
  bool updateShouldNotify(AdvancedOptions oldWidget) =>
      oldWidget.prefs != prefs;
}

/// Shows [child] only with [feature] on. Block heights, node and relay names, transport
/// choices, atomic units, transaction files and logs go in one, so the simple path never has to
/// know they exist. [keep] holds it visible anyway: a feature mid-use (a pending Split, a file
/// slate in progress) never disappears under the user.
class Advanced extends StatelessWidget {
  const Advanced({
    super.key,
    required this.feature,
    required this.child,
    this.keep = false,
  });

  final AdvancedFeature feature;
  final Widget child;
  final bool keep;

  @override
  Widget build(BuildContext context) =>
      keep || AdvancedOptions.has(context, feature)
      ? child
      : const SizedBox.shrink();
}

/// A technical line in the mono face, for Advanced readouts. Never prose.
class Readout extends StatelessWidget {
  const Readout(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Text(
      text,
      style: TextStyle(
        fontFamily: t.monoFamily,
        fontSize: 12,
        height: 1.6,
        color: t.dim,
      ),
    );
  }
}
