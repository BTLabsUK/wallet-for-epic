// SPDX-License-Identifier: Apache-2.0
// History files and the archive calls of one wallet. Ported from the tests in
// app/rust/src/core/export.rs and the history calls of core/session.rs. Sealing is LEPIC's and
// runs in integration_test/history_test.dart.
import 'dart:convert';
import 'dart:io';

import 'package:epic_wallet/src/history/export.dart';
import 'package:epic_wallet/src/history/merge.dart';
import 'package:epic_wallet/src/history/meta_store.dart';
import 'package:epic_wallet/src/history/tx_rates.dart';
import 'package:epic_wallet/src/history/wallet_history.dart';
import 'package:epic_wallet/src/rates/rates_models.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher _invalid(String message) => throwsA(
  isA<WalletError>()
      .having((e) => e.kind, 'kind', WalletErrorKind.invalidArgument)
      .having((e) => e.message, 'message', message),
);

TxEntry _tx(String note, String counterparty) => fakeTx(
  key: 's:1',
  id: 1,
  slateId: '1',
  kind: TxKind.sent,
  status: TxStatus.confirmed,
  createdAtUnix: 1790000000,
  blockHeight: BigInt.from(12),
  amountCredited: BigInt.from(50000000),
  amountDebited: BigInt.from(200000000),
  fee: BigInt.from(800000),
  numInputs: 1,
  kernelExcess: '08ab',
  counterparty: counterparty,
  note: note,
);

