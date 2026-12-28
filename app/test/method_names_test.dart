// SPDX-License-Identifier: Apache-2.0
// The one naming rule for a payment method on the phone: Epicbox, Link · HTTP, Link · Tor or
// Direct · File Transfer, in each language. HTTP and Tor are Link's transport and never a method on their own.
// The CSV's `method` column names them in English; the desktop's mapper is in
// test/desktop/method_names_test.dart.
import 'package:epic_wallet/src/checkout_request.dart' show looksForRequesterPost, requesterPoolWindow, waitsForRequester, waitsForShop;
import 'package:epic_wallet/src/history/domain_check_book.dart';
import 'package:epic_wallet/src/history/export.dart';
import 'package:epic_wallet/src/history/wallet_history.dart';
import 'package:epic_wallet/src/l10n.dart';
import 'package:epic_wallet/src/recipient.dart';
import 'package:epic_wallet/src/ui/common.dart' show TxPhase, txPhase, txRowMethod, txStatusLabel, txTitle;
import 'package:epic_wallet/src/ui/method_icons.dart';
import 'package:epic_wallet/src/ui/method_names.dart';
import 'package:epic_wallet/src/ui/payment_progress.dart' show paymentProgress;
import 'package:epic_wallet/src/ui/payment_steps.dart' show paymentStepWord;
import 'package:epic_wallet/src/ui/tx_details_screen.dart' show txExplanation;
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = englishStrings;

/// Epicbox, Link · HTTP, Link · Tor, Direct · File Transfer per language; Link stays Latin in en, de and pl; ru, zh and th name it in their own word, as Direct.
const _names = <String, List<String>>{
  'en': ['Epicbox', 'Link · HTTP', 'Link · Tor', 'Direct · File Transfer'],
  'de': ['Epicbox', 'Link · HTTP', 'Link · Tor', 'Direkt · Dateiübertragung'],
  'pl': ['Epicbox', 'Link · HTTP', 'Link · Tor', 'Bezpośrednio · Przesyłanie pliku'],
  'ru': ['Epicbox', 'Ссылка · HTTP', 'Ссылка · Tor', 'Напрямую · Передача файла'],
  'zh': ['Epicbox', '链接 · HTTP', '链接 · Tor', '直接 · 文件传输'],
  'th': ['Epicbox', 'ลิงก์ · HTTP', 'ลิงก์ · Tor', 'โดยตรง · โอนไฟล์'],
};

