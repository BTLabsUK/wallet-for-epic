// SPDX-License-Identifier: Apache-2.0
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../desk_l10n.dart';
import '../../../bip39_words.dart';
import '../../../trust_ids.dart' show TrustId;
import '../../data/phrase_check.dart' show bip39List;
import '../../widgets/kit.dart';
import '../scan/desk_scan.dart';
import '../scan/desk_scan_text.dart';
import '../../../scan/scan_router.dart' show phraseCodeText;

/// Phrase lengths a wallet accepts.
const phraseLengths = [12, 15, 18, 21, 24];

/// The words typed or pasted into the restore grid, and what they add up to. The grid shows
/// [max] numbered fields; a paste sets [count], typing never does. Words are checked against the
/// list when a field loses focus or a word is committed (Space, Comma, Tab, Enter), never while
/// it is being typed. The checksum ([check]) runs once the first 12, 15, 18, 21 or 24 fields are
/// filled and the rest are empty.
class PhraseEntry extends ChangeNotifier {
  PhraseEntry({required this.check});

  static const max = 24;

  /// Checksum of a phrase of a valid length (the wallet core's `validateMnemonic`).
  final bool Function(List<String> words) check;

  final controllers = [for (var i = 0; i < max; i++) TextEditingController()];
  final focus = [for (var i = 0; i < max; i++) FocusNode(debugLabel: 'Word ${i + 1}')];

  /// The word count a paste set; null while the typed words decide.
  int? count;

  /// How many words a paste had when that is not a phrase length (12, 15, 18, 21 or 24), until the next change.
  int? pasteError;

