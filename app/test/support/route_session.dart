// SPDX-License-Identifier: Apache-2.0
import 'package:epic_wallet/src/wallet_service.dart';

/// A fake session whose Epicbox route reads as LEPIC's `epicbox_through_tor` does: Epicbox
/// over Tor on, and a tor expected or running. Tor starts attach whatever the setting; a stop
/// after `expectTor` keeps the wait, as for a restart; any other stop goes direct.
class RouteSession extends FakeWalletSession {
  bool _over = false;
  bool _tor = false;
  bool _expected = false;

  @override
  Future<void> setEpicboxOverTor(bool on) async {
    _over = on;
    await super.setEpicboxOverTor(on);
  }

  @override
  Future<void> expectTor() async {
    _expected = true;
    _tor = true;
    await super.expectTor();
  }

  @override
  Stream<TorEvent> startTor({required String torBinary, String? libDir}) {
    _tor = true;
    _expected = false;
    return super.startTor(torBinary: torBinary, libDir: libDir);
  }

  @override
  Future<void> stopTor() {
    _tor = _expected;
    _expected = false;
    return super.stopTor();
  }

  @override
  Future<bool> epicboxThroughTor() async => _over && _tor;
}