void main() {
  group('the phone names a method from one mapper', () {
    for (final MapEntry(key: lang, value: names) in _names.entries) {
      test('$lang: epicbox, http, tor and file', () {
        final l = lookupAppLocalizations(Locale(lang));
        expect([
          for (final t in ['epicbox', 'http', 'tor', 'file']) txMethodWord(l, t),
        ], names);
        expect([
          for (final k in RecipientKind.values) recipientMethodWord(l, k),
        ], [names[0], names[2], names[1], MethodIcons.epic1Name(l, Epic1Via.link)], reason: 'enum order: epicbox, tor, http, epic1');
      });
    }

    test('an unknown or missing transport reads Unknown, not a bare protocol', () {
      final l = lookupAppLocalizations(const Locale('en'));
      expect(txMethodWord(l, null), _l.txMethodUnknown);
      expect(txMethodWord(l, 'carrier-pigeon'), _l.txMethodUnknown);
    });

    test('no language names HTTP or Tor alone as a method', () {
      for (final lang in _names.keys) {
        final l = lookupAppLocalizations(Locale(lang));
        for (final t in ['http', 'tor']) {
          expect(txMethodWord(l, t), isNot(anyOf('HTTP', 'Tor')), reason: lang);
          expect(txMethodWord(l, t), endsWith(t == 'http' ? ' · HTTP' : ' · Tor'), reason: '$lang: Link\'s word, then the transport');
        }
      }
    });

    test('a contact\'s tag is the method its address is reached by', () {
      final l = lookupAppLocalizations(const Locale('de'));
      String tag(String address) => recipientMethodWord(l, parseRecipient(address).kind);
      expect(tag('esAbc@epicbox.epiccash.com'), 'Epicbox');
      expect(tag('https://pay.example.org:3415'), 'Link · HTTP');
    });
  });

  group('the CSV method column', () {
    test('names the four methods the way the app does, in English', () {
      expect(methodWord('epicbox'), 'Epicbox');
      expect(methodWord('http'), 'Link · HTTP');
      expect(methodWord('tor'), 'Link · Tor');
      expect(methodWord('file'), 'Direct · File Transfer');
      expect(methodWord(null), '');
      expect(methodWord('other'), 'other');
    });

    test('a row carries the name, not LEPIC\'s transport', () {
      TxEntry row(String? transport) => fakeTx(
        key: 's:$transport',
        id: 1,
        slateId: 's-$transport',
        kind: TxKind.sent,
        status: TxStatus.confirmed,
        createdAtUnix: 1790000000,
        blockHeight: BigInt.from(12),
        amountDebited: BigInt.from(200000000),
        transport: transport,
      );
      final lines = historyCsv([
        for (final t in ['epicbox', 'http', 'tor', 'file', null]) row(t),
      ], BigInt.from(40)).trim().split('\n');
      final methods = [for (final line in lines.skip(1)) line.split(',')[11]];
      expect(methods, ['Epicbox', 'Link · HTTP', 'Link · Tor', 'Direct · File Transfer', '']);
      expect(lines.join('\n'), isNot(contains(',http,')));
      expect(lines.join('\n'), isNot(contains(',tor,')));
    });
  });

  group('an epic1 exchange, which LEPIC lists as a file send', () {
    TxEntry row({Epic1Via? via, TxKind kind = TxKind.received, String slate = 's-1'}) => fakeTx(
      key: 's:$slate',
      id: 1,
      slateId: slate,
      kind: kind,
      status: TxStatus.confirmed,
      createdAtUnix: 1790000000,
      blockHeight: BigInt.from(12),
      amountCredited: kind == TxKind.received ? BigInt.from(100000000) : BigInt.zero,
      amountDebited: kind == TxKind.sent ? BigInt.from(100000000) : BigInt.zero,
      transport: 'file',
      epic1Via: via,
    );

    test('a link payment reads epic1 link in the row and the details, never Direct · File', () {
      for (final kind in [TxKind.received, TxKind.sent]) {
        final t = row(via: Epic1Via.link, kind: kind);
        expect(txRowMethod(_l, t), 'epic1 link');
        expect(txTitle(_l, t), 'epic1 link');
      }
    });

    test('an in-person code reads In person', () {
      final t = row(via: Epic1Via.inPerson);
      expect(txRowMethod(_l, t), 'In person');
      expect(txTitle(_l, t), 'In person');
    });

    test('a contact keeps its name as the title', () {
      expect(txTitle(_l, row(via: Epic1Via.link), contactName: 'Ana'), 'Ana');
    });

    test('a plain file receive keeps Direct · File', () {
      final t = row();
      expect(txRowMethod(_l, t), _l.methodShortFile);
      expect(txTitle(_l, t), _l.txIncomingPayment);
    });

    test('the archive keeps the mark by slate and puts it on the live row', () async {
      final history = WalletHistory.memory();
      await history.recordEpic1(['s-1'], Epic1Via.link);
      await history.recordEpic1(['s-1', 's-2'], Epic1Via.inPerson);
      final rows = history.transactions([row(), row(slate: 's-2'), row(slate: 's-3')]);
      expect({for (final t in rows) t.slateId: t.epic1Via}, {'s-1': Epic1Via.link, 's-2': Epic1Via.inPerson, 's-3': null});
      expect(history.meta.toJson()['epic1_payments'], {'s-1': 'link', 's-2': 'in_person'});
    });
  });

  group('a payment answered from a shop\'s checkout request', () {
    TxEntry row({CheckoutMark? mark = const CheckoutMark(domain: 'shop.example'), bool undelivered = false, BigInt? block, TxDelivery? delivery}) => fakeTx(
      key: 's:co',
      id: 1,
      slateId: 'co',
      kind: TxKind.sent,
      status: TxStatus.awaitingRecipient,
      createdAtUnix: 1790000000,
      blockHeight: block,
      amountDebited: BigInt.from(100000000),
      transport: 'file',
      epic1Via: Epic1Via.inPerson,
      flow: TxFlow.invoice,
      undelivered: undelivered,
      delivery: delivery,
      checkout: mark,
    );

    test('reads Shop, never In person', () {
      expect(txRowMethod(_l, row()), _l.txCheckoutMethod);
      expect(txRowMethod(_l, row(mark: null)), isNot(_l.txCheckoutMethod));
    });

    test('reads posted once this wallet found it in the pool, unless the answer never reached the shop', () {
      final posted = const CheckoutMark(domain: 'shop.example').asPosted();
      expect(txStatusLabel(_l, row(mark: posted), BigInt.from(10)), _l.deskCoStatusPosted);
      expect(txStatusLabel(_l, row(), BigInt.from(10)), isNot(_l.deskCoStatusPosted));
      expect(txStatusLabel(_l, row(mark: posted, undelivered: true), BigInt.from(10)), isNot(_l.deskCoStatusPosted));
    });

    test('reads Sending while its answer is on its way, then waits for the shop', () {
      final seen = [for (final d in [TxDelivery.sending, TxDelivery.sent]) txStatusLabel(_l, row(delivery: d), BigInt.from(10))];
      expect(seen, [_l.sendSending, _l.deskCoStatusWaiting]);
    });

    test('reads Not delivered while its answer did not reach the shop, on its page too, unless the shop refused it', () {
      final tip = BigInt.from(10);
      final lost = row(delivery: TxDelivery.failed);
      expect(txStatusLabel(_l, lost, tip), _l.txStatusNotDelivered);
      expect(txExplanation(_l, lost, tip), _l.deskInvPayerNotDeliveredTitle('shop.example'));
      expect(txExplanation(_l, row(), tip), _l.deskCoApproved('shop.example'));
      final refused = row(delivery: TxDelivery.failed, mark: const CheckoutMark(domain: 'shop.example', refused: true));
      expect(txStatusLabel(_l, refused, tip), isNot(_l.txStatusNotDelivered));
    });

    test('its Activity row, step word and progress reason keep the shop\'s mark over the plain wait', () {
      final posted = const CheckoutMark(domain: 'shop.example').asPosted();
      final tip = BigInt.from(10);
      for (final word in [paymentStepWord]) {
        expect(word(_l, row(mark: posted), tip), _l.deskCoStatusPosted);
        expect(word(_l, row(), tip), _l.deskCoStatusWaiting);
        // No checkout mark: an invoice this wallet paid, waiting for the requester's post.
        expect(word(_l, row(mark: null), tip), _l.deskInvPayDelivered);
      }
      final now = DateTime.fromMillisecondsSinceEpoch(1790000600 * 1000);
      expect(paymentProgress(_l, row(mark: posted), tip, now: now)?.reason, _l.deskCoStatusPosted);
      expect(paymentProgress(_l, row(), tip, now: now)?.reason, _l.deskCoStatusWaiting);
    });

    test('waits for its shop until this wallet finds it in the pool, while the shop could still post it', () {
      expect(waitsForShop(row()), isTrue);
      expect(waitsForShop(row(mark: const CheckoutMark(domain: 'shop.example').asPosted())), isFalse);
      expect(waitsForShop(row(mark: const CheckoutMark(domain: 'shop.example', refused: true))), isFalse);
      expect(waitsForShop(row(undelivered: true)), isFalse);
      expect(waitsForShop(row(block: BigInt.from(12))), isFalse);
      expect(waitsForShop(row(mark: null)), isFalse);
    });
  });

  group('an invoice payment answered from a paired request or an in-person code', () {
    TxEntry row({bool posted = false, bool undelivered = false, BigInt? block, TxFlow flow = TxFlow.invoice}) => fakeTx(
      key: 's:ip',
      id: 1,
      slateId: 'ip',
      kind: TxKind.sent,
      status: TxStatus.awaitingRecipient,
      createdAtUnix: 1790000000,
      blockHeight: block,
      amountDebited: BigInt.from(100000000),
      transport: 'file',
      epic1Via: Epic1Via.inPerson,
      flow: flow,
      undelivered: undelivered,
      issuerPosted: posted,
    );

    // r3 (1d7885c29): the requester's report is a label only; the lookup goes on until the
    // node takes the payment.
    test("waits for its requester until the node takes it; the requester's report does not stop it", () {
      expect(waitsForRequester(row()), isTrue);
      expect(waitsForRequester(row(posted: true)), isTrue);
      expect(waitsForRequester(row(undelivered: true)), isFalse);
      expect(waitsForRequester(row(block: BigInt.from(12))), isFalse);
      expect(waitsForRequester(row(flow: TxFlow.payment)), isFalse);
    });

    // A-06: a requester that never posts made every tip check a full refresh, for days.
    test('the tip check looks in the pool for it only for a while after paying', () {
      final paid = DateTime.fromMillisecondsSinceEpoch(1790000000 * 1000);
      expect(looksForRequesterPost(row(), paid.add(const Duration(minutes: 1))), isTrue);
      expect(looksForRequesterPost(row(), paid.add(requesterPoolWindow)), isFalse);
      expect(looksForRequesterPost(row(posted: true), paid), isTrue, reason: "the requester's word does not stop the lookup");
    });

    test("the requester's report is a label: the phase follows the core's entry", () {
      expect(txPhase(row(), BigInt.from(10)), TxPhase.waitingRecipient);
      expect(txPhase(row(posted: true), BigInt.from(10)), TxPhase.waitingRecipient);
      expect(txStatusLabel(_l, row(posted: true), BigInt.from(10)), _l.txStatusRequesterPosted);
    });
  });
}
