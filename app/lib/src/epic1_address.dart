// SPDX-License-Identifier: Apache-2.0
/// A bare epic1 address checked without a wallet: `epic1…` on mainnet, `tepic1…` on the test
/// networks, lower case, bech32m with a good checksum. The signed btlabs.json and
/// `app-config.toml` are read with it before any wallet is open; LEPIC's `readLink` stays the
/// check where one is.
library;

const _charset = 'qpzry9x8gf2tvdw0s3jn54khce6mua7l';
const _bech32mConst = 0x2bc830a3;

/// Whether [text] is a bare epic1 address of [network] (`mainnet` takes `epic`, any other
/// `tepic`): no `epic:` scheme, no query, no spaces, a bech32m checksum that holds.
bool isEpic1Address(String text, {String network = 'mainnet'}) {
  final hrp = network == 'mainnet' ? 'epic' : 'tepic';
  if (text.length > 2048 || !text.startsWith('${hrp}1')) return false;
  final data = text.substring(hrp.length + 1);
  if (data.length < 7) return false;
  final values = <int>[];
  for (final unit in data.codeUnits) {
    final v = _charset.indexOf(String.fromCharCode(unit));
    if (v < 0) return false;
    values.add(v);
  }
  return _polymod([..._expand(hrp), ...values]) == _bech32mConst;
}

List<int> _expand(String hrp) => [
  for (final c in hrp.codeUnits) c >> 5,
  0,
  for (final c in hrp.codeUnits) c & 31,
];

int _polymod(List<int> values) {
  const gen = [0x3b6a57b2, 0x26508e6d, 0x1ea119fa, 0x3d4233dd, 0x2a1462b3];
  var chk = 1;
  for (final v in values) {
    final top = chk >> 25;
    chk = ((chk & 0x1ffffff) << 5) ^ v;
    for (var i = 0; i < 5; i++) {
      if ((top >> i) & 1 == 1) chk ^= gen[i];
    }
  }
  return chk;
}
