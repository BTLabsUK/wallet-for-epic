// SPDX-License-Identifier: Apache-2.0
import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors.dart';
import '../l10n.dart';
import '../providers.dart';
import '../reserved_slot.dart';
import '../secret_store_api.dart' show BiometricsChanged;
import '../trust_ids.dart';
import '../vault.dart';
import 'common.dart';
import 'kit/kit_brand_tile.dart';
import 'kit/kit_button.dart';
import 'kit/kit_hexagon.dart' show SendingLine;
import 'kit/kit_icons.dart';
import 'kit/kit_keypad.dart';
import 'kit/kit_row.dart' show KitIconWell;
import 'kit/kit_sheet.dart';
import 'kit/kit_tokens.dart';
import 'set_pin.dart';
import 'theme/fonts.dart' show tabularFigures;
import 'theme/tokens.dart';
import 'work_status.dart';

/// A masked [pinLength]-digit field that calls [onCompleted] once all digits are in. With
/// [passphrase] (a wallet whose PIN was replaced by a passphrase, Settings) a masked text
/// field instead, that calls [onCompleted] when the user submits it.
class PinField extends StatelessWidget {
  const PinField({
    super.key,
    required this.controller,
    required this.label,
    required this.onCompleted,
    this.errorText,
    this.enabled = true,
    this.autofocus = true,
    this.passphrase = false,
    this.reserveError = false,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<String> onCompleted;
  final String? errorText;
  final bool enabled;
  final bool autofocus;
  final bool passphrase;

  /// Keeps the error line's room while there is no error, so an error moves nothing.
  final bool reserveError;

  @override
  Widget build(BuildContext context) => TrustId(TrustIds.pinField, child: _field(context));

  Widget _field(BuildContext context) {
    if (passphrase) {
      return _PassphraseEntry(
        controller: controller,
        label: label,
        errorText: errorText,
        enabled: enabled,
        autofocus: autofocus,
        onCompleted: onCompleted,
        reserveError: reserveError,
      );
    }
    return TextField(
      controller: controller,
      enabled: enabled,
      autofocus: autofocus,
      obscureText: true,
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      maxLength: pinLength,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: Theme.of(context).textTheme.headlineSmall
          ?.copyWith(letterSpacing: 12),
      onChanged: (value) {
        if (value.length == pinLength) onCompleted(value);
      },
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        helperText: reserveError ? ' ' : null,
        counterText: '',
      ),
    );
  }
}

/// The passphrase field of [PinField]: masked, with the show/hide eye the app's password
/// fields have, submitted by the keyboard's Done or the arrow.
class _PassphraseEntry extends StatefulWidget {
  const _PassphraseEntry({
    required this.controller,
    required this.label,
    required this.onCompleted,
    required this.errorText,
    required this.enabled,
    required this.autofocus,
    required this.reserveError,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<String> onCompleted;
  final String? errorText;
  final bool enabled;
  final bool autofocus;
  final bool reserveError;

  @override
  State<_PassphraseEntry> createState() => _PassphraseEntryState();
}

class _PassphraseEntryState extends State<_PassphraseEntry> {
  bool _obscure = true;

  void _submit() {
    if (widget.controller.text.isNotEmpty) widget.onCompleted(widget.controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return TextField(
      controller: widget.controller,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      obscureText: _obscure,
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _submit(),
      decoration: InputDecoration(
        labelText: widget.label,
        errorText: widget.errorText,
        helperText: widget.reserveError ? ' ' : null,
        errorMaxLines: 3,
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: _obscure ? l.passwordShow : l.passwordHide,
              icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
            IconButton(
              icon: TrustId(TrustIds.commonContinue, child: const Icon(Icons.arrow_forward)),
              tooltip: l.commonContinue,
              onPressed: widget.enabled ? _submit : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// The trust id of a [KitKeypad] key of the PIN pad (digits '0'..'9', [KitKey.delete],
/// [KitKey.biometrics]), as a stable test id.
String? pinKeyId(String key) => switch (key) {
  '0' => TrustIds.pinKey0,
  '1' => TrustIds.pinKey1,
  '2' => TrustIds.pinKey2,
  '3' => TrustIds.pinKey3,
  '4' => TrustIds.pinKey4,
  '5' => TrustIds.pinKey5,
  '6' => TrustIds.pinKey6,
  '7' => TrustIds.pinKey7,
  '8' => TrustIds.pinKey8,
  '9' => TrustIds.pinKey9,
  KitKey.delete => TrustIds.pinKeyDelete,
  KitKey.biometrics => TrustIds.pinKeyBio,
  _ => null,
};

/// The one PIN pad of the phone (unlock, a new PIN and its repeat, a PIN change, the PIN
/// sheet): a [title], an optional [hint], the six dots, a message line, and the block of key
/// tiles ([KitKeypad.tileHeight]) fixed at the foot, with [above] over it (Forgot PIN) and
/// [below] under it (the sheet's Cancel). The free room is above the keys.
///
/// Every part has a room that does not depend on what it holds, so nothing moves or changes
/// size when the title changes with the step, the hint goes, a message comes, a check runs or
/// the dots fill and clear: the title takes the lines the longest of [titles] needs, the hint
/// keeps its room while [hintShown] is false, the message has two lines (more where the screen
/// has them), and text that needs more than its room is drawn smaller, never pushed out. Keep
/// one PinPad for all steps of a screen (no key per step). A head taller than the screen
/// leaves (large text on a short screen) loses the [brand] tile, then is drawn smaller as a
/// whole: nothing scrolls and nothing overflows.
///
/// The digits stay with the caller ([digits], [onChanged]); [onCompleted] runs once
/// [pinLength] of them are in. A hardware keyboard types too (digits and Backspace). With
/// [enabled] false the keys take nothing, at once; they dim only when that lasts
/// ([PinBusyDim]), so a quick check shows no change. A [message] draws the dots in risk and,
/// when it comes, shakes them once (not under reduced motion); the six dots of a refused PIN
/// are drawn for the length of the shake, as a count only. The PIN goes nowhere but to
/// [onChanged] and [onCompleted]: this widget keeps and logs nothing.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    this.titles = const [],
    this.hint,
    this.hintShown = true,
    this.sending = false,
    required this.digits,
    required this.onChanged,
    required this.onCompleted,
    this.message,
    this.notice,
    this.messageChild,
    this.enabled = true,
    this.biometrics = false,
    this.onBiometrics,
    this.brand = false,
    this.above = const [],
    this.below,
    this.sheet = false,
  });

  final String title;

  /// Every title this pad shows over its steps, for the title's room.
  final List<String> titles;

  /// The line under the title; it keeps its room while [hintShown] is false.
  final String? hint;
  final bool hintShown;

  /// The payment the PIN approved is being sent: "Sending…" stands in the room of [hint], and the
  /// keys dim at once.
  final bool sending;

  final String digits;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onCompleted;

  /// A refusal, in risk under the dots (a wrong PIN, a mismatch, an error).
  final String? message;

  /// A standing notice in the message's room while there is no [message]; with one, the page
  /// has no brand tile and the room above the keys is the notice's.
  final String? notice;

  /// Instead of the text: a progress line or a button in the message's room.
  final Widget? messageChild;
  final bool enabled;

  /// Shows the biometrics key bottom-left; it calls [onBiometrics], and does nothing while
  /// that is null (a check runs), staying where it is.
  final bool biometrics;
  final VoidCallback? onBiometrics;

  /// The brand tile over the title where the screen has the room (the unlock page).
  final bool brand;

  /// Rows right above the keys, each in a room of [aboveSlot] (Forgot PIN).
  final List<Widget> above;

  /// Under the keys (the sheet's Cancel).
  final Widget? below;

  /// The PIN sheet: as high as its parts, the title at the sheet's size. Otherwise the pad
  /// fills the height it is given.
  final bool sheet;

  /// The room of one row of [above]: a 52 button and 4 over the keys.
  static const double aboveSlot = 56;

  /// The room under the keys (or under [below]), over the safe area.
  static const double foot = 8;

  static const double _side = 24;
  static const double _brandHeight = Kit.brandTileSmall + 18 + 25;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 360));

  /// All digits were in and none was typed since: a refusal that comes now is of that PIN.
  bool _wasFull = false;

  /// The refused PIN's six dots are drawn while the dots shake.
  bool _ghost = false;

  /// What the keys sent that has not come back as [PinPad.digits] yet: a second press that
  /// lands before the caller builds again (two in one frame, a busy frame) adds to the first
  /// instead of replacing it, so no digit is lost.
  String? _sent;

  /// Runs for a beat after the last digit: a full PIN taken at once for the next step keeps
  /// its six dots drawn that long, so the sixth digit is seen, while the keys stay live.
  Timer? _fullBeat;

  String get _typed => _sent ?? widget.digits;

  @override
  void initState() {
    super.initState();
    _wasFull = widget.digits.length == pinLength;
    _shake.addStatusListener((status) {
      if (status == AnimationStatus.completed && _ghost && mounted) setState(() => _ghost = false);
    });
  }

  @override
  void didUpdateWidget(PinPad oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sent = null;
    if (widget.digits.length == pinLength) {
      _wasFull = true;
    } else if (widget.digits.isNotEmpty) {
      _wasFull = false;
      _ghost = false;
    }
    if (widget.message != null && oldWidget.message == null) {
      final refused = _wasFull && widget.digits.isEmpty;
      _wasFull = false;
      if (!MediaQuery.disableAnimationsOf(context)) {
        _ghost = refused;
        _shake.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _fullBeat?.cancel();
    _shake.dispose();
    super.dispose();
  }

  void _digit(String d) {
    final typed = _typed;
    if (!widget.enabled || typed.length >= pinLength) return;
    final next = typed + d;
    _send(next);
    if (next.length == pinLength) {
      _fullBeat?.cancel();
      _fullBeat = Timer(const Duration(milliseconds: 160), () {
        if (mounted) setState(() {});
      });
      widget.onCompleted(next);
    }
  }

  void _delete() {
    final typed = _typed;
    if (!widget.enabled || typed.isEmpty) return;
    _send(typed.substring(0, typed.length - 1));
  }

  void _send(String digits) {
    _sent = digits;
    widget.onChanged(digits);
  }

  /// The dots drawn filled: the refused PIN's while they shake, a full PIN's for its beat.
  int? get _drawn {
    if (_ghost) return pinLength;
    final beat = _fullBeat?.isActive ?? false;
    return beat && widget.digits.isEmpty && widget.message == null ? pinLength : null;
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _delete();
      return KeyEventResult.handled;
    }
    final c = event.character;
    if (c != null && c.length == 1 && c.codeUnitAt(0) >= 0x30 && c.codeUnitAt(0) <= 0x39) {
      _digit(c);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// A room [height] high and as wide as the pad; [child] is laid out [width] wide in it and
  /// drawn smaller when it is taller than the room.
  Widget _room({required double? height, required double width, required AlignmentGeometry alignment, Widget? child}) => SizedBox(
    height: height,
    width: double.infinity,
    child: child == null ? null : FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: SizedBox(width: width, child: child)),
  );

  Widget _head(BuildContext context, BoxConstraints c) {
    final t = context.tokens;
    final direction = Directionality.of(context);
    final sheet = widget.sheet;
    final width = c.maxWidth;
    final textWidth = math.max(0.0, width - 2 * PinPad._side);
    final titleStyle = (sheet ? KitType.sheetTitle : KitType.unlockTitle).copyWith(color: t.text);
    final hintStyle = KitType.body.copyWith(color: t.dim, height: 1.45);
    final hint = widget.hint;
    final hintGap = hint == null ? 0.0 : (sheet ? 6.0 : 10.0);
    final dotsGap = sheet ? 24.0 : 30.0;
    final messageGap = sheet ? 10.0 : 14.0;
    final tail = sheet ? 10.0 : 0.0;

    // The rooms, from what the screen can show and never from what it shows now.
    final painter = TextPainter(textDirection: direction, textAlign: TextAlign.center);
    var titleRoom = 0.0;
    var hintRoom = 0.0;
    var messageRoom = 0.0;
    var parts = 0.0;
    void measure(TextScaler scaler) {
      painter.textScaler = scaler;
      var titleLines = 1;
      for (final title in {widget.title, ...widget.titles}) {
        painter
          ..text = TextSpan(text: title, style: titleStyle)
          ..layout(maxWidth: textWidth);
        titleLines = math.max(titleLines, painter.computeLineMetrics().length);
      }
      titleRoom = painter.preferredLineHeight * math.min(titleLines, 3);
      hintRoom = 0.0;
      if (hint != null) {
        painter
          ..text = TextSpan(text: hint, style: hintStyle)
          ..layout(maxWidth: textWidth);
        hintRoom = painter.height;
      }
      messageRoom = ReservedSlot.heightOf(KitType.body, 2, scaler, direction);
      parts = titleRoom + hintGap + hintRoom + dotsGap + Kit.pinDot + messageGap + messageRoom + tail;
    }

    // Text larger than the room takes: the words step down until the head fits, to the plain
    // size at the least. The dots and the gaps keep their size.
    final asked = MediaQuery.textScalerOf(context);
    var textMax = asked.scale(KitType.body.fontSize!) / KitType.body.fontSize!;
    var scaler = asked;
    measure(scaler);
    if (c.hasBoundedHeight) {
      final room = c.maxHeight - (sheet ? 0.0 : 8.0);
      while (parts > room && textMax > 1) {
        textMax = math.max(1.0, textMax * 0.92);
        scaler = asked.clamp(maxScaleFactor: textMax);
        measure(scaler);
      }
    }
    painter.dispose();

    // The sheet is its parts. A page puts the title 26 under its header; the unlock page has
    // the brand tile where there is room for it and shares the free room, two parts above and
    // one below (with a notice: all of it to the notice).
    var brand = widget.brand && !sheet && widget.notice == null;
    var top = sheet ? 0.0 : (widget.brand ? 8.0 : 26.0);
    var fits = true;
    if (c.hasBoundedHeight) {
      var free = c.maxHeight - top - parts - (brand ? PinPad._brandHeight : 0);
      if (free < 0 && brand) {
        brand = false;
        free += PinPad._brandHeight;
      }
      if (free < 0 && top > 8) {
        final give = math.min(top - 8, -free);
        top -= give;
        free += give;
      }
      fits = free >= 0;
      if (fits && brand) top += free * 2 / 3;
    }

    final text = widget.message ?? widget.notice;
    final Widget? message = widget.messageChild != null
        ? DefaultTextStyle.merge(
            style: KitType.body.copyWith(color: t.dim),
            textAlign: TextAlign.center,
            child: Align(alignment: Alignment.topCenter, heightFactor: 1, child: widget.messageChild),
          )
        : text == null
        ? null
        : Semantics(
            liveRegion: true,
            child: Text(text, style: KitType.body.copyWith(color: t.risk), textAlign: TextAlign.center),
          );
    final dots = SizedBox(
      height: Kit.pinDot,
      child: AnimatedBuilder(
        animation: _shake,
        builder: (context, child) {
          final v = _shake.value;
          final dx = _shake.isAnimating ? 7 * math.sin(v * 6 * math.pi) * math.sin(v * math.pi) : 0.0;
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: TrustId(
          TrustIds.pinField,
          child: KitPinDots(filled: widget.digits.length, drawn: _drawn, error: widget.message != null),
        ),
      ),
    );
    final messagePart = _room(height: fits && !sheet && c.hasBoundedHeight ? null : messageRoom, width: textWidth, alignment: Alignment.topCenter, child: message);
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: top),
        if (brand) ...[const KitBrandTile(size: Kit.brandTileSmall), const SizedBox(height: 25)],
        _room(
          height: titleRoom,
          width: textWidth,
          alignment: Alignment.bottomCenter,
          child: Semantics(
            header: true,
            child: Text(widget.title, style: titleStyle, textAlign: TextAlign.center),
          ),
        ),
        if (hint != null) ...[
          SizedBox(height: hintGap),
          _room(
            height: hintRoom,
            width: textWidth,
            alignment: Alignment.topCenter,
            child: widget.sending
                ? SendingLine(style: hintStyle.copyWith(color: t.text))
                : widget.hintShown
                ? Text(hint, style: hintStyle, textAlign: TextAlign.center)
                : null,
          ),
        ],
        SizedBox(height: dotsGap),
        dots,
        SizedBox(height: messageGap),
        // On a page the message has what is left above the keys, two lines at least.
        if (fits && !sheet && c.hasBoundedHeight) Expanded(child: messagePart) else messagePart,
        if (tail > 0) SizedBox(height: tail),
      ],
    );
    final Widget out = fits
        ? column
        // Taller than the room at the plain text size too: the whole head smaller, in its room.
        : SizedBox(
            height: c.maxHeight,
            width: double.infinity,
            child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.topCenter, child: SizedBox(width: width, child: column)),
          );
    return identical(scaler, asked) ? out : MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: scaler), child: out);
  }

