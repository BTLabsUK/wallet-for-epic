import 'package:epic_wallet/src/trust/policy.dart';
import 'package:epic_wallet/src/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime.utc(2026, 11, 1, 12);
DateTime ago(Duration d) => now.subtract(d);
const day = Duration(days: 1);

const contact = Relationship(RelationshipKind.contact);
const paired = Relationship(RelationshipKind.paired, hasEpicboxAddress: true);
const verified = Relationship(
  RelationshipKind.verified,
  hasEpicboxAddress: true,
);

void main() {
  group('card profile', () {
    test('bit 0 is no payments, bit 1 automated', () {
      expect(profileNoPayments, 1);
      expect(profileAutomated, 2);
      expect(statedNoPayments(0), isFalse);
      expect(statedNoPayments(profileNoPayments), isTrue);
      expect(statedNoPayments(profileAutomated), isFalse);
      expect(statedAutomated(profileAutomated), isTrue);
      expect(statedAutomated(profileNoPayments), isFalse);
      expect(statedNoPayments(profileNoPayments | profileAutomated) && statedAutomated(profileNoPayments | profileAutomated), isTrue);
    });

    test('unknown bits are ignored', () {
      const unknown = 0xFFFFFFFC;
      expect(statedNoPayments(unknown), isFalse);
      expect(statedAutomated(unknown), isFalse);
      expect(statedNoPayments(unknown | profileNoPayments), isTrue);
      expect(statedAutomated(unknown | profileAutomated), isTrue);
    });

    test('the relationship carries the word as given', () {
      const r = Relationship(RelationshipKind.paired, peerProfile: 0x80000001);
      expect(r.peerProfile, 0x80000001);
      expect(statedNoPayments(r.peerProfile), isTrue);
      expect(const Relationship.none().peerProfile, 0);
    });
  });

  group('contact line', () {
    final cases = <(String, Relationship, DateTime?, ContactLineKind)>[
      ('not heard 91 d', paired, ago(day * 91), ContactLineKind.notHeardSince),
      ('heard 89 d', verified, ago(day * 89), ContactLineKind.none),
      ('not heard, plain contact', contact, ago(day * 200), ContactLineKind.none),
      ('not heard, ended', const Relationship(RelationshipKind.ended), ago(day * 200), ContactLineKind.none),
      ('no date at all', paired, null, ContactLineKind.none),
    ];
    for (final (name, r, sealed, want) in cases) {
      test(name, () {
        final line = contactLine(r, now, lastSealedIn: sealed);
        expect(line.kind, want);
      });
    }
    test('an automated peer shows no line, not even Not heard from', () {
      const service = Relationship(RelationshipKind.paired, peerProfile: profileAutomated);
      expect(contactLine(service, now, lastSealedIn: ago(day * 200)).kind, ContactLineKind.none);
    });
    test('not heard carries the date', () {
      final line = contactLine(paired, now, lastSealedIn: ago(day * 100));
      expect(line.since, ago(day * 100));
    });
  });

  group('Cancel and send to their public Epicbox address', () {
    final cases = <(String, Relationship, Duration, bool)>[
      ('23 h', paired, const Duration(hours: 23), false),
      ('24 h paired', paired, const Duration(hours: 24), true),
      ('24 h verified', verified, const Duration(hours: 24), true),
      ('7 d paired', paired, day * 7, true),
      (
        'no Epicbox address',
        const Relationship(RelationshipKind.paired),
        day * 2,
        false,
      ),
      (
        'plain contact',
        const Relationship(RelationshipKind.contact, hasEpicboxAddress: true),
        day * 2,
        false,
      ),
      (
        'ended',
        const Relationship(RelationshipKind.ended, hasEpicboxAddress: true),
        day * 2,
        false,
      ),
    ];
    for (final (name, r, age, want) in cases) {
      test(
        name,
        () => expect(mayCancelAndSendByEpicbox(r, ago(age), now), want),
      );
    }
    test('stages', () {
      expect(
        mailboxSendStage(ago(const Duration(hours: 1)), now),
        MailboxSendStage.waiting,
      );
      expect(mailboxSendStage(ago(day * 2), now), MailboxSendStage.notAnswered);
      expect(
        mailboxSendStage(ago(day * 7), now),
        MailboxSendStage.neverPickedUp,
      );
    });
  });

  group('mailbox default', () {
    MailboxDefault rule({
      Relationship r = paired,
      bool opensSealed = true,
      bool online = true,
      DateTime? lastSealedIn,
      DateTime? unansweredSince,
      bool notAnswering = false,
      bool relayDown = false,
      bool relayShared = false,
    }) => mailboxDefault(
      r: r,
      opensSealed: opensSealed,
      online: online,
      now: now,
      lastSealedIn: lastSealedIn,
      unansweredSince: unansweredSince,
      notAnswering: notAnswering,
      relayDown: relayDown,
      relayShared: relayShared,
    );

    TxEntry send(Duration age, {TxStatus status = TxStatus.awaitingRecipient, String pairing = 'p1', TxKind kind = TxKind.sent}) => fakeTx(
      id: 1,
      slateId: 's',
      kind: kind,
      status: status,
      createdAtUnix: ago(age).millisecondsSinceEpoch ~/ 1000,
      pairingId: pairing,
    );

    test('paired, opens sealed, online → on', () {
      final d = rule();
      expect(d.offered, isTrue);
      expect(d.on, isTrue);
      expect(d.reason, PlainReason.none);
      expect(rule(r: verified).on, isTrue);
    });
    test('keys changed, ended, contact-only, waiting → hidden', () {
      for (final r in const [
        Relationship(RelationshipKind.keysChanged),
        Relationship(RelationshipKind.ended, endedReason: EndedReason.unpaired),
        contact,
        Relationship(RelationshipKind.contact, waiting: true),
        Relationship.none(),
      ]) {
        expect(rule(r: r).offered, isFalse, reason: r.kind.name);
      }
    });
    test('opensSealed false → hidden', () => expect(rule(opensSealed: false).offered, isFalse));
    test('online false → hidden', () => expect(rule(online: false).offered, isFalse));
    test('not heard 91 days → off(notHeard, since: latest)', () {
      final d = rule(lastSealedIn: ago(day * 91), unansweredSince: ago(day * 2));
      expect(d.offered, isTrue);
      expect(d.on, isFalse);
      expect(d.reason, PlainReason.notHeard);
      expect(d.since, ago(day * 91));
    });
    test('unanswered send turns the default off', () {
      final since = ago(const Duration(hours: 25));
      final d = rule(unansweredSince: since);
      expect(d.reason, PlainReason.unanswered);
      expect(d.since, since);
      expect(d.on, isFalse);
    });
    test('notAnswering → off(notAnswering)', () => expect(rule(notAnswering: true).reason, PlainReason.notAnswering));
    test('relayDown → off(relayDown)', () {
      expect(rule(relayDown: true).reason, PlainReason.relayDown);
      expect(rule(relayDown: true).serverDown, isFalse);
      expect(rule(relayDown: true, notAnswering: true).reason, PlainReason.notAnswering);
    });
    test('relayDown on a shared server → on, serverDown', () {
      final d = rule(relayDown: true, relayShared: true);
      expect(d.on, isTrue);
      expect(d.reason, PlainReason.none);
      expect(d.serverDown, isTrue);
      expect(rule(relayShared: true).serverDown, isFalse);
      // The earlier reasons still win: the shared server only matters at the relay step.
      expect(rule(relayDown: true, relayShared: true, notAnswering: true).reason, PlainReason.notAnswering);
    });
    test('epicboxServer: host alone, port and case dropped', () {
      expect(epicboxServer('esYb3k@Epicbox.Example.org:443'), 'epicbox.example.org');
      expect(epicboxServer('epicbox.example.org:443'), 'epicbox.example.org');
      expect(epicboxServer(''), '');
      expect(sameEpicboxServer('k@epicbox.example.org', 'epicbox.example.org:443'), isTrue);
      expect(sameEpicboxServer('k@box.example.org', 'epicbox.example.org'), isFalse);
      expect(sameEpicboxServer(null, 'epicbox.example.org'), isFalse);
      expect(sameEpicboxServer('k@epicbox.example.org', ''), isFalse);
    });
    test('mailboxUnansweredSince: 25 h old counts, 23 h old does not', () {
      final old = send(const Duration(hours: 25));
      expect(mailboxUnansweredSince([old], 'p1', null, now), ago(const Duration(hours: 25)));
      expect(mailboxUnansweredSince([send(const Duration(hours: 23))], 'p1', null, now), isNull);
      expect(mailboxUnansweredSince([send(const Duration(hours: 30)), old], 'p1', null, now), ago(const Duration(hours: 30)));
    });
    test('sealed message after the send clears it', () {
      final t = [send(const Duration(hours: 25))];
      expect(mailboxUnansweredSince(t, 'p1', ago(const Duration(hours: 1)), now), isNull);
      expect(mailboxUnansweredSince(t, 'p1', ago(const Duration(hours: 26)), now), isNotNull);
    });
    test('cancelled sends are not unanswered', () {
      for (final s in [TxStatus.cancelled, TxStatus.confirmed, TxStatus.awaitingConfirmation]) {
        expect(mailboxUnansweredSince([send(day * 2, status: s)], 'p1', null, now), isNull, reason: s.name);
      }
      expect(mailboxUnansweredSince([send(day * 2, kind: TxKind.sentCancelled)], 'p1', null, now), isNull);
    });
    test('another pairing id → null', () {
      expect(mailboxUnansweredSince([send(day * 2, pairing: 'p2')], 'p1', null, now), isNull);
    });
  });
}
