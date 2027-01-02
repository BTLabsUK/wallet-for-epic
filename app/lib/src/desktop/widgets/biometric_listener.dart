// SPDX-License-Identifier: Apache-2.0
/// Touch ID on the lock screen: it waits for the finger by itself, with no dialog.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/desk_biometrics.dart';
import '../desk_l10n.dart';
import 'biometric_button.dart' show biometricProblem;
import 'kit.dart';

/// Waits for a finger for the wallet [id] and shows the system's sign, while the window is in front
/// and nothing covers the sign (a dialog, a menu). The wait ends with this widget. A finger refused
/// ends it too: then a button asks again, or the window coming to the front, so nothing repeats by
/// itself.
///
/// Where the window cannot ask, the system's dialog opens instead, by itself only with
/// [mayOpenDialog].
class BiometricUnlockSign extends ConsumerStatefulWidget {
  const BiometricUnlockSign({
    super.key,
    required this.id,
    required this.kind,
    required this.mayOpenDialog,
    required this.onPassword,
    required this.onProblem,
  });

  final String id;
  final DeskBiometricKind kind;

  /// Asked right before the dialog would open by itself: true at most once per visit.
  final bool Function() mayOpenDialog;

  /// Called once.
  final ValueChanged<String> onPassword;

  /// No password came: what to say, or null for nothing.
  final ValueChanged<String?> onProblem;

  @override
  ConsumerState<BiometricUnlockSign> createState() => _BiometricUnlockSignState();
}

enum _Ask {
  /// For a finger, whenever the sign can be seen.
  waiting,
  dialog,
  button,
}

class _BiometricUnlockSignState extends ConsumerState<BiometricUnlockSign> {
  late final DeskBiometrics _biometrics;
  late final AppLifecycleListener _window;
  final _place = GlobalKey();
  _Ask _ask = _Ask.waiting;

  /// The window cannot ask: the dialog is used until this screen closes.
  bool _noSign = false;

  /// Where the sign stands while the wait runs.
  Rect? _sign;

  /// The wait or dialog whose refusal counts.
  int _turn = 0;
  bool _opened = false;

  static bool get _inFront => switch (WidgetsBinding.instance.lifecycleState) {
    null || AppLifecycleState.resumed => true,
    _ => false,
  };

  @override
  void initState() {
    super.initState();
    _biometrics = ref.read(deskBiometricsProvider);
    _window = AppLifecycleListener(
      onStateChange: (s) {
        // Back in front: a refused finger may try again. The dialog is not repeated.
        if (s == AppLifecycleState.resumed && _ask == _Ask.button && !_noSign && !_opened) {
          setState(() => _ask = _Ask.waiting);
        }
        _follow();
      },
    );
    WidgetsBinding.instance.addPostFrameCallback(_afterFrame);
  }

  @override
  void dispose() {
    _window.dispose();
    unawaited(_biometrics.stopListening());
    super.dispose();
  }

  void _afterFrame(Duration _) {
    if (!mounted) return;
    _follow();
    WidgetsBinding.instance.addPostFrameCallback(_afterFrame);
  }

  /// Starts, moves or ends the wait by what is on the screen now.
  void _follow() {
    if (_ask != _Ask.waiting) return;
    final sign = _inFront ? _seen() : null;
    if (sign == _sign) return;
    final before = _sign;
    _sign = sign;
    if (sign == null) {
      _turn++;
      unawaited(_biometrics.stopListening());
    } else if (_noSign) {
      _openDialog();
    } else if (before == null) {
      unawaited(_listen(sign));
    } else {
      unawaited(_biometrics.placeSign(sign));
    }
  }

  /// The sign's place, or null while it is covered or scrolled away: a press there would not reach it.
  Rect? _seen() {
    final box = _place.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final at = MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);
    for (final point in [at.topLeft + const Offset(1, 1), at.center, at.bottomRight - const Offset(1, 1)]) {
      final hit = HitTestResult();
      WidgetsBinding.instance.hitTestInView(hit, point, View.of(context).viewId);
      if (!hit.path.any((e) => e.target == box)) return null;
    }
    return at;
  }

  Future<void> _listen(Rect sign) async {
    final turn = ++_turn;
    try {
      _open(await _biometrics.listen(widget.id, reason: context.l10n.deskBioReasonUnlock, sign: sign));
    } on BiometricNoSign {
      if (!mounted) return;
      _noSign = true;
      if (turn == _turn) _openDialog();
    } on Object catch (e) {
      _refused(turn, e);
    }
  }

  /// By itself, where the window cannot ask.
  void _openDialog() {
    if (widget.mayOpenDialog()) {
      unawaited(_dialog());
    } else {
      setState(() => _ask = _Ask.button);
    }
  }

  Future<void> _dialog() async {
    final turn = ++_turn;
    setState(() => _ask = _Ask.dialog);
    try {
      _open(await _biometrics.password(widget.id, reason: context.l10n.deskBioReasonUnlock));
    } on Object catch (e) {
      _refused(turn, e);
    }
  }

  /// A finger taken counts also when the window went to the back right after it.
  void _open(String? password) {
    if (!mounted || _opened) return;
    setState(() => _ask = _Ask.button);
    if (password == null) return widget.onProblem(null);
    _opened = true;
    widget.onPassword(password);
  }

  void _refused(int turn, Object error) {
    if (!mounted || turn != _turn) return;
    _sign = null;
    setState(() => _ask = _Ask.button);
    widget.onProblem(biometricProblem(context.l10n, widget.kind, error));
  }

  void _again() {
    if (_noSign) {
      unawaited(_dialog());
    } else {
      _sign = null;
      setState(() => _ask = _Ask.waiting);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = widget.kind.label(l);
    if (_ask != _Ask.waiting) {
      return EButton(
        key: const ValueKey('unlock-biometric'),
        label: l.deskBioUse(name),
        icon: EIcons.biometric,
        expand: true,
        busy: _ask == _Ask.dialog,
        onPressed: _ask == _Ask.dialog || _opened ? null : _again,
      );
    }
    return SizedBox(
      key: const ValueKey('unlock-listening'),
      height: Ctl.md,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: MetaData(
              key: _place,
              behavior: HitTestBehavior.opaque,
              // The Mac draws its own sign here.
              child: SizedBox.square(dimension: Ctl.iconLg, child: Platform.isMacOS ? null : Icon(EIcons.biometric, size: Ctl.icon)),
            ),
          ),
          SizedBox(width: Sp.x2),
          Flexible(child: Text(l.deskBioListening(name), style: context.ts.caption)),
        ],
      ),
    );
  }
}
