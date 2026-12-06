// SPDX-License-Identifier: Apache-2.0
/// Checkout requests (ADR 0068): an in-person request code a shop's server makes for one
/// order, signed for the shop's domain, opened from an `epiccash://invoice/1/…` link, a scan
/// or a file.
///
/// The claim is checked as a contact's domain is (domain_check.dart): one GET of
/// `https://<domain>/.well-known/epic-wallet.json` through [httpGetBytes], so the network mode
/// and Tor apply, with no redirect followed and no more than [domainFileMaxBytes] read; the core
/// judges the file ([Epic1Wallet.inPersonRequestVerify]). Then [checkoutVerdict] decides:
///
/// | Result | Link | Scan or file |
/// |---|---|---|
/// | Checked | review, domain shown | review, domain shown |
/// | No claim, or the file cannot be fetched | refused | review with a caution |
/// | False claim | refused | refused |
///
/// Each checked domain's key is kept per wallet ([DomainCheckBook.requesters]) when a request of
/// it is approved; a request signed with another key asks once more.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'domain_check.dart' show DomainFetch, domainFetchTimeout, domainFileMaxBytes, domainFilePath, domainFileTooLarge;
import 'epic1.dart';
import 'history/domain_check_book.dart';
import 'log.dart';
import 'models.dart' show CancelReason, Chain, TxEntry, TxFlow, TxKind, TxStatus, WalletErrorKind;
import 'net/http.dart';

/// The longest invoice link the app opens, as LEPIC reads it.
const int invoiceLinkMaxChars = 8192;

const String _invoiceScheme = 'epiccash://invoice/';

/// How the screens fetch a domain's file; null: [httpGetBytes]. Tests put a fake here.
final checkoutFetchProvider = Provider<DomainFetch?>((ref) => null);

/// Whether [text] is an `epiccash://invoice/…` link, for routing. LEPIC's
/// [Epic1Wallet.inPersonLinkParse] is the real check.
bool looksLikeInvoiceLink(String text) => text.trimLeft().toLowerCase().startsWith(_invoiceScheme);

/// Where a request came from: a link opens only with a checked domain.
enum CheckoutSource { link, scan }

/// Why a request is not opened.
enum CheckoutRefusal {
  /// From a link: the request names no domain.
  noClaim,

  /// From a link: the domain's file could not be fetched.
  notChecked,

  /// The domain's file does not confirm the claim.
  falseClaim,
}

/// What the review of a request shows, or that it is not opened.
sealed class CheckoutVerdict {
  const CheckoutVerdict();
}

/// The request is reviewed.
final class CheckoutOpen extends CheckoutVerdict {
  const CheckoutOpen({this.domain, this.key, this.keyChanged = false});

  /// The checked domain; null when the requester is unknown (the caution shows).
  final String? domain;

  /// The key that signed the request, for a checked domain.
  final String? key;

  /// The domain signed earlier requests with another key: a warning, and one more confirm.
  final bool keyChanged;

  bool get caution => domain == null;
}

/// The request is not opened.
final class CheckoutRefused extends CheckoutVerdict {
  const CheckoutRefused(this.why, {this.domain, this.reason});

  final CheckoutRefusal why;

  /// The domain the request claims, when it claims one.
  final String? domain;

  /// The core's reason or what the fetch did, for the log.
  final String? reason;
}

/// The verdict on a request of [claim] from [source], with [check] the core's judgment of the
/// domain's file (null: the file could not be fetched) and [knownKey] the key this wallet kept
/// for the domain.
CheckoutVerdict checkoutVerdict({
  required CheckoutSource source,
  required InPersonClaim? claim,
  required InPersonDomainCheck? check,
  String? knownKey,
}) {
  final link = source == CheckoutSource.link;
  if (claim == null || check?.state == InPersonDomainState.unsigned) {
    return link ? const CheckoutRefused(CheckoutRefusal.noClaim) : const CheckoutOpen();
  }
  if (check == null) return link ? CheckoutRefused(CheckoutRefusal.notChecked, domain: claim.domain) : const CheckoutOpen();
  if (check.state == InPersonDomainState.refused) {
    return CheckoutRefused(CheckoutRefusal.falseClaim, domain: claim.domain, reason: check.reason);
  }
  return CheckoutOpen(
    domain: check.domain ?? claim.domain,
    key: claim.key,
    keyChanged: knownKey != null && knownKey.toLowerCase() != claim.key.toLowerCase(),
  );
}

