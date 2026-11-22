// SPDX-License-Identifier: Apache-2.0
// The one predicate for a domain-backed contact (`domain_backed.dart`): a proven domain makes
// it; a claimed or refused domain does not, and no key does without the proof.
import 'package:epic_wallet/src/domain_backed.dart';
import 'package:epic_wallet/src/history/domain_check_book.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isDomainBacked', () {
    test('a proven domain is; without the proof nothing is', () {
      expect(isDomainBacked((domainProven: true)), isTrue);
      expect(isDomainBacked((domainProven: false)), isFalse);
    });
  });

  group('PairingRecord.domainFacts', () {
    test('only a proven status counts as proven', () {
      final api = FakeWalletSession().pairing;
      PairingRecord seed(String name, {String? domain, DomainStatus? status}) => api.seedPaired(name: name, peerDomain: domain, domainStatus: status);

      expect(seed('None').domainFacts.domainProven, isFalse);
      expect(seed('Claimed', domain: 'a.example').domainFacts.domainProven, isFalse);
      expect(seed('Refused', domain: 'b.example', status: DomainStatus.refused).domainFacts.domainProven, isFalse);
      expect(isDomainBacked(seed('Proven', domain: 'c.example', status: DomainStatus.proven).domainFacts), isTrue);
    });
  });
}