  /// Fields holding a word that is not in the list (checked on blur or commit).
  final Set<int> invalid = {};

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    for (final c in controllers) {
      c.dispose();
    }
    for (final f in focus) {
      f.dispose();
    }
    super.dispose();
  }

  List<String> get words => [for (final c in controllers) c.text.trim().toLowerCase()];

  /// Non-empty fields.
  int get filled => words.where((w) => w.isNotEmpty).length;

  /// One past the last non-empty field.
  int get span {
    final ws = words;
    for (var i = max - 1; i >= 0; i--) {
      if (ws[i].isNotEmpty) return i + 1;
    }
    return 0;
  }

  /// No empty field before the last filled one.
  bool get contiguous => words.take(span).every((w) => w.isNotEmpty);

  /// Whether the first [n] words are in the list.
  bool _listed(int n) => words.take(n).every(bip39Words.contains);

  /// The typed length when it is one a wallet accepts, every field up to it is filled and in
  /// the list, and nothing follows; null otherwise.
  int? get _typedLength {
    final n = span;
    return phraseLengths.contains(n) && contiguous && _listed(n) ? n : null;
  }

  /// The checksum verdict: for a pasted count, once its fields are filled and in the list; while
  /// typing, whenever the typed words make a phrase of a valid length. Null before that, and
  /// while a paste of a wrong word count stands (25 words never pass on their first 24).
  bool? get checksumOk {
    if (pasteError != null) return null;
    final c = count;
    if (c != null) {
      return span == c && contiguous && _listed(c) ? _check(words.take(c).toList()) : null;
    }
    final n = _typedLength;
    return n == null ? null : _check(words.take(n).toList());
  }

  /// [check] of the last word list asked about, kept: the grid asks on every rebuild.
  String? _checked;
  bool _checkedOk = false;

  bool _check(List<String> ws) {
    final key = ws.join(' ');
    if (key != _checked) {
      _checked = key;
      _checkedOk = check(ws);
    }
    return _checkedOk;
  }

  /// The length the phrase is taken to have: the pasted count, else the typed length when its
  /// checksum passes, else 24.
  int get length => count ?? (checksumOk == true ? span : max);

  /// A phrase typed to a shorter valid length whose checksum fails may still be on its way to
  /// a longer one; the verdict is firm once 24 fields are filled or a paste set the count.
  bool get checksumFirm => count != null || span == max;

  bool get complete => checksumOk == true;

  /// Whether the last filled field is still being typed (no paste set the count): its word
  /// may be a prefix of the one meant ("fat" of "fatigue"), so no checksum verdict shows yet.
  bool get typingLast => count == null && span > 0 && focus[span - 1].hasFocus;

  /// Whether Enter may leave the phrase step: a pasted phrase that checks out, or all 24
  /// fields typed and checking out. A shorter typed phrase goes on with the Continue button,
  /// so Enter after each word of a 24-word phrase never stops at a 12-word prefix that happens
  /// to pass the checksum.
  bool get submittable => complete && (count != null || span == max);

  List<String> get phrase => words.take(length).toList();

  /// Every bad field's place, from 1, in field order (an error names a word by number only).
  List<int> get unknownPositions => [for (final i in invalid.toList()..sort()) i + 1];

  /// The first bad field, or null.
  int? get firstInvalid => invalid.isEmpty ? null : (invalid.toList()..sort()).first;

  static final _separators = RegExp(r'[\s,;]+');
  static final _trailing = RegExp(r'[\s,;]$');
  static final _numbering = RegExp(r'^\d+[.):-]?');
  static final _letter = RegExp('[a-z]');

  /// Words of a pasted text: line breaks, commas and numbering like "1.", "2)ability" or
  /// "3 - able" are dropped, and a full stop after a word; a piece with no letter is no word.
  /// A Stack Wallet JSON code gives its words ([phraseCodeText]).
  static List<String> split(String text) => [
    for (final piece in phraseCodeText(text).toLowerCase().split(_separators))
      if (_word(piece) case final w when _letter.hasMatch(w)) w,
  ];

  static String _word(String piece) {
    final w = piece.replaceFirst(_numbering, '');
    return w.endsWith('.') ? w.substring(0, w.length - 1) : w;
  }

  /// A paste: fills from field 1 and sets [count] when the number of words is one a wallet
  /// accepts. Every pasted word is checked at once. Returns the words placed.
  List<String> paste(String text) {
    final ws = split(text);
    if (ws.isEmpty) return ws;
    for (var i = 0; i < max; i++) {
      controllers[i].text = i < ws.length ? ws[i] : '';
    }
    invalid.clear();
    for (var i = 0; i < max && i < ws.length; i++) {
      if (!bip39Words.contains(ws[i])) invalid.add(i);
    }
    if (phraseLengths.contains(ws.length)) {
      count = ws.length;
      pasteError = null;
    } else {
      count = null;
      pasteError = ws.length;
    }
    _notify();
    return ws;
  }

  /// The clipboard's [text] pasted into field [i], in place of what the field held: several
  /// words fill from field 1 ([paste]), one word goes into field [i].
  void pasteInto(int i, String text) {
    final ws = split(text);
    if (ws.isEmpty) return;
    if (ws.length > 1) {
      paste(text);
      _focusAfter(ws.length);
      return;
    }
    controllers[i].value = TextEditingValue(text: ws.first, selection: TextSelection.collapsed(offset: ws.first.length));
    changed(i, ws.first);
    validate(i);
  }

  /// A field's text changed by typing (or text arriving some other way than the clipboard).
  void changed(int i, String text) {
    if (_separators.hasMatch(text)) {
      _spread(i, text);
      return;
    }
    final c = count;
    if (c != null && i >= c && text.trim().isNotEmpty) count = null;
    pasteError = null;
    if (invalid.contains(i) && (text.trim().isEmpty || bip39Words.contains(text.trim().toLowerCase()))) {
      invalid.remove(i);
    }
    _notify();
  }

  /// Text with a separator in it that came in without a key event: a lone character message
  /// (Windows input methods, dictation, a remote desktop) or a drop. Twelve words or more are a
  /// paste and fill from field 1; fewer go into field [i] and the fields after it, as typing
  /// would put them: a word followed by a separator is done and checked, and the focus goes on.
  void _spread(int i, String text) {
    final ws = split(text);
    if (ws.length >= phraseLengths.first || i + ws.length > max) {
      _focusAfter(paste(text).length);
      return;
    }
    final done = _trailing.hasMatch(text);
    if (ws.isEmpty) {
      // Only separators, as Space in an empty field: nothing to keep.
      controllers[i].value = TextEditingValue.empty;
      invalid.remove(i);
      _notify();
      return;
    }
    for (var k = 0; k < ws.length; k++) {
      final w = ws[k];
      controllers[i + k].value = TextEditingValue(text: w, selection: TextSelection.collapsed(offset: w.length));
      final checked = k < ws.length - 1 || done;
      if (checked && !bip39Words.contains(w)) {
        invalid.add(i + k);
      } else if (checked || bip39Words.contains(w)) {
        invalid.remove(i + k);
      }
    }
    final c = count;
    if (c != null && i + ws.length > c) count = null;
    pasteError = null;
    _notify();
    final next = i + ws.length - (done ? 0 : 1);
    focusField(next < max ? next : max - 1);
  }

  /// Tells listeners the focus moved between fields (see [typingLast]).
  void focusMoved() {
    _moving = null;
    _leaving = false;
    _notify();
  }

  /// The field [focusField] last moved the focus to, until the move has taken effect.
  int? _moving;

  /// The field a key event that reached field [i] is for. Fast typing brings the events of
  /// several keys in one key message, and the framework hands all of them to the field that had
  /// the focus when it arrived, also the keys after a Space that moved on: those are for the
  /// field the focus is moving to. Null while the last field is done and the focus leaves the
  /// grid ([leave]): those keys are dropped, as they are once it has left, so none joins its word.
  int? fieldFor(int i) => _leaving ? null : (_moving ?? i);

  /// Whether the last field's word is done and the focus is leaving the grid ([leave]).
  bool _leaving = false;

  /// Field [i], the last one, is done (Space, Comma, Tab or Enter): the focus leaves the grid.
  void leave(int i) {
    _moving = null;
    _leaving = true;
    focus[i].unfocus();
  }

  /// Checks field [i] against the list (blur or commit).
  void validate(int i) {
    final w = words[i];
    final bad = w.isNotEmpty && !bip39Words.contains(w);
    if (bad ? invalid.add(i) : invalid.remove(i)) _notify();
  }

  /// The dim completion for field [i]: the first list word starting with the typed letters, when
  /// two or more are typed and they are not a word already. Tab takes it; Enter only from four
  /// letters on ([acceptsOnEnter]).
  String? suggestion(int i) {
    final typed = controllers[i].text.toLowerCase();
    if (typed.length < 2 || bip39Words.contains(typed)) return null;
    for (final w in bip39List) {
      if (w.startsWith(typed)) return w;
    }
    return null;
  }

  /// Whether Enter takes field [i]'s completion: four letters start one BIP-39 word only.
  bool acceptsOnEnter(int i) => controllers[i].text.trim().length >= 4;

  /// Puts the suggestion into field [i]; false when there is none.
  bool accept(int i) {
    final s = suggestion(i);
    if (s == null) return false;
    controllers[i].text = s;
    invalid.remove(i);
    _notify();
    return true;
  }

  void clear() {
    for (final c in controllers) {
      c.clear();
    }
    invalid.clear();
    count = null;
    pasteError = null;
    _notify();
  }

  /// [text] pasted from outside a field (the Paste button): fills like a paste and puts the
  /// focus in the grid (the first marked word, else after the last word), so Enter goes on
  /// from there instead of pressing the button again.
  void pasteAndFocus(String text) => _focusAfter(paste(text).length);

  void focusField(int i) {
    if (i < 0 || i >= max) return;
    _leaving = false;
    _moving = focus[i].hasFocus ? null : i;
    focus[i].requestFocus();
    final c = controllers[i];
    c.selection = TextSelection.collapsed(offset: c.text.length);
  }

  void _focusAfter(int n) {
    final bad = firstInvalid;
    if (bad != null) {
      focusField(bad);
    } else if (n < max) {
      focusField(n);
    } else {
      focusField(max - 1);
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }
}

