// SPDX-License-Identifier: Apache-2.0
// Home's field, read: one test per row of the case table (home_field_cases.dart). The scan
// router and Send's recipient reader are the app's own; only the address checks are the fakes.
import 'dart:math' show Random;
import 'dart:ui' show Locale;

import 'package:epic_wallet/l10n/app_localizations.dart';
import 'package:epic_wallet/src/desktop/data/models.dart' show Contact;
import 'package:epic_wallet/src/desktop/screens/wallet/home_field.dart' show homeWordsOf;
import 'package:epic_wallet/src/desktop/screens/wallet/home_field_parse.dart';
import 'package:epic_wallet/src/recipient.dart';
import 'package:epic_wallet/src/scan/scan_router.dart';
import 'package:epic_wallet/src/send_route.dart';
import 'package:epic_wallet/src/wallet_service.dart' hide Contact;
import 'package:flutter_test/flutter_test.dart';

import 'home_field_cases.dart';

AddressVerdict _check(Recipient to) => switch (to.kind) {
  RecipientKind.epic1 => AddressVerdict.invalid,
  RecipientKind.epicbox => fakeEpicboxAddress(to.address) ? AddressVerdict.valid : AddressVerdict.invalid,
  RecipientKind.tor => onionAddressFormat(to.address) ? AddressVerdict.valid : AddressVerdict.invalid,
  RecipientKind.http => httpAddressComplete(to.address) ? AddressVerdict.valid : AddressVerdict.invalid,
};

HomeRead _read(String typed, {HomeWords words = HomeWords.english, List<HomePerson> also = const []}) => readHomeField(
  typed,
  words: words,
  people: [for (final c in hfContacts()) HomePerson.contact(c), for (final a in hfPastRecipients) HomePerson.past(a), ...also],
  classify: (t) => classifyScan(t, check: _check),
  read: (t) => readRecipient(t, defaultRelay: 'epicbox.example.org', listenPort: 3415),
);