  @override
  Widget build(BuildContext context) {
    final head = LayoutBuilder(builder: _head);
    final keys = PinBusyDim(
      busy: !widget.enabled,
      sending: widget.sending,
      child: IgnorePointer(
        ignoring: !widget.enabled,
        child: KitKeypad(
          tileHeight: KitKeypad.tileHeightFor(MediaQuery.sizeOf(context).height),
          onDigit: _digit,
          onDelete: _delete,
          onDeleteLong: () {
            if (widget.enabled && _typed.isNotEmpty) _send('');
          },
          onBiometrics: widget.onBiometrics,
          keepBiometrics: widget.biometrics,
          idFor: pinKeyId,
        ),
      ),
    );
    return Focus(
      autofocus: true,
      onKeyEvent: _key,
      child: Column(
        mainAxisSize: widget.sheet ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.sheet) Flexible(child: head) else Expanded(child: head),
          for (final row in widget.above)
            SizedBox(
              height: PinPad.aboveSlot,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Kit.gutter, 0, Kit.gutter, 4),
                child: LayoutBuilder(
                  builder: (context, c) => FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(width: c.maxWidth, child: Center(heightFactor: 1, child: row)),
                  ),
                ),
              ),
            ),
          keys,
          ?widget.below,
          const SizedBox(height: PinPad.foot),
        ],
      ),
    );
  }
}

