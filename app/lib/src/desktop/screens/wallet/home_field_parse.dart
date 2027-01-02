// SPDX-License-Identifier: Apache-2.0
/// Reads what is typed in Home's field: a name, an amount, an address or a payment code, in any
/// order and with the small words a person writes ("4 bt labs", "bt labs 4", "send 5 epic to bt
/// labs", "pay bt labs 5 for lunch", "request 5 from bt labs").
///
/// Two steps: the English reading first, and only what it cannot place is read as a sentence in the
/// reader's own language ([HomeWords], [_readSentence]). The second step takes nothing it is not
/// sure of: an unclear direction or amount is no reading, and two people who fit are both listed
/// with none chosen ([HomeRead.unsure]).
///
/// Pure Dart: the scan router and the recipient reader are handed in, so the tests run without a
/// wallet.
library;

import '../../../recipient.dart' show epic1Shaped, unwrapAddress;
import '../../../scan/scan_router.dart';
import '../../../send_route.dart' show RecipientInput, RecipientInputKind;
import '../../data/models.dart' show Contact;

/// What Enter opens.
enum HomeVerb { send, request }

/// What the field holds.
enum HomeKind {
  /// Nothing typed.
  blank,

  /// Nothing Send takes: no contact, no address, no code.
  none,

  /// An amount (or only a verb): Send or Request opens with it, the recipient still to pick.
  amount,

  /// One or more people (contacts, past recipients) the name stands for.
  person,

  /// An address of any kind, valid or not (the recipient says which).
  address,

  /// A payment link or request, a pairing link, a slate text or an epic1 link or code: all of it
  /// goes through Send's paste.
  code,
}

/// The small words Home's field knows, lower case: what sends, what requests, what stands before the
/// one paid and before the one asked, what starts the message and what means everything. English
/// always; [HomeWords.withLists] adds the interface language's own. A verb may be two words
/// ("poproś o"). A word in both [to] and [from] (Chinese "向") says no direction by itself.
class HomeWords {
  const HomeWords._(this.send, this.request, this.to, this.from, this.message, this.max, {this.declines = false});

  /// English in a sentence of any language.
  static const english = HomeWords._({'send', 'pay'}, {'request'}, {'to'}, {'from'}, {'for'}, {'max', 'all'});

  /// English as the first step reads it: "from" is dropped like "to" and a verb gives the
  /// direction; without one "from" asks ("5 from Anna").
  static const _first = HomeWords._({'send', 'pay'}, {'request'}, {'to', 'from'}, {}, {'for'}, {'max', 'all'});

  /// English with the words of comma-separated lists, as the translations hold them.
  factory HomeWords.withLists({required String send, required String request, required String to, required String from, required String message, required String max, bool declines = false}) {
    Set<String> of(Set<String> base, String list) => {...base, for (final w in list.split(',')) if (w.trim().isNotEmpty) w.trim().toLowerCase()};
    return HomeWords._(of(english.send, send), of(english.request, request), of(english.to, to), of(english.from, from), of(english.message, message), of(english.max, max), declines: declines);
  }

  final Set<String> send;
  final Set<String> request;
  final Set<String> to;
  final Set<String> from;
  final Set<String> message;
  final Set<String> max;

  /// Names change their endings after the small words (Polish, Russian): "do Marka" is Marek.
  final bool declines;

  /// Whether [low] is one of the words, a part of a verb of two words, or the unit.
  bool _small(String low) =>
      low == 'epic' || [to, from, message, max].any((s) => s.contains(low)) || [send, request].any((s) => s.contains(low) || s.any((v) => v.contains(' ') && v.split(' ').contains(low)));

  /// Every word, the longest first, to find them in a script written without spaces.
  List<String> get _longestFirst => [...send, ...request, ...to, ...from, ...message, ...max]..sort((a, b) => b.length.compareTo(a.length));
}

/// A contact, or an address paid before that no contact holds.
class HomePerson {
  const HomePerson.contact(Contact this.contact) : pastAddress = null, pastName = null;

  const HomePerson.past(String this.pastAddress, {this.pastName}) : contact = null;

  final Contact? contact;
  final String? pastAddress;
  final String? pastName;

  /// The name shown; a past recipient without a name shows its address.
  String get name => contact?.name ?? pastName ?? pastAddress ?? '';

  List<String> get addresses => contact?.addresses ?? [?pastAddress];

  bool get favourite => contact?.favourite ?? false;

  DateTime? get lastUsed => contact?.lastUsed;

  /// A stable id: the contact's, or the address of a past recipient.
  String get id => contact?.id ?? 'past:$pastAddress';
}

/// The amount typed: [text] as typed, or [max] for "max" and "all".
class HomeAmount {
  const HomeAmount(this.text, {this.max = false});

  final String text;
  final bool max;

  @override
  bool operator ==(Object other) => other is HomeAmount && other.text == text && other.max == max;

  @override
  int get hashCode => Object.hash(text, max);

  @override
  String toString() => max ? 'max' : text;
}

/// What Home's field holds and what Enter does with it.
class HomeRead {
  const HomeRead._(
    this.kind, {
    this.verb = HomeVerb.send,
    this.amount,
    this.message,
    this.matches = const [],
    this.address,
    this.recipient,
    this.code,
    this.classicRequest = false,
    this.wrongNetwork = false,
    this.query = '',
    this.nameStart = -1,
    this.nameEnd = -1,
    this.unsure = false,
    this.exact = false,
    this.typo = false,
    this._near = const [],
    this._split = false,
  });

  static const blank = HomeRead._(HomeKind.blank);

  final HomeKind kind;
  final HomeVerb verb;
  final HomeAmount? amount;

  /// The text after "for".
  final String? message;

  /// For [HomeKind.person]: the people the name fits, best first. Enter takes the chosen one.
  final List<HomePerson> matches;

  /// For [HomeKind.address]: the address as typed; [recipient] is how Send reads it.
  final String? address;
  final RecipientInput? recipient;

  /// For [HomeKind.code]: the whole text.
  final String? code;

  /// For [HomeKind.code]: the code is a classic payment request (`epic:<key>@<relay>?…`).
  final bool classicRequest;

  /// For [HomeKind.address]: the address is one of the other network (Floonet on mainnet).
  final bool wrongNetwork;

  /// For [HomeKind.none]: what was typed, trimmed.
  final String query;

  /// Where the name stands in the trimmed text (for Tab); -1 when there is none.
  final int nameStart;
  final int nameEnd;

  /// For [HomeKind.person]: the sentence fits these people in different ways ("5 do Anny": Anny
  /// Kowalska, or Anna), so Enter takes none until one is chosen.
  final bool unsure;

  /// For [HomeKind.person]: the first match has the very name or address typed.
  final bool exact;

  /// For [HomeKind.person]: the matches fit only as a typo.
  final bool typo;

  /// The matches that fit better than a typo (all of them for a [typo]).
  final List<HomePerson> _near;

  /// The sentence reads in two ways, each with its own people.
  final bool _split;

  /// [people] instead of the matches, with none of them chosen unless [sure].
  HomeRead _among(List<HomePerson> people, {bool sure = false}) =>
      HomeRead._(kind, verb: verb, amount: amount, message: message, matches: people, nameStart: nameStart, nameEnd: nameEnd, unsure: !sure, exact: sure && exact, near: people, split: !sure);

  /// Whether [other] pays or asks the same: direction, amount and message.
  bool _sameDeal(HomeRead other) => verb == other.verb && amount == other.amount && message == other.message;

  /// The same people with none of them chosen.
  HomeRead get _asking => HomeRead._(kind, verb: verb, amount: amount, message: message, matches: matches, nameStart: nameStart, nameEnd: nameEnd, unsure: true, near: matches, split: true);

  /// The person Enter takes when none is chosen: the first.
  HomePerson? get first => matches.isEmpty ? null : matches.first;

  @override
  String toString() => 'HomeRead($kind, $verb, amount: $amount, message: $message, matches: ${matches.map((p) => p.id)}${unsure ? ' unsure' : ''}, address: $address)';
}