void main() {
  test('the table has 50 rows or more, with unique ids', () {
    expect(homeCases.length, greaterThanOrEqualTo(50));
    expect({for (final c in homeCases) c.id}.length, homeCases.length);
  });

  for (final c in homeCases) {
    test('${c.id} "${c.typed}" → ${c.shows}', () {
      final r = _read(c.typed);
      expect(r.kind, c.kind, reason: '$r');
      expect(r.verb, c.verb, reason: '$r');
      if (c.kind == HomeKind.person) {
        expect(r.first?.id, c.to, reason: '$r');
        if (c.list != null) expect([for (final p in r.matches) p.id], c.list, reason: '$r');
      }
      if (c.kind == HomeKind.address) {
        expect(r.address, c.to, reason: '$r');
        expect(r.recipient?.kind, c.recipient, reason: '$r');
      }
      if (c.kind == HomeKind.code) expect(r.code, c.typed.trim(), reason: '$r');
      if (c.max) {
        expect(r.amount?.max, isTrue, reason: '$r');
      } else if (c.amount != null) {
        expect(r.amount, HomeAmount(c.amount!), reason: '$r');
      } else if (c.kind != HomeKind.none && c.kind != HomeKind.blank) {
        expect(r.amount, isNull, reason: '$r');
      }
      expect(r.message, c.message, reason: '$r');
      expect(r.unsure, c.asks, reason: '$r');
      if (c.kind == HomeKind.none && c.typed.trim().isNotEmpty) {
        // A recovery phrase is never carried on, so never shown.
        expect(r.query, c.id == 'C04' ? '' : c.typed.trim(), reason: '$r');
      }
    });
  }

  // What each language's own words read as: typed, verb, amount, message (the person is Anna).
  const own = <String, List<(String, HomeVerb, String, String?)>>{
    'de': [
      ('5 an Anna für Mittagessen', HomeVerb.send, '5', 'Mittagessen'),
      ('sende 5 an Anna', HomeVerb.send, '5', null),
      ('5 an Anna senden', HomeVerb.send, '5', null),
      ('5 an Anna für Mittagessen senden', HomeVerb.send, '5', 'Mittagessen'),
      ('zahle Anna 2,5 epic', HomeVerb.send, '2,5', null),
      ('5 von Anna anfordern', HomeVerb.request, '5', null),
      ('5 von Anna', HomeVerb.request, '5', null),
      ('5 von Anna für Mittagessen anfordern', HomeVerb.request, '5', 'Mittagessen'),
      ('fordere 5 von Anna für Pizza bezahlen', HomeVerb.request, '5', 'Pizza bezahlen'),
    ],
    'pl': [
      ('5 do Anny za obiad', HomeVerb.send, '5', 'obiad'),
      ('wyślij 5 do Anny', HomeVerb.send, '5', null),
      ('wyslij 5 dla Anny za obiad', HomeVerb.send, '5', 'obiad'),
      ('poproś o 5 od Anny', HomeVerb.request, '5', null),
      ('zapłać Anna 2,5', HomeVerb.send, '2,5', null),
      ('5 od Anny za obiad poproś', HomeVerb.request, '5', 'obiad'),
    ],
    'ru': [
      ('5 Anna за обед', HomeVerb.send, '5', 'обед'),
      ('отправь 5 для Anna', HomeVerb.send, '5', null),
      ('запроси 5 у Anna', HomeVerb.request, '5', null),
    ],
    'th': [
      ('5 ให้ Anna สำหรับมื้อเที่ยง', HomeVerb.send, '5', 'มื้อเที่ยง'),
      ('ส่ง 5 ให้ Anna', HomeVerb.send, '5', null),
      ('ขอ 5 จาก Anna', HomeVerb.request, '5', null),
      ('ขอ5จากAnna', HomeVerb.request, '5', null),
      // "ขอ" (ask) stands inside "ของขวัญ" (a gift).
      ('5 ให้ Anna สำหรับของขวัญ', HomeVerb.send, '5', 'ของขวัญ'),
    ],
    'zh': [
      ('给 Anna 发 5 用于午餐', HomeVerb.send, '5', '午餐'),
      ('给Anna发5用于午餐', HomeVerb.send, '5', '午餐'),
      ('向 Anna 请求 5', HomeVerb.request, '5', null),
      ('付 5 给 Anna', HomeVerb.send, '5', null),
      ('从 Anna 5', HomeVerb.request, '5', null),
      ('5给Anna备注收款码', HomeVerb.send, '5', '收款码'),
      ('给 Anna 5 用于付房租', HomeVerb.send, '5', '付房租'),
      ('给Anna发5，用于午餐', HomeVerb.send, '5', '午餐'),
    ],
  };
  for (final MapEntry(key: code, value: lines) in own.entries) {
    final l = lookupAppLocalizations(Locale(code));
    for (final (typed, verb, amount, message) in lines) {
      test('$code "$typed"', () {
        final r = _read(typed, words: homeWordsOf(l));
        expect(r.kind, HomeKind.person, reason: '$r');
        expect(r.first?.id, 'ak', reason: '$r');
        // Anna Nowak is a contact too: both are listed, for the person to choose.
        expect(r.unsure, isTrue, reason: '$r');
        expect(r.verb, verb, reason: '$r');
        expect(r.amount, HomeAmount(amount), reason: '$r');
        expect(r.message, message, reason: '$r');
      });
    }
  }

  // Contacts, and what the sentence reads as with only them: "send|request amount names", with "?"
  // when nobody is chosen yet; "none" for no reading.
  const named = <(String, String, List<String>, String)>[
    // A contact typed by name is that contact, whatever small words the name holds.
    ('de', '5 An Li', ['An Li', 'Li'], 'send 5 An Li/Li?'),
    ('de', 'Sende Anna 5', ['Sende Anna', 'Anna'], 'send 5 Sende Anna/Anna?'),
    ('de', '5 an Sende Anna', ['Sende Anna', 'Anna'], 'send 5 Sende Anna/Anna?'),
    ('de', '5 An', ['An'], 'send 5 An'),
    ('pl', '5 Od Jan', ['Od Jan', 'Jan'], 'send 5 Od Jan/Jan?'),
    ('pl', '5 Jan Za Lasem', ['Jan Za Lasem', 'Jan'], 'send 5 Jan Za Lasem/Jan?'),
    ('pl', 'wyślij 5 do Jan Za Lasem', ['Jan Za Lasem', 'Jan'], 'send 5 Jan Za Lasem/Jan?'),
    ('zh', '5 给', ['给'], 'send 5 给'),
    ('zh', '5给付明', ['付明', '明'], 'send 5 付明/明?'),
    ('zh', '给付明转5', ['付明', '明'], 'send 5 付明/明?'),
    ('zh', '向付明请求5', ['付明', '明'], 'request 5 付明/明?'),
    ('zh', '付明5', ['付明', '明华'], 'send 5 付明/明华?'),
    ('zh', '5向明', ['向明', '明华'], 'send 5 向明/明华?'),
    ('zh', '给高发5', ['高明', '高发'], 'send 5 高发/高明?'),
    ('zh', '5给高请求', ['高明', '高请求'], 'send 5 高请求/高明?'),
    ('zh', '给周润发5', ['周润发'], 'send 5 周润发'),
    ('zh', '向周润发请求5', ['周润发'], 'request 5 周润发'),
    ('de', '5 Von Berg', ['Von Berg', 'Berg'], 'send 5 Von Berg/Berg?'),
    ('de', '5 Konto für Url', ['Konto für Miete', 'Konto für Urlaub'], 'send 5 Konto für Urlaub/Konto für Miete?'),
    ('de', 'sende', ['Sende GmbH'], 'send null Sende GmbH'),
    ('ru', 'все', ['Всеволод'], 'send null Всеволод?'),
    // "from" without a verb asks, also where the small word is one letter and looks like a typo.
    ('en', '5 from Anna', ['Anna'], 'request 5 Anna'),
    ('en', 'send 5 from Anna', ['Anna'], 'send 5 Anna'),
    ('zh', '5 从 Anna', ['Anna'], 'request 5 Anna'),
    ('ru', '5 у Анны', ['Анна'], 'request 5 Анна?'),
    ('zh', '5 向 Anna', ['Anna'], 'none'),
    ('zh', '给 Mina 发 5', ['Amina', 'Mina Chen'], 'send 5 Mina Chen/Amina?'),
    // A name is never "everything", and a number never goes into a name as a typo.
    ('ru', 'Макс Иванов 5', ['Макс Иванович', 'Иванов'], 'send 5 Макс Иванович/Иванов?'),
    ('ru', 'Макс Иванов 5', ['Иванов'], 'none'),
    ('ru', 'Макс Иванов', ['Иванов'], 'none'),
    ('en', 'BT Labs 1 000,50', ['BT Labs'], 'none'),
    ('pl', 'wyślij do BT Labs 1 000,50', ['BT Labs'], 'none'),
    ('pl', 'wyślij do BT Labs 1\u00a0000,50', ['BT Labs'], 'none'),
    ('pl', 'wyślij 5 BT Labs 200', ['BT Labs'], 'none'),
    ('pl', 'wyślij 1 000 do Anna', ['Anna'], 'none'),
    ('pl', 'wyślij do Room 4 500', ['Room 4'], 'send null Room 4?'),
    // Words that say both directions, or one against the verb.
    ('de', 'zahle 5 von Anna', ['Anna'], 'none'),
    ('pl', 'poproś o 5 dla Anny', ['Anna'], 'none'),
    ('zh', '向安娜5', ['安娜'], 'none'),
    // Second review: the joins of the two steps, and of the cuts.
    ('pl', 'wyślij do Studio 5 000,50', ['Studio', 'Studio 54'], 'none'),
    ('en', 'Studio 5 000,50', ['Studio 5', 'Studio'], 'none'),
    ('en', 'Studio 54 5', ['Studio', 'Studio 54'], 'send null Studio 54/Studio?'),
    ('de', 'sende Max Müller', ['Max Müller Privat', 'Müller'], 'send null Max Müller Privat?'),
    ('en', 'max Müller', ['Max Müller Privat', 'Müller'], 'send null Max Müller Privat?'),
    ('en', 'max Müller', ['Müller'], 'send max Müller'),
    ('zh', '5 从Anna', ['Anna'], 'request 5 Anna'),
    ('zh', '5 向Anna', ['Anna'], 'none'),
    ('zh', '向 Anna 5 备注午餐', ['Anna'], 'none'),
    ('zh', '从 Anna 5 付款', ['Anna'], 'none'),
    ('de', '5 von Anna', ['Anna', 'Anna von Berg'], 'none'),
    ('de', '5 von Anna anfordern', ['Anna', 'Anna von Berg'], 'request 5 Anna/Anna von Berg?'),
    ('de', '5 an Anna', ['Anna', 'Anna Müller'], 'send 5 Anna/Anna Müller?'),
    ('pl', '5 do Anny', ['Anna Kowalska', 'Anna Nowak'], 'send 5 Anna Kowalska/Anna Nowak?'),
    ('en', '4 anna', ['Anna Kowalska', 'Hanna'], 'send 4 Anna Kowalska/Hanna?'),
    ('en', 'anna 5 for the lunch request', ['Anna Kowalska'], 'send 5 Anna Kowalska'),
    ('th', 'ขอ5จากขอนแก่น', ['ขอนแก่น'], 'request 5 ขอนแก่น'),
    ('th', 'ขอ ขอนแก่น 5', ['ขอนแก่น'], 'request 5 ขอนแก่น'),
    ('en', 'all star', ['All Stars'], 'send null All Stars?'),
    // A sentence that contradicts itself is not read another way instead.
    ('zh', '向付明5', ['付明', '明'], 'none'),
    ('zh', '请求 给 Anna 5', ['Anna'], 'none'),
    ('zh', 'request 5 付 Anna', ['Anna'], 'none'),
    ('de', 'zahle von Anna 5', ['Anna', 'Anna von Berg'], 'none'),
    ('de', 'zahle Von Berg 5', ['Von Berg', 'Berg'], 'send 5 Von Berg/Berg?'),
    ('zh', '转付明5', ['付明', '明'], 'send 5 付明/明?'),
    // The start of an unrelated name does not hide a small word.
    ('zh', '5给付明备注房租', ['付明', '明', '备注本'], 'send 5 付明/明?'),
    ('th', '5 จากขอพร สำหรับอาหาร', ['ขอพร', 'พร', 'จารุวรรณ'], 'request 5 ขอพร/พร/จารุวรรณ?'),
    // A digit is no typo.
    ('en', '5 room 3', ['Room 4'], 'none'),
    ('zh', '从Anna5', ['Anna'], 'none'),
    // Before the name is typed the small word already says the direction.
    ('de', '5 von', ['Bob'], 'request 5 '),
    ('en', '5 from', ['Bob'], 'request 5 '),
    ('de', '5 an', ['Bob'], 'send 5 '),
    ('zh', '5 向', ['Bob'], 'none'),
    ('de', 'zahle 5 von', ['Bob'], 'none'),
    // Two people fit in different ways: both listed, none chosen.
    ('pl', '5 do Anny', ['Anna', 'Anny Kowalska'], 'send 5 Anny Kowalska/Anna?'),
    ('ru', '5 для Анне', ['Анна', 'Аннет'], 'send 5 Аннет/Анна?'),
    ('pl', '5 do Ann', ['Ann Dobrowolska', 'Ann'], 'send 5 Ann/Ann Dobrowolska?'),
    ('en', 'to Ann 10', ['To Ann Smith', 'Ann'], 'send 10 Ann/To Ann Smith?'),
    ('zh', '付明5', ['付明', '明'], 'send 5 付明/明?'),
    ('zh', '5给付明', ['付明华', '明'], 'send 5 付明华/明?'),
    // Polish and Russian names change their endings: whoever may be meant is listed, nobody chosen.
    ('pl', 'wyślij 5 do Marka', ['Marek', 'Marta'], 'send 5 Marek/Marta?'),
    ('pl', 'poproś o 5 od Marka', ['Marek', 'Marta'], 'request 5 Marek/Marta?'),
    ('pl', '5 do Oli', ['Ola', 'Oliwia'], 'send 5 Oliwia/Ola?'),
    ('pl', '5 do Oli', ['Ola', 'Karolina'], 'send 5 Karolina/Ola?'),
    ('pl', '5 do Ewy', ['Ewa'], 'send 5 Ewa?'),
    ('pl', '5 do Anny Kowalskiej', ['Anna Kowalska', 'Anna Nowak'], 'send 5 Anna Kowalska?'),
    ('ru', 'переведи 5 Оле', ['Оля', 'Олег'], 'send 5 Олег/Оля?'),
    ('pl', '5 do Marek', ['Marek', 'Marta'], 'send 5 Marek/Marta?'),
    // "do Kamila" is Kamil, who may stand beside a Kamila.
    ('pl', '5 do Kamila', ['Kamil', 'Kamila'], 'send 5 Kamila/Kamil?'),
    ('pl', '5 do Kamila', ['Kamil Adamczyk', 'Kamila Nowak'], 'send 5 Kamila Nowak/Kamil Adamczyk?'),
    ('pl', '5 od Jana', ['Jan Nowak', 'Jana'], 'request 5 Jana/Jan Nowak?'),
    ('ru', '5 от Александра', ['Александр Антонов', 'Александра Смирнова'], 'request 5 Александра Смирнова/Александр Антонов?'),
    ('ru', '5 для Евгения', ['Евгений', 'Евгения'], 'send 5 Евгения/Евгений?'),
    // Some names drop their "e" before the ending.
    ('pl', '5 do Aleksandra', ['Aleksander', 'Aleksandra'], 'send 5 Aleksandra/Aleksander?'),
    ('pl', '5 do Aleksandra', ['Aleksander Nowak', 'Aleksandra'], 'send 5 Aleksandra/Aleksander Nowak?'),
    ('pl', '5 od Mirka', ['Mirek', 'Mirka'], 'request 5 Mirka/Mirek?'),
    ('ru', '5 для Яна', ['Ян Смирнов', 'Яна Иванова'], 'send 5 Яна Иванова/Ян Смирнов?'),
    ('pl', '5 do Kamila', ['Kamila'], 'send 5 Kamila'),
    ('de', '5 an Kamila', ['Kamil', 'Kamila'], 'send 5 Kamila/Kamil?'),
    // The start of a name or a typo in a sentence asks too; typed on its own, as before, it does not.
    ('de', '5 an Mart', ['Martin'], 'send 5 Martin?'),
    ('de', 'bt labz 5', ['BT Labs'], 'send 5 BT Labs'),
    // "5 von", on the way to a name.
    ('de', '5 von', ['Yvonne'], 'request 5 '),
    ('de', '5 von', ['Anna von Berg'], 'request 5 '),
    // A figure with the language's own words is no start of a name, and no typo of one.
    ('zh', '5 从', ['从容'], 'request 5 '),
    ('th', 'ขอ 5', ['ขอพร'], 'request 5 '),
    ('de', 'fordere 5', ['Forder'], 'request 5 '),
    ('de', 'zahle 5', ['Kahle'], 'send 5 '),
    ('de', 'alles', ['Allen'], 'send max '),
    // A verb inside the message changes nothing.
    ('th', 'ขอพร5สำหรับของขวัญ', ['ขอพร', 'พร'], 'none'),
    ('zh', '付明5用于付房租', ['付明', '明'], 'send 5 付明/明?'),
    ('zh', '付明5备注收款码', ['付明', '明'], 'send 5 付明/明?'),
    ('zh', '收款组5用于发货', ['收款组', '组'], 'none'),
    // Two ways to read it ask, with a space before the amount too.
    ('zh', '付明 5', ['付明华', '明'], 'send 5 付明华/明?'),
    ('th', 'ส่งสมชาย 5', ['ส่งสมชาย กิจการ', 'สมชาย'], 'send 5 ส่งสมชาย กิจการ/สมชาย?'),
    ('ru', 'все Иванов', ['Всеволод Иванов', 'Иванов'], 'send null Всеволод Иванов?'),
    ('de', 'alles Müller', ['Alles Müller GmbH', 'Müller'], 'send null Alles Müller GmbH?'),
    // A word inside a name, or a name that starts with a small word: whoever fits is listed.
    ('zh', '5给付小明', ['David 付小明', '小明'], 'send 5 David 付小明/小明?'),
    ('zh', '5给付小明', ['David 付小明'], 'send 5 David 付小明'),
    ('zh', '5给小明', ['David 付小明', '小明'], 'send 5 小明/David 付小明?'),
    ('th', '5จากขอพร', ['คุณ ขอพร', 'พร'], 'request 5 คุณ ขอพร/พร?'),
    ('zh', '向伟请求5', ['向伟', '伟'], 'request 5 向伟/伟?'),
    ('zh', '给小明发5', ['给小明', 'David 小明'], 'send 5 给小明/David 小明?'),
    ('th', '5ให้ส่งพรสำหรับของขวัญ', ['David พร', 'คุณ ส่งพร', 'คุณ ให้สมชาย'], 'send 5 คุณ ส่งพร/David พร?'),
    // "von" in front of another part of the name is the small word, not the name's.
    ('de', 'von Anna für Essen', ['Anna von Berg'], 'request null Anna von Berg'),
    ('de', 'von Anna', ['Anna von Berg'], 'none'),
    // "max" after the name is everything.
    ('pl', 'marek max', ['Marek Nowak'], 'send max Marek Nowak'),
    ('pl', 'wyślij do Tomek max', ['Tomek Mazur'], 'send max Tomek Mazur'),
    ('pl', 'wyślij do Marka max', ['Marek Nowak'], 'send max Marek Nowak?'),
    ('ru', 'pay alice all', ['Alice Smith'], 'send max Alice Smith'),
    ('en', 'max max', ['Max Müller'], 'send null Max Müller?'),
    ('de', 'sende Max max', ['Max Müller'], 'send null Max Müller?'),
    ('ru', 'petrov max', ['Max Petrov'], 'send null Max Petrov?'),
    ('de', 'an Müller alles', ['Hans Müller', 'Alles Müller GmbH'], 'send null Alles Müller GmbH?'),
    // A number has no case; a short surname stays as it is.
    ('pl', 'BT Labs 101 100', ['BT Labs 101 Sp'], 'send null BT Labs 101 Sp?'),
    ('pl', 'BT Labs 101 50', ['BT Labs 101 Sp'], 'send null BT Labs 101 Sp?'),
    ('pl', 'wyślij anna5', ['Anna'], 'none'),
    ('pl', '5 do Marka Li', ['Marek Li'], 'send 5 Marek Li?'),
    // A verb with a figure is no start of a name; alone it may be.
    ('de', 'sende 5', ['Sender'], 'send 5 '),
    ('de', 'zahle 5', ['Bezahler'], 'send 5 '),
    ('zh', '付 5', ['付明华'], 'send 5 '),
    ('th', 'ส่ง 5', ['ส่งสมชาย'], 'send 5 '),
    ('de', 'sende max', ['Sender'], 'send max '),
    ('de', 'zahle max', ['Bezahler'], 'send max '),
    ('zh', '支付 max', ['支付宝', '小明'], 'send max '),
    ('th', 'โอน max', ['โอนเงิน'], 'send max '),
    // Nor is it the part of a name that is such a word by itself.
    ('zh', '付5', ['David 付', '小明'], 'send 5 '),
    ('zh', '支付5', ['微信 支付'], 'send 5 '),
    ('zh', '请求 5', ['公司 请求'], 'request 5 '),
    ('th', 'โอน5', ['บัญชี โอน'], 'send 5 '),
    ('zh', '5给David 付', ['David 付', 'David 王'], 'send 5 David 付/David 王?'),
    ('en', 'müller max', ['Max Müller', 'Müller'], 'send null Müller/Max Müller?'),
    ('en', 'max max', ['Max', 'Max Müller'], 'send null Max/Max Müller?'),
    ('en', 'anna max', ['Anna Maximilian', 'Anna'], 'send null Anna Maximilian/Anna?'),
    // Nor is a host name made of an amount and words that say two directions.
    ('zh', '5 向pay.example.net', [], 'none'),
    ('zh', '请求5给pay.example.net', [], 'none'),
    ('th', 'โอน5จากpay.example.net', [], 'none'),
    ('zh', '向日葵.example.net', [], 'send null '),
    // A number behind part of a name that holds another one: the amount stands, nobody is chosen.
    ('en', 'room 5', ['Room 4'], 'send 5 Room 4?'),
    ('en', 'room 3', ['Room 4'], 'send 3 Room 4?'),
    ('en', 'room 44', ['Room 4'], 'send 44 Room 4?'),
    ('pl', 'wyślij do room 5', ['Room 4'], 'send 5 Room 4?'),
    ('en', 'room 5', ['Room 4', 'Room 5'], 'send null Room 5/Room 4?'),
    ('en', '5 room', ['Room 4'], 'send 5 Room 4'),
    // A figure names no contact that holds it, and one typed with spaces is never cut in two.
    ('en', 'max 4', ['Max Müller', 'Room 4'], 'send 4 Max Müller?'),
    ('en', 'send max 4', ['Max Müller', 'Room 4'], 'send 4 Max Müller?'),
    ('en', 'max 4', ['Max Müller'], 'send null Max Müller?'),
    ('en', 'max 4', ['Room 4'], 'none'),
    ('en', 'all 4', ['All Stars', 'Room 4'], 'send 4 All Stars?'),
    ('en', '4 500', ['Room 4'], 'none'),
    ('en', 'send 4 500', ['Room 4'], 'none'),
    ('pl', 'wyślij 4 500', ['Room 4'], 'none'),
    ('pl', 'wyślij do 4 500', ['Room 4'], 'none'),
    ('en', '1 500', ['Account 1'], 'none'),
    ('en', '4 500', ['4'], 'none'),
    // A small word alone names nobody, and keeps its direction.
    ('en', 'to 5', ['Tom'], 'send 5 '),
    ('en', 'send to 5 epic', ['Tom'], 'send 5 '),
    ('en', 'from 5', ['Fromm'], 'request 5 '),
    ('en', 'send to max', ['Tom'], 'send max '),
    ('en', 'send to', ['Tom'], 'send null '),
    ('en', 'send to max', ['Tom', 'Max Müller'], 'send null Max Müller?'),
    ('en', 'to', ['Tom'], 'send null Tom'),
    ('en', 'to m', ['Tom Müller', 'Marek'], 'send null Marek/Tom Müller?'),
    ('de', 'an 5', ['Anna'], 'send 5 '),
    ('de', 'an max', ['Anna'], 'send max '),
    ('de', 'sende an', ['Anna Sender'], 'send null '),
    ('de', 'von 5', ['Yvonne'], 'request 5 '),
    ('de', 'von max', ['Yvonne'], 'request max '),
    ('zh', '从 5', ['从容'], 'request 5 '),
    ('zh', '从5', ['从容'], 'request 5 '),
    ('zh', '向 5', ['向明'], 'none'),
    ('ru', 'у 5', ['Урсула'], 'request 5 '),
    ('pl', 'do 5', ['Dorota'], 'send 5 '),
    ('th', 'ให้ 5', ['ให้สมชาย'], 'send 5 '),
    // Another case of a name asks without the language's small word too, or with an English one.
    ('ru', '5 Оле', ['Оля', 'Олег'], 'send 5 Олег/Оля?'),
    ('ru', '5 Анне', ['Анна', 'Аннет'], 'send 5 Аннет/Анна?'),
    ('pl', '5 Oli', ['Ola', 'Oliwia'], 'send 5 Oliwia/Ola?'),
    ('pl', 'send 5 to Oli', ['Ola', 'Oliwia'], 'send 5 Oliwia/Ola?'),
    ('pl', 'send 5 to Kamila', ['Kamil Adamczyk', 'Kamila Nowak'], 'send 5 Kamila Nowak/Kamil Adamczyk?'),
    ('pl', 'send 5 to Kamila', ['Kamil', 'Kamila'], 'send 5 Kamila/Kamil?'),
    // A contact's whole name without a small word is that contact; a start without an ending too.
    ('pl', '5 Kamila', ['Kamil', 'Kamila'], 'send 5 Kamila/Kamil?'),
    ('pl', '5 Jan', ['Jan Nowak', 'Jana Kowal'], 'send 5 Jan Nowak/Jana Kowal?'),
    ('pl', '5 Marek', ['Marek Nowak', 'Maren Zych'], 'send 5 Marek Nowak/Maren Zych?'),
    ('de', '5 Oli', ['Ola', 'Oliwia'], 'send 5 Oliwia/Ola?'),
    // "max" with a figure for its message is two amounts: the figure's reading or none.
    ('de', 'Max Für 5 EPIC', ['Max Fürst'], 'none'),
    ('en', 'max for 5 epic', ['Max Ford'], 'none'),
    ('en', 'max to Anna for 5 epic', ['Anna'], 'none'),
    ('de', 'max für 2 Pizzen', ['Anna'], 'send max '),
    // A verb and "max" are no contact who has both words in the name.
    ('de', 'sende max', ['Max Sender'], 'send max '),
    ('de', 'sende max', ['Max'], 'send null Max'),
    // Third review. A word for everything, and a figure after the message's word: two amounts.
    ('en', 'max for 5', ['Max Müller'], 'none'),
    ('en', 'max for 5 epic', ['Max Müller'], 'none'),
    ('en', 'request max for 5', ['Max Müller'], 'none'),
    ('en', 'max for 2024', ['Max Müller'], 'none'),
    ('en', 'max for 5', ['Max'], 'none'),
    ('en', 'all for 5', ['Allan'], 'none'),
    ('de', 'max für 5', ['Max Müller'], 'none'),
    ('de', 'alles für 5', ['Alles Gute GmbH'], 'none'),
    ('pl', 'max za 5', ['Max Müller'], 'none'),
    ('ru', 'максимум за 5', ['Максимумов'], 'none'),
    ('zh', '最大 用于 5', ['最大公司'], 'none'),
    ('zh', '最大用于5', ['最大公司'], 'none'),
    ('th', 'ทั้งหมด สำหรับ 5', ['ทั้งหมดดี'], 'none'),
    ('en', 'send max to Anna for 4 500 EPIC', ['Anna'], 'none'),
    ('en', 'send max to Anna for 4 500', ['Anna'], 'none'),
    ('en', 'send max to Anna for the 5 epic', ['Anna'], 'none'),
    ('en', 'send max to Anna for 2 pizzas', ['Anna'], 'send max Anna'),
    ('en', 'send 5 to Max for 2024', ['Max Müller'], 'send null Max Müller?'),
    ('en', 'max for lunch', ['Max Müller'], 'send max '),
    // A figure typed with spaces stays whole behind a small word or a verb, and beside a contact
    // called by a figure.
    ('de', 'an 4 500', ['Anna 4'], 'none'),
    ('de', 'von 4 500', ['Von Berg 4'], 'none'),
    ('pl', 'do 4 500', ['Dom 4'], 'none'),
    ('en', 'pay 4 500', ['PayPal 4'], 'none'),
    ('en', 'send 4 500', ['Sender 4'], 'none'),
    ('en', 'send 4 500epic', ['4'], 'none'),
    ('en', 'ro 4 500', ['Room 4'], 'none'),
    ('en', '4 500 club', ['Club 500'], 'none'),
    ('en', 'Room 4 500', ['Room 4', 'Room'], 'none'),
    ('de', 'an 4 5', ['Anna 4'], 'none'),
    ('en', '4 5', ['4'], 'none'),
    ('en', '5 to 4', ['4'], 'send null 4?'),
    // The start of a contact's name is not everything.
    ('en', 'Max Pay', ['Max Payton'], 'send null Max Payton?'),
    ('en', 'Max Pay for lunch', ['Max Payton'], 'send null Max Payton?'),
    ('en', 'All Pay', ['All Payments'], 'send null All Payments?'),
    ('de', 'Max Sende', ['Max Sender'], 'send null Max Sender?'),
    ('de', 'Max für Urlaub', ['Max für Urlaub GmbH'], 'send null Max für Urlaub GmbH?'),
    ('zh', '全部付', ['全部付款公司'], 'none'),
    ('en', 'bt labs 101', ['BT Labs', 'BT Labs 101 Sp'], 'send null BT Labs 101 Sp/BT Labs?'),
    ('zh', 'berg给500', ['Berg 500'], 'none'),
    // A verb or a small word that only starts a name chooses nobody.
    ('en', '5 pay', ['PayPal'], 'send 5 '),
    ('en', '5 to send', ['Sender'], 'send 5 '),
    ('en', 'send max to pay.example.net for 4 500 EPIC', [], 'none'),
    ('de', 'von für Essen', ['Vonna'], 'none'),
    // Polish and Russian cases, whoever's name starts the same.
    ('pl', '5 Mai', ['Maja', 'Maik'], 'send 5 Maik/Maja?'),
    ('pl', 'send 5 to Mai', ['Maja', 'Maik'], 'send 5 Maik/Maja?'),
    ('pl', '5 Monice', ['Monika', 'Monicewicz'], 'send 5 Monicewicz/Monika?'),
    ('pl', '5 do Mai', ['Maja', 'Mai'], 'send 5 Mai/Maja?'),
    ('pl', '5 Mai', ['Maja', 'Mai'], 'send 5 Mai/Maja?'),
    ('pl', '5 Janowi', ['Jan', 'Janowicz'], 'send 5 Janowicz/Jan?'),
    ('pl', 'wyślij 5 Markowi', ['Marek', 'Markowicz'], 'send 5 Markowicz/Marek?'),
    ('pl', '5 do Marcie', ['Marta', 'Marcie'], 'send 5 Marcie/Marta?'),
    ('pl', '5 do Pawla', ['Paweł', 'Pawla'], 'send 5 Pawla/Paweł?'),
    ('pl', '5 do Anna', ['Anna', 'Anka'], 'send 5 Anna/Anka?'),
    ('pl', '5 do Maria', ['Maria', 'Marta'], 'send 5 Maria/Marta?'),
    ('ru', '5 Павлу', ['Павел', 'Павлухин'], 'send 5 Павлухин/Павел?'),
    ('ru', '5 для Льва', ['Лев', 'Львания'], 'send 5 Львания/Лев?'),
    ('ru', '5 от Петра', ['Пётр', 'Петра'], 'request 5 Петра/Пётр?'),
    // A figure or a word that may belong to a contact's name, or a second contact who may be meant: asks.
    ('de', 'an BT Labs 101 senden', ['BT Labs', 'BT Labs 101 Sp'], 'send null BT Labs/BT Labs 101 Sp?'),
    ('zh', '给 BT Labs 101 发', ['BT Labs', 'BT Labs 101 Sp'], 'send null BT Labs/BT Labs 101 Sp?'),
    ('de', 'an Anna max senden', ['Anna Maximilian', 'Anna'], 'send null Anna/Anna Maximilian?'),
    ('de', 'von Anna max anfordern', ['Anna Maximilian', 'Anna'], 'request null Anna/Anna Maximilian?'),
    ('pl', '5 do Stępnia', ['Stępień', 'Stępnia Nowak'], 'send 5 Stępnia Nowak/Stępień?'),
    ('zh', '支付5', ['支'], 'send 5 支?'),
    ('zh', '支付max', ['支'], 'send max 支?'),
    ('en', 'max from Lee 2 for 3 tickets', ['Lee 2', 'Max Lee Fromm', 'Tickets Plus'], 'send null Max Lee Fromm/Lee 2/Tickets Plus?'),
    ('pl', 'wyślij 5 Jan Za Stępnia', ['Jan', 'Jan Za', 'Jan Za Stępnia Sp', 'Jan Za Stępień 5'], 'send null Jan Za Stępnia Sp/Jan/Jan Za/Jan Za Stępień 5?'),
    ('en', 'to anna 4 500', ['Anna 4'], 'send null Anna 4?'),
    ('en', 'room 4 500', ['Room 4'], 'send null Room 4?'),
    ('pl', 'wyślij do BT Labs 101 za obiad', ['BT Labs', 'BT Labs 101 Sp'], 'send null BT Labs 101 Sp/BT Labs?'),
    ('en', 'from bob labs 101', ['Bob Labs', 'Labs 101'], 'request null Bob Labs/Labs 101?'),
    ('pl', '5 od Ucznia', ['Uczeń', 'Ucznia Nowak'], 'request 5 Ucznia Nowak/Uczeń?'),
    // Another contact, or a contact's name with the same figure or word in it, asks as well.
    ('de', 'an BT Labs 101 epic senden', ['BT Labs', 'BT Labs 101 Sp'], 'send null BT Labs/BT Labs 101 Sp?'),
    ('de', 'an BT Labs 102 senden', ['BT Labs', 'BT Labs 101 Sp'], 'send 102 BT Labs/BT Labs 101 Sp?'),
    ('de', 'an Anna max senden', ['Anna Nowak', 'Max Müller'], 'send null Anna Nowak/Max Müller?'),
    // What belongs to nobody else's name still fills.
    ('de', 'an BT Labs 102 senden', ['BT Labs', 'Anna'], 'send 102 BT Labs'),
    ('de', 'an Anna max senden', ['Anna Nowak', 'Tom'], 'send max Anna Nowak'),
    ('zh', '支付5给支', ['支'], 'send 5 支'),
  ];
  for (final (code, typed, names, reads) in named) {
    test('$code "$typed" with $names: $reads', () {
      final r = readHomeField(
        typed,
        words: homeWordsOf(lookupAppLocalizations(Locale(code))),
        people: [for (final n in names) HomePerson.contact(Contact(id: n, name: n, epicbox: hfEb))],
        classify: (t) => classifyScan(t, check: _check),
        read: (t) => readRecipient(t, defaultRelay: 'epicbox.example.org', listenPort: 3415),
      );
      final got = r.kind == HomeKind.none ? 'none' : '${r.verb.name} ${r.amount} ${r.matches.map((p) => p.name).join('/')}${r.unsure ? '?' : ''}';
      expect(got, reads, reason: '$r');
    });
  }

  test('the last filter only turns a person filled into a question: never another person, amount or message', () {
    const first = ['Anna', 'Jan', 'Jan Za', 'Stępień', 'Stępnia', 'Max', 'Maximilian', 'Lee', 'Marek', 'Maria', 'Оля', 'Олег', 'Лев', 'BT Labs', 'Room', 'Tickets', '支', '付明', '小明', '安娜', 'สมชาย', 'พร', 'An', 'Od'];
    const last = ['', '', '', ' 4', ' 5', ' 101', ' 101 Sp', ' Nowak', ' Müller', ' Sp', ' 付', ' Maximilian'];
    const amounts = ['5', '4', '101', '4 500', '2,5', '5 epic', 'max', ''];
    final random = Random(20270102);
    T one<T>(List<T> of) => of[random.nextInt(of.length)];
    var filled = 0, asks = 0;
    for (final locale in AppLocalizations.supportedLocales) {
      final words = homeWordsOf(lookupAppLocalizations(locale));
      String? small(Set<String> of) => random.nextInt(3) == 0 ? null : one(of.toList());
      for (var i = 0; i < 1500; i++) {
        final names = {for (var n = 1 + random.nextInt(4); n > 0; n--) '${one(first)}${one(last)}'}.toList();
        final who = random.nextInt(4) == 0 ? one(first) : one(names), amount = one(amounts);
        final verb = small({...words.send, ...words.request}), to = small({...words.to, ...words.from});
        final order = random.nextInt(4);
        final sentence = [
          if (order != 2) ?verb,
          if (order == 0) amount,
          ?to,
          who,
          if (order != 0) amount,
          if (order == 2) ?verb,
          if (random.nextInt(4) == 0) ...[one(words.message.toList()), one(['3 tickets', 'Stępnia', 'lunch', '午餐'])],
        ].where((w) => w.isNotEmpty).join(random.nextInt(5) == 0 && locale.languageCode != 'en' ? '' : ' ');
        final people = [for (final n in names) HomePerson.contact(Contact(id: n, name: n, epicbox: hfEb))];
        ScannedCode classify(String t) => classifyScan(t, check: _check);
        RecipientInput read(String t) => readRecipient(t, defaultRelay: 'epicbox.example.org', listenPort: 3415);
        final was = readHomeFieldUnasked(sentence, people: people, classify: classify, read: read, words: words);
        final now = readHomeField(sentence, people: people, classify: classify, read: read, words: words);
        final reason = '$locale "$sentence" with $names: $was, then $now';
        if (was.kind == HomeKind.person && !was.unsure) filled++;
        if ('$now' == '$was') continue;
        asks++;
        expect((was.kind, was.unsure, now.kind, now.unsure), (HomeKind.person, false, HomeKind.person, true), reason: reason);
        expect((now.verb, now.message, now.first), (was.verb, was.message, was.first), reason: reason);
        expect(now.matches.take(was.matches.length), was.matches, reason: reason);
        expect(now.amount, anyOf(isNull, was.amount), reason: reason);
      }
    }
    // Both happen often: what nobody else may be meant by is still filled.
    expect(asks, greaterThan(1000));
    expect(filled - asks, greaterThan(1000));
  });

  test('a request written without spaces is no host name; a host name without an amount stays one', () {
    final th = homeWordsOf(lookupAppLocalizations(const Locale('th'))), zh = homeWordsOf(lookupAppLocalizations(const Locale('zh')));
    for (final typed in ['ขอ5จากpay.example.net', 'ขอ5จากpay.example.net สำหรับ อาหาร']) {
      final r = _read(typed, words: th);
      expect(r.kind, HomeKind.address, reason: '$r');
      expect(r.verb, HomeVerb.request, reason: '$r');
      expect(r.amount, const HomeAmount('5'), reason: '$r');
      expect(r.address, contains('//pay.example.net'), reason: '$r');
    }
    expect('${_read('给我.example.net', words: zh)}', '${_read('给我.example.net')}');
  });

  test('a small word written against a host name is no part of it', () {
    final th = homeWordsOf(lookupAppLocalizations(const Locale('th'))), zh = homeWordsOf(lookupAppLocalizations(const Locale('zh')));
    for (final (typed, words) in [('给pay.example.net 发 5', zh), ('给pay.example.net 5', zh), ('5 给pay.example.net', zh), ('โอน 5 ให้pay.example.net', th)]) {
      final r = _read(typed, words: words);
      expect(r.address, contains('//pay.example.net'), reason: '$typed: $r');
      expect(r.verb, HomeVerb.send);
      expect(r.amount, const HomeAmount('5'));
    }
    expect(_read('给pay.example.net', words: zh).kind, HomeKind.none);
  });

  test('an address ends where the sentence goes on: no host name ends in "net用于午餐"', () {
    final zh = homeWordsOf(lookupAppLocalizations(const Locale('zh')));
    for (final (typed, address, message) in [
      ('5给https://pay.example.net用于午餐', '//pay.example.net:443', '午餐'),
      ('5 https://pay.example.net用于午餐', '//pay.example.net:443', '午餐'),
      ('5给https://pay.example.net/a，用于午餐', '/a', '午餐'),
      ('5 to https://pay.example.net/wallet，支付', '/wallet，支付', null),
    ]) {
      final r = _read(typed, words: zh);
      expect((r.kind, r.verb, r.amount, r.message), (HomeKind.address, HomeVerb.send, const HomeAmount('5'), message), reason: '$typed: $r');
      expect(r.address, endsWith(address), reason: '$typed: $r');
    }
    for (final typed in ['5给https://pay.example.net用于lunch', '5 to https://pay.example.net用于lunch']) {
      expect(_read(typed, words: zh).kind, HomeKind.none, reason: typed);
    }
    expect(_read('5 to https://pay.example.net用于午餐').kind, HomeKind.none);
  });

  test('the path of an address is never cut nor read as a word', () {
    final zh = homeWordsOf(lookupAppLocalizations(const Locale('zh'))), th = homeWordsOf(lookupAppLocalizations(const Locale('th')));
    for (final (typed, words, path) in [
      ('5 to https://pay.example.net/wallet/支付', zh, '/wallet/支付'),
      ('5 https://pay.example.net/收款', zh, '/收款'),
      ('pay.example.net/收款 5', zh, '/收款'),
      ('给 https://pay.example.net/支付 5', zh, '/支付'),
      ('5 https://pay.example.net/ขอ', th, '/ขอ'),
    ]) {
      final r = _read(typed, words: words);
      expect(r.kind, HomeKind.address, reason: '$typed: $r');
      expect(r.verb, HomeVerb.send, reason: '$typed: $r');
      expect(r.address, endsWith(path), reason: '$typed: $r');
    }
  });

  test('a payment code after a word that asks is no request', () {
    expect(_read('fordere $hfRequest', words: homeWordsOf(lookupAppLocalizations(const Locale('de')))).kind, HomeKind.none);
  });

  test('a long paste is read at once', () {
    final zh = homeWordsOf(lookupAppLocalizations(const Locale('zh')));
    final w = Stopwatch()..start();
    _read('付给转' * 5000, words: zh);
    _read('za do od ' * 3000, words: homeWordsOf(lookupAppLocalizations(const Locale('pl'))));
    expect(w.elapsedMilliseconds, lessThan(5000));
  });

  for (final locale in AppLocalizations.supportedLocales) {
    final l = lookupAppLocalizations(locale);
    final words = homeWordsOf(l);

    test('$locale: the field and the tour show a sentence the field reads', () {
      for (final shown in [l.deskOvFieldExample, l.deskTourFieldText]) {
        final sentence = RegExp('[“„«]([^”“»]+)[”“»]').firstMatch(shown)!.group(1)!;
        // Polish and Russian decline a person's name, so their example names a company.
        final name = sentence.contains('BT Labs') ? 'BT Labs' : 'Anna';
        final who = HomePerson.contact(Contact(id: 'who', name: name, epicbox: hfEb));
        final r = readHomeField(
          sentence,
          words: words,
          people: [who],
          classify: (t) => classifyScan(t, check: _check),
          read: (t) => readRecipient(t, defaultRelay: 'epicbox.example.org', listenPort: 3415),
        );
        expect(r.kind, HomeKind.person, reason: '$sentence: $r');
        expect(r.verb, HomeVerb.send, reason: '$sentence: $r');
        expect(r.matches, [who], reason: '$sentence: $r');
        expect(r.exact && !r.unsure, isTrue, reason: '$sentence: $r');
        expect(r.amount, HomeAmount('5'), reason: '$sentence: $r');
        expect(r.message, isIn(['lunch', 'Mittagessen', 'obiad', 'обед', 'มื้อเที่ยง', '午餐']), reason: '$sentence: $r');
      }
    });

    test('$locale: what is read in English reads the same with this language’s words too', () {
      for (final c in homeCases.where((c) => c.kind != HomeKind.none)) {
        final a = _read(c.typed), b = _read(c.typed, words: words);
        expect('$b', '$a', reason: '${c.id} "${c.typed}"');
      }
    });

    test('$locale: an address and a phrase are never cut into words', () {
      final phrase = _read(hfPhrase, words: words);
      expect(phrase.kind, HomeKind.none);
      expect(phrase.query, '');
      for (final a in [hfEb, hfOnion, hfHttps, hfBtl]) {
        expect(_read(a, words: words).address, _read(a).address);
      }
    });
  }
}
