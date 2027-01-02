// SPDX-License-Identifier: Apache-2.0
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import '../help/help_content.dart' show HelpAnchor;
import '../trust_ids.dart';
import 'file_flow_pages.dart';
import 'kit/kit_amount.dart';
import 'kit/kit_avatar.dart';
import 'kit/kit_chip.dart';
import 'kit/kit_keypad.dart';
import 'kit/kit_button.dart';
import 'kit/kit_faces.dart';
import 'kit/kit_group.dart';
import 'kit/kit_row.dart';
import 'kit/kit_search_field.dart';
import 'kit/kit_sheet.dart';
import 'kit/kit_tokens.dart';
import 'kit/kit_headers.dart';
import 'kit/kit_hexagon.dart';
import 'kit/kit_hero_amount.dart';
import 'kit/kit_icons.dart';
import 'kit/kit_kv.dart';
import 'kit/kit_result_mark.dart';
import 'kit/kit_step_strip.dart';
import 'kit/kit_support.dart' show kitId;
import 'kit/kit_steps.dart';
import 'payment_progress.dart';
import 'send_help_sheet.dart';
import 'tx_details_screen.dart';
import 'cancel_dialog.dart' show showPlainCancel;
import 'cancel_note.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../app_log.dart';
import '../amount.dart';
import '../cancel_final.dart' show cancelTellingRelay;
import '../contacts.dart';
import '../trust/trust_providers.dart' show mailboxDefaultFor;
import '../epic1.dart' show NoSharedMailbox, looksLikeEpic1Link;
import 'epic1/epic1_common.dart' show openEpic1Settings;
import '../contact_epic1.dart' show contactEpic1First;
import 'method_names.dart' show recipientMethodWord;
import 'epic1/epic1_send.dart';
import 'in_person/in_person_entry.dart' show openPayInPerson;
import 'theme/epic1_mark.dart';
import '../pairing_providers.dart'
    show contactPairingProvider, pairingApiProvider, pairingByIdProvider, pairingName, pairingNameProvider, pairingSupportedProvider, pairingsProvider;
import '../errors.dart';
import '../initials.dart';
import '../payment_refusals.dart' show paymentRefusalsProvider;
import '../l10n.dart';
import '../tor_build.dart';
import '../watch_mode.dart' show BlockWait;
import '../network.dart';
import '../network_gate.dart';
import '../payment_prefs.dart';
import '../phone_tor.dart';
import '../price.dart';
import 'fee_retry.dart';
import 'fiat_amount_field.dart' show AmountPriceBadge;
import '../providers.dart';
import '../connection_state.dart' show walletStatusProvider;
import 'epicbox_down.dart' show epicboxDownActions;
import 'status.dart' show EpicboxState, epicboxDownText;
import '../invite_links.dart' show parseInvite;
import '../scan/incoming_link.dart' show linkBusyProvider;
import '../scan/scan_checks.dart';
import '../scan/scan_router.dart';
import '../relay_refusal.dart' show refusalWaitText;
import '../scan/scan_text.dart' show noteExpected, noteWarning, takesNoFile;
import '../send_amount_gate.dart';
import '../send_reach.dart';
import '../send_route.dart';
import 'network_mode_phone.dart' show chooseNetworkMode;
import 'send_route_text.dart';
import '../send_preflight.dart';
import '../settings.dart';
import '../smart_outputs.dart' show planSessionSend;
import '../slate_files.dart';
import '../tor_phone.dart';
import '../tor_routes.dart';
import '../utf8_limit.dart';
import '../wallet_service.dart';
import '../wallet/approval.dart';
import '../wallet/stored_send.dart';
import '../devices/device_providers.dart' show heldValueByDevice;
import '../devices/phone_devices.dart' show deviceServiceProvider, phoneDevices, watchHistory;
import 'centered_body.dart';
import '../address_field.dart';
import '../address_format.dart' show addressSpan;
import 'adaptive.dart';
import 'address_view.dart';
import 'common.dart';
import 'home_change.dart' show changeSum, changeWhen, openChange;
import 'contacts_screen.dart';
import 'file_exchange_help.dart';
import 'first_payment/send_mark.dart';
import 'first_payment/sent_moment.dart';
import 'handshake.dart';
import 'home_parts.dart' show outputsShown;
import 'help_screen.dart';
import 'method_strip.dart';
import 'pairing/pair_check.dart' show CheckWordsScreen;
import 'pairing/pairing_parts.dart';
import 'pairing/send_pairing.dart';
import '../pairing_file_seal.dart' show fileSealTarget, sealQuiet;
import '../pairing_text.dart' show sendRoutePairedLineOf;
import 'status_icons.dart';
import 'net_block.dart';
import 'payment_gate.dart';
import 'phone_tx_row.dart' show sentSides;
import 'pin.dart' show showPinSheet, usesPassphrase;
import 'qr_scan_screen.dart';
import 'payment_code_ui.dart';
import 'qr_show_screen.dart';
import 'scan_route.dart';
import 'scan_screen.dart';
import 'shell_header.dart' show comingIn;
import 'send_tracker.dart';
import 'slate_file_screen.dart';
import 'theme/brand.dart';
import 'theme/advanced.dart';
import 'theme/tokens.dart';
import 'tor_ui.dart';
import 'tour/phone_tour.dart' show phoneTourProvider;
import 'tour/tour_target.dart';
import 'sent_move.dart';
import '../settings_file/host_settings.dart' show appConfig, hostSettings;
import 'settings_rows.dart' show RadioRow;
import 'inline_button.dart';
import 'kit/kit_qr_glyph.dart';
import 'payment_pin.dart';
import '../send_wait.dart' show awaitsAnswer, sendWaitProvider;

export '../utf8_limit.dart';

// Sending, in three steps: the recipient, the amount, a review with quiet checks; then a
// tracker that follows the payment as both wallets finish it. There is no method picker: the
// method follows the recipient field (an Epicbox address, an http(s) or onion address, or a
// contact's address), and one line under the field names it with the host as contacted
// (send_route.dart). Pay in person (QR) and Pay with a file are their own route, also the
// fallback when their relay does not answer.

/// A window lower than this has no room for the amount over a keypad of [Kit.key] rows (a small
/// phone, the Duo's outer display, its inner one on its side): the amount steps' keys get lower.
const double _shortWindow = 700;

/// The key of the Epicbox-not-connected card on the method step, for tests.
const Key sendEpicboxDownKey = ValueKey('send-epicbox-down');

/// Each step's fields have their own key, so a step never takes over another's text field:
/// on the web, Flutter keeps one DOM element per field and cannot turn the address's
/// multi-line one into a number input.
const Key sendRecipientFieldKey = ValueKey('send-recipient-field');
const Key sendAmountFieldKey = ValueKey('send-amount-field');

/// The amount page's Review button, for tests.
const Key sendReviewButtonKey = ValueKey('send-review-button');
const Key sendFileAmountFieldKey = ValueKey('send-file-amount-field');

/// "Not enough spendable EPIC…" under the amount, said on the keystroke.
const Key sendNotEnoughKey = ValueKey('send-not-enough');

/// The × in the filled To field, for tests.
const Key sendRecipientClearKey = ValueKey('send-recipient-clear');
const Key sendNoteFieldKey = ValueKey('send-note-field');
const Key sendNoteMissingKey = ValueKey('send-note-missing');
const Key sendReviewNoteMissingKey = ValueKey('send-review-note-missing');
const Key sendBelowMinimumKey = ValueKey('send-below-minimum');
const Key sendReviewRepeatKey = ValueKey('send-review-repeat');
const Key sendReviewBelowMinimumKey = ValueKey('send-review-below-minimum');

/// The review's "Uses all N outputs · change 1 output" line (strategy All).
const Key sendUsesAllOutputsKey = ValueKey('send-uses-all-outputs');
const Key sendFileNoteFieldKey = ValueKey('send-file-note-field');

/// The review's Message block: the text as entered, and that it is kept in the history.
const Key sendReviewMessageKey = ValueKey('send-review-message');
const Key sendReplyFieldKey = ValueKey('send-reply-field');

/// The keys of the QR buttons of the file made step, for tests.
const Key sendShowQrKey = ValueKey('send-show-qr');
const Key sendScanReplyKey = ValueKey('send-scan-reply');
const Key sendOpenReplyKey = ValueKey('send-open-reply');

/// View in Activity on the review of a payment an earlier press made, for tests.
const Key sendMadeAlreadyKey = ValueKey('send-made-already');

/// Try again and Cancel payment on the review after a failed Tor send, for tests.
const Key sendTryAgainKey = ValueKey('send-try-again');

const Key sendCancelPaymentKey = ValueKey('send-cancel-payment');

/// "Send to their public Epicbox address" on the review after a failed pairing send, for tests.
const Key sendPublicFallbackKey = ValueKey('send-public-fallback');

/// The off-note's Turn on button, under a Link method switched off.
const Key sendTurnOnMethodKey = ValueKey('send-turn-on-method');

/// The Smallest / All choice for this payment, shown with Advanced › Send options.
const Key sendStrategyKey = ValueKey('send-strategy');

/// The connection a payment to [to] takes, for the Tor switch ([torWay]). Plain `http://` to
/// another device is a route of its own: it never goes through a Tor exit.
TorRoute sendRoute(Recipient to) => switch (to.kind) {
  // An epic1 link is paid through the Epicbox servers it names.
  RecipientKind.epicbox || RecipientKind.epic1 => TorRoute.epicbox,
  RecipientKind.http when plainHttpToOtherDevice(to.address) => TorRoute.plainHttpDirect,
  RecipientKind.http => TorRoute.httpDirect,
  RecipientKind.tor => TorRoute.onionDirect,
};

/// Send's notice under To and the Tor buttons in it, for tests.
const Key sendTorNoticeKey = ValueKey('send-tor-notice');
const Key sendTurnOffTorKey = ValueKey('send-turn-off-tor');

/// The caption under Turn Tor off: it is the switch for every connection.
const Key sendTurnOffTorCaptionKey = ValueKey('send-turn-off-tor-caption');

/// Keys of the sealed file route, for tests.
const Key sendSealedOptionKey = ValueKey('send-sealed-option');
const Key sendPlainOptionKey = ValueKey('send-plain-option');
const Key sendPlainShortKey = ValueKey('send-plain-short');

/// The payment Send's tracker is showing, while it shows one, so home does not repeat the
/// tracker's news in a notice.
final trackedSendProvider = NotifierProvider<TrackedSendNotifier, String?>(
  TrackedSendNotifier.new,
);

class TrackedSendNotifier extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(sessionProvider);
    return null;
  }

  /// [key] is the [TxEntry.key] on the tracker, or null when none is shown.
  void track(String? key) => state = key;
}

/// Where the Send tab is. An address payment goes recipient, amount, review, then the
/// tracker; a payment file goes amount, file made, then sent.
enum SendStage {
  recipient,
  amount,
  review,
  sent,
  fileAmount,
  fileMade,
  fileSent,
}

/// What picks a payment's coins besides its amount.
typedef _CoinChoice = ({SelectionStrategy strategy, bool splitChange, bool max});

/// A payment made for a file that was neither sealed nor cancelled, with the fee, the balance
/// and the choices it was made with.
typedef _Unsealed = ({Slate slate, FeeEstimate estimate, BigInt? spendable, String message, _CoinChoice choice});

/// The Send tab's content. The recipient comes from [sendRecipientProvider] (a scanned QR code,
/// Send again), at the start and whenever a new one is handed over.
class SendView extends ConsumerStatefulWidget {
  const SendView({super.key, required this.onDone, this.back, this.onPayment});

  /// The payment is finished or handed to the network: the shell goes back to Wallet and
  /// starts a fresh form.
  final VoidCallback onDone;

  /// Where the shell asks the form to take the Android back.
  final SendBack? back;

  /// Opens the payment ([TxEntry.key]) under Activity. Set, the sent page leaves for it by
  /// itself once the payment is posted to the network ([SentMove]); null, it stays until Done.
  final void Function(String txKey)? onPayment;

  @override
  ConsumerState<SendView> createState() => _SendViewState();
}

/// The Android back on the Send tab: [stepBack] takes the step back the header's arrow takes
/// and says whether the form used it; otherwise the shell goes to Wallet.
class SendBack {
  bool Function()? _handler;

  bool stepBack() => _handler?.call() ?? false;
}

/// What the tracker follows.
class _Sent {
  const _Sent({
    required this.tx,
    required this.amount,
    required this.to,
    this.reviewedFee,
    this.noteSaved = true,
    this.pairingId,
  });

  /// The payment as the send returned it; the tracker follows it in [homeProvider].
  final TxEntry tx;
  final BigInt amount;
  final Recipient to;

  /// Sent through the mailbox of this pairing (a contact with no address; [to] is empty).
  final String? pairingId;

  /// The fee the review showed, to compare with the one charged.
  final BigInt? reviewedFee;
  final bool noteSaved;

  /// The fee charged, when it differs from the one reviewed.
  BigInt? get changedFee {
    final charged = tx.fee;
    final reviewed = reviewedFee;
    if (charged == null || reviewed == null || charged == reviewed) return null;
    return charged;
  }
}

/// Whether any coins are held back from spending (confirming, coming in, newly mined or in a
/// pending send): a gate for the empty state, not a money figure to show.
BigInt _pending(WalletSummary s) =>
    s.awaitingConfirmation + s.awaitingFinalization + s.immature + s.locked;

class _SendViewState extends ConsumerState<SendView> with SingleTickerProviderStateMixin, FeeRetry<SendView> {
  late final SentMove _move = SentMove(_leaveToPayment, vsync: this);

  /// A send runs, or its "Payment sent" moment is up: the page under it neither moves nor leaves.
  bool _moment = false;

  /// A direct send went out but is not in the wallet's list: no page to follow it on.
  bool _sentUnlisted = false;

  /// The other wallet answered this send, but the node did not take the payment.
  bool _unposted = false;

  /// The mark of the sent page, and the wave round it.
  final _sentMark = GlobalKey();
  SendWave _sentWave = SendWave.idle;

  final _recipient = AddressFieldController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _response = TextEditingController();
  final _recipientFocus = FocusNode();
  final _amountFocus = FocusNode(skipTraversal: true);
  final _noteFocus = FocusNode();

  /// The [RecipientHandoff.id] this form took last.
  int? _handoff;

  SendStage _stage = SendStage.recipient;

  /// The amount field holds fiat instead of EPIC.
  bool _fiatEntry = false;
  Timer? _debounce;
  BigInt? _parsedAmount;
  String? _amountError;
  String? _recipientError;
  FeeEstimate? _estimate;
  String? _estimateError;

  /// Counts the amounts put in by the user or a code: a Max answered after one is dropped.
  int _amountEdits = 0;

  /// What [_estimate] was made with: the Outputs strategy and change outputs.
  SendOptions? _options;

  /// The amount came from Max, so Continue asks for the maximum again rather than a fee.
  bool _maxUsed = false;

  /// The payment file was saved or shared: Open response file is the primary now.
  bool _fileHandedOver = false;
  /// When the payment file was first shown, for its "made 18:12" line.
  DateTime? _fileMadeAt;

  /// The options a send goes out with: those reviewed, or LEPIC's send-all after Max.
  SendOptions? get _sendOptions => _maxUsed ? null : _options;

  final _approvals = Approvals();

  /// [_sendOptions] with the approval of [amount] for the recipient in To, at the [fee] shown.
  SendOptions _approve(BigInt amount, BigInt fee) =>
      SendOptions.approved(_sendOptions, _approvals.give('$amount ${_recipient.text.trim()}', maxFee: fee));

  /// The strategy picked for this one payment under Advanced › Send options; null = the setting.
  SelectionStrategy? _strategyOverride;

  /// [planSessionSend] with the Outputs settings.
  Future<({FeeEstimate estimate, SendOptions options})> _plan(
    WalletSession session,
    BigInt amount,
    BigInt minimumConfirmations,
  ) {
    final choice = _coinChoice;
    return planSessionSend(
      session,
      amount: amount,
      minimumConfirmations: minimumConfirmations,
      strategy: choice.strategy,
      splitChange: choice.splitChange,
    );
  }

  _CoinChoice get _coinChoice {
    final settings = ref.read(appSettingsProvider).value;
    return (
      strategy: _strategyOverride ?? settings?.sendStrategy ?? SelectionStrategy.smallest,
      splitChange: settings?.splitChange ?? true,
      max: _maxUsed,
    );
  }

  /// The note field is unfolded.
  bool _noteOpen = false;

  /// The review's "More details" is open.
  bool _reviewMore = false;

  /// The review's checks, kept from the tap on Continue until the review is left, so they
  /// run beside the fee estimate and each review asks the node again.
  ProviderSubscription<SendPreflight>? _checks;

  /// The send itself failed at their relay. LEPIC stored the payment with its coins on hold,
  /// so the review never sends again: it offers to cancel that payment ([_undelivered]) and
  /// pay by file, or says it could not find it.
  bool _sendFailed = false;

  /// The payment a failed send left behind, when it was found.
  TxEntry? _undelivered;

  /// The failed send changed neither the balance nor the payments: nothing is held, so a
  /// payment file cannot pay twice.
  bool _nothingStored = false;

  /// The failed Epicbox send was refused by a server (as against not answered), with the
  /// mailbox the refusal names, and the wait it asked for. Set by each failed send.
  PostRefusal? _refused;
  int? _refusedWait;

  /// Why the failed send ended, when it was not the delivery: the payment waits all the same.
  WalletError? _storedError;

  /// The failed send may be stored, but its payment was not found: nothing is paid beside it.
  bool _storedUnknown = false;

  /// The address in To is on a known service's relay: no payment file is offered for it.
  bool get _toService => takesNoFile(_read.isAddress ? _read.address : _recipient.text.trim());

  /// Cancelling [_undelivered] failed and it did not go ahead either: only Done is left.
  bool _cancelFailed = false;

  /// The recipient is an onion address: the payment goes over Tor.
  bool get _overTor =>
      parseRecipient(_recipient.text).kind == RecipientKind.tor;

  /// The recipient is a wallet URL: the payment goes straight to it over HTTP.
  bool get _overHttp =>
      parseRecipient(_recipient.text).kind == RecipientKind.http;

  /// The method the address way sends by, from the To field: Link for an http(s) or onion
  /// address, else Epicbox (also for a pairing's mailbox). File and QR are their own route
  /// ([SendStage.fileAmount] and after), so this is never [TransferMethod.file] or
  /// [TransferMethod.qr].
  TransferMethod get _method => _pairingTo == null && _read.isLink ? TransferMethod.direct : TransferMethod.epicbox;

  /// [text] read as Send's recipient ([readRecipient]).
  RecipientInput _readOf(String text) =>
      readRecipient(text, defaultRelay: hostSettings.epicboxUse, listenPort: appConfig.httpListenPort);

  /// The To field read as a recipient.
  RecipientInput get _read => _readOf(_recipient.text);

  /// The file route is the QR way: the payment is shown as an animated code to the phone next
  /// to this one, and the reply is scanned.
  bool _viaQr = false;

  /// The To text at the last change, to tell a paste (8 or more characters at once).
  String _lastTo = '';

  /// The field was left, pasted into or submitted: its errors show and a Link address is
  /// asked once whether a wallet answers. Typing clears it.
  bool _touched = false;

  /// The contact picked (Contacts, a name match, Recent): To shows its chip and holds the
  /// address in use, one of [Contact.addresses]; Change picks another.
  Contact? _contact;

  /// The reach check's answers, per clean address; asked once each, again on Try again.
  final Map<String, ReachResult> _reach = {};

  /// Addresses being asked now, and those with no answer after [_reachSlowAfter].
  final Set<String> _reachAsking = {};
  final Set<String> _reachSlow = {};

  /// The check running per address, for Review to wait on.
  final Map<String, Future<void>> _reachRuns = {};
  static const Duration _reachSlowAfter = Duration(milliseconds: 1500);

  /// Send's PIN dialog is open.
  bool _asking = false;

  /// A recipient handed over while the tracker or a file screen shows, for the next form.
  String? _laterRecipient;

  /// Where [_laterRecipient] came from (a scan or link), for the next form's review.
  CodeOrigin? _laterOrigin;

  /// A payment code handed over meanwhile, for the next form.
  ({PaymentRequest request, CodeOrigin origin})? _laterRequest;

  /// The payment code that filled this form, and where it came from. Its note and name are
  /// the payee's claims; they show only while the To field still holds the code's address.
  PaymentRequest? _request;
  CodeOrigin? _origin;

  /// The code's banner is open; × closes it for this code.
  bool _requestBanner = false;

  /// [_request] while the To field still holds its address, else null.
  PaymentRequest? get _activeRequest {
    final request = _request;
    if (request == null) return null;
    return parseRecipient(_recipient.text).address == _requestAddress
        ? request
        : null;
  }

  /// Why the amount step and the review warn that the message is empty, or null. The user may
  /// send anyway.
  String? _noteWarning(AppLocalizations l) =>
      noteWarning(l, _read.isAddress ? _read.address : _recipient.text.trim(), _note.text, codeAsks: _activeRequest?.noteRequired ?? false);

  /// The address the code filled in (the code's own, or its Direct one), or a scanned, pasted
  /// or linked address alone; [_origin] says where from while the To field still holds it.
  String? _requestAddress;

  /// Where the address in the To field came from, while it is still that address.
  CodeOrigin? get _activeOrigin =>
      _requestAddress != null &&
          parseRecipient(_recipient.text).address == _requestAddress
      ? _origin
      : null;

  /// The To field moved off the code's address: the code's amount and note go too, unless
  /// the user changed them, and so do its banner and payee block.
  void _leaveRequest() {
    final address = _requestAddress;
    if (address == null ||
        parseRecipient(_recipient.text).address == address) {
      return;
    }
    final request = _request;
    if (request != null) {
      final amount = request.amount;
      if (amount != null && _parsedAmount == amount && !_fiatEntry) {
        _amount.clear();
        _parsedAmount = null;
        _dropEstimate();
      }
      if (request.note != null && _note.text == request.note) _note.clear();
    }
    _request = null;
    _origin = null;
    _requestAddress = null;
    _requestBanner = false;
  }

  Slate? _slate;
  _Sent? _sent;

  /// A file payment finished from a pasted reply.
  TxEntry? _filePosted;
  String? _error;
  bool _busy = false;

  /// Continue on the amount is asking the wallet for the fee; its button shows a spinner.
  bool _estimating = false;

  /// A note that is written and left becomes the chip again (Send-2's "Tickets").
  void _noteFocusChanged() {
    if (!mounted || _noteFocus.hasFocus || !_noteOpen || _note.text.trim().isEmpty) return;
    setState(() => _noteOpen = false);
  }