final RegExp _token = RegExp(r'\S+');
final RegExp _digit = RegExp(r'\d');
final RegExp _ws = RegExp(r'\s+');
/// The end of an amount typed with spaces ("1 000,50"), no amount by itself.
final RegExp _groupEnd = RegExp(r'^0\d');
final RegExp _noDigit = RegExp(r'\D');
final RegExp _digits = RegExp(r'\d+');
/// An amount typed with spaces ("4 500", "1 000,50 epic"): never a contact called "4" and 500.
final RegExp _spacedFigure = RegExp(r'^\d{1,3}( \d{3})+([.,]\d+)?( ?epic)?$', caseSensitive: false);
/// The two sides of a space inside such an amount.
final RegExp _groupHead = RegExp(r'^\d{1,3}$');
final RegExp _groupTail = RegExp(r'^\d{3}([.,]\d*)?(epic)?$', caseSensitive: false);
/// A message that is an amount: a figure with nothing, its unit or a sign behind it, or one with
/// its unit anywhere ("5", "4 500 EPIC", "$5", "the 5 epic"). "2 pizzas" is none.
final RegExp _figureMessage = RegExp(r'^[^\p{L}\d]*\d[\d\s.,]*($|[^\p{L}\d\s])|\d\s*epic(?![a-z])', caseSensitive: false, unicode: true);
/// The same with a word behind the figure.
final RegExp _figureWord = RegExp(r'^[^\p{L}\d]*\d[\d\s.,]*(\p{L}[\p{L}\p{M}]*)', unicode: true);
/// The end of a name that says no "to" in Polish or Russian.
final RegExp _noDative = RegExp(r'[aąа]$', caseSensitive: false);
/// The last letter of a Polish or Russian name in another case.
final RegExp _caseEnd = RegExp(r'[aąeęioóuyjmаеёиоуыэюяйм]$');
final RegExp _comma = RegExp('[，。、]');
final RegExp _unpointed = RegExp(r'[^\s，。、]+');
final RegExp _invisible = RegExp(r'[\u200B\u200C\u200D\u2060\uFEFF\u00AD]');
final RegExp _amountShape = RegExp(r'^(\d[\d.,]*|[.,]\d[\d.,]*)$');
final RegExp _ipv4 = RegExp(r'^\d{1,3}(\.\d{1,3}){3}$');

/// Whether [t] is an amount as typed: digits with `.` or `,` ("4", "4.5", "4,5", ".5",
/// "1,000.5", "12."), never an IPv4 address ("192.168.1.5").
bool homeAmountShaped(String t) => _amountShape.hasMatch(t) && !_ipv4.hasMatch(t);

/// [typed] as the reader sees it: invisible characters dropped, trimmed. [HomeRead.nameStart]
/// and [HomeRead.nameEnd] index this text.
String homeClean(String typed) => typed.replaceAll(_invisible, '').trim();

class _Tok {
  const _Tok(this.text, this.start, this.end, {this.held = false});

  final String text;
  final int start;
  final int end;

  /// Part of a contact's name: never a small word or an amount.
  final bool held;

  String get low => held ? '' : text.toLowerCase();
}

/// An amount in one token: a number with a unit stuck on ("4epic"), "max" or "all".
HomeAmount? _amountOf(_Tok tok, HomeWords words) {
  if (tok.held) return null;
  final t = tok.text, low = tok.low;
  if (words.max.contains(low)) return const HomeAmount('', max: true);
  var n = t;
  if (n.length > 4 && low.endsWith('epic')) n = n.substring(0, n.length - 4);
  return homeAmountShaped(n) ? HomeAmount(n) : null;
}

bool _isUnit(_Tok t) => t.low == 'epic';
bool _isFiller(_Tok t, HomeWords words) => words.to.contains(t.low) || words.from.contains(t.low);

/// One cut of the words: an [amount] if one was found, and the words left for the name.
class _Cut {
  const _Cut(this.name, this.amount);

  final List<_Tok> name;
  final HomeAmount? amount;
}

List<_Tok> _dropFiller(List<_Tok> w, HomeWords words) => w.isNotEmpty && _isFiller(w.first, words) ? w.sublist(1) : w;

/// The ways to read [w] as a name and an amount: the words whole, an amount in front (with a
/// unit and "to" after it), an amount behind (with a unit after it), and "to" in front; in a
/// [sentence] also "to" in front with an amount behind.
List<_Cut> _cuts(List<_Tok> w, HomeWords words, {bool sentence = false}) {
  if (w.isEmpty) return const [];
  final out = <_Cut>[_Cut(w, null)];
  if (_isFiller(w.first, words) && w.length > 1) out.add(_Cut(w.sublist(1), null));
  final front = _amountOf(w.first, words);
  if (front != null) {
    final rest = w.sublist(1);
    // An amount alone, with its unit maybe: "4", "4 epic", "max".
    if (rest.isEmpty || (rest.length == 1 && _isUnit(rest.first) && !front.max)) {
      out.add(_Cut(const [], front));
    } else {
      // "4 epic bt labs" drops the unit; a contact called "Epic Fund" is the second try.
      if (_isUnit(rest.first) && !front.max && rest.length > 1) out.add(_Cut(_dropFiller(rest.sublist(1), words), front));
      out.add(_Cut(_dropFiller(rest, words), front));
    }
  }
  if (w.length > 1) {
    final back = _amountOf(w.last, words);
    if (back != null) {
      out.add(_Cut(w.sublist(0, w.length - 1), back));
    } else if (_isUnit(w.last) && w.length > 2) {
      final n = _amountOf(w[w.length - 2], words);
      if (n != null && !n.max) out.add(_Cut(w.sublist(0, w.length - 2), n));
    }
    // "to bt labs 4" in a sentence: the word in front is no part of the name, tried first.
    final behind = out.last;
    if (sentence && behind.amount != null && behind.name.length > 1 && behind.name.first == w.first && _isFiller(w.first, words)) {
      out.insert(out.length - 1, _Cut(behind.name.sublist(1), behind.amount));
    }
  }
  return out;
}

String _norm(String s) => s.toLowerCase().split(_ws).where((x) => x.isNotEmpty).join(' ');

/// Whether the squashed [q] is the initials of [words]: successive starts of successive words
/// ("bl", "btl" for "bt labs").
bool _initials(String q, List<String> words, [int w = 0]) {
  if (q.isEmpty) return true;
  for (var i = w; i < words.length; i++) {
    final word = words[i];
    for (var n = 1; n <= word.length && n <= q.length; n++) {
      if (word.startsWith(q.substring(0, n)) && _initials(q.substring(n), words, i + 1)) return true;
    }
  }
  return false;
}

/// One edit apart (insert, delete, change, swap of two neighbours).
bool _oneOff(String a, String b) {
  if (a == b) return true;
  if ((a.length - b.length).abs() > 1) return false;
  var i = 0;
  while (i < a.length && i < b.length && a[i] == b[i]) {
    i++;
  }
  if (a.length == b.length) {
    if (a.substring(i + 1) == b.substring(i + 1)) return true;
    return i + 1 < a.length && a[i] == b[i + 1] && a[i + 1] == b[i] && a.substring(i + 2) == b.substring(i + 2);
  }
  final (s, l) = a.length < b.length ? (a, b) : (b, a);
  return s.substring(i) == l.substring(i + 1);
}

/// Whether each of [words] fits a word of [name] of its own: "max max" is not Max Müller.
bool _each(List<String> words, List<String> name, bool Function(String word, String name) fits) {
  if (words.isEmpty) return true;
  if (words.length > name.length) return false;
  for (var i = 0; i < name.length; i++) {
    if (fits(words.first, name[i]) && _each(words.sublist(1), [...name]..removeAt(i), fits)) return true;
  }
  return false;
}

