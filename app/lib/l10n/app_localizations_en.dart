// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'BT Wallet';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get noticeLevelInfo => 'Information';

  @override
  String get noticeLevelSuccess => 'Done';

  @override
  String get noticeLevelWarning => 'Warning';

  @override
  String get noticeLevelError => 'Error';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonDone => 'Done';

  @override
  String get commonError => 'Error';

  @override
  String get commonOk => 'OK';

  @override
  String get commonPaste => 'Paste';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonSave => 'Save';

  @override
  String get commonShare => 'Share';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get slateCopyTooltip => 'Copy payment text';

  @override
  String get slatePastedTitle => 'Pasted payment';

  @override
  String get slateCopyReply => 'Copy response';

  @override
  String get biometricPromptTitle => 'Unlock wallet';

  @override
  String get biometricPromptSubtitle => 'Confirm with fingerprint or face';

  @override
  String get biometricPromptUsePin => 'Use PIN';

  @override
  String get amountEnterExample => 'Enter an amount such as 1.5';

  @override
  String amountTooManyDecimals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'At most $count decimal places',
      one: 'At most 1 decimal place',
      zero: 'Whole numbers only',
    );
    return '$_temp0';
  }

  @override
  String dateWithTime(String date, String time) {
    return '$date, $time';
  }

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get txMiningReward => 'Mining reward';

  @override
  String get txRestoredFunds => 'Restored';

  @override
  String txSpokenLabelled(String label, String row) {
    return '$label, $row';
  }

  @override
  String get txLabel => 'Label';

  @override
  String get txLabelAdd => 'Add label';

  @override
  String get txLabelEdit => 'Edit label';

  @override
  String get txLabelHint => 'Add label';

  @override
  String get txLabelAddedNotice => 'Label added';

  @override
  String get txLabelSavedNotice => 'Label saved';

  @override
  String get txLabelRemovedNotice => 'Label removed';

  @override
  String get txEditAdd => 'Add details';

  @override
  String get txEditEdit => 'Edit details';

  @override
  String get txEditFrom => 'From';

  @override
  String get txEditFromHint => 'Address';

  @override
  String get txEditFromHelper => 'Not verified. For the records only.';

  @override
  String get txMethodUnknown => 'Unknown';

  @override
  String get txManualTag => 'Added by you';

  @override
  String txManualTip(String date) {
    return 'Added by you on $date. Not from the chain.';
  }

  @override
  String get txManualTipNoDate => 'Added by you. Not from the chain.';

  @override
  String txManualTipFrom(String date) {
    return 'Added by you on $date. Not from the chain, not verified.';
  }

  @override
  String get txManualTipFromNoDate =>
      'Added by you. Not from the chain, not verified.';

  @override
  String get txEditAddedNotice => 'Details added';

  @override
  String get txEditSavedNotice => 'Details saved';

  @override
  String get txEditRemovedNotice => 'Details removed';

  @override
  String get histConflictTitle => 'Details differ';

  @override
  String histConflictLead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'The file has different details for $n payments. The current details stay; pick the file’s to replace them.',
      one: 'The file has different details for 1 payment. The current details stay; pick the file’s to replace them.',
    );
    return '$_temp0';
  }

  @override
  String get histConflictMine => 'Current';

  @override
  String get histConflictBackup => 'File';

  @override
  String get histConflictKeepAll => 'Keep all current';

  @override
  String get histConflictImport => 'Import';

  @override
  String get histConflictEmpty => 'empty';

  @override
  String histImportedReplaced(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n details replaced, the rest kept.',
      one: '1 detail replaced, the rest kept.',
    );
    return '$_temp0';
  }

  @override
  String get txOutgoingPayment => 'Outgoing payment';

  @override
  String get txIncomingPayment => 'Incoming payment';

  @override
  String get txStatusWaitingRecipient => 'Waiting for recipient';

  @override
  String get txStatusWaitingSender => 'Waiting for sender';

  @override
  String get txStatusSenderPosted => 'Sender says posted';

  @override
  String get txStatusRequesterPosted => 'Requester says posted';

  @override
  String txStatusConfirming(int count, int target) {
    return 'Confirming $count/$target';
  }

  @override
  String get txStatusCompleted => 'Completed';

  @override
  String get txStatusCancelled => 'Cancelled';

  @override
  String get txStatusFromBackup => 'Imported';

  @override
  String get txIconCancelled => 'Cancelled';

  @override
  String get txIconIncoming => 'Incoming';

  @override
  String get txIconOutgoing => 'Outgoing';

  @override
  String get txSpokenHiddenAmount => 'a hidden amount';

  @override
  String txSpokenMiningReward(String amount) {
    return 'Mining reward of $amount';
  }

  @override
  String txSpokenRestoredFunds(String amount) {
    return 'Restored: $amount';
  }

  @override
  String txSpokenCancelledSend(String amount) {
    return 'Cancelled send of $amount';
  }

  @override
  String txSpokenCancelledSendTo(String amount, String who) {
    return 'Cancelled send of $amount to $who';
  }

  @override
  String txSpokenCancelledReceive(String amount) {
    return 'Cancelled receive of $amount';
  }

  @override
  String txSpokenCancelledReceiveFrom(String amount, String who) {
    return 'Cancelled receive of $amount from $who';
  }

  @override
  String txSpokenSending(String amount) {
    return 'Sending $amount';
  }

  @override
  String txSpokenSendingTo(String amount, String who) {
    return 'Sending $amount to $who';
  }

  @override
  String txSpokenReceiving(String amount) {
    return 'Receiving $amount';
  }

  @override
  String txSpokenReceivingFrom(String amount, String who) {
    return 'Receiving $amount from $who';
  }

  @override
  String txSpokenSent(String amount) {
    return 'Sent $amount';
  }

  @override
  String txSpokenSentTo(String amount, String who) {
    return 'Sent $amount to $who';
  }

  @override
  String txSpokenReceived(String amount) {
    return 'Received $amount';
  }

  @override
  String txSpokenReceivedFrom(String amount, String who) {
    return 'Received $amount from $who';
  }

  @override
  String txSpokenRow(String what, String status, String date) {
    return '$what, $status, $date';
  }

  @override
  String get errorInvalidMnemonic =>
      'The recovery phrase is not valid. Check each word and the word order.';

  @override
  String get errorWrongPassword => 'Wrong password.';

  @override
  String get errorWalletAlreadyExists =>
      'A wallet already exists for this network.';

  @override
  String get errorWalletNotFound => 'No wallet found for this network.';

  @override
  String get errorNodeUnreachable =>
      'Cannot reach the node. Check the node URL and the internet connection.';

  @override
  String get errorNotEnoughFunds =>
      'Not enough spendable EPIC for this amount plus the fee.';

  @override
  String get errorInvalidSlate =>
      'This payment text is not valid for this step. Check that you pasted all of it.';

  @override
  String get errorInvalidInput => 'Invalid input.';

  @override
  String get errorTransportFailed => 'Could not reach the recipient.';

  @override
  String get errorTorNotRunning => 'Tor is not connected.';

  @override
  String get errorOnionUnreachable =>
      'The recipient’s wallet was not reached over Tor.';

  @override
  String get errorChainBusy =>
      'The wallet is still busy on the other network. Wait a moment and try again, or close and reopen the app.';

  @override
  String get errorWalletBusy =>
      'The wallet is still finishing a task. Try again in a moment.';

  @override
  String get errorPaymentExpired =>
      'The answer to this payment came too late, so the payment was cancelled. Nothing was sent.';

  @override
  String get errorIo => 'Could not read or write wallet files.';

  @override
  String get errorOther => 'Wallet error.';

  @override
  String get errorScanFailed => 'The scan failed.';

  @override
  String get errorUnexpected => 'Unexpected error. Try again.';

  @override
  String get errorHistoryNotOurs =>
      'This is not a wallet data file from this app.';

  @override
  String get errorHistoryNewer =>
      'This wallet data file was made by a newer version of the app.';

  @override
  String get errorHistoryDamaged => 'This wallet data file is damaged.';

  @override
  String get errorHistoryOtherWallet =>
      'This file belongs to a different wallet. Only the wallet restored from the same recovery phrase can open it.';

  @override
  String get errorHistoryOtherNetwork =>
      'This wallet data file is from another network.';

  @override
  String get autoLockNever => 'Never';

  @override
  String get autoLockImmediately => 'Immediately';

  @override
  String autoLockAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'After $minutes minutes',
      one: 'After 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get scanStarting => 'Starting scan';

  @override
  String scanProgress(int percent) {
    return 'Scanning the chain ($percent%)';
  }

  @override
  String get scanComplete => 'Scan complete';

  @override
  String get scanResuming => 'Resuming the scan';

  @override
  String get scanResumedNotice =>
      'The scan paused while the app was in the background. It goes on from where it stopped.';

  @override
  String get languageSetting => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get currencySearchHint => 'Name or code';

  @override
  String get currencyPerEpic => '1 EPIC';

  @override
  String get currencyFavourites => 'Favourites';

  @override
  String get currencyPopular => 'Popular';

  @override
  String get currencyAll => 'All currencies';

  @override
  String get currencyCrypto => 'Cryptocurrencies';

  @override
  String get currencyMetals => 'Metals';

  @override
  String currencyFavAdd(String name) {
    return 'Add $name to favourites';
  }

  @override
  String currencyFavRemove(String name) {
    return 'Remove $name from favourites';
  }

  @override
  String get currencyNoRateNow => 'No rate now';

  @override
  String get currencyNoneFound => 'No currency found';

  @override
  String get currencyNoneFoundHint => 'Search by name or code.';

  @override
  String get currencyChange => 'Change currency';

  @override
  String get currencyChoose => 'Choose currency';

  @override
  String get currencyFavEdit => 'Edit';

  @override
  String get currencyFavAddRow => 'Add favourites';

  @override
  String currencyRowLabel(String name, String code, String price) {
    return '$name, $code, 1 EPIC = $price';
  }

  @override
  String get priceTitle => 'EPIC price';

  @override
  String get priceOpen => 'Open EPIC price';

  @override
  String priceAsOf(String time) {
    return 'As of $time';
  }

  @override
  String priceNotUpdatedSince(String time) {
    return 'Not updated since $time';
  }

  @override
  String priceNoMarketSince(String time) {
    return 'No market data since $time';
  }

  @override
  String priceRateFrom(String code, String date) {
    return '$code rate from $date';
  }

  @override
  String get priceLimitedData => 'Limited market data';

  @override
  String priceLastFrom(String date) {
    return 'Last price from $date';
  }

  @override
  String get priceNoneNow => 'No price right now';

  @override
  String priceNoRateTitle(String name) {
    return 'No rate for $name';
  }

  @override
  String get priceNoRateText => 'This currency has no rate right now.';

  @override
  String get priceNoneTitle => 'No price yet';

  @override
  String get priceNoneText => 'Prices load when the wallet is online.';

  @override
  String get priceSeg1d => '1D';

  @override
  String get priceSeg7d => '7D';

  @override
  String get priceSeg30d => '30D';

  @override
  String get priceSeg1y => '1Y';

  @override
  String get priceSegAll => 'All';

  @override
  String get priceRange24h => '24 hours';

  @override
  String get priceRange7d => '7 days';

  @override
  String get priceRange30d => '30 days';

  @override
  String get priceRange1y => '1 year';

  @override
  String get priceRangeAll => 'All time';

  @override
  String priceChangeUp(String pct, String range) {
    return 'Up $pct, $range';
  }

  @override
  String priceChangeDown(String pct, String range) {
    return 'Down $pct, $range';
  }

  @override
  String get priceBalanceValue => 'Balance value';

  @override
  String get priceHigh => 'High';

  @override
  String get priceLow => 'Low';

  @override
  String get priceVolume24h => 'Volume, 24 hours';

  @override
  String get priceMarkets => 'Markets';

  @override
  String get priceChartLoading => 'Loading chart';

  @override
  String get priceChartNone => 'Chart not available';

  @override
  String get priceChartFew => 'Not enough data for this range';

  @override
  String priceChartLabel(String range, String low, String high, String now) {
    return 'Price chart, $range. Low $low, high $high, now $now.';
  }

  @override
  String get priceTryAgain => 'Try again';

  @override
  String get pricesInfoTitle => 'Prices';

  @override
  String get pricesInfoBody =>
      'Prices are collected by BT Labs from exchanges and central banks, and signed. The wallet checks the signature and shows the time of the price it holds. An old price stays until a newer one arrives.\n\nThe wallet downloads one list for all currencies, so the server does not learn the chosen one. The chart asks for the history of the chosen currency.';

  @override
  String get currencyShowPricesOff => 'Show prices is off';

  @override
  String txDetailsWaitingTooLong(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Waiting for $days days. The Epicbox server deletes payments after 7 days, so this one can no longer complete. Cancel it to free the coins, then send again.',
      one: 'Waiting for 1 day. The Epicbox server deletes payments after 7 days, so this one can no longer complete. Cancel it to free the coins, then send again.',
    );
    return '$_temp0';
  }

  @override
  String get txDetailsWaitingEpicbox =>
      'Sent through Epicbox. Completes when the recipient’s wallet comes online; the amount stays locked until then or until cancelled.';

  @override
  String get txDetailsUnanswered =>
      'No answer for a day. The recipient’s wallet may be offline or may have refused the payment. It still completes if the wallet answers. Cancel it to free the coins.';

  @override
  String get txDetailsWaitingRecipient =>
      'Waiting for the recipient’s response file. The amount stays locked until then or until cancelled.';

  @override
  String get txDetailsWaitingSender => 'Waiting for the sender to post it.';

  @override
  String get txDetailsSenderPosted =>
      'The sender says it posted this payment. It completes when the network confirms it.';

  @override
  String get txDetailsPublished =>
      'Posted to the network. Waiting for the first confirmation.';

  @override
  String get txDetailsPosting =>
      'Posting to the network. The node has not answered yet.';

  @override
  String get txDetailsWaitingConfirmation =>
      'Waiting for the network to confirm it.';

  @override
  String txDetailsConfirmingMinutes(
    String height,
    int count,
    int target,
    int minutes,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$target confirmations',
      one: '1 confirmation',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return 'In block $height. $count of $_temp0; final in about $_temp1.';
  }

  @override
  String txDetailsConfirmingHours(
    String height,
    int count,
    int target,
    int hours,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$target confirmations',
      one: '1 confirmation',
    );
    String _temp1 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return 'In block $height. $count of $_temp0; final in about $_temp1.';
  }

  @override
  String txDetailsConfirmingDays(
    String height,
    int count,
    int target,
    int days,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$target confirmations',
      one: '1 confirmation',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'In block $height. $count of $_temp0; final in about $_temp1.';
  }

  @override
  String get txDetailsCompleted => 'Completed.';

  @override
  String txDetailsCompletedInBlock(String height) {
    return 'Completed in block $height.';
  }

  @override
  String get txDetailsCancelledReleased =>
      'The network never took it, so its coins were released. Check the recipient did not receive it before sending again.';

  @override
  String get txDetailsCancelledRecovered =>
      'Its coins were recovered to this wallet. It can no longer complete.';

  @override
  String get txDetailsRecoverCoins => 'Recover coins';

  @override
  String txDetailsRecoverFee(String fee) {
    return 'Network fee: $fee';
  }

  @override
  String get txDetailsRecoverTitle => 'Recover coins?';

  @override
  String get txDetailsRecoverBody =>
      'This sends the payment’s coins back to this wallet. The payment may still complete first. If it does, it shows as paid.';

  @override
  String get txDetailsRecoverStarted =>
      'Recovering coins. The payment is cancelled once the network confirms it.';

  @override
  String get txDetailsRecoveryWaiting =>
      'Recovering coins. Waiting for the network.';

  @override
  String txDetailsRecoveryConfirming(int count, int needed) {
    return 'Recovering coins: $count of $needed confirmations';
  }

  @override
  String get txDetailsRecoveryFailed =>
      'The coins were not recovered. The payment is as it was.';

  @override
  String get txDetailsCancelledNotOnChain =>
      'It did not reach the network in time and was cancelled. Check the recipient did not receive it before sending again.';

  @override
  String get txDetailsCancelledUnanswered =>
      'The coins are back in the balance. The recipient did not answer in time.';

  @override
  String get txDetailsCancelledLateAnswer =>
      'The coins are back in the balance. The recipient answered after the time limit.';

  @override
  String get txDetailsCancelledRefused =>
      'The coins are back in the balance. The network did not accept the payment before it expired.';

  @override
  String get txDetailsReorgReopened =>
      'Confirming again: a recent block was replaced.';

  @override
  String get txDetailsReorgRecent =>
      'Still on its way. The network replaced a recent block.';

  @override
  String get txDetailsCancelledReorged =>
      'Not sent: the network replaced a recent block and the coins for this payment did not come back. Your balance has been corrected.';

  @override
  String get txDetailsDelivery => 'Delivery';

  @override
  String get txDeliveryWaiting => 'Waiting to be sent';

  @override
  String get txDeliveryUncertain => 'Sent, may not have arrived';

  @override
  String get txDetailsNodeReply => 'Node’s answer';

  @override
  String txDetailsNodeAnswer(String answer, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
    );
    return '$answer · $_temp0';
  }

  @override
  String get txDetailsNodeText => 'Node’s message';

  @override
  String get txNodeAccepted => 'Accepted';

  @override
  String get txNodeRefused => 'Refused';

  @override
  String get txNodeUnreachable => 'Not reached';

  @override
  String get txNodeOnChain => 'Already in a block';

  @override
  String get txNodeSpentInputs => 'Coins already spent';

  @override
  String get txStatusNodeBusy => 'Node busy, trying again';

  @override
  String get txDetailsNodeBusy =>
      'The node is busy and has not taken this payment yet. The wallet posts it again by itself.';

  @override
  String get txNodeChainUnread => 'Node could not read its chain';

  @override
  String get txDetailsNextTry => 'Next try at block';

  @override
  String get txDetailsCancelledUndelivered =>
      'The coins are back in the balance. The payment could not be delivered.';

  @override
  String get txDetailsCancelledIncoming =>
      'Cancelled. If the sender posts it later, it still arrives.';

  @override
  String get txStatusReceiverDeclined => 'Declined by the recipient';

  @override
  String get txDetailsReceiverDeclined =>
      'The recipient declined this payment. It was cancelled; the balance has not changed.';

  @override
  String txDetailsReceiverNote(String note) {
    return 'Recipient\'s note: “$note”';
  }

  @override
  String get invoiceOrderIdLabel => 'Order / Payment ID';

  @override
  String get txStatusSenderCancelled => 'Cancelled by the sender';

  @override
  String get txDetailsSenderCancelledWaiting =>
      'The sender cancelled this payment. The wallet clears it here after checking the network.';

  @override
  String get txDetailsSenderCancelled =>
      'The sender cancelled this payment. If it was posted before that, it still arrives.';

  @override
  String get txDetailsFromBackup =>
      'Imported from a wallet data file, where it was not finished. This wallet has no record of its own, so it cannot tell whether it completed. Nothing is locked.';

  @override
  String txDetailsCancelsAtBlock(String height) {
    return 'If it is not accepted by block $height, it cancels and the coins return to the balance.';
  }

  @override
  String txDetailsCancelsAtBlockInMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return 'If it is not accepted within about $_temp0, it cancels and the coins return to the balance.';
  }

  @override
  String txDetailsCancelsAtBlockInHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return 'If it is not accepted within about $_temp0, it cancels and the coins return to the balance.';
  }

  @override
  String txDetailsCancelsAtBlockInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'If it is not accepted within about $_temp0, it cancels and the coins return to the balance.';
  }

  @override
  String txDetailsExpiredAtBlock(String height) {
    return 'Expired at block $height. The wallet cancels it on the next refresh.';
  }

  @override
  String get txDetailsLoading => 'Loading';

  @override
  String get txDetailsGone => 'This payment is no longer in the wallet.';

  @override
  String get txDetailsWorking => 'Working';

  @override
  String get txDetailsAmountHidden => 'Amount hidden';

  @override
  String get txWaitNoNewBlock => 'Waiting for the next block to be mined.';

  @override
  String get txWaitNotInBlock =>
      'Not in a block yet. It may still be on its way to the network.';

  @override
  String get txDetailsStuckBody =>
      'The network has not taken this payment. Post it again; it cannot go through twice.';

  @override
  String get txDetailsBroadcastAgain => 'Post again';

  @override
  String get txDetailsBroadcastAgainDone => 'Posted again.';

  @override
  String get txDetailsCancelPayment => 'Cancel payment';

  @override
  String get txDetailsCancelTitle => 'Cancel this payment?';

  @override
  String get txDetailsCancelReceiveBody =>
      'Nothing has arrived yet. The sender is told. If the sender still sends it, it arrives and shows as received.';

  @override
  String get txDetailsCancelSendBody =>
      'Nothing has been paid yet: cancelling is free and certain.';

  @override
  String get txDetailsCancelKeep => 'Keep';

  @override
  String get txDetailsPaymentCancelled => 'Payment cancelled';

  @override
  String get txDetailsDate => 'Date';

  @override
  String get txDetailsCreated => 'Created';

  @override
  String get txDetailsSentTo => 'Sent to';

  @override
  String get txDetailsReceivedFrom => 'Received from';

  @override
  String get txDetailsCopyAddress => 'Copy address';

  @override
  String get txDetailsAddToContacts => 'Add to contacts';

  @override
  String get txDetailsSendAgain => 'Send again';

  @override
  String get txDetailsFee => 'Fee';

  @override
  String get txDetailsNoteLabel => 'Private note';

  @override
  String get txDetailsPrivateNoteLabel => 'Private note';

  @override
  String get txDetailsMessageFromSender => 'Message';

  @override
  String get txDetailsMessageFromRecipient => 'Message from the recipient';

  @override
  String get txDetailsYourMessage => 'Message';

  @override
  String get txDetailsMessageHintToRecipient => 'Sent to the recipient';

  @override
  String get txDetailsMessageHintFromSender => 'From the sender';

  @override
  String get txDetailsMessageHintFromRecipient => 'From the recipient';

  @override
  String get txDetailsMessageHintToSender => 'Sent to the payer';

  @override
  String get txDetailsNoteDialogTitle => 'Private note';

  @override
  String get txDetailsNoteHelper =>
      'Only in this app and in the exported wallet data.';

  @override
  String get txDetailsNoteSaved => 'Note saved';

  @override
  String get txDetailsNoteRemoved => 'Note removed';

  @override
  String get txDetailsExplorerLink => 'Copy explorer link';

  @override
  String get txDetailsExplorerOpen => 'View in explorer';

  @override
  String get txDetailsTechnical => 'Technical details';

  @override
  String get txDetailsBlockHeight => 'Block height';

  @override
  String get txDetailsSlateId => 'Slate ID';

  @override
  String get txDetailsSlateIdCopy => 'Copy slate ID';

  @override
  String get txDetailsKernel => 'Kernel';

  @override
  String get txDetailsKernelCopy => 'Copy kernel';

  @override
  String get txDetailsOutputCommitment => 'Output commitment';

  @override
  String get txDetailsOutputCommitmentCopy => 'Copy output commitment';

  @override
  String txDetailsOutputCommitmentNumbered(int number) {
    return 'Output commitment $number';
  }

  @override
  String txDetailsOutputCommitmentNumberedCopy(int number) {
    return 'Copy output commitment $number';
  }

  @override
  String get txDetailsExpiryHeight => 'Expiry height';

  @override
  String get txDetailsLocalId => 'Local id';

  @override
  String get txDetailsSourceRestored =>
      'Found on the chain. Sender and fee are not on the chain; import wallet data to add them.';

  @override
  String get txDetailsSourceImported =>
      'Imported from a wallet data file. Status not checked on the chain.';

  @override
  String get historyTitle => 'Activity';

  @override
  String get historyLoading => 'Loading payments';

  @override
  String get historyClearSearch => 'Clear search';

  @override
  String get historyFilterAll => 'All';

  @override
  String get historyFilterSent => 'Sent';

  @override
  String get historyFilterReceived => 'Received';

  @override
  String get historyFilterPending => 'Pending';

  @override
  String get historyFilterCancelled => 'Cancelled';

  @override
  String get historySectionPending => 'Pending';

  @override
  String get historyEmpty =>
      'Nothing yet. Payments you send or receive show up here.';

  @override
  String get paneActivityEmpty => 'Choose a payment';

  @override
  String get paneContactsEmpty => 'Choose a contact';

  @override
  String get paneSettingsEmpty => 'Choose a section';

  @override
  String get historyNoSent => 'No sent payments.';

  @override
  String get historyNoReceived => 'No received payments.';

  @override
  String get historyNoPending => 'No pending payments.';

  @override
  String get historyNoCancelled => 'No cancelled payments.';

  @override
  String historyNoMatch(String query) {
    return 'Nothing matches “$query”.';
  }

  @override
  String get historyBackupSaveDialogTitle => 'Save wallet data';

  @override
  String get importWarnTitle => 'Before you import';

  @override
  String get importWarnEarly => 'This is an early version of a new app.';

  @override
  String get importWarnReads =>
      'Import only reads the old wallets and files; it never deletes or changes them.';

  @override
  String get importWarnBackup =>
      'Before continuing, have a backup of every wallet: its recovery phrase, plus its wallet files if they are kept.';

  @override
  String get importWarnRiskPlain =>
      'Importing is at your own risk. No responsibility is taken for any loss.';

  @override
  String get importWarnAck => 'Every wallet is backed up';

  @override
  String get historyBackupOpenDialogTitle => 'Open wallet data file';

  @override
  String get historyBackupFileTooLarge =>
      'That file is too large to be a wallet data file.';

  @override
  String get historyBackupShare => 'Share';

  @override
  String get historyBackupShareSubtitle =>
      'A copy somewhere else, such as cloud storage or another device.';

  @override
  String get historyBackupSaveToDevice => 'Save to device';

  @override
  String get historyBackupSaveToDeviceSubtitle =>
      'Copy it off this device too.';

  @override
  String historyBackupSaved(String fileName) {
    return 'Saved $fileName';
  }

  @override
  String get historyBackupExportTitle => 'Export wallet data';

  @override
  String get historyBackupCsvTitle => 'Export CSV';

  @override
  String get historyBackupCsvWarning =>
      'Not encrypted: anyone with the file can read amounts, dates, addresses and notes. It cannot be imported; for a backup, use Export wallet data.';

  @override
  String get historyBackupCsvConfirm => 'Export CSV';

  @override
  String get historyBackupImportedTitle => 'Wallet data imported';

  @override
  String historyBackupImportFailed(String reason) {
    return 'Could not import the wallet data. $reason';
  }

  @override
  String get historyBackupImportNothingNew => 'The file held nothing new.';

  @override
  String get shellTitle => 'BT Wallet';

  @override
  String get homeSendButton => 'Send';

  @override
  String get shellWalletTab => 'Wallet';

  @override
  String get homeReceiveButton => 'Receive';

  @override
  String get homeBackedUpNotice => 'Recovery phrase backed up';

  @override
  String get homeNoticeView => 'View';

  @override
  String get homeNoticeReceived => 'A payment is on the way.';

  @override
  String homeNoticeReceivedFrom(String who) {
    return 'A payment from $who is on the way.';
  }

  @override
  String homeNoticeReceivedAmount(String amount) {
    return '$amount on the way.';
  }

  @override
  String homeNoticeReceivedAmountFrom(String amount, String who) {
    return '$amount from $who on the way.';
  }

  @override
  String get homeNoticeSenderPosted => 'Sender says a payment was posted.';

  @override
  String homeNoticeSenderPostedAmount(String amount) {
    return 'Sender says $amount was posted.';
  }

  @override
  String get homeNoticeFinished => 'Payment finished. Confirming.';

  @override
  String homeNoticeFinishedTo(String who) {
    return 'Payment to $who finished. Confirming.';
  }

  @override
  String get homeNoticeDelayed => 'Cannot reach the node. The payment waits.';

  @override
  String get homeNoticePaymentFailed => 'A payment failed.';

  @override
  String get torAddressChangedTitle => 'Tor address changed';

  @override
  String homeHistoryNotBackedUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments are not in the exported wallet data.',
      one: '1 payment is not in the exported wallet data.',
    );
    return '$_temp0';
  }

  @override
  String homeHistoryChangedSinceBackup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count payments are new or changed since the last wallet data export.',
      one: '1 payment is new or changed since the last wallet data export.',
    );
    return '$_temp0';
  }

  @override
  String get homeHistoryReminderNotNow => 'Not now';

  @override
  String get homeHistoryExportButton => 'Export wallet data';

  @override
  String get balanceHelpLabel => 'What these balances mean';

  @override
  String get homeBalanceSpendableNow => 'Spendable now';

  @override
  String get balanceWalletHelp =>
      'Spendable now, plus payments and change still confirming, and money set aside for the linked device’s payments.';

  @override
  String get balanceSpendableNowHelp =>
      'What you can send now. The rest becomes spendable once it confirms.';

  @override
  String get balanceTotal => 'Total';

  @override
  String balanceHelpRow(String label, String amount) {
    return '$label: $amount';
  }

  @override
  String get balanceTotalHelp => 'Everything in this wallet, spendable or not.';

  @override
  String get homeBalanceHiddenLabel => 'Balance hidden';

  @override
  String balanceExactTip(String amount) {
    return 'Exact amount: $amount';
  }

  @override
  String get homeShowBalances => 'Show amounts';

  @override
  String get homeHideBalances => 'Hide amounts';

  @override
  String get homeBalanceConfirming => 'Confirming';

  @override
  String get balanceConfirmingHelp =>
      'On the chain, waiting for enough confirmations.';

  @override
  String get homeBalanceNotOnChain => 'Not on chain yet';

  @override
  String get balanceNotOnChainHelp =>
      'Incoming payments the sender has not finished or that are not in a block yet, plus change from payments sent. Not counted until on chain: an offered payment may never arrive.';

  @override
  String get homeBalanceLocked => 'Locked by a payment in progress';

  @override
  String get balanceLockedHelp =>
      'Held for a payment you started; the change comes back when it completes.';

  @override
  String get homeBalanceImmature => 'Mining rewards';

  @override
  String get balanceImmatureHelp =>
      'Mining rewards wait a set number of blocks before they can be spent.';

  @override
  String get balanceLineAllConfirmed => 'All confirmed';

  @override
  String get homeSyncSyncing => 'Syncing…';

  @override
  String homeSyncSyncingPercent(int percent) {
    return 'Syncing… $percent%';
  }

  @override
  String get homeSyncNodeUnreachable =>
      'Node unreachable. Balances may be out of date.';

  @override
  String get homeSyncNotValidated =>
      'Not validated with node. Balances may be out of date.';

  @override
  String get syncPaymentsSkipped =>
      'Some payments could not be checked. The wallet tries again.';

  @override
  String get homeSyncUpToDate => 'Up to date.';

  @override
  String get homeSyncContactingNode => 'Contacting node…';

  @override
  String get statusNodeOnline => 'Node online';

  @override
  String get statusNodeSyncing => 'Node syncing';

  @override
  String statusNodeSyncingPercent(int percent) {
    return 'Node syncing $percent%';
  }

  @override
  String percentValue(String percent) {
    return '$percent%';
  }

  @override
  String get statusNodeConnecting => 'Node connecting';

  @override
  String get statusNodeOffline => 'Node offline';

  @override
  String get statusEpicboxOnline => 'Epicbox connected';

  @override
  String get relayNameEpicmail => 'Epicmail';

  @override
  String get statusEpicboxConnecting => 'Epicbox connecting';

  @override
  String get statusEpicboxOffline => 'Epicbox not connected';

  @override
  String get statusEpicboxBlocked => 'Epicbox blocked';

  @override
  String epicboxBlockedBody(String host) {
    return 'This network blocks $host.';
  }

  @override
  String epicboxDownBody(String host) {
    return '$host is not answering. The wallet keeps trying.';
  }

  @override
  String get netStatusBlocked => 'Blocked';

  @override
  String statusNodeHost(Object host) {
    return 'Node: $host';
  }

  @override
  String statusNodeVersion(Object version) {
    return 'Node version $version';
  }

  @override
  String statusRelay(Object relay) {
    return 'Server: $relay';
  }

  @override
  String get homeEpicboxConnecting => 'Connecting to Epicbox…';

  @override
  String homeSyncedAtBlock(String height) {
    return 'Synced at block $height';
  }

  @override
  String contactsStaleOpened(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last opened $days days ago. Checking paired contacts.',
      one: 'Last opened $days day ago. Checking paired contacts.',
    );
    return '$_temp0';
  }

  @override
  String get invoicesTitle => 'Invoices';

  @override
  String invoicesEntryTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Invoices, $count waiting',
      one: 'Invoices, 1 waiting',
      zero: 'Invoices',
    );
    return '$_temp0';
  }

  @override
  String get invoicesChecking => 'Checking for invoices';

  @override
  String get invoicesEmpty =>
      'No invoices are waiting. When a paired contact you allow asks you to pay, the invoice appears here and nothing is paid until you approve it.';

  @override
  String get invoiceUnknownRequester => 'Unknown requester';

  @override
  String invoiceTimeLeftHours(int hours, int minutes) {
    return '$hours h $minutes min left';
  }

  @override
  String invoiceTimeLeftMinutes(int minutes) {
    return '$minutes min left';
  }

  @override
  String get invoiceTimeLeftUnderMinute => 'Less than a minute left';

  @override
  String get invoiceExpired => 'This invoice has expired. Nothing was paid.';

  @override
  String get invoiceGone => 'This invoice is no longer open. Nothing was paid.';

  @override
  String invoiceReviewAsks(String service) {
    return '$service asks you to pay';
  }

  @override
  String get invoiceApprove => 'Approve and pay';

  @override
  String get invoiceDecline => 'Decline';

  @override
  String get invoiceDeclineTitle => 'Decline this invoice?';

  @override
  String invoiceDeclineBody(String service) {
    return '$service is told that you declined. Nothing is paid.';
  }

  @override
  String get invoiceDeclineKeep => 'Keep it';

  @override
  String get invoiceDeclinedNotice => 'Invoice declined.';

  @override
  String invoicePaidNotice(String service) {
    return 'Paid. $service now finishes the payment.';
  }

  @override
  String invoiceReplyFailedTitle(String service) {
    return 'The payment has not reached $service';
  }

  @override
  String get invoiceReplyFailedBody =>
      'It is signed and kept on this device. Retry sends it again; you do not approve it again.';

  @override
  String get invoiceReplyFailedNotice =>
      'The payment could not reach the service. Tap Retry to send it again.';

  @override
  String get invoiceRetry => 'Retry';

  @override
  String get invoiceDetailsSection => 'Invoice';

  @override
  String get invoiceDetailsService => 'Billed by';

  @override
  String invoiceDetailsReplied(String service) {
    return 'Waiting for $service to post the payment.';
  }

  @override
  String invoiceDetailsResendHelp(String service) {
    return 'If $service has not posted it, send the payment again: nothing is signed twice.';
  }

  @override
  String invoiceDetailsPosted(String service) {
    return '$service reports it posted the payment. It completes once the network confirms it.';
  }

  @override
  String invoiceDetailsOnNetwork(String service) {
    return 'The payment to $service is on the network. It completes once it is in a block.';
  }

  @override
  String invoiceDetailsPostedStalled(String service) {
    return '$service says it posted the payment, but it is not on the network yet.';
  }

  @override
  String invoiceDetailsConfirmed(String service) {
    return 'Paid. The network confirmed the payment to $service.';
  }

  @override
  String invoiceDetailsReplyFailed(String service) {
    return '$service has not received the payment yet. Retry sends it again without a new approval.';
  }

  @override
  String invoiceDetailsWithdrawn(String service) {
    return '$service withdrew this invoice after you paid it.';
  }

  @override
  String get invoiceNoticeReceived => 'An invoice is waiting for approval.';

  @override
  String get invoiceNoticeWithdrawnPaid =>
      'A service withdrew an invoice you already paid.';

  @override
  String get invoiceNoticeWithdrawn =>
      'A service withdrew an invoice before you answered it.';

  @override
  String get invoiceNoticeExpired =>
      'An invoice expired before you answered it.';

  @override
  String get requestMessageLabel => 'Order / Payment ID (optional)';

  @override
  String get requestMessageHelper => 'The payer sees it with the invoice.';

  @override
  String get invoicesToPaySection => 'To pay';

  @override
  String get issuedPaid => 'Paid';

  @override
  String get issuedDeclined => 'Declined';

  @override
  String get issuedWithdrawn => 'Withdrawn';

  @override
  String get issuedExpired => 'Expired';

  @override
  String get issuedWithdraw => 'Withdraw';

  @override
  String get issuedWithdrawTitle => 'Withdraw this invoice?';

  @override
  String issuedWithdrawBody(String payer) {
    return '$payer can no longer pay it. Nothing has been paid, so no coins move. This cannot be undone.';
  }

  @override
  String get issuedWithdrawKeep => 'Keep it';

  @override
  String get issuedDetailsSection => 'Invoice';

  @override
  String get issuedDetailsPayer => 'Requested from';

  @override
  String get issuedDetailsWaiting =>
      'Waiting for the payer. This wallet finishes the payment when it arrives.';

  @override
  String get issuedDetailsPaid =>
      'Paid. This wallet finished the payment; the network has yet to confirm it.';

  @override
  String get issuedDetailsDeclined =>
      'The payer declined this invoice, so it was withdrawn. Nothing was paid.';

  @override
  String get issuedDetailsWithdrawn =>
      'You withdrew this invoice. Nothing was paid.';

  @override
  String get issuedDetailsExpired =>
      'This invoice expired before it was paid. Nothing was paid.';

  @override
  String get issuerNoticePaid => 'An invoice you sent was paid.';

  @override
  String get issuerNoticeDeclined => 'An invoice you sent was declined.';

  @override
  String get issuerNoticeWithdrawn =>
      'Invoice withdrawn. It can no longer be paid.';

  @override
  String get issuerNoticeExpired => 'An invoice you sent expired unpaid.';

  @override
  String get txStatusWaitingPayer => 'Waiting for payer';

  @override
  String get txStepRequested => 'Requested';

  @override
  String get txStepPaid => 'Paid';

  @override
  String get txDetailsWaitingPayer =>
      'You asked for this payment. Nothing has arrived yet: it comes when the payer pays the invoice.';

  @override
  String get txDetailsRequestEnded =>
      'This invoice ended unpaid. Nothing arrived.';

  @override
  String get txDetailsRequestedFrom => 'Requested from';

  @override
  String get txPaymentRequest => 'Requested payment';

  @override
  String txSpokenRequesting(String amount) {
    return 'Requesting $amount';
  }

  @override
  String txSpokenRequestingFrom(String amount, String who) {
    return 'Requesting $amount from $who';
  }

  @override
  String receiveEpicboxConnected(String server) {
    return 'Connected · $server';
  }

  @override
  String get receiveQrLabel => 'QR code of this wallet’s address';

  @override
  String get receiveAddressLabel => 'Legacy Epicbox address';

  @override
  String get receiveEpic1Label => 'epic1 address';

  @override
  String get receiveEpic1QrLabel => 'QR code of the epic1 address';

  @override
  String get receiveShareCardHeadline => 'Pay me in Epic Cash';

  @override
  String get receiveFileTitle => 'Receive by payment file';

  @override
  String get receivePasteEmpty =>
      'Copy the payment text first, then tap Paste.';

  @override
  String get updateChecking => 'Checking for updates…';

  @override
  String get updateUpToDate => 'This is the latest version.';

  @override
  String get updateNoInformation => 'No update information available.';

  @override
  String updateAvailable(String version) {
    return 'Version $version is available.';
  }

  @override
  String updateDownloading(String version, int percent) {
    return 'Downloading version $version… $percent%';
  }

  @override
  String updateInstalling(String version) {
    return 'Installing version $version…';
  }

  @override
  String get updateFailed => 'The update failed.';

  @override
  String get updateInstallButton => 'Update';

  @override
  String get updateTryAgain => 'Try again';

  @override
  String get updateDownloadProgressLabel => 'Download progress';

  @override
  String get updateAllowInstalls =>
      'Allow installs from BT Wallet, then return.';

  @override
  String get updateInstallCancelled =>
      'The update was not installed. You can try again.';

  @override
  String updateNotInstalled(String detail) {
    return 'The update was not installed: $detail';
  }

  @override
  String updateCannotInstall(String detail) {
    return 'Cannot install the update: $detail.';
  }

  @override
  String get updateCannotInstallUnknown =>
      'Cannot install the update: unknown error.';

  @override
  String get updateNeedsReinstall =>
      'This update is signed with a new key, so it cannot install over this version. Uninstalling removes this wallet from the device, so write down the recovery phrase first. Then uninstall this app and install the new version.';

  @override
  String get updateManifestOtherApp =>
      'The update information is for another app.';

  @override
  String updateDownloadHttpFailed(int status) {
    return 'The download failed (HTTP $status).';
  }

  @override
  String get updateDownloadTooLarge => 'The download is larger than announced.';

  @override
  String get updateDownloadDamaged =>
      'The download is damaged (checksum mismatch).';

  @override
  String get updateDownloadInterrupted => 'The download was interrupted.';

  @override
  String get updateNoTorDownload =>
      'The update cannot be downloaded over Tor yet. Turn Tor off to download it, or get it from the download page.';

  @override
  String get updateServerUnreachable => 'Cannot reach the update server.';

  @override
  String updateServerHttpStatus(int status) {
    return 'The update server answered HTTP $status.';
  }

  @override
  String get updateServerTimeout => 'The update server did not answer in time.';

  @override
  String get updateConnectionFailed =>
      'The connection to the update server failed.';

  @override
  String get updateCheckFailed => 'Checking for updates failed.';

  @override
  String get setupNetworkSettingsTooltip => 'Node and Epicbox';

  @override
  String get setupNetworkHeading => 'Network';

  @override
  String get setupWalletPerNetwork =>
      'Each network has its own wallet. A network without one gets a new wallet.';

  @override
  String get restorePhraseLabel => 'Recovery phrase';

  @override
  String get restorePhraseHelper =>
      'All the words (12, 15, 18, 21 or 24), separated by spaces.';

  @override
  String get restoreStartByMonth => 'Month';

  @override
  String get restoreStartByHeight => 'Block height';

  @override
  String get restoreStartHeightLabel => 'Start height (optional)';

  @override
  String get restoreStartHeightHelper =>
      'Scan from this block. Leave empty to scan the whole chain.';

  @override
  String get restoreBackToPhrase => 'Back to the phrase';

  @override
  String get restoreDatePickerTitle => 'When did you create the wallet?';

  @override
  String get restorePickMonth => 'Pick the month you created the wallet';

  @override
  String get restorePickMonthShort => 'Pick a month';

  @override
  String restoreMonthStart(String height) {
    return 'Scanning starts from block $height.';
  }

  @override
  String get restoreMonthRecent =>
      'A recent month: coins from before it may be missed.';

  @override
  String get restoreMonthEarlierYear => 'Earlier year';

  @override
  String get restoreMonthLaterYear => 'Later year';

  @override
  String get restoreOpenWallet => 'Open wallet';

  @override
  String get restoreUnfinishedTitle => 'Restore not finished';

  @override
  String get restoreUnfinishedRunning =>
      'Looking for this wallet’s coins. Receiving and sending open when this ends.';

  @override
  String get restoreUnfinishedOffline =>
      'The scan goes on when Offline is off.';

  @override
  String get restoreUnfinishedFailed =>
      'The scan stopped and is retried by itself. Receiving and sending stay closed until it finishes.';

  @override
  String get errorRestoreScanRequired =>
      'Restore not finished. Receiving and sending open when the scan shown on Home ends.';

  @override
  String get restoreScanStop => 'Stop';

  @override
  String get restoreScanStopped =>
      'Stopped. Receiving and sending open only when this scan finishes; it carries on from Home.';

  @override
  String get restoreScanUnfinished =>
      'The scan stopped before the end. Receiving and sending open only when it finishes: try again here, or open the wallet and it carries on from Home.';

  @override
  String get restoreFinishOnHome =>
      'Coins after the chosen start are found. A scan from block 0 now finishes the restore on Home; receiving and sending open when it ends.';

  @override
  String get unlockDatabaseRebuilt =>
      'A new wallet database was made; the damaged one is kept. Recheck balance brings the coins back; payment details, notes and labels come back only from a wallet data file.';

  @override
  String get dbDamagedWhat =>
      'The wallet database could not be read. It was set aside and kept.';

  @override
  String get dbDamagedStartOverText =>
      'Start over makes a new, empty database for this wallet and rechecks the balance from the first block. The coins come back from the chain.';

  @override
  String get dbDamagedNotInNew =>
      'Payment history, notes, labels, contacts and open payments are not in the new database. The old file is kept. Payment details, notes and labels come back only from a wallet data file.';

  @override
  String get dbDamagedStartOver => 'Start over';

  @override
  String get errorDatabaseDamaged => 'The wallet database is damaged.';

  @override
  String get restoreRebuiltImportText =>
      'A wallet data file brings back payment history, contacts, invoices and settings.';

  @override
  String get restoreReplaceLead =>
      'The phrase restores a wallet in place of the one on this device. Nothing changes before the phrase checks out and the replacement is confirmed.';

  @override
  String get restoreReplacePinReason =>
      'Enter the PIN to replace this wallet. The restored wallet keeps the same PIN.';

  @override
  String restorePhraseUnknownWord(int position) {
    return 'Word $position is not in the word list.';
  }

  @override
  String restorePhraseUnknownWords(String positions) {
    return 'Words $positions are not in the word list.';
  }

  @override
  String restorePhraseWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'This phrase has $count words. A recovery phrase has 12, 15, 18, 21 or 24.',
      one:
          'This phrase has 1 word. A recovery phrase has 12, 15, 18, 21 or 24.',
    );
    return '$_temp0';
  }

  @override
  String get restorePhraseChecksum =>
      'Every word is in the word list, but the phrase does not check out. A word is wrong or out of order.';

  @override
  String deleteFailedNotice(String error) {
    return 'Wallet not deleted. $error Unlock and try again from Settings.';
  }

  @override
  String get restoreDoneIconLabel => 'Done';

  @override
  String get restoreDoneTitle => 'Wallet restored';

  @override
  String get restoreImportButton => 'Import wallet data';

  @override
  String get restoreImportNotNow => 'Not now';

  @override
  String get restoreImportLater => 'You can import one later from Settings.';

  @override
  String get restoreScanProgressLabel => 'Scan progress';

  @override
  String get firstRunTitle => 'Welcome';

  @override
  String get firstRunCreate => 'Create a new wallet';

  @override
  String get firstRunRestore => 'Restore from phrase';

  @override
  String get settingsRestoreReplaces =>
      'This wallet is removed and the wallet of the typed phrase takes its place, with the same PIN.';

  @override
  String get firstRunSecuring => 'Securing the wallet…';

  @override
  String get workStoppingRecheck => 'Stopping the recheck…';

  @override
  String get workTellingDevices => 'Telling linked devices…';

  @override
  String get workRemovingFiles => 'Removing wallet files…';

  @override
  String get workClearingKeys => 'Clearing keys…';

  @override
  String get workChecking => 'Checking…';

  @override
  String get workOpening => 'Opening wallet…';

  @override
  String get workCreating => 'Creating wallet…';

  @override
  String get workRestoring => 'Restoring wallet…';

  @override
  String get workStarting => 'Starting…';

  @override
  String get firstRunTryAgain => 'Try again';

  @override
  String get firstRunBiometricsNotSetUp =>
      'Biometric unlock was not set up. You can turn it on in Settings.';

  @override
  String get backupTitle => 'Recovery phrase';

  @override
  String get backupPinReason => 'Enter the PIN to show the recovery phrase.';

  @override
  String get backupCopyWarning =>
      'These words open your wallet. Keep them private.';

  @override
  String get backupConsentTitle => 'Before you see the phrase';

  @override
  String get backupConsentWhat =>
      'The next screen shows the words that restore this wallet.';

  @override
  String get backupConsentReady => 'Have paper and a pen ready.';

  @override
  String get backupCopyAgree => 'The phrase stays private';

  @override
  String get backupShowPhrase => 'Show recovery phrase';

  @override
  String backupWriteDown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Write these $count words on paper, in order.',
    );
    return '$_temp0';
  }

  @override
  String backupWordSpoken(int number, String word) {
    return 'Word $number: $word';
  }

  @override
  String get backupCopyTitle => 'Copy the recovery phrase?';

  @override
  String get backupCopyBody =>
      'These words open your wallet. Keep the copy in a private place.';

  @override
  String get backupCopied => 'Copied. The clipboard is cleared in 60 seconds.';

  @override
  String get backupNotCopied => 'Not copied. The clipboard refused the text.';

  @override
  String get unlockTitle => 'Unlock wallet';

  @override
  String get pinLabel => 'PIN';

  @override
  String get pinRepeatLabel => 'Repeat PIN';

  @override
  String pinChooseTitle(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'Choose a $digits-digit PIN',
    );
    return '$_temp0';
  }

  @override
  String get pinConfirmTitle => 'Enter the PIN again';

  @override
  String get pinChooseDifferent => 'Choose a different PIN';

  @override
  String get pinMismatch => 'The PINs do not match. Choose a PIN again.';

  @override
  String get pinBiometricsIconLabel => 'Biometrics';

  @override
  String get pinBiometricsQuestion => 'Unlock with biometrics?';

  @override
  String get pinBiometricsEnable => 'Use biometrics';

  @override
  String get pinBiometricsNotNow => 'Not now';

  @override
  String pinWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wrong PIN. $count tries left before a pause.',
      one: 'Wrong PIN. 1 try left before a pause.',
    );
    return '$_temp0';
  }

  @override
  String pinWrongWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wrong PIN. The next try is checked after $count seconds.',
      one: 'Wrong PIN. The next try is checked after 1 second.',
    );
    return '$_temp0';
  }

  @override
  String pinWrongWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wrong PIN. The next try is checked after $count minutes.',
      one: 'Wrong PIN. The next try is checked after 1 minute.',
    );
    return '$_temp0';
  }

  @override
  String pinCheckingSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Checking the PIN in $count seconds…',
      one: 'Checking the PIN in 1 second…',
    );
    return '$_temp0';
  }

  @override
  String pinCheckingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Checking the PIN in $count minutes…',
      one: 'Checking the PIN in 1 minute…',
    );
    return '$_temp0';
  }

  @override
  String get pinChecking => 'Checking the PIN…';

  @override
  String get pinPromptTitle => 'Enter PIN';

  @override
  String get pinUseBiometrics => 'Use biometrics';

  @override
  String get pinForgot => 'Forgot PIN?';

  @override
  String get pinResetTitle => 'Forgot PIN';

  @override
  String get pinResetConfirm => 'The recovery phrase is written down';

  @override
  String get pinResetKeep => 'Keep wallet';

  @override
  String get pinResetDelete => 'Delete wallet';

  @override
  String get launchTryAgain => 'Try again';

  @override
  String get sendAmountNegative => 'The amount cannot be negative.';

  @override
  String sendAmountAmbiguous(String asWhole, String asDecimal) {
    return 'Write $asWhole or $asDecimal, so the amount is clear.';
  }

  @override
  String get sendAmountUnclear =>
      'Write the amount without separators, such as 1234.5, so the amount is clear.';

  @override
  String get sendAmountNoPrice => 'No price right now. Enter EPIC instead.';

  @override
  String get sendAmountEnterFiatExample => 'Enter an amount such as 10.50';

  @override
  String get sendAmountTooLarge =>
      'That is more EPIC than will ever exist. Check the amount.';

  @override
  String get sendAmountZero => 'Enter an amount above zero.';

  @override
  String get scanQrTooltip => 'Scan a code';

  @override
  String get sendScanButton => 'Scan';

  @override
  String get sendChooseContactTooltip => 'Choose a contact';

  @override
  String get sendContactsButton => 'Contacts';

  @override
  String sendAmountLabel(String unit) {
    return 'Amount ($unit)';
  }

  @override
  String get sendMax => 'Max';

  @override
  String sendMessageCounter(int used, int limit) {
    return '$used/$limit';
  }

  @override
  String get sendCopyPasteInstead => 'Copy and paste instead';

  @override
  String get sendSlateBoxTitle => 'Payment text';

  @override
  String get sendPasteResponseLabel => 'Paste the recipient’s response';

  @override
  String get sendPasteResponseMissing =>
      'Paste the response text from the recipient.';

  @override
  String get slateFinishPayment => 'Finish payment';

  @override
  String sendResultAutoCancel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'If it is still not completed after $days days, it cancels by itself and the amount unlocks. To stop it sooner, open the payment and tap Cancel payment.',
      one: 'If it is still not completed after 1 day, it cancels by itself and the amount unlocks. To stop it sooner, open the payment and tap Cancel payment.',
    );
    return '$_temp0';
  }

  @override
  String sendResultFeeChanged(String charged, String reviewed) {
    return 'The fee charged was $charged, not the $reviewed shown before, because the wallet picked its coins again when sending.';
  }

  @override
  String get sendResultNoteNotSaved =>
      'The note could not be saved. You can add it by opening the payment.';

  @override
  String get sendHelp => 'Help';

  @override
  String get sendReviewTotal => 'Total';

  @override
  String sendReviewSendButton(String amount) {
    return 'Send $amount';
  }

  @override
  String get sendReviewEdit => 'Edit';

  @override
  String get slateFileTitle => 'Payment file';

  @override
  String get slateWrongPayment =>
      'This response file is for a different payment. Open the response file for this payment.';

  @override
  String get slateNotTransactionFile => 'That file is not a payment file.';

  @override
  String get slateRefusedNotSent =>
      'This response file is for a payment this wallet did not send. Send it back to the sender of the payment file.';

  @override
  String get slateRefusedAlready =>
      'This payment was already received or cancelled in this wallet. Ask the sender for a new payment file.';

  @override
  String get slateRefusedCancelled =>
      'This payment was cancelled in this wallet, so the response cannot finish it. To pay, send it again.';

  @override
  String get slateReading => 'Reading the file';

  @override
  String get slateReadingQr => 'Reading the payment';

  @override
  String get slateFileTooLarge =>
      'That file is too large to be a payment file.';

  @override
  String slatePostedHeadline(String amount) {
    return 'Payment of $amount posted to the network.';
  }

  @override
  String slatePostedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'It shows as Completed after $count confirmations.',
      one: 'It shows as Completed after 1 confirmation.',
    );
    return '$_temp0';
  }

  @override
  String slateRepeatedBody(String amount) {
    return 'You accepted this payment before, so this is the same answer, not a second payment. $amount arrives once the sender finishes it and it is on the chain.';
  }

  @override
  String slateIncomingResponse(String amount, String fee) {
    return 'The recipient’s response to this wallet’s payment of $amount (fee $fee).';
  }

  @override
  String get slateIncomingResponseHint =>
      'Finish it to send the payment to the network.';

  @override
  String slateHandOverFailed(String file) {
    return 'Could not save or share $file. Try again.';
  }

  @override
  String get slateSaveToDevice => 'Save to device';

  @override
  String slateSaved(String file) {
    return 'Saved $file';
  }

  @override
  String get slateSaveDialogTitle => 'Save payment file';

  @override
  String get slateOpenDialogTitle => 'Open payment file';

  @override
  String get slateNotPostedTitle => 'Not on the network yet';

  @override
  String get slateNotPostedBody =>
      'The payment is finished but the network has not taken it yet. Post it again from the payment; do not send it again.';

  @override
  String get slateOpenPayment => 'Open the payment';

  @override
  String get scanQrTitle => 'Scan a code';

  @override
  String get scanQrHint => 'Point the camera at the recipient’s QR code.';

  @override
  String get devicesScanHint =>
      'Point the camera at the QR code on your other device.';

  @override
  String get scanPhraseFoundQr =>
      'This QR code holds a recovery phrase. Keep it private.';

  @override
  String get scanPhraseFoundPasted =>
      'That is a recovery phrase, so it was not pasted. Keep it private.';

  @override
  String get scanQrPhraseHint =>
      'Point the camera at the recovery phrase QR code.';

  @override
  String get restoreScanNoPhrase => 'This QR code holds no recovery phrase.';

  @override
  String get scanQrCameraDenied =>
      'Camera access is off. Allow it in the device’s settings, or paste the address instead.';

  @override
  String get scanQrCameraFailed =>
      'The camera could not start. Paste the address instead, or try again.';

  @override
  String get scanQrTryAgain => 'Try again';

  @override
  String get scanQrBack => 'Back';

  @override
  String get qrShowReplyAsQr => 'Show answer as QR';

  @override
  String get qrShowTitlePayment => 'Payment QR';

  @override
  String get qrShowTitleReply => 'Answer QR';

  @override
  String get qrHiddenTitle => 'Hidden until you show it';

  @override
  String get qrHiddenBodyPayment =>
      'Whoever scans it first can accept this payment. Show it only to the person you are paying.';

  @override
  String get qrShow => 'Show QR code';

  @override
  String get qrShowAgain => 'Show again';

  @override
  String get qrHide => 'Hide';

  @override
  String qrCountdownLabel(int seconds) {
    return 'Showing in $seconds';
  }

  @override
  String qrPartOf(int part, int count) {
    return 'Part $part of $count';
  }

  @override
  String qrSecondsLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds left',
      one: '1 second left',
    );
    return '$_temp0';
  }

  @override
  String get qrHoldHint => 'Hold the other device’s camera to this code.';

  @override
  String get qrSecureLine => 'Screenshots are off on this screen';

  @override
  String qrTimedOutTitle(int seconds) {
    return 'Hidden after $seconds s';
  }

  @override
  String get qrTimedOutBody => 'Show it again when the other device is ready.';

  @override
  String get qrAwayTitle => 'Hidden while the app was away';

  @override
  String get qrAwayBody => 'The code hides whenever the app leaves the screen.';

  @override
  String qrSemanticsPayment(String state) {
    return 'Payment QR code, $state';
  }

  @override
  String qrSemanticsReply(String state) {
    return 'Answer QR code, $state';
  }

  @override
  String get qrStateHidden => 'hidden';

  @override
  String get qrStateShowing => 'showing';

  @override
  String get qrScanPayment => 'Scan payment QR';

  @override
  String get qrScanReply => 'Scan the answer';

  @override
  String get qrScanAimPayment =>
      'Point the camera at the code on the other device.';

  @override
  String get qrScanSteady => 'Hold steady, or move a little closer.';

  @override
  String get qrScanGot => 'Code read';

  @override
  String qrScanCount(int got, int count) {
    return '$got of $count';
  }

  @override
  String get qrScanCountLabel => 'Parts read';

  @override
  String get qrScanNotPayment =>
      'That is not a payment code. Scan the payment code on the other device.';

  @override
  String get qrScanNotReply =>
      'That is not an answer code. Scan the answer code on the other device.';

  @override
  String get qrScanOtherPayment =>
      'This code belongs to a different payment. Starting over.';

  @override
  String get qrScanTorch => 'Torch';

  @override
  String qrScanZoom(String factor) {
    return 'Zoom $factor×';
  }

  @override
  String get qrScanCameraDenied =>
      'Camera access is off. Allow it in the device’s settings, or open a file instead.';

  @override
  String get qrScanCameraFailed =>
      'The camera could not start. Try again, or open the file instead.';

  @override
  String get qrScanOpenSettings => 'Open settings';

  @override
  String get qrScanOpenFileInstead => 'Open a file instead';

  @override
  String get qrScanAgain => 'Scan again';

  @override
  String get slateWrongPaymentQr =>
      'This answer is for a different payment. Scan the answer for this payment.';

  @override
  String get slateScannedReplyTitle => 'Scanned answer';

  @override
  String get slateAcceptedHeadlineQr =>
      'Accepted. Show the answer to the sender.';

  @override
  String get methodQr => 'QR Payment';

  @override
  String get methodArtCaptionQr => 'In person';

  @override
  String get methodSendQrTitle => 'For a device next to you.';

  @override
  String get methodSendQrLine =>
      'Show a code on this screen, then scan the answer code with the camera.';

  @override
  String get methodReceiveQrTitle => 'Scan the payer’s screen.';

  @override
  String get methodReceiveQrLine =>
      'Accept the payment, then show an answer code the same way.';

  @override
  String get receiveQrTitle => 'Next to the other device?';

  @override
  String get receiveQrBody =>
      'Or ask for an amount and show it as a QR code for the payer to scan.';

  @override
  String get advTransactionFiles => 'Direct · File Transfer';

  @override
  String get sendMakeQr => 'Make payment QR';

  @override
  String sendQrPinReason(String amount) {
    return 'Enter the PIN to make a payment QR for $amount.';
  }

  @override
  String get sendQrHint =>
      'Show the code to the recipient’s device, then scan the answer.';

  @override
  String get sendCancelRuleQr =>
      'Can be cancelled until the answer is scanned.';

  @override
  String get qrStatusSendHidden => 'Show this to the recipient.';

  @override
  String get qrStatusSendShowing =>
      'Waiting for the recipient to scan. Then scan the answer.';

  @override
  String get qrStatusHiddenAgain => 'Hidden';

  @override
  String get qrStatusReplyHidden => 'Hidden';

  @override
  String get qrStatusReplyShowing => 'Waiting for the sender to scan.';

  @override
  String get qrStatusReceivedWaiting =>
      'Payment received. Waiting for the sender to scan and post it.';

  @override
  String qrStatusPosted(int got, int target) {
    return 'Posted. Confirming $got/$target';
  }

  @override
  String get qrStatusReceived => 'Received.';

  @override
  String qrScanProgress(int got, int count) {
    return 'Scanned $got of $count. Keep the code in the frame.';
  }

  @override
  String get qrScanReplyScanned => 'Answer scanned.';

  @override
  String get qrScanPosting => 'Answer scanned. Posting…';

  @override
  String get qrScanPosted => 'Posted.';

  @override
  String get contactsTitle => 'Contacts';

  @override
  String get contactsPickTitle => 'Choose a contact';

  @override
  String get contactsAdd => 'Add contact';

  @override
  String get contactsNameMissing => 'Enter a name.';

  @override
  String contactsDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get contactsDeleteBody =>
      'The address is removed from Contacts. Past payments are not affected.';

  @override
  String get contactsKeep => 'Keep';

  @override
  String get contactsEditTitle => 'Edit contact';

  @override
  String get contactsNewTitle => 'New contact';

  @override
  String get contactsDeleteTooltip => 'Delete contact';

  @override
  String get contactsNameLabel => 'Name';

  @override
  String contactsDuplicate(String name) {
    return 'This address is already saved as $name.';
  }

  @override
  String get contactsNoteLabel => 'Note (optional)';

  @override
  String get contactsSave => 'Save contact';

  @override
  String get contactsAddressMissing => 'Enter an address.';

  @override
  String contactsUrlIncomplete(String example) {
    return 'Enter the full wallet URL, such as $example';
  }

  @override
  String get contactsAddressInvalidAny =>
      'Not a valid address. Use an Epicbox address (es5x…@server), a Link address (https://…), an onion address (….onion) or an epic1 link (epic:epic1…).';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionDisplay => 'Appearance';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String settingsCurrencyWithCode(String name, String code) {
    return '$name ($code)';
  }

  @override
  String get settingsShowPrices => 'Show prices';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsPricesOnNotice =>
      'Prices come from BT Labs. The whole price list is fetched, so the chosen currency stays on this device.';

  @override
  String get settingsSectionSecurity => 'Security';

  @override
  String get settingsChangePin => 'Change PIN';

  @override
  String get settingsBiometricsOff => 'Biometric unlock turned off';

  @override
  String get settingsBiometricsFailed => 'Biometric unlock was not set up';

  @override
  String get settingsBiometricsPinReason =>
      'Enter the PIN to turn on biometric unlock.';

  @override
  String get settingsAutoLock => 'Auto-lock';

  @override
  String get settingsBackupPhrase => 'Back up recovery phrase';

  @override
  String get settingsPhraseConfirmed => 'Recovery phrase confirmed';

  @override
  String get settingsSectionHistory => 'Wallet data';

  @override
  String get settingsExportHistory => 'Export wallet data';

  @override
  String get settingsSectionWallet => 'This wallet';

  @override
  String get settingsContacts => 'Contacts';

  @override
  String get settingsInvoices => 'Invoices';

  @override
  String get settingsRescan => 'Recheck balance';

  @override
  String get settingsRescanFinished => 'Balance rechecked';

  @override
  String get settingsRescanTitle => 'Recheck balance';

  @override
  String get settingsRescanBody =>
      'Checks the chain again for this wallet’s coins.';

  @override
  String get settingsRescanButton => 'Recheck';

  @override
  String get settingsRescanMoreOptions => 'More options';

  @override
  String get settingsDeleteWallet => 'Delete wallet';

  @override
  String get settingsDeleteDuringScan =>
      'Wait for the scan to finish before deleting the wallet.';

  @override
  String get settingsDeletePinReason => 'Enter the PIN to delete this wallet.';

  @override
  String get settingsDeleteTitle => 'Delete this wallet?';

  @override
  String get settingsDeleteBody =>
      'This removes the wallet, its history and its PIN from this device. Its recovery phrase restores it.';

  @override
  String get settingsDeleteHavePhrase => 'The recovery phrase is written down';

  @override
  String get settingsDeleteConfirmWord => 'delete';

  @override
  String settingsDeleteTypeToConfirm(String word) {
    return 'Type “$word” to confirm';
  }

  @override
  String get settingsDeleteKeep => 'Keep wallet';

  @override
  String get settingsDeleteConfirm => 'Delete wallet';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsAboutNetwork => 'Network';

  @override
  String get settingsCheckUpdates => 'Check for updates';

  @override
  String settingsUpdatesFrom(String store) {
    return 'Updates come from $store.';
  }

  @override
  String get settingsHelp => 'Help';

  @override
  String get settingsSendFeedback => 'Report a problem';

  @override
  String get settingsSourceCode => 'Source code';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsLicences => 'Licences';

  @override
  String get licencesFlutter =>
      'Flutter and its Dart packages: BSD 3-Clause and similar permissive licences.';

  @override
  String get licencesLepic =>
      'LEPIC, the Epic Cash wallet library: Apache-2.0, with the Epic Cash secp256k1-zkp fork (CC0) and Rust crates under MIT or Apache-2.0, among them tokio, rustls, rusqlite and blake2.';

  @override
  String get licencesTor =>
      'Tor: GNU General Public License, version 3. Its source is named below.';

  @override
  String get licencesFonts =>
      'Fonts Montserrat, JetBrains Mono, Geist, Geist Mono and Noto Sans Thai: SIL Open Font License 1.1.';

  @override
  String get licencesFull => 'All licence texts';

  @override
  String licencesPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count licences',
      one: '$count licence',
    );
    return '$_temp0';
  }

  @override
  String get settingsCopyLink => 'Copy link';

  @override
  String get settingsPinTitle => 'Change PIN';

  @override
  String get settingsPinEnterCurrent => 'Enter the current PIN';

  @override
  String get settingsPinCurrentLabel => 'Current PIN';

  @override
  String settingsPinChooseNew(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'Choose a new $digits-digit PIN',
    );
    return '$_temp0';
  }

  @override
  String get settingsPinChanged => 'PIN changed';

  @override
  String get settingsPinChangedBiometricsOff =>
      'PIN changed. Biometric unlock is off; turn it on again below.';

  @override
  String get helpTitle => 'Help';

  @override
  String get feedbackTitle => 'Report a problem';

  @override
  String get feedbackIntro =>
      'Describe what went wrong or what could be better.';

  @override
  String get feedbackMessageLabel => 'What happened';

  @override
  String get feedbackMessageMissing => 'Write a few words about what happened.';

  @override
  String get feedbackAttachLogs => 'Attach logs';

  @override
  String get feedbackAttachLogsHint =>
      'The newest part of the app log, without the recovery phrase, PIN and other secrets.';

  @override
  String get feedbackPreviewButton => 'What is sent';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackShareOrSaveInstead => 'Share or save';

  @override
  String get feedbackFileExplanation =>
      'The feedback becomes a text file to share or save.';

  @override
  String get feedbackShareOrSave => 'Share or save';

  @override
  String get feedbackShareHint => 'Hand the file to another app';

  @override
  String get feedbackSaveToDevice => 'Save to device';

  @override
  String get feedbackSaveDialogTitle => 'Save feedback';

  @override
  String feedbackSavedFile(String name) {
    return 'Saved $name';
  }

  @override
  String get feedbackSent => 'Feedback sent. Thank you.';

  @override
  String get feedbackThanks => 'Thank you for the feedback.';

  @override
  String feedbackServerAnswered(int status) {
    return 'The feedback server answered $status.';
  }

  @override
  String get feedbackServerNoAnswer => 'The feedback server did not answer.';

  @override
  String get feedbackServerUnreachable =>
      'Could not reach the feedback server.';

  @override
  String get feedbackPreviewTitle => 'What is sent';

  @override
  String get settingsSectionPrivacy => 'Privacy';

  @override
  String get settingsSectionPrivacyNetwork => 'Privacy & network';

  @override
  String get settingsSectionNetworkPrivacy => 'Network & privacy';

  @override
  String get netPageServers => 'Servers';

  @override
  String get settingsSectionHelpFeedback => 'Help';

  @override
  String get settingsExperimentTag => 'Experiment';

  @override
  String get settingsStateBackUp => 'Back up the recovery phrase';

  @override
  String get settingsStateNotBackedUp => 'Not backed up yet';

  @override
  String settingsStateJoin(String a, String b) {
    return '$a · $b';
  }

  @override
  String get settingsUseStatusSiteSubtitle =>
      'Shows which nodes and Epicbox servers are online, from a public list on status.btlabs.uk.';

  @override
  String get txStepStarted => 'Payment started';

  @override
  String get txStepAccepted => 'Recipient signed';

  @override
  String get txStepPosted => 'Posted to the network';

  @override
  String get txStepConfirming => 'Confirming';

  @override
  String get txStepConfirmed => 'Confirmed';

  @override
  String get txStepArrived => 'Payment arrived';

  @override
  String get txStepSenderFinished => 'Signed and returned';

  @override
  String get fileHelpTitle => 'How a payment file works';

  @override
  String get fileHelpYou => 'You';

  @override
  String get fileHelpFriend => 'Friend';

  @override
  String get fileHelpSendStep1 => 'You make a payment file.';

  @override
  String get fileHelpSendStep2 =>
      'Send it to the recipient by any route, such as a chat app or a USB stick.';

  @override
  String get fileHelpSendStep3 =>
      'The recipient opens it and sends back a response file.';

  @override
  String get fileHelpSendStep4 =>
      'You open the response file, and the payment is on its way.';

  @override
  String get fileHelpReceiveStep1 => 'The sender makes a payment file.';

  @override
  String get fileHelpReceiveStep2 =>
      'The file arrives by any route, such as a chat app or a USB stick.';

  @override
  String get fileHelpReceiveStep3 =>
      'Open it in this wallet and send back the response file.';

  @override
  String get fileHelpReceiveStep4 =>
      'The sender opens the response file, and the payment is on its way.';

  @override
  String fileHelpStepOf(int step, int count) {
    return 'Step $step of $count';
  }

  @override
  String get fileHelpPause => 'Pause the animation';

  @override
  String get fileHelpPlay => 'Play the animation';

  @override
  String get postWayTitle => 'Post payments';

  @override
  String get postWayStem => 'Quietly first';

  @override
  String get postWayFluff => 'At once';

  @override
  String get postWayStemText =>
      'Passed from node to node first, then announced to every node. Hides which node it started from. Can take a little longer to confirm.';

  @override
  String get postWayFluffText =>
      'Announced to every node right away. Can confirm a little sooner. The node it started from is easier to tell.';

  @override
  String get postWayLine => 'How a finished payment is handed to the network.';

  @override
  String get postWayHint =>
      'How a finished payment is handed to the network. Quietly first passes it from node to node, then announces it. At once announces it to every node right away.';

  @override
  String get postWayHelpOpen => 'How posting works';

  @override
  String get postWayHelpTitle => 'How a payment reaches the network';

  @override
  String get postWayPicShow => 'Show in the picture';

  @override
  String get postWayPicStemHops => 'Passed on quietly, one node at a time';

  @override
  String get postWayPicStemSpread =>
      'Then the circled node announces it to every node';

  @override
  String get postWayPicFluffSpread =>
      'The wallet’s node announces it to every node at once';

  @override
  String get postWayPicStemStill =>
      'Passed on quietly, then announced by the circled node';

  @override
  String get postWayPicWallet => 'Wallet';

  @override
  String get postWayPicStemA11y =>
      'Picture: the payment goes from the wallet to its node, passes through three nodes one at a time, and the last of them announces it to every node.';

  @override
  String get postWayPicFluffA11y =>
      'Picture: the payment goes from the wallet to its node, and that node announces it to every node at once.';

  @override
  String get sendStepAmount => 'Amount';

  @override
  String get sendStepReview => 'Review';

  @override
  String get sendHowItWorks => 'How it works';

  @override
  String get sendAddressMissing => 'Enter an address.';

  @override
  String get sendAddressIncomplete => 'This address looks incomplete.';

  @override
  String get sendAddressNotEpic => 'This is not an Epicbox address.';

  @override
  String get sendNewRecipient => 'New recipient';

  @override
  String get sendSaveContact => 'Save as contact';

  @override
  String get sendRecent => 'Recent';

  @override
  String sendTo(String who) {
    return 'To $who';
  }

  @override
  String get sendAddNote => 'Add a message';

  @override
  String get sendNoteLabel => 'Message';

  @override
  String get sendNoteHelper => 'The recipient sees it.';

  @override
  String get sendReviewMessageKept =>
      'The recipient sees it. A copy is kept as a private note.';

  @override
  String get sendNetworkFee => 'Network fee';

  @override
  String get sendChecking => 'Checking…';

  @override
  String get sendReady => 'Ready to send';

  @override
  String get sendNodeDown => 'Cannot reach the network right now.';

  @override
  String sendRelayDown(String relay) {
    return 'The recipient’s Epicbox server ($relay) is not answering.';
  }

  @override
  String get sendPayWithFile => 'Pay with a file instead';

  @override
  String get sendAnyway => 'Send anyway';

  @override
  String sendTrackWaitingFor(String name) {
    return 'Waiting for $name’s wallet';
  }

  @override
  String get sendTrackIfNot => 'What if it never finishes?';

  @override
  String get sendTrackCancelled => 'This payment was cancelled.';

  @override
  String get sendNoCoins => 'No coins to send yet.';

  @override
  String get sendFileTitle => 'Direct · File Transfer';

  @override
  String get sendMakeFile => 'Make payment file';

  @override
  String sendFileOnHold(String amount) {
    return '$amount locked';
  }

  @override
  String get sendFileWaitingReply => 'Waiting for the response file';

  @override
  String get sendOpenReply => 'Open response file';

  @override
  String get handshakeRequest => 'Invoice';

  @override
  String get handshakeYou => 'This wallet';

  @override
  String get handshakeThem => 'Other wallet';

  @override
  String get handshakeNetwork => 'Network';

  @override
  String get handshakePay1 =>
      'This wallet sends the payment to the Epicbox server. The coins are locked.';

  @override
  String get handshakePay2 =>
      'The server passes it on. The recipient’s wallet adds its part and signs.';

  @override
  String get handshakeFinish =>
      'This wallet finishes it and posts it to the network.';

  @override
  String get handshakeConfirm => 'The network confirms it.';

  @override
  String get handshakeReq1 =>
      'This wallet sends the invoice to the Epicbox server.';

  @override
  String get handshakeReq2 =>
      'The server passes it on. Once the payer approves, the payer’s wallet adds the coins and signs.';

  @override
  String get handshakeRelay => 'Epicbox server';

  @override
  String get handshakeFile => 'File Transfer';

  @override
  String get handshakeBack =>
      'The other wallet sends it back to the Epicbox server.';

  @override
  String get handshakeRelayBack => 'The server passes it back to this wallet.';

  @override
  String get handshakeFile1 =>
      'This wallet saves a payment file. Send it to the recipient in any app.';

  @override
  String get handshakeFile2 =>
      'The recipient’s wallet opens it, adds its part, signs and saves a response file.';

  @override
  String get handshakeFile3 => 'The recipient sends the response file back.';

  @override
  String get handshakeFile4 => 'Open the response file in this wallet.';

  @override
  String get handshakePrevious => 'Previous step';

  @override
  String get handshakeLink1 =>
      'This wallet sends the payment straight to the recipient’s wallet, over the internet or Tor. The coins are locked.';

  @override
  String get handshakeLink2 =>
      'The recipient’s wallet adds its part, signs and answers on the same connection.';

  @override
  String get handshakeQr1 => 'This wallet shows a code.';

  @override
  String get handshakeQr2 => 'The recipient’s wallet scans it.';

  @override
  String get handshakeQr3 => 'The recipient’s wallet shows an answer code.';

  @override
  String get handshakeQr4 => 'You scan it.';

  @override
  String get handshakeQr5 => 'This wallet posts it to the network.';

  @override
  String get handshakeQrR1 => 'The payer’s wallet shows a code.';

  @override
  String get handshakeQrR2 => 'This wallet scans it.';

  @override
  String get handshakeQrR3 => 'This wallet shows an answer code.';

  @override
  String get handshakeQrR4 => 'The payer scans it.';

  @override
  String get handshakeQrR5 => 'The payer’s wallet posts it to the network.';

  @override
  String get handshakeNext => 'Next step';

  @override
  String sendRelayRefused(int days, String relay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'The recipient’s Epicbox server ($relay) refused it. The amount stays locked until cancelled, or for up to $days days.',
      one:
          'The recipient’s Epicbox server ($relay) refused it. The amount stays locked until cancelled, or for up to 1 day.',
    );
    return '$_temp0';
  }

  @override
  String sendRelayRefusedLost(String relay) {
    return 'The recipient’s Epicbox server ($relay) refused it. Check Wallet before sending again.';
  }

  @override
  String sendRelayRefusedNothing(String relay) {
    return 'The recipient’s Epicbox server ($relay) refused it. Nothing was sent.';
  }

  @override
  String sendMailboxRefused(int days, String relay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'The mailbox $relay refused it. The amount stays locked until cancelled, or for up to $days days.',
      one:
          'The mailbox $relay refused it. The amount stays locked until cancelled, or for up to 1 day.',
    );
    return '$_temp0';
  }

  @override
  String sendMailboxRefusedLost(String relay) {
    return 'The mailbox $relay refused it. Check Wallet before sending again.';
  }

  @override
  String sendMailboxRefusedNothing(String relay) {
    return 'The mailbox $relay refused it. Nothing was sent.';
  }

  @override
  String sendRefusedWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The server asked to wait $count seconds before the next try.',
      one: 'The server asked to wait 1 second before the next try.',
    );
    return '$_temp0';
  }

  @override
  String sendRefusedWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The server asked to wait $count minutes before the next try.',
      one: 'The server asked to wait 1 minute before the next try.',
    );
    return '$_temp0';
  }

  @override
  String get sendCancelAndFile => 'Cancel and pay with a file';

  @override
  String get sendLeaveIt => 'Leave it for now';

  @override
  String get sendSending => 'Sending…';

  @override
  String trackStepDone(String step) {
    return '$step, done';
  }

  @override
  String trackStepNow(String step) {
    return '$step, now';
  }

  @override
  String trackStepLater(String step) {
    return '$step, later';
  }

  @override
  String balanceLineOnHold(String amount) {
    return '$amount locked';
  }

  @override
  String balanceLineComingIn(String amount) {
    return '+$amount coming in';
  }

  @override
  String get receiveTorAddressLabel => 'Link · Tor address';

  @override
  String get receiveTorQrLabel => 'QR code of this wallet’s Tor address';

  @override
  String get torStateOff => 'Tor receiving is off';

  @override
  String torStateStarting(int percent) {
    return 'Connecting to Tor… $percent%';
  }

  @override
  String get torStatePublishing => 'Publishing this wallet’s Tor address…';

  @override
  String get torStateReady => 'Tor receiving is on';

  @override
  String torStateNotReachable(String reason) {
    return 'This wallet’s Tor address is not reachable yet. $reason';
  }

  @override
  String get torFailureMissing => 'Tor is not included in this app.';

  @override
  String get torFailureStart => 'Tor did not start.';

  @override
  String get torFailureNetwork =>
      'Tor could not connect. Retry, or turn Tor off.';

  @override
  String get torFailureClock =>
      'The device’s clock is wrong. Tor needs the right time.';

  @override
  String get torFailureListener => 'The wallet could not open its Tor address.';

  @override
  String get torFailureStopped => 'Tor stopped.';

  @override
  String get torFailurePublish => 'The Tor address could not be published.';

  @override
  String get torFailureKeys => 'Tor did not accept the wallet’s address key.';

  @override
  String get sendOnionIncomplete =>
      'This is not a complete Tor address. Copy it again from the recipient.';

  @override
  String get sendTorUnavailable =>
      'This app cannot send over Tor, so a Tor address cannot be paid here.';

  @override
  String get sendOverTor => 'Over Tor';

  @override
  String get sendTorReady => 'Ready to send over Tor';

  @override
  String get sendTorReaching =>
      'Reaching the recipient’s wallet over Tor… Keep the app open.';

  @override
  String sendTorNotReached(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'The recipient’s wallet was not reached over Tor. The amount stays locked until cancelled, or for up to $days days.',
      one: 'The recipient’s wallet was not reached over Tor. The amount stays locked until cancelled, or for up to 1 day.',
    );
    return '$_temp0';
  }

  @override
  String get sendTorTryEpicbox =>
      'Epicbox delivers a payment while the recipient’s wallet is offline.';

  @override
  String sendTorNothingSent(String reason) {
    return '$reason Nothing was sent.';
  }

  @override
  String get sendTryAgain => 'Try again';

  @override
  String get sendCancelPayment => 'Cancel payment';

  @override
  String get homeWalletBalance => 'Balance';

  @override
  String get homeTileWaitingSender => 'Waiting for sender';

  @override
  String get homeTileLocked => 'Locked in sends';

  @override
  String get homeTileTotal => 'Total';

  @override
  String get tourPhoneSemantics => 'Wallet tour';

  @override
  String tourPhoneCounter(int current, int total) {
    return '$current of $total';
  }

  @override
  String get tourPhoneSkip => 'Skip tour';

  @override
  String get tourPhoneBack => 'Back';

  @override
  String get tourPhoneNext => 'Next';

  @override
  String get tourPhoneWalletTitle => 'Wallet';

  @override
  String get tourPhoneWalletText =>
      'The balance, with Send and Receive. The status at the top right shows the connection: tap it for the node, the mailboxes and Tor. The latest payments are below.';

  @override
  String get tourPhoneSendTitle => 'Send';

  @override
  String get tourPhoneSendText =>
      'Paste or scan an address or a link, or pick a contact. Without an address, pay in person with a QR code. More ways: Settings › Payments. A review comes first.';

  @override
  String get tourPhoneReceiveTitle => 'Receive';

  @override
  String get tourPhoneReceiveText =>
      'This wallet’s epic1 address, for payments over Epicmail. Share it to get paid. The Legacy Epicbox address is in the row below; payment files are under Other ways to receive.';

  @override
  String get tourPhoneActivityTitle => 'Activity';

  @override
  String get tourPhoneActivityText =>
      'Every payment with its progress and details. Tap one to open it.';

  @override
  String get tourPhoneInvoicesTitle => 'Invoices';

  @override
  String get tourPhoneInvoicesText =>
      'Pay an invoice someone sent, or ask someone for a payment. The tabs switch between the two.';

  @override
  String get tourPhoneDevicesText =>
      'Use this wallet on two devices. Pay from either one; both show every payment. An experiment.';

  @override
  String get tourPhoneNetworkText =>
      'The connection mode, including Tor only, and the servers the wallet uses. Tap a server to change it.';

  @override
  String get tourPhoneNetworkTextNoTor =>
      'The connection mode and the servers the wallet uses. Tap a server to change it.';

  @override
  String get tourPhoneAdvancedTitle => 'Advanced';

  @override
  String get tourAdvancedShowsText =>
      'Outputs and technical details live here. Switch on what you need.';

  @override
  String get tourPhoneHelpTitle => 'Help';

  @override
  String get tourPhoneHelpText =>
      'Help topics, Report a problem and Show the tour again.';

  @override
  String get tourPhoneShowAgain => 'Show the tour again';

  @override
  String get homeDestActivity => 'Activity';

  @override
  String get homeDestOutputs => 'Outputs';

  @override
  String get txStatusReceived => 'Received';

  @override
  String get txStatusSent => 'Sent';

  @override
  String sendFilePinReason(String amount) {
    return 'Enter the PIN to make a payment file for $amount.';
  }

  @override
  String get outputsTitle => 'Outputs';

  @override
  String get outputsSpendable => 'Spendable';

  @override
  String get outputsConfirming => 'Confirming';

  @override
  String get outputsLockedTile => 'Locked in sends';

  @override
  String outputsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outputs',
      one: '1 output',
    );
    return '$_temp0';
  }

  @override
  String get outputsSplitButton => 'Split…';

  @override
  String get outputsConsolidateButton => 'Consolidate…';

  @override
  String get outputsSplitNeeds => 'Split needs at least 1 EPIC spendable.';

  @override
  String get outputsConsolidateNeeds =>
      'Consolidate needs at least 2 spendable outputs.';

  @override
  String outputsWaitLocked(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks confirmations',
      one: '$blocks confirmation',
    );
    return 'Wait until the payment in progress has $_temp0.';
  }

  @override
  String get outputsStrategy => 'Strategy for sends';

  @override
  String get outputsSmallest => 'Smallest';

  @override
  String get outputsAll => 'All';

  @override
  String get outputsSmallestText =>
      'Spends the smallest outputs that cover the amount; the rest stays spendable.';

  @override
  String get outputsAllText =>
      'Spends every spendable output and returns one change output. Everything is locked until it confirms; fewer, larger outputs afterwards.';

  @override
  String get outputsSplitChange => 'Split change';

  @override
  String outputsFilterAll(int count) {
    return 'All $count';
  }

  @override
  String outputsFilterSpendable(int count) {
    return 'Spendable $count';
  }

  @override
  String outputsFilterConfirming(int count) {
    return 'Confirming $count';
  }

  @override
  String outputsFilterLocked(int count) {
    return 'Locked $count';
  }

  @override
  String get outputsShowSpent => 'Show spent';

  @override
  String get outputsHideSpent => 'Hide spent';

  @override
  String get outputsWordSpendable => 'Spendable';

  @override
  String get outputsWordConfirming => 'Confirming';

  @override
  String get outputsWordFinalizing => 'Waiting for the answer';

  @override
  String get outputsWordImmature => 'Maturing';

  @override
  String get outputsWordMining => 'Mining';

  @override
  String get outputsWordLocked => 'Locked';

  @override
  String get outputsWordSpent => 'Spent';

  @override
  String get outputsMeanSpendable => 'Can be spent now.';

  @override
  String outputsMeanConfirming(int need) {
    return 'Needs $need confirmations before it can be spent.';
  }

  @override
  String get outputsMeanFinalizing =>
      'Waiting for the sender to finish the payment.';

  @override
  String get outputsMeanImmature =>
      'A mining reward. It can be spent after a delay.';

  @override
  String get outputsMeanMining => 'A mining reward not confirmed yet.';

  @override
  String get outputsMeanLocked => 'Being spent by a payment in progress.';

  @override
  String get outputsMeanSpent => 'Already spent.';

  @override
  String outputsNoteReceived(String date) {
    return 'Received $date';
  }

  @override
  String outputsNoteSend(String who) {
    return 'Send to $who';
  }

  @override
  String get outputsNoteSendPlain => 'Send in progress';

  @override
  String get outputsFactHeight => 'Height';

  @override
  String get outputsFactConfirmations => 'Confirmations';

  @override
  String get outputsFactTransaction => 'Transaction';

  @override
  String get outputsFactCommitment => 'Commitment';

  @override
  String get outputsCopy => 'Copy';

  @override
  String get outputsEmpty => 'No outputs yet';

  @override
  String get outputsEmptyHint => 'The first payment received makes one.';

  @override
  String get outputsNoMatch => 'No outputs in this view';

  @override
  String get outputsRetry => 'Retry';

  @override
  String get outputsCancel => 'Cancel';

  @override
  String get outputsSplitTitle => 'Split outputs';

  @override
  String outputsSplitText(
    String amount,
    String each,
    String made,
    String spent,
    int blocks,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks confirmations',
      one: '$blocks confirmation',
    );
    return 'Spends $spent ($amount) and makes $made of about $each each. It is a normal transaction to this wallet: everything spendable stays locked for $_temp0. More outputs let several payments go out without waiting for change.';
  }

  @override
  String get outputsToMake => 'Outputs to make';

  @override
  String get outputsStepperHint => '2 to 10';

  @override
  String get outputsFactFee => 'Network fee';

  @override
  String get outputsFactEach => 'Each output';

  @override
  String outputsFactAbout(String amount) {
    return 'about $amount';
  }

  @override
  String get outputsFactLocked => 'Locked';

  @override
  String outputsFactLockedValue(String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks blocks',
      one: '$blocks block',
    );
    return '$amount, about $_temp0';
  }

  @override
  String get outputsNothingSpendable => 'Nothing stays spendable meanwhile.';

  @override
  String get outputsMinEach => 'Each output must be at least 0.5 EPIC.';

  @override
  String outputsSplitInto(int count) {
    return 'Split into $count';
  }

  @override
  String get outputsConsolidateTitle => 'Consolidate outputs';

  @override
  String outputsConsolidateText(
    String amount,
    String result,
    String spent,
    int blocks,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks confirmations',
      one: '$blocks confirmation',
    );
    return 'Spends $spent ($amount) and makes one output of $result. Everything spendable is locked for $_temp0.';
  }

  @override
  String get outputsConsolidateAction => 'Consolidate';

  @override
  String get outputsSplitPin => 'Confirm with the PIN to split outputs';

  @override
  String get outputsConsolidatePin =>
      'Confirm with the PIN to consolidate outputs';

  @override
  String outputsSplitStarted(int count, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks blocks',
      one: '$blocks block',
    );
    return 'Split started: $count outputs, confirming in about $_temp0';
  }

  @override
  String outputsConsolidateStarted(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks blocks',
      one: '$blocks block',
    );
    return 'Consolidate started: one output, confirming in about $_temp0';
  }

  @override
  String get outputsAdvanced => 'Manage outputs';

  @override
  String get outputsColState => 'State';

  @override
  String get outputsColValue => 'Value';

  @override
  String get outputsColConfirmations => 'Confirmations';

  @override
  String get contactsEmptyTitle => 'No contacts yet';

  @override
  String get contactsEmptyCaption => 'A contact is a name for an address.';

  @override
  String contactsNoMatchQuery(String query) {
    return 'No contact matches “$query”';
  }

  @override
  String get contactTakesNoPayments => 'Takes no payments';

  @override
  String get contactNoPayments => 'No payments';

  @override
  String contactNoPaymentsNamed(String name) {
    return '$name takes no payments.';
  }

  @override
  String get contactsSendAction => 'Send';

  @override
  String get contactsNoteHeading => 'Note';

  @override
  String get contactsShowCode => 'Show code';

  @override
  String contactsQrLabel(String name) {
    return 'QR code of $name’s address';
  }

  @override
  String get contactsDeleteConfirmBody =>
      'Payments to this address show the address instead of the name after this.';

  @override
  String contactsDeleted(String name) {
    return '$name deleted.';
  }

  @override
  String get invoicesNewRequest => 'New invoice';

  @override
  String get invoicesSegmentSent => 'Sent';

  @override
  String invoicesSegmentCount(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'none',
    );
    return '$label, $_temp0';
  }

  @override
  String get invoicesSentEmpty => 'No invoices sent';

  @override
  String get invoicesSentEmptyCaption =>
      'An invoice asks someone to pay you an amount.';

  @override
  String get invoicesWaitingPayment => 'Waiting for payment';

  @override
  String get invoicesExpires => 'Expires';

  @override
  String invoicesUntil(String time) {
    return 'until $time';
  }

  @override
  String get invoicesMessage => 'Message';

  @override
  String get invoicesFrom => 'From';

  @override
  String get invoicesPaysFrom => 'Pays from';

  @override
  String invoicesAvailable(String amount) {
    return 'Available to spend $amount';
  }

  @override
  String invoicesShort(String amount) {
    return 'Not enough to pay. $amount short.';
  }

  @override
  String get invoicesCheckNode => 'Node';

  @override
  String get invoicesCheckEpicbox => 'Epicbox';

  @override
  String get invoicesNodeOk => 'Synced';

  @override
  String get invoicesNodeDown => 'Not answering';

  @override
  String get invoicesEpicboxOk => 'Connected';

  @override
  String get invoicesEpicboxDown => 'Not connected';

  @override
  String get netStatusNode => 'Node';

  @override
  String get netStatusEpicbox => 'Epicbox';

  @override
  String get netStatusLegacyEpicbox => 'Legacy Epicbox';

  @override
  String get netStatusTor => 'Tor';

  @override
  String get netStatusSynced => 'Synced';

  @override
  String get netStatusSyncing => 'Syncing';

  @override
  String netStatusSyncingPercent(int percent) {
    return 'Syncing $percent%';
  }

  @override
  String get netStatusConnecting => 'Connecting';

  @override
  String netStatusBehind(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Behind $countString',
      one: 'Behind $countString',
    );
    return '$_temp0';
  }

  @override
  String get netStatusOff => 'Off';

  @override
  String get netStatusConnected => 'Connected';

  @override
  String get netStatusNotConnected => 'Not connected';

  @override
  String get stateReceiving => 'Receiving';

  @override
  String get stateUnchecked => 'Not checked';

  @override
  String get serverUpNotConnected => 'Server up · not connected';

  @override
  String get netStatusOn => 'On';

  @override
  String get netStatusTitle => 'Network status';

  @override
  String get netStatusReachable => 'Reachable';

  @override
  String get netStatusPublishing => 'Publishing…';

  @override
  String get netStatusNotReachable => 'Not reachable';

  @override
  String get netStatusTorOpenHint => 'Opens the privacy settings';

  @override
  String get netStatusDirectOpenHint => 'Opens the Link receive address';

  @override
  String get netStatusOpenHint => 'Shows the servers';

  @override
  String get serverNodeTitle => 'Node';

  @override
  String get serverEpicboxTitle => 'Legacy Epicbox servers';

  @override
  String serverTestFailed(String error) {
    return 'No answer. $error';
  }

  @override
  String serverHealthUnknown(String site) {
    return '$site not reachable; health unknown';
  }

  @override
  String get serverAtTip => 'synced';

  @override
  String serverBehindShort(String count) {
    return '$count behind';
  }

  @override
  String serverBehindLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blocks behind',
      one: '$count block behind',
    );
    return '$_temp0';
  }

  @override
  String get serverNotResponding => 'Not answering';

  @override
  String get serverLocalNotReachable => 'Not reachable from this computer';

  @override
  String get serverLocalNotReachablePhone => 'Not reachable from this device';

  @override
  String get serverHealthy => 'Healthy';

  @override
  String get serverDegraded => 'Behind';

  @override
  String get serverCurrent => 'In use';

  @override
  String get serverDefault => 'Default';

  @override
  String serverLatency(String ms) {
    return '$ms ms';
  }

  @override
  String serverUptime(String percent) {
    return '$percent% up';
  }

  @override
  String get serverAdd => 'Add';

  @override
  String get serverAlreadyInUse => 'Already in use.';

  @override
  String get serverFactHeight => 'Height';

  @override
  String get serverFactVersion => 'Version';

  @override
  String get serverFactPeers => 'Peers';

  @override
  String get serverFactUptime => 'Uptime 24 h';

  @override
  String serverHeightAtTip(String height) {
    return '$height · synced';
  }

  @override
  String serverNodesAgree(String height) {
    return 'Nodes agree on $height';
  }

  @override
  String serverNodesUp(int up, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$up of $total nodes up',
      one: '$up of $total node up',
    );
    return '$_temp0';
  }

  @override
  String serverLastBlockSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'last block $seconds s ago',
      one: 'last block $seconds s ago',
    );
    return '$_temp0';
  }

  @override
  String serverLastBlockMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'last block $minutes min ago',
      one: 'last block $minutes min ago',
    );
    return '$_temp0';
  }

  @override
  String serverCheckedAt(String time, String site) {
    return '$site, checked $time';
  }

  @override
  String serverRowLabel(String host, String facts) {
    return '$host, $facts';
  }

  @override
  String get methodEpicbox => 'Epicbox';

  @override
  String get settingsLegacyEpicbox => 'Legacy Epicbox address';

  @override
  String get methodDirectHttp => 'Link · HTTP';

  @override
  String get methodDirectTor => 'Link · Tor';

  @override
  String get methodFile => 'File Transfer';

  @override
  String get methodShortHttp => 'Link · HTTP';

  @override
  String get methodShortTor => 'Link · Tor';

  @override
  String get methodShortQr => 'Direct · QR';

  @override
  String get methodShortFile => 'Direct · File';

  @override
  String get methodGroupHttp => 'HTTP';

  @override
  String get methodGroupTor => 'Tor';

  @override
  String get methodDirectQr => 'Direct · QR Payment';

  @override
  String get methodDirectFile => 'Direct · File Transfer';

  @override
  String get methodDirectFamily => 'Direct';

  @override
  String get methodArtCaptionEpicbox => 'Epicbox server holds it';

  @override
  String get methodArtCaptionHttp => 'Straight to the recipient’s wallet';

  @override
  String get methodArtCaptionFile => 'File out, response back';

  @override
  String get methodArtLabelEpicbox =>
      'Epicbox: the payment goes to the Epicbox server, which holds it until the recipient’s wallet is back';

  @override
  String get methodSendEpicboxTitle => 'The recipient can be offline.';

  @override
  String get settingsShowTipsAgain => 'Show tips again';

  @override
  String get settingsShowTipsAgainDone => 'Tips will show again';

  @override
  String get tipHide => 'Hide tip';

  @override
  String get methodSendEpicboxLine =>
      'The Epicbox server holds the payment until the recipient’s wallet comes online.';

  @override
  String get methodSendHttpTitle => 'Straight to the recipient’s wallet.';

  @override
  String get methodSendFileTitle => 'No connection needed.';

  @override
  String get methodSendFileLine =>
      'Hand the file over, get the response file back, then open it here.';

  @override
  String get methodReceiveFileTitle => 'Hand a file back and forth.';

  @override
  String get methodReceiveFileLine =>
      'Works with no connection between the wallets.';

  @override
  String get sendMethodLabel => 'Method';

  @override
  String get sendToLabel => 'To';

  @override
  String get sendCancelRuleEpicbox =>
      'Can be cancelled while it waits for the recipient.';

  @override
  String get sendCancelRuleDirect =>
      'Cannot be cancelled once the recipient’s wallet accepts it.';

  @override
  String get sendCancelRuleFile =>
      'Can be cancelled until you open the response file.';

  @override
  String get sendHttpReaching =>
      'Reaching the recipient’s wallet… Keep the app open.';

  @override
  String get sendDeliveredWaitingBlock => 'Delivered · Waiting for a block';

  @override
  String get sendPlainHttpOffWithTor =>
      'Plain http:// does not work with Tor on.';

  @override
  String get receiveTorCaption =>
      'Some wallets show the address without .onion; both are the same address.';

  @override
  String sendHttpNotReached(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'The recipient’s wallet was not reached. The amount stays locked until cancelled, or for up to $days days.',
      one: 'The recipient’s wallet was not reached. The amount stays locked until cancelled, or for up to 1 day.',
    );
    return '$_temp0';
  }

  @override
  String deskInvActFrom(String label) {
    return 'Invoice from $label';
  }

  @override
  String get deskInvActFilter => 'Invoices';

  @override
  String get deskInvActBlock => 'Invoice';

  @override
  String get deskInvActOpen => 'Open in Invoices';

  @override
  String get deskInvActBilledBy => 'Billed by';

  @override
  String deskInvActOverviewToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invoices to pay',
      one: '1 invoice to pay',
      zero: 'Nothing to pay',
    );
    return '$_temp0';
  }

  @override
  String deskInvActOverviewWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count issued invoices waiting for payers',
      one: '1 issued invoice waiting for its payer',
      zero: 'No issued invoices waiting',
    );
    return '$_temp0';
  }

  @override
  String deskInvActOverviewAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments need action: retry or cancel them',
      one: '1 payment needs action: retry or cancel it',
    );
    return '$_temp0';
  }

  @override
  String get deskInvActReview => 'Review';

  @override
  String get deskInvActOpenInvoices => 'Open Invoices';

  @override
  String get deskInvNav => 'Invoices';

  @override
  String get deskInvTitle => 'Invoices';

  @override
  String get deskInvTabPay => 'Pay';

  @override
  String get deskInvTabIssue => 'Issue';

  @override
  String get deskInvIssueAction => 'Issue an invoice';

  @override
  String get deskInvChecking => 'Checking';

  @override
  String deskInvCheckedAt(String time) {
    return 'Checked at $time';
  }

  @override
  String get deskInvCheckFailedTitle => 'The Epicbox server is not answering';

  @override
  String get deskInvCheckFailedBody =>
      'The lists show what arrived before; the wallet retries.';

  @override
  String get deskInvReqWaiting => 'Waiting for payer';

  @override
  String get deskInvReqPaid => 'Paid, finalizing';

  @override
  String get deskInvReqPosted => 'Posted';

  @override
  String deskInvConfirming(int count, int total) {
    return 'Confirming $count of $total';
  }

  @override
  String get deskInvCompleted => 'Completed';

  @override
  String get deskInvReqNotPosted => 'Not posted';

  @override
  String get deskInvDeclined => 'Declined';

  @override
  String get deskInvExpired => 'Expired';

  @override
  String get deskInvWithdrawn => 'Withdrawn';

  @override
  String get deskInvPayWaiting => 'To pay';

  @override
  String get deskInvPayNotDelivered => 'Not delivered';

  @override
  String get deskInvPayDelivered => 'Waiting to post';

  @override
  String get deskInvPayWithdrawnAfterPay => 'Withdrawn after paying';

  @override
  String get deskInvPayPastTtl => 'Not on chain';

  @override
  String get deskInvPayCancelled => 'Cancelled';

  @override
  String get deskInvUnpaid => 'Unpaid';

  @override
  String get deskInvYouPay => 'You pay';

  @override
  String deskInvExpiresAt(String time) {
    return 'Expires $time';
  }

  @override
  String get deskInvSlateId => 'Slate ID';

  @override
  String get deskInvAdvanced => 'Address and expiry';

  @override
  String get deskInvFailed => 'That did not work. Nothing changed; try again.';

  @override
  String get deskInvHowItWorks => 'How invoices work';

  @override
  String get deskInvIssuerAmount => 'Amount';

  @override
  String get deskInvIssuerAmountMissing => 'Enter an amount.';

  @override
  String get deskInvIssuerAmountZero => 'The amount must be more than 0.';

  @override
  String get deskInvIssuerAmountDecimals => 'EPIC has at most 8 decimals.';

  @override
  String get deskInvIssuerAmountCap =>
      'More than all the EPIC there will ever be.';

  @override
  String get deskInvIssuerAmountHelp =>
      'Nothing leaves this wallet: the payer pays this amount plus the fee.';

  @override
  String get deskInvIssuerMessage => 'Message to the payer';

  @override
  String get deskInvIssuerMessageLong => 'The message is too long.';

  @override
  String deskInvIssuerExpiry(int hours) {
    return 'The payer has $hours hours to pay.';
  }

  @override
  String get deskInvIssuerRelayDown =>
      'The Epicbox server is not answering, so an invoice cannot go out now.';

  @override
  String get deskInvIssuerNotDelivered =>
      'The invoice did not reach the Epicbox server. Nothing was sent. Try again.';

  @override
  String get deskInvIssuerEmpty =>
      'No invoices issued yet. An invoice asks a contact or a service to pay you; it spends nothing.';

  @override
  String deskInvIssuerTo(String payer) {
    return 'Invoice to $payer';
  }

  @override
  String deskInvIssuerIssued(String time) {
    return 'Issued $time';
  }

  @override
  String get deskInvIssuerPayerFact => 'Payer';

  @override
  String get deskInvIssuerMessageFact => 'Message';

  @override
  String get deskInvIssuerSentFact => 'Issued';

  @override
  String get deskInvIssuerExpiresFact => 'Expires';

  @override
  String get deskInvIssuerAnsweredFact => 'Ended';

  @override
  String get deskInvIssuerStepPaid => 'Paid';

  @override
  String get deskInvIssuerStepConfirming => 'Confirming';

  @override
  String get deskInvIssuerEnded =>
      'This invoice ended unpaid. Nothing arrived.';

  @override
  String get deskInvIssuerWithdraw => 'Withdraw';

  @override
  String get deskInvIssuerWithdrawTitle => 'Withdraw this invoice?';

  @override
  String deskInvIssuerWithdrawBody(String payer) {
    return '$payer can no longer pay it. Nothing has been paid, so no coins move.';
  }

  @override
  String get deskInvIssuerKeep => 'Keep it';

  @override
  String get deskInvIssuerWithdrawn => 'Invoice withdrawn.';

  @override
  String get deskInvIssuerRepost => 'Post again';

  @override
  String get deskInvIssuerReposted => 'Payment posted again.';

  @override
  String get deskInvIssuerNodeDown =>
      'The node is not answering. Try again when it is reachable.';

  @override
  String get deskInvIssuerNotPostedText =>
      'The payment is finished but not on the network: the node refused it or could not be reached.';

  @override
  String get deskInvIssuerCancel => 'Cancel payment';

  @override
  String get deskInvIssuerCancelTitle => 'Cancel this payment?';

  @override
  String deskInvIssuerCancelBody(String payer) {
    return 'It will not arrive. The coins stay locked in $payer’s wallet until cancelled there.';
  }

  @override
  String get deskInvIssuerLate =>
      'A payment arrived after this invoice ended. It was refused; nothing changed.';

  @override
  String deskInvIssuerPaidText(String payer) {
    return '$payer paid. This wallet finished the payment and posted it.';
  }

  @override
  String deskInvIssuerWaitingText(String payer) {
    return 'Delivered over Epicbox. Nothing is paid until $payer approves it.';
  }

  @override
  String get deskInvIssuerCopySlate => 'Copy slate ID';

  @override
  String get deskInvIssuerStepIssued => 'Issued';

  @override
  String deskInvNoticePaid(String payer, String amount) {
    return '$payer paid $amount EPIC.';
  }

  @override
  String deskInvNoticeDeclined(String payer) {
    return '$payer declined the invoice.';
  }

  @override
  String get deskInvNoticeIssuedExpired =>
      'An invoice you issued expired unpaid.';

  @override
  String deskInvNoticeWithdrawn(String service) {
    return '$service withdrew an invoice before you answered it.';
  }

  @override
  String get deskInvNoticeExpired =>
      'An invoice expired before you answered it.';

  @override
  String get deskInvNoticeUnknownPayment =>
      'A payment arrived for an invoice this device did not issue. It stays on the Epicbox server for a day: open this wallet on the other device to finish it.';

  @override
  String get deskInvNoticeUnknownAnswer =>
      'An answer arrived for a payment this device did not send. It stays on the Epicbox server for a day: open this wallet on the other device to finish it.';

  @override
  String get deskInvPayerWaitingHead => 'Waiting for you';

  @override
  String get deskInvPayerNeedsHead => 'Payments to settle';

  @override
  String get deskInvPayerReview => 'Review';

  @override
  String get deskInvPayerPaidHead => 'Paid';

  @override
  String get deskInvPayerView => 'View';

  @override
  String get deskInvPayerNoMessage => 'No message';

  @override
  String get deskInvPayerEmptyTitle => 'No invoices are waiting';

  @override
  String get deskInvPayerEmptyText =>
      'Invoices from allowed paired contacts appear here; nothing is paid without approval.';

  @override
  String deskInvPayerNotDeliveredTitle(String service) {
    return 'Payment to $service was not delivered';
  }

  @override
  String get deskInvPayerNotDeliveredText =>
      'It is signed and kept on this computer; the EPIC stays locked. Retry sends it again without a second approval.';

  @override
  String deskInvPayerWithdrawnTitle(String service) {
    return '$service withdrew an invoice you paid';
  }

  @override
  String get deskInvPayerWithdrawnText =>
      'The payment may never reach the chain. Cancel it to free the coins.';

  @override
  String deskInvPayerPastTtlTitle(String service) {
    return 'Payment to $service is not on the chain';
  }

  @override
  String get deskInvPayerPastTtlText =>
      'Its time passed and the network has not seen it. Cancel it to free the coins.';

  @override
  String get deskInvPayerSafetyTitle => 'Pay only bills you expect';

  @override
  String get deskInvPayerSafetyText =>
      'An invoice never adds coins to this wallet. Approving it sends coins out.';

  @override
  String deskInvPayerSameBillTitle(String service, String ago) {
    return 'You paid $service the same amount $ago ago';
  }

  @override
  String get deskInvPayerSameBillText =>
      'Check that this is a new bill before you pay it.';

  @override
  String deskInvPayerAgoHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String deskInvPayerAgoMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get deskInvPayerFee => 'Fee';

  @override
  String get deskInvPayerTotal => 'Total';

  @override
  String get deskInvPayerBalanceAfter => 'Balance after';

  @override
  String deskInvPayerMessageCaption(String name) {
    return 'Written by $name. This wallet does not check it.';
  }

  @override
  String get deskInvPayerPaysTo => 'Pays to';

  @override
  String get deskInvPayerExpires => 'Expires';

  @override
  String get deskInvPayerLockHeight => 'Lock height';

  @override
  String get deskInvPayerLockNone => 'None';

  @override
  String get deskInvPayerReceived => 'Received';

  @override
  String get deskInvPayerShort => 'Not enough spendable EPIC';

  @override
  String deskInvPayerShortText(
    String total,
    String spendable,
    int confirmations,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      confirmations,
      locale: localeName,
      other: 'after $confirmations confirmations',
      one: 'after 1 confirmation',
    );
    return 'Needed: $total EPIC spendable; available: $spendable EPIC. Coins still confirming count $_temp0.';
  }

  @override
  String get deskInvPayerNodeDownTitle => 'The node is not answering';

  @override
  String get deskInvPayerNodeDownText =>
      'The wallet cannot check the balance, so it cannot pay. Approve works again once the node answers; you can pick another node in Settings › Node.';

  @override
  String get deskInvPayerPaid =>
      'This invoice is paid. Nothing more can be paid on it.';

  @override
  String get deskInvPayerDeclinedText =>
      'You declined this invoice. Nothing was paid.';

  @override
  String get deskInvPayerBack => 'Back to Invoices';

  @override
  String deskInvPayerApproveTitle(String amount, String fee, String service) {
    return 'Pay $amount EPIC + $fee fee to $service?';
  }

  @override
  String deskInvPayerApproveText(String total) {
    return '$total EPIC leaves this wallet. Enter the wallet password to approve.';
  }

  @override
  String get deskInvPayerPassword => 'Wallet password';

  @override
  String get deskInvPayerWrongPassword => 'Wrong password. Nothing was paid.';

  @override
  String get deskInvPayerEnterPassword => 'Enter the wallet password.';

  @override
  String get deskInvPayerPay => 'Pay';

  @override
  String get deskInvPayerCancel => 'Cancel';

  @override
  String get deskInvPayerClose => 'Close';

  @override
  String get deskInvPayerNodeDownPay =>
      'The node is not answering. Nothing was paid.';

  @override
  String get deskInvPayerAlreadyAnswered =>
      'This invoice was already answered. Nothing more was paid.';

  @override
  String get deskInvPayerCannotPay =>
      'This invoice cannot be paid. Nothing was paid.';

  @override
  String get deskInvPayerNotDeliveredToast => 'Signed, not delivered';

  @override
  String get deskInvPayerNotDeliveredToastText =>
      'The Epicbox server is not answering. Retry it under Invoices › Pay; no second approval.';

  @override
  String get deskInvPayerRetryFailed => 'Still not delivered';

  @override
  String get deskInvPayerRetryFailedText =>
      'The Epicbox server is not answering. The payment stays signed on this computer.';

  @override
  String get deskInvPayerOnItsWay =>
      'Already on its way: it cannot be cancelled.';

  @override
  String get deskInvPayerCannotCheck =>
      'Cannot check the network now; try again when the node is reachable.';

  @override
  String get deskInvPayerCancelled => 'Payment cancelled';

  @override
  String get deskInvPayerDeclined => 'Invoice declined. Nothing was paid.';

  @override
  String get deskInvPayerLocked =>
      'This invoice cannot be paid: it is locked until a later block. Nothing was paid.';

  @override
  String get deskInvPayerRelayDownPay =>
      'The Epicbox server is not answering. Nothing was paid.';

  @override
  String get deskInvSetTitle => 'Invoices';

  @override
  String get deskInvSetExpiry => 'Time to pay';

  @override
  String get deskInvSetExpiryHint =>
      'How long an invoice you issue stays payable, and how long one you receive waits for you. At most 48 hours.';

  @override
  String deskInvSetHours(int hours) {
    return '$hours hours';
  }

  @override
  String get deskInvSetReceiveHint =>
      'Ask a paired contact to pay you, or save the invoice as a file.';

  @override
  String get helpButton => 'Help';

  @override
  String get helpSearchHint => 'Search help';

  @override
  String get helpEnglishOnly => 'Help is in English for now.';

  @override
  String get helpLanguageLabel => 'Help language';

  @override
  String helpNoMatch(String query) {
    return 'No help matches “$query”';
  }

  @override
  String helpMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count topics',
      one: '1 topic',
    );
    return '$_temp0';
  }

  @override
  String get helpShowHandshake => 'Show how it works';

  @override
  String get helpMoreInSection => 'More in this section';

  @override
  String get sendBalanceAfter => 'Balance after';

  @override
  String get sendAvailableWhileConfirms => 'Available while this confirms';

  @override
  String get sendSpendableUntilChangeHint =>
      'The change comes back once the payment confirms.';

  @override
  String serverSwitched(String host) {
    return 'Switched to $host';
  }

  @override
  String get methodDirect => 'Link';

  @override
  String get methodSendDirectLine =>
      'The recipient’s wallet must be open. An onion address goes over Tor.';

  @override
  String methodArtSpokenLink(String method) {
    return '$method: the payment goes straight to the recipient’s wallet, which must be open';
  }

  @override
  String methodArtSpokenQr(String method) {
    return '$method: a code passes from one device to the device next to it';
  }

  @override
  String methodArtSpokenFile(String method) {
    return '$method: a payment file is handed over, a response file comes back, then the sender finalizes';
  }

  @override
  String get methodReceiveEpicboxShort => 'Share the address to get paid.';

  @override
  String get methodReceiveEpicboxMore =>
      'The Epicbox server holds a payment until this wallet opens.';

  @override
  String get methodReceiveDirectTitle => 'Straight to this wallet.';

  @override
  String get methodReceiveDirectLine => 'Works while the app is open.';

  @override
  String methodLineOverTor(String line) {
    return '$line Over Tor.';
  }

  @override
  String get torNeeds => 'Link · Tor needs Tor.';

  @override
  String get torTurnOff => 'Turn Tor off';

  @override
  String get torTurnOffCaption =>
      'Applies to every connection, not only this payment.';

  @override
  String get torNotConnectedNotice => 'Tor is not connected.';

  @override
  String get torWaiting => 'Waiting for Tor';

  @override
  String get torWordNotConnected => 'Not connected';

  @override
  String get torSettingsLink => 'Tor settings';

  @override
  String get torNetworkLabel => 'Tor network';

  @override
  String get torNetworkHint =>
      'Network activity goes through the Tor network. To get paid at a Tor address, turn on Link · Tor in Settings › Payments.';

  @override
  String get receiveTabDirect => 'Link';

  @override
  String get receiveDirectNeedsTor => 'Link · Tor needs Tor.';

  @override
  String get walletDefaultName => 'Wallet';

  @override
  String walletDefaultNameNumbered(int number) {
    return 'Wallet $number';
  }

  @override
  String get netStatusOverTor => 'over Tor';

  @override
  String get torWayOver => 'Over Tor';

  @override
  String get torWayWaiting => 'Waiting for Tor';

  @override
  String get torWayNotConnected => 'Tor is not connected.';

  @override
  String sendUsesAllOutputs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uses all $count outputs · change 1 output',
      one: 'Uses its 1 output · change 1 output',
    );
    return '$_temp0';
  }

  @override
  String get deskErrSomethingWrong => 'Something went wrong';

  @override
  String get deskErrWrongPassword => 'Wrong password';

  @override
  String get deskErrPhraseInvalid => 'Recovery phrase not valid';

  @override
  String get deskErrWalletExists => 'A wallet exists already';

  @override
  String get deskErrWalletNotFound => 'No wallet found';

  @override
  String get deskErrNodeNotAnswering => 'Node not answering';

  @override
  String get deskErrNotEnoughFunds => 'Not enough EPIC';

  @override
  String get deskErrNotTxFile => 'Not a payment file for this wallet';

  @override
  String get deskErrEpicboxUnreachable => 'Epicbox server not reachable';

  @override
  String get deskErrNotHttpAddress => 'Not an http(s) address';

  @override
  String get deskErrPlainHttp => 'Plain HTTP not confirmed';

  @override
  String get deskErrNotOnion => 'Not an onion address';

  @override
  String get deskErrTorNotConnected => 'Tor is not connected';

  @override
  String get deskErrOnionUnreachable =>
      'The recipient’s wallet is not reachable over Tor. Epicbox delivers a payment while it is offline';

  @override
  String get deskErrWalletBusy => 'Wallet busy. Try again in a moment.';

  @override
  String get deskErrDbDamaged => 'Wallet database damaged';

  @override
  String get deskErrPaymentExpired => 'Payment expired';

  @override
  String get deskErrInvoiceNotFound => 'Invoice not found';

  @override
  String get deskErrAmountMismatch => 'Amount differs from the invoice';

  @override
  String get deskErrInvoicePaid => 'Invoice already paid';

  @override
  String get deskErrInvoiceLocked => 'Invoice locked until a later block';

  @override
  String get deskErrInvoiceChanged => 'Invoice changed';

  @override
  String get deskErrNotAccepted => 'Not accepted';

  @override
  String deskErrNotAcceptedDetail(String detail) {
    return 'Not accepted: $detail';
  }

  @override
  String get deskErrDisk => 'Disk error';

  @override
  String deskErrDiskDetail(String detail) {
    return 'Disk error: $detail';
  }

  @override
  String get deskErrTorMissing => 'Tor not included in this build';

  @override
  String get deskErrTorNetwork => 'Cannot reach the Tor network';

  @override
  String get deskErrTorClock => 'The computer’s clock is wrong';

  @override
  String get deskErrOnionNotPublished => 'Onion address not published';

  @override
  String get deskErrTorStart => 'Tor did not start';

  @override
  String get deskErrTorStopped => 'Tor stopped';

  @override
  String get deskErrScanRunning => 'A scan is already running.';

  @override
  String get deskErrCancelRefused =>
      'Not cancelled: the node already has this payment.';

  @override
  String get deskErrWalletLocked => 'The wallet is locked';

  @override
  String get deskErrWalletLocking => 'The wallet is locking';

  @override
  String deskErrDbDamagedDetail(String detail) {
    return 'The wallet database is damaged. $detail';
  }

  @override
  String deskErrWalletClosed(String detail) {
    return 'Wallet closed: $detail. Unlock again.';
  }

  @override
  String deskErrNotChanged(String detail) {
    return 'Not changed: $detail';
  }

  @override
  String deskErrPasswordShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Use at least $count characters',
      one: 'Use at least $count character',
    );
    return '$_temp0';
  }

  @override
  String get deskErrWalletNotListed => 'Wallet not in the list';

  @override
  String get deskErrUpdateApp => 'Update the app to change the list';

  @override
  String get deskErrListNotChanged => 'Wallet list not changed';

  @override
  String get deskErrOpenToDelete => 'Open the wallet to delete it';

  @override
  String get deskErrEnterPassword => 'Enter the password';

  @override
  String get deskErrFolderNotFound => 'Wallet folder not found';

  @override
  String deskErrAlreadyHere(String name) {
    return 'This wallet is already here: $name';
  }

  @override
  String get deskErrTestNet => 'This is a test wallet and cannot be imported.';

  @override
  String get deskErrWalletInApp => 'This wallet is in the app already.';

  @override
  String get deskErrWalletNotFoundSearch => 'Wallet not found. Search again.';

  @override
  String get deskErrEnterOldPassword => 'Enter the old password';

  @override
  String deskErrOldPasswordShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The old password is short. Choose a new one of at least $count characters.',
      one:
          'The old password is short. Choose a new one of at least $count character.',
    );
    return '$_temp0';
  }

  @override
  String get deskErrSeedUnreadable => 'The wallet.seed file could not be read';

  @override
  String get deskErrNotSeedFile => 'Not a wallet.seed file';

  @override
  String deskErrAlreadyInApp(String name) {
    return 'Already in the app as $name';
  }

  @override
  String get deskErrWrongOldPassword => 'Wrong old password';

  @override
  String get deskErrListNotSaved => 'Wallet list not saved';

  @override
  String get deskErrProofSeedRead => 'Recovery phrase read';

  @override
  String get deskErrProofWalletCreated => 'Wallet created';

  @override
  String deskErrProofContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts added',
      one: '1 contact added',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofNode(String name) {
    return 'Node $name added to the node list';
  }

  @override
  String get deskErrProofFolderUnchanged => 'Old folder unchanged';

  @override
  String get deskErrProofFolderChanged =>
      'Old folder changed by another program';

  @override
  String deskErrProofHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'History: $count transactions',
      one: 'History: 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get deskErrProofHistoryAlready => 'History already imported';

  @override
  String get deskErrProofHistoryNone =>
      'No history in the old folder; the scan restores the balance';

  @override
  String get deskErrProofHistoryOld =>
      'History in an older database format is not readable; the scan restores the balance';

  @override
  String get deskErrProofHistoryBusy =>
      'History not imported: the older wallet is running. It is imported at the next unlock';

  @override
  String get deskErrProofHistoryOther =>
      'History not imported: it belongs to another wallet';

  @override
  String get deskErrProofHistoryUnreadable =>
      'History not imported: the old database could not be read; the scan restores the balance';

  @override
  String get deskErrNodeNoAnswer => 'The node did not answer';

  @override
  String get deskErrNotPosted => 'Not posted';

  @override
  String get deskErrNotEpicboxAddress => 'Not an Epicbox address';

  @override
  String get deskErrFileNotSaved =>
      'File not saved. The payment waits in Activity; cancel it there to free the coins.';

  @override
  String get deskErrTorOffSend =>
      'Tor is off. Turn on Tor to send to an onion address.';

  @override
  String get deskErrTorConnecting =>
      'Tor is still connecting. Try again in a moment.';

  @override
  String get deskErrRecipientNoAnswer =>
      'The recipient’s wallet did not answer or refused.';

  @override
  String get deskErrRecipientNoAnswerWaits =>
      'The recipient’s wallet did not answer or refused. The payment waits in Activity; cancel it there to free the coins.';

  @override
  String get deskErrNotDelivered =>
      'Not delivered. The payment waits in Activity; cancel it there to free the coins.';

  @override
  String get deskErrInterruptedLock =>
      'Interrupted by the lock. It may have gone out: check Activity after unlocking.';

  @override
  String deskErrStoredWaits(String detail) {
    return '$detail. The payment waits in Activity; cancel it there to free the coins.';
  }

  @override
  String get deskErrNodeRefused =>
      'Signed by both wallets, but the node refused it. Cancel it in Activity to free the coins.';

  @override
  String get deskErrFileNotReadable => 'File not readable';

  @override
  String get deskErrNotTxFile2 => 'Not a payment file';

  @override
  String get deskErrResponseNotSaved => 'Response file not saved';

  @override
  String get deskErrCannotCancel => 'This payment cannot be cancelled';

  @override
  String get deskErrNoLocalNode => 'No local node in this build';

  @override
  String get deskErrLocalNodeStopped => 'Local node stopped';

  @override
  String get deskErrNotChangedLocked => 'Not changed: the wallet was locked';

  @override
  String deskErrLocalNodeNotStarted(String detail) {
    return 'Local node not started: $detail';
  }

  @override
  String get deskErrUnknown => 'unknown error';

  @override
  String get deskErrNotServerName => 'Not a server name';

  @override
  String deskErrPortInUse(int port) {
    return 'Port $port in use';
  }

  @override
  String deskErrPortUnavailable(int port) {
    return 'Port $port not available';
  }

  @override
  String get deskErrStoppedWithError => 'Stopped with an error';

  @override
  String get deskErrPasswordNotChanged =>
      'Password not changed. The current password still opens the wallet.';

  @override
  String get deskErrHistOtherWallet => 'Another wallet’s data';

  @override
  String get deskErrHistOtherChain => 'Wrong network';

  @override
  String get deskErrHistNotOurs => 'Not a wallet data file';

  @override
  String get deskErrHistNewer => 'Newer file';

  @override
  String get deskErrHistDamaged => 'File damaged';

  @override
  String get deskErrOldGui => 'Older Epic Wallet';

  @override
  String get deskErrOldCli => 'The epic program';

  @override
  String get deskErrOldPicked => 'Chosen folders';

  @override
  String get deskErrHistTooLarge => 'The file is too large to be one.';

  @override
  String get deskErrHistChains => 'The file is from another network.';

  @override
  String get deskErrHistOtherWalletText =>
      'The file was exported from a wallet with a different recovery phrase.';

  @override
  String get deskErrHistNewerText =>
      'A newer version of the app made this file. Update the app, then import it.';

  @override
  String get deskErrHistDamagedText => 'The file is incomplete or was changed.';

  @override
  String get deskErrHistNotOursText => 'The file was not made by BT Wallet.';

  @override
  String get deskDataHttpEnter => 'Enter the recipient’s address';

  @override
  String get deskDataHttpScheme => 'Start with https:// or http://';

  @override
  String get deskDataHttpOnion => 'Onion addresses need Tor';

  @override
  String get deskDataHttpNot => 'Not an http(s) address';

  @override
  String get deskDataHttpPort => 'Port must be 1 to 65535';

  @override
  String get deskDataUpdTimeout => 'The update server did not answer.';

  @override
  String get deskDataUpdUnreachable =>
      'The update server could not be reached.';

  @override
  String deskDataUpdStatus(int status) {
    return 'Update server error ($status).';
  }

  @override
  String get deskDataUpdNone =>
      'No desktop update information is published yet.';

  @override
  String get deskNodeBehind => 'Behind';

  @override
  String get deskNodeNotAnswering => 'Not answering';

  @override
  String get deskNodeChecking => 'Checking';

  @override
  String get deskNodeStarting => 'Starting';

  @override
  String get deskNodeStalled => 'Stalled';

  @override
  String get deskNodeFailed => 'Failed';

  @override
  String get deskNodeStopped => 'Stopped';

  @override
  String get deskNodeMarkerNoAnswer => 'no answer';

  @override
  String deskNodeMarkerBehind(String count) {
    return '$count behind';
  }

  @override
  String get deskNodeMarkerStarting => 'starting';

  @override
  String get deskNodeMarkerStalled => 'stalled';

  @override
  String get deskNodeMarkerFailed => 'failed';

  @override
  String get deskNodeMarkerStopped => 'stopped';

  @override
  String deskNodeHostSince(String host, String time) {
    return '$host · since $time';
  }

  @override
  String get deskNodeNotAnsweringLine => 'The node is not answering.';

  @override
  String deskNodeLatency(String ms) {
    return '$ms ms';
  }

  @override
  String deskNodeLatencyOverTor(String ms) {
    return '$ms ms over Tor';
  }

  @override
  String deskNodeNewerOut(String version) {
    return '$version is out';
  }

  @override
  String get deskNodeBehindLine => 'Behind the network; catching up.';

  @override
  String deskNodeHeightOf(String height, String total) {
    return '$height of $total';
  }

  @override
  String get deskNodeAtTip => 'synced';

  @override
  String get deskNodeLocal => 'Local node';

  @override
  String get deskNodeConnectingPeers => 'Connecting to peers';

  @override
  String deskNodeUsingUntilSynced(String host) {
    return 'Using $host until it is synced.';
  }

  @override
  String get deskNodeNothingUntilSynced =>
      'Nothing can be sent until it is synced.';

  @override
  String deskNodePeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peers',
      one: '$count peer',
    );
    return '$_temp0';
  }

  @override
  String deskNodeRunning(String duration) {
    return 'running $duration';
  }

  @override
  String deskNodeStillUsing(String host) {
    return 'Still using $host; the local node takes over shortly.';
  }

  @override
  String get deskNodeNoProgress =>
      'No progress for 5 min. Restarted once already.';

  @override
  String deskNodeUsingMeanwhile(String host) {
    return 'Using $host meanwhile.';
  }

  @override
  String get deskNodeStartIt => 'Start it under Settings › Node.';

  @override
  String deskNodeFailPort(String port) {
    return 'port $port is in use by another program';
  }

  @override
  String get deskNodeFailDisk => 'not enough disk space';

  @override
  String get deskNodeFailMissing => 'the node program is missing';

  @override
  String get deskNodeFailExited => 'the node program stopped';

  @override
  String deskNodeFailExitedCode(String code) {
    return 'the node program stopped (exit code $code)';
  }

  @override
  String get deskNodeFailDefault => 'the node did not start';

  @override
  String get deskNodeStageWaiting => 'connecting to peers';

  @override
  String get deskNodeStageHeaders => 'headers';

  @override
  String get deskNodeStageChainDownload => 'chain state download';

  @override
  String get deskNodeStageKernels => 'checking the chain';

  @override
  String get deskNodeStageRangeProofs => 'checking range proofs';

  @override
  String get deskNodeStageProcessing => 'processing the chain state';

  @override
  String get deskNodeStageBlocks => 'blocks';

  @override
  String get deskNodeStageCompacting => 'compacting';

  @override
  String get deskNodeStageStopping => 'stopping';

  @override
  String get deskNodeStageSyncing => 'syncing';

  @override
  String get deskNodeLineWaiting => 'Connecting to peers';

  @override
  String deskNodeLineHeaders(String done, String total) {
    return 'Headers · $done of $total';
  }

  @override
  String get deskNodeLineHeadersBare => 'Headers';

  @override
  String deskNodeLineChain(String done, String total) {
    return 'Chain state · $done of $total GB';
  }

  @override
  String get deskNodeLineChainBare => 'Chain state';

  @override
  String deskNodeLineKernels(String done, String total) {
    return 'Checking the chain · $done of $total million';
  }

  @override
  String get deskNodeLineKernelsBare => 'Checking the chain';

  @override
  String deskNodeLineRangeProofs(String done, String total) {
    return 'Checking range proofs · $done of $total million';
  }

  @override
  String get deskNodeLineRangeProofsBare => 'Checking range proofs';

  @override
  String get deskNodeLineProcessing => 'Processing the chain state';

  @override
  String deskNodeLineBlocks(String done, String total) {
    return 'Blocks · $done of $total';
  }

  @override
  String get deskNodeLineBlocksBare => 'Blocks';

  @override
  String get deskNodeLineCompacting => 'Compacting the chain data';

  @override
  String get deskNodeLineStopping => 'Stopping…';

  @override
  String get deskNodeLineSyncing => 'Syncing';

  @override
  String deskNodeDurationHm(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String deskNodeDurationM(int minutes) {
    return '$minutes min';
  }

  @override
  String get deskTorNetworkLabel => 'Tor network';

  @override
  String get deskTorNetworkHint =>
      'Network activity goes through the Tor network.';

  @override
  String get deskTorNodeOver => 'Over Tor';

  @override
  String get deskTorNodeNotEncrypted => 'Not encrypted past Tor';

  @override
  String get deskTorNodeWaits => 'Waits until Tor is connected.';

  @override
  String get deskRecvTitle => 'Receive';

  @override
  String get deskRecvReceiving => 'Receiving';

  @override
  String deskRecvTurnOnFailed(String method) {
    return '$method not turned on';
  }

  @override
  String deskRecvTurnOffFailed(String method) {
    return '$method not turned off';
  }

  @override
  String get deskRecvOtherWays => 'Other ways to receive';

  @override
  String get deskRecvSettings => 'Settings';

  @override
  String get deskRecvTorNotConnected => 'Tor is not connected.';

  @override
  String get deskRecvTorStarting => 'Tor is starting.';

  @override
  String get deskRecvTorDownText =>
      'Tor could not connect. Retry, or turn Tor off.';

  @override
  String get deskRecvTorStartingText =>
      'Addresses become reachable when Tor connects.';

  @override
  String get deskRecvTryAgain => 'Try again';

  @override
  String get deskRecvTagPaused => 'Paused';

  @override
  String get deskRecvTagStarting => 'Starting';

  @override
  String get deskRecvTagNotReachable => 'Not reachable';

  @override
  String get deskRecvAddressUnreadable =>
      'The address could not be read. Open Receive again in a moment.';

  @override
  String get deskRecvEpicboxAddress => 'Legacy Epicbox address';

  @override
  String get deskRecvCopyEpicbox => 'Copy Epicbox address';

  @override
  String get deskRecvEpicboxIntro => 'Share it to get paid.';

  @override
  String get deskRecvCheckSix =>
      'When reading it out, check the first six and last six characters.';

  @override
  String get deskRecvHttpAddress => 'Link · HTTP address';

  @override
  String get deskRecvCopyHttp => 'Copy Link · HTTP address';

  @override
  String get deskRecvHttpIntro =>
      'For wallets on the same local network, while this wallet is open.';

  @override
  String get deskRecvDirectTor => 'Link · Tor address';

  @override
  String get deskRecvTorAddress => 'Link · Tor address';

  @override
  String get deskRecvCopyTor => 'Copy Tor address';

  @override
  String get deskRecvTorOnion =>
      'Some wallets show the address without .onion; both are the same address.';

  @override
  String get deskRecvFiles => 'Payment files';

  @override
  String get deskRecvSignTitle => 'Sign a payment file';

  @override
  String get deskRecvOpen => 'Open';

  @override
  String get deskRecvFinalizeTitle => 'Finalize a response file';

  @override
  String deskRecvSwitchLabel(String title) {
    return '$title, receiving';
  }

  @override
  String get deskSendStrategySmallest => 'Smallest';

  @override
  String get deskSendStrategyAll => 'All';

  @override
  String get deskSendBalanceAfter => 'Balance after';

  @override
  String get deskSendSpendableWhile => 'Available while this confirms';

  @override
  String deskSendSplitLine(int outputs, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      outputs,
      locale: localeName,
      other: 'Change split into $outputs outputs (+$fee EPIC fee)',
      one: 'Change split into $outputs output (+$fee EPIC fee)',
    );
    return '$_temp0';
  }

  @override
  String deskSendSplitWhy(int outputs, String each) {
    String _temp0 = intl.Intl.pluralLogic(
      outputs,
      locale: localeName,
      other:
          'So the next payment does not wait for this one to confirm. Change comes back as $outputs outputs of about $each EPIC instead of one.',
      one:
          'So the next payment does not wait for this one to confirm. Change comes back as $outputs output of about $each EPIC instead of one.',
    );
    return '$_temp0';
  }

  @override
  String get deskSendSplitWhyLabel => 'Why the change is split';

  @override
  String deskSendLockNoChange(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No change: $count outputs spent exactly, nothing waits.',
      one: 'No change: 1 output spent exactly, nothing waits.',
    );
    return '$_temp0';
  }

  @override
  String deskSendLockAll(int count, String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks confirmations',
      one: '1 confirmation',
    );
    String _temp1 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks confirmations',
      one: '1 confirmation',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Everything is locked: $count outputs, $amount EPIC, until $_temp0.',
      one: 'Everything is locked: 1 output, $amount EPIC, until $_temp1.',
    );
    return '$_temp2';
  }

  @override
  String deskSendLockSome(int count, String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks confirmations',
      one: '1 confirmation',
    );
    String _temp1 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks confirmations',
      one: '1 confirmation',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outputs locked, $amount EPIC, until $_temp0.',
      one: '1 output locked, $amount EPIC, until $_temp1.',
    );
    return '$_temp2';
  }

  @override
  String deskSendStrategyLine(int count, String strategy) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Strategy for this payment: $strategy · $count outputs.',
      one: 'Strategy for this payment: $strategy · 1 output.',
    );
    return '$_temp0';
  }

  @override
  String deskSendReviewSplit(int outputs, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      outputs,
      locale: localeName,
      other: 'Change split into $outputs outputs (+$fee EPIC).',
      one: 'Change split into $outputs output (+$fee EPIC).',
    );
    return '$_temp0';
  }

  @override
  String deskSendReviewSetAsideNone(String locked) {
    return '$locked EPIC goes out as it is; nothing is set aside.';
  }

  @override
  String deskSendReviewSetAsideAll(String locked, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '($blocks blocks)',
      one: '(1 block)',
    );
    return 'Everything: $locked EPIC is set aside until this payment confirms $_temp0. Nothing stays spendable.';
  }

  @override
  String deskSendReviewSetAsideEverything(String locked, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '($blocks blocks)',
      one: '(1 block)',
    );
    return '$locked EPIC is set aside until this payment confirms $_temp0. Nothing else is spendable meanwhile.';
  }

  @override
  String deskSendReviewSetAsideSome(
    String locked,
    int blocks,
    String spendable,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '($blocks blocks)',
      one: '(1 block)',
    );
    return '$locked EPIC is set aside until this payment confirms $_temp0. $spendable EPIC stays spendable.';
  }

  @override
  String get deskSendFactLocks => 'Locks';

  @override
  String get deskSendFactStrategy => 'Strategy';

  @override
  String deskSendFactStrategyValue(String strategy) {
    return '$strategy outputs, for this payment';
  }

  @override
  String get deskSendAdvSmallest => '· Smallest outputs';

  @override
  String get deskSendAdvSmallestNoSplit =>
      '· Smallest outputs, change not split';

  @override
  String get deskSendAdvAll => '· All outputs';

  @override
  String get deskSendAdvAllNoSplit => '· All outputs, change not split';

  @override
  String get deskSendAdvanced => 'Send options';

  @override
  String get deskSendAdvStrategy => 'Strategy for this payment';

  @override
  String get deskSendAdvSmallestText =>
      'Spends the smallest outputs that cover the amount; the rest stays spendable.';

  @override
  String get deskSendAdvAllText =>
      'Spends every spendable output and returns one change output. Everything is locked until it confirms; fewer, larger outputs afterwards.';

  @override
  String get deskSendDefaultTag => 'default';

  @override
  String get deskSendAdvAllNote => 'Sending everything spends every output.';

  @override
  String get deskSendAdvSplit => 'Split change';

  @override
  String get deskSendAdvSplitText =>
      'Returns the change as several outputs when few would be left, so the next payment does not wait.';

  @override
  String get deskSendAdvDefaults => 'For this payment only. Defaults: ';

  @override
  String get deskSendAdvOutputsLink => 'Outputs';

  @override
  String get deskSendPickNone => 'No contacts yet';

  @override
  String get deskSendPickNoneText =>
      'Save recipients in Contacts, then choose one here.';

  @override
  String get deskSendPickOpen => 'Open contacts';

  @override
  String deskSendPickNoMatch(String query) {
    return 'No contact matches “$query”.';
  }

  @override
  String get deskSendPickTitle => 'Choose contact';

  @override
  String get deskSendPickDesc => 'The address fills the recipient field.';

  @override
  String get deskSendPickSearch => 'Search contacts';

  @override
  String get deskSendTitle => 'Send';

  @override
  String get deskSendErrNoAddress => 'Add an address to send to.';

  @override
  String get deskSendErrEpicbox => 'This is not a valid Epicbox address.';

  @override
  String get deskSendErrOwn => 'This is the wallet’s own address.';

  @override
  String get deskSendNoAnswer =>
      'The recipient did not answer. Nothing was sent.';

  @override
  String get deskSendTorOnFailed => 'Tor not turned on';

  @override
  String get deskSendTorOffFailed => 'Tor not turned off';

  @override
  String get deskSendEpicboxOnFailed => 'Epicbox not turned on';

  @override
  String get deskSendNothingSpendable => 'Nothing spendable to send.';

  @override
  String get deskSendAllFailed =>
      'Could not work out how much can be sent. Try again in a moment.';

  @override
  String get deskSendErrAmountEnter => 'Enter an amount.';

  @override
  String get deskSendErrAmountDecimals => 'EPIC has at most 8 decimals.';

  @override
  String get deskSendErrAmountZero => 'The amount must be more than 0.';

  @override
  String get deskSendErrAmountMore => 'More than the available balance.';

  @override
  String get deskSendFileReadyTitle => 'Payment file ready';

  @override
  String get deskSendFileReadyText =>
      'Give this file to the recipient, then finish the payment with the response file that comes back.';

  @override
  String get deskSendFinalize => 'Finalize';

  @override
  String get deskSendNewSend => 'Send another';

  @override
  String get deskSendNodeNotSynced => 'Node not synced';

  @override
  String get deskSendNodeSyncing =>
      'Sending is possible once the node has synced.';

  @override
  String get deskSendTorBlocked => 'Tor is not connected';

  @override
  String get deskSendTorBlockedText =>
      'Nothing is sent until it is, or until Tor is turned off.';

  @override
  String get deskSendTorStarting => 'Tor is starting';

  @override
  String get deskSendTorStartingText => 'Sending waits for Tor.';

  @override
  String get deskSendEpicboxOff => 'Epicbox is off';

  @override
  String deskSendEpicboxOffTab(String method) {
    return 'Turn on Legacy Epicbox address to send by Epicbox, or use $method.';
  }

  @override
  String get deskSendEpicboxTurnOn => 'Turn on Legacy Epicbox address';

  @override
  String get deskSendDoneViaEpicbox =>
      'Handed to Epicbox. Completes when the recipient answers.';

  @override
  String get deskSendViewTx => 'View in Activity';

  @override
  String get deskSendFailedTitle => 'Send failed';

  @override
  String get deskSendReviewAgain => 'Review again';

  @override
  String get deskSendTo => 'To';

  @override
  String get deskSendToHelp =>
      'Paste an address or payment link, or type a contact’s name.';

  @override
  String get deskSendToHint => 'Address, payment link or contact';

  @override
  String get deskSendToSem => 'Recipient';

  @override
  String get deskSendClearTo => 'Clear recipient';

  @override
  String get deskSendContacts => 'Contacts';

  @override
  String get deskSendNeedsTor => 'Link · Tor needs Tor';

  @override
  String get deskSendNeedsTorText =>
      'An onion address can only be reached over Tor.';

  @override
  String get deskSendNoTorBuild => 'Tor is not in this build.';

  @override
  String get deskSendTurnOnTor => 'Turn on Tor';

  @override
  String get deskSendHttpClearnet => 'Link · HTTP goes directly, without Tor.';

  @override
  String get deskSendClear => 'Clear';

  @override
  String get deskSendAmount => 'Amount';

  @override
  String get deskSendAvailableNone => 'Available —';

  @override
  String deskSendAvailable(String amount) {
    return 'Available $amount EPIC';
  }

  @override
  String get deskSendAmountSem => 'Amount in EPIC';

  @override
  String get deskSendAllButton => 'Max';

  @override
  String get deskSendConfirmingHidden =>
      'Part of the balance is still confirming and cannot be sent yet.';

  @override
  String deskSendConfirming(String amount) {
    return '$amount EPIC is still confirming and cannot be sent yet.';
  }

  @override
  String get deskSendMessage => 'Message';

  @override
  String get deskSendMessageHelp => 'The recipient sees it.';

  @override
  String get deskSendHintSent => 'Sent.';

  @override
  String get deskSendHintNode => 'Waiting for the node to sync.';

  @override
  String get deskSendHintEpicbox => 'Waiting for Epicbox to connect.';

  @override
  String get deskSendHintTorWait => 'Waiting for Tor to connect.';

  @override
  String get deskSendHintTorBlocked => 'Retry Tor, or turn it off.';

  @override
  String get deskSendHintNeedsTor => 'Turn on Tor to send to an onion address.';

  @override
  String get deskSendHintFix => 'Fix the marked fields.';

  @override
  String get deskSendHintChecking => 'Checking the fee for this amount.';

  @override
  String get deskSendHintDefault => 'Nothing is sent before the review.';

  @override
  String get deskSendReviewWaitTor => 'Waiting for Tor';

  @override
  String get deskSendReviewTorOff => 'Tor not connected';

  @override
  String get deskSendReview => 'Review';

  @override
  String get deskSendSummary => 'Summary';

  @override
  String get deskSendNetworkFee => 'Network fee';

  @override
  String get deskSendTotal => 'Total';

  @override
  String get deskSendUpdating => 'Balance updating while the wallet scans.';

  @override
  String get deskSendFileLine1 => 'No connection needed.';

  @override
  String get deskSendMatching => 'Matching contacts';

  @override
  String deskSendMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts match',
      one: '1 contact matches',
    );
    return '$_temp0';
  }

  @override
  String get deskSendWrongPassword => 'Wrong password.';

  @override
  String get deskSendNotConfirmed =>
      'Not confirmed. Check Activity before sending again.';

  @override
  String get deskSendViaEpicbox => 'Epicbox (the recipient can be offline)';

  @override
  String get deskSendViaDirect =>
      'Link · HTTP (the recipient’s wallet must be open)';

  @override
  String get deskSendViaTor =>
      'Link · Tor (the recipient’s wallet must be open)';

  @override
  String get deskSendViaFile => 'Payment file';

  @override
  String deskSendUsesAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uses all $count outputs · change 1 output',
      one: 'Uses its 1 output · change 1 output',
    );
    return '$_temp0';
  }

  @override
  String get deskSendReviewTitle => 'Check and send';

  @override
  String get deskSendReviewDesc =>
      'A payment cannot be undone once it is posted.';

  @override
  String get deskSendFactTo => 'To';

  @override
  String get deskSendCheckChars =>
      'Check the highlighted characters against what the recipient gave.';

  @override
  String get deskSendFactMessage => 'Message';

  @override
  String get deskSendPassword => 'Password';

  @override
  String get deskSendBusyFile => 'Creating the file.';

  @override
  String get deskSendBusyTor =>
      'Reaching the recipient’s wallet over Tor… This can take a while. Keep the app open.';

  @override
  String get deskSendBusy =>
      'Sending. This can take a few seconds; keep this window open.';

  @override
  String get deskSendBack => 'Back';

  @override
  String get deskSendSending => 'Sending';

  @override
  String deskSendConfirm(String amount) {
    return 'Send $amount EPIC';
  }

  @override
  String deskSendEpicboxSwitched(String domain) {
    return 'Switched to $domain';
  }

  @override
  String get deskFinOpenFolder => 'Open folder';

  @override
  String get deskFinFolderNotOpened => 'Folder not opened';

  @override
  String get deskFinWrongType => 'Not a response file';

  @override
  String get deskFinWrongTypeText =>
      'The file is not a response file. Choose the file the recipient sent back.';

  @override
  String get deskFinUnreadable => 'File not readable';

  @override
  String get deskFinUnreadableText =>
      'The file could not be read. It may be damaged or still being copied.';

  @override
  String get deskFinFailed => 'Finalizing failed';

  @override
  String get deskFinFailedText =>
      'The wallet could not finalize this file. It may belong to another transaction or be finalized already.';

  @override
  String get deskFinNotPosted => 'Not posted';

  @override
  String get deskFinNotPostedText =>
      'The transaction was finalized but the node did not accept it. Check the node, then try again.';

  @override
  String get deskFinPickTitle => 'Response file';

  @override
  String get deskFinPosted => 'Payment posted';

  @override
  String get deskFinTitle => 'Finalize a response file';

  @override
  String get deskFinTryAgain => 'Try again';

  @override
  String get deskFinPostedText =>
      'The payment was finalized and posted to the network. Follow it in Activity.';

  @override
  String get deskFinAnother => 'Finalize another file';

  @override
  String get deskFinViewActivity => 'View in Activity';

  @override
  String get deskFinBusy => 'Finalizing and posting';

  @override
  String get deskFinChoose => 'Choose a response file';

  @override
  String get deskFinChooseFile => 'Choose file';

  @override
  String get deskImpWrongType => 'Not a payment file';

  @override
  String get deskImpWrongTypeText =>
      'Not a payment file. Choose the .tx file the sender gave.';

  @override
  String get deskImpUnreadable => 'File not readable';

  @override
  String get deskImpUnreadableText =>
      'The file could not be read. It may be damaged or still being copied.';

  @override
  String get deskImpNoPlace => 'Nothing signed';

  @override
  String get deskImpNoPlaceText =>
      'No place was chosen for the response file, so nothing was signed.';

  @override
  String get deskImpFailed => 'Signing failed';

  @override
  String get deskImpFailedText =>
      'The wallet could not sign this file. It may be for another wallet or already used.';

  @override
  String deskImpFailedDetail(String detail) {
    return 'The wallet could not sign this file. It may be for another wallet or already used. $detail.';
  }

  @override
  String get deskImpPickTitle => 'Payment file';

  @override
  String get deskImpTitle => 'Sign a payment file';

  @override
  String get deskImpNoticeTitle => 'Signing does not spend anything';

  @override
  String get deskImpNoticeText =>
      'Send the response file back to the sender the same way the file came.';

  @override
  String get deskImpSaved => 'Response saved';

  @override
  String get deskImpSavedText =>
      'Send the response file back to the sender. The EPIC arrives once the sender finalizes it.';

  @override
  String get deskImpAmount => 'Amount ';

  @override
  String get deskImpAnother => 'Sign another file';

  @override
  String get deskImpBusy => 'Signing the file';

  @override
  String get deskImpChoose => 'Choose a payment file';

  @override
  String get deskImpChooseText =>
      'The wallet signs it and saves a response for the sender.';

  @override
  String get deskActNotUpdated => 'Not updated';

  @override
  String get deskActSearchHint => 'Search payments';

  @override
  String get deskActSearchLabel => 'Search payments';

  @override
  String get deskActClearSearch => 'Clear search';

  @override
  String get deskActRefresh => 'Refresh';

  @override
  String get deskActTitle => 'Activity';

  @override
  String get deskActDetailReceived => 'Incoming payment';

  @override
  String get deskActDetailSent => 'Outgoing payment';

  @override
  String get deskActLoading => 'Loading payments';

  @override
  String get deskActWaitingNode => 'Waiting for the node to sync.';

  @override
  String get deskActFilterAll => 'All';

  @override
  String get deskActFilterReceived => 'Received';

  @override
  String get deskActFilterSent => 'Sent';

  @override
  String deskActNoMatchTitle(String query) {
    return 'Nothing matches “$query”.';
  }

  @override
  String deskActPageOf(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get deskActPrevPage => 'Previous page';

  @override
  String get deskActNextPage => 'Next page';

  @override
  String get deskActPages => 'Pages';

  @override
  String get deskActColFromTo => 'From / to';

  @override
  String get deskActColStatus => 'Status';

  @override
  String get deskActColTime => 'Time';

  @override
  String get deskActColAmount => 'Amount';

  @override
  String get deskActEmptyTitle => 'No payments yet';

  @override
  String get deskActEmptyText => 'Payments sent and received, newest first.';

  @override
  String get deskActShowAddress => 'Show address';

  @override
  String get deskActReceiveFile => 'Receive a file';

  @override
  String get deskConTitle => 'Contacts';

  @override
  String get deskConLoading => 'Loading contacts';

  @override
  String get deskConNewTitle => 'New contact';

  @override
  String get deskConEditTitle => 'Edit contact';

  @override
  String get deskConDetailsTitle => 'Details';

  @override
  String get deskConSearchHint => 'Name or address';

  @override
  String get deskConSearchLabel => 'Search contacts';

  @override
  String get deskConClearSearch => 'Clear search';

  @override
  String deskConCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts',
      one: '$count contact',
    );
    return '$_temp0';
  }

  @override
  String get deskConNoMatches => 'No matches';

  @override
  String deskConMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '$count match',
    );
    return '$_temp0';
  }

  @override
  String get deskConSortName => 'Name';

  @override
  String get deskConSortRecent => 'Recent';

  @override
  String get deskConNone => 'No contacts yet';

  @override
  String get deskConNoMatchList => 'No contacts match';

  @override
  String get deskConAdd => 'Add contact';

  @override
  String get deskConIdle => 'Choose a contact.';

  @override
  String get deskConEmptyTitle => 'No contacts yet';

  @override
  String get deskConEmptyText => 'A contact is a name for an address.';

  @override
  String get deskConSendToAddress => 'Send to address';

  @override
  String deskConLastTx(String when) {
    return 'Last payment: $when';
  }

  @override
  String get deskConSend => 'Send';

  @override
  String get deskConEdit => 'Edit';

  @override
  String get deskConStar => 'Star';

  @override
  String get deskConUnstar => 'Unstar';

  @override
  String get deskConDelete => 'Delete';

  @override
  String get deskConNotDeleted => 'Not deleted';

  @override
  String deskConDeleted(String name) {
    return '$name was deleted';
  }

  @override
  String get deskConNote => 'Note';

  @override
  String deskConTxWith(String name) {
    return 'Payments with $name';
  }

  @override
  String get deskConAllTx => 'All payments';

  @override
  String get deskConTxNone =>
      'No payments with this contact yet. Payments made from Send show here.';

  @override
  String get deskConTxReceived => 'Received';

  @override
  String get deskConTxSent => 'Sent';

  @override
  String get deskConErrName => 'Give the contact a name.';

  @override
  String get deskConErrAddressEmpty => 'Add an address.';

  @override
  String get deskConErrAddressInvalid =>
      'Not a valid address. Use an Epicbox address (es5x…@server), a Link address (https://…), an onion address (….onion) or an epic1 link (epic:epic1…).';

  @override
  String get deskConAddPicture => 'Add picture';

  @override
  String get deskConChangePicture => 'Change picture';

  @override
  String get deskConRemovePicture => 'Remove';

  @override
  String get deskConPictureHelp =>
      'PNG, JPEG, WebP or GIF, up to 10 MB. A small copy is kept in this app.';

  @override
  String get deskConFieldName => 'Name';

  @override
  String get deskConFieldAddress => 'Address';

  @override
  String get deskConSaveFailed => 'Contact not saved';

  @override
  String get deskConSave => 'Save contact';

  @override
  String deskConDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deskConDeleteBody =>
      'Removes the contact; past payments stay in Activity. This cannot be undone.';

  @override
  String get deskConKeep => 'Keep contact';

  @override
  String get deskConDeleteAction => 'Delete contact';

  @override
  String get deskOutNotUpdated => 'Not updated';

  @override
  String get deskOutTitle => 'Outputs';

  @override
  String get deskOutRefresh => 'Refresh';

  @override
  String get deskOutLockedNote =>
      'Locked outputs are being spent by a transaction in progress. The change shows under Locked in sends and is not in Total until the transaction completes, so Total counts the coins once.';

  @override
  String get deskOutIntro =>
      'Outputs are the pieces the balance is made of. A payment spends whole outputs and returns the change as a new one.';

  @override
  String deskOutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outputs',
      one: '$count output',
    );
    return '$_temp0';
  }

  @override
  String deskOutCardWait(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks confirmations',
      one: '1 confirmation',
    );
    return 'Wait until the transaction in progress has $_temp0.';
  }

  @override
  String get deskOutSplitNothing => 'Nothing to split yet.';

  @override
  String deskOutSplitSpends(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spends $count outputs.',
      one: 'Spends $count output.',
    );
    return '$_temp0';
  }

  @override
  String deskOutSplitSpendsFee(int count, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spends $count outputs. Fee at least $fee EPIC.',
      one: 'Spends $count output. Fee at least $fee EPIC.',
    );
    return '$_temp0';
  }

  @override
  String get deskOutConsNothing => 'Nothing to consolidate yet.';

  @override
  String get deskOutConsOne => 'Nothing to consolidate: one spendable output.';

  @override
  String deskOutConsInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outputs into 1.',
      one: '$count output into 1.',
    );
    return '$_temp0';
  }

  @override
  String deskOutConsIntoFee(int count, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outputs into 1. Fee $fee EPIC.',
      one: '$count output into 1. Fee $fee EPIC.',
    );
    return '$_temp0';
  }

  @override
  String get deskOutSplitCardTitle => 'Split';

  @override
  String get deskOutSplitCardText =>
      'Makes more outputs from the spendable balance, so several payments can follow each other without waiting.';

  @override
  String get deskOutSplitCardButton => 'Split…';

  @override
  String get deskOutConsCardTitle => 'Consolidate';

  @override
  String get deskOutConsCardText =>
      'Merges every spendable output into one. Smaller fees on the next payment; everything is locked until it confirms.';

  @override
  String get deskOutConsCardButton => 'Consolidate…';

  @override
  String get deskOutNotLoadedTitle => 'Outputs not loaded';

  @override
  String get deskOutNotLoadedText => 'Refresh to try again.';

  @override
  String get deskOutLoading => 'Loading wallet data';

  @override
  String get deskOutNoneTitle => 'No outputs yet';

  @override
  String get deskOutNoneText => 'The first payment received makes one.';

  @override
  String get deskOutFilterAll => 'All';

  @override
  String get deskOutFilterSpendable => 'Spendable';

  @override
  String get deskOutFilterConfirming => 'Confirming';

  @override
  String get deskOutFilterLocked => 'Locked';

  @override
  String get deskOutSearchHint => 'Commitment';

  @override
  String get deskOutSearchLabel => 'Search outputs';

  @override
  String get deskOutClearSearch => 'Clear search';

  @override
  String get deskOutShowSpent => 'Show spent';

  @override
  String get deskOutNoMatchTitle => 'No outputs match';

  @override
  String get deskOutNoMatchText =>
      'Try another commitment, or clear the filter.';

  @override
  String get deskOutClearFilter => 'Clear filter';

  @override
  String get deskOutTileSpendable => 'Spendable';

  @override
  String get deskOutTileConfirming => 'Confirming';

  @override
  String get deskOutTileImmature => 'Mining rewards';

  @override
  String get deskOutTileLocked => 'Locked in sends';

  @override
  String get deskOutTileTotal => 'Total';

  @override
  String get deskOutStrategyTitle => 'Strategy for sends';

  @override
  String get deskOutStrategySmallest => 'Smallest';

  @override
  String get deskOutStrategyAll => 'All';

  @override
  String get deskOutStrategyHelpTitle => 'Smallest or All';

  @override
  String get deskOutSplitChangeTitle => 'Split change';

  @override
  String get deskOutSplitChangeText =>
      'When a payment would leave fewer than 3 spendable outputs and its change is at least 1 EPIC, the change comes back as up to 4 outputs of at least 0.5 EPIC each. Costs 0.004 EPIC per extra output.';

  @override
  String get deskOutColValue => 'Value';

  @override
  String get deskOutColStatus => 'Status';

  @override
  String get deskOutColConfirmations => 'Confirmations';

  @override
  String get deskOutColHeight => 'Height';

  @override
  String get deskOutColTransaction => 'Transaction';

  @override
  String get deskOutColCommitment => 'Commitment';

  @override
  String get deskOutStatusSpendable => 'Spendable';

  @override
  String get deskOutStatusConfirming => 'Confirming';

  @override
  String deskOutConfirmations(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number confirmations',
      one: '$number confirmation',
    );
    return '$_temp0';
  }

  @override
  String get deskOutStatusAwaiting => 'Waiting for the answer';

  @override
  String get deskOutNoteWaitingSender => 'waiting for the sender';

  @override
  String get deskOutStatusUnpaid => 'Unpaid invoice';

  @override
  String get deskOutNoteNotInBalance => 'not in the balance';

  @override
  String get deskOutStatusImmature => 'Maturing';

  @override
  String deskOutNoteBlocksToGo(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number confirmations to go',
      one: '$number confirmation to go',
    );
    return '$_temp0';
  }

  @override
  String get deskOutStatusMining => 'Mining';

  @override
  String get deskOutStatusLocked => 'Locked';

  @override
  String deskOutNoteBySend(int id) {
    return 'by send #$id';
  }

  @override
  String deskOutNoteByPendingSend(String date) {
    return 'by a pending send · $date';
  }

  @override
  String get deskOutStatusSpent => 'Spent';

  @override
  String deskOutTxReceived(String date) {
    return 'Received $date';
  }

  @override
  String deskOutTxSent(String date) {
    return 'Sent $date';
  }

  @override
  String deskOutCopyCommitment(String short) {
    return 'Copy commitment $short';
  }

  @override
  String deskOutSplitSpentPart(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outputs ($amount EPIC)',
      one: '$count output ($amount EPIC)',
    );
    return '$_temp0';
  }

  @override
  String deskOutSplitMadePart(int count, String amount) {
    return '$count outputs of about $amount EPIC';
  }

  @override
  String deskOutConsMadePart(String amount) {
    return 'one output of $amount EPIC';
  }

  @override
  String deskOutSplitDialogText(String spent, String made, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks confirmations',
      one: '1 confirmation',
    );
    return 'Spends $spent and makes $made each. Everything spendable is locked for $_temp0.';
  }

  @override
  String deskOutConsDialogText(String spent, String made, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks confirmations',
      one: '1 confirmation',
    );
    return 'Spends $spent and makes $made. Everything spendable is locked for $_temp0.';
  }

  @override
  String get deskOutFactFee => 'Network fee';

  @override
  String get deskOutFactEach => 'Each output';

  @override
  String deskOutFactAbout(String amount) {
    return 'about $amount EPIC';
  }

  @override
  String get deskOutFactLocked => 'Locked';

  @override
  String deskOutFactLockedValue(String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks confirmations',
      one: '1 confirmation',
    );
    return '$amount EPIC, $_temp0. Nothing stays spendable.';
  }

  @override
  String get deskOutMakeLabel => 'Outputs to make';

  @override
  String get deskOutMakeRange => '2 to 10.';

  @override
  String get deskOutStepperFewer => 'Fewer';

  @override
  String get deskOutStepperMore => 'More';

  @override
  String get deskOutFeeWorking => 'Working out the fee';

  @override
  String get deskOutNoEstimate => 'No estimate';

  @override
  String get deskOutEachMin => 'Each output must be at least 0.5 EPIC.';

  @override
  String get deskOutNotEnoughFee => 'Not enough to pay the fee.';

  @override
  String deskOutSplitInto(int count) {
    return 'Split into $count';
  }

  @override
  String get deskOutConsolidateButton => 'Consolidate';

  @override
  String get deskOutPostingSplit =>
      'Building and posting the split. Keep the app open.';

  @override
  String get deskOutPostingCons =>
      'Building and posting the consolidate. Keep the app open.';

  @override
  String get deskOutSplitPosted => 'Split posted';

  @override
  String get deskOutConsPosted => 'Consolidation posted';

  @override
  String deskOutSplitDoneText(int count, String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks confirmations',
      one: '1 confirmation',
    );
    String _temp1 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks confirmations',
      one: '1 confirmation',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count outputs of about $amount EPIC, confirming. Locked for $_temp0.',
      one:
          '$count output of about $amount EPIC, confirming. Locked for $_temp1.',
    );
    return '$_temp2';
  }

  @override
  String deskOutConsDoneText(String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks confirmations',
      one: '1 confirmation',
    );
    return 'One output of $amount EPIC, confirming. Locked for $_temp0.';
  }

  @override
  String get deskOutNotPostedTitle => 'Not posted';

  @override
  String get deskOutNotPostedSplit =>
      'The split was built and stored, but the node did not take it. Post it again, or cancel it to unlock the outputs.';

  @override
  String get deskOutNotPostedCons =>
      'The consolidate was built and stored, but the node did not take it. Post it again, or cancel it to unlock the outputs.';

  @override
  String get deskOutCancelSplit => 'Cancel the split';

  @override
  String get deskOutCancelCons => 'Cancel the consolidate';

  @override
  String get deskOutPostAgain => 'Post again';

  @override
  String get deskOutNotDoneTitle => 'Not done';

  @override
  String deskOutNotDoneText(String error) {
    return '$error. The outputs are unchanged.';
  }

  @override
  String get deskOutSomethingWrong => 'Something went wrong';

  @override
  String get deskOutTryAgain => 'Try again';

  @override
  String get deskOutToastNotPosted => 'Not posted';

  @override
  String get deskOutToastNotCancelled => 'Not cancelled';

  @override
  String get deskOutSplitDialogTitle => 'Split outputs';

  @override
  String get deskOutConsDialogTitle => 'Consolidate outputs';

  @override
  String get deskOutPostingDesc => 'Posting';

  @override
  String get deskOutDoneDesc => 'Done';

  @override
  String get deskOutSplitDesc =>
      'More outputs, so several payments can follow each other.';

  @override
  String get deskOutConsDesc => 'One output instead of many.';

  @override
  String deskOutNothingText(String what) {
    return 'Nothing to consolidate: the wallet has $what.';
  }

  @override
  String get deskOutWhatFewer => 'fewer than two spendable outputs';

  @override
  String get deskOutWhatOne => 'one spendable output';

  @override
  String get deskOvNotUpdated => 'Not updated';

  @override
  String get deskOvNodeNotStarted => 'Node not started';

  @override
  String get deskOvNodeAddrTitle => 'Node address updated';

  @override
  String deskOvNodeAddrText(String node) {
    return 'Saved as $node.';
  }

  @override
  String get deskOvNodeIncompatTitle => 'Node version not compatible';

  @override
  String deskOvNodeUrl(String url) {
    return 'Node: $url';
  }

  @override
  String get deskOvUsePublicNode => 'Use public node';

  @override
  String get deskOvUseLocalNode => 'Use local node';

  @override
  String get deskOvHide => 'Hide';

  @override
  String deskOvCantReachNode(String url) {
    return 'Cannot reach the node at $url';
  }

  @override
  String get deskOvCantReachNodeText =>
      'Balances may be out of date. Check the node, or choose another in Node settings.';

  @override
  String get deskOvStartNode => 'Start node';

  @override
  String get deskOvNodeSettings => 'Node settings';

  @override
  String get deskOvTitle => 'Home';

  @override
  String get deskOvShowAmounts => 'Show amounts';

  @override
  String get deskOvHideAmounts => 'Hide amounts';

  @override
  String get deskOvRefresh => 'Refresh';

  @override
  String get deskOvStepDone => 'done';

  @override
  String get deskOvStepNow => 'in progress';

  @override
  String get deskOvStepWait => 'pending';

  @override
  String deskOvStepSemantics(String text, String state) {
    return '$text, $state';
  }

  @override
  String get deskOvStartingUp => 'Starting up';

  @override
  String get deskOvStepUnlocked => 'Wallet unlocked';

  @override
  String get deskOvStepConnected => 'Connected to node';

  @override
  String get deskOvStepUpdating => 'Updating balances';

  @override
  String get deskOvStepEpicbox => 'Starting Epicbox receiving';

  @override
  String deskOvSyncTitle(int percent) {
    return 'Node syncing: $percent%';
  }

  @override
  String get deskOvSyncText => 'Downloading blocks.';

  @override
  String get deskOvSyncProgress => 'Node sync progress';

  @override
  String deskOvSyncOfChain(int percent) {
    return '$percent% of the chain';
  }

  @override
  String get deskOvReceiveEpic => 'Receive EPIC';

  @override
  String get deskOvSend => 'Send';

  @override
  String get deskOvReceive => 'Receive';

  @override
  String get deskOvSendWaits => 'Sending resumes when the node is synced.';

  @override
  String deskOvAsOfBlock(String block) {
    return 'As of block $block';
  }

  @override
  String get deskOvEmptyHint => 'Share the address to receive the first EPIC.';

  @override
  String get deskOvFiatNote => '  whole balance';

  @override
  String get deskOvBreakTotal => 'Total';

  @override
  String get deskOvUpdating => 'Updating';

  @override
  String get deskOvHiddenAmount => 'Hidden amount';

  @override
  String get deskOvLoading => 'Loading payments';

  @override
  String get deskOvEmptyTitle => 'No payments yet';

  @override
  String deskOvEmptyText(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other:
          'Received EPIC shows as confirming, then spendable after $blocks confirmations.',
      one:
          'Received EPIC shows as confirming, then spendable after $blocks confirmation.',
    );
    return '$_temp0';
  }

  @override
  String get deskOvShowAddress => 'Show address';

  @override
  String get deskOvReceiveFile => 'Receive a file';

  @override
  String get deskOvRecent => 'Recent activity';

  @override
  String deskOvViewAll(int count) {
    return 'View all $count';
  }

  @override
  String deskOvPendingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file payments to finalize',
      one: '$count file payment to finalize',
    );
    return '$_temp0';
  }

  @override
  String get deskOvPendingText =>
      'Finalize with the response file from the recipient.';

  @override
  String get deskOvFinalize => 'Finalize';

  @override
  String get deskTxMiningReward => 'Mining reward';

  @override
  String get deskTxReceived => 'Received';

  @override
  String get deskTxSent => 'Sent';

  @override
  String get deskTxUnknownSender => 'Unknown sender';

  @override
  String get deskTxUnknownRecipient => 'Unknown recipient';

  @override
  String get deskTxNoteBlock => 'Time of the block. The sender is unknown.';

  @override
  String get deskTxNoteScanTime =>
      'Time of the scan; the block’s time could not be read. The sender is not recorded.';

  @override
  String get deskTxNoteUnknown => 'The sender is not recorded.';

  @override
  String get deskTxFoundRestoredLabel => 'Restored';

  @override
  String get deskTxFoundRestoredLine => 'Found on the chain';

  @override
  String get deskTxFoundRestoredStep => 'Found on the chain';

  @override
  String get deskTxFoundRestoredTip =>
      'Found on the chain while restoring this wallet. The sender is not recorded.';

  @override
  String get deskTxFoundRescanLabel => 'Found by recheck';

  @override
  String get deskTxFoundRescanLine => 'Found by recheck';

  @override
  String get deskTxFoundRescanStep => 'Found by recheck';

  @override
  String get deskTxFoundRescanTip =>
      'Found on the chain by a balance recheck. The sender is not recorded.';

  @override
  String get deskTxFoundScanLine => 'Found by a scan';

  @override
  String get deskTxFoundScanStep => 'Found by a scan';

  @override
  String get deskTxFoundScanTip =>
      'Found on the chain by a scan. The sender is not recorded.';

  @override
  String get deskTxBackupTip => 'Imported from a wallet data file.';

  @override
  String get deskTxFromBackup => 'Imported';

  @override
  String get deskTxStatusImmature => 'Maturing';

  @override
  String get deskTxStatusWaitingSender => 'Waiting for sender';

  @override
  String get deskTxStatusWaitingResponseFile => 'Waiting for the response file';

  @override
  String get deskTxStatusWaitingRecipient => 'Waiting for recipient';

  @override
  String get deskTxStatusWaitingBlock => 'Waiting for a block';

  @override
  String deskTxStatusConfirming(int confirmations, int needed) {
    return 'Confirming $confirmations/$needed';
  }

  @override
  String get deskTxStatusCancelled => 'Cancelled';

  @override
  String get deskTxToday => 'today';

  @override
  String get deskTxYesterday => 'yesterday';

  @override
  String deskTxDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '$count day ago',
    );
    return '$_temp0';
  }

  @override
  String deskTxTodayAt(String time) {
    return 'Today $time';
  }

  @override
  String deskTxDayToday(String date) {
    return 'Today · $date';
  }

  @override
  String deskTxDayYesterday(String date) {
    return 'Yesterday · $date';
  }

  @override
  String deskTxFee(String amount) {
    return 'Fee $amount';
  }

  @override
  String get deskTxFinalize => 'Finalize';

  @override
  String deskTxSemReceived(String amount, String who, String status) {
    return 'Received $amount, $who, $status';
  }

  @override
  String deskTxSemSent(String amount, String who, String status) {
    return 'Sent $amount, $who, $status';
  }

  @override
  String deskTxSemKind(String kind, String amount, String who, String status) {
    return '$kind $amount, $who, $status';
  }

  @override
  String get deskTxHiddenAmount => 'hidden amount';

  @override
  String get deskTxNowBackup =>
      'Imported from a wallet data file. Status not checked on the chain.';

  @override
  String deskTxNowImmature(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Maturing. Spendable after $countString confirmations. A reward can be lost if its block is replaced before that.',
      one:
          'Maturing. Spendable after $countString confirmation. A reward can be lost if its block is replaced before that.',
    );
    return '$_temp0';
  }

  @override
  String get deskTxNowWaitingSender => 'Waiting for the sender to post it.';

  @override
  String get deskTxNowWaitingResponseFile =>
      'Waiting for the response file. Finalize when it arrives.';

  @override
  String get deskTxNowWaitingRecipient =>
      'Waiting for the recipient to sign. Nothing leaves the wallet until it is finalized.';

  @override
  String get deskTxNowPosted => 'Posted to the network, waiting for a block.';

  @override
  String deskTxNowConfirming(int confirmations, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      needed,
      locale: localeName,
      other: 'In a block, $confirmations of $needed confirmations.',
      one: 'In a block, $confirmations of $needed confirmation.',
    );
    return '$_temp0';
  }

  @override
  String deskTxNowConfirmed(int confirmations) {
    final intl.NumberFormat confirmationsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String confirmationsString = confirmationsNumberFormat.format(
      confirmations,
    );

    String _temp0 = intl.Intl.pluralLogic(
      confirmations,
      locale: localeName,
      other: 'Confirmed, $confirmationsString confirmations.',
      one: 'Confirmed, $confirmationsString confirmation.',
    );
    return '$_temp0';
  }

  @override
  String get deskTxNowCancelled => 'Cancelled';

  @override
  String get deskTxNotCancelled => 'Not cancelled';

  @override
  String get deskTxCancelled => 'Transaction cancelled';

  @override
  String get deskTxCancelling => 'Cancelling';

  @override
  String get deskTxHeadRestored => 'restored';

  @override
  String get deskTxHeadFoundOnChain => 'Found on the chain';

  @override
  String get deskTxHeadBackup => 'imported from a wallet data file';

  @override
  String deskTxHeadFrom(String who) {
    return 'from $who';
  }

  @override
  String deskTxHeadTo(String who) {
    return 'to $who';
  }

  @override
  String get deskTxSubProgress => 'Progress';

  @override
  String get deskTxSubDetails => 'Details';

  @override
  String get deskTxFactDate => 'Date';

  @override
  String get deskTxFactFrom => 'From';

  @override
  String get deskTxFactTo => 'To';

  @override
  String get deskTxCopyAddress => 'Copy address';

  @override
  String get deskTxFactMethod => 'Method';

  @override
  String get deskTxFactAmount => 'Amount';

  @override
  String get deskTxFactFee => 'Fee';

  @override
  String get deskTxFactTotal => 'Total';

  @override
  String get deskTxFactMessage => 'Message';

  @override
  String get deskTxTechTitle => 'Technical details';

  @override
  String get deskTxStepMined => 'Mined in a block';

  @override
  String get deskTxStepSpendable => 'Completed';

  @override
  String deskTxStepBlocksToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count confirmations to go',
      one: '$count confirmation to go',
    );
    return '$_temp0';
  }

  @override
  String get deskTxStepWaitingFile => 'Waiting for the response file';

  @override
  String get deskTxCancelIncomingTitle => 'Cancel this payment?';

  @override
  String get deskTxCancelOutgoingTitle => 'Cancel this payment?';

  @override
  String deskTxCancelOutgoingBody(String amount, String who) {
    return '$amount EPIC to $who. Nothing has been paid yet: cancelling is free and certain.';
  }

  @override
  String get deskTxCancelKeep => 'Keep';

  @override
  String get deskTxCancelIncomingAction => 'Cancel payment';

  @override
  String get deskTxCancelOutgoingAction => 'Cancel payment';

  @override
  String get deskOnbWelcomeAdd => 'Add a wallet';

  @override
  String get deskOnbWelcomeTagline =>
      'Keys and coins stay on this computer, locked with a password.';

  @override
  String get deskOnbWelcomeCreate => 'Create a new wallet';

  @override
  String get deskOnbWelcomeImport => 'Import wallets';

  @override
  String get deskOnbWelcomeImportSub => 'From an older Epic Wallet or a folder';

  @override
  String get deskOnbWelcomeCreateSub => 'With a new recovery phrase';

  @override
  String get deskOnbWelcomeRestoreSub => 'Also from Stack Wallet or Epic Pay';

  @override
  String get deskOnbWelcomeRestore => 'Restore from phrase';

  @override
  String get deskOnbWelcomeTestNote =>
      'New wallets are made on this test network.';

  @override
  String get deskOnbWelcomeBack => 'Back to unlock';

  @override
  String get deskOnbWelcomeAdvanced => 'Network and folder';

  @override
  String get deskOnbWelcomeNetwork => 'Network';

  @override
  String get deskOnbWelcomeFolder => 'App data folder';

  @override
  String get deskOnbWelcomeHideDetails => 'Hide details';

  @override
  String get deskOnbWelcomeMoreAbout => 'More about this';

  @override
  String get deskOnbWelcomeFolderWhere =>
      'Where the app keeps wallets and settings.';

  @override
  String get deskOnbWelcomeFolderDetail =>
      'With the local node, the chain is kept here too. A new folder must be empty: the app makes its folders there and keeps using it.';

  @override
  String deskOnbWelcomeUsing(String folder) {
    return 'Using $folder. The app restarts to use it.';
  }

  @override
  String get deskOnbWelcomeLocked =>
      'It can be changed only before the first wallet is added.';

  @override
  String get deskOnbWelcomeChooseFolder => 'Choose a folder';

  @override
  String get deskOnbWelcomeDefaultFolder => 'Default folder';

  @override
  String get deskOnbWelcomeFolderNotEmpty =>
      'That folder is not empty. Choose a new, empty folder.';

  @override
  String get deskOnbWelcomeFolderIsWallet =>
      'That is a wallet folder. Choose a new, empty folder.';

  @override
  String get deskOnbWelcomeChoose => 'Choose';

  @override
  String get deskOnbStepPassword => 'Password';

  @override
  String get deskOnbStepPhrase => 'Recovery phrase';

  @override
  String get deskOnbCreateStageCreate => 'Making the recovery phrase';

  @override
  String get deskOnbCreateStageSave => 'Saving the wallet';

  @override
  String get deskOnbCreateNotCreated => 'Wallet not created';

  @override
  String get deskOnbCreateCreating => 'Creating the wallet';

  @override
  String deskOnbCreateTestLead(String network) {
    return 'A wallet on the $network.';
  }

  @override
  String get deskOnbCreateDiskFull =>
      'Wallet not saved: the disk is full. Free some space, then try again.';

  @override
  String get deskOnbCreateWait => 'Keep the app open.';

  @override
  String get deskOnbCreateLocking => 'Locking the open wallet';

  @override
  String get deskOnbCreateSide => 'New wallet';

  @override
  String get deskOnbCreateTitle => 'Create wallet';

  @override
  String get deskOnbCreateLead =>
      'The password unlocks this wallet on this computer; only the recovery phrase restores the coins.';

  @override
  String get deskOnbCreateTestNote =>
      'A wallet on a test network, not for real EPIC';

  @override
  String get deskOnbCreatePhraseLead =>
      'Write these words on paper, in order. They are the only way to restore this wallet.';

  @override
  String get deskOnbCreateRevealFirst => 'Reveal the phrase first';

  @override
  String get deskOnbCreateWarn => 'Anyone with these words can take the coins.';

  @override
  String get deskOnbCreateReveal => 'Reveal phrase';

  @override
  String get deskOnbCreateCheckScreen =>
      'Check that nobody can see the screen.';

  @override
  String get deskOnbCreateHide => 'Hide';

  @override
  String get deskOnbCreateShowQr => 'Show QR code';

  @override
  String get deskOnbCreateQrWarn =>
      'Anyone who scans this code can take the coins';

  @override
  String get deskOnbCreateQrWarnText =>
      'Scan it only into another wallet you trust.';

  @override
  String get deskOnbCreateQrLabel => 'Recovery phrase as a QR code';

  @override
  String deskOnbCreateWritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '$count word',
    );
    return 'All $_temp0 written down';
  }

  @override
  String get deskOnbRestoreDone => 'Wallet restored.';

  @override
  String get deskOnbRestoreNotRestored => 'Wallet not restored';

  @override
  String get deskOnbRestoreRestoring => 'Restoring the wallet';

  @override
  String deskOnbRestorePermission(String folder) {
    return 'Wallet files not written: no permission for $folder. Allow writing to that folder, then try again.';
  }

  @override
  String get deskOnbRestoreWait =>
      'Keep the app open. The balance appears after the first scan.';

  @override
  String get deskOnbRestoreSide => 'Restore wallet';

  @override
  String get deskOnbRestorePasswordLead =>
      'It unlocks this wallet on this computer.';

  @override
  String get deskOnbRestoreNothingToPaste =>
      'Nothing to paste: the clipboard holds no words.';

  @override
  String deskOnbRestoreBadWord(int position) {
    return 'Word $position is not in the word list.';
  }

  @override
  String deskOnbRestoreAllOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count words check out.',
      one: 'All $count word checks out.',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbRestoreChecksumFirm =>
      'This phrase’s check number does not match. Compare every word with the paper.';

  @override
  String deskOnbRestoreChecksumSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count words so far; the check number does not match. Keep typing, or compare every word with the paper.',
      one:
          '$count word so far; the check number does not match. Keep typing, or compare every word with the paper.',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbRestoreWordsLead =>
      'Type the words in order, or paste the whole phrase into any box.';

  @override
  String get deskOnbRestoreClear => 'Clear';

  @override
  String get deskOnbRestoreWords => 'Words';

  @override
  String deskOnbRestoreFilledOf(int filled, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total words',
      one: '$total word',
    );
    return '$filled of $_temp0';
  }

  @override
  String get deskOnbSameTitle => 'This wallet is already here';

  @override
  String get deskOnbSameBody =>
      'The phrase belongs to a wallet in the list. Nothing was added.';

  @override
  String get deskOnbSameWallet => 'Wallet';

  @override
  String get deskOnbSameNote =>
      'Open it with its password, or set a new password with this phrase.';

  @override
  String get deskOnbSameOpen => 'Open it';

  @override
  String get deskOnbUnlockWhoWindows =>
      'Anyone who uses this computer as you can open this wallet.';

  @override
  String get deskOnbUnlockWho =>
      'Anyone who uses this computer as you can open this wallet.';

  @override
  String get deskOnbUnlockWrong =>
      'Wrong password. Check Caps Lock and the keyboard layout.';

  @override
  String deskOnbUnlockPortInUse(String port) {
    return 'Port $port is in use by another program. Close it, then try again.';
  }

  @override
  String get deskOnbUnlockStageCheck => 'Checking wallet files';

  @override
  String get deskOnbUnlockStageWallet => 'Starting the wallet service';

  @override
  String get deskOnbUnlockStageUnlock => 'Unlocking the wallet';

  @override
  String get deskOnbUnlockEnter => 'Enter the password';

  @override
  String get deskOnbUnlockRememberedUnavailable =>
      'Remembered password unavailable. Enter the password.';

  @override
  String get deskOnbUnlockRememberedForgotten =>
      'The remembered password was forgotten. Enter the password.';

  @override
  String get deskOnbUnlockNotRemembered => 'Not remembered';

  @override
  String get deskOnbUnlockKeyStore =>
      'This computer’s key store is unavailable.';

  @override
  String get deskOnbUnlockThisWallet => 'this wallet';

  @override
  String get deskOnbUnlockFailed => 'Unlock failed';

  @override
  String deskOnbUnlockUnlocking(String name) {
    return 'Unlocking $name';
  }

  @override
  String get deskOnbUnlockNote =>
      'Then the node, balances and receiving finish in the background.';

  @override
  String get deskOnbUnlockTitle => 'Welcome back';

  @override
  String get deskOnbUnlockRemember => 'Remember on this computer';

  @override
  String deskOnbUnlockRememberFor(String who) {
    return 'For 30 days. $who';
  }

  @override
  String get deskOnbUnlockMissingTitle => 'This wallet’s folder is missing';

  @override
  String deskOnbUnlockMissingText(String folder) {
    return 'It was at $folder. Remove it from the list, or restore it from the recovery phrase.';
  }

  @override
  String get deskOnbUnlockRemove => 'Remove';

  @override
  String get deskOnbUnlockTryAgain => 'Try again';

  @override
  String get deskOnbUnlockButton => 'Unlock';

  @override
  String get deskOnbNodeFreeUnknown => 'free space unknown';

  @override
  String deskOnbNodeFreeHere(String size) {
    return '$size free';
  }

  @override
  String deskOnbNodeDiskAbout(String size) {
    return 'About $size now,';
  }

  @override
  String deskOnbNodeDisk(String size) {
    return '$size now,';
  }

  @override
  String get deskOnbNodeFirewall => 'Windows asks once';

  @override
  String get deskOnbNodeFirewallText =>
      'to allow it through the firewall. Allow it on private networks.';

  @override
  String deskOnbNodeGrowing(String free) {
    return 'growing slowly · $free';
  }

  @override
  String get deskOnbNodeFound => 'Found';

  @override
  String deskOnbNodeFoundAt(String version, String address) {
    return 'Epic $version at $address';
  }

  @override
  String deskOnbNodeHeight(String height) {
    return 'height $height';
  }

  @override
  String get deskOnbNodeSynced => 'synced';

  @override
  String get deskOnbNodeNoAnswer => 'No node answers';

  @override
  String deskOnbNodeNoAnswerAt(String address) {
    return 'at $address. Start it, or check the address and port.';
  }

  @override
  String get deskOnbNodeExisting =>
      'Use a node already running on this computer';

  @override
  String get deskOnbNodeExistingText =>
      'Connects to the Epic GUI or CLI node already running here.';

  @override
  String get deskOnbNodeAddress => 'Address of the node on this computer';

  @override
  String get deskOnbNodeCheck => 'Check';

  @override
  String get deskOnbNodeBundled => 'Start the local node';

  @override
  String get deskOnbNodeBundledText =>
      'Downloads the chain into the wallet’s folder after Save.';

  @override
  String deskOnbNodeFallback(String host) {
    return 'Use $host until the local node is synced';
  }

  @override
  String get deskOnbNodeDialogTitle => 'Local node';

  @override
  String get deskOnbNodeDialogBody =>
      'What running the node here means, and which node to use.';

  @override
  String get deskOnbNodeUseThis => 'Use this node';

  @override
  String get deskOnbNodeStart => 'Start local node';

  @override
  String deskOnbRestorePasteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words pasted; a phrase has 12, 15, 18, 21 or 24.',
      one: '$count word pasted; a phrase has 12, 15, 18, 21 or 24.',
    );
    return '$_temp0';
  }

  @override
  String deskOnbWordN(int number) {
    return 'Word $number';
  }

  @override
  String get deskOnbImportEnterOld => 'Enter the old password';

  @override
  String deskOnbImportNewShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters',
      one: '$count character',
    );
    return 'New password: at least $_temp0';
  }

  @override
  String get deskOnbImportNewDiffer => 'The new passwords differ';

  @override
  String deskOnbImportWalletsN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wallets',
      one: '$count wallet',
    );
    return '$_temp0';
  }

  @override
  String deskOnbImportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wallets imported.',
      one: 'Wallet imported.',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbImportFindingTitle => 'Finding wallets';

  @override
  String get deskOnbImportFindingLead =>
      'Searching the folders of older Epic Wallet versions and the epic program.';

  @override
  String deskOnbImportFoundTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wallets found',
      one: '$count wallet found',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbImportNoneTitle => 'No wallets found';

  @override
  String get deskOnbImportNoneLead =>
      'Choose the wallet folder, or restore from the recovery phrase.';

  @override
  String get deskOnbImportChooseTitle => 'Choose wallets';

  @override
  String get deskOnbImportChooseLead =>
      'Ticked wallets are added to the app. History is rebuilt by a scan.';

  @override
  String get deskOnbImportCheckTitle => 'Checking wallets';

  @override
  String get deskOnbImportCheckLead =>
      'A wallet in use by another program is not imported.';

  @override
  String get deskOnbImportTitle => 'Import';

  @override
  String get deskOnbImportLead => 'Each wallet asks for its old password once.';

  @override
  String get deskOnbImportDoneTitle => 'Wallets imported';

  @override
  String get deskOnbImportDoneLead =>
      'The first unlock of each wallet scans the chain for its history.';

  @override
  String deskOnbImportSelected(int selected, int total) {
    return '$selected of $total selected';
  }

  @override
  String get deskOnbImportChecking => 'Checking…';

  @override
  String get deskOnbImportCloseOther =>
      'Close the other program or skip the wallet';

  @override
  String deskOnbImportImportedOf(int done, int total) {
    return '$done of $total imported';
  }

  @override
  String get deskOnbImportOpen => 'Open wallet';

  @override
  String get deskOnbImportStepFind => 'Find';

  @override
  String get deskOnbImportStepChoose => 'Choose';

  @override
  String get deskOnbImportStepCheck => 'Check';

  @override
  String get deskOnbImportBack => 'Back';

  @override
  String get deskOnbImportSkip => 'Skip';

  @override
  String get deskOnbImportOlder => 'Older Epic Wallet';

  @override
  String get deskOnbImportOlderSub => 'Wallets and folders';

  @override
  String get deskOnbImportEpicProgram => 'The epic program';

  @override
  String get deskOnbImportSearching => 'Searching…';

  @override
  String get deskOnbImportRestore => 'Restore from phrase';

  @override
  String deskOnbImportLastUsed(String date) {
    return 'Last used $date';
  }

  @override
  String deskOnbImportSecondCopy(String reason) {
    return '$reason. Tick for a second copy.';
  }

  @override
  String deskOnbImportCannot(String name) {
    return '$name: cannot be imported';
  }

  @override
  String get deskOnbImportInApp => 'In the app';

  @override
  String get deskOnbImportSameWallet => 'Same wallet';

  @override
  String get deskOnbImportNotInUse => 'Not in use';

  @override
  String get deskOnbImportNotChecked => 'Not checked';

  @override
  String get deskOnbImportSkipped => 'Skipped';

  @override
  String get deskOnbImportInUse => 'In use';

  @override
  String get deskOnbImportInUseText =>
      'In use by another program. Close the older Epic Wallet or the epic program, then check again.';

  @override
  String get deskOnbImportCheckAgain => 'Check again';

  @override
  String get deskOnbImportImported => 'Imported';

  @override
  String get deskOnbImportImporting => 'Importing…';

  @override
  String get deskOnbImportWaiting => 'Waiting';

  @override
  String get deskOnbImportOldPassword => 'Old password';

  @override
  String deskOnbImportOldHelp(String name) {
    return '$name’s password in the older app';
  }

  @override
  String deskOnbImportOldOf(String name) {
    return 'Old password of $name';
  }

  @override
  String deskOnbImportOldShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count or more characters.',
      one: '$count or more characters.',
    );
    return 'The old password is short. Choose a new one, $_temp0';
  }

  @override
  String get deskOnbImportNewPassword => 'New password';

  @override
  String get deskOnbImportRepeat => 'Repeat';

  @override
  String get deskOnbImportRepeatNew => 'Repeat the new password';

  @override
  String get deskOnbImportUnchanged =>
      'Old folders are unchanged. The older app can still open them.';

  @override
  String get deskOnbImportStopTitle => 'Stop the import?';

  @override
  String get deskOnbImportStopBody =>
      'Wallets imported so far are removed. Old folders are unchanged.';

  @override
  String get deskOnbImportGoBack => 'Go back';

  @override
  String get deskOnbImportStop => 'Stop import';

  @override
  String get deskRailWaitingTor => 'Waiting for Tor';

  @override
  String get deskRailConnecting => 'Connecting';

  @override
  String get deskRailOverTor => 'Over Tor';

  @override
  String get deskRailWaitsForTor => 'Waits until Tor is connected.';

  @override
  String deskRailOpenEpicbox(String name) {
    return 'Open $name';
  }

  @override
  String get deskRailStarting => 'Starting';

  @override
  String get deskRailPortInUse => 'Port in use';

  @override
  String get deskRailStopped => 'Stopped';

  @override
  String deskRailPortInternet(String port) {
    return 'Port $port · from the internet';
  }

  @override
  String deskRailPortLocal(String port) {
    return 'Port $port · this computer only';
  }

  @override
  String get deskRailOpenHttp => 'Open Link · HTTP receiving';

  @override
  String get deskRailTorNotInBuild => 'Not in this build';

  @override
  String get deskRailStartingDots => 'Starting…';

  @override
  String deskRailTorSlow(String problem) {
    return '$problem. Sends work.';
  }

  @override
  String get deskRailTorNoAddress => 'Tor address not published';

  @override
  String get deskRailNode => 'Node';

  @override
  String get deskRailOpenNode => 'Open node settings';

  @override
  String get deskAppNodeSyncedTitle => 'Local node synced';

  @override
  String get deskAppNodeSyncedBody =>
      'The local node has the whole chain and can be used now. The app restarts to switch to it.';

  @override
  String get deskAppNotNow => 'Not now';

  @override
  String get deskAppRestartNow => 'Restart now';

  @override
  String get deskAppFirstScanTitle => 'First scan';

  @override
  String get deskAppFirstScanBody =>
      'The wallet scans the chain for its coins and stays usable meanwhile.';

  @override
  String get deskAppScanOutput => 'Scan output';

  @override
  String get deskAppWaitingOutput => 'Waiting for the first output…';

  @override
  String get deskShellNavOverview => 'Home';

  @override
  String get deskShellNavActivity => 'Activity';

  @override
  String get deskShellNavSend => 'Send';

  @override
  String get deskShellNavReceive => 'Receive';

  @override
  String get deskShellNavOutputs => 'Outputs';

  @override
  String get deskShellNavContacts => 'Contacts';

  @override
  String get deskShellNavSettings => 'Settings';

  @override
  String get deskShellTitleImportTx => 'Import transaction';

  @override
  String get deskShellTitleFinalizeTx => 'Finalize transaction';

  @override
  String get deskShellLocksAfterSend => 'Locks when the payment is sent';

  @override
  String get deskShellNotQuitTitle => 'Not quit';

  @override
  String get deskShellNotQuitBody =>
      'A payment is in progress. Quit again once it finishes.';

  @override
  String get deskShellLockedTitle => 'Wallet locked';

  @override
  String get deskShellLockedBody =>
      'Quit closes the app once the wallet core is connected.';

  @override
  String deskShellLockWallet(String keys) {
    return 'Lock wallet ($keys)';
  }

  @override
  String get deskShellMainNav => 'Main navigation';

  @override
  String deskShellOpenWalletSettingsNamed(String name) {
    return 'Open wallet settings: $name';
  }

  @override
  String get deskShellSwitchWallet => 'Switch wallet';

  @override
  String get deskTourOverviewTitle => 'Home';

  @override
  String get deskTourOverviewText =>
      'The balance and what is still confirming, then the latest payments. Send and Receive are here; the rest is in the tabs at the top.';

  @override
  String get deskTourSendTitle => 'Send';

  @override
  String get deskTourSendText =>
      'Pay an address, a payment link or a contact, or make a payment file for someone to sign. A review comes before anything leaves.';

  @override
  String get deskTourReceiveTitle => 'Receive';

  @override
  String get deskTourReceiveText =>
      'This wallet’s epic1 address, for payments over Epicmail: share it to be paid. The Legacy Epicbox address and payment files are under Other ways to receive.';

  @override
  String get deskTourInvoicesTitle => 'Invoices';

  @override
  String get deskTourInvoicesText =>
      'Pay an invoice someone sent, or issue one to someone who owes you. The tabs switch between the two.';

  @override
  String get deskTourActivityTitle => 'Activity';

  @override
  String get deskTourActivityText =>
      'Every payment with its progress and details. A number on this tab means something needs an action.';

  @override
  String get deskTourContactsTitle => 'Contacts';

  @override
  String get deskTourContactsText =>
      'Saved addresses by name. Send picks from here.';

  @override
  String get deskTourNodeTitle => 'Settings › Node';

  @override
  String get deskTourNodeText =>
      'Which node the wallet reads the chain from. The other settings pages are listed on the left.';

  @override
  String get deskTourHelpTitle => 'Help';

  @override
  String get deskTourHelpText =>
      'Help topics, Report a problem and Show the tour again.';

  @override
  String deskTourCounter(int current, int total) {
    return '$current of $total';
  }

  @override
  String get deskTourSemantics => 'Tour of the wallet';

  @override
  String get deskTourSkip => 'Skip tour';

  @override
  String get deskTourBack => 'Back';

  @override
  String get deskTourNext => 'Next';

  @override
  String get deskKitUnknown => 'Unknown';

  @override
  String get deskKitRingCancelled => 'Cancelled';

  @override
  String get deskKitRingConfirmed => 'Confirmed';

  @override
  String deskKitRingProgress(int confirmations, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      confirmations,
      locale: localeName,
      other: '$confirmations of $needed confirmations',
      one: '$confirmations of $needed confirmation',
    );
    return '$_temp0';
  }

  @override
  String get deskKitHiddenAmount => 'Hidden amount';

  @override
  String get deskKitChooseFile => 'Choose file';

  @override
  String deskKitNeedAction(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count need action',
      one: '$count needs action',
    );
    return '$label, $_temp0';
  }

  @override
  String get deskKitCloseEsc => 'Close (Esc)';

  @override
  String get deskKitOptional => 'Optional';

  @override
  String get deskKitBackAlt => 'Back (Alt+Left)';

  @override
  String deskKitStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get deskKitReachCheck => 'Check';

  @override
  String get deskKitReachChecking => 'Checking from the internet…';

  @override
  String get deskKitReachNoIpTitle => 'Public IP not found';

  @override
  String get deskKitReachNoIpText =>
      'The internet could not be asked for it. Try again later.';

  @override
  String deskKitReachNoIpTextLan(String address) {
    return 'The internet could not be asked for it. Try again later. On the local network: $address.';
  }

  @override
  String get deskKitReachClosedTitle => 'Not reachable from the internet';

  @override
  String deskKitReachClosedText(String port) {
    return 'Forward TCP port $port on the router to this computer, then check again.';
  }

  @override
  String deskKitReachClosedTextLan(String port, String address) {
    return 'Forward TCP port $port on the router to this computer ($address), then check again.';
  }

  @override
  String get deskKitReachUnknownTitle => 'Reachability unknown';

  @override
  String get deskKitReachUnknownText =>
      'The port check did not answer. Try again later.';

  @override
  String deskKitReachUnknownTextLan(String address) {
    return 'The port check did not answer. Try again later. On the local network: $address.';
  }

  @override
  String get deskKitReachOpenTitle => 'Reachable from the internet';

  @override
  String deskKitReachOpenText(String port) {
    return 'Port $port is forwarded.';
  }

  @override
  String deskKitReachOpenTextLan(String port, String address) {
    return 'Port $port is forwarded. On the local network: $address.';
  }

  @override
  String deskKitAgeSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count s ago',
      one: '$count s ago',
    );
    return '$_temp0';
  }

  @override
  String deskKitAgeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
      one: '$count min ago',
    );
    return '$_temp0';
  }

  @override
  String deskKitAgeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h ago',
      one: '$count h ago',
    );
    return '$_temp0';
  }

  @override
  String deskKitAgeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count d ago',
      one: '$count d ago',
    );
    return '$_temp0';
  }

  @override
  String get deskKitNodeBefore410 => 'node before 4.1.0';

  @override
  String get deskKitNodeNoAnswer => 'no answer';

  @override
  String get deskKitNodesDisagree => 'Nodes disagree on the tip';

  @override
  String deskKitNodesAgree(String height) {
    return 'Nodes agree on $height';
  }

  @override
  String deskKitNodesUp(int up, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      up,
      locale: localeName,
      other: '$up of $total nodes up',
      one: '$up of $total node up',
    );
    return '$_temp0';
  }

  @override
  String deskKitEpicboxUp(int up, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      up,
      locale: localeName,
      other: '$up of $total Epicbox servers up',
      one: '$up of $total Epicbox server up',
    );
    return '$_temp0';
  }

  @override
  String deskKitLastBlock(String age) {
    return 'last block $age';
  }

  @override
  String deskKitLimitedNetwork(String site) {
    return '$site is not reachable; the facts come from the node only.';
  }

  @override
  String get deskKitFactHeight => 'Height';

  @override
  String get deskKitFactVersion => 'Version';

  @override
  String get deskKitFactAccepts => 'Accepts transactions';

  @override
  String get deskKitFactYes => 'Yes';

  @override
  String get deskKitFactNotYet => 'Not yet';

  @override
  String get deskKitFactUnknown => 'Unknown';

  @override
  String get deskKitFactLatency => 'Latency';

  @override
  String get deskKitFactUptime => 'Uptime';

  @override
  String get deskKitFactPeers => 'Peers';

  @override
  String get deskKitFactOperator => 'Operator';

  @override
  String get deskKitAtTip => 'synced';

  @override
  String deskKitBehind(int count, String blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$blocks behind',
      one: '$blocks behind',
    );
    return '$_temp0';
  }

  @override
  String deskKitVersionOut(String version) {
    return '$version is out';
  }

  @override
  String get deskKitVersionLatest => 'latest';

  @override
  String get deskKitUptimeWindow => 'last 24 h';

  @override
  String deskKitAtTime(String time) {
    return 'at $time';
  }

  @override
  String get deskKitListedOfficial => 'listed as official';

  @override
  String deskKitSourceChecked(String time, String site) {
    return '$site, checked $time';
  }

  @override
  String deskKitLatencyMeasured(String where) {
    return 'latency measured $where';
  }

  @override
  String deskKitSiteLastReached(String time, String site) {
    return '$site last reached $time';
  }

  @override
  String deskKitSince(String time) {
    return 'since $time';
  }

  @override
  String deskKitNodeSemantics(String status, String host) {
    return 'Node $status: $host';
  }

  @override
  String get deskKitNodeDownHead => 'Node not answering';

  @override
  String deskKitNodeDownText(String host) {
    return 'Switch to $host, the healthiest other node?';
  }

  @override
  String get deskKitSwitch => 'Switch';

  @override
  String get deskKitLimitedInfo => 'Limited info';

  @override
  String deskKitFromStatusSite(String site) {
    return 'from $site';
  }

  @override
  String get deskKitOverTor => 'over Tor';

  @override
  String get deskKitFromThisComputer => 'from this computer';

  @override
  String deskKitNodeUse(String host) {
    return 'Use $host';
  }

  @override
  String deskKitNodeUseOperator(String host, String operator) {
    return 'Use $host, $operator';
  }

  @override
  String deskKitNodeUseDown(String host) {
    return 'Use $host, not answering';
  }

  @override
  String deskKitNodeUseOperatorDown(String host, String operator) {
    return 'Use $host, $operator, not answering';
  }

  @override
  String deskKitLocalNodeUse(String state) {
    return 'Use the local node, $state';
  }

  @override
  String get deskKitMethodWaitingTor => 'Waiting for Tor';

  @override
  String deskKitMethodOverTor(String host) {
    return '$host, over Tor';
  }

  @override
  String get deskKitMethodOff => 'Off';

  @override
  String get deskKitMethodEpicboxOffDetail =>
      'Payments to this address wait on the Epicbox server.';

  @override
  String get deskKitMethodSlow => 'Slow';

  @override
  String deskKitMethodEpicboxDown(String host) {
    return '$host. The wallet keeps trying.';
  }

  @override
  String get deskKitMethodHttpOffDetail =>
      'Straight from another wallet while this one is open.';

  @override
  String deskKitMethodHttpInternet(String port) {
    return 'from the internet, port $port';
  }

  @override
  String get deskKitMethodHttpLocal => 'this computer only (127.0.0.1)';

  @override
  String get deskKitMethodNotReceiving => 'Not receiving';

  @override
  String deskKitMethodPortInUse(String port) {
    return 'Port $port is in use by another program. Close it, or change the port below.';
  }

  @override
  String get deskKitMethodNotInBuild => 'Not in this build';

  @override
  String get deskKitMethodTorOffDetail =>
      'Slower and more private. Blocked or not allowed in some countries.';

  @override
  String get deskKitMethodTorNotPublished => 'Not published';

  @override
  String deskKitMethodTorSendsWork(String reason) {
    return '$reason. Sends work.';
  }

  @override
  String get deskKitMethodTorNotReachableYet =>
      'The Tor address is not reachable yet';

  @override
  String get deskKitMethodTorStoppedDetail => 'Tor stopped.';

  @override
  String get deskKitMethodFiles => 'Direct · File Transfer';

  @override
  String get deskKitChipOverTor => 'Over Tor';

  @override
  String get deskKitChipStarting => 'Tor starting';

  @override
  String get deskKitChipNotConnected => 'Tor not connected';

  @override
  String get deskKitChipNotOverTor => 'Without Tor';

  @override
  String get deskKitPasswordNote =>
      'Estimated on this device from the length, common words, names and patterns, for an attacker trying 100,000 guesses a second on fast hardware. A guide, not a guarantee.';

  @override
  String get deskKitPasswordNoteLabel => 'How the time is estimated';

  @override
  String get deskKitNotCopied => 'Not copied';

  @override
  String get deskKitCopied => 'Copied';

  @override
  String deskKitQrOf(String title) {
    return 'QR code: $title';
  }

  @override
  String deskKitQrOfTag(String title, String tag) {
    return 'QR code: $title, $tag';
  }

  @override
  String deskKitQrShowOf(String title) {
    return 'Show the code of the $title';
  }

  @override
  String get deskKitQrShow => 'Show QR code';

  @override
  String get deskKitQrHide => 'Hide the code';

  @override
  String get deskKitQrHideCode => 'Hide the code';

  @override
  String get deskSetAcctNotForgotten => 'Not forgotten';

  @override
  String get deskSetAcctForgotten => 'Forgotten on this computer';

  @override
  String get deskSetAcctForgottenText => 'The next start asks the password.';

  @override
  String get deskSetAcctLabelNotSaved => 'Name not saved';

  @override
  String get deskSetAcctEnterLabel => 'Enter a name';

  @override
  String get deskSetAcctLabelSaved => 'Name saved';

  @override
  String get deskSetAcctLabel => 'Name';

  @override
  String get deskSetAcctLabelHint => 'Only shown in this app.';

  @override
  String get deskSetAcctSaveLabel => 'Save name';

  @override
  String get deskSetAcctWalletFolder => 'Wallet folder';

  @override
  String get deskSetAcctAppFiles => 'App files';

  @override
  String get deskSetAcctAppFilesHint => 'Settings and the log.';

  @override
  String get deskSetAcctNetwork => 'Network';

  @override
  String get deskSetAcctNetworkHint => 'Set when the wallet was created.';

  @override
  String get deskSetAcctRunSetup => 'Run setup…';

  @override
  String get deskSetAcctRemembered => 'Remembered on this computer';

  @override
  String deskSetAcctRememberedHint(String who) {
    return 'Opens at start without the password, for 30 days from when it was set. Sends still ask the password. $who';
  }

  @override
  String get deskSetAcctForget => 'Forget this computer';

  @override
  String get deskSetAcctPasswordHint => 'Unlocks this wallet.';

  @override
  String get deskSetAcctChangePassword => 'Change password…';

  @override
  String get deskSetAcctDeleteHint => 'Deletes its keys and database.';

  @override
  String get deskSetAcctFolderNotFound => 'Folder not found';

  @override
  String deskSetAcctCopyPath(String title) {
    return 'Copy path: $title';
  }

  @override
  String deskSetBackupWhenToday(String time) {
    return 'today, $time';
  }

  @override
  String deskSetBackupWhenYesterday(String time) {
    return 'yesterday, $time';
  }

  @override
  String deskSetBackupWhenDate(String day, String time) {
    return '$day, $time';
  }

  @override
  String get deskSetBackupNeverExported => 'Never exported.';

  @override
  String deskSetBackupLastExportNothingNew(String when) {
    return 'Last export $when · nothing new since.';
  }

  @override
  String deskSetBackupLastExportSince(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments since',
      one: '1 payment since',
    );
    return 'Last export $when · $_temp0.';
  }

  @override
  String deskSetBackupWriteFailedHere(String reason) {
    return 'Could not write to the folder: $reason. Choose another folder.';
  }

  @override
  String deskSetBackupWriteFailedIn(String folder, String reason) {
    return 'Could not write to $folder: $reason. Choose another folder.';
  }

  @override
  String get deskSetBackupWriteFailed =>
      'The file could not be written. Choose another folder.';

  @override
  String get deskSetBackupExportTitle => 'Export wallet data';

  @override
  String get deskSetBackupExportHint =>
      'Payment history, contacts, invoices and settings, in a file only a wallet with this recovery phrase opens. The phrase alone brings back the balance, not these.';

  @override
  String get deskSetBackupExporting => 'Exporting…';

  @override
  String get deskSetBackupExportButton => 'Export…';

  @override
  String get deskSetBackupImportTitle => 'Import wallet data';

  @override
  String get deskSetBackupImportHint =>
      'Brings back this wallet’s payment history, contacts, invoices and settings from a wallet data file. Nothing is removed; the same file twice changes nothing.';

  @override
  String get deskSetBackupImportButton => 'Import…';

  @override
  String get deskSetBackupCsvHint =>
      'A plain table for spreadsheets. Not encrypted, not importable.';

  @override
  String get deskSetBackupSaveDialogTitle => 'Save wallet data';

  @override
  String get deskSetBackupNotSaved => 'Not saved';

  @override
  String get deskSetBackupInFile => 'In the file';

  @override
  String deskSetBackupInFileCounts(int payments, int contacts) {
    String _temp0 = intl.Intl.pluralLogic(
      payments,
      locale: localeName,
      other: '$payments payments',
      one: '1 payment',
    );
    String _temp1 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts contacts',
      one: '1 contact',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get deskSetBackupInFileSub =>
      'Who paid what, fees, notes and labels; invoices; settings';

  @override
  String get deskSetBackupNotIn => 'Not in it';

  @override
  String get deskSetBackupNotInValue =>
      'The recovery phrase, keys, the password';

  @override
  String get deskSetBackupOpensWith => 'Opens with';

  @override
  String get deskSetBackupOpensWithValue =>
      'This wallet, or one restored from its recovery phrase';

  @override
  String get deskSetBackupFile => 'File';

  @override
  String get deskSetBackupFileNote => 'The file holds everything up to now.';

  @override
  String get deskSetBackupExportDesc =>
      'A file with this wallet’s payment history, contacts, invoices and settings.';

  @override
  String get deskSetBackupSaved => 'Saved';

  @override
  String get deskSetBackupKeepCopy =>
      'Keep a copy off this computer: a USB stick, another drive or cloud storage.';

  @override
  String get deskSetBackupOpenFolder => 'Open folder';

  @override
  String get deskSetBackupSaving => 'Saving…';

  @override
  String get deskSetBackupTryAgain => 'Try again';

  @override
  String get deskSetBackupSaveAs => 'Save as…';

  @override
  String get deskSetBackupOpenDialogTitle => 'Open wallet data file';

  @override
  String get deskSetBackupNothingNew => 'Nothing new';

  @override
  String deskSetBackupNothingNewBody(String file) {
    return 'Every record in $file was already here.';
  }

  @override
  String get deskSetBackupImported => 'Imported';

  @override
  String deskSetBackupReading(String file) {
    return 'Reading $file…';
  }

  @override
  String get deskSetBackupNotImported => 'Not imported';

  @override
  String get deskSetBackupBringsBack => 'Brings back';

  @override
  String get deskSetBackupBringsBackValue =>
      'Payment details and notes, older payments the list lost, contacts, invoices and settings';

  @override
  String get deskSetBackupNeeds => 'Needs';

  @override
  String get deskSetBackupNeedsValue =>
      'A file from this wallet (same recovery phrase). Restore the wallet from its phrase first.';

  @override
  String get deskSetBackupChooseFile => 'Choose file…';

  @override
  String get deskSetBackupImportDesc =>
      'Brings back this wallet’s payment history, contacts, invoices and settings; existing records stay.';

  @override
  String get deskSetBackupSaveCsvDialogTitle => 'Save payments as CSV';

  @override
  String get deskSetBackupCsvDialogTitle => 'Export CSV';

  @override
  String get deskSetBackupCsvDialogDesc =>
      'A plain table of this wallet’s payments, for spreadsheets.';

  @override
  String deskSetBackupCsvSavedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
    );
    return '$_temp0, newest first. Amounts in EPIC with 8 decimals; dates in UTC.';
  }

  @override
  String get deskSetBackupDateError => 'Enter a date as 2026-01-31';

  @override
  String get deskSetBackupDateHint => 'YYYY-MM-DD';

  @override
  String get deskSetBackupRange => 'Range';

  @override
  String get deskSetBackupRangeAll => 'All time';

  @override
  String get deskSetBackupRangeThisYear => 'This year';

  @override
  String get deskSetBackupRangeLastYear => 'Last year';

  @override
  String get deskSetBackupRangeCustom => 'Custom';

  @override
  String get deskSetBackupFrom => 'From';

  @override
  String get deskSetBackupTo => 'To';

  @override
  String deskSetBackupCsvInfo(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
    );
    return '$_temp0 · $file';
  }

  @override
  String deskSetBackupCsvInfoNoCount(String file) {
    return '$file';
  }

  @override
  String get deskSetBackupNotEncrypted => 'Not encrypted.';

  @override
  String get deskSetBackupNotEncryptedBody =>
      'Anyone with the file can read amounts, dates, addresses and notes.';

  @override
  String deskSetBackupReminderNever(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments are not in the exported wallet data.',
      one: '1 payment is not in the exported wallet data.',
    );
    return '$_temp0';
  }

  @override
  String deskSetBackupReminderChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count payments are new or changed since the last wallet data export.',
      one: '1 payment is new or changed since the last wallet data export.',
    );
    return '$_temp0';
  }

  @override
  String get deskSetBackupReminderBody =>
      'A restore from the recovery phrase brings back the balance, not who paid what.';

  @override
  String get deskSetBackupNotNow => 'Not now';

  @override
  String get deskSetDlgPwChanged => 'Password changed.';

  @override
  String get deskSetDlgPwTitle => 'Change password';

  @override
  String get deskSetDlgPwDescPlain =>
      'From now on the new password unlocks this wallet, and this computer no longer remembers it.';

  @override
  String get deskSetDlgPwCurrent => 'Current password';

  @override
  String get deskSetDlgPwWrong => 'Wrong password';

  @override
  String get deskSetDlgPwNew => 'New password';

  @override
  String get deskSetDlgPwRepeat => 'Repeat new password';

  @override
  String deskSetDlgRemoveToastList(String name) {
    return '$name removed from the list';
  }

  @override
  String deskSetDlgRemoveToastDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get deskSetDlgRemoveFilesKept => 'Files kept.';

  @override
  String deskSetDlgRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get deskSetDlgRemoveWhat => 'What to remove';

  @override
  String get deskSetDlgRemoveFromList => 'Remove from list';

  @override
  String deskSetDlgRemoveFromListHint(String folder) {
    return 'Files stay in $folder; Add a wallet brings it back.';
  }

  @override
  String get deskSetDlgDeleteWallet => 'Delete wallet';

  @override
  String deskSetDlgRemoveDeleteHint(String folder) {
    return 'Deletes its keys and database from $folder. Only the recovery phrase restores it; without it the coins are lost.';
  }

  @override
  String get deskSetDlgRemoveUnlock => 'Unlock this wallet';

  @override
  String get deskSetDlgRemoveIrreversible => 'Cannot be undone';

  @override
  String get deskSetDlgRemoveIrreversibleBody =>
      'Only the recovery phrase restores the wallet; without it the coins are lost for good.';

  @override
  String get deskSetDlgRemoveName => 'Wallet name';

  @override
  String deskSetDlgRemoveTypeName(String name) {
    return 'Type $name to confirm.';
  }

  @override
  String get deskSetDlgRemoveNameMismatch => 'Name does not match';

  @override
  String get deskSetDlgPassword => 'Password';

  @override
  String get deskSetDlgPhraseWritten => 'The recovery phrase is written down';

  @override
  String get deskSetDlgRemoving => 'Removing…';

  @override
  String get deskSetDlgWalletLocked => 'The wallet is locked';

  @override
  String get deskSetDlgDeleteTitle => 'Delete this wallet?';

  @override
  String get deskSetDlgDeleteDesc =>
      'Deletes the wallet and its seed from this computer. Only the recovery phrase restores it; without it the coins are lost.';

  @override
  String get deskSetFrameTitle => 'Settings';

  @override
  String get deskSetFrameSections => 'Settings sections';

  @override
  String get deskSetFrameNode => 'Node';

  @override
  String get deskSetFramePrivacy => 'Privacy';

  @override
  String get deskSetFrameAppearance => 'Appearance';

  @override
  String get deskSetFrameThisWallet => 'This wallet';

  @override
  String get deskSetFrameAllWallets => 'All wallets';

  @override
  String get deskSetFramePhrase => 'Recovery phrase';

  @override
  String get deskSetFrameRescan => 'Recheck balance';

  @override
  String get deskSetFrameAbout => 'About';

  @override
  String get deskSetFrameHelp => 'Help';

  @override
  String get deskSetFrameChecking => 'Checking…';

  @override
  String get deskSetFrameNodeSynced => 'Synced';

  @override
  String get deskSetFrameNodeSyncing => 'Syncing';

  @override
  String get deskSetFrameNever => 'never';

  @override
  String get deskSetFrameJustNow => 'just now';

  @override
  String deskSetFrameMinAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
      one: '$count min ago',
    );
    return '$_temp0';
  }

  @override
  String deskSetFrameHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h ago',
      one: '$count h ago',
    );
    return '$_temp0';
  }

  @override
  String deskSetFrameDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count d ago',
      one: '$count d ago',
    );
    return '$_temp0';
  }

  @override
  String get deskSetComboOpens => 'Opens the list';

  @override
  String get deskSetComboNoAnswer => 'No answer yet';

  @override
  String deskSetComboUse(String host) {
    return 'Use $host';
  }

  @override
  String get deskSetLnodeDidNotStart => 'The node did not start';

  @override
  String get deskSetLnodeDidNotStop => 'The node did not stop';

  @override
  String get deskSetLnodeDidNotRestart => 'The node did not restart';

  @override
  String get deskSetLnodeMoved => 'Chain data moved';

  @override
  String get deskSetLnodeFolderChanged => 'Data folder changed';

  @override
  String get deskSetLnodeFolderFailed => 'The folder did not change';

  @override
  String get deskSetLnodeStart => 'Start';

  @override
  String get deskSetLnodeStop => 'Stop';

  @override
  String get deskSetLnodeRestart => 'Restart';

  @override
  String get deskSetLnodeTabStatus => 'Status';

  @override
  String get deskSetLnodeTabPeers => 'Peers';

  @override
  String get deskSetLnodeWhileSyncing => 'While syncing';

  @override
  String deskSetLnodeWhileSyncingText(String host) {
    return 'Use $host until the local node is synced';
  }

  @override
  String get deskSetLnodeChange => 'Change…';

  @override
  String deskSetLnodeUseWhileSyncing(String host) {
    return 'Use $host while syncing';
  }

  @override
  String get deskSetLnodeDataFolder => 'Data folder';

  @override
  String deskSetLnodeUsed(String size) {
    return '$size used';
  }

  @override
  String get deskSetLnodeFreeUnknown => 'free space unknown';

  @override
  String deskSetLnodeFree(String size) {
    return '$size free';
  }

  @override
  String get deskSetLnodeOpen => 'Open';

  @override
  String get deskSetLnodeFolderNotOpened => 'Folder not opened';

  @override
  String get deskSetLnodeChainData => 'Chain data';

  @override
  String get deskSetLnodeChainPointed =>
      'This node reads another program’s folder; delete it there.';

  @override
  String get deskSetLnodeChainText =>
      'Use chain data another Epic node left on this computer, or delete this node’s data and download the chain again.';

  @override
  String get deskSetLnodeReuse => 'Reuse existing…';

  @override
  String get deskSetLnodeDelete => 'Delete…';

  @override
  String get deskSetLnodeAutostart => 'Start with the app';

  @override
  String get deskSetLnodeAutostartHint =>
      'Starts the node at launch and keeps it syncing while the app is open.';

  @override
  String get deskSetLnodeViewLog => 'View node log';

  @override
  String get deskSetLnodeChangeFolder => 'Change folder…';

  @override
  String deskSetLnodeUseMeanwhile(String host) {
    return 'Use $host meanwhile';
  }

  @override
  String get deskSetLnodeWaitingPeers => 'waiting for peers';

  @override
  String get deskSetLnodeSyncingLower => 'syncing';

  @override
  String deskSetLnodeStageUsing(String stage, String host) {
    return '$stage · using $host meanwhile';
  }

  @override
  String get deskSetLnodeNothingUntilSynced =>
      'Nothing can be sent or received until the local node is synced.';

  @override
  String get deskSetLnodeAtTip => 'at tip';

  @override
  String get deskSetLnodeStalledDetail =>
      'no progress for 5 min; restarted once already';

  @override
  String get deskSetLnodeNoProgress => 'The node makes no progress.';

  @override
  String get deskSetLnodeNoProgressText =>
      'Start the node again, or check the node log.';

  @override
  String deskSetLnodePortInUse(String port) {
    return 'Port $port is in use by another program.';
  }

  @override
  String get deskSetLnodePortInUseText =>
      'Close the other program, or choose that node under Node server.';

  @override
  String get deskSetLnodeDiskLow => 'Less than 2 GB free on this volume.';

  @override
  String get deskSetLnodeDiskLowText => 'Free space or change the data folder.';

  @override
  String get deskSetLnodeMissing =>
      'The node program is missing from this installation.';

  @override
  String get deskSetLnodeMissingText => 'Reinstall the wallet.';

  @override
  String get deskSetLnodeStopped => 'The node stopped by itself.';

  @override
  String get deskSetLnodeStoppedText => 'The last log lines may say why.';

  @override
  String deskSetLnodeUsesMeanwhile(String host) {
    return 'the wallet uses $host meanwhile';
  }

  @override
  String get deskSetLnodeNothingUntilRuns =>
      'nothing can be sent until it runs';

  @override
  String get deskSetLnodeTilePeers => 'Peers';

  @override
  String get deskSetLnodeTileSync => 'Sync';

  @override
  String get deskSetLnodeTileDownload => 'Download';

  @override
  String deskSetLnodeSoFar(String size) {
    return '$size so far';
  }

  @override
  String get deskSetLnodeTileDisk => 'Chain data on disk';

  @override
  String deskSetLnodeThisSession(String size) {
    return '+$size this session';
  }

  @override
  String deskSetLnodeVersion(String version) {
    return 'Version $version';
  }

  @override
  String deskSetLnodeRunning(String duration) {
    return 'running $duration';
  }

  @override
  String deskSetLnodeStoppedAt(String time) {
    return 'stopped $time';
  }

  @override
  String deskSetLnodePeersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peers',
      one: '$count peer',
    );
    return '$_temp0';
  }

  @override
  String deskSetLnodeMoving(String done, String total) {
    return 'Moving the chain data · $done of $total';
  }

  @override
  String get deskSetLnodeConnectingPeers => 'Connecting to peers';

  @override
  String deskSetLnodeStartedSecAgo(int seconds) {
    return 'started $seconds s ago';
  }

  @override
  String deskSetLnodeStartedAgo(String duration) {
    return 'started $duration ago';
  }

  @override
  String get deskSetLnodeSettingsChanged => 'Settings changed.';

  @override
  String get deskSetLnodeSettingsChangedText =>
      'Changes apply at the next restart.';

  @override
  String get deskSetLnodeSampled =>
      'Sampled every 30 s while this page is open.';

  @override
  String get deskSetLnodeTomlEdited =>
      'epic-server.toml was edited by hand; peer and folder settings here do not apply.';

  @override
  String get deskSetLnodeSyncProgress => 'Sync progress';

  @override
  String get deskSetLnodeStepHeaders => 'Headers';

  @override
  String get deskSetLnodeStepChainState => 'Chain state';

  @override
  String get deskSetLnodeStepBlocks => 'Blocks';

  @override
  String get deskSetLnodeStepsNone => 'Sync steps: none started';

  @override
  String deskSetLnodeStepOf(int n, String name) {
    return 'Sync step $n of 4: $name';
  }

  @override
  String deskSetLndAskTitle(String host) {
    return 'Use $host until the local node is synced?';
  }

  @override
  String deskSetLndAskDesc(String host) {
    return '$host, a public node, can stand in until the local node is synced.';
  }

  @override
  String get deskSetLndAskNote =>
      'Asked once. The node and the choice can be changed under Settings › Node › While syncing.';

  @override
  String get deskSetLndAskWait => 'Wait for the local node';

  @override
  String deskSetLndAskUse(String host) {
    return 'Use $host';
  }

  @override
  String get deskSetLndPickTitle => 'Node while syncing';

  @override
  String get deskSetLndPickDesc =>
      'The public node the wallet uses until the local node is synced.';

  @override
  String get deskSetLndDeleted => 'Chain data deleted';

  @override
  String deskSetLndFreed(String size) {
    return '$size freed';
  }

  @override
  String get deskSetLndNotDeleted => 'Chain data not deleted';

  @override
  String get deskSetLndDeleteTitle => 'Delete chain data';

  @override
  String deskSetLndDeleteDesc(String size, String path) {
    return 'Removes $size from $path; the chain downloads again on the next start. Keys and history stay.';
  }

  @override
  String deskSetLndDeleteDescNoSize(String path) {
    return 'Removes the chain data from $path. The node stops, and the whole chain downloads again on the next start (hours). Wallet keys and history are not touched.';
  }

  @override
  String deskSetLndTypeToConfirm(String word) {
    return 'Type “$word” to confirm';
  }

  @override
  String deskSetLndTypeToConfirmLabel(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get deskSetLndSourceCli => 'epic (the command-line node)';

  @override
  String get deskSetLndSourceGui => 'Epic GUI';

  @override
  String get deskSetLndSourceBundled => 'an earlier Epic Wallet';

  @override
  String get deskSetLndSourceCustom => 'another folder';

  @override
  String get deskSetLndInUse => 'Chain data in use';

  @override
  String get deskSetLndNotInUse => 'The folder is not in use';

  @override
  String get deskSetLndReuseTitle => 'Chain data found';

  @override
  String get deskSetLndReuseDesc =>
      'Another Epic node left chain data here. The local node can read that folder instead of downloading the chain.';

  @override
  String get deskSetLndLooking => 'Looking…';

  @override
  String deskSetLndLastWritten(String date) {
    return 'last written $date';
  }

  @override
  String get deskSetLndLocked => 'In use by another program';

  @override
  String get deskSetLndNothingCopied =>
      'Nothing is copied: the node reads that folder, and Delete chain data is off for it.';

  @override
  String get deskSetLndFresh => 'Download fresh';

  @override
  String deskSetLndFreshLine(String size) {
    return 'Into the wallet’s own folder. About $size.';
  }

  @override
  String get deskSetLndLogTitle => 'Node log';

  @override
  String get deskSetLndReading => 'Reading…';

  @override
  String get deskSetLndLogNote =>
      'Last 200 lines of epic-server.log in the data folder. Newest at the bottom.';

  @override
  String get deskSetLndBadFolder => 'That folder does not work';

  @override
  String get deskSetLndChooseAnother => 'Choose another';

  @override
  String deskSetLndMoveTitle(String size, String folder) {
    return 'Move $size to $folder?';
  }

  @override
  String get deskSetLndMoveDesc =>
      'The node stops while the data moves, then starts again from the new folder.';

  @override
  String get deskSetLndStartFresh => 'Start fresh there';

  @override
  String get deskSetLndMove => 'Move';

  @override
  String get deskSetLndProbNotEmpty => 'The folder is not empty.';

  @override
  String get deskSetLndProbInsideSource => 'It is inside the current folder.';

  @override
  String get deskSetLndProbSourceInside => 'The current folder is inside it.';

  @override
  String deskSetLndProbSpace(String needed, String free) {
    return 'Not enough space: $needed needed, $free free.';
  }

  @override
  String deskSetLndProbSpaceUnknown(String needed) {
    return 'Not enough space: $needed needed, unknown free.';
  }

  @override
  String get deskSetLndProbLocked => 'Another program holds it.';

  @override
  String get deskSetLndProbMissing => 'The current chain data is missing.';

  @override
  String get deskSetLndProbNotWritable => 'It cannot be written to.';

  @override
  String get deskSetLndProbIncomplete =>
      'The current chain data is incomplete.';

  @override
  String get deskSetLndProbForeign => 'Another program’s chain data is there.';

  @override
  String get deskSetPeersBannedToast => 'Peer banned';

  @override
  String get deskSetPeersUnbannedToast => 'Peer unbanned';

  @override
  String deskSetPeersNotAddress(String port) {
    return 'Not an IP address and port, such as 203.0.113.5:$port.';
  }

  @override
  String get deskSetPeersAlreadyPreferred => 'Already preferred.';

  @override
  String deskSetPeersMaxRange(int min, int max) {
    return '$min to $max.';
  }

  @override
  String get deskSetPeersReading => 'Reading the peers…';

  @override
  String deskSetPeersSummary(int connected, int inbound, int outbound) {
    return '$connected connected · $inbound in · $outbound out';
  }

  @override
  String deskSetPeersSummaryBanned(
    int connected,
    int inbound,
    int outbound,
    int banned,
  ) {
    return '$connected connected · $inbound in · $outbound out · $banned banned';
  }

  @override
  String get deskSetPeersIn => 'in';

  @override
  String get deskSetPeersOut => 'out';

  @override
  String get deskSetPeersBan => 'Ban';

  @override
  String get deskSetPeersColAddress => 'Address';

  @override
  String get deskSetPeersColDirection => 'Direction';

  @override
  String get deskSetPeersColVersion => 'Version';

  @override
  String get deskSetPeersColHeight => 'Height';

  @override
  String get deskSetPeersColFirstSeen => 'First seen';

  @override
  String get deskSetPeersNone => 'No peers connected.';

  @override
  String deskSetPeersMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more',
      one: '$count more',
    );
    return '$_temp0';
  }

  @override
  String deskSetPeersRefreshed(int seconds) {
    return 'Refreshed every $seconds s';
  }

  @override
  String get deskSetPeersBanned => 'Banned';

  @override
  String deskSetPeersBannedAt(String time) {
    return 'banned $time';
  }

  @override
  String get deskSetPeersUnban => 'Unban';

  @override
  String get deskSetPeersPreferred => 'Preferred peers';

  @override
  String get deskSetPeersPreferredLabel =>
      'Preferred peer, IP address and port';

  @override
  String get deskSetPeersAdd => 'Add';

  @override
  String get deskSetPeersMaxIn => 'Max incoming';

  @override
  String get deskSetPeersMaxInLabel => 'Max incoming peers';

  @override
  String get deskSetPeersMaxOut => 'Max outgoing';

  @override
  String get deskSetPeersMaxOutLabel => 'Max outgoing peers';

  @override
  String deskSetPeersPreferredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preferred:',
      one: '$count preferred:',
    );
    return '$_temp0';
  }

  @override
  String deskSetPeersForget(String peer) {
    return 'Forget $peer';
  }

  @override
  String deskSetPeersNote(int min, int max, int def) {
    return 'Max incoming and outgoing: $min to $max (default $def).';
  }

  @override
  String get deskSetLndDeleteQuestion => 'Delete chain data?';

  @override
  String get deskSetLogsMemoryOnly => 'The log is kept in memory only.';

  @override
  String get deskSetLogsClearTitle => 'Clear logs?';

  @override
  String get deskSetLogsClearDesc =>
      'Deletes the log files. A report sent later has only what is logged from now on.';

  @override
  String get deskSetLogsClear => 'Clear logs';

  @override
  String get deskSetLogsCleared => 'Logs cleared';

  @override
  String deskSetLogsToday(String time) {
    return 'today $time';
  }

  @override
  String deskSetLogsTomorrow(String time) {
    return 'tomorrow $time';
  }

  @override
  String get deskSetLogsTitle => 'Logs';

  @override
  String get deskSetLogsLevel => 'Log level';

  @override
  String get deskSetLogsLevelNormal =>
      'Normal. Detailed keeps more lines on disk for 24 hours; addresses may appear in the file, reports leave them out.';

  @override
  String deskSetLogsLevelDetailed(String until) {
    return 'Detailed until $until, then Normal. Addresses may appear in the file; reports leave them out.';
  }

  @override
  String deskSetLogsLevelDetailedCore(String until) {
    return 'Detailed until $until, then Normal. Addresses may appear in the file; reports leave them out. Wallet core lines get detailed from the next app start.';
  }

  @override
  String get deskSetLogsNormal => 'Normal';

  @override
  String get deskSetLogsDetailed => 'Detailed';

  @override
  String get deskSetLogsFiles => 'Log files';

  @override
  String deskSetLogsSize(String size, String max) {
    return 'Current size $size of $max. Keeps one older file.';
  }

  @override
  String get deskSetLogsOpenFolder => 'Open log folder';

  @override
  String deskSetNodePortNote(String port) {
    return 'Check the address and the port (usually $port).';
  }

  @override
  String deskSetNodeListNote(String site) {
    return 'Status from $site; latency measured from this computer.';
  }

  @override
  String get deskSetNodeRowNotSetUp => 'Not set up';

  @override
  String get deskSetNodeRowStopped => 'Stopped';

  @override
  String get deskSetNodeRowStarting => 'Starting';

  @override
  String deskSetNodeRowSyncingPct(String percent) {
    return 'Syncing $percent';
  }

  @override
  String get deskSetNodeRowStalled => 'Stalled';

  @override
  String get deskSetNodeRowFailed => 'Failed';

  @override
  String get deskSetNodeLocalInUse => 'Local node in use';

  @override
  String get deskSetNodeLocalInUseText =>
      'It downloads the whole chain. Needs 5 GB free.';

  @override
  String get deskSetNodeLocalNode => 'Local node';

  @override
  String get deskSetNodeGroupComputer => 'This computer';

  @override
  String get deskSetNodeServer => 'Node server';

  @override
  String get deskSetNodeServerHint =>
      'The node the wallet reads the chain through and sends with.';

  @override
  String get deskSetNodeBackground => 'Sync in background';

  @override
  String get deskSetNodeBackgroundHint =>
      'Closing the window keeps the node syncing. The app stays in the tray.';

  @override
  String get deskSetPhraseNotCopied => 'Not copied';

  @override
  String get deskSetPhraseClipboardRefused => 'The clipboard refused the text.';

  @override
  String get deskSetPhraseCopied => 'Phrase copied';

  @override
  String get deskSetPhraseCleared => 'The clipboard is cleared in 60 s.';

  @override
  String get deskSetPhraseEnterPassword => 'Enter the password.';

  @override
  String get deskSetPhraseWrongPassword => 'Wrong password.';

  @override
  String get deskSetPhraseIntro =>
      'Write these words on paper, in order. They are the only way to restore this wallet.';

  @override
  String get deskSetPhrasePanel => 'Enter the password to show the words';

  @override
  String get deskSetPhraseShowWords => 'Show recovery phrase';

  @override
  String deskSetPhraseWordsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recovery phrase, $count words',
      one: 'Recovery phrase, $count word',
    );
    return '$_temp0';
  }

  @override
  String get deskSetPhraseShowQr => 'Show QR code';

  @override
  String get deskSetPhraseHideWords => 'Hide recovery phrase';

  @override
  String deskSetPhraseHidesIn(int seconds) {
    return 'Hides in $seconds s';
  }

  @override
  String get deskSetPhraseBackUp => 'Back up the phrase';

  @override
  String get deskSetPhraseBackUpText =>
      'Anyone with these words can take the coins. Check that nobody can see the screen.';

  @override
  String get deskSetPrivTor => 'Tor';

  @override
  String deskSetPrivUseStatus(String site) {
    return 'Use $site';
  }

  @override
  String get deskSetPrivUseStatusHint =>
      'Shows which nodes and Epicbox servers are online, from a public list on status.btlabs.uk.';

  @override
  String deskSetRecvMethodOnFailed(String method) {
    return '$method not turned on';
  }

  @override
  String deskSetRecvMethodOffFailed(String method) {
    return '$method not turned off';
  }

  @override
  String get deskSetRecvServerNotChanged => 'Server not changed';

  @override
  String get deskSetRecvReceiving => 'Receiving';

  @override
  String deskSetRecvSwitching(String method) {
    return 'Switching $method receiving';
  }

  @override
  String deskSetRecvMethodReceiving(String method) {
    return '$method receiving';
  }

  @override
  String get deskSetRecvNotSaved => 'Not saved';

  @override
  String get deskSetRecvAutostart => 'Start with the wallet';

  @override
  String get deskSetRecvAutostartHint => 'Turns on at unlock.';

  @override
  String deskSetRecvMethodAutostart(String method) {
    return '$method: start with the wallet';
  }

  @override
  String get deskSetRecvEpicboxText =>
      'The Epicbox server holds payments until the wallet opens.';

  @override
  String get deskSetRecvEpicboxServer => 'Legacy Epicbox server';

  @override
  String get deskSetRecvEpicboxServerHint =>
      'The server in use is part of your Legacy Epicbox address. Only you change it.';

  @override
  String get deskSetRecvSwitchingServer => 'Switching the Epicbox server…';

  @override
  String deskSetRecvListNote(String site) {
    return 'Status from $site.';
  }

  @override
  String get deskSetRecvHttpText =>
      'Straight from another wallet at this computer’s web address, while this wallet is open.';

  @override
  String get deskSetRecvHttpOffTitle => 'Off while Tor is on';

  @override
  String get deskSetRecvHttpOffText =>
      'Payments straight from another wallet arrive at the Link · Tor address instead.';

  @override
  String get deskSetHttpNotChanged => 'Not changed';

  @override
  String get deskSetHttpPortError => 'Port must be 1024 to 65535';

  @override
  String get deskSetHttpGuideHelp => 'Receive from the internet: how it works';

  @override
  String get deskSetHttpPort => 'Port';

  @override
  String deskSetHttpPortHint(String port) {
    return '1024 to 65535. Default $port.';
  }

  @override
  String get deskSetHttpPortLabel => 'HTTP port';

  @override
  String get deskSetHttpGuideTitle => 'Receive from the internet';

  @override
  String get deskSetHttpGuideNowPublic => 'Now: from the internet.';

  @override
  String get deskSetHttpGuideNowLocal =>
      'Now: local only. Only programs on this computer reach the HTTP address.';

  @override
  String get deskSetHttpStep1 => 'Listen on all interfaces';

  @override
  String deskSetHttpStep1Text(String port) {
    return 'The wallet answers on 0.0.0.0, port $port, so other devices can send to it.';
  }

  @override
  String get deskSetHttpStep2 => 'Forward the port';

  @override
  String deskSetHttpStep2Text(String port) {
    return 'On the router’s page (often 192.168.1.1), find Port forwarding and forward TCP $port to this computer.';
  }

  @override
  String get deskSetHttpStep3 => 'Share the public address';

  @override
  String deskSetHttpStep3Text(String port) {
    return 'Senders use http://<public IP>:$port. The public IP can change.';
  }

  @override
  String get deskSetHttpNoRouter => 'No router setup?';

  @override
  String get deskSetHttpNoRouterText =>
      'Tor works from anywhere with nothing to forward.';

  @override
  String get deskSetHttpTurnOnTor => 'Turn on Tor';

  @override
  String get deskSetHttpExposed =>
      'Only the receiving API is exposed. Plain HTTP is not encrypted.';

  @override
  String get deskSetHttpBackLocal => 'Back to local only';

  @override
  String get deskSetReportNotSent => 'The report was not sent. Try again.';

  @override
  String get deskSetReportSaveDialog => 'Save the report';

  @override
  String get deskSetReportSaved => 'Saved. Cleaned of secrets, not encrypted.';

  @override
  String get deskSetReportNotSaved => 'The file was not saved. Try again.';

  @override
  String get deskSetReportText => 'Report text';

  @override
  String deskSetReportAppLog(String size) {
    return 'App log (last $size)';
  }

  @override
  String get deskSetReportSent => 'Report sent';

  @override
  String get deskSetReportArrived => 'The report arrived.';

  @override
  String deskSetReportArrivedRef(String id) {
    return 'The report arrived. Its reference is $id.';
  }

  @override
  String get deskSetReportDescribe => 'Describe what happened.';

  @override
  String get deskSetReportTitle => 'Report a problem';

  @override
  String get deskSetReportDesc =>
      'Encrypted so only the developer can read it. Save to file keeps an unencrypted copy.';

  @override
  String get deskSetReportWhat => 'What happened';

  @override
  String get deskSetReportWhatHint =>
      'What you did, what you expected, what happened instead';

  @override
  String get deskSetReportAttach => 'Attach logs';

  @override
  String get deskSetReportAttachHint =>
      'The newest part of the app log, without the recovery phrase, password and other secrets.';

  @override
  String get deskSetReportSentWhat => 'What is sent';

  @override
  String get deskSetReportNotSentTitle => 'Not sent';

  @override
  String get deskSetReportOff => 'Sending is off in this build';

  @override
  String get deskSetReportSaveToFile => 'Save to file';

  @override
  String get deskSetReportSend => 'Send';

  @override
  String get deskSetRescanComplete => 'Scan complete';

  @override
  String get deskSetRescanStoppedLine => 'Scan stopped';

  @override
  String get deskSetRescanLog => 'Recheck log';

  @override
  String get deskSetRescanText =>
      'Checks the chain again for this wallet’s coins. Use it when the balance looks wrong.';

  @override
  String get deskSetRescanDeleteUnconfirmed => 'Delete unconfirmed';

  @override
  String get deskSetRescanDeleteHint =>
      'Also cancels every open payment and unlocks its coins. A payment already posted to the network is cancelled by spending its coins back to this wallet, which costs a fee.';

  @override
  String get deskSetRescanScanning =>
      'Scanning the chain. The wallet stays usable; the balance updates when the scan ends.';

  @override
  String get deskSetRescanStopping => 'Stopping…';

  @override
  String deskSetRescanChecking(int percent) {
    return 'Checking… $percent%';
  }

  @override
  String get deskSetRescanFailed => 'Scan failed';

  @override
  String get deskSetRescanNoneFound => 'No unconfirmed payment was found.';

  @override
  String get deskSetRescanCancelled =>
      'Unconfirmed payments were cancelled and the coins unlocked.';

  @override
  String get deskSetRescanNotRead => 'Not read';

  @override
  String get deskSetRescanFinished => 'Recheck finished';

  @override
  String get deskSetRescanUpToDate => 'The balance is up to date.';

  @override
  String get deskSetRescanResumed =>
      'The scan carried on from where it stopped; the counts cover that part.';

  @override
  String get deskSetRescanStoppedEarly =>
      'Stopped before the end. The balance was read again; start again to carry on.';

  @override
  String get deskSetRescanNotDeleted =>
      'Unconfirmed payments were not cancelled: that runs only when a scan completes.';

  @override
  String get deskSetRescanBefore => 'Balance before';

  @override
  String get deskSetRescanAfter => 'Balance after';

  @override
  String get deskSetRescanFound => 'Outputs found';

  @override
  String get deskSetRescanRestored => 'Restored';

  @override
  String get deskSetRescanRevived => 'Unlocked again';

  @override
  String get deskSetRescanUnlocked => 'Unlocked';

  @override
  String get deskSetRescanDeleted => 'Deleted';

  @override
  String deskSetWalletsAddedBack(String name) {
    return '$name added back';
  }

  @override
  String get deskSetWalletsNotAddedBack => 'Not added back';

  @override
  String get deskSetWalletsOpenNow => 'Open now';

  @override
  String get deskSetWalletsFolderMissing => 'Folder missing';

  @override
  String deskSetWalletsShowFolder(String name) {
    return 'Show $name in its folder';
  }

  @override
  String deskSetWalletsRemove(String name) {
    return 'Remove $name…';
  }

  @override
  String get deskSetWalletsRemovedGroup => 'Removed from list';

  @override
  String get deskSetWalletsAddBack => 'Add back';

  @override
  String get deskSetWalletsAdd => 'Add a wallet';

  @override
  String get deskSetWalletsCreate => 'Create a wallet';

  @override
  String get deskSetWalletsCreateText =>
      'A new wallet with a new recovery phrase.';

  @override
  String get deskSetWalletsImport => 'Import wallets';

  @override
  String get deskSetWalletsImportText =>
      'From an older Epic Wallet or a folder';

  @override
  String get deskSetWalletsRestore => 'Restore from phrase';

  @override
  String get deskSetWalletsRestoreText => 'From the recovery phrase';

  @override
  String get deskSetupConfirmPassword => 'Confirm password';

  @override
  String get deskSetupPasswordShort => 'At least 8 characters';

  @override
  String get deskSetupPasswordsDiffer => 'Passwords differ';

  @override
  String get deskSetupBack => 'Back';

  @override
  String get deskSetupNewWalletAdded => 'New wallet added.';

  @override
  String get deskSetupCapsLock => 'Caps Lock is on';

  @override
  String deskSetupStepSem(int number, int total, String label) {
    return 'Step $number of $total: $label';
  }

  @override
  String get deskSetupTryAgain => 'Try again';

  @override
  String get deskSetupNotSaved => 'Not saved';

  @override
  String get deskSetupStepPrefs => 'Preferences';

  @override
  String get deskSetupStepNode => 'Node';

  @override
  String get deskSetupStepEpicbox => 'Epicbox';

  @override
  String get deskSetupAgain =>
      'Running setup again. Nothing changes until Save on the last step.';

  @override
  String get deskSetupNodeTitle => 'Choose a node';

  @override
  String get deskSetupNodeLead =>
      'The wallet reads the chain and sends through an Epic node.';

  @override
  String get deskSetupLocalTitle => 'Local node';

  @override
  String get deskSetupLocalLead =>
      'What running the node here means, and which node to use.';

  @override
  String get deskSetupEpicboxTitle => 'Epicbox';

  @override
  String get deskSetupSideTitle => 'Set up';

  @override
  String get deskSetupBackToWallet => 'Back to wallet';

  @override
  String get deskSetupSave => 'Save settings';

  @override
  String get deskSetupNodeServer => 'Node server';

  @override
  String get deskSetupCheckingNodes => 'Checking nodes…';

  @override
  String get deskSetupPickNode => 'Pick a node';

  @override
  String get deskSetupRemoteNode => 'Remote node';

  @override
  String get deskSetupRemoteNodeText => 'Any public node. Ready at once.';

  @override
  String get deskSetupLocalNodeText =>
      'Runs on this computer: private, but needs disk space and a first sync.';

  @override
  String get deskSetupEpicboxText =>
      'The Epicbox server holds payments until the wallet opens.';

  @override
  String get deskSetupEpicboxServer => 'Legacy Epicbox server';

  @override
  String deskSetupSaveStartsFallback(String node) {
    return 'Save starts the node; $node stands in until it is synced.';
  }

  @override
  String get deskSetupSaveStarts =>
      'Save starts the node. The first sync takes hours; the wallet opens meanwhile.';

  @override
  String get deskSetAboutLicencesLead =>
      'Open-source software in this wallet, each under its own licence.';

  @override
  String get deskSetAboutLicenceApp => 'BT Wallet by BT Labs: Apache-2.0.';

  @override
  String get deskSetAboutBrowserNotOpened => 'Browser not opened';

  @override
  String get deskSetAboutOpen => 'Open';

  @override
  String deskSetAboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String deskSetAboutNode(String version) {
    return 'Node $version';
  }

  @override
  String get deskSetAboutLicences => 'Licences';

  @override
  String get deskSetAboutSource => 'Source code';

  @override
  String get deskSetAboutView => 'View';

  @override
  String deskSetAboutChecked(String ago) {
    return 'Checked $ago.';
  }

  @override
  String deskSetAboutLatest(String version) {
    return '$version is the latest';
  }

  @override
  String deskSetAboutAvailable(String version) {
    return 'Update available: $version';
  }

  @override
  String get deskSetAboutCouldNotCheck => 'Could not check';

  @override
  String get deskSetAboutUpdates => 'Updates';

  @override
  String get deskSetAboutCheckNow => 'Check';

  @override
  String get deskSetAboutAgoNow => 'just now';

  @override
  String deskSetAboutAgoMin(int count) {
    return '$count min ago';
  }

  @override
  String deskSetAboutAgoHours(int count) {
    return '$count h ago';
  }

  @override
  String deskSetAboutAgoDays(int count) {
    return '$count d ago';
  }

  @override
  String get deskSetAboutCopyLink => 'Copy link';

  @override
  String get deskSetAppearTheme => 'Theme';

  @override
  String get deskSetAppearThemeHint => 'System follows the computer’s setting.';

  @override
  String get deskSetAppearSystem => 'System';

  @override
  String get deskSetAppearDark => 'Dark';

  @override
  String get deskSetAppearLight => 'Light';

  @override
  String get deskSetAppearScale => 'Interface scale';

  @override
  String get deskSetAppearScaleHint =>
      'Text and controls, larger or smaller. Applies at once.';

  @override
  String get deskSetAppearLanguage => 'Language';

  @override
  String get deskSetAppearLanguageHint => 'Applies at once.';

  @override
  String get deskSetAppearHideHint =>
      'Shows dots in place of balances and amounts.';

  @override
  String deskSetHelpNoMatchText(String query) {
    return 'No topic matches “$query”. Try another word.';
  }

  @override
  String deskSetHelpFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count topics found',
      one: '$count topic found',
    );
    return '$_temp0';
  }

  @override
  String get deskSetHelpNoMatch => 'No topic matches';

  @override
  String get deskSetHelpReportText =>
      'Describe what went wrong; the cleaned app log can go with it, encrypted to the developer.';

  @override
  String get deskSetHelpShowLess => 'Show less';

  @override
  String get deskSetHelpReadMore => 'Read more';

  @override
  String get deskSetHelpEb1 =>
      'The sending wallet passes the payment to Epicbox and locks the outputs.';

  @override
  String get deskSetHelpEb2 =>
      'Epicbox delivers it when the receiving wallet is online. That wallet adds its part and signs.';

  @override
  String get deskSetHelpEb3 => 'The receiving wallet sends it back to Epicbox.';

  @override
  String get deskSetHelpEb4 => 'Epicbox passes it back to the sending wallet.';

  @override
  String get deskSetHelpSigns =>
      'The sending wallet signs too, finishes the transaction and posts it to the network.';

  @override
  String deskSetHelpFinal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The network puts it in a block. After $count confirmations it is final.',
      one:
          'The network puts it in a block. After $count confirmation it is final.',
    );
    return '$_temp0';
  }

  @override
  String get deskSetHelpFile1 =>
      'The sending wallet saves a payment file and locks the outputs. The file goes to the recipient by any means.';

  @override
  String get deskSetHelpFile2 =>
      'The recipient’s wallet opens it, adds its part, signs and saves a response file.';

  @override
  String get deskSetHelpFile3 => 'The response file comes back to the sender.';

  @override
  String get deskSetHelpFile4 =>
      'The sender opens the response file under Finalize.';

  @override
  String get deskSetHelpSender => 'Sender';

  @override
  String get deskSetHelpFile => 'File Transfer';

  @override
  String get deskSetHelpRecipient => 'Recipient';

  @override
  String get deskSetHelpNetwork => 'Network';

  @override
  String get deskSetHelpTravels => 'How a transaction travels';

  @override
  String get deskSetHelpOverEpicbox => 'Over Epicbox';

  @override
  String get deskSetHelpWithFile => 'With a file';

  @override
  String deskSetHelpStep(int number, int total) {
    return 'Step $number of $total';
  }

  @override
  String get deskSetHelpSearch => 'Search help';

  @override
  String get deskSetHelpSearchKeys =>
      'Press / to search. Esc clears the search.';

  @override
  String get deskSetHelpSearchHint =>
      'For example: file, confirmations, phrase';

  @override
  String get deskSetHelpClear => 'Clear search';

  @override
  String get deskSetHelpTourAgain => 'Show the tour again';

  @override
  String deskSetHelpTopics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count topics',
      one: '$count topic',
    );
    return '$_temp0';
  }

  @override
  String get deskErrSecretProtect =>
      'Windows could not protect the wallet’s secrets (DPAPI refused), so nothing was saved. Sign in to Windows at this computer with a normal user account, not a remote or service session, then try again.';

  @override
  String get deskKeyringMissingTitle => 'No keyring found';

  @override
  String get deskKeyringMissingText =>
      'BT Wallet keeps its settings and the wallet’s sealed password in the system keyring, and none answered. Install or start a keyring (GNOME Keyring or KWallet), or use a desktop session that runs one, then choose Retry.';

  @override
  String get deskKeyringLockedTitle => 'The keyring is locked';

  @override
  String get deskKeyringLockedText =>
      'BT Wallet keeps its settings and the wallet’s sealed password in the system keyring, which is locked. Choose Unlock now to have the system ask for the keyring password, or unlock it another way and choose Retry.';

  @override
  String get deskKeyringUnlockNow => 'Unlock now';

  @override
  String get txStatusNotDelivered => 'Not delivered';

  @override
  String get txDetailsNotDeliveredBody =>
      'This payment did not reach the Epicbox server yet, so the recipient has not received it. The coins stay locked until it is sent again or cancelled.';

  @override
  String get txDetailsSendAgainDone =>
      'Sent again. It completes when the recipient’s wallet comes online.';

  @override
  String get deskTxThisWallet => 'This wallet';

  @override
  String get deskErrOldLinks =>
      'This wallet’s folder has links in it, so it is not imported. Restore it from the recovery phrase.';

  @override
  String get deskErrOldIncomplete =>
      'This wallet’s folder could not be read completely, so it is not imported. Restore it from the recovery phrase.';

  @override
  String get deskErrOldSeedTooLarge =>
      'The wallet.seed file is too large to be a wallet seed.';

  @override
  String get deskErrSendUnbuildable =>
      'This transaction cannot be built from the available coins.';

  @override
  String get deskErrNothingToConsolidate =>
      'Nothing to consolidate: fewer than two spendable outputs.';

  @override
  String deskSetReportFileNone(String name) {
    return '$name (not included)';
  }

  @override
  String deskSetReportFileAll(String name, String size) {
    return '$name (all, $size)';
  }

  @override
  String deskSetReportFilePart(String name, String part, String size) {
    return '$name (last $part of $size)';
  }

  @override
  String get deskErrTxNotFound => 'Transaction not found';

  @override
  String get deskTxNowUndelivered =>
      'Not delivered. The payment did not reach the Epicbox server, so the recipient has not received it. Send it again, or cancel it to free the coins.';

  @override
  String get deskTxStatusUndelivered => 'Not delivered';

  @override
  String get deskTxSendAgain => 'Send again';

  @override
  String get deskTxNotSent => 'Not sent';

  @override
  String get deskTxSentAgain => 'Sent again';

  @override
  String get deskTxSentAgainText =>
      'It completes when the recipient’s wallet comes online.';

  @override
  String get deskSendFeeChangedTitle => 'The fee changed';

  @override
  String deskSendFeeChangedText(String fee, String was) {
    return 'The wallet’s outputs changed, so the fee is now $fee EPIC instead of $was EPIC. Check it and send again.';
  }

  @override
  String deskSendMessageCount(int used, int max) {
    return '$used / $max';
  }

  @override
  String get deskSendMessageTooLongPlain =>
      'The message is too long. Shorten it.';

  @override
  String get deskSetPhraseCopyTitle => 'Copy the recovery phrase?';

  @override
  String get deskSetPhraseCopyText =>
      'Anyone with these words can take the coins. Store the copy somewhere safe.';

  @override
  String get deskOutAdvanced => 'Manage outputs';

  @override
  String get deskOutStrategyHint =>
      'Which outputs a payment spends. Smallest spends the smallest outputs that cover the amount; All spends every output and returns one.';

  @override
  String get txStatusNotPosted => 'Not on the network';

  @override
  String get txStatusStalled => 'Stalled';

  @override
  String get txDetailsStalledBody =>
      'The recipient has not posted this payment yet.';

  @override
  String get txDetailsNotDeliveredDirectBody =>
      'This payment did not reach the recipient’s wallet. The coins stay locked until it is sent again or cancelled.';

  @override
  String invoiceDetailsStalled(String service) {
    return '$service has not posted the payment yet.';
  }

  @override
  String get deskTxStatusNotPosted => 'Not on the network';

  @override
  String get deskTxNowNotPosted =>
      'Not on the network. The node did not take this payment. Post it again; it cannot go through twice.';

  @override
  String get deskTxBroadcastAgain => 'Post again';

  @override
  String get deskTxBroadcastDone => 'Posted to the network';

  @override
  String deskTxNowUndeliveredDirect(String method) {
    return 'Not delivered. The recipient’s wallet did not take the payment ($method). Send it again, or cancel it to free the coins.';
  }

  @override
  String get deskInvPayStalled => 'Stalled';

  @override
  String deskInvPayerStalledTitle(String service) {
    return 'Payment to $service is stalled';
  }

  @override
  String get deskInvPayerStalledText =>
      'Not delivered: it has not reached the network yet, and the coins stay locked. Send again sends it once more without a second approval.';

  @override
  String get deskTxLabelAdd => 'Add label';

  @override
  String get deskTxLabelEdit => 'Edit label';

  @override
  String get deskTxLabelHint => 'Add label';

  @override
  String get deskTxLabelField => 'Label';

  @override
  String get deskTxLabelAdded => 'Label added';

  @override
  String get deskTxLabelSaved => 'Label saved';

  @override
  String get deskTxLabelRemoved => 'Label removed';

  @override
  String get deskTxLabelNotSaved => 'Label not saved';

  @override
  String get deskTxDetailsAdd => 'Add details';

  @override
  String get deskTxDetailsEdit => 'Edit';

  @override
  String get deskTxDetailsTitleAdd => 'Add details';

  @override
  String get deskTxDetailsTitleEdit => 'Edit details';

  @override
  String get deskTxDetailsTip => 'Only for payments found by a recheck.';

  @override
  String get deskTxDetailsFrom => 'From';

  @override
  String get deskTxDetailsFromTip => 'Who paid, for the records. Not verified.';

  @override
  String get deskTxDetailsFromHint => 'Address of the sender';

  @override
  String get deskTxDetailsFromBad =>
      'Use an Epicbox, http(s) or .onion address.';

  @override
  String get deskTxDetailsNote => 'Private note';

  @override
  String get deskTxDetailsAdded => 'Details added';

  @override
  String get deskTxDetailsSaved => 'Details saved';

  @override
  String get deskTxDetailsRemoved => 'Details removed';

  @override
  String get deskTxDetailsNotSaved => 'Details not saved';

  @override
  String get deskTxManualTag => 'Added by you';

  @override
  String deskTxManualTip(String date) {
    return 'Added by you on $date. Not from the chain.';
  }

  @override
  String get deskTxManualTipNoDate => 'Added by you. Not from the chain.';

  @override
  String deskTxManualTipFrom(String date) {
    return 'Added by you on $date. Not from the chain, not verified.';
  }

  @override
  String get deskTxManualTipFromNoDate =>
      'Added by you. Not from the chain, not verified.';

  @override
  String get deskHistConflictTitle => 'Details differ';

  @override
  String deskHistConflictLead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'The file has different details for $n payments. The current details stay; pick the file’s to replace them.',
      one: 'The file has different details for 1 payment. The current details stay; pick the file’s to replace them.',
    );
    return '$_temp0';
  }

  @override
  String get deskHistConflictMine => 'Current';

  @override
  String get deskHistConflictBackup => 'File';

  @override
  String get deskHistConflictKeepAll => 'Keep all current';

  @override
  String get deskHistConflictImport => 'Import';

  @override
  String get deskHistConflictEmpty => 'empty';

  @override
  String deskHistImportedReplaced(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n details replaced, the rest kept.',
      one: '$n detail replaced, the rest kept.',
    );
    return '$_temp0';
  }

  @override
  String relayNoAnswer(String relay) {
    return '$relay did not answer.';
  }

  @override
  String txDetailsNotDeliveredRelayBody(String relay) {
    return '$relay did not answer, so the recipient has not received this payment. The coins stay locked until it is sent again or cancelled.';
  }

  @override
  String deskErrNotDeliveredRelay(String relay) {
    return 'Not delivered: $relay did not answer. The payment waits in Activity; cancel it there to free the coins.';
  }

  @override
  String deskErrRelayNoAnswer(String relay) {
    return '$relay did not answer.';
  }

  @override
  String deskTxNowUndeliveredRelay(String relay) {
    return 'Not delivered: the Epicbox server $relay did not answer. Send it again, or cancel it to free the coins.';
  }

  @override
  String get deskInvNoticeReceiveSuperseded =>
      'Another device with this wallet received a payment this device was also receiving. Recheck balance to see it here.';

  @override
  String deskHistConflictLeadOldWallet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'The old wallet’s history has different details for $n payments. The current details stay; pick the old wallet’s to replace them.',
      one:
          'The old wallet’s history has different details for $n payment. The current details stay; pick the old wallet’s to replace them.',
    );
    return '$_temp0';
  }

  @override
  String get deskHistConflictOldWallet => 'Old wallet';

  @override
  String get deskHistConflictApply => 'Apply';

  @override
  String get deskUpdAvailable => 'Update available';

  @override
  String deskUpdDownload(String version) {
    return 'Download $version';
  }

  @override
  String get deskUpdOpensPage => 'Opens the download page';

  @override
  String deskUpdDownloading(String percent) {
    return 'Downloading $percent%';
  }

  @override
  String get deskUpdRestart => 'Restart to update';

  @override
  String deskUpdReady(String version) {
    return '$version is ready';
  }

  @override
  String get deskUpdRestartHint =>
      'The app closes, installs it and opens again.';

  @override
  String get deskUpdFailed => 'Could not download the update';

  @override
  String get deskUpdTryAgain => 'Try again';

  @override
  String get deskUpdInstallFailed => 'Could not install the update';

  @override
  String get deskUpdOpenPage => 'Open the download page';

  @override
  String get deskUpdErrDamaged =>
      'The file did not match the signed update information.';

  @override
  String get deskUpdErrStopped => 'The download stopped.';

  @override
  String get deskUpdErrInstall => 'The new version could not be put in place.';

  @override
  String get deskUpdUnfinished => 'Update did not finish. Try again.';

  @override
  String get advExperimental => 'Experimental';

  @override
  String get advTitle => 'Advanced';

  @override
  String get advIntro =>
      'Each switch shows one more part of the wallet, where it belongs.';

  @override
  String get advOutputs => 'Outputs';

  @override
  String get advOutputsHint =>
      'Shows the Outputs page, under This wallet and on Home. It lists the coins the balance is made of and can split or consolidate them. A split or consolidation in progress keeps the page visible.';

  @override
  String get advTechnical => 'Technical details';

  @override
  String get advTechnicalHint =>
      'Shows the technical rows on a payment’s details: kernel, slate ID, commitments and block height. In Invoices settings, shows how long an invoice stays payable.';

  @override
  String get advSendOptions => 'Send options';

  @override
  String get advSendOptionsHint =>
      'Shows Strategy for sends, Split change and Post payments in Settings › Payments: which outputs a payment spends, whether its change is split, and how it is posted. Stays visible while any of them is not at its default.';

  @override
  String get advServerDetails => 'Server details';

  @override
  String get advServerDetailsHint =>
      'Shows hosts, latency, version and block height in the server pickers and on the status card, and the Epicbox address under Receive.';

  @override
  String get advRecheckHeight => 'Recheck from a height';

  @override
  String get advRecheckHeightHint =>
      'Lets Recheck balance start from a block height or a date instead of the first block. Faster, and the only way to skip early history. Restore always offers the choice.';

  @override
  String get advModeStandard => 'All connections';

  @override
  String get advModeTorOnly => 'Tor only';

  @override
  String get advModeTorOnlyLine =>
      'Every connection goes through Tor. Until Tor is ready, nothing connects.';

  @override
  String get advReset => 'Hide everything again';

  @override
  String get advBuiltInNode => 'Local node';

  @override
  String get advLogs => 'Logs';

  @override
  String get deskSetFrameAdvanced => 'Advanced';

  @override
  String get deskSetAdvShows => 'Shows more';

  @override
  String get deskSetAdvOutputs => 'Outputs';

  @override
  String get deskSetAdvOutputsHint =>
      'Shows the Outputs tab. It lists the coins the balance is made of and can split or consolidate them. A split or consolidation in progress keeps the tab visible.';

  @override
  String get deskSetAdvTechnical => 'Technical details';

  @override
  String get deskSetAdvTechnicalHint =>
      'Shows the Technical details fold on every transaction: kernel, slate ID, commitments and block height. Without it, a More link on a transaction shows them once. In Invoices, shows the Advanced folds.';

  @override
  String get deskSetAdvSendOptions => 'Send options';

  @override
  String get deskSetAdvSendOptionsHint =>
      'Adds a fold to Send for choosing, per payment, which outputs it spends (Smallest or All) and whether to split the change. Defaults are in Settings › Transactions.';

  @override
  String get deskSetAdvServerDetails => 'Server details';

  @override
  String get deskSetAdvServerDetailsHint =>
      'Shows hosts, latency, version and block height in the node and Epicbox lists and in the status bar.';

  @override
  String get deskSetAdvRecheck => 'Recheck from a height';

  @override
  String get deskSetAdvRecheckHint =>
      'Lets Recheck balance also cancel unconfirmed payments. Restore offers a start block to everyone, whatever this says.';

  @override
  String get deskSetAdvBuiltInNode => 'Local node';

  @override
  String get deskSetAdvBuiltInNodeHint =>
      'Lets this computer run its own node: This computer under Node, its sync panel, and Start node on Home. The chain needs several gigabytes of disk and must sync first. A running node keeps these rows.';

  @override
  String get deskSetAdvLogs => 'Logs';

  @override
  String get deskSetAdvLogsHint =>
      'Shows the Logs group under Files & logs: open the log folder, clear the logs. Report a problem attaches the log either way.';

  @override
  String get deskSetAdvNetwork => 'Network';

  @override
  String get deskSetAdvModeTorOnlyText =>
      'Every connection goes through Tor. Until Tor is ready, nothing connects.';

  @override
  String get deskSetAdvNotInBuild => 'Not in this build';

  @override
  String get deskSetAdvReset => 'Hide everything again';

  @override
  String deskSetAdvOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n switches on',
      one: '1 switch on',
    );
    return '$_temp0';
  }

  @override
  String get deskSetAcctAutoLockHint =>
      'Locks the wallet after this long without a key press or mouse movement. With Never, only Lock wallet locks it. All wallets.';

  @override
  String restoreScanningFrom(String month) {
    return 'Scanning from $month';
  }

  @override
  String get restoreScanningFromStart => 'Scanning from the start';

  @override
  String get restoreScanFromStart => 'Scan from the start';

  @override
  String restoreScanningFromBlock(String height) {
    return 'Scanning from block $height';
  }

  @override
  String get scanStartChange => 'Change the start';

  @override
  String get scanStartInfoTitle => 'Scan start';

  @override
  String get scanStartInfo =>
      'Only coins from this point on are found. An earlier start finds older coins and takes longer.';

  @override
  String get scanStartTip =>
      'A newer wallet scans faster from the month it was created.';

  @override
  String get slNodeField => 'Node address';

  @override
  String get slRelayField => 'Legacy Epicbox server';

  @override
  String get slRestoreHint =>
      'Pick the server your old address ends with to keep that address.';

  @override
  String backupServerLine(String server) {
    return 'Legacy Epicbox server: $server';
  }

  @override
  String get backupServerTitle => 'Settings from this file';

  @override
  String get slFieldHint => 'Paste or type to filter or add';

  @override
  String slSwitchTitle(String host) {
    return 'Switch to $host?';
  }

  @override
  String get slSwitchBody => 'Switching changes the Legacy Epicbox address.';

  @override
  String get slSwitch => 'Switch';

  @override
  String get slHelpAddable => 'Not in the list.';

  @override
  String slHelpMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches.',
      one: '$count match.',
      zero: 'No match.',
    );
    return '$_temp0';
  }

  @override
  String get slClear => 'Clear';

  @override
  String slAddRow(String host) {
    return 'Add $host';
  }

  @override
  String get slAddTestsNode => 'Tests the node first, then offers the switch.';

  @override
  String get slAddTestsRelay =>
      'Tests the server first, then offers the switch.';

  @override
  String slAdded(String host) {
    return 'Added $host.';
  }

  @override
  String get slRemove => 'Remove';

  @override
  String slRemoved(String host) {
    return 'Removed $host.';
  }

  @override
  String get slUndo => 'Undo';

  @override
  String get slInUseSwitchFirst => 'In use. Switch first.';

  @override
  String get slRelayWarning => 'Switching changes the Legacy Epicbox address.';

  @override
  String get slNotAnAddress => 'Not a server address. Use host or host:port.';

  @override
  String get slRelayNoAnswer => 'No answer from this server. Nothing added.';

  @override
  String deskSlRemoveHost(String host) {
    return 'Remove $host';
  }

  @override
  String get deskSlInUse => 'In use';

  @override
  String get deskSlNodeNoAnswer => 'No answer from this node. Nothing added.';

  @override
  String get deskSlTorWait => 'Tor is not connected yet. Nothing added.';

  @override
  String deskSlLatency(String ms) {
    return '$ms ms';
  }

  @override
  String get deskSlDefault => 'Default';

  @override
  String deskSlTesting(String host) {
    return 'Testing $host…';
  }

  @override
  String get deskSlSetupEpicboxOn => 'Legacy Epicbox address';

  @override
  String get deskSlHelpChoose =>
      'Pick one, or type to filter the list or add a server.';

  @override
  String get deskNetSendFileHint => 'File Transfer still works.';

  @override
  String get deskNetRecvWaitTorText =>
      'Receiving starts when Tor is connected. File Transfer still works.';

  @override
  String get deskTourAdvancedTitle => 'Advanced';

  @override
  String get deskTxMore => 'More';

  @override
  String get deskTxLess => 'Less';

  @override
  String get settingsSectionTransactions => 'Transactions';

  @override
  String get txMethodsHeader => 'Payment methods';

  @override
  String get txLinkTorNeedsTorNet =>
      'Needs Tor. Turn it on under Network & privacy.';

  @override
  String get txLastMethodNotice => 'Keep at least one payment method on.';

  @override
  String get txDefaultsHeader => 'Send defaults';

  @override
  String get outputsDefaultsMoved => 'Send defaults are in Settings › Payments';

  @override
  String get advNodeFailover => 'Switch node automatically';

  @override
  String get advNodeFailoverHint =>
      'When the node in use stops answering, the wallet uses the next working node in the list for this session.';

  @override
  String get advBalanceHeader => 'Balance';

  @override
  String get advConfirmations => 'Confirmations';

  @override
  String advConfirmationsHint(int byDefault, int min, int max) {
    return 'How many blocks a received payment waits before its outputs can be spent. $byDefault by default; any count from $min to $max.';
  }

  @override
  String get advConfirmationsDefault => 'Default';

  @override
  String advConfirmationsReset(int count) {
    return 'Reset to $count';
  }

  @override
  String get advConfirmationsFewer => 'Fewer confirmations';

  @override
  String get advConfirmationsMore => 'More confirmations';

  @override
  String advConfirmationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count confirmations',
      one: '$count confirmation',
    );
    return '$_temp0';
  }

  @override
  String get advConfirmationsLowNote =>
      'Fewer confirmations are faster but less safe.';

  @override
  String nodeFailoverInsteadOf(String host) {
    return 'Instead of $host';
  }

  @override
  String get deskSetAdvNodeFailover => 'Switch node automatically';

  @override
  String get deskSetAdvNodeFailoverHint =>
      'When the node in use stops answering or falls behind, the wallet uses the next working node in the list for this session.';

  @override
  String deskNodeFailoverInsteadOf(String host) {
    return 'Instead of $host';
  }

  @override
  String get netOfflineNoPeers =>
      'The node is not connected to other nodes. The payment waits until it reconnects.';

  @override
  String get netOfflineNodeHint =>
      'Uses the node to read the chain and post. For the most privacy, use a local node.';

  @override
  String get netOfflineNodeLine => 'Uses the node';

  @override
  String get netBlockEpicboxOff =>
      'Legacy Epicbox address is off in the payment settings.';

  @override
  String netBlockMethodOff(String method) {
    return '$method is off in the payment settings.';
  }

  @override
  String get txEpicboxOffTitle => 'Turn off Legacy Epicbox address?';

  @override
  String txEpicboxOffPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count payments to legacy Epicbox addresses are waiting for answers. They arrive when Legacy Epicbox address is on again.',
      one: 'A payment to a legacy Epicbox address is waiting for its answer. It arrives when Legacy Epicbox address is on again.',
    );
    return '$_temp0';
  }

  @override
  String get txEpicboxOffAction => 'Turn off';

  @override
  String sendContactOnlyEpicbox(String name) {
    return '$name has only an Epicbox address.';
  }

  @override
  String sendContactOnlyMethod(String name, String method) {
    return '$name has only a $method address.';
  }

  @override
  String get receiveEpicboxOffText =>
      'Payments wait on the Epicbox server until Legacy Epicbox address is on again.';

  @override
  String get deskNetOfflineNoPeers =>
      'The node is not connected to the network: the payment waits on it until it reconnects.';

  @override
  String get deskOutDefaultsMoved =>
      'The strategy and Split change for sends are set in Settings › Transactions.';

  @override
  String get deskOutDefaultsOpen => 'Open Transactions';

  @override
  String get deskSetFrameTransactions => 'Transactions';

  @override
  String get deskSetTxMethods => 'Methods';

  @override
  String get deskSetTxEpicboxHint =>
      'Reads and sends to legacy Epicbox addresses. Contacts, linked devices, epic1 links and pairing use mailboxes and keep working when this is off.';

  @override
  String deskSetTxDirectHint(String port) {
    return 'Wallet-to-wallet payments at a web address (http://host:$port), with no server between. Both wallets must be open; off while Tor is on. Adds Link · HTTP to Send and its address to Receive. All wallets.';
  }

  @override
  String get deskSetTxFileHint =>
      'Pay and get paid by handing over a payment file, with no network needed. Adds File Transfer to Send and the file steps to Receive. All wallets.';

  @override
  String get deskSetTxStart => 'Default method';

  @override
  String get deskSetTxStartHint =>
      'The method Send opens with; it can be changed for each payment. All wallets.';

  @override
  String get sendRequestCheck => 'Check the amount, then continue.';

  @override
  String get sendRequestDismiss => 'Dismiss';

  @override
  String get sendAmountFromCode => 'Requested by the code';

  @override
  String sendAmountCodeAsked(String amount) {
    return 'The code asked for $amount.';
  }

  @override
  String get sendCodeAmountInvalid =>
      'The amount in this code is not valid and was ignored.';

  @override
  String get sendCodeAmountTooLarge =>
      'The amount in this code is too large and was ignored.';

  @override
  String get sendCodeTooLong =>
      'Part of this code was too long and was ignored.';

  @override
  String get payeeNoteLabel => 'Message from the recipient';

  @override
  String get sendNoteRequiredHelper =>
      'The recipient needs this message. Keep it as it is.';

  @override
  String sendMinimumAmount(String amount) {
    return 'Minimum $amount';
  }

  @override
  String get sendBelowMinimumTitle => 'Below the minimum';

  @override
  String sendBelowMinimum(String amount) {
    return 'The minimum is $amount. The recipient may not credit less.';
  }

  @override
  String get sendCodeMinimumInvalid =>
      'The minimum in this code is not valid and was ignored.';

  @override
  String get sendNoteMissingTitle => 'Message missing';

  @override
  String get sendNoteMissingCode =>
      'This code asks for a message. Without it the recipient may not credit the payment.';

  @override
  String get serviceHintExchangeCheckNote =>
      'Looks like an exchange address. Check the message. Exchanges may call it the on-chain note.';

  @override
  String get sendNoteFromCodeHelper =>
      'From the code. The recipient sees it too.';

  @override
  String get sendOriginQr => 'From a QR code';

  @override
  String get sendOriginLink => 'From a link';

  @override
  String get sendOriginPasted => 'Pasted';

  @override
  String get sendDirectHost => 'Host';

  @override
  String get scanNotEpicTitle => 'Not an Epic code';

  @override
  String get scanNotEpicBody => 'This is not an Epic address or payment code.';

  @override
  String get scanBadAddress => 'The address in this code is not valid.';

  @override
  String get scanWrongNetworkTitle => 'Other network';

  @override
  String get scanWrongNetworkBody =>
      'This address is for a different Epic network. This wallet cannot pay it.';

  @override
  String get scanSlateTextBody =>
      'This is the text of a payment file, not an address.';

  @override
  String get commonOpen => 'Open';

  @override
  String get scanPairingTitle => 'Pairing link';

  @override
  String get scanPairingUnavailable =>
      'Pairing is not available in this version.';

  @override
  String get scanCodeTextLabel => 'Scanned text';

  @override
  String get scanCopied => 'Copied';

  @override
  String get linkWaitingPairingNotice => 'Pairing link received';

  @override
  String get linkWaitingNotice => 'Payment link received';

  @override
  String get linkFinishCurrentFirst => 'Finish the current payment first.';

  @override
  String get deskSendToQrPayment =>
      'That is one part of an animated QR code. Scan the code with the camera, or paste the whole payment text.';

  @override
  String get deskSetTxLastMethod => 'Keep at least one payment method on.';

  @override
  String get deskSetupSaveFailedTitle => 'Settings not saved';

  @override
  String deskSetupSaveFailedText(String reason) {
    return '$reason. Save again, or skip to keep the settings saved so far.';
  }

  @override
  String get deskSetupResumeLead =>
      'Setup was not finished last time. The wallet reads the chain and sends through an Epic node.';

  @override
  String deskErrProofContactsMerged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts merged with existing ones',
      one: '1 contact merged with an existing one',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofContactsKnown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts already saved',
      one: '1 contact already saved',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofContactsSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts skipped: no valid address',
      one: '1 contact skipped: no valid address',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofContactAddressesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count addresses not added: they conflict with saved contacts',
      one: '1 address not added: it conflicts with a saved contact',
    );
    return '$_temp0';
  }

  @override
  String get deskErrProofContactsUnreadable =>
      'Some old contacts could not be read: the old address book is damaged';

  @override
  String get deskErrProofContactsFailed =>
      'Not all contacts were saved: the address book could not be written';

  @override
  String get deskTxStatusSenderPosted => 'Sender says posted';

  @override
  String get deskTxNowSenderPosted =>
      'The sender says it posted this payment. It completes when the network confirms it.';

  @override
  String get deskImpWrongTypePasted =>
      'The pasted text is not a payment text. Paste the whole text from the sender, or choose the file.';

  @override
  String get pairTitle => 'Pair';

  @override
  String pairWithName(String name) {
    return 'Pair with $name';
  }

  @override
  String get pairOfflineHint =>
      'Offline. The invite and the answer travel by hand.';

  @override
  String get pairNotPaired => 'Not paired';

  @override
  String get pairNotPairedHint =>
      'Pair to seal payment files and allow invoices.';

  @override
  String get pairShowMyCode => 'Show invite';

  @override
  String get pairExpiresIn => 'Invite expires in';

  @override
  String get contactsPairHint =>
      'Pair with another wallet to seal payment files and invoices between the two.';

  @override
  String pairInviteMessage(String link) {
    return 'Pair with me in BT Wallet: $link';
  }

  @override
  String pairReplyMessage(String link) {
    return 'My answer to your BT Wallet pairing: $link';
  }

  @override
  String pairFinishLinkMessage(String link) {
    return 'Finish the BT Wallet pairing: $link';
  }

  @override
  String get pairAwaitReplyTitle => 'Waiting for the answer';

  @override
  String pairAlreadyPaired(String name) {
    return 'Already paired with $name.';
  }

  @override
  String pairIncomingTitle(String name) {
    return 'Pair request from $name';
  }

  @override
  String get pairIncomingServer => 'Server';

  @override
  String get pairIncomingSource => 'Source';

  @override
  String get pairIncomingSourceScanned => 'Scanned QR';

  @override
  String get pairIncomingSourcePasted => 'Pasted invite';

  @override
  String get pairIncomingSourceOpened => 'Opened from another app';

  @override
  String pairCallsThemselves(String name) {
    return 'Calls themselves “$name”';
  }

  @override
  String pairIncomingBody(String name) {
    return 'Once paired, payment files and invoices between this wallet and $name are sealed. Verify together next.';
  }

  @override
  String get pairNotNow => 'Not now';

  @override
  String get pairWaitingBody =>
      'The answer comes when that wallet is open. This screen can be closed; the check words show when the answer is in.';

  @override
  String get pairRelayUnreachableTitle => 'Cannot reach the server';

  @override
  String get pairRelayUnreachableBody => 'Send the answer by hand?';

  @override
  String get pairByHandYourAnswer => 'Answer';

  @override
  String get pairExpiredTitle => 'This invite has expired';

  @override
  String pairExpiredBody(String name) {
    return 'Ask for a new one.';
  }

  @override
  String get pairUsedTitle => 'This invite was already used';

  @override
  String get pairUsedBody => 'Ask for a new one.';

  @override
  String pairCancelledTitle(String name) {
    return '$name cancelled this pairing';
  }

  @override
  String get pairCancelledBody => 'Nothing was stored.';

  @override
  String pairNoAnswerTitle(String name) {
    return 'No answer from $name';
  }

  @override
  String get pairNoAnswerBody =>
      'The invite may have been cancelled. Ask for a new one, or pair in person.';

  @override
  String get pairNotCompletedTitle => 'Not completed';

  @override
  String pairNotCompletedBody(String name) {
    return '$name’s wallet did not finish the pairing in time. Nothing was kept. Try again.';
  }

  @override
  String get msgChecking => 'Checking messages';

  @override
  String get msgCheckFailedPayments =>
      'Cannot reach Epicbox · payments may wait';

  @override
  String get msgCheckFailedContacts =>
      'Cannot reach contacts’ mailboxes · messages may wait';

  @override
  String get msgCheckFailedWhatPayments => 'Payments address on Epicbox';

  @override
  String get msgCheckFailedWhatContacts => 'Contacts’ mailboxes';

  @override
  String get msgCheckGroupFailed => 'Not reached';

  @override
  String get msgCheckedJustNow => 'Checked just now';

  @override
  String msgCheckedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Checked $count min ago',
      one: 'Checked $count min ago',
    );
    return '$_temp0';
  }

  @override
  String msgCheckedHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Checked $count h ago',
      one: 'Checked $count h ago',
    );
    return '$_temp0';
  }

  @override
  String msgCheckedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Checked $count d ago',
      one: 'Checked $count d ago',
    );
    return '$_temp0';
  }

  @override
  String msgCheckSumWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting',
      one: '$count waiting',
    );
    return '$_temp0';
  }

  @override
  String msgCheckSumProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to look at',
      one: '$count to look at',
    );
    return '$_temp0';
  }

  @override
  String get msgCheckShowDetails => 'Show details';

  @override
  String get msgCheckHideDetails => 'Hide details';

  @override
  String get msgCheckGroupWaiting => 'Waiting';

  @override
  String get msgCheckGroupProblems => 'Needs a look';

  @override
  String msgCheckItemHeld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages left for the next check',
      one: '$count message left for the next check',
    );
    return '$_temp0';
  }

  @override
  String msgCheckItemUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages could not be read',
      one: '$count message could not be read',
    );
    return '$_temp0';
  }

  @override
  String get msgCheckWhyUnreadableOpen =>
      'Kept on this device. Open it to try again or remove it.';

  @override
  String get msgCheckOpenKept => 'Show the messages not read';

  @override
  String get msgKeptTitle => 'Messages not read';

  @override
  String msgKeptIntro(int days) {
    return 'A paired contact sent these, but this wallet could not read them. They stay on this device for $days days, then are removed.';
  }

  @override
  String get msgKeptEmpty => 'No messages are waiting here now.';

  @override
  String get msgKeptLoadFailed =>
      'Could not load the messages. Close this and try again.';

  @override
  String msgKeptArrived(String when) {
    return 'Arrived $when';
  }

  @override
  String msgKeptFrom(String name) {
    return 'From $name';
  }

  @override
  String get msgKeptFromUnknown => 'From a paired contact';

  @override
  String get msgKeptKindPayment => 'Payment';

  @override
  String get msgKeptKindSlate => 'Payment or invoice';

  @override
  String get msgKeptKindNotice => 'Contact message';

  @override
  String get msgKeptKindUnknown => 'Message';

  @override
  String get msgKeptWhyHold =>
      'This wallet tried several times and could not finish it.';

  @override
  String get msgKeptWhySlate =>
      'This app version cannot read it. The sender may use a newer or older version, or it was damaged on the way.';

  @override
  String get msgKeptWhyNotice =>
      'This app version does not know this kind of message. An update may read it.';

  @override
  String get msgKeptWhyCap =>
      'Too many incoming payments are still unfinished. Try again when some have finished.';

  @override
  String get msgKeptWhyRefused =>
      'This wallet refused the payment, for example because it had expired or was already received.';

  @override
  String get msgKeptWhyOther => 'No reason was recorded.';

  @override
  String get msgKeptAdvanced => 'For advanced users';

  @override
  String get msgKeptReasonCode => 'Reason code';

  @override
  String get msgKeptTries => 'Tries';

  @override
  String get msgKeptSize => 'Size';

  @override
  String msgKeptSizeBytes(int count) {
    return '$count bytes';
  }

  @override
  String get msgKeptMessageId => 'Message ID';

  @override
  String get msgKeptContactId => 'Contact ID';

  @override
  String get msgKeptAddress => 'Address';

  @override
  String get msgKeptRetry => 'Try again';

  @override
  String get msgKeptRemove => 'Remove from this device';

  @override
  String get msgKeptCopy => 'Copy details';

  @override
  String get msgKeptRetried => 'Read. It is no longer kept.';

  @override
  String get msgKeptStillKept => 'Still not read. It stays here.';

  @override
  String get msgKeptActionFailed =>
      'That did not work. Nothing changed; try again.';

  @override
  String get msgKeptRemoveTitle => 'Remove this message?';

  @override
  String get msgKeptRemoveBody =>
      'It is deleted from this device and cannot be read later. The sender is not told.';

  @override
  String get msgKeptRemoveConfirm => 'Remove';

  @override
  String noticeSealedUnopenable(String name) {
    return 'A message from $name could not be opened.';
  }

  @override
  String noticeUnpaired(String name) {
    return '$name removed the pairing.';
  }

  @override
  String trustRemovedBy(String name) {
    return 'Removed by $name';
  }

  @override
  String get trustRemovedShort => 'Removed';

  @override
  String get pairChangedTitle => 'This invite was changed on the way';

  @override
  String pairChangedBody(String name) {
    return 'Nothing was stored. Pair again, in person or with a fresh invite from $name.';
  }

  @override
  String get pairNewerTitle => 'Update BT Wallet to open this';

  @override
  String get pairNewerInviteBody => 'This invite was made by a newer wallet.';

  @override
  String get pairNewerFileBody => 'The file was sealed by a newer wallet.';

  @override
  String get pairCheckForUpdates => 'Check for updates';

  @override
  String pairSecondReplyTitle(String name) {
    return 'Another wallet also answered this invite';
  }

  @override
  String get sasTitle => 'Check the words';

  @override
  String sasLead(String name) {
    return '$name’s wallet shows the same four. Compare them.';
  }

  @override
  String sasLeadExchange(String name) {
    return 'The $name page shows the same four. Compare them, then confirm on both sides.';
  }

  @override
  String get sasMatch => 'They match';

  @override
  String get sasNoMatch => 'They do not match';

  @override
  String get sasSkip => 'Skip for now';

  @override
  String get sasLater => 'Later';

  @override
  String sasMatchedTitle(String name) {
    return '$name is verified';
  }

  @override
  String sasMatchedBody(String name) {
    return 'Payment files with $name are sealed from now on.';
  }

  @override
  String get sasNoMatchTitle => 'The words do not match';

  @override
  String get sasNoMatchBody =>
      'The pairing ends on both sides and nothing sent through it is finished. Pair again with a fresh invite.';

  @override
  String sasSkippedTitle(String name) {
    return 'Paired with $name';
  }

  @override
  String sasSkippedBody(String name) {
    return 'Payment files with $name are sealed. Check the words from $name’s contact page when you can; invoices wait until then.';
  }

  @override
  String get sasCheckNow => 'Check now';

  @override
  String sasAllowInvoicesHint(String name) {
    return '$name’s wallet can send invoices. Nothing is paid without the PIN.';
  }

  @override
  String get trustVerified => 'Verified';

  @override
  String get trustPaired => 'Paired, not verified';

  @override
  String get trustPairedShort => 'Paired';

  @override
  String get trustKeysChanged => 'Keys changed';

  @override
  String get trustSealed => 'Sealed';

  @override
  String trustSealedFor(String name) {
    return 'Sealed for $name';
  }

  @override
  String get trustAllowsInvoices => 'Allows invoices';

  @override
  String get contactTitle => 'Contact';

  @override
  String get contactAddresses => 'Addresses';

  @override
  String get contactPairing => 'Pairing';

  @override
  String contactWordsChecked(String date) {
    return 'Verified $date';
  }

  @override
  String get contactSealPayments => 'Seal payment files';

  @override
  String contactSealTip(String name) {
    return 'Payment files to $name are sealed so only $name’s wallet can read them. Turn this off only if $name’s wallet cannot open sealed files.';
  }

  @override
  String get contactAllowInvoices => 'Allow invoices';

  @override
  String contactAllowInfoDesktop(String name) {
    return '$name’s wallet can send invoices to this wallet. Each one waits under Invoices for approval with the wallet password. Nothing is paid on its own.';
  }

  @override
  String contactAllowInfo(String name) {
    return '$name’s wallet can send invoices to this wallet. Each one waits under Invoices for approval with the PIN. Nothing is paid automatically.';
  }

  @override
  String get contactAllowInfoMore =>
      'Only a Verified contact can be allowed: verifying rules out a swapped invite.';

  @override
  String get contactCheckWordsFirst => 'Verify first';

  @override
  String get contactPausedUntilChecked => 'Paused until verified';

  @override
  String contactDeliveredVia(String relay) {
    return 'Delivered via $relay';
  }

  @override
  String get contactDomain => 'Domain';

  @override
  String get contactDomainVerified => 'verified';

  @override
  String get contactDomainNotVerified => 'not verified yet';

  @override
  String get contactDomainRefused => 'refused';

  @override
  String relayMoveTitle(String name) {
    return '$name moved to a new mailbox';
  }

  @override
  String relayMoveBody(String name, String relay) {
    return '$name asks for payments to go through $relay from now on. Refusing changes nothing, and $name is not told.';
  }

  @override
  String get relayMoveAccept => 'Accept';

  @override
  String get relayMoveRefuse => 'Refuse';

  @override
  String contactMoveAsked(String relay) {
    return 'Asks to move to $relay';
  }

  @override
  String contactMoveRefused(String relay) {
    return 'Move to $relay refused.';
  }

  @override
  String contactMoveNotPublic(String relay) {
    return 'Asked to move to $relay. Not followed: not a public server address.';
  }

  @override
  String contactMovedOn(String date) {
    return 'Moved here on $date';
  }

  @override
  String contactRelayDownTitle(String name) {
    return '$name’s mailbox is not answering';
  }

  @override
  String get contactRelayDownBody =>
      'Retrying. Invoices and payments wait until it answers.';

  @override
  String get contactRemovePairing => 'Remove pairing';

  @override
  String contactRemovePairingTitle(String name) {
    return 'Remove the pairing with $name?';
  }

  @override
  String contactRemovePairingBody(String name) {
    return 'Sealed payments and invoices from $name stop. $name’s addresses stay in Contacts.';
  }

  @override
  String get contactKeep => 'Keep';

  @override
  String get contactRemove => 'Remove';

  @override
  String contactKeysChangedTitle(String name) {
    return '$name’s keys changed';
  }

  @override
  String get contactKeysChangedBody =>
      'This can mean a different wallet, or someone else using this contact’s name. Verify the contact again.';

  @override
  String get contactKeysChangedStatus => 'Sealing and invoices paused';

  @override
  String get contactKeysChangedPaused => 'Sealing and invoices paused';

  @override
  String get contactKeepOldKeys => 'Keep the old keys';

  @override
  String get contactUseNewKeys => 'Use the new keys';

  @override
  String contactKeysBack(String name) {
    return '$name’s keys are back.';
  }

  @override
  String get contactKeysBackBody => 'Nothing changed for you.';

  @override
  String contactSealDegradedTitle(String name) {
    return 'The last payment file to $name went plain';
  }

  @override
  String contactSealDegradedBody(String name) {
    return 'The next one asks Seal or plain. Sealing turns itself back on when $name’s wallet answers sealed.';
  }

  @override
  String get addrField => 'Address';

  @override
  String get addrAddAnother => 'Add another address';

  @override
  String addrOneFree(String type) {
    return 'One more type is free: $type.';
  }

  @override
  String addrDuplicateType(String name, String type) {
    return '$name already has this kind of address ($type).';
  }

  @override
  String get addrKeepOld => 'Keep the old one';

  @override
  String get addrReplace => 'Replace it';

  @override
  String get addrPasteAnother => 'Paste another address, or leave empty';

  @override
  String get pendingTitle => 'Pending invites';

  @override
  String get invSetTitle => 'Invoices';

  @override
  String get invSetLead =>
      'Allowed paired contacts can send invoices to this wallet. Each one waits under Invoices for the PIN.';

  @override
  String get invSetPaired => 'Paired contacts';

  @override
  String get invSetAllowed => 'Allowed';

  @override
  String get invSetOff => 'Off';

  @override
  String get invSetPairShop => 'Pair with a shop or exchange';

  @override
  String get invSetEmpty =>
      'No paired contacts yet. Pair with a shop, an exchange or a person, verify, then allow invoices here.';

  @override
  String invSetSwitchedOff(String name) {
    return 'Invoices from $name are off.';
  }

  @override
  String invSetDeclinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open invoices were declined.',
      one: '1 open invoice was declined.',
    );
    return '$_temp0';
  }

  @override
  String get invSetTimeToPay => 'Time to pay';

  @override
  String invSetTimeToPayHint(int hours) {
    return '$hours hours · how long an invoice stays payable';
  }

  @override
  String get invoicesEmptyAction => 'Paired contacts';

  @override
  String get reqTitle => 'Review invoice';

  @override
  String reqRequests(String name) {
    return '$name requests';
  }

  @override
  String reqSealedSigned(String name) {
    return 'Sealed to this wallet and signed by $name';
  }

  @override
  String get reqReference => 'Reference';

  @override
  String reqPaidWaiting(String name) {
    return 'Paid. Waiting for $name to post';
  }

  @override
  String get reqPaidWaitingBodyPerson =>
      'This wallet’s part is done. The recipient’s wallet finishes and posts it; this closes on its own.';

  @override
  String get reqPaidWaitingBody =>
      'This wallet’s part is done. The recipient finishes and posts it; this closes on its own.';

  @override
  String get reqTlPaid => 'Paid';

  @override
  String get reqTlDelivered => 'Delivered over Epicbox';

  @override
  String reqTlPosted(String name) {
    return 'Posted by $name';
  }

  @override
  String get reqTlConfirming => 'Confirming';

  @override
  String reqTlConfirmingHint(int n, int total) {
    return '$n of $total confirmations';
  }

  @override
  String get reqTlConfirmed => 'Confirmed';

  @override
  String reqNotPostedTitle(String name) {
    return '$name has not posted yet';
  }

  @override
  String get reqNotPostedBody =>
      'Send again delivers the same payment once more. It cannot be paid twice.';

  @override
  String get reqSendAgain => 'Send again';

  @override
  String reqUnreachableTitle(String name) {
    return 'Could not reach $name yet';
  }

  @override
  String get reqUnreachableBody =>
      'The coins unlock if it is not posted. Delivery keeps retrying.';

  @override
  String get reqRelayRetrying => 'Server not answering · retrying';

  @override
  String reqWithdrewTitle(String name) {
    return '$name withdrew the invoice';
  }

  @override
  String get reqWithdrewBody => 'The coins are unlocked. Nothing was paid.';

  @override
  String reqTwoSame(String name, int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$name sent $count invoices for $amount EPIC within 10 minutes. Pay all of them?',
      one: '$name sent 1 invoice for $amount EPIC within 10 minutes. Pay it?',
    );
    return '$_temp0';
  }

  @override
  String get reqNewTitle => 'New invoice';

  @override
  String get reqNewLead =>
      'Ask a paired contact to pay you, or create an invoice for anyone.';

  @override
  String get reqNewLeadContacts => 'Ask a paired contact to pay you.';

  @override
  String get reqNewTo => 'To';

  @override
  String get reqNewToHintContacts =>
      'Paired contacts whose wallet pays invoices.';

  @override
  String get reqNoPayersContacts =>
      'No paired contact pays invoices yet. Pair with a contact and verify first.';

  @override
  String get reqNewToHint =>
      'Paired contacts whose wallet pays invoices. Anyone else: a file or a QR code.';

  @override
  String get reqNewSend => 'Send invoice';

  @override
  String get sendRoutePaired => 'Paired address';

  @override
  String get sendRoutePublic => 'Public address';

  @override
  String get sendRoutePairedInline => 'paired address';

  @override
  String sendRoutePairedLine(String relay) {
    return 'Made at pairing. Delivered via $relay.';
  }

  @override
  String sendRoutePairedMovedLine(String relay, String date) {
    return 'Made at pairing. Delivered via $relay, moved here on $date.';
  }

  @override
  String sendRoutePublicLine(String name) {
    return '$name’s public Epicbox address.';
  }

  @override
  String sendRouteReasonNotHeard(String name, String date) {
    return 'Picked because $name’s wallet has not been heard from since $date.';
  }

  @override
  String sendRouteReasonUnanswered(String name, String route, String date) {
    return 'Picked because $name’s wallet has not answered through the $route since $date.';
  }

  @override
  String sendRouteReasonNotAnswering(String name, String route) {
    return 'Picked because $name’s wallet is not answering through the $route.';
  }

  @override
  String sendRouteReasonRelayDown(String relay, String route) {
    return 'Picked because $relay, the Epicbox server of the $route, is not answering.';
  }

  @override
  String sendRouteServerDown(String relay) {
    return '$relay is not answering. Both addresses use this Epicbox server.';
  }

  @override
  String get sendPublicFallback => 'Send to the public Epicbox address';

  @override
  String sendSealedTitle(String name) {
    return 'Sealed for $name';
  }

  @override
  String sendSealedBody(String name) {
    return 'Only $name’s wallet can open this file. Send it any way, then open the response file that comes back.';
  }

  @override
  String get sendSealOrPlainTitle => 'Seal this file?';

  @override
  String sendSealOrPlainBody(String name) {
    return 'The last file to $name went plain. Sealed is the default again.';
  }

  @override
  String get sendSealedOption => 'Sealed';

  @override
  String sendSealedOptionHint(String name) {
    return 'Only $name’s wallet can read it';
  }

  @override
  String get sendPlainOption => 'Plain';

  @override
  String get sendPlainOptionHint => 'Anyone with the file can read it';

  @override
  String sendNotHeardTitle(String name) {
    return 'Not heard from $name’s wallet in 90 days';
  }

  @override
  String sendNotHeardBody(String name) {
    return '$name will need BT Wallet to open this file.';
  }

  @override
  String get sendPlainShort => 'Send plain';

  @override
  String get openSealedOtherTitle =>
      'This was sealed for another wallet or install';

  @override
  String get openSealedOtherBody =>
      'It cannot be opened here. Ask the sender to send it again.';

  @override
  String get openArrivedUnsealed => 'This arrived unsealed.';

  @override
  String openArrivedUnsealedBody(String name) {
    return '$name chose plain for this file.';
  }

  @override
  String noticePairingReplied(String name) {
    return '$name answered. Verify together.';
  }

  @override
  String noticePairingConfirmed(String name) {
    return 'Paired with $name. Verify together.';
  }

  @override
  String noticeRequest(String name, String amount) {
    return '$name requests $amount EPIC.';
  }

  @override
  String noticeKeysChanged(String name) {
    return '$name’s keys changed. Verify again.';
  }

  @override
  String noticeRelayDown(String name) {
    return 'Cannot reach $name’s Epicbox server.';
  }

  @override
  String noticeWithdrew(String name) {
    return '$name withdrew the invoice. Coins unlocked.';
  }

  @override
  String get restoreUseContactsTitle => 'Use these contacts on this device?';

  @override
  String restoreUseContactsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pairings in this file were used on another device. The other device should stop using them.',
      one: '1 pairing in this file was used on another device. The other device should stop using it.',
    );
    return '$_temp0';
  }

  @override
  String get restoreUseHere => 'Use here';

  @override
  String get pairInvalidLink => 'Not a pairing invite.';

  @override
  String get pairInvalidBody =>
      'Check that the whole invite was copied, or ask for a new one.';

  @override
  String get pairWrongNetworkBody => 'This invite is for another network.';

  @override
  String get pairOwnCode => 'This wallet’s own invite';

  @override
  String get pairOwnCodeBody => 'Scan the QR on the other device.';

  @override
  String get pairSeenAsTooLong => 'Use a shorter name.';

  @override
  String get pairSeenAsEdit => 'Change the name contacts see';

  @override
  String get pairCodeLabel => 'Invite QR code';

  @override
  String pairWordSlot(int n) {
    return 'Word $n, not entered';
  }

  @override
  String get pairPaste => 'Paste';

  @override
  String get pairWaitingTitleShort => 'Pairing';

  @override
  String get pairClosed => 'Close';

  @override
  String get sasWordsLabel => 'The four words';

  @override
  String sasDialogTitle(String name) {
    return 'Check the words with $name';
  }

  @override
  String get contactMore => 'More';

  @override
  String get contactEdit => 'Edit';

  @override
  String get contactDelete => 'Delete contact';

  @override
  String contactCopyAddress(String type) {
    return 'Copy $type address';
  }

  @override
  String contactDeletePaired(String name) {
    return 'Deleting $name also removes the pairing. Sealed payments and invoices from $name stop.';
  }

  @override
  String get contactNoAddresses => 'No addresses saved.';

  @override
  String addrRemove(String type) {
    return 'Remove $type address';
  }

  @override
  String get sendVia => 'Send via';

  @override
  String get invSetLeadDesktop =>
      'A paired contact you allow can send this wallet invoices. Each one waits under Invoices for the wallet password.';

  @override
  String get invSetRowAllowed => 'Verified · allowed';

  @override
  String get invSetRowOff => 'Verified · off';

  @override
  String get invSetRowCheckFirst => 'Paired, not verified · verify first';

  @override
  String invSetAllowFor(String name) {
    return 'Allow invoices from $name';
  }

  @override
  String get reqNoPayers =>
      'No paired contact pays invoices yet. Pair and verify a contact, or create an invoice for anyone.';

  @override
  String get reqPickContact => 'Choose a contact';

  @override
  String reqSent(String name) {
    return 'Invoice sent to $name';
  }

  @override
  String get reqFileTitle => 'Invoice';

  @override
  String noticeTooMany(String name) {
    return '$name sent too many invoices.';
  }

  @override
  String get noticeOpen => 'Open';

  @override
  String get noticeCheckWords => 'Verify';

  @override
  String get noticeView => 'View';

  @override
  String noticeDigestInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invoices',
      one: '1 invoice',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestPaid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invoices paid',
      one: '1 invoice paid',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestWithdrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invoices withdrawn',
      one: '1 invoice withdrawn',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestExpired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invoices expired',
      one: '1 invoice expired',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new updates',
      one: '$count new update',
    );
    return '$_temp0';
  }

  @override
  String pairSaveContactTitle(String name) {
    return 'Save $name as a contact?';
  }

  @override
  String get pairSaveNewContact => 'Save as a new contact';

  @override
  String pairOtherAddressTitle(String name) {
    return 'Not added to $name';
  }

  @override
  String pairOtherAddressBody(String name) {
    return '$name has an Epicbox address this pairing cannot confirm.';
  }

  @override
  String get pairOtherAddress =>
      'This contact has an Epicbox address this pairing cannot confirm.';

  @override
  String pairAddToNamed(String name) {
    return 'Add to $name';
  }

  @override
  String get pairAddToAContact => 'Add to a contact';

  @override
  String pairSavedAs(String name) {
    return 'Saved as $name.';
  }

  @override
  String pairDurDays(int days, int hours) {
    return '$days d $hours h';
  }

  @override
  String pairDurHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String pairDurMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get pairDurUnderMinute => 'under a minute';

  @override
  String get pairBack => 'Back';

  @override
  String get pairNotInContacts => 'Not in contacts';

  @override
  String get helpPairingSection => 'Pairing';

  @override
  String get helpPairingLede =>
      'Pair once; payments, payment files and invoices with that contact are sealed.';

  @override
  String get helpPairWhatTitle => 'What pairing is';

  @override
  String get helpPairWhatShort =>
      'Pair once with someone; after that, payments, payment files and invoices between the two wallets are sealed.';

  @override
  String get helpPairWhatP1 =>
      'Pairing links two wallets once: with a request to a contact you have paid over Epicbox, or with an invite, scanned as a QR code or opened as a link. Each wallet keeps a key made for that one contact; nothing is shared with anyone else.';

  @override
  String get helpPairWhatP2 =>
      'After pairing, payments, payment files and invoices between the two wallets are **sealed**: only the other wallet can read them, and the contact’s identity is checked. Payments to a paired contact are sealed by default; see “Payments after pairing”.';

  @override
  String get helpPairWhatStep1 => 'Open [[Contacts]] and choose **Pair**.';

  @override
  String get helpPairWhatStep2 =>
      'Pair with a contact, or show an invite for the other wallet to scan.';

  @override
  String get helpPairWhatStep3 =>
      'Compare the check words with the contact (not needed after a request), then **They match**.';

  @override
  String get helpPairWhatP3 =>
      'Pairing needs BT Wallet on both sides. A contact that is not paired still gets ordinary payment files and payments to its public Epicbox address.';

  @override
  String get helpPairInvTitle => 'Invoices from paired contacts';

  @override
  String get helpPairInvShortDesktop =>
      'Only a Verified contact you allow can ask you to pay. Each invoice waits for the wallet password.';

  @override
  String get helpPairInvShort =>
      'Only an allowed Verified contact can send invoices. Each invoice waits for approval.';

  @override
  String get helpPairInvP1 =>
      'A paired shop, exchange or person can send invoices once allowed: **Allow invoices** on the contact page, or under [[Settings › Invoices]]. The switch works only for a Verified contact.';

  @override
  String get helpPairInvP2Desktop =>
      'An invoice shows under [[Invoices › Pay]] with the contact’s name, the amount and a reference. Nothing is paid until approved with the wallet password. An invoice never adds coins to this wallet.';

  @override
  String get helpPairInvP2 =>
      'An invoice shows under [[Invoices › Pay]] with the contact’s name, the amount and a reference. Nothing is paid until approved with the PIN. An invoice never adds coins to this wallet.';

  @override
  String get helpPairInvP3 =>
      'Turning the switch off is immediate: new invoices from that contact are dropped and open ones are declined.';

  @override
  String get helpPairRestoreTitle => 'What a restore does';

  @override
  String get helpPairRestoreShort =>
      'Restoring from the recovery phrase brings every pairing back with the wallet data file; without it, re-pairing finds the same keys.';

  @override
  String get helpPairRestoreP1 =>
      'With the wallet data file, a restore brings every pairing back unchanged: same keys, same Verified marks, same settings. Contacts notice nothing.';

  @override
  String get helpPairRestoreP2 =>
      'Without the file, the pairings are gone from this wallet, but the keys are not: they come from the recovery phrase. Pair again with a contact who kept the pairing, and the contact’s wallet finds the same keys, shows that they are back and keeps the Verified mark. On this wallet, Seal payment files and Allow invoices start at their defaults.';

  @override
  String get helpPairRestoreP3 =>
      'A contact sees **Keys changed** only when the phrase is a different one. That can mean a new wallet, or someone else using the name. Verify again before trusting it.';

  @override
  String get helpPairRestoreP4 =>
      'Use a pairing on one device at a time. Wallet data imported on a second device asks before using the contacts there.';

  @override
  String get deskConPickForPairing =>
      'The pairing is added to the contact you choose.';

  @override
  String txDetailsCancelHold(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other:
          'Cancel becomes possible in $minutes minutes if the sender has not posted it.',
      one: 'Cancel becomes possible in 1 minute if the sender has not posted it.',
    );
    return '$_temp0';
  }

  @override
  String get txDetailsCancelRefusedOnNetwork =>
      'Not cancelled: the network already has this payment. It completes once confirmed.';

  @override
  String get contactStar => 'Star';

  @override
  String get contactUnstar => 'Unstar';

  @override
  String get contactStarred => 'Starred';

  @override
  String get contactsImport => 'Import contacts';

  @override
  String get contactsExport => 'Export contacts';

  @override
  String contactsExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts exported',
      one: '1 contact exported',
    );
    return '$_temp0';
  }

  @override
  String get contactsExportHolds =>
      'The file holds names, notes and addresses. No keys or pairings.';

  @override
  String get contactsImportTitle => 'Import contacts?';

  @override
  String contactsImportNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new contacts',
      one: '1 new contact',
    );
    return '$_temp0';
  }

  @override
  String contactsImportMerged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts updated',
      one: '1 contact updated',
    );
    return '$_temp0';
  }

  @override
  String contactsImportSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count already saved',
      one: '1 already saved',
    );
    return '$_temp0';
  }

  @override
  String contactsImportLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left out: no address this wallet can send to',
      one: '1 left out: no address this wallet can send to',
    );
    return '$_temp0';
  }

  @override
  String contactsImportOtherNet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left out: addresses for another network',
      one: '1 left out: address for another network',
    );
    return '$_temp0';
  }

  @override
  String get contactsImportKeeps => 'Existing details are kept.';

  @override
  String get contactsImportDo => 'Import';

  @override
  String get contactsImportNothing => 'Nothing to import.';

  @override
  String contactsImported(int added, int same) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added contacts added',
      one: '1 contact added',
    );
    String _temp1 = intl.Intl.pluralLogic(
      same,
      locale: localeName,
      other: '$same already saved',
      one: '1 already saved',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String contactsImportedAdded(int added) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added contacts added',
      one: '1 contact added',
    );
    return '$_temp0';
  }

  @override
  String get contactsImportNotFile => 'That file is not a contacts file.';

  @override
  String get contactsImportDamaged =>
      'The file could not be read. It may be damaged.';

  @override
  String get contactsImportNewer =>
      'This file was made by a newer BT Wallet. Update to import it.';

  @override
  String get contactsImportEmpty => 'The file holds no contacts.';

  @override
  String get contactsImportAllOtherNet =>
      'These contacts are for another network. None can be used here.';

  @override
  String get expPairing => 'Pairing';

  @override
  String get contactNoAddressPaired => 'No public address';

  @override
  String get contactSendKeysChanged => 'Verify the contact before sending.';

  @override
  String contactSendNoSealed(String name) {
    return '$name’s wallet cannot open sealed messages. Ask for an address.';
  }

  @override
  String sendRecipientPairing(String name, String route) {
    return '$name’s $route';
  }

  @override
  String get sendClearRecipient => 'Clear recipient';

  @override
  String txStatusWaitingFor(String name) {
    return 'Waiting for $name';
  }

  @override
  String txStepSentMailbox(String name) {
    return 'Sent through $name’s mailbox';
  }

  @override
  String txStepAnswerFrom(String name) {
    return 'Answer from $name';
  }

  @override
  String txStepCollecting(String name) {
    return 'Checking $name’s mailbox';
  }

  @override
  String deskTxStatusWaitingFor(String name) {
    return 'Waiting for $name to sign';
  }

  @override
  String get reqToFile => 'Anyone, with a file or a QR code';

  @override
  String get reqSaveFile => 'Save as file';

  @override
  String get reqCreate => 'Create invoice';

  @override
  String get reqCreatedTitle => 'Invoice created';

  @override
  String get reqCreatedLead =>
      'Give it to the payer as a file or a QR code. Nothing is paid until the payer’s wallet answers.';

  @override
  String get reqHandFile => 'File';

  @override
  String get reqHandFileText =>
      'Send the file to the payer. Open the response file here to finish.';

  @override
  String get reqHandQr => 'QR code';

  @override
  String get reqHandQrText =>
      'Show the code to the payer. Scan the answer here to finish.';

  @override
  String get reqFileLead =>
      'Send this file to the payer. The payer’s wallet answers with a response file; open it here to finish.';

  @override
  String get reqByFile => 'By file';

  @override
  String get reqToAnyone => 'Anyone with the file';

  @override
  String get reqToAnyoneQr => 'Anyone with the code or the file';

  @override
  String get reqToAnyoneCode => 'Anyone with the code';

  @override
  String get reqFileWaitingCard =>
      'Waiting for the response file. Open it from Receive or by tapping it.';

  @override
  String get reqAnyoneWaitingCard =>
      'Waiting for the answer. Scan the answer code, or open the response file.';

  @override
  String get reqCodeWaitingCard =>
      'Waiting for the answer. Scan the answer code.';

  @override
  String get reqFromFileTitle => 'Invoice from a file';

  @override
  String get reqFromFileWarn =>
      'Nothing says who made this invoice. Pay it only if you expected it from someone you know.';

  @override
  String get reqApproveSaveAnswer => 'Approve and save response';

  @override
  String get reqNotNow => 'Not now';

  @override
  String get reqAnswerTitle => 'Response saved';

  @override
  String get reqAnswerLead =>
      'Send this response file back to the recipient. That wallet finishes and posts the payment.';

  @override
  String get reqFileAlreadyPaid => 'This invoice is already paid.';

  @override
  String get reqFileEnded => 'This invoice has ended.';

  @override
  String slateIncomingRequestAnswer(String amount) {
    return 'The response to the invoice of $amount.';
  }

  @override
  String get reqAnswerUnknown =>
      'This answers an invoice this wallet no longer has.';

  @override
  String get deskInvIssuerAnother => 'Another invoice';

  @override
  String get deskImpOpenAnother => 'Open another file';

  @override
  String get deskInvIssuerToAnyone => 'Invoice for anyone with the file';

  @override
  String deskOnbImportRelayTitle(String name) {
    return 'Epicbox server for $name';
  }

  @override
  String deskOnbImportRelayLead(String old) {
    return 'The older app received through $old.';
  }

  @override
  String deskOnbImportRelayKeep(String old) {
    return 'Keep $old';
  }

  @override
  String get deskOnbImportRelayKeepHint =>
      'Same address; the server joins the Epicbox list.';

  @override
  String deskOnbImportRelayApp(String current) {
    return 'Use $current';
  }

  @override
  String get deskOnbImportRelayAppHint => 'The wallet gets a new address.';

  @override
  String get deskOnbImportUnlockOld => 'Unlock with the old password.';

  @override
  String get deskOnbImportUnlockNew =>
      'Unlock with the new password chosen here.';

  @override
  String get deskOnbWelcomeOtherApps =>
      'From Stack Wallet or Epic Pay: restore with the recovery phrase.';

  @override
  String get deskOnbImportCloseFirstWindows =>
      'Close the older Epic Wallet before importing. Whether it is still running cannot be checked on Windows.';

  @override
  String get deskSetRecvEpicboxOwnHint =>
      'This wallet has its own Epicbox server, kept from the older app. A change here applies to this wallet only.';

  @override
  String get deskErrRestoreScanRequired =>
      'Restore not finished. Receiving and sending open when the scan of the chain ends.';

  @override
  String get deskSetupSkip => 'Skip setup';

  @override
  String get deskOvRestoreTitle => 'Restore not finished';

  @override
  String get deskOvRestoreRunning =>
      'Looking for this wallet’s coins on the chain. Received EPIC shows as it is found; receiving and sending open when the scan finishes.';

  @override
  String deskOvRestoreAfterHeight(String height) {
    return 'Coins after block $height are in. Earlier blocks are still being checked; sending and receiving open when that finishes.';
  }

  @override
  String get deskOvRestoreWaiting => 'The scan waits for the network.';

  @override
  String get deskOvRestoreFailed =>
      'The scan stopped before the end. Receiving and sending stay closed until it finishes.';

  @override
  String get deskOvRestoreProgress => 'Restore scan progress';

  @override
  String get deskSetRescanRestoreRunning =>
      'The restore scan is running. Recheck balance is available when it finishes.';

  @override
  String get deskSetRescanStartHeading => 'Where to start';

  @override
  String get deskOnbForgotLink => 'Forgot password?';

  @override
  String get deskOnbForgotTitle => 'Set a new password';

  @override
  String deskOnbForgotLead(String name) {
    return 'The recovery phrase of $name replaces its password. History, notes and labels stay; no scan is needed.';
  }

  @override
  String get deskOnbForgotPasswordLead =>
      'The phrase checks out. Choose the new password that unlocks this wallet on this computer.';

  @override
  String get deskOnbForgotSet => 'Set password';

  @override
  String deskOnbForgotOtherWallet(String name) {
    return 'This phrase belongs to another wallet, not to $name. Nothing was changed.';
  }

  @override
  String get deskOnbSameNewPassword => 'Set a new password';

  @override
  String get deskOvRestoredImportTitle => 'Wallet restored';

  @override
  String get deskOvRestoredImportBody =>
      'The balance is back. A wallet data file from this wallet brings back its history, contacts, invoices and settings.';

  @override
  String get deskOvRestoredImportButton => 'Import wallet data';

  @override
  String get deskOvRestoredImportLater =>
      'Later under Settings › Wallet › Backup.';

  @override
  String get deskOnbForgotNoCheck =>
      'Nothing in this wallet’s files can confirm the phrase, so the password stays.';

  @override
  String deskOnbForgotRestoreHint(String name) {
    return 'Restore it from the phrase instead: $name leaves the list and its files stay on this computer.';
  }

  @override
  String get deskOnbForgotRestoreInstead => 'Restore from the phrase';

  @override
  String get qrShowTitleRequest => 'Invoice';

  @override
  String get qrHiddenBodyRequest =>
      'Whoever scans it can pay this invoice. Show it only to the person paying.';

  @override
  String get qrStatusRequestHidden => 'Show this to the person paying.';

  @override
  String get qrStatusRequestShowing =>
      'Waiting for the payer to scan and approve. Then scan the answer.';

  @override
  String qrSemanticsRequest(String state) {
    return 'Invoice QR code, $state';
  }

  @override
  String get qrHiddenBodyPaid =>
      'Show it to the device that asked for the payment. Only that wallet can use it.';

  @override
  String get qrStatusPaidHidden => 'Show this to whoever asked.';

  @override
  String get qrStatusPaidShowing =>
      'Waiting for the recipient to scan and post it.';

  @override
  String get qrStatusPaid => 'Paid.';

  @override
  String get receiveQrRequest => 'Request an amount';

  @override
  String get reqQrPaidTitle => 'Paid';

  @override
  String reqQrPaidHeadline(String amount) {
    return '$amount paid and posted to the network.';
  }

  @override
  String get reqQrNew => 'New invoice';

  @override
  String get reqQrAlreadyPaid =>
      'This invoice is already paid. Nothing was taken from this wallet: the second payment stays locked until the payer cancels it in Activity, or it runs out after a day.';

  @override
  String get reqFromQrTitle => 'Invoice from a QR code';

  @override
  String get reqFromQrWarn =>
      'Not from a paired contact. Nothing in the code says who made it: pay only the person or shop in front of you, and check the amount.';

  @override
  String get reqApproveShowAnswer => 'Approve and show answer';

  @override
  String get reqQrAnswerTitle => 'Approved';

  @override
  String get reqQrAnswerLead =>
      'The recipient scans the answer and posts the payment. Until then it waits in Activity as “Waiting for recipient”.';

  @override
  String get reqExpired =>
      'This invoice has expired. Ask for a new one. Nothing was paid.';

  @override
  String get reqOtherChain =>
      'This invoice is for another Epic network, or its time limit does not fit this one. Nothing was paid.';

  @override
  String get reqQrWrongReply =>
      'This answer is for a different invoice. Scan the answer to this one.';

  @override
  String get reqAnswerWaitingHelp =>
      'If their scan did not work, show the answer again: nothing is paid twice. If it is never posted, recover the coins.';

  @override
  String get backupFileHolds =>
      'Holds this wallet’s payment history, contacts, invoices and settings, up to now.';

  @override
  String get backupFileRestoreOrder =>
      'To restore: enter the recovery phrase first, then import this file.';

  @override
  String backupRestoredSummary(String items) {
    return 'Imported: $items.';
  }

  @override
  String get backupListSeparator => ', ';

  @override
  String get backupListLastSeparator => ' and ';

  @override
  String backupRestoredPayments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n payments',
      one: '1 payment',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredNotes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n notes',
      one: '1 note',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredLabels(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n labels',
      one: '1 label',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredContacts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n contacts',
      one: '1 contact',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredStars(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n starred contacts',
      one: '1 starred contact',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredPairings(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pairings',
      one: '1 pairing',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredInvoices(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n invoices',
      one: '1 invoice',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoredSettings => 'settings';

  @override
  String get backupRestoredWalletName => 'the wallet name';

  @override
  String backupRestoredAlreadyHere(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n records were already here.',
      one: '1 record was already here.',
    );
    return '$_temp0';
  }

  @override
  String get backupSettingsTitle => 'Use the settings from this file?';

  @override
  String backupSettingsBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n settings here differ from the file.',
      one: '1 setting here differs from the file.',
    );
    return '$_temp0 The rest of the file is already imported.';
  }

  @override
  String get backupSettingsUseBackup => 'Use the file’s';

  @override
  String get backupSettingsKeepMine => 'Keep current';

  @override
  String get deskEpicboxBlockedWord => 'Blocked';

  @override
  String get deskSlotHelp => 'Help';

  @override
  String get deskSlotScanning => 'Scanning the chain';

  @override
  String get deskSlotScanWaits => 'Scan waits for the network';

  @override
  String get deskSlotScanStopped => 'Scan stopped';

  @override
  String get deskSlotTryAgain => 'Try again';

  @override
  String get deskSlotSending => 'Sending payment';

  @override
  String get deskSlotPaymentOut => 'Payment on its way';

  @override
  String get deskSlotPaymentIn => 'Payment arriving';

  @override
  String get deskSlotPaymentsOut => 'Payments on the way';

  @override
  String get deskSlotPaymentsMoving => 'Payments confirming';

  @override
  String deskSlotOf(String done, String needed) {
    return '$done of $needed';
  }

  @override
  String get deskSlotWaitingBlock => 'waiting for a block';

  @override
  String get deskSlotNodeStarting => 'Local node starting';

  @override
  String get deskSlotNodeSyncing => 'Local node syncing';

  @override
  String get deskSlotOpenRecheck => 'Open Recheck balance';

  @override
  String get deskSlotOpenSend => 'Open Send';

  @override
  String get deskSlotOpenActivity => 'Open in Activity';

  @override
  String deskBarMenu(String app) {
    return '$app menu';
  }

  @override
  String get deskBarLock => 'Lock wallet';

  @override
  String get deskBarShortcuts => 'Keyboard shortcuts';

  @override
  String deskBarAbout(String app) {
    return 'About $app';
  }

  @override
  String get deskBarQuit => 'Quit';

  @override
  String get deskBarWalletsHere => 'Wallets on this computer';

  @override
  String get deskBarAddWallet => 'Add a wallet';

  @override
  String get deskBarWalletSettings => 'Wallet settings';

  @override
  String get deskBarStatus => 'Connection status';

  @override
  String get deskBarMinimise => 'Minimise';

  @override
  String get deskBarMaximise => 'Maximise';

  @override
  String get deskBarRestore => 'Restore';

  @override
  String get deskBarClose => 'Close';

  @override
  String get deskBarSendRunningTitle => 'A payment is being sent';

  @override
  String get deskBarSendRunningBody =>
      'Closing now would leave the payment’s outcome unknown. The wallet can close by itself once the payment is sent.';

  @override
  String get deskBarKeepOpen => 'Keep open';

  @override
  String get deskBarCloseAfterSend => 'Close when it finishes';

  @override
  String get deskBarClosesAfterSend => 'Closes when the payment is sent';

  @override
  String get deskBarClosing => 'Closing';

  @override
  String get deskBarKeyBack => 'Back';

  @override
  String get deskBarKeyForward => 'Forward';

  @override
  String get deskBarKeyClose => 'Close a menu or dialog';

  @override
  String get deskBarKeySubmit => 'Run a form’s main action';

  @override
  String get deskBarKeyList => 'This list';

  @override
  String get deskBarCopyBuild => 'Copy build info';

  @override
  String get deskBarKeyMenu => 'Open the app menu';

  @override
  String get txDetailsCancelNotPostedBody =>
      'This payment could still go through later.';

  @override
  String get cancelMoreInHelp => 'How cancelling works';

  @override
  String deskTxCancelNotPostedBody(String amount, String who) {
    return '$amount EPIC to $who. This payment could still go through later.';
  }

  @override
  String get deskOnbWalletNameEdit => 'Edit wallet name';

  @override
  String get deskOnbWalletNameField => 'Wallet name';

  @override
  String deskOnbWalletNameIs(String name) {
    return 'Wallet name: $name';
  }

  @override
  String sendTurnOnMethod(String method) {
    return 'Turn on $method';
  }

  @override
  String get reqPickContactOrMethod => 'Choose a contact or method';

  @override
  String deskOnbUnlockOpened(String when) {
    return 'Opened $when';
  }

  @override
  String get deskOwnYourNode => 'Own node';

  @override
  String deskOwnLabel(String where) {
    return 'Own node · $where';
  }

  @override
  String get deskOwnClassThisComputer => 'this computer';

  @override
  String get deskOwnClassHome => 'home network';

  @override
  String get deskOwnClassVpn => 'VPN';

  @override
  String get deskOwnFactMempool => 'Mempool';

  @override
  String get deskOwnPoolEmpty => 'empty';

  @override
  String deskOwnPoolWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting',
      one: '1 waiting',
    );
    return '$_temp0';
  }

  @override
  String deskOwnSourceSite(String site) {
    return 'Asked directly every 15 s · tip from $site';
  }

  @override
  String deskOwnSourceNodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Asked directly every 15 s · tip from $count public nodes',
      one: 'Asked directly every 15 s · tip from 1 public node',
    );
    return '$_temp0';
  }

  @override
  String get deskOwnSourceNone =>
      'Asked directly every 15 s · no network tip to compare with';

  @override
  String get deskOwnSyncingLine =>
      'The wallet cannot send or receive through it until it is synced';

  @override
  String get deskOwnAccess => 'Owner access';

  @override
  String get deskOwnAccessHint =>
      'With the node’s owner secret, this page shows its sync stage and peers and can ban a peer. The secret stays in this computer’s keyring, never in the settings or the wallet data file.';

  @override
  String get deskOwnAccessNotSet => 'Not set up';

  @override
  String get deskOwnAccessOn => 'Added';

  @override
  String deskOwnAccessRefused(String time) {
    return 'Refused since $time';
  }

  @override
  String get deskOwnAccessRefusedBadge => 'Refused';

  @override
  String get deskOwnAccessTor => 'Not used while Tor is on';

  @override
  String get deskOwnAccessNote =>
      'Peers and sync details come from the node’s owner API.';

  @override
  String get deskOwnAdd => 'Add…';

  @override
  String get deskOwnUpdate => 'Update…';

  @override
  String get deskOwnRemove => 'Remove';

  @override
  String get deskOwnAdded => 'Owner access added';

  @override
  String get deskOwnRemoved => 'Owner access removed';

  @override
  String deskOwnDlgTitle(String host) {
    return 'Owner access to $host';
  }

  @override
  String get deskOwnDlgWhere =>
      'The secret is the first line of the file .api_secret in the node’s data folder (~/.epic/main on the node’s computer).';

  @override
  String get deskOwnDlgPaste => 'Paste the secret';

  @override
  String get deskOwnDlgPick => 'Pick the file…';

  @override
  String deskOwnDlgFileRead(String file) {
    return 'Read from $file';
  }

  @override
  String get deskOwnDlgFileEmpty => 'That file holds no secret';

  @override
  String get deskOwnDlgPlainTitle =>
      'The secret travels unencrypted on the home network';

  @override
  String get deskOwnDlgPlainText =>
      'On a shared network, reach the node over a VPN or https, or run the wallet on the node’s computer.';

  @override
  String get deskOwnDlgPlainAgain => 'Do not show again for this node';

  @override
  String get deskOwnDlgRefused => 'The node refused this secret';

  @override
  String get deskOwnDlgNoAnswer =>
      'The node did not answer; the secret was kept';

  @override
  String get deskOwnDlgAdd => 'Add';

  @override
  String get deskOwnDownTitle => 'Own node not answering';

  @override
  String deskOwnDownText(String host) {
    return 'The wallet uses $host meanwhile and moves back after this node answers twice in a row.';
  }

  @override
  String deskOwnUsingMeanwhile(String host) {
    return 'using $host meanwhile';
  }

  @override
  String deskOwnUsingUntilSynced(String host) {
    return 'using $host until it is synced';
  }

  @override
  String get deskOwnTryNow => 'Try now';

  @override
  String deskOwnUseForGood(String host) {
    return 'Keep $host';
  }

  @override
  String get deskOwnSyncTitle => 'Use a public node until this node is synced?';

  @override
  String deskOwnSyncText(String host) {
    return '$host can stand in until this node is synced.';
  }

  @override
  String get deskOwnWaitForMine => 'Wait for this node';

  @override
  String deskOwnSyncUsingTitle(String host) {
    return 'Using $host until this node is synced';
  }

  @override
  String get deskOwnSyncUsingText =>
      'The wallet moves back once this node accepts transactions.';

  @override
  String get deskOwnMine => 'Own node';

  @override
  String deskOwnMineHint(String site) {
    return 'Asks the node itself instead of $site and offers owner access. For a node you run yourself.';
  }

  @override
  String get deskOwnSlotSyncing => 'Own node syncing';

  @override
  String ownNodeLabel(String where) {
    return 'Own node · $where';
  }

  @override
  String get ownNodeThisPhone => 'this device';

  @override
  String get ownNodeHome => 'home network';

  @override
  String get ownNodeVpn => 'VPN';

  @override
  String get ownNodeSynced => 'Synced';

  @override
  String get ownNodeSyncing => 'Syncing';

  @override
  String get ownNodeBehind => 'Behind';

  @override
  String get ownNodeFactBehind => 'Behind';

  @override
  String get ownNodeFactLatency => 'Latency';

  @override
  String get ownNodeFactAccepts => 'Accepts transactions';

  @override
  String get ownNodeFactMempool => 'Mempool';

  @override
  String get ownNodeYes => 'Yes';

  @override
  String get ownNodeNotYet => 'Not yet';

  @override
  String get ownNodeUnknown => 'Unknown';

  @override
  String get ownNodePoolEmpty => 'empty';

  @override
  String ownNodePoolWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting',
      one: '1 waiting',
    );
    return '$_temp0';
  }

  @override
  String get ownNodeAskedDirectly =>
      'Asked directly from this device every 15 s';

  @override
  String get deskConExportDo => 'Export';

  @override
  String get deskSetAboutDownloadPage => 'Download page';

  @override
  String get deskUpdManual => 'This copy cannot install updates itself.';

  @override
  String get deskUpdDownloadInstall => 'Download and install';

  @override
  String get deskUpdReadyTitle => 'Restart to update';

  @override
  String get deskUpdReadyBody => 'The wallet locks and the app opens again.';

  @override
  String get deskUpdRestartNow => 'Restart now';

  @override
  String get deskUpdLater => 'Later';

  @override
  String get sendTorNotInVersion =>
      'This version cannot send to Tor addresses.';

  @override
  String get methodSendDirectLineNoTor =>
      'The recipient’s wallet must be open.';

  @override
  String get contactsAddressInvalidAnyNoTor =>
      'Not a valid address. Use an Epicbox address (es5x…@server), a Link address (https://…) or an epic1 link (epic:epic1…).';

  @override
  String get handshakeLink1NoTor =>
      'This wallet sends the payment straight to the recipient’s wallet, over the internet. The coins are locked.';

  @override
  String get tourPhoneWalletTextNoTor =>
      'The balance, with Send and Receive. The status at the top right shows the connection: tap it for the node and the mailboxes. The latest payments are below.';

  @override
  String deskNoTorSetTxDirectHint(String port) {
    return 'Pay and get paid wallet to wallet at a web address (http://host:$port), with no server between. Both wallets must be open. Adds Link · HTTP to Send and its address to Receive. All wallets.';
  }

  @override
  String get deskNoTorTxDetailsFromBad => 'Use an Epicbox or http(s) address.';

  @override
  String get errorInputsSpentElsewhere =>
      'The node shows these coins already spent, and this device did not spend them. Most likely another device with this wallet did.';

  @override
  String get errorInputsReorged =>
      'A recent block was replaced on the network. Your payment will go through once it’s confirmed again, usually within minutes.';

  @override
  String get errorSlateTooLarge =>
      'Too many outputs for one transaction. Combine them with Consolidate on the Outputs screen, then send again.';

  @override
  String get errorRecoveryOpen =>
      'A recovery of this payment is already under way.';

  @override
  String get errorNotRecoverable =>
      'This payment can no longer be recovered. It may already be on the network.';

  @override
  String get recoverNotNowRequest =>
      'The coins cannot be recovered now. Unless the payment completes, they come back to the balance when it expires.';

  @override
  String get errorResendRecovered =>
      'A recovery of this payment’s coins was started, so it is not sent again.';

  @override
  String get errorOnChain =>
      'The network already has this payment in a block. It shows as confirmed after the next refresh.';

  @override
  String get errorInPool =>
      'The network still has this payment. It may confirm; try again in a few minutes.';

  @override
  String get errorNeedsSpendBack =>
      'The other side could still finish this payment. Only sending its coins back to this wallet can cancel it, which costs a fee.';

  @override
  String get errorPoolUnread => 'The node did not answer. Nothing was changed.';

  @override
  String get errorNotPosted =>
      'The payment is saved, but the node did not accept it. The wallet posts it again on the next refresh.';

  @override
  String get cancelAlreadyCancelled => 'This payment was already cancelled.';

  @override
  String get cancelSpentElsewhere =>
      'Payment cancelled. Its coins were already spent from another device with this recovery phrase.';

  @override
  String scanOnNetwork(String amount) {
    return 'Balance on the network: $amount';
  }

  @override
  String get scanUndecided =>
      'The node could not be asked about every payment. Run the scan again.';

  @override
  String get scanOpenTitle => 'Unconfirmed payments';

  @override
  String scanCountsChange(String amount) {
    return 'counts change $amount';
  }

  @override
  String scanLocks(String amount) {
    return 'locks $amount';
  }

  @override
  String get scanStatusOpen => 'Open';

  @override
  String get scanStatusCancelled => 'Cancelled';

  @override
  String get scanStatusConfirmed => 'Confirmed';

  @override
  String get scanStatusSpendingBack => 'Spending back';

  @override
  String scanStatusKept(String reason) {
    return 'Kept: $reason';
  }

  @override
  String get scanKeptInPool => 'the network still has it';

  @override
  String get scanKeptPoolUnread => 'the node did not answer';

  @override
  String get scanKeptNodeUnread => 'the node could not be asked';

  @override
  String get scanKeptRecoveryOpen => 'a spend back is under way';

  @override
  String get scanKeptSpendBackRefused => 'the node refused the spend back';

  @override
  String get scanKeptSpendBackFailed => 'the spend back could not be made';

  @override
  String get scanKeptChanged => 'it changed during the scan';

  @override
  String scanPaymentFallback(String id) {
    return 'Payment $id';
  }

  @override
  String get deskErrInputsSpentElsewhere =>
      'The node shows these coins already spent, and this wallet did not spend them. Most likely another wallet with the same recovery phrase did.';

  @override
  String get slAddedByYou => 'Added by you';

  @override
  String slCount(int n, int limit) {
    return '$n of $limit';
  }

  @override
  String get slKeepOne => 'Keep at least one.';

  @override
  String get slResetDefaults => 'Reset to defaults';

  @override
  String get slReset => 'Reset to defaults.';

  @override
  String get txSentFromOtherWallet => 'Paid from another device';

  @override
  String txSpokenSentFromOtherWallet(String amount) {
    return 'Paid from another device, $amount';
  }

  @override
  String get txDetailsOtherWallet =>
      'Paid from another device with this recovery phrase. The amount includes the fee.';

  @override
  String get txSentFromOtherWalletUnverified =>
      'Paid from another device · unverified';

  @override
  String get txDetailsUnverified =>
      'Unverified: so far only the node reports this. Recheck balance to confirm it.';

  @override
  String get txDetailsFeeInAmount => 'Included in the amount';

  @override
  String get txReceivedByOtherWallet => 'Received on another device';

  @override
  String txSpokenReceivedByOtherWallet(String amount) {
    return 'Received on another device, $amount';
  }

  @override
  String get txDetailsOtherWalletIn =>
      'Received on another device with this recovery phrase.';

  @override
  String get expLinkedDevices => 'Linked devices';

  @override
  String get expLinkedDevicesHint =>
      'This wallet on two devices: each shows the other’s payments. Experimental.';

  @override
  String get devicesThisPhone => 'Mobile';

  @override
  String get devicesThisComputer => 'Desktop';

  @override
  String get devicesSeenNow => 'seen just now';

  @override
  String devicesSeenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'seen $count min ago',
      one: 'seen $count min ago',
    );
    return '$_temp0';
  }

  @override
  String devicesSeenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'seen $count h ago',
      one: 'seen $count h ago',
    );
    return '$_temp0';
  }

  @override
  String devicesSeenDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'seen $count d ago',
      one: 'seen $count d ago',
    );
    return '$_temp0';
  }

  @override
  String get devicesNotSeen => 'not seen yet';

  @override
  String get devicesThisDevice => 'This device';

  @override
  String get devicesOthers => 'Linked device';

  @override
  String get devicesEmpty =>
      'Set up this wallet on another device with the same recovery phrase, then link the two here.';

  @override
  String get devicesEmptyLine =>
      'To use this wallet on a second device, set it up there with the same recovery phrase, then link the two here. Both then show every payment.';

  @override
  String get devicesLink => 'Link a device';

  @override
  String get devicesServers => 'Servers';

  @override
  String get devicesPause => 'Pause sharing';

  @override
  String get devicesPauseHint =>
      'While paused, new payments made on one device do not show on the other. Node only and Kill switch pause it too.';

  @override
  String get devicesPauseInfo =>
      'Payments made while paused show on the other device once sharing is back on, if that is within 7 days.';

  @override
  String get devicesHeld => 'Set aside';

  @override
  String devicesHeldBy(String name) {
    return 'For a payment on $name';
  }

  @override
  String get devicesRelease => 'Release';

  @override
  String get txDeviceRelease => 'Release';

  @override
  String get devicesReleaseTitle => 'Release this amount?';

  @override
  String devicesReleaseBody(String name) {
    return '$name may still finish this payment. Then a payment made here with this money fails; nothing is lost. This affects only this device.';
  }

  @override
  String get devicesReleased => 'Released on this device.';

  @override
  String get devicesRename => 'Rename';

  @override
  String get devicesNameLabel => 'Name';

  @override
  String get devicesRemove => 'Remove';

  @override
  String devicesRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String devicesRemoveBody(String name) {
    return 'This device and $name stop sharing payments. $name still has the wallet and can pay from it. If it is lost or in someone else’s hands, move the money to a new wallet.';
  }

  @override
  String devicesRemoved(String name) {
    return '$name removed.';
  }

  @override
  String devicesRemovedBy(String name) {
    return '$name removed the link to this device.';
  }

  @override
  String get devicesRemoving =>
      'Removing… The other device is told once this one is online.';

  @override
  String get devicesMoneyNote =>
      'Linking does not limit the wallet to these two devices: any device with the recovery phrase can pay from it.';

  @override
  String get devicesLinkedLine =>
      'Payments made on one device show on the other.';

  @override
  String get devicesUnsupported => 'This version cannot link devices yet.';

  @override
  String get linkLead =>
      'On the other device, open Settings › Linked devices and choose Link a device.';

  @override
  String get linkShowLead =>
      'On the other device, open Settings › Linked devices, choose Link a device and scan this QR code.';

  @override
  String get linkShow => 'Show QR code';

  @override
  String get linkScan => 'Scan QR code';

  @override
  String get linkPaste => 'Paste invite';

  @override
  String get linkCopy => 'Copy invite';

  @override
  String linkExpires(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Invite works $count min more.',
      one: 'Invite works $count min more.',
    );
    return '$_temp0';
  }

  @override
  String get linkWaiting => 'Waiting for the other device…';

  @override
  String linkWaitingFor(String name) {
    return 'Waiting for $name…';
  }

  @override
  String get linkPasteLabel => 'Invite';

  @override
  String get linkGo => 'Link';

  @override
  String get linkPicturesLabel => 'The four pictures';

  @override
  String linkDone(String name) {
    return 'Linked to $name.';
  }

  @override
  String get linkFailedTitle => 'Not linked';

  @override
  String get linkFailInvalid => 'Not a device invite.';

  @override
  String get linkFailExpired => 'The invite ran out of time. Make a new one.';

  @override
  String get linkFailNotFound => 'This invite was used already.';

  @override
  String get linkFailOwn =>
      'This invite is from this device. Scan it on the other one.';

  @override
  String get linkFailOtherWallet =>
      'The two devices have different wallets open. Both need the same wallet, with the same recovery phrase.';

  @override
  String get linkFailOtherWalletCode =>
      'This invite is from a different wallet. Both devices need the same wallet, with the same recovery phrase.';

  @override
  String get linkFailTooMany => 'A device is linked already. Remove it first.';

  @override
  String get linkFailUnreachable => 'The other device could not be reached.';

  @override
  String txSentFromDevice(String device) {
    return 'Sent from $device';
  }

  @override
  String sendHeldByDevice(String amount, String name) {
    return '$amount EPIC is held while $name makes a payment.';
  }

  @override
  String get offerLinkRestore =>
      'Using this wallet on another device too? Link the two so both show every payment.';

  @override
  String get offerLinkOtherWallet =>
      'Made on your other device? Link the two so both show every payment, with its details.';

  @override
  String devicesReleasedRow(String name) {
    return 'Released here · $name may still send it';
  }

  @override
  String get deskDevPausedOffline => 'Paused while Offline is on.';

  @override
  String deskDevHeldAmount(String amount) {
    return '$amount EPIC';
  }

  @override
  String get deskDevRenameThis => 'Rename this computer';

  @override
  String deskDevRenameDevice(String name) {
    return 'Rename $name';
  }

  @override
  String get deskDevPasteLead => 'Paste the invite the other device shows.';

  @override
  String get deskDevMakingCode => 'Making the invite…';

  @override
  String get deskDevConnecting => 'Connecting…';

  @override
  String get deskDevTheOther => 'The other device';

  @override
  String get deskDevOfferReceived =>
      'Received on your other device? Link the two so both show every payment, with its details.';

  @override
  String devicesEndCancelled(String name) {
    return 'Cancelled on $name';
  }

  @override
  String devicesEndFailed(String name) {
    return 'Failed on $name';
  }

  @override
  String devicesEndExpired(String name) {
    return 'Expired on $name';
  }

  @override
  String devicesEndLineCancelled(String name) {
    return '$name cancelled this payment. Nothing was paid; the amount can be spent again.';
  }

  @override
  String devicesEndLineExpired(String name) {
    return '$name did not finish this payment in time. The amount can be spent again.';
  }

  @override
  String devicesWhyNotDelivered(String name) {
    return '$name could not deliver it to the recipient. The amount can be spent again.';
  }

  @override
  String get devicesWhyRefused =>
      'It could not reach the recipient. The amount can be spent again.';

  @override
  String get devicesWhyInputsSpent =>
      'The money it used was spent in another payment first.';

  @override
  String devicesWhyOther(String name) {
    return '$name could not complete it. The amount can be spent again.';
  }

  @override
  String devicesStatusInfo(String name) {
    return 'This status comes from $name. What the network confirms is final.';
  }

  @override
  String get syncHelpOtherDevice => 'Other device';

  @override
  String get syncHelpServer => 'Internet';

  @override
  String get syncHelpChain => 'Network';

  @override
  String get syncHelpStep1 => 'A payment is made on this device.';

  @override
  String get syncHelpStep2 =>
      'It goes to the other device, encrypted. Only the two devices can read it.';

  @override
  String get syncHelpStep3 => 'The other device shows it.';

  @override
  String get syncHelpStep4 =>
      'The network confirms it. Both devices show it as confirmed.';

  @override
  String get syncHelpDiagram =>
      'How linked devices work: a payment made on this device goes to the other device, encrypted; the other device shows it; the network confirms it.';

  @override
  String get syncHelpStatus => 'Live status';

  @override
  String get syncHelpPaused => 'Sharing paused';

  @override
  String get deskSetAdvConfirmations => 'Confirmations';

  @override
  String deskSetAdvConfirmationsHint(int byDefault, int min, int max) {
    return 'How many blocks a received payment waits before its outputs can be spent. $byDefault by default; any count from $min to $max.';
  }

  @override
  String get deskSetAdvConfirmationsDefault => 'Default';

  @override
  String deskSetAdvConfirmationsReset(int count) {
    return 'Reset to $count';
  }

  @override
  String get deskSetAdvConfirmationsFewer => 'Fewer confirmations';

  @override
  String get deskSetAdvConfirmationsMore => 'More confirmations';

  @override
  String get deskSetAdvConfirmationsLowNote =>
      'Fewer confirmations are faster but less safe.';

  @override
  String get deskSetAdvConfirmationsNotSaved => 'Confirmations not changed';

  @override
  String get deskSetPeersFirstSeenHint =>
      'When this app first saw the peer connected, this session.';

  @override
  String deskAppFirstScanProgress(int percent) {
    return 'Scanning the chain · $percent%';
  }

  @override
  String deskAppFirstScanFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString outputs found',
      one: '$countString output found',
    );
    return '$_temp0';
  }

  @override
  String get deskAppFirstScanShowLog => 'Show log';

  @override
  String get deskAppFirstScanHideLog => 'Hide log';

  @override
  String deskNodeDurationDh(int days, int hours) {
    return '$days d $hours h';
  }

  @override
  String deskNodeDurationH(int hours) {
    return '$hours h';
  }

  @override
  String deskInvPayerAgoHoursOnly(int hours) {
    return '$hours h';
  }

  @override
  String get slPlainHttpTitle => 'Use this node without encryption?';

  @override
  String slPlainHttpBody(String host) {
    return '$host is in a shared address range: a private tailnet (Tailscale) or the internet provider’s network. Over plain http, anyone on that network can read what the wallet asks this node. Add it only if the address is on a tailnet you control.';
  }

  @override
  String get slPlainHttpUse => 'Use this node';

  @override
  String get deskOwnAccessOnPlain =>
      'Added · goes to the node unencrypted (plain http), readable on that network';

  @override
  String get slSwitchFirst => 'Switch first';

  @override
  String get contactPaymentsNone => 'No payments with this contact yet.';

  @override
  String get contactPaymentsAll => 'All payments';

  @override
  String restoreWordsAllOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count words check out.',
      one: 'The word checks out.',
    );
    return '$_temp0';
  }

  @override
  String restoreWordsUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words are not in the list.',
      one: '1 word is not in the list.',
    );
    return '$_temp0';
  }

  @override
  String restoreWordNumber(int position) {
    return 'Word $position';
  }

  @override
  String get deskActNoneUnderFilter => 'Nothing under this filter';

  @override
  String get deskOvSendWaitsNode => 'Sending resumes when the node answers.';

  @override
  String get deskSetRescanRecheck => 'Recheck';

  @override
  String get deskSetRescanRecheckAgain => 'Recheck again';

  @override
  String contactsImportAddsAddress(String name, String method, String address) {
    return '$name gets a $method address: $address';
  }

  @override
  String get netStatusTurnOnHint => 'Off. Turn on in Settings › Payments.';

  @override
  String get netStatusTurnOnHintNet =>
      'Off. Turn on in Settings › Network & privacy.';

  @override
  String get deskErrMacKeychain =>
      'macOS did not let the app read its saved data in the keychain. Quit BT Wallet and open it again; if macOS asks, enter the Mac’s login password and choose Always Allow.';

  @override
  String get deskUpdOpenDmg => 'Open the disk image';

  @override
  String get deskUpdDmgHint =>
      'The app closes and the disk image opens: drag BT Wallet into Applications and replace the old one. Move Epic Cash Desktop, if it is there, to the Bin.';

  @override
  String get balanceSheetTitle => 'Balances';

  @override
  String pendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending',
      one: '1 pending',
    );
    return '$_temp0';
  }

  @override
  String get connectionsSheetTitle => 'Connections';

  @override
  String settingsFileSyntaxError(String file, int line) {
    return '$file, line $line: this line cannot be read. The last good settings are in use.';
  }

  @override
  String settingsFileNotText(String file, int line) {
    return '$file, line $line: not text in double quotes. The last good value is in use.';
  }

  @override
  String settingsFileNotNumber(String file, int line) {
    return '$file, line $line: not a whole number. The last good value is in use.';
  }

  @override
  String settingsFileNotSwitch(String file, int line) {
    return '$file, line $line: not true or false. The last good value is in use.';
  }

  @override
  String settingsFileNotList(String file, int line) {
    return '$file, line $line: not a list. The last good value is in use.';
  }

  @override
  String settingsFileNotNodeAddress(String file, int line) {
    return '$file, line $line: not a node address. The last good value is in use.';
  }

  @override
  String settingsFileNotEpicboxServer(String file, int line) {
    return '$file, line $line: not an Epicbox server. The last good value is in use.';
  }

  @override
  String settingsFileNotHostName(String file, int line) {
    return '$file, line $line: not a host name. The last good value is in use.';
  }

  @override
  String settingsFileNotWebAddress(String file, int line) {
    return '$file, line $line: not a web address. The last good value is in use.';
  }

  @override
  String settingsFileNotOnion(String file, int line) {
    return '$file, line $line: not an onion address. The last good value is in use.';
  }

  @override
  String settingsFileNotPort(String file, int line) {
    return '$file, line $line: not a port number. The last good value is in use.';
  }

  @override
  String settingsFileNotEpicboxAddress(String file, int line) {
    return '$file, line $line: not an Epicbox address. The last good value is in use.';
  }

  @override
  String settingsFileUnknownKey(String file, int line, String key) {
    return '$file, line $line: unknown key $key, ignored.';
  }

  @override
  String settingsFileConflict(String file, String key) {
    return '$file was edited at the same time; its value for $key is kept.';
  }

  @override
  String settingsFileRecreated(String file) {
    return '$file was missing and has been written again.';
  }

  @override
  String settingsFileWriteFailed(String file) {
    return '$file could not be written. The change applies until the app closes.';
  }

  @override
  String settingsFileReadFailed(String file) {
    return '$file could not be read. The built-in settings are in use.';
  }

  @override
  String get deskSetBackupServersTitle => 'Use the servers from this file?';

  @override
  String get deskSetBackupServersBody =>
      'Its node and Epicbox server lists differ from this computer’s. Every wallet here uses the same lists.';

  @override
  String get deskSetBackupServersKeep => 'Keep this computer’s';

  @override
  String get deskSetBackupServersUse => 'Use the file’s';

  @override
  String get deskSlNoNodeTitle => 'No node set';

  @override
  String get deskSlNoNodeText =>
      'The node list is empty. Add a node to check balances and send.';

  @override
  String get deskSlNoEpicboxTitle => 'No Epicbox server set';

  @override
  String get deskSlNoEpicboxText =>
      'The Epicbox server list is empty. Add a server for an Epicbox address.';

  @override
  String get devicesOneOnly =>
      'One device can be linked. Remove it to link another.';

  @override
  String txReceivedOnDevice(String device) {
    return 'Received on $device';
  }

  @override
  String txMovedToDevice(String device) {
    return 'Moved to $device';
  }

  @override
  String txMovedFromDevice(String device) {
    return 'Moved from $device';
  }

  @override
  String txMovedWithinDevice(String device) {
    return 'Moved within $device';
  }

  @override
  String get txMovedAmount => 'Moved';

  @override
  String txSpokenReceivedOnDevice(String device, String amount) {
    return 'Received on $device, $amount';
  }

  @override
  String txDetailsDeviceIn(String device) {
    return '$device received this payment.';
  }

  @override
  String txReceivingOnDevice(String device) {
    return 'Receiving on $device';
  }

  @override
  String txDetailsDeviceReports(String device) {
    return '$device is receiving this payment. It counts in the balance once the network confirms it.';
  }

  @override
  String get deskOnbNodeAdvanced => 'Advanced';

  @override
  String deskOnbNodePortsSub(String api, String p2p) {
    return 'API $api · P2P $p2p';
  }

  @override
  String get deskOnbNodeApiPort => 'API port';

  @override
  String get deskOnbNodeP2pPort => 'P2P port';

  @override
  String get deskOnbNodePortsWhy =>
      'Only needed if another node on this computer or network uses these ports.';

  @override
  String deskOnbNodePortRange(String min, String max) {
    return 'A number from $min to $max.';
  }

  @override
  String get deskOnbNodePortsSame => 'The two ports must differ.';

  @override
  String deskOnbNodePortTaken(String port, String next) {
    return 'Port $port is used by another program. $next is free.';
  }

  @override
  String deskOnbNodePortUse(String port) {
    return 'Use $port';
  }

  @override
  String get deskSetLnodePorts => 'Ports';

  @override
  String get deskSetLnodePortsTitle => 'Node ports';

  @override
  String get deskSetLnodePortsDesc =>
      'The ports the node on this computer listens on. Change a port only if another program already uses it.';

  @override
  String get deskSetLnodePortsRestart =>
      'The node restarts with the new ports.';

  @override
  String get deskSetLnodePortsSaved => 'Ports saved';

  @override
  String get deskSetLnodePortsRestarting => 'The node is restarting.';

  @override
  String get deskSetLnodePortsNotSaved => 'Ports not saved';

  @override
  String get deskKitInfoLabel => 'More information';

  @override
  String get advModeNodeOnly => 'Node only';

  @override
  String get advModeKillSwitch => 'Kill switch';

  @override
  String get advModeStandardHintHere =>
      'Connects directly. Choose Tor only to connect through Tor.';

  @override
  String get advModeStandardHintNoTor =>
      'Connects directly to the node and the services you use.';

  @override
  String get advModeTorOnlyHint =>
      'Everything goes through Tor. Nothing connects until Tor is ready.';

  @override
  String get advModeNodeOnlyHint =>
      'Only the node in use connects. Direct · QR and Direct · File work.';

  @override
  String get advModeKillSwitchHint =>
      'Nothing connects. The wallet works offline with the last known balance, and payments go by file or QR code.';

  @override
  String advModeConfirmTitle(String mode) {
    return 'Switch to $mode?';
  }

  @override
  String advModeConfirmBody(int count, String mode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count payments are waiting for the recipient over Epicbox or Link. They pause and continue when you leave $mode. Nothing is cancelled.',
      one:
          '1 payment is waiting for the recipient over Epicbox or Link. It pauses and continues when you leave $mode. Nothing is cancelled.',
    );
    return '$_temp0';
  }

  @override
  String get advModeConfirmSwitch => 'Switch';

  @override
  String netMarkSemanticsDesk(String mode) {
    return 'Connection mode: $mode. Shows what it does.';
  }

  @override
  String get netMarkLineTorOnly => 'Every connection goes through Tor.';

  @override
  String get netMarkLineTorWaiting =>
      'Waiting for Tor. Nothing connects until it is ready.';

  @override
  String get netMarkLineNodeOnly =>
      'Only the node in use. Mailboxes, Epicbox, Link, updates and price are off.';

  @override
  String get netMarkLineKillSwitch =>
      'Nothing connects. Balance and history are as last known.';

  @override
  String get netMarkChange => 'Change';

  @override
  String statusOffByMode(String mode) {
    return 'Off ($mode)';
  }

  @override
  String get statusOffByModeDetailNet =>
      'Turned off by the connection mode. Change it in Settings › Network & privacy.';

  @override
  String get netBlockEpicboxNodeOnly =>
      'Node only is on: Epicbox is off. Direct · QR Payment and Direct · File Transfer work.';

  @override
  String get netBlockLinkNodeOnly =>
      'Node only is on: Link is off. Direct · QR Payment and Direct · File Transfer work.';

  @override
  String get netBlockSendKillSwitch =>
      'Kill switch is on: nothing connects. Direct · QR Payment and Direct · File Transfer work.';

  @override
  String get netBlockNodeOnly => 'Off in Node only.';

  @override
  String get netBlockKillSwitch => 'Off in Kill switch: nothing connects.';

  @override
  String get netBlockWaitingForTorLong =>
      'Waiting for Tor. Nothing connects until it is ready.';

  @override
  String receiveEpicboxOffMode(String mode) {
    return 'Mailboxes and Epicbox are off in $mode.';
  }

  @override
  String receiveEpicboxOffModeBody(String mode) {
    return 'Payments to this address wait on the server and arrive when you leave $mode.';
  }

  @override
  String receiveLinkOffMode(String mode) {
    return 'Link receiving is off in $mode.';
  }

  @override
  String updatesOffMode(String mode) {
    return 'Update checks are off in $mode.';
  }

  @override
  String reportOffMode(String mode) {
    return 'Off in $mode. Save the report as a file instead.';
  }

  @override
  String get recheckOffKill =>
      'Recheck balance needs the node. Off in Kill switch.';

  @override
  String get postFinishedOffKill =>
      'Off in Kill switch: nothing connects here.';

  @override
  String get postFinishedOffTor => 'Waiting for Tor. Posting needs the node.';

  @override
  String get browserOffTorOnly => 'Opens outside Tor. Copy the link instead.';

  @override
  String browserOffMode(String mode) {
    return 'Off in $mode. Copy the link instead.';
  }

  @override
  String get netChangeLink => 'Change';

  @override
  String get lastKnownCaption => 'Last known';

  @override
  String get lastKnownList => 'Last known · Kill switch';

  @override
  String lastKnownConfirming(String text) {
    return '$text · last known';
  }

  @override
  String get coldNeedsOnlineCheck => 'Needs one balance check online first.';

  @override
  String get finalizeNotPostedTitle => 'Finished, not posted';

  @override
  String finalizeNotPostedBody(String amount) {
    return '$amount is finished. Kill switch is on, so this device cannot post it: save it or show it as a QR code for a device that is online.';
  }

  @override
  String get finishedSaveFile => 'Save file';

  @override
  String get finishedShowQr => 'Show QR code';

  @override
  String finishedSaved(String name) {
    return 'Saved $name';
  }

  @override
  String get finishedQrTitle => 'Finished payment';

  @override
  String get finishedUnavailable =>
      'This version cannot save a finished payment yet.';

  @override
  String get finishedFailed => 'The finished payment could not be read.';

  @override
  String get txPostElsewhere => 'To be posted elsewhere';

  @override
  String get txPostElsewhereKill =>
      'Finished under Kill switch. Save it or show the QR, then post it on a device that is online.';

  @override
  String get txPostElsewhereAfter =>
      'Finished under Kill switch, not on the chain yet. Post it from here, or wait for the device that posted it.';

  @override
  String get txPostNow => 'Post now';

  @override
  String get txModeFinishedKill => 'Finished under Kill switch';

  @override
  String get txModeRow => 'Mode';

  @override
  String get postFinishedTitle => 'Post a finished payment';

  @override
  String get postFinishedIntroOffline =>
      'Post a payment another device finished with no connection.';

  @override
  String get postFinishedOpenFile => 'Open file';

  @override
  String get postFinishedScanQr => 'Scan a code';

  @override
  String get postFinishedPaste => 'Paste';

  @override
  String get postFinishedChooseFile => 'Choose file';

  @override
  String get postFinishedSummary => 'Finished payment';

  @override
  String get postFinishedAmount => 'Amount';

  @override
  String get postFinishedFee => 'Fee';

  @override
  String get postFinishedKernel => 'Kernel';

  @override
  String get postFinishedNote =>
      'Posting puts it on the network. The wallet that made it shows it confirming once it sees it on the chain.';

  @override
  String get postFinishedPost => 'Post';

  @override
  String get postFinishedPosting => 'Posting…';

  @override
  String get postFinishedDone => 'Posted';

  @override
  String get postFinishedDoneBody =>
      'The node has it. The wallet that made it shows it confirming once it sees it on the chain.';

  @override
  String get postFinishedNotFinished =>
      'Not a finished payment. Open the file saved under To be posted elsewhere, or scan its QR.';

  @override
  String get postFinishedFailed => 'The node did not take it. Try again.';

  @override
  String get postFinishedUnreachable => 'The node does not answer.';

  @override
  String deskFinNotPostedKillBody(String amount) {
    return '$amount is finished, but Kill switch is on, so this computer cannot post it. Save or copy it, then post it from an online device: Receive › Payment files › Open.';
  }

  @override
  String netMarkRowLabel(String mode) {
    return 'Connection mode: $mode';
  }

  @override
  String get qrStatusFinishedHidden => 'Hidden';

  @override
  String get qrStatusFinishedShowing =>
      'Waiting for a device that is online to scan.';

  @override
  String qrSemanticsFinished(String state) {
    return 'Finished payment QR code, $state';
  }

  @override
  String get qrHiddenBodyFinished =>
      'Show it to a device that is online. It posts the payment; no key is needed.';

  @override
  String get qrScanFinished => 'Scan finished payment';

  @override
  String get qrScanNotFinished => 'That code is not a finished payment.';

  @override
  String get qrScanAimFinished => 'Aim at the code on the other device.';

  @override
  String get cancelStoppedWaitingText =>
      'The coins are spendable again. The payment may still finish; if it does, it shows as paid.';

  @override
  String get errorPaymentCancelledCoinsMoved =>
      'This payment was cancelled, and its coins were already moved. It can no longer go through.';

  @override
  String get errorPinKeyLost =>
      'This wallet now opens with its recovery phrase. Tap Forgot PIN and restore it, with the passphrase if one was set.';

  @override
  String get errorKeystoreRefused =>
      'The device did not release the wallet key. Unlock the device with its own PIN or fingerprint, then try again.';

  @override
  String get errorBiometricsChanged =>
      'Fingerprints or face changed on this device. Biometric unlock is off; you can turn it on again in Settings.';

  @override
  String get unlockTryAgain => 'Try again';

  @override
  String get settingsChangePassphrase => 'Change passphrase';

  @override
  String get passphraseLabel => 'Passphrase';

  @override
  String passphraseChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Choose a passphrase of at least $count characters, not only digits',
    );
    return '$_temp0';
  }

  @override
  String get passphraseRepeat => 'Repeat the passphrase';

  @override
  String get passphraseMismatch => 'The two passphrases differ';

  @override
  String get passphraseSet => 'Passphrase set';

  @override
  String get passphraseSetBiometricsOff =>
      'Passphrase set. Turn biometric unlock on again below.';

  @override
  String get passphraseForgot => 'Forgot passphrase?';

  @override
  String get passphrasePromptTitle => 'Enter the passphrase';

  @override
  String get passphraseEnterCurrent => 'Enter the current passphrase';

  @override
  String get passphraseCurrentLabel => 'Current passphrase';

  @override
  String get passphraseChooseTitle => 'Choose a passphrase';

  @override
  String passphraseRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'At least $count characters and not only digits.',
    );
    return '$_temp0';
  }

  @override
  String passwordCharacterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters',
      one: '1 character',
    );
    return '$_temp0';
  }

  @override
  String get passwordCrackUnderMinute => 'under a minute to crack';

  @override
  String passwordCrackMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'about $count minutes to crack',
      one: 'about 1 minute to crack',
    );
    return '$_temp0';
  }

  @override
  String passwordCrackHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'about $count hours to crack',
      one: 'about 1 hour to crack',
    );
    return '$_temp0';
  }

  @override
  String passwordCrackDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'about $count days to crack',
      one: 'about 1 day to crack',
    );
    return '$_temp0';
  }

  @override
  String passwordCrackMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'about $count months to crack',
      one: 'about 1 month to crack',
    );
    return '$_temp0';
  }

  @override
  String passwordCrackYears(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'about $countString years to crack',
      one: 'about 1 year to crack',
    );
    return '$_temp0';
  }

  @override
  String get passwordCrackOverThousandYears => 'more than 1,000 years to crack';

  @override
  String get passphraseUsePinInstead => 'Use PIN instead';

  @override
  String get passphraseUsePassphraseInstead => 'Use passphrase instead';

  @override
  String get restoreReplacePassphraseReason =>
      'Enter the passphrase to replace this wallet. The restored wallet keeps the same passphrase.';

  @override
  String get backupPassphraseReason =>
      'Enter the passphrase to show the recovery phrase.';

  @override
  String sendQrPassphraseReason(String amount) {
    return 'Enter the passphrase to make a payment code for $amount.';
  }

  @override
  String get settingsBiometricsPassphraseReason =>
      'Enter the passphrase to turn on biometric unlock.';

  @override
  String get settingsDeletePassphraseReason =>
      'Enter the passphrase to delete this wallet.';

  @override
  String sendFilePassphraseReason(String amount) {
    return 'Enter the passphrase to make a payment file for $amount.';
  }

  @override
  String get passphraseSetTitle => 'Set a passphrase';

  @override
  String get deskSetReportFullDetails => 'Include full details';

  @override
  String get deskSetReportPartFullDetails => 'Full details';

  @override
  String get deskSetReportFullDetailsInfo =>
      'Sends the app\'s full log instead of the shorter one. Addresses stay shortened and amounts go as ranges; recovery phrases, keys and passwords are removed. Check the preview before sending.';

  @override
  String get deskOutNoteWaitingRecipient => 'waiting for the recipient';

  @override
  String get deskSlotNotPosted => 'Payment not posted';

  @override
  String get txOtherWalletMore => 'Not your device?';

  @override
  String get finalizeNotPostedHelp => 'Paying from Kill switch';

  @override
  String get deskActSearchHintFull => 'Note, contact, address or amount';

  @override
  String deskSendHintNeedsMethod(String method) {
    return 'Review needs $method';
  }

  @override
  String get deskSetAboutVersionLabel => 'Version';

  @override
  String get deskSetAboutNodeLabel => 'Node';

  @override
  String deskTxNowConfirmedBlock(int confirmations, String block) {
    final intl.NumberFormat confirmationsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String confirmationsString = confirmationsNumberFormat.format(
      confirmations,
    );

    String _temp0 = intl.Intl.pluralLogic(
      confirmations,
      locale: localeName,
      other: 'Confirmed, $confirmationsString confirmations · block $block.',
      one: 'Confirmed, $confirmationsString confirmation · block $block.',
    );
    return '$_temp0';
  }

  @override
  String deskKitNoAnswerSince(String time) {
    return 'No answer since $time';
  }

  @override
  String get deskKitMoreInHelp => 'More in Help';

  @override
  String txDeviceStatusMadeOn(String device) {
    return 'Made on $device.';
  }

  @override
  String txDeviceStatusHeld(String device) {
    return '$device is making this payment. The amount is set aside here until it is done.';
  }

  @override
  String get undercoverTitle => 'Tor only';

  @override
  String get undercoverHelp =>
      'Tor only, from the first connection. Every connection goes through Tor; starting takes longer.\n\nNothing has connected yet. Same as Connection mode › Tor only; it can be turned off later in Settings › Network & privacy.';

  @override
  String get torWaitTitle => 'Connecting through Tor';

  @override
  String get torWaitLead =>
      'The first connection through Tor can take a minute.';

  @override
  String get torWaitBusy => 'Building the circuit…';

  @override
  String get torWaitBlocked =>
      'If Tor is blocked where you are, the wallet cannot connect until Tor only is turned off.';

  @override
  String get torWaitOff => 'Turn Tor only off';

  @override
  String get torWaitOffDone => 'Tor only is off. Connecting directly.';

  @override
  String get payArriving => 'Arriving';

  @override
  String payConfirming(int count, int target) {
    return 'Confirming $count of $target';
  }

  @override
  String payConfirmingOf(int count, int target) {
    return 'Confirming $count of $target';
  }

  @override
  String paySigned(String name) {
    return '$name signed';
  }

  @override
  String payArrivalFrom(String amount, String name) {
    return '$amount from $name';
  }

  @override
  String get payOpen => 'Open';

  @override
  String get payStarted => 'Started';

  @override
  String get payCopyDetails => 'Copy details';

  @override
  String statusTip(String name, String state) {
    return '$name · $state';
  }

  @override
  String get statusStateBehind => 'Behind';

  @override
  String get statusOpensDetails => 'Shows details';

  @override
  String get statusNotChecked => 'Not checked yet';

  @override
  String get statusBoxListening => 'Connected · listening for payments';

  @override
  String get statusBoxNotReachable => 'Not reachable · keeps trying';

  @override
  String statusSwitchedNotice(String name) {
    return 'Now on $name. The new address is ready.';
  }

  @override
  String get statusShowNewAddress => 'Show new address';

  @override
  String statusPairNotice(String name) {
    return '$name wants to pair with this wallet.';
  }

  @override
  String statusQuietArriving(String amount) {
    return '+$amount arriving';
  }

  @override
  String get payPosted => 'Posted';

  @override
  String get deskUndercoverAbout => 'About Tor only';

  @override
  String get deskSendNothingLeaves =>
      'Nothing leaves until you press Send. After that it cannot be taken back.';

  @override
  String deskPayOnItsWayTo(String name) {
    return 'On its way to $name';
  }

  @override
  String deskPayArrivingFrom(String name) {
    return 'Arriving from $name';
  }

  @override
  String deskPayStartedAt(String amount, String time) {
    return '$amount EPIC · started $time';
  }

  @override
  String get deskPayTileConfirming => 'Still confirming';

  @override
  String get deskPayTileMining => 'Fresh from mining';

  @override
  String get deskPayTileAwaiting => 'Awaiting answer';

  @override
  String get deskPayTileLocked => 'Set aside for sends';

  @override
  String get deskPayMaturing => 'Fresh from mining, not spendable yet';

  @override
  String get deskStatusFailover => 'Switch node automatically';

  @override
  String get deskStatusOn => 'On';

  @override
  String get deskStatusHeight => 'Height';

  @override
  String get deskStatusVersion => 'Version';

  @override
  String get deskStatusRecheckHint =>
      'If an amount looks wrong, the wallet reads the chain again.';

  @override
  String get deskLastSessionFroze =>
      'The app stopped responding last time. Send the log?';

  @override
  String get deskLastSessionClosed =>
      'The app closed unexpectedly last time. Send the log?';

  @override
  String get deskLastSessionSend => 'Send';

  @override
  String get deskLastSessionNotNow => 'Not now';

  @override
  String get deskLastSessionReportFroze => 'The app stopped responding.';

  @override
  String get deskLastSessionReportClosed => 'The app closed unexpectedly.';

  @override
  String get deskLastSessionAttached => 'With the log of the last session.';

  @override
  String get deskNodeEtaCalculating => 'Calculating time left…';

  @override
  String deskNodeEtaLeft(String time) {
    return 'about $time left';
  }

  @override
  String get deskNodeEtaMinute => 'a minute';

  @override
  String deskNodeEtaMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String deskNodeEtaHours(int hours) {
    return '$hours h';
  }

  @override
  String deskNodeEtaHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String deskNodeSwitchConnecting(String host) {
    return 'Connecting to $host…';
  }

  @override
  String get deskNodeSwitchStarting => 'Starting the local node…';

  @override
  String get deskNodeSwitchStopping => 'Stopping the local node…';

  @override
  String get deskNodeSwitchStoppingWord => 'Stopping';

  @override
  String get deskOnbFailedTitle => 'Not finished';

  @override
  String deskOnbRestoreBadWords(String positions) {
    return 'Words $positions are not in the word list.';
  }

  @override
  String get deskPayOnEpicbox => 'On Epicbox';

  @override
  String get deskRailReceivingInternet => 'Receiving · internet';

  @override
  String get deskRailReceivingLocal => 'Receiving · local';

  @override
  String get deskOnbImportFoundLead => 'Continue to choose the wallets to add.';

  @override
  String get deskOnbForgotFailedTitle => 'Password not changed';

  @override
  String get deskOnbForgotFailedLead =>
      'The current password still opens the wallet.';

  @override
  String get deskSetHelpSupportHead => 'Support';

  @override
  String deskKitPasswordRule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters or more',
      one: '$count character or more',
    );
    return '$_temp0';
  }

  @override
  String trustLineNotHeard(Object name, Object date) {
    return 'Not heard from $name’s wallet since $date.';
  }

  @override
  String get mailboxNotAnswered => 'Not answered yet';

  @override
  String get mailboxNotPickedUp => 'Not picked up';

  @override
  String mailboxNeverPickedUp(Object name) {
    return '$name’s wallet never picked this up.';
  }

  @override
  String get mailboxResendTitle =>
      'Cancel and send to the public Epicbox address';

  @override
  String get mailboxResendTitleShort => 'Cancel and send to the public address';

  @override
  String mailboxResendBody(Object name) {
    return 'The waiting payment is cancelled and the same amount goes to $name’s public Epicbox address as an ordinary payment. Two rows stay in Activity.';
  }

  @override
  String get mailboxResendAction => 'Cancel and send';

  @override
  String get mailboxKeepWaiting => 'Keep waiting';

  @override
  String get mailboxResent =>
      'Cancelled and sent to the public Epicbox address.';

  @override
  String get torRelayCaption =>
      'With Tor on, the connection to the Epicbox server goes through Tor.';

  @override
  String get inviteLinkUnreadable => 'This link cannot be opened.';

  @override
  String inviteLinkNoHandler(String feature) {
    return '$feature is off or not available in this wallet.';
  }

  @override
  String get linkShowMine => 'Show QR code';

  @override
  String get linkPasteAnother => 'Paste another invite';

  @override
  String linkLinkingWith(String name) {
    return 'Linking with $name…';
  }

  @override
  String linkLinkingSame(String name) {
    return '$name shows the same four pictures. Nothing to tap.';
  }

  @override
  String linkFailFull(String name) {
    return '$name is linked to another device already. Remove that one on $name first.';
  }

  @override
  String get linkFailUpdate =>
      'The other device has a newer app. Update this one, then try again.';

  @override
  String linkFailUpdateOther(String name) {
    return '$name has an older app. Update it, then try again.';
  }

  @override
  String linkReplaceTitle(String name) {
    return 'Replace $name?';
  }

  @override
  String linkReplaceBody(String name) {
    return 'A new device asked to link. Only one can be linked, so $name would be removed.';
  }

  @override
  String get linkReplace => 'Replace';

  @override
  String linkKeep(String name) {
    return 'Keep $name';
  }

  @override
  String devicesUpdateOther(String name) {
    return 'Update the app on $name so both devices keep showing every payment.';
  }

  @override
  String devicesOffline(String name) {
    return 'Node only or Kill switch is on: $name does not see this device’s payments.';
  }

  @override
  String get devicesAbout => 'About the linked device';

  @override
  String offerLinkThird(String name) {
    return '$name has no record of this payment. A third device has this wallet. Only two can be linked.';
  }

  @override
  String devicesForwardedInvoice(String name) {
    return '$name received a request to pay. Pay it there.';
  }

  @override
  String get linkConfirmInvite =>
      'Link this device with the one that sent the invite?';

  @override
  String get pairYourCode => 'This wallet’s invite';

  @override
  String get pairCodeCaption =>
      'Have the other wallet scan the QR, or send the invite.';

  @override
  String pairCodeCaptionFor(String name) {
    return 'Let $name scan the QR, or send the invite.';
  }

  @override
  String pairSeenAsLine(String name) {
    return 'Shown as $name';
  }

  @override
  String get pairChange => 'Change';

  @override
  String get pairSeenAsField => 'Shown to contacts as';

  @override
  String get pairCopyLink => 'Copy invite';

  @override
  String get pairHaveTheirCode => 'Have an invite?';

  @override
  String pairHaveNamesCode(String name) {
    return 'Have $name’s invite?';
  }

  @override
  String get pairScan => 'Scan QR code';

  @override
  String get pairPasteField => 'Paste the invite';

  @override
  String get pairNotACode => 'Not a pairing invite.';

  @override
  String get pairWaitingAnswer => 'Waiting for the answer…';

  @override
  String pairAnsweredFinishing(String name) {
    return '$name answered the invite. Waiting for $name’s wallet to finish.';
  }

  @override
  String get pairFinishCodeTitle => 'Confirmation';

  @override
  String pairFinishCodeBody(String name) {
    return 'Send this to $name. The words check opens when that wallet reads it.';
  }

  @override
  String get pairYourAnswerBody =>
      'Send it back the way the invite came. Then paste what comes back.';

  @override
  String get pairPasteFinishField => 'Paste the confirmation';

  @override
  String pairPairingWith(String name) {
    return 'Pairing with $name…';
  }

  @override
  String pairWaitingFor(String name) {
    return 'Waiting for $name’s wallet';
  }

  @override
  String get pairAnsweredNotHeard => 'Answered the invite · not heard yet';

  @override
  String pairNotChecked(String name) {
    return '$name has not checked yet';
  }

  @override
  String get pairIsService => 'Automated service.';

  @override
  String pairConfirmedToo(String name) {
    return '$name confirmed too.';
  }

  @override
  String get pairEndedShort => 'Pairing ended';

  @override
  String get pairEndedMismatch => 'You reported the words do not match.';

  @override
  String pairEndedPeerMismatch(String name) {
    return '$name reported the words do not match.';
  }

  @override
  String pairEndedNeverFinished(String name) {
    return '$name’s wallet never finished.';
  }

  @override
  String get pairEndedRowPeerMismatch => 'Reported the words do not match.';

  @override
  String get pairEndedRowNeverFinished => 'Its wallet never finished.';

  @override
  String get pairEndedRowUnpaired => 'Removed the pairing.';

  @override
  String pairNoAnswerFrom(String name) {
    return 'No answer from $name’s wallet';
  }

  @override
  String get pairAgain => 'Pair again';

  @override
  String get pairAddressNotConfirmed => 'Address not confirmed by pairing.';

  @override
  String get pairHeldSend => 'Waiting for recipient';

  @override
  String pairProvesOther(String name) {
    return '$name’s wallet proves another address';
  }

  @override
  String get pairUpdateAddress => 'Update the contact’s address';

  @override
  String get pairDetach => 'Detach';

  @override
  String get pairCheckWords => 'Check the words';

  @override
  String pairPairedWith(String name) {
    return 'Paired with $name.';
  }

  @override
  String get pairEndedNotice =>
      'The pairing ended. Pair again with a fresh invite.';

  @override
  String get pairOtherWalletTitle => 'This answer came from another wallet.';

  @override
  String get pairOtherWalletBody => 'Nothing was stored.';

  @override
  String get pairKindDiffersTitle => 'This answer does not match the invite.';

  @override
  String get pairKindDiffersBody =>
      'It names another kind of contact than the invite. Nothing was stored. Pair again.';

  @override
  String pairInProgressTitle(String name) {
    return 'A pairing with $name is under way.';
  }

  @override
  String pairCrossedTitle(String name) {
    return '$name’s wallet also started a pairing. Waiting for its answer.';
  }

  @override
  String get pairEndedBody =>
      'Nothing new goes through it. Remove it, or pair again with a fresh invite.';

  @override
  String get pairWaitingSendBody => 'Send by Epicbox instead.';

  @override
  String get pairNotFoundTitle => 'No pairing matches this.';

  @override
  String get trustWaiting => 'Waiting';

  @override
  String get trustEnded => 'Ended';

  @override
  String get trustNotAnswering => 'Not answering';

  @override
  String get contactNotAnsweringBody =>
      'Invoices and payments may not reach this contact.';

  @override
  String get pairCancelPairingTitle => 'Cancel this pairing?';

  @override
  String pairCancelPairingBody(String name) {
    return '$name’s wallet is told if it answers late. Nothing is kept.';
  }

  @override
  String get pairCancelPairing => 'Cancel pairing';

  @override
  String get helpPairRouteTitle => 'Payments after pairing';

  @override
  String helpPairRouteShort(String paired) {
    return 'A paired contact can be paid with the option $paired or at the public Epicbox address.';
  }

  @override
  String helpPairRouteP1(String paired) {
    return 'Once paired, a contact gets two options on [[Send]]: **$paired** and **Public address**. It starts on **$paired**, and the payment is sealed: only that contact can read it.';
  }

  @override
  String get helpPairRouteP2 =>
      'Paired payments go through mailboxes. Pairing suggests a server; the wallet accepts it only if it is already in the server list, and asks otherwise. To the server, a paired payment is an encrypted message like any other.';

  @override
  String helpPairRouteP3(String paired) {
    return 'The option **$paired** uses separate keys, and its address is not shown. Only a paired contact can send you an invoice.';
  }

  @override
  String helpPairRouteP4(String paired) {
    return '**Public address** is chosen instead when: the contact last answered from another wallet app; nothing has been heard from the contact in a long while; a payment with **$paired** went unanswered; or the contact’s server is down. A payment that stays unanswered shows **Cancel and send to the public Epicbox address**. The wallet asks first.';
  }

  @override
  String get helpPairRouteP5 =>
      '**Seal payment files** on the contact page encrypts files sent to that contact. It covers files only; it does not change the address. A contact paired by invite or QR has no public Epicbox address unless you add one in [[Contacts]].';

  @override
  String get helpPairTwoWaysTitle => 'Two ways to pair';

  @override
  String get helpPairTwoWaysShort => 'A request to a contact, or an invite.';

  @override
  String get helpPairTwoWaysP1 =>
      '**Pair with a contact.** On a contact you have paid or been paid by over Epicbox, Pair sends a request to that address. The contact’s wallet shows it when open; one tap answers. Both wallets end Verified without comparing check words: the request and the answer each prove the address already in the other’s Contacts.';

  @override
  String get helpPairTwoWaysP2 =>
      '**Pair by invite.** Contacts › Pair shows this wallet’s invite, good for 7 days. The other wallet scans it or opens the link; both finish through a mailbox and then compare the four check words. With Node only on either side, the same screen carries the answer and the confirmation by hand: Share and Paste.';

  @override
  String get helpPairTwoWaysP3 =>
      'A request is sent only to a wallet that has shown it runs BT Wallet: a marked payment between the two addresses within the last 30 days. For anyone else, Pair shows this wallet’s invite.';

  @override
  String get helpPairWhyTitle2 => 'Why check the words';

  @override
  String get helpPairWhyShort2 => 'Compare them in person, by voice or video.';

  @override
  String get helpPairWhyP1b =>
      'After pairing by invite, both wallets show the same four pictures and names. Compare them in person, by voice or on a video call, never in the chat the invite came through: whoever could change the invite could also change that chat.';

  @override
  String get helpPairWhyP2b =>
      '**They match** marks the contact Verified; the other wallet learns of it and shows “confirmed too”. **They do not match** ends the pairing on both sides and nothing sent through it is finished. Choosing it by mistake ends it too: pair again with a fresh invite.';

  @override
  String get helpPairWhyP3b =>
      'Verified means the contact is the wallet behind the address in Contacts. After a request between two contacts, it is set without check words, because the request and the answer each proved that address.';

  @override
  String get helpPairWhyP4b =>
      '“Proven” means a payment marked by both wallets has passed between the two Epicbox addresses within 30 days. A contact answered by another wallet app since then is not proven until the next marked payment.';

  @override
  String get pairStandingFootnote =>
      'Good for 7 days. A new invite appears when this one is used.';

  @override
  String get storeEncrypting => 'Encrypting wallet records…';

  @override
  String get storeRecordsPlain =>
      'Wallet records stay unencrypted for now. The app tries again next time.';

  @override
  String get errorStoreWrongKey =>
      'This wallet’s records could not be opened with this phrase. Nothing was changed.';

  @override
  String get contactsClosedTitle => 'Address book closed';

  @override
  String get contactsClosedText =>
      'It opens once a wallet that uses it is unlocked.';

  @override
  String get pairSeenAsHint => 'Optional';

  @override
  String devicesNameWithCode(String name, String code) {
    return '$name $code';
  }

  @override
  String get deskSetDlgRemoveUnlockHintSecurity =>
      'To delete its files as well, unlock this wallet and use Delete wallet under Settings › Wallet.';

  @override
  String get deskRecvHttpTorHintNet =>
      'Turn on Link · Tor in Settings › Transactions for a Tor address instead.';

  @override
  String get deskRecvTorIntroNet =>
      'Straight from another wallet over Tor while this one is open. Link · Tor is set in Settings › Transactions.';

  @override
  String get deskRailOpenNetworkPrivacy => 'Open Network & privacy';

  @override
  String get deskSetSearchHint => 'Search settings';

  @override
  String get deskSetSearchKeyHint => 'Ctrl K';

  @override
  String get deskSetSearchClear => 'Clear search';

  @override
  String deskSetSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String deskSetSearchFor(String query) {
    return 'for “$query”';
  }

  @override
  String get deskSetSearchKeysMove => 'move';

  @override
  String get deskSetSearchKeysGo => 'go to setting';

  @override
  String get deskSetSearchKeysClear => 'clear';

  @override
  String deskSetSearchMatches(String word) {
    return 'Matches “$word”';
  }

  @override
  String get deskSetSearchHelpTopics => 'Help topics';

  @override
  String get deskSetSearchHidden => 'Hidden here';

  @override
  String get deskSetSearchHiddenLine =>
      'Another view or an Advanced switch shows them';

  @override
  String get deskSetSearchTurnOn => 'Turn on';

  @override
  String get deskSetSearchOpen => 'Open';

  @override
  String get deskSetSearchRead => 'Read';

  @override
  String deskSetSearchNone(String query) {
    return 'No setting matches “$query”.';
  }

  @override
  String get deskSetSearchTry => 'Try';

  @override
  String get deskSetSearchTryWords => 'password,tor,seed,backup,fee,node,lock';

  @override
  String get deskSetSearchNoResults => 'No results';

  @override
  String get deskSetSearchResults => 'Search results';

  @override
  String deskSetSearchFeatGate(String feature) {
    return 'Advanced › $feature';
  }

  @override
  String deskSetSearchGateJoin(String first, String last) {
    return '$first and $last';
  }

  @override
  String deskSetSearchMore(int count, String gates) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more options · shown with $gates',
      one: '1 more option · shown with $gates',
    );
    return '$_temp0';
  }

  @override
  String deskSetSearchLess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hide the $count extra options',
      one: 'Hide the extra option',
    );
    return '$_temp0';
  }

  @override
  String deskSetSearchFeatApplied(String feature) {
    return 'Advanced › $feature: on';
  }

  @override
  String deskSetSearchFallbackFeat(String page, String feature) {
    return '$page shows with Advanced › $feature.';
  }

  @override
  String get deskSetSecWallet => 'Wallet';

  @override
  String get deskSetSecDevices => 'Linked devices';

  @override
  String get deskSetSecWallets => 'Wallets';

  @override
  String get deskSetSecFiles => 'Files & logs';

  @override
  String get deskSetNavApp => 'App';

  @override
  String get deskSetNavComputer => 'This computer';

  @override
  String get deskSetGrpBackup => 'Backup';

  @override
  String get deskSetGrpBalance => 'Balance';

  @override
  String get deskSetGrpRemove => 'Remove';

  @override
  String get deskSetGrpMethods => 'Methods';

  @override
  String get deskSetGrpSending => 'Sending';

  @override
  String get deskSetGrpReceiving => 'Receiving';

  @override
  String get deskSetGrpThisDevice => 'This device';

  @override
  String get deskSetGrpLinkedDevice => 'Linked device';

  @override
  String get deskSetGrpSync => 'Sharing';

  @override
  String get deskSetGrpConnection => 'Connection';

  @override
  String get deskSetGrpLocalNode => 'Node on this computer';

  @override
  String get deskSetGrpConnections => 'Connections';

  @override
  String get deskSetGrpServerStatus => 'Server status';

  @override
  String get deskSetGrpShowsMore => 'Shows more';

  @override
  String get deskSetGrpOnComputer => 'On this computer';

  @override
  String get deskSetGrpAddWallet => 'Add a wallet';

  @override
  String get deskSetGrpFolders => 'Folders';

  @override
  String get deskSetGrpLogs => 'Logs';

  @override
  String get deskSetGrpSupport => 'Support';

  @override
  String get deskSetGrpStartAgain => 'Start again';

  @override
  String get deskSetGrpLinks => 'Links';

  @override
  String get deskSetRowNameHint => 'Only shown in this app.';

  @override
  String get deskSetSynName => 'rename, wallet name, label';

  @override
  String get deskSetRowExportDataHint =>
      'History, contacts, invoices and settings in one encrypted file.';

  @override
  String get deskSetRowExportDataInfo =>
      'Only a wallet with this recovery phrase can open the file. The coins themselves are restored from the recovery phrase.';

  @override
  String get deskSetSynExportData => 'backup, save, history, contacts, file';

  @override
  String get deskSetRowImportDataHint =>
      'Brings back history, contacts, invoices and settings from an export.';

  @override
  String get deskSetSynImportData => 'restore, backup, history, load';

  @override
  String get deskSetRowExportCsvHint =>
      'A plain table for spreadsheets. Not encrypted.';

  @override
  String get deskSetSynExportCsv =>
      'csv, excel, spreadsheet, tax, history, report';

  @override
  String get deskSetRowRecheckGoHint =>
      'Reads the chain again for this wallet’s coins.';

  @override
  String get deskSetSynRecheckGo =>
      'rescan, scan, balance wrong, missing, resync, refresh, repair';

  @override
  String get deskSetRowDeleteWalletHint =>
      'Deletes its keys and database from this computer.';

  @override
  String get deskSetSynDeleteWallet => 'remove, erase, wipe';

  @override
  String get deskSetSynRecheckFrom => 'start, date, height, block';

  @override
  String get deskSetRowRecheckDropHint =>
      'Also cancels unconfirmed payments. A payment on its way may then fail.';

  @override
  String get deskSetSynRecheckDrop => 'unconfirmed, stuck, cancel, unlock';

  @override
  String get deskSetRowPhraseGoHint => 'The 24 words that restore this wallet.';

  @override
  String get deskSetSynPhraseGo =>
      'seed, mnemonic, words, backup, secret, restore, 24 words, private key';

  @override
  String get deskSetRowPasswordHint => 'Unlocks this wallet.';

  @override
  String get deskSetSynPassword =>
      'password, passphrase, change password, unlock, pin';

  @override
  String get deskSetRowRememberedHint =>
      'Opens without the password at start. Sends still ask for it.';

  @override
  String get deskSetSynRemembered =>
      'remember me, password, unlock, auto unlock, forget';

  @override
  String get deskSetRowAutolockHint =>
      'Locks after no key press or mouse movement. All wallets.';

  @override
  String get deskSetSynAutolock =>
      'lock, timeout, idle, inactivity, screen lock';

  @override
  String get deskSetRowEpicboxHint =>
      'Pay and get paid with legacy Epicbox addresses, through an Epicbox server.';

  @override
  String get deskSetSynEpicbox =>
      'relay, server, address, receive, send, method';

  @override
  String get deskSetSynEpicboxRecv => 'listen, incoming, receive';

  @override
  String get deskSetRowEpicboxServerHint => 'Part of this wallet’s address.';

  @override
  String get deskSetSynEpicboxServer => 'relay, server, host, address';

  @override
  String get deskSetSynEpicboxStart => 'startup, auto start';

  @override
  String get deskSetRowHttpHint =>
      'Wallet to wallet at a web address, while both are open. All wallets.';

  @override
  String get deskSetSynHttp => 'http, ip, port, direct, listener, method';

  @override
  String get deskSetSynHttpReach => 'internet, router, port forward, public';

  @override
  String get deskSetSynHttpPort => 'port, tcp';

  @override
  String get deskSetRowTorPayHint =>
      'Wallet to wallet at this wallet’s Tor address, while both are open. All wallets.';

  @override
  String get deskSetRowTorPayInfo =>
      'Tor runs only to send and receive payments at the Tor address. The node, prices and updates keep the setting under Network & privacy.';

  @override
  String get deskSetSynTorPay => 'tor, onion, hidden service, privacy, method';

  @override
  String get deskSetRowFileHint =>
      'By handing over a payment file. No network needed. All wallets.';

  @override
  String get deskSetSynFile =>
      'file, offline, slate, tx file, usb, method, manual';

  @override
  String get deskSetRowDefaultMethodHint =>
      'What Send opens with. All wallets.';

  @override
  String get deskSetSynDefaultMethod => 'send, method, default';

  @override
  String get deskSetRowStrategy => 'Outputs a payment spends';

  @override
  String get deskSetRowStrategyHint =>
      'Smallest covers the amount; All spends every output.';

  @override
  String get deskSetRowStrategyInfo => 'More outputs spent means a larger fee.';

  @override
  String get deskSetSynStrategy =>
      'fee, fees, strategy, coin selection, inputs, utxo, outputs';

  @override
  String get deskSetRowSplitChangeHint =>
      'Change comes back as up to 4 outputs when few are left.';

  @override
  String get deskSetRowSplitChangeInfo =>
      'Only when a payment would leave fewer than 3 spendable outputs and its change is at least 1 EPIC. Each extra output costs 0.004 EPIC.';

  @override
  String get deskSetSynSplitChange => 'fee, change, outputs, utxo, split';

  @override
  String get deskSetRowConfirmationsHint =>
      'Blocks a received payment waits before it can be spent.';

  @override
  String get deskSetSynConfirmations =>
      'confirm, blocks, spendable, locked, pending, wait';

  @override
  String get deskSetRowPairShopHint =>
      'A paired contact you allow can send this wallet invoices.';

  @override
  String get deskSetSynPairShop =>
      'pair, pairing, invoice, shop, exchange, merchant';

  @override
  String get deskSetRowTimeToPayHint => 'How long an invoice stays payable.';

  @override
  String get deskSetSynTimeToPay => 'invoice, expiry, expire, deadline';

  @override
  String get deskSetSynDeviceName => 'device name, rename';

  @override
  String get deskSetRowLinkDeviceHint =>
      'Use this wallet on two devices. Pay from either one; both show every payment.';

  @override
  String get deskSetRowLinkDeviceInfo =>
      'Both devices need the same wallet, set up with the same recovery phrase. One other device can be linked.';

  @override
  String get deskSetSynLinkDevice =>
      'link device, pair phone, second device, phone, sync, mobile, multi device';

  @override
  String get deskSetRowPauseSyncHint =>
      'For now, new payments do not show on the other device.';

  @override
  String get deskSetSynPauseSync => 'sync, pause, linked, sharing';

  @override
  String get deskSetSynTheme => 'dark mode, light mode, colour, color, night';

  @override
  String get deskSetSynLanguage =>
      'language, translation, locale, english, polski, deutsch';

  @override
  String get deskSetRowScaleHint => 'Text and controls, larger or smaller.';

  @override
  String get deskSetSynScale =>
      'zoom, size, font size, bigger, smaller, text size, dpi';

  @override
  String get deskSetRowHideAmountsHint =>
      'Dots in place of balances and amounts.';

  @override
  String get deskSetSynHideAmounts =>
      'privacy, hide balance, mask, screen share, stream';

  @override
  String get deskSetRowNodeServerHint =>
      'Reads the chain and sends this wallet’s transactions.';

  @override
  String get deskSetSynNodeServer => 'node, server, host, rpc, api, url';

  @override
  String get deskSetRowFailover => 'Switch node automatically';

  @override
  String get deskSetRowFailoverHint =>
      'When the node stops answering, use the next working one.';

  @override
  String get deskSetSynFailover => 'failover, fallback, auto';

  @override
  String get deskSetRowMyNodeHint =>
      'Asks the node itself for its state and offers owner access.';

  @override
  String get deskSetSynMyNode =>
      'own node, my node, self hosted, owner, api secret';

  @override
  String get deskSetRowLocalNode => 'Node on this computer';

  @override
  String get deskSetRowLocalNodeHint =>
      'Runs its own node here. Several gigabytes of disk.';

  @override
  String get deskSetSynLocalNode =>
      'local node, built-in node, full node, run a node, sync chain';

  @override
  String get deskSetRowLocalStartHint =>
      'Keeps the node syncing while the app is open.';

  @override
  String get deskSetSynLocalStart => 'startup, local node';

  @override
  String get deskSetRowNetMode => 'Connection mode';

  @override
  String get deskSetSynNetMode =>
      'tor only, undercover, offline, kill switch, node only, vpn, ip, privacy, airplane';

  @override
  String get deskSetRowStatusSiteHint =>
      'Shows which nodes and Epicbox servers are online.';

  @override
  String get deskSetSynStatusSite => 'status, health, uptime, monitor';

  @override
  String get deskSetRowAdvOutputsHint =>
      'The Outputs page: the coins the balance is made of.';

  @override
  String get deskSetSynAdvOutputs => 'utxo, coins, outputs, split, consolidate';

  @override
  String get deskSetRowAdvTechHint =>
      'Kernel, slate ID and commitments on every transaction.';

  @override
  String get deskSetSynAdvTech => 'kernel, slate, commitment, tx id, details';

  @override
  String get deskSetRowAdvSendoptsHint =>
      'Outputs and change choices on Send and under Transactions.';

  @override
  String get deskSetSynAdvSendopts => 'fee, coin control, outputs, change';

  @override
  String get deskSetRowAdvServersHint =>
      'Hosts, latency, version and height in server lists.';

  @override
  String get deskSetSynAdvServers => 'latency, ping, height, version, host';

  @override
  String get deskSetRowAdvHeightHint =>
      'Where to start and Delete unconfirmed on Recheck balance.';

  @override
  String get deskSetSynAdvHeight => 'rescan, height, block';

  @override
  String get deskSetRowAdvLocalHint =>
      'Running a node on this computer, under Node.';

  @override
  String get deskSetSynAdvLocal => 'full node, local node';

  @override
  String get deskSetRowAdvLogsHint =>
      'Log level and log files under Files & logs.';

  @override
  String get deskSetSynAdvLogs => 'log, debug, diagnostics';

  @override
  String get deskSetRowWalletRows => 'Wallet list';

  @override
  String get deskSetRowWalletRowsHint =>
      'The wallets on this computer; open or remove one.';

  @override
  String get deskSetSynWalletRows =>
      'wallets, switch wallet, other wallet, list';

  @override
  String get deskSetRowCreateWalletHint =>
      'A new wallet with a new recovery phrase.';

  @override
  String get deskSetSynCreateWallet => 'new wallet, add wallet';

  @override
  String get deskSetRowImportWalletsHint =>
      'From an older Epic Wallet or a folder.';

  @override
  String get deskSetSynImportWallets =>
      'migrate, old wallet, electron, gui wallet, folder';

  @override
  String get deskSetRowRestoreWalletHint => 'From the 24-word recovery phrase.';

  @override
  String get deskSetSynRestoreWallet => 'seed, recover, restore, mnemonic';

  @override
  String get deskSetRowWalletFolderHint => 'This wallet’s keys and database.';

  @override
  String get deskSetSynWalletFolder =>
      'data folder, directory, path, files, location';

  @override
  String get deskSetRowAppFilesHint => 'settings.toml and the log.';

  @override
  String get deskSetSynAppFiles =>
      'settings file, settings.toml, config, toml, directory';

  @override
  String get deskSetRowLogLevelHint =>
      'Detailed keeps more lines; reports leave addresses out.';

  @override
  String get deskSetSynLogLevel => 'log, debug, verbose';

  @override
  String get deskSetRowLogFilesHint =>
      'Clear the log files or open the folder.';

  @override
  String get deskSetSynLogFiles => 'log, clear logs, delete logs';

  @override
  String get deskSetRowReportHint =>
      'Describe what went wrong; the cleaned app log can go with it.';

  @override
  String get deskSetSynReport => 'bug, issue, support, crash, error report';

  @override
  String get deskSetSynTour => 'tour, tutorial, intro, onboarding, guide';

  @override
  String get deskSetRowSetup => 'Run setup again';

  @override
  String get deskSetRowSetupHint => 'Node and receiving, step by step.';

  @override
  String get deskSetSynSetup => 'setup, wizard, assistant, reconfigure';

  @override
  String get deskSetRowUpdatesHint => 'Checks for a new version.';

  @override
  String get deskSetSynUpdates =>
      'update, upgrade, new version, download, release';

  @override
  String get deskSetRowWebsite => 'Website';

  @override
  String get deskSetSynWebsite => 'website, site, web, epic cash';

  @override
  String get deskSetSynSource => 'github, code, open source, repository';

  @override
  String get deskSetSynPrivacyPolicy => 'privacy, policy, gdpr, data';

  @override
  String get deskSetAcctBackup => 'Backup';

  @override
  String get deskSetAcctBalance => 'Balance';

  @override
  String get deskSetAcctRemove => 'Remove';

  @override
  String get deskSetFrameBack => 'Wallet';

  @override
  String get deskSetFrameBackTip => 'Back to the wallet (Esc)';

  @override
  String deskSetFrameBackTo(String page) {
    return 'Back to $page';
  }

  @override
  String get deskSetFrameEscKey => 'Esc';

  @override
  String get deskSetFrameEscHint => 'back to the wallet';

  @override
  String get deskSetFrameExperiment => 'Experiment';

  @override
  String get deskSetHelpReportButton => 'Report…';

  @override
  String get deskSetHelpSetupAgain => 'Run setup again';

  @override
  String get deskSetHelpSetupHint => 'Node and receiving, step by step.';

  @override
  String get deskSetHelpStartAgain => 'Start again';

  @override
  String get deskSetHelpTourStart => 'Start tour';

  @override
  String get deskSetFilesFolders => 'Folders';

  @override
  String get deskSetNodeConnection => 'Connection';

  @override
  String get deskSetNodeFailover => 'Switch node automatically';

  @override
  String get deskSetNodeStatus => 'Status';

  @override
  String get deskSetPrivTorAll => 'Tor for all connections';

  @override
  String get deskSetPrivServerStatus => 'Server status';

  @override
  String get deskSetPrivMode => 'Connection mode';

  @override
  String get deskSetTxSending => 'Sending';

  @override
  String get deskSetTxTorPayHint =>
      'Tor runs only to send and receive payments at the Tor address. The node, prices and updates keep the setting under Network & privacy. All wallets.';

  @override
  String get deskSetWalletsOnComputer => 'On this computer';

  @override
  String get deskSetSearchKeyEnter => 'Enter';

  @override
  String get deskSetSearchKeyEsc => 'Esc';

  @override
  String get deskTorPayOff => 'Off';

  @override
  String get deskTorPayStarting => 'Starting Tor · for payments only';

  @override
  String get deskTorPayReady => 'Receiving';

  @override
  String deskTorPayBlockedNodeOnly(String mode) {
    return 'Off in $mode: only the node connects.';
  }

  @override
  String deskTorPayBlockedKill(String mode) {
    return 'Off in $mode: nothing connects.';
  }

  @override
  String get deskTorPayFailed => 'Tor did not connect.';

  @override
  String deskTorPayFailedWhy(String problem) {
    return 'Tor did not connect: $problem.';
  }

  @override
  String get deskTorPayRestOn =>
      'Tor for every connection: on (Network & privacy).';

  @override
  String get deskTorPayRestOff =>
      'Tor for every connection: off (Network & privacy).';

  @override
  String get deskRailTorForPayments => 'For payments';

  @override
  String get deskBarKeySearch => 'Home field; in Settings, its search';

  @override
  String get deskBarKeySearchHere => 'Search, while in Settings';

  @override
  String get deskHttpLocalTitle => 'Local network';

  @override
  String get deskHttpLocalSwitch => 'Receive on the local network';

  @override
  String get deskHttpPublicTitle => 'Internet';

  @override
  String deskHttpPublicNote(String port) {
    return 'For wallets on the internet. The router must forward port $port to this computer.';
  }

  @override
  String deskKitMethodHttpNotReachable(String port) {
    return 'local network only. To be paid from the internet, the router must forward port $port to this computer.';
  }

  @override
  String get sendRouteLinkHttps => 'Link · HTTPS';

  @override
  String get sendRouteThisPhone => 'This device';

  @override
  String get sendRouteThisComputer => 'This computer';

  @override
  String get sendRouteYourNetwork => 'Local network';

  @override
  String get sendRouteOverTor => 'Over Tor';

  @override
  String get sendRouteTorStarts => 'Tor starts when you send.';

  @override
  String get sendRouteChange => 'Change';

  @override
  String sendRouteAddressesOf(String name) {
    return '$name’s addresses';
  }

  @override
  String sendRouteSemantics(String method, String host) {
    return 'Sends by $method to $host';
  }

  @override
  String get sendHeldKillSwitch => 'Kill switch is on. Nothing connects.';

  @override
  String get sendHeldNodeOnly => 'Node only is on. Only the node connects.';

  @override
  String get sendHeldTorOnly =>
      'Tor only is on. Plain http:// cannot go over Tor.';

  @override
  String get sendHeldTorOn => 'Tor is on. Plain http:// cannot go over Tor.';

  @override
  String get sendHeldFixKillSwitch => 'Turn off Kill switch';

  @override
  String get sendHeldFixNodeOnly => 'Turn off Node only';

  @override
  String get sendHeldFixTorOnly => 'Turn off Tor only';

  @override
  String get sendHeldByKillSwitch => 'Off while Kill switch is on';

  @override
  String get sendHeldByNodeOnly => 'Off while Node only is on';

  @override
  String get sendHeldByTorOnly => 'Off while Tor only is on';

  @override
  String get sendHeldWhileTorOn => 'Off while Tor is on';

  @override
  String get sendHeldModeNormal => 'Connection mode: All connections.';

  @override
  String get sendHeldTorIsOff => 'Tor is off.';

  @override
  String get sendNoAddress => 'No address?';

  @override
  String get sendWithoutConnection => 'Without a connection:';

  @override
  String get sendPayInPerson => 'Pay in person';

  @override
  String get sendPayByFile => 'Pay with a file';

  @override
  String get sendIsSlateText => 'This is a payment text, not an address.';

  @override
  String get sendOpenSlateText => 'Open it';

  @override
  String get sendSendsTo => 'Sends to';

  @override
  String get sendProblemNotAddress =>
      'Not an address, and no contact has this name.';

  @override
  String get sendProblemOtherScheme => 'Not an address this wallet can pay.';

  @override
  String get sendProblemIncomplete => 'This address looks incomplete.';

  @override
  String get sendProblemOnion =>
      'This is not a complete Tor address. Copy it again from the recipient.';

  @override
  String get sendProblemPort => 'The port must be 1 to 65535.';

  @override
  String get sendProblemCredentials =>
      'An address with a user name in it cannot be paid.';

  @override
  String get sendProblemCharacters =>
      'This address has characters an address cannot have.';

  @override
  String get sendProblemTooLong => 'This address is too long.';

  @override
  String get sendProblemOwn => 'This is this wallet’s own address.';

  @override
  String get sendReachChecking => 'Checking…';

  @override
  String sendReachNone(String host) {
    return 'No wallet answers at $host.';
  }

  @override
  String sendReachNotWallet(String host) {
    return '$host answers, but not as an Epic wallet.';
  }

  @override
  String get sendReachTheirOnion => 'the recipient’s Tor address';

  @override
  String get sendReachOpenFirst =>
      'The recipient’s wallet has to be open to receive.';

  @override
  String get sendReachCheckAddress => 'Check the address with the recipient.';

  @override
  String get sendReachTryAgain => 'Try again';

  @override
  String get sendFactVia => 'Via';

  @override
  String get sendFactHost => 'Host';

  @override
  String get sendFactConnection => 'Connection';

  @override
  String get sendFactNotEncrypted => 'Not encrypted · http://';

  @override
  String get sendFactTor => 'Tor';

  @override
  String get sendFactTorStarts => 'Starts when you send';

  @override
  String get sendFactOffline => 'The recipient’s wallet can be offline.';

  @override
  String get sendFactOnline => 'The recipient’s wallet has to be open.';

  @override
  String get deskTfOpenTitle => 'Open payment files';

  @override
  String get deskTfOpenText =>
      'Choose one file or several. The wallet reads each one and signs, finishes or posts it.';

  @override
  String get deskTfPickTitle => 'Payment files';

  @override
  String get deskTfResults => 'Files opened';

  @override
  String get deskTfWorking => 'Working on it…';

  @override
  String deskTfSigned(String path) {
    return 'Signed. Response saved to $path';
  }

  @override
  String get deskTfAlreadyPosted => 'Already posted';

  @override
  String deskTfInvoice(String amount) {
    return 'An invoice for $amount. Review it to pay.';
  }

  @override
  String get deskTfReview => 'Review';

  @override
  String get deskTfCreate => 'Create a payment file';

  @override
  String get deskTfDropHint => 'Or drop the files here.';

  @override
  String get deskSaToAddress => 'Send to an address';

  @override
  String deskSaToContactSem(String name) {
    return 'To $name';
  }

  @override
  String get netModesTitle => 'Connection modes';

  @override
  String get netModesAbout => 'About connection modes';

  @override
  String get netModesGroup => 'Connection mode';

  @override
  String get netModesTag => '[NET]';

  @override
  String get netModesTopology => 'Topology';

  @override
  String get netModesDevice => 'Device';

  @override
  String get netModesDeviceSub => 'this wallet';

  @override
  String get netModesTorSub => 'built in';

  @override
  String get netModesEpicboxSub => 'server';

  @override
  String get netModesNode => 'Node';

  @override
  String get netModesNodeSub => 'node in use';

  @override
  String get netModesNetwork => 'Network';

  @override
  String get netModesNetworkSub => 'peers';

  @override
  String get netModesPostElsewhere => 'Post elsewhere';

  @override
  String get netModesLeaves => 'Leaves the device';

  @override
  String get netModesDirect => 'Direct';

  @override
  String get netModesViaTor => 'Via Tor';

  @override
  String get netModesOptional => 'Optional';

  @override
  String get netModesAllTraffic => 'All traffic';

  @override
  String get netModesOff => 'Off';

  @override
  String get netModesYes => 'Yes';

  @override
  String get netModesNo => 'No';

  @override
  String get netModesDescStandard =>
      'Connects directly to the node, mailboxes, Epicbox and the services you use. With Tor on, payments go through Tor.';

  @override
  String get netModesDescNodeOnly =>
      'Only the node in use connects, over Tor while Tor is on. Mailboxes, Epicbox, Link, linked devices, price and update checks are off.';

  @override
  String get netModesDescNodeOnlyNoTor =>
      'Only the node in use connects. Mailboxes, Epicbox, Link, linked devices, price and update checks are off.';

  @override
  String get netModesDescKillSwitch =>
      'Nothing connects, not even the node. Payments are made and finished offline, then posted from a device that is online.';

  @override
  String netModesLiveLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count live links',
      one: '1 live link',
    );
    return '$_temp0';
  }

  @override
  String netModesDiagramLabel(String mode, String description) {
    return 'Network topology, $mode mode: $description';
  }

  @override
  String get netModesModeTag => '[Mode]';

  @override
  String get deskOldAppTitle => 'Old app found';

  @override
  String deskOldAppBody(String app, String folder) {
    return '$app is still in $folder.';
  }

  @override
  String get deskOldAppTrash => 'Move to Bin';

  @override
  String get deskOldAppKeep => 'Keep';

  @override
  String deskOldAppTrashed(String app) {
    return '$app moved to Bin';
  }

  @override
  String deskOldAppNotTrashed(String app) {
    return '$app could not be moved to Bin';
  }

  @override
  String deskOvInflightMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more payments under way',
      one: '$count more payment under way',
    );
    return '$_temp0';
  }

  @override
  String get deskOvInflightView => 'View';

  @override
  String get deskNoTorSetSynNetMode =>
      'offline, kill switch, node only, vpn, ip, privacy, airplane';

  @override
  String get deskNoTorSetSearchTryWords =>
      'password,privacy,seed,backup,fee,node,lock';

  @override
  String get deskKitReachDismiss => 'Dismiss';

  @override
  String deskErrKeyMissing(String name) {
    return 'The files of $name are on this computer, but the key that opens them is missing from secure storage (the keychain on a Mac). Enter the wallet’s recovery phrase to open it again; its history stays.';
  }

  @override
  String get deskOnbUnlockUsePhrase => 'Enter recovery phrase';

  @override
  String get pairSeenAsNone => 'No name shown';

  @override
  String get pairSeenAsAdd => 'Add name';

  @override
  String get pairSeenAsOptional => 'Leave empty to pair without a name.';

  @override
  String get pairUnnamed => 'Unnamed wallet';

  @override
  String pairDefaultLabel(int n) {
    return 'Contact $n';
  }

  @override
  String deskSendErrOwnNamed(String wallet) {
    return 'This is “$wallet”, the wallet open now. To pay it, open another wallet first.';
  }

  @override
  String get deskConLabelTitle => 'Label';

  @override
  String get deskConLabelWallet => 'Just a wallet';

  @override
  String get deskConLabelExchange => 'Exchange';

  @override
  String get deskConLabelVendor => 'Vendor';

  @override
  String get deskConLabelService => 'Service';

  @override
  String get deskConLabelDefault => 'Default';

  @override
  String deskConLabelCurrent(String name) {
    return 'Label: $name';
  }

  @override
  String get deskUpdStripAct => 'Update';

  @override
  String sasAllowOffLine(String name) {
    return 'Invoices from $name are off.';
  }

  @override
  String get contactAllowFinishCheck => 'Finish the key check first';

  @override
  String sasAllowInvoicesHintDesktop(String name) {
    return '$name’s wallet can ask you to pay. Nothing is paid without the wallet password.';
  }

  @override
  String get deskOvBalance => 'Balance';

  @override
  String deskOvSpendableNow(String amount) {
    return '$amount spendable now';
  }

  @override
  String get deskNodeFitTitle => 'Should this computer run a node?';

  @override
  String get deskNodeFitDescription =>
      'Two questions. This can be changed any time in Settings › Node.';

  @override
  String get deskNodeFitOpenQ => 'How long is the wallet usually open?';

  @override
  String get deskNodeFitOpenDay => 'Most of the day';

  @override
  String get deskNodeFitOpenHours => 'An hour or two';

  @override
  String get deskNodeFitOpenMinutes => 'A few minutes';

  @override
  String deskNodeFitOpenHint(int hours) {
    return 'Recently: about $hours h a day';
  }

  @override
  String get deskNodeFitOpenHintUnder => 'Recently: under an hour a day';

  @override
  String get deskNodeFitNetQ => 'Internet connection';

  @override
  String get deskNodeFitNetFree => 'No data limit';

  @override
  String get deskNodeFitNetMetered => 'Metered or mobile';

  @override
  String get deskNodeFitNetHintFree => 'Windows says: not metered';

  @override
  String get deskNodeFitNetHintMetered => 'Windows says: metered';

  @override
  String get deskNodeFitDisk => 'Disk space';

  @override
  String deskNodeFitDiskFree(String free, String chain) {
    return '$free free, the chain takes about $chain';
  }

  @override
  String deskNodeFitDiskUnknown(String chain) {
    return 'The chain takes about $chain';
  }

  @override
  String deskNodeFitFound(String size) {
    return 'Found $size of chain data on this computer. It can be reused.';
  }

  @override
  String get deskNodeFitGood => 'Good fit';

  @override
  String get deskNodeFitGoodText =>
      'The node stays in sync while the wallet is open, keeps lookups private and helps the network.';

  @override
  String get deskNodeFitWait => 'Works, with a wait each time';

  @override
  String get deskNodeFitWaitText =>
      'Each time the wallet opens, the node first catches up on the blocks it missed.';

  @override
  String get deskNodeFitPublic => 'A public node fits better';

  @override
  String get deskNodeFitPublicText =>
      'Short visits go to catching up: the wallet feels slower and the network gains little.';

  @override
  String get deskNodeFitMetered => 'Mind the first download';

  @override
  String deskNodeFitMeteredText(String size) {
    return 'The first sync downloads about $size. Start it on a connection without a data limit.';
  }

  @override
  String get deskNodeFitNoSpace => 'Not enough free space';

  @override
  String deskNodeFitNoSpaceText(String chain, String floor) {
    return 'The chain takes about $chain, and $floor more must stay free on this drive.';
  }

  @override
  String get deskNodeFitCapDay => 'In sync almost all the time';

  @override
  String get deskNodeFitCapDaySub => 'And passing blocks on to others';

  @override
  String get deskNodeFitCapHours => 'Catches up at each visit';

  @override
  String get deskNodeFitCapHoursSub => 'Then stays in sync while open';

  @override
  String get deskNodeFitCapMinutes => 'Mostly catching up';

  @override
  String get deskNodeFitCapMinutesSub =>
      'The wallet closes before the node is in sync';

  @override
  String get deskNodeFitInSync => 'in sync';

  @override
  String get deskNodeFitCatchingUp => 'catching up';

  @override
  String get deskNodeFitThisComputer => 'this computer';

  @override
  String get deskNodeFitChipPrivate => 'Private lookups';

  @override
  String get deskNodeFitChipNetwork => 'Helps the network';

  @override
  String get deskNodeFitChipInSync => 'In sync while open';

  @override
  String deskNodeFitDownload(String size) {
    return 'About $size first download';
  }

  @override
  String get deskNodeFitDontShow => 'Do not show this again';

  @override
  String get deskNodeFitStart => 'Start local node';

  @override
  String get deskNodeFitStartAnyway => 'Start it anyway';

  @override
  String get deskNodeFitKeepPublic => 'Keep public node';

  @override
  String get deskNodeFitNotNow => 'Not now';

  @override
  String get deskNodeFitInUse =>
      'The local node is in use. Its settings are in Settings › Node.';

  @override
  String get deskNodeFitOpenCheck => 'Open the fit check';

  @override
  String get deskNodeFitStarted => 'Local node started';

  @override
  String deskNodeFitStartedText(String host) {
    return 'The wallet works through $host until the node is in sync.';
  }

  @override
  String get deskNodeFitStartedAlone =>
      'Balances and sending wait until the node is in sync.';

  @override
  String get deskTrayOpen => 'Open wallet';

  @override
  String deskTrayNode(String state) {
    return 'Node: $state';
  }

  @override
  String deskTrayHeight(String height) {
    return 'height $height';
  }

  @override
  String deskTrayEpicbox(String state) {
    return 'Epicbox: $state';
  }

  @override
  String get deskSetNodeBackgroundNoTray =>
      'This desktop has no system tray, so closing the window quits the app.';

  @override
  String get deskE1ErrCannotPay =>
      'This link names no mailbox this wallet can reach.';

  @override
  String get deskE1ErrMessageInvalid =>
      'Message too long or has unsupported characters.';

  @override
  String get deskE1ErrFinalized => 'Already completed.';

  @override
  String get deskE1ErrWrongNetwork => 'This link is for another network.';

  @override
  String get deskE1ErrCodeExpired => 'This code has expired.';

  @override
  String get deskE1ErrNotLink => 'Not an epic1 link.';

  @override
  String get deskE1ErrRelayInvalid =>
      'Not a mailbox address. Use host or host:port.';

  @override
  String get deskE1ErrSavedTx => 'Not a payment file.';

  @override
  String get deskE1ErrWalletTooNew =>
      'Made by a newer version of the app. Update to open this wallet.';

  @override
  String get deskE1PaymentStopped => 'Payment stopped. Nothing was posted.';

  @override
  String get deskE1SameCodeTwice => 'Two devices answered with the same code.';

  @override
  String get deskE1ShowNewCode => 'Show a new code';

  @override
  String get deskIpRequestTitle => 'Request in person';

  @override
  String get deskIpPayTitle => 'Pay in person';

  @override
  String get deskIpReceiveTitle => 'Receive in person';

  @override
  String get deskIpPayRequestTitle => 'Pay a request';

  @override
  String get deskIpMakeCode => 'Show code';

  @override
  String get deskIpCodeLeadRequest =>
      'The payer scans this code or pastes its text.';

  @override
  String get deskIpCodeLeadPay =>
      'The other device scans this code or pastes its text.';

  @override
  String get deskIpCodeText => 'Code as text';

  @override
  String get deskIpCodeOf => 'in-person code';

  @override
  String deskIpExpiresIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Expires in about $count min.',
      one: 'Expires in about $count min.',
    );
    return '$_temp0';
  }

  @override
  String get deskIpWaiting => 'Waiting for the answer…';

  @override
  String deskIpCheckPayer(String code) {
    return 'Does the payer’s device show $code?';
  }

  @override
  String deskIpCheckOther(String code) {
    return 'Does the other device show $code?';
  }

  @override
  String get deskIpMatches => 'Matches';

  @override
  String get deskIpDifferent => 'Different';

  @override
  String get deskIpSent => 'Sent';

  @override
  String get deskIpReceived => 'Received';

  @override
  String get deskIpPasteAnswer => 'Paste answer';

  @override
  String get deskIpScanAnswer => 'Scan answer';

  @override
  String get deskIpAnswerLabel => 'Answer';

  @override
  String get deskIpNotAnswer => 'Not an answer to this code.';

  @override
  String get deskIpReceiveButton => 'Receive';

  @override
  String get deskIpPayButton => 'Pay';

  @override
  String get deskIpCheckTitle => 'Check code';

  @override
  String get deskIpCheckLead => 'The other device must show the same code.';

  @override
  String get deskIpAnswerLead =>
      'The other device scans this answer or pastes its text.';

  @override
  String get deskIpAnswerOf => 'in-person answer';

  @override
  String get deskIpScanTitle => 'Scan code';

  @override
  String get deskIpScanAim => 'Point the camera at the other device’s code.';

  @override
  String get deskIpPostFailed => 'The answer did not go through. Try again.';

  @override
  String get deskE1PhCopyLink => 'Copy link';

  @override
  String get deskE1PhAmount => 'Amount';

  @override
  String get deskE1PhMessage => 'Message (optional)';

  @override
  String get deskE1PhMakeLink => 'Make link';

  @override
  String deskE1PhLinkAsks(String amount) {
    return 'Asks $amount';
  }

  @override
  String get deskE1PhAnyAmount => 'Any amount';

  @override
  String get deskE1PhSettings => 'Settings';

  @override
  String get deskE1PhPayInPerson => 'Pay in person';

  @override
  String get deskE1PhReview => 'Review';

  @override
  String get deskE1PhTo => 'To';

  @override
  String get deskE1PhNote => 'Message';

  @override
  String get deskE1PhSend => 'Send';

  @override
  String get deskE1PhWaiting => 'Waiting for the recipient';

  @override
  String get deskE1PhCancelUnlock => 'Cancel and unlock';

  @override
  String get deskE1PhCancelled =>
      'Payment cancelled. The coins are free again.';

  @override
  String get deskE1PhSent => 'Sent';

  @override
  String get deskE1PhDone => 'Done';

  @override
  String get deskE1SetSwitch => 'epic1';

  @override
  String get deskE1SetInfo =>
      'Pay and get paid with this wallet’s epic1 address and its links, in person and with epic1 files. Receive shows the epic1 address first. When off, none of them open. All wallets.';

  @override
  String get deskE1SetSyn => 'epic1, sealed, links, in person, codes';

  @override
  String get deskE1LinkTitle => 'epic1 link';

  @override
  String get deskE1CopyLink => 'Copy link';

  @override
  String get deskE1MakeLink => 'Make link';

  @override
  String deskE1LinkAsks(String amount) {
    return 'Asks $amount';
  }

  @override
  String get deskE1AnyAmount => 'Any amount';

  @override
  String get deskE1InPerson => 'In person';

  @override
  String get deskE1InPersonSub => 'A code the payer reads from this screen.';

  @override
  String get deskE1RequestInPerson => 'Request in person';

  @override
  String get deskE1SendField => 'epic1 link or contact';

  @override
  String get deskE1SendFieldHint => 'Paste an epic1 link';

  @override
  String get deskE1SendFieldSem => 'epic1 link';

  @override
  String get deskE1Review => 'Review';

  @override
  String get deskE1ReviewTitle => 'Review payment';

  @override
  String get deskE1To => 'To';

  @override
  String get deskE1Send => 'Send';

  @override
  String get deskE1Waiting => 'Waiting for the recipient';

  @override
  String get deskE1CancelUnlock => 'Cancel and unlock';

  @override
  String get deskE1Cancelled => 'Payment cancelled';

  @override
  String get deskE1Done => 'Done';

  @override
  String get deskE1PayInPerson => 'Pay in person';

  @override
  String get deskE1Back => 'Back';

  @override
  String get deskSendFileFor => 'For';

  @override
  String get deskSendFileForHelp =>
      'A file for a paired contact is sealed: only that contact’s wallet opens it.';

  @override
  String get deskImpFrom => 'From';

  @override
  String get deskE1Sealed => 'Sealed with epic1';

  @override
  String deskE1SpokenSealed(String row) {
    return '$row, sealed with epic1';
  }

  @override
  String get deskPaySendingInPerson => 'Sending in person';

  @override
  String get deskInvIssuerWaitingInPerson =>
      'Waiting for the other wallet’s answer. Nothing is paid until it approves.';

  @override
  String deskIpOnlineLine(String host) {
    return 'Answer comes back online · $host';
  }

  @override
  String get deskIpOnlineSending => 'Sending the answer online…';

  @override
  String get deskIpOnlineDown => 'Epicbox server not reachable · trying again';

  @override
  String get deskIpOnlineTitle => 'Online answer';

  @override
  String get deskIpOnlineServer => 'Epicbox server';

  @override
  String get deskIpOnlineStatus => 'Status';

  @override
  String get deskIpOnlineTimeLeft => 'Time left';

  @override
  String deskIpOnlineMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'About $count min',
      one: 'About $count min',
    );
    return '$_temp0';
  }

  @override
  String get deskIpStepPosting => 'Sending the answer…';

  @override
  String get deskIpStepSent => 'Answer sent';

  @override
  String get deskIpStepReceived => 'Answer received';

  @override
  String get deskIpStepDown => 'Not reachable. Trying again.';

  @override
  String get deskIpStepFailed => 'Did not go through';

  @override
  String get deskIpStepCancelled => 'Cancelled';

  @override
  String get deskIpOnlineCancel => 'Cancel online answer';

  @override
  String get deskIpOnlineCancelCode =>
      'Then scan or paste the other device’s answer.';

  @override
  String get deskIpOnlineCancelAnswer =>
      'Then the other device scans the answer.';

  @override
  String get deskIpOnlineDetails => 'Details';

  @override
  String deskPaySendingVia(String via) {
    return 'Sending $via';
  }

  @override
  String deskPayArrivingVia(String via) {
    return 'Arriving $via';
  }

  @override
  String txSpokenSendingVia(String amount, String via) {
    return 'Sending $amount $via';
  }

  @override
  String txSpokenReceivingVia(String amount, String via) {
    return 'Receiving $amount $via';
  }

  @override
  String txSpokenSentVia(String amount, String via) {
    return 'Sent $amount $via';
  }

  @override
  String txSpokenReceivedVia(String amount, String via) {
    return 'Received $amount $via';
  }

  @override
  String txSpokenCancelledSendVia(String amount, String via) {
    return 'Cancelled send of $amount $via';
  }

  @override
  String txSpokenCancelledReceiveVia(String amount, String via) {
    return 'Cancelled receive of $amount $via';
  }

  @override
  String txViaPhrase(String via) {
    String _temp0 = intl.Intl.selectLogic(via, {
      'file': 'via file',
      'link': 'via epic1 link',
      'inPerson': 'in person',
      'epicbox': 'via Epicbox',
      'http': 'via HTTP',
      'tor': 'via Tor',
      'qr': 'via QR',
      'other': 'via another method',
    });
    return '$_temp0';
  }

  @override
  String deskTxCancelOutgoingViaBody(String amount, String via) {
    return '$amount EPIC $via. Nothing has been paid yet: cancelling is free and certain.';
  }

  @override
  String deskTxCancelNotPostedViaBody(String amount, String via) {
    return '$amount EPIC $via. This payment could still go through later.';
  }

  @override
  String get deskOvScan => 'Scan';

  @override
  String get deskQrHiddenReply =>
      'Show it to the sender’s wallet. Only that wallet can use it.';

  @override
  String get deskQrHiddenPaid =>
      'Show it to the wallet that asked for the payment. Only that wallet can use it.';

  @override
  String get deskQrTimedOutBody =>
      'Show it again when the other device is ready.';

  @override
  String get deskQrCannotShow => 'This file cannot be shown as a QR code.';

  @override
  String get deskQrAimPayment =>
      'Point the camera at the payment QR on the other device.';

  @override
  String get deskQrAimReply =>
      'Point the camera at the answer QR on the other device.';

  @override
  String get deskQrAimAny =>
      'Point the camera at the code of a payment, a response, an invoice or a finished payment.';

  @override
  String get deskQrNotTx => 'That is not a payment QR code.';

  @override
  String get deskQrScannedName => 'Scanned QR code';

  @override
  String get deskQrPastedName => 'Pasted text';

  @override
  String get deskSetTxQrHint =>
      'Pay and get paid by showing and scanning a transaction as an animated QR code, with no network needed. On this computer it comes with File Transfer: Show QR code and Scan a code sit beside the file buttons.';

  @override
  String get deskQrScanImport => 'Or scan the payment or invoice as a QR code.';

  @override
  String get deskScanStarting => 'Starting the camera…';

  @override
  String get deskScanAim => 'Hold the code in front of the camera.';

  @override
  String get deskScanTryAgain => 'Try again';

  @override
  String get deskScanDeniedWindows =>
      'Camera access is off in Windows Settings › Privacy & security › Camera.';

  @override
  String get deskScanDeniedMac =>
      'Camera access is off in System Settings › Privacy & Security › Camera.';

  @override
  String get deskScanDeniedLinux =>
      'This app is not allowed to open the camera.';

  @override
  String get deskScanUnsupportedLinux =>
      'Camera support (GStreamer) is missing on this system.';

  @override
  String get deskScanUnsupportedWindows =>
      'The Windows media features are missing.';

  @override
  String get deskScanUnsupportedOther =>
      'Camera support is missing on this system.';

  @override
  String get deskScanBusy => 'Another app is using the camera.';

  @override
  String get deskScanFailed => 'The camera did not start.';

  @override
  String get deskScanNoPicture => 'The camera sends no picture.';

  @override
  String get deskScanDark =>
      'The camera picture is black. Its cover may be closed.';

  @override
  String get deskScanUnplugged => 'The camera was disconnected.';

  @override
  String get deskScanReaderFailed => 'The QR reader did not start.';

  @override
  String get deskScanNoCamera => 'No camera found. Paste the code instead.';

  @override
  String get phoneKitReady => 'Ready';

  @override
  String get phoneKitReconnecting => 'Reconnecting';

  @override
  String get phoneKitAvailable => 'Available';

  @override
  String phoneKitLeaves(String amount, String fee) {
    return 'Leaves $amount after the $fee fee';
  }

  @override
  String get phoneKitBack => 'Back';

  @override
  String get phoneKitDeleteDigit => 'Delete last digit';

  @override
  String phoneKitPinDigits(int count, int total) {
    return '$count of $total digits entered';
  }

  @override
  String get phoneKitSwapCurrency => 'Switch currency';

  @override
  String get phoneKitStepDone => 'Done';

  @override
  String get phoneKitStepNow => 'In progress';

  @override
  String get phoneKitStepLater => 'Not started';

  @override
  String get phoneSettingsSearchHint => 'Search settings';

  @override
  String get phoneSettingsNoMatch => 'Nothing found';

  @override
  String get phoneSettingsPhraseLine => 'Opens this wallet on any device';

  @override
  String get phoneSettingsBackedUp => 'Backed up';

  @override
  String get phoneSettingsPhraseBackedUp => 'Recovery phrase backed up';

  @override
  String get phoneSettingsUnlocking => 'Unlocking';

  @override
  String get phoneSettingsBiometrics => 'Biometrics';

  @override
  String get phoneSettingsBiometricsLine => 'Face or fingerprint';

  @override
  String get phoneSettingsPinWord => 'PIN';

  @override
  String phoneSettingsLocksAfter(String time) {
    return 'locks after $time';
  }

  @override
  String phoneSettingsAutoLockFootnote(String time) {
    return 'The wallet locks by itself after $time away from the app.';
  }

  @override
  String get phoneSettingsLockNow => 'Lock now';

  @override
  String phoneSettingsMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String get phoneSettingsOneHour => '1 hour';

  @override
  String get phoneSettingsAutoLockSub =>
      'Lock the wallet after this long away from the app.';

  @override
  String get phoneSettingsPickerNote =>
      'Tapping a choice saves it and closes this sheet.';

  @override
  String get phoneSettingsPassphrase => 'Passphrase';

  @override
  String get phoneSettingsPassphraseLine =>
      'A longer secret in place of the PIN';

  @override
  String get phoneSettingsSecurityHelp1 =>
      'The PIN or biometrics unlock the wallet on this device.';

  @override
  String get phoneSettingsSecurityHelp2 =>
      'The recovery phrase opens the wallet on another device.';

  @override
  String get phoneSettingsSecurityHelp3 =>
      'A passphrase changes which wallet the phrase opens. Without it the phrase opens an empty one.';

  @override
  String get phoneSettingsNetworkHelp =>
      'Connection mode sets how much of the wallet’s traffic is hidden and which servers it uses.';

  @override
  String get phoneSettingsWalletHelp1 =>
      'Export saves the wallet’s data to a file you keep.';

  @override
  String get phoneSettingsWalletHelp2 =>
      'Delete wallet removes it from this device. Only the recovery phrase brings it back.';

  @override
  String get phoneSettingsPayments => 'Payments';

  @override
  String get phoneSettingsPayWays => 'Ways to pay and be paid';

  @override
  String get phoneSettingsPaymentsHelp1 =>
      'A way to pay that is off is not offered when sending or asking for an amount.';

  @override
  String get phoneSettingsPaymentsHelp2 =>
      'The Epicbox server holds a payment until the recipient’s wallet comes online. In person and With a file work without a server.';

  @override
  String get phoneSettingsPaymentsHelp3 =>
      'Coin choice sets which coins a payment spends.';

  @override
  String get phoneSettingsEpicboxLine =>
      'Reads and sends to legacy Epicbox addresses. Contacts, linked devices, epic1 links and pairing use mailboxes and keep working when this is off.';

  @override
  String get phoneSettingsInPerson => 'In person';

  @override
  String get phoneSettingsInPersonLine =>
      'Two devices showing each other a code';

  @override
  String get phoneSettingsWithFile => 'With a file';

  @override
  String get phoneSettingsWithFileLine =>
      'A payment file passed back and forth';

  @override
  String get phoneSettingsTorAddress => 'Tor address';

  @override
  String get phoneSettingsTorAddressLine =>
      'Straight to this device. Needs Tor.';

  @override
  String get phoneSettingsSplitLine => 'Keeps change in several coins';

  @override
  String get phoneSettingsInvoicesLine =>
      'Who may ask you to pay, and for how long';

  @override
  String get phoneSettingsFailoverLine =>
      'If the node stops answering, use another one';

  @override
  String get phoneSettingsServerStatus => 'Server status';

  @override
  String phoneSettingsServerStatusLine(String host) {
    return 'Ask $host which servers are up';
  }

  @override
  String get phoneSettingsExport => 'Export wallet data';

  @override
  String get phoneSettingsExportLine =>
      'History, contacts and settings in one file';

  @override
  String get phoneSettingsImport => 'Import wallet data';

  @override
  String get phoneSettingsCsv => 'Export a spreadsheet';

  @override
  String get phoneSettingsCsvLine => 'Payments as a CSV file';

  @override
  String get phoneSettingsUpkeep => 'Upkeep';

  @override
  String get phoneSettingsRecheckLine =>
      'Look through the chain again for this wallet’s coins';

  @override
  String get phoneSettingsOutputsLine => 'The coins the balance is made of';

  @override
  String get phoneSettingsRestore => 'Restore another wallet';

  @override
  String get phoneSettingsRestoreLine =>
      'Replaces this one, after its phrase checks out';

  @override
  String get phoneSettingsAdvancedLine =>
      'Outputs, technical details, coin choice';

  @override
  String get phoneSettingsAdvOutputsLine =>
      'The coins the balance is made of; split or combine them';

  @override
  String get phoneSettingsAdvTechnicalLine =>
      'Kernel, slate ID and block height on a payment';

  @override
  String get phoneSettingsAdvSendLine =>
      'Choose which coins a payment spends and how it is posted';

  @override
  String get phoneSettingsAdvServersLine =>
      'Hosts, latency and block height in server lists';

  @override
  String get phoneSettingsAdvRecheckLine =>
      'Start a balance recheck from a block or a date';

  @override
  String get phoneSettingsAdvFilesLine => 'Show payment files to save or open';

  @override
  String get phoneSettingsShowPricesLine =>
      'The value in the chosen currency under each amount';

  @override
  String get phoneSettingsHideAmounts => 'Hide amounts';

  @override
  String get phoneSettingsHideAmountsLine =>
      'Dots in place of every figure until you tap';

  @override
  String get phoneSettingsAppearanceHelp1 =>
      'Theme, language and currency apply on this device only.';

  @override
  String get phoneSettingsAppearanceHelp2 =>
      'Prices are an estimate from an outside source. They never change a payment.';

  @override
  String get phoneSettingsHubInPerson => 'in person';

  @override
  String get phoneSettingsHubFile => 'file';

  @override
  String get phoneSettingsHubTor => 'Tor';

  @override
  String get phoneSettingsConnected => 'connected';

  @override
  String get phoneSettingsNotConnected => 'not connected';

  @override
  String get phoneSettingsNoneLinked => 'None linked';

  @override
  String get phoneSettingsOneLinked => '1 linked';

  @override
  String get phoneSettingsHelpLine => 'Guides, the tour, report a problem';

  @override
  String get phoneSettingsMadeBy => 'Made by';

  @override
  String get phoneSettingsEngine => 'Engine';

  @override
  String get phoneSettingsAboutRow => 'About BT Wallet';

  @override
  String get phoneSettingsHelpHelp1 =>
      'The guides explain how the wallet works. Search looks through all of them.';

  @override
  String get phoneSettingsHelpHelp2 =>
      'The guides can be shown in a language other than the app’s. Pick it with the flag under the search.';

  @override
  String get phoneSettingsDevicesEmpty => 'No devices linked';

  @override
  String get phoneSettingsLinkDevice => 'Link a device';

  @override
  String get phoneProgSent => 'Sent';

  @override
  String get phoneProgNetwork => 'In the network, waiting for a block';

  @override
  String get phoneProgPayerPending => 'Waiting for the payer';

  @override
  String phoneProgPayerPendingNamed(String name) {
    return 'Waiting for $name to pay';
  }

  @override
  String get phoneProgSenderPending =>
      'Waiting for the sender to finish the payment';

  @override
  String phoneProgSenderPendingNamed(String name) {
    return 'Waiting for $name to finish the payment';
  }

  @override
  String get phoneProgReported => 'The sender says it is on the network';

  @override
  String phoneProgReportedNamed(String name) {
    return '$name says it is on the network';
  }

  @override
  String get phoneProgPostElsewhere =>
      'Finished but not posted. Post it from another connection.';

  @override
  String get phoneProgPosting => 'Posting to the network';

  @override
  String get phoneProgKillSwitch => 'Held back while all connections are off';

  @override
  String get phoneProgNotPosted => 'Not posted yet. Post it again.';

  @override
  String get phoneProgNoNewBlock =>
      'No new block yet. The network is slow right now.';

  @override
  String get phoneProgNotInBlock =>
      'On the network, but no block has taken it yet';

  @override
  String get phoneProgInNetwork =>
      'On the network. A block will include it soon.';

  @override
  String get phoneProgAnswersEpicbox =>
      'The recipient’s wallet answers when it is next opened.';

  @override
  String phoneProgAnswersEpicboxNamed(String who) {
    return '$who’s wallet answers when it is next opened.';
  }

  @override
  String get phoneProgAnswersFile =>
      'It continues when the response file comes back.';

  @override
  String phoneProgAnswersFileNamed(String who) {
    return 'It continues when the response file from $who comes back.';
  }

  @override
  String get phoneProgAnswersLive =>
      'The recipient’s wallet has not answered yet.';

  @override
  String phoneProgAnswersLiveNamed(String who) {
    return '$who’s wallet has not answered yet.';
  }

  @override
  String phoneProgSetAside(String amount) {
    return '$amount is set aside until then.';
  }

  @override
  String get phoneActSearchHint => 'Name, note or amount';

  @override
  String get phoneActNeedsYou => 'Needs you';

  @override
  String get phoneActInProgress => 'In progress';

  @override
  String get phoneActSealed => 'Sealed';

  @override
  String get phoneActCancelledNothing => 'Cancelled · coins returned';

  @override
  String get phoneActReview => 'Review';

  @override
  String phoneActInvoiceFor(String amount) {
    return 'Invoice for $amount';
  }

  @override
  String get phoneActEmptyTitle => 'No payments yet';

  @override
  String get phoneActNoneTitle => 'Nothing to show';

  @override
  String get phoneActMenu => 'More';

  @override
  String get phoneActHelpTitle => 'Activity';

  @override
  String get phoneActHelp1 =>
      'Every payment you send or receive is listed here, newest first.';

  @override
  String get phoneActHelp2 =>
      'Payments that are not finished yet stay at the top, under In progress.';

  @override
  String get phoneActHelp3 =>
      'Tap a payment to see where it stands and what you can do with it.';

  @override
  String get phonePayHelpTitle => 'About a payment';

  @override
  String get phonePayHelp1 =>
      'The steps show where the payment is and why it is there.';

  @override
  String get phonePayHelp2 =>
      'While a payment waits, its coins stay set aside. If it never finishes, you can cancel it.';

  @override
  String get phonePayHelp3 =>
      'More details has the address, the block and the payment ID.';

  @override
  String phonePayTo(String name) {
    return 'To $name';
  }

  @override
  String phonePayFrom(String name) {
    return 'From $name';
  }

  @override
  String get phonePayCompleted => 'Completed';

  @override
  String phonePayCompletedOn(String date) {
    return 'Completed $date';
  }

  @override
  String get phonePayNever => 'What if it never finishes?';

  @override
  String get phonePayNeverSend =>
      'While a payment waits, its coins stay locked and nothing is lost. If it never finishes, cancel it and the coins return to the balance.';

  @override
  String get phonePayNeverReceive =>
      'Nothing is added to the balance until the payment is confirmed. If it never finishes, cancel it here and it is dropped.';

  @override
  String get phonePayNote => 'Note';

  @override
  String get phonePayAddNote => 'Add a note';

  @override
  String get phonePayLabel => 'Label';

  @override
  String get phonePayAddLabel => 'Add a label';

  @override
  String get phonePayFee => 'Network fee';

  @override
  String get phonePayMore => 'More details';

  @override
  String get phonePaySentThrough => 'Sent through';

  @override
  String get phonePayReceivedThrough => 'Received through';

  @override
  String get phonePayTotal => 'Total with fee';

  @override
  String get phonePayBlock => 'Block';

  @override
  String get phonePayId => 'Payment ID';

  @override
  String get phonePayCoins => 'Coins used';

  @override
  String get phonePayOutputsOne => '1 output';

  @override
  String phonePayOutputsMany(String count) {
    return '$count outputs';
  }

  @override
  String phonePayViaSent(String route) {
    return 'Sent through $route';
  }

  @override
  String phonePayViaReceived(String route) {
    return 'Received through $route';
  }

  @override
  String get phonePayRouteEpicbox => 'Epicbox';

  @override
  String get phonePayRouteEpic1 => 'epic1 link';

  @override
  String get phonePayRouteInPerson => 'In person';

  @override
  String get phonePayRouteFile => 'File';

  @override
  String get phonePayRouteTor => 'Link · Tor';

  @override
  String get phonePayRouteHttp => 'Link';

  @override
  String phonePayViaEpicboxOutNamed(String name) {
    return 'The payment waited on an Epicbox server until $name’s wallet collected it. $name did not need to be online at the time.';
  }

  @override
  String get phonePayViaEpicboxOut =>
      'The payment waited on an Epicbox server until the other wallet collected it. The other wallet did not need to be online at the time.';

  @override
  String get phonePayViaEpicboxIn =>
      'The payment waited on an Epicbox server until this wallet collected it. This wallet did not need to be online at the time.';

  @override
  String get phonePayViaEpic1 =>
      'The payment was sealed in a link and handed over by you. Whoever opened the link in BT Wallet received it.';

  @override
  String get phonePayViaInPerson =>
      'The two devices showed each other a code. Nothing waited on a server.';

  @override
  String get phonePayViaFile =>
      'The payment was passed back and forth as a file. Nothing waited on a server.';

  @override
  String get phonePayViaTor =>
      'The payment went straight to the other wallet over Tor. Both wallets had to be online.';

  @override
  String get phonePayViaHttp =>
      'The payment went straight to the other wallet over a live connection. Both wallets had to be online.';

  @override
  String get phonePayViaServer => 'Server';

  @override
  String get phonePayViaOther => 'Other ways a payment can travel';

  @override
  String get phonePayRouteSubEpic1 => 'Paid from a payment link';

  @override
  String get phonePayRouteSubInPerson =>
      'Two devices showing each other a code';

  @override
  String get phonePayRouteSubFile => 'A payment file passed back and forth';

  @override
  String get phonePayRouteSubTor => 'Straight to the other wallet, over Tor';

  @override
  String get phonePinChooseHint =>
      'It unlocks the wallet and approves payments.';

  @override
  String get phonePinBiometricsBody =>
      'Face or fingerprint, whichever this device has. The PIN still works.';

  @override
  String get phoneUnlockResetBody =>
      'Delete this wallet from this device, then restore it from its recovery phrase.';

  @override
  String get phoneWelcomeTorLine => 'Connect through Tor from the first second';

  @override
  String get phoneStartPinHelpTitle => 'About the PIN';

  @override
  String get phoneStartPinHelpUnlock =>
      'The PIN unlocks the wallet on this device and approves every payment. It never leaves the device.';

  @override
  String get phoneStartPinHelpLost =>
      'With the recovery phrase you can restore the wallet and choose a new PIN.';

  @override
  String get phoneRestoreHelpTitle => 'Restoring a wallet';

  @override
  String get phoneRestoreHelpPhrase =>
      'The recovery phrase brings back the balance. Type its words, paste them or scan its code.';

  @override
  String get phoneRestoreHelpStart =>
      'Pick the month you made the wallet. Not sure? An earlier month finds more and takes longer.';

  @override
  String get phoneRestoreScan => 'Scan';

  @override
  String get phoneRestoreStartGroup => 'Where to start looking';

  @override
  String get phoneRestoreCreated => 'Wallet created';

  @override
  String get phoneRestoreRestoring => 'Restoring';

  @override
  String get phoneRestoreScanTitle => 'Looking for coins';

  @override
  String get phoneRestoreScanBody =>
      'Keep the app open until this finishes. The screen stays on while it runs.';

  @override
  String get phoneRestoreLookingFrom => 'Looking from';

  @override
  String get phoneRestoreScanNote =>
      'Sending and receiving open when the search ends. If you stop, it carries on from Home.';

  @override
  String get phoneRestoreStoppedTitle => 'The search stopped';

  @override
  String get phoneRestoreDoneBody =>
      'The recovery phrase brought back the balance. History, contacts and settings come back from a wallet data file, if you exported one.';

  @override
  String phoneStepOf(int n, int total, String title) {
    return 'Step $n of $total: $title';
  }

  @override
  String get phoneStepPayShow => 'Show the payment code';

  @override
  String get phoneStepPayScan => 'Scan the answer';

  @override
  String get phoneStepPayFileSend => 'Send the file';

  @override
  String get phoneStepPayFileReply => 'Open the response file';

  @override
  String get phoneStepRecvScan => 'Scan the payer’s code';

  @override
  String get phoneStepRecvShow => 'Show the answer';

  @override
  String get phoneStepRecvFileOpen => 'Open the payment file';

  @override
  String get phoneStepRecvFileReply => 'Send the response file';

  @override
  String get phoneQrTitlePay => 'Pay in person';

  @override
  String get phoneQrTitleReceive => 'Receive in person';

  @override
  String phoneQrHidesIn(int seconds) {
    return 'Hides in $seconds s';
  }

  @override
  String get phoneQrScanAnswer => 'Scan the answer code';

  @override
  String get phoneQrHelpTitle => 'Paying in person';

  @override
  String get phoneQrDoneTitlePaid => 'Paid in person';

  @override
  String get phoneQrDoneTitleReceived => 'Received in person';

  @override
  String phoneQrPaidWhen(String amount) {
    return '$amount is paid when the answer is read.';
  }

  @override
  String get phoneQrShowMine => 'Show the code again';

  @override
  String get phoneFileTitleReceive => 'Receive with a file';

  @override
  String get phoneFilePayCard => 'Payment file';

  @override
  String phoneFileMadeSub(String amount, String time) {
    return 'For $amount · made $time';
  }

  @override
  String get phoneFileReplyCard => 'Response file';

  @override
  String phoneFileReplySub(String amount, String time) {
    return 'For the $amount payment · made $time';
  }

  @override
  String get phoneFileCopyText => 'Copy as text';

  @override
  String get phoneFileShare => 'Share file';

  @override
  String get phoneFileShareReply => 'Share response';

  @override
  String get phoneFileSendHint =>
      'Send it in any app. The recipient opens it and sends a response file back.';

  @override
  String get phoneFileReplyHint =>
      'Send it back the same way it came. The payment is made when the payer opens it.';

  @override
  String get phoneFileWhenReply => 'When the response file arrives';

  @override
  String get phoneFileOpenReplySub => 'A file, or pasted text';

  @override
  String phoneFileHeld(String amount) {
    return '$amount is set aside until then. You can leave this screen; the payment waits in Activity.';
  }

  @override
  String get phoneFileOpenIntro =>
      'Someone sent you a payment file. Open it here to see the payment and accept it.';

  @override
  String get phoneFileOpenFile => 'Open a file';

  @override
  String get phoneFileOpenFileSub => 'From Files or another app';

  @override
  String get phoneFilePasteText => 'Paste its text';

  @override
  String get phoneFilePasteTextSub => 'If it arrived as a message';

  @override
  String get phoneFileOpenNote =>
      'Opening a file accepts nothing yet. You see who it is from and how much first.';

  @override
  String get phoneAcceptTitle => 'Someone is paying you';

  @override
  String get phoneAcceptNote => 'Note';

  @override
  String get phoneAcceptHintQr =>
      'Accept it, then show the answer code to the payer. Nothing arrives until the payer scans it.';

  @override
  String get phoneAcceptHintFile =>
      'Accept it, then send the response file back. Nothing arrives until the payer opens it.';

  @override
  String get phoneAcceptAccept => 'Accept';

  @override
  String get phoneAcceptNotNow => 'Not now';

  @override
  String get phoneAboutProtocol => 'Payment protocol';

  @override
  String get phoneAboutWhatsNew => 'What is new';

  @override
  String get phoneAboutHelpTitle => 'About BT Wallet';

  @override
  String get phoneAboutHelp1 =>
      'BT Wallet is made by BT Labs. It runs its own engine, LEPIC, and sends payments over the epic1 protocol.';

  @override
  String get phoneAboutHelp2 =>
      'Links on this page are copied, so you can open them in a browser you trust.';

  @override
  String phoneAboutNotesTitle(String version) {
    return 'What is new in $version';
  }

  @override
  String get phoneLinkScanSub => 'Scan the QR on the other device';

  @override
  String get phoneLinkShowSub => 'The other device scans it';

  @override
  String get phoneLinkPasteSub => 'Paste an invite you were sent';

  @override
  String get phoneContactsSearchHint => 'Search, or paste an address';

  @override
  String get phoneContactsAtoZ => 'A to Z';

  @override
  String get phoneContactsNoPayments => 'No payments yet';

  @override
  String phoneContactsAsks(String amount) {
    return 'Asks for $amount';
  }

  @override
  String get phoneContactsFaces => 'Contacts';

  @override
  String get phoneContactPaired => 'Paired · payments are sealed';

  @override
  String get phoneContactRequest => 'Request';

  @override
  String get phoneTabHome => 'Home';

  @override
  String get phoneTabScan => 'Scan';

  @override
  String get phoneReview => 'Review';

  @override
  String get phoneLater => 'Later';

  @override
  String get phoneHomeRecent => 'Recent';

  @override
  String get phoneHomeSeeAll => 'View all';

  @override
  String phoneHomeArriving(String amount) {
    return '+$amount arriving';
  }

  @override
  String phoneHomeInSends(String amount) {
    return '$amount in sends';
  }

  @override
  String phoneHomeSyncing(String percent) {
    return 'Syncing $percent%';
  }

  @override
  String get phoneHomeOffline => 'Offline';

  @override
  String phoneHomeInvoiceTitle(String name) {
    return 'Invoice from $name';
  }

  @override
  String phoneHomeInvoiceBody(String amount) {
    return '$amount. Nothing is paid until you approve.';
  }

  @override
  String get phoneHomeBalanceLastKnown => 'Available · last known';

  @override
  String get phoneHomeBalanceSheetHint => 'Balance details';

  @override
  String get phoneRecvTitle => 'Receive';

  @override
  String get phoneRecvHelpTitle => 'Receiving';

  @override
  String get phoneRecvHelp1 =>
      'Share this wallet’s address or code. Anyone with it can pay this wallet.';

  @override
  String get phoneRecvHelp2 =>
      'Ask for an amount makes a code that asks for a set amount.';

  @override
  String get phoneRecvHelp3 =>
      'Other ways to receive are for when the payer cannot use this wallet’s address.';

  @override
  String get phoneRecvListening => 'Listening for payments';

  @override
  String get phoneRecvAsk => 'Ask for an amount';

  @override
  String get phoneRecvAskLine => 'The payer sees the amount and what it is for';

  @override
  String get phoneRecvAskLineLink => 'Makes a link that asks for it';

  @override
  String get phoneRecvOther => 'Other ways to receive';

  @override
  String get phoneRecvOtherLine => 'In person, or with a file';

  @override
  String get phoneRecvOtherSheetLine =>
      'For when the payer cannot use this wallet’s address.';

  @override
  String get phoneRecvInPersonLine =>
      'Scan the payer’s code, then show an answer code';

  @override
  String get phoneRecvFileLine => 'Open a payment file, or paste its text';

  @override
  String get phoneRecvTorLine => 'Straight to this device, over Tor';

  @override
  String get phoneRecvOff => 'Off';

  @override
  String get phoneRecvFromAnyone => 'From anyone';

  @override
  String phoneRecvFromName(String name) {
    return 'From $name';
  }

  @override
  String get phoneRecvWho => 'Who pays?';

  @override
  String get phoneRecvAnyoneCode => 'Anyone, with a code';

  @override
  String get phoneRecvAnyoneCodeLine => 'The payer scans a code on this screen';

  @override
  String get phoneRecvAnyoneFile => 'Anyone, with a file';

  @override
  String get phoneRecvAnyoneFileLine => 'Saves a file you hand over';

  @override
  String phoneRecvAskFor(String amount) {
    return 'Ask for $amount';
  }

  @override
  String phoneRecvCodeLead(String amount) {
    return 'Show this code or share it. Whoever opens it is asked for $amount.';
  }

  @override
  String get phoneRecvWaitingPaid => 'Waiting to be paid';

  @override
  String get phoneRecvViewPayment => 'View payment';

  @override
  String phoneRecvArrivalFrom(String name) {
    return 'from $name';
  }

  @override
  String get phoneQrHoldHint => 'Point the other device’s camera at this code.';

  @override
  String get phoneQrReplyShowing =>
      'The payment is made when the payer scans it. It then shows in Activity.';

  @override
  String get phoneQrAimAnswer =>
      'Point at the answer code on the other device.';

  @override
  String get phoneSendSearchHint => 'Name, address or link';

  @override
  String get phoneSendNewToYou => 'New to you';

  @override
  String phoneSendNotSavedPaid(Object date) {
    return 'Not saved · paid $date';
  }

  @override
  String get phoneSendNoAddressSub => 'Pay in person, or with a file';

  @override
  String get phoneSendNoAddressTitle => 'Pay without an address';

  @override
  String get phoneSendNoAddressBody =>
      'Make the payment here, the recipient answers it, and it is done. It can be cancelled until the answer comes back.';

  @override
  String get phoneSendInPerson => 'In person';

  @override
  String get phoneSendInPersonSub => 'Show a code to the device next to you';

  @override
  String get phoneSendWithFile => 'With a file';

  @override
  String get phoneSendWithFileSub =>
      'Send it in any app; the recipient sends one back';

  @override
  String get phoneSendAddContact => 'Save as a contact';

  @override
  String get phoneSendAddressCheck =>
      'Check the first and last six characters with the person you are paying.';

  @override
  String get phoneSendReviewTitle => 'Review';

  @override
  String get phoneSendMoreDetails => 'More details';

  @override
  String phoneSendOver(Object amount) {
    return '$amount more than you can send. Tap Max to send it all.';
  }

  @override
  String phoneSendMaxNote(Object fee) {
    return 'Everything you have, less the $fee fee';
  }

  @override
  String get phoneSendViewPayment => 'View payment';

  @override
  String phoneSendOnItsWayTo(Object name) {
    return 'On its way to $name';
  }

  @override
  String get phoneSendTheirOffline => 'the recipient’s wallet can be offline';

  @override
  String get phoneSendTheirOnline => 'the recipient’s wallet has to be open';

  @override
  String get phoneTourOffer => 'Want a quick tour of the wallet?';

  @override
  String get phoneQrDoneScanned => 'The recipient scanned this code';

  @override
  String get phoneQrDoneAnswerRead => 'The answer was read';

  @override
  String get phoneQrDoneCodeRead => 'This device scanned the payer’s code';

  @override
  String get phoneQrDoneAnswerSeen => 'The payer scanned the answer code';

  @override
  String get phoneQrDoneFinishes =>
      'It finishes by itself. You can put the device away.';

  @override
  String get phoneProgWaitingAnswer =>
      'Waiting for the recipient’s wallet to answer';

  @override
  String phoneProgWaitingAnswerNamed(String name) {
    return 'Waiting for $name’s wallet to answer';
  }

  @override
  String get phoneContactsYouPaid => 'You paid';

  @override
  String get phoneContactsPaidYou => 'Paid you';

  @override
  String phoneContactsArriving(int count) {
    return '$count payments arriving';
  }

  @override
  String get phoneContactsNow => 'Now';

  @override
  String phoneContactsWaitingAnswer(String who) {
    return 'Waiting for $who’s wallet to answer';
  }

  @override
  String phoneProgAtTime(String time) {
    return 'at $time';
  }

  @override
  String get phoneSettingsFailover => 'Switch node automatically';

  @override
  String get phoneSettingsModeNormalLine =>
      'Connects directly to the node, mailboxes, Epicbox and other services';

  @override
  String get phoneSettingsModeTorLine => 'Everything goes through Tor. Slower.';

  @override
  String get phoneSettingsModeNodeLine =>
      'Only the node connects. Mailboxes, Epicbox, links and price checks are off.';

  @override
  String get phoneSettingsModeKillLine =>
      'Nothing connects. Payments are finished offline and posted from another device.';

  @override
  String get phoneSettingsAdvIntro =>
      'Each switch shows one more part of the wallet, in the place it belongs. Nothing stored changes.';

  @override
  String get phoneSettingsAdvShows => 'Show more';

  @override
  String get phoneSettingsConfirmationsLine =>
      'Blocks before a payment can be spent';

  @override
  String get phoneHelpSecStart => 'Getting started';

  @override
  String get phoneHelpSecHow => 'How payments work';

  @override
  String get phoneHelpSecNetwork => 'Networks and privacy';

  @override
  String get phoneHelpSecSafety => 'Keeping it safe';

  @override
  String get phoneHelpSecMaintenance => 'Upkeep';

  @override
  String get phoneHelpSecTrouble => 'When something is wrong';

  @override
  String get phoneRestoreTitle => 'Restore a wallet';

  @override
  String phoneRestoreWordsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words so far.',
      one: '1 word so far.',
    );
    return '$_temp0 A recovery phrase has 12, 15, 18, 21 or 24.';
  }

  @override
  String get phoneRestoreStartNote =>
      'The search for coins starts from this month. If unsure, pick an earlier one: a later one can miss coins. An older month means a longer search.';

  @override
  String get phoneSendRouteEpicbox => 'Epicbox address';

  @override
  String get phoneSendNoteLabel => 'Note';

  @override
  String phoneSendReviewHintOffline(String name) {
    return '$name’s wallet can be offline. The payment finishes when it next opens.';
  }

  @override
  String get phoneSendHelpTitle => 'How sending works';

  @override
  String get phoneSendHelpStep1 => 'You choose who and how much';

  @override
  String get phoneSendHelpStep1Sub =>
      'Nothing leaves this wallet before the review and the PIN.';

  @override
  String get phoneSendHelpStep2 => 'The recipient’s wallet answers';

  @override
  String get phoneSendHelpStep2Sub =>
      'A payment needs both wallets. With Epicbox the recipient’s wallet can answer later, when it next opens.';

  @override
  String get phoneSendHelpStep3 => 'The network confirms it';

  @override
  String get phoneSendHelpStep3Sub =>
      'After a few confirmations the recipient can spend it.';

  @override
  String get phoneProgArrived => 'Arrived';

  @override
  String get phoneProgFinishesByItself =>
      'It finishes by itself. You can leave this screen.';

  @override
  String get phoneProgReadyToSpend => 'Ready to spend';

  @override
  String get phoneKitPickerSaveFailed => 'Not saved. Try again.';

  @override
  String get phoneTxCancelledByUser =>
      'The coins are back in the balance. Nothing was paid.';

  @override
  String get phoneTxCancelledIncoming =>
      'If the sender posts it later, it still arrives.';

  @override
  String get phoneHomeFirstPayment => 'First payment';

  @override
  String get phoneHomeFirstPaymentHint => 'Appears here when it arrives';

  @override
  String get deskOvRequest => 'Request';

  @override
  String get deskOvInMotion => 'In motion';

  @override
  String deskOvSendTo(String name) {
    return 'Send to $name';
  }

  @override
  String get deskOvFieldHint =>
      'Type a name, an amount, an address or a payment code';

  @override
  String get deskOnbWelcomeFactAccount => 'No sign-up';

  @override
  String get deskOnbWelcomeFactAccountText =>
      'The wallet works without an account, email or phone number.';

  @override
  String get deskOnbWelcomeFactLink => 'Pay with one link';

  @override
  String get deskOnbWelcomeFactLinkText =>
      'epic1 links and Epicbox deliver payments, sealed between paired contacts.';

  @override
  String get deskOnbWelcomeFactNode => 'Own node, optional';

  @override
  String get deskOnbWelcomeFactNodeText =>
      'The wallet can run one on this computer. A public node works too.';

  @override
  String get deskOnbUnlockLead => 'Enter the password to open this wallet.';

  @override
  String get deskOvLast30 => 'Last 30 days';

  @override
  String get deskOvIn => 'in';

  @override
  String get deskOvOut => 'out';

  @override
  String deskSendSummaryTo(String name) {
    return 'to $name';
  }

  @override
  String get deskPairNameTitle => 'The name shown when paired';

  @override
  String get deskPairNameDesc =>
      'The paired wallet shows this name beside sealed payments and invoices. Leave it empty to pair without a name.';

  @override
  String get deskPairNameField => 'Name shown';

  @override
  String get deskSendPickSendTitle => 'Send to a contact';

  @override
  String get deskSendPickSendDesc =>
      'Paired contacts get a sealed payment. Others are paid at the saved address.';

  @override
  String deskSendPickSendTo(String name) {
    return 'Send to $name';
  }

  @override
  String deskSendPickChooseName(String name) {
    return 'Choose $name';
  }

  @override
  String get deskSendPickChoose => 'Choose';

  @override
  String get deskLicTitle => 'Licence texts';

  @override
  String get deskLicDesc =>
      'BT Wallet and the parts it is built from, each with its licence. Open one to read it in full.';

  @override
  String deskLicSearch(int count) {
    return 'Search $count packages';
  }

  @override
  String get deskLicNone => 'No package has that in its name.';

  @override
  String get deskSetLndMoveFrom => 'From';

  @override
  String get deskSetLndMoveTo => 'To';

  @override
  String get deskSetLndMoveFree => 'Free there';

  @override
  String get deskSetLndMoveFreshNote =>
      'Start fresh there downloads the chain again into the new folder instead.';

  @override
  String deskSetRecvEpboxOffSent(String time) {
    return 'Sent $time · waiting for the answer';
  }

  @override
  String get deskSetRecvEpboxOffNote =>
      'Payments sent to the legacy Epicbox address wait at the server until it is on.';

  @override
  String get deskSetRecvEpboxKeepOn => 'Keep it on';

  @override
  String get deskFinCardTitle => 'Finish the payment';

  @override
  String get deskFinCardLead =>
      'Open the response file the recipient sent back. The wallet completes the payment and posts it to the network.';

  @override
  String get deskFinScanLink => 'Scan the answer QR code';

  @override
  String get deskFinPasteLink => 'Paste it as text';

  @override
  String get deskFinPasteEmpty => 'Nothing to paste: copy the response first';

  @override
  String get deskSetLnodePortsHint => 'Save turns on once a port changes.';

  @override
  String get deskSendPickKeyMove => 'Choose';

  @override
  String get deskSendPickKeySend => 'Send to the chosen one';

  @override
  String get deskSendPickKeyTake => 'Take the chosen one';

  @override
  String get deskLicEmpty => 'This build carries no licence texts.';

  @override
  String get deskLicKeyOpen => 'Open the package';

  @override
  String get deskOnbKeyNextCreate => 'Next field, then create';

  @override
  String get deskOnbKeyNextRestore => 'Next field, then restore';

  @override
  String get deskOnbKeyNextSet => 'Next field, then set';

  @override
  String get deskOnbKeyNextImport => 'Next field, then import';

  @override
  String get errorCancelledOnRelay =>
      'The other side cancelled this payment, so it is cancelled here too.';

  @override
  String get phoneSendMaxNoteNoFee => 'Everything you have, less the fee';

  @override
  String get phoneSendReviewHintOfflineNoName =>
      'The recipient’s wallet can be offline. The payment finishes when it next opens.';

  @override
  String get phoneRestoreUseHeight => 'Use a block height instead';

  @override
  String get phoneRestoreUseMonth => 'Pick a month instead';

  @override
  String phonePairUnnamedShort(String code) {
    return 'Wallet $code';
  }

  @override
  String phonePairSeenAsEmptyShows(String label) {
    return 'Left empty, the contact sees $label.';
  }

  @override
  String get phoneBalanceAvailableNow => 'Available now';

  @override
  String get phoneBalanceArriving => 'Arriving';

  @override
  String phoneBalanceChangeNote(int target) {
    return 'A payment uses whole coins. What is left over returns to the balance $target confirmations after the payment is in a block, about $target min. If a payment is cancelled, the full amount returns.';
  }

  @override
  String get deskRecvAskOpen => 'Ask for an amount';

  @override
  String get deskRecvAskAmount => 'Amount';

  @override
  String get deskRecvAskNote => 'Note';

  @override
  String get deskRecvAskHint =>
      'The code now holds this wallet’s address and this amount. Whoever scans or pastes it pays this wallet as usual, with the amount filled in.';

  @override
  String get deskRecvAskCopy => 'Copy link';

  @override
  String get deskRecvAskClose => 'Back to the address';

  @override
  String get phoneRecvAnyoneAddress => 'Anyone, with this address';

  @override
  String get phoneRecvAnyoneAddressLine =>
      'A code with this wallet’s address and the amount';

  @override
  String phoneRecvLinkLead(String amount) {
    return 'Show this code or share the link. Whoever scans or pastes it pays this wallet as usual, with $amount filled in.';
  }

  @override
  String get phoneRecvLinkQrLabel =>
      'This wallet’s address with the amount, as a QR code';

  @override
  String get announcementsTitle => 'Announcements';

  @override
  String get announcementsHint =>
      'Short messages from BT Labs between releases, signed by BT Labs. Off: no checks for them.';

  @override
  String get announcementDismiss => 'Dismiss';

  @override
  String get announcementOpensInBrowser => 'opens in the browser';

  @override
  String get deskSetGrpAnnouncements => 'From BT Labs';

  @override
  String get deskSetSynAnnouncements =>
      'announcements, news, messages, notices, bt labs';

  @override
  String get deskE1ErrCodeWrongNetwork => 'This code is for another network.';

  @override
  String get deskE1ErrNotInPerson => 'Not a code this wallet can pay or check.';

  @override
  String get pairRefusesInvoices =>
      'This contact’s wallet does not pay invoices.';

  @override
  String pairRefusesInvoicesTitle(String name) {
    return '$name’s wallet does not pay invoices.';
  }

  @override
  String get pairRefusesInvoicesBody =>
      'Nothing was sent. Ask for a payment to this wallet’s address instead.';

  @override
  String get pairNotVerified => 'This contact is not verified yet.';

  @override
  String pairNotVerifiedTitle(String name) {
    return '$name is not verified yet.';
  }

  @override
  String get pairNotVerifiedBody =>
      'Nothing was sent. Invoices go only between verified contacts. Verify each other first.';

  @override
  String reqSealedNotVerified(String name) {
    return '$name is not verified. Verify $name to be sure the invoice is from $name.';
  }

  @override
  String get deskInvIssuerFailed =>
      'The invoice was not sent. Nothing changed; try again.';

  @override
  String get deskKitQrEnlarge => 'Enlarge QR code';

  @override
  String get deskKitQrCode => 'QR code';

  @override
  String get deskConJoinButton => 'Open address book';

  @override
  String get deskConJoinDesc =>
      'Enter the password of another wallet that uses the address book.';

  @override
  String get deskConJoinWallet => 'Wallet';

  @override
  String get deskConJoinPassword => 'Password';

  @override
  String get deskConJoinDone => 'Address book open';

  @override
  String deskHomeSendTo(String amount, String name) {
    return 'Send $amount to $name';
  }

  @override
  String deskHomeSendAmount(String amount) {
    return 'Send $amount';
  }

  @override
  String get deskHomeSendOnly => 'Send';

  @override
  String deskHomeRequestFrom(String amount, String name) {
    return 'Request $amount from $name';
  }

  @override
  String deskHomeRequestAmount(String amount) {
    return 'Request $amount';
  }

  @override
  String deskHomeRequestName(String name) {
    return 'Request from $name';
  }

  @override
  String get deskHomeRequestOnly => 'Request';

  @override
  String deskHomeMaxAmount(String amount) {
    return '$amount (max)';
  }

  @override
  String get deskHomeMaxWord => 'max';

  @override
  String get deskHomeOpenCode => 'Open this code in Send';

  @override
  String deskHomeNoMatch(String text) {
    return 'No contact or address matches “$text”';
  }

  @override
  String deskHomeOver(String spendable) {
    return 'More than spendable ($spendable)';
  }

  @override
  String deskHomeFee(String fee, String after) {
    return 'Fee $fee · Balance after $after';
  }

  @override
  String deskHomeMessage(String text) {
    return 'Message: $text';
  }

  @override
  String get deskHomeRequestsOff => 'Invoices are off.';

  @override
  String deskHomeNotPayer(String name) {
    return '$name has no paired wallet to ask. Request opens without a payer.';
  }

  @override
  String get deskSysNoticeTitle => 'Payment received';

  @override
  String get deskSysNoticeOpen => 'Open';

  @override
  String get deskSetSystemNotices => 'System notifications';

  @override
  String get deskSetSynSystemNotices =>
      'notifications, alerts, toast, banner, desktop notification, payment received, popup';

  @override
  String get deskE1PhSetLine => 'Links, in-person codes and files';

  @override
  String get deskPaySentTitle => 'Payment sent';

  @override
  String get deskPaySentBody =>
      'It shows on Home and under Activity until it completes.';

  @override
  String get deskPaySentWaiting => 'Waiting for the recipient’s wallet';

  @override
  String get deskPaySentPosted => 'Posted to the network, waiting for a block';

  @override
  String deskPairDomainChecking(String domain) {
    return 'Checking $domain…';
  }

  @override
  String deskPairDomainVerifiedBody(String name, String domain) {
    return '$domain confirms this is $name’s wallet. No words to compare.';
  }

  @override
  String deskPairVerifiedByDomain(String domain) {
    return 'Verified by $domain';
  }

  @override
  String get deskBarPublicNode => 'Public node';

  @override
  String get deskNodeUsingPublic => 'Using public node';

  @override
  String deskNodeTipCatchingUp(String host) {
    return 'Using $host · the local node is catching up';
  }

  @override
  String deskNodeTipNotSyncing(String host) {
    return 'Using $host · the local node is not syncing';
  }

  @override
  String get deskNodeCatchingUp => 'the local node is catching up';

  @override
  String deskNodeCatchingUpPct(String percent) {
    return 'the local node is catching up $percent';
  }

  @override
  String get deskNodeCatchingUpNote =>
      'The local node is catching up. The wallet moves back to it by itself once it is synced.';

  @override
  String deskNodeCatchingUpNotePct(String percent) {
    return 'The local node is catching up $percent. The wallet moves back to it by itself once it is synced.';
  }

  @override
  String get deskNodeNotSyncing => 'The local node is not syncing';

  @override
  String deskNodeNotSyncingNote(int minutes) {
    return 'The local node is not syncing: no progress for $minutes min. A restart often gets it going again.';
  }

  @override
  String deskSetLnodeNotSyncingText(int minutes) {
    return 'No progress for $minutes min. A restart often gets it going again.';
  }

  @override
  String get deskNodeRestart => 'Restart node';

  @override
  String get deskNodeMarkerNotSyncing => 'not syncing';

  @override
  String deskPairDomainCheckingNote(String domain) {
    return 'If $domain confirms this wallet, there are no words to compare.';
  }

  @override
  String deskPairDomainRefused(String domain) {
    return '$domain does not confirm this wallet.';
  }

  @override
  String get deskRecvCopyEpic1 => 'Copy epic1 address';

  @override
  String get deskE1FromLink => 'From the link';

  @override
  String deskE1SendLinkAsks(String amount) {
    return 'The link asks $amount';
  }

  @override
  String get deskE1PaymentLink => 'Payment link';

  @override
  String get deskE1RequestLink => 'Request link';

  @override
  String get deskRecvRequestQrLabel => 'QR code of the request link';

  @override
  String get deskRecvInvoiceLine => 'To a paired contact';

  @override
  String get deskRecvAskHelper =>
      'Fills in the payer’s Send screen. The payer can change both.';

  @override
  String get deskRecvClearRequestSem => 'Clear amount and message';

  @override
  String get deskRecvQrPayment => 'payment link';

  @override
  String get deskRecvQrRequest => 'request link';

  @override
  String get deskE1AddrChangedPhTitle => 'epic1 address changed';

  @override
  String get deskE1AddrChangedText =>
      'Links and codes shared before this update no longer work. Share the address again.';

  @override
  String get deskMbTitle => 'Mailboxes';

  @override
  String get deskMbHelpSem => 'About mailboxes';

  @override
  String get deskMbFieldLabel => 'Mailbox';

  @override
  String get deskMbReadsAll => 'This wallet reads every mailbox in the list.';

  @override
  String get deskMbProbeTls => 'Secure connection';

  @override
  String get deskMbProbeGreeting => 'Epicmail greeting';

  @override
  String get deskMbProbePush => 'Push';

  @override
  String get deskMbProbeOk => 'OK';

  @override
  String get deskMbProbeNoAnswer => 'No answer';

  @override
  String get deskMbProbeNotOffered => 'Not offered';

  @override
  String get deskMbProbeNotChecked => 'Not checked';

  @override
  String deskMbProbeLine(String step, String result) {
    return '$step: $result';
  }

  @override
  String deskMbProbeFailedTitle(String host) {
    return '$host did not pass the test';
  }

  @override
  String get deskMbProbeFailedText =>
      'It can still be added. Its state shows in the list.';

  @override
  String get deskMbAddAnyway => 'Add anyway';

  @override
  String get deskMbStateOk => 'Connected · push on';

  @override
  String get deskMbStateNoPush => 'Connected · no push';

  @override
  String deskMbStateDown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n failures',
      one: '1 failure',
    );
    return 'Not answering · $_temp0';
  }

  @override
  String get deskMbStateConnecting => 'Connecting…';

  @override
  String deskMbLastSuccess(String when) {
    return 'Last success $when';
  }

  @override
  String deskMbLastSuccessBy(String operator, String when) {
    return '$operator · Last success $when';
  }

  @override
  String get deskMbNoSuccessYet => 'No success yet';

  @override
  String get deskMbNotAnAddress =>
      'Not a mailbox address. Use host or host:port.';

  @override
  String get deskMbRefusedLocal =>
      'Not added: other wallets cannot reach a mailbox at a local or private address.';

  @override
  String get deskMbFull => 'The list is full. Remove one first.';

  @override
  String get deskMbLastDefaultTitle => 'Remove the last default mailbox?';

  @override
  String get deskMbLastDefaultText =>
      'Without a default mailbox, only wallets that list one of this wallet’s mailboxes can pay it. Paying an epic1 link then asks for the recipient’s mailbox.';

  @override
  String get deskMbNoneReachableTitle => 'No mailbox can be reached';

  @override
  String get deskMbNoneReachableText =>
      'Payments and messages wait until one answers.';

  @override
  String get deskMbHelp1 =>
      'A mailbox is a server that holds payments and messages until this wallet reads them.';

  @override
  String get deskMbHelp2 =>
      'The wallet picks from this list by itself. Two wallets need one mailbox in common to reach each other.';

  @override
  String get deskMbHelp3 =>
      'A mailbox that stops answering stays in the list. The other mailboxes carry the mail meanwhile.';

  @override
  String get deskMbHelp4 =>
      'No push: the mailbox did not offer to tell the wallet when mail arrives. The wallet asks again later.';

  @override
  String get deskMbHelp5 =>
      'The legacy Epicbox address has its own server setting.';

  @override
  String get deskRecvNoMailbox => 'No mailbox can be reached.';

  @override
  String get deskNsmTitle => 'No shared mailbox';

  @override
  String get deskNsmBody =>
      'Nothing was sent. This wallet lists no default mailbox. Payer and recipient need one mailbox in common.';

  @override
  String get deskNsmFieldLabel => 'Recipient’s mailbox';

  @override
  String get deskNsmFieldHint => 'host or host:port';

  @override
  String get deskNsmFieldHelp => 'It is added to this wallet’s mailbox list.';

  @override
  String get deskNsmDefaults => 'Default mailboxes';

  @override
  String get deskNsmAddAndPay => 'Add and pay';

  @override
  String get deskNsmAddAnywayAndPay => 'Add anyway and pay';

  @override
  String get deskMbStateNoMux => 'No push · not used';

  @override
  String get deskE1ErrOlderVersion =>
      'Made by an older version of the app and no longer readable. Use the legacy Epicbox address, or an epic1 address or link from the updated app.';

  @override
  String deskErrNotDeliveredRefused(String relay) {
    return 'Not delivered: $relay refused it. The payment waits in Activity; cancel it there to free the coins.';
  }

  @override
  String deskErrRelayRefused(String relay) {
    return '$relay refused it.';
  }

  @override
  String get deskInvNoticeSendDeclined =>
      'The coins are back in the balance. The recipient declined the payment.';

  @override
  String get deskInvNoticePaymentRefused =>
      'An incoming payment was refused: this wallet has too many payments waiting for senders to finish. It can be sent again once some of them complete.';

  @override
  String get deskInvNoticePaymentRefusedSender =>
      'An incoming payment was refused: too many payments from the same sender are waiting for that sender. It can be sent again once some of them complete.';

  @override
  String deskInvNoticePaymentRefusedFrom(String who) {
    return 'A payment from $who was refused: this wallet has too many payments waiting for senders to finish. It can be sent again once some of them complete.';
  }

  @override
  String deskInvNoticePaymentRefusedSenderFrom(String who) {
    return 'A payment from $who was refused: too many payments from this sender are waiting for the sender. It can be sent again once some of them complete.';
  }

  @override
  String deskMbCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n mailboxes',
      one: '1 mailbox',
    );
    return '$_temp0';
  }

  @override
  String get deskFinPostedBeforeText =>
      'This payment was finalized and posted earlier. Nothing was sent again. Follow it in Activity.';

  @override
  String deskImpSignedBeforeText(String file) {
    return 'This payment file was signed before. The same response was saved again as $file. Send it back to the sender if they do not have it yet.';
  }

  @override
  String deskTfSignedBefore(String path) {
    return 'Signed before. Response saved again to $path';
  }

  @override
  String get deskCoTitle => 'Payment request';

  @override
  String deskCoRequestedBy(String domain) {
    return 'Requested by $domain';
  }

  @override
  String get deskCoUnknownRequester => 'Requester unknown';

  @override
  String get deskCoDomainChecked => 'Domain checked';

  @override
  String deskCoApproveOnlyAt(String domain) {
    return 'Approve only if you are paying at $domain right now.';
  }

  @override
  String get deskCoCaution =>
      'This request does not prove which site made it. Approve only if you started this payment yourself.';

  @override
  String get deskCoAmount => 'Amount';

  @override
  String get deskCoNetworkFee => 'Network fee';

  @override
  String deskCoExpiresIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Expires in about $count minutes',
      one: 'Expires in about $count minute',
    );
    return '$_temp0';
  }

  @override
  String deskCoAnswerGoesTo(String host) {
    return 'Answer goes to $host';
  }

  @override
  String get deskCoShopCompletes =>
      'The shop completes the payment. You can close the wallet now.';

  @override
  String get deskCoApprove => 'Approve';

  @override
  String get deskCoDecline => 'Decline';

  @override
  String deskCoChecking(String domain) {
    return 'Checking $domain…';
  }

  @override
  String deskCoKeyChanged(String domain) {
    return '$domain signed this request with a new key. A site may change its key, or someone may be pretending to be it.';
  }

  @override
  String get deskCoKeyChangedConfirm => 'Approve with the new key?';

  @override
  String deskCoKeyChangedConfirmBody(String domain) {
    return 'Approve only if you are paying at $domain right now. The wallet then remembers the new key.';
  }

  @override
  String get deskCoExpired => 'This request has expired. Nothing was paid.';

  @override
  String get deskCoNotOpened => 'Request not opened';

  @override
  String get deskCoWhyNoClaim =>
      'A link must say which site made the request. This one does not. Nothing was paid.';

  @override
  String deskCoWhyNotChecked(String domain) {
    return 'The wallet could not check $domain. Nothing was paid. Try again, or ask the shop for a new link.';
  }

  @override
  String deskCoWhyFalseClaim(String domain) {
    return '$domain did not confirm this request. Someone may be pretending to be the site. Nothing was paid.';
  }

  @override
  String get deskCoWhyBadLink =>
      'This link is not a payment request the wallet can read. Nothing was paid.';

  @override
  String deskCoApproved(String domain) {
    return 'Approved. Waiting for $domain to complete the payment.';
  }

  @override
  String get deskCoApprovedUnknown =>
      'Approved. Waiting for the shop to complete the payment.';

  @override
  String deskCoReference(String code) {
    return 'Reference $code';
  }

  @override
  String get deskCoRefusedTitle => 'Payment refused';

  @override
  String get deskCoRefusedFinalized =>
      'The shop already took another answer for this order.';

  @override
  String get deskCoRefusedExpired =>
      'The request expired before the shop got the answer.';

  @override
  String get deskCoRefusedSpent =>
      'The coins of this payment were spent elsewhere.';

  @override
  String get deskCoRefusedBad => 'The shop could not use this answer.';

  @override
  String get deskCoRefusedOther => 'The shop refused the payment.';

  @override
  String get deskCoCancelFailed =>
      'The wallet could not recover the coins. Try Recover coins in Activity, or wait: the coins come back to the balance when the payment expires.';

  @override
  String deskCoPaymentTo(String domain) {
    return 'Payment to $domain';
  }

  @override
  String get deskCoPaymentToUnknown => 'Payment to unknown requester';

  @override
  String get txCheckoutMethod => 'Shop';

  @override
  String get deskCoStatusWaiting => 'Waiting for the shop';

  @override
  String get deskCoStatusPosted => 'Posted by the shop';

  @override
  String deskCoPosted(String domain) {
    return '$domain posted the payment. Waiting for it to go into a block.';
  }

  @override
  String get deskCoPostedUnknown =>
      'The shop posted the payment. Waiting for it to go into a block.';

  @override
  String get deskCoStatusRefused => 'Refused';

  @override
  String get deskCoStatusExpired => 'Expired';

  @override
  String get deskCoExpiredDetail =>
      'The coins are back in the balance. The shop did not complete the payment in time.';

  @override
  String get deskCoRefusedDetail =>
      'The coins are back in the balance. The shop refused the payment.';

  @override
  String get deskCoCancelPayment => 'Cancel payment';

  @override
  String get deskCoCancelled => 'Your payment was cancelled. Nothing was paid.';

  @override
  String get deskCoTorOnly =>
      'The shop cannot be reached while the wallet uses Tor only. Recover coins frees your funds now for the network fee, or they come back when the payment expires.';

  @override
  String get deskCoRefusedCancelled => 'The shop cancelled this request.';

  @override
  String get phoneHomeShowPrice => 'Show the price of 1 EPIC';

  @override
  String get phoneHomeShowValue => 'Show the value of the balance';

  @override
  String get deskConBtLabsNote => 'BT Labs, the makers of this wallet.';

  @override
  String get deskOvEmptyHintEpic1 =>
      'Share the epic1 address to receive the first EPIC.';

  @override
  String deskKitPasswordShow(String keys) {
    return 'Show password ($keys)';
  }

  @override
  String deskKitPasswordHide(String keys) {
    return 'Hide password ($keys)';
  }

  @override
  String get deskRecvCodeSwitch => 'Address shown';

  @override
  String get phoneRecvOtherCodeLine => 'Show its QR code';

  @override
  String get deskSetAcctPayPassword => 'Ask for password on payments';

  @override
  String get deskSetAcctPayPasswordHint =>
      'Before each send or payment. This wallet only.';

  @override
  String get deskSetAcctPayOffTitle => 'Pay without the password?';

  @override
  String get deskSetAcctPayOffBody =>
      'Anyone at this computer while the wallet is unlocked can send your EPIC. Unlocking still asks for the password.';

  @override
  String get deskSetAcctPayOffKeep => 'Keep asking';

  @override
  String get deskSetAcctPayOffConfirm => 'Turn off';

  @override
  String get phoneSettingsPayPin => 'Ask for PIN on payments';

  @override
  String get phoneSettingsPayPassphrase => 'Ask for passphrase on payments';

  @override
  String get phoneSettingsPayPinLine => 'Before each send or payment';

  @override
  String get phoneSettingsPayOffTitle => 'Pay without the PIN?';

  @override
  String get phoneSettingsPayOffTitlePassphrase =>
      'Pay without the passphrase?';

  @override
  String get phoneSettingsPayOffBody =>
      'Payments go out without the PIN. Unlocking still asks for it.';

  @override
  String get phoneSettingsPayOffBodyPassphrase =>
      'Payments go out without the passphrase. Unlocking still asks for it.';

  @override
  String get phoneSettingsPayOffKeep => 'Keep asking';

  @override
  String get phoneSettingsPayOffConfirm => 'Turn off';

  @override
  String get phoneSettingsPayOffPinReason =>
      'Enter the PIN to stop asking for it on payments.';

  @override
  String get phoneSettingsPayOffPassphraseReason =>
      'Enter the passphrase to stop asking for it on payments.';

  @override
  String get deskSetSynPayPassword =>
      'pin, password, confirm, send, pay, approve, without password';

  @override
  String deskInvPayerApproveTextNoPassword(String total) {
    return '$total EPIC leaves this wallet.';
  }

  @override
  String get linkSetupTitle => 'Link to another device';

  @override
  String get linkSetupSub => 'Use a wallet from another device here too';

  @override
  String get linkSetupLead =>
      'Use the same wallet on two devices, such as a phone and a computer. Pay from either one. Both show every payment.';

  @override
  String get linkSetupLimit =>
      'Linking works for two devices: this one and one other.';

  @override
  String get linkSetupStepsTitle => 'Steps';

  @override
  String get linkSetupStepPhrase =>
      'Enter the recovery phrase of the wallet on the other device';

  @override
  String get linkSetupStepLink => 'Connect the two devices with a QR code';

  @override
  String get linkSetupPhraseLead =>
      'It is the same wallet, so it opens with the same recovery phrase. The other device shows the phrase in Settings.';

  @override
  String get linkSetupLater => 'Link later';

  @override
  String devicesLinkedTo(String name) {
    return 'Linked to $name';
  }

  @override
  String get devicesExampleDrawing =>
      'Desktop holds Savings and Spending. Phone holds Spending only. Spending is linked between the two.';

  @override
  String get devicesExampleDesktop => 'Desktop';

  @override
  String get devicesExamplePhone => 'Phone';

  @override
  String get devicesExampleSavings => 'Savings';

  @override
  String get devicesExampleSpending => 'Spending';

  @override
  String get devicesExampleNotLinked => 'Not linked';

  @override
  String get devicesExampleNotHere => 'Savings is not here';

  @override
  String get devicesExampleLinked => 'Linked';

  @override
  String get deskLinkSetupStepPassword => 'Choose a password for this computer';

  @override
  String get deskLinkSetupPasswordLead =>
      'It unlocks this wallet on this computer.';

  @override
  String get deskLinkSetupStepLink => 'Link';

  @override
  String get phoneLinkSetupStepPin => 'Choose a PIN for this device';

  @override
  String get phoneLinkSetupPinNote => 'It unlocks this wallet on this device.';

  @override
  String get sendWaitNotificationTitle => 'Finishing a payment';

  @override
  String get sendWaitNotificationText =>
      'Waiting for the recipient\'s wallet to answer.';

  @override
  String get sendWaitNotificationChannel => 'Waiting for payments';

  @override
  String get receiveWatchNotificationTitle => 'Waiting for a payment';

  @override
  String get receiveWatchNotificationText =>
      'Checks for incoming payments for up to 15 minutes.';

  @override
  String get holdNotificationStop => 'Stop';

  @override
  String get sendWaitingKeepOpen =>
      'Waiting for the recipient\'s wallet. Keep the app open until it confirms.';

  @override
  String get txDetailsCheckingAnswer => 'Checking for the recipient\'s answer…';

  @override
  String get txDetailsAnswerCame =>
      'The recipient\'s wallet answered. The payment is going through, so it can\'t be cancelled.';

  @override
  String get txDetailsMailboxNotRead =>
      'The mailbox could not be read. An answer may still be there.';

  @override
  String get deskErrInputsReorged =>
      'A recent block was replaced on the network. Your payment will go through once it’s confirmed again, usually within minutes.';

  @override
  String phoneChangeInMinutes(int minutes) {
    return 'Available in about $minutes min';
  }

  @override
  String phoneChangeAmountInMinutes(String amount, int minutes) {
    return '$amount available in about $minutes min';
  }

  @override
  String get phoneTxCancelsAtBlock => 'Cancels at block';

  @override
  String get phoneTxCoinsUsed => 'Taken from the balance';

  @override
  String get phoneTxReturnedToBalance => 'Returned to the balance';

  @override
  String deskOvAvailableIn(String amount, int minutes) {
    return '$amount available in about $minutes min';
  }

  @override
  String deskSendAvailableIn(String amount, int minutes) {
    return '$amount EPIC can be sent in about $minutes min.';
  }

  @override
  String deskSendAvailableInHidden(int minutes) {
    return 'Part of the balance can be sent in about $minutes min.';
  }

  @override
  String get deskTxFactCoinsUsed => 'Taken from the balance';

  @override
  String get deskTxFactReturned => 'Returned to the balance';

  @override
  String get deskTxNowCancelledSend =>
      'The coins are back in the balance. Nothing was paid.';

  @override
  String get deskTxStatusCancelledReturned => 'Cancelled · coins returned';

  @override
  String get deskInvNoticeSendDeclinedTitle =>
      'Payment declined by the recipient';

  @override
  String deskInvNoticeSendDeclinedNote(String note) {
    return 'Recipient\'s note: “$note”. The coins are back in the balance.';
  }

  @override
  String get phoneStepPaidScan => 'Scan the invoice code';

  @override
  String get phoneQrDonePayerScanned => 'The payer scanned this code';

  @override
  String get phoneQrDoneRequestRead => 'This device scanned the invoice code';

  @override
  String get phoneQrDoneRecipientScanned =>
      'The recipient scanned the answer code';

  @override
  String get phoneStepRequestShow => 'Show the invoice code';

  @override
  String get deskSetCurrencyHint =>
      'The currency for values and for the EPIC price. Favourites stay at the top of the list and on the EPIC price page.';

  @override
  String get deskSetShowPricesHint =>
      'Shows the value in the chosen currency under amounts, and the EPIC price in the status bar. Prices are collected and signed by BT Labs. The wallet downloads one list for all currencies.';

  @override
  String get deskBarNoPrice => 'No price';

  @override
  String get deskCurKeyMove => 'Move';

  @override
  String get deskCurKeyChoose => 'Choose';

  @override
  String get deskCurKeyClose => 'Close';

  @override
  String get deskPriceKeyRead => 'Read the chart';

  @override
  String deskPriceMarkets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count markets',
      one: '1 market',
    );
    return '$_temp0';
  }

  @override
  String get deskCurSearchLabel => 'Search currencies';

  @override
  String get deskSetSynCurrency =>
      'currency, fiat, money, exchange rate, dollar, euro, pound, yen, zloty, bitcoin';

  @override
  String get deskSetSynShowPrices => 'price, value, rate, fiat';

  @override
  String get deskRestoreAddrText =>
      'Epicbox address changed. Update it where it’s saved.';

  @override
  String get deskRestoreAddrLink => 'View address';

  @override
  String deskOvWaitingAnswer(String amount) {
    return '$amount waiting for an answer';
  }

  @override
  String deskOvWaitingBlock(String amount) {
    return '$amount waiting for a block';
  }

  @override
  String phoneChangeWaitingFor(String name) {
    return 'Waiting for $name to answer';
  }

  @override
  String phoneChangeAmountWaitingFor(String amount, String name) {
    return '$amount waiting for $name to answer';
  }

  @override
  String get phoneChangeWaitingAnswer => 'Waiting for an answer';

  @override
  String phoneChangeAmountWaitingAnswer(String amount) {
    return '$amount waiting for an answer';
  }

  @override
  String phoneChangeWaitingAnswers(int count) {
    return 'Waiting for $count answers';
  }

  @override
  String phoneChangeAmountWaitingAnswers(String amount, int count) {
    return '$amount waiting for $count answers';
  }

  @override
  String get phoneChangeWaitingBlock => 'Waiting for a block';

  @override
  String phoneChangeAmountWaitingBlock(String amount) {
    return '$amount waiting for a block';
  }

  @override
  String deskErrNodeAnswered(String answer) {
    return 'The node’s answer: $answer';
  }

  @override
  String get deskFinPosting => 'Posting the payment';

  @override
  String get deskFinPostingText =>
      'The payment is finalized. The node has not taken it yet. Follow it in Activity.';

  @override
  String deskInvPaySaysPosted(String name) {
    return '$name says posted';
  }

  @override
  String get phoneProgWaitingPost =>
      'Waiting for the requester to post the payment';

  @override
  String phoneProgWaitingPostNamed(String name) {
    return 'Waiting for $name to post the payment';
  }

  @override
  String get deskSetRowPostWayHint =>
      'Quietly first passes it from node to node; At once announces it right away.';

  @override
  String get deskSetRowPostWayInfo =>
      'Quietly first hides which node a payment started from.';

  @override
  String get deskSetSynPostWay =>
      'dandelion, stem, fluff, broadcast, relay, privacy, post, posting, propagation';

  @override
  String get deskCoCoinsBackAtExpiry =>
      'If you do not recover them, the coins come back to the balance when the payment expires.';

  @override
  String get firstPaymentReceived => 'Payment received';

  @override
  String get paymentSent => 'Payment sent';

  @override
  String paymentAmountTo(String amount, String name) {
    return '$amount to $name';
  }

  @override
  String get paymentApproveTitle => 'Approve payment';

  @override
  String get settingsPaymentAnimations => 'Payment animations';

  @override
  String get settingsPaymentSound => 'Sound';

  @override
  String get settingsPaymentHaptics => 'Haptics';

  @override
  String get screenLockTitle => 'Confirm it’s you';

  @override
  String get screenLockFailed => 'The screen lock did not answer. Try again.';

  @override
  String get screenLockShowPhrase => 'Show the recovery phrase';

  @override
  String get screenLockDelete => 'Delete this wallet';

  @override
  String get setPinTitle => 'Set a PIN';

  @override
  String get setPinNewTitle => 'New PIN';

  @override
  String get setPinHint =>
      'Six digits to open your wallet and approve payments on this phone.';

  @override
  String get setPinBiometrics => 'Use biometrics next time';

  @override
  String setPinBiometricsNamed(String name) {
    return 'Use $name next time';
  }

  @override
  String get unlockRestoreTitle => 'Restore this wallet';

  @override
  String get unlockRestoreBody =>
      'Enter the recovery phrase to open it on this phone.';

  @override
  String get restorePhraseOther =>
      'These words are from another wallet. Enter the recovery phrase of the wallet on this phone.';

  @override
  String get welcomeName => 'Epic Wallet';

  @override
  String get welcomeLine => 'Private digital cash.';

  @override
  String get welcomeCreate => 'Create my wallet';

  @override
  String get welcomeCreating => 'Creating your wallet';

  @override
  String get firstReceiveTitle => 'Your wallet is ready';

  @override
  String get firstReceiveBody => 'Let’s receive your first payment.';

  @override
  String get firstReceiveHint => 'Ask the sender to scan this code.';

  @override
  String get firstReceiveWaiting => 'Waiting for the payment';

  @override
  String get firstReceiveComing => 'Payment coming in';

  @override
  String get firstReceiveGo => 'Go to wallet';

  @override
  String homeReceivedConfirming(String count, String target) {
    return 'Received. Confirming $count of $target.';
  }

  @override
  String get setupTitle => 'Finish setting up';

  @override
  String setupProgress(String done, String total) {
    return 'Finish setting up, $done of $total';
  }

  @override
  String get setupPhrase => 'Save your recovery phrase';

  @override
  String get setupPhraseLine => '24 words that open your wallet on any phone.';

  @override
  String get deskMbNotEpicmail => 'This server does not run Epicmail.';

  @override
  String get deskMbNoMatch => 'No mailbox matches.';

  @override
  String deskSlMovesAll(String server) {
    return 'All wallets on this computer will use $server.';
  }

  @override
  String get deskSignInTitle => 'Sign in to this site?';

  @override
  String get deskSignInAsks => 'Asks to sign in';

  @override
  String deskSignInSameAccount(String primary) {
    return 'Same account as $primary';
  }

  @override
  String get deskSignInLead =>
      'The site receives the site key below. It does not see the balance or any payment.';

  @override
  String get deskSignInSiteKey => 'Site key';

  @override
  String get deskSignInKeyThisSite => 'Made for this site only';

  @override
  String deskSignInKeyFor(String primary) {
    return 'Made for $primary';
  }

  @override
  String deskSignInFromQr(String site) {
    return 'Check that the site open in the browser is $site.';
  }

  @override
  String get deskSignInLocalDev => 'Local test site';

  @override
  String get deskSignInChecking => 'Checking the request…';

  @override
  String get deskSignInAction => 'Sign in';

  @override
  String get deskSignInSending => 'Signing in…';

  @override
  String get deskSignInTryAgain => 'Try again';

  @override
  String get deskSignInDone => 'Signed in';

  @override
  String deskSignInDoneAt(String site) {
    return 'Signed in to $site';
  }

  @override
  String get deskSignInBrowserFailed =>
      'The browser did not open. Start again on the site.';

  @override
  String get deskSignInUnavailable =>
      'Sign-in is not available in this wallet.';

  @override
  String get deskSignInErrBadLink => 'This sign-in link is not valid.';

  @override
  String get deskSignInErrExpired =>
      'This sign-in request has expired. Start again on the site.';

  @override
  String get deskSignInErrWrongNetwork =>
      'This sign-in request is for another network.';

  @override
  String deskSignInErrNotRelated(String site, String primary) {
    return '$site is not linked to $primary. Nothing was sent.';
  }

  @override
  String get deskSignInErrNotRelatedPlain =>
      'The site is not linked to the account it asks for. Nothing was sent.';

  @override
  String deskSignInErrRelatedDown(String site, String primary) {
    return '$site could not be checked with $primary. Try again.';
  }

  @override
  String get deskSignInErrRelatedDownPlain =>
      'The site could not be checked. Try again.';

  @override
  String get deskSignInErrRefused =>
      'The site did not accept the sign-in. Start again on the site.';

  @override
  String get deskSignInErrUnreachable =>
      'The site did not answer. Check the connection and try again.';

  @override
  String get deskSignInSites => 'Sites';

  @override
  String get deskSignInSitesLead => 'Sites this wallet has signed in to.';

  @override
  String get deskSignInSitesEmpty =>
      'No sites yet. A site shows here after the first sign-in.';

  @override
  String get deskSignInSignedToday => 'Signed in today';

  @override
  String deskSignInSignedOn(String date) {
    return 'Signed in on $date';
  }

  @override
  String get deskSignInFirst => 'First sign-in';

  @override
  String get deskSignInLast => 'Last sign-in';

  @override
  String get deskSignInRemove => 'Remove site';

  @override
  String get deskSignInRemoveShort => 'Remove';

  @override
  String get deskSignInRemoveNote =>
      'Removing a site takes it off this list only. The site keeps its own record and asks again at the next sign-in.';

  @override
  String get deskSignInRemoved => 'Removed';

  @override
  String deskSignInRemovedSite(String site) {
    return 'Removed $site';
  }

  @override
  String get deskSignInSitesHelpKey =>
      'Each site gets its own site key. Two sites cannot tell from their keys that they belong to the same wallet.';

  @override
  String get deskSignInSitesView => 'View';

  @override
  String get deskSignInSitesSynonyms =>
      'sign in, login, log in, website, site key';

  @override
  String get deskSignInBrowserOff =>
      'This site takes the sign-in through the browser. The browser is off in this network mode.';
}
