// SPDX-License-Identifier: Apache-2.0
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:epic_wallet/src/slate_files.dart';

void main() {
  const uuid = '0a1b2c3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d';

  final day = DateTime(2026, 12, 1, 23, 59);
  final today = fileDatePrefix();

  test('the date prefix is the local yy-mm-dd', () {
    expect(fileDatePrefix(day), '26-12-01');
    expect(fileDatePrefix(DateTime(2031, 1, 9)), '31-01-09');
    expect(fileDatePrefix(), matches(RegExp(r'^[0-9]{2}-[0-9]{2}-[0-9]{2}$')));
  });

  test('our files are named yy-mm-dd-<first 8 of the slate id>-<what>.<format>', () {
    expect(sendFileName(uuid, at: day), '26-12-01-0a1b2c3d-payment.tx');
    expect(invoiceFileName(uuid, at: day), '26-12-01-0a1b2c3d-invoice.tx');
    expect(finishedFileName(uuid, at: day), '26-12-01-0a1b2c3d-finished.tx');
    expect(sealedFileName(uuid, at: day), '26-12-01-0a1b2c3d-payment.epicsealed');
    expect(sealedFileName(uuid, text: 'BEGINEPICTX. abc. ENDEPICTX.', at: day), '26-12-01-0a1b2c3d-payment.epictx');
    expect(sendFileName('slate-1', at: day), '26-12-01-slate-1-payment.tx');
    expect(sendFileName(uuid), '$today-0a1b2c3d-payment.tx');
  });

  test('an answer is the answered file name plus .response, whatever made the file', () {
    expect(replyFileName(uuid, loaded: '26-12-01-0a1b2c3d-payment.tx', at: day), '26-12-01-0a1b2c3d-payment.tx.response');
    expect(replyFileName(uuid, loaded: '26-12-01-0a1b2c3d-invoice.tx', at: day), '26-12-01-0a1b2c3d-invoice.tx.response');
    expect(replyFileName(uuid, loaded: '26-12-01-0a1b2c3d-payment.epictx', at: day), '26-12-01-0a1b2c3d-payment.epictx.response');
    expect(replyFileName(uuid, loaded: '26-12-01-0a1b2c3d-payment.epicsealed', at: day), '26-12-01-0a1b2c3d-payment.epicsealed.response');
    expect(replyFileName(uuid, loaded: '/home/x/26-12-01-0a1b2c3d-payment-2.tx', at: day), '26-12-01-0a1b2c3d-payment-2.tx.response');
    // Another app's file and a 26.11.8 file keep their names.
    expect(replyFileName(uuid, loaded: 'Pool-4471.tx', at: day), 'Pool-4471.tx.response');
    expect(replyFileName(uuid, loaded: '0a1b2c3d.tx', at: day), '0a1b2c3d.tx.response');
    expect(replyFileName(uuid, loaded: 'withdrawal_42.slatepack', at: day), 'withdrawal_42.slatepack.response');
  });

  test('pasted or scanned text is answered under the name this app gives that file, dated today', () {
    expect(replyFileName(uuid, at: day), '26-12-01-0a1b2c3d-payment.tx.response');
    expect(replyFileName(uuid, loaded: '', at: day), '26-12-01-0a1b2c3d-payment.tx.response');
    expect(replyFileName(uuid, what: FileWhat.invoice, at: day), '26-12-01-0a1b2c3d-invoice.tx.response');
    expect(replyFileName(uuid, format: fileFormatOf('BEGINEPICSEALED. abc'), at: day), '26-12-01-0a1b2c3d-payment.epicsealed.response');
    expect(replyFileName(uuid, format: fileFormatOf('BEGINEPICTX. abc'), at: day), '26-12-01-0a1b2c3d-payment.epictx.response');
    expect(replyFileName(uuid, format: fileFormatOf('{"id":"x"}'), at: day), '26-12-01-0a1b2c3d-payment.tx.response');
  });

  test('a taken name gets -2, -3 after the what word', () {
    final taken = <String>{};
    String next(String name) {
      final n = uniqueFileName(name, taken.contains);
      taken.add(n);
      return n;
    }

    expect(next('26-12-01-ab12cd34-payment.tx'), '26-12-01-ab12cd34-payment.tx');
    expect(next('26-12-01-ab12cd34-payment.tx'), '26-12-01-ab12cd34-payment-2.tx');
    expect(next('26-12-01-ab12cd34-payment.tx'), '26-12-01-ab12cd34-payment-3.tx');
    expect(next('26-12-01-ab12cd34-payment.tx.response'), '26-12-01-ab12cd34-payment.tx.response');
    expect(next('26-12-01-ab12cd34-payment.tx.response'), '26-12-01-ab12cd34-payment-2.tx.response');
    expect(next('plain'), 'plain');
    expect(next('plain'), 'plain-2');
  });

  test('reading never looks at the file name', () {
    final json = utf8.encode('{"id":"x"}');
    // decodeSlateFile takes bytes only; any name picked is accepted, content decides.
    expect(decodeSlateFile(json), '{"id":"x"}');
    expect(() => decodeSlateFile(utf8.encode('hello.tx')), throwsA(anything));
  });
}
