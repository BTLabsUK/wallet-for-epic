// SPDX-License-Identifier: Apache-2.0
// The scanner reads a QR code drawn light on dark, as Epic Pay's Receive screen shows its
// address (`epic:<key>@<relay>`, light modules on its dark theme). Decodes with zxing-cpp, the
// library both the phone and desktop scanners use.
//
//   LD_LIBRARY_PATH=<folder of libflutter_zxing.so> flutter test test/scan/inverted_qr_test.dart
//
// The Linux build bundles the library (build/linux/x64/*/bundle/lib). Without it the test is
// skipped.
import 'dart:ffi';
import 'dart:typed_data';

import 'package:epic_wallet/src/ui/scanner_backend.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_zxing/flutter_zxing.dart' as zxing;

/// Epic Pay's QR text: `epic:` and its Epicbox address.
const _epicPay =
    'epic:esXbXzdeNWG61qZ8GWhA8jVSxVWTFXzhfSpkyUEqxHFXByWDCHnx@epicbox.stackwallet.com';

final String? _skip = () {
  try {
    DynamicLibrary.open('libflutter_zxing.so');
    return null;
  } on ArgumentError {
    return 'needs libflutter_zxing.so on LD_LIBRARY_PATH';
  }
}();

/// [text] as a QR picture, one byte of luma per pixel, with a quiet zone of [margin] pixels;
/// light modules on a dark ground when [inverted].
(Uint8List, int, int) _picture(String text, {required bool inverted, int margin = 40}) {
  final code = zxing.zx.encodeBarcode(contents: text, params: zxing.EncodeParams(width: 300, height: 300));
  expect(code.isValid, isTrue, reason: code.error);
  final w = code.width!, h = code.height!, data = code.data!;
  final width = w + 2 * margin, height = h + 2 * margin;
  final out = Uint8List(width * height)..fillRange(0, width * height, 255);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      out[(y + margin) * width + x + margin] = data[y * w + x];
    }
  }
  if (inverted) {
    for (var i = 0; i < out.length; i++) {
      out[i] = 255 - out[i];
    }
  }
  return (out, width, height);
}

String? _read((Uint8List, int, int) picture) {
  final (bytes, width, height) = picture;
  final code = zxing.zx.readBarcode(bytes, qrDecodeParams(zxing.ImageFormat.lum, width, height));
  return code.isValid ? code.text : null;
}

void main() {
  test('a dark-on-light code reads', () {
    expect(_read(_picture(_epicPay, inverted: false)), _epicPay);
  }, skip: _skip);

  test('a light-on-dark code reads, as Epic Pay draws its address', () {
    expect(_read(_picture(_epicPay, inverted: true)), _epicPay);
  }, skip: _skip);
}