/// How well [p] fits the name [q]: 0 exact, 1 prefix, 2 each word starts a word, 3 each word
/// inside the name, 4 initials, 5 one typo, 6 the start of an address; null for no fit.
int? _fit(HomePerson p, String q) {
  final name = _norm(p.name);
  if (name.isEmpty && p.addresses.isEmpty) return null;
  final words = q.split(' ');
  final nameWords = name.split(' ');
  if (name == q) return 0;
  if (name.startsWith(q)) return 1;
  if (_each(words, nameWords, (w, n) => n.startsWith(w))) return 2;
  var rest = name;
  if (words.every((w) {
    final found = w.length >= 3 && rest.contains(w);
    if (found) rest = rest.replaceFirst(w, ' ');
    return found;
  })) {
    return 3;
  }
  final squashed = q.replaceAll(' ', '');
  // A number the name does not hold is no typo: "bt labs 1 000,50" is not "BT Labs" and 000,50.
  final stray = words.any((w) => homeAmountShaped(w) && !nameWords.any((n) => n.startsWith(w)));
  if (stray && words.length > 1) return null;
  if (squashed.length >= 2 && _initials(squashed, nameWords)) return 4;
  // Nor is another digit: "room 3" is not Room 4, and the 5 of "anna5" is an amount.
  bool digits(String n) => n.replaceAll(_noDigit, '') == squashed.replaceAll(_noDigit, '');
  if (squashed.length >= 4) {
    if (digits(name) && _oneOff(squashed, name.replaceAll(' ', ''))) return 5;
    if (words.length == 1 && nameWords.any((n) => n.length >= 4 && digits(n) && _oneOff(squashed, n))) return 5;
  }
  if (words.length == 1 && q.length >= 4 && p.addresses.any((a) => a.toLowerCase().startsWith(q))) return 6;
  return null;
}

/// Whether each word of [q] may be a word of [p]'s name in another case: the same start, all but
/// the last two letters ("marka" and Marek, "oli" and Ola, "anny kowalskiej" and Anna Kowalska).
/// A number has no case.
bool _declined(HomePerson p, String q) {
  bool same(String a, String b) {
    final short = a.length < b.length ? a.length : b.length;
    if (a == b) return true;
    if (short < 3 || (a.length - b.length).abs() > 2 || _digit.hasMatch(a)) return false;
    var n = 0;
    while (n < short && a[n] == b[n]) {
      n++;
    }
    return n >= 2 && n >= short - 2;
  }

  return _ended(p, q) || _each(q.split(' '), _norm(p.name).split(' '), same);
}

/// The endings of Polish and Russian names, without accents.
const _endings = {
  'a', 'i', 'y', 'e', 'o', 'u', 'owi', 'em', 'iem', 'ie', 'iej', 'ej', 'ego', 'iego', 'emu', 'iemu', 'ym', 'im', 'go', 'mu', 'm', 'om', 'ow', 'ami', 'ach', 'ich', 'ych', //
  'а', 'я', 'ы', 'и', 'е', 'у', 'ю', 'о', 'ой', 'ей', 'ою', 'ею', 'ом', 'ем', 'ым', 'им', 'ого', 'его', 'ому', 'ему', 'ую', 'юю', 'ью', 'ов', 'ев', 'ам', 'ям', 'ами', 'ями', 'ах', 'ях', 'ых', 'их',
};

/// What the last letters of a Polish name turn into before "-e": Monika, "Monice"; Marta, "Marcie".
const _softened = {'sł': 'sl', 'st': 'sci', 'zd': 'zdzi', 'ch': 'sz', 'k': 'c', 'g': 'dz', 'h': 'z', 'r': 'rz', 'ł': 'l', 't': 'ci', 'd': 'dzi'};

const _plain = {'ą': 'a', 'ć': 'c', 'ę': 'e', 'ł': 'l', 'ń': 'n', 'ó': 'o', 'ś': 's', 'ź': 'z', 'ż': 'z', 'ё': 'е', "'": '', '’': ''};

String _unaccented(String s) => s.split('').map((c) => _plain[c] ?? c).join();

/// Whether [typed] is the Polish or Russian name [name] in another case: one of its stems with an
/// ending ("mai" of Maja, "janowi" of Jan, "marka" of Marek, "льва" of Лев).
bool _caseOf(String typed, String name) {
  if (typed == name || name.length < 2 || _digit.hasMatch(name)) return false;
  const vowels = 'aąeęioóuyаеёиоуыэюя';
  final n = name.length, last = name[n - 1];
  final stems = <String>{name};
  if (last == 'я' || (n >= 3 && '$vowelsйьj'.contains(last))) stems.add(name.substring(0, n - 1));
  // Kowalska, Чайковский, Белая: the ending is two letters; of Maja the "j" goes too.
  if (n >= 4 && vowels.contains(name[n - 2]) && (last == 'й' || last == 'я')) stems.add(name.substring(0, n - 2));
  if (name.endsWith('ей')) stems.add('${name.substring(0, n - 2)}ь');
  // A vowel before the last letter may go: Marek, "Marka"; Niemiec, "Niemca"; Лев, "Льва".
  if (n >= 3 && !'$vowelsйь'.contains(last) && 'eеёо'.contains(name[n - 2])) {
    final head = name.substring(0, n - 2);
    stems.addAll([head + last, '$headь$last', if (head.endsWith('i')) head.substring(0, head.length - 1) + last]);
  }
  final t = _unaccented(typed);
  for (final s in stems) {
    final plain = _unaccented(s);
    if (t.startsWith(plain) && _endings.contains(t.substring(plain.length))) return true;
    for (final MapEntry(:key, :value) in _softened.entries) {
      if (s.length > key.length && s.endsWith(key) && t == '${_unaccented(s.substring(0, s.length - key.length))}${value}e') return true;
    }
    // Kasia, "do Kasi"; Maja, "do Mai".
    if (s.length < n && (s.endsWith('i') && t == plain || s.endsWith('j') && t == '${_unaccented(s.substring(0, s.length - 1))}i')) return true;
  }
  return false;
}

/// Whether [q] may be words of [p]'s name with an ending: "kamila" is Kamila, or Kamil in "do Kamila".
bool _ended(HomePerson p, String q) {
  bool same(String typed, String name) {
    final n = name.length, more = typed.length - n;
    if (typed == name || _caseOf(typed, name)) return true;
    if (!_caseEnd.hasMatch(typed)) return false;
    if (n == 2) return more == 1 && typed.startsWith(name);
    if (n < 3 || more > 2) return false;
    if (more >= 0 && typed.startsWith(name.substring(0, n - 1))) return true;
    // The last vowel may go: Mirek, "do Mirka"; Aleksander, "do Aleksandra".
    return n >= 4 && more >= 0 && 'eеёо'.contains(name[n - 2]) && typed.startsWith(name.substring(0, n - 2) + name[n - 1]);
  }

  final words = q.split(' '), name = _norm(p.name).split(' ');
  return !words.every(name.contains) && _each(words, name, (w, n) => w == n || (!_digit.hasMatch(w) && same(w, n)));
}

/// Whether [p]'s name holds a number that [q] does not: "room" for Room 4.
bool _unsaidNumber(HomePerson p, String q) {
  if (p.contact == null && p.pastName == null) return false;
  final said = {for (final m in _digits.allMatches(q)) m.group(0)};
  return _digits.allMatches(p.name).any((m) => !said.contains(m.group(0)));
}

/// Whether the message [msg] is an amount by itself, or one and a contact ("5 Anna"): with "max"
/// in front of it that is two.
bool _figureFirst(String msg, List<HomePerson> people, HomeWords words) {
  if (_figureMessage.hasMatch(msg)) return true;
  final found = _figureWord.firstMatch(msg);
  if (found == null) return false;
  final word = found.group(1)!.toLowerCase();
  return words._small(word) || words._longestFirst.any((w) => _unspaced.hasMatch(w) && word.startsWith(w)) || _named(people, word).isNotEmpty;
}

/// Whether the words of [q] start words of [p]'s name, in that order.
bool _inOrder(HomePerson p, String q) {
  final name = _norm(p.name).split(' ');
  var at = 0;
  for (final w in q.split(' ')) {
    final i = name.indexWhere((n) => n.startsWith(w), at);
    if (i < 0) return false;
    at = i + 1;
  }
  return true;
}