  @override
  void initState() {
    super.initState();
    widget.back?._handler = _stepBack;
    _recipientFocus.addListener(_recipientFocusChanged);
    _noteFocus.addListener(_noteFocusChanged);
    final handoff = ref.read(sendRecipientProvider);
    if (handoff != null && handoff.pairingId != null) {
      _handoff = handoff.id;
      _pairingTo = handoff.pairingId;
    } else if (handoff != null) {
      _handoff = handoff.id;
      final request = handoff.request;
      final to = parseRecipient(
        request == null
            ? handoff.text
            : _requestRecipient(request).address,
      );
      _recipient.text = to.address;
      _lastTo = to.address;
      if (request != null) {
        // The amount is written in the user's number format, which needs the locale.
        final origin = handoff.origin ?? CodeOrigin.qr;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _applyRequest(request, origin);
        });
      } else {
        _origin = handoff.origin;
        _requestAddress = handoff.origin == null ? null : to.address;
        // An address handed over whole is as settled as one pasted: it shows in its box.
        _touched = recipientShaped(to);
        // A saved contact's address (Send from the contact): the same state as picking its
        // face on Send, the chip in To and the amount next.
        final saved = handoff.origin == null ? contactFor(ref.read(contactsProvider).value ?? const <Contact>[], to.address) : null;
        if (saved != null) {
          _contact = saved;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _toAmount();
          });
        }
      }
    }
    ref.listenManual(
      appSettingsProvider.select((s) => s.value?.payments),
      (_, payments) => _paymentsChanged(payments),
    );
    // Settings › Transactions: which methods are on. A recipient handed over wins; the
    // settings load on their own, so a form still untouched takes them when they arrive.
    if (handoff == null || (handoff.pairingId == null && !recipientShaped(parseRecipient(handoff.text)))) {
      _startOn(_phoneStart(ref.read(appSettingsProvider).value?.payments));
      if (!_startApplied) {
        ref.listenManual(
          appSettingsProvider.select((s) => _phoneStart(s.value?.payments)),
          (_, start) {
            if (start == null || _startApplied || !mounted) return;
            if (_stage != SendStage.recipient ||
                _recipient.text.isNotEmpty ||
                _pairingTo != null) {
              return;
            }
            setState(() => _startOn(start));
          },
        );
      }
    }
  }

  bool _startApplied = false;

  /// Where the phone's Send starts: the recipient step, whatever Default method an older
  /// install stored (the phone has no setting for it; the value stays stored for the desktop and
  /// is never read here). Only with no address method on does it open on the first one that is
  /// (QR Payment, then File Transfer), else on the recipient step, which says Epicbox is off.
  MethodKind? _phoneStart(PaymentPrefs? payments) {
    if (payments == null) return null;
    if (payments.epicbox || payments.linkHttp || payments.linkTor) return MethodKind.epicbox;
    return payments.on.firstOrNull ?? MethodKind.epicbox;
  }

  /// A method switched off in Settings › Transactions while Send is open: an idle form moves to
  /// the method Send starts on now, as after a restart. An address in To keeps its method,
  /// with the note that it is off.
  void _paymentsChanged(PaymentPrefs? payments) {
    if (payments == null || !mounted || _holdsPayment || _formOffered(payments)) return;
    setState(() {
      _stage = SendStage.recipient;
      _viaQr = false;
      _error = null;
      _startOn(_phoneStart(payments));
    });
  }

  /// Whether the route the idle form shows is still on in [payments]. The recipient step has
  /// no method of its own: an address in To keeps its method, with the note that it is off.
  bool _formOffered(PaymentPrefs payments) {
    if (_stage == SendStage.fileAmount) {
      return payments.offers(_viaQr ? MethodKind.directQr : MethodKind.directFile);
    }
    return true;
  }

  /// Opens the form on [start], the method Settings › Transactions chose (null: not loaded).
  /// Epicbox and Link start on the recipient step, whose field picks the method.
  void _startOn(MethodKind? start) {
    if (start == null) return;
    _startApplied = true;
    switch (start) {
      case MethodKind.directFile:
        _stage = SendStage.fileAmount;
      case MethodKind.directQr:
        _stage = SendStage.fileAmount;
        _viaQr = true;
      case MethodKind.epicbox || MethodKind.linkHttp || MethodKind.linkTor:
        break;
    }
  }

  @override
  void dispose() {
    if (widget.back?._handler == _stepBack) widget.back?._handler = null;
    _debounce?.cancel();
    _checks?.close();
    _recipient.dispose();
    _amount.dispose();
    _note.dispose();
    _response.dispose();
    _recipientFocus.dispose();
    _amountFocus.dispose();
    _noteFocus.dispose();
    sendHoldsPayment(this, false);
    _move.dispose();
    super.dispose();
  }

  double? get _price => ref.read(priceProvider).value;

  String get _currency => ref.read(displayCurrencyProvider).code;

  /// Decimals the typed fiat amount holds: the currency's own.
  int get _fiatDigits => ref.read(displayCurrencyProvider).digits;

  String get _noteText => _note.text.trim();

  // Recipient.

  /// What is wrong with [text] as a recipient, in one short line, or null. Empty text is
  /// only a problem with [required], when the user tries to go on.
  String? _recipientProblem(String text, {bool required = false}) {
    final l = context.l10n;
    // A pairing recipient has no address to check: its card says whether it can be paid.
    if (_pairingTo != null) return _noPaymentsProblem(pairingId: _pairingTo);
    if (text.trim().isEmpty) return required ? l.sendAddressMissing : null;
    // An epic1 link or address opens the epic1 flow while epic1 is on; off, the switch is in
    // Settings (button under the field).
    if (looksLikeEpic1Link(text)) return ref.read(epic1OnProvider) ? null : _epic1OffLine;
    final read = _readOf(text);
    switch (read.kind) {
      case RecipientInputKind.empty:
        return required ? l.sendAddressMissing : null;
      // A transaction text: its own notice offers to open it, never an error.
      case RecipientInputKind.slate:
        return null;
      // Words: a contact's name while one matches.
      case RecipientInputKind.text:
        return _nameMatches(text, watch: false).isNotEmpty ? null : l.sendProblemNotAddress;
      case RecipientInputKind.invalid:
        return sendProblemText(l, read.problem ?? RecipientProblem.incomplete);
      case RecipientInputKind.https || RecipientInputKind.http:
        return httpAddressComplete(read.address) ? null : l.sendProblemIncomplete;
      case RecipientInputKind.onion:
        if (!torBuilt) return l.sendTorNotInVersion;
        if (ref.read(phoneTorProvider).phase == PhoneTorPhase.unavailable) return l.sendTorUnavailable;
        // An onion with a typo: the check's own sentence says so.
        return ref.read(walletServiceProvider).validateOnionAddress(address: read.address) ? null : l.sendOnionIncomplete;
      case RecipientInputKind.epicbox:
        if (_isOwnAddress(read)) return l.sendProblemOwn;
        if (_noPaymentsProblem(address: read.address) case final stop?) return stop;
        return ref.read(walletServiceProvider).validateEpicboxAddress(address: read.address)
            ? null
            : (read.key ?? '').length < 52
            ? l.sendAddressIncomplete
            : l.sendAddressNotEpic;
    }
  }

  /// The stop for a contact that takes no payments, by its pairing or its Epicbox address:
  /// "‹name› takes no payments." under To, and Continue stays off.
  String? _noPaymentsProblem({String? pairingId, String? address}) {
    final refusals = ref.read(paymentRefusalsProvider);
    return refusals.refusesPayments(pairingId: pairingId, address: address)
        ? context.l10n.contactNoPaymentsNamed(refusals.refusedName(pairingId: pairingId, address: address) ?? '')
        : null;
  }

  /// [to] is this wallet's own Epicbox address: the key the same (case counts) and the relay
  /// this wallet's.
  bool _isOwnAddress(RecipientInput to) {
    final own = ref.read(addressProvider).value;
    if (own == null || own.isEmpty || to.kind != RecipientInputKind.epicbox) return false;
    final mine = _readOf(own);
    return mine.key == to.key && mine.host == to.host;
  }

  /// The field was left: errors show now. The field keeps what was given; the method line shows
  /// the address as it will be contacted.
  void _recipientFocusChanged() {
    if (_recipientFocus.hasFocus || _stage != SendStage.recipient) return;
    if (_contact != null || _recipient.text.trim().isEmpty) return;
    setState(() {
      _settleRecipient();
      _recipientError = _recipientProblem(_recipient.text);
    });
  }

  /// To is settled: the reach check may ask. The text stays as given (the parser reads its
  /// clean form). Call inside setState.
  void _settleRecipient() => _touched = true;

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty || !mounted) return;
    _openText(text, CodeOrigin.paste);
  }

  /// A scanned or pasted text: a payment code fills the form, an address the To field (as
  /// given), and anything the router knows elsewhere goes
  /// there. A transaction text lands in the field with its "Open it" notice unless [open] (that
  /// button). Plain text that is none of these (a name, half an address) lands in the To field,
  /// where its own check speaks. [typedOver] is the To text before the code was typed or pasted
  /// into the field: a code that opens a sheet puts it back, so the field never keeps the code
  /// behind the sheet.
  void _openText(String text, CodeOrigin origin, {String? typedOver, bool open = false}) {
    final l = context.l10n;
    // An invite page's link (the inviter's QR, Share invite) is read as the bare invite, as
    // Home's scan reads it.
    final invite = parseInvite(text);
    if (invite != null) text = invite.invite;
    if (looksLikeEpic1Link(text)) {
      unawaited(_openEpic1(text, typedOver: typedOver));
      return;
    }
    final code = classifyFor(ref.read(walletServiceProvider), text);
    final read = _readOf(text);
    switch (code) {
      case PaymentRequest() when requestCarriesMore(code):
        _applyRequest(code, origin);
      case PaymentRequest(:final recipient) || ScannedAddress(:final recipient):
        // A code with a second address fills the one whose method is on.
        final to = code is PaymentRequest ? _requestRecipient(code) : recipient;
        _setRecipient(to.address, origin: origin, given: code is ScannedAddress ? text : null);
      case SlateText() when !open && origin == CodeOrigin.paste:
        _setRecipient(text);
      // An address in text around it, or written another way: Send's own reader takes it.
      case UnknownCode() when read.isAddress && origin != CodeOrigin.link:
        _setRecipient(read.address, origin: origin == CodeOrigin.paste ? null : origin, given: text);
      case UnknownCode(reason: UnknownReason.notEpic)
          when origin == CodeOrigin.paste && !looksLikeCode(text):
        _setRecipient(text);
      // A pasted code that is no payment: the text stays in the field, to be read and edited.
      case WrongNetwork() when origin == CodeOrigin.paste:
        _pastedWithError(text, l.scanWrongNetworkBody);
      case UnknownCode(:final reason)
          when origin == CodeOrigin.paste:
        _pastedWithError(
          text,
          reason == UnknownReason.badAddress
              ? l.scanBadAddress
              : l.scanNotEpicBody,
        );
      default:
        if (typedOver != null) {
          setState(() {
            _recipient.text = typedOver;
            _lastTo = typedOver;
            _recipientError = null;
          });
        }
        unawaited(
          openScannedCode(
            context,
            ref,
            code,
            origin: origin,
            scanAgain: origin == CodeOrigin.qr ? _scan : null,
          ),
        );
    }
  }

  /// Puts a pasted [text] that cannot be paid in the To field, with [problem] under it.
  void _pastedWithError(String text, String problem) {
    _setRecipient(text);
    setState(() => _recipientError = problem);
  }

  /// The connection a payment to [to] takes, for the Tor switch: Epicbox's, an onion's, an
  /// https address's; null for plain http, which never goes over Tor (the mode holds it or it
  /// goes direct, [sendHoldFor]) and for anything that is no address.
  TorRoute? _routeOf(RecipientInput to) => switch (to.kind) {
    RecipientInputKind.epicbox => TorRoute.epicbox,
    RecipientInputKind.onion => TorRoute.onionDirect,
    RecipientInputKind.https => TorRoute.httpDirect,
    _ => null,
  };

  /// The connection the To text takes; Epicbox for a pairing's mailbox.
  TorRoute? get _toRoute => _pairingTo != null ? TorRoute.epicbox : _routeOf(_read);

  /// An onion with Tor off still goes: Send starts Tor for it ([PhoneTor.whileSending]).
  static bool _goes(TorWay way) => torGoes(way) || way == TorWay.needsTor;

  /// The Tor switch's state, watched: for build only.
  TorState get _torState => phoneTorState(ref.watch(phoneTorProvider));

  /// How [route] goes with the Tor switch at [state] (now, watched, by default); clearnet for
  /// no route.
  TorWay _wayOf(TorRoute? route, [TorState? state]) =>
      route == null ? TorWay.clearnet : torWay(route, state ?? _torState);

  /// The way a connection problem leaves: Pay in person (a QR Payment, where this phone
  /// offers it) and Pay with a file, each while its method is on.
  bool get _qrOffered => _watchedPayments.directQr && offersQrPayment(ref);

  bool get _fileOffered =>
      _watchedPayments.directFile || hasPendingFileSend(ref.watch(homeProvider.select((h) => h.value?.transactions)));

  Future<void> _scan() async {
    final text = await ref.read(qrScannerProvider).scanCode(context);
    if (text != null && mounted) _openText(text, CodeOrigin.qr);
  }

  PaymentPrefs get _payments => sendPayments(ref);

  /// The address a payment code fills in, picked by which methods are on
  /// ([PaymentRequest.recipientFor]).
  Recipient _requestRecipient(PaymentRequest request) =>
      request.recipientFor(_payments.offers);

  /// Fills the form from a payment code: the address, the amount and the note. Nothing is
  /// sent; every field stays editable and the review and PIN still come first.
  void _applyRequest(PaymentRequest request, CodeOrigin origin) {
    if (_holdsPayment) {
      _laterRequest = (request: request, origin: origin);
      _laterRecipient = null;
      _laterPairing = null;
      return;
    }
    if (_stage == SendStage.fileAmount) {
      _viaQr = false;
      _stage = SendStage.recipient;
    }
    _setRecipient(_requestRecipient(request).address);
    setState(() => _fillFromRequest(request, origin));
    if (_amount.text.isNotEmpty) _onAmountChanged(_amount.text);
    // The router checked the address; the amount is the one thing left to check. After the
    // next build, which works out what the network mode allows for the method the code set.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _request != request) return;
      if (_stage == SendStage.recipient &&
          _recipientError == null &&
          _block == NetBlock.none) {
        _toAmount(focus: false);
      }
    });
  }

  /// A payment is under way or held here: a send runs, waits for its tracker or a file, or
  /// a refused send keeps its payment. A new recipient waits for the next form.
  bool get _holdsPayment =>
      _busy ||
      _stage == SendStage.sent ||
      _stage == SendStage.fileMade ||
      _stage == SendStage.fileSent ||
      _sendFailed;

  /// The amount and note fields from [request]. Call inside setState or initState.
  void _fillFromRequest(PaymentRequest request, CodeOrigin? origin) {
    final previousNote = _request?.note;
    if (previousNote != null && _note.text == previousNote) _note.clear();
    _request = request;
    _origin = origin;
    _requestAddress = parseRecipient(_requestRecipient(request).address).address;
    _requestBanner = true;
    _fiatEntry = false;
    _maxUsed = false;
    final amount = request.amount;
    _amount.text = amount == null
        ? ''
        : localDecimal(context.l10n, formatEpic(amount));
    _parsedAmount = amount;
    _amountError = null;
    _dropEstimate();
    final note = request.note;
    // The note travels in the payment, signed, up to its byte limit; a longer one shows only
    // in the payee block, never cut. Prefilled, its tile stays folded and shows it.
    if (note != null && utf8Length(note) <= slateMessageMaxBytes) {
      _note.text = note;
    }
  }

  /// The pairing a contact with no address is paid through, when the wallet pairs.
  PairingRecord? _pairingOnly(Contact contact, {bool watch = false}) {
    if (contact.addresses.isNotEmpty) return null;
    if (!(watch ? ref.watch(pairingSupportedProvider) : ref.read(pairingSupportedProvider))) return null;
    return watch ? ref.watch(contactPairingProvider(contact.id)) : ref.read(contactPairingProvider(contact.id));
  }

  /// What holds a send to [to] now: the network mode ([sendHoldFor]). Read in a build.
  SendHold? _holdOf(RecipientInput to) => sendHoldFor(
    to,
    mode: AdvancedOptions.of(context).networkMode,
    torOn: ref.watch(phoneTorProvider.select((s) => s.receiving)),
  );

  /// [to] cannot be paid now: the mode holds it, or its method is off in Settings ›
  /// Transactions. For a contact's addresses.
  bool _heldNow(RecipientInput to, {bool watch = true}) {
    final mode = AdvancedOptions.of(context).networkMode;
    final torOn = watch ? ref.watch(phoneTorProvider.select((s) => s.receiving)) : ref.read(phoneTorProvider).receiving;
    if (sendHoldFor(to, mode: mode, torOn: torOn) != null) return true;
    final kind = sendMethodKind(to);
    return kind != null && !(watch ? _watchedPayments : _payments.copyWith(linkHttp: true)).offers(kind);
  }

  /// The index in [contact]'s addresses Send uses first: the one last paid successfully
  /// ([lastPaidAddress]) when it can be paid now, else the best by method ([bestAddressIndex]).
  int _bestIndex(Contact contact, {bool watch = true}) {
    final txs = (watch ? ref.watch(homeProvider) : ref.read(homeProvider)).value?.transactions ?? const <TxEntry>[];
    final paid = contact.addresses.length > 1 ? lastPaidAddress(contact, txs) : null;
    if (paid != null) {
      final i = contact.addresses.indexOf(paid);
      final to = _readOf(paid);
      if (i >= 0 && to.isAddress && !_heldNow(to, watch: watch)) return i;
    }
    return bestAddressIndex(contact.addresses, read: _readOf, held: (to) => _heldNow(to, watch: watch));
  }

  /// "epic1 is off in the payment settings.", the line under To for an epic1 link while the
  /// switch is off.
  String get _epic1OffLine => context.l10n.netBlockMethodOff(context.l10n.deskE1SetSwitch);

  /// To holds an epic1 link or address and epic1 is on: Continue pays it through the epic1 flow.
  bool get _epic1LinkInTo {
    final text = _recipient.text;
    return _pairingTo == null && looksLikeEpic1Link(text) && ref.read(epic1OnProvider);
  }

  /// An epic1 link or address typed, pasted or scanned into Send: epic1 on, the epic1 pay flow
  /// opens (the field goes back to what it held and is cleared after a payment); epic1 off, the
  /// text stays in To with its line.
  Future<void> _openEpic1(String text, {String? typedOver}) async {
    if (typedOver != null) {
      _recipient.text = typedOver;
      _lastTo = typedOver;
    }
    if (!ref.read(epic1OnProvider)) {
      _pastedWithError(text, _epic1OffLine);
      return;
    }
    // The picked contact's own link: its other ways under the review's Change; the one picked
    // comes back here as the recipient, on to the amount.
    final contact = _contact;
    final mine = contact != null && contact.epic1 != null && epic1AsLink(contact.epic1!) == epic1AsLink(text);
    final done = await openEpic1LinkSend(
      context,
      text,
      name: mine ? contact.name : '',
      others: mine ? epic1OtherWays(contact, ref.read(contactPairingProvider(contact.id))) : const [],
      onOther: !mine
          ? null
          : (w) {
              if (!mounted) return;
              if (w.pairingId case final id?) {
                _setPairing(id);
              } else {
                _pickAddress(w.address!);
              }
              _toAmount();
            },
    );
    if (done && mounted) {
      setState(() {
        _recipient.clear();
        _lastTo = '';
        _recipientError = null;
      });
    }
  }

  /// [contact] as the recipient: its chip in To and its epic1 link while epic1 is on
  /// ([contactEpic1First]), else its first address that can be paid now, or its pairing.
  /// [address], one of its addresses, is used instead when given (Recent).
  void _useContact(Contact contact, {String? address}) {
    if (address == null) {
      if (contactEpic1First(contact, epic1On: ref.read(epic1OnProvider)) case final link?) {
        _setRecipient(link, contact: contact);
        return;
      }
    }
    if (_pairingOnly(contact) case final pairing?) {
      _setPairing(pairing.id);
      return;
    }
    final i = _bestIndex(contact, watch: false);
    final use = address ?? (i < 0 ? contact.address : contact.addresses[i]);
    _setRecipient(_readOf(use).isAddress ? _readOf(use).address : use, contact: contact);
  }

  /// Change on the method line: another of the contact's addresses. Only the method line
  /// follows.
  void _pickAddress(String address) {
    final contact = _contact;
    if (contact == null) return;
    _setRecipient(_readOf(address).isAddress ? _readOf(address).address : address, contact: contact);
  }

  /// The recipient is the pairing [id], a contact with no address: its card takes the To
  /// field's place and the payment goes through its mailbox. Over a payment in progress, the
  /// next form takes it.
  void _setPairing(String id) {
    if (_holdsPayment) {
      _laterPairing = id;
      _laterRecipient = null;
      _laterRequest = null;
      return;
    }
    _closeChecks();
    setState(() {
      _recipient.clear();
      _lastTo = '';
      _leaveRequest();
      _pairingTo = id;
      _contact = null;
      _touched = false;
      _viaMailboxChoice = null;
      _viaQr = false;
      // Not held (above): the amount, the review or the file route go back to the recipient.
      _stage = SendStage.recipient;
      _recipientError = null;
      _error = null;
    });
  }

  /// × on the filled To field, the contact chip or the pairing card. Leaving Send keeps the
  /// draft (people switch tabs to check the balance), so a filled recipient always has this
  /// way out: the recipient goes with everything that followed from it (a code's untouched
  /// amount and note, the warnings), back to step 1's empty start. Amount and note typed by
  /// hand stay.
  void _clearRecipient() {
    _closeChecks();
    setState(() {
      _recipient.clear();
      _lastTo = '';
      _leaveRequest();
      _pairingTo = null;
      _contact = null;
      _touched = false;
      _viaMailboxChoice = null;
      _recipientError = null;
      _error = null;
      _viaQr = false;
      _stage = SendStage.recipient;
      _startOn(_phoneStart(_payments));
    });
  }

  /// Fills the recipient and checks it at once, as after a paste. An address stays as given
  /// ([given], the text as pasted or scanned); the method line shows its clean form. [contact]
  /// puts its chip in To.
  void _setRecipient(String text, {CodeOrigin? origin, String? given, Contact? contact}) {
    if (_holdsPayment) {
      // Not over a payment in progress, or one a refused send holds: the next form takes
      // it, so Send again cannot make a second payment meanwhile.
      _laterRecipient = text;
      _laterOrigin = origin;
      _laterRequest = null;
      _laterPairing = null;
      return;
    }
    final read = _readOf(text);
    final clean = read.isAddress ? read.address : (read.kind == RecipientInputKind.slate ? text : text.trim());
    // The field keeps what was given; a contact's address is its own.
    final shown = contact != null || read.kind == RecipientInputKind.slate ? clean : (given ?? text).trim();
    _pairingTo = null;
    _recipient.text = shown;
    _lastTo = shown;
    if (_stage == SendStage.amount || _stage == SendStage.review) {
      _closeChecks();
      _stage = SendStage.recipient;
    }
    setState(() {
      _leaveRequest();
      if (origin != null) {
        _origin = origin;
        _requestAddress = clean;
      }
      _contact = contact;
      _touched = true;
      _viaMailboxChoice = null;
      _recipientError = _recipientProblem(_recipient.text);
      _error = null;
    });
  }

  void _saveContact(String address) => Navigator.of(context).push<Contact>(
    MaterialPageRoute<Contact>(
      builder: (_) => ContactEditScreen(address: address),
    ),
  );

  /// On to the amount; [focus] puts the cursor there (not for a code, whose amount is read
  /// first, with the keyboard down). A hold of the mode keeps the step.
  void _toAmount({bool focus = true}) {
    if (_epic1LinkInTo) {
      unawaited(_openEpic1(_recipient.text.trim()));
      return;
    }
    if (_contact == null && _pairingTo == null) setState(_settleRecipient);
    final problem = _recipientProblem(_recipient.text, required: true);
    final read = _read;
    final held = _pairingTo == null && read.isAddress && _heldNow(read, watch: false);
    setState(() {
      _recipientError = problem;
      _error = null;
      if (problem == null && !held && (_pairingTo != null || read.isAddress)) _stage = SendStage.amount;
    });
  }

  /// The Android back: the step the header's arrow goes to, held like the arrow while the
  /// fee is worked out or the payment is sent. False where the step has no arrow.
  bool _stepBack() {
    final VoidCallback? back = switch (_stage) {
      SendStage.amount || SendStage.fileAmount => _toRecipient,
      SendStage.review when !_sendFailed => _backToAmount,
      _ => null,
    };
    if (back == null) return false;
    if (!_busy && !_estimating) back();
    return true;
  }

  void _toRecipient() {
    _closeChecks();
    setState(() {
      _stage = SendStage.recipient;
      _error = null;
    });
  }

  /// The file route, from the recipient step or from a relay that does not answer. The
  /// amount and the note stay.
  void _toFileRoute({bool qr = false}) {
    _closeChecks();
    setState(() {
      _viaQr = qr;
      _filePlain = false;
      _stage = SendStage.fileAmount;
      _error = null;
      _sendFailed = false;
      _undelivered = null;
      _nothingStored = false;
      _cancelFailed = false;
    });
  }

  // Amount.

  /// Parses the amount field in the current unit into atomic EPIC.
  BigInt _parseAmount(String text) {
    final clean = normalizeAmountText(
      text,
      unit: _fiatEntry ? _currency : 'epic',
      groupSeparator: NumberFormat.decimalPattern(context.l10n.localeName)
          .symbols
          .GROUP_SEP,
    );
    final BigInt amount;
    if (_fiatEntry) {
      final price = _price;
      if (price == null || price <= 0) {
        throw LocalizedFormatException((l) => l.sendAmountNoPrice, text);
      }
      amount = fiatToAtomic(clean, price, text, digits: _fiatDigits);
    } else {
      amount = parseEpic(clean);
    }
    return amount;
  }

  void _onAmountChanged(String text) {
    _debounce?.cancel();
    _maxUsed = false;
    final l = context.l10n;
    BigInt? amount;
    String? problem;
    if (text.trim().isNotEmpty) {
      try {
        amount = _parseAmount(text);
        if (amount == BigInt.zero) problem = l.sendAmountZero;
      } on FormatException catch (e) {
        problem = describeError(l, e);
      }
    }
    setState(() {
      _parsedAmount = problem == null ? amount : null;
      _amountError = problem;
      _dropEstimate();
      _error = null;
    });
    final valid = _parsedAmount;
    // More than can be spent: said at once, and no estimate is asked for it.
    if (valid != null && !_gate.notEnough) {
      _debounce = Timer(
        const Duration(milliseconds: 400),
        () => _estimateFee(valid),
      );
    }
  }

  /// Another amount: the old one's estimate, its error and its retry go. Inside setState.
  void _dropEstimate() {
    _amountEdits++;
    _estimate = null;
    _estimateError = null;
    feeSettled();
  }

  @override
  bool get canRetryFee =>
      !_busy &&
      !_estimating &&
      (_stage == SendStage.recipient || _stage == SendStage.amount || _stage == SendStage.fileAmount);

  @override
  void clearFeeError() {
    _estimate = null;
    _estimateError = null;
  }

  Future<FeeEstimate?> _estimateFee(BigInt amount) async {
    final session = ref.read(sessionProvider);
    if (session == null) return null;
    final strategy = _strategyOverride;
    try {
      final plan = await _plan(
        session,
        amount,
        ref.read(countedConfirmationsProvider),
      );
      // One asked for the strategy picked before says nothing about this one.
      if (mounted && _parsedAmount == amount && _strategyOverride == strategy) {
        feeSettled();
        setState(() {
          _estimate = plan.estimate;
          _options = plan.options;
          _estimateError = null;
        });
      }
      return plan.estimate;
    } catch (error) {
      if (mounted && _parsedAmount == amount && _strategyOverride == strategy) {
        feeFailed(error, () => _estimateFee(amount));
        setState(() => _estimateError = describeError(context.l10n, error));
      }
      return null;
    }
  }

  void _chooseStrategy(SelectionStrategy strategy) {
    // The estimate was made for the other strategy: the confirm waits for the new one.
    setState(() {
      _strategyOverride = strategy;
      if (!_maxUsed) {
        _estimate = null;
        _options = null;
      }
    });
    final amount = _parsedAmount;
    if (amount != null && !_maxUsed) _estimateFee(amount);
  }

  /// Smallest / All for this payment; only with Send options on.
  Widget _strategyPicker(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final current =
        _strategyOverride ??
        ref.watch(appSettingsProvider).value?.sendStrategy ??
        SelectionStrategy.smallest;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Named, so All never reads as "send all".
          Text(
            l.deskSendAdvStrategy,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: t.dim),
          ),
          const SizedBox(height: 6),
          Semantics(
            label: l.deskSendAdvStrategy,
            container: true,
            child: SegmentedButton<SelectionStrategy>(
              key: sendStrategyKey,
              segments: [
                ButtonSegment(
                  value: SelectionStrategy.smallest,
                  label: Text(l.outputsSmallest),
                ),
                ButtonSegment(
                  value: SelectionStrategy.all,
                  label: Text(l.outputsAll),
                ),
              ],
              selected: {current},
              showSelectedIcon: false,
              expandedInsets: EdgeInsets.zero,
              style: const ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size(0, 44)),
              ),
              onSelectionChanged: (chosen) => _chooseStrategy(chosen.first),
            ),
          ),
        ],
      ),
    );
  }

  /// Switches the amount field between EPIC and fiat, keeping the amount.
  void _toggleUnit() {
    final price = _price;
    final amount = _parsedAmount;
    if (price == null) {
      // The price went away while entering fiat: start over in EPIC.
      _amount.clear();
      setState(() => _fiatEntry = false);
      _onAmountChanged('');
      return;
    }
    setState(() => _fiatEntry = !_fiatEntry);
    if (amount == null) {
      _onAmountChanged(_amount.text);
      return;
    }
    // Only the text changes. The exact amount (from Max, say) stays until the user edits the
    // field; re-reading the rounded fiat text would change it.
    _amount.text = localDecimal(
      context.l10n,
      _fiatEntry
          ? (amount / atomicPerEpic * price).toStringAsFixed(_fiatDigits)
          : formatEpic(amount),
    );
  }

  /// The Max button: a second tap puts Max away, and the amount goes with it.
  Future<void> _max() async {
    if (_maxUsed) {
      _setAmountText('');
      return;
    }
    await _fillMax();
  }

  /// Fills in the largest amount that can be sent now, with its fee (also again when the
  /// balance changed under a Max).
  Future<void> _fillMax() async {
    final session = ref.read(sessionProvider);
    if (session == null) return;
    _debounce?.cancel();
    final edits = _amountEdits;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final estimate = await session.estimateMax(
        minimumConfirmations: ref.read(countedConfirmationsProvider),
      );
      if (!mounted || edits != _amountEdits) return;
      feeSettled();
      _amount.text = localDecimal(context.l10n, formatEpic(estimate.amount));
      setState(() {
        _fiatEntry = false;
        _maxUsed = true;
        _parsedAmount = estimate.amount;
        _amountError = null;
        _estimate = estimate;
        _estimateError = null;
      });
    } catch (error) {
      if (mounted && edits == _amountEdits) {
        feeFailed(error, _fillMax);
        setState(() => _estimateError = describeError(context.l10n, error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The amount against the spendable balance and the estimate made for it
  /// ([SendAmountGate]): Continue, Make payment file and Make payment QR wait for it.
  SendAmountGate get _gate => _gateWith(_feeShown);

  SendAmountGate _gateWith(FeeEstimate? estimate) => SendAmountGate.check(
    amount: _parsedAmount?.toInt(),
    spendable: (_keptFits?.spendable ?? ref.read(homeProvider).value?.summary.spendable)?.toInt(),
    estimate: estimate == null
        ? null
        : (amount: estimate.amount.toInt(), fee: estimate.fee.toInt()),
    estimateFailed: _keptFits == null && _estimateError != null,
  );

  bool get _amountReady => _gate.ready && !_estimating;

  /// A payment made for a file that was then neither sealed nor cancelled: it waits in the
  /// wallet with its coins locked, and its slate is in no one's hands. The next press seals this
  /// one again, or only cancels it when something changed since ([_unsealedStands]).
  _Unsealed? _unsealed;

  /// [_unsealed] while the file step asks for its amount with its choice of coins; null
  /// otherwise. Its own fee and the balance it was made from are shown then: its coins are
  /// locked, so an estimate made now is for others.
  _Unsealed? get _keptFits {
    final kept = _unsealed;
    if (kept == null || _stage != SendStage.fileAmount) return null;
    return kept.estimate.amount == _parsedAmount && kept.choice == _coinChoice ? kept : null;
  }

  /// The estimate on screen: [_keptFits]'s own, or the last one asked.
  FeeEstimate? get _feeShown => _keptFits?.estimate ?? _estimate;

  /// Whether the press may do something: the amount fits, or [_unsealed] is there to be sealed
  /// or cancelled.
  bool get _fileReady => _amountReady || (!_estimating && _unsealed != null && _parsedAmount != null);

  /// Whether the press goes on to make the file. No, when [_unsealed] is another payment than the
  /// one asked now, or is gone: it is cancelled, the fee is asked again now that its coins are
  /// free, and the next press makes the new one with that fee on screen.
  Future<bool> _unsealedStands(String message) async {
    final kept = _unsealed;
    if (kept == null) return true;
    final container = ProviderScope.containerOf(context, listen: false);
    final hold = ref.read(autoLockHoldProvider.notifier);
    var stands = false;
    await _run((session) => hold.payment(() async {
      var cancelled = false;
      try {
        final row = (await session.transactions(refresh: false))
            .where((t) => t.key == 's:${kept.slate.slateId}' && t.status == TxStatus.awaitingRecipient && t.id != null)
            .firstOrNull;
        if (row != null && _keptFits != null && kept.message == message) {
          stands = true;
          return;
        }
        if (row != null) {
          await cancelTellingRelay(session, row);
          cancelled = true;
        }
      } catch (error) {
        logWarn('send', 'the payment without a file is not cancelled: ${describeError(englishStrings, error)}');
        if (mounted) setState(() => _error = waitsInActivity(context.l10n, describeError(context.l10n, error)));
        return;
      } finally {
        container.invalidate(homeProvider);
      }
      _unsealed = null;
      if (cancelled && mounted) ref.read(noticeProvider.notifier).show(context.l10n.txDetailsPaymentCancelled, level: NoticeLevel.success);
    }));
    final amount = _parsedAmount;
    if (stands || !mounted || _unsealed != null || amount == null) return stands;
    if (_maxUsed) {
      await _fillMax();
    } else {
      setState(() {
        _estimate = null;
        _options = null;
        _estimateError = null;
      });
      await _estimateFee(amount);
    }
    return false;
  }

  // Review.

  void _closeChecks() {
    _checks?.close();
    _checks = null;
  }

  /// The recipient's relay for the review's check; none for a pairing recipient, whose
  /// mailbox payment LEPIC holds in its outbox until the relay takes it.
  EpicboxRelay? get _relay => _pairingTo != null
      ? null
      : recipientRelay(parseRecipient(_recipient.text).address);

  /// The open payment of this amount the review names ([repeatedPayment]): looked up before this
  /// payment is made, so it never names itself.
  ({TxEntry tx, bool removed})? _repeat;

  ({TxEntry tx, bool removed})? _openPayment(BigInt amount) => repeatedPayment(
    (ref.read(homeProvider).value?.transactions ?? const <TxEntry>[]).where(
      (tx) =>
          tx.kind == TxKind.sent &&
          tx.move == null &&
          tx.blockHeight == null &&
          (tx.status == TxStatus.awaitingRecipient || tx.status == TxStatus.awaitingConfirmation) &&
          txAmount(tx).amount == amount,
    ),
    (tx) => (tx.counterparty, tx.pairingId),
    [for (final c in ref.read(contactsProvider).value ?? const <Contact>[]) (c.id, c.addresses)],
    ref.read(pairingsProvider).value,
    to: _read.address,
    pairingId: _payMailbox(watch: false)?.id,
  );

  /// Asks the wallet for the fee again (outputs may have changed since the last estimate)
  /// while [sendPreflightProvider] checks the node and epicbox, then shows the review.
  Future<void> _toReview() async {
    if (_estimating || _busy) return;
    final session = ref.read(sessionProvider);
    final amount = _parsedAmount;
    if (session == null || amount == null) return;
    // The tap asks again: an amount above the spendable balance goes no further.
    if (_gate.notEnough) {
      setState(() {});
      return;
    }
    final problem = _recipientProblem(_recipient.text, required: true);
    if (problem != null) {
      setState(() {
        _recipientError = problem;
        _stage = SendStage.recipient;
      });
      return;
    }
    _closeChecks();
    _checks = ref.listenManual(sendPreflightProvider(_relay), (_, _) {});
    setState(() {
      _estimating = true;
      _error = null;
      _sendFailed = false;
      _undelivered = null;
      _nothingStored = false;
      _cancelFailed = false;
    });
    try {
      // The wallet at the address must have answered: the amount and review can be reached before the check ends.
      if (!await _reachSettled()) {
        _closeChecks();
        if (mounted) setState(() => _stage = SendStage.recipient);
        return;
      }
      final minimum = ref.read(countedConfirmationsProvider);
      final plan = _maxUsed
          ? (
              estimate: await session.estimateMax(minimumConfirmations: minimum),
              options: null,
            )
          : await _plan(session, amount, minimum);
      final estimate = plan.estimate;
      if (!mounted) return;
      feeSettled();
      // The fresh estimate must fit what can be spent now, or the review does not open (Max
      // asked for what fits).
      if (!_maxUsed && !_gateWith(estimate).ready) {
        _closeChecks();
        setState(() {
          _estimate = estimate;
          _options = plan.options;
          _estimateError = null;
        });
        return;
      }
      setState(() {
        _estimate = estimate;
        _options = plan.options;
        _estimateError = null;
        if (_maxUsed && estimate.amount != amount) {
          _parsedAmount = estimate.amount;
          if (!_fiatEntry) {
            _amount.text = localDecimal(
              context.l10n,
              formatEpic(estimate.amount),
            );
          }
        }
        _repeat = _openPayment(estimate.amount);
        _stage = SendStage.review;
      });
    } catch (error) {
      _closeChecks();
      if (mounted) {
        feeFailed(error, _maxUsed ? _fillMax : () => _estimateFee(amount));
        setState(() => _estimateError = describeError(context.l10n, error));
      }
    } finally {
      if (mounted) setState(() => _estimating = false);
    }
  }

  void _backToAmount() {
    _closeChecks();
    setState(() {
      _stage = SendStage.amount;
      _error = null;
      _sendFailed = false;
      _undelivered = null;
      _nothingStored = false;
      _cancelFailed = false;
    });
  }

  /// Runs one wallet action at a time; a second tap while one runs does nothing.
  /// "x EPIC is held by a payment Desktop is making.", one line per device holding coins here.
  List<Widget> _heldLines(BuildContext context) {
    final l = context.l10n;
    final view = ref.watch(phoneDevices.view);
    if (view == null || view.held.isEmpty) return const [];
    final outputs = ref.watch(walletOutputsProvider).value ?? const <WalletOutput>[];
    return [
      for (final e in heldValueByDevice(view.book, outputs).entries)
        if (e.value > BigInt.zero)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l.sendHeldByDevice(epicFor(l, e.value, unit: false), view.nameOf(e.key)),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.tokens.dim),
            ),
          ),
    ];
  }

  Future<void> _run(Future<void> Function(WalletSession session) action) async {
    if (_busy) return;
    final session = ref.read(sessionProvider);
    if (session == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    // The linked devices hear of the send at once. The payment itself reads them first
    // ([WalletSession.beforeSpend]).
    final devices = ref.read(deviceServiceProvider);
    try {
      await action(session);
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = paymentErrorText(context.l10n, error);
          if (error is! WalletError) return;
          // Not paid: the review shows what it costs now, and Send waits for another press.
          if (error.neededFee case final fee?) _estimate = _estimate?.atFee(fee);
          if (error.kind == WalletErrorKind.slateIdTaken && _stage == SendStage.review) {
            _error = null;
            _sendFailed = true;
            _undelivered = null;
            _nothingStored = false;
            _storedUnknown = true;
            _storedError = error;
          }
        });
        nodeFailed(error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
      unawaited(devices?.announceNow());
    }
  }

  /// True while the PIN sheet asks: the review sheet and its dim hide under it (Start-5).
  bool _pinShowing = false;

  /// Every send asks the PIN right before money moves (the desktop asks the password), unless
  /// the wallet pays without the PIN ([skipsPaymentPin]). True once it checked out; false when
  /// the user cancelled or the wallet is gone. [sending] runs with the sheet still open, once
  /// the PIN is accepted; it does not run where no sheet was shown.
  Future<bool> _pinGate(String reason, {String? title, Future<void> Function()? sending}) async {
    final session = ref.read(sessionProvider);
    final config = ref.read(walletConfigProvider);
    if (session == null || config == null) return false;
    // Ask for PIN on payments off: the review sheet was the confirm step.
    if (await skipsPaymentPin(ref)) return mounted;
    if (!mounted) return false;
    final vault = ref.read(vaultProvider);
    // Start-5: the PIN sheet stands alone over the dimmed amount; the review sheet steps aside.
    setState(() => _pinShowing = true);
    final bool? ok;
    try {
      ok = await showPinSheet<bool>(
        context,
        title: title,
        reason: reason,
        action: (pin) async {
          await vault.checkPin(session, config, pin);
          return true;
        },
        sending: sending,
      );
    } finally {
      if (mounted) setState(() => _pinShowing = false);
    }
    return ok == true && mounted;
  }

  /// Sends the reviewed payment. A payment link that comes meanwhile is dropped, so it cannot
  /// change what the user is confirming.
  Future<void> _send() async {
    // A second tap while the first one's dialogs show: that send holds the flag.
    if (_asking) return;
    final busy = ref.read(linkBusyProvider.notifier);
    busy.set(true);
    await _withMoment(() async {
      try {
        await _sendReviewed();
      } finally {
        busy.set(false);
      }
    });
  }

  /// Runs [send]; a payment it sent gets the "Payment sent" moment over its page.
  Future<void> _withMoment(Future<void> Function() send) async {
    _moment = true;
    _sentUnlisted = false;
    _unposted = false;
    try {
      await send();
      if (!mounted) return;
      if (_sentUnlisted) return _done();
      final sent = _sent;
      // Answered over Tor or HTTP but not posted, or not delivered: the page says so, with no
      // moment before it.
      if (_stage == SendStage.sent && sent != null && !_unposted && !sent.tx.canSendAgain && sent.tx.status != TxStatus.cancelled) {
        await showPaymentSent(context, amount: sent.amount, name: _sentName(sent) ?? shortAddress(sent.to.address));
      }
    } finally {
      _moment = false;
      if (mounted) setState(() {});
    }
  }

  /// The moment of a file or QR payment whose reply was posted here, over its steps.
  Future<void> _fileMoment() async {
    final tx = _filePosted;
    if (!mounted || _stage != SendStage.fileSent || tx == null || !_onItsWay(tx)) return;
    setState(() => _moment = true);
    try {
      final sealedFor = _sealedFor;
      await showPaymentSent(
        context,
        amount: _parsedAmount ?? txAmount(tx).amount,
        name: sealedFor == null ? null : _pairingNameOf(sealedFor.id),
      );
    } finally {
      _moment = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _sendReviewed() async {
    final reviewed = _estimate;
    // A second tap can land on the old button after the first send already finished.
    if (reviewed == null || _stage != SendStage.review) return;
    // A second tap while the first one's dialogs show opens no second set.
    if (_asking) return;
    // A failed send the wallet may still hold: it is delivered again or cancelled, never paid beside.
    if (_sendFailed && !_nothingStored) return;
    // Asked again on the tap: the reviewed amount and its fee must fit what can be spent now.
    if (!_gateWith(reviewed).ready) {
      setState(() {});
      return;
    }
    final l = context.l10n;
    final to = parseRecipient(_recipient.text);
    Future<void>? running;
    _asking = true;
    try {
      final passed = await _pinGate(
        l.paymentAmountTo(epicText(l, reviewed.amount), _toName(l)),
        title: l.paymentApproveTitle,
        // Over Tor the review says what Tor does, which can take a while: its sheet closes first.
        sending: to.kind == RecipientKind.tor
            ? null
            : () => running = _sendNow(reviewed, to),
      );
      // A send that began is seen through, also when something else closed the sheet over it.
      final begun = running;
      if (begun != null) return await begun;
      if (!passed) return;
      // Held until the payment ends, as when it runs under the sheet.
      await _sendNow(reviewed, to);
    } finally {
      _asking = false;
    }
  }

  /// Sends [reviewed] to [to], approved a moment ago.
  Future<void> _sendNow(FeeEstimate reviewed, Recipient to) async {
    if (!mounted || _stage != SendStage.review || _busy) return;
    // The balance may have moved while the PIN was asked.
    if (!_gateWith(reviewed).ready) {
      setState(() {});
      return;
    }
    if (to.kind == RecipientKind.tor || to.kind == RecipientKind.http) return _sendDirect(reviewed, to, overTor: to.kind == RecipientKind.tor);
    // Captured now: after the await the screen may be gone, and home must still refresh.
    final container = ProviderScope.containerOf(context, listen: false);
    // A slow send must not lock the wallet under the user and lose the tracker, or the note.
    final hold = ref.read(autoLockHoldProvider.notifier);
    final amount = reviewed.amount;
    final options = _approve(amount, reviewed.fee);
    final note = _noteText;
    // Through the pairing, sealed (RFC 9.1): a contact with no address, or one whose switch
    // is on (the rule's default, or the user's choice). Read now: the screen may be gone
    // after the await.
    final pairingTo = _pairingTo;
    final mailbox = _payMailbox(watch: false);
    if (pairingTo != null && mailbox == null) return;
    final pairingApi = ref.read(pairingApiProvider);
    final minimum = ref.read(countedConfirmationsProvider);
    return _run((session) => hold.payment(() async {
      // What the wallet held before, to tell the payment a failed send leaves behind.
      final before = await SendBefore.take(
        session,
        minimumConfirmations: minimum,
      );
      final TxEntry tx;
      try {
        tx = await (mailbox != null
            ? pairingApi.sendViaMailbox(
                id: mailbox.id,
                amount: amount,
                minimumConfirmations: minimum,
                message: note.isEmpty ? null : note,
                options: options,
              )
            : session.sendEpicbox(
                amount: amount,
                minimumConfirmations: minimum,
                address: to.address,
                message: note.isEmpty ? null : note,
                options: options,
              ));
      } on NoSharedMailbox {
        // Asked before anything is made.
        rethrow;
      } on Object catch (e) {
        final error = asWalletError(e);
        // LEPIC stores the payment and holds its coins before the relay refuses it, or before
        // anything else fails.
        final left = await before.leftBehind(
          error: error,
          to: to.address,
          amount: amount,
          match: SentToMatch.exact,
          minimumConfirmations: minimum,
        );
        final undelivered = error.kind == WalletErrorKind.transportFailed;
        if (!undelivered && !left.stored) rethrow;
        logWarn(
          'send',
          'the relay did not take it: ${describeError(englishStrings, error)}',
        );
        container.invalidate(homeProvider);
        if (mounted) {
          setState(() {
            _sendFailed = true;
            _failedViaMailbox = pairingTo == null && mailbox != null;
            _undelivered = left.payment;
            _nothingStored = left.nothingStored;
            _storedUnknown = left.stored && left.payment == null;
            _storedError = undelivered ? null : error;
            _refused = error.refusal;
            _refusedWait = error.retryAfterSecs;
          });
        }
        return;
      }
      // The payment is out; a note that fails to save must not look like a failed send.
      var noteSaved = true;
      if (note.isNotEmpty) {
        try {
          await session.setTxNote(key: tx.key, note: note);
        } catch (error) {
          logWarn(
            'send',
            'saving the note failed: ${describeError(englishStrings, error)}',
          );
          noteSaved = false;
        }
      }
      container.invalidate(homeProvider);
      container.read(trackedSendProvider.notifier).track(tx.key);
      container.read(sendWaitProvider.notifier).sent(tx);
      if (mounted) {
        _closeChecks();
        setState(() {
          _sent = _Sent(
            tx: tx,
            amount: amount,
            to: to,
            reviewedFee: reviewed.fee,
            noteSaved: noteSaved,
            pairingId: mailbox?.id,
          );
          _stage = SendStage.sent;
        });
      }
    }));
  }

  /// Failures that leave a Tor send stored and waiting (LEPIC): the review offers Try again
  /// and Cancel payment. Before anything was sent, `torNotRunning` stores nothing.
  static bool _torStores(WalletErrorKind kind) => const {
    WalletErrorKind.torNotRunning,
    WalletErrorKind.onionUnreachable,
    WalletErrorKind.transportFailed,
  }.contains(kind);

  /// A payment straight to their wallet, over HTTP or [overTor] (tor starts if it is off, the
  /// review shows it connecting). Reaching it is the whole exchange, so a success lands on the
  /// tracker past "signed". A failure that left the payment stored, its coins on hold, and over
  /// Tor any failure to reach them ([_torStores]), is kept in the review: Try again
  /// ([_resendDirect]) and Cancel payment. Any other shows in words.
  Future<void> _sendDirect(FeeEstimate reviewed, Recipient to, {required bool overTor}) {
    final container = ProviderScope.containerOf(context, listen: false);
    final hold = ref.read(autoLockHoldProvider.notifier);
    final tor = overTor ? ref.read(phoneTorProvider.notifier) : null;
    final amount = reviewed.amount;
    final options = _approve(amount, reviewed.fee);
    final note = _noteText;
    final message = note.isEmpty ? null : note;
    final minimum = ref.read(countedConfirmationsProvider);
    return _run((session) => hold.payment(() async {
      final before = await SendBefore.take(session);
      final HttpSent sent;
      try {
        sent = await (tor == null
            ? session.sendHttp(
                amount: amount,
                minimumConfirmations: minimum,
                url: to.address,
                allowPlainHttp: plainHttpToOtherDevice(to.address),
                message: message,
                options: options,
              )
            : tor.whileSending(
                () => session.sendTor(amount: amount, minimumConfirmations: minimum, onion: to.address, message: message, options: options),
              ));
      } on Object catch (e) {
        final error = asWalletError(e);
        if (!overTor) container.invalidate(homeProvider);
        final left = await before.leftBehind(
          error: error,
          to: to.address,
          amount: amount,
          match: SentToMatch.host,
        );
        final notReached = overTor && _torStores(error.kind);
        if (!notReached && !left.stored) rethrow;
        logWarn(
          'send',
          'not delivered over ${overTor ? 'Tor' : 'HTTP'}: ${describeError(englishStrings, error)}',
        );
        if (overTor) container.invalidate(homeProvider);
        final stuck = left.payment;
        // The note is the sender's own record; a resend sends the stored message again.
        if (stuck != null && note.isNotEmpty) {
          try {
            await session.setTxNote(key: stuck.key, note: note);
          } catch (error) {
            logWarn(
              'send',
              'saving the note failed: ${describeError(englishStrings, error)}',
            );
          }
        }
        if (mounted) {
          setState(() {
            _sendFailed = true;
            _undelivered = stuck;
            _nothingStored = !left.stored;
            _storedUnknown = left.stored && stuck == null;
            _storedError = notReached || (!overTor && stuck != null) ? null : error;
          });
        }
        return;
      }
      await _directSent(
        session,
        container,
        slateId: sent.slateId,
        posted: sent.posted,
        amount: amount,
        to: to,
        reviewedFee: reviewed.fee,
        note: note,
      );
    }));
  }

  /// Delivers the waiting Tor or HTTP payment [_undelivered] again.
  Future<void> _resendDirect() async {
    final stuck = _undelivered;
    if (stuck == null || _busy) return;
    await _withMoment(() => _deliverAgain(stuck));
  }

  Future<void> _deliverAgain(TxEntry stuck) {
    final to = parseRecipient(_recipient.text);
    final http = to.kind == RecipientKind.http;
    final container = ProviderScope.containerOf(context, listen: false);
    final hold = ref.read(autoLockHoldProvider.notifier);
    final tor = ref.read(phoneTorProvider.notifier);
    return _run((session) => hold.payment(() async {
      final HttpSent sent;
      try {
        sent = await (http
            ? session.resendHttp(
                txId: stuck.id!,
                url: to.address,
                allowPlainHttp: plainHttpToOtherDevice(to.address),
              )
            : tor.whileSending(
                () => session.resendTor(txId: stuck.id!, onion: to.address),
              ));
      } on WalletError catch (error) {
        final stillWaiting = http
            ? error.kind == WalletErrorKind.transportFailed
            : _torStores(error.kind);
        if (!stillWaiting) rethrow;
        logWarn(
          'send',
          'not delivered ${http ? 'over HTTP' : 'over Tor'} again: '
              '${describeError(englishStrings, error)}',
        );
        // Still stored and waiting: the review keeps its offer.
        container.invalidate(homeProvider);
        return;
      }
      await _directSent(
        session,
        container,
        slateId: sent.slateId,
        posted: sent.posted,
        amount: txAmount(stuck).amount,
        to: to,
        reviewedFee: _estimate?.fee,
        note: '',
      );
    }));
  }

  /// The other wallet answered over Tor or HTTP and the payment is finalized: the tracker
  /// follows it from the wallet's own record of [slateId].
  Future<void> _directSent(
    WalletSession session,
    ProviderContainer container, {
    required String slateId,
    required bool posted,
    required BigInt amount,
    required Recipient to,
    required BigInt? reviewedFee,
    required String note,
  }) async {
    _unposted = !posted;
    // The payment is out: payments that cannot be read now must not look like a failed send.
    TxEntry? found;
    try {
      found = (await session.transactions(refresh: false))
          .where((t) => t.slateId == slateId)
          .firstOrNull;
    } catch (error) {
      logWarn('send', 'reading the payments after a direct send failed: ${describeError(englishStrings, error)}');
    }
    final tx = found;
    container.invalidate(homeProvider);
    if (tx == null) {
      // Sent, but not found by its id: Wallet shows it. Nothing to track from here.
      logWarn('send', 'direct send $slateId not in the wallet\'s payments');
      _sentUnlisted = true;
      return;
    }
    var noteSaved = true;
    if (note.isNotEmpty) {
      try {
        await session.setTxNote(key: tx.key, note: note);
      } catch (error) {
        logWarn(
          'send',
          'saving the note failed: ${describeError(englishStrings, error)}',
        );
        noteSaved = false;
      }
    }
    container.read(trackedSendProvider.notifier).track(tx.key);
    if (mounted) {
      _closeChecks();
      setState(() {
        _sent = _Sent(
          tx: tx,
          amount: amount,
          to: to,
          reviewedFee: reviewedFee,
          noteSaved: noteSaved,
        );
        _sendFailed = false;
        _undelivered = null;
        _stage = SendStage.sent;
      });
    }
  }

  /// Cancels the payment a failed send left behind, then the file route with the amount and
  /// the note. After Max the maximum is asked again, now that the coins are free.
  Future<void> _cancelAndFile() =>
      _cancelUndelivered(then: SendStage.fileAmount);

  /// Cancels the waiting Tor or HTTP payment, back to the amount with the recipient kept.
  Future<void> _cancelDirectSend() =>
      _cancelUndelivered(then: SendStage.amount);

  /// After a failed pairing send: the same amount and note to the contact's public Epicbox
  /// address, the one in To. A payment LEPIC holds is cancelled first; the switch goes off
  /// for this recipient, and the send asks for the PIN again. The press was for the amount and
  /// the fee on the review: when the freed coins changed one, or the new fee did not come, the
  /// review waits for a press of Send.
  Future<void> _sendPublicFallback() async {
    if (_busy || _pairingTo != null) return;
    final pressed = _estimate;
    if (_undelivered != null) {
      await _cancelUndelivered(then: SendStage.review);
      // The cancel failed, or their reply came first: its own buttons say what is next.
      if (!mounted || _undelivered != null || _stage != SendStage.review) return;
      _checks ??= ref.listenManual(sendPreflightProvider(_relay), (_, _) {});
    }
    final now = _estimate;
    final noFee = _estimateError;
    setState(() {
      _viaMailboxChoice = false;
      _sendFailed = false;
      _failedViaMailbox = false;
      _nothingStored = false;
      _error = noFee;
      _estimateError = null;
      feeSettled();
    });
    if (noFee == null && now?.amount == pressed?.amount && now?.fee == pressed?.fee) await _send();
  }

  /// Cancels the payment of the file made here (the foot of the made page): its coins are free
  /// again and the file route asks for the amount once more. A file already handed over is
  /// dead then: the other wallet's reply no longer finishes it. Asks first, as the payment's
  /// details and the desktop do.
  Future<void> _cancelFile() async {
    final slate = _slate;
    final session = ref.read(sessionProvider);
    if (slate == null || session == null || _busy) return;
    final l = context.l10n;
    final confirmed = await showPlainCancel(
      context,
      title: l.txDetailsCancelTitle,
      body: l.txDetailsCancelSendBody,
      anchor: HelpAnchor.sending,
      keepLabel: l.txDetailsCancelKeep,
      cancelLabel: l.txDetailsCancelPayment,
    );
    if (!confirmed || !mounted || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    TxEntry? made;
    try {
      made = (await session.transactions(refresh: true)).where((t) => t.key == 's:${slate.slateId}').firstOrNull;
    } catch (error) {
      if (mounted) setState(() => _error = describeError(context.l10n, error));
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (made == null) return;
    _undelivered = made;
    await _cancelUndelivered(then: SendStage.fileAmount);
    if (!mounted) return;
    if (_stage != SendStage.fileAmount) {
      // Not cancelled (the cancel failed or their reply came first): the made page stays.
      if (_undelivered != null) setState(() => _undelivered = null);
      return;
    }
    setState(() {
      _slate = null;
      _sealedText = null;
      _sealedFor = null;
      _fileHandedOver = false;
      _fileMadeAt = null;
    });
  }

  /// Cancels [_undelivered], then shows [then] with the amount and the note. After Max the
  /// maximum is asked again, now that the coins are free.
  Future<void> _cancelUndelivered({required SendStage then}) async {
    final stuck = _undelivered;
    final session = ref.read(sessionProvider);
    if (stuck == null || session == null || _busy) return;
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await cancelTellingRelay(session, stuck);
      // The linked devices free its coins at once, not at the next tick.
      unawaited(container.read(deviceServiceProvider)?.announceNow());
      container.invalidate(homeProvider);
      if (!mounted) return;
      _closeChecks();
      setState(() {
        _sendFailed = false;
        _undelivered = null;
        _stage = then;
      });
    } catch (error) {
      // Their reply may have come first: then the payment is going ahead, not held.
      container.invalidate(homeProvider);
      TxEntry? now;
      try {
        now = (await session.transactions(refresh: true))
            .where((t) => t.key == stuck.key)
            .firstOrNull;
      } catch (_) {
        // Said by the error below.
      }
      if (!mounted) return;
      final moved =
          now != null &&
          now.status != TxStatus.awaitingRecipient &&
          now.status != TxStatus.cancelled;
      if (moved) {
        container.read(trackedSendProvider.notifier).track(now.key);
        _closeChecks();
        setState(() {
          _sent = _Sent(
            tx: now!,
            amount: txAmount(now).amount,
            to: parseRecipient(_recipient.text),
            reviewedFee: _estimate?.fee,
          );
          _stage = SendStage.sent;
          _sendFailed = false;
          _undelivered = null;
        });
      } else {
        setState(() {
          _cancelFailed = true;
          _error = describeError(context.l10n, error);
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted || _stage != then) return;
    final amount = _parsedAmount;
    if (_maxUsed) {
      await _fillMax();
    } else if (amount != null) {
      // The review keeps its sums until the new ones are there.
      final review = then == SendStage.review;
      setState(() {
        if (!review) _estimate = null;
        _estimateError = null;
        _busy = review;
      });
      await _estimateFee(amount);
      if (review && mounted) setState(() => _busy = false);
    }
  }

  // File route.

  /// Makes the payment file or code. A second tap while the PIN is asked asks no second one,
  /// and a payment link that comes meanwhile is dropped, as in [_send].
  Future<void> _createFile() async {
    // A tap can land on the old button after the file is made.
    if (_asking || _stage != SendStage.fileAmount) return;
    final busy = ref.read(linkBusyProvider.notifier);
    _asking = true;
    busy.set(true);
    try {
      await _createFileAsked();
    } finally {
      _asking = false;
      busy.set(false);
    }
  }

  Future<void> _createFileAsked() async {
    final amount = _parsedAmount;
    final message = _noteText;
    if (amount == null) return;
    // Asked again on the tap: nothing is built for an amount that does not fit, or before its
    // estimate has come.
    if (!_fileReady) {
      setState(() {});
      return;
    }
    if (!await _unsealedStands(message) || !mounted) return;
    final l = context.l10n;
    final options = _approve(amount, _feeShown!.fee);
    final amountText = epicText(l, amount);
    final reason = switch ((_viaQr, usesPassphrase(ref))) {
      (true, true) => l.sendQrPassphraseReason(amountText),
      (true, false) => l.sendQrPinReason(amountText),
      (false, true) => l.sendFilePassphraseReason(amountText),
      (false, false) => l.sendFilePinReason(amountText),
    };
    if (!await _pinGate(reason)) return;
    if (!mounted) return;
    // The amount, the balance or the estimate may have moved while the PIN was asked.
    final estimate = _feeShown;
    final kept = _keptFits;
    if (_parsedAmount != amount || !_fileReady || estimate == null || (_unsealed != null && kept == null)) {
      setState(() {});
      return;
    }
    final container = ProviderScope.containerOf(context, listen: false);
    // Until the file is sealed or its payment cancelled, no lock comes between.
    final hold = ref.read(autoLockHoldProvider.notifier);
    final spendable = ref.read(homeProvider).value?.summary.spendable;
    final choice = _coinChoice;
    await _run((session) => hold.payment(() async {
      final slate = kept?.slate ?? await session.createSendSlate(
        amount: amount,
        minimumConfirmations: ref.read(countedConfirmationsProvider),
        message: message.isEmpty ? null : message,
        options: options,
      );
      // The sender keeps the message as the private note too. The file is made, so a note
      // that fails to save only goes to the log.
      if (message.isNotEmpty) {
        try {
          await session.setTxNote(key: 's:${slate.slateId}', note: message);
        } catch (error) {
          logWarn(
            'send',
            'saving the note failed: ${describeError(englishStrings, error)}',
          );
        }
      }
      // Sealed for the paired contact (RFC 9.2): only its wallet opens the file.
      final sealFor = _filePlain ? null : _fileSealTarget(watch: false);
      final String? sealed;
      try {
        sealed = sealFor == null ? null : await session.pairing.sealSlate(id: sealFor.id, slateJson: slate.json);
      } catch (_) {
        // No file, so no one can answer it: the payment is cancelled and its coins freed.
        container.invalidate(homeProvider);
        try {
          final made = (await session.transactions(refresh: false)).firstWhere((t) => t.key == 's:${slate.slateId}');
          await cancelTellingRelay(session, made);
        } catch (error) {
          logWarn('send', 'a file that was not sealed is not cancelled: ${describeError(englishStrings, error)}');
          if (mounted) {
            setState(() {
              _error = context.l10n.deskErrFileNotSaved;
              _unsealed =
                  kept ?? (slate: slate, estimate: estimate, spendable: spendable, message: message, choice: choice);
            });
          }
          return;
        }
        _unsealed = null;
        container.invalidate(homeProvider);
        rethrow;
      }
      _unsealed = null;
      container.invalidate(homeProvider);
      if (mounted) {
        setState(() {
          _slate = slate;
          _sealedText = sealed;
          _sealedFor = sealed == null ? null : sealFor;
          _stage = SendStage.fileMade;
        });
        // The QR way goes on to the code at once; the step under it waits for the reply.
        if (_viaQr) Future.microtask(() => _showQr(slate));
      }
    }));
  }

  Future<void> _openReply() async {
    final slate = _slate;
    if (slate == null) return;
    final posted = await openSlateFile(
      context,
      ref,
      expectedSlateId: slate.slateId,
    );
    if (posted && mounted) setState(() => _stage = SendStage.fileSent);
  }

  Future<void> _finalizePasted() async {
    final json = _response.text.trim();
    if (json.isEmpty) {
      setState(() => _error = context.l10n.sendPasteResponseMissing);
      return;
    }
    if (await _finalizeText(json)) await _fileMoment();
  }

  /// Shows the payment as an animated QR code. Scanning the reply from there finishes and posts
  /// the payment ([_finalizeText]); what comes back says how it went.
  Future<void> _showQr(Slate slate) async {
    final result = await showPaymentQr(
      context,
      json: slate.json,
      amount: _parsedAmount ?? BigInt.zero,
      slateId: slate.slateId,
      scanEnabled: _postBlock == NetBlock.none,
      finish: (json) => _finalizeText(json, scanned: true),
    );
    if (!mounted) return;
    if (result is QrShowOpenFile) return _openReply();
    // Posted from the code's own screen, which closed on it.
    await _fileMoment();
  }

  /// Reads the reply with the camera, from the step under the code.
  Future<void> _scanReply() async {
    final result = await scanQrSlate(
      context,
      QrScanKind.reply,
      finish: (json) => _finalizeText(json, scanned: true),
    );
    if (!mounted) return;
    if (result is QrScanOpenFile) return _openReply();
    await _fileMoment();
  }

  /// Finishes the send with the reply [json]: pasted, or read from a QR code ([scanned]). True
  /// once it is posted; the reason it is not shows under the step.
  Future<bool> _finalizeText(String json, {bool scanned = false}) async {
    final slate = _slate;
    final container = ProviderScope.containerOf(context, listen: false);
    final hold = ref.read(autoLockHoldProvider.notifier);
    final service = ref.read(walletServiceProvider);
    var posted = false;
    await _run((session) async {
      // Only the answer to this file, as opening a reply file checks.
      final SlateInfo info;
      try {
        info = await service.inspectSlate(json: json);
      } on WalletError {
        if (mounted) {
          setState(() => _error = context.l10n.slateNotTransactionFile);
        }
        return;
      }
      if (slate != null && info.slateId != slate.slateId) {
        if (mounted) {
          setState(
            () => _error = scanned
                ? context.l10n.slateWrongPaymentQr
                : context.l10n.slateWrongPayment,
          );
        }
        return;
      }
      final tx = await hold.payment(
        () => session.finalizeAndPost(slateJson: json),
      );
      container.invalidate(homeProvider);
      posted = true;
      if (mounted) {
        setState(() {
          _filePosted = tx;
          _stage = SendStage.fileSent;
        });
      }
    });
    return posted;
  }

  /// Whether the sent page may leave by itself, and whether its payment is posted: read in a
  /// build, handed to [_move] after it.
  bool _moveEnabled = false;
  bool _movePosted = false;
  bool _moveQueued = false;

  /// The wallet's row of the payment the tracker follows; what the send returned until the
  /// list has it.
  TxEntry _liveRow(_Sent sent) =>
      ref.watch(homeProvider).value?.transactions.where((tx) => tx.key == sent.tx.key).firstOrNull ?? sent.tx;

  /// The posted file or QR payment: the wallet's row from [txs] (the list), which follows it, or
  /// the row as the reply was posted while the list still waits for that reply.
  TxEntry? _fileRow(List<TxEntry>? txs) =>
      txs?.where((tx) => tx.key == 's:${_slate?.slateId}' && tx.status != TxStatus.awaitingRecipient).firstOrNull ?? _filePosted;

  /// Whether the finished [tx] is with the network, as far as its row says.
  static bool _onItsWay(TxEntry tx) => tx.onNetwork && !tx.recovering;

  /// Tells [_move] what this build shows, once the build is done. The page leaves only when its
  /// payment is posted and the page has nothing the user should read.
  void _syncMove(BuildContext context) {
    final touring = ref.watch(phoneTourProvider.select((s) => s.open));
    _moveEnabled = widget.onPayment != null && !_moment && !touring && !MediaQuery.accessibleNavigationOf(context);
    _movePosted = switch (_stage) {
      SendStage.sent when _sent != null => () {
        final sent = _sent!;
        final live = _liveRow(sent);
        final track = sendTrackerAt(live, tipHeight(ref), target: confirmationsTargetOf(ref));
        return (track == SendTrack.confirming || track == SendTrack.completed) &&
            _onItsWay(live) &&
            sent.changedFee == null &&
            sent.noteSaved;
      }(),
      SendStage.fileSent => switch (_fileRow(ref.watch(homeProvider).value?.transactions)) {
        final posted? => _onItsWay(posted),
        null => false,
      },
      _ => false,
    };
    if (_moveQueued) return;
    _moveQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _moveQueued = false;
      if (!mounted) return;
      _move.enabled = _moveEnabled;
      _move.posted = _movePosted;
    });
  }

  /// The key of the payment the sent page is about, for Activity.
  String? get _paymentKey => switch (_stage) {
    SendStage.sent => _sent?.tx.key,
    SendStage.fileSent => _fileRow(ref.read(homeProvider).value?.transactions)?.key,
    _ => null,
  };

  /// The count ran out: on to the payment under Activity, as Done goes on to Wallet.
  void _leaveToPayment() {
    if (!mounted || widget.onPayment == null) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    final key = _paymentKey;
    if (key != null) _done(payment: key);
  }

  /// On to the payment an earlier press made, under Activity; to the list when it is not in it.
  void _toMadePayment() {
    final txId = _storedError?.txId;
    final made = txId == null ? null : ref.read(homeProvider).value?.transactions.where((t) => t.id == txId).firstOrNull;
    if (made == null) ref.read(shellTabProvider.notifier).go(ShellTab.activity);
    _done(payment: made?.key);
  }

  /// The payment is done: the form is cleared and the shell goes on, to Wallet or, with
  /// [payment] (its [TxEntry.key]), to that payment under Activity.
  void _done({String? payment}) {
    ref.read(trackedSendProvider.notifier).track(null);
    final later = _laterRecipient;
    final laterOrigin = _laterOrigin;
    final laterRequest = _laterRequest;
    final laterPairing = _laterPairing;
    // The shell clears the handoff for a fresh form; one that came meanwhile goes to it.
    final handoff = ref.read(sendRecipientProvider.notifier);
    if (payment != null && widget.onPayment != null) {
      widget.onPayment!(payment);
    } else {
      widget.onDone();
    }
    if (laterPairing != null) {
      _laterPairing = null;
      handoff.handPairing(laterPairing);
    } else if (laterRequest != null) {
      _laterRequest = null;
      _laterRecipient = null;
      handoff.handRequest(laterRequest.request, laterRequest.origin);
    } else if (later != null) {
      _laterRecipient = null;
      _laterOrigin = null;
      handoff.hand(later, origin: laterOrigin);
    }
  }

  // Build.

  /// What the Advanced network mode allows now, read in [build]: Epicbox and Direct sends
  /// wait while it is not [NetBlock.none]; the File route never does.
  NetBlock _block = NetBlock.none;

  /// What it allows the File method: Offline stops making a file too (it asks the node),
  /// unless the node is local.
  /// What the network mode allows finishing and posting a file or QR Payment, which reach
  /// only the node: Tor only waits for tor; Offline lets them use the node in use. Making a
  /// file waits for nothing (LEPIC asks the node for its tip, which Offline allows too).
  NetBlock _postBlock = NetBlock.none;

  /// Offline on a node that is not local: the file steps carry [OfflineNodeNote].
  bool _offlineNode = false;

  /// The user's choice on the pairing switch under an address in To: send through the paired
  /// contact's pairing instead of its public Epicbox address (RFC 9.1). Null follows the
  /// rule's default ([mailboxDefaultFor]); a tap holds until the recipient changes.
  bool? _viaMailboxChoice;

  /// The failed send went through the pairing to a contact whose address is in To: the
  /// review offers the same payment to the public Epicbox address.
  bool _failedViaMailbox = false;

  /// The pairing the address in To is paid through now: the contact's, when the rule offers
  /// it for the Epicbox method and the switch is on. Null for the public Epicbox address.
  PairingRecord? _addressMailbox({bool watch = true}) {
    if (_pairingTo != null || _method != TransferMethod.epicbox) return null;
    final address = _read.isAddress ? _read.address : _recipient.text.trim();
    final pairing = sendPairingFor(ref, address, watch: watch);
    if (pairing == null) return null;
    final contacts = (watch ? ref.watch(contactsProvider) : ref.read(contactsProvider)).value ?? const <Contact>[];
    final contact = contactFor(contacts, address);
    if (contact == null) return null;
    final d = mailboxDefaultFor(ref, contact, pairing, watch: watch);
    return d.offered && (_viaMailboxChoice ?? d.on) ? pairing : null;
  }

  /// A paired contact with no address, paid through its mailbox (DESIGN 1.2): the pairing's
  /// id. Its card takes the To field's place; the To text stays empty.
  String? _pairingTo;

  /// A pairing handed over while a payment is held, for the next form.
  String? _laterPairing;

  /// [_pairingTo]'s record, watched in a build; null without one, or once it is removed.
  PairingRecord? _toPairing({bool watch = true}) {
    final id = _pairingTo;
    if (id == null) return null;
    return watch ? ref.watch(pairingByIdProvider(id)) : ref.read(pairingByIdProvider(id));
  }

  /// The pairing whose mailbox this payment goes through: the recipient's own, or the one of the
  /// contact the address belongs to. Null for a payment to an address.
  PairingRecord? _payMailbox({bool watch = true}) => _pairingTo != null ? _toPairing(watch: watch) : _addressMailbox(watch: watch);

  /// The name of the pairing [id]: its contact's, else the one it chose.
  String _pairingNameOf(String id, {bool watch = true}) =>
      watch ? ref.watch(pairingNameProvider(id)) : ref.read(pairingNameProvider(id));

  /// The file route seals for the paired contact the recipient belongs to unless
  /// the user chose plain ("Seal this file?", or Send plain from the 90-day hint).
  bool _filePlain = false;

  /// The file made, sealed for [_sealedFor].
  String? _sealedText;
  PairingRecord? _sealedFor;

  /// The paired contact a file to the recipient is sealed for, or null: the QR way, a
  /// recipient not paired, or Seal payments off.
  PairingRecord? _fileSealTarget({bool watch = true}) {
    if (_viaQr) return null;
    final r = _pairingTo != null ? _toPairing(watch: watch) : sendPairingFor(ref, _read.isAddress ? _read.address : _recipient.text.trim(), watch: watch);
    return fileSealTarget(r);
  }

  /// The payment method the form sends by now: Epicbox, or for a Link send the Link method
  /// the address picks (Link · HTTP or Link · Tor); null while a Link send has no address yet,
  /// and for the file routes (their gate is [_postBlock]).
  MethodKind? get _sendMethod {
    if (_pairingTo != null) return MethodKind.epicbox;
    final read = _read;
    // No address yet: nothing to hold. An http(s) address sends with no switch on the phone:
    // only the network mode holds it.
    if (!read.isAddress || read.isUrl) return null;
    // No Tor in this build: an onion has no method to turn on, its own error says so.
    if (read.kind == RecipientInputKind.onion && !torBuilt) return null;
    return sendMethodKind(read);
  }

  /// Settings › Transactions, watched: the build follows a switch (the defaults until it loads).
  /// Link · HTTP counts as on: the phone sends to an http(s) address with no switch.
  PaymentPrefs get _watchedPayments =>
      (ref.watch(appSettingsProvider.select((s) => s.value?.payments)) ??
              (ref.watch(phonePaymentsProvider) ? PaymentPrefs.phoneDefaults : PaymentPrefs.defaults))
          .copyWith(linkHttp: true);

  /// One tap on the off-note's button: [m]'s switch on, as Settings › Transactions would.
  Future<void> _turnOn(MethodKind m) async {
    final notifier = ref.read(appSettingsProvider.notifier);
    await notifier.setPayments(_payments.withMethod(m, true));
  }

  /// The method the form sends by is off in Settings › Transactions: its reason, then, when
  /// the recipient is a saved contact whose one address is of that kind, that the contact
  /// can be paid only that way. Null for any other [note].
  String? _methodOffLine(NetBlock note) {
    final m = _sendMethod;
    final lm = context.l10n;
    // The mode itself holds an Epicbox or Link send: name it and say what still works.
    if (note == NetBlock.killSwitch) return lm.netBlockSendKillSwitch;
    if (note == NetBlock.nodeOnly) return m?.family == MethodFamily.link ? lm.netBlockLinkNodeOnly : lm.netBlockEpicboxNodeOnly;
    if (m == null || (note != NetBlock.epicboxOff && note != NetBlock.methodOff)) return null;
    final l = context.l10n;
    final reason = methodOffReason(l, m);
    final contact = contactFor(
      ref.watch(contactsProvider).value ?? const <Contact>[],
      parseRecipient(_recipient.text).address,
    );
    // A contact with another address is not "only" this way: pick it again for the address
    // whose method is on. One of another kind is not either: the address in To decides.
    if (contact == null || contact.methodKinds.length != 1 || MethodKind.ofRecipient(contact.methodKinds.single) != m) return reason;
    final name = contact.name;
    final only = m == MethodKind.epicbox
        ? l.sendContactOnlyEpicbox(name)
        : l.sendContactOnlyMethod(name, MethodIcons.fullName(l, m));
    return '$reason $only';
  }

  @override
  Widget build(BuildContext context) {
    _bar = null;
    // A method off in Settings › Transactions holds the send too: Epicbox, or the Link method
    // the address picks (a pasted onion with Link · Tor off says so, never a silent refusal).
    // A pairing recipient's payment waits in the outbox while Epicbox is off ("Queue
    // payment"); Offline and Tor still hold it.
    _block = watchNetBlock(context, ref, method: _pairingTo != null ? null : _sendMethod);
    // The pairing went (removed elsewhere): back to the To field.
    if (_pairingTo != null && _toPairing() == null && ref.watch(pairingsProvider).hasValue && !_holdsPayment) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pairingTo != null && _toPairing(watch: false) == null) _clearRecipient();
      });
    }
    // A file or QR Payment is made, finalized and posted through the node in use, which
    // Offline allows on any node (the note under the button says so).
    _postBlock = watchPaymentBlock(context, ref);
    _offlineNode = watchOfflineUsesNode(context, ref);
    listenFeeRetry();
    // An estimate made against the old balance is stale: coins that confirmed may cover it
    // now, or a send elsewhere may have spent them.
    ref.listen(homeProvider.select((home) => home.value?.summary.spendable), (
      before,
      now,
    ) {
      final amount = _parsedAmount;
      // The coins that went are those of the payment kept for this very file.
      if (before == now || amount == null || _keptFits != null) return;
      if (_stage != SendStage.amount && _stage != SendStage.fileAmount) {
        return;
      }
      setState(() {
        _estimate = null;
        _estimateError = null;
      });
      // After Max the amount is the old balance's maximum; ask for the new one. An amount
      // above the new balance needs no estimate: the gate says so.
      if (_maxUsed) {
        _fillMax();
      } else if (!_gate.notEnough) {
        _estimateFee(amount);
      }
    });
    // A recipient handed over while the tab is kept alive fills the form in place.
    ref.listen(sendRecipientProvider, (_, handoff) {
      if (handoff == null || handoff.id == _handoff) return;
      _handoff = handoff.id;
      final request = handoff.request;
      if (handoff.pairingId case final id?) {
        _setPairing(id);
      } else if (request != null) {
        _applyRequest(request, handoff.origin ?? CodeOrigin.qr);
      } else {
        // A saved contact's address (Send from the contact, Send again): its chip, so Change
        // offers the contact's other addresses.
        final saved = handoff.origin == null
            ? contactFor(ref.read(contactsProvider).value ?? const <Contact>[], handoff.text)
            : null;
        _setRecipient(handoff.text, origin: handoff.origin, contact: saved);
        // As picking the contact's face does: on to the amount.
        if (saved != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _contact == saved) _toAmount();
          });
        }
      }
    });

    // The shell leaves this Send open while a payment is sent or being sent.
    sendHoldsPayment(this, _holdsPayment);
    // Keeps the listener running while Send shows, as home does, so the review's check sees
    // its state at once.
    ref.watch(listenerProvider.select((s) => s.connected));
    final summary = ref.watch(homeProvider).value?.summary;
    _syncMove(context);
    final starting =
        _stage == SendStage.recipient ||
        _stage == SendStage.amount ||
        _stage == SendStage.fileAmount;
    // Nothing to send and nothing on its way: say so instead of a form that fails late.
    if (starting &&
        summary != null &&
        summary.spendable == BigInt.zero &&
        _pending(summary) == BigInt.zero) {
      // The same bar as the other steps: the close is the way out (the tab has no other).
      _header(context, context.l10n.homeSendButton, onClose: _done);
      return _page(_emptyState(context));
    }

    final (children, bottom) = switch (_stage) {
      SendStage.recipient => (_recipientStep(context), _recipientAction()),
      SendStage.amount => (_amountStep(context), _amountAction()),
      SendStage.review => (_reviewStep(context), _reviewAction(context)),
      SendStage.sent => (_trackerStep(context, _sent!), _sentAction(_sent!)),
      SendStage.fileAmount => (_fileAmountStep(context), _fileAmountAction()),
      SendStage.fileMade => (
        _fileMadeStep(context, _slate!),
        _openReplyAction(),
      ),
      SendStage.fileSent => (_fileSentStep(context), _fileSentAction(_fileRow(ref.watch(homeProvider).value?.transactions))),
    };
    // The reason sits above the button that waits for the network (not after a send). A hold
    // the recipient step shows under the field is not said twice.
    final note = switch (_stage) {
      SendStage.recipient when _holdShown && _block.byMode => NetBlock.none,
      SendStage.recipient || SendStage.amount => _block,
      SendStage.review when !_sendFailed => _block,
      // Making a file needs no connection of its own (Tor only without tor makes it too).
      SendStage.fileMade => _postBlock,
      SendStage.fileAmount when _postBlock == NetBlock.killSwitch => _postBlock,
      _ => NetBlock.none,
    };
    // Offline on a local node without peers: what is posted waits in its pool.
    final noPeers =
        note == NetBlock.none &&
        (_stage == SendStage.review || _stage == SendStage.fileMade) &&
        ref.watch(offlineNodePeersProvider).value == 0;
    // Offline on a node that is not local: the file steps say the node is used.
    final offlineNode = _offlineNode && note == NetBlock.none && (_stage == SendStage.fileAmount || _stage == SendStage.fileMade);
    final bottomWithNotes = note != NetBlock.none || noPeers || offlineNode
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (noPeers)
                NetBlockNote(NetBlock.none, key: offlineNoPeersKey, line: context.l10n.deskNetOfflineNoPeers)
              else if (offlineNode)
                const OfflineNodeNote()
              else ...[
                NetBlockNote(
                  note,
                  line: note == _postBlock && note == NetBlock.killSwitch && _stage != SendStage.recipient && _stage != SendStage.amount && _stage != SendStage.review
                      ? context.l10n.coldNeedsOnlineCheck
                      : _methodOffLine(note),
                ),
                // A Link method off: one tap turns it on here (Epicbox keeps its own way).
                if (_sendMethod case final m? when note == NetBlock.methodOff && m.family == MethodFamily.link) ...[
                  KitButton(
                    key: sendTurnOnMethodKey,
                    kind: KitButtonKind.quiet,
                    label: context.l10n.sendTurnOnMethod(MethodIcons.fullName(context.l10n, m)),
                    onPressed: () => _turnOn(m),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
              ?bottom,
            ],
          )
        : bottom;
    final problem = _error != null
        ? ErrorText(_error!)
        // The reviewed payment no longer fits: Send is off, and this says why.
        : _stage == SendStage.review && !_sendFailed && _gate.notEnough
        ? ErrorText(context.l10n.errorNotEnoughFunds)
        : null;
    if (_stage == SendStage.review) {
      return _reviewPage(context, [...children, ?problem], bottomWithNotes!);
    }
    // The Who step has no button until an address is in: its list is the way on (Send-1).
    final foot = _stage == SendStage.recipient && !_hasRecipient && _pairingTo == null && note == NetBlock.none ? null : bottomWithNotes;
    // Keyed by step: each step opens at its top, not at the last step's scroll offset (the
    // posted file payment showed its steps scrolled out of view).
    // Over a keypad a passing card has its place above the keys: the keys never move.
    final keys = _stage == SendStage.amount || _stage == SendStage.fileAmount;
    // A hand on a sent page keeps it; the steps before tell the move nothing.
    final page = SentMoveScope(
      move: _move,
      active: _stage == SendStage.sent || _stage == SendStage.fileSent,
      child: _page(_FlowBody(key: ValueKey(_stage), bottom: foot, lane: keys, children: [...children, ?problem])),
    );
    if (_stage != SendStage.sent) return page;
    return SendWaves(wave: _sentWave, mark: _sentMark, active: !_moment, child: page);
  }

  /// The review (HANDOFF 9, Send-3): a sheet over the amount page, which shows dimmed under it.
  /// A tap on the dim, or the Android back, returns to the amount unless the payment is made or
  /// being sent. [body] is the sheet's content, [actions] its buttons.
  Widget _reviewPage(BuildContext context, List<Widget> body, Widget actions) {
    final l = context.l10n;
    final t = context.tokens;
    final unit = _fiatEntry ? ref.watch(displayCurrencyProvider).code.toUpperCase() : epicUnit;
    _header(context, l.sendTo(_toName(l)), avatar: _toAvatar(small: true));
    final canLeave = !_sendFailed && !_busy;
    final height = MediaQuery.sizeOf(context).height;
    return Stack(
      children: [
        // What the sheet covers: the amount's header and figure, inert.
        ExcludeSemantics(
          child: IgnorePointer(
            child: _page(
              _FlowBody(
                children: [
                  // Send-3's `.big` stands 58 under the bar.
                  const SizedBox(height: 44),
                  KitAmountDisplay(amount: _amount.text, unit: unit),
                ],
              ),
            ),
          ),
        ),
        // The dim is a touch target only; the system back is the way out for a screen reader.
        Positioned.fill(
          child: Offstage(
            offstage: _pinShowing,
            child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: canLeave ? _backToAmount : null,
              child: ColoredBox(color: t.scrim),
            ),
          ),
          ),
        ),
        Offstage(
          offstage: _pinShowing,
          child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 600, maxHeight: height * 0.94),
            child: Material(
              color: t.sheet,
              clipBehavior: Clip.antiAlias,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Kit.rSheetTop))),
              child: KitSheet(
                title: l.phoneSendReviewTitle,
                titleGap: 0,
                primary: actions,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: body),
              ),
            ),
          ),
          ),
        ),
      ],
    );
  }

  /// [body] under the step's top bar. The bar sits at the page's top edge: the shell draws no
  /// second header over it.
  Widget _page(Widget body) => Column(
    children: [
      SafeArea(bottom: false, child: _bar ?? const SizedBox.shrink()),
      // The host leaves Send's insets to it: the review's sheet runs to the screen's edge, and
      // each body keeps the bottom inset clear itself.
      Expanded(child: MediaQuery.removePadding(context: context, removeTop: true, child: body)),
    ],
  );

  Widget _emptyState(BuildContext context) {
    final request = _activeRequest;
    return SafeArea(child: CenteredScroll(
      child: CenteredBody(
        children: [
          // A code or link that came in still shows it did; the form takes it once coins arrive.
          if (request != null && request.problems.isNotEmpty)
            RequestBanner(
              open: _requestBanner,
              origin: _origin ?? CodeOrigin.qr,
              problems: request.problems,
              onDismiss: () => setState(() => _requestBanner = false),
            ),
          PhoneTourTarget(
            id: 'tour-send-empty',
            child: EmptyState(
            icon: const Icon(KitIcons.send),
            message: context.l10n.sendNoCoins,
            // Never a dead end: the next step is the Receive tab.
            action: TextButton(
              onPressed: () => ref
                  .read(shellFlowProvider.notifier)
                  .open(ShellFlow.receive),
              child: Text(context.l10n.homeReceiveButton),
            ),
          ),
          ),
        ],
      ),
    ));
  }

  /// The page's top bar, set by the step being built ([_header]) and drawn by [build] above the
  /// step, outside the scrolling body.
  Widget? _bar;

  /// Sets the top bar of the step: [onBack] a back arrow, else [onClose] a ×, else no button.
  /// [onHelp] is the "?"; by default the payment's "How it works".
  Widget _header(
    BuildContext context,
    String title, {
    VoidCallback? onBack,
    VoidCallback? onClose,
    VoidCallback? onHelp,
    bool help = true,
    Widget? avatar,
    Widget? strip,
  }) {
    final busy = _busy || _estimating;
    final leading = onBack ?? onClose;
    final bar = KitFlowHeader(
      title: title,
      avatar: avatar,
      showLeading: leading != null,
      back: onBack != null,
      onLeading: leading == null || busy ? null : leading,
      leadingId: onBack != null ? TrustIds.sendBack : TrustIds.sendClose,
      onHelp: !help ? null : (onHelp ?? _showHowItWorks),
      helpId: TrustIds.sendHelp,
      // Under the strip where there is one.
      lane: strip == null,
    );
    // A step strip sits under the bar, on the page's own gutter (not the body's); a passing
    // card shows under the strip.
    _bar = strip == null
        ? bar
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [bar, strip, const NoticeLane.header(lead: KitFlowHeader.laneLead, gap: KitFlowHeader.laneGap)],
          );
    return const SizedBox.shrink();
  }

  /// The "?" of Send: the frame's help sheet for the payment way; the file, QR and direct ways
  /// keep the animated hand-over of their own.
  void _showHowItWorks() {
    if (_howFlow != HandshakeFlow.payment) {
      showHandshakeSheet(context, flow: _howFlow);
      return;
    }
    showSendHelpSheet(
      context,
      onNeverFinishes: () => _ifNotSheet(context),
      onMore: () => openHelp(context, HelpId.send),
    );
  }

  /// The "How it works" tab of the way this payment goes: its own method's, never Epicbox's
  /// by default.
  HandshakeFlow get _howFlow => switch (_stage) {
    SendStage.fileAmount ||
    SendStage.fileMade ||
    SendStage.fileSent => _viaQr ? HandshakeFlow.qr : HandshakeFlow.file,
    SendStage.sent =>
      _sent == null || _sent!.to.kind == RecipientKind.epicbox
          ? HandshakeFlow.payment
          : HandshakeFlow.direct,
    _ =>
      _method == TransferMethod.direct
          ? HandshakeFlow.direct
          : HandshakeFlow.payment,
  };

  String? _contactName(String address) {
    final contacts = ref.watch(contactsProvider).value ?? const <Contact>[];
    return contactNameFor(contacts, address);
  }

  /// What the network mode holds the To field's address with, watched; none for a pairing,
  /// whose mailbox the bottom note speaks for.
  SendHold? get _hold => _pairingTo == null ? _holdOf(_read) : null;

  /// A hold shows under the field: the bottom note does not say it again.
  bool get _holdShown => _stage == SendStage.recipient && _hold != null;

  /// Saved contacts whose name holds [text], for "Address or contact": at most three.
  List<Contact> _nameMatches(String text, {bool watch = true}) {
    final query = text.trim().toLowerCase();
    if (query.length < 2 || _readOf(query).isAddress) return const [];
    final contacts = (watch ? ref.watch(contactsProvider) : ref.read(contactsProvider)).value ?? const <Contact>[];
    return contacts.where((c) => c.name.toLowerCase().contains(query)).take(3).toList();
  }

  // The reach check.

  /// The Link address the reach check asks about now: complete in To (pasted, left, or a
  /// contact's), not held, in a mode that lets it ask. Null otherwise.
  RecipientInput? _reachTarget(RecipientInput read, SendHold? hold, {bool force = false}) {
    if (!read.isLink || hold != null) return null;
    if (!force && !_touched && _contact == null) return null;
    if (!reachCheckApplies(read, mode: AdvancedOptions.of(context).networkMode)) return null;
    if (_recipientProblem(read.address) != null) return null;
    return read;
  }

  /// Asks [to] once, in the background; "Checking…" only after [_reachSlowAfter].
  void _askReach(RecipientInput to) {
    final key = to.address;
    if (_reach.containsKey(key) || _reachAsking.contains(key)) return;
    _reachAsking.add(key);
    final mode = AdvancedOptions.of(context).networkMode;
    Timer(_reachSlowAfter, () {
      if (mounted && _reachAsking.contains(key)) setState(() => _reachSlow.add(key));
    });
    _reachRuns[key] = checkWalletAnswers(to, mode: mode).then((result) async {
      // No wallet answers as typed: the listener's port, or plain http://, is asked once ([reachFallback]).
      final plain = reachFallbackApplies(result, to) ? await reachFallback(to, mode: mode, listenPort: appConfig.httpListenPort) : null;
      if (!mounted) return;
      setState(() {
        _reachAsking.remove(key);
        _reachSlow.remove(key);
        _reach[key] = result;
        if (plain != null) {
          _reach[plain.address] = ReachResult.answers;
          // To shows the address that answered, while it still holds the one asked.
          if (_read.address == key) {
            _recipient.text = plain.address;
            _lastTo = plain.address;
          }
        }
      });
    }).whenComplete(() {
      _reachRuns.remove(key);
    });
  }

  /// Whether Review may open: the Link address in To is asked (once, as the field does) and
  /// waited for, and a wallet answers there. A failed or pending check ends on To, whose
  /// notice says it. Nothing to wait for when the check does not apply.
  Future<bool> _reachSettled() async {
    for (var i = 0; i < 3; i++) {
      final read = _read;
      final to = _reachTarget(read, _hold, force: true);
      if (to == null) return true;
      _askReach(to);
      await _reachRuns[to.address];
      if (!mounted) return false;
      // To changed while it was asked (typed again, or the address that answered): ask that one.
      if (_read.address != to.address) continue;
      return _reach[to.address] == ReachResult.answers;
    }
    return false;
  }

  /// Try again on the reach notice: the one way to ask an address again.
  void _retryReach(RecipientInput to) {
    if (_reachAsking.contains(to.address)) return;
    setState(() => _reach.remove(to.address));
    _askReach(to);
  }

  /// The one action of a hold's notice: Normal mode, or the Tor switch off; a toast after.
  Future<void> _fixHold(SendHold hold) async {
    final l = context.l10n;
    final notices = ref.read(noticeProvider.notifier);
    switch (hold.fix) {
      case SendHoldFix.normalMode:
        if (await chooseNetworkMode(context, ref, NetworkMode.standard)) {
          notices.show(l.sendHeldModeNormal, level: NoticeLevel.success);
        }
      case SendHoldFix.torOff:
        await ref.read(phoneTorProvider.notifier).setReceiving(false);
        notices.show(l.sendHeldTorIsOff, level: NoticeLevel.success);
    }
  }

  // The recipient step.

  List<Widget> _recipientStep(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final t = context.tokens;
    final scan = offersQrScan(ref);
    final text = _recipient.text.trim();
    final read = _read;
    final contact = _contact;
    // Kept alive while the step shows: the own-address check reads it.
    ref.watch(addressProvider);
    final pairing = _toPairing();
    final stepTitle = l.homeSendButton;
    if (pairing != null) {
      final name = _pairingNameOf(pairing.id);
      return [
        _header(context, stepTitle, onClose: _done),
        Semantics(
          label: l.sendToLabel,
          container: true,
          child: PairingRecipientCard(pairing: pairing, name: name, onClear: _clearRecipient),
        ),
        const SizedBox(height: 8),
        SendPairingMailbox(
          pairing: pairing,
          name: name,
          onCheck: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(builder: (_) => CheckWordsScreen(pairingId: pairing.id, recheck: true)),
          ),
        ),
      ];
    }
    final hold = _hold;
    final valid = read.isAddress && _recipientProblem(_recipient.text) == null;
    final transactions = ref.watch(homeProvider).value?.transactions ?? const <TxEntry>[];
    final recent = recentRecipients(transactions);
    final contacts = ref.watch(contactsProvider).value ?? const <Contact>[];
    final matches = contact == null && read.kind == RecipientInputKind.text ? _nameMatches(text) : const <Contact>[];
    final target = _reachTarget(read, hold);
    if (target != null) _askReach(target);
    final reach = target == null ? null : _reach[target.address];
    final reachLines = reach == null ? null : sendReachLines(l, target!, reach);
    final epicboxState = ref.watch(walletStatusProvider.select((s) => s.epicbox));
    final epicboxBlocked = epicboxState == EpicboxState.blocked;
    final epicboxDown = hold == null &&
        read.kind == RecipientInputKind.epicbox &&
        (epicboxState == null || epicboxState == EpicboxState.offline || epicboxBlocked);
    // An http(s) address names its method from the scheme on, while the host is still typed.
    final routeShown = read.isAddress || read.typing != null;
    final saveable = valid && contact == null && _contactName(read.address) == null;
    // A complete address, pasted, scanned or left: shown whole in its box (Send-5).
    final settled = valid && _touched && contact == null;
    // The settled address shows its first and last six in gold and its server faint (`.addr em`, `i`).
    _recipient
      ..mark = settled ? TextStyle(color: t.accentText) : null
      ..quiet = settled ? TextStyle(color: t.faint) : null;
    final empty = text.isEmpty && contact == null;
    final ownServer = ownEpicboxServer(ref);
    const indent = EdgeInsetsDirectional.only(start: 42);
    return [
      _header(context, stepTitle, onClose: _done),
      if (contact != null)
        _contactChip(context, contact)
      else if (settled)
        KitAddressBox(
          onClear: _clearRecipient,
          clearId: TrustIds.sendClear,
          clearKey: sendRecipientClearKey,
          child: TrustId(
            TrustIds.sendTo,
            child: TextField(
              key: sendRecipientFieldKey,
              controller: _recipient,
              focusNode: _recipientFocus,
              autocorrect: false,
              enableSuggestions: false,
              // Grows to show the whole address, so its start can be checked.
              minLines: 1,
              maxLines: null,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.next,
              onEditingComplete: _toAmount,
              style: KitType.address.copyWith(color: t.text),
              cursorColor: t.accent,
              onChanged: _recipientChanged,
              decoration: const InputDecoration(
                isCollapsed: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        )
      else
        PhoneTourTarget(
          id: 'tour-send-recipient',
          child: KitAddressField(
            controller: _recipient,
            focusNode: _recipientFocus,
            hint: l.phoneSendSearchHint,
            fieldKey: sendRecipientFieldKey,
            semanticsId: TrustIds.sendTo,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.next,
            onChanged: _recipientChanged,
            onSubmitted: (_) => _toAmount(),
            onPaste: _paste,
            onScan: scan ? _scan : null,
            pasteId: TrustIds.sendPaste,
            scanId: TrustIds.sendScan,
          ),
        ),
      if (_recipientError != null)
        Padding(padding: const EdgeInsets.only(top: 8), child: LiveFieldError(_recipientError!)),
      if (_recipientError != null && _recipientError == _epic1OffLine)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(key: epic1FieldSettingsKey, onPressed: () => openEpic1Settings(context), child: Text(l.deskE1PhSettings)),
        ),
      // A transaction text: open it where it belongs, no error.
      if (read.kind == RecipientInputKind.slate) ...[
        const SizedBox(height: 8),
        InlineNotice(
          level: NoticeLevel.info,
          icon: Icons.notes,
          text: l.sendIsSlateText,
          below: Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton(
                onPressed: () => _openText(_recipient.text, CodeOrigin.paste, typedOver: '', open: true),
                child: Text(l.sendOpenSlateText),
              ),
            ),
          ),
        ),
      ],
      if (routeShown || saveable) ...[
        const SizedBox(height: 14),
        KitGroup(
          margin: EdgeInsets.zero,
          children: [
            if (routeShown) _routeRow(context, read, contact: contact, known: contact != null || _contactName(read.address) != null, hold: hold, complete: valid),
            if (saveable)
              KitRow(
                // No well, the gold glyph alone, on a 54 row (`.av.n` with no background).
                leading: SizedBox.square(dimension: 40, child: Icon(KitIcons.addContact, size: 20, color: t.accentText)),
                minHeight: 54,
                title: l.phoneSendAddContact,
                titleColor: t.accentText,
                onTap: () => _saveContact(read.address),
                semanticsId: TrustIds.sendAddcontact,
              ),
          ],
        ),
      ],
      if (settled)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: KitHint(l.phoneSendAddressCheck, inset: 4),
        ),
      // A saved contact, paired: its trust and the seal, and the mailbox switch.
      if (valid)
        SendPairingLine(
          address: read.address,
          epicbox: _method == TransferMethod.epicbox,
          viaMailbox: _viaMailboxChoice,
          onViaMailbox: (on) => setState(() => _viaMailboxChoice = on),
          showVia: false,
          onAddress: _pickAddress,
        ),
      if (hold != null) ...[
        const SizedBox(height: 8),
        _holdNotice(context, hold),
        if (hold.offersDirect) ?_directWays(context, lead: l.sendWithoutConnection),
      ] else if (reachLines != null) ...[
        const SizedBox(height: 8),
        _reachNotice(context, target!, reach!, reachLines),
      ] else if (target != null && _reachSlow.contains(target.address))
        Padding(
          padding: indent.add(const EdgeInsets.only(top: 6)),
          child: Semantics(
            liveRegion: true,
            child: Row(
              children: [
                if (!MediaQuery.disableAnimationsOf(context))
                  const Padding(
                    padding: EdgeInsetsDirectional.only(end: 8),
                    child: SizedBox.square(dimension: 12, child: CircularProgressIndicator(strokeWidth: 1.5)),
                  ),
                Text(l.sendReachChecking, style: theme.textTheme.bodySmall?.copyWith(color: t.dim)),
              ],
            ),
          ),
        ),
      // Epicbox chosen while its listener is down: say so, with Retry and the link to the servers (UP-038).
      if (epicboxDown) ...[
        const SizedBox(height: 8),
        InlineNotice(
          key: sendEpicboxDownKey,
          level: NoticeLevel.warning,
          icon: Icons.cloud_off,
          text: epicboxDownText(l, ref.watch(walletConfigProvider), blocked: epicboxBlocked),
          actions: epicboxDownActions(
            context,
            ref,
            blocked: epicboxBlocked,
            onRetry: epicboxBlocked ? null : () => ref.read(listenerProvider.notifier).restart(),
          ),
        ),
      ],
      _TorNotice(way: _wayOf(_toRoute)),
      if (matches.isNotEmpty) ...[
        KitGroupLabel(l.sendContactsButton, inset: 4),
        KitGroup(
          margin: EdgeInsets.zero,
          children: [
            for (final c in matches)
              _WhoRow(
                address: _contactRowAddress(c),
                name: c.name,
                // A contact with no address: through its pairing, never an empty address.
                subtitle: _pairingOnly(c, watch: true) == null ? null : l.sendRecipientPairing(c.name, l.sendRoutePairedInline),
                onTap: () => _useContact(c),
              ),
          ],
        ),
      ],
      if (empty) ...[
        ..._faces(context, contacts, recent),
        if (recent.isNotEmpty) ...[
          KitSectionHead(l.sendRecent, top: 26, inset: 0),
          KitGroup(
            margin: EdgeInsets.zero,
            children: [
              for (final address in recent.take(5)) _recentRow(l, address, transactions, contacts, ownServer),
            ],
          ),
        ],
        if (_qrOffered || _fileOffered || ref.watch(epic1OnProvider)) ...[
          const SizedBox(height: 12),
          KitGroup(
            margin: EdgeInsets.zero,
            children: [
              KitRow(
                leading: KitIconWell.child(KitQrGlyph(color: t.accentText)),
                title: l.sendNoAddress,
                subtitle: l.phoneSendNoAddressSub,
                chevron: true,
                onTap: _busy || _estimating ? null : () => _noAddressSheet(context),
                semanticsId: TrustIds.sendNoaddress,
              ),
            ],
          ),
        ],
      ],
    ];
  }

  /// One Recent row. Its name is the one Activity gives the newest payment to [address]
  /// ([txPartyName]: a saved contact, else the pairing the payment went through); a named row
  /// opens that contact and has no "Not saved" line.
  Widget _recentRow(AppLocalizations l, String address, List<TxEntry> transactions, List<Contact> contacts, String? ownServer) {
    final tx = _lastPaidTx(transactions, address);
    final saved = contactFor(contacts, address);
    final name = _contactName(address) ?? (tx == null ? null : txPartyName(ref, tx));
    Contact? contact = saved;
    if (contact == null && name != null && tx != null) {
      final slate = tx.slateId;
      final pairingId = tx.pairingId ?? (slate == null ? null : ref.watch(paidInvoiceProvider(slate)).value?.pairingId);
      final contactId = pairingId == null ? null : ref.watch(pairingByIdProvider(pairingId))?.contactId;
      contact = contactId == null ? null : contacts.where((c) => c.id == contactId).firstOrNull;
    }
    return _WhoRow(
      address: address,
      ownServer: ownServer,
      name: name,
      subtitle: name != null ? null : l.phoneSendNotSavedPaid(shortDay(l, localTime(tx?.timeUnix ?? 0), ref.read(clockProvider)())),
      onTap: () {
        if (contact != null) {
          _useContact(contact, address: saved == null ? null : address);
        } else {
          _setRecipient(address);
        }
        _toAmount();
      },
    );
  }

  /// The newest payment to [address].
  TxEntry? _lastPaidTx(List<TxEntry> transactions, String address) {
    TxEntry? newest;
    for (final tx in transactions) {
      if (tx.kind == TxKind.sent && tx.counterparty?.trim() == address.trim() && (newest == null || tx.timeUnix > newest.timeUnix)) newest = tx;
    }
    return newest;
  }

  /// The faces under the Who field: people paid lately, then the other contacts.
  List<Widget> _faces(BuildContext context, List<Contact> contacts, List<String> recent) {
    final seen = <String>{};
    final people = <Contact>[];
    for (final address in recent) {
      final c = contactFor(contacts, address);
      if (c != null && seen.add(c.id)) people.add(c);
    }
    for (final c in [...contacts]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()))) {
      if (seen.add(c.id)) people.add(c);
    }
    if (people.isEmpty) return const [];
    return [
      const SizedBox(height: 22),
      KitFacesStrip(
        bleed: Kit.gutter,
        faces: [
          for (final c in people.take(10))
            KitFace(
              label: c.name,
              // The frame draws the first name under the face.
              caption: c.name.trim().split(RegExp(r'\s+')).first,
              initials: nameInitials(c.name, phone: true),
              semanticsId: TrustIds.sendFace,
              onTap: () {
                _useContact(c);
                if (_pairingTo == null) _toAmount();
              },
            ),
        ],
      ),
    ];
  }

  /// "No address?": pay in person (a code) or with a file, today's two ways.
  Future<void> _noAddressSheet(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return showKitSheet<void>(
      context: context,
      builder: (sheet) => KitSheet(
        title: l.phoneSendNoAddressTitle,
        titleGap: 8,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(l.phoneSendNoAddressBody, style: KitType.body.copyWith(fontSize: 13, height: 1.45, color: t.dim)),
            ),
            const SizedBox(height: 16),
            KitGroup(
              onSheet: true,
              dividerInset: Kit.dividerInsetList,
              children: [
                if (_qrOffered)
                  KitRow(
                    leading: KitIconWell.child(KitQrGlyph(color: t.accent), size: 40),
                    minHeight: 72,
                    title: l.phoneSendInPerson,
                    // Beside the epic1 row, each says its method.
                    subtitle: ref.read(epic1OnProvider) ? '${l.methodQr} · ${l.phoneSendInPersonSub}' : l.phoneSendInPersonSub,
                    subtitleLines: 2,
                    chevron: true,
                    onTap: () {
                      Navigator.of(sheet).pop();
                      _toFileRoute(qr: true);
                    },
                    semanticsId: TrustIds.sendNoaddressPerson,
                  ),
                if (ref.read(epic1OnProvider))
                  KitRow(
                    key: epic1PayInPersonKey,
                    leading: KitIconWell.child(Epic1Glyph(size: 22, color: t.accent), size: 40),
                    minHeight: 72,
                    title: l.deskE1PhPayInPerson,
                    subtitle: _qrOffered ? '${l.deskE1SetSwitch} · ${l.phoneSendInPersonSub}' : l.phoneSendInPersonSub,
                    subtitleLines: 2,
                    chevron: true,
                    onTap: () {
                      Navigator.of(sheet).pop();
                      openPayInPerson(context);
                    },
                    semanticsId: TrustIds.sendNoaddressEpic1Person,
                  ),
                if (_fileOffered)
                  KitRow(
                    leading: KitIconWell(KitIcons.fileDown, color: t.accent, size: 40, iconSize: 20),
                    minHeight: 72,
                    title: l.phoneSendWithFile,
                    subtitle: l.phoneSendWithFileSub,
                    chevron: true,
                    onTap: () {
                      Navigator.of(sheet).pop();
                      _toFileRoute();
                    },
                    semanticsId: TrustIds.sendNoaddressFile,
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: kitId(
                TrustIds.sendNoAddressCancel,
                TextButton(
                  style: _ghostStyle(context),
                  onPressed: () => Navigator.of(sheet).pop(),
                  child: Text(l.commonCancel),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The address a contact row shows: the one Send would use.
  String _contactRowAddress(Contact c) {
    if (contactEpic1First(c, epic1On: ref.watch(epic1OnProvider)) case final link?) return link;
    final i = _bestIndex(c);
    return i < 0 ? c.address : c.addresses[i];
  }

  /// A keystroke, or a paste into the field: a jump of 8 or more characters is read at once,
  /// as the Paste button does; typing only clears what the last reading said.
  void _recipientChanged(String text) {
    final jump = text.length - _lastTo.length >= 8;
    if (jump && (looksLikeCode(text) || looksLikeEpic1Link(text))) {
      final before = _lastTo;
      _lastTo = text;
      _openText(text.trim(), CodeOrigin.paste, typedOver: before);
      return;
    }
    if (jump && _readOf(text).isAddress) {
      _setRecipient(text, given: text);
      return;
    }
    setState(() {
      _lastTo = text;
      _touched = false;
      _viaMailboxChoice = null;
      _recipientError = null;
      _error = null;
      _leaveRequest();
    });
  }

  /// To with a contact picked: their avatar and name, × to clear.
  Widget _contactChip(BuildContext context, Contact contact) {
    final l = context.l10n;
    return Semantics(
      container: true,
      label: l.sendToLabel,
      child: KitAddressBox(
        onClear: _clearRecipient,
        clearId: TrustIds.sendClear,
        clearKey: sendRecipientClearKey,
        child: Row(
          children: [
            KitAvatar(initials: nameInitials(contact.name, phone: true)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(contact.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: KitType.rowTitle.copyWith(color: context.tokens.text)),
            ),
          ],
        ),
      ),
    );
  }

  /// The name Review and Amount show after "To": the contact, the pairing, else the short address.
  String _toName(AppLocalizations l) {
    if (_pairingTo != null) return _pairingNameOf(_pairingTo!);
    final contact = _contact;
    if (contact != null) return contact.name;
    final address = _read.address;
    return _contactName(address) ?? shortAddress(address);
  }

  Widget _toAvatar({bool small = false}) {
    final named = _pairingTo != null || _contact != null || _contactName(_read.address) != null;
    return named ? KitAvatar(small: small, initials: nameInitials(_toName(context.l10n), phone: true)) : KitAvatar(small: small, icon: KitIcons.contact, neutral: true);
  }

  /// The method row under To: the method's icon and name, whether their wallet can be offline,
  /// the host exactly as it will be contacted, and the way it goes (this phone, your network,
  /// over Tor). A contact with more than one address gets a chevron: a sheet of them.
  Widget _routeRow(BuildContext context, RecipientInput to, {Contact? contact, bool known = false, SendHold? hold, bool complete = true}) {
    final l = context.l10n;
    final t = context.tokens;
    final mode = AdvancedOptions.of(context).networkMode;
    final torOn = ref.watch(phoneTorProvider.select((s) => s.receiving));
    final overTor = sendOverTor(to, mode: mode, torOn: torOn);
    final tag = sendRouteTag(l, to, phone: true, overTor: overTor);
    final name = sendMethodName(l, to);
    final kind = sendMethodKind(to)!;
    final torStarts = torBuilt && to.kind == RecipientInputKind.onion && !torOn && mode != NetworkMode.torOnly && hold == null && _watchedPayments.linkTor;
    final dim = TextStyle(color: t.dim);
    final strong = TextStyle(color: t.text, fontWeight: FontWeight.w600);
    final epicbox = to.kind == RecipientInputKind.epicbox;
    final where = switch (to.urlKind ?? to.kind) {
      RecipientInputKind.https || RecipientInputKind.http => TextSpan(
        children: [
          TextSpan(text: '${to.urlKind == RecipientInputKind.https ? 'https' : 'http'}://', style: dim),
          TextSpan(text: to.hostShown, style: strong),
          TextSpan(text: '${to.portShown}${to.path}', style: dim),
        ],
      ),
      RecipientInputKind.onion => addressSpan(
        to.host,
        style: TextStyle(color: t.text),
        mark: TextStyle(color: t.accentText, fontWeight: FontWeight.w600),
        quiet: dim,
      ),
      _ => null,
    };
    final line = metaLine([
      // "New to you" is said of a whole address, not of one still being typed, and never of a
      // saved contact's (picked, or typed in full).
      if (contact == null && !known && complete) l.phoneSendNewToYou,
      epicbox ? l.phoneSendTheirOffline : l.phoneSendTheirOnline,
      if (torStarts) l.sendRouteTorStarts,
    ]);
    final several = contact != null && contact.addresses.length > 1;
    final row = KitRow(
      leading: KitIconWell(MethodIcons.of(kind), color: t.accentText),
      title: epicbox ? l.phoneSendRouteEpicbox : name,
      subtitle: where == null ? line : null,
      subtitleLines: 2,
      subtitleWidget: where == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line, style: KitType.rowSub.copyWith(color: t.dim), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text.rich(where, style: KitType.address.copyWith(color: t.dim), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
      trailing: tag == null ? null : (overTor ? EBadge.tor(tag, way: TorWay.overTor) : EBadge(tag)),
      chevron: several,
      onTap: several ? () => _addressesSheet(context, contact, to) : null,
      semanticsId: several ? TrustIds.sendRoute : null,
      semanticsLabel: several ? metaLine([l.sendRouteSemantics(name, sendContactedText(to)), l.sendRouteChange]) : l.sendRouteChange,
    );
    if (several) return row;
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: metaLine([l.sendRouteSemantics(name, sendContactedText(to)), ?tag, if (torStarts) l.sendRouteTorStarts]),
      child: row,
    );
  }

  /// The contact's addresses in a picker: each with its method and short form, the one in use
  /// ticked, those the mode holds greyed with the reason (the row is not offered then).
  Future<void> _addressesSheet(BuildContext context, Contact contact, RecipientInput current, {bool review = false}) {
    final l = context.l10n;
    final first = contact.name.trim().split(RegExp(r'\s+')).first;
    final choices = <KitChoice<String>>[];
    var index = 0;
    for (final address in contact.addresses) {
      final to = _readOf(address);
      // The contact's epic1 link while epic1 is on: picked, it is paid through the epic1 flow.
      if (!to.isAddress && address == contact.epic1 && ref.read(epic1OnProvider)) {
        choices.add(KitChoice<String>(
          value: address,
          title: recipientMethodWord(l, RecipientKind.epic1),
          subtitle: shortAddress(epic1Bare(address)),
          leading: KitIconWell(MethodIcons.ofRecipient(RecipientKind.epic1)),
          key: ValueKey('send-address-$index'),
        ));
        index++;
        continue;
      }
      if (!to.isAddress) continue;
      final hold = _holdOf(to);
      final kind = sendMethodKind(to)!;
      final off = hold == null && !_watchedPayments.offers(kind);
      final reason = hold != null ? sendHoldReason(l, hold) : (off ? methodOffReason(l, kind) : null);
      final short = to.isUrl ? to.address : shortAddress(to.address);
      choices.add(KitChoice<String>(
        value: to.address,
        title: sendMethodName(l, to),
        subtitle: reason ?? short,
        leading: KitIconWell(MethodIcons.of(kind)),
        // Each choice has its own key; the trust id (no driver taps it yet) is the first one's.
        key: ValueKey('send-address-$index'),
        semanticsId: index == 0 ? TrustIds.sendAddressPick : null,
        enabled: reason == null,
      ));
      index++;
    }
    return KitPickerSheet.show<String>(
      context: context,
      title: l.sendRouteAddressesOf(first),
      choices: choices,
      selected: current.address,
      // From the review the other address takes the form back to the amount: the fee and the
      // way it goes are worked out again for it.
      onSelected: review
          ? (address) {
              _pickAddress(address);
              _toAmount(focus: false);
            }
          : _pickAddress,
    );
  }

  /// A hold's notice: what holds it, the one action that lifts it, and that the action is
  /// the app's, not this payment's.
  Widget _holdNotice(BuildContext context, SendHold hold) {
    final l = context.l10n;
    final t = context.tokens;
    return InlineNotice(
      level: NoticeLevel.info,
      icon: Icons.block,
      liveRegion: true,
      text: sendHoldText(l, hold),
      below: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OutlinedButton(
              key: hold.fix == SendHoldFix.torOff ? sendTurnOffTorKey : null,
              onPressed: () => _fixHold(hold),
              child: Text(sendHoldAction(l, hold)),
            ),
            const SizedBox(height: 6),
            Text(
              l.torTurnOffCaption,
              key: hold.fix == SendHoldFix.torOff ? sendTurnOffTorCaptionKey : null,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: t.dim),
            ),
          ],
        ),
      ),
    );
  }

  /// No wallet answers at a Link address, or something else does: a warning, Continue stays.
  Widget _reachNotice(BuildContext context, RecipientInput to, ReachResult reach, (String, String) lines) {
    final l = context.l10n;
    final t = context.tokens;
    return InlineNotice(
      level: NoticeLevel.warning,
      liveRegion: true,
      text: lines.$1,
      below: Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lines.$2, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: t.dim)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (reach == ReachResult.noAnswer)
                  OutlinedButton(onPressed: () => _retryReach(to), child: Text(l.sendReachTryAgain)),
                if (_fileOffered)
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: t.dim),
                    icon: const Icon(MethodIcons.file, size: 18),
                    label: Text(l.sendPayByFile),
                    onPressed: _toFileRoute,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Pay in person and Pay with a file, after [lead]; null when neither is offered.
  Widget? _directWays(BuildContext context, {required String lead}) {
    final l = context.l10n;
    final t = context.tokens;
    final qr = _qrOffered;
    final file = _fileOffered;
    if (!qr && !file) return null;
    final quiet = TextButton.styleFrom(foregroundColor: t.dim, minimumSize: const Size(48, 44));
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Text(lead, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: t.dim)),
          ),
          Wrap(
            spacing: 4,
            children: [
              if (qr)
                TextButton.icon(
                  style: quiet,
                  icon: const Icon(MethodIcons.qr, size: 20),
                  label: Text(l.sendPayInPerson),
                  onPressed: _busy || _estimating ? null : () => _toFileRoute(qr: true),
                ),
              if (file)
                TextButton.icon(
                  style: quiet,
                  icon: const Icon(MethodIcons.file, size: 20),
                  label: Text(l.sendPayByFile),
                  onPressed: _busy || _estimating ? null : _toFileRoute,
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// A pairing recipient can be paid while paired or verified and its wallet opens sealed
  /// messages; keys that changed meanwhile hold Continue until the words are checked.
  bool get _hasRecipient => _pairingTo != null
      ? _toPairing()?.paysByMailbox ?? false
      : _read.isAddress || _epic1LinkInTo;

  Widget _recipientAction() => BusyButton(
    kit: true,
    semanticsId: TrustIds.commonContinue,
    label: context.l10n.commonContinue,
    onPressed: !_hasRecipient || _block != NetBlock.none || _hold != null
        ? null
        : _toAmount,
  );

  /// The decimal mark the keypad writes: the language's, as Max and the unit switch write it.
  String _point(AppLocalizations l) => localDecimal(l, '.');

  void _setAmountText(String text) {
    _amount.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    _onAmountChanged(text);
  }

  /// Where the decimal mark stands in [text]: the language's or the plain point, whichever
  /// is there (an amount can come in either, from a paste or a code).
  int _pointAt(String text, AppLocalizations l) {
    final at = text.indexOf(_point(l));
    return at >= 0 ? at : text.indexOf('.');
  }

  void _keyDigit(String digit) {
    if (_busy) return;
    final l = context.l10n;
    // A digit after Max starts a new amount; it is not added to the maximum.
    final text = _maxUsed ? '' : _amount.text;
    final at = _pointAt(text, l);
    // EPIC has eight decimals, a currency its own; the field never holds more.
    if (at >= 0 && text.length - at - 1 >= (_fiatEntry ? _fiatDigits : 8)) return;
    if (text.length >= 16) return;
    _setAmountText(text == '0' ? digit : text + digit);
  }

  void _keyPoint() {
    if (_busy) return;
    final l = context.l10n;
    final text = _maxUsed ? '' : _amount.text;
    final mark = _point(l);
    if (_pointAt(text, l) >= 0) return;
    _setAmountText(text.isEmpty ? '0$mark' : text + mark);
  }

  static final _digitKeys = <LogicalKeyboardKey, String>{
    LogicalKeyboardKey.digit0: '0',
    LogicalKeyboardKey.digit1: '1',
    LogicalKeyboardKey.digit2: '2',
    LogicalKeyboardKey.digit3: '3',
    LogicalKeyboardKey.digit4: '4',
    LogicalKeyboardKey.digit5: '5',
    LogicalKeyboardKey.digit6: '6',
    LogicalKeyboardKey.digit7: '7',
    LogicalKeyboardKey.digit8: '8',
    LogicalKeyboardKey.digit9: '9',
    LogicalKeyboardKey.numpad0: '0',
    LogicalKeyboardKey.numpad1: '1',
    LogicalKeyboardKey.numpad2: '2',
    LogicalKeyboardKey.numpad3: '3',
    LogicalKeyboardKey.numpad4: '4',
    LogicalKeyboardKey.numpad5: '5',
    LogicalKeyboardKey.numpad6: '6',
    LogicalKeyboardKey.numpad7: '7',
    LogicalKeyboardKey.numpad8: '8',
    LogicalKeyboardKey.numpad9: '9',
  };

  /// The hardware keyboard on the amount page: digits, the decimal point ('.' or ','),
  /// Backspace, and a pasted number (Ctrl or Cmd with V). The page's keypad does the same by touch.
  KeyEventResult _amountKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final keyboard = HardwareKeyboard.instance;
    if (key == LogicalKeyboardKey.keyV && (keyboard.isControlPressed || keyboard.isMetaPressed)) {
      _pasteAmount();
      return KeyEventResult.handled;
    }
    if (keyboard.isControlPressed || keyboard.isMetaPressed || keyboard.isAltPressed) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.backspace) {
      _keyDelete();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.period || key == LogicalKeyboardKey.comma || key == LogicalKeyboardKey.numpadDecimal) {
      _keyPoint();
      return KeyEventResult.handled;
    }
    final c = event.character;
    final digit = _digitKeys[key] ?? (c != null && c.length == 1 && c.compareTo('0') >= 0 && c.compareTo('9') <= 0 ? c : null);
    if (digit != null) {
      _keyDigit(digit);
      return KeyEventResult.handled;
    }
    if (c == '.' || c == ',') {
      _keyPoint();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// A number from the clipboard becomes the amount when it reads as one (digits and at most one
  /// point or comma, within the field's limits); anything else is left alone.
  Future<void> _pasteAmount() async {
    if (_busy) return;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = (data?.text ?? '').replaceAll(RegExp(r'\s'), '');
    final match = RegExp(r'^(\d*)(?:[.,](\d*))?$').firstMatch(text);
    if (match == null || text.isEmpty || text == '.' || text == ',') return;
    final whole = (match.group(1) ?? '').isEmpty ? '0' : match.group(1)!;
    final fraction = match.group(2);
    final room = _fiatEntry ? 2 : 8;
    final shown = fraction == null ? whole : '$whole${_point(context.l10n)}${fraction.length > room ? fraction.substring(0, room) : fraction}';
    if (shown.length > 16) return;
    _setAmountText(shown);
  }

  void _keyDelete() {
    if (_busy) return;
    final text = _amount.text;
    if (text.isEmpty) return;
    _setAmountText(text.substring(0, text.length - 1));
  }

  /// The amount page's body (HANDOFF 9, Send): the figure, what is left, the Available bar with
  /// Max, the note, and the notices that hold the payment. The keypad and the button are
  /// [_amountKeys]. The real text field sits hidden: a hardware keyboard, a paste and the tests
  /// type into it, and the keypad edits the same controller.
  List<Widget> _amountBody(BuildContext context, {required bool file}) {
    final noteOpen = _noteOpen ||
        (!file &&
            _note.text.isEmpty &&
            noteExpected(
              _read.isAddress ? _read.address : _recipient.text.trim(),
              codeNote: _activeRequest?.noteRequired ?? false,
            ));
    final l = context.l10n;
    final t = context.tokens;
    final home = ref.watch(homeProvider).value;
    final summary = home?.summary;
    // The change of earlier sends on its way back: when it can be sent, as Home's chip says.
    final sends = openChange(
      watchHistory(ref, home?.transactions ?? const <TxEntry>[]),
      tipHeight(ref),
      target: confirmationsTargetOf(ref),
      nameOf: (tx) => txPartyName(ref, tx),
    );
    final price = ref.watch(priceProvider).value;
    final currency = ref.watch(displayCurrencyProvider);
    final amount = _parsedAmount;
    final estimate = _feeShown;
    final gate = _gate;
    // The other unit under the figure.
    String? fiat;
    if (price != null) {
      // With nothing typed yet the line still shows (at zero), so the unit can be switched first.
      final shown = amount ?? BigInt.zero;
      fiat = _fiatEntry ? approxText(epicText(l, shown)) : phoneFiat(l, shown, (hidden: false, price: price, currency: currency), approx: true) ?? '';
    }
    // A code's amount: "Requested by the code" while the field holds it, what it asked for once
    // changed; and its minimum.
    final asked = file ? null : _activeRequest?.amount;
    final fromCode = asked != null && amount == asked;
    final markers = [
      if (asked != null) fromCode ? l.sendAmountFromCode : l.sendAmountCodeAsked(epicText(l, asked)),
      if (!file && _activeRequest?.minimum != null) l.sendMinimumAmount(epicText(l, _activeRequest!.minimum!)),
    ];
    final minimum = file ? null : _activeRequest?.minimum;
    final held = [
      if (sends.isNotEmpty)
        changeWhen(l, sends, amount: epicText(l, changeSum(sends)))
      else if (summary != null && summary.spendable == BigInt.zero) ...[
        if (summary.locked > BigInt.zero) l.balanceLineOnHold(epicText(l, summary.locked)),
        if (comingIn(summary) > BigInt.zero) l.balanceLineComingIn(epicText(l, comingIn(summary))),
      ],
    ];
    // What is left, or why not: the line under the figure.
    Widget? status;
    if (_estimateError != null && _keptFits == null && !gate.notEnough) {
      status = ErrorText(_estimateError!);
    } else if (feeRetrying && estimate == null && !gate.notEnough) {
      status = KitAfterLine(line: l.sendChecking);
    } else if (gate.notEnough && summary != null) {
      final need = (estimate != null && estimate.amount == amount ? estimate.amount + estimate.fee : amount) ?? BigInt.zero;
      final over = need - summary.spendable;
      status = over > BigInt.zero && summary.spendable > BigInt.zero
          ? KitAfterLine(
              line: l.phoneSendOver(KitAfterLine.first),
              figures: [epicFor(l, over, unit: false)],
              bad: true,
              oneLine: true,
              textKey: sendNotEnoughKey,
            )
          : KitAfterLine(line: l.errorNotEnoughFunds, bad: true, textKey: sendNotEnoughKey);
    } else if (estimate != null && amount != null && summary != null) {
      // The fee is the one of this Max estimate; with none for this amount the line names no figure.
      status = _maxUsed
          ? KitAfterLine(
              line: estimate.amount == amount ? l.phoneSendMaxNote(epicFor(l, estimate.fee, unit: false)) : l.phoneSendMaxNoteNoFee,
              live: true,
            )
          : KitLeavesLine(
              amount: epicFor(l, (_keptFits?.spendable ?? summary.spendable) - estimate.amount - estimate.fee, unit: false),
              fee: epicFor(l, estimate.fee, unit: false),
            );
    } else if (_amountError != null && !_amount.text.endsWith(_point(l))) {
      status = Padding(
        padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
        child: LiveFieldError(_amountError!),
      );
    }
    final unit = _fiatEntry ? currency.code.toUpperCase() : epicUnit;
    final noteText = _note.text.trim();
    return [
      // `.big`: 44 under the bar (the list's own 14 is part of it).
      // A long figure (50) sits 8 lower than the 68 one, as the frame's margin says.
      SizedBox(height: _amount.text.length > 8 ? 38 : 30),
      Focus(
        autofocus: true,
        onKeyEvent: _amountKey,
        child: Stack(
        alignment: Alignment.topCenter,
        children: [
          KitAmountDisplay(
            amount: _amount.text,
            unit: unit,
            fiat: fiat,
            dimFraction: _maxUsed && !gate.notEnough,
            point: _point(l),
            swapReachBelow: Kit.hitTarget - 14 - 18,
            onSwap: price != null || _fiatEntry ? _toggleUnit : null,
            // The unit a tap gives, as the field's unit button did before the keypad page.
            swapTo: _fiatEntry ? epicUnit : currency.code.toUpperCase(),
            swapId: file ? null : TrustIds.sendSwap,
            semanticsId: file ? null : TrustIds.sendAmount,
          ),
          // The real field: hidden, out of the layout and never focused; the tests and the
          // drivers write to it. The hardware keyboard is [_amountKey], on the page's Focus.
          Positioned(
            left: 0,
            top: 0,
            child: ExcludeSemantics(
              child: SizedBox(
                width: 1,
                height: 1,
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    key: file ? sendFileAmountFieldKey : sendAmountFieldKey,
                    controller: _amount,
                    focusNode: _amountFocus,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: _onAmountChanged,
                    onSubmitted: (_) => _submitAmount(file: file),
                    decoration: const InputDecoration(isCollapsed: true, border: InputBorder.none),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      ),
      // The reserved line: the old-price badge while the price is old.
      if (price != null) const AmountPriceBadge(),
      // `.avail`, 24 under the fiat line (the swap target takes 16 of it, the bar's slot 1).
      SizedBox(height: fiat != null ? 7 : 15),
      if (summary != null)
        KitAvailableBar(
          available: epicFor(l, summary.spendable, unit: false),
          over: gate.notEnough,
          maxOn: _maxUsed,
          onMax: _busy || summary.spendable == BigInt.zero ? null : _max,
          maxId: TrustIds.sendMax,
          margin: EdgeInsets.zero,
        ),
      if (status != null) Padding(padding: const EdgeInsets.only(top: 10), child: status),
      for (final line in markers)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(line, textAlign: TextAlign.center, style: KitType.rowSub.copyWith(color: fromCode && line == markers.first ? t.info : t.dim)),
        ),
      if (minimum != null && amount != null && amount < minimum) ...[
        const SizedBox(height: 8),
        InlineNotice(key: sendBelowMinimumKey, level: NoticeLevel.warning, text: l.sendBelowMinimum(epicText(l, minimum))),
      ],
      for (final line in held)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(line, textAlign: TextAlign.center, style: KitType.rowSub.copyWith(color: t.dim)),
        ),
      // Coins another linked device is spending: why the amount does not fit.
      if ((_estimateError != null && _keptFits == null) || gate.notEnough) ..._heldLines(context),
      if (!_maxUsed && AdvancedOptions.has(context, AdvancedFeature.sendOptions)) _strategyPicker(context),
      if (!file)
        if (_noteWarning(l) case final warning?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: InlineNotice(key: sendNoteMissingKey, level: NoticeLevel.warning, text: warning),
          ),
      if (!noteOpen)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Center(
            child: KitChip(
              noteText.isEmpty ? l.sendAddNote : noteText,
              large: true,
              icon: noteText.isEmpty ? KitIcons.add : KitIcons.message,
              semanticsId: file ? null : TrustIds.sendNote,
              onTap: () {
                setState(() => _noteOpen = true);
                _noteFocus.requestFocus();
              },
            ),
          ),
        )
      else
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: TextField(
            key: file ? sendFileNoteFieldKey : sendNoteFieldKey,
            controller: _note,
            focusNode: _noteFocus,
            // LEPIC signs at most this many bytes; the field stops there instead of cutting.
            inputFormatters: const [Utf8LengthLimiter(slateMessageMaxBytes)],
            // The field stays open under the fingers, however it came open.
            onChanged: (_) => setState(() => _noteOpen = true),
            buildCounter: (context, {required currentLength, required isFocused, maxLength}) => Text(
              l.sendMessageCounter(utf8Length(_note.text), slateMessageMaxBytes),
              style: KitType.rowSub.copyWith(color: t.dim),
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submitAmount(file: file),
            decoration: InputDecoration(
              labelText: l.sendNoteLabel,
              helperText: _activeRequest?.note != null && _note.text == _activeRequest?.note
                  ? _activeRequest!.noteRequired ? l.sendNoteRequiredHelper : l.sendNoteFromCodeHelper
                  : l.sendNoteHelper,
              helperMaxLines: 2,
            ),
          ),
        ),
    ];
  }

  /// The keypad and the page's button, pinned under the body. In a short window the keys are
  /// lower and nearer the button, so the amount keeps its room over them.
  Widget _amountKeys(BuildContext context, {required Widget button}) {
    final short = MediaQuery.sizeOf(context).height < _shortWindow;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KitKeypad(
          onDigit: _keyDigit,
          onDelete: _keyDelete,
          onDeleteLong: () {
            if (_busy) return;
            _setAmountText('');
          },
          onPoint: _fiatEntry && _fiatDigits == 0 ? null : _keyPoint,
          idFor: sendKeyId,
          // The foot has its own 16 on each side: the keys stand 28 from the edge.
          inset: 7,
          keyHeight: short ? 46 : Kit.key,
        ),
        // `.keys` end 104 above the bottom, the button's foot 34.
        SizedBox(height: short ? 10 : 18),
        button,
      ],
    );
  }

  void _submitAmount({required bool file}) {
    if (!(file ? _fileReady : _amountReady) || _busy) return;
    if (file) {
      _createFile();
      return;
    }
    // A connection that waits for Tor, or needs it, goes no further than here.
    final way = _wayOf(_toRoute, phoneTorState(ref.read(phoneTorProvider)));
    final read = _read;
    final held = _pairingTo == null && read.isAddress && _heldNow(read, watch: false);
    if (!_goes(way) || _block != NetBlock.none || held) return;
    _toReview();
  }

  List<Widget> _amountStep(BuildContext context) {
    final l = context.l10n;
    final request = _activeRequest;
    return [
      _header(context, l.sendTo(_toName(l)), onBack: _toRecipient, avatar: _toAvatar(small: true)),
      if (request != null && request.problems.isNotEmpty)
        RequestBanner(
          open: _requestBanner,
          origin: _origin ?? CodeOrigin.qr,
          problems: request.problems,
          onDismiss: () => setState(() => _requestBanner = false),
        ),
      _TorNotice(way: _wayOf(_toRoute)),
      ..._amountBody(context, file: false),
    ];
  }

  /// Review, which waits while the payment's connection waits for Tor.
  Widget _amountAction() {
    final way = _wayOf(_toRoute);
    return _amountKeys(
      context,
      button: KitButton(
        key: sendReviewButtonKey,
        semanticsId: TrustIds.sendReview,
        label: way == TorWay.wait ? context.l10n.torWaiting : context.l10n.phoneSendReviewTitle,
        busy: _estimating,
        onPressed: _amountReady && !_busy && _goes(way) && _block == NetBlock.none && _hold == null ? _toReview : null,
      ),
    );
  }


  /// The review's content (HANDOFF 9, Send-3), the inside of the sheet over the amount: who it
  /// goes to, the sums, the notes, the way it goes. The buttons are [_reviewAction].
  List<Widget> _reviewStep(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final estimate = _estimate!;
    final total = estimate.amount + estimate.fee;
    final spendable = ref.watch(
      homeProvider.select((home) => home.value?.summary.spendable),
    );
    final price = ref.watch(priceProvider).value;
    final currency = ref.watch(displayCurrencyProvider);
    final to = parseRecipient(_recipient.text);
    final pairing = _toPairing();
    final checks = ref.watch(sendPreflightProvider(_relay));
    final overTor = to.kind == RecipientKind.tor;
    final overHttp = to.kind == RecipientKind.http;
    final tor = overTor ? ref.watch(phoneTorProvider) : null;
    final torState = _torState;
    final way = _wayOf(_toRoute, torState);
    final String? failed;
    if (!_sendFailed) {
      failed = null;
    } else if (_storedError case final error?) {
      failed = switch (error.kind) {
        WalletErrorKind.cancelled => l.deskErrInterruptedLock,
        final kind when saysWhereItWaits(kind) || kind == WalletErrorKind.slateIdTaken => describeError(l, error),
        _ => waitsInActivity(l, describeError(l, error)),
      };
    } else if (overHttp) {
      failed = l.sendHttpNotReached(sendTtlDays);
    } else if (overTor) {
      // Nothing stored: tor itself did not connect, for the reason it shows.
      failed = _nothingStored
          ? l.sendTorNothingSent(
              tor!.failure == null
                  ? l.torFailureNetwork
                  : torFailureText(l, tor.failure!),
            )
          // Tried twice by then (lepic_wallet_service.dart): Epicbox is the method for an
          // offline wallet; the method stays the user's choice.
          : '${l.sendTorNotReached(sendTtlDays)}\n${l.sendTorTryEpicbox}';
    } else {
      // The relay is named: a mistyped domain is the usual reason it never answers. A
      // pairing's mailbox is on the contact's own relay.
      final relayName = _pairingTo != null
          ? (_toPairing()?.homeRelay ?? '')
          : _failedViaMailbox
          ? (sendPairingFor(ref, to.address)?.homeRelay ?? _relay?.label ?? '')
          : (_relay?.label ?? '');
      // A refusal names its mailbox when the core does: the sender's own may have refused.
      final refused = _refused;
      final named = refused?.mailbox;
      final what = _nothingStored
          ? (refused == null
                ? l.sendRelayDown(relayName)
                : named != null
                ? l.sendMailboxRefusedNothing(named)
                : l.sendRelayRefusedNothing(relayName))
          : refused == null
          ? (_undelivered == null ? l.sendRelayNotReachedLost(relayName) : l.sendRelayNotReached(relayName))
          : _undelivered == null
          ? (named != null ? l.sendMailboxRefusedLost(named) : l.sendRelayRefusedLost(relayName))
          : (named != null
                ? l.sendMailboxRefused(named)
                : l.sendRelayRefused(relayName));
      final wait = _refusedWait;
      failed = wait == null || wait <= 0 ? what : '$what\n${refusalWaitText(l, wait)}';
    }
    return [
      if (_activeOrigin case final origin?) ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Align(alignment: AlignmentDirectional.centerStart, child: OriginPill(origin: origin)),
        ),
        const SizedBox(height: 12),
      ],
      _reviewTo(context),
      // Keys changed, or no mailbox yet: the words say why this is not sealed.
      if (pairing != null && !pairing.paysByMailbox)
        Padding(
          padding: const EdgeInsets.fromLTRB(Kit.gutter, 0, Kit.gutter, 12),
          child: SendPairingMailbox(
            pairing: pairing,
            name: _pairingNameOf(pairing.id),
            onCheck: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (_) => CheckWordsScreen(pairingId: pairing.id, recheck: true)),
            ),
          ),
        ),
      KitGroup(
        onSheet: true,
        dividerInset: Kit.dividerInsetPlain,
        children: [
          KitKv(label: l.sendStepAmount, value: epicExact(l, estimate.amount)),
          KitKv(label: l.sendNetworkFee, value: epicExact(l, estimate.fee)),
          // The amount, then the fiat estimate of the total (fee included) under it.
          KitKv(
            label: l.sendReviewTotal,
            labelStrong: true,
            value: epicExact(l, total),
            valueWeight: FontWeight.w500,
            sub: phoneFiat(l, total, (hidden: false, price: price, currency: currency), approx: true),
          ),
          // What the recipient will read, as entered; the history keeps it as the private note.
          if (_noteText.isNotEmpty) KitKv(key: sendReviewMessageKey, label: l.phoneSendNoteLabel, valueText: _noteText),
          TrustId(
            TrustIds.sendReviewMore,
            child: KitKv(
              label: l.phoneSendMoreDetails,
              chevron: !_reviewMore,
              onTap: () => setState(() => _reviewMore = !_reviewMore),
            ),
          ),
          if (_reviewMore) ..._reviewMoreRows(
            context,
            way: way,
            torState: torState,
            balanceAfter: spendable != null && spendable >= total ? spendable - total : null,
            locked: spendable != null &&
                    spendable >= total &&
                    outputsShown(context, ref) &&
                    estimate.locked > total &&
                    estimate.locked <= spendable
                ? spendable - estimate.locked
                : null,
            mailbox: _payMailbox(),
            cancelNote: !_sendFailed,
          ),
        ],
      ),
      // Strategy All is a consolidating send: its change is one output, never split.
      if (_sendOptions?.strategy == SelectionStrategy.all && estimate.change > BigInt.zero)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Text(
            l.sendUsesAllOutputs(estimate.inputCount),
            key: sendUsesAllOutputsKey,
            style: KitType.rowSub.copyWith(color: t.dim),
          ),
        ),
      if (_repeat case final repeat? when !_sendFailed && !_busy) ...[
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
          child: InlineNotice(
            key: sendReviewRepeatKey,
            level: NoticeLevel.warning,
            text: repeat.removed ? l.sendRepeatOpenRemoved : l.sendRepeatOpen,
            actions: [
              InlineTextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TxDetailsScreen(txKey: repeat.tx.key))),
                child: Text(l.deskSendViewTx),
              ),
            ],
          ),
        ),
      ],
      // The message the code or the address expects is empty: a warning, the user may send.
      if (_noteWarning(l) case final warning? when !_sendFailed) ...[
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
          child: InlineNotice(key: sendReviewNoteMissingKey, level: NoticeLevel.warning, text: warning),
        ),
      ],
      // Under a code's minimum, as Max may land: a warning, the payee decides what it credits.
      if (_activeRequest?.minimum case final minimum? when estimate.amount < minimum && !_sendFailed) ...[
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
          child: InlineNotice(key: sendReviewBelowMinimumKey, level: NoticeLevel.warning, text: l.sendBelowMinimum(epicText(l, minimum))),
        ),
      ],
      const SizedBox(height: 14),
      _ReadyLine(
        checks: checks,
        sending: _busy,
        failed: failed,
        tor: tor,
        http: overHttp,
        way: way,
        viaMailbox: pairing != null,
        // The frame's line in place of "Ready to send": whether their wallet can be offline.
        ready: KitHint(
          to.kind == RecipientKind.epicbox || pairing != null
              // A raw address is no name: without one the line says "their".
              ? (_pairingTo != null || _contact != null || _contactName(_read.address) != null
                    ? l.phoneSendReviewHintOffline(_toName(l))
                    : l.phoneSendReviewHintOfflineNoName)
              : l.sendFactOnline,
        ),
      ),
    ];
  }

  /// Who it goes to (Send-3): the face, the name, the short address with its ends in gold, and
  /// the Sealed chip when the payment goes through a pairing's mailbox. A contact with more than
  /// one address gets a sheet of them behind the row.
  Widget _reviewTo(BuildContext context) {
    final l = context.l10n;
    final to = _read;
    final t = context.tokens;
    final contact = _contact;
    final name = _toName(l);
    final sealedBy = _payMailbox();
    final sealed = sealedBy != null && sealedBy.paysByMailbox;
    final ownServer = ownEpicboxServer(ref);
    final short = to.isUrl ? to.address : shortAddress(to.address, ownServer: ownServer);
    final mono = KitType.address.copyWith(color: t.text, fontSize: 12.5);
    final several = contact != null && contact.addresses.length > 1 && !_sendFailed && !_busy;
    // A pairing with no address of its own (paid through its mailbox) names none; a short address
    // that is already the name (with or without the own server cut) is not said twice.
    final nameless = _pairingTo != null || name == short || (!to.isUrl && name == shortAddress(to.address));
    Widget address() {
      if (nameless) return const SizedBox.shrink();
      final cut = short.indexOf('…');
      if (cut < 0) return Text(short, style: mono, maxLines: 1, overflow: TextOverflow.ellipsis);
      final at = short.indexOf('@', cut);
      final gold = TextStyle(color: t.accentText);
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text.rich(
          TextSpan(
            style: mono,
            children: [
              TextSpan(text: short.substring(0, cut), style: gold),
              const TextSpan(text: ' … '),
              TextSpan(text: short.substring(cut + 1, at < 0 ? short.length : at), style: gold),
              if (at >= 0) TextSpan(text: short.substring(at), style: TextStyle(color: t.dim)),
            ],
          ),
          maxLines: 1,
          softWrap: false,
        ),
      );
    }

    final row = Padding(
      // `.row` with padding 14 20 12.
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
      child: Row(
        children: [
          _toAvatar(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: KitType.rowTitle.copyWith(color: t.text)),
                if (!nameless) ...[const SizedBox(height: 3), address()],
              ],
            ),
          ),
          if (sealed) ...[
            const SizedBox(width: 12),
            KitChip(l.trustSealed, bright: true, leading: Icon(EpicGlyphs.sealed, size: 12, color: t.accentText)),
          ],
          if (several) ...[
            const SizedBox(width: 8),
            Icon(KitIcons.chevron, size: 22, color: t.faint),
          ],
        ],
      ),
    );
    return TrustId(
      TrustIds.sendReviewTo,
      child: several
          ? Semantics(
              button: true,
              label: l.sendRouteChange,
              child: InkWell(onTap: () => _addressesSheet(context, contact, to, review: true), child: row),
            )
          : row,
    );
  }

  /// The rows "More details" opens: the method (with what it asks of their wallet), the host as
  /// contacted, a plain http connection, Tor to start, and what stays after this send.
  List<Widget> _reviewMoreRows(
    BuildContext context, {
    required TorWay way,
    required TorState torState,
    BigInt? balanceAfter,
    BigInt? locked,
    PairingRecord? mailbox,
    bool cancelNote = false,
  }) {
    final l = context.l10n;
    final read = _pairingTo != null ? null : _read;
    final epicbox = read == null || read.kind == RecipientInputKind.epicbox;
    final mode = AdvancedOptions.of(context).networkMode;
    final name = read == null ? l.methodEpicbox : sendMethodName(l, read);
    Widget fact(String label, String value, {String? sub, bool mono = false}) =>
        KitKv(label: label, value: mono ? value : null, valueText: mono ? null : value, sub: sub);
    return [
      fact(
        l.sendFactVia,
        way == TorWay.overTor && read?.kind != RecipientInputKind.onion ? metaLine([name, l.sendRouteOverTor]) : name,
        sub: epicbox ? l.sendFactOffline : l.sendFactOnline,
      ),
      // The pairing's mailbox: where it goes.
      if (mailbox != null && mailbox.paysByMailbox) fact(l.sendRoutePaired, sendRoutePairedLineOf(l, mailbox)),
      if (_noteText.isNotEmpty) fact(l.phoneSendNoteLabel, l.sendReviewMessageKept),
      if (read != null && read.isUrl) fact(l.sendFactHost, read.contacted, mono: true),
      if (read != null && read.plainHttpToOther) fact(l.sendFactConnection, l.sendFactNotEncrypted),
      if (torBuilt && read?.kind == RecipientInputKind.onion && torState == TorState.off && mode != NetworkMode.torOnly)
        fact(l.sendFactTor, l.sendFactTorStarts),
      if (balanceAfter != null) fact(l.sendBalanceAfter, epicExact(l, balanceAfter), mono: true),
      if (locked != null) fact(l.sendAvailableWhileConfirms, epicExact(l, locked), sub: l.sendSpendableUntilChangeHint, mono: true),
      // The cancel rule for this method, with the way to the Help topic (CancelNote).
      if (cancelNote)
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 13),
          child: CancelNote(
            text: epicbox ? l.sendCancelRuleEpicbox : l.sendCancelRuleDirect,
            anchor: HelpAnchor.sending,
          ),
        ),
    ];
  }

  Widget _reviewAction(BuildContext context) {
    final l = context.l10n;
    final checks = ref.watch(sendPreflightProvider(_relay));
    final relayDown = checks.relayOutcome == CheckOutcome.failed;
    // Without a node answer the send could not be built or posted, and a connection that
    // waits for Tor does not go; an onion with Tor off starts it on the tap.
    final way = _wayOf(_toRoute);
    // A pairing whose keys changed meanwhile holds the send until the words are checked.
    final pairs = _pairingTo == null || (_toPairing()?.paysByMailbox ?? false);
    final canSend =
        checks.canSend &&
        !_busy &&
        _goes(way) &&
        _block == NetBlock.none &&
        _hold == null &&
        pairs &&
        _gate.ready;
    // The Send button names the exact amount, as the review above it (a commit surface).
    final amount = epicExact(l, _estimate!.amount);
    final quiet = _ghostStyle(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The send failed and LEPIC holds the payment: never a second send from here.
        if (_sendFailed && _storedError?.kind == WalletErrorKind.slateIdTaken)
          BusyButton(kit: true, key: sendMadeAlreadyKey, label: l.deskSendViewTx, onPressed: _toMadePayment)
        else if (_sendFailed && _cancelFailed)
          BusyButton(kit: true, semanticsId: TrustIds.commonDone, label: l.commonDone, onPressed: _done)
        // Over Tor or HTTP the waiting payment is delivered again, or cancelled.
        else if (_sendFailed &&
            (_overTor || _overHttp) &&
            _undelivered != null) ...[
          BusyButton(
            kit: true,
            key: sendTryAgainKey,
            label: l.sendTryAgain,
            busy: _busy,
            sends: true,
            onPressed: _resendDirect,
          ),
          const SizedBox(height: 6),
          // The one destructive look: gold says go, not stop.
          DangerButton(
            key: sendCancelPaymentKey,
            onPressed: _busy ? null : _cancelDirectSend,
            child: Text(l.sendCancelPayment),
          ),
        ] else if (_sendFailed && _overTor && _nothingStored) ...[
          // Tor did not connect, nothing was sent: the same send again.
          BusyButton(
            kit: true,
            key: sendTryAgainKey,
            label: l.sendTryAgain,
            busy: _busy,
            sends: true,
            onPressed: _send,
          ),
          const SizedBox(height: 6),
          TextButton(
            style: quiet,
            onPressed: _busy ? null : _done,
            child: TrustId(TrustIds.commonDone, child: Text(l.commonDone)),
          ),
        ] else if (_sendFailed && _failedViaMailbox && _pairingTo == null && !_storedUnknown) ...[
          // The pairing's relay did not take it: the same payment to the contact's public
          // Epicbox address, the one in To. A held payment is cancelled first.
          BusyButton(
            kit: true,
            key: sendPublicFallbackKey,
            label: l.sendPublicFallback,
            busy: _busy,
            onPressed: _sendPublicFallback,
          ),
          const SizedBox(height: 6),
          if (_toService)
            const SizedBox.shrink()
          else if (_undelivered != null)
            TextButton(
              style: quiet,
              onPressed: _busy ? null : _cancelAndFile,
              child: Text(l.sendCancelAndFile),
            )
          else if (_nothingStored)
            TextButton(
              style: quiet,
              onPressed: _busy ? null : _toFileRoute,
              child: Text(l.sendPayWithFile),
            ),
          TextButton(
            style: quiet,
            onPressed: _busy ? null : _done,
            child: Text(_undelivered != null ? l.sendLeaveIt : l.commonDone),
          ),
        ] else if (_sendFailed && _undelivered != null && _toService) ...[
          // A known service takes no file: the held payment is cancelled, or left to wait.
          DangerButton(
            key: sendCancelPaymentKey,
            onPressed: _busy ? null : _cancelDirectSend,
            child: Text(l.sendCancelPayment),
          ),
          const SizedBox(height: 6),
          TextButton(
            style: quiet,
            onPressed: _busy ? null : _done,
            child: Text(l.sendLeaveIt),
          ),
        ] else if (_sendFailed && _undelivered != null) ...[
          BusyButton(
            kit: true,
            label: l.sendCancelAndFile,
            busy: _busy,
            onPressed: _cancelAndFile,
          ),
          const SizedBox(height: 6),
          TextButton(
            style: quiet,
            onPressed: _busy ? null : _done,
            child: Text(l.sendLeaveIt),
          ),
        ] else if (_sendFailed && _nothingStored && !_toService) ...[
          // Nothing is held, so a file is the one payment.
          BusyButton(
            kit: true,
            label: l.sendPayWithFile,
            onPressed: _busy ? null : _toFileRoute,
          ),
          const SizedBox(height: 6),
          TextButton(
            style: quiet,
            onPressed: _busy ? null : _done,
            child: TrustId(TrustIds.commonDone, child: Text(l.commonDone)),
          ),
        ] else if (_sendFailed)
          BusyButton(kit: true, semanticsId: TrustIds.commonDone, label: l.commonDone, onPressed: _done)
        // Their relay is down before any attempt: nothing is stored yet. Send keeps its place, as
        // the relay's check can end while a finger is on it or the send runs; the file is the
        // link below. A known service takes no file, so its review keeps Send.
        else if (relayDown && !_toService) ...[
          BusyButton(
            kit: true,
            semanticsId: TrustIds.sendConfirm,
            label: l.sendAnyway,
            busyLabel: l.sendSending,
            busy: _busy,
            sends: true,
            onPressed: canSend ? _send : null,
          ),
          const SizedBox(height: 6),
          TextButton(
            style: quiet,
            onPressed: _busy ? null : _toFileRoute,
            child: Text(l.sendPayWithFile),
          ),
        ] else ...[
          BusyButton(
            kit: true,
            semanticsId: TrustIds.sendConfirm,
            label: l.sendReviewSendButton(amount),
            busyLabel: l.sendSending,
            busy: _busy,
            sends: true,
            onPressed: canSend ? _send : null,
          ),
          const SizedBox(height: 6),
          TextButton(
            style: quiet,
            onPressed: _busy ? null : _backToAmount,
            child: TrustId(TrustIds.sendReviewEdit, child: Text(l.sendReviewEdit)),
          ),
        ],
      ],
    );
  }

  Widget _doneAction() =>
      BusyButton(kit: true, semanticsId: TrustIds.commonDone, label: context.l10n.commonDone, onPressed: _done);

  /// The contact or the pairing [sent] went to; null for a plain address.
  String? _sentName(_Sent sent) => switch (sent.pairingId) {
    final id? => _pairingNameOf(id),
    null => _contactName(sent.to.address),
  };

  /// The Sent page (HANDOFF 9, Send-4): "On its way to Tom", the payment's own steps as the
  /// payment page lists them, and what to do when it does not finish.
  List<Widget> _trackerStep(BuildContext context, _Sent sent) {
    final l = context.l10n;
    final t = context.tokens;
    final live = _liveRow(sent);
    final target = confirmationsTargetOf(ref);
    final tip = tipHeight(ref);
    final track = sendTrackerAt(live, tip, target: target);
    _sentWave = switch (track) {
      _ when live.recovering => SendWave.idle,
      SendTrack.waitingRecipient => SendWave.waiting,
      SendTrack.confirming || SendTrack.completed => SendWave.answered,
      SendTrack.notPosted || SendTrack.cancelled => SendWave.idle,
    };
    if (track == SendTrack.notPosted) {
      // Finished but not taken by the network: no way back to the form, so it cannot be
      // sent twice.
      _header(context, '', onClose: _done);
      return [NotPostedNotice(tx: live, amount: sent.amount)];
    }
    final name = _sentName(sent);
    final who = name ?? shortAddress(sent.to.address);
    final confirmations = txConfirmations(live, tip) ?? 0;
    final waiting = track == SendTrack.waitingRecipient;
    // The payment's own steps; the wallet waited on is the current step's line.
    final now = ref.read(clockProvider)();
    // Blocks that came without it read as such here too, as on the details page.
    final wait = tip == null ? BlockWait.none : ref.read(blockWatchProvider).waitOf(live, now: now, tip: tip);
    final progress = paymentProgress(
      l,
      live,
      tip,
      now: now,
      who: name,
      target: target,
      wait: wait,
      killSwitch: NetGate.killSwitch,
    );
    final unknown = name == null;
    // Over HTTP or Tor their wallet took it in the exchange itself: past cancelling, and
    // waiting only for a block.
    final delivered =
        sent.to.kind != RecipientKind.epicbox &&
        track == SendTrack.confirming &&
        _onItsWay(live) &&
        confirmations == 0;
    final declined = track == SendTrack.cancelled && receiverDeclined(live);
    final cancelled = track == SendTrack.cancelled;
    // What its row says of it stands in for the steps.
    final unsent = live.recovering || waiting && live.canSendAgain;
    // An Epicbox send waits for their wallet's answer through the relay: the app must still
    // be running to take it (send_wait.dart).
    final keepOpen = waiting && !unsent && awaitsAnswer(live, now);
    final noteText = _noteText;
    _header(context, '', onClose: _done);
    return [
      if (cancelled) ...[
        const SizedBox(height: 22),
        const Center(child: KitResultMark(ok: false)),
        const SizedBox(height: 28),
      ] else ...[
        Center(child: SendMark(key: _sentMark, posting: live.posting)),
        const SizedBox(height: 14),
      ],
      Semantics(
        header: true,
        liveRegion: true,
        child: Text(
          declined
              ? l.txStatusReceiverDeclined
              : cancelled
              ? l.sendTrackCancelled
              : unsent
              ? txStatusLabel(l, live, tip, target: target, now: now)
              : l.phoneSendOnItsWayTo(who),
          textAlign: TextAlign.center,
          // The waves pass behind it.
          style: KitType.pageTitle.copyWith(
            fontSize: 26,
            letterSpacing: -0.52,
            color: t.text,
            shadows: [Shadow(color: t.bg, blurRadius: 10), Shadow(color: t.bg, blurRadius: 22)],
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        declined
            ? l.txDetailsReceiverDeclined
            : metaLine([epicText(l, sent.amount), if (noteText.isNotEmpty) noteText]),
        textAlign: TextAlign.center,
        style: (declined ? KitType.body : KitType.address.copyWith(fontSize: 17)).copyWith(color: t.dim),
      ),
      const SizedBox(height: 32),
      if (delivered) ...[
        Semantics(
          liveRegion: true,
          child: Text(l.sendDeliveredWaitingBlock, style: KitType.rowTitle.copyWith(color: t.text)),
        ),
        const SizedBox(height: 12),
      ],
      if (unsent) ...[
        Text(txExplanation(l, live, tip, now: now, target: target), style: KitType.rowTitle.copyWith(color: t.text)),
        const SizedBox(height: 12),
      ],
      if (keepOpen) ...[
        Semantics(
          liveRegion: true,
          child: Text(l.sendWaitingKeepOpen, style: KitType.rowTitle.copyWith(color: t.text)),
        ),
        const SizedBox(height: 12),
      ],
      if (!cancelled && progress != null) KitSteps(steps: progress.steps, margin: EdgeInsets.zero),
      if (sent.changedFee case final fee?) ...[
        const SizedBox(height: 12),
        Text(
          l.sendResultFeeChanged(epicText(l, fee), epicText(l, sent.reviewedFee!)),
          style: KitType.rowSub.copyWith(color: t.dim),
        ),
      ],
      if (!sent.noteSaved) ...[
        const SizedBox(height: 12),
        Text(l.sendResultNoteNotSaved, style: KitType.rowSub.copyWith(color: t.dim)),
      ],
      if (waiting || unknown) ...[
        const SizedBox(height: 12),
        KitGroup(
          margin: EdgeInsets.zero,
          dividerInset: Kit.dividerInsetPlain,
          children: [
            // Send-4-Sent: this row's title is regular weight.
            if (waiting) KitRow(title: l.sendTrackIfNot, titleStyle: const TextStyle(fontWeight: FontWeight.w400), chevron: true, onTap: () => _ifNotSheet(context), semanticsId: TrustIds.sendTrackIfNot),
            if (unknown)
              KitRow(
                title: l.phoneSendAddContact,
                leading: KitIconWell(KitIcons.add, color: t.accentText),
                chevron: true,
                onTap: () => _saveContact(sent.to.address),
                semanticsId: TrustIds.sendTrackAddContact,
              ),
          ],
        ),
      ],
    ];
  }

  /// "If it takes longer": the payment is cancelled by itself after a while, and the help
  /// topic says more.
  Future<void> _ifNotSheet(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return showKitSheet<void>(
      context: context,
      builder: (sheet) => KitSheet(
        title: l.sendTrackIfNot,
        primaryLabel: l.sendHelp,
        onPrimary: () {
          Navigator.of(sheet).pop();
          openHelp(context, HelpId.send);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(l.sendResultAutoCancel(sendTtlDays), style: KitType.body.copyWith(color: t.dim)),
        ),
      ),
    );
  }

  /// `.btn.ghost` at the frames' 44: dim text, weight 500, no ground.
  ButtonStyle _ghostStyle(BuildContext context) => TextButton.styleFrom(
    foregroundColor: context.tokens.dim,
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    minimumSize: const Size.fromHeight(44),
    textStyle: KitType.button.copyWith(fontWeight: FontWeight.w500),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Kit.rButton)),
  );

  /// The way to the payment's own page, and Close.
  Widget _sentAction(_Sent sent) => _doneWithPayment(sent.tx.key);

  /// The same for the file or QR payment once it is posted; before that, Done.
  Widget _fileSentAction(TxEntry? posted) =>
      posted == null || isStuck(posted) ? _doneAction() : _doneWithPayment(posted.key);

  /// "View payment", then Close, as on a received payment. "View payment" carries the sign of the
  /// sent page's move ([SentMoveCue]), since the move goes where that button goes.
  Widget _doneWithPayment(String txKey) {
    final l = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SentMoveCue(
          move: _move,
          color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.14),
          radius: Kit.rButton,
          child: BusyButton(
            kit: true,
            semanticsId: TrustIds.sendViewpayment,
            label: l.phoneSendViewPayment,
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (_) => TxDetailsScreen(txKey: txKey)),
            ),
          ),
        ),
        const SizedBox(height: 6),
        TextButton(
          style: _ghostStyle(context),
          onPressed: _done,
          child: TrustId(TrustIds.commonDone, child: Text(l.commonClose)),
        ),
      ],
    );
  }

  List<Widget> _fileAmountStep(BuildContext context) {
    final l = context.l10n;
    return [
      _header(
        context,
        _viaQr ? MethodIcons.fullName(l, MethodKind.directQr) : l.sendFileTitle,
        onBack: _toRecipient,
        // The file way has its own help; the QR way keeps the "How it works".
        onHelp: _viaQr ? null : () => showFileExchangeHelp(context, role: FileExchangeRole.sender),
      ),
      // The strip that says what the way means; no method selector: the back arrow goes to
      // the recipient, whose field picks the method.
      ..._sealChoice(context),
      ..._amountBody(context, file: true),
      const SizedBox(height: 12),
      CancelNote(
        text: _viaQr ? l.sendCancelRuleQr : l.sendCancelRuleFile,
        anchor: HelpAnchor.sending,
      ),
    ];
  }

  Widget _fileAmountAction() => _amountKeys(
    context,
    button: KitButton(
      label: _viaQr ? context.l10n.sendMakeQr : context.l10n.sendMakeFile,
      busy: _estimating,
      onPressed: _fileReady && !_busy ? _createFile : null,
    ),
  );

  /// The file and QR ways' steps, the payment's own five as its detail lists them:
  /// waiting for the reply ([at] 1), or, once [posted], where that payment stands.
  Widget _fileSteps(
    BuildContext context,
    int at,
    BigInt amount, {
    TxEntry? posted,
  }) {
    final l = context.l10n;
    final target = confirmationsTargetOf(ref);
    final tip = tipHeight(ref);
    return RoundSteps(
      current: KitHexagon(
        size: 24,
        busy: posted?.posting ?? false,
        sides: posted == null ? 0 : sentSides(posted, tip, target: target),
      ),
      steps: switch (posted) {
        final tx? => txTimeline(l, tx, tip, target: target) ?? sendSteps(l, at),
        null => sendSteps(
          l,
          at,
          // The QR way has no file: its reply is a code.
          waiting: _viaQr ? l.pairAwaitReplyTitle : l.sendFileWaitingReply,
          held: l.sendFileOnHold(epicText(l, amount)),
        ),
      },
    );
  }

  List<Widget> _fileMadeStep(BuildContext context, Slate slate) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final t = context.tokens;
    final name = sendFileName(slate.slateId);
    if (_viaQr) {
      // The code has its own screen; this step is where the send waits for the reply.
      return [
        // Finished from the header: Scan their reply stays the one primary at the foot.
        _header(context, MethodIcons.fullName(l, MethodKind.directQr), onClose: _done),
        _fileSteps(context, 1, _parsedAmount ?? BigInt.zero),
        Semantics(
          liveRegion: true,
          child: Text(
            l.sendQrHint,
            style: theme.textTheme.bodyMedium?.copyWith(color: t.dim),
          ),
        ),
        const SizedBox(height: 12),
        // Second to the primary at the foot (Scan their reply); Done is in the header.
        OutlinedButton.icon(
          key: sendShowQrKey,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          icon: const Icon(Icons.qr_code_2),
          label: Text(l.qrShow),
          onPressed: _busy ? null : () => _showQr(slate),
        ),
      ];
    }
    final sealed = _sealedText;
    final sealedFor = _sealedFor;
    if (sealed != null && sealedFor != null) {
      return _sealedFileStep(context, slate, sealed, sealedFor);
    }
    final amountText = epicExact(l, _parsedAmount ?? BigInt.zero);
    // What waits for the reply is the amount and its fee, as the frame writes it (12.508).
    final estimate = _estimate;
    final heldText = estimate != null && estimate.amount == _parsedAmount
        ? epicExact(l, estimate.amount + estimate.fee)
        : amountText;
    return [
      // Back leaves, as on the frame; Share file is the one primary until the file is handed
      // over, then Open their reply (a row, not a foot button) is the way on.
      _header(
        context,
        l.sendPayByFile,
        onBack: _done,
        strip: KitStepStrip(labels: [l.phoneStepPayFileSend, l.phoneStepPayFileReply, l.commonDone], current: _fileHandedOver ? 1 : 0),
      ),
      // The body's own 16 above, then to the frame's 22 under the strip.
      const SizedBox(height: 8),
      KitHeroAmount(amount: epicFor(l, _parsedAmount ?? BigInt.zero, surface: AmountSurface.exact, unit: false), unit: epicUnit),
      const SizedBox(height: 28),
      FileCard(
        title: l.phoneFilePayCard,
        sub: l.phoneFileMadeSub(amountText, fileMadeTime(context, _fileMadeAt ??= ref.read(clockProvider)())),
      ),
      const SizedBox(height: 12),
      SlateFileButtons(
        name: name,
        json: slate.json,
        primary: !_fileHandedOver,
        framed: true,
        saveApart: true,
        hint: FileInfoLine(l.phoneFileSendHint),
        onHandedOver: () {
          if (!_fileHandedOver) setState(() => _fileHandedOver = true);
        },
      ),
      const SizedBox(height: 26),
      FileNextLabel(l.phoneFileWhenReply),
      KitGroup(
        margin: EdgeInsets.zero,
        children: [
          KitRow(
            key: sendOpenReplyKey,
            title: l.phoneStepPayFileReply,
            subtitle: l.phoneFileOpenReplySub,
            leading: const KitIconWell(KitIcons.fileUp, iconSize: 20),
            chevron: true,
            semanticsId: TrustIds.fileReply,
            onTap: _busy || _postBlock != NetBlock.none ? null : _openReply,
          ),
        ],
      ),
      // `.note`: 8 under the group.
      const SizedBox(height: 8),
      FileInfoLine(l.phoneFileHeld(heldText), bare: true),
      // Save to device under the frame's last line: its frame has no room above.
      SlateFileButtons(name: name, json: slate.json, framed: true, saveOnly: true),
      const SizedBox(height: 8),
      // The text itself is a detail for those who copy it by hand.
      ExpansionTile(
        tilePadding: EdgeInsets.zero,
        shape: const Border(),
        title: Text(l.sendCopyPasteInstead, style: theme.textTheme.bodyMedium),
        children: [
          SlateBox(title: l.sendSlateBoxTitle, json: slate.json),
          const SizedBox(height: 16),
          SlateInput(
            key: sendReplyFieldKey,
            controller: _response,
            label: l.sendPasteResponseLabel,
          ),
          const SizedBox(height: 16),
          BusyButton(
            label: l.slateFinishPayment,
            busy: _busy,
            onPressed: _postBlock != NetBlock.none ? null : _finalizePasted,
          ),
          const SizedBox(height: 8),
        ],
      ),
      const SizedBox(height: 8),
      // The frame ends on the one danger action: the payment is held until a reply comes.
      KitButton(
        key: sendCancelPaymentKey,
        label: l.sendCancelPayment,
        kind: KitButtonKind.danger,
        semanticsId: TrustIds.fileCancel,
        busy: _busy,
        onPressed: _busy ? null : _cancelFile,
      ),
    ];
  }

  /// The file route to a paired contact: "Sealed for Anna"; after a plain file
  /// went to it, "Seal this file?" with Sealed preselected; and after 90 days without a sealed
  /// message from it, a hint that offers Send plain.
  List<Widget> _sealChoice(BuildContext context) {
    final target = _fileSealTarget();
    if (target == null) return const [];
    final l = context.l10n;
    final name = pairingName(target, ref.watch(contactsProvider).value ?? const <Contact>[]);
    final quiet = sealQuiet(target, DateTime.now());
    final degraded = target.seal == SealMode.degraded;
    return [
      if (degraded)
        PairCard(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.sendSealOrPlainTitle, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(l.sendSealOrPlainBody(name), style: TextStyle(color: context.tokens.dim)),
                ],
              ),
            ),
            // The rows are list tiles: they paint their ink on a Material, not on the card's box.
            RadioGroup<bool>(
              groupValue: _filePlain,
              onChanged: (v) => setState(() => _filePlain = v ?? false),
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  children: [
                    RadioRow<bool>(
                      key: sendSealedOptionKey,
                      value: false,
                      title: l.sendSealedOption,
                      subtitle: l.sendSealedOptionHint(name),
                    ),
                    RadioRow<bool>(
                      key: sendPlainOptionKey,
                      value: true,
                      title: l.sendPlainOption,
                      subtitle: l.sendPlainOptionHint,
                    ),
                  ],
                ),
              ),
            ),
          ],
        )
      else
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _filePlain ? EBadge(l.sendPlainOption) : SealedBadge(name: name),
        ),
      // The chooser asks the same question already.
      if (quiet && !_filePlain && !degraded) ...[
        const SizedBox(height: 8),
        PairEdgeNotice(
          tone: BadgeTone.info,
          title: l.sendNotHeardTitle(name),
          body: l.sendNotHeardBody(name),
          actions: [
            TextButton(
              key: sendPlainShortKey,
              onPressed: () => setState(() => _filePlain = true),
              child: Text(l.sendPlainShort),
            ),
          ],
        ),
      ],
      const SizedBox(height: 12),
    ];
  }

  /// The file sealed for [r]: the lock tile, "Sealed for Anna", the file and the
  /// amount, Save file and Share.
  List<Widget> _sealedFileStep(BuildContext context, Slate slate, String sealed, PairingRecord r) {
    final l = context.l10n;
    final t = context.tokens;
    final theme = Theme.of(context);
    final name = pairingName(r, ref.watch(contactsProvider).value ?? const <Contact>[]);
    final file = sealedFileName(slate.slateId, text: sealed);
    return [
      _header(context, l.sendFileTitle, onClose: _done),
      _fileSteps(context, 1, _parsedAmount ?? BigInt.zero),
      Row(
        children: [
          GlyphTile(size: 48, child: Icon(EpicGlyphs.sealed, color: t.accentText)),
          const SizedBox(width: 12),
          Expanded(child: Text(l.sendSealedTitle(name), style: theme.textTheme.titleMedium)),
        ],
      ),
      const SizedBox(height: 8),
      Text(l.sendSealedBody(name), style: theme.textTheme.bodyMedium?.copyWith(color: t.dim)),
      const SizedBox(height: 12),
      PairCard(
        children: [
          ListTile(title: Text(file, style: TextStyle(fontFamily: t.monoFamily)), leading: const Icon(Icons.description_outlined)),
          ListTile(title: Text(epicText(l, _parsedAmount ?? BigInt.zero)), leading: const Icon(Icons.north_east)),
        ],
      ),
      const SizedBox(height: 12),
      SlateFileButtons(name: file, json: sealed),
      const SizedBox(height: 8),
      TextButton(
        style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        onPressed: _done,
        child: TrustId(TrustIds.commonDone, child: Text(l.commonDone)),
      ),
    ];
  }

  /// The foot of the file-made step. The plain file route has none: Open their reply is a row
  /// on the page.
  Widget? _openReplyAction() {
    final l = context.l10n;
    final off = _busy || _postBlock != NetBlock.none;
    if (!_viaQr && !(_sealedText != null && _sealedFor != null)) return null;
    if (_viaQr) {
      return KitButton(
        key: sendScanReplyKey,
        icon: KitIcons.scan,
        label: l.qrScanReply,
        semanticsId: TrustIds.fileReply,
        onPressed: off || !offersQrPayment(ref) ? null : _scanReply,
      );
    }
    // Quiet until the file is saved or shared, then the primary.
    return KitButton(
      key: sendOpenReplyKey,
      label: l.sendOpenReply,
      kind: _fileHandedOver ? KitButtonKind.gold : KitButtonKind.quiet,
      semanticsId: TrustIds.fileReply,
      onPressed: off ? null : _openReply,
    );
  }

  List<Widget> _fileSentStep(BuildContext context) {
    final l = context.l10n;
    final posted = _fileRow(ref.watch(homeProvider).value?.transactions);
    if (posted != null && isStuck(posted)) {
      return [NotPostedNotice(tx: posted, amount: _parsedAmount ?? txAmount(posted).amount)];
    }
    return [
      _header(context, _viaQr ? MethodIcons.fullName(l, MethodKind.directQr) : l.sendFileTitle, onClose: _done),
      if (posted != null && (posted.recovering || posted.status == TxStatus.cancelled))
        Text(recoveryLine(l, posted.recovery) ?? txStatusLabel(l, posted, tipHeight(ref)), style: KitType.rowTitle.copyWith(color: context.tokens.text))
      else
        _fileSteps(context, 3, _parsedAmount ?? BigInt.zero, posted: posted),
    ];
  }
}