/// Lower-cases and turns line breaks and tabs into spaces (text from the keyboard; a paste reads
/// the clipboard itself).
class _WordFormatter extends TextInputFormatter {
  const _WordFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text.replaceAll(RegExp(r'[\r\n\t]+'), ' ').toLowerCase();
    if (text == newValue.text) return newValue;
    return newValue.copyWith(text: text, composing: TextRange.empty);
  }
}

/// Twenty-four numbered word fields, as the phrase is written on paper. Space, Comma, Tab and
/// Enter commit a word and move on; Backspace in an empty field goes back; Tab takes the dim
/// completion, Enter from four letters; Enter on a [PhraseEntry.submittable] phrase calls
/// [onSubmit]. A paste (keys or menu) takes the clipboard, never the field's text joined with
/// it. Fields past [PhraseEntry.length] are dimmed, never marked.
class PhraseGrid extends StatefulWidget {
  const PhraseGrid({super.key, required this.entry, this.onSubmit, this.autofocus = false, this.firstId});

  final PhraseEntry entry;
  final VoidCallback? onSubmit;
  final bool autofocus;

  /// The stable test id for the first box, the one a whole pasted phrase goes into
  /// (`TrustIds`); none when null.
  final String? firstId;

  @override
  State<PhraseGrid> createState() => _PhraseGridState();
}

class _PhraseGridState extends State<PhraseGrid> {
  PhraseEntry get entry => widget.entry;
  final _listeners = <int, VoidCallback>{};

  @override
  void initState() {
    super.initState();
    _attach();
    entry.addListener(_changed);
  }

  @override
  void didUpdateWidget(PhraseGrid old) {
    super.didUpdateWidget(old);
    if (old.entry != entry) {
      _detach(old.entry);
      _attach();
      old.entry.removeListener(_changed);
      entry.addListener(_changed);
    }
  }