/// The people [q] names, best first: by fit, then favourites, then last used, then name. A typo
/// only counts when nothing fits better, or [typos] too; [declined] takes another case of a name
/// for a typo.
List<HomePerson> _named(List<HomePerson> all, String q, {bool typos = false, bool declined = false}) {
  final key = _norm(q);
  if (key.isEmpty) return const [];
  final fits = <HomePerson, int>{};
  for (final p in all) {
    final f = _fit(p, key) ?? (declined && _declined(p, key) ? 5 : null);
    if (f != null) fits[p] = f;
  }
  final best = fits.values.isEmpty ? 0 : fits.values.reduce((a, b) => a < b ? a : b);
  if (best == 5) {
    fits.removeWhere((_, f) => f != 5);
  } else if (!typos) {
    fits.removeWhere((_, f) => f == 5);
  }
  final hits = fits.keys.toList()
    ..sort((a, b) {
      final f = fits[a]!.compareTo(fits[b]!);
      if (f != 0) return f;
      if (a.favourite != b.favourite) return a.favourite ? -1 : 1;
      final la = a.lastUsed, lb = b.lastUsed;
      if (la != null || lb != null) {
        if (la == null) return 1;
        if (lb == null) return -1;
        final t = lb.compareTo(la);
        if (t != 0) return t;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
  return hits;
}

/// The person whose address is [text] (a contact's own address wins over a past one).
HomePerson? _byAddress(List<HomePerson> all, String text) {
  final t = text.trim();
  HomePerson? past;
  for (final p in all) {
    if (p.addresses.any((a) => a == t)) {
      if (p.contact != null) return p;
      past ??= p;
    }
  }
  return past;
}

/// The address as Send holds it: cleaned when it is one, as typed otherwise.
String _clean(RecipientInput r, String typed) => r.isAddress && r.address.isNotEmpty ? r.address : typed;

bool _isAddress(String word, RecipientInput Function(String) read) {
  if (homeAmountShaped(word)) return false;
  if (epic1Shaped(word)) return true;
  return switch (read(word).kind) {
    RecipientInputKind.empty || RecipientInputKind.text || RecipientInputKind.slate => false,
    _ => true,
  };
}

/// The verb [w] has at [at] and how many words it is, the longest first ("poproś o" before
/// "poproś"); null for none.
(HomeVerb, int)? _verbAt(List<_Tok> w, int at, HomeWords words) {
  for (var n = 2; n > 0; n--) {
    if (at + n > w.length) continue;
    final t = [for (var i = at; i < at + n; i++) w[i].low].join(' ');
    if (words.request.contains(t)) return (HomeVerb.request, n);
    if (words.send.contains(t)) return (HomeVerb.send, n);
  }
  return null;
}

/// Chinese and Thai, which are written without spaces between words.
final RegExp _unspaced = RegExp(r'[\u0E00-\u0E7F\u3400-\u9FFF]+');

/// A host name whose last part is Latin and Chinese or Thai at once.
final RegExp _mixedEnd = RegExp(r'^(?:[^/]*://)?[^/]*\.[^/.:]*(?:[A-Za-z][\u0E00-\u0E7F\u3400-\u9FFF]|[\u0E00-\u0E7F\u3400-\u9FFF][A-Za-z])[^/.]*(?:/|$)');

/// [all] with each Chinese or Thai run cut from what stands beside it ("发5给安娜") and into the
/// known words it holds. Anything else stays whole, so an address or an amount is never cut. The
/// pieces keep their places, so a name cut by chance is read as it was typed. With [names] a
/// contact's name, or its first two letters or more, stays whole ("付明" holds the verb "付").
List<_Tok> _cutUnspaced(List<_Tok> all, HomeWords words, {List<String> names = const []}) {
  final known = words._longestFirst;
  final out = <_Tok>[];
  void add(_Tok t, int from, int to, {bool held = false}) {
    if (to > from) out.add(_Tok(t.text.substring(from, to), t.start + from, t.start + to, held: held));
  }

  for (final t in all) {
    var at = 0;
    // What follows a slash is an address's path ("https://pay.example.net/支付"), never a word.
    // After "https://" only the end of the host name is cut: "https://pay.example.net用于午餐".
    final scheme = t.text.indexOf('://');
    final host = scheme < 0 ? 0 : scheme + 3;
    final slash = t.text.indexOf('/', host);
    bool free(Match r) =>
        slash >= 0 && r.start >= slash ? false : scheme < 0 || r.start < scheme || (r.start > host && r.end == t.text.length && t.text[r.start - 1] != '.');
    for (final run in _unspaced.allMatches(t.text).where(free)) {
      add(t, at, run.start);
      var from = run.start;
      var i = run.start;
      while (i < run.end) {
        final word = known.where((k) => t.text.startsWith(k, i) && i + k.length <= run.end).firstOrNull?.length ?? 0;
        var name = 0;
        for (final n in names) {
          var k = 0;
          while (k < n.length && i + k < run.end && n[k] == t.text[i + k]) {
            k++;
          }
          // The start of a name counts when it is longer than the small word there ("จา" of a name
          // is not the start of "จาก") and nothing but a small word follows.
          bool ends() => i + k == run.end || known.any((w) => t.text.startsWith(w, i + k));
          if (k > name && (k == n.length || (k >= 2 && k > word && ends()))) name = k;
        }
        final n = name > 0 ? name : word;
        if (n == 0) {
          i++;
          continue;
        }
        add(t, from, i);
        add(t, i, i + n, held: name > 0);
        i += n;
        from = i;
      }
      add(t, from, run.end);
      at = run.end;
    }
    add(t, at, t.text.length);
  }
  return out;
}

/// [all] with the words that make up a contact's whole name joined, the longest name first.
List<_Tok> _holdNames(List<_Tok> all, String text, List<String> names) {
  final known = {for (final n in names) _norm(n)};
  final most = known.fold(0, (m, n) => n.split(' ').length > m ? n.split(' ').length : m);
  final out = [...all];
  for (var n = most; n > 0; n--) {
    for (var i = 0; i + n <= out.length; i++) {
      final part = out.sublist(i, i + n);
      if (part.any((t) => t.held) || !known.contains(_norm(text.substring(part.first.start, part.last.end)))) continue;
      out.replaceRange(i, i + n, [_Tok(text.substring(part.first.start, part.last.end), part.first.start, part.last.end, held: true)]);
    }
  }
  return out;
}

/// The last look at what was read, whichever step read it: what the sentence does not clearly say is
/// not filled.
///
/// 1. Everything ("max") and a figure after the message's word are two amounts: no reading.
/// 2. Two figures that may be one typed with spaces are only a name and an amount when the name is
///    typed in whole words, and reads as nobody else's without its figure. A figure beside verbs and
///    small words alone is no name.
/// 3. Words that start a contact's name are not an amount: that contact is listed, no amount filled.
/// 4. A name made only of the sentence's own words ("5 pay", PayPal) chooses nobody.
HomeRead _checked(HomeRead r, String text, List<_Tok> all, List<HomePerson> people, HomeWords words) {
  if (r.kind != HomeKind.person && r.kind != HomeKind.amount && r.kind != HomeKind.address) return r;
  final none = HomeRead._(HomeKind.none, query: text);
  final toks = r.kind == HomeKind.address ? all : _cutUnspaced([for (final m in _unpointed.allMatches(text)) _Tok(m.group(0)!, m.start, m.end)], words);
  bool figure(_Tok t) => !(_amountOf(t, words)?.max ?? true);
  bool small(_Tok t) => figure(t) || words._small(t.low);
  final name = r.kind == HomeKind.person ? [for (final t in toks) if (t.start >= r.nameStart && t.end <= r.nameEnd) t] : const <_Tok>[];
  final own = name.any((t) => !small(t));
  final message = toks.indexWhere((t) => words.message.contains(t.low), 1);

  // 1.
  final everything = toks.indexWhere((t) => words.max.contains(t.low) && !(r.exact && own && name.contains(t)));
  for (final (i, t) in toks.indexed) {
    if (everything < 0 || i <= everything || !words.message.contains(t.low) || !_figureFirst(text.substring(t.end), people, words)) continue;
    // "5 to Max for 2024" has its amount before the message.
    if (r.amount == null || r.amount!.max || !toks.take(i).any(figure)) return none;
  }
  if (r.kind == HomeKind.address) return r;

  // 2.
  if (name.any(figure)) {
    // "berg给500" is no typo of Berg 500.
    if (r.typo && name.any((t) => !figure(t) && small(t))) return none;
    final first = toks.indexOf(name.first), last = toks.indexOf(name.last);
    if (!own) {
      if (r.amount == null) return r._asking;
      if (!r.exact || first == 0 || !_isFiller(toks[first - 1], words)) return none;
    }
    bool group(int i) => i >= 0 && i + 1 < toks.length && _groupHead.hasMatch(toks[i].text) && _groupTail.hasMatch(toks[i + 1].text);
    if (r.amount != null && (group(first - 1) || (!own && group(last)))) return none;
    if (r.amount != null && group(last)) {
      final typed = _norm(text.substring(r.nameStart, r.nameEnd)).split(' ');
      final rest = text.substring(r.nameStart, name.last.start);
      if (!r.matches.every((p) => typed.every(_norm(p.name).split(' ').contains)) || _named(people, rest).any((p) => !r.matches.contains(p))) return none;
    }
  }

  // 3.
  if (r.amount != null) {
    var head = message < 0 || message == toks.length - 1 ? toks : toks.sublist(0, message);
    final typed = <(HomeVerb, int, int)>{};
    void add(HomeVerb v, List<_Tok> w) {
      if (w.length > 1) typed.add((v, w.first.start, w.last.end));
    }

    add(HomeVerb.send, toks);
    add(HomeVerb.send, head);
    if (_verbAt(head, 0, words) case (final v, final n)?) {
      add(v, toks.sublist(n));
      add(v, head = head.sublist(n));
    }
    if (head.isNotEmpty && _isFiller(head.first, words)) add(_said(null, head.first.low, words) ?? r.verb, head.sublist(1));
    for (final n in [1, 2]) {
      if (head.length <= n) continue;
      if (_verbAt(head, head.length - n, words) case (final v, final long)? when long == n) add(v, head.sublist(0, head.length - n));
    }
    for (final (v, start, end) in typed) {
      final q = _norm(text.substring(start, end));
      final figures = [for (final m in _digits.allMatches(q)) m.group(0)];
      final fits = people.where((p) {
        if (p.contact == null && p.pastName == null) return false;
        final of = [for (final m in _digits.allMatches(p.name)) m.group(0)];
        return figures.every(of.contains) && _inOrder(p, q);
      }).toList();
      if (fits.isEmpty) continue;
      final matches = [...fits, ...r.matches.where((p) => !fits.contains(p))];
      return HomeRead._(HomeKind.person, verb: v, message: r.message, matches: matches, nameStart: start, nameEnd: end, unsure: true, near: matches, split: true);
    }
  }

  // 4.
  if (r.kind == HomeKind.person && !own && !(r.unsure && (r.message == null || r.amount != null))) {
    bool whole(_Tok t) => figure(t) || (words.max.contains(t.low) && _norm(r.first!.name).split(' ').contains(t.low));
    if (r.exact && r.message != null && r.amount == null && name.any((t) => words.max.contains(t.low))) return r._asking;
    // "from for lunch" says nobody and no amount.
    if (!r.exact && r.message != null && r.amount == null) return none;
    if (!r.exact && r.amount != null && !name.every(whole)) return r._asking;
  }
  return r;
}

/// The letters and the figures of a text, each run by itself: "anna5" is "anna" and "5".
final RegExp _run = RegExp(r'[\p{L}\p{M}]+|\d+', unicode: true);

List<String> _runs(String s) => [for (final m in _run.allMatches(s.toLowerCase())) m.group(0)!];

/// Whether the word [typed] may be the word [name] of a contact, its start, a part or another case
/// of it. Generous: it only ever costs a question ([_asked]), and nothing is matched by it.
bool _alike(String typed, String name) {
  if (typed == name) return true;
  if (_digit.hasMatch(typed) || _digit.hasMatch(name)) return false;
  final a = _unaccented(typed), b = _unaccented(name);
  final (short, long) = a.length < b.length ? (a, b) : (b, a);
  if (_unspaced.hasMatch(short)) return long.contains(short) || [for (var i = 0; i + 2 <= short.length; i++) short.substring(i, i + 2)].any(long.contains);
  var n = 0;
  while (n < short.length && a[n] == b[n]) {
    n++;
  }
  if (n >= 3 || (n == 2 && short.length <= 4 && long.length - short.length <= 3)) return true;
  return (short.length >= 3 && long.contains(short)) || (short.length >= 4 && _oneOff(a, b)) || _caseOf(typed, name) || _caseOf(name, typed);
}

/// The last filter: [r] as it is, or the same with nobody chosen. It never changes the person in
/// front, the direction or the message, and never fills anything. A person filled is asked for when
///
/// a. another contact shares a word with the sentence: those contacts are listed too;
/// b. a figure or the word for everything may belong to a contact's name: no amount is filled;
/// c. the name is a single character beside a verb ("支付5", 支).
HomeRead _asked(HomeRead r, String text, List<HomePerson> people, HomeWords words) {
  if (r.kind != HomeKind.person || r.unsure) return r;
  final first = r.first!;
  final span = text.substring(r.nameStart, r.nameEnd);
  // The letters of an address are no words.
  final address = unwrapAddress(span).toLowerCase();
  final said = first.addresses.any((a) => a.toLowerCase().startsWith(address)) ? text.replaceRange(r.nameStart, r.nameEnd, ' ') : text;
  final typed = {for (final t in _cutUnspaced([for (final m in _unpointed.allMatches(said)) _Tok(m.group(0)!, m.start, m.end)], words)) ..._runs(t.text)};
  final names = {for (final p in people) if (p.contact != null || p.pastName != null) p: _runs(p.name)};

  // a. A small word of the sentence is only shared as a whole word.
  bool shares(HomePerson p) => names[p]?.any((n) => typed.any((t) => t == n || (!words._small(t) && _alike(t, n)))) ?? false;
  final others = [for (final p in people) if (p != first && !r.matches.contains(p) && shares(p)) p];

  // b. The figure of a contact's whole name, with no amount beside it, is that name's ("room 4").
  final rest = r.exact && r.amount == null ? _runs(said == text ? text.replaceRange(r.nameStart, r.nameEnd, ' ') : said).toSet() : typed;
  final every = {for (final t in rest) if (words.max.contains(t)) t};
  final figure = names.values.any((of) => of.any((n) => (_digit.hasMatch(n) && rest.contains(n)) || every.any((t) => n.startsWith(t) || (n.length >= 3 && t.startsWith(n)))));

  // c.
  final verbs = [...words.send, ...words.request];
  final before = text.substring(0, r.nameStart).trimRight().toLowerCase(), after = text.substring(r.nameEnd).trimLeft().toLowerCase();
  final lone = span.runes.length == 1 && verbs.any((v) => before.endsWith(v) || after.startsWith(v));

  if (!figure && !lone && others.isEmpty && r.matches.length < 2) return r;
  final all = [...r.matches, ...others];
  return HomeRead._(HomeKind.person, verb: r.verb, amount: figure ? null : r.amount, message: r.message, matches: all, nameStart: r.nameStart, nameEnd: r.nameEnd, unsure: true, near: all, split: true);
}

/// Reads [typed]. [classify] is the scan router (with the wallet's address check), [read] Send's
/// recipient reader (an address is what Send's To calls one). [people] are the contacts and
/// past recipients; [words] the small words of the reader's language.
HomeRead readHomeField(
  String typed, {
  required List<HomePerson> people,
  required ScannedCode Function(String text) classify,
  required RecipientInput Function(String text) read,
  HomeWords words = HomeWords.english,
}) => _asked(readHomeFieldUnasked(typed, people: people, classify: classify, read: read, words: words), homeClean(typed), people, words);

/// [readHomeField] before its last filter; only the tests read it, to compare the two.
HomeRead readHomeFieldUnasked(
  String typed, {
  required List<HomePerson> people,
  required ScannedCode Function(String text) classify,
  required RecipientInput Function(String text) read,
  HomeWords words = HomeWords.english,
}) {
  final text = homeClean(typed);
  if (text.isEmpty) return HomeRead.blank;
  // A recovery phrase is never handed on, nor echoed.
  if (looksLikeRecoveryPhrase(text)) return const HomeRead._(HomeKind.none);

  final all = [for (final m in _token.allMatches(text)) _Tok(m.group(0)!, m.start, m.end)];
  return _checked(_readBoth(text, all, people, classify, read, words), text, all, people, words);
}

/// The two steps, and which of their readings stands.
HomeRead _readBoth(String text, List<_Tok> all, List<HomePerson> people, ScannedCode Function(String) classify, RecipientInput Function(String) read, HomeWords words) {
  final first = _readFirst(text, all, people, classify, read);
  final glued = _glued(first, text);
  // "send 5 to Kamila" in Polish may be Kamil, as "do Kamila" may. Without a small word in front
  // or a verb the whole name of a contact is that contact, unless it ends as "to" somebody else
  // does: "5 Mai" is for Maja too, "5 Kamila" not for Kamil ("Kamilowi").
  final cased = first.exact && words.declines &&
      (!_noDative.hasMatch(text.substring(first.nameStart, first.nameEnd)) || all.any((t) => t.start < first.nameStart && (_isFiller(t, HomeWords._first) || _verbAt([t], 0, HomeWords._first) != null)));
  if (first.kind != HomeKind.none && !glued && !cased && (first.kind != HomeKind.person || first.exact)) return first;

  final own = _readSentence(text, all, people, classify, read, words);
  if (cased) {
    if (own != null && own.unsure && own._sameDeal(first)) return own;
    final key = _norm(text.substring(first.nameStart, first.nameEnd));
    final other = [for (final p in people) if (!first.matches.contains(p) && _ended(p, key)) p];
    return other.isEmpty ? first : first._among([...first.matches, ...other]);
  }
  final none = HomeRead._(HomeKind.none, query: text);
  if (own != null && _runsOn(own, text)) return none;
  if (first.kind == HomeKind.none) return own ?? first;
  if (glued) {
    if (_runsOn(first, text)) return own ?? none;
    // "ขอ5จากpay.example.net" is one host name too: with an amount in it, it is a sentence.
    // Without one the two cannot be told apart ("https://" in front makes it an address).
    // "5 向pay.example.net" has an amount and no clear direction: no reading.
    if (own?.kind == HomeKind.none && !text.contains('://') && _cutUnspaced(all, words).any((t) => homeAmountShaped(t.text))) return none;
    if (own == null || own.kind == HomeKind.none || own.address == first.address) return first;
    return own.amount != null ? own : none;
  }
  if (first.typo) {
    // One letter off may be a small word: "从 Anna" is no typo of Anna, it asks her. What the
    // sentence says goes first, and where it says nothing clear there is no reading.
    if (own?.kind == HomeKind.person || own?.kind == HomeKind.address) {
      // One person and no small word between: as the first step has it ("bt labz 5").
      final same = own!.matches.length == 1 && own.nameStart == first.nameStart && own.nameEnd == first.nameEnd && own._sameDeal(first);
      return same && own.matches.first == first.matches.first ? first : own;
    }
    // "fordere 5" is no typo of Forder.
    if (own?.kind == HomeKind.amount) return own!;
    return own?.kind == HomeKind.none || _startsSmall(text.substring(first.nameStart), words) ? none : first;
  }
  if (own?.kind == HomeKind.none) return none;
  // "5 von", on the way to a name: Yvonne is not meant. "ขอ 5" asks, whoever's name starts so.
  // "sende 5" and "sende max" are amounts, not for Sender nor Max Sender. One word, "sende" or
  // "все", may start a name.
  final said = text.substring(first.nameStart, first.nameEnd).toLowerCase();
  final figure = own?.amount != null && (!own!.amount!.max || first.amount != null);
  if (own != null && own.kind == HomeKind.amount && (figure || _ws.hasMatch(text) || own.verb != first.verb || words.to.contains(said) || words.from.contains(said))) return own;
  if (own == null || own.kind != HomeKind.person) return first;

  // Both read a name, and the one typed is no contact's whole name ("5 von Anna": Anna von Berg,
  // or Anna asked). Two deals are no reading; one deal with other people is a choice.
  final sameName = own.nameStart == first.nameStart && own.nameEnd == first.nameEnd;
  if (!own._sameDeal(first)) return sameName ? first : none;
  // "5 Оле" starts Олег and is Оля in another case: both are listed, with or without "для".
  final key = _norm(said);
  // So may the start of one name be another in its case: "5 Mai" is Maik or Maja.
  bool whole(HomePerson p) => key.split(' ').every(_norm(p.name).split(' ').contains);
  if (words.declines && own.unsure && own.matches.any((p) => p != first.first && (_ended(p, key) || (!whole(first.first!) && !whole(p) && _declined(p, key))))) {
    return own._among([...own.matches, ...first.matches.where((p) => !own.matches.contains(p))]);
  }
  final theirs = sameName ? own._near : own.matches;
  if (first.matches.every(theirs.contains)) return sameName ? own._among(theirs, sure: !first.unsure && !own._split) : own;
  return first._among([...first.matches, ...theirs.where((p) => !first.matches.contains(p))]);
}

/// Whether [name] starts with a word that stands before a name, alone or, in Chinese and Thai,
/// written together with it.
bool _startsSmall(String name, HomeWords words) {
  final low = name.toLowerCase();
  final word = low.split(_ws).first;
  return [...words.to, ...words.from].any((w) => word == w || (_unspaced.hasMatch(w) && low.startsWith(w)));
}

/// Whether [r] is an address typed with Chinese or Thai in it: a host name may hold them, and so
/// does a sentence written without spaces.
bool _glued(HomeRead r, String text) =>
    r.kind == HomeKind.address && _unspaced.hasMatch(r.nameStart < 0 ? text : text.substring(r.nameStart, r.nameEnd));

/// Whether the address of [r] runs on into the sentence: no host name ends in "net用于午餐".
bool _runsOn(HomeRead r, String text) => r.kind == HomeKind.address && _mixedEnd.hasMatch(r.nameStart < 0 ? text : text.substring(r.nameStart, r.nameEnd));

/// The first step: a name, an amount, an address or a code with the English words around it.
HomeRead _readFirst(String text, List<_Tok> all, List<HomePerson> people, ScannedCode Function(String) classify, RecipientInput Function(String) read) {
  const words = HomeWords._first;
  var verb = HomeVerb.send;
  var body = all;
  if (_verbAt(all, 0, words) case (final v, final n)?) {
    verb = v;
    body = all.sublist(n);
  }

  // A code: the whole text (after a verb), by the scan router.
  final code = _readCode(text, verb, body, people, classify, read);
  if (code != null) return code;

  if (body.isEmpty) {
    // A verb alone opens that screen empty, unless a contact has that very name.
    final same = _named(people, text).where((p) => _norm(p.name) == _norm(text)).toList();
    if (same.isNotEmpty) return HomeRead._(HomeKind.person, matches: same, nameStart: 0, nameEnd: text.length, exact: true);
    return HomeRead._(HomeKind.amount, verb: verb);
  }

  // The readings, best first: after the verb or whole, with or without the text after "for".
  final variants = <_Variant>[];
  void variant(HomeVerb? v, List<_Tok> w) {
    final f = w.indexWhere((t) => words.message.contains(t.low));
    if (f > 0 && f < w.length - 1) variants.add((v, w.sublist(0, f), text.substring(w[f + 1].start).trim()));
    variants.add((v, w, null));
  }

  variant(body.length == all.length ? null : verb, body);
  if (body.length != all.length) variant(HomeVerb.send, all);
  return _readVariants(text, variants, people, read, words) ?? HomeRead._(HomeKind.none, verb: verb, query: text);
}

/// The text after the verb as a code or an address by itself; null when it is neither.
HomeRead? _readCode(String text, HomeVerb verb, List<_Tok> body, List<HomePerson> people, ScannedCode Function(String) classify, RecipientInput Function(String) read) {
  final codeText = unwrapAddress(body.isEmpty ? text : text.substring(body.first.start));
  final scanned = classify(codeText);
  switch (scanned) {
    case PaymentRequest():
      return HomeRead._(HomeKind.code, verb: verb, code: codeText, classicRequest: true);
    case PairingLink() || SlateText() || SlateFrames():
      return HomeRead._(HomeKind.code, verb: verb, code: codeText);
    case ScannedAddress() || WrongNetwork():
      // A number is no address ("4.5" reads as a host); the words take it as an amount.
      if (body.length == 1 && homeAmountShaped(codeText)) return null;
      final known = _byAddress(people, codeText);
      if (known != null) {
        return HomeRead._(HomeKind.person, verb: verb, matches: [known], nameStart: body.isEmpty ? 0 : body.first.start, nameEnd: text.length, exact: true);
      }
      final r = read(codeText);
      return HomeRead._(HomeKind.address, verb: verb, address: _clean(r, codeText), recipient: r, wrongNetwork: scanned is WrongNetwork);
    default:
      return body.length == 1 && epic1Shaped(codeText) ? HomeRead._(HomeKind.code, verb: verb, code: codeText) : null;
  }
}

/// The second step: [text] as a sentence with [words]. It is cut in up to four ways: by its
/// spaces, and Chinese and Thai into their words, each with the contacts' names held together and
/// without. Null when none of them reads; [HomeKind.none] when they disagree on the direction, the
/// amount or the address.
HomeRead? _readSentence(
  String text,
  List<_Tok> all,
  List<HomePerson> people,
  ScannedCode Function(String) classify,
  RecipientInput Function(String) read,
  HomeWords words,
) {
  // "给Anna发5，用于午餐": the comma is no part of the amount.
  // In an address's path it may be: only a message after it ends the address.
  final path = RegExp(r'[^\s/]/[^\s/]*[，。、](\S*)').firstMatch(text)?.group(1);
  if (_comma.hasMatch(text) && (path == null || words.message.any(path.startsWith))) all = [for (final m in _unpointed.allMatches(text)) _Tok(m.group(0)!, m.start, m.end)];
  // After a verb: a code. Nobody is asked to pay one, so a request for it is no reading.
  if (_verbAt(all, 0, words) case (final v, final n)? when n < all.length) {
    final code = _readCode(text, v, all.sublist(n), people, classify, read);
    if (code != null) return code.kind == HomeKind.code && v == HomeVerb.request ? null : code;
  }
  final names = [for (final p in people) if (p.name.isNotEmpty) p.name];
  final cuts = [_holdNames(all, text, names), all];
  if (_unspaced.hasMatch(text)) {
    // The words of a name are held too, but one that is a small word by itself ("David 付").
    final small = words._longestFirst.toSet();
    final parts = {...names, for (final n in names) ...n.split(_ws).where((w) => _unspaced.hasMatch(w) && !small.contains(w))};
    cuts
      ..add(_holdNames(_cutUnspaced(all, words, names: parts.toList()), text, names))
      ..add(_cutUnspaced(all, words));
  }
  HomeRead? best;
  for (final (i, w) in cuts.indexed) {
    final r = _readCut(text, w, people, read, words, spaced: i < 2);
    if (r == null) continue;
    if (r.kind == HomeKind.none) {
      // A contact typed by its whole name stands, whatever its letters say when cut.
      if (best?.exact ?? false) continue;
      return HomeRead._(HomeKind.none, query: text);
    }
    // A host name with a small word in it, or a typo, gives way to a cut that needs neither.
    final weak = _glued(r, text) || r.typo;
    final was = best != null && (_glued(best, text) || best.typo);
    if (best != null && weak && !was) continue;
    if (best == null || (was && !weak)) {
      best = r;
      // "5 给 付明", "转付明5": a contact's whole name after "to" or beside a verb is that contact,
      // whatever words it holds. "向伟请求5" is Xiang Wei or asks Wei: that is left to the other cuts.
      final at = w.indexWhere((t) => t.start == r.nameStart);
      // The message is not searched: "付房租" in it holds a verb too.
      final end = w.indexWhere((t) => words.message.contains(t.low), 1);
      bool verb(_Tok t) => words.send.contains(t.low) || words.request.contains(t.low);
      if (r.exact && ((at > 0 && _isFiller(w[at - 1], words)) || (!_startsSmall(w[at < 0 ? 0 : at].text, words) && w.take(end < 0 ? w.length : end).any(verb)))) return r;
      continue;
    }
    if (r.verb != best.verb || r.amount != best.amount || r.address != best.address) return HomeRead._(HomeKind.none, query: text);
    if (r.kind != HomeKind.person || best.kind != HomeKind.person || r.message != best.message) continue;
    final more = r.matches.where((p) => !best!.matches.contains(p)).toList();
    if (more.isNotEmpty) best = best._among([...best.matches, ...more]);
  }
  return best;
}

/// One cut of a sentence: its verb (in front, before the message, or the last word: "5 von Anna
/// für Pizza anfordern"), its message, then the name and the amount.
HomeRead? _readCut(String text, List<_Tok> all, List<HomePerson> people, RecipientInput Function(String) read, HomeWords words, {required bool spaced}) {
  int messageAt(List<_Tok> w) {
    final f = w.indexWhere((t) => words.message.contains(t.low));
    return f > 0 && f < w.length - 1 ? f : -1;
  }

  // The verb is never looked for in the message, where any word may stand.
  final f = messageAt(all);
  HomeVerb? verb;
  var at = -1, long = 0;
  for (var i = 0; i < (f < 0 ? all.length : f); i++) {
    final found = _verbAt(all, i, words);
    if (found == null) continue;
    if (verb != null && found.$1 != verb) return _refused;
    if (verb == null) (verb, long, at) = (found.$1, found.$2, i);
    i += found.$2 - 1;
  }
  if (verb == null && f >= 0 && spaced && all.length - 1 > f + 1 && !_unspaced.hasMatch(all.last.text)) {
    // No English or Chinese verb stands last ("anna 5 for the lunch request").
    final last = _verbAt(all, all.length - 1, words);
    if (last != null && _verbAt(all, all.length - 1, HomeWords.english) == null) (verb, long, at) = (last.$1, last.$2, all.length - 1);
  }
  final w = at < 0 ? all : [...all.sublist(0, at), ...all.sublist(at + long)];
  if (w.isEmpty) return HomeRead._(HomeKind.amount, verb: verb ?? HomeVerb.send);

  // A name that holds the message's word ("Jan Za Lasem") before a message.
  final m = messageAt(w);
  return _readVariants(text, [
    (verb, w, null),
    if (m > 0) (verb, w.sublist(0, m), text.substring(w[m + 1].start, w.last.end).trim()),
  ], people, read, words, sentence: true);
}

/// A way to read the words: the verb (null for none said), the words of the name and the amount,
/// and the message.
typedef _Variant = (HomeVerb?, List<_Tok>, String?);

/// A sentence that contradicts itself ("zahle 5 von Anna"): not read another way instead.
const _refused = HomeRead._(HomeKind.none);

/// The direction of [name] in [w]: the verb's, or what the word before the name says ("von Anna"
/// asks Anna). Null when the two disagree, or when only a word for both ways says it.
HomeVerb? _direction(HomeVerb? verb, List<_Tok> w, List<_Tok> name, HomeWords words) {
  final i = w.indexOf(name.first);
  return _said(verb, i > 0 ? w[i - 1].low : '', words);
}

/// The direction of [verb] with the word [before] the name.
HomeVerb? _said(HomeVerb? verb, String before, HomeWords words) {
  final to = words.to.contains(before), from = words.from.contains(before);
  if (to == from) return to && verb == null ? null : verb ?? HomeVerb.send;
  final said = from ? HomeVerb.request : HomeVerb.send;
  return verb == null || verb == said ? said : null;
}

/// The first of [variants] that reads as a name, an address or an amount; null when none does.
HomeRead? _readVariants(
  String text,
  List<_Variant> variants,
  List<HomePerson> people,
  RecipientInput Function(String text) read,
  HomeWords small, {
  bool sentence = false,
}) {
  // Pass 1 takes an exact name, a known address or an address; pass 2 a name that fits.
  for (final fuzzy in [false, true]) {
    for (final (said, words, msg) in variants) {
      for (final cut in _cuts(words, small, sentence: sentence)) {
        final name = cut.name;
        // "4 500" is one figure, and "max for 5 epic" no amount: neither is cut in two.
        if (cut.amount != null && _spacedFigure.hasMatch(_dropFiller(words, small).map((t) => t.text).join(' '))) continue;
        if ((cut.amount?.max ?? false) && msg != null && _figureFirst(msg, people, small)) continue;
        if (name.isEmpty) {
          if (fuzzy || cut.amount == null) continue;
          // "5 von", with the name still to come, already asks.
          final v = sentence || said == null ? _said(said, words.last.low, sentence ? small : HomeWords.english) : said;
          return v == null ? _refused : HomeRead._(HomeKind.amount, verb: v, amount: cut.amount, message: msg);
        }
        // "max müller" may be Max Müller Privat, not everything for Müller: nobody is chosen.
        // "müller max" is everything for Müller.
        if ((cut.amount?.max ?? false) && name.last == words.last) {
          final all = _norm(text.substring(words.first.start, words.last.end));
          final whole = _named(people, all).where((p) => _inOrder(p, all)).toList();
          if (whole.isNotEmpty) {
            final other = _named(people, text.substring(name.first.start, name.last.end)).any((p) => !whole.contains(p));
            return HomeRead._(HomeKind.person, verb: said ?? HomeVerb.send, message: msg, matches: whole, nameStart: words.first.start, nameEnd: words.last.end, unsure: other, near: whole, split: other);
          }
        }
        // A small word alone is no name, though one may start so: "an 5" is not for Anna.
        final smallFirst = _isFiller(name.first, small);
        if (fuzzy && smallFirst && name.length == 1 && (cut.amount != null || said != null)) {
          final v = sentence || said == null ? _said(said, name.first.low, sentence ? small : HomeWords.english) : said;
          return v == null ? _refused : HomeRead._(HomeKind.amount, verb: v, amount: cut.amount, message: msg);
        }
        // Nor is a figure the contact that holds it: "max 4" is not everything for Room 4.
        if (fuzzy && name.every((t) => homeAmountShaped(t.text))) continue;
        // "studio 5 000,50": the 5 is the amount's, not the start of "Studio 54".
        final numbers = cut.amount == null ? const <String>[] : [for (final t in name) if (!t.held && homeAmountShaped(t.text)) t.low];
        if (cut.amount != null && _groupEnd.hasMatch(cut.amount!.text) && homeAmountShaped(text.substring(name.first.start, name.last.end).split(_ws).last)) continue;
        // "to m" is not Tom Müller: a small word in front is the name's only as a whole word of it.
        bool holds(HomePerson p) {
          final of = _norm(p.name).split(' ');
          return numbers.every(of.contains) && (!smallFirst || name.length == 1 || of.contains(name.first.low));
        }

        final v = sentence || said == null ? _direction(said, words, name, sentence ? small : HomeWords.english) : said;
        final q = unwrapAddress(text.substring(name.first.start, name.last.end));
        if (v == null) {
          if (_named(people, q).isNotEmpty || (name.length == 1 && _isAddress(q, read))) return _refused;
          continue;
        }
        HomeRead person(List<HomePerson> matches, {bool exact = false, bool unsure = false, bool typo = false, bool split = false, List<HomePerson>? near}) => HomeRead._(
          HomeKind.person,
          verb: v,
          amount: cut.amount,
          message: msg,
          matches: matches,
          nameStart: name.first.start,
          nameEnd: name.last.end,
          exact: exact,
          unsure: unsure,
          typo: typo,
          near: near ?? matches,
          split: split,
        );
        if (!fuzzy) {
          if (name.length == 1) {
            final known = _byAddress(people, q);
            if (known != null) return person([known], exact: true);
            if (_isAddress(q, read)) {
              return HomeRead._(HomeKind.address, verb: v, amount: cut.amount, message: msg, address: _clean(read(q), q), recipient: read(q), nameStart: name.first.start, nameEnd: name.last.end);
            }
          }
          final hits = _named(people, q);
          if (hits.any((p) => _norm(p.name) == _norm(q))) {
            final it = person(hits, exact: true);
            if (sentence && small.declines) {
              final other = people.where((p) => _ended(p, _norm(q))).toList();
              if (other.isNotEmpty) return it._among([...hits, ...other.where((p) => !hits.contains(p))]);
            }
            final at = words.indexOf(name.first);
            if (!sentence || name.length == 1 || name.first.held || !_isFiller(name.first, small) || (at > 0 && _isFiller(words[at - 1], small))) return it;
            // "给小明" is that contact, or pays David 小明.
            final rest = _norm(text.substring(name[1].start, name.last.end)).split(' ');
            final others = _named(people, rest.join(' ')).where((p) => !hits.contains(p) && rest.every(_norm(p.name).split(' ').contains)).toList();
            final asked = _said(said, name.first.low, small);
            if (others.isEmpty || asked == null) return it;
            return asked == v
                ? it._among([...hits, ...others])
                : HomeRead._(HomeKind.person, verb: asked, amount: cut.amount, message: msg, matches: others, nameStart: name[1].start, nameEnd: name.last.end, near: others);
          }
        } else {
          // "von Anna" is no part of "Anna von Berg".
          final led = sentence && !name.first.held && _startsSmall(q, small);
          final low = _norm(q).split(' ');
          // "Marek max" is everything for Marek, and "max" no case of another name.
          final declined = sentence && small.declines && !low.any(small.max.contains);
          final hits = _named(people, q, declined: declined).where((p) => holds(p) && (!led || _inOrder(p, _norm(q)))).toList();
          if (hits.isEmpty) continue;
          final typo = (_fit(hits.first, _norm(q)) ?? 5) == 5;
          // "room 5" may be another room than Room 4, and "max 4" may be everything for it: the
          // amount stands, nobody is chosen.
          final figure = cut.amount != null && !cut.amount!.max;
          final doubt = figure && ((name.last != words.last && _unsaidNumber(hits.first, q)) ||
              (low.length == 1 && small.max.contains(low.first) && people.any((p) => _norm(p.name).split(' ').contains(cut.amount!.text))));
          if (!sentence) return person(hits, typo: typo, unsure: doubt, split: doubt);
          // A small word left on the name is not its typo.
          if (led && typo) continue;
          // "petrov max" is Max Petrov, unless it may be everything for another Petrov.
          if (cut.amount == null && low.length > 1 && small.max.contains(low.last) && !_inOrder(hits.first, low.join(' '))) {
            final rest = _named(people, low.sublist(0, low.length - 1).join(' '));
            if (rest.any((p) => !hits.contains(p))) return person(hits)._among(hits);
          }
          // "Anny" starts Anny Kowalska's name and is Anna's in another case: both are listed. Only
          // whole words of a name choose somebody; the start of one, a typo or another case asks.
          final wide = led ? hits : _named(people, q, typos: true, declined: declined).where(holds).toList();
          bool whole(HomePerson p) => low.every(_norm(p.name).split(' ').contains);
          final other = declined && wide.any((p) => !whole(p) && _declined(p, _norm(q)));
          return person(wide, split: doubt, unsure: doubt || !whole(hits.first) || other || wide.length > hits.length, typo: typo, near: hits);
        }
      }
    }
  }
  return null;
}