/// The recipient as a person: their name or "New recipient", and the address with the ends
/// of its key strong and the middle dim, for checking with them. [onSave] offers to save a
/// new one as a contact.
class RecipientCard extends StatelessWidget {
  const RecipientCard({
    super.key,
    required this.address,
    this.name,
    this.onSave,
    this.host,
  });

  final String address;
  final String? name;
  final VoidCallback? onSave;

  /// The host of a Direct address that came from a code, on its own line above the address,
  /// so the place the payment goes is plain to see.
  final String? host;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final t = context.tokens;
    final name = this.name;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      decoration: BoxDecoration(
        color: t.surface,
        border: Border.all(color: t.line),
        borderRadius: BorderRadius.circular(t.radiusSmall),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Initial(name: name),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name ?? l.sendNewRecipient,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: t.text,
                            ),
                          ),
                        ),
                        if (torBuilt && isOnionAddress(address)) ...[
                          const SizedBox(width: 8),
                          const _TorPill(),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (host case final host?) ...[
                      Text(
                        l.sendDirectHost,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: t.dim,
                        ),
                      ),
                      HostText(host, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                    ],
                    AddressEnds(address: address),
                  ],
                ),
              ),
            ],
          ),
          if (onSave != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: InlineTextButton(
                icon: const Icon(Icons.person_add_alt, size: 18),
                onPressed: onSave,
                child: Text(l.sendSaveContact),
              ),
            )
          else
            const SizedBox(height: 4),
        ],
      ),
    );
  }
}