/// Dims [child] to 40% while [busy], but only once that has lasted [PinCheckBar.showAfter]:
/// a check that ends sooner changes nothing on screen. The PIN pad's keys use it, and the
/// buttons beside the pad that wait with them (Forgot PIN, the sheet's Cancel). While the payment
/// the PIN approved is [sending], it dims at once.
class PinBusyDim extends StatefulWidget {
  const PinBusyDim({super.key, required this.busy, this.sending = false, required this.child});

  final bool busy;
  final bool sending;
  final Widget child;

  @override
  State<PinBusyDim> createState() => _PinBusyDimState();
}

class _PinBusyDimState extends State<PinBusyDim> {
  Timer? _timer;
  bool _dim = false;

  @override
  void initState() {
    super.initState();
    if (widget.busy) _wait();
  }

  @override
  void didUpdateWidget(PinBusyDim oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.busy == oldWidget.busy) return;
    _timer?.cancel();
    if (widget.busy) {
      _wait();
    } else {
      _dim = false;
    }
  }

  void _wait() => _timer = Timer(PinCheckBar.showAfter, () {
    if (mounted) setState(() => _dim = true);
  });

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: widget.sending ? 0.38 : (_dim ? 0.4 : 1),
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 160),
    child: widget.child,
  );
}

/// The line under the PIN's dots: [text] in risk (a wrong PIN) or, with [quiet], in the dim
/// colour. It holds two lines of room whether or not it says anything, so a message moves
/// nothing around it.
class PinMessage extends StatelessWidget {
  const PinMessage(this.text, {super.key, this.quiet = false, this.child});