  void _attach() {
    for (var i = 0; i < PhraseEntry.max; i++) {
      final f = entry.focus[i];
      void onFocus() {
        if (!f.hasFocus) entry.validate(i);
        // The status line ([PhraseEntry.typingLast]) depends on which field has the focus.
        entry.focusMoved();
        if (mounted) setState(() {});
      }

      _listeners[i] = onFocus;
      f.addListener(onFocus);
      f.onKeyEvent = (node, event) => _key(i, event);
    }
  }

  void _detach(PhraseEntry e) {
    for (var i = 0; i < PhraseEntry.max; i++) {
      final l = _listeners[i];
      if (l != null) e.focus[i].removeListener(l);
      e.focus[i].onKeyEvent = null;
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _detach(entry);
    entry.removeListener(_changed);
    super.dispose();
  }

  KeyEventResult _key(int at, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final i = entry.fieldFor(at);
    if (i == null) return KeyEventResult.handled;
    final key = event.logicalKey;
    final c = entry.controllers[i];
    if (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.comma) {
      if (c.text.trim().isEmpty) return KeyEventResult.handled;
      _commit(i);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.tab) {
      if (HardwareKeyboard.instance.isShiftPressed) return KeyEventResult.ignored;
      entry.accept(i);
      _commit(i);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) {
      if (entry.acceptsOnEnter(i)) entry.accept(i);
      entry.validate(i);
      if (entry.submittable) {
        widget.onSubmit?.call();
      } else if (c.text.trim().isNotEmpty) {
        _next(i);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace && event is KeyDownEvent && c.text.isEmpty && i > 0) {
      entry.focusField(i - 1);
      return KeyEventResult.handled;
    }
    final typed = _typed(event);
    if (typed != null) {
      _insert(i, typed);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// The character a key press types, when the grid puts it in itself: one printable character,
  /// no Ctrl, Alt or Meta held (those are shortcuts).
  ///
  /// The desktop engines send the text of a key the app leaves alone in a separate message, after
  /// the key event and to the field that had the connection then. When typing is fast that text
  /// comes after the next key's event: a Space that moves on to the next field drops the
  /// letters still on their way, and a Space that comes before a word's first letter finds the
  /// field empty. Taking the character from the key event keeps letters and Space in order.
  static String? _typed(KeyEvent event) {
    final ch = event.character;
    if (ch == null || ch.runes.length != 1 || ch.runes.first < 0x20 || ch.runes.first == 0x7f) return null;
    final k = HardwareKeyboard.instance;
    if (k.isControlPressed || k.isAltPressed || k.isMetaPressed) return null;
    return ch;
  }

  /// Puts [text] into field [i] at the cursor, over the selection, as the text input would.
  void _insert(int i, String text) {
    final c = entry.controllers[i];
    final v = c.value;
    final sel = v.selection.isValid ? v.selection : TextSelection.collapsed(offset: v.text.length);
    final next = v.text.replaceRange(sel.start, sel.end, text.toLowerCase());
    c.value = TextEditingValue(text: next, selection: TextSelection.collapsed(offset: sel.start + text.length));
    entry.changed(i, next);
  }

  Future<void> _paste(int i) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    entry.pasteInto(i, data?.text ?? '');
  }

  void _commit(int i) {
    entry.validate(i);
    _next(i);
  }

  void _next(int i) {
    if (i + 1 < PhraseEntry.max) {
      entry.focusField(i + 1);
    } else {
      entry.leave(i);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final ts = context.ts;
    final length = entry.length;
    return LayoutBuilder(
      builder: (context, box) {
        final cols = box.maxWidth < Lay.sm ? 2 : (box.maxWidth < Lay.md ? 3 : 4);
        final w = (box.maxWidth - (cols - 1) * Sp.x2) / cols;
        return Wrap(
          spacing: Sp.x2,
          runSpacing: Sp.x2,
          children: [
            for (var i = 0; i < PhraseEntry.max; i++)
              SizedBox(
                width: w,
                child: _Cell(
                  index: i,
                  entry: entry,
                  focused: entry.focus[i].hasFocus,
                  invalid: entry.invalid.contains(i),
                  unused: i >= length,
                  autofocus: widget.autofocus && i == 0,
                  semanticsId: i == 0 ? widget.firstId : null,
                  onPaste: () => _paste(i),
                  colors: c,
                  text: ts,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.index,
    required this.entry,
    required this.focused,
    required this.invalid,
    required this.unused,
    required this.autofocus,
    this.semanticsId,
    required this.onPaste,
    required this.colors,
    required this.text,
  });

  final int index;
  final PhraseEntry entry;
  final bool focused, invalid, unused, autofocus;
  final String? semanticsId;
  final VoidCallback onPaste;
  final DeskColors colors;
  final DeskText text;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final ts = text;
    final border = invalid
        ? c.risk
        : focused
        ? c.accent
        : c.line;
    final style = ts.mono(size: Fs.md);
    final controller = entry.controllers[index];
    final typed = controller.text;
    final suggestion = focused ? entry.suggestion(index) : null;
    final reduce = MediaQuery.of(context).disableAnimations;
    // macOS: the name sits on a group around the field (see fieldNameSemantics); the focused
    // field there is a native text field that does not take the label itself.
    final onMac = defaultTargetPlatform == TargetPlatform.macOS;
    return TrustId(semanticsId, child: Semantics(
      container: onMac,
      explicitChildNodes: onMac,
      label: context.l10n.deskOnbWordN(index + 1),
      child: Opacity(
        opacity: unused && !focused ? 0.45 : 1,
        child: AnimatedContainer(
          duration: reduce ? Duration.zero : Dur.fast,
          height: 40.u,
          padding: EdgeInsets.symmetric(horizontal: Sp.x3),
          decoration: BoxDecoration(
            color: c.s2,
            borderRadius: BorderRadius.circular(Rad.sm),
            border: Border.all(color: border),
            boxShadow: focused ? [BoxShadow(color: invalid ? c.riskSoft : c.accentSoft, spreadRadius: 2.u)] : null,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 20.u,
                child: Text('${index + 1}', textAlign: TextAlign.right, style: ts.mono(size: 11, color: invalid ? c.risk : c.faint)),
              ),
              SizedBox(width: Sp.x2),
              Expanded(
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    if (suggestion != null)
                      ExcludeSemantics(
                        child: IgnorePointer(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: typed, style: style.copyWith(color: Colors.transparent)),
                                TextSpan(text: suggestion.substring(typed.length), style: style.copyWith(color: c.faint)),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                          ),
                        ),
                      ),
                    // Ctrl+V and the menu's Paste read the clipboard themselves.
                    Actions(
                      actions: {
                        PasteTextIntent: CallbackAction<PasteTextIntent>(
                          onInvoke: (_) {
                            onPaste();
                            return null;
                          },
                        ),
                      },
                      child: TextField(
                        controller: controller,
                        selectionControls: desktopTextSelectionControls,
                        focusNode: entry.focus[index],
                        autofocus: autofocus,
                        // Fast typing puts letters into the next field before the focus gets
                        // there; selecting all on focus would let the next letter replace them.
                        selectAllOnFocus: false,
                        maxLines: 1,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.text,
                        autocorrect: false,
                        enableSuggestions: false,
                        inputFormatters: const [_WordFormatter()],
                        style: style,
                        cursorColor: c.accent,
                        decoration: const InputDecoration(isCollapsed: true, border: InputBorder.none, contentPadding: EdgeInsets.zero),
                        contextMenuBuilder: (context, state) => AdaptiveTextSelectionToolbar.buttonItems(
                          anchors: state.contextMenuAnchors,
                          buttonItems: [
                            for (final b in state.contextMenuButtonItems)
                              b.type == ContextMenuButtonType.paste
                                  ? b.copyWith(
                                      onPressed: () {
                                        state.hideToolbar();
                                        onPaste();
                                      },
                                    )
                                  : b,
                          ],
                        ),
                        onChanged: (v) => entry.changed(index, v),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}

/// Paste and Scan for a screen with a phrase grid: both put what they got into [phraseEntry].
/// Text with no word in it sets [nothingToPaste] instead, for the grid's status line.
mixin PhrasePaste<T extends StatefulWidget> on State<T> {
  PhraseEntry get phraseEntry;

  bool nothingToPaste = false;

  Future<void> pasteClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    takePhrase(data?.text ?? '');
  }

  /// Scan: a phrase code the camera read (or the dialog's paste) goes the Paste way.
  Future<void> scanPhrase() async {
    final r = await deskScanQr(context, title: context.l10n.scanQrTitle, hint: context.l10n.scanQrPhraseHint, phrase: true);
    if (r == null) return;
    takePhrase(r.scanText);
  }

  void takePhrase(String text) {
    if (!mounted) return;
    if (PhraseEntry.split(text).isEmpty) {
      setState(() => nothingToPaste = true);
      return;
    }
    nothingToPaste = false;
    phraseEntry.pasteAndFocus(text);
  }
}