/// Fetches [claim]'s domain file and has [wallet] judge it for [code]; null when the file could
/// not be fetched. A file longer than [domainFileMaxBytes] is refused as the core refuses one.
/// Never throws.
Future<InPersonDomainCheck?> checkRequestDomain(
  Epic1Wallet wallet,
  List<int> code,
  InPersonClaim claim, {
  DomainFetch? fetch,
}) async {
  final get = fetch ?? httpGetBytes;
  const tooLarge = InPersonDomainCheck(state: InPersonDomainState.refused, reason: domainFileTooLarge);
  final Uri url;
  try {
    url = Uri.https(claim.domain, domainFilePath);
  } on FormatException {
    return null;
  }
  final HttpBytes reply;
  try {
    reply = await get(url, timeout: domainFetchTimeout, maxBytes: domainFileMaxBytes, followRedirects: false);
  } on NetTooLarge {
    return tooLarge;
  } on Object catch (error) {
    // The network mode refused it, Tor is not connected, a timeout or no answer: unchecked.
    logInfo('checkout', 'domain file not fetched: ${error is NetError ? error.message : error.runtimeType}');
    return null;
  }
  if (reply.bytes.length > domainFileMaxBytes) return tooLarge;
  // A redirect, a missing file and a server error say nothing of the claim.
  if (reply.status != 200) {
    logInfo('checkout', 'domain file not fetched: http ${reply.status}');
    return null;
  }
  try {
    return wallet.inPersonRequestVerify(code, Uint8List.fromList(reply.bytes));
  } on Object catch (error) {
    logWarn('checkout', 'domain file not judged: ${error.runtimeType}');
    return null;
  }
}

/// Checks the domain of the request [code] read as [info], when it claims one, and gives the
/// verdict for [source].
Future<CheckoutVerdict> verifyCheckout(
  Epic1Wallet wallet,
  List<int> code,
  InPersonCodeInfo info,
  CheckoutSource source, {
  DomainFetch? fetch,
}) async {
  final claim = info.claim;
  final check = claim == null ? null : await checkRequestDomain(wallet, code, claim, fetch: fetch);
  final known = claim == null ? null : wallet.checkoutLog.book.requesters[claim.domain];
  return checkoutVerdict(source: source, claim: claim, check: check, knownKey: known);
}

/// Keeps that this wallet paid the checkout request [slateId] under [verdict]: the row then reads
/// `Payment to <domain>`, and the domain's key is the one later requests are held to.
/// Never throws: a meta file this app may not write loses the mark, never the payment.
Future<void> markCheckoutPaid(Epic1Wallet wallet, String slateId, CheckoutOpen verdict) async {
  try {
    await wallet.checkoutLog.markCheckout(slateId, CheckoutMark(domain: verdict.domain), key: verdict.key);
  } on Object catch (error) {
    logWarn('checkout', 'checkout not recorded: ${error.runtimeType}');
  }
}

/// Keeps that the shop refused the answer to [slateId] with [why] (its reason word).
Future<void> markCheckoutRefused(Epic1Wallet wallet, String slateId, String? why) async {
  try {
    final had = wallet.checkoutLog.book.checkouts[slateId];
    await wallet.checkoutLog.markCheckout(slateId, CheckoutMark(domain: had?.domain, refused: true, why: why));
  } on Object catch (error) {
    logWarn('checkout', 'refusal not recorded: ${error.runtimeType}');
  }
}