void main() {
  group('csv', () {
    test('dates a payment by its block, one of a history file by the file', () {
      String dateOf(TxSource source) {
        final tx = fakeTx(key: 's:1', createdAtUnix: 1790000000, blockHeight: BigInt.from(12), blockTimeUnix: 1790003600, source: source);
        return historyCsv([tx], BigInt.from(40)).split('\n')[1].split(',').first;
      }

      expect(dateOf(TxSource.wallet), isoUtc(1790003600));
      expect(dateOf(TxSource.imported), isoUtc(1790000000));
    });

    test('quotes and defuses formulas', () {
      final out = historyCsv([
        _tx('rent, "march"\nsecond line', '=HYPERLINK("x")'),
      ], BigInt.from(40));
      final firstBreak = out.indexOf('\n');
      expect(out.substring(0, firstBreak), csvHeader);
      expect(
        out.substring(firstBreak + 1),
        '2026-09-21T14:13:20Z,Sent,Completed,-1.492,0.008,'
        '"\'=HYPERLINK(""x"")","rent, ""march""\nsecond line",1,08ab,12,,,,,,,,,\n',
      );
      expect(epicDecimal(BigInt.from(5)), '0.00000005');
    });

    test('the header keeps the first sixteen columns and ends with the rate at payment time', () {
      expect(
        csvHeader,
        'date,type,status,amount_epic,fee_epic,counterparty,note,slate_id,kernel,block_height,'
        'label,method,user_fields,payment_id,fiat_value,fiat_currency,'
        'rate_currency,rate_at_tx_time,value_at_tx_time',
      );
    });

    TxEntry received({String? sender, List<SlateMessage> messages = const [], PaymentRate? rate, BigInt? credited}) => fakeTx(
      key: 's:r',
      id: 3,
      slateId: 'r',
      kind: TxKind.received,
      status: TxStatus.confirmed,
      createdAtUnix: 1790000000,
      blockHeight: BigInt.from(12),
      amountCredited: credited ?? BigInt.from(250000000),
      messages: [if (sender != null) SlateMessage(role: SlateRole.sender, text: sender), ...messages],
      fiatRate: rate,
    );

    List<String> fields(String csvLine) => csvLine.split(',');

    test('payment_id is the sender message, else the receiver message', () {
      expect(paymentId(received(messages: const [SlateMessage(role: SlateRole.sender, text: 'POS-4')])), 'POS-4');
      expect(paymentId(received(messages: const [SlateMessage(role: SlateRole.receiver, text: 'INV-9')])), 'INV-9');
      expect(
        paymentId(received(messages: const [
          SlateMessage(role: SlateRole.receiver, text: 'R'),
          SlateMessage(role: SlateRole.sender, text: 'S'),
        ])),
        'S',
      );
      expect(paymentId(received()), '');
      expect(paymentId(received(sender: '  \u200b  ')), '');
      // Control, bidi and zero-width characters go; whitespace folds; nothing is cut.
      final long = 'x' * 300;
      expect(paymentId(received(sender: 'a\u202eb\u0000c\n\n d\u200be')), 'a b c d e');
      expect(paymentId(received(sender: long)), long);
    });

    test('a payment id with commas, quotes and a line break stays one quoted field', () {
      final out = historyCsv([
        received(messages: const [SlateMessage(role: SlateRole.sender, text: 'table 4, "late"\nsecond')]),
      ], BigInt.from(40));
      // The line break is folded to a space, the quotes doubled, the field quoted.
      expect(out.split('\n')[1], endsWith(',"table 4, ""late"" second",,,,,'));
      expect(out.trim().split('\n'), hasLength(2));
    });

    test('a payment id that could be a formula is defused', () {
      final out = historyCsv([received(sender: '=SUM(A1)')], BigInt.from(40));
      expect(out.split('\n')[1], endsWith(",'=SUM(A1),,,,,"));
    });

    test('fiat value and currency come from the price noted with the payment', () {
      const rate = PaymentRate(price: 0.0123, currency: 'usd', atUnix: 1790000000);
      final out = historyCsv([received(sender: 'ORDER-17', rate: rate)], BigInt.from(40));
      final row = fields(out.split('\n')[1]);
      expect(row.sublist(13, 16), ['ORDER-17', '0.03', 'USD']);
      // The amount column is the net amount in EPIC: 2.5 EPIC at 0.0123 is 0.03075.
      expect(row[3], '2.5');
    });

    test('a send is negative, a small amount keeps its sign only when it is not zero, BTC has 8 decimals', () {
      expect(fiatDecimal(BigInt.from(-150000000), 2.0, 'usd'), '-3.00');
      expect(fiatDecimal(BigInt.from(5), 0.01, 'usd'), '0.00');
      expect(fiatDecimal(BigInt.from(-5), 0.01, 'usd'), '0.00');
      expect(fiatDecimal(BigInt.from(250000000), 0.0000012, 'btc'), '0.00000300');
      expect(fiatDecimal(BigInt.from(123456789012), 1.0, 'eur'), '1234.57');
    });

    test('a payment with no price noted has empty fiat columns, whatever else it carries', () {
      final out = historyCsv([received(sender: 'ORDER-17')], BigInt.from(40));
      final row = fields(out.split('\n')[1]);
      expect(row.sublist(13, 16), ['ORDER-17', '', '']);
      expect(row, hasLength(19));
      // Every row has the header's number of fields.
      final plain = historyCsv([_tx('', '')], BigInt.from(40)).split('\n');
      expect(fields(plain[1]), hasLength(fields(plain[0]).length));
    });

    test('the rate columns hold the price at the payment time, and stay empty where it is not had', () {
      // 1790000000 falls in the hour starting 1789999200, the first point of the day series.
      final rates = TxRates(
        currency: 'btc',
        history: RatesHistory(
          code: 'btc',
          asOf: DateTime.utc(2026, 9, 22),
          expiresAt: DateTime.utc(2026, 9, 23),
          serial: 1,
          series: const {'1d': HistorySeries(step: 3600, start: 1789999200, values: [0.0000180968])},
        ),
      );
      final covered = received(sender: 'ORDER-17');
      final before = fakeTx(
        key: 's:old',
        id: 4,
        slateId: 'old',
        kind: TxKind.received,
        status: TxStatus.confirmed,
        createdAtUnix: 1700000000,
        blockHeight: BigInt.from(10),
        amountCredited: BigInt.from(100000000),
      );
      final lines = historyCsv([covered, before], BigInt.from(40), rates: rates).split('\n');
      // 2.5 EPIC at 0.0000180968 BTC is 0.000045242 BTC; BTC has 8 decimals.
      expect(fields(lines[1]).sublist(16), ['BTC', '0.0000180968', '0.00004524']);
      expect(fields(lines[1]), hasLength(19));
      // A payment before the series: the currency, no price, no value; never today's price.
      expect(fields(lines[2]).sublist(16), ['BTC', '', '']);
      // No rates at all: all three empty.
      final none = historyCsv([covered], BigInt.from(40)).split('\n');
      expect(fields(none[1]).sublist(16), ['', '', '']);
    });

    test('the CSV of a receipt with one confirmation says Confirming 1 of 3', () {
      final receipt = fakeTx(
        key: 'r:1',
        id: 2,
        slateId: '2',
        kind: TxKind.received,
        status: TxStatus.confirmed,
        createdAtUnix: 1790000000,
        blockHeight: BigInt.from(12),
        amountCredited: BigInt.from(100000000),
      );
      // Tip 12 is the block holding it: one confirmation.
      final line = historyCsv([receipt], BigInt.from(12), target: 3).split('\n')[1];
      expect(line, contains('Confirming 1 of 3'));
      // Without the wallet's count, the default.
      expect(historyCsv([receipt], BigInt.from(12)), contains('Confirming 1 of 6'));
      expect(line, isNot(contains('of 10')));
    });

    test('status words follow the app status chip', () {
      String words(TxEntry t, int? tip) =>
          statusWords(t, tip == null ? null : BigInt.from(tip), target: 3);
      final t = _tx('', '');
      // The sent fixture is in block 12: tip 13 is two confirmations of three.
      expect(words(t, 13), 'Confirming 2 of 3');
      expect(words(t, 14), 'Completed');
      expect(words(t, 21), 'Completed');
      expect(words(t, null), 'Completed');
      TxEntry with_({
        TxStatus? status,
        TxKind kind = TxKind.sent,
        int? id = 1,
        int? height,
      }) => fakeTx(
        id: id,
        kind: kind,
        status: status ?? TxStatus.awaitingConfirmation,
        blockHeight: height == null ? null : BigInt.from(height),
      );
      expect(
        words(with_(status: TxStatus.awaitingRecipient, height: 12), 21),
        'Waiting for recipient',
      );
      expect(words(with_(), 21), 'Waiting for a block');
      expect(words(with_(kind: TxKind.received), 21), 'Waiting for sender');
      expect(
        words(with_(kind: TxKind.received, id: null), 21),
        'Imported',
      );
      expect(
        words(with_(status: TxStatus.cancelled, id: null), 21),
        'Cancelled',
      );
      expect(typeWord(TxKind.coinbase), 'Mining reward');
    });

    test('dates are UTC, and no time a file names can throw', () {
      expect(isoUtc(0), '1970-01-01T00:00:00Z');
      expect(isoUtc(951782400), '2000-02-29T00:00:00Z');
      expect(isoUtc(1790000000), '2026-09-21T14:13:20Z');
      isoUtc(-9223372036854775808);
      isoUtc(9223372036854775807);
    });
  });

  group('payload', () {
    HistoryPayload valid() => HistoryPayload(
      chain: 'Mainnet',
      walletFp: '00',
      exportedAtUnix: 1,
      appVersion: 't',
      txs: [Record(slateId: 's', kind: 'Sent', status: 'Confirmed')],
    );

    test('round trips in the old core field names', () {
      final bytes = valid().encode();
      final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      expect(json.keys, [
        'format',
        'version',
        'chain',
        'wallet_fp',
        'exported_at_unix',
        'app_version',
        'last_confirmed_height',
        'txs',
        'contacts',
      ]);
      final back = HistoryPayload.decode(bytes);
      expect(back.txs.single.slateId, 's');
      expect(back.format, historyFormat);
    });

    test(
      'hostile contents are errors with the old sentences, never a crash',
      () {
        final junk = <String>[
          '',
          'null',
          '[]',
          '{}',
          '{"format":1}',
          '[' * 100000,
          '{"txs":[${List.filled(10, '{"amount_credited":1e400}').join(',')}]}',
          '\u{fffd}\u0000',
        ];
        for (final j in junk) {
          expect(
            () => HistoryPayload.decode(utf8.encode(j)),
            throwsA(isA<WalletError>()),
            reason: j.length > 40 ? j.substring(0, 40) : j,
          );
        }
        expect(
          () => HistoryPayload.decode(
            utf8.encode('{"format":"wfe-history","version":99}'),
          ),
          throwsA(isA<WalletError>()),
        );
        expect(
          () => HistoryPayload.decode(
            utf8.encode(
              '{"format":"wfe-history","version":99,"chain":"Mainnet","wallet_fp":"",'
              '"exported_at_unix":1,"app_version":""}',
            ),
          ),
          _invalid(historyNewer),
        );
        expect(
          () => HistoryPayload.decode([0xff, 0xfe]),
          _invalid(historyDamaged),
        );

        // Valid JSON with absurd values parses, and the merge and CSV cope with it.
        final odd = valid()
          ..txs.add(
            Record(
              slateId: 'x' * 10000,
              kind: '?',
              status: '?',
              amountCredited: (BigInt.one << 64) - BigInt.one,
              amountDebited: (BigInt.one << 64) - BigInt.one,
              fee: (BigInt.one << 64) - BigInt.one,
              createdAtUnix: -9223372036854775808,
              blockHeight: (BigInt.one << 64) - BigInt.one,
              outputCommits: List.filled(1000, ''),
            ),
          );
        final p = HistoryPayload.decode(odd.encode());
        final rows = mergeHistory(const [], Meta(records: p.txs));
        final txs = [for (final m in rows) m.tx];
        historyCsv(txs, (BigInt.one << 64) - BigInt.one);
        historyCsv(txs, BigInt.zero);
      },
    );
  });

  group('wallet history', () {
    late Directory dir;
    late WalletHistory history;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('wfe-hist-');
      history = await WalletHistory.open(dir.path, Chain.mainnet);
    });
    tearDown(() async {
      history.close();
      await dir.delete(recursive: true);
    });

    final live = [
      fakeTx(key: 'l:1', id: 1, slateId: 'a', kind: TxKind.sent),
      fakeTx(key: 'l:2', id: 2, slateId: 'self', kind: TxKind.sent),
      fakeTx(key: 'l:3', id: 3, slateId: 'self', kind: TxKind.received),
    ];

    test('a note goes on its row only, and blank clears it', () async {
      await history.setNote(live, 's:a', '  rent ');
      await history.setNote(live, 's:self', 'send side');
      final rows = history.transactions(live);
      String? note(int id) => rows.firstWhere((t) => t.id == id).note;
      expect(note(1), 'rent');
      expect(note(2), 'send side');
      expect(note(3), isNull);
      // Notes saved under an older key move to the row's key.
      await history.setNote(live, 's:a', null);
      expect(history.meta.notes.containsKey('s:a'), isFalse);
      final reopened = await WalletHistory.open(dir.path, Chain.mainnet);
      expect(reopened.meta.notes, {'s:self': 'send side'});
      reopened.close();
    });

    test(
      'contacts: add, replace, delete, sorted, with the old checks',
      () async {
        final bob = await history.saveContact(
          Contact(id: '', name: ' bob ', address: ' b@relay ', note: ' '),
        );
        expect(bob.id, hasLength(32));
        expect((bob.name, bob.address, bob.note), ('bob', 'b@relay', null));
        await history.saveContact(
          Contact(id: '', name: 'Alice', address: 'a@relay'),
        );
        expect(history.contacts().map((c) => c.name), ['Alice', 'bob']);
        // The desktop pays http(s) addresses too; the store keeps one as typed.
        final web = await history.saveContact(
          Contact(id: '', name: 'lol', address: 'http://llol'),
        );
        expect(web.address, 'http://llol');
        await history.deleteContact(web.id);
        await history.saveContact(
          Contact(id: bob.id, name: 'Bob', address: 'b@relay', note: 'x'),
        );
        expect(history.contacts().last.note, 'x');
        expect(
          () => history.saveContact(
            Contact(id: 'nope', name: 'n', address: 'a'),
          ),
          _invalid('no contact with id nope'),
        );
        expect(
          () => history.saveContact(
            Contact(id: '', name: ' ', address: 'a'),
          ),
          _invalid('the contact needs a name'),
        );
        // No address: a contact a pairing pays.
        final paired = await history.saveContact(Contact(id: '', name: 'n', address: ''));
        expect(paired.addresses, isEmpty);
        await history.deleteContact(paired.id);
        await history.deleteContact(bob.id);
        expect(history.contacts().map((c) => c.name), ['Alice']);
      },
    );

    test('export then import twice, and files of others are refused', () async {
      await history.saveContact(
        Contact(id: '', name: 'Bob', address: 'b@relay'),
      );
      await history.setNote(live, 's:a', 'rent');
      final payload = history.exportPayload(
        live,
        walletFp: 'fp',
        appVersion: 't',
        now: DateTime.fromMillisecondsSinceEpoch(1790000000000),
      );
      expect(payload.chain, 'Mainnet');
      expect(payload.txs, hasLength(3));
      expect(payload.txs.where((r) => r.note == 'rent'), hasLength(1));
      final file = payload.encode();

      final dirB = await Directory.systemTemp.createTemp('wfe-hist-b-');
      addTearDown(() => dirB.delete(recursive: true));
      final b = await WalletHistory.open(dirB.path, Chain.mainnet);
      addTearDown(b.close);
      final first = await b.importPayload(
        HistoryPayload.decode(file),
        const [],
        walletFp: 'fp',
      );
      expect(
        (first.merged, first.added, first.skipped, first.contactsAdded),
        // The two sides of the self-send share a slate id, so the old core's rule keeps one
        // record for both.
        (0, 2, 1, 1),
      );
      final again = await b.importPayload(
        HistoryPayload.decode(file),
        const [],
        walletFp: 'fp',
      );
      expect(
        (again.merged, again.added, again.skipped, again.contactsAdded),
        (0, 0, 3, 0),
      );
      final rows = b.transactions(const []);
      expect(rows.where((t) => t.note == 'rent'), hasLength(1));
      expect(rows.every((t) => t.source == TxSource.imported), isTrue);

      // The same records against a wallet that holds them live count as merged.
      final dirC = await Directory.systemTemp.createTemp('wfe-hist-c-');
      addTearDown(() => dirC.delete(recursive: true));
      final c = await WalletHistory.open(dirC.path, Chain.mainnet);
      addTearDown(c.close);
      final onLive = await c.importPayload(
        HistoryPayload.decode(file),
        live,
        walletFp: 'fp',
      );
      expect((onLive.merged, onLive.added), (2, 0));
      expect(c.transactions(live), hasLength(3), reason: 'no duplicates');

      expect(
        () => b.importPayload(
          HistoryPayload.decode(file),
          const [],
          walletFp: 'other',
        ),
        _invalid(historyOtherWallet),
      );
      final floonet = await WalletHistory.open(dirB.path, Chain.floonet);
      addTearDown(floonet.close);
      expect(
        () => floonet.importPayload(
          HistoryPayload.decode(file),
          const [],
          walletFp: 'fp',
        ),
        _invalid(historyOtherChain),
      );
    });

    test('a record with nothing to match by is skipped', () async {
      final payload = HistoryPayload(
        chain: 'Mainnet',
        walletFp: 'fp',
        exportedAtUnix: 1,
        appVersion: 't',
        txs: [Record(kind: 'Sent', status: 'Confirmed')],
      );
      final report = await history.importPayload(
        payload,
        const [],
        walletFp: 'fp',
      );
      expect((report.added, report.skipped), (0, 1));
    });

    test('a note on a scan-rebuilt row comes back by kind, block and amounts', () async {
      TxEntry scanRow(int id, int block, int amount) => fakeTx(
        key: 'l:$id',
        id: id,
        source: TxSource.restored,
        status: TxStatus.confirmed,
        blockHeight: BigInt.from(block),
        amountCredited: BigInt.from(amount),
      );
      final scan = [
        scanRow(7, 100, 50000000),
        scanRow(8, 101, 30000000),
        scanRow(9, 102, 20000000),
        scanRow(10, 102, 20000000),
      ];
      Record note(int block, int amount, String text) => Record(
        kind: 'Received',
        status: 'Confirmed',
        blockHeight: BigInt.from(block),
        amountCredited: BigInt.from(amount),
        note: text,
      );
      final payload = HistoryPayload(
        chain: 'Mainnet',
        walletFp: 'fp',
        exportedAtUnix: 1,
        appVersion: 't',
        txs: [
          note(100, 50000000, 'rent'),
          // Two scan rows look alike: no way to tell which one, so none gets the note.
          note(102, 20000000, 'twin'),
          note(500, 1, 'no such row'),
        ],
      );
      final first = await history.importPayload(payload, scan, walletFp: 'fp');
      expect((first.merged, first.added, first.skipped), (1, 0, 2));
      final rows = history.transactions(scan);
      String? noteOf(int id) => rows.firstWhere((t) => t.id == id).note;
      expect(noteOf(7), 'rent');
      expect([noteOf(8), noteOf(9), noteOf(10)], [null, null, null]);

      // A note typed since is not replaced without asking.
      await history.setNote(scan, 'l:7', 'mine');
      final again = await history.importPayload(payload, scan, walletFp: 'fp');
      expect((again.merged, again.skipped, again.applied), (0, 3, false));
      expect(again.conflicts.single.mine, 'mine');
      expect(history.transactions(scan).firstWhere((t) => t.id == 7).note, 'mine');
    });

    test('an export leaves out rows a scan rebuilt that have no note', () {
      final scan = [
        fakeTx(key: 'l:7', id: 7, source: TxSource.restored),
        fakeTx(key: 'l:8', id: 8, slateId: 'b'),
      ];
      final payload = history.exportPayload(
        scan,
        walletFp: 'fp',
        appVersion: 't',
      );
      expect(payload.txs.map((r) => r.slateId), ['b']);
    });

    test('the wallet fingerprint is the old core one', () {
      // SHA-256 of the key text, first 16 bytes, as Session::wallet_fp hashes it.
      expect(
        walletFingerprint('esKey@epicbox.epiccash.com'),
        walletFingerprint('esKey@other.relay:443'),
      );
      expect(walletFingerprint('esKey@x'), '2d7c1195d0d03c73ff5691d0d2d01add');
    });
  });
}
