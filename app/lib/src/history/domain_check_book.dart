// SPDX-License-Identifier: Apache-2.0
/// What this wallet keeps of its contacts' domain checks (`domain_check.dart`), apart from the
/// rules so the meta file reads it without Flutter.
library;

/// Where a contact's domain claim stands. A host's state: the core only says proven or refused.
enum DomainStatus {
  /// The contact claims a domain; the file it serves has not proven it (not fetched yet, not
  /// reachable, or an answer that is no verdict).
  claimed,

  /// The file the domain serves lists a key that signed the claim.
  proven,

  /// The file was read and does not prove the claim.
  refused,
}

/// One contact's last domain check: [status], when it ran ([checkedAt], Unix ms), why it did not
/// prove ([reason], a short code or error name) and short hashes of the claim's domain and
/// attestation it was made for ([attestation]), so a changed claim is checked again.
class DomainCheckRec {
  const DomainCheckRec({required this.status, required this.checkedAt, this.reason, this.attestation});

  factory DomainCheckRec.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('domain check');
    final status = json['status'], checkedAt = json['checked_at'], reason = json['reason'], att = json['att'];
    final known = DomainStatus.values.where((s) => s.name == status).firstOrNull;
    if (known == null || checkedAt is! int || (reason != null && reason is! String) || (att != null && att is! String)) {
      throw const FormatException('domain check');
    }
    return DomainCheckRec(status: known, checkedAt: checkedAt, reason: reason as String?, attestation: att as String?);
  }

  final DomainStatus status;
  final int checkedAt;
  final String? reason;
  final String? attestation;

  Map<String, Object?> toJson() => {
    'status': status.name,
    'checked_at': checkedAt,
    if (reason != null) 'reason': reason,
    if (attestation != null) 'att': attestation,
  };

  @override
  bool operator ==(Object other) =>
      other is DomainCheckRec && other.status == status && other.checkedAt == checkedAt && other.reason == reason && other.attestation == attestation;

  @override
  int get hashCode => Object.hash(status, checkedAt, reason, attestation);
}

/// A checkout request this wallet paid: the shop's [domain] when it was checked (null: the
/// requester is unknown), and, once a shop route refused the answer and the payment was
/// cancelled, [refused] with the shop's reason ([why], null when it gave none).
class CheckoutMark {
  const CheckoutMark({this.domain, this.refused = false, this.why, this.posted = false});

  factory CheckoutMark.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('checkout');
    final domain = json['d'], end = json['end'], why = json['why'];
    if ((domain != null && domain is! String) || (end != null && end != 'refused') || (why != null && why is! String)) {
      throw const FormatException('checkout');
    }
    return CheckoutMark(domain: domain as String?, refused: end == 'refused', why: why as String?);
  }

  final String? domain;
  final bool refused;
  final String? why;

  /// This wallet found the payment in the node's pool (LEPIC's `invoicePosted`, raised by the
  /// refresh's pool lookup: a shop sends no notice). Read from the paid-invoice record when
  /// history merges, never stored with the mark.
  final bool posted;

  /// This mark with [posted] set.
  CheckoutMark asPosted() => CheckoutMark(domain: domain, refused: refused, why: why, posted: true);

  Map<String, Object?> toJson() => {
    if (domain != null) 'd': domain,
    if (refused) 'end': 'refused',
    if (why != null) 'why': why,
  };

  @override
  bool operator ==(Object other) => other is CheckoutMark && other.domain == domain && other.refused == refused && other.why == why && other.posted == posted;

  @override
  int get hashCode => Object.hash(domain, refused, why, posted);
}

/// The last check of each contact, by pairing id, the pairings a domain proof ended Verified,
/// the key each shop domain signed its checkout requests with ([requesters]) and the checkout
/// requests this wallet paid ([checkouts]). The meta file holds it under one key,
/// `domain_checks`, with its version; a file without the key has nothing recorded. Written only
/// when not empty, and not part of a history file.
class DomainCheckBook {
  DomainCheckBook({Map<String, DomainCheckRec>? checks, Map<String, int>? verified, Map<String, String>? requesters, Map<String, CheckoutMark>? checkouts})
    : checks = {...?checks},
      verified = {...?verified},
      requesters = {...?requesters},
      checkouts = {...?checkouts};

  /// The version [toJson] writes. A later one is read as far as it goes.
  static const int version = 1;