/// Whether [code], as [Epic1Wallet.inPersonLinkParse] returned it, is a request for another
/// network than [chain]'s. LEPIC reads such a code as unreadable (invalidSlate), so the screens
/// ask this to say "another network" instead of "not a payment request". A lepic.v1 code opens
/// with the bytes 89 45 53 4c, its version, then its network: 0 mainnet, 1 floonet.
bool invoiceCodeForOtherNetwork(Uint8List? code, Chain? chain) {
  if (code == null || code.length < 6) return false;
  if (code[0] != 0x89 || code[1] != 0x45 || code[2] != 0x53 || code[3] != 0x4c) return false;
  final mine = switch (chain) {
    Chain.mainnet => 0,
    Chain.floonet => 1,
    _ => null,
  };
  return mine != null && code[5] != mine && code[5] <= 1;
}

/// Logs why an invoice link was not opened: the reason only, never the link, an amount or an
/// address.
void logInvoiceLinkNotOpened({required bool otherNetwork, WalletErrorKind? why}) =>
    logInfo('checkout', 'invoice link not opened: ${otherNetwork ? 'other network' : why?.name ?? 'not a request'}');

/// Whether [info] is a checkout request: it claims a domain or names a shop's own route, so the
/// shop completes the payment.
bool isCheckout(InPersonCodeInfo info) => info.stage == InPersonStage.request && (info.claim != null || info.direct.isNotEmpty);

/// The host the answer goes to: the shop's first direct route (in Tor-only mode its first `tor`
/// route), else the code's mailbox.
String? checkoutAnswerHost(InPersonCodeInfo info, {bool torOnly = false}) {
  final routes = torOnly ? info.direct.where((r) => r.method == 'tor').toList() : info.direct;
  if (routes.isNotEmpty) {
    final value = routes.first.value;
    final uri = Uri.tryParse(value.contains('://') ? value : 'http://$value');
    final host = uri?.host;
    return host == null || host.isEmpty ? value : host;
  }
  return info.mailbox?.host;
}

/// Whether a payment cancelled for [reason] ran out of time: for a checkout, the shop did not
/// complete it before the request expired.
bool isExpiryCancel(CancelReason? reason) =>
    reason == CancelReason.expiry || reason == CancelReason.expiryNotMined || reason == CancelReason.expiryRefused || reason == CancelReason.expiryReorged;

/// Whether [tx] is a checkout payment this wallet has not found in the node's pool yet: the
/// refresh then looks for it there between blocks. Once found, [CheckoutMark.posted] is set
/// from that finding and the block refresh carries on. An answer the shop never got cannot be
/// posted, so it does not count.
bool waitsForShop(TxEntry tx) {
  final mark = tx.checkout;
  return mark != null && !mark.posted && !mark.refused && !tx.undelivered && tx.status == TxStatus.awaitingRecipient && tx.blockHeight == null;
}

/// Whether [tx] is an invoice payment this wallet made (a checkout, a paired request, an
/// in-person code) that the node has not taken yet, as far as this wallet saw: the refresh looks
/// for it in the node's pool between blocks, so the payment moves on when the requester posts
/// it, not at the next block. The requester's own report does not stop the lookup.
bool waitsForRequester(TxEntry tx) =>
    tx.checkout != null
        ? waitsForShop(tx)
        : tx.flow == TxFlow.invoice &&
            tx.kind == TxKind.sent &&
            !tx.undelivered &&
            tx.status == TxStatus.awaitingRecipient &&
            tx.blockHeight == null;

/// How long after paying the tip check forces a full refresh to look for an invoice payment in
/// the node's pool between blocks. After it, the refresh at each new block still finds it.
const requesterPoolWindow = Duration(minutes: 10);

/// Whether the tip check should force a full refresh for [tx] at [now]: it waits for its
/// requester ([waitsForRequester]) and was paid less than [requesterPoolWindow] ago. Without
/// the bound, a requester that never posts made every tip check a full refresh, for days.
bool looksForRequesterPost(TxEntry tx, DateTime now) =>
    waitsForRequester(tx) && now.difference(DateTime.fromMillisecondsSinceEpoch(tx.createdAtUnix * 1000)) < requesterPoolWindow;