/// The address is an onion address, `<56 characters>.onion`, as [parseRecipient] gives it.
bool isOnionAddress(String address) => address.toLowerCase().endsWith('.onion');

/// An address on the recipient card: [MarkedAddress] at the card's small size.
class AddressEnds extends StatelessWidget {
  const AddressEnds({super.key, required this.address});

  final String address;

  @override
  Widget build(BuildContext context) => MarkedAddress(
    address,
    style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.45),
  );
}

/// Under To while Tor is on but not connected, for a payment that goes over it: "Tor is not
/// connected." with Retry. Nothing falls back to the clearnet. An onion with Tor off needs no
/// notice (Tor starts on the tap), and plain http with Tor on is a hold of its own.
class _TorNotice extends ConsumerWidget {
  const _TorNotice({required this.way});

  final TorWay way;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    // Without Tor in the app the address's own error says so.
    if (!torBuilt || way != TorWay.blocked) return const SizedBox.shrink();
    // Offline: Tor never runs there; the form's Offline line gives the reason.
    if (watchNetBlock(context, ref).byMode) return const SizedBox.shrink();
    final tor = ref.read(phoneTorProvider.notifier);
    return Semantics(
      key: sendTorNoticeKey,
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, end: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 18, color: t.risk),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(l.torNotConnectedNotice, style: Theme.of(context).textTheme.bodyMedium),
                  ),
                ],
              ),
            ),
            // Retry only: turning Tor off is never the fix an error offers.
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
              onPressed: tor.retry,
              child: Text(l.commonRetry),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Over Tor" beside a recipient whose address is an onion: the payment always goes over Tor.