  final String? text;
  final bool quiet;

  /// Instead of [text]: a chip or a progress line in the same room.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = KitType.body.copyWith(color: quiet ? t.dim : t.risk);
    return ReservedSlot.lines(
      style: style,
      lines: 2,
      alignment: AlignmentDirectional.topCenter,
      child: child ?? (text == null ? null : Semantics(liveRegion: true, child: Text(text!, style: style, textAlign: TextAlign.center))),
    );
  }
}

/// Picks a PIN on the pad ([PinPad]), asks it again, then asks about biometric unlock where
/// the device has it; [onDone] gets the PIN and the biometric answer, once. All steps are one
/// pad: the title changes, the hint keeps its room, nothing else moves. It fills the height it
/// is given and brings its own title and hint; the screen around it brings the header.
///
/// A PIN change gives [currentTitle] and [checkCurrent] (the first step asks the current PIN)
/// and [save] instead of [onDone].
class PinSetupView extends ConsumerStatefulWidget {
  const PinSetupView({
    super.key,
    this.onDone,
    this.save,
    this.askBiometrics = true,
    this.chooseTitle,
    this.chooseHint,
    this.currentTitle,
    this.checkCurrent,
  }) : assert((onDone == null) != (save == null)),
       assert((currentTitle == null) == (checkCurrent == null));

