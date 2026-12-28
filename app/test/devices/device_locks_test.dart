// SPDX-License-Identifier: Apache-2.0
// The rules for coins another linked device holds: what a send notice holds, what a status does,
// the chain deciding, and each fallback when no word comes.
import 'package:epic_wallet/src/devices/device_locks.dart';
import 'package:epic_wallet/src/devices/device_model.dart';
import 'package:epic_wallet/src/models.dart' show DeviceEnding, KernelLocation;
import 'package:flutter_test/flutter_test.dart';

String _c(int i) => '08${i.toRadixString(16).padLeft(64, '0')}';

final _t0 = DateTime.utc(2026, 10, 27, 12);

HeldPayment _hold({HoldState state = HoldState.held, int? cutoff, int? posted, DateTime? at}) => HeldPayment(
  deviceId: 'd' * 32,
  slateId: 'slate-1',
  commitments: [_c(1), _c(2)],
  amount: BigInt.from(500),
  lockedAt: at ?? _t0,
  state: state,
  cutoffHeight: cutoff,
  postedHeight: posted,
);

void main() {
  group('a send notice', () {
    final body = {
      'slateId': 'slate-1',
      'inputs': [_c(1), _c(9)],
      'amount': '500',
      'fee': '7',
      'cutoffHeight': 1000,
      'createdAt': 1790000000,
    };

    test('holds the inputs this wallet has', () {
      final h = holdFromSend(deviceId: 'd' * 32, deviceName: 'Desktop', body: body, own: {_c(1), _c(2)}, now: _t0)!;
      expect(h.commitments, [_c(1)]);
      expect(h.amount, BigInt.from(500));
      expect(h.fee, BigInt.from(7));
      expect(h.state, HoldState.held);
      expect(h.deviceName, 'Desktop');
    });

    test('naming none of this wallet coins holds nothing', () {
      expect(holdFromSend(deviceId: 'd' * 32, deviceName: 'Desktop', body: body, own: {_c(5)}, now: _t0), isNull);
    });
  });

  group('a status notice', () {
    for (final s in ['cancelled', 'expired', 'failed', 'released']) {
      test('$s releases unspent coins', () {
        final h = applyStatus(_hold(), s, spent: const {}, now: _t0);
        expect(h.state, HoldState.released);
        expect(h.reason, s);
      });
    }

    test('a release of coins the chain shows spent makes it history', () {
      expect(applyStatus(_hold(), 'cancelled', spent: {_c(2)}, now: _t0).state, HoldState.spent);
    });

    test('finalized keeps them held, posted remembers its height', () {
      expect(applyStatus(_hold(), 'finalized', kernel: 'k', spent: const {}, now: _t0).state, HoldState.held);
      final posted = applyStatus(_hold(), 'posted', height: 900, spent: const {}, now: _t0);
      expect(posted.state, HoldState.posted);
      expect(posted.postedHeight, 900);
    });

    test('after a release here, a late posted only adds details', () {
      final byHand = releaseByHand(_hold(), _t0);
      expect(byHand.state, HoldState.byHand);
      final after = applyStatus(byHand, 'posted', height: 950, kernel: 'k1', spent: const {}, now: _t0);
      expect(after.state, HoldState.byHand);
      expect(after.postedHeight, 950);
      expect(after.kernel, 'k1');
    });

    test('a payment the clock freed is held again once its device says it is signed', () {
      final expired = sweepHold(_hold(cutoff: 1000), spent: const {}, tip: 1011, now: _t0);
      final signed = applyStatus(expired, 'finalized', kernel: '09${'6' * 64}', spent: const {}, now: _t0);
      expect(sweepHold(signed, spent: const {}, tip: 9000, now: _t0).state, HoldState.held);
      final timedOut = sweepHold(_hold(), spent: const {}, tip: null, now: _t0.add(holdMaxAge));
      expect(applyStatus(timedOut, 'posted', spent: const {}, now: _t0).state, HoldState.posted);
      // Nothing shows it is signed: the next sweep would free it again.
      expect(applyStatus(expired, 'finalized', spent: const {}, now: _t0).state, HoldState.expired);
    });

    test('a late notice never moves a confirmed payment back', () {
      for (final s in ['finalized', 'posted', 'cancelled', 'released']) {
        expect(applyStatus(_hold(state: HoldState.spent), s, spent: const {}, now: _t0).state, HoldState.spent);
      }
    });
  });

  group('the fallbacks', () {
    test('the chain showing a coin spent makes it history', () {
      expect(sweepHold(_hold(), spent: {_c(1)}, tip: 10, now: _t0).state, HoldState.spent);
    });

    test('past the cutoff and 10 blocks, unspent, it expired', () {
      expect(sweepHold(_hold(cutoff: 1000), spent: const {}, tip: 1010, now: _t0).state, HoldState.held);
      expect(sweepHold(_hold(cutoff: 1000), spent: const {}, tip: 1011, now: _t0).state, HoldState.expired);
    });

    test('posted: held past its cutoff, however long, until the chain or its device decides', () {
      final h = _hold(state: HoldState.posted, posted: 2000, cutoff: 2100);
      expect(sweepHold(h, spent: const {}, tip: 9000, now: _t0).state, HoldState.posted);
      expect(sweepHold(h, spent: const {}, tip: 9000, now: _t0.add(const Duration(days: 30))).state, HoldState.posted);
      expect(sweepHold(h, spent: const {}, tip: null, now: _t0.add(const Duration(days: 30))).state, HoldState.posted);
      // Mined, or cancelled or recovered on its device.
      expect(sweepHold(h, spent: {_c(1)}, tip: 9000, now: _t0).state, HoldState.spent);
      expect(applyStatus(h, 'cancelled', spent: const {}, now: _t0).state, HoldState.released);
      expect(releaseByHand(h, _t0).state, HoldState.byHand);
    });

    test('signed and not known as posted: held past its cutoff the same', () {
      final h = applyStatus(_hold(cutoff: 2100), 'finalized', kernel: '09${'6' * 64}', spent: const {}, now: _t0);
      expect(sweepHold(h, spent: const {}, tip: 9000, now: _t0.add(const Duration(days: 30))).state, HoldState.held);
      expect(sweepHold(h, spent: const {}, tip: null, now: _t0.add(const Duration(days: 30))).state, HoldState.held);
    });

    test('held 7 days, it is given up', () {
      final h = _hold();
      expect(sweepHold(h, spent: const {}, tip: null, now: _t0.add(const Duration(days: 6, hours: 23))).state, HoldState.held);
      expect(sweepHold(h, spent: const {}, tip: null, now: _t0.add(const Duration(days: 7))).state, HoldState.timedOut);
    });

    test('unlinking frees its device holds after the chain check', () {
      final other = HeldPayment(deviceId: 'e' * 32, slateId: 's2', commitments: [_c(3)], amount: BigInt.one, lockedAt: _t0);
      final spentOne = HeldPayment(deviceId: 'd' * 32, slateId: 's3', commitments: [_c(4)], amount: BigInt.one, lockedAt: _t0);
      final out = unlinkHolds([_hold(), other, spentOne], 'd' * 32, spent: {_c(4)}, now: _t0);
      expect(out.map((h) => h.state), [HoldState.unlinked, HoldState.held, HoldState.spent]);
    });

    test('release by hand frees only held coins, on this device', () {
      expect(releaseByHand(_hold(), _t0).state, HoldState.byHand);
      expect(releaseByHand(_hold(state: HoldState.spent), _t0).state, HoldState.spent);
    });

    test('the chain confirms from held or from any release', () {
      expect(sweepHold(releaseByHand(_hold(), _t0), spent: {_c(1)}, tip: 1, now: _t0).state, HoldState.spent);
      for (final s in [HoldState.released, HoldState.expired, HoldState.timedOut, HoldState.unlinked]) {
        expect(sweepHold(_hold(state: s), spent: {_c(2)}, tip: 1, now: _t0).state, HoldState.spent);
      }
    });
  });

  group('the kernel, when this device could look it up', () {
    final k = '09${'5' * 64}';
    HeldPayment posted({int? at = 2000}) => HeldPayment(
      deviceId: 'd' * 32,
      slateId: 'slate-1',
      commitments: [_c(1)],
      amount: BigInt.one,
      lockedAt: _t0,
      changedAt: _t0,
      state: HoldState.posted,
      postedHeight: at,
      kernel: k,
    );

    test('on chain: confirmed at its block, from any state but replaced', () {
      final found = {k: const KernelLocation(height: 2001, mmrIndex: 9)};
      for (final h in [posted(), posted().copyWith(state: HoldState.timedOut), posted().copyWith(state: HoldState.spent)]) {
        final out = sweepHold(h, spent: const {}, tip: 2002, now: _t0, kernels: found);
        expect(out.state, HoldState.spent);
        expect(out.minedHeight, 2001);
      }
    });

    test('off chain, coins unspent: it may still be mined, its coins stay held', () {
      final absent = <String, KernelLocation?>{k: null};
      expect(sweepHold(posted(), spent: const {}, tip: 9000, now: _t0, kernels: absent).state, HoldState.posted);
      expect(sweepHold(posted(), spent: const {}, tip: 9000, now: _t0).state, HoldState.posted);
      // Finalized and not posted: it may still be posted elsewhere.
      final finalized = posted(at: null).copyWith(state: HoldState.held);
      expect(sweepHold(finalized, spent: const {}, tip: 9000, now: _t0, kernels: absent).state, HoldState.held);
    });

    test('off chain while its coins are spent: another payment took them', () {
      final out = sweepHold(posted(), spent: {_c(1)}, tip: 2002, now: _t0, kernels: {k: null});
      expect(out.replaced, isTrue);
      expect(sweepHold(out, spent: {_c(1)}, tip: 2003, now: _t0).state, HoldState.released, reason: 'the coins alone never make it its spend again');
    });

    test('posted with no height, as 26.10.24 stored it: held the same', () {
      expect(sweepHold(posted(at: null), spent: const {}, tip: 5000, now: _t0.add(const Duration(days: 8)), kernels: {k: null}).state, HoldState.posted);
    });

    test('a posted notice without a height counts from this device height', () {
      expect(applyStatus(_hold(), 'posted', tip: 1234, spent: const {}, now: _t0).postedHeight, 1234);
      expect(applyStatus(_hold(), 'posted', height: 1200, tip: 1234, spent: const {}, now: _t0).postedHeight, 1200);
    });

    test('the lookup starts at least a day below the block it was made in', () {
      expect(kernelFloor(posted(), tip: 5000, now: _t0.add(const Duration(minutes: 10))), 2000 - holdPostedBlocks);
      expect(kernelFloor(posted(), tip: 100, now: _t0), 1);
    });
  });

  group('a coin freed by one payment and taken by the next', () {
    // Seen live on floonet: the device cancels a send, the next send takes the same coin and is
    // mined. The spend is the second payment's; the first stays as it ended.
    final first = HeldPayment(deviceId: 'd' * 32, slateId: 'first', commitments: [_c(1)], amount: BigInt.one, lockedAt: _t0, state: HoldState.released, reason: 'cancelled');
    final second = HeldPayment(deviceId: 'd' * 32, slateId: 'second', commitments: [_c(1)], amount: BigInt.two, lockedAt: _t0.add(const Duration(minutes: 1)), state: HoldState.posted);

    test('once spent, the newer payment is confirmed and the older one stays cancelled', () {
      final out = sweepHolds([first, second], spent: {_c(1)}, tip: 10, now: _t0);
      expect(out.map((h) => h.state), [HoldState.released, HoldState.spent]);
      expect(out.first.ending, first.ending);
    });

    test('the older payment\'s own cancel, coming late, does not take the spend', () {
      final stillHeld = HeldPayment(deviceId: 'd' * 32, slateId: 'first', commitments: [_c(1)], amount: BigInt.one, lockedAt: _t0);
      final spent = spentFor(stillHeld, [stillHeld, second], {_c(1)});
      expect(applyStatus(stillHeld, 'cancelled', spent: spent, now: _t0).state, HoldState.released);
    });

    test('an older payment still held when the newer one spent the coin was replaced: cancelled on its device', () {
      final stillHeld = HeldPayment(deviceId: 'd' * 32, slateId: 'first', commitments: [_c(1)], amount: BigInt.one, lockedAt: _t0);
      final out = sweepHolds([stillHeld, second], spent: {_c(1)}, tip: 10, now: _t0);
      expect(out.map((h) => h.state), [HoldState.released, HoldState.spent]);
      expect(out.first.replaced, isTrue);
      expect(out.first.ending, DeviceEnding.cancelled);
    });

    test('with no newer payment, a late landing still confirms the older one', () {
      expect(sweepHolds([first], spent: {_c(1)}, tip: 10, now: _t0).single.state, HoldState.spent);
    });
  });

  test('the book leaves out only held coins', () {
    final book = DeviceBook(
      deviceId: 'a' * 32,
      deviceName: 'Phone',
      holds: [_hold(), HeldPayment(deviceId: 'e' * 32, slateId: 's2', commitments: [_c(3)], amount: BigInt.one, lockedAt: _t0, state: HoldState.released)],
    );
    expect(book.heldCommitments, {_c(1), _c(2)});
    expect(DeviceBook.fromJson(book.toJson())!.heldCommitments, {_c(1), _c(2)});
  });
}