class _TorPill extends StatelessWidget {
  const _TorPill();

  @override
  Widget build(BuildContext context) =>
      EBadge.tor(context.l10n.sendOverTor, way: TorWay.overTor);
}

/// The contact's avatar ([PairAvatar], as in Contacts and on the contact page), or a person
/// in the same tile for a new recipient.
/// The trust id of a key of the amount keypad (digits, [KitKey.point], [KitKey.delete]).
String? sendKeyId(String key) => switch (key) {
  '0' => TrustIds.sendKey0,
  '1' => TrustIds.sendKey1,
  '2' => TrustIds.sendKey2,
  '3' => TrustIds.sendKey3,
  '4' => TrustIds.sendKey4,
  '5' => TrustIds.sendKey5,
  '6' => TrustIds.sendKey6,
  '7' => TrustIds.sendKey7,
  '8' => TrustIds.sendKey8,
  '9' => TrustIds.sendKey9,
  KitKey.point => TrustIds.sendKeyPoint,
  KitKey.delete => TrustIds.sendKeyDelete,
  _ => null,
};

class _Initial extends StatelessWidget {
  const _Initial({this.name});

  final String? name;
  static const double size = 40;

  @override
  Widget build(BuildContext context) {
    final name = this.name;
    // Brackets, punctuation and emoji never show: a name without letters gets the person.
    final named = name != null && nameInitials(name, phone: true).isNotEmpty;
    return ExcludeSemantics(
      child: named
          ? PairAvatar(name: name, size: size)
          : GlyphTile(size: size, child: Icon(Icons.person_outline, size: size / 2, color: context.tokens.dim)),
    );
  }
}