  final void Function(String pin, bool useBiometrics)? onDone;

  /// Instead of [onDone]: saves the new PIN while the pad waits. Answers null when it is
  /// saved, else the sentence to show; the view then starts over at its first step.
  final Future<String?> Function(String pin)? save;

  /// Whether to offer biometric unlock after the PIN. Off when changing an existing PIN.
  final bool askBiometrics;

  /// Replaces "Choose a 6-digit PIN".
  final String? chooseTitle;

  /// Replaces the line under the dots on the choose step ("It unlocks the wallet and approves
  /// payments.").
  final String? chooseHint;

  /// The title of the step that asks the current PIN (with [checkCurrent]).
  final String? currentTitle;

  /// Gets the current PIN typed on the first step. Answers null when it is the right one,
  /// else the sentence to show under the dots.
  final Future<String?> Function(String pin)? checkCurrent;

  @override
  ConsumerState<PinSetupView> createState() => _PinSetupViewState();
}

enum _PinStep { current, choose, confirm }

class _PinSetupViewState extends ConsumerState<PinSetupView> {
  late final Future<bool> _biometricsAvailable = ref.read(biometricStoreProvider).isAvailable();
  late _PinStep _step = _first;
  String? _message;
  String _digits = '';
  String _chosen = '';
  bool _asking = false;

  /// A check or the save runs: the dots stay full, the keys wait.
  bool _busy = false;

  _PinStep get _first => widget.checkCurrent == null ? _PinStep.choose : _PinStep.current;

  @override
  void dispose() {
    _digits = '';
    _chosen = '';
    super.dispose();
  }

  Future<void> _currentEntered(String pin) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final refusal = await widget.checkCurrent!(pin);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _digits = '';
      _message = refusal;
      if (refusal == null) _step = _PinStep.choose;
    });
  }

  /// The repeat step starts at once, so a digit typed straight after the sixth counts; the pad
  /// keeps the six dots drawn for a beat ([PinPad]), so the sixth digit is seen.
  void _chosenPin(String pin) => setState(() {
    _chosen = pin;
    _message = null;
    _digits = '';
    _step = _PinStep.confirm;
  });

  Future<void> _confirmed(String pin) async {
    if (pin != _chosen) {
      setState(() {
        _digits = '';
        _chosen = '';
        _message = context.l10n.pinMismatch;
        _step = _PinStep.choose;
      });
      return;
    }
    final save = widget.save;
    if (save != null) {
      setState(() => _busy = true);
      final failure = await save(pin);
      if (!mounted || failure == null) return;
      setState(() {
        _busy = false;
        _digits = '';
        _chosen = '';
        _message = failure;
        _step = _first;
      });
      return;
    }
    if (widget.askBiometrics && await _biometricsAvailable) {
      if (!mounted) return;
      setState(() => _asking = true);
      final use = await showPinBiometricsOffer(context);
      if (!mounted) return;
      widget.onDone!(_chosen, use);
    } else {
      widget.onDone!(pin, false);
    }
  }

  void _chooseDifferent() => setState(() {
    _digits = '';
    _chosen = '';
    _message = null;
    _step = _PinStep.choose;
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final chooseTitle = widget.chooseTitle ?? l.pinChooseTitle(pinLength);
    final currentTitle = widget.currentTitle;
    return PinPad(
      title: switch (_step) {
        _PinStep.current => currentTitle!,
        _PinStep.choose => chooseTitle,
        _PinStep.confirm => l.pinConfirmTitle,
      },
      titles: [?currentTitle, chooseTitle, l.pinConfirmTitle],
      hint: widget.chooseHint ?? l.phonePinChooseHint,
      hintShown: _step == _PinStep.choose,
      digits: _asking ? _chosen : _digits,
      enabled: !_asking && !_busy,
      onChanged: (v) => setState(() {
        _digits = v;
        // A new try clears the last answer.
        if (v.isNotEmpty) _message = null;
      }),
      onCompleted: switch (_step) {
        _PinStep.current => _currentEntered,
        _PinStep.choose => _chosenPin,
        _PinStep.confirm => _confirmed,
      },
      message: _message,
      messageChild: _busy
          ? const PinCheckBar()
          : _step == _PinStep.confirm && !_asking
          ? KitButton(label: l.pinChooseDifferent, onPressed: _chooseDifferent, kind: KitButtonKind.ghost, small: true, expand: false, semanticsId: TrustIds.pinChooseDifferent)
          : null,
    );
  }
}