  /// Reads the book as far as it goes: an entry, or a part, this wallet cannot read is left out,
  /// so one bad entry costs only itself and never the meta file. Each entry is a hint (a check
  /// runs again, a mark only labels a row, a requester key only warns).
  factory DomainCheckBook.fromJson(Object? json) {
    if (json is! Map) return DomainCheckBook();
    Map<String, V> part<V>(String key, V? Function(Object? value) read) => {
      if (json[key] case final Map<Object?, Object?> m)
        for (final e in m.entries)
          if ((e.key, read(e.value)) case (final String id, final V value)) id: value,
    };
    T? orNull<T>(T Function() read) {
      try {
        return read();
      } on FormatException {
        return null;
      }
    }

    return DomainCheckBook(
      checks: part('checks', (v) => orNull(() => DomainCheckRec.fromJson(v))),
      verified: part('verified', (v) => v is int ? v : null),
      requesters: part('requesters', (v) => v is String ? v : null),
      checkouts: part('checkouts', (v) => orNull(() => CheckoutMark.fromJson(v))),
    );
  }

  /// The last check, by pairing id.
  final Map<String, DomainCheckRec> checks;

  /// The pairings this wallet ended Verified by the contact's domain proof instead of the
  /// words, by pairing id: when (Unix ms). Words checked later take a pairing out.
  final Map<String, int> verified;

  /// The key (64 hex digits) each checked shop domain last signed a request this wallet paid
  /// with, by domain: a request signed with another key is shown with a warning.
  final Map<String, String> requesters;

  /// The checkout requests this wallet paid, by slate id.
  final Map<String, CheckoutMark> checkouts;

  bool get isEmpty => checks.isEmpty && verified.isEmpty && requesters.isEmpty && checkouts.isEmpty;

  Map<String, Object?> toJson() => {
    'v': version,
    if (checks.isNotEmpty) 'checks': {for (final e in checks.entries) e.key: e.value.toJson()},
    if (verified.isNotEmpty) 'verified': {...verified},
    if (requesters.isNotEmpty) 'requesters': {...requesters},
    if (checkouts.isNotEmpty) 'checkouts': {for (final e in checkouts.entries) e.key: e.value.toJson()},
  };

  /// [DomainCheckLog.markCheckout] on this book.
  void markCheckout(String slateId, CheckoutMark mark, {String? key}) {
    checkouts[slateId] = mark;
    final domain = mark.domain;
    if (domain != null && key != null) requesters[domain] = key;
  }

  /// Adds what [other] holds and this lacks.
  void addAll(DomainCheckBook other) {
    for (final e in other.checks.entries) {
      checks.putIfAbsent(e.key, () => e.value);
    }
    for (final e in other.verified.entries) {
      verified.putIfAbsent(e.key, () => e.value);
    }
    for (final e in other.requesters.entries) {
      requesters.putIfAbsent(e.key, () => e.value);
    }
    for (final e in other.checkouts.entries) {
      checkouts.putIfAbsent(e.key, () => e.value);
    }
  }
}

/// Where the checks are kept. `MetaDomainCheckLog` (`wallet_history.dart`) holds them in the
/// wallet's meta file; [MemoryDomainCheckLog] stands in for tests and the fake.
abstract class DomainCheckLog {
  DomainCheckBook get book;

  /// Keeps [rec] as contact [id]'s last check.
  Future<void> record(String id, DomainCheckRec rec);

  /// Keeps that a domain proof ended [id]'s pairing Verified at [at] (Unix ms); null forgets it.
  Future<void> markVerified(String id, int? at);

  /// Keeps the checkout request [slateId] this wallet paid, and the key its checked [domain]
  /// signed it with when [key] is given.
  Future<void> markCheckout(String slateId, CheckoutMark mark, {String? key});
}

class MemoryDomainCheckLog implements DomainCheckLog {
  MemoryDomainCheckLog([DomainCheckBook? book]) : book = book ?? DomainCheckBook();

  @override
  final DomainCheckBook book;

  @override
  Future<void> record(String id, DomainCheckRec rec) async => book.checks[id] = rec;

  @override
  Future<void> markVerified(String id, int? at) async => at == null ? book.verified.remove(id) : book.verified[id] = at;

  @override
  Future<void> markCheckout(String slateId, CheckoutMark mark, {String? key}) async => book.markCheckout(slateId, mark, key: key);
}
