// SPDX-License-Identifier: Apache-2.0
/// The one test for a contact backed by a domain the app trusts.
library;

import 'history/domain_check_book.dart' show DomainStatus;
import 'models.dart' show PairingRecord;

/// What [isDomainBacked] reads of a contact: whether the domain it claims is proven by the
/// file the domain serves ([PairingRecord.domainStatus], `domain_check.dart`).
typedef DomainFacts = ({bool domainProven});

/// Whether [facts] is backed by a domain: the domain it claims is proven. No key is trusted
/// without that proof. Such a contact's relay move is a request the user accepts or refuses
/// (`relay_moves.dart`); any other contact's is followed on its own. Every caller goes
/// through here.
bool isDomainBacked(DomainFacts facts) => facts.domainProven;

extension PairingDomainFacts on PairingRecord {
  /// This pairing's facts for [isDomainBacked].
  DomainFacts get domainFacts => (domainProven: domainStatus == DomainStatus.proven);
}