/// The biometrics offer after the PIN (HANDOFF 7.8): a sheet over the PIN screen with the
/// fingerprint tile, a question, "Use biometrics" and "Not now". Answers true to use them;
/// false for Not now, the back key or a swipe down. [question] replaces the one asked at setup.
Future<bool> showPinBiometricsOffer(BuildContext context, {String? question}) async {
  final use = await showKitSheet<bool>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    builder: (sheet) {
      final t = sheet.tokens;
      final l = sheet.l10n;
      return KitSheet(
        primaryLabel: l.pinBiometricsEnable,
        onPrimary: () => Navigator.pop(sheet, true),
        actionsTop: 24,
        buttonsGap: 4,
        secondary: SizedBox(
          height: 44,
          child: KitButton(label: l.pinBiometricsNotNow, onPressed: () => Navigator.pop(sheet, false), kind: KitButtonKind.ghost, semanticsId: TrustIds.pinBiometricsNotnow),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Column(
            children: [
              Semantics(label: l.pinBiometricsIconLabel, child: KitIconWell(KitIcons.fingerprint, color: t.accent, size: 64, iconSize: 32)),
              const SizedBox(height: 18),
              Text(question ?? l.pinBiometricsQuestion, style: KitType.sheetTitle.copyWith(color: t.text), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(l.phonePinBiometricsBody, style: KitType.body.copyWith(color: t.dim, height: 1.45), textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      );
    },
  );
  return use ?? false;
}

/// A PIN step's heading, with room for two lines whether it takes one or two: the steps'
/// headings differ in length (and wrap differently per language), and the field under them
/// stays in one place. The spare line falls above the heading, which stays by its field.
class PinStepTitle extends StatelessWidget {
  const PinStepTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium ?? const TextStyle();
    return ReservedSlot.lines(
      style: style,
      lines: 2,
      alignment: AlignmentDirectional.bottomCenter,
      child: Text(text, style: style, textAlign: TextAlign.center),
    );
  }
}

/// The room under a PIN step's field: the confirm step's "Choose a different PIN" holds it, and
/// every other step keeps it free (or puts its progress or error in it), so changing step moves
/// nothing.
class PinStepFoot extends StatelessWidget {
  const PinStepFoot({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) => ReservedSlot.like(
        model: TextButton(onPressed: null, child: Text(context.l10n.pinChooseDifferent)),
        child: child,
      );
}

/// A sentence for a wait before LEPIC checks a PIN: seconds up to two minutes, then minutes.
String _describeWait(
  Duration wait,
  String Function(int) seconds,
  String Function(int) minutes,
) {
  final s = wait.inSeconds < 1 ? 1 : wait.inSeconds;
  return s < 120 ? seconds(s) : minutes((s / 60).ceil());
}

/// A sentence for a rejected PIN: the tries left, or how long the next one waits.
String describePinRejection(AppLocalizations l, PinRejected rejection) {
  final wait = rejection.nextWait;
  if (wait == Duration.zero) return l.pinWrong(rejection.attemptsLeft);
  return _describeWait(wait, l.pinWrongWaitSeconds, l.pinWrongWaitMinutes);
}

/// The line under the PIN field while a PIN is checked and the wallet opens (the unlock screen,
/// the PIN prompt): a thin brand-gold line, not the stock in-progress bar, and only once the
/// check takes long enough to notice, so a quick unlock shows nothing at all. With [status] or
/// [lines], a quiet line under it says which step runs ([WorkStatus]).
class PinCheckBar extends StatefulWidget {
  const PinCheckBar({super.key, this.status, this.lines = const []});

  final String? status;
  final List<String> lines;

  /// How long a check runs before the line shows.
  static const Duration showAfter = Duration(milliseconds: 400);

  @override
  State<PinCheckBar> createState() => _PinCheckBarState();
}

class _PinCheckBarState extends State<PinCheckBar> {
  bool _shown = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(PinCheckBar.showAfter, () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final bar = SizedBox(
      height: 4,
      child: Center(
        child: AnimatedOpacity(
          opacity: _shown ? 1 : 0,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: _shown
              ? LinearProgressIndicator(
                  minHeight: 2,
                  color: t.accent,
                  backgroundColor: Colors.transparent,
                  borderRadius: BorderRadius.circular(1),
                )
              : const SizedBox(height: 2),
        ),
      ),
    );
    if (widget.status == null && widget.lines.isEmpty) return bar;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        bar,
        const SizedBox(height: 6),
        WorkStatus(text: widget.status, lines: widget.lines, showAfter: PinCheckBar.showAfter),
      ],
    );
  }
}

/// Counts down to [until], while LEPIC waits before it checks a PIN after repeated failures.
class PinWaitNote extends StatefulWidget {
  const PinWaitNote({super.key, required this.until});

  final DateTime until;

  @override
  State<PinWaitNote> createState() => _PinWaitNoteState();
}

class _PinWaitNoteState extends State<PinWaitNote> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final left = widget.until.difference(DateTime.now());
    // The seconds count down in a centred line: tabular digits, so the words hold still.
    return Text.rich(
      tabularFigures(
        left <= Duration.zero
            ? l.pinChecking
            : _describeWait(left, l.pinCheckingSeconds, l.pinCheckingMinutes),
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// When a PIN typed now will be checked, or null if at once.
Future<DateTime?> pinCheckTime(WidgetRef ref) async {
  final config = ref.read(walletConfigProvider);
  if (config == null) return null;
  // Only for the note: a count that cannot be read (a lost Keystore key) is reported by the
  // attempt itself.
  try {
    final wait = await ref.read(vaultProvider).nextPinWait(config);
    return wait == Duration.zero ? null : DateTime.now().add(wait);
  } catch (_) {
    return null;
  }
}

/// Whether the open wallet's secret is a passphrase ([usesPassphraseProvider]), for the reason
/// line of [askPin]: the xPassphraseReason string in place of xPinReason.
bool usesPassphrase(WidgetRef ref) => ref.read(usesPassphraseProvider).value ?? false;

/// Asks for the PIN of the open wallet (or, with [allowBiometrics], its biometric copy) and
/// runs [action] with it. Returns what [action] returned, or null if the user cancelled. A
/// wrong PIN ([PinRejected] from [action]) is shown in the sheet and asked again. This is the
/// one PIN sheet of the app ([showPinSheet]); [reason] is the line under its title. A wallet
/// without a PIN answers through its [gate] instead (`set_pin.dart`).
Future<T?> askPin<T extends Object>(
  BuildContext context, {
  String? reason,
  bool allowBiometrics = true,
  PinGate gate = PinGate.payment,
  required Future<T> Function(String pin) action,
}) => showPinSheet<T>(context, reason: reason, allowBiometrics: allowBiometrics, gate: gate, action: action);

/// The PIN sheet (HANDOFF 7.8): "Enter your PIN", what it is for, six dots, the wallet's own
/// keypad (with the biometrics key where the wallet has them) and Cancel. Runs [action] with the
/// PIN once six digits are in and returns what it returned, or null on Cancel. A wrong PIN
/// shows under the dots and the sheet asks again; the sheet stays open while [action] runs
/// (LEPIC may wait up to an hour before it checks a PIN). A wallet that uses a passphrase gets
/// the passphrase field instead of the keypad.
///
/// [title] takes the place of the sheet's own. [sending] sends the payment the PIN approved: it
/// runs after [action], with the sheet still open and "Sending…" in place of [reason]. It reports
/// its own errors, and it does not run where no sheet was shown (a wallet that answers without a
/// PIN): the caller then sends by itself.
Future<T?> showPinSheet<T extends Object>(
  BuildContext context, {
  String? title,
  String? reason,
  bool allowBiometrics = true,
  PinGate gate = PinGate.payment,
  required Future<T> Function(String pin) action,
  Future<void> Function()? sending,
}) async {
  // The web preview asks nothing: the fake wallet takes any PIN (previewNoLock is const false
  // in every real build).
  if (previewNoLock) {
    try {
      return await action('000000');
    } catch (_) {
      return null;
    }
  }
  final passed = await passWithoutPin<T>(context, gate: gate, action: action);
  if (passed != null) return passed.value;
  if (!context.mounted) return null;
  return showKitSheet<T>(
    context: context,
    enableDrag: false,
    builder: (_) => _PinSheet<T>(title: title, reason: reason, allowBiometrics: allowBiometrics, action: action, sending: sending),
  );
}

class _PinSheet<T extends Object> extends ConsumerStatefulWidget {
  const _PinSheet({this.title, this.reason, required this.allowBiometrics, required this.action, this.sending});

  final String? title;
  final String? reason;
  final bool allowBiometrics;
  final Future<T> Function(String pin) action;
  final Future<void> Function()? sending;

  @override
  ConsumerState<_PinSheet<T>> createState() => _PinSheetState<T>();
}

class _PinSheetState<T extends Object> extends ConsumerState<_PinSheet<T>> {
  final _passphrase = TextEditingController();
  String _digits = '';
  String? _error;
  bool _busy = false;
  bool _sending = false;
  bool _biometrics = false;
  DateTime? _checkAt;

  @override
  void initState() {
    super.initState();
    unawaited(_checkBiometrics());
  }

  @override
  void dispose() {
    _digits = '';
    _passphrase.clear();
    _passphrase.dispose();
    super.dispose();
  }

  Future<void> _checkBiometrics() async {
    final config = ref.read(walletConfigProvider);
    if (config == null || !widget.allowBiometrics) return;
    final enabled = await ref.read(vaultProvider).biometricsEnabled(config.chain);
    if (!mounted) return;
    setState(() => _biometrics = enabled);
    // Biometrics go first, as on the unlock screen; the PIN stays for a dismissed prompt.
    if (enabled) await _useBiometrics();
  }

  Future<void> _useBiometrics() async {
    final config = ref.read(walletConfigProvider);
    if (config == null || _busy) return;
    final vault = ref.read(vaultProvider);
    final String? pin;
    try {
      pin = await vault.readBiometricPin(config.chain);
    } on BiometricsChanged catch (error) {
      // Turned off by a new enrollment: said once, the PIN asked for instead.
      if (mounted) {
        setState(() {
          _error = describeError(context.l10n, error);
          _biometrics = false;
        });
      }
      return;
    }
    if (pin == null) {
      final still = await vault.biometricsEnabled(config.chain);
      if (mounted) setState(() => _biometrics = still);
      return;
    }
    // Closed, or a PIN typed meanwhile is being checked.
    if (!mounted || _busy) return;
    await _run(pin, biometric: true);
  }

  Future<void> _run(String pin, {bool biometric = false}) async {
    final l = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final checkAt = await pinCheckTime(ref);
    if (mounted) setState(() => _checkAt = checkAt);
    try {
      final result = await widget.action(pin);
      final sending = widget.sending;
      // Not under a sheet closed meanwhile, which stays mounted while it slides away.
      if (sending != null && mounted && (ModalRoute.of(context)?.isActive ?? false)) {
        setState(() => _sending = true);
        // The sheet closes whatever happens: asking again here could send twice.
        try {
          await sending();
        } finally {
          _close(result);
        }
      } else {
        _close(result);
      }
    } on PinRejected catch (rejection) {
      _clear();
      final config = ref.read(walletConfigProvider);
      // A biometric copy that no longer opens is of no use.
      if (biometric && config != null) {
        await ref.read(vaultProvider).disableBiometrics(config.chain);
      }
      if (mounted) {
        setState(() {
          if (biometric) _biometrics = false;
          _error = describePinRejection(l, rejection);
        });
      }
    } catch (error) {
      _clear();
      if (mounted) setState(() => _error = describeError(l, error));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _checkAt = null;
        });
      }
    }
  }

  /// Closes this sheet, also when something opened over it while a payment was being sent.
  void _close(T result) {
    if (!mounted) return;
    final route = ModalRoute.of(context);
    if (route == null || route.isCurrent) {
      Navigator.pop(context, result);
    } else if (route.isActive) {
      Navigator.of(context).removeRoute(route, result);
    }
  }

  void _clear() {
    _passphrase.clear();
    if (mounted) setState(() => _digits = '');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final checkAt = _checkAt;
    final passphrase = ref.watch(usesPassphraseProvider).value ?? false;
    final reason = widget.reason;
    final viewInset = MediaQuery.viewPaddingOf(context).bottom;
    final head = <Widget>[
      Semantics(
        header: true,
        child: Text(
          widget.title ?? (passphrase ? l.passphrasePromptTitle : l.pinPromptTitle),
          style: KitType.sheetTitle.copyWith(color: t.text),
          textAlign: TextAlign.center,
        ),
      ),
      if (reason != null) ...[
        const SizedBox(height: 6),
        // `.lead`: 15 at 1.45, 40 in from the sides.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _sending
              ? SendingLine(style: KitType.body.copyWith(color: t.text, height: 1.45))
              : Text(reason, style: KitType.body.copyWith(color: t.dim, height: 1.45), textAlign: TextAlign.center),
        ),
      ],
      const SizedBox(height: 26),
    ];
    final progress = _busy && !_sending
        ? Column(mainAxisSize: MainAxisSize.min, children: [
            const PinCheckBar(),
            if (checkAt != null) ...[const SizedBox(height: 8), PinWaitNote(until: checkAt)],
          ])
        : null;
    // 48 high, 4 under the keys. It waits with the keys while the action runs (closing the
    // sheet would not stop it), and looks no different unless that lasts.
    final cancel = Padding(
      padding: const EdgeInsets.fromLTRB(Kit.gutter, 4, Kit.gutter, 0),
      child: PinBusyDim(
        busy: _busy,
        sending: _sending,
        child: TrustId(
          TrustIds.pinCancel,
          child: TextButton(
            style: TextButton.styleFrom(
              foregroundColor: t.dim,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              minimumSize: const Size.fromHeight(Kit.touchMin),
              textStyle: KitType.button.copyWith(fontWeight: FontWeight.w500),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Kit.rButton)),
            ),
            onPressed: () {
              if (!_busy) Navigator.pop(context);
            },
            child: Text(l.commonCancel, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );
    // Closing the sheet would not stop a running action, so it stays open until the action ends.
    return PopScope(
      canPop: !_busy,
      child: ColoredBox(
        color: t.sheet,
        child: SafeArea(
          top: false,
          child: passphrase
              ? SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: (viewInset > 0 ? 0 : 16) + MediaQuery.viewInsetsOf(context).bottom),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const KitGrabber(),
                      ...head.map((w) => Padding(padding: const EdgeInsets.symmetric(horizontal: Kit.gutter), child: w)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
                        child: PinField(
                          controller: _passphrase,
                          label: l.passphraseLabel,
                          enabled: !_busy,
                          errorText: _error,
                          onCompleted: _run,
                          passphrase: true,
                        ),
                      ),
                      if (progress != null) Padding(padding: const EdgeInsets.only(top: 8, left: Kit.gutter, right: Kit.gutter), child: progress),
                      cancel,
                    ],
                  ),
                )
              // The one pad ([PinPad]): the message and the check have their room whether or
              // not there is something to say, so a wrong PIN changes nothing about the sheet.
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const KitGrabber(),
                    Flexible(
                      child: PinPad(
                        sheet: true,
                        title: widget.title ?? l.pinPromptTitle,
                        hint: reason,
                        sending: _sending,
                        digits: _digits,
                        enabled: !_busy,
                        message: _error,
                        messageChild: progress,
                        onChanged: (v) => setState(() {
                          _digits = v;
                          // A new try clears the last answer.
                          if (v.isNotEmpty) _error = null;
                        }),
                        onCompleted: _run,
                        biometrics: _biometrics,
                        onBiometrics: _biometrics && !_busy ? _useBiometrics : null,
                        below: cancel,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
