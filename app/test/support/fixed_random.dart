// SPDX-License-Identifier: Apache-2.0
// Test helper: a `Random` that always gives the same fraction, so the jittered refresh timer is
// exact (0.5 is no jitter, 0 is 20 % early, 1 is 20 % late).
import 'dart:math';

class FixedRandom implements Random {
  const FixedRandom(this.fraction);

  final double fraction;

  @override
  double nextDouble() => fraction;

  @override
  bool nextBool() => fraction >= 0.5;

  @override
  int nextInt(int max) => (fraction * max).floor();
}
