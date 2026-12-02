// SPDX-License-Identifier: Apache-2.0
// The archive file: format, atomic writes, damaged and newer files. Ported from the tests in
// app/rust/src/core/meta.rs.
import 'dart:convert';
import 'dart:io';

import 'package:epic_wallet/src/app_log.dart';
import 'package:epic_wallet/src/history/export.dart';
import 'package:epic_wallet/src/history/meta_store.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('wfe-meta-'));
  tearDown(() async {
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  File metaFile() => File('${dir.path}/$metaFileName');

  List<String> corruptCopies() =>
      dir
          .listSync()
          .whereType<File>()
          .where(
            (f) => f.uri.pathSegments.last.startsWith('$metaFileName.corrupt-'),
          )
          .map((f) => f.readAsStringSync())
          .toList()
        ..sort();

  test('round trips and writes atomically', () async {
    final store = await MetaStore.open(dir.path);
    expect(store.snapshot.notes, isEmpty);
    expect(metaFile().existsSync(), isFalse, reason: 'nothing written yet');

    await store.update((m) {
      m.notes['s:abc'] = 'rent';
      m.contacts.add(ContactRec(id: '1', name: 'Bob', address: 'addr'));
      m.blockTimes['10'] = 1790000000;
    });
    expect(File('${dir.path}/wfe_meta.tmp').existsSync(), isFalse);

    final reopened = await MetaStore.open(dir.path);
    expect(reopened.snapshot.notes['s:abc'], 'rent');
    expect(
      encodeJson(reopened.snapshot.toJson()),
      encodeJson(store.snapshot.toJson()),
    );
    // Compact, in the field order serde writes.
    expect(
      metaFile().readAsStringSync(),
      '{"version":1,"notes":{"s:abc":"rent"},"contacts":[{"id":"1","name":"Bob",'
      '"address":"addr"}],"annotations":{},"records":[],'
      '"block_times":{"10":1790000000},"kernel_heights":{}}',
    );
  });

  test('a write never recreates a deleted wallet directory', () async {
    final walletDir = Directory('${dir.path}/wallet')..createSync();
    final store = await MetaStore.open(walletDir.path);
    walletDir.deleteSync(recursive: true);
    await expectLater(
      store.update((m) => m.notes['k'] = 'v'),
      throwsA(isA<WalletError>()),
    );
    expect(walletDir.existsSync(), isFalse);
  });

  test('a delete stops the late writes of a store still open', () async {
    final store = await MetaStore.open(dir.path);
    await store.update((m) => m.notes['k'] = 'v');
    expect(metaFile().existsSync(), isTrue);
    await MetaStore.deleteFiles(dir.path);
    expect(metaFile().existsSync(), isFalse);
    await expectLater(
      store.update((m) => m.notes['k'] = 'w'),
      throwsA(
        isA<WalletError>().having((e) => e.kind, 'kind', WalletErrorKind.io),
      ),
    );
    expect(metaFile().existsSync(), isFalse);
    // A wallet made again in the same directory writes as before.
    final next = await MetaStore.open(dir.path);
    await next.update((m) => m.notes['k'] = 'x');
    expect(metaFile().existsSync(), isTrue);
  });

  test('a delete removes the damaged copies and leaves other files', () async {
    metaFile().writeAsStringSync('{ not json');
    await MetaStore.open(dir.path);
    final store = await MetaStore.open(dir.path);
    await store.update((m) => m.notes['k'] = 'v');
    File('${dir.path}/wfe_meta.tmp').writeAsStringSync('half');
    final other = File('${dir.path}/keep.json')..writeAsStringSync('{}');
    expect(corruptCopies(), hasLength(1));
    await MetaStore.deleteFiles(dir.path);
    expect(corruptCopies(), isEmpty);
    expect(metaFile().existsSync(), isFalse);
    expect(File('${dir.path}/wfe_meta.tmp').existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
    // A directory that is already gone is nothing to delete.
    await MetaStore.deleteFiles('${dir.path}/missing');
  });

  test('a failed update changes nothing', () async {
    final store = await MetaStore.open(dir.path);
    await expectLater(
      store.update((m) {
        m.notes['k'] = 'v';
        throw StateError('no');
      }),
      throwsStateError,
    );
    expect(store.snapshot.notes, isEmpty);
    expect(metaFile().existsSync(), isFalse);
    // The queue goes on after a failure.
    await store.update((m) => m.notes['k'] = 'v');
    expect(store.snapshot.notes['k'], 'v');
  });

  test('updates run one at a time, in order', () async {
    final store = await MetaStore.open(dir.path);
    await Future.wait([
      for (var i = 0; i < 20; i++) store.update((m) => m.notes['n$i'] = '$i'),
    ]);
    final reopened = await MetaStore.open(dir.path);
    expect(reopened.snapshot.notes, hasLength(20));
  });

  test('an unreadable file is moved aside, not lost', () async {
    metaFile().writeAsStringSync('{ not json');
    final store = await MetaStore.open(dir.path);
    expect(store.snapshot.notes, isEmpty);
    expect(corruptCopies(), ['{ not json']);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    // Valid JSON of the wrong shape is damaged too.
    metaFile().writeAsStringSync('{"notes":["a"]}');
    await MetaStore.open(dir.path);
    expect(corruptCopies(), [
      '{ not json',
      '{"notes":["a"]}',
    ], reason: 'the first damaged copy is kept');
  });

  test('a damaged file is logged without its contents', () async {
    const secret = 'rent to carol';
    final damaged = [
      '{"notes":{"s:1":"$secret"},x',
      '{"notes":{"s:1":"$secret"},"contacts":"$secret"}',
      '{"notes":{"s:1":"$secret"}',
    ];
    for (final text in damaged) {
      AppLog.use(MemoryLogSink());
      metaFile().writeAsStringSync(text);
      await MetaStore.open(dir.path);
      final log = await AppLog.sink.tail(1 << 16);
      expect(log, contains('$metaFileName is unreadable'), reason: text);
      expect(log, isNot(contains(secret)), reason: text);
    }
    // Bytes that are not UTF-8 are named by position only too.
    AppLog.use(MemoryLogSink());
    metaFile().writeAsBytesSync([...utf8.encode('{"notes":{"$secret'), 0xff]);
    await MetaStore.open(dir.path);
    expect(await AppLog.sink.tail(1 << 16), isNot(contains(secret)));
  });

  test('a newer file version is read but never rewritten', () async {
    const text = '{"version":99,"notes":{"a":"b"},"future_field":[1]}';
    metaFile().writeAsStringSync(text);
    final store = await MetaStore.open(dir.path);
    expect(store.snapshot.notes['a'], 'b', reason: 'still readable');
    await expectLater(
      store.update((m) => m.notes.clear()),
      throwsA(
        isA<WalletError>().having(
          (e) => e.message,
          'message',
          contains('newer version'),
        ),
      ),
    );
    expect(metaFile().readAsStringSync(), text);
  });

  test('older files without the newer fields still load', () async {
    metaFile().writeAsStringSync('{"notes":{"l:1":"x"}}');
    final store = await MetaStore.open(dir.path);
    expect(store.snapshot.notes['l:1'], 'x');
    expect(store.snapshot.version, metaVersion);
  });

  test('the retired invoice index and service labels of an older install open and are not written again', () async {
    metaFile().writeAsStringSync(
      '{"version":1,"notes":{"l:1":"x"},"invoice_index":3,"service_labels":{"es1@relay":"Shop"}}',
    );
    final store = await MetaStore.open(dir.path);
    expect(store.snapshot.notes['l:1'], 'x');
    expect(corruptCopies(), isEmpty, reason: 'the old fields are not damage');
    await store.update((m) => m.notes['l:2'] = 'y');
    final written = jsonDecode(metaFile().readAsStringSync()) as Map<String, Object?>;
    expect(written.containsKey('invoice_index'), isFalse);
    expect(written.containsKey('service_labels'), isFalse);
    expect((written['notes'] as Map)['l:1'], 'x');
  });

  test('a history file with the retired invoice index and service labels reads, without them', () {
    final old = HistoryPayload.fromJson({
      'format': 'wfe-history',
      'version': 1,
      'chain': 'Mainnet',
      'wallet_fp': 'fp',
      'exported_at_unix': 1,
      'app_version': 'old',
      'txs': <Object?>[],
      'contacts': <Object?>[],
      'invoice_index': 4,
      'service_labels': {'es1@relay': 'Shop'},
    });
    expect(old.walletFp, 'fp');
    expect(old.toJson().keys, isNot(anyOf(contains('invoice_index'), contains('service_labels'))));
  });

  test('the listing pins, paid request ids and link payments of an older install open and are not written again', () async {
    // As 26.11.x wrote them for a wallet that paid from a payment link.
    metaFile().writeAsStringSync(
      jsonEncode({
        'version': 1,
        'notes': {'l:1': 'x'},
        'name_service_pins': {
          '02ab:49d3': {'listing_key': '03cd', 'first_paid': 1799000000, 'last_paid': 1799000500},
        },
        'paid_requests': {'a1b2': 1799000500},
        'link_payments': {
          'slate-1': {
            'reqid': 'a1b2',
            'dkey': '02ab',
            'label': 'Shop',
            'amount': '250000000',
            'address': 'es1@relay',
            'paid_at': 1799000500,
            'told': [1],
          },
        },
      }),
    );
    final store = await MetaStore.open(dir.path);
    expect(store.snapshot.notes['l:1'], 'x');
    expect(corruptCopies(), isEmpty, reason: 'the old fields are not damage');
    await store.update((m) => m.notes['l:2'] = 'y');
    final written = jsonDecode(metaFile().readAsStringSync()) as Map<String, Object?>;
    for (final k in ['name_service_pins', 'paid_requests', 'link_payments']) {
      expect(written.containsKey(k), isFalse, reason: k);
    }
    expect((written['notes'] as Map)['l:1'], 'x');
  });

  test('every field the old core writes survives a rewrite', () async {
    final text = jsonEncode({
      'version': 1,
      'notes': {'s:a': 'n'},
      'contacts': [
        {'id': 'c', 'name': 'N', 'address': 'x@y', 'note': 'z'},
      ],
      'annotations': {
        'slate': {
          'counterparty': 'x@y',
          'finalized': true,
          'kernel_excess': '08ab',
          'finalized_at_unix': 5,
          'finalized_height': 6,
          'post_error': 'e',
          'post_refused': true,
          'cancelled_by': 'user',
          'kernel_absent_at': 7,
        },
      },
      'records': [
        {
          'slate_id': 's',
          'kernel_excess': 'k',
          'kernel_lookup_min_height': 1,
          'kind': 'Sent',
          'status': 'Confirmed',
          'confirmed': true,
          'created_at_unix': 2,
          'block_height': 3,
          'block_time_unix': 4,
          'amount_credited': 5,
          'amount_debited': 6,
          'fee': 7,
          'num_inputs': 1,
          'num_outputs': 2,
          'output_commits': ['c1'],
          'counterparty': 'x@y',
          'note': 'n',
          'ttl_cutoff_height': 9,
          'messages': {
            'messages': [
              {'id': '0', 'public_key': 'pk'},
            ],
          },
          'payment_proof': {'sender_address': 'a'},
          'status_detail': 'd',
          'cancel_reason': 'user',
          'exported_at_unix': 10,
        },
      ],
      'block_times': {'2': 1, '10': 2},
      'kernel_heights': {'k': 3},
      'block_time_misses': {'5': 100},
      'cache_node': 'https://node',
    });
    metaFile().writeAsStringSync(text);
    final store = await MetaStore.open(dir.path);
    await store.update((m) => m.notes['s:b'] = 'second');
    final back = jsonDecode(metaFile().readAsStringSync()) as Map;
    final want = jsonDecode(text) as Map;
    (want['notes'] as Map)['s:b'] = 'second';
    expect(back, want);
  });

  test('u64 values above 2^63-1 are kept as digits', () {
    final big = BigInt.parse('18446744073709551615');
    final r = Record(kind: 'Sent', status: 'Confirmed', amountCredited: big);
    final text = encodeJson(r.toJson());
    expect(text, contains('"amount_credited":18446744073709551615'));
    // Dart reads it back as a rounded double: the largest u64, never an error.
    expect(Record.fromJson(jsonDecode(text)).amountCredited, big);
    expect(
      () => Record.fromJson({...r.toJson(), 'amount_debited': 1e20}),
      throwsA(isA<MetaFormatException>()),
    );
    expect(
      () => Record.fromJson({...r.toJson(), 'amount_debited': -1}),
      throwsA(isA<MetaFormatException>()),
    );
  });

  group('records', () {
    Record rec(String status, int exported) => Record(
      slateId: 's',
      kind: 'Sent',
      status: status,
      exportedAtUnix: exported,
    );

    test('a later import fills gaps and updates the status when newer', () {
      final stored = rec('AwaitingRecipient', 100);
      expect(stored.mergeFrom(stored.copy()), isFalse);

      final later = rec('Confirmed', 200)
        ..confirmed = true
        ..note = 'rent'
        ..fee = BigInt.from(7)
        ..blockHeight = BigInt.from(9)
        ..outputCommits = ['c'];
      expect(stored.mergeFrom(later), isTrue);
      expect(stored.status, 'Confirmed');
      expect(stored.confirmed, isTrue);
      expect(stored.note, 'rent');
      expect(stored.fee, BigInt.from(7));
      expect(stored.blockHeight, BigInt.from(9));
      expect(stored.outputCommits, ['c']);
      expect(stored.exportedAtUnix, 200);

      // A newer file's edited note replaces the stored one.
      expect(
        stored.mergeFrom(rec('Confirmed', 250)..note = 'rent, March'),
        isTrue,
      );
      expect(stored.note, 'rent, March');

      // An older file fills gaps but never changes the status or an existing note.
      final older = rec('AwaitingRecipient', 50)
        ..note = 'old note'
        ..counterparty = 'bob';
      expect(stored.mergeFrom(older), isTrue);
      expect(stored.status, 'Confirmed');
      expect(stored.note, 'rent, March');
      expect(stored.counterparty, 'bob');

      // A newer file that is still pending does not undo a settled status.
      final stale = rec('AwaitingConfirmation', 300)..note = 'rent, March';
      expect(stored.mergeFrom(stale), isFalse);
      expect(stored.status, 'Confirmed');
    });

    test('the same transaction by slate, kernel or created output', () {
      Record r({String? slate, String? kernel, List<String>? commits}) =>
          Record(
            slateId: slate,
            kernelExcess: kernel,
            outputCommits: commits,
            kind: 'Sent',
            status: 'Confirmed',
          );
      expect(r(slate: 'a').sameTx(r(slate: 'a')), isTrue);
      expect(r(kernel: 'k').sameTx(r(slate: 'a', kernel: 'k')), isTrue);
      expect(r(commits: ['x', 'y']).sameTx(r(commits: ['y'])), isTrue);
      expect(r(slate: 'a').sameTx(r(slate: 'b')), isFalse);
      expect(r().sameTx(r()), isFalse, reason: 'nothing to match by');
    });

    test('a record without its required fields is damaged', () {
      expect(
        () => Record.fromJson({'kind': 'Sent', 'status': 'Confirmed'}),
        throwsA(isA<MetaFormatException>()),
      );
    });
  });

  test('how a request for anyone was shared round trips; a file without it reads as none', () async {
    final store = await MetaStore.open(dir.path);
    expect(store.snapshot.requestShared, isEmpty);
    await store.update((m) => m.notes['tx'] = 'a note');
    expect(jsonDecode(metaFile().readAsStringSync()).containsKey('request_shared'), isFalse);
    await store.update((m) => m.requestShared['req-1'] = 'qr');
    expect(jsonDecode(metaFile().readAsStringSync())['request_shared'], {'req-1': 'qr'});
    final back = await MetaStore.open(dir.path);
    expect(back.snapshot.requestShared, {'req-1': 'qr'});
    expect(RequestShared.fromStored('qr'), RequestShared.qr);
    expect(RequestShared.fromStored('file'), RequestShared.file);
    expect(RequestShared.fromStored('carrier pigeon'), isNull);
  });

  test('the answer to a paid request for anyone round trips; a finished one is dropped', () async {
    final store = await MetaStore.open(dir.path);
    await store.update((m) => m.requestAnswers['req-1'] = '{"sta":"I2","id":"req-1"}');
    expect(jsonDecode(metaFile().readAsStringSync())['request_answers'], {'req-1': '{"sta":"I2","id":"req-1"}'});
    final back = await MetaStore.open(dir.path);
    expect(back.snapshot.requestAnswers, {'req-1': '{"sta":"I2","id":"req-1"}'});
    await back.update((m) => m.requestAnswers.clear());
    expect(jsonDecode(metaFile().readAsStringSync()).containsKey('request_answers'), isFalse);
  });

  test('the file of a waiting request for anyone round trips; none is written when there is none', () async {
    final store = await MetaStore.open(dir.path);
    await store.update((m) => m.requestFiles['req-1'] = '{"sta":"I1","id":"req-1"}');
    expect(jsonDecode(metaFile().readAsStringSync())['request_files'], {'req-1': '{"sta":"I1","id":"req-1"}'});
    final back = await MetaStore.open(dir.path);
    expect(back.snapshot.requestFiles, {'req-1': '{"sta":"I1","id":"req-1"}'});
    await back.update((m) => m.requestFiles.clear());
    expect(jsonDecode(metaFile().readAsStringSync()).containsKey('request_files'), isFalse);
  });
}