/// The body of a step of the flow (wallet.css `.field` to `.foot`): the steps' own 16 beside
/// the content, the first 14 under the bar, and the button at the foot with no rule above it,
/// 6 from the notes over it, clear of the keyboard and the home bar.
class _FlowBody extends StatelessWidget {
  const _FlowBody({super.key, required this.children, this.bottom, this.lane = false});

  final List<Widget> children;
  final Widget? bottom;

  /// A passing card shows above [bottom] and takes its room from the list over it, so the
  /// footer (the amount's keypad) stays where it is. Else the card shows under the bar.
  final bool lane;

  @override
  Widget build(BuildContext context) {
    final bottom = this.bottom;
    // A keypad step on a wide window stands together in the middle: the list is as high as its
    // content, so the keys follow the amount and not the foot of a tall screen. Where the two
    // do not fit, the list scrolls over the keys as on a phone.
    final together = lane && WidthClass.of(context) != WidthClass.compact;
    final list = ListView(
      shrinkWrap: together,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      children: [...children, const NoticeSlack()],
    );
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          // One Column whether or not a footer follows: the list keeps its place in the tree, so
          // a text field in it keeps its focus and the keyboard when the footer appears (an
          // address typed by hand turns valid and the way on shows).
          child: Column(
            mainAxisSize: together ? MainAxisSize.min : MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              together ? Flexible(child: list) : Expanded(child: list),
              if (lane) const NoticeLane(gap: 0, hold: false),
              if (bottom != null) Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: bottom),
            ],
          ),
        ),
      ),
    );
  }
}

/// One person or address in the Who lists: the name where known, else the short address, a
/// round avatar before it, a chevron after.
class _WhoRow extends StatelessWidget {
  const _WhoRow({required this.address, this.name, this.subtitle, required this.onTap, this.ownServer});

  final String address;
  final String? name;

  /// Words in place of the short address (a contact paid through its pairing, "Not saved").
  final String? subtitle;
  final VoidCallback onTap;

  /// The wallet's own relay, which a row leaves out of the address.
  final String? ownServer;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // `.rt .mono`: 12.5 under a name; the title of a row with no name is the address, 14.
    final mono = KitType.address.copyWith(color: t.dim, fontSize: 12.5);
    return KitRow(
      leading: name == null ? const KitAvatar(icon: KitIcons.contact, neutral: true) : KitAvatar(initials: nameInitials(name!, phone: true)),
      title: name ?? shortAddress(address, ownServer: ownServer),
      titleStyle: name == null ? KitType.address.copyWith(fontSize: 14) : null,
      subtitle: subtitle,
      subtitleWidget: name != null && subtitle == null ? ShortAddressText(address, style: mono, ownServer: ownServer) : null,
      chevron: true,
      onTap: onTap,
      semanticsId: TrustIds.sendRecent,
    );
  }
}

/// The review's checks of [SendPreflight] as one quiet line: "Ready to send" when they
/// pass, else the one that matters most. Only the node blocks. Over Tor ([tor] given) the
/// line says what tor is doing instead of the epicbox checks: it connects when Send is
/// tapped, then reaches the other wallet, which can take a while.
class _ReadyLine extends ConsumerWidget {
  const _ReadyLine({
    required this.checks,
    required this.sending,
    required this.failed,
    this.tor,
    this.http = false,
    this.way = TorWay.clearnet,
    this.viaMailbox = false,
    this.ready,
  });

  /// Shown in place of the "Ready to send" line when the checks pass (Send-3's hint).
  final Widget? ready;

  /// The payment goes through a contact's mailbox: the Epicbox listener is not part of it, so
  /// its being down is not worth a line.
  final bool viaMailbox;

  /// How the payment's connection goes with the Tor switch as it is.
  final TorWay way;

  /// The payment goes straight to a wallet URL: no epicbox checks, and its own words while
  /// it is under way.
  final bool http;

  final SendPreflight checks;

  /// The send runs; with a relay that hangs it can take a quarter of a minute.
  final bool sending;

  /// What a send that failed at their relay left behind, in words; null when none failed.
  final String? failed;

  /// Tor's state when the payment goes over Tor; null for an epicbox payment.
  final PhoneTorState? tor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final theme = Theme.of(context);
    final relayDown = checks.relayOutcome == CheckOutcome.failed;
    final failed = this.failed;
    final spinner = MediaQuery.disableAnimationsOf(context)
        ? Icon(Icons.hourglass_empty, size: 18, color: t.dim)
        : const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          );
    // While the send runs the button turns (BusyButton), as every busy button in the app does:
    // the line keeps its words beside a still glyph, so one thing moves at a time.
    final still = Icon(Icons.hourglass_empty, size: 18, color: t.dim);
    // Not the relay's check: it does not hold Send.
    final running = checks.node == CheckOutcome.running;
    final tor = this.tor;
    final ready = this.ready;
    void retryNode() => ref.invalidate(sendNodeCheckProvider);
    void retryTor() => ref.read(phoneTorProvider.notifier).retry();
    // What stops or warns the send is a notice in the sheet, as the review's other warnings;
    // the rest is the line's quiet status. Checked in the line's own order.
    final blocked = ref.watch(walletStatusProvider.select((s) => s.epicbox)) == EpicboxState.blocked;
    List<Widget> retryButton(VoidCallback run) => [TextButton(onPressed: run, child: Text(l.commonRetry))];
    final (NoticeLevel, String, List<Widget>)? warning = switch (()) {
      _ when sending => null,
      _ when failed != null => (NoticeLevel.warning, failed, const []),
      _ when checks.node == CheckOutcome.failed => (NoticeLevel.error, l.sendNodeDown, retryButton(retryNode)),
      _ when relayDown => (NoticeLevel.warning, l.sendRelayDown(checks.relay?.label ?? ''), const []),
      _ when running || way == TorWay.wait => null,
      _ when way == TorWay.blocked => (NoticeLevel.error, l.torNotConnectedNotice, retryButton(retryTor)),
      _ when tor != null || http => null,
      _ when checks.listener == CheckOutcome.failed && !viaMailbox => (
        NoticeLevel.warning,
        epicboxDownText(l, ref.watch(walletConfigProvider), blocked: blocked),
        epicboxDownActions(context, ref, blocked: blocked, onRetry: blocked ? null : () => ref.read(listenerProvider.notifier).restart()),
      ),
      _ => null,
    };
    if (warning case (final level, final text, final actions)) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: Kit.gutter),
        child: InlineNotice(
          level: level,
          text: text,
          liveRegion: true,
          actions: actions,
        ),
      );
    }
    final (
      Widget icon,
      String text,
      Color color,
      VoidCallback? retry,
    ) = switch (()) {
      _ when sending && tor != null => (
        still,
        tor.canSend ? l.sendTorReaching : l.torStateStarting(tor.progress ?? 0),
        t.dim,
        null,
      ),
      _ when sending && http => (still, l.sendHttpReaching, t.dim, null),
      _ when sending => (still, l.sendSending, t.dim, null),
      // A still icon under reduced motion, where a spinner would be an animation.
      _ when running => (spinner, l.sendChecking, t.dim, null),
      _ when way == TorWay.wait => (spinner, l.torWaiting, t.dim, null),
      // An onion with Tor off: Tor starts on the tap (the Tor row says so).
      _ when tor != null => (
        Icon(Icons.check, size: 18, color: t.ok),
        l.sendTorReady,
        t.dim,
        null,
      ),
      _ when http && ready != null => (const SizedBox.shrink(), '', t.dim, null),
      _ when http => (
        Icon(Icons.check, size: 18, color: t.ok),
        l.sendReady,
        t.dim,
        null,
      ),
      _ when ready != null => (const SizedBox.shrink(), '', t.dim, null),
      _ => (Icon(Icons.check, size: 18, color: t.ok), l.sendReady, t.dim, null),
    };
    if (text.isEmpty && ready != null) return Semantics(liveRegion: true, child: ready);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Semantics(
      liveRegion: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            ExcludeSemantics(
              child: SizedBox(width: 20, child: Center(child: icon)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(color: color),
              ),
            ),
            if (retry != null)
              TextButton(onPressed: retry, child: Text(l.commonRetry)),
          ],
        ),
      ),
    ),
    );
  }
}
